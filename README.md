[![Pingfist · PvP Battlegrounds · Forever alpha](docs/media/alpha/hero.png)](https://lml-studio.github.io/Pingfist/#AB)

# Pingfist · PvP Battlegrounds

**“Farm - 12 incoming, send 2!”** Tell your team how many opponents you see and how much help you need. Teammates read a single normal chat line. Only the caller needs Pingfist.

**[Try the map in your browser](https://lml-studio.github.io/Pingfist/#AB)** · [Open the field guide](https://github.com/LML-Studio/Pingfist/wiki) · [Build a test copy](docs/wiki/Installation.md) · [Report a bug](https://github.com/LML-Studio/Pingfist/issues/new/choose)

> **WoW Forever · 0.1.0-alpha.5 · testing in progress.** Begin in **PRACTICE / NO CHAT**. The [Lua add-on](Pingfist/Pingfist.toc) can request real messages during a match. This build restores the four-view PvP report. Wait for the actual start before calling. A [missing phase](https://github.com/LML-Studio/Pingfist/issues/23) can still make the map look live too early. No public game release yet.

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

These are **offline renders** of the Lua layouts with sample data. Select a map in the [atlas](docs/wiki/Battlegrounds.md) for a full-size panel. The browser storyboard simulates a wider design, including carrier targeting and projected match scores.

## Your last twelve matches, while you wait

[![Offline Lua demo of four simultaneous queues, the selected session, recent results and the route to Exalted.](docs/media/alpha/Lobby.png)](docs/wiki/Queue.md)

Open `/pingfist stats` outside a match. Select a ticket for the clock, then a map for the chart. To try the whole panel before your first recorded match, use `/pingfist stats demo`. The example data stays separate.

[Session](docs/media/alpha/LobbySession.png) · [Personal records](docs/media/alpha/LobbyRecords.png) · [Road to Exalted](docs/media/alpha/LobbyRep.png) · [What changed since the storyboard](docs/PARITY.md)

## From queue to finish

- **[While you wait](docs/wiki/Queue.md)** · Compare up to four tickets, elapsed time and reported average. Inspect per-character results, scorecard coverage and remaining reputation.
- **[During a fight](docs/wiki/Nearby-Pressure.md)** · Nearby pressure follows you. Visible enemy plates and group members are shown separately when their distances cannot be compared.
- **[When the fight ends](docs/wiki/Arcade-and-Layout.md)** · Move the private K.O. independently of the map. Turn down motion, hide the mark or turn off sounds. Personal reactions never request chat.

[![Private K.O. at screen center with the tactical panel off to the side. Simulated game scene.](docs/media/alpha/Impact.jpg)](docs/wiki/Arcade-and-Layout.md)

## Before a release candidate

[All open issues](https://github.com/LML-Studio/Pingfist/issues?q=is%3Aissue%20is%3Aopen) count, including new reports outside the milestone. Each omission and unverified behavior needs an issue and a reviewed outcome. [Check RC eligibility](docs/roadmap.md) only after the count reaches zero.

## Explore the work

| For | Start here |
| --- | --- |
| Players | [Welcome and setup](docs/wiki/Installation.md) · [Troubleshooting](docs/wiki/Troubleshooting.md) · [Share a battleground idea](https://github.com/LML-Studio/Pingfist/discussions/21) |
| Testers | [Reproduction ledger](docs/qa.md) · [Field protocol](docs/validation.md) · [First playable milestone](https://github.com/LML-Studio/Pingfist/milestone/1) |
| Designers | [40 interface studies](https://lml-studio.github.io/Pingfist/#styles) · [Why study 26 won](design/README.md) · [Decisions](docs/decisions.md) · [Storyboard source](storyboard/README.md) |
| Contributors | [Runtime architecture](docs/wiki/Architecture.md) · [Run the checks](CONTRIBUTING.md) · [Actions](https://github.com/LML-Studio/Pingfist/actions/workflows/storyboard.yml) · [Roadmap](docs/roadmap.md) |

The developer kit uses an original, non-vocal sound. Private recordings stay outside Git. [Credits and permissions](NOTICE.md) · [Privacy and reporting](SECURITY.md) · [Change history](CHANGELOG.md)

Independent project by **LML Studio**. Unaffiliated with Blizzard Entertainment.
