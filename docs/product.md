# Pingfist · Product brief

A solo defender in a pickup team has a few seconds to ask for help. Their teammates should understand the request even if they have never heard of Pingfist. The first design test is **Farm — 12 incoming, send 2!** The second is a carrier moving from a tunnel to the ledge above it.

[Open the four maps](https://lml-studio.github.io/Pingfist/) · [Interactions by map](wiki/Battlegrounds.md) · [Decision history](decisions.md)

## Product goals and player decisions

This brief describes the intended experience. The [native alpha guide](LOCAL-ALPHA.md) and [offline findings](qa.md) define current coverage.

**Tell the team what you observed.** Choose a remote objective without moving there. Keep enemy strength independent of reinforcements requested. The receiver needs no extension or secondary protocol. Aim for a message short enough to read while moving.

**Make the safe action obvious.** Hover explains, focus reveals keyboard gestures, and a deliberate activation commits. An invalid carrier state or an exhausted message budget blocks the call. A stale count must never attach itself to the next base.

**Let the terrain do the work.** In the compact view, distinguish the held base, the current destination and an unknown bonus even without color. Date observations. Mark an estimate as conditional. Keep the portrait available for personal actions.

## Walk through a match

| Phase | Player decision | Behavior to preserve |
| --- | --- | --- |
| Queue | Which map or result do I want to review? | Independent queue tickets, one history filter, separate elapsed time and average. |
| Preparation | Do we send an opening plan? | Editable faction-aware text, one deliberate action, automatic dismissal at the start. |
| Fighting | Where is pressure building? | Manual calls, per-site controls and a separate, explicitly nearby pressure estimate. |
| Recovery | How long until I can call again? | Per-message expiry, remaining time, no deferred retry. |
| Review | What changed this session? | Dated samples, match count and clear distinctions between personal finishes, honorable kills and deaths. |

### Tactical vocabulary

- **Controlled** gives incoming, help and clear. **Contested** adds attack. **Enemy-held** prioritizes attack. A currently unknown state must not be invented.
- Arathi's fast choices are **1–2**, **3–5**, **5–10** and **10+**. The player chooses which band to announce at shared endpoints. An exact value remains available. Shift temporarily asks for two.
- Warsong has two independent reports and two separate targeting controls. The same location supports either carrier. A missing target and an absent flag are different conditions.
- At Darkspear, “Hold” means delay scoring until the team controls midfield. “Cap now” and “Take mid” have visibly different symbols.
- In Alterac, site selection and timing matter more than a projected score. A commander is distinct from a tower, mine or graveyard.

### Feedback budget

Keep the baseline quiet. A tactical request takes priority over a celebration. Turning off effects must leave a legible confirmation. A KO bubble never enters team chat. Heal and Dispel are separate portrait controls with a local **Say** preview. A speech bubble is subject to the recipient's preferences.

## Open questions

The [queue guide](wiki/Queue.md) explains the numbers. The [validation matrix](validation.md) covers data availability, channel choice, targeting restrictions and the three native entry surfaces. The [initial milestone](roadmap.md) proposes a deliberately small test. Additional features can wait for evidence without delaying the first useful call.
