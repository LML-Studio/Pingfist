# iPeel regression checks

Start with the [contributor commands](../CONTRIBUTING.md) and [delivery map](PARITY.md) for the revision under test. The [field checklist](PLAYTEST.md) and [evidence guide](validation.md) cover what a player must still verify. A clean run in a mock client leaves [Forever review #53](https://github.com/LML-Studio/iPeel/issues/53) open.

## Which check answers my question?

| Risk | Reproduce offline | Check in Forever |
| --- | --- | --- |
| A career disappears on login | Compare [login coverage](../tests/stats-login.lua) and [saved results](../tests/stats-history.lua). | Check Forever and iPeel totals independently before queuing. A new Session can be empty even when the character has a career. |
| Positive K.O.s vanish from Trends | Check [chart samples](../tests/stats-trends.lua), [phone pickers](../tests/stats-controls.lua) and [tablet views](../tests/stats-tablet.lua). | Compare individual scorecards with the axis, a positive bar, a baseline zero and a missing value. Check both themes and the smallest scale. |
| One driver appears twice | Check [rider compatibility](../tests/wuber_rider.lua) and [discovery](../tests/discovery.lua). | Compare one willing driver's offer on both networks. Check one listing without a network badge. Confirm the booking owner and ticket independently on each side. |
| The wrong partner sends a picture | Exercise [portrait selection and persistence](../tests/partner_choice.lua) with [score milestones](../tests/heart-rewards.lua). | Verify the chosen name, portrait, conversation and album at 5, 10, 15 and 20 personal K.O.s. Compare Fan club fallback and a different character. |
| An alt's gold disappears | Exercise [switching, reload and old balances](../tests/bank-persistence.lua). | Visit A, B, then A on one account save. Check both wallets and the confirmed share of the total. A measured zero needs confirmation. Keep unknown readings out of the sum. |
| A press follows you out of a field | Exercise [in-phone macro keys](../tests/field_chat.lua), [ordinary routes](../tests/issue53_field.lua) and [town recovery](../tests/issue53_town.lua) separately. | Leave the field. No old key should intercept Map, Taxi, Home or Back. Confirm delivery of a useful call with a willing teammate. |
| The wrong person receives an action | Compare a [stale profile](../tests/issue53_consent.lua) and a [changed taxi fare](../tests/taxi.lua). | Recheck identity, price and permissions with consenting peers. Never retry an uncertain trade on the strength of a phone receipt. |
| One score pays out twice | Compare [missing, zero and amended results](../tests/issue53_results.lua) with [photo eligibility](../tests/heart-rewards.lua). | Compare the scoreboard, ledger and private response after a death, loading screen and new game on the same map. |
| [#91 · The badge falls behind the icon](https://github.com/LML-Studio/iPeel/issues/91) | Compare [read status](../tests/unread.lua), [Home and dock](../tests/glance.lua) and [thread history](../tests/inbox.lua). | With sound off, hover the Messages icon. Read one of two arrivals. Check which opens, how the count changes and what dismissal leaves in Messages. |
| A search lingers after the phone closes | Compare [discovery timing](../tests/discovery.lua), [phone visibility](../tests/discovery_phone.lua) and [map data](../tests/worldmap_data.lua). | Check a located fare, an empty search and a lost connection. Dock mid-search and check that wake alone never starts another. |
| An offer outlives its terms | Exercise [learned recipes](../tests/craft_scan.lua), [service exchange](../tests/craft_wire.lua) and [two simulated BonkBay phones](../tests/craft.lua). | Check a changed fee, stock and group. Test Market consent, expiry and leaving separately. The customer and artisan must agree on the same terms before any manual trade. |
| The first balance looks like income | Compare [ClamCents receipts](../tests/bank.lua) with the [read-only phone views](../tests/bank-ui.lua). | Reopen after a coin pickup and after collecting seller mail. Compare against the wallet. Do not publish personal figures. |
| A joke looks like a report | Check [edition inputs](../tests/news_build.py) and [reading and return paths](../tests/news.lua). | Check ten dated WoW Forever articles credited to Wowhead and three illustrated Troll News jokes without a source credit or extra fiction badges. Compare both themes. |
| A reminder repeats after a field change | Exercise [pickup clocks](../tests/pickups.lua) with personal aura data. | Compare the ten-second notice, estimated return and one buzz. A second player taking the buff must not start your timer. |
| [#89 · SpotiFight starts silently](https://github.com/LML-Studio/iPeel/issues/89) | Compare [login timing](../tests/music_login.lua), the [Home controls](../tests/widget-music.lua), [engine](../tests/music-engine.lua) and [player](../tests/music-ui.lua). | Listen after login, zone and combat transitions. Check the saved switch, mute and any competing source. |
| [#90 · KekTok flashes between pages](https://github.com/LML-Studio/iPeel/issues/90) | Compare [immediate playback](../tests/wartalk.lua) with [delayed texture loads](../tests/flicker.lua). | Watch the actual art through a loop with the pointer away. A moving progress bar alone cannot verify the picture. |

The [Trends fixture](../tests/stats-trends.lua) uses four fictional K.O. counts of 3, 9, 13 and 6. Expect four distinct columns and an upper tick of 15. Separate controls include measured zeros and missing scores. Test the same distinction on an actual scorecard when one is available. Never manufacture a match or edit a character's log for the test.

For a public Daily Crit edition, run `python -B tools/news/build.py --check --public` and `python -B tests/news_build.py` from the repository root. A private local article must never pass the public edition check.

When testing Apps, include a fixture that follows subdirectories in [the manifest](../iPeel/iPeel.toc), such as [field_chat.lua](../tests/field_chat.lua). A loader that matches only filenames at the root skips the nested Apps modules. Record the list of checks run and any failures on the same revision.

## How older tickets carry forward

The [original 35 reports](V1-REVIEW.md) include thirteen compact regressions. The active field plan in [#53](https://github.com/LML-Studio/iPeel/issues/53) combines the applicable scopes of #1 through #5, #40 and #43. [Individual carrier targeting](https://github.com/LML-Studio/iPeel/issues/30) was dropped. Keep carrier reporting separate from targeting.

- **Phone migration.** Replay [#61 through #65 and #67](PLAYTEST.md#regressions-to-replay) across field changes, interrupted input, death, docking and compact recovery.
- **Town reviews.** Follow [beta 2](BETA2.md), [beta 3](BETA3.md) and [beta 4](BETA4.md) for #68 through #72, #74 through #79 and [#81](https://github.com/LML-Studio/iPeel/issues/81). Recheck the greeting with current Home controls. The earlier two-card layout belongs to that build.
- **Browser only.** [#84](https://github.com/LML-Studio/iPeel/issues/84) closed after [the fixture correction](https://github.com/LML-Studio/iPeel/commit/9ff4a0e717dce21a26418e2b1c2b553bf1c0f916). In both builds, read the welcome before checking the newest result in [romance.cjs](../tests/romance.cjs). An unread greeting can legitimately take focus. Keep the separate unread-position check.

## Pingfist regression checks

> **Design archive** · The prototype and compact alpha below document earlier names, layouts, checks and kit contents. Follow the [current handoff](HANDOFF.md) for iPeel. Use the [current kit instructions](INSTALL.md) for packaging.

## Phone prototype

[Open the phone](https://lml-studio.github.io/iPeel/phone/) · [Phone guide](PHONE.md) · [Decisions](https://lml-studio.github.io/iPeel/phone/#direction) · [Build locally](../storyboard/README.md)

Use sample data. For each run, record the revision, browser, viewport, battleground, team and the exact steps that produced the result. Compare the hosted and standalone builds.

| Drill | Expected result |
| --- | --- |
| Arathi · choose **Call → INC → Blacksmith → 3**, then repeat through **Map** | Each route posts one line with the same location and count. Back and Cancel post nothing. |
| Warsong · compare **Protect** with an enemy report from the tunnel | Protect requests support without a position. The enemy report names exactly one of 17 places. |
| Darkspear · change flag possession | Take mid and the two carrier orders appear in different states. |
| Alterac · search **Places** and report 40 incoming | The result uses the chosen landmark. The panel remains usable with touch or keyboard. |
| Alerts · dismiss a call and reopen Messages | The notification disappears. The line remains in the thread. |
| Personal pickups · trigger Regen and Berserking | The two estimates count down independently. Neither proves a live spawn. |
| Streak · step through 1 to 11, then die | The bar is full at 5. Flames intensify through 10 and hold at 11. Death cools the bar and keeps the total. |
| Partner texts · set a female Gnome, add five K.O.s, die and end the match | A male Gnome reacts to five. The inbox shows one private text. Team, individual cheers and Match are independent. |
| Partner photos · try 0, 1, 4, 5, 9, 10 and 11 K.O.s | Photo sets change at 1, 5 and 10. The most affectionate text starts at 11. Check three different photos and the next draw with the same sender and score. |
| Preview · browse all 12 images for one partner | No text is sent and the next draw stays unchanged. Check focus when the last arrow becomes disabled. |
| Partner history · end 21 matches, reopen the thread and scroll up | Games 2 through 21 remain in order after reload. Open attachments near each end and in the middle. Swipe down or press Escape and check the scroll position. Cancel clearing, then confirm. Only partner texts disappear. |
| Names · open New 50, filter by family and compare a new pick with Andruid | Each family has ten names. Favorites persist and the search link uses the exact displayed spelling. |
| Map · toggle detail, zoom and revisit a stop from Explore | The stop remains identifiable. Navigation alone posts nothing. |
| Swipe the apps, then swipe a notification | The first gesture changes pages. The second clears one alert only. |
| Minimap · search DBM, compare AtlasLoot gestures and toggle Wuber | Settings, items and alternate actions stay local. Absent Wuber has no tile on page two. |
| Match · compare a mutual and a one-sided like, then revisit Contacts | Only mutual interest saves a match. Invite remains manual. Offline and full-group cases cannot start a new invitation. |

After building both versions, run these checks from the repository root.

- `node tests/phone-routes.cjs` compares [Call and Map](../tests/phone-routes.cjs) across 48 locations, both factions and both flag states.
- `node tests/direction.cjs` checks the home screen, edits, streaks, alerts, camera, launcher, six sizes, the older 78 identity previews, five PvP families, the 50 CurseForge links, comparison and shortlist persistence.
- `node tests/identities.cjs` checks the 50 Azeroth names, original favorites, six finalists, direct links, touch, mouse and keyboard, including short gestures and taps above Settings.
- `node tests/ipeel.cjs` compares 48 locations and 12 call template shapes with the Lua source. It exercises both startup paths, all 11 planning topics and 22 preview actions. The 33 listed Forever checks remain manual.
- `node tests/romance.cjs` checks 16 portrait choices in both builds, the automatic race and gender defaults, overrides, opt-out, private delivery and final scores of 0, 1, 4, 5, 10 and 11. It exercises 80 distinct reactions, the 20-text limit, a new tab, reloads, invalid saved rows, clear and cancel actions and photo framing on compact, laptop and large screens. It checks the shuffle and earlier portrait-only messages.
- `node tests/partner-albums.cjs` opens all 192 attachments in each build. It checks local file uniqueness and size, WebP decoding, score labels, touch and keyboard navigation, focus recovery, wake, empty history after preview and zero album requests at web startup.
- `node tests/timepiece.cjs` checks presets, custom durations, lap splits, reloads, date boundaries, clock changes and alert dismissal.
- `node tests/feedback.cjs` checks audible signal, mute, volume, keyboard and gesture cues, alarm cutoff and missing audio support.
- `node tests/cheers.cjs` checks 60 unique private lines, four teammate pools, bursts, drafts, dismissal, death and match resets.
- `node tests/launchers.cjs` checks the [add-on shortcuts](../tests/launchers.cjs), gesture variants, search, fallback tiles and panel bounds.
- `node tests/phone-social.cjs` replays the [Match and Contacts scenarios](../tests/phone-social.cjs), including unavailable contacts and saved history.

The [140 archived studies](PLAYBOOK.md) have their own suites below. Their controls and saved choices differ from the current phone. Neither browser exercise proves delivery, game permissions or native rendering.

## Native baseline · 0.1.0-alpha.12

**Thirteen cases fixed in the Lua simulation. Native verification is pending.** The [initial alpha](https://github.com/LML-Studio/iPeel/tree/1711592f4d5fa42cbe26b14f5218bd061cc1ae22) exposed the first eight cases below. The [review register](V1-REVIEW.md) preserves the original field assignments. Never record a simulated send as proof a teammate received anything.

The [storyboard audit](PARITY.md) also names five cases outside those eight checks. The [RC check](roadmap.md) stays separate from normal build checks.

## Native field feedback

- [Score recovery](../tests/alpha/signals.lua) and [self pickups](../tests/alpha/arcade7.lua) cover hidden attribution, delayed data, a short unreadable phase, invalid timestamps, interruption and map exit. [Range checks](../tests/alpha/readings7.lua) include preparation.
- [Tactical checks](../tests/alpha/tactics7.lua) cover both sides of the flag, conflicting observations, localized POIs, a distance tie, a held gesture and reentry into the same map. [Opening checks](../tests/alpha/speech8.lua) separate editing and sending. [Report checks](../tests/alpha/dashboard.lua) verify all twelve overlapping ring sectors.

## Archive checks for the five Playbook volumes

- After both storyboard builds, run `node tests/plays.cjs` to check the [first eighty layout studies](PLAYBOOK.md) online-style and offline. The 3,840 objective states are a layout sweep. The interaction suite covers representative gestures. No browser can certify a game event.
- Run `node tests/phones.cjs` for Volumes III to V. Each build exercises 960 core app openings and 2,880 calls across four battlegrounds. Also check the side keys, pending reports, clipped targets, volume and message settings, the two-call dock, control of the flag and recovery after closing. Use sample data only.
- Run `node tests/quiet.cjs` for all 20 Volume V homes on four fields. Each build adds 240 app launches and 160 docked support calls. Test both directions of Duo interest, the Friends filter after reload, offline invites, the Wuber fallback, the four streak thresholds and the photo countdown. The automated photo export and cancellation checks use the single-file build. Test a hosted copy over HTTP separately.
- Run `node tests/handsets.cjs` to rehearse every Volume IV home and 320 custom side calls per build. Check the upper and lower keys from Home and the dock, volume restoration, keyboard input, touch, a widget swipe and power recovery. Check both dark and light backgrounds at game size.

## Compact HUD and incoming calls

- [HUD tests](../tests/alpha/hud10.lua) exercise the action strip, automatic subzones, pinning, lost zone information, changed targets during input and panel recovery.
- [Alert tests](../tests/alpha/alerts10.lua) use simulated logged messages and party identities. They cover blocked traffic, team filtering, bounded fragments, throttling and a local test.
- Offline previews use simulated data. Confirm subzone names in each locale and delivery between two consenting clients in the [field checklist](PLAYTEST.md).

## Speaking portraits and match totals

- [Speech fixtures](../tests/alpha/speech8.lua) compare the outgoing payload with the bubble, including custom calls, seven languages, long text, rejected inputs, an overlapping K.O., layout changes and reduced motion. Chat destinations are stubs.
- [Match fixtures](../tests/alpha/heat8.lua) separate test and live totals, reconcile the scorecard, reject duplicate victims and verify five, ten, rest, folding, deaths and resets on consecutive matches.
- [Original cel source](../tools/portrait-art.cjs) draws the expression and badge sheets. The repository check verifies shape, texture encoding and distinct, nonempty cels. Check the actual frame rate, fonts and battle events in [Forever](PLAYTEST.md).

## Five earlier fixes and feature coverage

- [Phase, pressure and scores](../tests/alpha/readings7.lua) checks missing phase, stale countdowns, late entry, end transitions and the loss of a stable forecast.
- [Tactical input](../tests/alpha/tactics7.lua) checks invalid shortcuts, expired prompts, charge feedback, heading, counts, two factions and seven languages.
- [Field controls](../tests/alpha/field7.lua) checks openings, selection, siege reordering, pickup expiry, separation from shortcut rows, keyboard safety and opacity.
- [Arcade](../tests/alpha/arcade7.lua) checks interruption without lost streak, isolated practice, mute and priority, placement and motion.

The default suite includes both new fixtures and all four earlier feature files. The two separate regression modes replay the original eight cases and the [five new cases](../tests/alpha/recovery.lua). The [verification register](V1-REVIEW.md) maps each result to a remaining review.

## Controls and localization

The [edge fixture](../tests/alpha/edge.lua) tests both directions and drag cancellation. The [report fixture](../tests/alpha/dashboard.lua) separates the locks, clamps the corner and exercises the first wheel step on constrained screens. The [editor fixture](../tests/alpha/messages.lua) covers 25 templates in seven languages, invalid text, held clicks, overrides, previews and routing. The [locale fixture](../tests/alpha/locales.lua) checks language selection, aliases, fallback, format arguments, all 48 map points and report views.

Offline illustrations use the Lua frame tree, game textures, sample data and local rendering. Barlow is bundled. Simulated Russian, Simplified Chinese and Korean use Arial Bold, Microsoft YaHei and Malgun Gothic respectively. Check the real glyphs, tooltip wrapping, nameplates and input behavior with the [Forever checklist](PLAYTEST.md).

## How to read the checks

| Layer | What the check establishes | What it cannot establish |
| --- | --- | --- |
| [Lua smoke suite](../tests/alpha/run.lua) | The compact fixtures use synthetic frames. Four maps, channel selection, separate budgets, layout recovery, queue samples, range guards and personal effects run through their ordinary paths. | Whether a live client exposes a particular unit, callback or channel. |
| [Queue interactions](../tests/alpha/dashboard.lua) | Four independent tickets, five views, empty and partial data, minimized clock, editable demo, reset confirmation, invitation recovery and no queue or chat requests. | [Actual pacing, art, input and scale on Forever](https://github.com/LML-Studio/iPeel/issues/39). |
| [Character stats](../tests/alpha/character.lua) | Four map pairs, objectives, missing and restricted counters, partial totals and draws. | [Compare with the character's Statistics panel](https://github.com/LML-Studio/iPeel/issues/5). |
| [PvP rank](../tests/alpha/rank.lua) | Thresholds, weekly ceiling, rank changes, missing rewards, event weeks and forecasts. | [Verify the actual rank, bonus and reward at match end](https://github.com/LML-Studio/iPeel/issues/5). |
| [Local history](../tests/alpha/ledger.lua) | Migration, bounded storage, corrections, forecasts and demo isolation. | [Actual coverage, units and timing of native readings](https://github.com/LML-Studio/iPeel/issues/5). |
| [Original map checks](../tests/storyboard.cjs) | File and HTTP builds, simulated gestures and rendering of the map storyboard. | Native combat behavior or timing. |
| [Developer kit](../tools/kit.py) | The compact kit had five private audio slots with non-vocal studio substitutes. For the current inventory check the [installation guide](INSTALL.md). The builder compares every entry with its source and prints the final count and SHA-256. | Audio routing on a player's system or distribution approval. |
| [Field validation](validation.md) | A repeatable protocol with an actual build, faction and scenario. | Pending until someone reports a real run. |

## What changed and what to check in Forever

| Ticket | Passing behavior in the offline fixture | Field check |
| --- | --- | --- |
| [#12 · Preparation](https://github.com/LML-Studio/iPeel/issues/12) | A reported preparation phase overrides an expired clock. Ordinary calls stay blocked, even when the click precedes the next display update. | Check the manual opening, the real start and a client with only a countdown. |
| [#13 · Farm changes hands](https://github.com/LML-Studio/iPeel/issues/13) | The old preview and pending counts clear when ownership changes. | Watch the action row as control changes. Choose a new count deliberately. |
| [#14 · Warsong confirmation](https://github.com/LML-Studio/iPeel/issues/14) | Unrelated messages leave the second click available. Changes to the flag state still cancel it. | Repeat with both factions, both clicks and localized system messages. |
| [#15 · Final score](https://github.com/LML-Studio/iPeel/issues/15) | Discard the live sample at completion. Accept a readable final score or leave it blank. Duplicate events cannot add a second result. | Compare the final numbers and the player's session with the game scoreboard. |
| [#16 · Second queue](https://github.com/LML-Studio/iPeel/issues/16) | A previously visible report can resume after an invitation expires or is declined. Manual closure takes priority. | Repeat while joining, declining and letting an invitation expire. |
| [#17 · Interrupted guide](https://github.com/LML-Studio/iPeel/issues/17) | A pending guide waits until combat and competing panels finish. Dismissal and version preferences still apply. | Keep settings open until combat ends. Close settings and look for one guide. |
| [#18 · Layout mode](https://github.com/LML-Studio/iPeel/issues/18) | Choosing a practice map locks the layout. Practice actions stay private. | Try the four maps with layout unlocked. Check that saved positions survive. |
| [#19 · K.O. sound](https://github.com/LML-Studio/iPeel/issues/19) | A failed audio request shows N/A and preserves the effect, bubble and player preference. A manual test can retry. | Compare missing media, the public effect and a local voice on the SFX channel. |
| [#23 · Missing phase](https://github.com/LML-Studio/iPeel/issues/23) | Entry and a finished timer alone cannot authorize a call. A confirmed end blocks further calls. | Check late entry, missing phase data and the transition to results. |
| [#24 · Held count](https://github.com/LML-Studio/iPeel/issues/24) | A new action discards the old Farm count. An unavailable shortcut cannot reopen it. | In private practice, change action before releasing the first press. |
| [#25 · Stale flag](https://github.com/LML-Studio/iPeel/issues/25) | A prompt expires after three seconds. Returning the flag retires its previous sighting. | Compare the two sides after a real return and immediate pickup. |
| [#26 · Charge recovery](https://github.com/LML-Studio/iPeel/issues/26) | The refusal clears when one slot returns. No request is replayed. | Spend the compact practice budget and wait. Native Call macros have separate rules. |
| [#27 · Interrupted chain](https://github.com/LML-Studio/iPeel/issues/27) | A tactical action can interrupt the effect without breaking a short chain. A test K.O. adds no real credit. | Compare consecutive personal kills with the native score. |

## Repeat the pass

Run Lua 5.1 from the repository root. All chat calls terminate in memory.

```sh
lua5.1 tests/alpha/run.lua
lua5.1 tests/alpha/run.lua --regressions
lua5.1 tests/alpha/run.lua --audit
```

The first command runs the smoke suite. Both regression modes fail the run on any broken case. The audit adds issue numbers to each result. The [workflow](../.github/workflows/storyboard.yml) requires the strict suite before publishing the browser preview.

[Match and queue tests](../tests/alpha/regressions.lua) · [Field controls](../tests/alpha/field.lua) · [Guide and audio](../tests/alpha/surfaces.lua) · [Five recovery cases](../tests/alpha/recovery.lua)

## Check the public sound bank

[Tactical sound tests](../tests/alpha/rally9.lua) route calls on all four maps by action, even with custom text. They check both orders at 4.999 and 5 seconds, the message budget, muted and Soft playback, declined and protected results, carrier confirmation, flag returns and no delayed audio. Playback is simulated. Compare the cues on the client with [these drills](PLAYTEST.md).

With FFmpeg on the path, run `python tools/check-audio.py` from a committed revision. The [audio check](../tools/check-audio.py) reads the studio pairs from Git, using the studio effect for the public K.O. The original 12 pairs now have a thirteenth, Buzz. The check looks for silence and clipping, compares the two durations and measures the quieter copy against the full cue. It never opens an installed recording or plays sound.

The original full K.O. conversion produced 13 samples over full scale on a float decode. Limiting the transient before encoding the public replacement kept all 28,005 samples and left about 0.9 dB of sample headroom. This check cannot establish native mix priority, game volume or perceived loudness.

## Record field evidence

For each report include the source revision, Forever build, locale, battleground, side, combat state, steps and sanitized result. Begin with [private practice](wiki/First-Call.md). Only check live delivery with consenting teammates. [Field milestone](https://github.com/LML-Studio/iPeel/milestone/1) · [Report a finding](https://github.com/LML-Studio/iPeel/issues/new/choose).
