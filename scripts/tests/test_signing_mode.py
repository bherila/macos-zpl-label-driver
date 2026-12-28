import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


class SigningModeTests(unittest.TestCase):
    def test_refusal_before_platform_detection_or_build(self):
        script = Path(__file__).resolve().parents[1] / 'build-local-app.sh'
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'scripts').mkdir()
            copy = shutil.copy(script, root / 'scripts')
            probe = root / 'uname'
            probe.write_text('#!/bin/sh\ntouch reached-platform-check\necho Linux\n')
            probe.chmod(0o755)
            for args, reason in [
                (['developer-id'], 'Developer-ID signing is not configured'),
                (['unsigned'], 'Unsupported signing mode: unsigned'),
                (['developer-id', '--install'], 'Usage:'),
                (['local-adhoc', '', '--install'], 'Usage:'),
            ]:
                with self.subTest(args=args):
                    result = subprocess.run(
                        ['bash', copy, '--signing-mode', *args], cwd=root,
                        env={'PATH': f'{root}{os.pathsep}/usr/bin:/bin'},
                        capture_output=True, text=True, timeout=5)
                    self.assertEqual(result.returncode, 2)
                    self.assertIn(reason, result.stderr)
                    self.assertFalse((root / 'reached-platform-check').exists())
                    self.assertFalse((root / 'artifacts').exists())
