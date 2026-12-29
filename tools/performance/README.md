# Performance & GPU metrics stand

Reproducible CPU/RAM/GPU and frame-time measurements for Escape from Nevado.
The stand builds a throwaway performance copy of the game next to the source
(staging under `.codex-nevado-performance/`), compiles `performance.dme`, runs
DreamDaemon with a deterministic test room, samples processes while the scene
measures itself, and writes JSON/Markdown reports. Production game code is not
modified; the test scene hooks live only in `tools/performance/scenes.dm`, which
is appended to the staged `performance.dme`.

## Requirements

- Python 3.10+ with only the standard library (no extra packages); annotations use PEP 604 unions and built-in generics without `from __future__ import annotations`.
- A BYOND installation containing `DreamMaker`, `DreamDaemon` and `DreamSeeker`.
  Pass its `bin` directory with `--byond-bin PATH`, or have it on `PATH` /
  the standard install directories (`C:\Program Files (x86)\BYOND\bin`,
  `C:\Program Files\BYOND\bin`). On Windows the runner maps `DreamMaker` to
  `dm.exe` and `DreamDaemon` to `dd.exe` when those CLI binaries exist.
- Windows PowerShell for process and GPU monitoring (`sample_windows.ps1`).
- Optional: [PresentMon](https://github.com/GameTechDev/PresentMon) on `PATH` or
  via `--presentmon PATH` for frame-time statistics. Without it the run still
  succeeds and records `frame_times.available = false` with a reason.
- The TGUI bundle (`tgui/public/tgui.bundle.js`) must already be built in the
  working tree (run the normal project build if it is missing).

All commands are run from the repository root. Output goes to
`.codex-nevado-performance/<UTC timestamp>-<pid>/` (git-ignored).

## Commands

### Headless server benchmark (particles and effects)

No client is needed; only DreamDaemon runs and server CPU/RSS/GPU is sampled.

```powershell
python tools/performance/run.py --scene particles --variant current --repeats 3 --warmup 8 --seconds 30
python tools/performance/run.py --scene effects --variant current --repeats 3
python tools/performance/run.py --scene particles --variant both --clustered
```

- `--scene` selects one scene. Omit it to run both default server scenes
  (`particles`, `effects`).
- `--variant current` measures the working tree; `baseline` replaces the three
  effect source files with `--baseline-ref` (default commit `0b89f18e...` from
  `run.py`); `both` (default) builds and runs both, alternating order per
  repeat.
- `--clustered` concentrates particle impacts on four tiles (`particles` only).
- `--no-profile` skips the BYOND procedure profile.

### Render A/B with an automatically launched DreamSeeker

The `render` scene requires `--observe-port`. DreamDaemon prints
`Performance scene ready for a DreamSeeker client`; with `--client` the runner
then launches DreamSeeker on `byond://127.0.0.1:<port>`, waits for the scene to
warm up and measure, samples both server and client, and stops the client it
launched when done.

```powershell
# Default effects (filters, fov, parallax, particles)
python tools/performance/run.py --scene render --variant current --preset default --observe-port 7777 --client --repeats 1 --warmup 6 --seconds 12 --byond-bin "C:\Program Files (x86)\BYOND\bin"

# Clean baseline
python tools/performance/run.py --scene render --variant current --preset clean --observe-port 7778 --client --repeats 1 --warmup 6 --seconds 12 --byond-bin "C:\Program Files (x86)\BYOND\bin"
```

Keep the DreamSeeker window visible and unminimized during the measurement.
Window size affects GPU cost; the detected client area is recorded in
`client_window` (`width` x `height`) so runs can be compared.

### Comparing HUD changes

Use `--render-baseline` to restore the six HUD and vision source files listed
in `RENDER_BASELINE_FILES` instead of the particle and projectile files.
Choose the commit before the HUD changes. Both variants use the current
test scene. For example, to compare local edits against HEAD:

```powershell
python tools/performance/run.py --scene render --variant both --render-baseline --baseline-ref HEAD --preset idle --observe-port 7777 --client --repeats 3
```

For a separate functional check, run the current game with `--verify-render`.
Before warmup it checks chromatic activation, interrupted fade, removal,
blur radius reuse and cleanup on every controlled plane. Look for
`Render lifecycle checks passed` in the runtime log.

```powershell
python tools/performance/run.py --scene render --variant current --preset idle --verify-render --observe-port 7777 --client --repeats 1 --warmup 4 --seconds 6
```

### Custom render features

`--features` accepts a comma-separated list in any order and is mutually
exclusive with `--preset`. Unknown names fail before building.

```powershell
python tools/performance/run.py --scene render --variant current --features filters,particles --observe-port 7777 --client --repeats 1 --warmup 6 --seconds 12
```

If neither `--preset` nor `--features` is given, the render scene uses the
`default` preset. `--features ""` (or `--preset clean`) runs with no features.

### Presets and render features

Feature order is always `filters, idle, fov, parallax, particles, tgui`.

| Preset | Features |
| --- | --- |
| `clean` | none |
| `idle` | `idle`, `fov`, `parallax`, `particles` |
| `default` | `filters`, `fov`, `parallax`, `particles` |
| `all` | `filters`, `fov`, `parallax`, `particles`, `tgui` |

- `idle` forces the same AO and bloom as `filters` and leaves the HUD's
  processing plate untouched. Check the processing filter count in the server
  log. The `idle` and `filters` features are mutually exclusive. The `default`
  and `all` presets still force all four layers for historical comparisons.
- `filters` — adds the production ambient-occlusion filters AO/AO2/AO3/AO4 on
  the `game_world` plane master, bloom on `game_world_bloom`, and the chromatic
  layering passes (`black`, `red`, `green`, `blue`) on
  `rendering_plate/game_world_processing`. Without either `idle` or `filters` all of those
  filters are removed deterministically.
- `fov` — adds the synthetic FoV mask holder (shadow mask on
  `FIELD_OF_VISION_MASK_PLANE` plus alpha 89 visual shadow on
  `ABOVE_LIGHTING_PLANE`). It reproduces the render target/filter chain only;
  server object-permanence processing is intentionally not included.
- `parallax` — forces parallax to 5 layers with no throttling and renders the
  full-screen parallax behind the test room. Without it parallax is removed.
- `particles` — runs the same particle impact workload as the `particles`
  scene inside the observer view.
- `tgui` — opens the client preferences TGUI window (`prefs.ui_interact`) at
  scene start; the window stays open during measurement.

The observer uses `/datum/hud/ghost/performance`: view is forced to `15x15`
and film grain is disabled so measurements do not depend on saved client
preferences.

### Manual DreamSeeker and `--client-pid`

Without `--client` the runner starts the server in observe mode, prints the
`byond://127.0.0.1:<port>` address, and waits. Connect DreamSeeker manually
(e.g. `"C:\Program Files (x86)\BYOND\bin\DreamSeeker.exe" byond://127.0.0.1:7777`)
once the server log contains `Performance scene ready for a DreamSeeker client`.
That manual client is not sampled unless you pass its PID with `--client-pid`.
A `--client-pid` process is only observed: the runner samples it from server
startup but never kills it. `--client` and `--client-pid` are mutually
exclusive, and `--client-pid` also requires `--observe-port`.

With `--client-pid` the PID must already be known when the runner starts, so
the order is:

1. Start the DreamSeeker pager/process whose PID you will sample and note its
   PID (e.g. `Get-Process DreamSeeker`). Do not connect it yet.
2. Start the runner with `--client-pid <pid>`. It starts DreamDaemon and the
   sampler immediately; the target simply reports `null` until the process is
   visible.
3. Once the server log shows `Performance scene ready for a DreamSeeker client`,
   connect that DreamSeeker instance to `byond://127.0.0.1:<port>` (if the
   connection opens a different DreamSeeker process, its PID is the one to
   sample instead).

```powershell
# Without sampling the client: runner waits, you connect DreamSeeker manually
python tools/performance/run.py --scene render --variant current --preset default --observe-port 7777 --warmup 6 --seconds 12

# Sampling an already running DreamSeeker PID: start it first, then run
python tools/performance/run.py --scene render --variant current --preset default --observe-port 7777 --client-pid 12345 --warmup 6 --seconds 12
```

### PresentMon

Install PresentMon and either put it on `PATH` or pass `--presentmon PATH`:

```powershell
python tools/performance/run.py --scene render --variant current --preset default --observe-port 7777 --client --presentmon "C:\Tools\PresentMon\PresentMon.exe" --warmup 6 --seconds 12
```

PresentMon is started at the measurement-start marker for the client PID,
with `-timed <seconds+5> -terminate_after_timed`, and its CSV is parsed after
the scene ends. PresentMon may require administrator rights/ETW access; if it
cannot record frames the run still completes with `frame_times.available =
false` and a reason pointing at `presentmon.log`.

## Other options

- `--byond-bin PATH` — directory with BYOND binaries.
- `--sample-interval SECONDS` — resource sampling interval (default `0.5`).
- `--warmup N` / `--seconds N` — warmup and measurement in in-game seconds
  (defaults 8/30). The runner's argument validation requires `warmup >= 1` and
  `seconds >= 4`; the scene itself does not clamp the duration.
- `--repeats N` — independent server runs per scene/variant (default 3).
- `--timeout N` — wall-clock timeout per server run in seconds (default 240).
  Compilation has its own 600-second timeout.

## Output files

```
.codex-nevado-performance/<timestamp>-<pid>/
  results.json
  summary.md
  current/                      # or baseline/, or both
    compile.log
    <run>.log                   # DreamDaemon console log
    data/logs/<run>/
      runtime.log               # runtime + measurement markers
      scene-metrics.json        # per-run scene metrics
      scene-resource-samples.jsonl
      scene-profile.json        # BYOND procedure profile (unless --no-profile)
      client.log                # when --client is used
      presentmon.csv / presentmon.log   # when PresentMon is used
```

`results.json` contains:

- `source_commit`, `options`, `environment` (OS, Python, GPU names/driver, CPU,
  BYOND version when available), and `runs`.
- Each run includes scene metrics from `scene-metrics.json`:
  `scene`, `seed`, `fps`, `observers`, `wall_seconds`, `game_seconds`, `pulses`,
  `sites`, `pulse_interval_ds`, `particle_impacts`, `muzzle_flashes`,
  `laser_impacts`, `fixture_callbacks`, `peak_visible_holders`,
  `peak_impact_smoke`, `peak_visible_effects`, `peak_sparks`, and
  `subsystem_fires`; for `render` also `features` and `client_view`.
- `server_resources` (and `client_resources` when a client PID was sampled):
  - `samples` — relative path to `scene-resource-samples.jsonl` (samples
    clipped to the measurement window).
  - `sample_count`, `observed_seconds`.
  - `mean_cpu_pct_one_core`, `max_cpu_pct_one_core` — CPU time delta divided
    by wall time, expressed as percent of one CPU core (so 100% = one full
    core; multi-threaded processes can exceed 100%).
  - `mean_rss_mib`, `peak_rss_mib` — working set in MiB.
  - `gpu_util_max_pct`, `gpu_dedicated_mib`, `gpu_shared_mib` — each
    `{"mean": ..., "peak": ...}` or `null` when GPU counters are unavailable.
- `server_returncode` — DreamDaemon exit code. A nonzero code after metrics
  were written (known BYOND 516 teardown access violation `0xC0000005`) is
  recorded and warned about, not treated as a failed run.
- `client_window` — `{"width": ..., "height": ...}` client area when detectable.
- `frame_times` — `{"available": true, frames, mean_ms, p50_ms, p95_ms,
  p99_ms, max_ms, dropped}` or `{"available": false, "reason": ...}`.
- `resources_window_seconds` — wall seconds between measurement start/end
  markers used to clip samples.
- `variant`, `repeat`, and `profile` path when profiling is on.

Each line of `scene-resource-samples.jsonl` is one normalized sample:
`mono` (monotonic seconds), `wall_ms`, `gpu_supported`, and `targets` with
`server`/`client` entries containing `pid`, cumulative `cpu_s`, `rss_mib`,
`gpu_util_max_pct`, `gpu_util_by_engine_pct`, `gpu_dedicated_mib`,
`gpu_shared_mib`. In the PowerShell sampler, engine utilization percentages
are summed per engine type (`engtype_*`) for the PID and `max_pct` is the
maximum across engine types; dedicated/shared counters are summed per PID.

`summary.md` has one row per run with these columns:

| Column | Meaning |
| --- | --- |
| Variant | `current` or `baseline` |
| Scene | `particles`, `effects` or `render` |
| Features/Preset | render feature list (e.g. `filters,fov,parallax,particles`), the preset name when the resolved feature list is empty and a preset was given (e.g. `clean`), or `none` for an empty list from `--features ""`; `n/a` for non-render scenes |
| Repeat | repeat index |
| Server CPU mean/max % | server mean/max CPU as % of one core |
| Server RSS peak MiB | server peak working set |
| Client CPU mean/max % | client mean/max CPU as % of one core |
| Client RSS peak MiB | client peak working set |
| Client GPU util mean/peak % | client max-over-engines GPU utilization |
| GPU dedicated peak MiB | client peak dedicated GPU memory |
| Frame mean/p95 ms | PresentMon mean/p95 frame time (`n/a` if unavailable) |
| Dropped frames | PresentMon dropped frame count |
| Client window | detected client area `WxH` |

Missing values render as `n/a`, and the environment (GPU/CPU/BYOND/OS/Python)
is listed at the bottom.

## Metric limitations

- **Windows GPU counters are coarse.** `Get-Counter` samples at roughly one
  second, so a 0.5 s `--sample-interval` cannot produce faster GPU data. PDH
  reports per-engine utilization (already an engine-cycle maximum over its
  sampling interval), and the stand records the maximum engine value per
  sample. Every sample line contains both process fields (CPU/RSS) and GPU
  fields for each target; there is no separate GPU sample counter. The first
  PowerShell tick can be delayed while the counter sets warm up, so short
  measurement windows may yield fewer total samples (and early samples can
  show `0.0` or empty engine maps before counters warm up). For an idle or
  GPU-less PID the counters may also report `0.0` or empty engine maps; that is
  not an error. On non-Windows or when GPU counter sets are missing,
  `gpu_supported` is `false` and GPU fields are `null`.
- **Frame times need PresentMon.** Without PresentMon installed (or if it
  fails/needs elevated ETW permissions), `frame_times.available` is `false`
  with a reason. Frame times are derived from PresentMon's `msBetweenPresents`
  column (nearest-rank percentiles) and the `Dropped` column. The runner stops
  PresentMon with `TerminateProcess`, which can leave the final CSV row
  truncated; that row is ignored by the parser. PresentMon CLI flags have not
  been validated on this machine because PresentMon is not installed.
- **BYOND 516 shutdown.** On BYOND 516.1694 DreamDaemon can crash with
  `0xC0000005` (3221225477) while tearing down the world after metrics are
  written. The runner records `server_returncode` and prints a warning instead
  of failing a completed run.
- **Render scene normalization.** The observer is forced to a `15x15` view,
  film grain is disabled, and the performance HUD forces 5 parallax layers with
  no throttling. Window size still significantly affects GPU cost; compare runs
  with matching `client_window`, and keep the DreamSeeker window visible and
  not minimized (minimizing may pause rendering or drop frames).
- **Feature scope.** `fov` is a synthetic render-path holder and does not
  exercise server object-permanence processing. `tgui` opens the preferences
  window, adding TGUI rendering cost to that feature. `filters` reproduces the
  production AO/bloom/chromatic filter chain on the observer; the comparison
  is against the `clean` preset, which strips it.
- **Linux sampler runtime is unverified.** The `/proc` sampler path exists and
  returns CPU/RSS without GPU data, but it is not exercised by the Windows GPU
  setup. GPU metrics and `client_window` are Windows-only.
- **Staging/build.** Staging and compilation happen once per selected variant
  before the repeat loop, not per run: the working tree (tracked plus untracked
  non-ignored files) is copied into the output directory and `performance.dme`
  is compiled there with `DreamMaker` (up to 600 s). With `--variant baseline`
  the three effect source files in the staged copy are replaced from
  `--baseline-ref`; with `--variant both` the baseline stage starts as a copy
  of the current stage with those three files replaced. No git checkout is
  required; when both variants are selected they compile concurrently.

## Tests

```powershell
python -m unittest discover -s tools/performance -p "test_*.py" -v
```

Covers preset/feature resolution, Windows sample normalization, aggregation
(CPU deltas, PID reset, RSS, GPU stats), and PresentMon CSV parsing.
