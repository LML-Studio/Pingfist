# Decisions that shaped iPeel

## Apps 3 field review

| Player observation | Decision | Check |
| --- | --- | --- |
| Full health and mana could leave a buyer without a listening role until a second window opened. | Let the compatible owner process a bounded menu request. Keep the player's sharing controls, the owner's rate limits and an explicit order. | [Cold start](wiki/Taxi-and-DoughDash.md#the-first-search) |
| An older dismissal could hide a new edition under a reused label. | Give the edition its own version. Leave its checkbox clear by default. Apps 4 starts the tablet on world entry even with the phone docked. Keep the page and checkbox across combat. | [Startup and suppression](../tests/edition.lua) |
| A symbol could send an unexpected group call. | Use game icons with short captions. Preview the exact text and group before a tap. | [Controls](wiki/Controls.md) |
| Relief competed with taxi pins. | Flatten the land, separate main roads and local streets by color and keep the same destination graph in both themes. | [Street Map](wiki/Street-Map.md) |
| The same jokes led every issue. | Add three stories ahead of the originals, keep dated reporting separate and use the existing five saved matches for Crime News. | [Daily Crit](wiki/Daily-Crit.md) |
| Moving a message higher could clip it in the small browser phone. | Reserve enough room above the case in both sizes. Measure changes against the size of each mode. | [Card bounds](../tests/glance.cjs) |

## The phone in Forever

| Build | Player problem | Decision |
| --- | --- | --- |
| [Beta 1](IPEEL-MIGRATION.md) | A map panel dominated everyday use. | Make the phone the default. Keep the earlier compact interface, binding IDs and save keys. |
| [Beta 2](BETA2.md) | One size did not suit the open and docked phone. A screenshot confirmation left Photos empty. | Store independent layouts. Offer a private import while WoW is closed. |
| [Beta 3](BETA3.md) | Players needed more context before liking a profile or trusting a forecast. | Give each profile three local pictures. Separate measured reputation from estimates. Keep invitations deliberate. |
| [Beta 4](BETA4.md) | A greeting was audible and easy to miss. The report needed a familiar way back. | Keep a visible count, distinguish read and dismissed cards, return by fingerprint. |
| [1.0.0-rc.1](RC1.md) | The phone took up too much of the fight. Empty calls and silent conversations needed clearer feedback. | Shrink the factory sizes, show **No signal**, let fictional partners reply, and keep the fan club separate from real players. |
| [Apps preview](wiki/Media.md#apps) | Riders need a price before they ask. Drivers need to know what other players will see. | Show the cab outside battlegrounds. Split finding a ride from listing a station. Review the detected destination and fare before publishing. |
| [EQuestFax](wiki/EQuestFax.md) | The four PvP estimates covered only part of a character's reputation. | Show readable factions together. Keep the old estimates under Battlegrounds. Give unreadable ranks no weight. |
| [SpotiFight controls](wiki/SpotiFight.md) | A player asking for silence could hear the zone music come back. | Separate temporary Stop from the saved switch. Keep the switch on during silence. Switching the player off releases the soundtrack and restores the Music settings it changed. |
| [Street atlas](wiki/Street-Map.md) | Players need a useful Map outside a field. | Keep the four battlegrounds and their call paths. Use a separate atlas elsewhere. Search briefly for drivers on entry. Distinguish reported spots, approximate areas and unplaced offers. |
| [BonkBay](wiki/BonkBay.md) | A price means little until somebody agrees to bring the materials. | Choose services individually. Quote separately for both sources. Default to a group and ask before joining a wider market. Leave trades in WoW. |
| [PvP Stats](wiki/Queue.md) | An empty session could hide a character's record on login. | Compare available Forever coverage with the saved results. Keep Session separate. Use the same symbols on the four phone tabs and five report sections. Show a measured zero on the baseline and leave an unknown score missing. |
| [Compatible rides](wiki/Taxi-and-DoughDash.md#compatible-drivers) | A second announcement could make one warlock look like two options. | Show a single driver entry. Keep one owner for the booking. Confirm the price and invitation in game. |
| [Milestone photos](wiki/Messages.md#did-dying-at-four-ruin-my-photo) | The fan commentary could replace the partner chosen by the player. | Keep that partner's name, portrait and attachment together for each milestone. Leave old messages with their original sender. |
| [Guard Radio](wiki/Guard-Radio.md) | Automatic K.O. texts crowded real conversations. | Send each personal credit to a local police scanner. Keep existing Fan club history and the chosen partner's milestone photos. Neither a report nor a milestone queues a notification. |
| [ClamCents](wiki/ClamCents.md) | A posted auction can disappear without making you richer. | Count each observed wallet change once. Use separate evidence to explain it. Retain the last confirmed balance on character changes. Confirm zero in the world and keep uncertain readings out of Crew totals. |
| [Daily Crit](wiki/Daily-Crit.md) | A joke about loot could look like a patch note. | Give Tavern Talk its own tab and byline. Keep credited reports under WoW Forever and URLs in the editorial tree. Read marks last until reload. |
| [Home](CITY.md#home) | The second notification occupied the player controls. The icon could cover its own count. | Stack previews, raise the unread badge and share the music engine with Home. Give PvP Stats its own crossed-blade mark. |
| [Pickups](wiki/Battlegrounds.md#personal-pickups) | An expiring buff estimate is easy to miss while docked. | Show both effects, send local partner reminders near ten and zero seconds, and reserve a single buzz for the latter. |
| [Playback](wiki/Media.md#kektok) | A song could be requested before the world loaded. A fresh sheet could take longer to appear than the current frame lasted. | Recheck the saved music choice at world entry. Hold a valid film image during loading. Verify audible music and continuous motion in Forever. |

### Why these limits?

- **Activity between matches.** Apps groups [SpotiFight](wiki/SpotiFight.md) with 20 local KekTok loops. Reduced motion starts on a still. An explicit tap plays one clip without changing the global setting. The former War Talk route remains available. Leaving the screen stops animation. Match sponsors supply jokes without clicks. The camera shows a framing guide because WoW owns the full screenshot.
- **Music that can follow combat.** The player starts off. When enabled, its engine can keep playing after docking. Stop holds the soundtrack quiet. Off releases it to WoW. Applying a volume change affects the shared Music channel, so a separate confirmation is required. Keep the desktop converter and imported music outside the public kit.
- **Language without changing a call by accident.** Twelve interface locale choices reuse the existing seven tactical template sets. Show both codes before the next call. Save a choice for the next manual reload and keep names, track metadata and typed text intact.
- **Private by design.** [Taxi and DoughDash](wiki/Taxi-and-DoughDash.md#what-you-share) can connect to real players. The EQuestFax score stays on the phone. Preset replies save compact identifiers. Typed partner messages expire with the session. Players opt into logged Match profiles. Mutual interest, a whisper and an invitation remain distinct choices.
- **Credit where due.** Each fifth personal K.O. uses the whole match. A flawless photo requires a confirmed zero deaths alongside more than ten K.O.s. Unknown deaths stay unknown. [See the boundaries](wiki/Messages.md).
- **Space on disk.** Ten additional square images per identity give each of the 16 albums five milestone photos and five special finishes. The smaller 256-pixel format keeps those additions to about 5.4 MB expanded. [Compare kit sizes](RC1.md#package-history).

## Earlier Pingfist and browser decisions

The remaining notes describe earlier proposals and the compact alpha. See the [current handoff](HANDOFF.md) before using them as a guide to Forever.

[Storyboard](https://lml-studio.github.io/iPeel/) · [Evidence still needed](validation.md) · [Original design notes](../design/README.md)

## Current phone direction

[Review the phone and migration](PHONE.md) · [Compare names](https://lml-studio.github.io/iPeel/phone/#names)

The phone replaces the original panel as the design reference. It keeps personal pickup timers from study 125. Recent alerts come before the match tally and life streak. Actions and map pins share one final count. Match saves contacts and lets players choose when to invite. The palette, fist artwork, pressure gauge and two-number calls below explain the installed alpha. They are historical decisions for the browser design.

### iPeel by Tel'Abim Mobile

The owner selected **iPeel** for the device and **Tel'Abim Mobile** for its fictional maker. The device can support everyday apps as well as PvP. Use a peeled banana handset, a gold case and the [animated startup](https://lml-studio.github.io/iPeel/phone/#ipeel). The [50 naming studies](WORLD-NAMES.md) and older exploration remain accessible. Use [Build plan](https://lml-studio.github.io/iPeel/phone/#build) and the [native migration guide](IPEEL-MIGRATION.md) for the transition. The alpha package retains its original identifiers.

### Clock, add-on previews and private reactions

Clock takes Wuber's place on the first page because it works across battlegrounds without a companion add-on. Page two keeps the add-on shortcuts together. Embed a control only when its owner supports the action. Give players a clear way back from an external handoff. The browser shows both interactions with sample data.

The phone should sound responsive at low volume. Opening an app, swiping, typing, switching a setting and stopping an alarm have different feedback. Mute affects phone sounds only. Every alert also has a visual state.

A personal killing blow earns one simulated teammate text. The inbox is private and visibly labeled. Sender and line selection shuffle separately, exclude the player and do not depend on who installed Pingfist. Team calls stay readable. Death resets heat alone. A new match clears both the match counter and private inbox.

The first expansion added twenty ideas alongside iDruid, Andruid and six earlier proposals. A local favorite is a review aid. The [handoff](HANDOFF.md) records what must happen before a rename.

### Phone wordplay and the final score

[The PvP round of 50 names](NAMING.md) pair the sound of a phone, OS or familiar app with a PvP call, rank, battleground or objective. Compare them in speech as well as in the listing. Avoid relying on a lone search result to establish availability. Local favorites and older proposals remain available.

Personal cheers celebrate each K.O. The partner sends one private, simulated reaction on **End match** using the whole match total. A final death must never turn an impressive match into the zero-score joke. Use the same race and opposite gender by default. Let the player override either independently or turn it off. Keep this fictional relationship independent of Match and real teammates.

**Partner photos.** Each fictional sender has a 12-photo album based on their original portrait. Rotate three photos at a time for 0, 1 to 4, 5 to 9 and 10 or more match K.O.s. Ten unlocks the most romantic photos while the text still expresses admiration. Keep the selected scene and the rotation on each saved message so a reload or partner change cannot swap attachments. Older messages retain the original selfie. The settings preview is independent of the result and never consumes a draw.

**Partner history.** Keep the last 20 texts across games, including the sender and result as they were at the time. The newest result opens first. Scroll up to read older ones and open the photo in a full-screen phone viewer. Return to the same message after browsing. Use 20 lines per score range so a whole thread of similar scores can still read differently. The browser prototype saves locally when possible. A player can mute future texts without deleting the thread, or explicitly confirm clearing it.

## Current technical identity

| Surface | Choice | Status |
| --- | --- | --- |
| Selected phone | **iPeel** | Tel'Abim Mobile, the fictional maker |
| Installed alpha | **Pingfist** | Existing functional baseline |
| Display title | **Pingfist - PvP Battlegrounds** | Public working title |
| Short description | BG Callouts, Maps & Stats | Helps players find the tool by use case |
| Repository | [LML-Studio/iPeel](https://github.com/LML-Studio/iPeel) | Project home |
| Install folder and manifest | `Pingfist` and `iPeel.toc` | Forever, interface 16001 |
| Command | `/pingfist`, fallback `/pingfistui` | Verify in a loaded, localized client |
| Storage and keybinding | Character `PingfistDB`, account `PingfistWelcomeDB` | Toggle Pingfist, initially unbound |
| Distribution | `pingfist` candidate slug | No storefront release or reservation |

A compact fist and signal suggest the deliberate gesture. The descriptor prevents confusion with network latency. **Send Two** lives on in the Farm example. **Counterattack** was the alpha visual direction. The browser's [identity archive](https://lml-studio.github.io/iPeel/#names) retains the 36 finalists from 116 candidates.

## Native alpha decision trail

| Question | Decision | Why |
| --- | --- | --- |
| What happens while fighting? | Manual tactical communication comes first. | A defender cannot stop to type a full sentence. A training classroom and generic match-duration predictor were set aside. Raid management is a separate product. |
| How many numbers? | Enemy strength and requested help are independent. | Twelve opponents can require two more defenders. A single incoming count leaves the team guessing. |
| Which side? | Use fixed terrain and translate “our” and “their” from the selected faction. | North and south remain stable as the player changes side. |
| Which carrier? | Use left and right click on the same place. Targeting stays in the storyboard. | A persistent mode switch was easy to forget. A wrong report can cost a return. |
| Which route? | Validate approaches and elevation before adding visual details. | A ground-level drawing hid the difference between tunnel and ledge. Paths are qualitative, never range measurements. |
| How much detail? | Keep transparent cutouts, large objective silhouettes and short icon hints. | The map has to stay usable in the corner. A painted panorama took too much attention. |
| Which visual system? | Build the panel around the portrait, angled actions and the input result from study 26. | Recoloring an existing map did not change how it read. A new composition worked better. |
| What does the gauge mean? | Nearby pressure follows the player. A blocked call briefly shows its wait. The upper-right multiplier counts personal K.O.s. | Clicking a remote base does not give vision there. Incomplete range evidence must be visible. |
| Who hears each request? | Team calls, local Say requests and private reactions have separate destinations. | Heal and Dispel are personal. KO reactions never message a team. |
| What gets automated? | Timers can expire and panels can dismiss. Sending always requires player action. | A simulated queue invitation never accepts a match. A blocked call never retries later. |
| What about waiting? | Data to review while queued, with independent clocks for up to four simulated slots. | Players asked to compare results, records and reputation. An average cannot promise an invitation. |

## Boundaries for the first build

- Keep the browser's broad design available for review even if the first playable scope is smaller.
- Preserve missing, partial and stale observations as distinct states. Never reveal hidden positions or infer complete enemy counts from a few nameplates.
- Make sound, intensity and animation adjustable. Preserve the message, focus indication and recovery action when all effects are off.
- A standalone identity includes its own typography, emblem and controls. SMBHUD is optional. The [native surface checks](validation.md) preserve the player's minimap preference.
- The product name is settled. Slug availability, native support, permissions, rights and release scope remain open.

## From the storyboard to the first Lua build

| Decision | Reason and trade-off | Verification |
| --- | --- | --- |
| One launcher, three recovery paths | A hidden or collected fist should never strand a player. Preserve the orbit and visibility choice during suite suppression. | [Integration](https://github.com/LML-Studio/iPeel/issues/4) |
| Personal welcome, shorter updates | A character name and a single private action teach the product faster than a changelog. Remember dismissal by account and version. Keep the name transient. | [Guide interruption](https://github.com/LML-Studio/iPeel/issues/17) |
| Distinct charge pools | Practicing must never consume a real charge or refill a live budget by changing maps. An attempted send has one destination. | [Delivery](https://github.com/LML-Studio/iPeel/issues/1) |
| Confirm unknown carrier state | A human can see a carrier when event data is incomplete. Repeat the same observation within three seconds. A known drop or return still blocks it. | [Warsong](https://github.com/LML-Studio/iPeel/issues/2) |
| Keep the K.O. independent | A player may move the map to a corner and retain a centered, click-through reaction. Editing holds the mark in place until locked. | [Layout guide](wiki/Arcade-and-Layout.md) |
| Compare like distances | Friendly plates are optional. When contacts cannot be compared, show two counts and remove the balance estimate. | [Nearby pressure](wiki/Nearby-Pressure.md) |
| Separate result and scorecard | Final player stats can arrive after the winner. Avoid double counting and give records their own sample size. | [Queue](wiki/Queue.md) |
| Preserve the audio boundary | Build the developer kit with non-vocal studio effects. Personal K.O., Warhorn and Charge recordings stay outside Git and Pages. | [Kit builder](../tools/kit.py) |

[Initial alpha defects](qa.md) · [Release criteria](wiki/Release-and-Credits.md)

## Panel and message controls

The handle and the folded tab share one orientation on each side of the screen. Both face the center so the same shape marks the control before and after a click. Its tab uses the nearer vertical edge and keeps a separate height. Changing that height leaves the expanded layout untouched. The report has a separate lock because moving a large queue report should never disarm the tactical panel.

Message templates belong to a character and language. The editor previews text locally. The caller still owns eligibility, side, quota, confirmation and channel. A changed intent cancels a held press. English remains the reference language for defaults and internal identifiers. The [native checklist](PLAYTEST.md) tracks remaining evidence.

## Which base will my call use?

Keep the target visible immediately above the action keys on every map. At Arathi a recognized local subzone can drive those keys. The [map position API](https://warcraft.wiki.gg/wiki/GetPlayerMapPosition) documents an instance restriction. [Subzone-based callouts](https://www.curseforge.com/wow/addons/bgbuttoncallouts) provide a precedent. We still need to verify which names Forever exposes. A stylized map is also a poor distance reference. Use the reported zone name, keep the last target between readings, and allow a deliberate manual selection to win. If the local reading changes during a gesture, discard the gesture.

A teammate running Pingfist may see a temporary banner. Use the logged instance channel for eligible team calls. Leave ordinary chat independent, show no permanent footer and never echo a received report. The [delivery drill](PLAYTEST.md) checks both channels separately.
