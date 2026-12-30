# iPeel field checklist

**1.0.0-rc.1 candidate for WoW Forever 1.60.1.71619** · [Install or upgrade](INSTALL.md) · [Earlier native review #53](https://github.com/LML-Studio/iPeel/issues/53)

These are expected results to verify in game. Mark each case **pass**, **fail** or **blocked** in your own notes. Keep Match hidden and start outside a battleground. No chat, invitations or real screenshots are needed for the first minute.

## First minute

1. Keep the previous Pingfist folder outside AddOns. Start Forever after the folder change. Check **Esc > AddOns** for one iPeel entry with its gold icon.
2. Enter `/ipeel phone`. Open **Clock > Timer**, replace the custom time with `00:05` and tap **Start**. Tap the right side button briefly to dock.
3. Expect one visible alert that stays until you dismiss it. Tap **Dismiss**, then wake the phone with the same side button. Repeat with **Settings > Phone audio** set to **Off**. The alert should stay visible and silent.
4. Open **Call** and **Map** outside a battleground. Expect no live pins or active orders. Try each left side key. Neither should send a chat line.

## Candidate checks

Use [the illustrated guide](RC1.md) as a visual reference. These cases need fresh observations on the exact client, even when a similar check passed on a beta.

- [ ] **Startup.** Compare a fresh character and a returning one. Both default sizes change from 0.84 to 0.714 once. Check a separately adjusted dock and open phone, an old custom size, reset and a second login. Compare the short two-pulse buzz with audio Off, Soft and Full, then **Reduce motion**. Expect silent and motionless choices to work independently. Check combat and an interrupted startup.
- [ ] **Signal.** Outside a field, compare the crossed bars and **No signal** with the live dial after entering a supported match. Recheck at the final score. Cancel before the final choice. A press begun in one state must never send after a transition.
- [ ] **Media.** Find Music and War Talk together. Music has no playback. Step through all 20 War Talk scenes, using the wheel, arrows and vertical swipes. Compare movement with still frames. Tap to pause, read a comment, like a clip, save it and try **Saved**. Remove the last saved item. Leave, dock and reopen. Check idle cost and repeats without changing the game volume.
- [ ] **Messages.** Choose one portrait. Open **+**, switch topics, ask for a selfie and check the attachment. Try both personalities. Send a typed line, then a preset. Scroll while a reply arrives. Change portrait and verify the original sender and photos stay with earlier entries. Reload. Only preset exchanges should survive. Check a named fan thread separately from a real contact. Neither fictional thread may create a whisper or an invite.
- [ ] **Photos and scores.** With cheers on, compare four personal K.O.s, a death and a fifth with five in one life. Check milestones at 5, 10 and 15 across a match. At an exit compare 10/0, 11/0, 11/1 and 11 with unreadable deaths. Only 11/0 here qualifies for the special partner photo. Check late credit at the buzzer, a corrected score, a contradictory death, a repeated event, a reload and a new field. No duplicate reward or unearned flawless photo.
- [ ] **Real players.** Check the bio limits locally before sharing. Try pasting 85 ASCII letters into the 84-character box. Then try 53 copies of `é` and 31 ASCII letters (137 UTF-8 bytes) versus 54 copies and 30 ASCII letters (138 bytes, too long). On two consenting clients test album browsing, a new peer arriving and a stale Like. Confirm the party count and local holds. Check a direct profile near expiry. Below 45 seconds request a refresh and have the peer explicitly answer with **Share profile**. Let a separate card expire after 95 seconds. Check offline and missing roster states. Sponsor art must accept no action.
- [ ] **Camera.** Check **Flip**, Scenery, Selfie, a drag off the shutter and an interrupted countdown. Compare the confirmation with the file and confirm that the new thumbnail appears only after [a closed-client import](INSTALL.md#private-camera-roll). Try cancellation, missing tools and an existing roll. Keep originals private.

## Solo checks

- [ ] With sound off, look for a pink introduction on the first unlocked Home. A pending older greeting may return silently. No new introduction is required for a configured partner. Look for the number on Messages and beside the time while docked. Open the card, return, then dismiss it. Compare [the three states](BETA4.md). Try a second alert with less motion.
- [ ] Open the report from Factions. Tap the bottom fingerprint. Expect the same app. Repeat from PvP Stats. Check the top edge and cable at your normal UI scale. In compact mode the fingerprint minimizes the report.

- [ ] Wake a fresh phone and follow the fictional greeting. Pick a portrait. Check the separate picture and message tail. Change voice and check an older message keeps its wording. Verify mute survives reload and portrait changes cannot silently re-enable it.
- [ ] Leave Home idle for three minutes after selecting. Check the Match joke once. Queue outside combat and verify an optional stats tip without a forced report. Interrupt with a real invitation. Use the game controls.
- [ ] Inspect all five tablet pages, sort by two columns and compare a record with its source game. Try the lock, grip, minimized clock, resuming and returning to the phone. Repeat from a field in Factions. Compare the standings, forecasts and gaps with the ledger.
- [ ] Compare a tap in **Full** and **Soft**. Confirm silence in **Off**. Take a picture. Check **Photos > Import help**. Use the [closed-game picker](INSTALL.md#private-camera-roll) between sessions, then open the imported image.


- [ ] **In town.** Tap the padlock on both sizes. Move and resize each independently, lock and reload. Hover the entire notification and test the top strip against the clock. Scroll Settings from wallpaper to the last option. Check the home grip on add-on pages and the back arrow inside apps.
- [ ] **Address book.** Check native friend and guild sources separately while discovery is hidden. Missing discovery information should name the unavailable capability. Open Messages from a contact. Return without sending and check the draft stays with the right person.
- [ ] **Before the queue.** If collecting one local check, follow the [one-match procedure](BETA2.md#one-match-in-forever). Keep the phone in phone mode. Never post a character save.

- [ ] **Access.** Open **Esc > Options > AddOns > iPeel**. Try **Open iPeel**, a temporary **Toggle iPeel** key binding and the launcher. Left click toggles the phone. Right click opens settings. Move the icon, hide it with `/ipeel icon` and reload. Verify the preference both ways. With SMBHUD loaded, check the drawer or local suppression. With SMBHUD inactive, verify the saved preference and position.
- [ ] **Power and layout.** In Settings, enable **Peel lock** and choose **Replay startup**. Test tap, upward swipe and a navigation binding. The unlock gesture should open Home without selecting an app. Test reduced motion, a short power tap, moving off the button during a hold and a full three-second hold. Wake with `/ipeel`. Unlock the layout, drag the status bar, change size and lock it again. Check text and touch targets at two UI scales. Use **Reset size and position** on a test layout if needed.
- [ ] **Fallback.** Outside a match, run `/ipeel compact`, then `/ipeel test AB`. Verify the practice label and a local call with no chat. Return with `/ipeel phone`. Confirm only one tactical interface is active. Compare call wording, minimap choice, bindings and history before and after logout on a migrated profile.
- [ ] **Clock.** Check the 5, 10, 15 and 20 minute presets. Pause and resume a custom timer across `/reload`. Record two stopwatch laps. Set a local alarm for the next minute and power off the phone while leaving WoW running. Look for one dismissible alert and at most six sound pulses. Remove the test alarm. Compare Off, Soft and Full with the game sound settings unchanged. Record whether you used the public kit or private local effects.
- [ ] **Add-ons.** Swipe left on Home or use **Settings > Add-on shortcuts**. Verify a new page after each twelve discoverable shortcuts and keep the same dock. Check a missing shortcut against its original control. With supported versions installed, check DBM and Details! settings, AtlasLoot left click, right click and Shift-click, then Wuber's Ride and Drive tabs. Confirm that no ride starts, original controls still work and unsupported or combat-blocked actions do nothing.
- [ ] **Camera.** In a safe location, identify your game **Toggle UI** binding first. Cancel one countdown. Try Scenery and, if offered, Selfie while stationary with the camera behind you. Check the file in `_forever_/Screenshots` for a clean frame after zero. Check that the HUD and camera return. Verify HUD hide and camera turn before the count, then a one-second hold after the request. Compare the session log with [local imports](INSTALL.md#private-camera-roll) separately. If capture is unavailable, record that limit and use WoW's screenshot key. If the UI stays hidden, use **Toggle UI** and stop camera testing.

## Live battlegrounds

**The final choice can send immediately.** Use only valid calls with willing teammates. For a rehearsal without recipients use compact practice or the [offline dial test](../tests/dial.lua). Keep the layout locked for live calls. A local request or Team entry cannot prove delivery. Ask a teammate to confirm the exact channel, text and number of lines.

| Field | Check |
| --- | --- |
| Arathi Basin, 5 sites | Try **Call > INC > Blacksmith > 3**, then **Map > Blacksmith > INC > 3** on a separate suitable occasion. Expect the same wording once per action. Repeat at Farm. Try the arrow and Cancel before choosing the count. INC covers all five bases. Check the other orders against control. |
| Warsong Gulch, 17 sites | Use **Explore** to browse safely. A normal map pin or Places selection can report the enemy carrier directly. Check north and south from both factions. **Protect** asks for support. A flag at base or dropped should block the report. Unknown possession requires the same action again within three seconds. No action should target a player. |
| Darkspear Islands, 5 sites | Check all four bases and Midfield. Allied possession offers **Hold the flag** and **Cap now**. Other known states offer **Take mid**. Unreadable possession should offer none. A change during a press must cancel it. |
| Alterac Valley, 21 sites | Use **Places** to distinguish Stonehearth Graveyard and Bunker. Find both generals. Check the count selector reaches 40. Inspect the smallest layout for overlapping pins. |

- [ ] Pan, zoom, change the map detail and browse illustrated landmarks. None of those gestures should send. Compare actual terrain, faction colors and unknown markers. Treat **Call here** and **Report EFC here** as tactical controls.
- [ ] During confirmed preparation, check **Opening**. Unknown phase and a finished match must block sending. Ordinary tactical calls use instance chat. Only an eligible instance raid leader without a home group can issue Help or Opening as a raid warning. Heal and Dispel request SAY, including while docked. Check the optional **Team alerts** relay separately.
- [ ] **Messages > current field** can send plain text with **Send** or Enter. Free text has no tactical relay. Calls, side keys and team text share two attempts per rolling five seconds. Check the limit offline to avoid spamming. Refused requests must never retry or fall back to a home group or guild.
- [ ] Compare actual queue waits, invitations, personal Regen and Berserking estimates, K.O.s, reputation and end scores with WoW. Leave the queue decision to the player. After leaving the field, open **PvP Stats > Open full PvP report**. Verify one row per completed match, even across reloads and consecutive games on the same map.

## Private messages and Match

- [ ] With a consenting tester, browse three pictures and expand the bio. Confirm no like, invitation or contact change. Test a directed offer from a friend outside the group. This build should only exchange the return card after an explicit Like or Share.

- [ ] Compare a killing blow with an assist and a teammate's kill. Expect one simulated cheer per newly credited personal K.O. when enabled. Check bursts and late scores. Five in one life fills the bar. Flames peak at ten. Death resets this life while the match total remains. Dismissing a Home preview must leave the thread intact.
- [ ] With **Settings > Partner texts** enabled and an available fictional sender, expect one private reaction after exiting a completed field with a confirmed personal total. Check 0, 1, 4, 5, 9, 10 and 11. At ten the regular photo range changes. At eleven check the normal text change with a death and the special photo with verified zero deaths. An unknown score or early departure must yield no reaction.
- [ ] Check automatic partner selection, race and gender overrides and three-photo rotation. Open an older attachment in Messages and swipe down to return to the same row. Compare **Photos > Partner album** against the thread. After 21 eligible messages, expect the latest 20 on that character. Turning the feature off preserves history. Cancel the deletion prompt on a real profile.
- [ ] **Match starts hidden.** Use consenting players on the same realm and faction. Opting in can share your character, class, level, race, appearance, field preference, group status and bio by logged add-on messages with your guild and current group every 40 seconds. Other listeners can read these messages. Use a neutral test bio. Docking keeps discovery available. **Hide my profile** stops sharing. Remote cards can take 95 seconds to expire.
- [ ] Check mutual likes, **Save name**, **Forget match** and login with discovery off. Compare Battle.net, WoW, Guild and Match sources. Quick phrases and typed messages send real character whispers. Only **Invite** should request a group invitation. Test invalid presence, combat, a full group, lack of authority, a confirmed join and a 35-second timeout. **Release hold** frees only iPeel's local reservation.

## Regressions to replay

| Report | Expected result |
| --- | --- |
| [#61](https://github.com/LML-Studio/iPeel/issues/61) | Outside a field, no Arathi fallback or live action. In a field, both Blacksmith paths work with the compact board hidden. Changing screen, phase, objective, wording or field during a press cancels it. |
| [#62](https://github.com/LML-Studio/iPeel/issues/62) | After a final death, a late scoreboard update, power off or a reload on the results screen, check the final ledger row and one eligible exit reaction. Old credit cannot restart a streak. |
| [#63](https://github.com/LML-Studio/iPeel/issues/63) | A draft begun before a field change cannot send into the new instance. Replacing a notification mid-click must leave the new one intact. Check the chosen thread and scroll position. Try sliding left or right between retained partner photos, then swipe down to return. |
| [#64](https://github.com/LML-Studio/iPeel/issues/64) | With partner texts off, compare final K.O.s to the scoreboard. Switch through compact mode and check for stale heat or an overlapping K.O. editor on an unlocked profile. |
| [#65](https://github.com/LML-Studio/iPeel/issues/65) | A keyboard selection must expire across combat. Hidden controls must ignore input. Start **Forget match**, dock, then return. Deletion must require fresh confirmation. |
| [#67](https://github.com/LML-Studio/iPeel/issues/67) | Dock at 1, 3, 5 and 10 K.O.s, then check heat after death. Try full and reduced motion. Receive an alert during editing, press Escape and verify the draft and the incoming line. Check Send while both charges are spent. |

## Record a result

Report the actual Forever build, iPeel version and commit, locale, scale, faction, field, role, combat state, exact gesture, expected outcome and observation in [#53](https://github.com/LML-Studio/iPeel/issues/53). Separate sender feedback from recipient evidence. Stop the affected test on unintended traffic, lost settings, duplicate results, blocked actions or failed recovery. Keep names, chats, saves, private recordings, screenshots and raw logs out of public reports.
