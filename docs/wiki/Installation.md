# Install iPeel on WoW Forever

**Updating an existing phone?** Back up the add-on, both levels of saves and any private imports with all clients closed. ClamCents adds `iPeelBankDB` to the account save. It can contain names and balances. BonkBay keeps service choices in the character save. Keep these files private. No currency, order or transaction needs to be imported. Opening outdoor Map or Taxi can search for real drivers. Start with Clock for a private test.

**Still using the first Apps preview?** The yellow **Taxi** tile replaces Soulber inside iPeel. Disable the standalone Soulber add-on before login. Running it prevents both Taxi and DoughDash from starting. Leave Wuber disabled for the first test. Its saves and standalone Soulber saves stay separate. Preserve your iPeel saves. Restart Forever fully so it discovers the new modules and textures.

Target **1.60.1.71619 · Interface 16001**. Use a verified **1.0.0-apps.4** test kit or build a reviewed commit. Check the exact commit as well as the manifest. The final Apps 2 preview has the same file count. A source ZIP lacks the substitute sounds. For a private preview without WoW, open the [browser storyboard](Storyboard.md).

## Moving from Pingfist

1. Close Forever so the client finishes saving your current profile. Preserve the previous add-on folder, account and character saves outside the runtime.
2. Follow the [installation and migration guide](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md). The [migration helper](https://github.com/LML-Studio/iPeel/blob/main/tools/migrate-profile.py) handles the changed folder name. Retaining the Lua variable names `PingfistWelcomeDB` and `PingfistDB` alone does not move files between add-on identities. Preserve any existing iPeel saves and resolve conflicts before continuing.
3. Keep only the intended version active. Move the previous Pingfist folder outside AddOns before installing the new build. Avoid overlaying an old folder or copying an entire account.
4. After login check your report history, language, custom messages, key bindings, mixer and launcher preference. Keep the old copy until these checks pass.

## Fresh installation

Already using iPeel? Skip the Pingfist helper. Close all clients, preserve the old folder, account save and each character save, then move the old folder outside AddOns. [Keep your private music, sounds and photos](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#keep-your-local-files). The new kit includes studio effects and empty photo and music indexes. Back up each distinct installation. Keep any linked private library in its original location. Verify the clean kit before restoring your own trusted files. After login check [Crew across two characters](ClamCents.md#after-switching-characters).

1. With Forever closed, extract the one **iPeel** directory into the Forever client's `Interface/AddOns` folder. Confirm the exact path `Interface/AddOns/iPeel/iPeel.toc`.
2. For an upgrade, restore the matching `LocalPhotos.lua` and `Media/Local` pair, the matching `LocalMusic.lua` and `Media/LocalMusic/` pair if present, and only your private sound replacements. [Music recovery](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-music-library). For new pictures, follow [the import guide](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-camera-roll). Restart Forever to discover the folder and media. Open **Esc → AddOns** and check the branded iPeel entry. Enable it for the intended character.
3. Type `/ipeel phone`. Use **Esc → Options → AddOns → iPeel** for settings, position recovery and the view selector. The minimap launcher can be collected or suppressed while SMBHUD is active.
4. Try the [private exercise](First-Call.md). Save live testing for consenting teammates. The phone uses live data.

## Build from source

Use Git and Python 3.10 or newer. For a source copy, replace `REVIEWED_COMMIT` with the full reviewed commit ID from the build provider. For a published page, verify that the revision below targets 1.0.0-apps.4. Stop if it belongs to an earlier build. Record the full revision, file count and archive digest.

```sh
git clone https://github.com/LML-Studio/iPeel.git
cd iPeel
git checkout --detach REVIEWED_COMMIT
git rev-parse HEAD
python tools/kit.py
```

[The first search](Taxi-and-DoughDash.md#the-first-search) can run on login and UI reload. Disable **Check rides and mages at login** in `/ipeel taxi network` to skip future automatic searches.

The [kit builder](https://github.com/LML-Studio/iPeel/blob/main/tools/kit.py) reads committed files. Compare the test ZIP in `dist/` with the matching revision, SHA-256 and `.sizes.json` report. The earlier 804-file build uses the older Apps 2 label. Look for the 16 PvP Stats textures and ten new story illustrations. For this update, check 868 public files in one `iPeel` folder, including 69 Lua modules, three bundled songs, 13 studio sound replacements and two empty local indexes. The desktop converter belongs outside AddOns. Personal recordings stay outside the public archive. See [media scope](Release-and-Credits.md).

## Recovery

Use `/ipeel compact` for the legacy panel. Return with `/ipeel phone`. For a full rollback, close the client, preserve the current saves and restore the matching previous folder and profile together. Review new settings and match results before replacing anything. Disable iPeel in **Esc → AddOns** to stop testing.

[First call](First-Call.md) · [Troubleshooting](Troubleshooting.md) · [Validation](Validation.md)
