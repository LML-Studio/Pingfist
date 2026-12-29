# Make room for the fight

## Phone layout

Tap the padlock beside the region or type `/ipeel unlock`. Drag the status strip and resize with the mouse wheel. Awake and docked geometry are saved separately. Swipe sideways through groups of 12 add-on shortcuts. The dock stays on Home pages and hides in apps. Use `/ipeel lock` before calling. Tap the power key to dock or wake it. Hold power for three seconds to turn it off. The Heal and Dispel side keys remain available while docked when live calls are allowed. Use `/ipeel reset` for position recovery.

The status strip shows the time. A red number on Messages counts unread texts. On the short phone look beside the clock. Open a card to read it. Its colored edge and unread dot disappear. The two most recent alerts stay above the match total until dismissed or replaced. [See the folded phone](../media/native/docked.png). A dismissed preview leaves the conversation intact. The heat bar fills at five personal K.O.s this life. Flames grow through ten. Death clears this streak while the match tally remains. [Personal timers](Battlegrounds.md) depend on observed pickup gains.

## Private messages

On a fresh phone, read the private hello and pick a portrait or skip the romance. Change **Personality** independently in partner preferences. Turn off Match and queue tips separately. [See the conversation](../media/native/welcome.png).

**Messages** lists dated field threads, Announcer, your fictional sender by name and recent direct chats. Team history keeps submitted text and iPeel alerts without sender labels. Use History to manage it. Direct chats end at logout or reload. Partner history keeps the latest 20 results and up to four separate guide cards for this character. Each conversation shows the newest 20 entries. The photo range changes at 1, 5 and 10 personal K.O.s, while the final text range begins at 11. Read the latest message, browse earlier ones and open a photo to see it enlarged. Changing the sender selection leaves old pictures tied to their original sender. Check the partner settings before opting out or clearing the history.

**Match** and **Contacts** are separate. A fictional reaction cannot invite a player. See [real whispers and invitations](Controls.md#match-and-contacts).

## Local tools

Clock offers a timer, stopwatch and local daily alarms. Keep the game running for alerts. Camera can request a game screenshot outside combat if the required functions are available. Photos lists session confirmations and displays selected files from a [private import](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA3.md#private-camera-roll). Open `_forever_/Screenshots` to view the files. The illustrated partner album is separate from your screenshots.

## Compact fallback

The remaining controls and offline images describe the older Pingfist layout. Use `/ipeel compact` before these exercises. Return with `/ipeel phone`.

![Settings with the lock, sound switches, duration and four practice entries](../media/alpha/Config.png)

## Arrange the panels

1. Open `/ipeel unlock`. The K.O. stays visible for placement. The first anchor is at screen center, independent of the board.
2. Drag the map header, settings header or the mark. The [PvP report](Queue.md) has a separate lock. Scroll over a handle to change size. Keep the center of your character visible.
3. Use the padlock or `/ipeel lock`. The persistent preview disappears and actions become available again. If you lose a panel, `/ipeel reset` restores sizes, positions and the lock.
4. The corner lock disappears when saved. Right-click the minimap launcher or open **Esc → Options → AddOns → iPeel** for Settings. Show, hide, fold or restore the map there. **HUD** disables the tactical panel until re-enabled. **Team alerts** controls the optional [teammate banner](Controls.md).

![Both folding directions and the restored map](../media/alpha/Rails.png)

On the right half of the screen, the handle sits to the left of the map and points left, just like the folded tab. On the left half, both point right. Clicking the handle folds the panel to the nearest edge. Drag it vertically even while locked. Dragging the tab never moves the full panel. Click to restore the map. To change edges, restore the map and move its header across screen center with the layout unlocked.

[![Folded board at the edge of the offline scene](../media/alpha/Dock.jpg)](Controls.md)

**Settings > HUD size and opacity** lets you set the map width from 304 to 480 UI units in steps of two, and opacity from 60% to 100%. A small screen can constrain the actual width. Reset here to restore the default width and full opacity without moving every panel.

## Sound and effects

![Mixer beside Arathi in a simulated scene](../media/alpha/Mixer.png)

Open `/ipeel mix`. Choose **Off**, **Soft** or **Full** for interface sounds, tactical calls and K.O. sounds separately. Click a cue to listen and right-click to mute or restore just that cue. A live tactical cue takes priority over celebration audio. Stopping an effect for a call preserves the short streak window. A test cannot extend a live streak.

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

iPeel compares personal kill events, your matching scoreboard row and changes in the readable character statistic for this map since preparation. It takes the largest supported total. A late join can restore an existing count silently. A new score increase may trigger one delayed reaction for a batch. A three-second overlap window reduces double credit when an event arrives late. Widely separated reports or rapid kills with missing data can still be ambiguous.

Use `/ipeel coverage` during the match for a private readout. **Events** counts accepted personal events. **Score** is the highest readable personal match row. **Stats** is the character counter change. **HUD** is the running total. **FX** counts reaction requests, which can be muted. **Masked** counts events without readable attribution and can include other players. A question mark means missing data. No player names or identifiers are printed.

**Try it privately.** Lock the board, enter `/ipeel test AB`, call Help and run `/ipeel ko` while the bubble is visible. Repeat the K.O. test until ten. Restart the practice map to reset. Using the test during a real match cannot add a point. **Less motion** keeps the text and count still. Turning off **Impacts** disables the mouth animation and badge pulse. **Comic bubble** controls the speech itself.

Run `/ipeel ko` while locked. The central mark lasts **3 seconds** by default. Choose 4, 5 or Off under **CENTRAL K.O.** Switch the comic bubble, sounds and K.O. cue separately. **Less motion** reduces movement. Disabling the central mark alone keeps the other choices available.

![K.O. centered on the screen independently of the illustrated map](../media/alpha/Impact.jpg)

A readable personal finishing event against an opposing player can trigger a private reaction. The effect has three tiers. Events less than four seconds apart can build a chain. Repeat observations of one victim are filtered. The test chain stays separate from real outcomes and cannot change statistics. With the panel visible the portrait can also respond for about two seconds.

The public test kit includes a short original effect. The private announcer recording stays outside Git. **K.O. sound** controls either cue. **AUTO** means playback has not been tested yet. **ON** means the client accepted the last request. **MUTED** means game sounds or the relevant cue are muted. **OFF** means you turned off the K.O. sound.

If you see **N/A**, check the SFX channel and the installed sound. Use **TEST K.O.** to try again. iPeel keeps your preference and continues the visual effect without requesting a failed cue on every kill. [Playback checks](https://github.com/LML-Studio/iPeel/issues/19).

[Recover a panel](Troubleshooting.md) · [Event and identity checks](Architecture.md)
