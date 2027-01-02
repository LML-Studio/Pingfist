# What would count as proof?

For **iPeel in WoW Forever**, start with [one private minute](PLAYTEST.md#first-minute). Follow the [current checklist](PLAYTEST.md) on a clean profile and a separate upgrade. Keep the [installation and recovery guide](INSTALL.md) to hand. The reference client is Forever 1.60.1.71619. Record the build you actually use.

## Pick the right evidence

| Claim | Evidence to keep | What is still missing |
| --- | --- | --- |
| A gesture is understandable | [Storyboard](PHONE.md), route, artificial scenario, viewport and browser build | Native permissions and the actual input target |
| A handler rejects stale input | [Lua fixture](qa.md), exact revision, original failure, passing control and retest | A real field transition and client event order |
| The reviewed build is present | Archive digest, source commit and comparison with the intended installed files | Loading, real artwork, audio, latency and persistence |
| The action worked on one client | UI result and independent game evidence, such as the scoreboard, wallet or screenshot file | Other roles, builds and configurations |
| Another player received it | Their separate observation for the same action, time window and destination | Any later invitation, summon, trade or payment |

For example, the phone can show a fare, the rider can accept and a trade can still be cancelled. Record those three outcomes separately. If money or inventory is uncertain, inspect the game's own balances and items before taking another action. A useful failure report needs no purchase.

## Compare like with like

- **Package.** The earlier 804-file kit and this 830-file revision both say `1.0.0-apps.2`. Identify the clean archive by its digest and source revision. Check [personal media](INSTALL.md#keep-your-local-files) privately and separately. A successful extraction cannot establish how the game loads the files.
- **[PvP Stats](wiki/Queue.md).** Record the field, filter, result source and period. Compare the phone and tablet with the same scorecards. A career total cannot establish a missing match, a K.O. value or a current session.
- **[ClamCents](wiki/ClamCents.md#after-switching-characters).** In one account save, compare A, B and A again after login. Report whether the previous confirmed wallet remained, whether it counted in the total and whether a real zero was confirmed. Keep the amounts private.
- **[Taxi](wiki/Taxi-and-DoughDash.md#compatible-drivers).** Record which add-on managed the rider's booking, the number of visible offers and the number of tickets. Use independent observations from both sides. A listing alone proves neither receipt nor travel.

## Where to put the result

Use the existing reports for [#89 · silent login](https://github.com/LML-Studio/iPeel/issues/89), [#90 · a missing KekTok page](https://github.com/LML-Studio/iPeel/issues/90) and [#91 · the unread badge](https://github.com/LML-Studio/iPeel/issues/91). Include the case and revision in the field review. A successful request, a moving timer and a visible region in a mock each leave a different question for the player.

1. Search [existing issues](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue) for the symptom. Use [#53](https://github.com/LML-Studio/iPeel/issues/53) for native observations on a named revision. Keep unobserved cases open.
2. For a distinct reproducible defect, give the smallest safe comparison, expected and observed behavior, affected role, frequency, workaround and a check that would prove recovery. Link the affected test case. Retest against the exact correction.
3. Stop the affected scenario after unintended communication, an ambiguous transaction, a blocked action, duplicated credit, lost preferences or failed UI recovery. Keep names, real chat, account balances, logs, profile files, personal media and identifying screenshots private. Use the [private reporting route](../SECURITY.md) for sensitive issues.

Use [the observation template](#record-an-observation) for each test. For example, label a mocked missing score **simulated** and a missing native scoreboard **unobserved**. Only an explicit numeric reading can establish zero.

## Earlier compact study

The original study below uses the Pingfist prototype and compact controls. Record the route, field, selected place, party size and result with sample data. The phone's [native Call keys](wiki/Controls.md#who-hears-a-call) and separate Map app have different delivery rules. Nearby pressure belongs to compact mode. The phone does not target carriers.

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
| Rate limit | In compact practice, at seconds 0 and 3 send two calls. At 4 block a third. At 5 recover one and at 8 the other if unused. Repeat after closing and reopening. | A visible countdown replaces a zero multiplier. No hidden backlog. |
| Flags | Compare both factions, home, carried, dropped, instant exchange and unknown in combat. | Disable only the unsafe report. Distinguish no target from no carrier. |
| Combat input | Test direct clicks, keyboard, focus loss, secure target changes, escape and held keys during combat. | No manufactured click or protected action. A report never depends on successful targeting. |
| Nearby pressure | With consenting participants compare 40, 60 and 80 yards. Vary nameplates, walls, range and combat. Separate visibility, identity and measurement. | Show partial or unavailable. Zero visible enemies is not evidence of safety. Never count a hidden unit by inference. |
| Objectives and bonuses | Test transitions, interrupted captures, a personal pickup, another player's pickup, missing event and reload on each map. | Distinct timers by map and location. An expired estimate never proves availability. |
| Scoring | Compare observed ticks, ownership changes, flag scoring and final totals. | Label the stable-state assumption and suppress projections on unsupported rules. |
| Queues and results | Determine real slot count, elapsed and average semantics, invitations, duplicates, disconnects and final score availability. | Show the actual slots. Use explicit missing values and date the coverage. Omit projections without eligible samples. |
| Accessibility | Compare small and large UI scales, keyboard, contrast, reduced motion, silence, crowded combat and non-English clients. | Text, icons and focus must still convey the state. |
| Cost and privacy | Compare idle, full combat, hidden, reload and re-entry. Inspect errors and frame time on the same setup. | Stop inactive work. Avoid recording chat, identities and raw client data. |

## Three independent native entry checks

Repeat these checks on the current iPeel build with a clean profile and an upgrade.

1. **Minimap.** One original emblem, visible by default. Drag without opening. Hide and recover it with `/ipeel icon`. Preserve position and visibility across reload and reconnect. Test SMBHUD absent, installed but inactive and active. While active, check its drawer or local suppression. No iPeel button should remain on the minimap. Check both load orders and the saved preference after deactivation.
2. **Escape → Options → AddOns → iPeel.** Choose **Open iPeel**. Verify closure, reopening, focus and access when the native page hides. Preserve unsaved changes. Compare `/ipeel`, the free fallback `/ipeelui` when available and **Toggle iPeel** before and after binding a key.
3. **Escape → AddOns.** Check one icon beside the searchable colored title, clean folder name, enabled, disabled and unavailable states. Verify manifest support, contrast, icon dimensions and actual texture presence in the distributed package.

Opening, dragging and recovering the launcher must produce zero announcements. Keep the Settings, shortcut and command routes reachable even with the launcher suppressed.

## Record an observation

Use a [validation report](https://github.com/LML-Studio/iPeel/issues/new/choose) with the smallest redacted reproduction.

```text
Surface and map
Source commit, version and archive SHA-256 if applicable
Client flavor, build and language
Faction, party role and combat state
Input, UI scale and relevant add-ons
Steps and controlled comparison
Expected behavior
Observed result per participant and number of attempts
Evidence type and verdict for this scenario
Fallback used and limitation
Sanitized evidence and retest
```

Label the evidence **simulated**, **file comparison** or **observed on a named build**. Mark the scenario **passed**, **failed**, **unavailable** or **unobserved**. State what would disprove it. The [release decision](roadmap.md#release-decision) also requires the project-wide issue check, reviewed package, rights, rollback and owner approval.
