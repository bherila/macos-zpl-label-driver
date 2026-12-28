import json
import os
import plistlib
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import update_local as updater

ROOT = Path(__file__).resolve().parents[2]


def answer(tag="v1.2.0", status=200, **changes):
    return lambda: (status, json.dumps({"tag_name": tag, "draft": False, "prerelease": False, **changes}))


class ReleaseTagTests(unittest.TestCase):
    def test_accepts_only_a_published_version_tag(self):
        self.assertEqual(updater.release_tag(*answer("v1.20.3")()), "v1.20.3")
        for tag in ("1.2.3", "v1.2", "v1.2.3-rc1", "v01.2.3", "v1.2.3\n", "--upload-pack=x", "main", "v1.2.٣", None, 7):
            with self.subTest(tag=tag), self.assertRaisesRegex(updater.UpdateError, "form v1.2.3"):
                updater.release_tag(*answer(tag)())

    def test_a_missing_release_is_not_an_error_but_every_other_status_is(self):
        self.assertIsNone(updater.release_tag(404, "{}"))
        for status in (0, 301, 403, 429, 500):
            with self.subTest(status=status), self.assertRaisesRegex(updater.UpdateError, f"HTTP {status}"):
                updater.release_tag(status, answer()()[1])

    def test_refuses_drafts_prereleases_and_malformed_answers(self):
        for body in (answer(draft=True)()[1], answer(prerelease=True)()[1], '{"tag_name": "v1.2.3"}', "[]"):
            with self.subTest(body=body), self.assertRaisesRegex(updater.UpdateError, "published release"):
                updater.release_tag(200, body)
        with self.assertRaisesRegex(updater.UpdateError, "not JSON"):
            updater.release_tag(200, "<html>")


class UpdateTests(unittest.TestCase):
    """Real git repositories; only GitHub's answer and the macOS build are replaced."""

    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name).resolve()
        environment = {"INSTALL_DIR": str(self.root / "Applications"), "HOME": str(self.root),
                       "GIT_CONFIG_NOSYSTEM": "1", "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
                       "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid"}
        patch = mock.patch.dict(os.environ, environment)
        patch.start()
        self.addCleanup(patch.stop)
        self.project = self.root / "project"
        self.git(self.root, "init", "-q", "-b", "main", str(self.project))
        self.old, self.release, self.newer = (self.commit(name) for name in ("old", "release", "newer"))
        self.git(self.project, "tag", "-a", "v1.2.0", "-m", "release", self.release)
        self.checkout = self.root / "checkout"
        self.git(self.root, "clone", "-q", "--no-tags", str(self.project), str(self.checkout))
        self.installs = []

    def git(self, directory, *arguments):
        return subprocess.run(["git", "-C", str(directory), *arguments], check=True,
                              capture_output=True, text=True).stdout.strip()

    def commit(self, name):
        (self.project / "file").write_text(name)
        self.git(self.project, "add", "file")
        self.git(self.project, "commit", "-q", "-m", name)
        return self.git(self.project, "rev-parse", "HEAD")

    def install_app(self, revision):
        contents = self.root / "Applications" / updater.APP_NAME / "Contents"
        contents.mkdir(parents=True, exist_ok=True)
        with (contents / "Info.plist").open("wb") as file:
            plistlib.dump({} if revision is None else {"LabelBuildRevision": revision}, file)

    def update(self, reply=None, checkout=None):
        return updater.update(checkout or self.checkout, str(self.project), reply or answer(),
                              lambda repository, commit, replacing: self.installs.append((commit, replacing)))

    def test_installs_the_tagged_commit_when_nothing_is_installed(self):
        self.assertIn("Installed v1.2.0", self.update())
        self.assertEqual(self.installs, [(self.release, False)])

    def test_replaces_an_older_app_and_leaves_the_checkout_alone(self):
        self.install_app(self.old[:12])
        (self.checkout / "file").write_text("the user's own edit")
        before = (self.git(self.checkout, "for-each-ref"), self.git(self.checkout, "status", "--porcelain"))
        self.update()
        self.assertEqual(self.installs, [(self.release, True)])
        self.assertEqual(before, (self.git(self.checkout, "for-each-ref"),
                                  self.git(self.checkout, "status", "--porcelain")))

    def test_does_nothing_when_current_or_newer(self):
        for revision, message in ((self.release[:12], "Already up to date"), (self.newer[:12], "newer"),
                                  (self.release[:12] + "-modified", "modified")):
            with self.subTest(revision=revision):
                self.assertIn(message, updater.refusal_to_replace(
                    self.project, revision, self.release, "v1.2.0"))
        self.install_app(self.newer[:12])
        self.assertIn("newer", self.update())
        self.assertEqual(self.installs, [])

    def test_refuses_an_app_built_from_unknown_source(self):
        self.install_app("0123456789ab")
        with self.assertRaisesRegex(updater.UpdateError, "may be newer"):
            self.update()
        self.assertEqual(self.installs, [])

    def test_refuses_an_app_that_does_not_name_its_source(self):
        for revision in ("unknown", "", "main", 7, None):
            with self.subTest(revision=revision):
                self.install_app(revision)
                with self.assertRaisesRegex(updater.UpdateError, "does not say which source"):
                    self.update()
                self.assertEqual(self.installs, [])

    def test_refuses_an_app_with_changes_the_release_does_not_have(self):
        self.git(self.checkout, "checkout", "-q", "-b", "local", self.old)
        (self.checkout / "file").write_text("local")
        self.git(self.checkout, "commit", "-qam", "local")
        for revision in (self.git(self.checkout, "rev-parse", "--short=12", "HEAD"), f"{self.old[:12]}-modified"):
            with self.subTest(revision=revision):
                self.install_app(revision)
                with self.assertRaisesRegex(updater.UpdateError, "changes that are not in v1.2.0"):
                    self.update()
                self.assertEqual(self.installs, [])

    def test_refuses_a_tag_outside_main(self):
        self.git(self.project, "checkout", "-q", "-b", "side", self.old)
        self.git(self.project, "tag", "v9.0.0", self.commit("side"))
        with self.assertRaisesRegex(updater.UpdateError, "not on the project's main branch"):
            self.update(answer("v9.0.0"))
        self.assertEqual(self.installs, [])

    def test_works_from_a_shallow_clone(self):
        shallow = self.root / "shallow"
        self.git(self.root, "clone", "-q", "--depth", "1", self.project.as_uri(), str(shallow))
        self.install_app(self.old[:12])
        self.update(checkout=shallow)
        self.assertEqual(self.installs, [(self.release, True)])

    def test_no_release_changes_nothing(self):
        self.assertIn("No release has been published", self.update(lambda: (404, "")))
        self.assertEqual(self.installs, [])

    def test_refuses_a_symlinked_app(self):
        (self.root / "Applications").mkdir()
        (self.root / "Applications" / updater.APP_NAME).symlink_to(self.root / "elsewhere")
        with self.assertRaisesRegex(updater.UpdateError, "symbolic link"):
            self.update()
        self.assertEqual(self.installs, [])


class WiringTests(unittest.TestCase):
    def test_make_target_refuses_sudo_and_runs_the_updater(self):
        makefile = (ROOT / "Makefile").read_text()
        self.assertIn("\nupdate: check-user\n\tpython3 scripts/update_local.py\n", makefile)

    def test_only_the_project_is_queried_over_https(self):
        self.assertEqual(updater.LATEST_RELEASE,
                         "https://api.github.com/repos/bherila/macos-zpl-label-driver/releases/latest")
        self.assertEqual(updater.CLONE_URL, "https://github.com/bherila/macos-zpl-label-driver.git")


if __name__ == "__main__":
    unittest.main()
