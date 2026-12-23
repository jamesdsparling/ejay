#!/bin/sh
# Start Dance eJay 4 in Wine and wait until it is closed. Sets up the prefix first if needed. See docs/wine-run.md
# Usage: tools/run-wine.sh
set -eu
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
if pgrep -f 'eJay.d_ejay4\.exe' >/dev/null; then echo "Dance eJay 4 is already running" >&2; exit 1; fi
trap 'hdiutil detach -quiet "$main/.wine/cdrom" || true' EXIT
"$(dirname "$0")/wine-setup.sh"
export WINEPREFIX="$main/.wine"
export WINEDEBUG="${WINEDEBUG:--all}"
cd "$main/.wine/drive_c/eJay/Dance4/ejay/eJay"
# The app is made for an 800x600 screen: give it a virtual desktop of that size.
"$main/.wine-app/bin/wine" explorer /desktop=ejay,800x600 'C:\eJay\Dance4\ejay\eJay\d_ejay4.exe' || true
"$main/.wine-app/bin/wineserver" -w
