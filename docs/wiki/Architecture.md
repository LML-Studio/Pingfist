# How the storyboard works

The [storyboard source](https://github.com/LML-Studio/Pingfist/tree/main/storyboard) builds a browser preview. The interaction rules are executable design examples. Every observation is simulated. No part of the preview reads a WoW client or writes to its chat.

## Where to look

| Module in `storyboard/src` | Responsibility |
| --- | --- |
| `arena.js` | Geography, input, availability, message formatting, call limits and confirmation |
| `tips.js` | Mouse and keyboard hints, placement and dismissal |
| `queue.js` | Independent queue clocks, synthetic profiles, records and reputation estimates |
| `arcade.js` | Sound mixing, portrait reactions and motion settings |
| `tools.js` and `names.js` | Scenario and settings panels, design studies, review notes and exports |

## A call from input to confirmation

| Stage | Example | Boundary |
| --- | --- | --- |
| Select context | Choose Alliance, Arathi Basin and Farm. | Selection of an objective alone is silent. A direct action on that objective is separate. |
| Resolve intent | Open INC, select two reinforcements and use the sample count of twelve. | Hover and focus show previews. Esc abandons the pending request. |
| Check availability | Inspect ownership, flag state or input bounds as appropriate. | Unsupported actions are unavailable. Each carrier has its own state. |
| Commit | Confirm the chosen count or use a direct action. | Check the shared allowance and simulated channel. A refusal spends no slot and never queues a retry. |
| Confirm | Show the message and its route. | Record the accepted timestamp. An accepted carrier report updates only that carrier's last sighting. |

Two accepted calls can coexist in a rolling five-second window across all four maps, including personal requests. For example, calls at 0 and 3 seconds leave the next slot available at 5 seconds and the other at 8 seconds. Targeting and KO reactions bypass messaging entirely.

## Separate what changes independently

- **Location and team.** The geography stays fixed. Faction determines relative wording. Changing faction clears both carrier sightings and resets simulated queues.
- **Reporting and targeting.** A carried flag may permit a position report even when the target is unavailable. Home, dropped and unknown states clear that carrier's sighting. The other carrier remains independent.
- **Player and objective.** The pressure gauge tracks the simulated local sample. A distant objective changes the call text only. Incomplete data must stay distinguishable from zero enemies.
- **Queue and analysis.** Each battleground ticket has a join timestamp. The active ticket controls the simulated invitation and minimized clock. The chart filter controls the sample. Removing a ticket leaves match history intact.
- **Feedback and evidence.** A KO bubble, impact or sound is a local effect. Rehearsing a KO never creates a match record or a tactical message.

## Data lifetime

| Scope | Examples |
| --- | --- |
| Page session | Active queues, sample match history, flag observations, cooldowns, selected scenario |
| Browser preferences | Panel position, launcher choice, size, opacity, sound and motion preferences where storage is available |
| Exportable review | Notes, votes, opening lines and selected design elements |

For a future client implementation, verify each input in the actual Forever build. If the client cannot establish an observation, preserve an unknown state or leave the action unavailable. The [decision log](https://github.com/LML-Studio/Pingfist/blob/main/docs/decisions.md) and [validation plan](Validation.md) capture the reasons and checks.
