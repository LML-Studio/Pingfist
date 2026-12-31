# Review checklist

**Forever 1.0.0-apps.2 test build** · Start with [the private exercise](First-Call.md). Record the actual Forever build, full iPeel commit, language and UI scale. Try light and dark themes, a small and a large phone, silent mode and reduced motion. Keep names, balances, private media, saves and logs out of reports.

**Looking for a quiet test?** Keep Match hidden. Leave the BonkBay stall closed and skip **Ask group** and **Join market**. Opening Map in town or entering Taxi can start a real search. DoughDash can join add-on channels. For a completely fictional trip, use the [browser rehearsal](Storyboard.md).

## Apps preview

Start with [the offline exercises](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#offline-checks). Compare a new character with a returning one. For real interactions, agree on roles and stopping points first. No purchase is required.

1. **On your own**, compare Home wallpapers and open [Apps](Media.md#apps). Find all seven icons. Check keyboard focus and Back from each new app. Tap outside the folder. Open **Call** in town and look for **Call a taxi**. Full bars alone cannot prove a connection or enable a battleground call.
2. **ClamCents.** Compare the wallet with WoW before and after an ordinary coin pickup. The opening amount adds no income. Reopen, reload and compare another character's last observation. Distinguish an auction sale notice from collected proceeds. If the cause is uncertain, check for an unattributed change. Keep exact figures private.
3. **Daily Crit.** Compare a dated Forever story with a clearly identified satire piece. Page through the issue, read an article and go Back. Check the section and page, then return to Apps. Record which edition you read.
4. **BonkBay.** In a consenting same-realm group, compare a learned service with an unavailable one. Set a tip or fixed fee, check who supplies materials and open the stall. Have a buyer ask the group, search, select the quote and request it. Compare refusal, expiry, changed stock, acceptance and leaving the group. A request must never craft, trade, invite or pay by itself.

   **Market without a group.** Stop the group session. Select **Join market** and cancel first. If you opt in, members of the temporary `iPeelBonkBay` channel can see your character and discovery requests. Compare **Ask market** with a local text search. Check the ten-minute permission, renewal after an explicit request for offers or opening a stall, and **Leave market**. Confirm earlier channel membership survives. A restricted channel should never switch you to group discovery automatically.

5. **Map in town.** Review [service privacy](Taxi-and-DoughDash.md#what-you-share) and disable standalone Soulber first. Compare the two continents and Teldrassil. Pan and zoom. Check search time, offer count and a completed empty search separately from an unavailable search. Close mid-search. A redraw or wake alone should not start another search. With a willing driver, compare one located offer and its fare in Map and Taxi.
6. **Taxi.** Compare Call and Apps entrances. Change the price or location during confirmation. Test missing helpers, a cancelled listing, an expired quote and a published offer as seen by a second player. Verify the invitation, summon and trade separately. Include a combat interruption, a loading screen and a changed payee.
7. **DoughDash.** With a mage, compare a local kitchen and one offering travel. Check food and water ranks, one fee for the whole order, stock, position sharing and the actual trade before rating. Test collisions with old commands and clients separately.
8. **On each faction**, compare [EQuestFax](EQuestFax.md) with WoW. Inspect a partial list, medals, debt collectors, the score and a change of standing. Check **Battlegrounds**, the tablet and return to the phone. Identify the separate PvP Stats icon at the smallest scale and compare its destination with `/ipeel stats`.

[Run the native phone checklist](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md) · Separate solo checks, native queue observations, consenting team tests and unresolved implementation work.

Keep earlier [regression checks](https://github.com/LML-Studio/iPeel/blob/main/docs/qa.md) separate from phone acceptance. A live call, direct profile offer, whisper or invitation can reach other players. Arrange a consenting group and use a test guild for discovery.

[Native review #53](https://github.com/LML-Studio/iPeel/issues/53) was opened for an earlier build. Label fresh evidence with the actual revision and client. Use the existing reports for [SpotiFight login #89](https://github.com/LML-Studio/iPeel/issues/89), [KekTok loading #90](https://github.com/LML-Studio/iPeel/issues/90) and [badge visibility #91](https://github.com/LML-Studio/iPeel/issues/91). Global issue count and field evidence remain separate requirements.

## Native phone checks

Start with the [candidate checks](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#candidate-checks). Compare old and custom scales, muted and motionless startup, idle calls, all 20 shorts, partner replies and Fan club photos after a death. Test 10 with zero deaths, 11 with zero, 11 with a death and 11 with missing deaths separately. Check a cancelled photo, a saved file and an imported thumbnail as three distinct events.

**SpotiFight.** Check **Apps → SpotiFight** with playback off, then with a queue and the phone docked. Compare a login with **Automatic music** On and a second with it Off. Listen after the loading screen. Check Home and the full player agree. Try Previous, Play, Pause and Next, then open the player. After Pause, Play should start a mix without promising the old position. Check long titles, mute, distinct off and stopped states and another music source.

With **Mix with WoW** off, check zone music gives way to one mix at a time. Compare Open World and Dungeon, enter combat for Boss, then check a single Fanfare and a return to the right mix. With **Automatic music** On, press the square. Check for silence from both the band and the zone across combat until Play. Check the switch stays On. Test both the top switch and the right-hand power icon. Switch Off to release the soundtrack. Compare the [silence warning and recovery icons](SpotiFight.md#if-music-keeps-playing) if an error occurs. Check WoW settings and a fresh login. Cancel a proposed shared volume change. Apply only with permission and restore the original. Follow [private music recovery](SpotiFight.md#bring-your-own-tracks) separately.

**KekTok.** Watch the art and right-side controls without hovering. Compare first playback and repeated loops. Switch quickly between 4 and 5, then 20 and 1. Check actual movement in clip 8. Pause, open comments, close, zone and return. Note the clip, loop boundary and whether a flash, stall, stale frame or disappearing control repeats. A moving progress bar alone cannot verify playback.

Check [interface and call languages](Controls.md#language-and-call-wording) after a manual reload. Record both codes, font fallback and any clipping. User-entered names, chat and music tags must retain their original text.

**Messages.** With phone cues off, compare the first hello, two overlapping arrivals, the latest card above the music controls and the unread count on Home and dock. Swipe right to switch between stacked cards. Read one, return and swipe left to dismiss it. Verify the exact thread and count each time. The music controls should stay reachable. Verify the tablet fingerprint returns to each source app. [Beta 4](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA4.md) shows the earlier layout.

**Pickups.** Hover or tap Restoration and Berserking for their explanations. With an active fictional partner, observe one personal pickup through the ten-second reminder and estimated return. Check a single buzz at expiry with cues enabled. Repeat with partner texts off, muted cues, reduced motion, another player's pickup, death, field exit and re-entry. No reminder may turn into real chat. Check the actual spot, especially in Arathi where the next buff can be different.

Use the [pocket studio tour](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA3.md) with a new character and an existing one. Compare the portrait picker and voice override, queue message, five tablet views, unavailable reputation and a measured zero. Swipe the picture on a consenting profile and confirm that browsing sends nothing. Compare the click in **Full** and **Soft**. Check that **Off** is silent.

[Example of the live counter with synthetic data](../media/native/check.png) · [Browsing contacts while Match checks the realm](../media/native/contacts.png)

For a single live field, start with [this short checklist](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA2.md#one-match-in-forever). A fresh recording is optional and off by default. Record previous alarm and stopwatch observations as beta 1 evidence only.

1. Verify the clean install and a separate migrated profile. Recover through the launcher, Settings, slash command and optional binding. Check dock, wake, power off, reduced motion, compact fallback and return to phone.
2. Enter a supported field. Open **Call** from the phone, check for no separate toolbar and left-click a relevant site in combat. Verify one matching battleground line with a teammate. Check **#**, the in-app Map tab and an authorized right-click warning separately. Verify that Back, Home, docking and leaving the field never send. Test the separate Map app with a phase transition, an objective change and a blocked request.
3. Compare personal K.O.s with the scoreboard. Check death, late credit, two consecutive games on the same field and an early departure. Verify that fictional reactions stay private and previously earned credit never becomes a new reaction.
4. With two opt-in clients check a unilateral like, mutual interest, four openers, a draft, a separate Invite, a full group, a confirmed join and a disconnected target. Check that hiding stops discovery, a fresh login starts hidden and **Forget match** removes an explicitly saved name.
5. Test timer dismissal, interrupted screenshots, unsupported owner shortcuts, saved layout and an incoming queue invitation. Compare each failure with the original game UI.

## Browser phone rehearsal

[Run both call paths](Storyboard.md). Include a cancellation, a custom template and a group at capacity. Capture only artificial data. Keep [native migration](https://github.com/LML-Studio/iPeel/issues/53) separate.

## Archived map rehearsal

Start with a fresh [storyboard](https://lml-studio.github.io/iPeel/#AB). Use both the workspace and corner views. Repeat faction-dependent cases on Alliance and Horde. Keep the browser result separate from a WoW test.

### Five repeatable scenarios in the browser

| Scenario | Exercise | Pass condition |
| --- | --- | --- |
| Farm under pressure | Choose four reinforcements. Hold Shift, move focus among ranges, then release Shift. Confirm the exact count with Shift held. | Preview returns to four on release. Final confirmation requests two and reports twelve enemies. |
| Carrier ambiguity | Compare **Tunnel** with **ToT**. Change faction without rotating the map. Set one flag to unknown. | Inside and above remain distinct. Relative wording switches. Only the unknown carrier loses its report. |
| Timing the middle | Try Hold, Take mid and Cap now within five seconds. Wait until one slot returns. | The third attempt is blocked. No delayed call fires. A fresh click works when a slot is available. |
| Valley in miniature | Pick Frostwolf Relief Hut by name and then on the terrain. Try a different site before committing. | Both access paths select the same location. Selection alone spends no call. The next action names the final site. |
| Four queues | Join at different times. Filter statistics to another map. Simulate an invitation. | Only the active ticket disappears. The remaining clocks keep their individual start times. |

Also try the compact panel with sound muted and motion reduced. Check that short hints remain readable, controls are reachable by keyboard, and the result is clear without an animation.

## Record the evidence

For each case, record revision, environment, preconditions, input, expected output, actual output and a repeatable way to verify any fix. Mark unavailable and unobserved cases separately. For browser reports include viewport and zoom. Use [the field report template](https://github.com/LML-Studio/iPeel/blob/main/docs/validation.md#record-an-observation). Share only sanitized evidence.

## Questions for the first Forever test

1. Which channels are available to each role in combat? Confirm one permitted route per gesture, including instance chat when the sender lacks warning permission and no retries after a rejected request. Check Heal and Dispel in local Say.
2. Can the client reliably identify each carrier through pickup, drop, return and immediate pickup by a new player? Check targeting separately.
3. In compact mode, which nearby units can be identified and measured in combat? Record missing or restricted observations before considering a pressure estimate.
4. Which timers, score changes, queue data and match results can be observed reliably? Verify each battleground independently, including draws and missing data.
5. Can the player reopen the panel after hiding it, reloading and changing UI scale? Test both native menus, the launcher with SMBHUD active and inactive, command access and keybinding separately.

For native results also include the exact client build, add-on revision and combat state. A browser pass cannot answer these questions. See the [field checklist](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md).
