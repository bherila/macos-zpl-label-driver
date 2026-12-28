#!/usr/bin/env python3
"""Update the installed offline setup app to the latest published GitHub release.

Runs only when the user asks (`make update`). It asks GitHub for the latest release tag, builds
that tag from source in a temporary worktree and replaces the installed app. It downloads no
binary, never changes the current checkout, needs no administrator rights and touches no queue.
"""
from __future__ import annotations

import json
import os
import plistlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

REPOSITORY = "bherila/macos-zpl-label-driver"
LATEST_RELEASE = f"https://api.github.com/repos/{REPOSITORY}/releases/latest"
CLONE_URL = f"https://github.com/{REPOSITORY}.git"
APP_NAME = "Label Printer Driver Setup.app"
TAG = re.compile(r"v(0|[1-9]\d{0,5})\.(0|[1-9]\d{0,5})\.(0|[1-9]\d{0,5})", re.ASCII)
REVISION = re.compile(r"([0-9a-f]{12})(-modified)?", re.ASCII)
ROOT = Path(__file__).resolve().parent.parent


class UpdateError(Exception):
    pass


def latest_release_body() -> tuple[int, str]:
    """HTTP status and body. curl uses the system trust store, which python.org builds do not."""
    result = subprocess.run(
        ["curl", "--silent", "--show-error", "--proto", "=https", "--max-time", "30",
         "--max-filesize", "1048576", "--header", "Accept: application/vnd.github+json",
         "--write-out", "\n%{http_code}", LATEST_RELEASE],
        capture_output=True, text=True, timeout=60)
    if result.returncode != 0:
        raise UpdateError(f"Could not reach GitHub: {result.stderr.strip()}")
    body, _, status = result.stdout.rpartition("\n")
    return int(status), body


def release_tag(status: int, body: str) -> str | None:
    """The latest release's tag, or None when nothing has been released. Anything else refuses."""
    if status == 404:
        return None
    if status != 200:
        raise UpdateError(f"GitHub answered HTTP {status}. Nothing was changed.")
    try:
        release = json.loads(body)
    except ValueError as error:
        raise UpdateError("GitHub's answer was not JSON. Nothing was changed.") from error
    if not isinstance(release, dict) or release.get("draft") is not False or release.get("prerelease") is not False:
        raise UpdateError("GitHub did not return a published release. Nothing was changed.")
    tag = release.get("tag_name")
    if not isinstance(tag, str) or not TAG.fullmatch(tag):
        raise UpdateError("The latest release's tag is not in the form v1.2.3. Nothing was changed.")
    return tag


def git(repository: Path, *arguments: str) -> str:
    result = subprocess.run(["git", "-C", str(repository), *arguments], capture_output=True, text=True)
    if result.returncode != 0:
        raise UpdateError(f"git {arguments[0]} failed: {result.stderr.strip()}")
    return result.stdout.strip()


def is_ancestor(repository: Path, older: str, newer: str) -> bool:
    result = subprocess.run(["git", "-C", str(repository), "merge-base", "--is-ancestor", older, newer],
                            capture_output=True, text=True)
    if result.returncode not in (0, 1):
        raise UpdateError(f"git merge-base failed: {result.stderr.strip()}")
    return result.returncode == 0


def fetch_release(repository: Path, url: str, tag: str) -> str:
    """The tag's commit, which must be on the project's main branch."""
    # Private refs, so neither the user's tags nor their remote branches move.
    unshallow = ["--unshallow"] if git(repository, "rev-parse", "--is-shallow-repository") == "true" else []
    git(repository, "fetch", "--quiet", "--no-tags", *unshallow, url,
        "+refs/heads/main:refs/label-update/main", f"+refs/tags/{tag}:refs/label-update/release")
    commit = git(repository, "rev-parse", "--verify", "refs/label-update/release^{commit}")
    if not is_ancestor(repository, commit, "refs/label-update/main"):
        raise UpdateError(f"{tag} is not on the project's main branch. Nothing was changed.")
    return commit


def installed_revision(app: Path) -> str | None:
    """The source revision stamped into the installed app, or None when no app is installed."""
    if app.is_symlink():
        raise UpdateError(f"{app} is a symbolic link. Nothing was changed.")
    if not app.exists():
        return None
    try:
        with (app / "Contents/Info.plist").open("rb") as file:
            value = plistlib.load(file).get("LabelBuildRevision", "unknown")
    except (OSError, ValueError, plistlib.InvalidFileException) as error:
        raise UpdateError(f"Could not read the version of {app}. Nothing was changed.") from error
    return value if isinstance(value, str) else "unknown"


def refusal_to_replace(repository: Path, installed: str | None, commit: str, tag: str) -> str | None:
    """Why an update isn't needed, or None to go ahead. An update never moves to older source."""
    if installed is None:
        return None
    match = REVISION.fullmatch(installed)
    if not match:
        raise UpdateError(
            "The installed app does not say which source it was built from, so it may be newer. "
            "Move the app to the Trash to install the release instead.")
    known = subprocess.run(
        ["git", "-C", str(repository), "rev-parse", "--verify", "--quiet", f"{match[1]}^{{commit}}"],
        capture_output=True, text=True)
    if known.returncode != 0:
        raise UpdateError(
            f"The installed app was built from {installed}, which isn't in the project's history or this "
            "checkout, so it may be newer. Move the app to the Trash to install the release instead.")
    revision = known.stdout.strip()
    if revision == commit and not match[2]:
        return f"Already up to date: {tag} is installed."
    if is_ancestor(repository, commit, revision):
        return f"The installed app ({installed}) is newer than or modified from the latest release, {tag}."
    if match[2] or not is_ancestor(repository, revision, commit):
        raise UpdateError(
            f"The installed app was built from {installed}, which has changes that are not in {tag}. "
            "Move the app to the Trash to install the release instead.")
    return None


def build_and_install(repository: Path, commit: str, replacing: bool) -> None:
    with tempfile.TemporaryDirectory(prefix="label-update-") as temporary:
        source = Path(temporary).resolve() / "source"
        git(repository, "worktree", "add", "--quiet", "--detach", str(source), commit)
        try:
            build = subprocess.run(["bash", "scripts/build-local-app.sh"], cwd=source)
            if build.returncode != 0:
                raise UpdateError("The build failed. The installed app was not changed.")
            built = list(source.glob(f"artifacts/setup-app.*/{APP_NAME}"))
            if len(built) != 1:
                raise UpdateError("Expected exactly one built app. The installed app was not changed.")
            if installed_revision(built[0]) != commit[:12]:
                raise UpdateError("The build does not match the release. The installed app was not changed.")
            # The current checkout's installer: an older release may not know --replace.
            arguments = ["/usr/bin/xcrun", "swift", str(ROOT / "scripts/install-local.swift")]
            install = subprocess.run([*arguments, *(["--replace"] if replacing else []), str(built[0])])
            if install.returncode != 0:
                raise UpdateError("The update was not installed.")
        finally:
            subprocess.run(["git", "-C", str(repository), "worktree", "remove", "--force", str(source)],
                           capture_output=True)


def install_directory(environment: dict[str, str]) -> Path:
    directory = Path(environment.get("INSTALL_DIR") or Path.home() / "Applications")
    if not directory.is_absolute():
        raise UpdateError("INSTALL_DIR must be an absolute directory path.")
    return directory


def update(repository: Path = ROOT, url: str = CLONE_URL, answer=latest_release_body,
           install=build_and_install) -> str:
    app = install_directory(dict(os.environ)) / APP_NAME
    tag = release_tag(*answer())
    if tag is None:
        return "No release has been published yet. Nothing was changed. Use `make install` to build this checkout."
    installed = installed_revision(app)
    try:
        commit = fetch_release(repository, url, tag)
        reason = refusal_to_replace(repository, installed, commit, tag)
        if reason:
            return reason
        print(f"Updating {installed or 'a new install'} to {tag} ({commit[:12]}).", flush=True)
        install(repository, commit, installed is not None)
    finally:
        for name in ("main", "release"):
            subprocess.run(["git", "-C", str(repository), "update-ref", "-d", f"refs/label-update/{name}"],
                           capture_output=True)
    return f"Installed {tag}. Printer queues were not changed."


def main() -> int:
    if os.geteuid() == 0 or os.environ.get("SUDO_UID"):
        print("Run make update without sudo.", file=sys.stderr)
        return 1
    try:
        print(update())
    except (UpdateError, OSError, subprocess.SubprocessError) as error:
        print(f"Update stopped: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
