#!/usr/bin/env bash
# Installs and uninstalls the test queue's package for real and compares the system before and after.
# It changes the system, so it runs only on a throwaway GitHub-hosted VM (DECISIONS.md D15). The queue
# discards its jobs.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

if [[ "${GITHUB_ACTIONS:-}" != true || "${RUNNER_ENVIRONMENT:-}" != github-hosted || "$(uname -s)" != Darwin ]]; then
  echo 'ERROR: this changes the system and runs only on a GitHub-hosted Mac' >&2
  exit 2
fi
fail() { echo "ERROR: $*" >&2; sudo -n tail -60 /var/log/install.log >&2 || true; exit 1; }

package="$(bash scripts/make-test-queue-pkg.sh | tail -1)"
[[ -f "$package" ]] || fail 'no package was built'
work="$(mktemp -d "$RUNNER_TEMP/queue-pkg.XXXXXX")"
support=/Library/Printers/LabelPrinterDriver-Coordination
root=/Library/Printers/LabelPrinterDriver-TestQueue
tool="$support/label-queue-installer"

snapshot() {
  {
    echo '== queues'; lpstat -v 2>&1 || true; lpstat -d 2>&1 || true
    echo '== receipts'; pkgutil --pkgs | sort
    echo '== printer files'; sudo -n find /Library/Printers -mindepth 1 -exec stat -f '%N %Su:%Sg %Sp %z' {} + | sort
    # Two scheduler files change with any added and removed queue: the number of the next queue
    # advances, and printers.conf.O is a backup (ADR 0005 A5).
    echo '== scheduler files'
    sudo -n find /private/etc/cups -type f ! -name 'printers.conf*' -exec shasum -a 256 {} + | sort -k 2
    echo '== printers.conf'; sudo -n cat /private/etc/cups/printers.conf 2>/dev/null | grep -v -e '^#' -e '^NextPrinterId ' || true
  } >"$1"
}
unchanged() {
  # The scheduler writes its files some seconds after a change.
  for _ in $(seq 24); do
    snapshot "$work/after"
    if cmp -s "$work/before" "$work/after"; then echo "ok: $1"; return; fi
    sleep 5
  done
  diff "$work/before" "$work/after" >&2 || true
  fail "$1: the system is not as it was"
}
# Waits until a snapshot shows every trace of an installation. The scheduler writes printers.conf
# about half a minute late, so without this an uninstall could be compared before anything was written.
seen_in_snapshot() {
  local missing trace
  for _ in $(seq 24); do
    snapshot "$work/installed"
    missing=''
    for trace in "device for $1" 'io.github.bherila.macos-zpl-label-driver.test-queue' "$tool" "$root/label.ppd" \
      "/private/etc/cups/ppd/$1.ppd" "<Printer $1>"; do
      grep -qF -- "$trace" "$work/installed" || missing+=" $trace"
    done
    [[ -n "$missing" ]] || return 0
    sleep 5
  done
  fail "the snapshot does not show$missing"
}
test_queue() { lpstat -v | sed -n 's/^device for \(LabelTestQueue_[0-9a-f]\{32\}\): \/\/\/dev\/null$/\1/p'; }
install_package() { sudo -n installer -pkg "$1" -target / 2>&1; }

snapshot "$work/before"

# A package whose filter is not signed must fail and leave nothing.
pkgutil --expand "$package" "$work/expanded"
echo 'not a program' >"$work/expanded/component.pkg/Scripts/payload/labelcapture-filter"
pkgutil --flatten "$work/expanded" "$work/damaged.pkg"
if install_package "$work/damaged.pkg"; then fail 'a damaged package installed'; fi
unchanged 'a damaged package leaves nothing'

install_package "$package" || fail 'the package did not install'
queue="$(test_queue)"
[[ -n "$queue" && "$queue" != *$'\n'* ]] || fail 'there is not exactly one test queue'
codesign --verify --strict "$root/labelcapture-filter" || fail 'the installed filter is not signed'
[[ "$(sudo -n stat -f '%Su:%Sg %Lp' "$support" "$tool" "$root" "$root/labelcapture-filter" "$root/label.ppd" "$root/OWNERSHIP")" \
  == $'root:wheel 700\nroot:wheel 755\nroot:wheel 755\nroot:wheel 755\nroot:wheel 644\nroot:wheel 644' ]] ||
  fail 'the installed files do not have the planned owners and permissions'
[[ "$(lpstat -p "$queue")" == *disabled* ]] || fail 'the new queue is not stopped'
seen_in_snapshot "$queue"
echo "ok: installed $queue"

if install_package "$package"; then fail 'it installed twice'; fi
lpstat -v "$queue" >/dev/null || fail 'the refused second installation changed the first'
sudo -n test -x "$tool" || fail 'the refused second installation removed the uninstaller'
echo 'ok: a second installation is refused'

sudo -n cupsaccept "$queue"
lp -d "$queue" -H hold Fixtures/generated/letter-one.pdf >/dev/null
if sudo -n "$tool" uninstall; then fail 'it uninstalled a queue that has a job'; fi
lpstat -v "$queue" >/dev/null || fail 'the refused uninstall changed the queue'
cancel -a "$queue"
echo 'ok: a queue with a job is kept'

if "$tool" uninstall 2>/dev/null; then fail 'it uninstalled without administrator rights'; fi
sudo -n "$tool" uninstall || fail 'it did not uninstall'
unchanged 'uninstalling restores the system'

# What an uninstall leaves if it is interrupted at its last step.
sudo -n mkdir -m 700 "$support"
install_package "$package" || fail 'it did not install again'
seen_in_snapshot "$(test_queue)"
sudo -n "$tool" uninstall || fail 'it did not uninstall again'
unchanged 'installing again after an uninstall works'
