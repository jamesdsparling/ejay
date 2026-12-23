# The disc

First survey, 2026-12-23. Paths are relative to `.re/disc/` (create it with `tools/extract-disc.sh`).

## Image (observed)

- `Dance_eJay4.iso`: 712,839,168 bytes, 521 files, volume `Dance_eJay4`, dated 2003-04-11, one Mode 2 Form 1 track.
  SHA-256 `40856940ee2291b0c8cb99b4fb07f40c0022e2461744e986711aae5f92aadf8a`. Every sector passed its EDC check.
- CD-Bridge format: `7z` and macOS read it, `bsdtar` does not.

## Program (observed)

All in `ejay/eJay/`, all 32-bit x86.

| File | What it is |
|---|---|
| `d_ejay4.exe` | Main program. Visual Basic 5 compiled to native code, not P-code |
| `d_ejay4_alt.exe` | One byte different: a UTF-16 string at file offset 0x24efc reads `d_ejay3` instead of `d_ejay4` |
| `eJay_m01.dll` to `eJay_m03.dll` | VB5 native-code modules. The main program also names `eJay_m04.dll`, which is not on the disc |
| `install.exe`, `eJ_Explorer.ocx` | VB5 native code |
| `pxd32d5.dll` | Not VB. Imports WINMM and ole32; strings mention PXD/WAV conversion |
| `pxd_kom.dll` | Not VB. Imports `BASSDEC.dll` and WINMM |
| `Vocoder.dll` | Imports DSOUND |
| `fxstudio.dll`, `fader.dll`, `ScratchDLL.dll` | Import only KERNEL32 |
| `animation2.dll` | Imports AVIFIL32 and MSVFW32 |
| other `.ocx` | ActiveX controls that the main program needs registered |
| `msttsl.exe`, `spchapi.exe` | Speech components, installed separately, used by the voice generator |

Inferred: `pxd32d5.dll` is the audio engine and PXD codec, `fxstudio.dll` holds effects.

## Data (observed)

- `ejay/PXD/DANCE40`: 580,038,185-byte sample bank. `tPxD` occurs 5,330 times. The first record has a text header
  (category, name, product), then binary data.
- `ejay/PXD/DANCE40.inf`: text index. Records seem to hold an id, a name, an offset and a length: the entry with
  offset 4607 matches a `tPxD` marker at 4607 in the bank.
- `Mix/*.mix`: demo songs, partly readable text with `#` and `%` separators.
- `ejay/eJay/insttext`, `filelist`, `REG.BAT`: installer strings, files to install, module registration.

## Requirements (observed, from the disc's own readme and FAQ)

- Windows 95 to XP, DirectX 7, 800x600 in 16-bit colour, about 680 MB for a full install.
- The app checks for its CD at start, even after a full install.
- The installer may stop at 97% while the speech components install.
- MP3 export is limited by a demo encoder licence.

## Platform limits

- Wine on Apple Silicon is x86_64, so it runs under Rosetta. Apple says macOS 27 is the last release with general
  Rosetta support; from macOS 28 it remains only for certain older games
  ([Apple](https://support.apple.com/en-ae/102527)). Whether Wine is affected is **unknown**, but plan for it.
- Homebrew disabled its Wine casks on 2026-09-01 because they fail Gatekeeper. Other sources are issue 1.
- VB5 native code is hard to decompile usefully. Inferred: a port should rewrite the UI and reuse only knowledge
  of the audio engine and file formats.

## Unknown

- How the CD check works, and which drive type or volume label it wants.
- Whether anything needs `eJay_m04.dll`.
- The PXD compression scheme and the full MIX grammar.
