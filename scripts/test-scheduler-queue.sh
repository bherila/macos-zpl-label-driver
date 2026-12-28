#!/usr/bin/env bash
# Runs the installer tests that need a real print scheduler. Every queue they make discards its jobs.
#
#   Linux  starts a private cupsd in a temporary directory. The system's scheduler is not used.
#   macOS  uses the system's scheduler, and also installs and uninstalls in /Library/Printers, so it
#          runs only on a throwaway GitHub-hosted VM (DECISIONS.md D15).
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

if [[ "$(uname -s)" == Darwin ]]; then
  if [[ "${GITHUB_ACTIONS:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted ]]; then
    echo 'ERROR: on macOS this changes the system scheduler and runs only on a GitHub-hosted VM' >&2
    exit 2
  fi
  output=''
  # The second one installs and uninstalls in /Library/Printers, with the scheduler code the first one checks.
  for suite in LabelCore:LabelSchedulerTests.SchedulerQueueOperationsTests \
    LabelMac:LabelInstallerTests.QueueInstallationFilesTests,LabelInstallerTests.MacQueueInstallationSinkTests; do
    package="Packages/${suite%%:*}"
    xcrun swift build --package-path "$package" --build-tests
    bundle="$(xcrun swift build --package-path "$package" --show-bin-path)/${suite%%:*}PackageTests.xctest"
    one="$(sudo -n env LABEL_TEST_SCHEDULER=/private/var/run/cupsd \
      "$(xcrun --find xctest)" -XCTest "${suite#*:}" "$bundle" 2>&1)" || {
      printf '%s\n' "$one"
      exit 1
    }
    printf '%s\n' "$one"
    output+="$one"$'\n'
  done
else
  package=Packages/LabelCore
  work="$(mktemp -d /tmp/label-scheduler.XXXXXX)"
  scheduler=''
  cleanup() {
    if [[ -n "$scheduler" ]]; then kill "$scheduler" 2>/dev/null || true; wait "$scheduler" 2>/dev/null || true; fi
    rm -rf -- "$work"
  }
  trap cleanup EXIT
  mkdir -p "$work"/{etc/ppd,spool/tmp,cache,state,log}
  group="$(id -gn)"
  cat >"$work/etc/cups-files.conf" <<EOF
ServerRoot $work/etc
RequestRoot $work/spool
TempDir $work/spool/tmp
CacheDir $work/cache
StateDir $work/state
AccessLog $work/log/access
ErrorLog $work/log/error
PageLog $work/log/page
SystemGroup $group
EOF
  # Only the local socket, and no policy: whoever can reach the socket is this user.
  cat >"$work/etc/cupsd.conf" <<EOF
Listen $work/s
Browsing No
WebInterface No
DefaultAuthType None
<Location />
  Order allow,deny
  Allow all
</Location>
<Policy default>
  <Limit All>
    Order allow,deny
    Allow all
  </Limit>
</Policy>
EOF
  swift build --package-path "$package" --build-tests
  /usr/sbin/cupsd -f -c "$work/etc/cupsd.conf" -s "$work/etc/cups-files.conf" &
  scheduler=$!
  for _ in $(seq 50); do [[ -S "$work/s" ]] && break; sleep 0.1; done
  [[ -S "$work/s" ]] || { cat "$work/log/error" >&2; echo "ERROR: the private scheduler did not start" >&2; exit 1; }
  output="$(LABEL_TEST_SCHEDULER="$work/s" swift test --package-path "$package" --skip-build --filter LabelSchedulerTests 2>&1)" || {
    printf '%s\n' "$output"
    tail -40 "$work/log/error" >&2
    exit 1
  }
  printf '%s\n' "$output"
fi
# A skipped test is a test that did not run, which is the one thing this script is for.
if grep -qi 'skipped' <<<"$output"; then
  echo 'ERROR: a scheduler test was skipped' >&2
  exit 1
fi
