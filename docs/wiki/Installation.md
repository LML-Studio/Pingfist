# Get started on WoW Forever

**Just exploring?** [Try Arathi in a browser](https://lml-studio.github.io/Pingfist/#AB). The interactive preview uses sample data and cannot send chat. For client testing, use the source alpha below.

## Make a clean test copy

The first build targets **Forever 1.60.1.71619 · Interface 16001**. It is an early development build. There is no packaged release on GitHub or CurseForge.

1. Install Git and Python 3.10 or newer. From a development folder, run the commands below. The script reads the checked-out commit and builds a ZIP in `dist/`. It never writes to the game.
2. Close the client. Back up any existing Pingfist folder outside the game. Extract the one **Pingfist** directory into the Forever client's `Interface/AddOns` folder. Check that `Interface/AddOns/Pingfist/Pingfist.toc` exists directly.
3. Restart Forever. Check the fist and colored title under **Esc → AddOns**. The activation list and the settings page are different. Open **Esc → Options → AddOns → Pingfist** for controls.
4. Start [the private drill](First-Call.md) outside combat. Leave live tests until you have checked [known issues](https://github.com/LML-Studio/Pingfist/blob/main/docs/qa.md).

These commands build the default branch. For a specific review, run `git switch --detach COMMIT` after cloning in the new folder, replacing `COMMIT` with the full revision under review. Check the output of `git rev-parse HEAD` before building. The ZIP name includes the first eight characters of that revision. Record the printed file count and SHA-256.

```sh
git clone https://github.com/LML-Studio/Pingfist.git
cd Pingfist
git rev-parse HEAD
python tools/kit.py
```

Some systems call Python 3 via `python3`. The kit reads committed files only. Build the kit before copying the folder. A plain checkout lacks five audio files. The kit fills K.O., Warhorn and Charge, including both tactical Soft variants, with non-vocal studio effects. Keep personal recordings outside Git. Restart Forever after adding sounds. The **K.O. sound** switch reports **N/A** if a playback attempt fails. [Playback checks](https://github.com/LML-Studio/Pingfist/issues/19)

## Your first login

![Sample welcome with three steps and a private practice button](../media/alpha/Welcome.png)

**TRY A CALL** opens practice. **GOT IT** dismisses the card. The greeting uses your current character's name without a realm and falls back to “Champ”. The name is never written into the guide preferences. The checked preference suppresses this version across characters. Uncheck it to see the card again on the next login.

![Short update card with three highlights](../media/alpha/News.png)

Later versions show three highlights and skip the introductory steps. Use `/pingfist guide` for the tutorial or `/pingfist news` to review changes. Choose a quiet moment outside queues, invitations, PvP instances and combat, with layout locked.

## Upgrade or roll back

If alpha.10 is already installed and only the existing alpha.11 scripts and manifest were updated, use `/reload` outside combat. This upgrade adds no modules or media files. Use `/pingfist stats` to [check the report](Queue.md). The first reload from alpha.10 cannot restore that version’s unsaved session.

Close Forever and keep a copy of your existing folder and preferences. Replace only the Pingfist directory. Do not layer old media over a new kit. To roll back, restore your prior folder while the game is closed. To stop testing, disable Pingfist in the activation list. Removing the folder leaves saved settings in place.

[First call](First-Call.md) · [Missing panel?](Troubleshooting.md) · [Permissions](Release-and-Credits.md)
