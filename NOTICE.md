# Credits and scope of use

iPeel is an independent LML Studio design project. World of Warcraft, its battlegrounds and related marks belong to their respective owners. The project has no official affiliation with Blizzard Entertainment.

## Materials

- The Daily Crit pairs [original vector artwork](tools/news/art.cjs) with [ten new editorial illustrations](tools/news/forever.png) generated for iPeel using OpenAI ImageGen. [Wowhead articles](tools/news/README.md) informed the original summaries. The illustrations use no article imagery.

- The [iPeel concept](docs/media/phone/ipeel.png) and [earlier device studies](docs/media/phone/identity-board.png) were created with OpenAI ImageGen. The [vector mark](design/ipeel/mark.svg), gesture and screen layouts are project designs. Tel'Abim Mobile is a fictional maker. All naming exercises are independent and imply no endorsement.

- The illustrated combat scene, portrait and symbol sheets and interface studies are project artwork created with generative tools and iterated through design reviews. The terrain diagrams and browser controls were built for this storyboard. The banner composes the project portraits with new lettering and graphic elements.
- The [Match scenes](storyboard/art/match) are original fictional illustrations generated for this project using OpenAI ImageGen. Sixteen character sheets and nine class sheets each contain 20 everyday scenes. The [texture encoder](tools/match-blp.py) packages them as 25 local assets for the phone. Sample cards contain fictional names and bios.
- The [partner portrait sheet](storyboard/art/romance.png) was generated for this browser prototype with OpenAI ImageGen. The sixteen illustrated selfies depict fictional adult characters posing with their phones. The phone renders individual cells from one image. The partner texts and sample relationships are fictional.
- [The 160 square album pictures](storyboard/art/dates) were created with OpenAI ImageGen from the same 16 original adult character portraits. Five scenes celebrate K.O. milestones. Five are reserved for the private flawless result. The [album encoder](tools/album-blp.py) transcodes the WebP frames into compact BC1 game textures.
- KekTok uses [four original animated films](storyboard/phone/kektok-scenes.js), [sixteen sprite scenes](storyboard/phone/wartalk-art.js), [locally rendered textures](tools/wartalk-art.cjs) and [Lua playback](iPeel/WarTalk.lua). The local Forever test revision adds textures and portraits from three maintainer-supplied clips. Confirm rights before any redistribution. Its shorts are silent. The scanner effects are synthesized noise. Call references existing game icons by path. The two local Buzz cues are original synthesized vibration effects, with normal and soft levels.
- SpotiFight ships three original instrumental demos made with OpenAI Sound. Rested XP, Pull First and Loot Window share the fictional credits The Innkeepers and One More Pull. The [launcher](tools/music-icon.cjs) is original. Music imported with [SpotiFight Studio](tools/SpotiFight/README.md) stays private. Bring only audio you have permission to use.
- The [192 illustrated attachments](docs/PARTNER-ART.md) were also created for this project with OpenAI ImageGen, using those original portraits as character references. The web and offline prototypes use the same optimized WebP files.
- The browser audio study uses original generated sound effects edited and mixed for the prototype. The repository includes effect masters, playback copies and a sampler. No commercial game announcer was sampled.
- The gallery and walkthroughs are captures of a simulated interface. Queue histories and performance figures are examples.
- User-supplied maps and third-party game screenshots were references. The public notebook uses the project's own terrain diagrams in their place. The external references remain linked for comparison.
- The browser requests installed fonts through CSS. The native phone bundles Barlow Condensed Bold with its [SIL Open Font License](iPeel/Media/BarlowCondensed-OFL.txt). Third-party game clients and add-on libraries are not bundled. Development tools retain their own terms.

The player-supplied K.O., Warhorn, Charge, screen touch, shutter and incoming and outgoing message recordings and their conversions stay out of Git, the developer kit and the Pages site. Do not redistribute them. The kit uses [a non-vocal conversion](tools/assets/Knockout.ogg) of [the original project sound](storyboard/audio/Knockout.mp3) for K.O. and the studio Shield and Call effects for Warhorn and Charge. The phone uses TapA for touch, TapC for the shutter, Focus for incoming messages and Mend for sent messages in the public test archive. Soft K.O. always uses the studio effect. The other Soft slots use quieter copies of the respective sounds. The [alpha panels](docs/media/alpha) are offline renders using project assets and synthetic inputs.

The [phone renders](docs/media/native) reconstruct the native layouts offline using synthetic game events. The game loads BLP2 copies of the same illustrated portraits and attachments.

## Permissions

No project-wide open-source license has been selected. Public visibility is not a grant to reuse code, redistribute artwork, or ship a game package. Ask the maintainer before reuse. Review the distribution terms of every asset, third-party dependency and client integration before packaging. Report attribution concerns privately if they include personal data.
