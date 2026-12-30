# ejay

Scripts that run Dance eJay 4, a Windows music program from 2001, on an Apple silicon Mac with Wine.

You need your own disc image of Dance eJay 4. No part of the program, its samples or its songs is in this repository.

## Use

Needs macOS with Rosetta 2. Put the disc image in this folder as `Dance_eJay4.iso`, then:

```sh
tools/install-wine.sh     # download a fixed Wine build, check it and unpack it to .wine-app/
tools/run-wine.sh         # start the program; the first start also sets it up in .wine/ (about 1 GB)
```

Nothing is installed outside this folder. Anything you save inside the program is in `.wine/`, so copy it out before you
delete that folder. Only one edition of the disc has been tested; `tools/extract-disc.sh` tells you whether yours
is the same.

## Status

Opening, playing and saving songs and exporting to WAV work. Placing samples has not been tested
([docs/wine-results.md](docs/wine-results.md)). The program's own updater is left out.

Wine needs Rosetta, which Apple is limiting from macOS 28, so this may stop working there
([docs/decision.md](docs/decision.md)).

Not affiliated with eJay.

## Licence

Copyright © 2026 James Sparling. Free software under the [GNU General Public License v3.0](LICENSE) only: you may use,
change and share it, and anything you publish that is based on it must be under the same licence, with its source.
