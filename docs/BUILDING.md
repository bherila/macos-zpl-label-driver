# Building and testing

Everything here is local and inert. **No command in this document enumerates, installs, configures or
prints to a printer, and none needs `sudo`.** If a step ever asks for an administrator password, stop.

## What runs where

| | Linux | macOS 26+ (Apple Silicon) |
|---|---|---|
| Python checks and tests | yes | yes |
| `Packages/LabelCore` build and tests | yes | yes |
| `Packages/LabelMac` build and tests | **no** | yes |
| Setup app build and local signing | no | yes |

`Packages/LabelMac` declares `platforms: [.macOS("26.0")]` and imports CryptoKit, Darwin and
CoreGraphics, so on Linux `swift build` stops at `no such module 'CryptoKit'`. That is expected, not a
broken checkout. For LabelMac work written on Linux, `swiftc -frontend -parse <file>` checks syntax only —
not types, overloads or `Sendable` — and hosted `macos-26` CI is the first real compile. Say so in the PR.

## Requirements

- **Swift 6 or newer.** CI uses the Xcode toolchain on `macos-26`; Swift 6.1 on Linux and 6.4 on macOS
  27 are both known to work.
- **Python 3.10 or newer**, standard library only. No imaging or third-party package is needed.
- **macOS:** macOS 26.0 or newer on Apple Silicon, with a macOS SDK of at least 26.0.
  `bash scripts/host-preflight.sh` checks all three and performs no device probe.
- **Linux:** the CUPS development headers, because `LabelCore` builds a small C bridge against them.
  Without them the build fails with `cups/cups.h: No such file or directory`.

  ```sh
  sudo apt-get install -y libcups2-dev     # Debian/Ubuntu; this is the only step here that uses sudo
  ```

## The checks, fastest first

Run from the repository root. This is the set `AGENTS.md` requires before a pull request.

```sh
python3 scripts/check_repo.py                    # links, metadata, action pins, workflow rules
python3 scripts/check_test_surfaces.py           # every criterion declares one execution surface
python3 -m unittest discover -s scripts/tests    # well under a minute
python3 scripts/run-accelerator-checks.py        # LabelCore tests plus the independent ZPL oracle
swift test --package-path Packages/LabelCore     # ~330 tests, a few seconds once built
# macOS only:
swift test --package-path Packages/LabelMac      # ~430 tests, about three minutes once built
```

The first `LabelMac` build takes several minutes; later runs are incremental. Test counts drift upward,
so trust the command's own summary line rather than the figures above.

### What CI runs, and when

`.github/workflows/ci.yml` has three jobs that do work and one gate, `ci-required`, that judges
them. Two of the three run on **every** pull request and push; only the macOS job is scoped.

| Job | Runner | Runs when | Commands |
|---|---|---|---|
| `repository-preflight` | `ubuntu-24.04-arm` | always | `check_repo.py`, `python3 -m unittest discover -s scripts/tests`, `evidence_currency.py`, `manifest_audit.py`, `ci_scope.py` |
| `portable-ubuntu-arm64` | `ubuntu-24.04-arm` | always | `swift test --package-path Packages/LabelCore`, `python3 scripts/run-accelerator-checks.py` |
| `swift-macos-arm64` | `macos-26` | only when `scripts/ci_scope.py` classifies the diff as Swift-affecting | `bash scripts/ci-swift.sh` |

`portable-ubuntu-arm64` installs `libcups2-dev` and the CUPS scheduler, then runs the portable suite in **debug only**.
The release-configuration pass (`run-accelerator-checks.py --configuration release`) is a second full
compile of the package, and it stays inside `scripts/ci-swift.sh` on macOS rather than being repeated
here.

Before this job existed, a documentation-only pull request ran **no Swift test and no accelerator
check at all**: both lived only in `scripts/ci-swift.sh`, behind the macOS job's scope gate. Keeping a
thirteen-minute macOS runner off a Markdown diff is correct; switching off the portable half with it
was not, particularly as `run-accelerator-checks.py` also runs `check_repo.py` and the fixture
manifest check, which a documentation change can break.

`ci-required` is the single required check. It asserts `repository-preflight` succeeded, that
`portable-ubuntu-arm64` succeeded — `success` outright, since that job is unconditional, so `skipped`
and `cancelled` are both refused — and that the macOS job either succeeded or was skipped *for the
reason the scope classifier gave*. An unreadable scope decision fails it.

### The CI-equivalent sequence (macOS)

```sh
bash scripts/ci-swift.sh
```

This is exactly what the `swift-macos-arm64` job runs, and takes about eleven minutes. In order: host
preflight; the accelerator suite in debug and release; the inert CUPS capture filter's validation;
`LabelMac` tests in debug and release; a release build; the inert Core Graphics diagnostic; architecture
and minimum-runtime checks on the built executables; local ad-hoc signing of the diagnostic; a check that
Developer-ID mode **refuses** rather than silently falling back; the setup app build; and finally the
signature, architecture, minimum-runtime and bundle-metadata checks on the app that was just built.

Those last checks are assertions, not printed output. `scripts/ci-swift.sh` only captures tool output —
`lipo -archs`, `vtool -show-build`, `codesign -dv --verbose=4`, `plutil -convert json` — and hands each
capture to `scripts/check_native_artifacts.py`, which decides pass or fail:

```sh
python3 scripts/check_native_artifacts.py architecture release-label-driver <capture>
```

It exits 0 on a pass, 1 on a failed assertion, and 2 when it cannot judge the input at all. Every
parsing and accept/reject rule lives in that Python file so it can be unit-tested on Linux, where none
of those tools exist; the cases are in `scripts/tests/test_native_artifacts.py` and run with the rest of
`python3 -m unittest discover -s scripts/tests`. The expected minimum macOS is a fixed constant in the
checker, deliberately not read from `MACOSX_DEPLOYMENT_TARGET`: the environment variable is the build's
input, and the `LC_BUILD_VERSION` load command is the evidence.

Wall-clock timing, throughput and peak memory are **not** asserted there. A shared hosted runner's
timing is not a baseline, so those stay on a repeatable local reference run as
[VALIDATION-PLAN.md](VALIDATION-PLAN.md) describes.

`SetupWindowLayoutTests` opens and closes two setup windows for a few seconds, so it needs a logged-in
graphical session. It keeps its files in a temporary folder and does not read your saved workflows.

### One test, one suite

```sh
swift test --package-path Packages/LabelMac --filter WorkflowEditorTests
swift test --package-path Packages/LabelMac --filter testANoOpCommitStillRejectsAStaleEditBinding
python3 -m unittest scripts.tests.test_manifest_audit
```

## Building the setup app

```sh
make doctor                     # check macOS, SDK, Swift and scheduler availability
make build                      # same as bash scripts/build-local-app.sh
make run                        # build and open that exact artifact
make install                    # build and install in ~/Applications
make update                     # build and install the latest GitHub release
open "$HOME/Applications/Label Printer Driver Setup.app"
```

macOS on Apple Silicon only. It builds a release `label-printer-setup` and `label-render-worker`,
assembles `Label Printer Driver Setup.app`, signs it **local ad-hoc** — no Apple account, Team ID,
provisioning or notarization — verifies the signatures, and prints two lines you should keep:

```
Built and verified local-ad-hoc app: <repo>/artifacts/setup-app.XXXXXX/Label Printer Driver Setup.app
Built from source revision: 9fe4d4840a7a
```

Run each target as your own user. The app is an offline editor. Installing it adds no queue,
filter, backend or privileged service. To test another destination, use
`make install INSTALL_DIR="$HOME/Test Applications"`. Choose an absolute directory path.
Installation stages the copy in that directory, verifies the signatures and publishes it
without overwriting an existing entry. To remove it, quit and move the app to the Trash.
This leaves saved workflows alone. Move the old app aside before reinstalling, or use `make update`.

`make update` runs only when you ask. It looks up the latest published release on GitHub, builds that
tag from source in a temporary worktree and swaps it in for the installed app, which goes to the Trash.
Your checkout is left as it is and no binary is downloaded. It accepts only a `v1.2.3` tag that is on
`main`, and it replaces an app only when that app was built from unmodified, older source. Otherwise it
tells you why it stopped. It also stops if the app is open. Until a release is published it says so and
changes nothing. It never touches a printer queue.

`make test` runs the Python and LabelCore tests, plus LabelMac tests on macOS.
`make check` runs repository preflight, Python tests and the full macOS CI sequence,
including a temporary app installation with collision and signature checks.

Every build lands in a fresh `artifacts/setup-app.XXXXXX` directory, and nothing prunes old ones. The
source revision is stamped into the bundle so an observation can be tied to a commit; a `-modified`
suffix means the tree had uncommitted changes. Before reporting anything seen in the app, confirm which
build you are driving and **quit every other running copy**:

```sh
plutil -p "<app>/Contents/Info.plist" | grep -E 'CFBundleVersion|LabelBuildRevision'
```

A local ad-hoc signature is not notarization and does not establish publisher trust. Opening the app
installs nothing. `--signing-mode developer-id` deliberately fails: it is not configured, and it refuses
to fall back.

## Offline conversion and the USB probe

`label-driver convert` and `validate` turn a PDF into an offline ZPL envelope and an exact preview; see
the [README](../README.md#offline-pdf-conversion-development-only). The envelope must not be sent to a
printer.

To observe an attached printer without touching it:

```sh
ioreg -a -l -r -c IOUSBHostDevice | python3 scripts/usb_identity_probe.py
```

It reads the host I/O Registry only and never prints a serial number. Never post a serial or the
`--fingerprint` value; compare fingerprints locally and report only same or different.

## Hosted queue spike (manual)

`.github/workflows/hosted-queue-spike.yml` runs only on `workflow_dispatch` (Actions → *Hosted queue
spike* → *Run workflow*). It runs `scripts/hosted_queue_spike.sh` on a throwaway `macos-26` VM, which
records runner facts (SIP, Gatekeeper, `sudo`, the scheduler, protected CUPS paths), installs a
throwaway filter, PPD and queue whose device is a slow loopback listener on the same VM, measures how
long backend delivery outlives the filter (decision D17), uninstalls, and diffs the system state against
a baseline taken before install (D19). The step summary and a three-day artifact hold the record.

The script refuses to run anywhere except a GitHub-hosted macOS runner (`GITHUB_ACTIONS=true`,
`RUNNER_ENVIRONMENT=github-hosted`, Darwin); `scripts/tests/test_hosted_queue_spike.py` covers that
guard. Never run it on your own Mac. It is diagnostic and qualifies no acceptance criterion.

## Scheduler queue tests

`LabelScheduler` creates, reads back and removes a print queue, and `LabelInstaller` adds the files around it.
Their tests that need a real scheduler are skipped by `swift test` and run through one script:

```sh
bash scripts/test-scheduler-queue.sh
```

On Linux it needs the `cups-daemon` and `cups-client` packages. It starts a private scheduler in a temporary
directory and leaves the system's alone. On macOS it uses the system's scheduler and also installs and uninstalls
in `/Library/Printers`, so it refuses to run anywhere but a GitHub-hosted runner; the manual *Hosted queue spike*
workflow runs it there. Every queue it makes discards its jobs.

## Test queue package

```sh
bash scripts/make-test-queue-pkg.sh
```

This builds `Label Test Queue.pkg` in a new folder under `artifacts/` and installs nothing. The package adds one
print queue that **discards every job** and is left stopped. It is for testing installation and does not print to a
printer. It is not signed with a Developer ID. **Installing it on a real Mac needs the maintainer's go-ahead** (#80 Part B).

To uninstall it, with or without this checkout:

```sh
sudo /Library/Printers/LabelPrinterDriver-Coordination/label-queue-installer uninstall
```

It refuses while the queue has jobs, and stops if a file or the queue was changed. The scheduler keeps the removed
queue's definition in its own backup, `printers.conf.O`.

`scripts/test-queue-pkg.sh` installs and uninstalls the package for real, so it refuses to run anywhere but a
GitHub-hosted runner. The manual *Hosted queue spike* workflow runs it there.

## Before you commit

`MANIFEST.sha256` covers every tracked file and CI enforces it. Stage your files first — the refresh reads
the git index, so an unstaged new file is invisible to it — then:

```sh
git add <your paths>
python3 scripts/refresh_manifest.py --backfill
git add MANIFEST.sha256
python3 scripts/manifest_audit.py --enforce-covered --enforce-coverage   # must exit 0
git diff --cached --check
```

Stage explicit paths rather than `git add -A` if your worktree holds untracked personal files.

Any change outside the ledger's short list of bookkeeping paths makes existing acceptance records stale
until a following change re-seals them. That is expected; say so in the pull request. The rules are in
[AGENTS.md](../AGENTS.md) and [TRACEABILITY.md](TRACEABILITY.md).

## Two shell traps that have cost real time here

**A pipeline reports its last command's status.** `swift test | tail -3 && git commit` commits a red
suite, because the status tested is `tail`'s. Use `set -o pipefail`, or read the test command's own
status, and re-check the result of anything that matters: a merge command piped through `tail` once
reported success while the merge had been refused.

**zsh expands unquoted globs.** `grep --include=*.swift` fails with `no matches found` before `grep` runs.
Quote it: `--include='*.swift'`. In zsh the per-stage status array is lower-case `pipestatus`; upper-case
`PIPESTATUS` is bash, and in zsh it is silently empty.

## When a command cannot run

Record it as **NOT RUN**, with the reason. A Linux result does not validate Core Graphics, macOS printing,
signing, USB or the GUI. A hosted macOS result does not validate a physical printer or a clean retail
installation. Compiled, simulated, GUI-tested and physically printed are four different things, and the
project never lets one stand in for another.
