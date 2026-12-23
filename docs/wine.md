# Wine build

Chosen 2026-12-23 for macOS 27.2.1 on Apple Silicon (issue 1). Issue 2 installs it. **No build was run for this
choice**: claims about running come from the linked reports, the rest from downloading and inspecting the archives.

## Choice

**Gcenx `wine-stable` 11.0_1**, the unmodified Wine 11.0 stable release.

- URL: <https://github.com/Gcenx/macOS_Wine_builds/releases/download/11.0_1/wine-stable-11.0_1-macos-x64.tar.xz>
- SHA-256: `b50dc50ec7f41d58b115a6b685d4d1315ba3c797bd3aa0f49213f2703cb82388`, 185,303,032 bytes. GitHub's release
  data and [Homebrew's cask](https://formulae.brew.sh/api/cask/wine-stable.json) publish the same value, and the
  download matched it.
- Unpacks to `Wine Stable.app` (682 MB). Put that in `.wine-app/` and run
  `.wine-app/Wine Stable.app/Contents/Resources/wine/bin/wine` from a shell.

Why: it is free, needs no root, brings its own libraries (FreeType, GnuTLS, Mono, Gecko), and is the stable branch,
so there is less change to chase than in the two-weekly 11.x builds. Its known weakness is next.

## Main risk: random crashes in 32-bit programs

Everything on the disc is 32-bit. Under Rosetta, stock Wine can crash or hang when a 32-bit program enters 64-bit
code: the CPU stays in 32-bit mode ([bug 60034](https://bugs.winehq.org/show_bug.cgi?id=60034),
[bug 60494](https://bugs.winehq.org/show_bug.cgi?id=60494)).

- Reported triggers: code rewritten in a page that already ran, and Direct3D setup over OpenGL. One game failed
  27 of 86 launches on 11.0_1, measured on an M4 with macOS 26.6.2, not 27
  ([report](https://github.com/Gcenx/macOS_Wine_builds/issues/172)).
- Wine closed it as a Rosetta bug, "I believe it's fixed in recent versions". It was still reported on macOS 27.0.1
  with Wine 11.18. Whether 27.2.1 fixes it is **unknown**.
- CrossOver has a workaround. Gcenx removed it from 11.0_1 onwards at upstream's request
  ([statement](https://github.com/Gcenx/macOS_Wine_builds/issues/160)) and deleted the older builds.
- **Observed** in `x86_64-windows/wow64cpu.dll`: the workaround's `VirtualApple` check is absent from Gcenx 11.0_1
  and 11.23, and present in Sikarugir 10.0_8, 11.0_2 and CX24.0.7_7. A newer Gcenx build is therefore no cure.

Test this straight after installing: bug 60034 has a 20-line C program (comment of 2026-10-04) that rewrites and reruns
code in one page. Its author reports, from macOS 26.6.2, that affected builds die in the second round. If it fails, or the app crashes with
a fault inside `wow64cpu`, use the runner-up.

## Runner-up

**Sikarugir engine 10.0_8**: Wine 10.0 with the workaround.

- URL: <https://github.com/Sikarugir-App/Engines/releases/download/v1.0/WS12WineSikarugir10.0_8.tar.xz>
- SHA-256: `2a6bcf2a3bf13cddf825599b6bc1e3659cbf71e1282c6d77141a92f6ac8d4c68` (GitHub's release data; download matched)
- Unpacks to `wswine.bundle/`, with `bin/wine` inside. It carries no FreeType or GnuTLS. Those are in
  `Contents/Frameworks` of the project's wrapper template:
  <https://github.com/Sikarugir-App/Template/releases/download/v1.0/Template-1.0.31.tar.xz>, SHA-256
  `39f8d3ee1bfbb6f106cddef7a6106159b49d4ac5427e7f138f1284e7091a81f5` (matched). Inferred: pointing
  `DYLD_FALLBACK_LIBRARY_PATH` at that folder is enough.
- Second because the maintainer says the engines
  ["where never designed to run outside of its own infrastructure"](https://github.com/Sikarugir-App/Sikarugir/issues/295).
  In that same report 10.0_8 did run on its own on macOS 27.0.1, while 11.0_1 started nothing.
- Microphone recording is reported broken in the Wine 10 and 11 engines
  ([report](https://github.com/Sikarugir-App/Sikarugir/issues/325)). This would affect the app's record feature.

Third option: keep Gcenx 11.0_1 and replace only `wow64cpu.dll` with one built from Wine 11.0 plus the CrossOver patch
(attachment 81767 of bug 60034). It applies cleanly to 11.0 and 11.23 (dry run). A reporter fixed 11.16 this way.

## Sources compared

All are free and need no root. "WoW64" means 32-bit programs run without 32-bit macOS support, which no longer exists.

| Source | Version | 32-bit | Signing | Checksum | Maintenance |
|---|---|---|---|---|---|
| [WineHQ packages](https://dl.winehq.org/wine-builds/macosx/download.html) | 5.0 and 5.7 (2020) | Inferred: unusable, too old for this route | 5.0 `.pkg`: Developer ID, certificate expired | SHA-256 | macOS packages stopped at 5.7 |
| [Gcenx](https://github.com/Gcenx/macOS_Wine_builds) stable | 11.0_1, 2026-04-16 | WoW64 | App unsigned, binaries ad hoc | SHA-256 | Active, one volunteer |
| Gcenx devel | 11.23, 2026-12-04 | WoW64 | Same | SHA-256 | About every two weeks |
| [Sikarugir engines](https://github.com/Sikarugir-App/Engines) | 10.0_8, 11.0_2, CX24.0.7_7 | WoW64 with workaround | Binaries ad hoc | SHA-256 | Active, same volunteer |
| [Wine source](https://dl.winehq.org/wine/source/11.0/) | 11.0, 11.23 | WoW64 if built with `--enable-archs=i386,x86_64` | Local build | Signed SHA-512 list | Upstream, active |

- 32-bit support is **observed** for Gcenx and Sikarugir: x86_64 Mac binaries beside an `i386-windows` folder of about
  800 files. The main `wine` binary and `ntdll.so` were checked for signing with `codesign`.
- WineHQ's page lists a SHA-256 for every package. The one for `winehq-stable-5.0.pkg` is
  `de2b23342edfa29a1518d8940992e855d30b3416084964311f184c9fdfb146a5`, and the download matched. `pkgutil
  --check-signature` (not installed) reports a Developer ID Installer signature by Software Freedom Conservancy, "signed
  by a certificate that has since expired". Notarisation is **unknown**: `pkgutil` mentions none, and `stapler validate`
  exited with 66 without a verdict. The 5.7 packages' signatures were not checked.
- None of the Gcenx and Sikarugir builds inspected has a Developer ID signature, so none can be notarised. Homebrew disabled its casks on
  2026-09-01 for this reason, and the maintainer has
  [no paid certificate](https://github.com/Gcenx/macOS_Wine_builds/issues/168). Whether Gatekeeper blocks a
  `curl` download started from a shell is **unknown** until issue 2 runs it.
- On 27.2.1, opening a program through the Wine app in Finder is
  [killed after a second](https://github.com/Gcenx/macOS_Wine_builds/issues/178). Starting `bin/wine` from a shell
  works in that report, so the launcher must do that and stay running.
- Building from source gains only the patch above. It needs a newer Bison than macOS's 2.3, a Windows cross-compiler
  and x86_64 libraries, none of which are installed. Not worth it unless both prebuilt options fail.
- WineHQ's wiki blocks automated reading, so its macOS pages were not consulted.

## After macOS 27

- Every build above is x86_64 and needs Rosetta.
- Apple: from macOS 28, Rosetta stays only for "certain older, unmaintained games that rely on Intel-based frameworks"
  ([support page](https://support.apple.com/en-ae/102527),
  [developer notice](https://developer.apple.com/news/?id=w5ngl9k2)). Neither page mentions Wine. Plan for these
  builds to stop working on macOS 28.
- Wine 11.23 added [ARM64 macOS support](https://github.com/wine-mirror/wine/blob/wine-11.23/ANNOUNCE.md), for macOS 27
  and later. It has no x86 emulator of its own, and its loader must be signed with an embedded provisioning profile
  ([Gcenx](https://github.com/Gcenx/macOS_Wine_builds/issues/180)). Someone there reports 32-bit programs working with
  the FEX emulator and a Developer ID profile. Gcenx ships no such build.
- CodeWeavers announced a CrossOver preview with native ARM64 support on 2026-07-31
  ([blog](https://www.codeweavers.com/blog)). CrossOver is paid, so it is outside this choice.
- So Wine may outlive Rosetta here, but today no free ready-made build does. That is input for issue 7.
