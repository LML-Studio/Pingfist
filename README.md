[![Pingfist · PvP Battlegrounds. LML Studio design preview.](docs/media/pingfist.png)](https://lml-studio.github.io/Pingfist/#AB)

# Pingfist · PvP Battlegrounds

**Twelve enemies are riding toward Farm. You need two teammates.** Pingfist turns a point on the map and two independent counts into one short team message.

**[Try the interactive storyboard](https://lml-studio.github.io/Pingfist/#AB)** · [Field guide](https://github.com/LML-Studio/Pingfist/wiki) · [Roadmap](docs/roadmap.md) · [Discuss the design](https://github.com/LML-Studio/Pingfist/discussions)

> **Design preview for WoW Forever.** The browser simulates calls, targeting, timers and match data. The [local alpha](docs/LOCAL-ALPHA.md) is a separate in-game playtest. No game release has been published. Reliable combat data, especially enemy range and flag ownership, remains an open question.

## Make your first call

Open [Arathi Basin](https://lml-studio.github.io/Pingfist/#AB). Farm is already selected. The review controls are in French and the tactical messages are in English.

1. Choose **INC** on the portrait panel.
2. Pick **2** under **Renforts**. Leave the sample enemy count at **12**.
3. Press **Annoncer**. Look below the portrait for **Farm — 12 incoming, send 2!**

[![Farm picker. Two reinforcements selected, twelve enemies entered, Annoncer ready.](docs/media/farm-picker.png)](docs/media/reinforce.jpg)

**Using an estimate?** Choosing a range sends immediately in the simulation. Set reinforcements first. Press **Esc** before confirming to cancel.

[![Arathi Basin simulation with Farm selected and the two independent counts in the confirmed call](docs/media/sent.jpg)](docs/media/sent.jpg)

[Start](docs/media/farm.jpg) · [Select reinforcements](docs/media/reinforce.jpg) · [Read the result](docs/media/sent.jpg) · [Run offline](storyboard/README.md)

<details>
<summary>Watch the three states in sequence · silent loop</summary>

![Simulation from Farm at rest to choosing two reinforcements and confirming twelve incoming](docs/media/farm-call.gif)

</details>

## Beyond Farm

[Try Stables with 7 incoming and 1 reinforcement](docs/wiki/First-Call.md#try-a-different-count). Farm starts selected with a sample count of 12. A different site and count test the full input sequence. Speed and teammate comprehension still need a player trial.

### [Warsong Gulch](https://lml-studio.github.io/Pingfist/#WSG)

Report the enemy carrier or ask for an escort. **ToT** is above the tunnel.

[![Carrier gestures above the tunnel](docs/media/warsong.jpg)](docs/media/warsong.jpg)

<details>
<summary><strong>Darkspear Islands</strong> · Coordinate a capture across three crossings</summary>

[Open Darkspear Islands](https://lml-studio.github.io/Pingfist/#DS) · Take mid, hold the flag, then call for the capture.

[![Central flag actions between two bridges](docs/media/darkspear.jpg)](docs/media/darkspear.jpg)

</details>

<details>
<summary><strong>Alterac Valley</strong> · Find the southern Relief Hut</summary>

[Open Alterac Valley](https://lml-studio.github.io/Pingfist/#AV) · Select any of 21 sites by its name or symbol.

[![A narrow valley with timed objectives](docs/media/alterac.jpg)](docs/media/alterac.jpg)

</details>

<details>
<summary><strong>Between matches</strong> · Compare up to four queues</summary>

[Open the queue dashboard](https://lml-studio.github.io/Pingfist/#queue) · Compare independent clocks, recent results, records and reputation.

[![Four queue tickets and a simulated match history](docs/media/queues.jpg)](docs/media/queues.jpg)

</details>

All images show the browser prototype. Open any image for a larger view. [Map guides](docs/wiki/Battlegrounds.md) · [Queue walkthrough](docs/media/queue.mp4) · [Sound and motion demo](docs/media/arcade.mp4)

## Controls worth trying

| In the preview | Gesture | Result |
| --- | --- | --- |
| Warsong location | Left click or Enter | Report the enemy flag carrier. |
| Same location | Right click or Shift + Enter | Ask for support for your carrier. |
| Farm | INC, then Shift + a count | Ask for two reinforcements for this call only. |
| Portrait | Heal or Dispel | Preview a polite local request. |
| Portrait | K outside dialogs | Trigger a private comic reaction. |
| Action icon | Hover or focus | Read a short hint without spending a call. |

**Two messages per rolling five seconds** are shared across the maps and local requests. A third attempt shows the time left. Target buttons and portrait reactions never spend a message. [Controls, sound and accessibility](docs/wiki/Controls.md)

## Where to go next

- **Trying the preview?** [First call](docs/wiki/First-Call.md) · [Troubleshooting](docs/wiki/Troubleshooting.md) · [Share a finding](https://github.com/LML-Studio/Pingfist/issues/new/choose)
- **Reviewing a decision?** [Product brief](docs/product.md) · [Decision log](docs/decisions.md) · [Research and alternatives](docs/research.md) · [Visual and sound direction](design/README.md)
- **Contributing?** [Build and test](CONTRIBUTING.md) · [Architecture](docs/wiki/Architecture.md) · [Security and privacy](SECURITY.md) · [Open work](https://github.com/LML-Studio/Pingfist/milestones)
- **Assessing readiness?** [Forever evidence matrix](docs/validation.md) · [Release checklist](docs/wiki/Release-and-Credits.md) · [Changes](CHANGELOG.md) · [Credits and media rights](NOTICE.md)

Pingfist is an independent LML Studio project. No game files, account access or login are needed to try the storyboard.
