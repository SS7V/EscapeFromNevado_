#!/usr/bin/env python3
"""Build and run the headless Nevado performance scenes using DreamMaker and DreamDaemon."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time
from urllib.parse import urlencode


ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / ".codex-nevado-performance"
BASELINE_REVISION = "0b89f18e77f9fc298fa5b833bcab940e33eac628"
BASELINE_FILES = (
    "code/game/objects/effects/effect_system/effect_system.dm",
    "code/modules/projectiles/projectile.dm",
    "modular_septic/code/modules/projectiles/guns/_gun.dm",
)
SCENES = ("particles", "effects")
ASSET_LITERAL = re.compile(r"'([^'\n]+\.(?:ogg|dmi|wav|png|jpg|mid))'", re.IGNORECASE)
MEASUREMENT_MARKER = "Performance scene measurement started:"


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
            alias.symlink_to(os.path.relpath(stage / original, alias.parent))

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


def build(stage):
    print(f"Building {stage.name}", flush=True)
    compile_log = stage / "compile.log"
    with compile_log.open("w") as log:
        result = subprocess.run(["DreamMaker", "performance.dme"], cwd=stage, stdout=log, stderr=subprocess.STDOUT)
    if result.returncode or not (stage / "performance.dmb").is_file():
        raise RuntimeError(f"DreamMaker failed for {stage.name}. See {compile_log}")


def wait_for_scene(process, logs, timeout):
    process_stat = Path(f"/proc/{process.pid}/stat")
    if not process_stat.is_file():
        return process.wait(timeout=timeout), []

    ticks_per_second = os.sysconf("SC_CLK_TCK")
    page_mib = os.sysconf("SC_PAGE_SIZE") / 1024**2
    runtime_log = logs / "runtime.log"
    metrics_file = logs / "scene-metrics.json"
    samples = []
    start = None
    deadline = time.monotonic() + timeout
    while process.poll() is None:
        now = time.monotonic()
        if now >= deadline:
            raise subprocess.TimeoutExpired(process.args, timeout)
        if start is None and runtime_log.is_file() and MEASUREMENT_MARKER in runtime_log.read_text(errors="replace"):
            start = now
        if start is not None and not metrics_file.exists():
            try:
                # The command name in /proc/PID/stat can contain spaces and parentheses.
                fields = process_stat.read_text().rsplit(")", 1)[1].split()
                if len(fields) >= 22:
                    samples.append({
                        "elapsed_s": now - start,
                        "cpu_s": (int(fields[11]) + int(fields[12])) / ticks_per_second,
                        "rss_mib": int(fields[21]) * page_mib,
                    })
            except FileNotFoundError:
                pass
        if metrics_file.exists():
            return process.wait(timeout=max(0, deadline - now)), samples
        time.sleep(min(0.25, deadline - now))
    return process.returncode, samples


def run_scene(stage, scene, repeat, args):
    run_name = f"{scene}-clustered-{repeat}" if args.clustered else f"{scene}-{repeat}"
    logs = stage / "data/logs" / run_name
    # An empty list selects the existing explicit station trait configuration path.
    station_traits = stage / "data/future_station_traits.json"
    station_traits.parent.mkdir(exist_ok=True)
    (station_traits.parent / "spritesheets").mkdir(exist_ok=True)
    (stage / "tmp").mkdir(exist_ok=True)
    station_traits.write_text("[]\n")
    params = urlencode({
        "log-directory": run_name,
        "scene": scene,
        "warmup": args.warmup,
        "seconds": args.seconds,
        "profile": int(not args.no_profile),
        "observe": int(args.observe_port is not None),
        "clustered": int(args.clustered),
    })
    server_log = stage / f"{run_name}.log"
    print(f"Running {stage.name}/{run_name}", flush=True)
    command = ["DreamDaemon", "performance.dmb"]
    if args.observe_port is not None:
        command.append(str(args.observe_port))
        print(f"Connect DreamSeeker to byond://127.0.0.1:{args.observe_port} once the scene is ready", flush=True)
    command += ["-invisible", "-trusted", "-map-threads", "1", "-params", params]
    with server_log.open("w") as log:
        process = subprocess.Popen(command, cwd=stage, stdout=log, stderr=subprocess.STDOUT)
        try:
            returncode, samples = wait_for_scene(process, logs, args.timeout)
        finally:
            if process.poll() is None:
                process.kill()
                process.wait()
    metrics_file = logs / "scene-metrics.json"
    if returncode or not metrics_file.is_file():
        raise RuntimeError(f"Benchmark failed. See {server_log} and {logs / 'runtime.log'}")
    runtime_log = logs / "runtime.log"
    _, marker, measured = runtime_log.read_text(errors="replace").partition(MEASUREMENT_MARKER)
    if not marker or "runtime error:" in measured:
        raise RuntimeError(f"Benchmark runtime error or missing measurement marker in {runtime_log}")
    metrics = json.loads(metrics_file.read_text())
    if len(samples) >= 2:
        resources = logs / "scene-server-samples.json"
        resources.write_text(json.dumps(samples, indent=2) + "\n")
        coverage = samples[-1]["elapsed_s"] - samples[0]["elapsed_s"]
        metrics["server_resources"] = {
            "samples": str(resources.relative_to(stage.parent)),
            "observed_seconds": coverage,
            "mean_cpu_pct_one_core": 100 * (samples[-1]["cpu_s"] - samples[0]["cpu_s"]) / coverage,
            "peak_rss_mib": max(sample["rss_mib"] for sample in samples),
        }
    if not args.no_profile:
        profile = logs / "scene-profile.json"
        if not json.loads(profile.read_text()):
            raise RuntimeError(f"Empty procedure profile in {profile}")
        metrics["profile"] = str(profile.relative_to(stage.parent))
    metrics.update(variant=stage.name, repeat=repeat)
    return metrics


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scene", choices=SCENES)
    parser.add_argument("--variant", choices=("baseline", "current", "both"), default="both")
    parser.add_argument("--baseline-ref", default=BASELINE_REVISION, help="Git revision for the comparison's effect sources")
    parser.add_argument("--clustered", action="store_true", help="concentrate particle impacts on four tiles")
    parser.add_argument("--warmup", type=int, default=8, help="warmup in game seconds (default: 8)")
    parser.add_argument("--seconds", type=int, default=30, help="measurement in game seconds (default: 30)")
    parser.add_argument("--repeats", type=int, default=3, help="independent servers per scene and variant (default: 3)")
    parser.add_argument("--timeout", type=int, default=240, help="wall-second timeout per server (default: 240)")
    parser.add_argument("--no-profile", action="store_true", help="disable procedure profiling")
    parser.add_argument("--observe-port", type=int, help="wait for a DreamSeeker spectator on this port before warming up")
    args = parser.parse_args()
    if args.clustered and args.scene != "particles":
        parser.error("--clustered requires --scene particles")
    if args.warmup < 1 or args.seconds < 4 or args.repeats < 1 or args.timeout < 1:
        parser.error("Require at least 1 warmup second, 4 measurement seconds, 1 repeat, and a positive timeout")
    if args.observe_port is not None and not 1024 <= args.observe_port <= 65535:
        parser.error("The DreamSeeker port must be between 1024 and 65535")
    for command in ("DreamMaker", "DreamDaemon"):
        if not shutil.which(command):
            parser.error(f"{command} is required on PATH")

    timestamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    output = OUTPUT / f"{timestamp}-{os.getpid()}"
    output.mkdir(parents=True)
    print(f"Results directory: {output}", flush=True)
    variants = ("baseline", "current") if args.variant == "both" else (args.variant,)
    manifest = {
        "source_commit": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        "options": vars(args),
        "runs": [],
    }
    stages = {variant: output / variant for variant in variants}
    stage_sources(stages[variants[-1]])
    if "baseline" in stages:
        if "current" in stages:
            shutil.copytree(stages["current"], stages["baseline"], symlinks=True)
        reference = subprocess.check_output(["git", "rev-parse", "--verify", args.baseline_ref + "^{commit}"], cwd=ROOT, text=True).strip()
        for path in BASELINE_FILES:
            original = subprocess.check_output(["git", "show", f"{reference}:{path}"], cwd=ROOT)
            (stages["baseline"] / path).write_bytes(original)
        manifest["baseline_revision"] = reference
        manifest["baseline_files"] = BASELINE_FILES
    with ThreadPoolExecutor(max_workers=len(stages)) as workers:
        list(workers.map(build, stages.values()))
    for repeat in range(1, args.repeats + 1):
        # Alternate the order so one variant does not always run on a warmer host.
        ordered = variants if repeat % 2 else tuple(reversed(variants))
        for scene in (args.scene,) if args.scene else SCENES:
            for variant in ordered:
                metrics = run_scene(stages[variant], scene, repeat, args)
                manifest["runs"].append(metrics)
                (output / "results.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(output / "results.json")


if __name__ == "__main__":
    main()
