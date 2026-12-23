#!/bin/sh
# Prepare the Wine prefix .wine/ in the main checkout: mount the disc image as CD drive D:, keep the prefix away from
# the user's files and copy the app to C:\eJay\Dance4. Safe to run again. Works from a task worktree.
# Usage: tools/wine-setup.sh. tools/run-wine.sh runs it and unmounts the image afterwards; see docs/wine-run.md
set -eu
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
iso=$main/Dance_eJay4.iso
wine=$main/.wine-app/bin/wine
cd=$main/.wine/cdrom
app=$main/.wine/drive_c/eJay/Dance4
marker=$main/.wine/ejay-setup-done
export WINEPREFIX="$main/.wine"
export WINEDEBUG="${WINEDEBUG:--all}"
[ -f "$iso" ] || { echo "no disc image at $iso" >&2; exit 1; }
[ -x "$wine" ] || { echo "no Wine: run tools/install-wine.sh first" >&2; exit 1; }

# Mono and Gecko are not needed, so don't let Wine install them.
[ -d "$main/.wine/drive_c/windows" ] || WINEDLLOVERRIDES=mscoree,mshtml=d "$wine" wineboot -i

# Isolation, checked on every start. Wine maps Z: to / and links the user folders to the real ones by default.
"$main/.wine-app/bin/wineserver" -w
for link in "$main"/.wine/dosdevices/*; do
  case ${link##*/} in c:) ;; *) rm "$link" ;; esac
done
find "$main/.wine/drive_c/users" -type l | while IFS= read -r link; do rm "$link"; mkdir "$link"; done

# D: is the mounted image. D:: is its device: without it Wine cannot read the volume label.
mkdir -p "$cd"
device() { mount | awk -v m=" on $cd (" 'index($0, m) { print $1 }'; }
[ -n "$(device)" ] || hdiutil attach -quiet -readonly -nobrowse -noautoopen -mountpoint "$cd" "$iso"
dev=$(device)
[ -n "$dev" ] || { echo "$iso did not mount at $cd: is it already mounted elsewhere?" >&2; exit 1; }
ln -s ../cdrom "$main/.wine/dosdevices/d:"
ln -s "/dev/r${dev#/dev/}" "$main/.wine/dosdevices/d::"

if [ ! -f "$marker" ]; then
  (cd "$main/.wine/drive_c" && "$wine" reg add 'HKLM\Software\Wine\Drives' /v d: /d cdrom /f >/dev/null)
  mkdir -p "$app"
  cp -R "$cd/" "$app/"
  chmod -R u+w "$app"
  # Wine has its own versions of these Windows files.
  for f in ASYCFILT.DLL COMCAT.DLL CTL3D32.DLL MSVCIRT.DLL MSVCRT20.DLL Msvcrt.dll Oleaut32.dll Olepro32.dll msxml.dll; do
    rm "$app/ejay/eJay/$f"
  done
  touch "$marker"
fi
echo "prefix ready: $main/.wine"
