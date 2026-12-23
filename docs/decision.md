# Decision: Wine, no native port

Decided 2026-12-23 under the rule in issue 7: if the core features work under Wine, Wine is the answer.

**Dance eJay 4 runs under Wine. No native port is started.** Issues 4, 5 and 6 (port work) stay parked with
`needs-human: yes`.

## Basis

From the tests in `docs/wine-results.md`:

- Start, opening and playing songs, saving and reopening, and export to WAV work (**observed**). James reported that
  he hears the music and sees the bottom button row.
- **Placing samples was not tested.** James said he is satisfied with the app and wants no extensive testing. So the
  rule is applied to the core features that were tested, and none of them failed.
- No follow-up fix issues were filed, because nothing tested failed. Features outside the core list are mostly
  untested; `docs/wine-results.md` lists them.

## What would reopen this

- If placing samples or another core feature turns out to fail, file a Wine fix first. A failure is not by itself a
  reason for a port. Only two failed fix issues for the same feature lead to one.
- A port would mean a new macOS UI and audio engine that read the original samples and songs. Issues 4, 5 and 6 would
  come first.

## Known limit: Rosetta

Wine runs under Rosetta on Apple Silicon. Apple says macOS 27 is the last release with general Rosetta support; from
macOS 28 it remains only for certain older games. Whether Wine is affected is **unknown** (see `docs/disc.md`). Under
the rule this is not by itself a reason to start a port, but it is a risk to check before upgrading to macOS 28.
