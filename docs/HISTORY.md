# From Pingfist to iPeel

**How did the button for calling reinforcements end up hailing a taxi?** In the first design, a defender at Farm needed to say how many opponents were coming and how many friends to send. Four maps and 140 interface studies later, the best place for a Call button turned out to be a phone. The cab came much later. The bananas were a separate decision.

[Player changelog](../CHANGELOG.md) · [Field guide](wiki/Home.md) · [Design decisions](decisions.md) · [What to test today](PLAYTEST.md)

The commit archive runs through [`ac8c565`](https://github.com/LML-Studio/iPeel/commit/ac8c5650cc078361db24bab2967072303222304f), the first **1.0.0-apps.2** revision. It covers all 32 [pull requests](https://github.com/LML-Studio/iPeel/pulls?q=is%3Apr+is%3Amerged) in that history. All 32 merged. Dates use UTC, by merge for a pull request and by commit for other changes. A commit link on its own identifies work outside a separate pull request. These dates track source changes. They do not establish a release date or a pass in Forever.

## 2 January 2027 · Apps 4

A field report after [Apps 3](https://github.com/LML-Studio/iPeel/commit/f103d3afcbaa3c0c61208be9d272262c019b230c) described no release tablet on reload. The test desk reproduced a missing loading-screen event, an incomplete instance reading and a long queue. Any one could leave the old edition waiting. The evidence does not identify which occurred in the game.

The tablet now uses its own short world-entry timer. A queue can coexist with the tablet. An invitation or combat takes priority. The tablet restores its spread, checkbox and minimized state after an interruption. The selected Call symbol now has a dark fill. The reminder uses the available command alias. [Test the tablet](wiki/Whats-New.md) in the actual client.

## 2 January 2027 · Apps 3

The [previous public build](https://github.com/LML-Studio/iPeel/commit/fb05da5c8534a2b5703a8da70741dcbf5e8e0f9e) had 830 files. The phone then gained music side keys, exterior unread alerts and pickup timers, a local radio, meal ordering by kitchen, an illustrated update tablet and five match stories. Two tablet spreads and six newspaper scenes took it to 838. Three films and two scanner sounds took it to 868. Those local builds shared the old version string.

The player saw cabs appear without a second window and could open a fare on the map. The same trial found empty kitchens until the other window opened, hard-to-read Call symbols, the earlier humor desk and a missing edition. The [current checklist](PLAYTEST.md#apps-4-in-town) repeats those paths. The new version separates the dismissal preference from the older builds. No saved matches or articles need to be reset.

The map keeps the original road graph. A flat street treatment replaces relief in both themes. The second desk now leads with three new pieces in ten languages. Crime News uses the same saved outcomes. The browser edition has 23 shorts and local examples of the new menus. Its seller replies cannot validate the game network.

### Parallel work checked

The three branch tips left outside the main commit graph each have an identical Git tree in its history. The one-match review matches [the town revision](https://github.com/LML-Studio/iPeel/commit/4488c33), Pocket Studio matches [the tablet revision](https://github.com/LML-Studio/iPeel/commit/641e796) and First Glance matches [the unread revision](https://github.com/LML-Studio/iPeel/commit/74c0544). The original humor desk was still present in the working phone. The new stories are an editorial update.

## Same label, different phone

**31 December 2026** · [`ac8c565`](https://github.com/LML-Studio/iPeel/commit/ac8c5650cc078361db24bab2967072303222304f) brought the outdoor atlas and taxi search, BonkBay, ClamCents, The Daily Crit, the SpotiFight widget, stacked message previews and personal pickup reminders to main. [The original cover](media/city/hero.png) shows the earlier newspaper. That kit had 804 files and 69 Lua modules.

The [next test build](../CHANGELOG.md) keeps **1.0.0-apps.2** and all 69 modules. Sixteen PvP textures and ten newspaper illustrations bring the kit to **830 files**. Look for [four illustrated Stats tabs](wiki/Queue.md), the five-section report and **Troll News**. The same update revises Taxi compatibility, the selected partner's milestones and the wallet's handling of an uncertain balance. Identify a specific test by its source commit and kit digest. Native verification remains open.

## The long way to town

**31 December 2026** · Three versions of the Call gesture matter here. The player confirmed that the separate buttons sent messages. The controls **inside the phone** still needed their own test. Use the [current call guide](wiki/Controls.md#who-hears-a-call) for the actual tap sequence.

| Source | What changed |
| --- | --- |
| [#85](https://github.com/LML-Studio/iPeel/pull/85) · [`8cd9f35`](https://github.com/LML-Studio/iPeel/commit/8cd9f3568f669714329a7bf8e6b9da6643c60d02) | **1.0.0-rc.1** gave the smaller phone a two-way fictional inbox, milestone photos, clearer Match consent, 20 KekTok shorts and a SpotiFight player. The [early review](https://github.com/LML-Studio/iPeel/pull/85#issuecomment-8228026264) covered [`6015c02`](https://github.com/LML-Studio/iPeel/commit/6015c02576de12c3655f573da21bf231c2d7d90f). Music and the later clip work arrived at [`65ab209`](https://github.com/LML-Studio/iPeel/commit/65ab209ba3bda7fe8c7944bffc65b9f31756c699). |
| [`aff3381`](https://github.com/LML-Studio/iPeel/commit/aff33818658ef5d3c1d5e17fc8f7ca238f22fcd4) · [`6cabd5d`](https://github.com/LML-Studio/iPeel/commit/6cabd5d995d2928458152c4751a4a0152006129c) | The RC merged into the signature branch first. The first commit here took that result to main. The second expanded the illustrated guide with a looping clip and the house band. [RC1 gallery and package history](RC1.md). |
| [#86](https://github.com/LML-Studio/iPeel/pull/86) · [`f69da48`](https://github.com/LML-Studio/iPeel/commit/f69da48f6b8ca65feb163913f9f508a9d8cdc2c3) | Incoming calls gained battleground routing and conditional raid warnings. A blocked send could offer a manual draft. A later Darkspear test still failed. The precise missed click was unknown. |
| [#87](https://github.com/LML-Studio/iPeel/pull/87) · [`7471ebf`](https://github.com/LML-Studio/iPeel/commit/7471ebf5553ceb2c944c0c141bf52900e117f568) | Independent macro keys prepared before combat kept a route available at all five Darkspear sites even without ownership data. The [next review](https://github.com/LML-Studio/iPeel/pull/88) records a successful player send from those separate controls. |
| [#88](https://github.com/LML-Studio/iPeel/pull/88) · [`8722049`](https://github.com/LML-Studio/iPeel/commit/87220497b91378e041e1ddb5fa04f5ec56f0fae1) | **1.0.0-apps.1** moved the keys inside Call, removed the separate row and added Soulber and DoughDash alongside the two media apps. The integrated path needs its own field evidence. |
| [`d58ac97`](https://github.com/LML-Studio/iPeel/commit/d58ac97e6836f6a4ad8ec11ae0b98f829363dfed) | Both browser builds began reading their version from the Forever manifest. A shared label can describe different revisions. |
| [`a718983`](https://github.com/LML-Studio/iPeel/commit/a718983c97aa6af182b3bd1929388a352246769c) | Larger grouped counts replaced rows of individual numbers. SpotiFight gained an instance mix, a new icon and control of the soundtrack during playback. |
| [`c62912c`](https://github.com/LML-Studio/iPeel/commit/c62912cd163b437e5dd4f7cf214571836bd6561e) | In town, Call gained a Taxi route. Drivers could review their destination and fare. EQuestFax put a fictional credit score next to real standings. SpotiFight split a quiet Stop from switching the player off. |
| [`0ac2fcb`](https://github.com/LML-Studio/iPeel/commit/0ac2fcb3c39fe065a261da23d22913827b12f379) · [`0dc4cf1`](https://github.com/LML-Studio/iPeel/commit/0dc4cf164c8e6d8ff4307deb22928ca4ab67d346) | Two **browser** fixes kept Back reachable on a wrapped DoughDash receipt and made room for score details and stopped music controls with wide fonts. Both retained the same Forever version. |

## Four betas and a banana

| Date in 2026 | Source | Why it mattered |
| --- | --- | --- |
| 28 Dec | [#66](https://github.com/LML-Studio/iPeel/pull/66) · [`59879a5`](https://github.com/LML-Studio/iPeel/commit/59879a51617dd61d386955262f147ce02203ea24) | **0.9.0-beta.1** made the phone the default in Forever. Call and Map became real communication routes. The compact panel kept its practice field. Existing binding IDs and save keys survived the [folder change](INSTALL.md#carry-over-a-pingfist-profile). |
| 28 Dec | [#73](https://github.com/LML-Studio/iPeel/pull/73) · [`4488c33`](https://github.com/LML-Studio/iPeel/commit/4488c3376e7c167a334b0547d54af7374c1d29ed) | **Beta 2** separated phone and dock sizing, let Contacts use partial roster data and added private photo import. The [first town walk](BETA2.md) had found working alarms and laps, missing contacts and no thumbnails. |
| 29 Dec | [#80](https://github.com/LML-Studio/iPeel/pull/80) · [`641e796`](https://github.com/LML-Studio/iPeel/commit/641e796afd2a466951f23d466084f6ba3296ff65) | **Beta 3** brought the PvP tablet, measured Factions forecasts, editable fictional voices, three-photo Match profiles and an optional desktop picker. In the [preceding beta](BETA3.md), Contacts populated and Selfie appeared to work. A reload alone did not import pictures. |
| 29 Dec | [#82](https://github.com/LML-Studio/iPeel/pull/82) · [`74c0544`](https://github.com/LML-Studio/iPeel/commit/74c0544b49c55e0b1bb6c244f801edbb1ed1ea6e) | **Beta 4** made a previously easy-to-miss greeting visible. An unread count stayed on the dock. The fingerprint returned from the tablet. [Read, dismiss and reopen](BETA4.md). |
| 31 Dec | [#83](https://github.com/LML-Studio/iPeel/pull/83) · [`896b4ed`](https://github.com/LML-Studio/iPeel/commit/896b4ed5b725d2c03e6a5cc1116ec68b8ae3dce1) | **Signature 01** put the crescent on the launcher, startup screen and case without changing the beta number. [See the 30 candidates](../design/ipeel/signatures.html). A [browser check](https://github.com/LML-Studio/iPeel/issues/84) also began reading the welcome before checking the newest result. |

## The phone before the phone

**28 December 2026** · These were browser experiments. All calls, invitations, camera shots and results in the studies used examples. The [Playbook](PLAYBOOK.md) keeps all five volumes, including the original picks and the older Duo flow.

| Source | What a reviewer could try |
| --- | --- |
| [#50](https://github.com/LML-Studio/iPeel/pull/50) · [`b570575`](https://github.com/LML-Studio/iPeel/commit/b570575d21d3bbff50a04f1440b162a850e1a8ea) | Volume III, studies 81 to 100. Compare 20 tactical phones. Dock to see recent calls, protect a carrier or choose where to report an enemy. |
| [#51](https://github.com/LML-Studio/iPeel/pull/51) · [`c0a2c74`](https://github.com/LML-Studio/iPeel/commit/c0a2c74aac2820b721e3370aa596f4816f839dea) | Volume IV, 101 to 120. Use Heal and Dispel from the left edge, even while docked. |
| [#52](https://github.com/LML-Studio/iPeel/pull/52) · [`408491e`](https://github.com/LML-Studio/iPeel/commit/408491ecac3a037e890fdbcfe42e4cd54e874856) | Volume V, 121 to 140. Quiet Hours tried a life streak, Duo and a practice camera. Study 125, Green Valley, gave personal pickups their own clocks. |
| [#54](https://github.com/LML-Studio/iPeel/pull/54) · [`6185d96`](https://github.com/LML-Studio/iPeel/commit/6185d967960d21f74eb410a4275eb330bdfb68ad) | One [phone storyboard](PHONE.md) brought together action-first Call, place-first Map, 48 locations and a separate invitation after a match. |
| [#55](https://github.com/LML-Studio/iPeel/pull/55) · [`5c3a4f6`](https://github.com/LML-Studio/iPeel/commit/5c3a4f686dcb5bf3e05709f5ed6a2045f97654cd) | Redrawn terrain and street-level scenes, heat that resets on death and a second page of sample add-on shortcuts. |
| [#56](https://github.com/LML-Studio/iPeel/pull/56) · [`a437311`](https://github.com/LML-Studio/iPeel/commit/a437311f07e627030e122d46eb5b3e155b155713) | Clock, private K.O. cheers, sound controls and a naming studio with 28 choices. |
| [#57](https://github.com/LML-Studio/iPeel/pull/57) · [`5330552`](https://github.com/LML-Studio/iPeel/commit/533055221978714e59eadbca990a07b5da3d6925) | [Fifty more names](NAMING.md) and a partner's response to the complete match score, even after a final death. |
| [#58](https://github.com/LML-Studio/iPeel/pull/58) · [`136744a`](https://github.com/LML-Studio/iPeel/commit/136744afa92ab8190c6ecef3cb5589231a6fd521) | The last 20 fictional results stayed in the browser with their original senders and selfies. |
| [#59](https://github.com/LML-Studio/iPeel/pull/59) · [`615b088`](https://github.com/LML-Studio/iPeel/commit/615b0882ff73098e4e839c3d68ee11f696fe1ecb) | Sixteen albums of twelve photos. The viewer let a player open a picture, swipe through history and return to the same message. |
| [#60](https://github.com/LML-Studio/iPeel/pull/60) · [`b2a7fe3`](https://github.com/LML-Studio/iPeel/commit/b2a7fe3bdfc50880858b9ddd0cc6f4edb5532255) | Another [50 names](WORLD-NAMES.md) brought the archive to 128. The owner chose iPeel by Tel'Abim Mobile. The gold shell, startup and peel gesture came with a [plan for Forever](IPEEL-MIGRATION.md). |

## The original PvP board

| Date in 2026 | Source | What changed |
| --- | --- | --- |
| 26 Dec | [`78b76ca`](https://github.com/LML-Studio/iPeel/commit/78b76ca8a61a5c1366972ac48524bff9ff2dc075) | The first repository snapshot recorded [storyboard studies 1 to 13](../CHANGELOG.md#browser-storyboard), a clickable map and the field guide. Individual dates for the earlier studies are unavailable here. |
| 26 Dec | [#20](https://github.com/LML-Studio/iPeel/pull/20) · [`eee5cf3`](https://github.com/LML-Studio/iPeel/commit/eee5cf36941a16d0bbc9bf33a9deeb9041eea4e6) | Storyboard 14 simplified Arathi approaches. Pingfist **0.1.0-alpha.1** ([`c3fe610`](https://github.com/LML-Studio/iPeel/commit/c3fe6101e836652d01db77092fbcc2e3e53f8b75)) added four boards and practice. **Alpha.2** ([`c20c96a`](https://github.com/LML-Studio/iPeel/commit/c20c96a95d082e50227969b4804ab0944224131a)) split group range from visible enemy plates. **Alpha.3** ([`1711592`](https://github.com/LML-Studio/iPeel/commit/1711592f4d5fa42cbe26b14f5218bd061cc1ae22)) added the greeting. The three iterations reached main together. |
| 26 Dec | [#22](https://github.com/LML-Studio/iPeel/pull/22) · [`e4bd065`](https://github.com/LML-Studio/iPeel/commit/e4bd06524ed66250f426d55dfe3295eb22caf317) | “Farm - 12 incoming, send 2!” separated the size of an attack from the help needed. The game, practice board and field guide agreed on the wording. |
| 26 Dec | [`0a1b0a8`](https://github.com/LML-Studio/iPeel/commit/0a1b0a854d3ea2a94e8c203c086d38deaaa228c8) · [`a181c40`](https://github.com/LML-Studio/iPeel/commit/a181c403ef83e97072dcfc0b41dac046922b8140) | **Alpha.4** guarded match timing, stale calls and final scores across eight regressions. **Alpha.5** restored Overview, Session, Records and Reputations. |
| 26 Dec | [#44](https://github.com/LML-Studio/iPeel/pull/44) · [`f12ca8c`](https://github.com/LML-Studio/iPeel/commit/f12ca8c8043223a0ff11d7b5433653ca6e6ba44c) | **Alpha.6** let the map fold to either edge, gave the report independent sizing and opened 25 calls for editing in seven languages. |
| 26 Dec | [`caede0f`](https://github.com/LML-Studio/iPeel/commit/caede0f0422c56f197250787c9ab4fc04e748a65) · [`62468bc`](https://github.com/LML-Studio/iPeel/commit/62468bcd3280096e7f7826c8d02ad4fd8f689aaf) · [`499f2af`](https://github.com/LML-Studio/iPeel/commit/499f2af9171585926e5a36070eb32307f6bd1b5b) | **Alpha.7** tightened match checks and restored objective tools. Two audio follow-ups limited the public K.O. peak and excluded decoder padding from duration comparisons. [Defect register](V1-REVIEW.md). |
| 26 Dec | [`178fa22`](https://github.com/LML-Studio/iPeel/commit/178fa2268d44c0c4f0f71ab132657aabd98eb0e7) · [`3f08357`](https://github.com/LML-Studio/iPeel/commit/3f08357bcfde236b158168c7fca789e73990d68f) | **Alpha.8** gave portraits speech and tracked personal K.O.s across a match. **Alpha.9** distinguished attack and defense sounds with one five-second limit. |
| 26 Dec | [#45](https://github.com/LML-Studio/iPeel/pull/45) · [`aa4cf49`](https://github.com/LML-Studio/iPeel/commit/aa4cf4926c87856827b930c72a8527ad243cb0dc) | **Alpha.10** displayed the target above the keys, followed recognized Arathi subzones, kept deliberate pins and introduced team alerts. |
| 26 Dec | [#46](https://github.com/LML-Studio/iPeel/pull/46) · [`aaa6199`](https://github.com/LML-Studio/iPeel/commit/aaa61995c3e0d5dfee78c9f8230f9303cf3fde78) | The open and folded handles began pointing the same way on either edge, still on alpha.10. |
| 27 Dec | [#47](https://github.com/LML-Studio/iPeel/pull/47) · [`3d98872`](https://github.com/LML-Studio/iPeel/commit/3d988724f17d7b5b87ab85437df42089ec9356d6) | **Alpha.11** separated Forever counters from the local log, estimated PvP rank progress and retained a session across a UI reload. |
| 27 Dec | [#48](https://github.com/LML-Studio/iPeel/pull/48) · [`7f36d0b`](https://github.com/LML-Studio/iPeel/commit/7f36d0b5f5b16c28c68d4bd0b3dea8f46e71a488) | **Alpha.12** improved Darkspear targeting, personal pickup estimates and match credit. The first 30 map-free HUD studies ran separately in a browser. |
| 27 Dec | [#49](https://github.com/LML-Studio/iPeel/pull/49) · [`28f1f3c`](https://github.com/LML-Studio/iPeel/commit/28f1f3c84f56a6b44e2731cd18d6d78702a66c40) | Playbook Volume II added 50 complete HUDs, bringing the comparison to 80 without replacing the installed layout. |

### Five maintenance merges, one player update

On **26 December 2026**, [#22](https://github.com/LML-Studio/iPeel/pull/22) included five dependency changes through [`bd63639`](https://github.com/LML-Studio/iPeel/commit/bd63639a120447a087914ac1403adb15e1cbf495). GitHub records a merge for each. They changed the publishing and test tools together.

| Pull request | Tool | Versions |
| --- | --- | --- |
| [#7](https://github.com/LML-Studio/iPeel/pull/7) | Pages deployment | 4.0.5 to 5.0.1 |
| [#8](https://github.com/LML-Studio/iPeel/pull/8) | Checkout | 6.1.0 to 7.0.1 |
| [#9](https://github.com/LML-Studio/iPeel/pull/9) | Node setup | 6.5.0 to 7.2.0 |
| [#10](https://github.com/LML-Studio/iPeel/pull/10) | Pages artifact upload | 4.0.0 to 5.0.1 |
| [#11](https://github.com/LML-Studio/iPeel/pull/11) | Playwright Core | 1.62.1 to 1.66.1 |

[Back to the changelog](../CHANGELOG.md) · [Compare the archive with today's code](PARITY.md) · [Native review](https://github.com/LML-Studio/iPeel/issues/53)
