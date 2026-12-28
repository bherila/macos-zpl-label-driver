#!/usr/bin/env bash
# Builds an installer package for one print queue that DISCARDS every job. Building it installs nothing.
# The package is unsigned (DECISIONS.md D16) and its programs are signed ad hoc.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] || { echo 'ERROR: an Apple Silicon Mac is required' >&2; exit 2; }
[[ $# -eq 0 ]] || { echo "Usage: $0" >&2; exit 2; }
[[ ! -L artifacts ]] || { echo 'ERROR: refusing a symlinked artifacts folder' >&2; exit 2; }

id='io.github.bherila.macos-zpl-label-driver.test-queue'
root='/Library/Printers/LabelPrinterDriver-TestQueue'
version="0.0.$(git rev-list --count HEAD)"
export MACOSX_DEPLOYMENT_TARGET=26.0
# Bash ignores errexit inside $( ), so a failed build must return, or an older program would be packaged.
built() {
  local folder
  xcrun swift build --package-path "Packages/$1" --configuration release --product "$2" >&2 || return 1
  folder="$(xcrun swift build --package-path "Packages/$1" --configuration release --show-bin-path)" || return 1
  echo "$folder/$2"
}
filter="$(built LabelCore labelcapture-filter)"
tool="$(built LabelMac label-queue-installer)"

mkdir -p artifacts
work="$(mktemp -d "$PWD/artifacts/test-queue-pkg.XXXXXX")"
support="$work/files/Library/Printers/LabelPrinterDriver-Coordination"
mkdir -p "$support" "$work/scripts/payload"
cp "$tool" "$support/label-queue-installer"
cp "$filter" "$work/scripts/payload/labelcapture-filter"
cp scripts/pkg/preinstall scripts/pkg/postinstall "$work/scripts/"
awk -v filter="$root/labelcapture-filter" '
  /^\*cupsFilter2: / { sub(/ -"$/, " " filter "\"") }
  { print }
' experiments/cups-probe/labelprobe-native.ppd >"$work/scripts/payload/label.ppd"
/usr/bin/cupstestppd -q -W filters "$work/scripts/payload/label.ppd"

chmod 0755 "$work/files/Library" "$work/files/Library/Printers" "$support/label-queue-installer" \
  "$work/scripts/payload" "$work/scripts/payload/labelcapture-filter" "$work/scripts/"{preinstall,postinstall}
chmod 0700 "$support"
chmod 0644 "$work/scripts/payload/label.ppd"
for program in "$support/label-queue-installer" "$work/scripts/payload/labelcapture-filter"; do
  codesign --force --sign - --timestamp=none "$program"
  codesign --verify --strict "$program"
done

# Keeps extended attributes out of the package.
export COPYFILE_DISABLE=1
pkgbuild --root "$work/files" --scripts "$work/scripts" --identifier "$id" --version "$version" \
  --install-location / --ownership recommended "$work/component.pkg" >&2
sed -e "s/@PACKAGE_ID@/$id/g" -e "s/@VERSION@/$version/g" scripts/pkg/distribution.xml >"$work/distribution.xml"
package="$work/Label Test Queue.pkg"
productbuild --distribution "$work/distribution.xml" --package-path "$work" "$package" >&2
printf '%s\n' "$package"
