"""On macOS the scheduler queue tests change the system scheduler, so their script refuses to run
anywhere but a GitHub-hosted runner. A PATH shim reports Darwin, and `xcrun` and `sudo` shims record
any attempt to go further. Nothing here changes system state.
"""
from __future__ import annotations

import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "test-scheduler-queue.sh"


class SchedulerQueueScriptTests(unittest.TestCase):
    def run_on_a_mac(self, **environment: str):
        with tempfile.TemporaryDirectory() as temporary:
            shims = Path(temporary)
            for name, body in {
                "uname": "echo Darwin",
                "xcrun": f"touch '{shims}/went-further'; exit 9",
                "sudo": f"touch '{shims}/went-further'; exit 9",
            }.items():
                (shims / name).write_text(f"#!/bin/sh\n{body}\n")
                (shims / name).chmod(0o755)
            result = subprocess.run(
                ["bash", str(SCRIPT)], env={"PATH": f"{shims}:/usr/bin:/bin", **environment},
                capture_output=True, text=True, timeout=30,
            )
            return result.returncode, (shims / "went-further").exists()

    def test_refuses_a_personal_mac_and_a_self_hosted_runner(self):
        for environment in (
            {},
            {"GITHUB_ACTIONS": "true"},
            {"RUNNER_ENVIRONMENT": "github-hosted"},
            {"GITHUB_ACTIONS": "true", "RUNNER_ENVIRONMENT": "self-hosted"},
        ):
            with self.subTest(environment):
                self.assertEqual(self.run_on_a_mac(**environment), (2, False))

    def test_a_hosted_runner_goes_further(self):
        environment = {"GITHUB_ACTIONS": "true", "RUNNER_ENVIRONMENT": "github-hosted"}
        self.assertEqual(self.run_on_a_mac(**environment), (9, True))


if __name__ == "__main__":
    unittest.main()
