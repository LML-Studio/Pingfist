# Release criteria and credits

> **Forever alpha.12** · The browser identity review leaves the repository, package, saved data and license unchanged. Names require a separate selection and availability review. [Phone guide](Storyboard.md)

**Current stage** - Source alpha for WoW Forever. The [developer kit](Installation.md) is available for local evaluation. The [browser storyboard](Storyboard.md) remains entirely simulated. The first [QA pass](https://github.com/LML-Studio/Pingfist/blob/main/docs/qa.md) found eight defects. The next build added fixes and strict regression checks. Field verification remains open. No public game package has been released.

## Before an RC

Compare the [approved design and the running build](https://github.com/LML-Studio/Pingfist/blob/main/docs/PARITY.md). File an issue for every difference, unknown or proposed change. Review each outcome with the owner. Keep native checks open until tested on the relevant client. The [repository-wide issue count](https://github.com/LML-Studio/Pingfist/issues?q=is%3Aissue%20is%3Aopen) must be zero. [Check eligibility](https://github.com/LML-Studio/Pingfist/blob/main/docs/roadmap.md) again on the exact revision.

## Before a public release

| Decision | Evidence needed |
| --- | --- |
| Which features belong in the first build? | A scoped [roadmap](https://github.com/LML-Studio/Pingfist/blob/main/docs/roadmap.md), a fallback for unavailable data and a reproducible example for each accepted behavior |
| Can players find and recover the panel? | Independent checks of the launcher, Settings entry, activation list, command, keybinding, visibility and recovery in the target client |
| Are combat actions dependable? | [Native test records](Validation.md) for channel permissions, flag transitions, timing, protected operations and unavailable inputs |
| Is the package fit to distribute? | A clean installation trial, reviewed media rights and notices, verified file list, manifest, icon assets, update behavior, rollback instructions and a checksum of the exact archive |
| Is a release authorized? | A reviewed revision, known limitations, explicit publication approval and a download verified against that revision |

Test the command and its fallback with the player’s actual add-on list. A GitHub repository name does not reserve a distribution listing.

## Media boundary

The developer kit uses a non-vocal K.O. cue and the studio Shield and Call effects for Warhorn and Charge. The player-supplied K.O., Warhorn and Charge recordings and all of their conversions stay private. Browser videos use the public effects only. The font travels with its license. [Credits, rights and permissions](https://github.com/LML-Studio/Pingfist/blob/main/NOTICE.md).

## Credits

**[LML Studio](https://github.com/LML-Studio/Pingfist)** maintains the Pingfist project. Player feedback shaped the two independent Farm counts, separate Warsong gestures, Darkspear timing and the narrow Alterac layout. The *Counterattack* direction comes from [panel 26 of the design study](https://github.com/LML-Studio/Pingfist/blob/main/docs/media/style-26.png).

The artwork and interface sounds are prototype materials. The [sound sampler](https://github.com/LML-Studio/Pingfist/blob/main/docs/media/sound-sampler.mp3) features original generated effects edited for the storyboard. The [portrait feedback demo](../media/arcade.mp4) shows the K.O. counter and an allied alert. The [queue demo](../media/queue.mp4) uses fictional match records. Both were recorded from the English storyboard. Review media provenance and reuse permissions before redistributing any assets.

World of Warcraft and its associated names belong to their respective rights holders. Pingfist is an independent project. See the [project overview](https://github.com/LML-Studio/Pingfist/blob/main/README.md) and [contribution guide](https://github.com/LML-Studio/Pingfist/blob/main/CONTRIBUTING.md) for current project information.
