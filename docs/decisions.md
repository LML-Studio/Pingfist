# Decisions that shaped Pingfist

[Storyboard](https://lml-studio.github.io/Pingfist/) · [Evidence still needed](validation.md) · [Original design notes](../design/README.md)

## Identity

| Surface | Choice | Status |
| --- | --- | --- |
| Brand | **Pingfist** | Chosen by the project owner after the identity review |
| Display title | **Pingfist — PvP Battlegrounds** | Public working title |
| Short description | BG Callouts, Maps & Stats | Helps players find the tool by use case |
| Repository | [LML-Studio/Pingfist](https://github.com/LML-Studio/Pingfist) | Project home |
| Proposed install folder and manifest | `Pingfist` and `Pingfist.toc` | Future client work |
| Proposed command | `/pingfist` | Verify in a loaded, localized client |
| Proposed namespace, storage and keybinding | `Pingfist`, `PingfistDB`, Open Pingfist | Review naming and storage scope before implementation |
| Distribution | `pingfist` candidate slug | No listing, archive, client version or reservation |

A compact fist and signal suggest the deliberate gesture. The descriptor prevents confusion with network latency. **Send Two** lives on in the Farm example. **Contre-attaque** is the visual direction. The browser's [identity archive](https://lml-studio.github.io/Pingfist/#names) retains the 36 finalists from 116 candidates.

## Decision trail

| Question | Decision | Why |
| --- | --- | --- |
| What happens while fighting? | Manual tactical communication comes first. | A defender cannot stop to type a full sentence. A training classroom and generic match-duration predictor were set aside. Raid management is a separate product. |
| How many numbers? | Enemy strength and requested help are independent. | Twelve opponents can require two more defenders. A single incoming count leaves the team guessing. |
| Which side? | Use fixed terrain and translate “our” and “their” from the selected faction. | North and south remain stable as the player changes side. |
| Which carrier? | Use left and right click on the same place. Target separately. | A persistent mode switch was easy to forget. A wrong report can cost a return. |
| Which route? | Validate approaches and elevation before adding visual details. | A ground-level drawing hid the difference between tunnel and ledge. Paths are qualitative, never range measurements. |
| How much detail? | Keep transparent cutouts, large objective silhouettes and short icon hints. | The map has to stay usable in the corner. A painted panorama took too much attention. |
| Which visual system? | Build the panel around the portrait, angled actions and the input result from study 26. | Recoloring an existing map did not change how it read. A new composition worked better. |
| What does the gauge mean? | Nearby pressure follows the player. Remaining messages have their own counter. | Clicking a remote base does not give vision there. Incomplete range evidence must be visible. |
| Who hears each request? | Team calls, local Say requests and private reactions have separate destinations. | Heal and Dispel are personal. KO reactions never message a team. |
| What gets automated? | Timers can expire and panels can dismiss. Sending always requires player action. | A simulated queue invitation never accepts a match. A blocked call never retries later. |
| What about waiting? | Data to review while queued, with independent clocks for up to four simulated slots. | Players asked to compare results, records and reputation. An average cannot promise an invitation. |

## Boundaries for the first build

- Keep the browser's broad design available for review even if the first playable scope is smaller.
- Preserve missing, partial and stale observations as distinct states. Never reveal hidden positions or infer complete enemy counts from a few nameplates.
- Make sound, intensity and animation adjustable. Preserve the message, focus indication and recovery action when all effects are off.
- A standalone identity includes its own typography, emblem and controls. SMBHUD is optional. The [native surface checks](validation.md) preserve the player's minimap preference.
- The product name is settled. Slug availability, native support, permissions, rights and release scope remain open.
