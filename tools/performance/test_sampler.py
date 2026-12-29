import os
import tempfile
import unittest
from pathlib import Path

from sampler import (
    aggregate_samples,
    find_presentmon,
    normalize_windows_sample,
    parse_presentmon_csv,
    resolve_render_features,
)


class ResolveRenderFeaturesTests(unittest.TestCase):
    def test_presets(self):
        self.assertEqual(resolve_render_features("clean", None), [])
        self.assertEqual(
            resolve_render_features("default", None),
            ["filters", "fov", "parallax", "particles"],
        )
        self.assertEqual(
            resolve_render_features("all", None),
            ["filters", "fov", "parallax", "particles", "tgui"],
        )

    def test_idle_uses_native_processing(self):
        self.assertEqual(
            resolve_render_features("idle", None),
            ["idle", "fov", "parallax", "particles"],
        )
        with self.assertRaises(ValueError):
            resolve_render_features(None, "idle,filters")

    def test_feature_list_dedup_and_canonical_order(self):
        self.assertEqual(
            resolve_render_features(None, "tgui, filters,filters"),
            ["filters", "tgui"],
        )

    def test_invalid_name_raises(self):
        with self.assertRaises(ValueError):
            resolve_render_features(None, "filters,bogus")

    def test_invalid_preset_raises(self):
        with self.assertRaises(ValueError):
            resolve_render_features("bogus", None)


class NormalizeWindowsSampleTests(unittest.TestCase):
    def test_missing_role_keeps_target_pid_only(self):
        payload = {
            "wall_ms": 123,
            "targets": {
                "server": {"pid": 111, "cpu_s": 2.0, "rss_mib": 64.0},
            },
            "gpu": {
                "server": {
                    "engines_pct": {"3D": 12.5},
                    "max_pct": 12.5,
                    "dedicated_mib": 80.0,
                    "shared_mib": 8.0,
                },
            },
            "gpu_supported": True,
        }
        sample = normalize_windows_sample(
            payload, {"server": 111, "client": 236}, 5.0
        )
        self.assertEqual(sample["mono"], 5.0)
        self.assertEqual(sample["wall_ms"], 123)
        self.assertTrue(sample["gpu_supported"])
        server = sample["targets"]["server"]
        self.assertEqual(server["pid"], 111)
        self.assertEqual(server["cpu_s"], 2.0)
        self.assertEqual(server["rss_mib"], 64.0)
        self.assertEqual(server["gpu_util_max_pct"], 12.5)
        self.assertEqual(server["gpu_util_by_engine_pct"], {"3D": 12.5})
        self.assertEqual(server["gpu_dedicated_mib"], 80.0)
        self.assertEqual(server["gpu_shared_mib"], 8.0)
        client = sample["targets"]["client"]
        self.assertEqual(client["pid"], 236)
        self.assertIsNone(client["cpu_s"])
        self.assertIsNone(client["rss_mib"])
        self.assertIsNone(client["gpu_util_max_pct"])
        self.assertIsNone(client["gpu_util_by_engine_pct"])
        self.assertIsNone(client["gpu_dedicated_mib"])
        self.assertIsNone(client["gpu_shared_mib"])

    def test_unsupported_gpu_sets_all_gpu_fields_none(self):
        payload = {
            "wall_ms": 100,
            "targets": {
                "server": {"pid": 111, "cpu_s": 1.0, "rss_mib": 50.0},
            },
            "gpu": {
                "server": {
                    "engines_pct": {"3D": 9.0},
                    "max_pct": 9.0,
                    "dedicated_mib": 10.0,
                    "shared_mib": 2.0,
                },
            },
            "gpu_supported": False,
        }
        sample = normalize_windows_sample(payload, {"server": 111}, 1.0)
        self.assertFalse(sample["gpu_supported"])
        server = sample["targets"]["server"]
        self.assertEqual(server["cpu_s"], 1.0)
        for key in (
            "gpu_util_max_pct",
            "gpu_util_by_engine_pct",
            "gpu_dedicated_mib",
            "gpu_shared_mib",
        ):
            self.assertIsNone(server[key])


def _sample(mono, cpu_s, rss, gpu_max=None, pid=10, gpu_supported=True):
    return {
        "mono": mono,
        "wall_ms": int(mono * 1000),
        "gpu_supported": gpu_supported,
        "targets": {
            "server": {
                "pid": pid,
                "cpu_s": cpu_s,
                "rss_mib": rss,
                "gpu_util_max_pct": gpu_max,
                "gpu_util_by_engine_pct": None,
                "gpu_dedicated_mib": None,
                "gpu_shared_mib": None,
            }
        },
    }


class AggregateSamplesTests(unittest.TestCase):
    def test_three_ticks(self):
        samples = [
            _sample(0, 1.0, 100, 10),
            _sample(1, 1.5, 120, 20),
            _sample(2, 2.5, 110, 30),
        ]
        summary = aggregate_samples(samples)["server"]
        self.assertEqual(summary["sample_count"], 3)
        self.assertEqual(summary["observed_seconds"], 2)
        self.assertEqual(summary["mean_cpu_pct_one_core"], 75)
        self.assertEqual(summary["max_cpu_pct_one_core"], 100)
        self.assertEqual(summary["mean_rss_mib"], 110)
        self.assertEqual(summary["peak_rss_mib"], 120)
        self.assertEqual(summary["gpu_util_max_pct"], {"mean": 20, "peak": 30})

    def test_cpu_reset_skips_pid_change(self):
        samples = [
            _sample(0, 5, 100, pid=10),
            _sample(1, 6, 100, pid=10),
            _sample(2, 1, 100, pid=11),
        ]
        summary = aggregate_samples(samples)["server"]
        self.assertEqual(summary["mean_cpu_pct_one_core"], 100)
        self.assertEqual(summary["max_cpu_pct_one_core"], 100)

    def test_missing_role(self):
        summary = aggregate_samples([_sample(0, 1.0, 100, 10)], ("server", "client"))[
            "client"
        ]
        self.assertEqual(summary["sample_count"], 0)
        for key in (
            "observed_seconds",
            "mean_cpu_pct_one_core",
            "max_cpu_pct_one_core",
            "mean_rss_mib",
            "peak_rss_mib",
            "gpu_util_max_pct",
            "gpu_dedicated_mib",
            "gpu_shared_mib",
        ):
            self.assertIsNone(summary[key])


class ParsePresentmonCsvTests(unittest.TestCase):
    def _write(self, text):
        tmp = tempfile.NamedTemporaryFile(
            "w", suffix=".csv", delete=False, encoding="utf-8", newline=""
        )
        self.addCleanup(lambda: Path(tmp.name).unlink(missing_ok=True))
        tmp.write(text)
        tmp.close()
        return Path(tmp.name)

    def test_parses_percentiles_and_dropped(self):
        path = self._write(
            "Application,ProcessID,TimeInSeconds,msBetweenPresents,Dropped\n"
            "game.exe,1,0.0,10,0\n"
            "game.exe,1,0.1,20,0\n"
            "game.exe,1,0.2,30,1\n"
            "game.exe,1,0.3,40,0\n"
            "game.exe,1,0.4,50,0\n"
        )
        result = parse_presentmon_csv(path)
        self.assertEqual(result["frames"], 5)
        self.assertEqual(result["mean_ms"], 30)
        self.assertEqual(result["p50_ms"], 30)
        self.assertEqual(result["p95_ms"], 50)
        self.assertEqual(result["p99_ms"], 50)
        self.assertEqual(result["max_ms"], 50)
        self.assertEqual(result["dropped"], 1)

    def test_missing_file_returns_none(self):
        self.assertIsNone(parse_presentmon_csv(Path("does-not-exist-12345.csv")))

    def test_missing_ms_column_returns_none(self):
        path = self._write("Application,ProcessID,TimeInSeconds\n")
        self.assertIsNone(parse_presentmon_csv(path))

    def test_only_non_numeric_rows_returns_none(self):
        path = self._write(
            "Application,ProcessID,TimeInSeconds,msBetweenPresents,Dropped\n"
            "game.exe,1,0.0,oops,0\n"
            "game.exe,1,0.1,,1\n"
        )
        self.assertIsNone(parse_presentmon_csv(path))


class FindPresentmonTests(unittest.TestCase):
    def test_relative_explicit_path_is_resolved(self):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp).resolve()
            (directory / "PresentMon.exe").write_bytes(b"")
            previous = os.getcwd()
            os.chdir(directory)
            try:
                found = find_presentmon("PresentMon.exe")
            finally:
                os.chdir(previous)
            self.assertEqual(found, directory / "PresentMon.exe")
            self.assertTrue(found.is_absolute())

    def test_missing_explicit_path_raises(self):
        with self.assertRaises(FileNotFoundError):
            find_presentmon("does-not-exist-12345.exe")


if __name__ == "__main__":
    unittest.main()
