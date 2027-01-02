# SpotiFight

The Innkeepers follow you into every fight. They also play a fanfare when you run away. Nobody in the band can see the scoreboard.

Open **Apps → SpotiFight** or type `/ipeel music` in phone mode. The player fills the phone. `/ipeel spotifight` works too. A new character starts with [Automatic music off](../media/dispatch/music-off.png). Feel free to browse.

## Your first track

1. Outside combat, check WoW's Music and master volume. Start at a comfortable level.
2. In **Library**, switch **Automatic music** to **On** above the four mixes. The **power icon** on the right of the player does the same thing. Hover for the **Turn on** tooltip. With the built-in library in town, look for *Rested XP* and listen for the change.
3. Press the **square**. Check for **Playback stopped** and a triangle. The switch at the top still says **On**. Press the **triangle** to play the mix for your current situation.

[![Offline player with Automatic music still On and the Play triangle available after Stop.](../media/dispatch/stopped.png)](../media/dispatch/stopped.png)

## On Home

Leave **Automatic music** on and sign back in. With a playable mix and WoW audio enabled, listen for the appropriate track without opening Library. A fresh profile stays off. If another music player owns the soundtrack, check that player first.

The player sits at the top of Home, even when docked. Use **Previous**, **Play**, **Pause** and **Next** without leaving Home. Tap the song area to open SpotiFight. **Pause** gives the same temporary silence as **Stop** in the full player. Play starts the current mix again. It cannot seek to an exact second. Open Library to opt in if automatic playback is off. A title or timer alone cannot tell you whether WoW played the track. [Earlier layout](../media/city/home.png) · [Login sound report](https://github.com/LML-Studio/iPeel/issues/89)

## Stop or turn off?

| What you want | What to press |
| --- | --- |
| Silence the band and the zone soundtrack this session | **Stop** (square). The queue stays put. Even a new fight should stay quiet. The previous and next icons dim. |
| Follow the fight again | **Play** (triangle). Playback starts a track from the current mix. There is no saved position in the old song. |
| Let WoW handle music again | Switch **Automatic music** to **Off**, or tap the **power icon inside the player**. SpotiFight releases the soundtrack and restores [temporary Music settings](SpotiFight.md#shared-volume). It stays off after login. |
| Keep listening with the phone put away | Tap the phone's **side button** to dock. Leaving the app or powering down the phone can leave the band playing. Switching to compact mode stops the player. |

Stop lasts for this session. A reload or login can start playback again if the switch is still **On**. Picking a track or starting the queue also asks the band to play. To stay quiet across logins, switch SpotiFight off and check WoW's own Music setting.

## Follow the fight

Use [Settings](../media/dispatch/settings.png) to switch individual mixes on or off. The four tiles in Library open song lists. Try **Boss** alone to hear the band only during combat. The level 3 boar appreciates the promotion.

| Mix | When it plays | Studio folder | Fresh install |
| --- | --- | --- | --- |
| [Open World](../media/dispatch/open-world.png) | Out of combat in town or the open world | Chill | Rested XP |
| [Dungeon](../media/dispatch/dungeon.png) | Between fights in an instance, including raids, battlegrounds and arenas | Dungeon | Uses Open World until you import Dungeon tracks |
| [Boss](../media/dispatch/boss.png) | On entering any combat | Battle | Pull First |
| [Fanfare](../media/dispatch/fanfare.png) | Once on leaving combat | Fanfare | Loot Window |

After an automatic fanfare, the player picks the mix for your location before returning to the queue. Another pull cuts straight to Boss. A combat transition can interrupt a hand-picked song. Choosing a track yourself lets you hear a mix you disabled. Use **Settings → Automatic** to follow the fight again.

## Find the next song

- Open [Tracks](../media/dispatch/tracks.png), **Artists** or **Albums**. Hover to read long names. Use the arrows, wheel or a vertical swipe to browse a long list. Tap a title to play it now, or **Add** to put it in [Queue](../media/dispatch/queue.png).
- Tap the current song above the icons to open [Now playing](../media/dispatch/now-playing.png). Try **Artist → The Innkeepers**, **Album → One More Pull** or **Up next**. A change in combat can change the next song.
- **Play queue** starts at the top. An entry leaves the list when it starts playing. **Remove** drops one waiting entry. **Clear queue** removes all waiting entries and leaves the current song playing. The queue holds up to 100 entries this session.
- **Next** takes a waiting track first. With no queue, **Previous** and **Next** move through your current mix or, during manual playback, through the library. Hover over each icon for its name.
- **Back** retraces your steps. Tap **Library** again while browsing to jump to its first screen. At the top, the phone arrow returns to Apps.

## Shared volume

Open **Settings → Audio**. [Mix with WoW](../media/dispatch/audio.png) starts off. The band takes over the soundtrack while playing. Switch mixing on to hear both. Switching restarts the track. **Stop** asks for silence in either mode.

**WoW's Music controls also affect other add-ons.** Check the existing values before you change them.

The **+** and **-** buttons on the left edge change WoW Music immediately in five-point steps from 0 to 100%. The level applies to both SpotiFight playback modes, even while docked. It stays set after you turn SpotiFight off. These buttons leave the Music switch, master volume, effects and playback alone. Hover for the level or a warning. Stop an active SMBHUD music player first.

- If WoW Music is off, turn on SpotiFight and choose **Audio → Enable WoW Music**. Review the volume. **Apply** enables the shared channel at that level. **Cancel** leaves it alone.
- In **Settings** or **Audio**, **+** and **-** propose a change of five percentage points. [Review the old and proposed levels](../media/dispatch/volume.png). Choose **Cancel** or **Apply**. If the level changed elsewhere, check it again.
- Switching SpotiFight **Off** restores the previous channel and volume values it changed, as long as those controls still have the values it applied. A later change in WoW takes priority. Check WoW's sound settings after any error or interrupted session. **Stop** alone keeps the temporary settings.

**Phone audio** controls taps and other cues. The **Sound mixer** controls tactical effects. If the SMBHUD music player is active, stop it before starting SpotiFight. Another add-on can take over the soundtrack.

## Bring your own tracks

Tap **?** or **Import music** in Library for [import help](../media/dispatch/import.png). Use [SpotiFight Studio for Windows](https://github.com/LML-Studio/iPeel/blob/main/tools/SpotiFight/README.md) with music you have permission to use. Keep Studio outside the game folder. **Close all WoW clients before importing.** Review the destination and every selected folder. A selected nonempty folder replaces that entire playlist. An empty one leaves it alone.

Restart Forever after import. Your tracks take priority in that mix. The three bundled songs remain under Tracks. If you use a linked library, leave its original files in place. A new import replaces the links for that category alone. Everyone using that installation can see the library. Keep the index, converted files and originals private. [Back up or restore the library](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-music-library) before upgrading.

## If the room goes quiet

First check the switch and the triangle. Then check the active mix, the Music channel and master volume. Test a bundled track before troubleshooting an import. A moving counter alone cannot confirm that WoW played the audio. If playback is unavailable, check again after a full restart.

## If music keeps playing

- **Automatic music is On.** If Stop shows [WoW music may still play](../media/dispatch/stop-warning.png), the player could not keep the zone quiet. Listen for other sources and check WoW's Music setting. A stopped player alone cannot confirm silence.
- **Automatic music is Off.** Hover over the right-hand icon. After [Cannot stop track](../media/dispatch/retry-stop.png) the square can offer **Retry**. After [Volume unavailable](../media/dispatch/retry-volume.png) the power symbol can offer **Retry**. Use it to finish turning off. The switch stays Off. Verify WoW's sound settings before you start again.

[Media and Camera](Media.md) · [All controls](Controls.md) · [Troubleshooting](Troubleshooting.md) · [Home](Home.md)
