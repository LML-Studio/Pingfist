# Release criteria and credits

**1.0.0-apps.1** is a WoW Forever test build. It extends the [RC1 candidate](https://github.com/LML-Studio/iPeel/blob/main/docs/RC1.md) with native Call keys and the [Apps folder](Media.md#apps). The [developer kit](Installation.md) is intended for testing. The [browser storyboard](Storyboard.md) shows the earlier flow. Pingfist [regression checks](https://github.com/LML-Studio/iPeel/blob/main/docs/qa.md) preserve the compact panel's history. The phone needs separate field evidence.

## Before accepting a candidate

Compare the [approved design and the running build](https://github.com/LML-Studio/iPeel/blob/main/docs/PARITY.md). Record new defects with a reproduction. Keep approved differences and open native checks in their existing records. Keep native checks open until tested on the relevant client. The [repository-wide issue count](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue%20is%3Aopen) must be zero. [Check eligibility](https://github.com/LML-Studio/iPeel/blob/main/docs/roadmap.md) again on the exact revision.

## Before a public release

| Decision | Evidence needed |
| --- | --- |
| Which features belong in the first build? | A scoped [roadmap](https://github.com/LML-Studio/iPeel/blob/main/docs/roadmap.md), a fallback for unavailable data and a reproducible example for each accepted behavior |
| Can players find and recover the panel? | Independent checks of the launcher, Settings entry, activation list, command, keybinding, visibility and recovery in the target client |
| Are combat actions dependable? | [Native test records](Validation.md) for channel permissions, flag transitions, timing, protected operations and unavailable inputs |
| Is the package fit to distribute? | A clean installation trial, reviewed media rights and notices, verified file list, manifest, icon assets, update behavior, rollback instructions and a checksum of the exact archive |
| Is a release authorized? | A reviewed revision, known limitations, explicit publication approval and a download verified against that revision |

Test the command and its fallback with the player’s actual add-on list. A GitHub repository name does not reserve a distribution listing.

## Media boundary

SpotiFight includes three short originals by the fictional Innkeepers, generated with OpenAI Sound. Imported tracks and populated indexes stay private. Keep the optional [desktop converter](https://github.com/LML-Studio/iPeel/blob/main/tools/SpotiFight/README.md) separate. The developer kit uses a non-vocal K.O. cue and the studio Shield and Call effects for Warhorn and Charge. Player-supplied sounds and their conversions stay private. Public archives use distributable alternatives. Browser videos use the public effects only. The font travels with its license. [Credits, rights and permissions](https://github.com/LML-Studio/iPeel/blob/main/NOTICE.md).

## Credits

The integrated travel and food apps adapt LML Studio's Soulber preview. The [Apps notice](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/NOTICE.txt) credits Anita Lift's Wuber for its travel data and describes interoperability. See the [included license](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/LICENSE).

The [storefront](../media/one/hero.png) combines offline Lua screens with the Design 01 wordmark. The earlier [sunset illustration](../media/heart/signal.svg) uses the project's [Design 01 crescent and wordmark outlines](https://github.com/LML-Studio/iPeel/blob/main/design/ipeel/wordmark-dark.svg). Its phone, arrow, valley and heart are original vector artwork for LML Studio. The gallery shows offline layouts with synthetic inputs.

**[LML Studio](https://github.com/LML-Studio/iPeel)** maintains the iPeel project. The earlier Pingfist studies explored separate counts, Warsong gestures, Darkspear timing and the narrow Alterac layout. The approved phone carries the Tel'Abim Mobile mark. The *Counterattack* direction comes from [panel 26 of the design study](https://github.com/LML-Studio/iPeel/blob/main/docs/media/style-26.png).

The artwork and interface sounds are prototype materials. The [sound sampler](https://github.com/LML-Studio/iPeel/blob/main/docs/media/sound-sampler.mp3) features original generated effects edited for the storyboard. The [portrait feedback demo](../media/arcade.mp4) shows the K.O. counter and an allied alert. The [queue demo](../media/queue.mp4) uses fictional match records. Both were recorded from the English storyboard. Review media provenance and reuse permissions before redistributing any assets.

World of Warcraft and its associated names belong to their respective rights holders. iPeel is an independent project. See the [project overview](https://github.com/LML-Studio/iPeel/blob/main/README.md) and [contribution guide](https://github.com/LML-Studio/iPeel/blob/main/CONTRIBUTING.md) for current project information.
