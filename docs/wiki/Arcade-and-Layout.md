# Make room for the fight

> **Forever alpha.12** · On the phone, use power to dock and the side keys for Heal and Dispel. Death cools the current streak. The match K.O. total stays visible. [Phone guide](Storyboard.md)

![Settings with the lock, sound switches, duration and four practice entries](../media/alpha/Config.png)

## Arrange the panels

1. Open `/pingfist unlock`. The K.O. stays visible for placement. The first anchor is at screen center, independent of the board.
2. Drag the map header, settings header or the mark. The [PvP report](Queue.md) has a separate lock. Scroll over a handle to change size. Keep the center of your character visible.
3. Use the padlock or `/pingfist lock`. The persistent preview disappears and actions become available again. If you lose a panel, `/pingfist reset` restores sizes, positions and the lock.
4. The corner lock disappears when saved. Right-click the minimap fist or open **Esc → Options → AddOns → Pingfist** for Settings. Show, hide, fold or restore the map there. **HUD** disables the tactical panel until re-enabled. **Team alerts** controls the optional [teammate banner](Controls.md).

![Both folding directions and the restored map](../media/alpha/Rails.png)

On the right half of the screen, the handle sits to the left of the map and points left, just like the folded tab. On the left half, both point right. Clicking the handle folds the panel to the nearest edge. Drag it vertically even while locked. Dragging the tab never moves the full panel. Click to restore the map. To change edges, restore the map and move its header across screen center with the layout unlocked.

[![Folded board at the edge of the offline scene](../media/alpha/Dock.jpg)](Controls.md)

**Settings > HUD size and opacity** lets you set the map width from 304 to 480 UI units in steps of two, and opacity from 60% to 100%. A small screen can constrain the actual width. Reset here to restore the default width and full opacity without moving every panel.

## Sound and effects

![Mixer beside Arathi in a simulated scene](../media/alpha/Mixer.png)

Open `/pingfist mix`. Choose **Off**, **Soft** or **Full** for interface sounds, tactical calls and K.O. sounds separately. Click a cue to listen and right-click to mute or restore just that cue. A live tactical cue takes priority over celebration audio. Stopping an effect for a call preserves the short streak window. A test cannot extend a live streak.

### Recognize a tactical call

| Cue | Accepted actions |
| --- | --- |
| **Warhorn** | Incoming with or without reinforcements, Help, Defend, Hold, Protect and our carrier's position or heading |
| **Charge** | Attack, Take Mid, Cap Now, Offense, Intercept and the enemy carrier's position or heading |

A call uses the action you picked, even after you edit its text. Opening and Clear keep the standard call sound. Heal and Dispel keep their own cues. No horn or shout plays at the countdown, on a pending confirmation or for a rejected call.

**One sound every five seconds** covers both Warhorn and Charge, across maps, practice and mixer previews. The timer starts when the cue starts. An accepted call inside that window still updates the bubble and uses its normal chat allowance. It never queues a sound. An active tactical cue takes priority over other effects, including K.O. audio. Stopping playback does not reset the timer.

In **PRACTICE / NO CHAT**, try **HOLD**, then **TAKE MID** immediately on Darkspear. You should hear just Warhorn. Wait five seconds and try **TAKE MID** again for Charge. The developer kit plays the studio Shield and Call effects in these two slots. Personal audio stays local.

**Soft** plays quieter versions of the cues, including the studio K.O. Select **Full** for the installed standard K.O. slot. **Streak sounds** enables separate Double and Streak cues. Change glints, impacts, motion and the private bubble here. The mixer leaves game volume alone.

## Private reactions

![Private Farm call and the first, fifth and tenth practice K.O., rendered offline](../media/alpha/Reactions.png)

[Watch one call and ten practice K.O.s](../media/alpha/Pingfist-reactions.gif)

**Call once.** The portrait repeats the exact line from the board, including customized text and requests for local help. Practice remains private. During a match, the bubble shows a local request. Only a teammate can confirm receipt. A pending confirmation, hover, rejected input or blocked call cannot speak. The newest valid line wins, even during a K.O.

**Count the whole match.** The upper-right K.O. multiplier shows the player's personal tally. It replaces the old call counter. From one through four, watch the blue pulse. At five the digits grow and turn gold. At ten the multiplier ignites. Flames settle to a still emblem after each burst. Death and a broken combo leave this tally intact. Completion or leaving the match clears it.

Pingfist compares personal kill events, your matching scoreboard row and changes in the readable character statistic for this map since preparation. It takes the largest supported total. A late join can restore an existing count silently. A new score increase may trigger one delayed reaction for a batch. A three-second overlap window reduces double credit when an event arrives late. Widely separated reports or rapid kills with missing data can still be ambiguous.

Use `/pingfist coverage` during the match for a private readout. **Events** counts accepted personal events. **Score** is the highest readable personal match row. **Stats** is the character counter change. **HUD** is the running total. **FX** counts reaction requests, which can be muted. **Masked** counts events without readable attribution and can include other players. A question mark means missing data. No player names or identifiers are printed.

**Try it privately.** Lock the board, enter `/pingfist test AB`, call Help and run `/pingfist ko` while the bubble is visible. Repeat the K.O. test until ten. Restart the practice map to reset. Using the test during a real match cannot add a point. **Less motion** keeps the text and count still. Turning off **Impacts** disables the mouth animation and badge pulse. **Comic bubble** controls the speech itself.

Run `/pingfist ko` while locked. The central mark lasts **3 seconds** by default. Choose 4, 5 or Off under **CENTRAL K.O.** Switch the comic bubble, sounds and K.O. cue separately. **Less motion** reduces movement. Disabling the central mark alone keeps the other choices available.

![K.O. centered on the screen independently of the illustrated map](../media/alpha/Impact.jpg)

A readable personal finishing event against an opposing player can trigger a private reaction. The effect has three tiers. Events less than four seconds apart can build a chain. Repeat observations of one victim are filtered. The test chain stays separate from real outcomes and cannot change statistics. With the panel visible the portrait can also respond for about two seconds.

The public test kit includes a short original effect. The private announcer recording stays outside Git. **K.O. sound** controls either cue. **AUTO** means playback has not been tested yet. **ON** means the client accepted the last request. **MUTED** means game sounds or the relevant cue are muted. **OFF** means you turned off the K.O. sound.

If you see **N/A**, check the SFX channel and the installed sound. Use **TEST K.O.** to try again. Pingfist keeps your preference and continues the visual effect without requesting a failed cue on every kill. [Playback checks](https://github.com/LML-Studio/Pingfist/issues/19).

[Recover a panel](Troubleshooting.md) · [Event and identity checks](Architecture.md)
