# Install iPeel for WoW Forever

The **0.9.0-beta.4** test build targets Forever 1.60.1.71619, Interface 16001. Use one add-on folder named **iPeel**. Pingfist and iPeel share their saved variable names and binding IDs. Never load both together.

## Before you extract

Building from source requires Git and Python 3.10 or later. Use the [wiki installation steps](https://github.com/LML-Studio/iPeel/wiki/Installation) to find the exact reviewed commit. Replace `REVIEWED_COMMIT` in `git checkout --detach REVIEWED_COMMIT` with that full revision in a clean clone. Run `python tools/kit.py` from the repository root. Check for 447 files, 34 Lua modules and 13 public audio replacements. Record the SHA-256 printed by the builder.

## Install or upgrade

1. Close all WoW clients. Keep the previous add-on folder, [private camera roll](BETA3.md#private-camera-roll) and any personal sounds in a private location outside the game. If upgrading from Pingfist, move its folder out of `_forever_/Interface/AddOns`. Leave its saves in place.
2. Extract the test ZIP into `_forever_/Interface/AddOns`. Check that the manifest is at `_forever_/Interface/AddOns/iPeel/iPeel.toc`, with no second iPeel folder inside it. Install only the add-on folder. The source, migration helper and tests stay outside the game.
3. If you have a Pingfist profile to carry over, complete the optional migration below **before first login**. New players can skip it. Existing iPeel players retain their iPeel saves.
4. Start Forever and enable iPeel on the character selection screen. A folder change requires client discovery at startup. In game, open **Esc > Options > AddOns > iPeel** or use `/ipeel`. The Settings page can open the phone, restore its position, toggle the minimap launcher or select the compact panel.

The public kit uses studio effects in all 13 personal audio slots. It does not include private recordings. A source checkout alone lacks those substitute files. To build the test ZIP from a committed source revision, run `python tools/kit.py` at the repository root. The builder writes the verified ZIP to `dist/`.

## Carry over a Pingfist profile

The [migration helper](../tools/migrate-profile.py) needs Python 3.10 or later. Run it from a source checkout on Windows. Substitute your own Forever directory. The first command is a read-only preview.

```powershell
python tools/migrate-profile.py "D:\Games\World of Warcraft\_forever_"
```

Review the counts. The preview covers all accounts and characters under this Forever directory. It checks the two supported locations only.

| Save | Source below `_forever_/WTF/Account/` | Variable retained |
| --- | --- | --- |
| Welcome and guide | `<account>/SavedVariables/Pingfist.lua` | `PingfistWelcomeDB` |
| Character preferences and history | `<account>/<realm>/<character>/SavedVariables/Pingfist.lua` | `PingfistDB` |

If there are missing copies and no conflicts, keep WoW closed and run the copy command.

```powershell
python tools/migrate-profile.py "D:\Games\World of Warcraft\_forever_" --apply
```

The helper checks running processes, creates missing sibling `iPeel.lua` files and verifies their bytes against the original saves. It leaves the Pingfist files, other add-ons, bindings and backup files intact. It never runs Lua, merges profiles or overwrites an existing save. An identical copy is skipped. A different iPeel save stops the migration during preview and before any copy. Keep both versions if a conflict appears. Review them privately before deciding which version to use.

Keep the **recovery code** from a copy run. The helper writes a private receipt below `%USERPROFILE%\.ipeel-migrations` with file identities and hashes. Do not post receipts or saves in a public issue. If interrupted, keep WoW closed and check recovery before starting the game.

## Recovery and first checks

To undo one migration before playing, replace the example code with the code from that run.

```powershell
python tools/migrate-profile.py "D:\Games\World of Warcraft\_forever_" --recover 0123456789abcdef
```

Recovery removes only unchanged copies or staged files recorded by that run when the original is still identical. It refuses changed profiles. If a copy was interrupted before recording its identity, leave any unrecognized temporary file in place for private review. To return to the previous add-on after playing, close WoW, move the iPeel folder outside AddOns and restore the previous folder. Preserve both sets of saves. Progress made in iPeel is separate.

For a short check outside combat, enter `/ipeel phone`, open Clock and start a five-second custom timer with `00:05`. Dock the phone. Expect one visible alert that stays until dismissed. Try `/ipeel compact` and `/ipeel phone` to switch views. If a slash command is taken, use the Settings page. With SMBHUD active, its drawer or the Settings page can replace the minimap launcher. Confirm your preferred layout and history after a logout and login.

Opening the phone requires no test messages. Tactical actions in a live match can send real requests. Follow the [field checklist](PLAYTEST.md) with willing testers. Offline checks and ZIP verification cannot establish in-game acceptance.
