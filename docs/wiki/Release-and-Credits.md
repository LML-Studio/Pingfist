# Release criteria and credits

**1.0.0-apps.4** is a WoW Forever test build. [This tour](https://github.com/LML-Studio/iPeel/blob/main/docs/CITY.md) covers the street map, driver discovery, BonkBay, ClamCents, Daily Crit, Home and playback changes. It extends the [RC1 candidate](https://github.com/LML-Studio/iPeel/blob/main/docs/RC1.md) with [Taxi and DoughDash](Taxi-and-DoughDash.md), [EQuestFax](EQuestFax.md), native Call keys and the [SpotiFight player](SpotiFight.md). The [developer kit](Installation.md) is intended for testing. The [browser storyboard](Storyboard.md) uses sample data. Pingfist [regression checks](https://github.com/LML-Studio/iPeel/blob/main/docs/qa.md) preserve the compact panel's history. The phone needs separate field evidence.

## Before accepting a candidate

Compare the [approved design and the running build](https://github.com/LML-Studio/iPeel/blob/main/docs/PARITY.md). Record new defects with a reproduction. Keep approved differences and open native checks in their existing records. Keep native checks open until tested on the relevant client. The [repository-wide issue count](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue%20is%3Aopen) must be zero. [Check eligibility](https://github.com/LML-Studio/iPeel/blob/main/docs/roadmap.md) again on the exact revision.

Review the [full visit](https://github.com/LML-Studio/iPeel/issues/53), [music at login](https://github.com/LML-Studio/iPeel/issues/89), [KekTok transitions](https://github.com/LML-Studio/iPeel/issues/90) and [Messages badge](https://github.com/LML-Studio/iPeel/issues/91). Recheck the live list at decision time. Only an actual observation can resolve a client question.

## Check this revision

1. Record the full commit and compare the [manifest](https://github.com/LML-Studio/iPeel/blob/main/iPeel/iPeel.toc), version and target. A version label can cover several test kits. In a clean source checkout, run the [contributor checks](https://github.com/LML-Studio/iPeel/blob/main/CONTRIBUTING.md) and the [focused checks](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#offline-checks).
2. [Build the kit](Installation.md#build-from-source) from that commit. Compare a clean extraction with the intended public files. Require 868 files including 69 Lua modules in one iPeel folder. Verify the empty indexes, studio cues, silent loop, five EQuestFax textures including `Media/EQuestFax/Files.tga`, eight Apps tiles, six Daily Crit scenes, two tablet spreads, the PvP Stats tile, all 16 report textures, ten additional story illustrations, both world map textures, the cab marker, the approved offline edition, player controls, font license and Apps notices. Stop on any inventory difference. Keep the converter, reports, test fixtures and personal libraries outside the ZIP. Record its SHA-256.
3. Use the [City checks](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#city-checks) to review disclosure before discovery, client and provider agreement, balance reconciliation, article provenance, time-sensitive reminders, real sound and rendering. Test a clean profile and a separate upgrade on Forever. Record [what the rider, driver, mage and buyer each observed](Validation.md#apps-preview), check reputation against the game, and listen for the difference between Stop and Off. Rehearse [recovery](Installation.md#recovery). A matching archive alone cannot prove any of these results.
4. Compare the gallery, [wiki source](https://github.com/LML-Studio/iPeel/tree/main/docs/wiki) and [release notes](https://github.com/LML-Studio/iPeel/blob/main/CHANGELOG.md) against this revision. Review the [wiki preparation steps](https://github.com/LML-Studio/iPeel/blob/main/tools/README.md) separately. Check the source links, enlarged images and browser routes after any authorized publication.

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

### Review the new material

Compare [the two builds](https://github.com/LML-Studio/iPeel/blob/main/docs/HISTORY.md#same-label-different-phone). The 804-file build predates the new illustrations. Verify the new [PvP art](https://github.com/LML-Studio/iPeel/blob/main/tools/stats-art.cjs) against the packaged textures. Inspect the full [City gallery](https://github.com/LML-Studio/iPeel/blob/main/docs/CITY.md). Keep the newspaper’s sources with the [editorial records](https://github.com/LML-Studio/iPeel/blob/main/tools/news/README.md). Check the dated copy against those sources, keep jokes in Tavern Talk and exclude personal additions from the public build. OpenAI ImageGen supplied the ten original illustrations for this issue of WoW Forever. Use the street atlas artwork only with its reviewed source and permissions. Keep documentation images outside the runtime.

## Credits

Taxi and DoughDash adapt LML Studio's Soulber preview. The [Apps notice](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/NOTICE.txt) credits Anita Lift's Wuber for its travel data and describes interoperability. See the [included license](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/LICENSE).

The [harbor cover](../media/city/hero.png) uses original vector scenery, the project wordmark and offline phone layouts. The [previous storefront](../media/dispatch/hero.png) combines offline Lua screens with the Design 01 wordmark. The earlier [sunset illustration](../media/heart/signal.svg) uses the project's [Design 01 crescent and wordmark outlines](https://github.com/LML-Studio/iPeel/blob/main/design/ipeel/wordmark-dark.svg). Its phone, arrow, valley and heart are original vector artwork for LML Studio. The gallery shows offline layouts with synthetic inputs.

**[LML Studio](https://github.com/LML-Studio/iPeel)** maintains the iPeel project. The earlier Pingfist studies explored separate counts, Warsong gestures, Darkspear timing and the narrow Alterac layout. The approved phone carries the Tel'Abim Mobile mark. The *Counterattack* direction comes from [panel 26 of the design study](https://github.com/LML-Studio/iPeel/blob/main/docs/media/style-26.png).

The artwork and interface sounds are prototype materials. The [sound sampler](https://github.com/LML-Studio/iPeel/blob/main/docs/media/sound-sampler.mp3) features original generated effects edited for the storyboard. The [portrait feedback demo](../media/arcade.mp4) shows the K.O. counter and an allied alert. The [queue demo](../media/queue.mp4) uses fictional match records. Both were recorded from the English storyboard. Review media provenance and reuse permissions before redistributing any assets.

World of Warcraft and its associated names belong to their respective rights holders. iPeel is an independent project. See the [project overview](https://github.com/LML-Studio/iPeel/blob/main/README.md) and [contribution guide](https://github.com/LML-Studio/iPeel/blob/main/CONTRIBUTING.md) for current project information.
