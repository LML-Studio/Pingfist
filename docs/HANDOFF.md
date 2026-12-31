# iPeel by Tel'Abim Mobile

**0.9.0-beta.4 targets WoW Forever 1.60.1.71619, Interface 16001.** The phone is the default interface for new profiles. The compact panel remains available in the same add-on. [Install or migrate](INSTALL.md), then try the [five-second timer](PLAYTEST.md#first-minute). Native qualification is pending in [#53](https://github.com/LML-Studio/iPeel/issues/53).

## What runs where

[Current decisions](BETA4.md) · [Partner and tablet](BETA3.md) · [First town review](BETA2.md) · [One-match procedure](BETA2.md#one-match-in-forever) · [Photo roll](BETA3.md#private-camera-roll)

The first native review covered town in beta 1. Clock alerts, dismissal, daily controls and lap controls worked there. In beta 2 the player confirmed Contacts and reported that Selfie appeared to work. UI reload alone cannot populate Photos. Beta 3 added portrait onboarding, editable personalities, individual bubbles, Match stories, Factions, a PvP tablet, a stronger tap and an optional Windows picker. In beta 3 the player heard the greeting but missed the visual cue, liked the Match photos and wanted the report to feel like a physical tablet. Match data was still sparse. Beta 4 keeps those views, adds a fingerprint return, moves time into the status strip and distinguishes incoming, read and dismissed cards. Check the [delivery map](PARITY.md) before reopening historical work. Keep private sounds, imported textures and their local index outside the public kit. A prepared update and an installed build are different states. Check the local deployment receipt for the installed revision.

| Surface | Source and purpose |
| --- | --- |
| Forever | [iPeel.toc](../iPeel/iPeel.toc) defines the game package. [Main.lua](../iPeel/Main.lua) starts the add-on. [Device.lua](../iPeel/Device.lua) switches views. Use `/ipeel phone` or `/ipeel compact`. |
| Browser | The [storyboard](../storyboard/phone) uses sample players and events. [Phone studies](PHONE.md), [migration plan](IPEEL-MIGRATION.md) and [compact alpha](LOCAL-ALPHA.md) preserve earlier decisions. The [roadmap](roadmap.md) lists differences that matter in play. |
| Identity | [Design 01](../design/ipeel/README.md) defines the crescent, wordmarks and texture exports. Earlier tour captures show the previous emblem. Check the launcher, AddOns entry, startup mark and rear case in Forever. |
| Offline checks | [Contributor commands](../CONTRIBUTING.md) exercise the Lua code with simulated events, browser builds, migration fixtures and distribution inventory. They cannot establish how Forever renders, routes chat or saves a screenshot. |

## Keep these boundaries

- **Upgrade.** Keep only `iPeel/iPeel.toc` active. The account and character files now use `iPeel.lua`. The variable names `PingfistWelcomeDB` and `PingfistDB` and existing binding IDs remain compatible. Copy previous profiles only with WoW closed, before first login. Follow the [conflict and recovery instructions](INSTALL.md#carry-over-a-pingfist-profile). Commands register where free, including `/ipeelui`, `/pingfist` and `/pingfistui`.
- **Calls.** [Dial](../iPeel/Dial.lua) and [Map](../iPeel/Atlas.lua) share [dispatch checks](../iPeel/Calls.lua). A live call can send on the last required tap. Phone mode has no practice field. Use the compact panel for rehearsal. Incoming alerts, K.O. cheers and fictional partner texts never trigger chat or invites.
- **Match.** [Discovery](../iPeel/Social.lua) starts hidden each login. Opting in enables repeated logged add-on messages to the guild and current group. The logged profile can include a seven-byte appearance tag. Only explicit Share or Like answers a directed offer. Docking can leave discovery on. Use **Hide my profile** to stop sharing. [Contacts](../iPeel/Contacts.lua) requires separate actions for whispers, invitations and saving a matched character's name, region and realm.
- **Results.** [Signals](../iPeel/Signals.lua) reconciles personal credit with the [ledger](../iPeel/Ledger.lua). [Inbox](../iPeel/Inbox.lua) uses the confirmed result for the fictional response on exit. Check late amendments, death and reload independently. A missing score must never produce a zero-score message.
- **Media.** The [kit builder](../tools/kit.py) reads committed HEAD and fills 13 audio slots with studio effects. Private local replacements, including phone touch, incoming, sent and shutter cues, stay outside Git and the public kit. Preserve them separately before an upgrade. See [permissions](../NOTICE.md).

## Next review

Use the [field checklist](PLAYTEST.md) on the exact candidate. Compare clean and migrated profiles, then test with consenting players. Record the actual client build, source revision, scenario, expected and observed outcomes in [#53](https://github.com/LML-Studio/iPeel/issues/53). Keep player data private. Check [open issues](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue%20is%3Aopen) before assessing [release eligibility](roadmap.md#release-decision). A ZIP comparison or an installation readback establishes file contents only.
