#!/bin/sh
# Prepare the Wine prefix .wine/ in the main checkout: keep it away from the user's files and copy the app from the
# disc image to C:\eJay\Dance4. Safe to run again. Works from a task worktree.
# Usage: tools/wine-setup.sh. tools/run-wine.sh runs it on every start; see docs/wine-run.md
set -eu
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
iso=$main/Dance_eJay4.iso
wine=$main/.wine-app/bin/wine
cd=$main/.wine/cdrom
app=$main/.wine/drive_c/eJay/Dance4
marker=$main/.wine/ejay-setup-done
export WINEPREFIX="$main/.wine"
export WINEDEBUG="${WINEDEBUG:--all}"
[ -x "$wine" ] || { echo "no Wine: run tools/install-wine.sh first" >&2; exit 1; }

# Mono and Gecko are not needed, so don't let Wine install them.
[ -d "$main/.wine/drive_c/windows" ] || WINEDLLOVERRIDES=mscoree,mshtml=d "$wine" wineboot -i

# Isolation, checked on every start. Wine maps Z: to / and links the user folders to the real ones by default.
"$main/.wine-app/bin/wineserver" -w
for link in "$main"/.wine/dosdevices/*; do
  case ${link##*/} in c:) ;; *) rm "$link" ;; esac
done
find "$main/.wine/drive_c/users" -type l | while IFS= read -r link; do rm "$link"; mkdir "$link"; done

# The image is mounted only for the copy: the app does not look for its CD (docs/wine-run.md).
if [ ! -f "$marker" ]; then
  [ -f "$iso" ] || { echo "no disc image at $iso" >&2; exit 1; }
  mkdir -p "$cd" "$app"
  trap 'hdiutil detach -quiet "$cd" || true' EXIT
  hdiutil attach -quiet -readonly -nobrowse -noautoopen -mountpoint "$cd" "$iso"
  [ -d "$cd/ejay/eJay" ] || { echo "$iso did not mount at $cd: is it already mounted elsewhere?" >&2; exit 1; }
  cp -R "$cd/" "$app/"
  chmod -R u+w "$app"
  # Wine has its own versions of these Windows files.
  for f in ASYCFILT.DLL COMCAT.DLL CTL3D32.DLL MSVCIRT.DLL MSVCRT20.DLL Msvcrt.dll Oleaut32.dll Olepro32.dll msxml.dll; do
    rm -f "$app/ejay/eJay/$f"
  done
  # The app runs this updater on every start. It asks update.ejay.com for updates over plain HTTP.
  rm -f "$app/ejay/eJay/eJWebUpd.exe"
  touch "$marker"
fi
echo "prefix ready: $main/.wine"
