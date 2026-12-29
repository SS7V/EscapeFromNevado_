import csv
import json
import math
import os
import platform
import shutil
import subprocess
import sys
import threading
import time
from pathlib import Path

RENDER_FEATURES = ("filters", "idle", "fov", "parallax", "particles", "tgui")
RENDER_PRESETS = {
    "clean": (),
    "default": ("filters", "fov", "parallax", "particles"),
    "all": ("filters", "fov", "parallax", "particles", "tgui"),
    "idle": ("idle", "fov", "parallax", "particles"),
}

_NULL_GPU = {
    "gpu_util_max_pct": None,
    "gpu_util_by_engine_pct": None,
    "gpu_dedicated_mib": None,
    "gpu_shared_mib": None,
}


def resolve_render_features(
    preset: str | None = "default", features: str | None = None
) -> list[str]:
    if features is not None:
        if preset not in (None, "default"):
            raise ValueError("preset and features are mutually exclusive")
        names = [name.strip() for name in features.split(",")]
        requested = {name for name in names if name}
    else:
        preset = "default" if preset is None else preset
        if preset not in RENDER_PRESETS:
            raise ValueError(f"unknown render preset: {preset}")
        requested = set(RENDER_PRESETS[preset])
    if {"filters", "idle"} <= requested:
        raise ValueError("filters and idle are mutually exclusive")
    unknown = sorted(requested.difference(RENDER_FEATURES))
    if unknown:
        raise ValueError(f"unknown render feature: {', '.join(unknown)}")
    return [name for name in RENDER_FEATURES if name in requested]


def _num(value):
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        return None
    if not math.isfinite(value):
        return None
    return float(value)


def normalize_windows_sample(payload: dict, targets: dict[str, int], mono: float) -> dict:
    payload_targets = payload.get("targets") or {}
    gpu_supported = bool(payload.get("gpu_supported"))
    gpu_by_role = payload.get("gpu") or {}
    roles = list(targets)
    for role in payload_targets:
        if role not in roles:
            roles.append(role)

    normalized_targets = {}
    for role in roles:
        present = role in payload_targets
        entry = payload_targets.get(role) or {}
        pid = entry.get("pid") if present else targets.get(role)
        if pid is None:
            pid = targets.get(role)
        result = {
            "pid": pid,
            "cpu_s": _num(entry.get("cpu_s")) if present else None,
            "rss_mib": _num(entry.get("rss_mib")) if present else None,
        }
        result.update(_NULL_GPU)
        if present and gpu_supported:
            gpu = gpu_by_role.get(role) or {}
            engines = gpu.get("engines_pct")
            result["gpu_util_by_engine_pct"] = (
                dict(engines) if isinstance(engines, dict) else None
            )
            for key, source in (
                ("gpu_util_max_pct", "max_pct"),
                ("gpu_dedicated_mib", "dedicated_mib"),
                ("gpu_shared_mib", "shared_mib"),
            ):
                result[key] = _num(gpu.get(source))
        normalized_targets[role] = result

    return {
        "mono": mono,
        "wall_ms": payload.get("wall_ms"),
        "gpu_supported": gpu_supported,
        "targets": normalized_targets,
    }


def _stats(values):
    if not values:
        return None
    return {"mean": sum(values) / len(values), "peak": max(values)}


def aggregate_samples(
    raw_samples: list[dict], roles: tuple[str, ...] = ("server", "client")
) -> dict[str, dict]:
    summaries = {}
    for role in roles:
        present = [
            sample
            for sample in raw_samples
            if isinstance(sample.get("targets"), dict)
            and isinstance(sample["targets"].get(role), dict)
        ]
        monos = [_num(sample.get("mono")) for sample in present]
        monos = [mono for mono in monos if mono is not None]
        observed = (max(monos) - min(monos)) if len(monos) >= 2 else (0.0 if monos else None)

        cpu_pcts = []
        for prev, curr in zip(raw_samples, raw_samples[1:]):
            a = (prev.get("targets") or {}).get(role)
            b = (curr.get("targets") or {}).get(role)
            if not isinstance(a, dict) or not isinstance(b, dict):
                continue
            pid = a.get("pid")
            if pid is None or pid != b.get("pid"):
                continue
            cpu_a = _num(a.get("cpu_s"))
            cpu_b = _num(b.get("cpu_s"))
            mono_a = _num(prev.get("mono"))
            mono_b = _num(curr.get("mono"))
            if None in (cpu_a, cpu_b, mono_a, mono_b):
                continue
            dt = mono_b - mono_a
            delta = cpu_b - cpu_a
            if dt <= 0 or delta < 0:
                continue
            cpu_pcts.append(delta / dt * 100.0)

        rss = [
            value
            for value in (_num(sample["targets"][role].get("rss_mib")) for sample in present)
            if value is not None
        ]
        gpu = {}
        for key in (
            "gpu_util_max_pct",
            "gpu_dedicated_mib",
            "gpu_shared_mib",
        ):
            values = [
                value
                for value in (_num(sample["targets"][role].get(key)) for sample in present)
                if value is not None
            ]
            gpu[key] = _stats(values)

        summaries[role] = {
            "sample_count": len(present),
            "observed_seconds": observed,
            "mean_cpu_pct_one_core": (sum(cpu_pcts) / len(cpu_pcts)) if cpu_pcts else None,
            "max_cpu_pct_one_core": max(cpu_pcts) if cpu_pcts else None,
            "mean_rss_mib": (sum(rss) / len(rss)) if rss else None,
            "peak_rss_mib": max(rss) if rss else None,
            "gpu_util_max_pct": gpu["gpu_util_max_pct"],
            "gpu_dedicated_mib": gpu["gpu_dedicated_mib"],
            "gpu_shared_mib": gpu["gpu_shared_mib"],
        }
    return summaries


def _percentile(sorted_values: list[float], q: float) -> float:
    index = max(0, math.ceil(q * len(sorted_values)) - 1)
    return sorted_values[index]


def _is_dropped(value: str) -> bool:
    text = (value or "").strip().lower()
    if text in ("1", "true", "yes"):
        return True
    number = _num_from_text(text)
    return number is not None and number != 0


def _num_from_text(text: str):
    if not text:
        return None
    try:
        value = float(text)
    except ValueError:
        return None
    return value if math.isfinite(value) else None


def parse_presentmon_csv(path: Path) -> dict | None:
    try:
        with open(path, "r", encoding="utf-8-sig", newline="") as handle:
            rows = list(csv.reader(handle))
    except (OSError, UnicodeDecodeError, csv.Error):
        return None
    if not rows:
        return None
    header = [name.strip().lower() for name in rows[0]]
    if "msbetweenpresents" not in header:
        return None
    ms_idx = header.index("msbetweenpresents")
    dropped_idx = header.index("dropped") if "dropped" in header else None

    frame_times = []
    dropped = 0
    for row in rows[1:]:
        if ms_idx >= len(row):
            continue
        value = _num_from_text(row[ms_idx].strip())
        if value is None:
            continue
        frame_times.append(value)
        if dropped_idx is not None and dropped_idx < len(row):
            if _is_dropped(row[dropped_idx]):
                dropped += 1
    if not frame_times:
        return None

    ordered = sorted(frame_times)
    return {
        "frames": len(frame_times),
        "mean_ms": sum(frame_times) / len(frame_times),
        "p50_ms": _percentile(ordered, 0.50),
        "p95_ms": _percentile(ordered, 0.95),
        "p99_ms": _percentile(ordered, 0.99),
        "max_ms": ordered[-1],
        "dropped": dropped,
    }


class SamplerHandle:
    def __init__(self, backend):
        self._backend = backend
        self._stopped = False
        self._samples: list[dict] = []

    def stop(self) -> list[dict]:
        if not self._stopped:
            self._samples = self._backend.stop()
            self._stopped = True
        return list(self._samples)


class _WindowsSampler:
    def __init__(self, targets: dict[str, int], interval: float):
        self._targets = dict(targets)
        self._samples: list[dict] = []
        self._stderr_lines: list[str] = []
        self._lock = threading.Lock()
        script = Path(__file__).with_name("sample_windows.ps1")
        command = [
            "powershell.exe",
            "-NoProfile",
            "-NonInteractive",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            str(script),
            "-TargetsJson",
            json.dumps(self._targets, separators=(",", ":")),
            "-IntervalMs",
            str(max(1, int(round(interval * 1000)))),
        ]
        self._process = subprocess.Popen(
            command,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            encoding="utf-8",
            errors="replace",
            bufsize=1,
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
        self._stdout_thread = threading.Thread(target=self._read_stdout, daemon=True)
        self._stderr_thread = threading.Thread(target=self._read_stderr, daemon=True)
        self._stdout_thread.start()
        self._stderr_thread.start()

    def _read_stdout(self) -> None:
        stream = self._process.stdout
        if stream is None:
            return
        try:
            for line in stream:
                line = line.strip()
                if not line:
                    continue
                try:
                    payload = json.loads(line)
                except json.JSONDecodeError:
                    continue
                if not isinstance(payload, dict):
                    continue
                sample = normalize_windows_sample(
                    payload, self._targets, time.monotonic()
                )
                with self._lock:
                    self._samples.append(sample)
        finally:
            try:
                stream.close()
            except OSError:
                pass

    def _read_stderr(self) -> None:
        stream = self._process.stderr
        if stream is None:
            return
        try:
            for line in stream:
                with self._lock:
                    self._stderr_lines.append(line)
        finally:
            try:
                stream.close()
            except OSError:
                pass

    def stop(self) -> list[dict]:
        process = self._process
        # The first Get-Counter call can take a few seconds to warm up.
        deadline = time.monotonic() + 2.0
        while process.poll() is None and time.monotonic() < deadline:
            with self._lock:
                if self._samples:
                    break
            time.sleep(0.05)
        if process.poll() is None:
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    pass
        for thread in (self._stdout_thread, self._stderr_thread):
            thread.join(timeout=5)
        for stream in (process.stdout, process.stderr):
            if stream is not None:
                try:
                    stream.close()
                except OSError:
                    pass
        with self._lock:
            return list(self._samples)


class _LinuxSampler:
    def __init__(self, targets: dict[str, int], interval: float):
        self._targets = dict(targets)
        self._interval = max(0.01, float(interval))
        self._samples: list[dict] = []
        self._lock = threading.Lock()
        self._stop_event = threading.Event()
        self._thread = threading.Thread(target=self._run, daemon=True)
        self._thread.start()

    def _run(self) -> None:
        ticks_per_second = os.sysconf("SC_CLK_TCK")
        page_mib = os.sysconf("SC_PAGE_SIZE") / 1024**2
        while not self._stop_event.is_set():
            mono = time.monotonic()
            wall_ms = int(time.time() * 1000)
            normalized = {}
            for role, pid in self._targets.items():
                entry = {"pid": pid, "cpu_s": None, "rss_mib": None}
                entry.update(_NULL_GPU)
                try:
                    stat = Path(f"/proc/{pid}/stat").read_text()
                    fields = stat.rsplit(")", 1)[1].split()
                    entry["cpu_s"] = (
                        int(fields[11]) + int(fields[12])
                    ) / ticks_per_second
                    entry["rss_mib"] = int(fields[21]) * page_mib
                except (OSError, IndexError, ValueError):
                    pass
                normalized[role] = entry
            sample = {
                "mono": mono,
                "wall_ms": wall_ms,
                "gpu_supported": False,
                "targets": normalized,
            }
            with self._lock:
                self._samples.append(sample)
            self._stop_event.wait(self._interval)

    def stop(self) -> list[dict]:
        self._stop_event.set()
        self._thread.join(timeout=5)
        with self._lock:
            return list(self._samples)


def start_sampler(
    targets: dict[str, int], interval: float = 0.5
) -> SamplerHandle:
    if interval <= 0:
        raise ValueError("interval must be positive")
    if sys.platform == "win32":
        return SamplerHandle(_WindowsSampler(targets, interval))
    if sys.platform == "linux":
        return SamplerHandle(_LinuxSampler(targets, interval))
    raise RuntimeError(f"unsupported platform: {sys.platform}")


def collect_environment(byond_dir: Path | None) -> dict:
    environment = {
        "os": platform.platform(),
        "python": sys.version,
        "gpu": None,
        "cpu": None,
        "byond_version": None,
    }
    if sys.platform != "win32":
        return environment
    script = (
        "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8\n"
        "$ErrorActionPreference = 'SilentlyContinue'\n"
        "$out = [ordered]@{ gpu = $null; cpu = $null; byond_version = $null }\n"
        "try {\n"
        "  $gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object { "
        "[ordered]@{ name = $_.Name; driver_version = $_.DriverVersion } })\n"
        "  if ($gpus.Count -gt 0) { $out.gpu = $gpus }\n"
        "} catch {}\n"
        "try {\n"
        "  $cpus = @(Get-CimInstance Win32_Processor | ForEach-Object { $_.Name } "
        "| Where-Object { $_ })\n"
        "  if ($cpus.Count -gt 0) { $out.cpu = ($cpus -join '; ') }\n"
        "} catch {}\n"
        "try {\n"
        "  if ($env:NEVADO_BYOND_DIR) {\n"
        "    $exe = Join-Path $env:NEVADO_BYOND_DIR 'byond.exe'\n"
        "    if (Test-Path -LiteralPath $exe) {\n"
        "      $ver = (Get-Item -LiteralPath $exe).VersionInfo.ProductVersion\n"
        "      if ($ver) { $out.byond_version = [string]$ver }\n"
        "    }\n"
        "  }\n"
        "} catch {}\n"
        "$out | ConvertTo-Json -Depth 5 -Compress\n"
    )
    env = os.environ.copy()
    if byond_dir is not None:
        env["NEVADO_BYOND_DIR"] = str(Path(byond_dir))
    try:
        result = subprocess.run(
            [
                "powershell.exe",
                "-NoProfile",
                "-NonInteractive",
                "-Command",
                script,
            ],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=15,
            env=env,
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
        )
        if result.returncode == 0 and result.stdout.strip():
            data = json.loads(result.stdout)
            if isinstance(data, dict):
                for key in ("gpu", "cpu", "byond_version"):
                    if data.get(key) is not None:
                        environment[key] = data[key]
    except (OSError, subprocess.SubprocessError, ValueError):
        pass
    return environment


def get_window_client_size(pid: int) -> list[int] | None:
    if sys.platform != "win32":
        return None
    import ctypes
    from ctypes import wintypes

    user32 = ctypes.WinDLL("user32", use_last_error=True)
    enum_proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
    user32.EnumWindows.argtypes = [enum_proc, wintypes.LPARAM]
    user32.EnumWindows.restype = wintypes.BOOL
    user32.IsWindowVisible.argtypes = [wintypes.HWND]
    user32.IsWindowVisible.restype = wintypes.BOOL
    user32.GetWindowThreadProcessId.argtypes = [
        wintypes.HWND,
        ctypes.POINTER(wintypes.DWORD),
    ]
    user32.GetWindowThreadProcessId.restype = wintypes.DWORD
    user32.GetClientRect.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.RECT)]
    user32.GetClientRect.restype = wintypes.BOOL

    found: list[list[int]] = []

    def callback(hwnd, _lparam):
        if not user32.IsWindowVisible(hwnd):
            return True
        owner = wintypes.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(owner))
        if owner.value != pid:
            return True
        rect = wintypes.RECT()
        if not user32.GetClientRect(hwnd, ctypes.byref(rect)):
            return True
        width = rect.right - rect.left
        height = rect.bottom - rect.top
        if width <= 0 or height <= 0:
            return True
        found.append([width, height])
        return False

    try:
        user32.EnumWindows(enum_proc(callback), 0)
    except OSError:
        return None
    return found[0] if found else None


def find_presentmon(explicit: str | None) -> Path | None:
    if explicit:
        path = Path(explicit)
        if not path.exists():
            raise FileNotFoundError(explicit)
        return path.resolve()
    found = shutil.which("presentmon") or shutil.which("PresentMon.exe")
    return Path(found).resolve() if found else None
