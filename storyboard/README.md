# Interactive storyboard

**[Phone studio](https://lml-studio.github.io/iPeel/phone/)** · [Apps](https://lml-studio.github.io/iPeel/phone/#apps) · [Build plan](https://lml-studio.github.io/iPeel/phone/#build) · [Forever candidate](../docs/HANDOFF.md)

Run `npm run build` and open `storyboard/dist/offline/phone/index.html`. Keep the output tree together to follow Archive links. The phone itself works as one file. The hosted build lives in `storyboard/dist/web/phone` after `node storyboard/build.cjs --web`. Both builds use sample players, results and events. Calls, whispers and invites stay on the page.

## Try the phone

- Start at **Home** with the clock on the left. Tap the unread preview above the case, or use the arrow keys to switch between the two latest previews. Swipe left or use the close button to dismiss one. Read messages stay in Messages. **Ally call** adds another example.
- Use the left **+** and **-** keys for five-point music volume steps. They also work when docked or offline. The preview changes only this tab. In Forever these keys adjust the shared WoW Music channel. Home keeps the music controls and the K.O. counter in both sizes.
- Open **Buff alerts** (`#pickups`) for a short Warsong Gulch example. The estimates appear to the right only while active. Try Dock phone, hover or focus an icon, then End match. Regular sample events start at 30 s for Restoration and 120 s for Berserking in Warsong. Arathi Basin and Darkspear Islands retain their own estimates.
- Open **Apps > Guard Radio** (`#radio`) and try **K.O. +1**. Each new personal killing blow adds a fictional police dispatch. **Older** holds your place and **Latest** returns to the newest entry. The last 32 reports stay in this tab. With audio enabled, a low static loop plays only while the scanner is open. It sends no chat and plays no voice.
- In **Daily Crit** (`#news`), scroll down **Crime News** to read five illustrated reports drawn from the fictional PvP Stats history. The staged K.O. button does not overwrite these examples. Return to Headlines and compare the ten WoW Forever articles and six Tavern Talk stories.
- In **DoughDash** (`#doughdash`), choose a mage before adding stacks, changing ranks and reviewing the cart. Try a fee change before confirming. **Taxi** (`#taxi`) combines direct and shared offers. Compare queues, try a withdrawn quote and check the shared switch in both apps. Closing either app clears its practice order or ride.
- Choose **What's new** below the location controls, open `#updates` or enter `/ipeel whatsnew` when the phone is closed. Browse four pages, minimize and restore the tablet, or unlock it to move and resize. It opens on request in this demo.

Run `node tests/phone-parity.cjs` after building both variants. This check uses Node built-ins, a temporary headless Edge profile, a loopback web server and a detached copy of the single HTML file. Set `IPEEL_EDGE` to a different Edge executable if needed. All example messages, identities, orders and match results are fictional.

## Other journeys

- Open **[KekTok](https://lml-studio.github.io/iPeel/phone/#kektok)** in Apps. Swipe, scroll or use the arrow keys to browse 23 shorts. CaptainVolley, GearFever and NightGrind open the feed. The [sheet builder](../tools/kektok-web.py) derives their silent frames from the public game assets. Double-tap to like, follow a creator or save a clip. Try opening comments and returning to the same frame. With reduced motion, use Play to start a short.
- Open **[SpotiFight](https://lml-studio.github.io/iPeel/phone/#spotifight)**. Pick a track or use + to queue it. Open the mini player to seek, then tap the artist or album name to browse. Back returns to the player. In SpotiFight settings, enable Automatic music, then switch Simulate combat on and off. With all mixes on, Boss interrupts Open World or Dungeon. Fanfare plays once before the zone mix resumes. The Apps arrow exits the app. Escape steps back through its views. Stop music in the studio header works even with the phone closed.
- Music starts silent. The first play or mix selection can start audio in this tab. The demo volume is separate from phone effects. The demo and Forever have independent settings. Only the three bundled tracks from The Innkeepers are included in the preview. The [builder](handset.cjs) embeds them offline and serves them on demand online. It never reads the private import manifest.
- In **Settings**, try Show startup and Peel lock. Reload the plain phone URL without a fragment. Reduced motion skips automatic startup. Replay startup and View back are available on demand. Phone and dock sizes can differ. Unlock and drag the status bar or scroll over it to resize.
- Hold the power button for three seconds. Use the launcher to wake the phone, or enter `/ipeel spotifight` or `/ipeel kektok` to open a media app directly.
- Try **New game**, eleven personal K.O.s and End match without a death. With a portrait selected and milestone photos enabled, check the silent album additions at five and ten, then read the private partner reply. The practice camera captures illustrations only.

Use the [walkthrough](phone/migration.js) to compare 12 features, 24 previews and 36 checks that still need the game. After both builds, run `node tests/music-engine.cjs` and `node tests/music.cjs` for the simulated transport and actual browser playback. The latter opens an isolated offline file and a local HTTP server. See the [browser checks](../CONTRIBUTING.md#browser-verification) for the complete suite.

## Implementation

The current implementation lives in [phone](phone). [handset.cjs](handset.cjs) assembles both builds. Call and Map share one dispatcher. Match and Contacts share a simulated address book. [Map](phone/atlas.js) and [Explore](phone/scenic.js) render original artwork locally. The [second page](phone/launchers.js) uses mock minimap buttons and actions. [Run the checks](../CONTRIBUTING.md) with both builds present. The main route opens the phone, while legacy hashes still open the map studio.

[Clock](phone/timepiece.js) owns countdowns, stopwatch laps and daily alarms. [Phone sounds](phone/feedback.js) handles local interaction sounds and mute. [KekTok](phone/wartalk.js) leads with [three new films](phone/films.js), followed by [20 earlier clips](phone/wartalk-art.js). The [scene renderer](phone/kektok-scenes.js) draws the original four openers. [SpotiFight](phone/music.js) shares one [player](phone/music-player.js) across phone views.

[Guard Radio](phone/cheers.js) keeps fictional dispatches separate from Messages. [What's new](phone/updates.js) opens a four-page release preview. [Partner texts](phone/romance.js) rotates 20 fictional replies per score range and stores up to 20 local messages across games. [Partner albums](phone/album.js) selects a scene by sender and match total, restores the rotation and opens the full-screen viewer. The 16 identities have [192 original photos](../docs/PARTNER-ART.md) and another 160 bonus photos. The web build loads them on demand. The offline phone embeds the same assets.

[Identity](phone/identity.js) preserves 128 studies across five groups. [The device](phone/world.js) owns the startup, gold shell and unlock sheet. Open [the iPeel sequence](https://lml-studio.github.io/iPeel/phone/#ipeel), [the feature walkthrough](https://lml-studio.github.io/iPeel/phone/#build) or [the device specification](../design/ipeel/README.md). The [handoff](../docs/HANDOFF.md) records the migration scope.

## Archive

[Try the 140 interactive studies](https://lml-studio.github.io/iPeel/playbook/) · [How to compare](../docs/PLAYBOOK.md)

Run `npm run build` and open `storyboard/dist/offline/playbook/index.html` as a standalone file. The art and font are embedded. The web build places the same studies in `storyboard/dist/web/playbook/`. Run `node tests/plays.cjs`, `node tests/phones.cjs`, `node tests/handsets.cjs` and `node tests/quiet.cjs` after building both. The original map remains available separately. Volume I uses the shared header. Volume II starts at 31 and has four groups of full HUD renderers in `lab/`. Volume III starts at 81 with Warsong Gulch. The phone shell in `lab/phone.js` owns calls, apps, history, dock and power. The four families in `pocket`, `gilded`, `hardware` and `posters` supply twenty home screens. The page loads an isolated set of handlers for the active study. Gallery previews are inert.

[Volume V](https://lml-studio.github.io/iPeel/playbook/#121) adds phones 121 to 140, based on Quiet Hours. The shared dock, apps and streak live in `lab/quiet.js`. Each home in `vale`, `ridge`, `inbox` and `vista` has a primary gesture marked with `.v5Demo`. The sample partner finder in `duo.js` uses browser storage. The camera in `snapshot.js` draws bundled artwork. Use the offline build or a web server for PNG export. Opening the separate web assets with a file URL may prevent canvas export. No player network or hardware camera is involved.

[Volume IV](https://lml-studio.github.io/iPeel/playbook/#101) adds 20 everyday phones, numbered 101 to 120. The shell in `lab/modern.js` reuses the conversation, commands and power states. The `orchard`, `handset`, `comms` and `everyday` families each contribute five homes. Each study has a main interaction marked with `.v4Demo`. Those archived studies retain their original Heal and Dispel keys. Volume III keeps its own controls.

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
