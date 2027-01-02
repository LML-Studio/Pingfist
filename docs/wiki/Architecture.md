# Inside iPeel for Forever

[Manifest](https://github.com/LML-Studio/iPeel/blob/main/iPeel/iPeel.toc) · [Source](https://github.com/LML-Studio/iPeel/tree/main/iPeel) · [Offline tests](https://github.com/LML-Studio/iPeel/tree/main/tests)

## Follow one click

In town, **Call → Call a taxi** opens the ride chooser. The town shortcut has no battleground action. A transition into a field needs a new input.

In a supported match, **Call** owns a set of protected buttons for the current battleground. The phone prepares them outside combat. Opening Call shows sites or enemy carrier positions. The **Map** tab inside Call uses the same commands on fixed pins. An optional **#** key selects a site and reveals counts without sending a line. A final left release requests battleground chat and a right release requests a raid warning. The game checks permissions and delivery. These native buttons bypass the add-on relay, charge budget and message history.

Outside battlegrounds the separate **Map** app can open the [street atlas](Street-Map.md). A search there uses travel messages. The diagram below covers the explorable **battleground** atlas and compact panel only.

```mermaid
flowchart TD
    Action["Compact panel"] --> Input
    Map["Map, then an action"] --> Input
    Input["Commit the final required choice"] --> Text["Check the selected point and compose the line"]
    Text --> Mode{"Practice?"}
    Mode -->|Yes| Private["Local result and practice cooldown"]
    Mode -->|No| Rules["Check match, action, quota and carrier state"]
    Rules -->|Blocked| Feedback["Local explanation"]
    Rules -->|Allowed| Channel{"Eligible destination?"}
    Channel -->|No| Feedback
    Channel -->|Yes| Attempt["One request, one live charge, no automatic retry"]
    Attempt -->|Eligible team call| Relay["Optional logged group message"]
    Relay --> Roster["Check sender, map, phase, freshness and rate"]
    Roster -->|Valid| View{"Active view"}
    View -->|Phone| Thread["Team thread and notification"]
    View -->|Compact| Banner["Transient horn alert"]
```

The practice branch belongs to compact mode. Match uses a separate peer protocol. Only an explicit Invite can reach the party API. A request can still be rejected by the client. The HUD and send path both check preparation. An active phase or current match-active signal is required for ordinary calls. An expired clock, an unreadable phase on entry or an ending phase cannot authorize a send. [Timing checks](https://github.com/LML-Studio/iPeel/issues/12).

## Load order

| Module | Responsibility |
| --- | --- |
| [Language](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Language.lua), [Locales](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Locales.lua), [ReportLocales](https://github.com/LML-Studio/iPeel/blob/main/iPeel/ReportLocales.lua) and [PhoneLocales](https://github.com/LML-Studio/iPeel/blob/main/iPeel/PhoneLocales.lua) | UI language and template selection, compact and phone strings, regional overrides, font fallback and measured text fitting |
| [Core](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Core.lua) | Shared controls, fonts, safe reads, settings and media playback |
| [Calls](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Calls.lua) | 48 anchors, ownership, flag observations, composition, budget and dispatch |
| [Messages](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Messages.lua) | Validated templates, drafts, character and language preferences. Tactical chat uses Calls. |
| [Ledger](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Ledger.lua) | Per-character outcomes, late scorecard updates, session checkpoints, record corrections and reputation projections |
| [Signals](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Signals.lua) | Queue tickets, match state, reputation, PvP rank readings and forecasts, compact-only pressure sampling and personal outcomes |
| [Readings](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Readings.lua) | Local pressure breakdown and conditional score details |
| [Effects](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Effects.lua) | Local K.O., test mode, portrait reaction, placement and timing |
| [Field](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Field.lua) | Named selection, siege index, private pickup notes, briefing, layout and opt-in shortcuts |
| [Board](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Board.lua) | Tactical scene, input, picker, fold and restore |
| [Dashboard](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Dashboard.lua) | Five report views, ticket selection, mini clock, independent drag and size, isolated demo and motion |
| [Panels](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Panels.lua) | Settings, lobby, tutorial and update highlights |
| [Integration](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Integration.lua) | One minimap launcher, recovery commands and native Settings |
| [Alerts](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Alerts.lua) | Optional team channel checks, payload validation and transient alerts |
| [Phone](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Phone.lua) | Shell, reusable controls, power, optional keyboard focus, screen transitions and local alerts |
| [Texts](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Texts.lua) | Local text and reaction catalogs |
| [Courtship](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Courtship.lua) | Private first steps, voice preferences and timed invitations to explore apps |
| [Heart](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Heart.lua) | Partner prompts, personality and reply choices |
| [Pickups](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Pickups.lua) | Conditional case icons, tooltips, countdowns and local partner reminders based on personal observations |
| [Home](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Home.lua) | App grid, external unread stack and gestures, badge, SpotiFight widget, heat and totals |
| [WarTalk](https://github.com/LML-Studio/iPeel/blob/main/iPeel/WarTalk.lua) | Eight-tile Apps folder, [Guard Radio](Guard-Radio.md), KekTok playback with retained frames, layer ordering for four films and sixteen sprite scenes |
| [LocalMusic](https://github.com/LML-Studio/iPeel/blob/main/iPeel/LocalMusic.lua) | Empty public index. The optional desktop converter writes a private library on the player's installation |
| [Music](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Music.lua) | Login playback, track validation, session queue, soundtrack control, silence after Stop, combat transitions and confirmed shared Music changes |
| [MusicUI](https://github.com/LML-Studio/iPeel/blob/main/iPeel/MusicUI.lua) | SpotiFight Home widget, library, browsing history, Now playing, artist and album links, queue controls, mini player, settings and help |
| [Factions](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Factions.lua) | EQuestFax standings, private score, faction details and measured PvP estimates |
| [Insights](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Insights.lua) | Four illustrated tabs, history selection at login, rank scenarios, scaled charts with distinct zero and unavailable states, and map filters |
| [Inbox](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Inbox.lua) | Team conversations, fan threads, partner composer, albums and full-screen viewer |
| [Dial](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Dial.lua) | Town shortcut, protected field keys, counts and map pins, eligibility and cancellation |
| [Atlas](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Atlas.lua) | Map pins, Places, Explore, zoom and pan |
| [Social](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Social.lua) | Voluntary profile announcements, session-scoped likes, matching and remembered names |
| [Contacts](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Contacts.lua) | Source-specific rosters, private whispers, invitation checks and local seat holds |
| [Clock](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Clock.lua) | Countdown, laps, local alarms and dismissal |
| [LocalPhotos](https://github.com/LML-Studio/iPeel/blob/main/iPeel/LocalPhotos.lua) | Empty public index, filled locally by the optional photo importer |
| [Camera](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Camera.lua) | Guarded screenshot requests, restore logic and the local capture list |
| [Launchers](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Launchers.lua) | Paged grids of 12, capability checks and handoff to other add-ons |
| [Device](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Device.lua) | View switching, fallback, recovery and phone integration |
| [FieldCheck](https://github.com/LML-Studio/iPeel/blob/main/iPeel/FieldCheck.lua) | One optional character-local match receipt, capped at 180 samples |
| [Apps/Core](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Core.lua) | Shared pages, events, saved data and startup checks for a running standalone Soulber |
| [Apps/Network](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Network.lua) | Bounded driver search, travel offers, bookings, channel selection, relays and send status |
| [Apps/Driver](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Driver.lua) | Taxi dispatch, shift controls, queue, crew assignments and receipts |
| [Apps/Bell](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Bell.lua) | Optional Wuber crew messages and roster checks |
| [Apps/ExtrasRoutes](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/ExtrasRoutes.lua) | Flight nodes, transfers, fares and connections |
| [Apps/Extras](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Extras.lua) | Shared service controls, observed flight data and route comparison |
| [Apps/ExtrasMeals](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/ExtrasMeals.lua) | DoughDash kitchens, stock, orders, provider tickets, trade checks and reviews |
| [Apps/ExtrasField](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/ExtrasField.lua) | Destination requests, helper listings, meeting codes and passenger collection |
| [Apps/Rider](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Rider.lua) | Destination search, offer filters, bookings, tracking and trip history |
| [Apps/World](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/World.lua) | World map and flight map markers and destination choices |
| [Apps/Journey](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Journey.lua) | Separate checks for invitations, summon prompts, arrival and payment |
| [Apps/Legacy](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Legacy.lua) | Optional handoff to an already running Wuber for its offers and rides |
| [Apps/Provider](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Provider.lua) | Driver registration, queue events and status through the Soulber provider API |
| [Apps/TravelTools](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/TravelTools.lua) | Flight timer, fare comparisons and optional supply markers in Baganator |
| [Apps/Passport](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Passport.lua) | Trip and meal totals, weekly recap and preference guide |
| [Apps/WorldMapData](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/WorldMapData.lua) | Street atlas coordinates and place data |
| [Apps/WorldMapLocales](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/WorldMapLocales.lua) | Street atlas names and search status in the selected language |
| [Apps/WorldMap](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/WorldMap.lua) | Street atlas viewport, cab pins, offer selection and search status |
| [Apps/Native](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Native.lua) | Taxi and DoughDash screens, navigation, confirmation dialogs and protected spell buttons |
| [Apps/BankLedger](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/BankLedger.lua) | Observed wallet changes, evidence matching, confirmed zeroes, uncertain historical debits and last in-world balances across characters |
| [Apps/BankLocales](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/BankLocales.lua) | ClamCents labels and units |
| [Apps/Bank](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Bank.lua) | Wallet, activity, periods and crew views |
| [Apps/CraftLocales](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/CraftLocales.lua) | BonkBay labels and order copy |
| [Apps/CraftScan](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/CraftScan.lua) | Learned services, supported items and available materials |
| [Apps/CraftWire](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/CraftWire.lua) | Group and opt-in channel queries, stall offers, requests, expiry and replies |
| [Apps/Craft](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/Craft.lua) | Customer search, provider prices, stall controls and order review |
| [Apps/NewsEdition](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/NewsEdition.lua) | Generated offline issue with dated stories, translations and a separate humor section |
| [Apps/News](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Apps/News.lua) | Section and story navigation for The Daily Crit |
| [Main](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Main.lua) | Initialization and synchronization between surfaces |

**Character and account data** · `iPeelBankDB` stores private account-level records for [ClamCents](ClamCents.md). The opening balance establishes a baseline. Only a change observed on the current character counts as a flow. Last-seen balances on other characters can be stale. `PingfistDB.craft` stores character-specific BonkBay choices. Market consent, orders and searches are transient. The bundled newspaper has no player feed or web connection.

**Persistent scope** · `PingfistWelcomeDB` stores account-wide guide state. `PingfistDB` stores character preferences, anchors, aggregate results and the last 64 detailed results for each supported map. Session checkpoints retain up to 256 rows for a confirmed UI reload. A new login starts a fresh session. Forever counters are read separately and never imported into the ledger. [Data coverage](Queue.md). The nested phone preferences include display and clock settings and up to 20 partner results plus four separate guide cards. Each explicitly remembered mutual match stores only character name, realm ID and region. Saved team history includes iPeel call text and submitted team lines without sender labels. The Messages list is capped at 20 conversations with 20 entries each. Real direct conversations stay in memory. BattleTags, peer bios and pending invitations are excluded. Optional field diagnostics store up to 180 samples on one character. Imported photo textures are local to the installation. Temporary queues, cooldowns and recent-victim deduplication stay in memory. Inputs from restricted APIs can be absent. Use the [pressure interpretation guide](Nearby-Pressure.md).

**On-device threads** · [Messages](Messages.md) shows preset exchanges by partner and archived Fan club threads. A saved preset records the prompt, identity, personality and optional picture as identifiers. Typed partner messages and their replies last for the session. With partner texts and milestone photos enabled, the chosen partner quietly adds a picture every five personal K.O.s in a match. The old cheers toggle controls those photos only. The character keeps the latest 20 milestones separately from the final results. The special partner picture needs a verified final total above ten and zero deaths. [Media](Media.md) keeps KekTok likes, follows and saves in memory.

**Police scanner** · [Guard Radio](Guard-Radio.md) receives confirmed increases from Signals. Each match owns a separate credit counter. Only an unambiguous late direct event can fill in an existing report. The log keeps the last 32 reports in memory, outside chat and the ledger. A single phone refresh handles bursts while the app is visible.

## Native travel and food apps

The Apps folder keeps the existing `media` route. Only the exposed wallpaper dismisses it on a background click. Taxi keeps the internal `soulber` route, `SOULBER` protocol prefix and compatibility with `SoulberAPI`. Taxi and DoughDash share `P.Mobility`. At startup, a running standalone Soulber disables the embedded services to avoid two clients handling the same requests.

Taxi and the outdoor street map use a 15-second search window. An explicit **Find drivers** can contact remembered drivers. Opening DoughDash requests kitchens at most once per minute. A refresh never starts a new round. Leaving cancels pending iPeel probes, independently of offers and active bookings.

Shared offers default on. Either historical opt-out suppresses the compatible route. While Wuber owns its channel, Taxi reads `WuberAPI.Drivers`. When opening with 2.9.28 it may request one `WhisperRound("full", false, true)` subject to the owner's login and 120-second guard. The observation period can reach 45 seconds. Manual checks and earlier versions use `Wuber.Ping` at most once per 20 seconds. No automatic window, channel takeover or change to the owner's settings. Map only reads that list. DoughDash uses `Eats.AskMages`, fresh courier snapshots and the `EATS` event. An offline connection can defer that request for up to 20 seconds while Menus stays open. A confirmed cart goes to `Eats.PlaceOrder` with the selected key, rows and fee cap. Tracking and explicit actions check the same ticket, provider, buyer role, mage, items, zone, fee and creation time. Wuber controls the lifetime of its own probes and tickets. Without Wuber, iPeel can use compatible messages directly. The driver reviews the detected location and fare before publishing. Confirmation rechecks those terms. A local send result cannot prove receipt by another client. The trade window remains authoritative for names, amounts and items. [Sharing and recovery](Taxi-and-DoughDash.md#what-you-share).

`PingfistDB.mobility` holds the character's preferences, rider and driver records, food settings, passport totals and up to 300 activity entries. `PingfistWelcomeDB.mobility` shares flight observations, the passenger collection and a list of the player's character names used by DoughDash.

The optional [ritual binding](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Bindings.xml) targets `iPeelRitualButton`. The button checks the visible ticket, phone position, scale and spell conditions on the player's click. DoughDash uses a separate button for conjuring. The combat visibility rule hides both controls in combat.

## New Apps and Home

[BonkBay](BonkBay.md) checks the group or an explicitly joined market before sharing and again before acting on a response. Market members can see discovery requests. Quotes and decisions go to the selected player. A stall owner chooses services and fees. A buyer chooses a materials option. The quote and reply do not move items or gold. [ClamCents](ClamCents.md) reads wallet data independently. A quoted price cannot create a ledger event.

[Daily Crit](Daily-Crit.md) reads the edition built from [editorial sources](https://github.com/LML-Studio/iPeel/tree/main/tools/news/edition). Source URLs belong with the editorial records. The client displays packaged copy and art. Back returns through the selected section to Apps.

The case holds up to two recent unread previews, with Messages taking priority. A right swipe switches previews. The badge counts all unread texts. Both phone sizes share Library playback. The left keys change only `Sound_MusicVolume` and retire any temporary volume claim after verified readback. Pickup clocks use personal aura events. During active Warsong play a bounded check of six spell IDs can recover a missed gain with readable original times. Reaching zero cannot prove a world object has appeared.

## Faction coverage

[EQuestFax](EQuestFax.md) reads the available reputation list, watched and guild entries and known battleground faction IDs. It preserves native fold state, suppresses hidden records and merges repeated readings. A conflicting or unsupported standing can remain unrated. The score weights rated standings equally from 0 for Hated through 7 for Exalted. Progress within a rank adds no weight. Filters and the score are local to this session. The separate [Battlegrounds estimates](Queue.md) use measured gains in the character ledger.

## Social protocol

**Match** begins hidden. Logged add-on messages use the `iPeelPvP1` prefix. Profiles expire after 95 seconds. Likes refer to two current sessions. No incoming packet can trigger a party invitation or player whisper. Guild and group profiles use roster checks. A known contact can offer a direct profile. An offer creates a card without an automatic profile reply. A seven-byte optional appearance tag lets the receiver choose a local illustrated album. Live roster actions recheck the source.

**Contacts** reads the requested source again at action time. A 35-second hold represents an attempted invitation. Joining the party, a changed roster, local release or timeout can clear that hold. The app never removes a party member. [Two-client Lua exercise](https://github.com/LML-Studio/iPeel/blob/main/tests/social.lua).

**Language** · `PingfistDB.language` stores the character's selection. After `/reload`, `P.uiLocale` controls authored labels and `P.locale` selects one of seven existing tactical template sets. [Check the mapping](Controls.md#language-and-call-wording). Player input, saved templates, names, music metadata and protocol keys keep their original values.

**Playback** · [SpotiFight](SpotiFight.md) stores its enable switch and mix choices in `PingfistDB.music`. Its event frame listens for combat transitions and world changes separately from the phone view. The queue, stop state and pending volume change are temporary. By default the player requests the soundtrack through `PlayMusic`. Mixing with WoW uses `PlaySoundFile` and a sound handle. Stop holds the soundtrack with `Media/Silence.ogg` when available, even in mix mode. Play releases that hold. Off releases playback and restores temporary shared Music settings if their values still match the ones applied. An external change takes precedence. A release failure retains the pending operation for Retry, even with automatic music disabled. The separate [desktop tool](https://github.com/LML-Studio/iPeel/blob/main/tools/SpotiFight/README.md) and the player's imported library stay outside the distribution.

## Browser architecture

`dispatch.js` simulates a booking, an offer and a kitchen menu without a channel or trade. `standing.js` uses a sample roster for EQuestFax. The browser music player uses bundled tracks, simulated combat and a local volume setting. It cannot read the player's music index or change the WoW Music channel.

The phone build compiles the local guide and personality banks from Courtship. Interactive phone modules include `pocket.js` for conversations, `standing.js` for reputation, `stats.js` for the shared sample record, `tablet.js` for the full report and `social.js` for profiles. Sample players, clock shortcuts and sample results belong only to the storyboard.

[The phone](https://github.com/LML-Studio/iPeel/tree/main/storyboard/phone) uses a dedicated shell. The atlas returns a location to the same call flow used by the action list. The social module owns both Match and Contacts. Theme, name and template storage are separate from the archived studies. [Build details](https://github.com/LML-Studio/iPeel/blob/main/storyboard/README.md).

The [storyboard source](https://github.com/LML-Studio/iPeel/tree/main/storyboard) builds a browser preview. The interaction rules are executable design examples. Every observation is simulated. No part of the preview reads a WoW client or writes to its chat.

## Original map architecture

| Module in `storyboard/src` | Responsibility |
| --- | --- |
| `arena.js` | Geography, input, availability, message formatting, call limits and confirmation |
| `tips.js` | Mouse and keyboard hints, placement and dismissal |
| `queue.js` | Independent queue clocks, synthetic profiles, records and reputation estimates |
| `arcade.js` | Sound mixing, portrait reactions and motion settings |
| `tools.js` and `names.js` | Scenario and settings panels, design studies, review notes and exports |

## Archived browser map flow

| Stage | Example | Boundary |
| --- | --- | --- |
| Select context | Choose Alliance, Arathi Basin and Farm. | Selection of an objective alone is silent. A direct action on that objective is separate. |
| Resolve intent | Open INC, select two reinforcements and use the sample count of twelve. | Hover and focus show previews. Esc abandons the pending request. |
| Check availability | Inspect ownership, flag state or input bounds as appropriate. | Unsupported actions are unavailable. Each carrier has its own state. |
| Commit | Confirm the chosen count or use a direct action. | Check the shared allowance and simulated channel. A refusal spends no slot and never queues a retry. |
| Confirm | Show the message and its route. | Record the accepted timestamp. An accepted carrier report updates only that carrier's last sighting. |

Two accepted calls can coexist in a rolling five-second window across all four maps, including personal requests. For example, calls at 0 and 3 seconds leave the next slot available at 5 seconds and the other at 8 seconds. Targeting and KO reactions bypass messaging entirely.

## Separate what changes independently

- **Location and team.** The geography stays fixed. Faction determines relative wording. Changing faction clears both carrier sightings and resets simulated queues.
- **Reporting and targeting.** A carried flag may permit a position report even when the target is unavailable. Home, dropped and unknown states clear that carrier's sighting. The other carrier remains independent.
- **Player and objective.** The pressure gauge tracks the simulated local sample. A distant objective changes the call text only. Incomplete data must stay distinguishable from zero enemies.
- **Queue and analysis.** Each battleground ticket has a join timestamp. The active ticket controls the simulated invitation and minimized clock. The chart filter controls the sample. Removing a ticket leaves match history intact.
- **Feedback and evidence.** A KO bubble, impact or sound is a local effect. Rehearsing a KO never creates a match record or a tactical message.

## Browser data lifetime

| Scope | Examples |
| --- | --- |
| Page session | Active queues, sample match history, flag observations, cooldowns, selected scenario |
| Browser preferences | Panel position, launcher choice, size, opacity, sound and motion preferences where storage is available |
| Exportable review | Notes, votes, opening lines and selected design elements |

For the candidate, verify each input in the actual Forever build. If the client cannot establish an observation, preserve an unknown state or leave the action unavailable. The [decision log](https://github.com/LML-Studio/iPeel/blob/main/docs/decisions.md) and [validation plan](Validation.md) capture the reasons and checks.
