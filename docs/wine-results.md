# What works under Wine

Tested 2026-12-23 with the build and prefix from `docs/wine-run.md`, in a separate copy of the prefix. On the same day
James said the app works for him and that extensive testing isn't needed, so testing stopped early. What was not
reached is listed at the end.

## Results

| Feature | Result | Evidence |
|---|---|---|
| Start | works, **observed** | main window with `START.MIX` |
| Open a song | works, **observed** | `START.MIX` and 8 of the 11 other demo songs opened through Load Mix |
| Play a song | works, **observed** as far as Wine's sound output | `START.MIX` (37 s) and 7 demo songs (20 s each) recorded, see below |
| Sound from the speakers | works, **reported by James** 2026-12-23 | he hears the music when he runs the app |
| Bottom button row visible | yes, **reported by James** 2026-12-23 | he sees GROOVE, "..." and WAVE; dev-1 **observed** the full 800x600 macOS window |
| Export to WAV | works, **observed** | 7 demo songs, twice each, see below |
| Save and reopen | works, **observed** | see below |
| Place samples | **not tested**, James's decision | |

## Playback

The recordings are of what the app hands to Wine's sound output (48 kHz stereo), made inside the app's process.

- All eight contain sound. While they played, buffers arrived at most 25 ms apart and never ran late.
- There is no silent gap with an abrupt edge, which is what a dropout would look like. Two songs have a few natural-looking
  pauses of 3 to 9 ms.
- `Camper 2001` goes up to 3.5 dB over full scale, so its loudest peaks may clip. `START.MIX` goes 0.2 dB
  over. The other six stay below full scale.
- During an export the app keeps a sound output stream open but sends only silence. In one of the 14 exports
  (`Moon is bleeding`, the second) that silent stream was late once, with a 54 ms pause. The exported file has no
  matching gap.

## WAV export

16-bit, 44.1 kHz stereo, written in about 6 to 13 seconds per song.

| Song | Length | Samples that differ between two exports | Largest difference (full scale = 1) |
|---|---|---|---|
| 5 days to go | 100.9 s | 2 of 4,450,208 | 0.003 |
| Camper 2001 | 84.9 s | 75 of 3,744,964 | 0.13 |
| Deep house monotonic | 94.3 s | 0 | 0 |
| Elephants birthday | 101.9 s | 11,091 of 4,495,541 | 0.21 |
| Love will last forever | 123.4 s | 0 | 0 |
| Moon is bleeding | 175.8 s | 649 of 7,750,933 | 0.13 |
| seventh step | 104.9 s | 6 of 4,626,132 | 0.02 |

- None is silent and none has a gap with an abrupt edge.
- The two exports of a song always have the same length. The cause of the small differences is **unknown**, also
  whether they happen on Windows. They were not investigated further, on the supervisor's instruction.
- Camper 2001, Elephants birthday and Moon is bleeding reach full scale often (77, 513 and 399 short runs), so they
  clip slightly. Whether that is in the original songs is **unknown**.

## Save and reopen

`Smooth club dawn.mix` was saved unchanged under a new name, `start.mix` was opened, then the saved copy was reopened.
The window was pixel-identical to the one before saving, apart from the song name. That covers the first 22 bars and 16
tracks; the captures miss the bottom 30 pixels of the window. Saving a song that was edited was not tested.

## Not tested, James's decision

- Placing samples and any other editing.
- The demo songs `Summer night at the beach`, `the goldfish` and `welmix`; `Smooth club dawn` was opened but not played.
- Recording, effects, vocoder, drum pad, scratch, voice generator (its speech components are not installed), hyper
  generator, timestretcher, booster, mixer, animator. Issue 3 opened most of these windows without using them.
- MP3 export (the menu offers Export Mix and Export Video), video export, importing samples, the web functions.

## Verdict for issue 7

No core feature failed. Start, open and play, save and reopen, and export to WAV work. Placing samples is the one core
feature without a test, and James accepted the app as working without it. So nothing here calls for a native port, and
**Wine is the answer** under issue 7's rule, on that basis. If placing samples turns out not to work, that is a Wine
fix to file first.

## Evidence

Main checkout only, not committed: captures and logs in `.re/issue8/`, exports in `.re/wine-test/drive_c/out/`,
recordings in `.re/wine-test/drive_c/cap/`, test scripts in `.re/tools/drive/`.
