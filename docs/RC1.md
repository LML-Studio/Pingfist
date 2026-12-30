# iPeel 1.0.0-rc.1 · Love in a low-signal area

**WoW Forever 1.60.1.71619 · Interface 16001 · Test candidate.** [Install or upgrade](INSTALL.md) · [Player guide](wiki/Home.md) · [Try a five-second timer](PLAYTEST.md#first-minute)

## Less phone, more battlefield

*Enlarge any screen. These are offline Lua layouts with synthetic data. The client can render them differently.*

<a href="media/heart/home.png"><img src="media/heart/home.png" width="244" alt="Home with the new Media folder, an unread greeting and a crossed signal indicator"></a>
<a href="media/heart/call.png"><img src="media/heart/call.png" width="244" alt="No signal in town. The screen lists four supported fields."></a>
<a href="media/heart/dial.png"><img src="media/heart/dial.png" width="244" alt="Arathi Basin team dial with an INC button and a Cancel button"></a>

The phone and dock start at **0.714** scale. Each previous 0.84 setting converts once. Other custom sizes stay put. A brief buzz greets you at login when the phone is visible outside combat. **Phone audio** controls the sound. **Reduce motion** stops the shake.

**No signal** in Call is normal between matches. The towers have excellent coverage everywhere within shouting distance of a flag. In a live field, the last required tap can send chat. [Try both Blacksmith routes privately](wiki/First-Call.md).

## Which chat costs me a party slot?

| App | Try this | Who gets it? |
| --- | --- | --- |
| [Messages](wiki/Messages.md) | Tap **+** in your Sweetheart thread. Pick one of 72 prompts or type your own. | Your partner on this phone. Two written personalities can reply with a photo. Preset exchanges can survive a reload. Custom exchanges expire. |
| [Match](wiki/Controls.md#match-and-contacts) | Check **Group**, swipe through three sample pictures and read the bio. | Browsing is local. Turning on discovery shares a logged profile with your guild and group. Likes, real whispers and invitations are separate actions. |
| [Media](wiki/Media.md) | Scroll through 20 animated War Talk shorts. Tap to pause, save a favorite or read a comment. | The cast lives on the phone. Music shares the folder and is still a placeholder. |

Only **Invite** requests a group invitation. The parody sponsor tickets in Match have no links. Our most reliable sponsor is Portal Insurance. They always get you somewhere.

## A picture every five

The heat bar follows this life. The Fan club follows **personal K.O.s across the match**. With cheers enabled, each multiple of five earns a picture. The fan keeps their own name and portrait in the thread. A death resets heat and leaves the match total intact.

With partner texts enabled, leave a completed battleground with **more than ten K.O.s and a verified zero deaths** for a special photo. A missing death count cannot qualify. The new artwork adds **160 square pictures** across 16 identities. [Read the examples](wiki/Messages.md#did-dying-at-four-ruin-my-photo).

## Please hold still for three seconds

<a href="media/heart/scenery.png"><img src="media/heart/scenery.png" width="244" alt="Scenery with a framing grid, Photos, shutter and Flip"></a>
<a href="media/heart/selfie.png"><img src="media/heart/selfie.png" width="244" alt="Selfie framing guide with the Tel'Abim banana wearing sunglasses"></a>
<a href="media/heart/success.png"><img src="media/heart/success.png" width="244" alt="The save notice points to Screenshots and suggests importing the photo"></a>

**Flip** switches views where supported. The phone shows a framing guide. WoW captures the full game screen. A confirmation and an imported thumbnail are separate. [Use the camera](wiki/Media.md#camera) · [Start a private roll](INSTALL.md#private-camera-roll) · [Keep your old roll and sounds](INSTALL.md#keep-your-local-files)

## Package history

The table measures one local test ZIP per beta. Byte counts exclude your own audio and camera roll. Expanded size is the sum of the file lengths. These samples document changes in the kit and make no claim about public availability.

| Test kit | Source | ZIP bytes | Expanded bytes | Files | Lua |
| --- | --- | ---: | ---: | ---: | ---: |
| Beta 1 | [303a0cb1](https://github.com/LML-Studio/iPeel/tree/303a0cb17d3f8ac2f83a4d6229a19aa7e84cd00f) | 42,786,100 | 106,743,178 | 398 | 29 |
| [Beta 2](BETA2.md) | [4488c337](https://github.com/LML-Studio/iPeel/tree/4488c3376e7c167a334b0547d54af7374c1d29ed) | 42,787,941 | 107,913,116 | 405 | 32 |
| [Beta 3](BETA3.md) | [641e796a](https://github.com/LML-Studio/iPeel/tree/641e796afd2a466951f23d466084f6ba3296ff65) | 55,392,259 | 126,962,029 | 442 | 34 |
| [Beta 4](BETA4.md) | [74c0544b](https://github.com/LML-Studio/iPeel/tree/74c0544b49c55e0b1bb6c244f801edbb1ed1ea6e) | 55,624,993 | 130,450,216 | 447 | 34 |

**Candidate estimate** · Plan for about **62 MB compressed and 161 MB expanded** in decimal units. An in-memory trial of the working files used the [kit builder](../tools/kit.py) inventory, compression and 13 public sound replacements. The target is **642 files including 36 Lua modules**. The 22 War Talk textures account for 18,874,764 expanded bytes and the 160 extra pictures for 5,430,400. The illustrated documentation stays outside the kit.

For a reproducible record, build the reviewed commit using [the installation steps](INSTALL.md#before-you-extract). Keep the printed version, commit, file count and SHA-256. To measure one exact archive, replace `KIT.zip` with its path.

```sh
python -m zipfile -t KIT.zip
python -c "import sys, zipfile, pathlib; p=pathlib.Path(sys.argv[1]); z=zipfile.ZipFile(p); print(p.stat().st_size, sum(f.file_size for f in z.infolist()), len(z.namelist()))" KIT.zip
```

## What still needs a player

The [native checklist](PLAYTEST.md#candidate-checks) covers startup, field delivery, private replies, scores, social consent and camera recovery. [#53](https://github.com/LML-Studio/iPeel/issues/53) describes a beta 4 review. Record the actual candidate revision separately. [#84](https://github.com/LML-Studio/iPeel/issues/84) concerns a browser greeting arriving between two results. It cannot establish anything about delivery inside Forever.

[Design decisions](decisions.md) · [Implementation and tests](PARITY.md) · [Release criteria](roadmap.md#release-decision) · [Permissions](../NOTICE.md)
