# iPeel by Tel'Abim Mobile

**A phone for World of Warcraft Forever.** Call three incoming at Blacksmith, find a teammate for the next queue, or set a timer and fold the phone away.

[Install the beta](docs/INSTALL.md) · [Try the browser phone](https://lml-studio.github.io/iPeel/phone/) · [Controls](https://github.com/LML-Studio/iPeel/wiki/Controls) · [Report a problem](https://github.com/LML-Studio/iPeel/issues/new/choose)

<p align="center">
  <a href="docs/media/native/home.png"><img src="docs/media/native/home.png" width="252" alt="An empty message tray and pickup timers above the app dock"></a>
  <a href="docs/media/native/basin.png"><img src="docs/media/native/basin.png" width="252" alt="Arathi Basin with five selectable pins and unknown control"></a>
  <a href="docs/media/native/heat.png"><img src="docs/media/native/heat.png" width="252" alt="Two private cheers, ten personal K.O.s and a full heat bar"></a>
</p>

*Offline renders of the Lua interface with test data. Fonts, effects and spacing still need a check in Forever.*

## Start in a quiet spot

**0.9.0-beta.1** targets Forever 1.60.1.71619. [Build the test ZIP](docs/INSTALL.md) with Git and Python 3.10 or later. In a committed checkout, run `python tools/kit.py`. Upgrading from the compact alpha? Read the [profile transfer steps](docs/INSTALL.md#carry-over-a-pingfist-profile) before your first login. Load only one copy.

Open `/ipeel phone`. Try a [five-second timer](docs/PLAYTEST.md#first-minute) before you queue. Tap the side key to dock, or hold it for three seconds to power down. Type `/ipeel` to wake it. The launcher, **Esc > Options > AddOns > iPeel** and a key binding provide other ways in. [Recover a hidden phone](docs/wiki/Troubleshooting.md).

## One call, two paths

| Start with the order | Start with the location |
| --- | --- |
| Call → INC → Blacksmith → 3 | Map → Blacksmith → INC → 3 |

<p align="center">
  <a href="docs/media/native/dial.png"><img src="docs/media/native/dial.png" width="252" alt="Call with the INC action available"></a>
  <a href="docs/media/native/sent.png"><img src="docs/media/native/sent.png" width="252" alt="The local Team entry reads Blacksmith - 3 incoming!"></a>
</p>

*Example with unknown ownership. The local Team entry records the request. Only another player can confirm receipt. Select any image for a full-size view.*

**The final tap can send to your team.** Try both routes [privately in the storyboard](https://lml-studio.github.io/iPeel/phone/) first. In game, Call and Map require a supported battleground. The four fields are Arathi Basin, Warsong Gulch, Darkspear Islands and Alterac Valley. The two side keys request healing and a dispel. [Field guide](docs/wiki/Battlegrounds.md)

## Between matches

<p align="center">
  <a href="docs/media/native/clock.png"><img src="docs/media/native/clock.png" width="252" alt="A five-minute timer, stopwatch and alarms"></a>
  <a href="docs/media/native/match.png"><img src="docs/media/native/match.png" width="252" alt="Profile hidden until the player opts in to share information"></a>
  <a href="docs/media/native/camera.png"><img src="docs/media/native/camera.png" width="252" alt="Three-second capture and optional Selfie on a supported client"></a>
</p>

*These screens use the same offline test harness.*

- **Match starts hidden.** Turning it on shares your character profile with your guild and current group. A mutual like lets you choose a whisper or an invitation. Save a name separately to keep it in Contacts. [Social controls](docs/wiki/Controls.md)
- **Messages separates team calls from fiction.** Simulated K.O. cheers stay private. A fictional partner can react to a completed result and send an illustrated attachment. Change or disable these texts in Settings.
- **Clock runs while the phone is put away.** Set a timer, record a lap or add an alarm. Camera saves through WoW. Open the Screenshots folder on your computer to view captures.
- **Swipe left for add-ons.** Compatible shortcuts open the installed add-on's own interface. Music is reserved for a future update.

## Follow development

[Native source](iPeel/iPeel.toc) · [Design comparison](docs/PARITY.md) · [Game checklist](docs/PLAYTEST.md) · [Open qualification](https://github.com/LML-Studio/iPeel/issues/53) · [Wiki](https://github.com/LML-Studio/iPeel/wiki)

The beta is for testing. The [browser storyboard](storyboard/README.md) uses examples and cannot send game messages. The [compact panel and earlier project history](CHANGELOG.md) remain available for comparison. [Contributor checks](CONTRIBUTING.md) cover both interfaces.

Independent project by LML Studio. The test kit uses studio effects. Personal audio is excluded. See [credits and usage](NOTICE.md) and [private reporting](SECURITY.md).
