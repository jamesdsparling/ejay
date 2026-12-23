# Running Dance eJay 4 in Wine

Run `tools/run-wine.sh`. On a clean checkout it needs `Dance_eJay4.iso` and `tools/install-wine.sh` first. The first
start also builds the prefix `.wine/` (about 1 GB). The command returns when the app is closed.
To start over, close the app and delete `.wine/`; anything saved inside the app is in there too.

**Observed** 2026-12-23 with Sikarugir Wine 10.0_8 on macOS 27.2.1 (26B131), Apple M1: from a deleted prefix, the one
command reached the main window with `START.MIX` loaded.
Screenshot: `.re/screenshots/issue3-main-window.png` (main checkout only).

## What the setup does

`tools/wine-setup.sh`, which `run-wine.sh` calls on every start:

1. Creates the prefix with Wine's Mono and Gecko installers disabled.
2. Isolates it: removes every drive except C:, and replaces the links to Desktop, Documents and so on with real
   folders. This is not a sandbox: it only removes the ordinary paths to other files, and the network stays reachable.
3. Once, mounts the image read-only at `.wine/cdrom`, copies the whole disc to `C:\eJay\Dance4` (the installer's
   default path) and unmounts it. The disc's own installer is not run.
4. Leaves the app's updater and nine Windows DLLs out of that copy, see below.

`run-wine.sh` then starts `d_ejay4.exe` in an 800x600 Wine virtual desktop. No 16-bit colour setting was needed.

## The disc is not needed after setup

The installed app was run with the image presented as CD drive D: (type `cdrom`, label `Dance_eJay4`) and without any
D: drive. Each mode was started 13 times, with one side button clicked per start, under Wine's file and volume trace.

| **Observed** | With the disc | Without the disc |
|---|---|---|
| Main window with `START.MIX` | yes | yes |
| Missing-CD message | none | none |
| Opened: web menu, sample window, hyper generator, both groove generator pages, FX studio, vocoder, voice generator, timestretcher, mixer, booster, animator, file menu | all | all, same content |
| Drive type queries | only C: | only C: |
| References to D: in the trace | none | not applicable |
| Song position moves after Play | not run | yes |

- The captures of the two modes were identical except for moving parts: a running step light, a tooltip and the
  animator picture. Sheets of the first 12: `.re/screenshots/issue3-panels-with-disc.png` and `-without-disc.png`.
- So the normal start has no CD drive. Nothing was patched.
- **Unknown**: whether a function that was not used, such as export, asks for the CD. The disc's FAQ says the app checks
  for it at start; this copy does not. Its readme calls it a server installation version, which may be why (**inferred**).
- To present the disc again, mount the image, link `.wine/dosdevices/d:` to the mount point and `d::` to its
  `/dev/rdiskN`, and set `d:` to `cdrom` in `HKLM\Software\Wine\Drives`. Without `d::`, `vol d:` fails with "Invalid
  function". `wine-setup.sh` removes these links again on every start.

## Updater left out

**Observed**: on every start the app ran `eJWebUpd.exe`, which requested
`http://update.ejay.com/dance4/dance4_004_txt` over plain HTTP. The server answered 403. The file list on the disc names
`dance4_update_004.exe`, so it probably also fetches programs (**inferred**). The setup therefore deletes
`eJWebUpd.exe` from the copy. Afterwards the app started normally and the network trace showed only lookups of this
Mac's own name.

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

## Not tested or left out (issue 8)

- Sound was not captured, and the panels above were only opened, not used.
- The app's own close button. Closing was tested with a normal close request (`taskkill` without `/f`, run on the app's
  own desktop: `wine explorer /desktop=ejay,800x600 taskkill /im d_ejay4.exe`): the app and Wine both ended.
- The speech installers `spchapi.exe` and `msttsl.exe` were not run, so expect the voice generator not to speak.
- The web functions, which may need Gecko.

## Files outside the project

`~/.local/share` and `~/.config` were listed before and after the runs (names, sizes, times). Nothing was added.
