import csv
import math
from pathlib import Path

RENDER_FEATURES = ("filters", "fov", "parallax", "particles", "tgui")
RENDER_PRESETS = {
    "clean": (),
    "default": ("filters", "fov", "parallax", "particles"),
    "all": RENDER_FEATURES,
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
