#!/usr/bin/env python3
"""Build and run the headless Nevado performance scenes using DreamMaker and DreamDaemon."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from itertools import product
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
from urllib.parse import urlencode

from sampler import (
    RENDER_PRESETS,
    WALL_PRESETS,
    aggregate_samples,
    collect_environment,
    find_presentmon,
    get_window_client_size,
    parse_presentmon_csv,
    resolve_render_features,
    start_sampler,
)


ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / ".codex-nevado-performance"
BASELINE_REVISION = "0b89f18e77f9fc298fa5b833bcab940e33eac628"
BASELINE_FILES = (
    "code/game/objects/effects/effect_system/effect_system.dm",
    "code/modules/projectiles/projectile.dm",
    "modular_septic/code/modules/projectiles/guns/_gun.dm",
)
RENDER_BASELINE_FILES = (
    "code/_onclick/hud/parallax.dm",
    "code/_onclick/hud/rendering/plane_master.dm",
    "code/modules/mob/status_procs.dm",
    "modular_septic/code/_onclick/hud/_hud.dm",
    "modular_septic/code/_onclick/hud/rendering/plane_masters.dm",
    "modular_septic/code/_onclick/hud/rendering/render_plates.dm",
)
SCENES = ("particles", "effects", "render")
DEFAULT_SCENES = ("particles", "effects")
ASSET_LITERAL = re.compile(r"'([^'\n]+\.(?:ogg|dmi|wav|png|jpg|mid))'", re.IGNORECASE)
MEASUREMENT_MARKER = "Performance scene measurement started:"
MEASUREMENT_END_MARKER = "Performance scene measurement ended:"
READY_MARKER = "Performance scene ready for a DreamSeeker client"
BYOND_COMMANDS = ("DreamMaker", "DreamDaemon", "DreamSeeker")
BUILD_TIMEOUT = 600


def byond_executable(byond_bin, command):
    directory = Path(byond_bin)
    if os.name == "nt":
        # On Windows the GUI binaries are DreamMaker/DreamDaemon; dm/dd are their CLI counterparts.
        cli_names = {"DreamMaker": "dm.exe", "DreamDaemon": "dd.exe"}
        cli = cli_names.get(command)
        if cli and (directory / cli).is_file():
            return directory / cli
        return directory / f"{command}.exe"
    return directory / command


def _has_byond_bin(directory):
    return directory is not None and all(
        byond_executable(directory, command).is_file() for command in BYOND_COMMANDS
    )


def resolve_byond_bin(explicit):
    if explicit:
        directory = Path(explicit)
        if _has_byond_bin(directory):
            return directory.resolve()
        raise RuntimeError(
            "BYOND binaries (DreamMaker, DreamDaemon, DreamSeeker) not found in "
            f"{directory}"
        )
    checked = ["PATH"]
    found = [
        shutil.which(byond_executable(".", command).name)
        for command in BYOND_COMMANDS
    ]
    for location in (Path(path).parent for path in found if path):
        if _has_byond_bin(location):
            return location.resolve()
    for directory in (
        Path(r"C:\Program Files (x86)\BYOND\bin"),
        Path(r"C:\Program Files\BYOND\bin"),
    ):
        checked.append(str(directory))
        if _has_byond_bin(directory):
            return directory.resolve()
    raise RuntimeError(
        "BYOND binaries (DreamMaker, DreamDaemon, DreamSeeker) not found. "
        f"Checked: {', '.join(checked)}"
    )


def stage_sources(stage):
    names = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=ROOT
    ).split(b"\0")
    files = {Path(os.fsdecode(name)) for name in names if name}
    files.update(path.relative_to(ROOT) for path in (ROOT / "tgui/public").glob("*.bundle.*"))
    files = sorted(path for path in files if (ROOT / path).is_file())
    asset_paths = {path.as_posix().lower(): path for path in files}
    references = set()
    for path in files:
        destination = stage / path
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / path, destination)
        if path.suffix == ".dm":
            references.update(ASSET_LITERAL.findall(destination.read_text(errors="replace")))

    # Several pre-existing asset references use different case from the Git path.
    for reference in sorted(references):
        original = asset_paths.get(reference.lower())
        alias = stage / reference
        if original and not alias.exists():
            alias.parent.mkdir(parents=True, exist_ok=True)
            try:
                alias.symlink_to(os.path.relpath(stage / original, alias.parent))
            except OSError:
                shutil.copyfile(ROOT / original, alias)

    # Linux needs the generated TGUI bundle files present at compile time.
    if not (stage / "tgui/public/tgui.bundle.js").is_file():
        raise RuntimeError("Build the TGUI bundles first with tools/build/build tgui")
    project = (stage / "tgstation.dme").read_text()
    # Keep one compiled CentCom z-level for mapping, with none of the regular map's atoms.
    (stage / "_maps/_basemap.dm").write_text('#include "performance-bootstrap.dmm"\n')
    shutil.copyfile(stage / "tools/performance/bootstrap.dmm", stage / "_maps/performance-bootstrap.dmm")
    (stage / "performance.dme").write_text(
        '#define CBT\n#define FORCE_MAP "performance"\n'
        + project
        + '\n#include "tools/performance/scenes.dm"\n'
    )
    shutil.copyfile(stage / "tools/performance/room.json", stage / "_maps/performance.json")
    shutil.copyfile(stage / "tools/performance/room.dmm", stage / "_maps/performance.dmm")


def build(stage, byond_bin):
    print(f"Building {stage.name}", flush=True)
    compile_log = stage / "compile.log"
    try:
        with compile_log.open("w") as log:
            result = subprocess.run(
                [str(byond_executable(byond_bin, "DreamMaker")), "performance.dme"],
                cwd=stage,
                stdout=log,
                stderr=subprocess.STDOUT,
                timeout=BUILD_TIMEOUT,
            )
    except subprocess.TimeoutExpired as exc:
        raise RuntimeError(
            f"DreamMaker timed out after {BUILD_TIMEOUT}s for {stage.name}. See {compile_log}"
        ) from exc
    if result.returncode or not (stage / "performance.dmb").is_file():
        raise RuntimeError(f"DreamMaker failed for {stage.name}. See {compile_log}")


def stop_process(process, timeout=5):
    if process is None or process.poll() is not None:
        return
    process.terminate()
    try:
        process.wait(timeout=timeout)
    except subprocess.TimeoutExpired:
        process.kill()
        try:
            process.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            pass


def wait_for_ready(process, server_log, runtime_log, timeout, deadline=None):
    if deadline is None:
        deadline = time.monotonic() + timeout
    while True:
        for path in (server_log, runtime_log):
            if path.is_file() and READY_MARKER in path.read_text(errors="replace"):
                return
        if process.poll() is not None:
            raise RuntimeError(
                f"Server exited before ready marker. See {server_log} and {runtime_log}"
            )
        if time.monotonic() >= deadline:
            raise subprocess.TimeoutExpired(process.args, timeout)
        time.sleep(0.2)


def monitor_scene(
    process,
    logs,
    timeout,
    client_process=None,
    client_log=None,
    on_marker=None,
    on_end=None,
    deadline=None,
    windows=None,
):
    runtime_log = logs / "runtime.log"
    metrics_file = logs / "scene-metrics.json"
    if deadline is None:
        deadline = time.monotonic() + timeout
    start_mono = None
    end_mono = None
    while True:
        now = time.monotonic()
        metrics_ready = metrics_file.exists()
        if end_mono is None and runtime_log.is_file():
            log_text = runtime_log.read_text(errors="replace")
            _, started, measured = log_text.partition(MEASUREMENT_MARKER)
            if windows is not None:
                for phase in WALL_PRESETS:
                    for marker in (MEASUREMENT_MARKER, MEASUREMENT_END_MARKER):
                        if f"{marker} {phase}" in log_text:
                            windows.setdefault((phase, marker), now)
            if started and start_mono is None:
                start_mono = now
                if on_marker is not None and MEASUREMENT_END_MARKER not in measured:
                    on_marker()
            end_marker = MEASUREMENT_END_MARKER if windows is None else MEASUREMENT_END_MARKER + " minimal"
            if started and end_marker in measured:
                end_mono = now
                if on_end is not None:
                    on_end()
        if metrics_ready:
            if end_mono is None or end_mono <= start_mono:
                raise RuntimeError(f"Missing or unresolved measurement window in {runtime_log}")
            try:
                process.wait(timeout=max(0.0, deadline - time.monotonic()))
            except subprocess.TimeoutExpired:
                print(
                    "Warning: server did not exit after writing metrics; "
                    "collecting results and stopping it.",
                    file=sys.stderr,
                    flush=True,
                )
                return start_mono, end_mono, None
            return start_mono, end_mono, process.returncode
        if process.poll() is not None:
            if metrics_file.exists():
                continue
            raise RuntimeError(
                f"Server exited before metrics. See {runtime_log} and {metrics_file}"
            )
        if end_mono is None and client_process is not None and client_process.poll() is not None:
            if metrics_file.exists():
                continue
            raise RuntimeError(f"Client exited before metrics. See {client_log}")
        if now >= deadline:
            raise subprocess.TimeoutExpired(process.args, timeout)
        time.sleep(0.05 if start_mono is not None and end_mono is None else 0.2)


def run_scene(stage, scene, repeat, args, byond_bin, presentmon):
    sweep = getattr(args, "wall_sweep", False)
    windows = {} if sweep else None
    run_name = f"{scene}-clustered-{repeat}" if args.clustered else f"{scene}-{repeat}"
    if scene == "render" and args.preset in WALL_PRESETS:
        run_name = f"render-{args.preset}-{repeat}"
    if sweep:
        run_name = f"render-sweep-{repeat}"
    logs = stage / "data/logs" / run_name
    logs.mkdir(parents=True, exist_ok=True)
    # An empty list selects the existing explicit station trait configuration path.
    station_traits = stage / "data/future_station_traits.json"
    station_traits.parent.mkdir(exist_ok=True)
    (station_traits.parent / "spritesheets").mkdir(exist_ok=True)
    (stage / "tmp").mkdir(exist_ok=True)
    station_traits.write_text("[]\n")
    params = {
        "log-directory": run_name,
        "scene": scene,
        "warmup": args.warmup,
        "seconds": args.seconds,
        "profile": int(not args.no_profile),
        "observe": int(args.observe_port is not None),
        "clustered": int(args.clustered),
    }
    if scene == "render":
        params["verify-render"] = int(args.verify_render)
        params["features"] = ",".join(resolve_render_features(args.preset, args.features))
        if sweep:
            params.update(features="corridor", sweep=1)
    server_log = stage / f"{run_name}.log"
    runtime_log = logs / "runtime.log"
    metrics_file = logs / "scene-metrics.json"
    client_log = logs / "client.log"
    sampler_log = logs / "sampler.log"
    presentmon_log = logs / "presentmon.log"
    presentmon_csv = logs / "presentmon.csv"
    print(f"Running {stage.name}/{run_name}", flush=True)
    command = [str(byond_executable(byond_bin, "DreamDaemon")), "performance.dmb"]
    if args.observe_port is not None:
        command.append(str(args.observe_port))
        if not args.client:
            print(f"Connect DreamSeeker to byond://127.0.0.1:{args.observe_port} once the scene is ready", flush=True)
    command += ["-invisible", "-close", "-trusted"]
    if Path(command[0]).name.lower() == "dreamdaemon.exe":
        # Windows 514 ships the GUI daemon only. Read readiness from runtime.log.
        command.append("-logself")
    else:
        command += ["-map-threads", "1"]
    command += ["-params", urlencode(params)]

    process = None
    client_process = None
    presentmon_process = None
    sampler = None
    samples = []
    sampler_error = None
    start_mono = None
    end_mono = None
    server_returncode = None
    client_pid = args.client_pid
    client_window = None
    frame_times = {"available": False, "reason": "PresentMon was not started"}

    def launch_presentmon():
        nonlocal presentmon_process
        try:
            with presentmon_log.open("w") as log:
                presentmon_process = subprocess.Popen(
                    [
                        str(presentmon),
                        "-process_id",
                        str(client_pid),
                        "-output_file",
                        str(presentmon_csv),
                    ],
                    cwd=stage,
                    stdout=log,
                    stderr=subprocess.STDOUT,
                )
        except OSError as exc:
            frame_times.clear()
            frame_times.update(available=False, reason=f"PresentMon failed to start: {exc}")

    try:
        with server_log.open("w") as log:
            process = subprocess.Popen(command, cwd=stage, stdout=log, stderr=subprocess.STDOUT)
        deadline = time.monotonic() + args.timeout
        if args.client:
            wait_for_ready(process, server_log, runtime_log, args.timeout, deadline)
            try:
                with client_log.open("w") as log:
                    client_process = subprocess.Popen(
                        [
                            str(byond_executable(byond_bin, "DreamSeeker")),
                            f"byond://127.0.0.1:{args.observe_port}",
                        ],
                        cwd=stage,
                        stdout=log,
                        stderr=subprocess.STDOUT,
                    )
            except OSError as exc:
                raise RuntimeError(
                    f"Failed to launch DreamSeeker. See {client_log} and {server_log}: {exc}"
                ) from exc
            client_pid = client_process.pid
        if client_pid is None:
            frame_times["reason"] = "no client process sampled"
        elif presentmon is None:
            frame_times["reason"] = "PresentMon not found"
        targets = {"server": process.pid}
        if client_pid is not None:
            targets["client"] = client_pid
        try:
            sampler = start_sampler(targets, args.sample_interval)
        except Exception as exc:
            sampler_log.write_text(str(exc), encoding="utf-8")
            raise RuntimeError(f"Failed to start resource sampler. See {sampler_log}: {exc}") from exc
        on_marker = (
            launch_presentmon
            if presentmon is not None and client_pid is not None
            else None
        )
        start_mono, end_mono, server_returncode = monitor_scene(
            process, logs, args.timeout, client_process, client_log,
            on_marker=on_marker, on_end=lambda: stop_process(presentmon_process), deadline=deadline, windows=windows,
        )
        if presentmon_process is not None:
            parsed = parse_presentmon_csv(presentmon_csv)
            if parsed is None:
                frame_times.clear()
                frame_times.update(
                    available=False,
                    reason=f"PresentMon produced no frame data; see {presentmon_log}",
                )
            else:
                frame_times.clear()
                frame_times.update({"available": True, **parsed})
        if client_pid is not None:
            size = get_window_client_size(client_pid)
            if size is not None:
                client_window = {"width": int(size[0]), "height": int(size[1])}
    finally:
        stop_process(presentmon_process)
        if sampler is not None:
            try:
                samples = sampler.stop()
            except Exception as exc:
                sampler_error = exc
        stop_process(client_process)
        if process is not None and process.poll() is None:
            process.kill()
            process.wait()
        if sampler_error is not None:
            sampler_log.write_text(str(sampler_error), encoding="utf-8")
    if sampler_error is not None:
        raise RuntimeError(f"Resource sampler failed. See {sampler_log}: {sampler_error}") from sampler_error
    # BYOND 516 on Windows can exit nonzero while tearing down the world after writing metrics.
    if not metrics_file.is_file():
        raise RuntimeError(f"Benchmark failed. See {server_log} and {runtime_log}")
    if server_returncode not in (0, None):
        print(
            f"Warning: server exited with code {server_returncode}. "
            f"See {server_log} and {runtime_log}",
            file=sys.stderr,
            flush=True,
        )
    startup, marker, measured = runtime_log.read_text(errors="replace").partition(MEASUREMENT_MARKER)
    if args.verify_render and ("Render lifecycle checks passed" not in startup or "runtime error:" in startup):
        raise RuntimeError(f"Render lifecycle verification failed. See {runtime_log}")
    if not marker or "runtime error:" in measured:
        raise RuntimeError(f"Benchmark runtime error or missing measurement marker in {runtime_log}")
    metrics = json.loads(metrics_file.read_text())
    if scene == "render" and args.preset in WALL_PRESETS:
        validate_wall_run(metrics, args.preset)
        metrics["preset"] = args.preset
    clipped = [
        sample
        for sample in samples
        if start_mono is not None
        and end_mono is not None
        and isinstance(sample.get("mono"), (int, float))
        and start_mono <= sample["mono"] <= end_mono
    ]
    samples_path = logs / "scene-resource-samples.jsonl"
    samples_path.write_text(
        "".join(json.dumps(sample, separators=(",", ":")) + "\n" for sample in clipped)
    )
    relative_samples = str(samples_path.relative_to(stage.parent))
    if sweep:
        return summarize_sweep(metrics, windows, clipped, targets, relative_samples, client_window,
                               server_returncode, stage.name, repeat)
    summaries = aggregate_samples(clipped, ("server", "client"))
    for role, pid in targets.items():
        if summaries[role]["mean_cpu_pct_one_core"] is None:
            reason = f"No usable CPU sample pair for {role} PID {pid} in the measurement window"
            sampler_log.write_text(reason, encoding="utf-8")
            raise RuntimeError(f"{reason}. See {samples_path}")
    metrics["server_resources"] = {"samples": relative_samples, **summaries["server"]}
    if client_pid is not None:
        metrics["client_resources"] = {"samples": relative_samples, **summaries["client"]}
    metrics["server_returncode"] = server_returncode
    metrics["client_window"] = client_window
    metrics["frame_times"] = frame_times
    metrics["resources_window_seconds"] = (
        (end_mono - start_mono) if start_mono is not None and end_mono is not None else None
    )
    if not args.no_profile:
        profile = logs / "scene-profile.json"
        if not json.loads(profile.read_text()):
            raise RuntimeError(f"Empty procedure profile in {profile}")
        metrics["profile"] = str(profile.relative_to(stage.parent))
    metrics.update(variant=stage.name, repeat=repeat)
    return metrics


def _fmt_number(value, digits=1):
    if value is None or isinstance(value, bool) or not isinstance(value, (int, float)):
        return "n/a"
    return f"{value:.{digits}f}"


def _fmt_pair(mean, peak, digits=1):
    if mean is None and peak is None:
        return "n/a"
    return f"{_fmt_number(mean, digits)}/{_fmt_number(peak, digits)}"


def _fmt_gpu_pair(resources, key, digits=1):
    value = resources.get(key) if isinstance(resources, dict) else None
    if not isinstance(value, dict):
        return "n/a"
    return _fmt_pair(value.get("mean"), value.get("peak"), digits)


def _fmt_gpu_peak(resources, key, digits=1):
    value = resources.get(key) if isinstance(resources, dict) else None
    if not isinstance(value, dict):
        return "n/a"
    return _fmt_number(value.get("peak"), digits)


def _features_label(run, options):
    features = run.get("features")
    if isinstance(features, list):
        if features:
            return ",".join(str(name) for name in features)
        if options.get("preset"):
            return str(options["preset"])
        if options.get("features") is not None:
            return str(options["features"]) or "none"
        return "clean" if run.get("scene") == "render" else "n/a"
    if run.get("scene") == "render":
        if options.get("features"):
            return str(options["features"])
        return str(options.get("preset") or "default")
    return "n/a"


def _window_label(window):
    if isinstance(window, dict):
        width, height = window.get("width"), window.get("height")
    elif isinstance(window, (list, tuple)) and len(window) >= 2:
        width, height = window[0], window[1]
    else:
        return "n/a"
    if width is None or height is None:
        return "n/a"
    return f"{int(width)}x{int(height)}"


def _environment_line(environment):
    gpus = environment.get("gpu")
    if isinstance(gpus, list):
        gpu_text = "; ".join(
            f"{item.get('name') or 'n/a'} (driver {item.get('driver_version') or 'n/a'})"
            for item in gpus
            if isinstance(item, dict)
        ) or "n/a"
    elif isinstance(gpus, dict):
        gpu_text = f"{gpus.get('name') or 'n/a'} (driver {gpus.get('driver_version') or 'n/a'})"
    else:
        gpu_text = "n/a"
    return (
        f"Environment: GPU: {gpu_text}; CPU: {environment.get('cpu') or 'n/a'}; "
        f"BYOND: {environment.get('byond_version') or 'n/a'}; "
        f"OS: {environment.get('os') or 'n/a'}; Python: {environment.get('python') or 'n/a'}"
    )


def write_summary(output, manifest):
    options = manifest.get("options") or {}
    headers = (
        "Variant",
        "Scene",
        "Features/Preset",
        "Shadow planes/filters",
        "All plane filters",
        "Server exit",
        "Repeat",
        "Server CPU mean/max %",
        "Server RSS peak MiB",
        "Client CPU mean/max %",
        "Client RSS peak MiB",
        "Client GPU util mean/peak %",
        "GPU dedicated peak MiB",
        "Frame mean/p95 ms",
        "Dropped frames",
        "Client window",
    )
    lines = [
        "# Performance summary",
        "",
        f"Source commit: `{manifest.get('source_commit', '')}`",
        "",
        "| " + " | ".join(headers) + " |",
        "| " + " | ".join("---" for _ in headers) + " |",
    ]
    for run in manifest.get("runs") or []:
        server = run.get("server_resources") or {}
        client = run.get("client_resources") or {}
        counts = run.get("render_counts") or {}
        frames = run.get("frame_times") or {}
        if frames.get("available"):
            frame_text = _fmt_pair(frames.get("mean_ms"), frames.get("p95_ms"))
            dropped_text = (
                str(frames.get("dropped"))
                if frames.get("dropped") is not None
                else "n/a"
            )
        else:
            frame_text = "n/a"
            dropped_text = "n/a"
        row = (
            str(run.get("variant", "n/a")),
            str(run.get("scene", "n/a")),
            _features_label(run, options),
            f"{counts['shadow_planes']}/{counts['shadow_filters']}" if counts else "n/a",
            str(counts.get("filters", "n/a")),
            str(run.get("server_returncode", "n/a")),
            str(run.get("repeat", "n/a")),
            _fmt_pair(
                server.get("mean_cpu_pct_one_core"),
                server.get("max_cpu_pct_one_core"),
            ),
            _fmt_number(server.get("peak_rss_mib")),
            _fmt_pair(
                client.get("mean_cpu_pct_one_core"),
                client.get("max_cpu_pct_one_core"),
            ),
            _fmt_number(client.get("peak_rss_mib")),
            _fmt_gpu_pair(client, "gpu_util_max_pct"),
            _fmt_gpu_peak(client, "gpu_dedicated_mib"),
            frame_text,
            dropped_text,
            _window_label(run.get("client_window")),
        )
        lines.append("| " + " | ".join(row) + " |")
    lines += ["", _environment_line(manifest.get("environment") or {})]
    (output / "summary.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def summarize_sweep(phases, windows, samples, targets, path, window, returncode, variant, repeat):
    if set(phases) != set(WALL_PRESETS):
        raise RuntimeError("Missing or unexpected sweep phases")
    runs = []
    for preset, metrics in phases.items():
        validate_wall_run(metrics, preset)
        start = windows[preset, MEASUREMENT_MARKER]
        end = windows[preset, MEASUREMENT_END_MARKER]
        selected = [s for s in samples if start <= s["mono"] <= end]
        summaries = aggregate_samples(selected, tuple(targets))
        for role in targets:
            if summaries[role]["mean_cpu_pct_one_core"] is None:
                raise RuntimeError(f"No usable CPU sample pair for {role} in {preset}. See {path}")
            metrics[role + "_resources"] = dict(summaries[role], samples=path)
        metrics.update(preset=preset, variant=variant, repeat=repeat, server_returncode=returncode,
                       client_window=window, resources_window_seconds=end-start, sample_count=len(selected),
                       sample_start_mono=start, sample_end_mono=end,
                       frame_times=dict(available=False, reason="Use independent runs for PresentMon"))
        runs.append(metrics)
    return runs


def validate_wall_run(metrics, preset):
    features = resolve_render_features(preset)
    if metrics["features"] != features or metrics["wall_masks"] != 22 or metrics["client_view"] != "15x15":
        raise RuntimeError("Unexpected wall scene, mask count or view")
    counts = metrics["render_counts"]
    expected = (11, 33)
    if preset in ("minimal", "unshaded"):
        expected = (0, 0)
    elif preset == "short":
        expected = (9, 23)
    if (counts["shadow_planes"], counts["shadow_filters"]) != expected:
        raise RuntimeError(f"Unexpected shadow chain: {counts}")
    if preset == "minimal" and counts["filters"]:
        raise RuntimeError("Minimal HUD retained filters")
    pulses = metrics["pulses"]
    if not pulses or metrics["camera_steps"] != (pulses if "camera" in features else 0):
        raise RuntimeError("Unexpected camera workload")
    shots = pulses * 8 if "shots" in features else 0
    if metrics["muzzle_flashes"] != shots or metrics["laser_impacts"] != shots:
        raise RuntimeError("Unexpected shot workload")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scene", choices=SCENES)
    parser.add_argument("--variant", choices=("baseline", "current", "both"), default="both")
    parser.add_argument("--baseline-ref", default=BASELINE_REVISION, help="Git revision for the comparison's effect sources")
    parser.add_argument("--clustered", action="store_true", help="concentrate particle impacts on four tiles")
    parser.add_argument("--warmup", type=int, default=8, help="warmup in game seconds (default: 8)")
    parser.add_argument("--seconds", type=int, default=30, help="measurement in game seconds (default: 30)")
    parser.add_argument("--repeats", type=int, default=3, help="independent servers per scene and variant (default: 3)")
    parser.add_argument("--timeout", type=int, help="wall-second timeout per server (default: 240 plus extra sweep phases)")
    parser.add_argument("--no-profile", action="store_true", help="disable procedure profiling")
    parser.add_argument("--observe-port", type=int, help="wait for a DreamSeeker spectator on this port before warming up")
    parser.add_argument("--byond-bin", help="directory containing DreamMaker, DreamDaemon and DreamSeeker")
    parser.add_argument("--client", action="store_true", help="launch DreamSeeker automatically after the scene is ready")
    parser.add_argument("--client-pid", type=int, help="PID of an already running DreamSeeker client to sample")
    parser.add_argument("--preset", choices=tuple(RENDER_PRESETS), help="render scene feature preset")
    parser.add_argument("--wall-suite", action="store_true", help="run all corridor presets in one build")
    parser.add_argument("--wall-sweep", action="store_true", help="share a client between corridor presets")
    parser.add_argument("--verify-render", action="store_true", help="check the idle HUD filter lifecycle before warmup")
    parser.add_argument("--render-baseline", action="store_true", help="restore HUD sources instead of effect sources for the baseline")
    parser.add_argument("--features", help="comma-separated render scene features")
    parser.add_argument("--sample-interval", type=float, default=0.5, help="resource sampling interval in seconds (default: 0.5)")
    parser.add_argument("--presentmon", help="path to the PresentMon executable (default: search PATH)")
    args = parser.parse_args()
    if args.timeout is None:
        args.timeout = 240
        if args.wall_sweep:
            args.timeout += (len(WALL_PRESETS) - 1) * (args.warmup + args.seconds)
    if (args.wall_suite or args.wall_sweep) and (args.scene != "render" or args.preset is not None or args.features is not None):
        parser.error("wall comparisons require --scene render without --preset or --features")
    if args.wall_sweep:
        if args.wall_suite or args.presentmon:
            parser.error("--wall-sweep cannot be combined with --wall-suite or --presentmon")
        args.no_profile = True
    if args.verify_render and (args.scene != "render" or args.preset != "idle" or args.variant != "current"):
        parser.error("--verify-render requires --scene render --preset idle --variant current")
    if args.render_baseline and (args.scene != "render" or args.variant == "current"):
        parser.error("--render-baseline requires --scene render and a baseline variant")
    if args.clustered and args.scene != "particles":
        parser.error("--clustered requires --scene particles")
    if args.warmup < 1 or args.seconds < 4 or args.repeats < 1 or args.timeout < 1:
        parser.error("Require at least 1 warmup second, 4 measurement seconds, 1 repeat, and a positive timeout")
    if args.observe_port is not None and not 1024 <= args.observe_port <= 65535:
        parser.error("The DreamSeeker port must be between 1024 and 65535")
    if args.scene == "render" and args.observe_port is None:
        parser.error("--scene render requires --observe-port")
    if args.client and args.observe_port is None:
        parser.error("--client requires --observe-port")
    if args.client_pid is not None:
        if args.observe_port is None:
            parser.error("--client-pid requires --observe-port")
        if args.client:
            parser.error("--client-pid conflicts with --client")
        if args.client_pid <= 0:
            parser.error("--client-pid must be a positive integer")
    if args.preset is not None and args.features is not None:
        parser.error("--preset and --features are mutually exclusive")
    if (args.preset is not None or args.features is not None) and args.scene != "render":
        parser.error("--preset and --features require --scene render")
    if not (args.sample_interval > 0):
        parser.error("--sample-interval must be positive")
    if args.scene == "render":
        try:
            resolve_render_features(args.preset, args.features)
        except ValueError as exc:
            parser.error(str(exc))
    try:
        byond_bin = resolve_byond_bin(args.byond_bin)
    except RuntimeError as exc:
        parser.error(str(exc))
    try:
        presentmon = None if args.wall_sweep else find_presentmon(args.presentmon)
    except FileNotFoundError as exc:
        parser.error(f"PresentMon not found: {exc}")

    timestamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    output = OUTPUT / f"{timestamp}-{os.getpid()}"
    output.mkdir(parents=True)
    print(f"Results directory: {output}", flush=True)
    variants = ("baseline", "current") if args.variant == "both" else (args.variant,)
    manifest = {
        "source_commit": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        "options": vars(args),
        "environment": collect_environment(byond_bin),
        "runs": [],
    }
    stages = {variant: output / variant for variant in variants}
    stage_sources(stages[variants[-1]])
    if "baseline" in stages:
        if "current" in stages:
            shutil.copytree(stages["current"], stages["baseline"], symlinks=True)
        reference = subprocess.check_output(["git", "rev-parse", "--verify", args.baseline_ref + "^{commit}"], cwd=ROOT, text=True).strip()
        baseline_files = RENDER_BASELINE_FILES if args.render_baseline else BASELINE_FILES
        for path in baseline_files:
            original = subprocess.check_output(["git", "show", f"{reference}:{path}"], cwd=ROOT)
            (stages["baseline"] / path).write_bytes(original)
        manifest["baseline_revision"] = reference
        manifest["baseline_files"] = baseline_files
    with ThreadPoolExecutor(max_workers=len(stages)) as workers:
        list(workers.map(lambda stage: build(stage, byond_bin), stages.values()))
    for repeat in range(1, args.repeats + 1):
        # Alternate the order so one variant does not always run on a warmer host.
        ordered = variants if repeat % 2 else tuple(reversed(variants))
        for scene in (args.scene,) if args.scene else DEFAULT_SCENES:
            presets = list(WALL_PRESETS) if args.wall_suite else [args.preset]
            if repeat % 2 == 0:
                presets.reverse()
            for preset, variant in product(presets, ordered):
                settings = argparse.Namespace(**vars(args))
                settings.preset = preset
                try:
                    metrics = run_scene(stages[variant], scene, repeat, settings, byond_bin, presentmon)
                except subprocess.TimeoutExpired as exc:
                    raise RuntimeError(
                        f"Benchmark timed out after {exc.timeout}s. See {output} logs"
                    ) from exc
                manifest["runs"].extend(metrics if args.wall_sweep else [metrics])
                (output / "results.json").write_text(json.dumps(manifest, indent=2) + "\n")
                write_summary(output, manifest)
    print(output / "results.json")


if __name__ == "__main__":
    main()
