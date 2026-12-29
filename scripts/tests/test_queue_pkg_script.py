"""The test queue's package is installed for real only on a GitHub-hosted runner, and its fixed names
must be the ones the installer tool uses. Nothing here builds or installs anything.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ElementTree
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS = ROOT / "scripts"
SOURCES = ROOT / "Packages/LabelMac/Sources"


class QueuePackageScriptTests(unittest.TestCase):
    def test_refuses_to_install_on_a_personal_mac(self):
        with tempfile.TemporaryDirectory() as temporary:
            shims = Path(temporary)
            for name, body in {"uname": "echo Darwin", "sudo": f"touch '{shims}/went-further'",
                               "installer": f"touch '{shims}/went-further'"}.items():
                (shims / name).write_text(f"#!/bin/sh\n{body}\n")
                (shims / name).chmod(0o755)
            for environment in ({}, {"GITHUB_ACTIONS": "true"},
                                {"GITHUB_ACTIONS": "true", "RUNNER_ENVIRONMENT": "self-hosted"}):
                with self.subTest(environment):
                    result = subprocess.run(["bash", str(SCRIPTS / "test-queue-pkg.sh")], capture_output=True,
                                            env={"PATH": f"{shims}:/usr/bin:/bin", **environment}, timeout=30)
                    self.assertEqual(result.returncode, 2)
                    self.assertFalse((shims / "went-further").exists())

    def test_the_package_and_the_tool_agree_on_every_name(self):
        tool = (SOURCES / "LabelInstaller/QueueInstaller.swift").read_text()
        lock = (SOURCES / "LabelMac/QueueInstallationLock.swift").read_text()
        root = re.search(r'root = "(/Library/Printers/[^"]+)"', tool)[1]
        support = re.search(r'folder = "(/Library/Printers/[^"]+)"', lock)[1]
        identifier = re.search(r'packageIdentifier = "([^"]+)"', tool)[1]
        name = re.search(r'toolName = "([^"]+)"', tool)[1]
        build = (SCRIPTS / "make-test-queue-pkg.sh").read_text()
        self.assertIn(f"id='{identifier}'\n", build)
        self.assertIn(f"root='{root}'\n", build)
        self.assertIn(f'support="$work/files{support}"\n', build)
        self.assertIn(f'"$support/{name}"', build)
        self.assertIn(f"for path in {support} {root}; do", (SCRIPTS / "pkg/preinstall").read_text())
        self.assertIn(f"exec {support}/{name} install", (SCRIPTS / "pkg/postinstall").read_text())
        self.assertIn(f"rmdir {support} ", (SCRIPTS / "pkg/preinstall").read_text())
        self.assertIn(f"'{root}'", (SCRIPTS / "pkg/distribution.xml").read_text())
        for file in ("labelcapture-filter", "label.ppd"):
            self.assertIn(f'"/{file}"', tool)
            self.assertIn(f'"$work/scripts/payload/{file}"', build)

    def test_a_failed_build_is_not_replaced_by_an_older_program(self):
        with tempfile.TemporaryDirectory() as temporary:
            checkout = Path(temporary) / "checkout"
            shims = Path(temporary) / "shims"
            (checkout / "scripts").mkdir(parents=True)
            shims.mkdir()
            shutil.copy(SCRIPTS / "make-test-queue-pkg.sh", checkout / "scripts")
            for name, body in {
                "uname": '[ "$1" = -m ] && echo arm64 || echo Darwin', "git": "echo 1",
                "xcrun": 'case "$*" in *--show-bin-path) echo /old;; *) exit 1;; esac',
            }.items():
                (shims / name).write_text(f"#!/bin/sh\n{body}\n")
                (shims / name).chmod(0o755)
            result = subprocess.run(["bash", str(checkout / "scripts/make-test-queue-pkg.sh")], capture_output=True,
                                    env={"PATH": f"{shims}:/usr/bin:/bin"}, timeout=30)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse((checkout / "artifacts").exists())

    def test_preinstall_accepts_only_the_running_system(self):
        script = SCRIPTS / "pkg/preinstall"
        self.assertTrue(os.access(script, os.X_OK))
        result = subprocess.run([str(script), "package", "/", "/Volumes/Other"], capture_output=True, timeout=10)
        self.assertEqual(result.returncode, 1)
        ElementTree.parse(SCRIPTS / "pkg/distribution.xml")


if __name__ == "__main__":
    unittest.main()
