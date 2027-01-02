# iPeel delivery map

Use the [candidate scope and limits](roadmap.md) and [field checklist](PLAYTEST.md) with the [interactive storyboard](https://lml-studio.github.io/iPeel/phone/#build). The links identify the implementation and its executable offline checks. In this table “Native” identifies Lua code running under synthetic inputs. Only a player can verify it in Forever. [Review #53](https://github.com/LML-Studio/iPeel/issues/53) began with RC1. Record the build and commit for each new observation.

| Feature | Source | Exercise |
| --- | --- | --- |
| [Update tablet](wiki/Whats-New.md) | [Edition](../iPeel/Dashboard.lua), [startup](../iPeel/Phone.lua) | [18 login and interruption cases](../tests/edition.lua), [manual web preview](../tests/updates.cjs) |
| [DoughDash](wiki/Taxi-and-DoughDash.md) | [Menus](../iPeel/Apps/ExtrasMeals.lua), [compatible offers](../iPeel/Apps/Legacy.lua) | [Wuber at rest](../tests/wuber_eats.lua), [early search](../tests/early_search.lua), [browser](../tests/dispatch.cjs) |
| [New Home](CITY.md#home) | [Layout](../iPeel/Home.lua), [badge](../iPeel/Phone.lua), [PvP Stats tile](../iPeel/Media/Phone/stats.tga) | [Phone integration](../tests/city.lua), [badge](../tests/unread.lua), [stack](../tests/glance.lua), [tile](../tests/pvpmark.lua), [browser](../tests/city.cjs) |
| [Street map](wiki/Street-Map.md) | [Atlas](../iPeel/Apps/WorldMap.lua), [locations](../iPeel/Apps/WorldMapData.lua), [driver search](../iPeel/Apps/Network.lua) | [Geography](../tests/worldmap_data.lua), [map controls](../tests/worldmap.lua), [channel limits](../tests/discovery.lua), [visible phone](../tests/discovery_phone.lua) |
| [BonkBay](wiki/BonkBay.md) | [Recipes](../iPeel/Apps/CraftScan.lua), [group and market messages](../iPeel/Apps/CraftWire.lua), [stall](../iPeel/Apps/Craft.lua) | [Book](../tests/craft_scan.lua), [protocol](../tests/craft_wire.lua), [stall](../tests/craft.lua) |
| [Compatible Taxi bookings](wiki/Taxi-and-DoughDash.md#compatible-drivers) | [Travel bridge](../iPeel/Apps/Legacy.lua), [rider](../iPeel/Apps/Rider.lua), [network](../iPeel/Apps/Network.lua) | [Mixed offers and requests](../tests/wuber_rider.lua), [discovery limits](../tests/discovery.lua) |
| [ClamCents](wiki/ClamCents.md) | [Observation and attribution](../iPeel/Apps/BankLedger.lua), [views](../iPeel/Apps/Bank.lua) | [Attribution](../tests/bank.lua), [wallet screens](../tests/bank-ui.lua), [character changes](../tests/bank-persistence.lua) |
| [Daily Crit](wiki/Daily-Crit.md) | [Build](../tools/news/build.py), [issue](../iPeel/Apps/NewsEdition.lua), [reader](../iPeel/Apps/News.lua) | [Editorial tests](../tests/news_build.py), [reader](../tests/news.lua) |
| [Home playback](wiki/SpotiFight.md#on-home) | [Audio](../iPeel/Music.lua), [widget](../iPeel/MusicUI.lua) | [Login](../tests/music_login.lua), [controls](../tests/widget-music.lua) |
| [Personal buffs](wiki/Battlegrounds.md#personal-pickups) | [Observations](../iPeel/Effects.lua), [reminders](../iPeel/Pickups.lua) | [Thresholds](../tests/pickups.lua), [field timing](PLAYTEST.md#city-checks) |
| [Phone, dock and power](wiki/Arcade-and-Layout.md#phone-layout) | [Phone](../iPeel/Phone.lua), [Dial](../iPeel/Dial.lua) | [Startup](../tests/phone.lua), [routes](../tests/dial.lua) |
| [Local chat and rewards](wiki/Messages.md) | [Dialogue](../iPeel/Heart.lua), [Inbox](../iPeel/Inbox.lua) | [Conversations](../tests/heart.lua), [score evidence](../tests/heart-rewards.lua), [partner selection](../tests/partner_choice.lua) |
| [Media and Camera](wiki/Media.md) | [KekTok](../iPeel/WarTalk.lua), [Camera](../iPeel/Camera.lua) | [Loops](../tests/wartalk.lua), [delayed textures](../tests/flicker.lua), [capture](../tests/camera.lua), [imports](../tests/photos.py) |
| [Call, Taxi and DoughDash](wiki/Taxi-and-DoughDash.md) | [Phone routes](../iPeel/Apps/Native.lua), [rider](../iPeel/Apps/Rider.lua), [driver](../iPeel/Apps/Driver.lua), [kitchens](../iPeel/Apps/ExtrasMeals.lua) | [Taxi](../tests/taxi.lua), [mixed kitchens and two-phone orders](../tests/wuber_eats.lua), [in-phone macros and shortcuts](../tests/field_chat.lua), [two-client field checks](PLAYTEST.md#native-apps-preview) |
| [Music](wiki/SpotiFight.md) | [Player](../iPeel/Music.lua), [screens](../iPeel/MusicUI.lua), [Studio](../tools/SpotiFight/README.md) | [Engine](../tests/music-engine.lua), [controls](../tests/music-ui.lua), [integration](../tests/music.lua), [imports](../tests/import_music.py), [browser](../tests/music.cjs) |
| [Language](wiki/Controls.md#language-and-call-wording) | [Selection and fonts](../iPeel/Language.lua), [phone labels](../iPeel/PhoneLocales.lua) | [Locales](../tests/localization.lua), [wording](../tests/alpha/messages.lua) |
| [Field regressions](PLAYTEST.md#candidate-checks) | [Native review](https://github.com/LML-Studio/iPeel/issues/53) | [Controls](../tests/issue53_town.lua), [intent](../tests/issue53_field.lua), [consent](../tests/issue53_consent.lua), [results](../tests/issue53_results.lua) |
| [First impressions](BETA4.md), count, previews and heat | [Home](../iPeel/Home.lua), [Phone](../iPeel/Phone.lua), [Inbox](../iPeel/Inbox.lua) | [State](../tests/unread.lua) · [Native](../tests/glance.lua) · [Browser](../tests/glance.cjs) |
| [Town review](BETA2.md), field snapshots and private reader | [Check](../iPeel/FieldCheck.lua), [reader](../tools/read-field-check.py) | [Field lifecycle](../tests/phone.lua), [inert save tests](../tests/read-field-check.py) |
| Tablet drill-downs and history | [Dashboard](../iPeel/Dashboard.lua) | [Native](../tests/tablet.lua), [tablet views](../tests/stats-tablet.lua), [history](../tests/stats-history.lua) · [Browser](../tests/tablet.cjs) |
| [EQuestFax](wiki/EQuestFax.md) and forecasts | [Reputation](../iPeel/Factions.lua) | [Report](../tests/equestfax.lua) · [Battlegrounds](../tests/factions.lua) · [Browser](../tests/standing.cjs) |
| Personality, settings, welcome and hints | [Courtship](../iPeel/Courtship.lua) | [Native](../tests/letters.lua) · [Browser](../tests/pocket.cjs) |
| Interactive phone charts and session pace | [Stats](../iPeel/Insights.lua), [ledger](../iPeel/Ledger.lua) | [Rank and scenarios](../tests/insights.lua), [login](../tests/stats-login.lua), [controls](../tests/stats-controls.lua), [charts](../tests/stats-trends.lua) |
| Conversations, dated field log and private photos | [Messages](../iPeel/Inbox.lua), [offline importer](../tools/import-photos.py) | [Conversations](../tests/inbox.lua), [photo rotation](../tests/photos.py) |
| Shell, boot, dock, gestures, motion and audio | [Phone](../iPeel/Phone.lua), [Home](../iPeel/Home.lua), [Device](../iPeel/Device.lua) | [Phone](../tests/phone.lua), [embedded services](../tests/taxi.lua) |
| Calls, alerts, four maps and Explore | [Dial](../iPeel/Dial.lua), [Atlas](../iPeel/Atlas.lua), [Alerts](../iPeel/Alerts.lua) | [Both routes](../tests/dial.lua) |
| Heat, pickup estimates, scores and standings | [Signals](../iPeel/Signals.lua), [Ledger](../iPeel/Ledger.lua), [Dashboard](../iPeel/Dashboard.lua) | [Signals](../tests/alpha/signals.lua), [rank](../tests/alpha/rank.lua) |
| Inbox, archived cheers, partner history and photos | [Inbox](../iPeel/Inbox.lua), [texts](../iPeel/Texts.lua) | [Score boundaries, replies and retention](../tests/phone.lua) |
| Guard Radio police scanner | [Guard Radio and Apps](../iPeel/WarTalk.lua), [personal credit](../iPeel/Signals.lua) | [Reports, four fields and privacy](../tests/guard_radio.lua) |
| Discovery, contacts, invitations and whispers | [Social](../iPeel/Social.lua), [Contacts](../iPeel/Contacts.lua) | [Paired clients](../tests/social.lua) |
| Timer, stopwatch, alarms, camera and add-on shortcuts | [Clock](../iPeel/Clock.lua), [Camera](../iPeel/Camera.lua), [Launchers](../iPeel/Launchers.lua) | [Utilities](../tests/utilities.lua) |
| Installation, upgrade and recovery | [Launcher](../iPeel/Integration.lua), [profile transfer](../tools/migrate-profile.py), [kit](../tools/kit.py) | [Synthetic profiles](../tests/migrate-profile.py), [native access](wiki/Controls.md) |

The [matching browser build](wiki/Storyboard.md#between-queues) exercises simulated routes. The [contributor commands](../CONTRIBUTING.md) cover both builds and list the focused Lua exercises. Only the game can establish live discovery, rendering and consent, real wallet changes, in-game audio or protected input.

## Earlier comparisons

The following audit describes the compact alpha and historical studies. Its open questions and names reflect their original dates.



## Phone and native map

This comparison records the earlier phone prototype. For Apps 4, use the [current browser guide](wiki/Storyboard.md#try-the-apps-update). The sections after this comparison track the map interface by revision. Use the [phone decisions](https://lml-studio.github.io/iPeel/phone/#direction) to review changes in scope, and the [archive](https://lml-studio.github.io/iPeel/phone/#archive) to compare the original maps and [140 studies](PLAYBOOK.md).

| Question | Phone prototype | Forever alpha.12 reference |
| --- | --- | --- |
| Where does a call start? | Action in **Call** or landmark in **Map** | Map selection and portrait shortcuts |
| When does INC post? | At the exact count, without a reinforcement step | Exact values, ranges and separate requests for help |
| Which carrier needs a location? | Only the enemy. Protect takes one tap in Call | Both carrier reports, with position or heading |
| What stays visible? | Recent calls, personal pickup timers, match K.O.s and a streak that resets on death | Portrait, local pressure and match K.O.s |
| Does a match invite someone? | Only after a separate tap on Invite in the simulation | No phone matchmaking in this build |

The [phone guide](PHONE.md) describes that prototype. A change in the browser does not resolve a native issue.

## Native map milestones

**Alpha.12 update** · [Darkspear](wiki/Battlegrounds.md) adds local targeting, conditional carrier actions and personal pickup estimates. See [score recovery](wiki/Arcade-and-Layout.md) and the [archived layout studies](PLAYBOOK.md).

**Alpha.11 update** · The tables below preserve the original comparison. The [current field guide](wiki/Battlegrounds.md) covers the site index, pickup notes, score details, two timed Warsong observations and Heading mode. Mouse hints live on hover. The portrait and action strip now lead into the map. Arathi uses named local zones with an explicit pin and fallback, while [team alerts](wiki/Controls.md) have a separate live delivery check.

**Native verification** · Use the [current review register](V1-REVIEW.md) for changes, offline evidence and remaining checks across all 35 original reports. Each outstanding check has an owner. Compare the latest [battleground controls](wiki/Battlegrounds.md) and [audio options](wiki/Arcade-and-Layout.md) with the [field checklist](PLAYTEST.md).

## Original alpha.4 comparison

This historical comparison explains the scope that led to the backlog. Subsequent changes supersede the original gaps below. For the exact screenshots at the time of the audit, see the [archived revision](https://github.com/LML-Studio/iPeel/tree/0a1b0a854d3ea2a94e8c203c086d38deaaa228c8/docs/media/alpha).

This compares [storyboard 14](../storyboard/README.md) with [Forever alpha.4 at 0a1b0a85](https://github.com/LML-Studio/iPeel/tree/0a1b0a854d3ea2a94e8c203c086d38deaaa228c8). **Present** means implemented in Lua. **Partial** identifies the difference. **Missing** means no corresponding player control or behavior. The browser simulates every match, observation and chat action. All in-game acceptance is pending.

**Queue** · The alpha showed tickets and aggregates in [one panel](media/alpha/LobbyLegacy.png). It omitted the separate views, history chart, minimized ticket clock and scenarios in [`qDraw`, `qGraph` and `qModel`](../storyboard/src/queue.js). See [Queue](wiki/Queue.md) for the current dashboard and its data limits.

## Alpha.6 follow-up

The map now has [edge tabs](media/alpha/Rails.png) and the report has [independent sizing](media/alpha/LobbyEdit.png). [Custom messages](media/alpha/Messages.png) include eight map and faction openings. Countdown visibility, live delivery, unverified keys and the remaining layout gaps stay open. Review the [playtest card](PLAYTEST.md) alongside the historical comparison below.

## Queue report in alpha.5

The alpha.4 tests checked that a ticket and summary were present. They could pass with no trend, no four-view navigation and no projection control. The tests now open each view and exercise its data and gestures. Keep [the original reference](media/queues.jpg) alongside the [new Lua render](media/alpha/Lobby.png) when reviewing. Neither is evidence of a native run.

| Reference behavior | Implemented in alpha.5 | Difference to review |
| --- | --- | --- |
| Single and four-ticket layouts | [One clock](media/alpha/LobbySolo.png), four independent waits and averages, ticket selection and mini clock, invitation handoff | Real queues are read-only. The demo owns ticket removal, simulated invitation and result entry. Check localized names, suspended and unknown slots. |
| Overview | Win ring, per-map split bars and filters, session summary, 12 results, five metrics, pinned result, previous period and progress strip | [Forever](media/alpha/LobbyCharacter.png) shows character totals where available. [A fresh log](media/alpha/LobbyFresh.png) contains no invented rows. Earlier local totals survive. |
| [Session](media/alpha/LobbySession.png) | Per-map counters, draws, honor per hour, streak, coverage, latest six rows with scrolling and confirmation to reset | A login starts a new session. A UI reload can restore the saved session. [History](media/alpha/LobbyHistory.png) keeps up to 64 rows per map. Totals outlive the 256-row session buffer until reset. |
| [Records](media/alpha/LobbyRecords.png) | Four portrait cards with maximum kills, finite and overall ratios, deathless record, best streak and honor | Unobserved measures stay unavailable. Old best ratios may have no source pair. |
| [Reputations](media/alpha/LobbyRep.png) | Progress and three projections from up to 20 local results per map. Interactive win rate and game mix. | Needs a readable standing change and matching faction. Verify late bonuses, missing values and the cap. |
| [PvP Rank](media/alpha/LobbyRank.png) | Level, points, cap, measured samples and scenario estimates by map | Native client view. Tildes indicate provisional rewards. Alterac requires measured gains. [Check real readings](https://github.com/LML-Studio/iPeel/issues/5). |
| [Interactive study](media/alpha/LobbyLog.png) | Both faction profiles, disposable results, reduced motion, minimize and restore with draft, private practice data | The client uses English labels, its own font metrics and the player's faction. Escape follows native window dismissal. Mouse controls the tabs. Check text, shape, contrast, scale and movement against the study. |

[Ledger logic](../iPeel/Ledger.lua) · [Report layout](../iPeel/Dashboard.lua) · [Queue test cases](../tests/alpha/dashboard.lua) · [Ledger test cases](../tests/alpha/ledger.lua)

## Release review register

[Live issue list](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue%20is%3Aopen) · [Milestone](https://github.com/LML-Studio/iPeel/milestone/1) · [Decision rule](roadmap.md)

This is the audit snapshot, not a live counter. Use the linked issues to capture revisions, failed checks, missing inputs, explicit scope decisions and the build tested. No feature is accepted by omission. Review each issue with the owner and require zero open issues across the repository before considering an RC. An unlabelled report counts too.

| Issue | Evidence at the audit |
| --- | --- |
| [#1 Calls and budget](https://github.com/LML-Studio/iPeel/issues/1) | Field check |
| [#2 Carrier state](https://github.com/LML-Studio/iPeel/issues/2) | Field check |
| [#3 Pressure coverage](https://github.com/LML-Studio/iPeel/issues/3) | Field check |
| [#4 Launcher and Settings](https://github.com/LML-Studio/iPeel/issues/4) | Field check |
| [#5 Queues and results](https://github.com/LML-Studio/iPeel/issues/5) | Field check |
| [#6 Compact input](https://github.com/LML-Studio/iPeel/issues/6) | Field check |
| [#12 Opening timing](https://github.com/LML-Studio/iPeel/issues/12) | Fixed in mocks, replay in Forever |
| [#13 Control changes](https://github.com/LML-Studio/iPeel/issues/13) | Fixed in mocks, replay in Forever |
| [#14 WSG confirmation](https://github.com/LML-Studio/iPeel/issues/14) | Fixed in mocks, replay in Forever |
| [#15 Final scores](https://github.com/LML-Studio/iPeel/issues/15) | Fixed in mocks, replay in Forever |
| [#16 Return to queue](https://github.com/LML-Studio/iPeel/issues/16) | Fixed in mocks, replay in Forever |
| [#17 First-run guide](https://github.com/LML-Studio/iPeel/issues/17) | Fixed in mocks, replay in Forever |
| [#18 Practice and lock](https://github.com/LML-Studio/iPeel/issues/18) | Fixed in mocks, replay in Forever |
| [#19 Audio feedback](https://github.com/LML-Studio/iPeel/issues/19) | Fixed in mocks, replay in Forever |
| [#23 Match can read LIVE without a start signal or while the match is ending](https://github.com/LML-Studio/iPeel/issues/23) | First priority, reproduced offline |
| [#24 Stop unavailable incoming shortcuts and stale counts after a different action](https://github.com/LML-Studio/iPeel/issues/24) | First priority, reproduced offline |
| [#25 Retire expired Warsong prompts and reports after flag changes](https://github.com/LML-Studio/iPeel/issues/25) | First priority, reproduced offline |
| [#26 Remove the stale cooldown refusal when a call charge returns](https://github.com/LML-Studio/iPeel/issues/26) | Reproduced offline |
| [#27 Keep a short K.O. streak when a tactical call interrupts the effect](https://github.com/LML-Studio/iPeel/issues/27) | Reproduced offline |
| [#28 Restore editable match openings and visible preparation timing](https://github.com/LML-Studio/iPeel/issues/28) | Design gap or incomplete evidence |
| [#29 Restore Warsong direction, carrier ages and separate friendly and enemy observations](https://github.com/LML-Studio/iPeel/issues/29) | Design gap or incomplete evidence |
| [#30 Decide and implement the two silent Warsong carrier targets](https://github.com/LML-Studio/iPeel/issues/30) | Design and protected input review |
| [#31 Restore objective navigation, ownership cues and Alterac siege list](https://github.com/LML-Studio/iPeel/issues/31) | Design gap or incomplete evidence |
| [#32 Match incoming counts and reinforcement choices to each battleground](https://github.com/LML-Studio/iPeel/issues/32) | Design gap or incomplete evidence |
| [#33 Restore individual pickup markers and evidence-based buff clocks](https://github.com/LML-Studio/iPeel/issues/33) | Design gap or incomplete evidence |
| [#34 Restore score detail and qualify per-map projections](https://github.com/LML-Studio/iPeel/issues/34) | Design gap or incomplete evidence |
| [#35 Match pressure levels, explanation and critical feedback to the approved meter](https://github.com/LML-Studio/iPeel/issues/35) | Design gap or incomplete evidence |
| [#36 Restore hover previews, keyboard access and layout controls](https://github.com/LML-Studio/iPeel/issues/36) | Design gap or incomplete evidence |
| [#37 Review arcade cues, volume controls and tactical priority](https://github.com/LML-Studio/iPeel/issues/37) | Design gap or incomplete evidence |
| [#38 Reconcile portrait reactions, optional effects and K.O. placement](https://github.com/LML-Studio/iPeel/issues/38) | Design gap or incomplete evidence |
| [#39 Review all four native statistics views against the storyboard in Forever](https://github.com/LML-Studio/iPeel/issues/39) | Dashboard implemented, review in Forever |
| [#40 Check native build, performance, media rights and recovery before RC](https://github.com/LML-Studio/iPeel/issues/40) | Build and release review |
| [#41 Edge and report controls](https://github.com/LML-Studio/iPeel/issues/41) | Native placement, resizing, drag release and persistence |
| [#42 Editable calls](https://github.com/LML-Studio/iPeel/issues/42) | Editing, per-character isolation, template dispatch and channel checks |
| [#43 Seven languages](https://github.com/LML-Studio/iPeel/issues/43) | Native fonts, translated events, vocabulary and layout |

## Original reproduction steps before the alpha.7 fixes

These cases reproduced against the [mock client](../tests/alpha/wow.lua) at the audited revision. A mock chat request ends in memory. The [eight existing regressions](qa.md) and the smoke suite passed separately.

| Priority and reproduction | Observed in alpha.4 | Acceptance check |
| --- | --- | --- |
| 1. Enter AB with no readable phase or start timer. Press Help. Separately, go from phase 3 to phase 4 and press Help. | [`refresh`](../iPeel/Signals.lua) showed LIVE and [`Call`](../iPeel/Calls.lua) requested chat without a start signal. Phase 4 still showed LIVE while the call reported the match had ended. | Expose uncertainty. Test missing, delayed, expired and contradictory signals. Keep the display and allowed actions consistent, including re-entry mid-match. |
| 1. Press a Farm INC shortcut during preparation or after completion. In an active match, choose INC, enter 12, then press Heal. | [`perform` and `send`](../iPeel/Board.lua) still opened the picker outside play. The picker stayed open after Heal, hiding the new message behind the old count. | Disable unavailable shortcuts. Changing intent clears the old count and preview. No stale confirmation can spend a charge. |
| 1. With the WSG score visible, request an unknown carrier, wait over three seconds, then simulate pickup, report Tunnel and drop. | The repeat prompt outlived its validity. The last report and selected location survived the drop. [`status`](../iPeel/Board.lua) displayed scores in place of flags. [`FlagState`](../iPeel/Calls.lua) did block another dropped-flag report. | Expire the prompt. Invalidate only the affected sighting. Keep both flags and phase readable alongside the score. |
| 2. Spend two charges together, attempt a third and wait 5.3 seconds. | [`resetBudget`](../iPeel/Board.lua) restored **x2** beside **Ready in 5.0s**. | Update or retire the refusal when the first charge returns. Repeat at seconds 0, 3, 4, 5 and 8. |
| 2. In practice, trigger K.O., Help and K.O. within four seconds. | [`ClearEffects`](../iPeel/Effects.lua) reset the chain to one. Two uninterrupted tests reached tier two. | Give the call visual priority and preserve the short streak. Keep tests out of real counts. |

## Four map comparisons

The audit compared [`targets` and `layout`](../storyboard/src/arena.js) with [`nodes`](../iPeel/Calls.lua) by index. All 48 normalized names and relative coordinates matched, as did the 31 site icon indices outside Warsong. Compare the [offline renders](media/alpha/Maps.png) with the browser scenes below. `available` and `message` correspond to Lua `Actions`, `Control` and `Describe`.

| Map | Present | Partial or missing |
| --- | --- | --- |
| [Warsong](media/warsong.jpg) · [Lua](media/alpha/WSG.png) | 17 points, Horde north, relative wording, separate Tunnel and ToT, left EFC, right support, Offense and Protect. Home and dropped flags block the affected report. | Missing **heading to**, two independent last sightings with ages, persistent mouse legend and unavailable indicators. [`flagView`](../storyboard/src/tools.js) shows the intended split. Lua offers a second identical click within three seconds for unknown possession. Offense can still give a generic instruction. Both silent Target buttons are [deferred](roadmap.md) pending reliable carrier identity and secure combat tests. |
| [Arathi](media/farm.jpg) · [Lua](media/alpha/Farm.png) | Five bases, perimeter and both Blacksmith approaches. Local shortcuts and large row change with control. Friendly gives INC, Help, Clear. Contested adds Attack. Enemy or neutral gives Attack. | Unknown exposes all four actions. Selection and contest both use gold. The tooltip carries ownership. Missing the named site list, five bonus markers and score detail. |
| [Darkspear](media/darkspear.jpg) · [Lua](media/alpha/DS.png) | Four outer bases use Arathi's action rules. The crossing has distinct Hold, Take Mid and Cap Now commands. Two bridges remain visible. | Missing site list, four regeneration or Berserker indicators and score detail. [`readDarkspear`](../iPeel/Calls.lua) matches localized sites against both sides of widget 7860. Check neutral and interrupted captures on both factions. |
| [Alterac](media/alterac.jpg) · [Lua](media/alpha/AV.png) | 21 points including mines, graveyards, towers and commanders. INC, Help, Clear, Attack and Defend. Observed siege clocks can appear on the map. | Missing 21-name selector and active siege list. Five fixed labels supplement hover. Commanders use asterisks. [`scan`](../iPeel/Calls.lua) relies on English site names and known icon families. Test localized names and unknown ownership. Neither design forecasts AV scores. |

**Separate the clocks.** [`Control`](../iPeel/Calls.lua) uses reported contested time where available. It drops expired time without declaring a winner. [`bonusView`](../storyboard/src/tools.js) instead models 11 independent pickup observations across WSG, AB and DS. The original Lua build retained the two Warsong hut locations and two decorative leaves. It lacked Arathi pickup type selection, personal pickup, estimated, available and unknown states. Require a reliable site and interval before starting a live clock. In the preview, expiry returns to **?**.

**Scores.** [`scoreboard` and `fitsMatch`](../iPeel/Signals.lua) check AB, DS and WSG widgets and final totals. The stable, changing and unknown projections in [`scoreView`](../storyboard/src/tools.js) are fictional. Verify scoring ticks, changed control and DS deposits before estimating a result or time.

## From entry to the next call

| Interaction | Alpha.4 evidence and remaining work |
| --- | --- |
| Match and opening · Partial | [`LiveMap`, `dispatch`](../iPeel/Signals.lua) and [`OnSignals`](../iPeel/Main.lua) check PvP instance, map, spectator signal, phase and timer. A click requests the faction preset. At the start, regular actions replace it. [`openerView`](../storyboard/src/tools.js) also offered editing, save per map and faction, restore, skip and a visible briefing. Eight seconds was a rehearsal value. |
| Counts · Partial | [`picker`, `validateCount`](../iPeel/Board.lua) support the [Farm example](media/alpha/Count.png), immediate ranges, separate 0 to 4 reinforcements, Shift for two, preview and cancellation on control change. [`pickOpen`](../storyboard/src/arena.js) also offered **send 1–2**, **6–9** on DS and AV, and a limit of 15 on AB and DS. Lua uses AB's **5–10** everywhere and accepts 1 to 40, including 40 at Camp in the mock. Enter clears focus. **CALL EXACT** commits. |
| Team and personal · Present | [`teamChannel`, `Call`, `Budget`](../iPeel/Calls.lua) request instance chat. Only Help and Opening can use a verified instance raid leader warning without a home group. Heal and Dispel use Say only. No home party fallback, automatic retry or forced speech bubble. Two attempts per rolling five seconds, shared across actions. Practice has a separate pool. A rejected API attempt costs a charge. Only a recipient can confirm delivery. |
| Nearby pressure · Partial | [`pressure`, `PressureText`](../iPeel/Signals.lua) count the player, group contacts and visible enemy players independently of the selected site. Checked distance up to 80 yd, approximate 40 yd or [separate counts](media/alpha/Pressure.png) replace simulated samples. [`localBalance`](../storyboard/src/arena.js) had named levels and a full critical bar at two enemies per ally. Lua uses proportions and different color thresholds. No critical pulse or clickable detail panel. Hover or use `/pingfist range`. |
| Input and feedback · Partial | [`button` and `Tip`](../iPeel/Core.lua) provide press checks, tint and mouse hints. [`Feedback`](../iPeel/Board.lua) shows text and route. Missing the general hover preview in the receipt, [keyboard hints](../storyboard/src/tips.js), focus traversal, WSG Enter and Shift+Enter. Escape covers the picker and dialogs. Browser touch holds and the K test key are simulation controls. |

## Settings, presentation and recovery

| Surface | Alpha.4 evidence and remaining work |
| --- | --- |
| Gear and layout · Partial | [Settings](media/alpha/Config.png) and [`InitSettings`](../iPeel/Panels.lua) cover lock, reset, sound, K.O., motion, launcher, automatic board and queue, stats, four practice maps and return to live. [`Grip` and `Place`](../iPeel/Core.lua) support drag, wheel scaling and screen bounds. [`Collapse`](../iPeel/Board.lua) adds an edge tab. Eight portraits and angled controls follow the [compact layout](../storyboard/src/ink.css). Missing [opacity and direct width controls](../storyboard/src/tools.js). The large workshop view stays in the browser. |
| Sound · Partial | [`Audio`](../iPeel/Core.lua) and [`send`](../iPeel/Board.lua) use TapA, Call, Shield for Help, Blocked, Mend, Cleanse and one K.O. cue. TapB ships unused. Protect and Defend use Call. The [12-cue design](../storyboard/src/arcade.js) includes rotating taps, a targeting cue, Double and Surge, individual previews, master and three group levels, overlap limits and quieter celebrations during calls. Verify supported controls without changing game volume. The [kit](../tools/kit.py) substitutes non-vocal audio for the private recording. |
| Personal K.O. · Present | [`personalHit`](../iPeel/Signals.lua) checks PARTY_KILL, readable player attribution and opposing player identity, filtering duplicate victims. [`KillingBlow`](../iPeel/Effects.lua) gives three tiers, a private bubble with the board visible and an [independent mark](media/alpha/Impact.jpg). Off, 3, 4 or 5 seconds, reduced motion and test mode are available. Check assists, allies, pets, NPCs and restricted events produce no false celebration. |
| Animation · Partial | Lua scales and fades the mark and fades a single bubble. Seven lines remain from a design with 17. The four map-specific jokes are absent. Missing [layered lettering, portrait accents, sparks, recovery flash, ambient glints and bonus effects](../storyboard/src/fx.css), separate impact and ambient switches and automatic obstacle avoidance. Check overlap, silence, static readability and click-through when locked. |
| Access · Present | [`installLauncher`, `RefreshLauncher`, `installPage`, `installSlash`](../iPeel/Integration.lua), [binding](../iPeel/Bindings.xml) and [manifest](../iPeel/iPeel.toc) provide one default fist, launcher recovery, native Settings, searchable title metadata, `/pingfist` with `/pingfistui` fallback and an unassigned toggle. Verify actual search and disabled states, drag without opening, SMBHUD inactive and active in both load orders, collected and parked, then restored. |
| Saved state · Present | [`LoadDB`](../iPeel/Core.lua) keeps preferences and positions per character. [`InitGuide`](../iPeel/Panels.lua) adds account-wide version dismissal and a private first call. Temporary confirmations, charges and victim filters are in memory. Verify reload, character changes and interrupted onboarding. |

**Workshop only.** [Review tools](../storyboard/src/tools.js), [names](../storyboard/src/names.js), style voting, notes, import and export, route sketches and switches for faction, ownership, permissions and coverage are review aids. Keep simulated opponents, queues, invitations and match records out of gameplay.

**Retest.** Begin with [private practice](wiki/First-Call.md). Repeat [call](../tests/alpha/calls.lua), [field](../tests/alpha/field.lua), [signal](../tests/alpha/signals.lua), [HUD](../tests/alpha/hud.lua) and [surface](../tests/alpha/surfaces.lua) checks. Record the exact Forever build, revision, locale, side, group role, combat state, UI scale and observed result in the [field protocol](validation.md). Verify live delivery only with consenting teammates.
