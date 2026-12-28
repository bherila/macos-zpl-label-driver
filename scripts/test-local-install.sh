#!/usr/bin/env bash
# Called only with the disposable sandbox and verified build from ci-swift.sh.
set -euo pipefail
source_app="${1:?expected freshly built app}"
sandbox="$(mktemp -d "${TMPDIR:-/tmp}/label-install.XXXXXX")"
trap 'rm -rf "$sandbox"' EXIT
name='Label Printer Driver Setup.app'
target="${2:?expected test directory}/Test Applications/$name"
diff -qr "$source_app" "$target"

expect_refusal() {
  local reason="$1" directory="$2" source="$3"
  if INSTALL_DIR="$directory" /usr/bin/xcrun swift scripts/install-local.swift "$source" >"$sandbox/result" 2>&1; then
    echo "Unexpected success instead of $reason" >&2
    exit 1
  fi
  grep -F "$reason" "$sandbox/result"
}

# Empty directories and dangling symlinks are both real existing entries.
mkdir -p "$sandbox/collision/$name"
expect_refusal 'Already exists' "$sandbox/collision" "$source_app"
[[ -d "$sandbox/collision/$name" && ! -e "$sandbox/collision/$name/Contents" ]]
mkdir "$sandbox/links"
ln -s "$sandbox/absent" "$sandbox/links/$name"
expect_refusal 'Already exists' "$sandbox/links" "$source_app"
[[ -L "$sandbox/links/$name" && ! -e "$sandbox/absent" ]]
ln -s "$sandbox/links" "$sandbox/alias"
expect_refusal 'symlinked install directory' "$sandbox/alias" "$source_app"

# Break a nested executable in the disposable copy. The next install must
# refuse it and clean up staging without publishing a partial app.
cp -R "$target" "$sandbox/$name"
printf x >>"$sandbox/$name/Contents/MacOS/label-render-worker"
expect_refusal 'Signature verification failed' "$sandbox/invalid" "$sandbox/$name"
[[ -z "$(ls -A "$sandbox/invalid")" ]]
echo 'PASS: temporary offline app install, collisions, symlinks and signature failure.'
