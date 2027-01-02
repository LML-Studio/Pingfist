# iPeel 1.0.0-rc.1 · Love in a low-signal area

**Historical RC1 tour · WoW Forever 1.60.1.71619 · Interface 16001.** These screens and controls belong to RC1. For the Apps update, use the [current phone guide](wiki/Home.md).

[Install or upgrade](INSTALL.md) · [Player guide](wiki/Home.md) · [Try a five-second timer](PLAYTEST.md#first-minute)

## The Innkeepers are taking requests

Use **[Media](media/one/media.png) → SpotiFight**. Turn on the player to meet The Innkeepers. Try **Add** beside *Pull First* and *Loot Window*, then check the queue. Tap the mini player title for [Now playing](media/one/now-playing.png). From there open the artist, album or queue. Find [import help](media/one/music-help.png) under **?** in Library. Dock the phone to keep listening. **Stop** suspends automatic playback. **Turn off** keeps music disabled next login. To change the shared WoW Music volume you must explicitly confirm with **Apply**.

*Offline previews from the Forever Lua interface. Enlarge a screen for the controls. The client can draw these layouts differently.*

<a href="media/one/music.png"><img src="media/one/music.png" width="244" alt="SpotiFight starts off with three automatic mixes and a Turn on button."></a>
<a href="media/one/queue.png"><img src="media/one/queue.png" width="244" alt="Two tracks wait in Queue while Rested XP plays."></a>
<a href="media/one/volume.png"><img src="media/one/volume.png" width="244" alt="The player offers Cancel or Apply for a proposed shared volume change from 40 to 45 percent."></a>

[Player guide](wiki/SpotiFight.md) · [Import music between sessions](INSTALL.md#private-music-library) · [Keep your current playlists](INSTALL.md#keep-your-local-files)

Open **Settings → More settings → Language**. Pick one of 12 locales, save drafts and run `/reload`. Check **Current language** and **Chat templates**. The seven tactical languages have [specific fallbacks](wiki/Controls.md#language-and-call-wording). Some text can remain English. Compare the [English picker](media/one/language-en.png), [French picker](media/one/language.png) and [French library](media/one/fr-music.png).

## Less phone, more battlefield

<a href="media/one/home.png"><img src="media/one/home.png" width="244" alt="Home with the new Media folder, an unread greeting and a crossed signal indicator"></a>
<a href="media/one/call.png"><img src="media/one/call.png" width="244" alt="No signal in town. The screen lists four supported fields."></a>
<a href="media/one/dial.png"><img src="media/one/dial.png" width="244" alt="Arathi Basin team dial with an INC button and a Cancel button"></a>

The phone and dock start at **0.714** scale. Each previous 0.84 setting converts once. Other custom sizes stay put. A brief buzz greets you at login when the phone is visible outside combat. **Phone audio** controls the sound. **Reduce motion** stops the shake.

**No signal** in Call is normal between matches. The towers have excellent coverage everywhere within shouting distance of a flag. In a live field, the last required tap can send chat. [Try both Blacksmith routes privately](wiki/First-Call.md).

## Which chat costs me a party slot?

| App | Try this | Who gets it? |
| --- | --- | --- |
| [Messages](wiki/Messages.md) | Tap **+** in your Sweetheart thread. Pick one of 72 prompts or type your own. | Your partner on this phone. Two written personalities can reply with a photo. Preset exchanges can survive a reload. Custom exchanges expire. |
| [Match](wiki/Controls.md#match-and-contacts) | Check **Group**, swipe through three sample pictures and read the bio. | Browsing is local. Turning on discovery shares a logged profile with your guild and group. Likes, real whispers and invitations are separate actions. |
| [Media](wiki/Media.md) | Scroll through 20 animated KekTok shorts. Double-tap to like, follow a creator or read the comments. | The cast lives on the phone. Following and saving last for the session. |

Only **Invite** requests a group invitation. The parody sponsor tickets in Match have no links. Our most reliable sponsor is Portal Insurance. They always get you somewhere.

## A picture every five

The heat bar follows this life. The Fan club follows **personal K.O.s across the match**. With cheers enabled, each multiple of five earns a picture. The fan keeps their own name and portrait in the thread. A death resets heat and leaves the match total intact.

With partner texts enabled, leave a completed battleground with **more than ten K.O.s and a verified zero deaths** for a special photo. A missing death count cannot qualify. The new artwork adds **160 square pictures** across 16 identities. [Read the examples](wiki/Messages.md#did-dying-at-four-ruin-my-photo).

## Please hold still for three seconds

<a href="media/heart/scenery.png"><img src="media/heart/scenery.png" width="244" alt="Scenery with a framing grid, Photos, shutter and Flip"></a>
<a href="media/heart/selfie.png"><img src="media/heart/selfie.png" width="244" alt="Selfie framing guide with the Tel'Abim banana wearing sunglasses"></a>
<a href="media/heart/success.png"><img src="media/heart/success.png" width="244" alt="The save notice points to Screenshots and suggests importing the photo"></a>

**Flip** switches views where supported. The phone shows a framing guide. WoW captures the full game screen. A confirmation and an imported thumbnail are separate. [Use the camera](wiki/Media.md#camera) · [Start a private roll](INSTALL.md#private-camera-roll) · [Keep your old roll and sounds](INSTALL.md#keep-your-local-files)

## Back through the loading screen

- A return to a match with a confirmed start can retain credit, observed deaths and reputation progress. If continuity is unclear, a field check can stay partial. Unknown scores stay unknown.
- Dragging a map or holding a call while its destination changes should cancel that attempt. Start a fresh press once the route is clear.
- A fresh offer after a Match profile expires needs new consent. A message arriving while you scroll should keep the same line in view while it remains in the conversation.
- Check [PortalPaws](wiki/Media.md#kektok) on clip 11 (formerly 8). The cat should move between two portals without hovering. The updated player gives its controls a separate drawing order.

These changes have [offline exercises](PARITY.md). The [native tests](PLAYTEST.md#candidate-checks) remain open.

## Package history

The table measures one local test ZIP per beta. Byte counts exclude your own audio and camera roll. Expanded size is the sum of the file lengths. These samples document changes in the kit and make no claim about public availability.

| Test kit | Source | ZIP bytes | Expanded bytes | Files | Lua |
| --- | --- | ---: | ---: | ---: | ---: |
| Beta 1 | [303a0cb1](https://github.com/LML-Studio/iPeel/tree/303a0cb17d3f8ac2f83a4d6229a19aa7e84cd00f) | 42,786,100 | 106,743,178 | 398 | 29 |
| [Beta 2](BETA2.md) | [4488c337](https://github.com/LML-Studio/iPeel/tree/4488c3376e7c167a334b0547d54af7374c1d29ed) | 42,787,941 | 107,913,116 | 405 | 32 |
| [Beta 3](BETA3.md) | [641e796a](https://github.com/LML-Studio/iPeel/tree/641e796afd2a466951f23d466084f6ba3296ff65) | 55,392,259 | 126,962,029 | 442 | 34 |
| [Beta 4](BETA4.md) | [74c0544b](https://github.com/LML-Studio/iPeel/tree/74c0544b49c55e0b1bb6c244f801edbb1ed1ea6e) | 55,624,993 | 130,450,216 | 447 | 34 |

**Earlier KekTok update** · The earlier [RC1 build](https://github.com/LML-Studio/iPeel/tree/6015c02576de12c3655f573da21bf231c2d7d90f) held 642 public files and 160,948,257 expanded bytes. The next update had 681 files including 36 Lua modules. Four six-second films added 36 texture sheets (150,995,592 bytes) plus three interface textures.

**SpotiFight and language update** · The RC1 target was 688 public files including 40 Lua modules. The four added modules handle the music index, player, its screens and new translations. The three additional audio files are original songs. The private photo and music indexes start empty. Desktop tools, user libraries and illustrations for the documentation stay outside the add-on ZIP. Use the exact commit, digest and size report to distinguish builds carrying the same version.

**First Apps follow-up** · The [apps.1 test build](https://github.com/LML-Studio/iPeel/tree/0ac2fcb3c39fe065a261da23d22913827b12f379) had 751 public files including 56 Lua modules. It adds Taxi and DoughDash, EQuestFax artwork including `Media/EQuestFax/Files.tga`, SpotiFight transport icons and a silent loop for Stop. Compare the approved inventory and commit before installing.

**First Apps 2 revision** · [`ac8c565`](https://github.com/LML-Studio/iPeel/commit/ac8c5650cc078361db24bab2967072303222304f) had 804 public files, including 69 Lua modules. The additional 13 modules cover pickups, the atlas, BonkBay, ClamCents and The Daily Crit. The kit adds 40 textures across the four new media directories. The PvP Stats icon replaces its earlier file. Use the measured size report from the reviewed commit for the current byte counts.

**[Apps 2 follow-up](CITY.md#the-big-screen)** · The previous test target was 830 public files under the same version label. The 26 additions were sixteen textures in `Media/Stats/` and ten in `Media/News/`. The Lua count stays at 69. The phone revision adds six Daily Crit scenes and two tablet illustrations, bringing that target to 838 public files. Three films, their portrait atlas and two scanner sounds bring the next local target to 868.

For a reproducible record, build the reviewed commit using [the installation steps](INSTALL.md#before-you-extract). Keep the printed version, commit, file count and SHA-256. The matching `.sizes.json` lists the archive and installed sizes. To test the archive, replace `KIT.zip` with its path.

```sh
python -m zipfile -t KIT.zip
```

## What still needs a player

The [native checklist](PLAYTEST.md#candidate-checks) covers startup, field delivery, private replies, scores, social consent and camera recovery. [#53](https://github.com/LML-Studio/iPeel/issues/53) tracks the RC1 visit. The player saw the first seven shorts running on the previous update. Disappearing side controls and a possibly static eighth clip need a new check. Verify all 20, then SpotiFight, imports and localized text on the exact revision. [#84](https://github.com/LML-Studio/iPeel/issues/84) concerns a browser greeting arriving between two results. It cannot establish anything about delivery inside Forever.

[Design decisions](decisions.md) · [Implementation and tests](PARITY.md) · [Release criteria](roadmap.md#release-decision) · [Permissions](../NOTICE.md)
