# Running Dance eJay 4 in Wine

Run `tools/run-wine.sh`. On a clean checkout it needs `Dance_eJay4.iso` and `tools/install-wine.sh` first. The first
start also builds the prefix `.wine/` (1.0 GB). The command returns when the app is closed, then unmounts the image.
To start over, close the app and delete `.wine/`; anything saved inside the app is in there too.

**Observed** 2026-12-23 with Sikarugir Wine 10.0_8 on macOS 27.2.1 (26B131), Apple M1: from a deleted prefix, the one
command reached the main window with `START.MIX` loaded. A second start on the same prefix worked too.
Screenshot: `.re/screenshots/issue3-main-window.png` (main checkout only).

## What the setup does

`tools/wine-setup.sh`, which `run-wine.sh` calls on every start:

1. Creates the prefix with Wine's Mono and Gecko installers disabled.
2. Isolates it: removes every drive except C: and D:, and replaces the links to Desktop, Documents and so on with real
   folders. This is not a sandbox: it only removes the ordinary paths to other files.
3. Mounts the image read-only at `.wine/cdrom`, hidden from Finder, and presents it as D: with drive type `cdrom`.
   The device link `d::` is needed: without it `vol d:` fails with "Invalid function"; with it, the label is `Dance_eJay4`.
4. Copies the whole disc to `C:\eJay\Dance4`, the installer's default path, once. The disc's own installer is not run.

`run-wine.sh` then starts `d_ejay4.exe` in an 800x600 Wine virtual desktop. No 16-bit colour setting was needed.

## Overrides and DLLs

| Setting | Why |
|---|---|
| `winemenubuilder.exe=d` (in `.wine-app/bin/wine`) | keeps Wine from writing outside the project, see `docs/wine.md` |
| `mscoree,mshtml=d`, only while creating the prefix | skips Mono and Gecko, which the main window does not need |
| Nine 2001 Windows DLLs deleted from the copy | Wine has its own; the list is in `wine-setup.sh` |

- No override is needed for the app itself. With the nine DLLs put back it also reached the main window, and Wine still
  loaded its own `msvcrt`, `oleaut32` and `olepro32`. They are left out only as a precaution.
- `MSVBVM50.DLL`, the VB5 runtime, is used from the disc: this Wine build has none.
- No registration step is needed: on its first start the app runs `regsvr32` itself (nine times), and its own
  controls then load from the Windows system folder. `REG.BAT` names `eJay_01.dll` to `eJay_03.dll`, which are not on
  the disc (the files are `eJay_m01.dll` to `eJay_m03.dll`).

## CD check

The app also reached the main window with no D: drive at all, so nothing checked for the CD up to that point.
**Unknown**: whether a check comes later or in another function. The readme calls this disc a server installation
version, which may be why (**inferred**). D: is presented anyway.

## Not tested or left out

- Sound, playback, and every function beyond showing the main window.
- The app's own close button. Closing was tested with a normal close request (`taskkill` without `/f`): the app, Wine
  and the mount all went away.
- The speech installers `spchapi.exe` and `msttsl.exe` were not run, so expect the voice generator not to work.
- The web functions, which may need Gecko.

## Files outside the project

`~/.local/share` and `~/.config` were listed before and after the runs (names, sizes, times). Nothing was added.
The empty `~/.config/menus` left over from issue 2 disappeared at 19:38:46, during the first test session. No command
in these scripts touches it, and what removed it is **unknown**.
