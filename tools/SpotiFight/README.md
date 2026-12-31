# SpotiFight Studio for Windows

Import your own tracks into the current iPeel Apps build for WoW Forever. Everyone using that installation shares the library. Nothing is uploaded.

## First run

1. Install Python 3.10 or newer with Tk and the Windows launcher. Install FFmpeg with `ffprobe` and `libvorbis` on PATH. Reopen Studio after installing them.
2. Extract **SpotiFight-Studio.zip** to a private local folder outside WoW and source control. Keep the whole folder together.
3. Double-click **SpotiFight Studio.pyw**. Use **Open folder** to copy your music into one or more folders. Press **F5** to refresh the counts.

| Folder | When automatic playback uses it |
| --- | --- |
| Chill | Open World outside combat. Also used in instances until you import a Dungeon list. |
| Battle | Boss, during any fight |
| Dungeon | Out of combat in an instance, including instanced PvP |
| Fanfare | Once after combat |

4. Close WoW. Choose **Review all folders** or review a single playlist. The **Import** script inside each folder goes straight to its review.
5. Select the **_forever_** folder containing iPeel. Check the destination and files, then click **Import**. Esc cancels the review.
6. Wait for Studio to report success, then launch Forever. Open **Apps → SpotiFight → Library**. Switch **Automatic music** on above the four mixes. Under **Tracks**, play an imported song. If you hear nothing, check WoW's Music channel and volume.

**Stop** (square) keeps the switch on and silences SpotiFight and the zone music. **Play** (triangle) resumes the current mix. To hand music back to WoW, switch **Off** or use the power icon in the player. SpotiFight restores the Music settings it changed unless you changed them elsewhere.

**Each selected, nonempty folder replaces that entire playlist.** Keep the tracks you still want in it. Empty folders leave their playlists alone. If a playlist links to a private library, importing that category replaces the links. The original files stay where they are. Imported tracks take priority in their automatic mix. The three original tracks stay in the library.

## Files and names

Use music you have permission to use. Put WAV, MP3, Ogg Vorbis, MID or MIDI files directly in the folders. Nested folders and other formats are skipped. Keep up to 100 imported tracks total, each from 0.5 seconds to 10 minutes and up to 256 MiB. Duplicate audio within one playlist is rejected.

Studio reads title, artist and album tags when available. Otherwise try `Artist - Album - Title.wav`, `Artist - Title.mp3` or just `Title.ogg`. Files are listed in filename order within each playlist.

Standard MIDI 0 and 1 files up to 4 MiB with ticks per beat use a simple built-in synthesizer. Four voice families and percussion approximate the instruments. Pitch bends and sampled instruments are unavailable. For complex scores or exact instrument sounds, export a WAV from your music editor.

## Recovery and privacy

Keep your original files for upgrades. Studio writes only `iPeel/Media/LocalMusic/` and `iPeel/LocalMusic.lua` in the client. It leaves earlier audio in place. The previous index is saved under **SpotiFight Backups** in your Windows user folder. To undo, close WoW and copy the saved `LocalMusic.lua` back into iPeel. The first backup from a clean install restores the built-in library.

Never share your populated folders, generated audio, private index, backup or a ZIP made from your installation. Keep them separate from the public add-on. If Studio reports an unknown index, save a private copy and check the installed version before changing anything.
