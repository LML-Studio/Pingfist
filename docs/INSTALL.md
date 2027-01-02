# Install iPeel for WoW Forever

**Updating an existing phone?** Back up the add-on, both levels of saves and any private imports with all clients closed. ClamCents adds `iPeelBankDB` to the account save. It can contain names and balances. BonkBay keeps service choices in the character save. Keep these files private. No currency, order or transaction needs to be imported. Opening outdoor Map or Taxi can search for real drivers. Start with Clock for a private test.

**Before login.** The [early search](wiki/Taxi-and-DoughDash.md#the-first-search) can ask for rides and menus through real add-on channels after login or UI reload. To skip this on future sessions, use `/ipeel taxi network` and turn off **Check rides and mages at login**. The shared network setting is separate.

**Still using the first Apps preview?** The yellow **Taxi** tile replaces Soulber inside iPeel. Disable the standalone Soulber add-on before login. Running it prevents both Taxi and DoughDash from starting. Wuber is optional. [Shared offers](wiki/Taxi-and-DoughDash.md#compatible-drivers) start on with or without it. Its saves and standalone Soulber saves stay separate. Preserve your iPeel saves. Restart Forever fully so it discovers the new modules and textures.

**1.0.0-apps.3** is a test candidate for Forever 1.60.1.71619, Interface 16001. One add-on folder, **iPeel**. Pingfist and iPeel share variable names and binding IDs. Never load both together.

[Fresh install](#install-or-upgrade) · [Existing phone](#keep-your-local-files) · [Old Pingfist profile](#carry-over-a-pingfist-profile) · [Import music](#private-music-library) · [Import photos](#private-camera-roll) · [Rollback](#recovery-and-first-checks)

## Before you extract

Use a verified test ZIP supplied for this revision. If you have no kit, the [browser phone](https://lml-studio.github.io/iPeel/phone/) needs no installation. The repository's **Download ZIP** contains development files and lacks the substitute sounds.

Building a test kit requires Git, Python 3.10 or later and the full reviewed commit ID from the person providing the build. Use a clean clone. A published wiki or the default branch can still describe an earlier beta. Replace `REVIEWED_COMMIT` below. Stop if you have no matching reviewed commit or if the [manifest](../iPeel/iPeel.toc) at that revision has a different version.

```sh
git clone https://github.com/LML-Studio/iPeel.git
cd iPeel
git checkout --detach REVIEWED_COMMIT
git rev-parse HEAD
python tools/kit.py
```

The [builder](../tools/kit.py) reads committed HEAD. Look in `dist/` for `iPeel-1.0.0-apps.3-<short-commit>-test.zip`. Read the matching `.sizes.json` for this build. This update needs **868 public files**, including **69 Lua modules** and the five EQuestFax textures. The latest 30 additions are 27 film sheets, a creator atlas and both radio effects. Compared with the 830-file target, check for six illustrations in `Media/DailyCrit/` and both `Apps/Art/mealSpread.tga` and `Apps/Art/taxiSpread.tga`. The initial Apps 2 kit at [`ac8c565`](https://github.com/LML-Studio/iPeel/commit/ac8c5650cc078361db24bab2967072303222304f) has 804 files and an earlier version label. Check the 16 new textures in `Media/Stats/` and ten additional story illustrations in `Media/News/`. Preserve the new kit’s existing `Media/WorldMap`, `Media/Craft`, `Media/Bank` and `Media/Phone/stats.tga` too. Keep the bundled news edition separate from any private source additions. If the build rejects a file or the count differs, stop and check the revision. Verify one `iPeel` directory, both empty local indexes, the three built-in SpotiFight tracks and 13 studio sound replacements. Keep the separate SpotiFight Studio tool outside AddOns. Record the printed SHA-256 and compare it with the one supplied for that exact kit. Use the commit and digest to tell apart kits with the same version. [Package history](RC1.md#package-history)

## Keep your local files

Close **all WoW clients** before copying. With two clients, check which installation each one uses. Back up each distinct folder separately. Clients using the same folder share the files. Their account and character saves can still differ. Keep the old folder and saves together somewhere private outside WoW. Existing iPeel players can skip the Pingfist helper.

| Keep | How to carry it forward |
| --- | --- |
| Account and character settings | Back up the account `iPeel.lua` and each character's `iPeel.lua` under the SavedVariables paths shown [below](#carry-over-a-pingfist-profile). Leave the originals in place for iPeel upgrades. |
| Imported pictures | Save `iPeel/LocalPhotos.lua` and `iPeel/Media/Local/` together. The kit starts with an empty index. Restore your own matching index and textures as a pair in the fresh folder, or [import from the originals](#private-camera-roll). |
| Music library | Save `iPeel/LocalMusic.lua` and `iPeel/Media/LocalMusic/` together. Preserve the original tracks and Studio backups separately. [Restore the same library](#private-music-library) or start fresh. |
| Personal effects | If you previously supplied sounds, keep only your own replacement files. Under `iPeel/Media/` the slots are `KO.ogg` plus the regular and `Soft` versions of `Warhorn`, `Charge`, `touch`, `incmsg`, `sentmsg` and `camerashutter`. For example, `touch.ogg` and `touchSoft.ogg`. Leave the new `KOSoft.ogg`, `Buzz.ogg` and `BuzzSoft.ogg` in place. |

If your private index points to your own files elsewhere, keep those files at their working paths. An index alone contains no music or photographs. Restore only your own trusted indexes. Keep the new code, bundled graphics and public music from this kit. Compare the unmodified kit digest **before** restoring private files.

## Install or upgrade

1. Keep WoW closed. Move the previous iPeel or Pingfist folder outside `_forever_/Interface/AddOns`. Leave saves in place. Avoid merging two versions.
2. Extract only **iPeel** from the kit into `_forever_/Interface/AddOns`. Check for exactly `_forever_/Interface/AddOns/iPeel/iPeel.toc`. Keep desktop tools and source files outside the game.
3. Restore the selected private files above if needed. For a first switch from Pingfist, complete the [profile transfer](#carry-over-a-pingfist-profile) **before first login**. A fresh player can skip both steps.
4. Start Forever. Enable the gold iPeel entry at character selection. **Esc → AddOns** controls activation. In game, type `/ipeel phone`. Check [the first minute](PLAYTEST.md#first-minute). Compare your earlier history, bindings, launcher, portraits and sounds after a logout and login.

## Private music library

**New player?** The kit includes three original tracks and an empty private index. Open **Apps → SpotiFight** or use `/ipeel music` in phone mode. Switch **Automatic music** on in Library to start. **Stop** keeps the setting on while silencing the player and the zone. **Off** restores the shared settings SpotiFight still controls. Boss, Open World, Dungeon and Fanfare each have a switch. Dungeon uses Open World until you add tracks to that folder. [Learn the player and shared volume controls](wiki/SpotiFight.md).

**Upgrading?** Close WoW and preserve the previous folder. Restore only your own compatible `LocalMusic.lua` with the matching `Media/LocalMusic/` tree. Leave the bundled `Media/Music/` directory from the new kit intact. A Lua index can run code. Never install one from another player. If unsure, keep the clean index and import from your own originals.

**Importing?** Follow the [SpotiFight Studio for Windows instructions](../tools/SpotiFight/README.md). Keep the separate converter in a private folder outside WoW. Use only tracks you have permission to use. Close all clients, review the selected files and verify the destination. Each selected nonempty folder replaces its whole playlist. Keep any songs you still want in that folder. The Chill and Battle import folders feed Open World and Boss. A private linked library also needs its original files in their original location. Restart Forever and check **Library → Tracks**. All users of this installation share the files.

**Undo an import** with the client closed. Keep a copy of the current index and audio. Restore your previous `LocalMusic.lua` from the matching Studio backup with its referenced audio still present, or restore the complete private pair. Restart Forever. Never attach the index, imported files or your installed folder to a report.

## Private camera roll

WoW saves the original under `_forever_/Screenshots`. Photos can show a confirmation before it has a thumbnail. **Reloading the UI cannot import a screenshot.** The phone never scans your files or uploads them. All characters using this installation can see the imported roll. Like the music index, `LocalPhotos.lua` can run code. Only restore your own copy or generate a new one with the importer.

1. Use the matching **1.0.0-apps.3** source tools on Windows with Python 3.10+, Tk, FFmpeg and ffprobe on PATH. Start with the candidate installed and WoW closed. A new phone can use its supplied empty index.
2. Double-click [Camera Roll.pyw](../tools/Camera%20Roll.pyw). Select 1 to 20 original `WoWScrnShot_` files from the same Forever Screenshots folder. Review the names before confirming. Cancel to leave the roll as it was.
3. The picker saves the previous index under `%USERPROFILE%/iPeel Camera Rolls`. Wait for confirmation. Restart Forever and open **Photos**. The newest 20 distinct imports are visible. Older textures and originals remain on disk.
4. To return to a previous selection, close WoW, preserve the current roll, then restore its earlier index with the corresponding textures. Keep them out of public reports and source control.

### Command line

The [command-line importer](../tools/import-photos.py) uses FFmpeg and ffprobe without the picker. Back up the index yourself. Supply your own client path and exact filenames, oldest first. The first command previews the selection. The second writes with WoW closed.

```powershell
python tools/import-photos.py "YOUR_FOREVER_FOLDER" WoWScrnShot_123026_183501.jpg
python tools/import-photos.py "YOUR_FOREVER_FOLDER" WoWScrnShot_123026_183501.jpg --apply
```

## Carry over a Pingfist profile

The [migration helper](../tools/migrate-profile.py) needs Python 3.10 or later. Run it from a source checkout on Windows. Substitute your own Forever directory. The first command is a read-only preview.

```powershell
python tools/migrate-profile.py "YOUR_FOREVER_FOLDER"
```

Review the counts. The preview covers all accounts and characters under this Forever directory. It checks the two supported locations only.

| Save | Source below `_forever_/WTF/Account/` | Variable retained |
| --- | --- | --- |
| Welcome and guide | `<account>/SavedVariables/Pingfist.lua` | `PingfistWelcomeDB` |
| Character preferences and history | `<account>/<realm>/<character>/SavedVariables/Pingfist.lua` | `PingfistDB` |

If there are missing copies and no conflicts, keep WoW closed and run the copy command.

```powershell
python tools/migrate-profile.py "YOUR_FOREVER_FOLDER" --apply
```

The helper checks running processes, creates missing sibling `iPeel.lua` files and verifies their bytes against the original saves. It leaves the Pingfist files, other add-ons, bindings and backup files intact. It never runs Lua, merges profiles or overwrites an existing save. An identical copy is skipped. A different iPeel save stops the migration during preview and before any copy. Keep both versions if a conflict appears. Review them privately before deciding which version to use.

Keep the **recovery code** from a copy run. The helper writes a private receipt below `%USERPROFILE%\.ipeel-migrations` with file identities and hashes. Do not post receipts or saves in a public issue. If interrupted, keep WoW closed and check recovery before starting the game.

## Recovery and first checks

To undo one migration before playing, replace the example code with the code from that run.

```powershell
python tools/migrate-profile.py "YOUR_FOREVER_FOLDER" --recover 0123456789abcdef
```

Recovery removes only unchanged copies or staged files recorded by that run when the original is still identical. It refuses changed profiles. If a copy was interrupted before recording its identity, leave any unrecognized temporary file in place for private review. To return to the previous add-on after playing, close WoW and preserve the newer folder and saves separately. Restore the previous folder and its matching saves from your private copy. Keep only one version in AddOns. New progress stays with the newer saves.

If you previously enabled Automatic music, it can resume on login. [Check the saved switch and volume first](wiki/SpotiFight.md#on-home).

On a returning account, check [Crew before and after switching characters](wiki/ClamCents.md#after-switching-characters). Keep the original account save. An unavailable balance does not establish that the wallet is empty.

For a short check outside combat, enter `/ipeel phone` and open Clock. If a timer is running or paused, keep it and try this later. Otherwise, start a five-second custom timer with `00:05`. Dock the phone. Expect one visible alert that stays until dismissed. Try `/ipeel compact` and `/ipeel phone` to switch views. If a slash command is taken, use the Settings page. With SMBHUD active, its drawer or the Settings page can replace the minimap launcher. Confirm your preferred layout and history after a logout and login.

Opening the phone requires no test messages. Tactical actions in a live match can send real requests. Follow the [field checklist](PLAYTEST.md) with willing testers. Offline checks and ZIP verification cannot establish in-game acceptance.
