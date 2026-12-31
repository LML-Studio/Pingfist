# SpotiFight

Open **Apps → SpotiFight**. In phone mode, `/ipeel music` and `/ipeel spotifight` go straight there. Start with the [library](../media/apps/open-world.png). Music is **off** on a new character. You can browse before you listen.

## Your first track

1. Outside combat, check that WoW's sound and Music channel are audible at a comfortable level. Tap **Turn on**. Outside an instance, the unmodified public kit starts with **Rested XP**. Listen for the change and check the time counter.
2. Select **Library → Tracks**. Tap a title to play it now or **Add** to put it in [Queue](../media/apps/queue.png). Tap **Play queue** to start at the top. A queued entry leaves the list when playback starts.
3. Dock the phone. The music can keep playing. Return with `/ipeel music`. Use **Stop** to suspend automatic playback for this session. Use **Turn off** to keep music disabled after a reload or login.

[![Four automatic music mixes and the expanded player.](../media/apps/band.png)](../media/apps/boss.png)

## Follow the fight

[Settings](../media/apps/settings.png) lets you switch each mix independently. Try **Boss** alone for quiet travel. A level 3 boar still gets the full orchestra.

| Mix | When you hear it | Studio folder | Fresh install |
| --- | --- | --- | --- |
| [Open World](../media/apps/open-world.png) | Out of combat, outdoors or in town | Chill | Rested XP |
| [Dungeon](../media/apps/dungeon.png) | Between fights in an instance, including raids, battlegrounds and arenas | Dungeon | Uses Open World until you import Dungeon tracks |
| [Boss](../media/apps/boss.png) | Enter any combat | Battle | Pull First |
| [Fanfare](../media/apps/fanfare.png) | Once when combat ends | Fanfare | Loot Window |

After the fanfare, automatic playback picks the next track for your current location. If a fight starts during the fanfare, Boss takes over immediately. Switching instances between fights changes the mix. The player returns to a playlist, without seeking to an interrupted timestamp.

Choosing a track by hand can play a category you switched off. A combat transition can interrupt a manual track. Use **Settings → Automatic** to return to automatic playback. A fanfare marks the end of combat, even on a retreat. The Innkeepers are optimists.

## Find the next song

- Tap the mini player title for [Now playing](../media/apps/now-playing.png). Try **Artist → The Innkeepers** or **Album → One More Pull**. Each opens a song list. Tap **Up next** to open the queue. Use **Back** to return to the current song, then again to resume browsing. **Up next** shows what is due when this track ends. A combat transition can change that choice.
- Open [Tracks](../media/apps/tracks.png), **Artists** or **Albums** to narrow the list. Hover for full names. Use the arrows, wheel or a vertical swipe on a long list.
- Tap **Back** to retrace your route. At the top of Library, the phone arrow returns to Apps. Tap **Library** again while browsing it to jump to the top.
- **Next** takes a waiting track first. With no queue, **Previous** and **Next** move through your current mix or, during manual playback, through the library.
- Tap **Remove** for one waiting entry or **Clear queue** for the whole list. The queue holds up to 100 entries for this session. Removing a waiting entry leaves the current song playing.
- Tap **?** in Library to open [import help](../media/apps/import.png). The **Help** tab also lists playback tips. Leaving the app or turning off the phone can leave music running. Switching to the compact panel stops the player.

## Shared volume

Open [Audio](../media/apps/audio.png) from Library. **Mix with WoW** starts off. SpotiFight takes over the game soundtrack while a track plays. Switch mixing on only if you want to hear both. Switching modes restarts the track. Other sound effects and voices keep their own settings.

If the Music checkbox is off, first check your listening level. With SpotiFight on, use **Audio → Enable WoW Music**. Choose **Cancel** to leave the checkbox alone or **Apply** to enable the shared channel at its current level. This setting stays on after you leave the app. You can also change it in WoW's sound options. After a deliberate Stop, tap **Play** to resume.

**WoW music volume affects WoW and other add-ons using that channel.** In **Audio**, **+** and **-** propose a change of five percentage points. The [confirmation screen](../media/apps/volume.png) shows the old and proposed values. **Cancel** keeps the current level. **Apply** writes the new level. Turning the player off does not undo it. To restore your earlier volume, set that value again in WoW.

**Phone audio** controls cues such as taps. The separate **Sound mixer** handles tactical effects. Neither controls this player's Music volume. If the SMBHUD music player is already active, stop it before starting SpotiFight. The two players use different audio controls.

## Bring your own tracks

Use the separate [SpotiFight Studio for Windows guide](https://github.com/LML-Studio/iPeel/blob/main/tools/SpotiFight/README.md) with music you have permission to use. Keep Studio outside the game folder. **Close all WoW clients before importing.** Review the destination and every selected folder. A selected nonempty folder replaces that entire playlist. An empty one leaves it alone.

Restart Forever after import. Your tracks take priority in that automatic mix. The three bundled songs remain under Tracks. If you use a linked library, leave its original files in place. A new import replaces the links for that category alone. Everyone using that installation can see the library. Keep the index, converted files and originals private. [Back up or restore the library](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-music-library) before upgrading.

## If the room goes quiet

Check the Music channel and master volume in WoW, your active mix and the **Turn on** or **Play** button. Test a bundled track before troubleshooting an import. If playback is unavailable, check the same track after a full restart. If a track cannot stop, let it finish before trying again. Avoid repeated taps. A moving counter alone cannot establish that the client played audio.

[Media and Camera](Media.md) · [All controls](Controls.md) · [Troubleshooting](Troubleshooting.md) · [Home](Home.md)
