> **Interactive browser guide** · Use only fictional data here. This page preserves earlier browser studies. See the [current Apps demo](wiki/Storyboard.md#try-the-apps-update) and [Forever handoff](HANDOFF.md).

Start with [the beta 3 phone, tablet and fictional guide](BETA3.md). Older studies below show the path to iPeel.

# iPeel · Tel'Abim Mobile

## One phone, several Home pages

Unlock with the padlock beside the region. Try separate sizes when open and docked. Swipe sideways through add-ons, twelve at a time. The bottom grip folds the phone from any Home page. Opening an app hides the dock. Explore a dated conversation, try the round speed dial and tap the chart in PvP Stats. The new phone views below use sample data. Older study images farther down document earlier designs.

[Home](media/phone/review-home.png) · [Add-ons](media/phone/review-extras.png) · [Call](media/phone/review-call.png) · [Messages](media/phone/review-inbox.png) · [PvP Stats](media/phone/review-stats.png)

[Project handoff](HANDOFF.md) · [Open the phone](https://lml-studio.github.io/iPeel/phone/) · [Build plan](https://lml-studio.github.io/iPeel/phone/#build) · [Compare archived studies](https://lml-studio.github.io/iPeel/phone/#archive) · [Native migration](https://github.com/LML-Studio/iPeel/issues/53)

[Start the phone](https://lml-studio.github.io/iPeel/phone/#ipeel) to see the logo and loading bar. Swipe up, tap or press Enter to reveal the home screen. Use **Power on** to replay it or **View back** to see the gold shell. See the [device specification](../design/ipeel/README.md) for the gesture and animation timings.

**[Build plan](https://lml-studio.github.io/iPeel/phone/#build)** pairs feature descriptions with interactive previews and checks to run in Forever. Choose **Calls & maps**, then compare the same report through each button. The [migration guide](IPEEL-MIGRATION.md) maps the reference to Lua and explains how to keep the current panel available during the transition.

[![Compare Call and Map in the migration guide](media/phone/tour-build.jpg)](https://lml-studio.github.io/iPeel/phone/#build)

The phone is the current design. The [native beta](BETA2.md) has a phone and a compact fallback. The [Lua alpha](LOCAL-ALPHA.md) documents the earlier panel. The [140 studies](PLAYBOOK.md) explain the alternatives, including [Green Valley](https://lml-studio.github.io/iPeel/playbook/#125) and its pickup timers. The palette and arcade framing of study 26 no longer constrain the phone.

[![Current Home and notification controls](media/phone/review-home.png)](https://lml-studio.github.io/iPeel/phone/)

## Two ways to warn a team

Start in Arathi Basin with the default English wording. Use a new browser profile if you want to avoid overwriting earlier custom text.

1. Choose **Call → INC → Blacksmith → 3**. Confirm one **INC Blacksmith ×3!** in Messages. A list opens inside Call. No map, reinforcement question or extra confirmation is needed.
2. Choose **Map → Blacksmith → INC → 3**. Expect the same text once more. The order of your first two choices is the only difference.
3. Change the template in **Settings**, keeping `{place}` and `{count}`. Try Farm through both paths. Go back before choosing a number, or switch battlegrounds. Neither should leave an extra message.
4. Repeat as Horde. Blue marks Alliance, red Horde, purple contested and grey neutral. Review ownership in **Places**. Use zoom or drag to inspect the terrain. Distances and ownership are simulated.
5. Tap the layers icon to simplify the terrain. Pan with a drag or arrow keys. Use the wheel, pinch or tap **+** to zoom in. Tap the percentage to fit the battlefield. Use **Places** for full names and a keyboard search.

[![The four battlefield maps with roads, bridges and objective markers](media/phone/maps.jpg)](https://lml-studio.github.io/iPeel/phone/)

Try **Map → Explore**. Choose a landmark and step to an adjacent location. Each of the 48 stops has a locally drawn scene. The illustrations and routes are original interpretations, with no live imagery, tracking or distance estimates. Return to **Map** to find the place you last visited. Tap **Call here** to use the same action choices. In Warsong, **Report EFC here** posts the selected position immediately.

[![Four illustrated scenes in Explore](media/phone/explore.jpg)](https://lml-studio.github.io/iPeel/phone/)

| Battleground | Test |
| --- | --- |
| Warsong Gulch | **Call → Protect** supports our carrier immediately. **Map → North tunnel** reports the enemy position. Try the same report from the action list. There are 17 places and no heading or targeting step. |
| Arathi Basin | Compare the five bases. Test an exact count of 1, 3 and 15. Attack, Help and Clear depend on control. |
| Darkspear Islands | Check four bases and Midfield. Toggle the flag in the studio. Take mid gives way to Hold or Cap now when your team carries it. A field change clears stale choices. |
| Alterac Valley | Search 21 landmarks including commanders. Compare an incoming call of 40 from the list and from a pin. |

[![Round speed dial in Arathi Basin](media/phone/review-call.png)](https://lml-studio.github.io/iPeel/phone/)

## One life, one match

- **Ally call** adds a notification above the match counter. Drag left to clear it or use its close control. The thread keeps the message. Tap it to reply in the practice chat.
- **New game** clears the match. **K.O. +1** adds a finishing blow. **Next tier** jumps to 3, 5 or 10 this life. The bar fills by one fifth per K.O. At five it is full. Use **K.O. +1** to see the fire grow with each additional kill through ten. Inferno holds above ten. **Death** extinguishes the bar and preserves the match total. These are sample events, independent of the native scoreboard.
- **Regen** and **Berserking** start personal countdowns of approximately 30 and 120 seconds. These are estimates for local pickups. They do not confirm an item is available. An expired timer returns to Off.
- The portrait, Focus toggle, Nearby gauge and range sampler have no place on this home screen. The compact panel retains its independent controls. Preserve genuine match and objective signals.
- The left buttons call for Heal and Dispel, including while docked. Tap the right power key to dock or wake. Hold for three seconds to close. Use the simulated minimap icon or type `/ipeel` or `/pingfist` in the recovery field. In the native beta, prefer `/ipeel`. The bottom gesture returns home or docks the device.

### A private text for every new K.O.

Try **New game**, then **K.O. +1** twice. Tap a banner or open **Messages → Announcer**. Each new finishing blow adds one message to this separate, newest-first inbox. A burst queues previews. Open the inbox for the complete run even if you switched apps or closed the phone. The initial scoreboard sample creates no fictional backstory.

The banner says **Simulated**. A shuffled pool of 60 lines runs through every line before repeating. The roster shuffles separately. Warsong has nine possible senders, Arathi and Darkspear have fourteen each, and Alterac has thirty-nine. The sample player never appears as a sender. There is no add-on check, network lookup, group request, team post or whisper. Death keeps this inbox. Changing the field or faction, starting a game or reloading clears it.

## End a match

[![Selene at five K.O.s, from partner preferences to the full-length mirror selfie](media/phone/partner.jpg)](https://lml-studio.github.io/iPeel/phone/)

**New game** starts at zero. Choose **K.O. +1** or **Next tier** to simulate finishing blows. Tap **End match** once and read the alert on Home or go to **Messages → your fictional sender**. The sender is fictional. Partner texts, team messages, individual K.O. cheers and Match contacts stay separate. End match freezes the result. Start a new game to make calls again.

| Match K.O.s | Text | One photo drawn from |
| --- | --- | --- |
| 0 | A teasing breakup | Torn heart, packed bag or wilted flower |
| 1 to 4 | Disappointed | Cold coffee, practice dummy or a long wait for pie |
| 5 to 9 | Impressed | Homemade pastry, a full-length mirror selfie or a sunset heart |
| 10 | Impressed | Feet up, a kiss under fireworks or a candlelit date |
| 11 or more | Swooning | The same three most affectionate scenes |

Try **Death** after the fifth K.O. The heat bar goes cold, but your partner still reacts to five. Each tier has 20 different lines. A second tap cannot produce another result. **New game** clears individual K.O. cheers and keeps partner texts.

### Preview the photos

[![Selene reacts to four different scores](media/phone/album.jpg)](https://lml-studio.github.io/iPeel/phone/)

Open **Settings → Partner texts → Preview album** to see all 12 photos for the selected partner. The preview never writes to your inbox or advances the draw. Each of the 16 partners has a separate set of [illustrations](PARTNER-ART.md).

For each partner and photo range, the phone shuffles three photos. You see all three before one returns, and the last photo cannot immediately repeat when a new cycle starts. The latest matching text in your saved history carries that rotation. Removing the history or aging out that result starts a fresh draw.

### Look back at earlier matches

[![The newest text, the oldest saved photo and the adjacent photo in the viewer](media/phone/history.jpg)](https://lml-studio.github.io/iPeel/phone/)

**Messages → your fictional sender** opens at the newest result. Scroll up for earlier games. Tap a photo to fill the phone screen. Swipe sideways or use the arrows to browse the attachments. Swipe down, use the back arrow or press Escape to return to your place in the thread. Messages from before the albums keep their original portrait. Every text keeps its original sender, photo, battleground, K.O. total, date and time, even after a change in Settings.

The phone keeps the latest **20 partner texts**. The 21st replaces the oldest. Turning off notifications keeps the saved thread and skips future results until you turn it back on. **Clear history** asks for confirmation and only removes this thread.

The history survives a reload in the same browser when local storage is available. A storage warning means the current thread may only last until you leave the page. The published site and the offline copy have separate histories. Anyone using the same browser profile can open that copy's saved messages.

Open **Settings → Partner texts**. Set the sample character to a female Gnome or a male Night Elf. **Auto** selects a male Gnome or a female Night Elf respectively. Change either partner choice independently, choose from 16 partners or switch the texts off. Your preferences stay in browser storage when available. Changing them affects future messages only. No character data or real relationships are read. A future native version still needs to confirm race, gender, final K.O. attribution and the battleground exit event in Forever.

## Clock and sounds

[![Clock timer, lap splits and a daily alarm](media/phone/clock.jpg)](https://lml-studio.github.io/iPeel/phone/)

| Screen | Try it |
| --- | --- |
| Timer | Pick 5, 10, 15 or 20 minutes. For a quick check set a custom timer for five seconds. Pause it, resume and dock the phone. Stop the alert without reopening the app. |
| Stopwatch | Start, record two laps, pause and compare the split with elapsed time. Open a different app and return. Reset clears the laps. |
| Alarms | Add a daily alarm for the next minute in local time. Try disabling, enabling and deleting it. Keep this tab open. |

A timer can survive a reload in the same tab when session storage is available. Daily alarms use local storage. Stopwatch laps end on reload. The clock runs in the page. A suspended tab can delay an alert and a closed browser cannot wake you.

Open **Settings** to adjust phone sounds or mute them. Try opening an app, typing a message, swiping between pages and switching a setting. The browser generates short sounds after interaction. The volume only affects this preview. Muting keeps the visual alerts usable. A blocked audio device should leave every control functional.

## Minimap shortcuts on page two

Swipe left across the home apps or tap the second page indicator. With a keyboard, focus a page indicator and press the left or right arrow. Swipe a notification instead to dismiss just that message. The four dock apps stay on Home pages and disappear inside apps.

[![Twelve quick launchers and the four app dock](media/phone/review-extras.png)](https://lml-studio.github.io/iPeel/phone/)

1. Tap **DBM** to try a setting. Tap the close control to return to the list.
2. Tap **AtlasLoot** to browse. Star an item. Right-click or hold its icon to see Favorites. Shift-click opens Options. The keyboard alternatives are **Shift+F10** and **Shift+Enter**.
3. Try **Leatrix Plus**. This example uses initials when art is missing. If the action is unavailable, the preview points back to the original control.
4. Open **Wuber** on page two. Compare a tap for Ride with a right-click for Drive, preview the handoff and return. No request leaves the browser. Disable the sample in **Settings** to check the missing tile.
5. Start a short **DBM** rehearsal. In **Details!**, change encounter and compare damage with healing, then select a player. Try stack prices in **Auctionator**, the inventory in **Bagnon** and waypoints in **TomTom**.

The sample pages of up to 12 shortcuts each use fictional data and original icons. Their panels illustrate how a shortcut might behave. The browser cannot enumerate your installed add-ons or change their settings.

### What to verify in Forever

- For buttons registered with LibDBIcon, test `GetButtonList` and `GetMinimapButton` when available. Prefer the owner's readable icon and texture coordinates. Use a named tile with initials if the art cannot be read.
- Some add-ons create custom minimap buttons. Test a documented integration for each supported owner. Keep the original control untouched, avoid duplicates and respect existing visibility choices. Never assume installation alone provides an action.
- Preserve each supported shortcut's left, right and modified clicks. Require player input, use an explicit supported action and respect combat restrictions. Leave an unavailable shortcut inert with a reason. Never execute text from another add-on or move its frame.
- Verify this against a real client before advertising compatibility. See [migration review #53](https://github.com/LML-Studio/iPeel/issues/53).

## Match and Contacts

1. Choose **NA**, **PvP** and **3 / 5**. Open Match. Your profile starts hidden in a fresh browser. Edit its message, turn on discovery and swipe right on Vesper. The first sample like is reciprocal.
2. A match saves a contact. Choose **Hey, up for a group?**, **Want to duo?**, **Join our five-player group?** or **One more game?**. A typed message also works. No choice sends an invite.
3. Tap **Invite** deliberately. Only a pending practice invitation reserves a place, for up to 60 seconds. Cancel it. An invitation never counts as a confirmed join.
4. Visit Contacts. The sample Battle.net, WoW, Guild and Match lists have independent entries. Save a friend and reload the same browser. Try an offline contact, an incompatible region and a different realm type. At **5 / 5**, discovery stays available while invitations stop.
5. Change the studio region or realm type. The discovery pool and browser profile for that selection are separate. This is a conservative design rule. Real eligibility, presence, leader permissions, party capacity and social APIs still need verification.

Use fictional text. The browser stores the selected name, theme, call templates, practice profile, match history, friends, sample direct messages and up to 20 partner texts when storage is available. Clear site data to remove those local choices. Team events, the photo roll and match counters reset on reload. Nothing connects to Battle.net, game chat, the local client, a device camera or a matchmaking service.

## What the other icons do

| App | Scope |
| --- | --- |
| PvP Stats and Factions | Sample win rates, per-field trends, session rank projections and reputation. All non-wins count as losses. The [native report](wiki/Queue.md) has deeper queue, rank, history and projection tools. Preserve those during migration. |
| Camera and Photos | Take a selfie or scenery shot from two bundled art layers. The countdown disappears before capture. Click or press Escape to cancel. Export a PNG or keep six temporary photos. Actual client framing, screenshots, UI restoration and gallery access are unverified. |
| Wuber | The sample starts on page two. Toggle its availability in Settings to see how the grid changes. In Forever, check availability before attempting an explicit open. Never request a ride automatically. |
| Settings | Compare Twilight, Lagoon and Dusk. Edit templates for the phone’s actions. Installing external skins and porting all 25 native templates are separate work. |
| Music | An icon in this study. For the current player see [SpotiFight](wiki/SpotiFight.md). |

## Identity review

**iPeel** is the selected name. [Review the last 50 candidates](WORLD-NAMES.md), [the earlier PvP round](NAMING.md) or [the iPeel study](https://lml-studio.github.io/iPeel/phone/#names-ipeel). The 50 new previews use **In-Game Smartphone** as their subtitle. The 78 earlier proposals retain the original **PvP Battlegrounds** label.

The list, arrows, startup, back cover and saved shortlist are still available. **Try this identity** previews a different name. Choose **Phone** to return to iPeel. No selection changes the installed phone, and the phone never sends your choices to a service.

[![Six final studies in the naming studio](media/phone/names1440.jpg)](https://lml-studio.github.io/iPeel/phone/#names-world)

### Previous twenty directions

| Name | Wordplay | What to listen for |
| --- | --- | --- |
| **Paladial** | A paladin with a speed dial. | Sounds like a class tool until the PvP subtitle kicks in. |
| **iPwn** | A pocket-sized victory boast. | Old-school PvP slang may be lost on new players. |
| **Hexel** | A hex slips into a pixel phone. | Short and magical, but easy to spell as Hexle. |
| **Roamstone** | A hearthstone for players on the move. | Sounds a little like a teleport shortcut. |
| **Lok’Talk** | A battle cry with a talk button. | The Horde accent might limit cross-faction appeal. |
| **iQueue** | A smart phone for the wait between games. | Sounds like IQ when spoken. That can hide the queue pun. |
| **MageSafe** | Magnetic phone accessories meet a mage shield. | May suggest account protection or a mage-only tool. |
| **BuffBerry** | A keyboard phone loaded with power-ups. | The joke lands best with players who remember physical keys. |
| **WoWFi** | Your party has full bars. | Easy to say. The game reference needs a brand check. |
| **DingTone** | A level-up chime becomes a ringtone. | Could be mistaken for a sound pack. |
| **Totemobile** | A signal tower you can drop at your feet. | The shaman reference is strong. The name is longer. |
| **GnomeRoam** | Tiny engineer, excellent coverage. | Gnomes give it personality and an Alliance lean. |
| **Fel Signal** | Five bars of forbidden magic. | Dark fantasy first, team utility second. |
| **MobiLock** | A warlock with a mobile plan. | Could sound like a screen lock utility. |
| **Rogue Mode** | Stealth takes the place of airplane mode. | Suggests hiding more than calling for help. |
| **iPUG** | Pick up a group from your pocket. | Memorable for Match, less clear for map calls. |
| **Caller IDK** | Caller ID meets a death knight. | Three letters, two jokes. It may take a second to click. |
| **HearthCell** | A pocket hearth and a cell signal. | Warm and flexible, though the PvP angle needs the subtitle. |
| **LootTooth** | Pair a teammate like a wireless device. | Loot in the name can imply dungeon rewards. |
| **SIMmon** | A summoning stone in a SIM card. | The spelling explains the joke better than the sound. |

### Starting ideas

**iDruid** puts a shapeshifter behind a familiar phone prefix. **Andruid** joins Android and druid in one word. Ask a player which classes they expect to be able to use each one with.

### Earlier six

| Candidate | Best fit | Risk |
| --- | --- | --- |
| **RallyDial** | The act of calling a team together | Needs a line about finding partners |
| Flagline | Flag carriers and team chat | Can sound specific to Warsong |
| HonorCall | PvP and quick calls | Could imply an honor calculator |
| FrontSignal | Timely tactical reports | Phone identity is less obvious |
| Battletone | Memorable sound and rhythm | Could suggest a sound pack |
| HonorWire | Friends, messages and parties | Needs the PvP descriptor |

These earlier proposals are archived. The iPeel decision does not reserve the name or confirm domain and store availability. Before a package rename, recheck conflicting projects and handles, rehearse saved-data migration and rollback, keep the old command usable, protect existing bindings and test upgrades on a separate profile. Inventory the folder, manifest, package, translations, repository, remotes, Pages paths, wiki links, issue templates and release automation. Verify redirects, installation and access to prior history before retiring any old route. The native beta now uses the iPeel folder and retains legacy save keys.

## Regression and issue audit

The [review register](V1-REVIEW.md) retains all 35 original reports. The counts and former open items below are historical evidence. The [migration checklist](https://github.com/LML-Studio/iPeel/issues/53) tracks the additional work as one item. No native pass is inferred. See the [live list](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue%20is%3Aopen) for current state.

| Review | What still matters |
| --- | --- |
| [#1](https://github.com/LML-Studio/iPeel/issues/1) | The phone sends on the last choice. Compare both routes with `INC Blacksmith ×3!`. Check that editing a template does not change its channel. Keep phase, delivery, recovery and duplicate prevention as native checks. |
| [#2](https://github.com/LML-Studio/iPeel/issues/2) | The phone uses Protect without a location and one current enemy position from 17 landmarks. Heading, friendly position and offense are historical alpha controls. Keep both factions and flag resets in the field test. |
| [#3](https://github.com/LML-Studio/iPeel/issues/3) | The phone drops the Nearby gauge and range telemetry. Native removal is tracked in #53. Validate control colors, unavailable signals, personal Regen and Berserking pickups, expiration and match reset. Do not spend a phone playtest measuring nearby range. |
| [#4](https://github.com/LML-Studio/iPeel/issues/4) | Keep the alpha recovery checks. For the phone, compare waking, three-second shutdown, launcher recovery, left-side Heal and Dispel, keyboard and pointer cancellation. The browser verifies simulated actions only. |
| [#5](https://github.com/LML-Studio/iPeel/issues/5) | Phone summaries use sample data. Preserve the native queue, rank, source separation and reputation checks. Verify that death resets the current life streak while the match total remains intact. |
| [#30](https://github.com/LML-Studio/iPeel/issues/30) | The phone only posts a report. No map pin should target a unit. Keep the existing targeting decision separate from reporting and record explicit deferral or validated native support before closure. |
| [#40](https://github.com/LML-Studio/iPeel/issues/40) | The phone separates total K.O.s and heat this life. Verify attribution, life reset, reduced motion, field reset and input latency in Forever. No audio, camera or optional add-on rights are inferred from a mockup. |
| [#43](https://github.com/LML-Studio/iPeel/issues/43) | Phone labels and screenshots are English design references. Test long localized place names, plural forms, custom call placeholders and fallback fonts independently of the existing alpha language tests. |

The archive still includes automatic Duo invitations and layouts with pressure, portraits, reinforcements and direction buttons. These behaviors are historical comparison material. The current storyboard and regression tests define the new interactions. Run the [browser suites](../CONTRIBUTING.md) in both builds before proposing a native port.

The atlas reinterprets [the project’s four reference layouts](../storyboard/src/carnet.json) as original schematic drawings. See [Classic battleground context](https://www.warcrafttavern.com/wow-classic/guides/pvp/) and [Darkspear background](https://warcraft.wiki.gg/wiki/Darkspear_Islands_%28battleground%29) for orientation. Check actual routes, phase and objective ownership in Forever.
