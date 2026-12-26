# Make room for the fight

![Settings with the lock, sound switches, duration and four practice entries](../media/alpha/Config.png)

## Arrange the panels

1. Open `/pingfist unlock`. The K.O. stays visible for placement. The first anchor is at screen center, independent of the board.
2. Drag a panel header or the mark. Scroll over a handle to change size. Keep the center of your character visible.
3. Use the padlock or `/pingfist lock`. The persistent preview disappears and actions become available again. If you lose a panel, `/pingfist reset` restores sizes, positions and the lock.
4. While locked, fold the board with the arrow. Click the small fist at the nearest edge to restore it.

[![Folded board at the edge of the offline scene](../media/alpha/Dock.jpg)](Controls.md)

## Private reactions

Run `/pingfist ko` while locked. The central mark lasts **3 seconds** by default. Choose 4, 5 or Off under **CENTRAL K.O.** Switch the comic bubble, sounds and K.O. cue separately. **Less motion** reduces movement. Disabling the central mark alone keeps the other choices available.

![K.O. centered on the screen independently of the illustrated map](../media/alpha/Impact.jpg)

A readable personal finishing event against an opposing player can trigger a private reaction. The effect has three tiers. Events less than four seconds apart can build a chain. Repeat observations of one victim are filtered. The test chain stays separate from real outcomes and cannot change statistics. With the panel visible the portrait can also respond for about two seconds.

The public test kit includes a short original effect. The private announcer recording stays outside Git. **K.O. sound** controls either cue. **AUTO** means playback has not been tested yet. **ON** means the client accepted the last request. **MUTED** means Game sounds is off. **OFF** means you turned off the K.O. sound.

If you see **N/A**, check the SFX channel and the installed sound. Use **TEST K.O.** to try again. Pingfist keeps your preference and continues the visual effect without requesting a failed cue on every kill. [Playback checks](https://github.com/LML-Studio/Pingfist/issues/19).

[Recover a panel](Troubleshooting.md) · [Event and identity checks](Architecture.md)
