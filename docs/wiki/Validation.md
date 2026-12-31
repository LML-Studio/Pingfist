# Review checklist

## Apps preview

Start with [the offline exercises](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#offline-checks). Label every in-game result with the Forever build, full source revision, scenario and observation. Keep names, private media, saves and logs out of reports.

1. **On your own**, compare Home wallpapers and open [Apps](Media.md#apps). Check the four icons, tap outside the folder, open **Call** in town and look for **Call a taxi**. Stop before opening either service for a private test.
2. **With consenting players**, disable standalone Soulber and review [service privacy](Taxi-and-DoughDash.md#what-you-share). Compare the two entrances to Taxi. Change the price or location during confirmation. Test missing helpers, a cancelled listing, an expired quote and a published offer as seen by a second player. Verify the invitation, summon and trade separately. Include a combat interruption, a loading screen and a changed payee.
3. **With a mage**, compare a local kitchen and one offering travel. Check food and water ranks, one fee for the whole order, stock, position sharing and the actual trade before rating. Test collisions with old commands and clients separately.
4. **On each faction**, compare [EQuestFax](EQuestFax.md) with WoW. Inspect a partial list, medals, debt collectors, the score and a change of standing. Check **Battlegrounds**, the tablet and return to the phone. Mark anything you cannot observe as blocked.

[Run the native phone checklist](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md) · Separate solo checks, native queue observations, consenting team tests and unresolved implementation work.

**Forever 1.0.0-apps.1 test candidate** · Begin with [the private exercise](First-Call.md). Keep earlier [regression checks](https://github.com/LML-Studio/iPeel/blob/main/docs/qa.md) separate from phone acceptance. A live call, direct profile offer, whisper or invitation can reach other players. Arrange a consenting group and use a test guild for discovery.

[Native review #53](https://github.com/LML-Studio/iPeel/issues/53) was opened for an earlier build. Label fresh evidence with the actual revision and client. A reproduced failure deserves its own report. Global issue count and field evidence remain separate requirements.

## Native phone checks

Start with the [candidate checks](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#candidate-checks). Compare old and custom scales, muted and motionless startup, idle calls, all 20 shorts, partner replies and Fan club photos after a death. Test 10 with zero deaths, 11 with zero, 11 with a death and 11 with missing deaths separately. Check a cancelled photo, a saved file and an imported thumbnail as three distinct events.

Check **Apps → SpotiFight** with playback off, then with a queue and the phone docked. With Mix with WoW off, check zone music gives way to one mix at a time. Compare Open World and Dungeon, enter combat for Boss, then check a single Fanfare and a return to the right mix. With **Automatic music** On, press the square. Check for silence from both the band and the zone across combat until Play. Check the switch stays On. Test both the top switch and the right-hand power icon. Switch Off to release the soundtrack. Compare the [silence warning and recovery icons](SpotiFight.md#if-music-keeps-playing) if an error occurs. Check WoW settings and a fresh login. Cancel a proposed shared volume change. Apply only with permission and restore the original. Follow [private music recovery](SpotiFight.md#bring-your-own-tracks) separately. In KekTok, watch the right-side controls without hovering. Check actual movement in clip 8.

Check [interface and call languages](Controls.md#language-and-call-wording) after a manual reload. Record both codes, font fallback and any clipping. User-entered names, chat and music tags must retain their original text.

With phone cues off, check the first hello, red count and recent cards on both layouts. Read the card, return, then dismiss it. Verify the tablet fingerprint returns to each source app. [Compare the reference views](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA4.md).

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

For each case, record revision, environment, preconditions, input, expected output, actual output and a repeatable way to verify any fix. For browser reports include viewport and zoom. Share only sanitized evidence.

## Questions for the first Forever test

1. Which channels are available to each role in combat? Confirm one permitted route per gesture, including instance chat when the sender lacks warning permission and no retries after a rejected request. Check Heal and Dispel in local Say.
2. Can the client reliably identify each carrier through pickup, drop, return and immediate pickup by a new player? Check targeting separately.
3. In compact mode, which nearby units can be identified and measured in combat? Record missing or restricted observations before considering a pressure estimate.
4. Which timers, score changes, queue data and match results can be observed reliably? Verify each battleground independently, including draws and missing data.
5. Can the player reopen the panel after hiding it, reloading and changing UI scale? Test both native menus, the launcher with SMBHUD active and inactive, command access and keybinding separately.

For native results also include the exact client build, add-on revision and combat state. A browser pass cannot answer these questions. See the [field checklist](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md).
