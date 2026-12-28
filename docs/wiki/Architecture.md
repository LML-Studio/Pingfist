# Inside the Forever alpha

[Manifest](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Pingfist.toc) · [Source](https://github.com/LML-Studio/Pingfist/tree/main/Pingfist) · [Offline tests](https://github.com/LML-Studio/Pingfist/tree/main/tests/alpha)

## Follow one click

```mermaid
flowchart TD
    Input["Click a map action"] --> Text["Check the selected point and compose the line"]
    Text --> Mode{"Practice?"}
    Mode -->|Yes| Private["Local result and practice cooldown"]
    Mode -->|No| Rules["Check match, action, quota and carrier state"]
    Rules -->|Blocked| Feedback["Local explanation"]
    Rules -->|Allowed| Channel{"Eligible destination?"}
    Channel -->|No| Feedback
    Channel -->|Yes| Attempt["One request, one live charge, no automatic retry"]
    Attempt -->|Eligible team call| Relay["Optional logged group message"]
    Relay --> Roster["Check sender, map, phase, freshness and rate"]
    Roster -->|Valid| Banner["Transient horn alert with no reply"]
```

The diagram describes the decision boundaries. A request can still be rejected by the client. The HUD and send path both check preparation. An active phase or current match-active signal is required for ordinary calls. An expired clock, an unreadable phase on entry or an ending phase cannot authorize a send. [Timing checks](https://github.com/LML-Studio/Pingfist/issues/12).

## Load order

| Module | Responsibility |
| --- | --- |
| [Language](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Language.lua), [Locales](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Locales.lua) and [ReportLocales](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/ReportLocales.lua) | Stable English keys, client fallback, font selection and measured label fitting |
| [Core](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Core.lua) | Shared controls, fonts, safe reads, settings and media playback |
| [Calls](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Calls.lua) | 48 anchors, ownership, flag observations, composition, budget and dispatch |
| [Messages](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Messages.lua) | Validated templates, drafts, character and language preferences. Only Calls can request chat. |
| [Ledger](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Ledger.lua) | Per-character outcomes, late scorecard updates, session checkpoints, record corrections and reputation projections |
| [Signals](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Signals.lua) | Queue tickets, match state, reputation, PvP rank readings and forecasts, contact sampling and personal outcomes |
| [Readings](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Readings.lua) | Local pressure breakdown and conditional score details |
| [Effects](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Effects.lua) | Local K.O., test mode, portrait reaction, placement and timing |
| [Field](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Field.lua) | Named selection, siege index, private pickup notes, briefing, layout and opt-in shortcuts |
| [Board](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Board.lua) | Tactical scene, input, picker, fold and restore |
| [Dashboard](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Dashboard.lua) | Five report views, ticket selection, mini clock, independent drag and size, isolated demo and motion |
| [Panels](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Panels.lua) | Settings, lobby, tutorial and update highlights |
| [Integration](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Integration.lua) | One minimap launcher, recovery commands and native Settings |
| [Alerts](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Alerts.lua) | Optional team channel checks, payload validation and transient alerts |
| [Main](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Main.lua) | Initialization and synchronization between surfaces |

**Persistent scope** · `PingfistWelcomeDB` stores account-wide guide state. `PingfistDB` stores character preferences, anchors, aggregate results and the last 64 detailed results for each supported map. Session checkpoints retain up to 256 rows for a confirmed UI reload. A new login starts a fresh session. Forever counters are read separately and never imported into the ledger. [Data coverage](Queue.md). Character greeting text is read for display. Temporary queues, cooldowns and recent-victim deduplication stay in memory. Inputs from restricted APIs can be absent. Use the [pressure interpretation guide](Nearby-Pressure.md).

## Browser architecture

[The phone](https://github.com/LML-Studio/Pingfist/tree/main/storyboard/phone) uses a dedicated shell. The atlas returns a location to the same call flow used by the action list. The social module owns both Match and Contacts. Theme, name and template storage are separate from the archived studies. [Build details](https://github.com/LML-Studio/Pingfist/blob/main/storyboard/README.md).

The [storyboard source](https://github.com/LML-Studio/Pingfist/tree/main/storyboard) builds a browser preview. The interaction rules are executable design examples. Every observation is simulated. No part of the preview reads a WoW client or writes to its chat.

## Original map architecture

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

For the native alpha, verify each input in the actual Forever build. If the client cannot establish an observation, preserve an unknown state or leave the action unavailable. The [decision log](https://github.com/LML-Studio/Pingfist/blob/main/docs/decisions.md) and [validation plan](Validation.md) capture the reasons and checks.
