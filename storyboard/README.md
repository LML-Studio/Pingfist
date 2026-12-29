> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](../docs/HANDOFF.md) for current behavior.

[Current design and sample screens](../docs/BETA3.md) · Open the phone and try Factions, the full PvP tablet, Match photo selection and partner guides. All sessions here are samples.

# Interactive storyboard

**[Phone studio](https://lml-studio.github.io/iPeel/phone/)** · [Current interactions](../docs/PHONE.md) · [Names](https://lml-studio.github.io/iPeel/phone/#names) · [Design history](../docs/decisions.md)

Run `npm run build` and open `storyboard/dist/offline/phone/index.html`. Keep the output tree together to follow Archive links. The phone itself works as one file. The hosted build lives in `storyboard/dist/web/phone` after `node storyboard/build.cjs --web`.

The current implementation lives in [phone](phone). [handset.cjs](handset.cjs) assembles both builds. Call and Map share one dispatcher. Match and Contacts share a simulated address book. [Map](phone/atlas.js) and [Explore](phone/scenic.js) render original artwork locally. The [second page](phone/launchers.js) uses mock minimap buttons and actions. [Run the checks](../CONTRIBUTING.md) with both builds present. The main route opens the phone, while legacy hashes still open the map studio.

[Clock](phone/timepiece.js) owns countdowns, stopwatch laps and daily alarms. [Phone sounds](phone/feedback.js) handles local interaction sounds and mute. [K.O. texts](phone/cheers.js) keeps sample cheers separate from the team thread. [Partner texts](phone/romance.js) rotates 20 fictional replies per score range and stores up to 20 local messages across games. The [portrait sheet](art/romance.png) supplies 16 avatars and the original photos for older messages. [Partner albums](phone/album.js) selects a scene by sender and match total, restores the rotation and opens the full-screen viewer. [Art notes](../docs/PARTNER-ART.md) cover all 192 WebP attachments. The web build loads images on demand. The offline phone embeds the same assets. [Identity](phone/identity.js) preserves 128 studies across five groups. [The device](phone/world.js) owns the startup, gold shell and unlock sheet. [Build plan](phone/migration.js) connects each scenario to its native checks. Open [the iPeel sequence](https://lml-studio.github.io/iPeel/phone/#ipeel), [the feature walkthrough](https://lml-studio.github.io/iPeel/phone/#build) or [the device specification](../design/ipeel/README.md). The [handoff](../docs/HANDOFF.md) records the migration scope.

## Archive

[Try the 140 interactive studies](https://lml-studio.github.io/iPeel/playbook/) · [How to compare](../docs/PLAYBOOK.md)

Run `npm run build` and open `storyboard/dist/offline/playbook/index.html` as a standalone file. The art and font are embedded. The web build places the same studies in `storyboard/dist/web/playbook/`. Run `node tests/plays.cjs`, `node tests/phones.cjs`, `node tests/handsets.cjs` and `node tests/quiet.cjs` after building both. The original map remains available separately. Volume I uses the shared header. Volume II starts at 31 and has four groups of full HUD renderers in `lab/`. Volume III starts at 81 with Warsong Gulch. The phone shell in `lab/phone.js` owns calls, apps, history, dock and power. The four families in `pocket`, `gilded`, `hardware` and `posters` supply twenty home screens. The page loads an isolated set of handlers for the active study. Gallery previews are inert.

[Volume V](https://lml-studio.github.io/iPeel/playbook/#121) adds phones 121 to 140, based on Quiet Hours. The shared dock, apps and streak live in `lab/quiet.js`. Each home in `vale`, `ridge`, `inbox` and `vista` has a primary gesture marked with `.v5Demo`. The sample partner finder in `duo.js` uses browser storage. The camera in `snapshot.js` draws bundled artwork. Use the offline build or a web server for PNG export. Opening the separate web assets with a file URL may prevent canvas export. No player network or hardware camera is involved.

[Volume IV](https://lml-studio.github.io/iPeel/playbook/#101) adds 20 everyday phones, numbered 101 to 120. The shell in `lab/modern.js` reuses the conversation, commands and power states. The `orchard`, `handset`, `comms` and `everyday` families each contribute five homes. Each study has a main interaction marked with `.v4Demo`. The upper and lower keys on the left send one simulated Heal or Dispel request, including from the dock. Volume III keeps its own controls.

**[Play in a browser](https://lml-studio.github.io/iPeel/#AB)** · [First call](../docs/wiki/First-Call.md) · [Controls](../docs/wiki/Controls.md) · [Build and test](../CONTRIBUTING.md)

This is an interactive browser preview of Pingfist for WoW Forever. It needs no login, client files or game connection. The review tools, match scenarios, captions and calls are in English. Imported notes keep their original text. Every in-game action and every match is simulated.

## Try it offline

Download the [source archive](https://github.com/LML-Studio/iPeel/archive/refs/heads/main.zip) and extract it. With Node.js 22 or newer, run this command in the repository root.

```sh
node storyboard/build.cjs
```

Open `storyboard/dist/offline/index.html` in a modern desktop browser. Keep the entire `offline` folder together. Building the preview only uses Node's standard library. No package install or local server is needed. For a static web host use `node storyboard/build.cjs --web` and serve `storyboard/dist/web` over HTTPS. The two outputs stay separate.

## Original map entry points

| Preview | Try this |
| --- | --- |
| [Farm](https://lml-studio.github.io/iPeel/#AB) | INC → Send help 2 → Call exact. Check for **Farm - 12 incoming, send 2!** |
| [Warsong](https://lml-studio.github.io/iPeel/#WSG) | Hover ToT, then use each mouse button. Change the simulated flag state. |
| [Darkspear](https://lml-studio.github.io/iPeel/#DS) | Compare the two bridges with the central crossing. Inspect each flag action. |
| [Alterac](https://lml-studio.github.io/iPeel/#AV) | Locate Relief Hut. Pick a site by name, then click its symbol. The actions under the portrait follow the selected site. |
| [Queues](https://lml-studio.github.io/iPeel/#queue) | Choose **+ Queue** → **All 4 BGs**, then **Simulate invite**. Restore from the clock to see three waits. |
| [Design studies](https://lml-studio.github.io/iPeel/#styles) | Compare study 26, Counterattack, with another panel. |
| [Name archive](https://lml-studio.github.io/iPeel/#names) | Inspect why the shortlist led to Pingfist. The shortlist is historical. |

## Review the original panel

In **Studio**, compare the portrait and the map side by side. Switch to **Game size** to see the action row under the portrait and the map beneath it. The objective above the actions can change while **Nearby pressure** stays with the player.

- Press **A** for a simulated allied alert. Press **K** to see the K.O. counter change at five and ten.
- Open **Settings** → **Unlock layout**. Drag the portrait between screen halves, lock it with the floating padlock, then fold the panel. The tab stays on its edge and slides vertically. Its chevrons face the center of the screen whether the map is open or folded.
- In **Settings**, choose **Customize 25 calls** to edit a message. In **Sound & effects**, adjust the three volume groups or reduce motion. All audio samples use public studio effects.
- Open **Fieldbook** → **Routes** to try a terrain overlay, or **My notes** to export your review.

[Complete browser guide](../docs/wiki/Storyboard.md) · [Portrait and alert demo](../docs/media/arcade.mp4) · [Queue demo](../docs/media/queue.mp4)

Preferences and design notes are local to the browser and origin. File and web copies have separate storage. Keep your exported review private. Do not import untrusted files. No review is automatically posted to GitHub.

The [architecture guide](../docs/wiki/Architecture.md) maps features to source. Report problems with the [preview issue form](https://github.com/LML-Studio/iPeel/issues/new/choose).
