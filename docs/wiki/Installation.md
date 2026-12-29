# Install iPeel on WoW Forever

Target **1.60.1.71619 · Interface 16001**. Use an approved beta package or build the exact revision you plan to test. For a private preview without WoW, open the [browser storyboard](Storyboard.md).

## Moving from Pingfist

1. Close Forever so the client finishes saving your current profile. Preserve the previous add-on folder, account and character saves outside the runtime.
2. Follow the [installation and migration guide](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md). The [migration helper](https://github.com/LML-Studio/iPeel/blob/main/tools/migrate-profile.py) handles the changed folder name. Retaining the Lua variable names `PingfistWelcomeDB` and `PingfistDB` alone does not move files between add-on identities. Preserve any existing iPeel saves and resolve conflicts before continuing.
3. Keep only the intended version active. Move the previous Pingfist folder outside AddOns before installing the new build. Avoid overlaying an old folder or copying an entire account.
4. After login check your report history, language, custom messages, key bindings, mixer and launcher preference. Keep the old copy until these checks pass.

## Fresh installation

Upgrading an existing iPeel test? Save the private audio, `LocalPhotos.lua` index and `Media/Local` together in a safe location outside WoW. The public kit has 442 files and uses an empty photo index. [Private camera instructions](https://github.com/LML-Studio/iPeel/blob/main/docs/BETA3.md#private-camera-roll).

1. With Forever closed, extract the one **iPeel** directory into the Forever client's `Interface/AddOns` folder. Confirm the exact path `Interface/AddOns/iPeel/iPeel.toc`.
2. Restart Forever to discover the folder and media. Open **Esc → AddOns** and check the branded iPeel entry. Enable it for the intended character.
3. Type `/ipeel`. Use **Esc → Options → AddOns → iPeel** for settings, position recovery and the view selector. The minimap launcher can be collected or suppressed while SMBHUD is active.
4. Try the [private exercise](First-Call.md). Save live testing for consenting teammates. The phone uses live data.

## Build from source

Use Git and Python 3.10 or newer. In a clean checkout, use the full commit from the [published guide](https://github.com/LML-Studio/iPeel/wiki/Installation) in place of the revision placeholder if you are reading the source copy. Record the full revision, file count and archive digest.

```sh
git clone https://github.com/LML-Studio/iPeel.git
cd iPeel
git checkout --detach REVIEWED_COMMIT
git rev-parse HEAD
python tools/kit.py
```

The [kit builder](https://github.com/LML-Studio/iPeel/blob/main/tools/kit.py) reads committed files. Personal recordings stay outside the public archive. See [media scope](Release-and-Credits.md).

## Recovery

Use `/ipeel compact` for the legacy panel. Return with `/ipeel phone`. For a full rollback, close the client, preserve the current saves and restore the matching previous folder and profile together. Review new settings and match results before replacing anything. Disable iPeel in **Esc → AddOns** to stop testing.

[First call](First-Call.md) · [Troubleshooting](Troubleshooting.md) · [Validation](Validation.md)
