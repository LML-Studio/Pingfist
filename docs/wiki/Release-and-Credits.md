# Release criteria and credits

**Current stage** — Interactive design for WoW Forever. The repository contains a browser storyboard and documentation. There is no Pingfist add-on package to install, update or migrate. Keep the source archive outside the game's AddOns directory.

## Before an installable build

| Decision | Evidence needed |
| --- | --- |
| Which features belong in the first build? | A scoped [roadmap](https://github.com/LML-Studio/Pingfist/blob/main/docs/roadmap.md), a fallback for unavailable data and a reproducible example for each accepted behavior |
| Can players find and recover the panel? | Independent checks of the launcher, Settings entry, activation list, command, keybinding, visibility and recovery in the target client |
| Are combat actions dependable? | [Native test records](Validation.md) for channel permissions, flag transitions, timing, protected operations and unavailable inputs |
| Is the package fit to distribute? | A clean installation trial, reviewed media rights and notices, verified file list, manifest, icon assets, update behavior, rollback instructions and a checksum of the exact archive |
| Is a release authorized? | A reviewed revision, known limitations, explicit publication approval and a download verified against that revision |

Treat `/pingfist` as a proposed command until conflicts are checked in a loaded client. A GitHub repository name does not reserve a distribution listing.

## Credits

**[LML Studio](https://github.com/LML-Studio/Pingfist)** maintains the Pingfist project. Player feedback shaped the two independent Farm counts, separate Warsong gestures, Darkspear timing and the narrow Alterac layout. The *Contre-attaque* direction comes from [panel 26 of the design study](https://github.com/LML-Studio/Pingfist/blob/main/docs/media/style-26.png).

The artwork and interface sounds are prototype materials. The [sound sampler](https://github.com/LML-Studio/Pingfist/blob/main/docs/media/sound-sampler.mp3) features original generated effects edited for the storyboard. The gallery and statistics illustrate simulated scenarios. Review media provenance and reuse permissions before redistributing any assets.

World of Warcraft and its associated names belong to their respective rights holders. Pingfist is an independent project. See the [project overview](https://github.com/LML-Studio/Pingfist/blob/main/README.md) and [contribution guide](https://github.com/LML-Studio/Pingfist/blob/main/CONTRIBUTING.md) for current project information.
