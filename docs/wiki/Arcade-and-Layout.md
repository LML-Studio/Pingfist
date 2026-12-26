# Make room for the fight

![Settings with the lock, sound switches, duration and four practice entries](../media/alpha/Config.png)

## Arrange the panels

1. Open `/pingfist unlock`. The K.O. stays visible for placement. The first anchor is at screen center, independent of the board.
2. Drag the map header, settings header or the mark. The [PvP report](Queue.md) has a separate lock. Scroll over a handle to change size. Keep the center of your character visible.
3. Use the padlock or `/pingfist lock`. The persistent preview disappears and actions become available again. If you lose a panel, `/pingfist reset` restores sizes, positions and the lock.
4. The gold padlock saves placement. The blue gear opens options. The red X hides the map. Use the launcher or `/pingfist` to recover it.

![Both folding directions and the restored map](../media/alpha/Rails.png)

On the left half of your screen, click the arrow on the right of the locked map to fold left. On the right half, the arrow moves to the left and folds right. The folded tab always stays on that side. Drag it vertically even while locked. Dragging the tab never moves the full panel. Click to restore the map. To change edges, restore the map and move its header across screen center with the layout unlocked.

[![Folded board at the edge of the offline scene](../media/alpha/Dock.jpg)](Controls.md)

**Settings > HUD size and opacity** lets you set the map width from 304 to 480 UI units in steps of two, and opacity from 60% to 100%. A small screen can constrain the actual width. Reset here to restore the default width and full opacity without moving every panel.

## Sound and effects

![Mixer beside Arathi in a simulated scene](../media/alpha/Mixer.png)

Open `/pingfist mix`. Choose **Off**, **Soft** or **Full** for interface sounds, tactical calls and K.O. sounds separately. Click a cue to listen and right-click to mute or restore just that cue. A live tactical cue takes priority over celebration audio. Stopping an effect for a call preserves the short streak window. A test cannot extend a live streak.

**Soft** plays quieter versions of the studio effects, including the K.O. Select **Full** for the installed standard K.O. slot. **Streak sounds** enables separate Double and Streak cues. Change glints, impacts, motion and the private bubble here. The mixer leaves game volume alone.

## Private reactions

Run `/pingfist ko` while locked. The central mark lasts **3 seconds** by default. Choose 4, 5 or Off under **CENTRAL K.O.** Switch the comic bubble, sounds and K.O. cue separately. **Less motion** reduces movement. Disabling the central mark alone keeps the other choices available.

![K.O. centered on the screen independently of the illustrated map](../media/alpha/Impact.jpg)

A readable personal finishing event against an opposing player can trigger a private reaction. The effect has three tiers. Events less than four seconds apart can build a chain. Repeat observations of one victim are filtered. The test chain stays separate from real outcomes and cannot change statistics. With the panel visible the portrait can also respond for about two seconds.

The public test kit includes a short original effect. The private announcer recording stays outside Git. **K.O. sound** controls either cue. **AUTO** means playback has not been tested yet. **ON** means the client accepted the last request. **MUTED** means game sounds or the relevant cue are muted. **OFF** means you turned off the K.O. sound.

If you see **N/A**, check the SFX channel and the installed sound. Use **TEST K.O.** to try again. Pingfist keeps your preference and continues the visual effect without requesting a failed cue on every kill. [Playback checks](https://github.com/LML-Studio/Pingfist/issues/19).

[Recover a panel](Troubleshooting.md) · [Event and identity checks](Architecture.md)
