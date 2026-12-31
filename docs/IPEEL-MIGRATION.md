> **Design archive** · This record describes the earlier design or compact alpha. Use the [candidate handoff](HANDOFF.md) for current behavior.

# iPeel by Tel'Abim Mobile

**Native delivery plan for WoW Forever** · [Phone storyboard](https://lml-studio.github.io/iPeel/phone/) · [Field checklist](PLAYTEST.md) · [Migration issue](https://github.com/LML-Studio/iPeel/issues/53)

**iPeel** is the approved phone name. **Tel'Abim Mobile** is its fictional maker. The phone can grow beyond PvP. Its first native delivery must still let a player call for help, read an incoming alert and recover the interface during a battleground.

The reference is the [browser phone](../storyboard/phone). The native baseline is [Pingfist alpha.12](../iPeel/iPeel.toc), the compact map and queue report. Everything below describes future client work. Leave the repository, distribution name, installed folder, manifest, database names and commands in place for this migration. A public listing or technical rename needs a separate review.

## Design source

Use the [11 interactive walkthroughs](https://lml-studio.github.io/iPeel/phone/#build) alongside the [device specification and texture masks](../design/ipeel/README.md). The [migration test](../tests/ipeel.cjs) compares 48 site labels by index and 12 message token sets with the alpha tables. A passing comparison leaves transport, permissions, cooldowns, score reads and gestures in the real client unverified.

## First playable build

Deliver a reversible private trial on Arathi Basin before porting the whole phone. The player should be able to start iPeel, report three incoming at Blacksmith through either route, read the simulated line, switch back to the compact board and recover the same custom wording. Run this trial with chat and add-on transport disabled.

| Order | Change to make | Evidence required before continuing |
| --- | --- | --- |
| 1 | Capture the alpha baseline. Add an opt-in phone view and a recovery switch outside that view. | A clean profile and a copy of an existing profile both start with one usable interface. Switching views never sends a call. |
| 2 | Move dispatch and feedback out of board-specific rendering. Connect the phone in practice only. | Both routes produce the same text and one receipt. Cancellation, key repeat and stale selections produce none. The compact board still passes its tests. |
| 3 | Extend to all four fields. Test outbound traffic only with consenting teammates after the offline checks pass. | A second client confirms one intended line, the optional relay and the correct destination. Capture blocked attempts separately. |
| 4 | Connect read-only match data, heat, alerts, pickups and reports. Add local apps in small, independently testable changes. | A death, an interface reload, two consecutive matches on the same field and a late score update leave one correct result per game. |
| 5 | Qualify social, camera and other add-ons independently. Document each unavailable capability. | The player can still open the phone, call and recover when every optional dependency is missing. |

Keep the compact board selectable through native Settings until the owner accepts the replacement. A feature with missing client evidence stays disabled or explicitly deferred.

## Runtime ownership and lifecycle

Use [Main.lua](../iPeel/Main.lua) for initialization and view selection. Keep one event owner in [Signals.lua](../iPeel/Signals.lua), one dispatch path in [Calls.lua](../iPeel/Calls.lua) and one local record of each result in [Ledger.lua](../iPeel/Ledger.lua). A phone page reads a snapshot and submits a player action. Opening a page must never register another match listener, spend a charge or replay a notification.

| Transition | Expected behavior |
| --- | --- |
| Login or reload | Load and validate preferences before constructing the active view. Restore the report checkpoint through `InitSessionCheckpoint` once. Respect the disabled HUD, saved layout and guide state. Do not count an existing score as new kills. |
| Cold start | Show the iPeel mark and a short, skippable progress animation. Keep the maker credit on the case. The animation never gates game input or claims to measure client loading. Skip in urgent combat and honor reduced motion. Verify the optional **Peel to unlock** gesture, tap and keyboard alternative against [world.js](../storyboard/phone/world.js). The release that unlocks the phone must never activate an app underneath. |
| Awake, docked, off | Match [shell.js](../storyboard/phone/shell.js). A short power press docks or wakes. Holding for three seconds powers off once. Cancel on focus loss. A held key cannot reopen it. Keep Heal and Dispel usable while docked when calls are allowed. Power off stops tactical input. Keep explicit alarm dismissal reachable. |
| Enter field or change phase | Invalidate old routes, held presses and counts. Only allow an opening in confirmed preparation. Unknown phase blocks live calls. A countdown reaching zero cannot authorize chat. |
| Complete or leave | Freeze input and reconcile the final result before discarding the match context. Invalidate delayed work for the old match even if the next match has the same map code. Leaving early or reloading alone cannot create a result. |
| Hide, interrupt or resize | Release focus, stop inactive animation and cancel transient input. Refit to the viewport on scale and display changes. Preserve elapsed deadlines. Escape closes a viewer before its app. Never cover a native queue invitation. |

### Remove hidden dependencies on the old board

- [Board.lua](../iPeel/Board.lua) currently requires a visible locked board in `SendBoardCall`. [Alerts.lua](../iPeel/Alerts.lua) also checks board visibility and collapse state. Replace those gates with explicit active-view eligibility before hiding the board. Keep the existing HUD, opt-out, preview, channel and combat checks. Never keep a hidden board artificially active.
- Separate pickup observation from the board frame in [Effects.lua](../iPeel/Effects.lua). Keep the original deadlines through view changes. Retire the Nearby display, range probes, pressure-only events and sampling in phone mode. Verify that objectives, phase, scores, queues and personal K.O. reconciliation still work. Hiding the gauge alone leaves the sampling cost.
- Keep the existing guide, opening editor, field notes, manual timers and report reachable through [Panels.lua](../iPeel/Panels.lua), [Field.lua](../iPeel/Field.lua) and [Readings.lua](../iPeel/Readings.lua) until their phone equivalents pass. Retain a clear explanation for any retired command such as `range`. Do not silently restart telemetry.

## Call and Map

[Call](../storyboard/phone/dial.js) chooses an action first and never opens the map. [Map](../storyboard/phone/atlas.js) chooses a place first. Both end at the same dispatcher. Tapping the final required option sends once. There is no reinforcement step, heading toggle or extra Send button. Pan, zoom, Explore, Back and Cancel never send. Keep a labeled list alternative to the pins.

Map each [browser location](../storyboard/phone/model.js) to a stable field and site ID. The phone arrays start at zero. Lua's `P.nodes` entries start at one. Check all 48 mappings by name and side before enabling either route. Never infer a real player location from artwork coordinates.

| Field | Required behavior and migration traps |
| --- | --- |
| Warsong Gulch · 17 | **Protect** maps to `guard`, without a position. **Enemy carrier** maps to `efc`. Test all eight north and south pairs plus Midfield. Verify north against the Horde end and the displayed side on both factions. Clear any old heading state. Omit friendly location reports and offensive push from the phone. Keep the native base and dropped-flag blocks. For unknown possession keep the alpha's short explicit recheck until a safe replacement is verified. A report must never target a unit. |
| Arathi Basin · 5 | Compare **Call → INC → Blacksmith → 3** with **Map → Blacksmith → INC → 3**. Both select Lua site 3. Repeat at Farm, site 5. Verify counts 1 and 15 and reject 0 and 16. The phone allows INC at any base while the alpha restricts it by control. Resolve this difference in shared eligibility and add a regression before enabling live dispatch. Keep Help and Clear on allied or contested bases, Attack on enemy, neutral or contested bases. |
| Darkspear Islands · 5 | Four bases use control-dependent actions. Midfield is Lua site 5, never a nearby tower. Show **Hold** and **Cap now** only for confirmed allied possession. Otherwise use **Take mid** when that action is valid. Unknown is a separate state. Recheck possession at release. Reject a held action after a flag change. |
| Alterac Valley · 21 | Verify INC, Help, Clear, Attack and Defend on the full list. Test 1 and 40, reject 41. Distinguish Stonehearth Graveyard from Stonehearth Bunker, east from west towers and both commanders from their generals. Test scrolling, focus and selection at minimum scale. |

Use blue for Alliance, red for Horde and distinct text or symbols for neutral, contested and unknown control. Cancel when a relevant owner, side, map, match, phase or template changes mid-gesture. Never silently redirect a held call.

**Dispatch checks.** Keep `CallAvailability`, `Describe`, `Budget` and `Call` authoritative. Preserve independent practice and live budgets. Send at seconds 0 and 3, block at 4, recover one slot at 5 and both at 8 if unused. An attempted send consumes a slot. Never retry, queue or fall back into home party or guild chat. Heal and Dispel use SAY. Team calls use the validated instance route. Retain the narrower leader warning conditions for Help and openings. A local receipt proves only the attempt.

## App acceptance

| Surface | Native delivery check |
| --- | --- |
| Home and Messages | Show recent alerts above match K.O.s and personal timers. Keep the team thread, private cheers, partner messages and social messages separate. Dismissing a preview preserves the thread. An incoming line must not move a reader at an earlier message or erase a draft. Keep the existing `Pingfist1` relay compatible. Validate the sender against the instance roster, suppress duplicates and never interpret traffic as commands. Free text requires a separate explicit player send and verified channel. |
| Settings and side keys | Keep Heal and Dispel on the left edge. Use [Messages.lua](../iPeel/Messages.lua) to preserve all 25 templates by language, including older actions absent from the phone. Adapt browser `{place}` to native `{site}` or `{position}` by action. Validate required tokens, plain text and the 255-byte expanded limit. Test all seven languages, fallback fonts, large text, themes, reduced motion, sound mute and independent report locking. |
| PvP Stats and Factions | Use the existing [dashboard](../iPeel/Dashboard.lua) for the detailed [queue and history views](wiki/Queue.md). Keep native character totals separate from the local ledger. Show played minus wins as losses including draws while retaining draw evidence. Missing data stays unavailable. Check one through four waits, invitations, session reload, filtered history, rank, reputation and projections from eligible samples. Never accept or decline a queue. |
| Match and Contacts | Start hidden. Require opt-in and mutual interest before saving a match. Keep Battle.net, WoW friends, guild and matches distinct. Verify actual region, realm rules, presence, consent, party authority and capacity again before **Invite**. A like, one of four openers or a typed message cannot invite anyone. In a full party browsing remains possible. Test cancellation, timeout, disconnect, a confirmed join and opt-out. Do not turn browser sample profiles, five-seat capacity or a 60-second reservation into assumptions about Forever. |
| Clock and sounds | Test 5, 10, 15 and 20 minutes, custom durations, stopwatch laps and daily local alarms. Verify reload, clock changes, missed alarms and one dismissal while docked or off. No alerts are promised with the client closed. Test one sound per gesture, six alarm pulses at most and a visible muted alert. Respect the existing mixer and game sound settings. |
| Camera and Photos | Use the browser's 3, 2, 1, 0 countdown as a visual reference. Check supported screenshot capture after the countdown vanishes. Restore only UI or camera changes owned by iPeel after success, error, cancellation and interruption. Treat face framing, reading screenshots back and the temporary six-photo roll as independent capabilities. If unsupported, leave the native screenshot workflow available. |
| Page two and Wuber | The [12 shortcuts](../storyboard/phone/launchers.js) are examples. Discover only supported buttons or interfaces, deduplicate owners and preserve original controls. Check primary, secondary and modified actions against the installed version. Test DBM, Details!, AtlasLoot and Wuber Ride or Drive. Offer a supported embedded view, an explicit handoff or an unavailable state. Never request a ride, change another owner's preferences or manufacture protected clicks. |
| Music | Placeholder in the original plan. See [SpotiFight](wiki/SpotiFight.md) for the later candidate. |

### Match data and private reactions

1. **Heat.** Track the current life separately from the match total and the alpha's four-second combo. A five-kill life fills the bar, ten maximizes the flames. Death resets only the life count. Reconcile direct events with delayed scoreboard and character counters. Seed a late join silently. A stale score cannot start a new streak after death.
2. **K.O. texts.** A batched score increase can cause a single visual effect in `Signals.lua`. Count newly confirmed credit separately from the animation. Give each verified new K.O. one private, visibly simulated cheer from the [60-line rotation](../storyboard/phone/cheers.js). Exclude self and opponents. Use generic attribution on unreadable data. Never persist a real teammate's name. No replay on reload.
3. **Pickups.** Trigger the two clocks from the player's own fresh pickups. Verify roughly 30 seconds for Regen and 120 for Berserking separately on each applicable field. Mark these as estimates. Expiry never proves a respawn. Reject another player's aura, stale data and duplicate refreshes.
4. **Partner.** `finishMatch` clears `P.matchKills`. Consume the confirmed personal final K.O. count from the result path, which can amend a row after completion. Wait for a valid result and confirmed exit. Suppress messages for early departure, missing totals or uncertain identity of the match. Verify exactly one message even after a late update or reload. A known zero is valid.
5. **Albums.** Keep the fictional sender independent of Match. Verify automatic same race and opposite gender, individual overrides and opt-out. Test 0, 1, 4, 5, 9, 10 and 11 K.O.s. At ten the most affectionate pictures unlock. At eleven the text changes. Keep three-photo rotation per partner and score range, preserve each attachment and restore scroll and focus after viewing. Preview consumes no draw. Confirm that results 2 through 21 survive after 21 games. Muting preserves history. Explicitly confirm clearing only that thread.

## Data, compatibility and assets

- Preserve account-wide `PingfistWelcomeDB` and per-character `PingfistDB`. [Core.lua](../iPeel/Core.lua) initializes schema 1 and the ledger uses its own schema 2. Add a separately versioned phone table. Validate and copy allowed values before replacing that table. A second load must make no further changes. Leave unknown newer data untouched and offer the compact fallback. Do not import browser storage.
- Keep `stats`, `ledger`, the session checkpoint, language, per-locale messages, mixer, layout, launcher angle and visibility intact. Test disabled and unlocked layouts. Store at most 20 partner records with fictional identity, text, score, field, timestamp, scene index and rotation mask. Never save image bytes, remote addresses, raw chat, real roster names or credentials. Require a separate consent and deletion design before retaining any real Match profile or correspondence.
- Keep [Integration.lua](../iPeel/Integration.lua) and [Bindings.xml](../iPeel/Bindings.xml) usable even if the phone fails. Check `/pingfist`, its collision fallback `/pingfistui`, Settings, recovery, launcher, practice routes, report and existing binding IDs. No forced key assignment. Preserve one launcher, its drag position and hidden preference. Verify SMBHUD absent, installed but inactive, active with collection and active without collection. Suppress only this add-on's launcher when necessary.
- Check every new client capability on the target build. Test missing APIs, invalid values, secret or forbidden data and combat restrictions before indexing, comparing or displaying values. Never infer eligibility from an inaccessible value. No external service or client-wide hooks are assumed.
- Prepare native textures only after measuring supported formats, transparency, cropping, memory and load time. Test the iPeel emblem at launcher and startup sizes. Inspect all [192 album pictures](PARTNER-ART.md) in the phone frame. Avoid loading the full gallery at login. Keep a portrait fallback. Preserve font licenses, public fallback sounds and the five private local audio files. Keep private media out of source control and release archives.

## Rehearsal, rollback and release

1. **Before a client write**, check the active Forever build, exact revision and pending stage. Capture the scoped installed file hashes, saved data and private media outside the runtime. Rehearse on copies. With the client closed, take a fresh final-save snapshot and reject unexplained drift. Never replace an entire account folder.
2. **Before packaging**, run [the contributor checks](../CONTRIBUTING.md), including both browser builds, [identity](../tests/identities.cjs), [routes](../tests/phone-routes.cjs), [social](../tests/phone-social.cjs), [album](../tests/partner-albums.cjs) and the 13 native regression cases. Add Lua tests for view switching, retained preferences, stale input and unavailable APIs. [The kit builder](../tools/kit.py) reads committed HEAD and checks 17 modules in alpha.12. Reconcile its exact allowlist, manifest order, media and test fixtures together whenever that inventory changes. Verify archive contents and digest.
3. **Exercise rollback twice.** First disable the phone through native Settings and verify the compact board without losing a new result. Then rehearse a full rollback on the test copy. With Forever closed, preserve post-trial changes, restore the matched pre-trial files and profile, verify hashes and relaunch. Compare launcher, bindings, language, templates, private sounds, queue history and practice calls. Resolve any new data before restoring older saves on a real profile.
4. **Stop on** unintended traffic, blocked actions, lost preferences, an inaccessible fallback, duplicate match records or broken UI restoration. Record the client build, revision, locale, faction, party role, combat state, scale, steps, observed result and redacted evidence using the [field protocol](validation.md). Keep browser, Lua simulation, installation readback and native acceptance separate.
5. Link findings to the [migration issue](https://github.com/LML-Studio/iPeel/issues/53) and [existing reviews](V1-REVIEW.md). Follow the [release plan](roadmap.md). The RC gate requires zero open issues. A merged storyboard, successful package build or selected name does not establish client acceptance or authorize a public game release.
