> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](HANDOFF.md) for current behavior.

# What would count as proof?

For the [phone prototype](PHONE.md), record the route, field, selected place, party size and result using sample data. Keep this evidence separate from the following field protocol.

[Run the V1 playtest checklist](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md) · Separate solo checks, native queue observations, consenting team tests and unresolved implementation work.

The storyboard lets reviewers test intent, timing and legibility. No browser test establishes what a WoW Forever client exposes. **The rows below are open native questions.** Record build and revision for every observation. A test on another client is a lead.

## Can a teammate act on the call?

**Proposed player study · no measured advantage yet.** The guided Farm example starts with the right location and count. Use it for training only. Start each measured run from Farm with two charges. Give the sender a new allied site, a different enemy count and a different request for help. Keep the listener out of view of the controls.

1. Use Stables, seven incoming and one reinforcement as a calibration trial. Compare typing a line manually in a local text field with choosing the site and entering both numbers in the browser. Test both orders across pairs, then vary the values. Never send test traffic to a live group.
2. Start the clock when the situation appears. Stop at the final message. Count actions, corrections and unintended confirmations. Ask the listener to restate the site, enemy count and requested help after seeing the line once.
3. Keep the prompt, actual message and listener response separate. Score input errors against the prompt and interpretation errors against the message. If seven becomes eight and the listener repeats eight, count only an input error. If seven is sent correctly but the listener hears eight, count only an interpretation error. Record full agreement with the original request separately. Review every wrong site or side before accepting a faster gesture. Report the slower or less accurate cases too.

| Method | Trials | Median time | Actions | Input errors | Interpretation errors | Full agreement |
| --- | --- | --- | --- | --- | --- | --- |
| Typed locally | Pending | - | - | - | - | - | - |
| Pingfist preview | Pending | - | - | - | - | - | - |

## Evidence matrix

| Surface | Smallest useful trial | Required fallback |
| --- | --- | --- |
| Team messages | A consenting team sees Farm exactly once. Repeat as leader and member, with and without markers. | Pick one allowed route before sending. Block when uncertain. No automatic retries. |
| Rate limit | At seconds 0 and 3 send two calls. At 4 block a third. At 5 recover one and at 8 the other if unused. Repeat after closing and reopening. | A visible countdown replaces a zero multiplier. No hidden backlog. |
| Flags | Compare both factions, home, carried, dropped, instant exchange and unknown in combat. | Disable only the unsafe report. Distinguish no target from no carrier. |
| Combat input | Test direct clicks, keyboard, focus loss, secure target changes, escape and held keys during combat. | No manufactured click or protected action. A report never depends on successful targeting. |
| Nearby pressure | With consenting participants compare 40, 60 and 80 yards. Vary nameplates, walls, range and combat. Separate visibility, identity and measurement. | Show partial or unavailable. Zero visible enemies is not evidence of safety. Never count a hidden unit by inference. |
| Objectives and bonuses | Test transitions, interrupted captures, a personal pickup, another player's pickup, missing event and reload on each map. | Distinct timers by map and location. An expired estimate never proves availability. |
| Scoring | Compare observed ticks, ownership changes, flag scoring and final totals. | Label the stable-state assumption and suppress projections on unsupported rules. |
| Queues and results | Determine real slot count, elapsed and average semantics, invitations, duplicates, disconnects and final score availability. | Show the actual slots. Use explicit missing values and date the coverage. Omit projections without eligible samples. |
| Accessibility | Compare small and large UI scales, keyboard, contrast, reduced motion, silence, crowded combat and non-English clients. | Text, icons and focus must still convey the state. |
| Cost and privacy | Compare idle, full combat, hidden, reload and re-entry. Inspect errors and frame time on the same setup. | Stop inactive work. Avoid recording chat, identities and raw client data. |

## Three independent native entry checks

1. **Minimap.** One original emblem, visible by default. Drag without opening. Hide and recover it. Preserve position and visibility across reload and reconnect. Test SMBHUD absent, installed but inactive and active. While active, respect an effective central policy or suppress only Pingfist's launcher. Resume the saved preference afterward.
2. **Escape → Settings → AddOns.** A lightweight native entry opens the custom panel above the game UI. Verify closure, reopening, focus and access when the native page hides. Preserve unsaved changes. Confirm the same result through the proposed command and an optional keybinding with no imposed default.
3. **Escape → AddOns.** Check one icon beside the searchable colored title, clean folder name, enabled, disabled and unavailable states. Verify manifest support, contrast, icon dimensions and actual texture presence in the distributed package.

Opening, dragging and recovering the launcher must produce zero announcements. Keep the Settings, shortcut and command routes reachable even with the launcher suppressed.

## Record an observation

Use a [validation report](https://github.com/LML-Studio/iPeel/issues/new/choose) with the smallest redacted reproduction.

```text
Surface and map
Revision or exact candidate
Client flavor, build and language
Faction, party role and combat state
Input, UI scale and relevant add-ons
Steps and controlled comparison
Expected behavior
Observed result and number of attempts
Fallback used and limitation
Sanitized evidence and retest
```

Classify each claim as **simulated**, **observed on a named build**, **unavailable**, or **pending**. State what would disprove it. Keep the actual acceptance decision separate from a browser check, a useful first run or a review score.
