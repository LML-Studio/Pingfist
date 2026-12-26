[![Pingfist · PvP Battlegrounds · Forever alpha](docs/media/alpha/hero.png)](https://lml-studio.github.io/Pingfist/#AB)

# Pingfist · PvP Battlegrounds

**“Farm - 12 incoming, send 2!”** Tell your team how many opponents you see and how much help you need. Teammates read a single normal chat line. Only the caller needs Pingfist.

**[Try the map in your browser](https://lml-studio.github.io/Pingfist/#AB)** · [Open the field guide](https://github.com/LML-Studio/Pingfist/wiki) · [Build a test copy](docs/wiki/Installation.md) · [Report a bug](https://github.com/LML-Studio/Pingfist/issues/new/choose)

> **WoW Forever · 0.1.0-alpha.3 · testing in progress.** The [Lua add-on](Pingfist/Pingfist.toc) can request real messages in a match. Begin in **PRACTICE / NO CHAT**. Eight [offline findings](docs/qa.md) are open, including [an early LIVE indicator](https://github.com/LML-Studio/Pingfist/issues/12). Wait for the actual start. No public game release yet.

[![Three practice frames. Select Farm, choose two defenders and twelve opponents, then check the private result.](docs/media/alpha/first-call.jpg)](docs/wiki/First-Call.md)

## Make your first call

1. **Browser** · Open [Farm](https://lml-studio.github.io/Pingfist/#AB) and choose **INC**. Choose **2** under **Renforts**, enter **12** under **Nombre exact** and click **Annoncer**.
2. **Client** · Lock the layout, enter `/pingfist test AB` and verify **PRACTICE / NO CHAT**. At Farm choose **INC**, **SEND 2**, **EXACT 12**, then **CALL EXACT**.
3. Read the result. Try Stables with seven opponents and one reinforcement. When using a range, set reinforcements first. A range commits immediately.

[Inspect the number picker](docs/media/alpha/Count.png) · [Watch the browser walkthrough](docs/media/farm-call.gif) · [Learn the controls](docs/wiki/Controls.md)

## Four maps, four decisions

[![Offline alpha renders of Warsong Gulch, Arathi Basin, Darkspear Islands and Alterac Valley.](docs/media/alpha/Maps.png)](docs/wiki/Battlegrounds.md)

| Practice | What to try | Open in browser |
| --- | --- | --- |
| `WSG` | Left-click the enemy carrier's position. Right-click to support yours. Compare Tunnel and ToT. | [Warsong Gulch](https://lml-studio.github.io/Pingfist/#WSG) |
| `AB` | Call incoming, help or clear. Switch to a contested point and see which actions change. | [Arathi Basin](https://lml-studio.github.io/Pingfist/#AB) |
| `DS` | Hold the flag while the team takes mid. Call the capture when ready. | [Darkspear Islands](https://lml-studio.github.io/Pingfist/#DS) |
| `AV` | Pick one of 21 locations and request an attack or defense. | [Alterac Valley](https://lml-studio.github.io/Pingfist/#AV) |

These are **offline renders** of the Lua layouts with sample data. Select a map in the [atlas](docs/wiki/Battlegrounds.md) for a full-size panel. The browser storyboard simulates a wider design, including carrier targeting and projections.

## From queue to finish

- **[While you wait](docs/wiki/Queue.md)** · Compare up to four tickets, elapsed time and reported average. Inspect per-character results, scorecard coverage and remaining reputation.
- **[During a fight](docs/wiki/Nearby-Pressure.md)** · Nearby pressure follows you. Visible enemy plates and group members are shown separately when their distances cannot be compared.
- **[When the fight ends](docs/wiki/Arcade-and-Layout.md)** · Move the private K.O. independently of the map. Turn down motion, hide the mark or turn off sounds. Personal reactions never request chat.

[![Private K.O. at screen center with the tactical panel off to the side. Simulated game scene.](docs/media/alpha/Impact.jpg)](docs/wiki/Arcade-and-Layout.md)

## Explore the work

| For | Start here |
| --- | --- |
| Players | [Welcome and setup](docs/wiki/Installation.md) · [Troubleshooting](docs/wiki/Troubleshooting.md) · [Share a battleground idea](https://github.com/LML-Studio/Pingfist/discussions/21) |
| Testers | [Reproduction ledger](docs/qa.md) · [Field protocol](docs/validation.md) · [First playable milestone](https://github.com/LML-Studio/Pingfist/milestone/1) |
| Designers | [40 interface studies](https://lml-studio.github.io/Pingfist/#styles) · [Why study 26 won](design/README.md) · [Decisions](docs/decisions.md) · [Storyboard source](storyboard/README.md) |
| Contributors | [Runtime architecture](docs/wiki/Architecture.md) · [Run the checks](CONTRIBUTING.md) · [Actions](https://github.com/LML-Studio/Pingfist/actions/workflows/storyboard.yml) · [Roadmap](docs/roadmap.md) |

The developer kit uses an original, non-vocal sound. Private recordings stay outside Git. [Credits and permissions](NOTICE.md) · [Privacy and reporting](SECURITY.md) · [Change history](CHANGELOG.md)

Independent project by **LML Studio**. Unaffiliated with Blizzard Entertainment.
