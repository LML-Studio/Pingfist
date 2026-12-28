# Phone design and Forever release plan

[Run the V1 playtest checklist](https://github.com/LML-Studio/Pingfist/blob/main/docs/PLAYTEST.md) · Separate solo checks, native queue observations, consenting team tests and unresolved implementation work.

[Current milestone](https://github.com/LML-Studio/Pingfist/milestone/1) · [Regression checks](qa.md) · [Test protocol](validation.md) · [Design brief](product.md)

## Current design review

1. [Try the phone](https://lml-studio.github.io/Pingfist/phone/) on Arathi Basin. Compare **Call → INC → Blacksmith → 3** with **Map → Blacksmith → INC → 3**. Count wrong taps and duplicate messages. Cancel midway and start again at Farm.
2. [Review the decisions](https://lml-studio.github.io/Pingfist/phone/#direction). Check the four battlegrounds, carrier actions, side keys, alert dismissal, pickup estimates and streak reset. In **Match**, verify that mutual interest saves a contact and only a deliberate invitation reserves a seat.
3. [Open iPeel](https://lml-studio.github.io/Pingfist/phone/#ipeel), then try [Build plan](https://lml-studio.github.io/Pingfist/phone/#build). Review the first private milestone and fallback in the [native delivery plan](IPEEL-MIGRATION.md). Keep the alpha available while testing both routes at Blacksmith.
4. End a match at 0, 4, 5, 10 or 11 K.O.s. Test a final death, an explicit partner choice and turning the feature off. The [name archive](WORLD-NAMES.md) and private sender are still browser studies.
5. Test the Clock alerts while docked, muted and powered off. Compare embedded shortcuts with the Wuber handoff. Confirm that private K.O. texts leave team chat and party seats alone.

The [project handoff](HANDOFF.md) records the active decisions and what still needs a real client. The [phone guide](PHONE.md) covers the browser prototype. The [140 archived layouts](PLAYBOOK.md) and [original map storyboard](https://lml-studio.github.io/Pingfist/#AB) remain available for comparison. A browser choice changes no game files.

## Native baseline

[Track the phone migration](https://github.com/LML-Studio/Pingfist/issues/53) alongside the original native reviews.

**Forever alpha.12** still runs the compact map, practice calls, layout editor, queue reports, pressure and personal K.O. feedback. Log proposed changes against this baseline. Explicitly record any retired behavior, including nearby telemetry, before closing a related field check. Keep installation, review and distribution separate.

## Release candidate rule

Every missing behavior, platform limit, design revision or unverified acceptance check needs an issue with expected behavior, evidence, and a way to verify it. Link the [storyboard comparison](PARITY.md). Use the **rc-review** label and [milestone](https://github.com/LML-Studio/Pingfist/milestone/1). Review the evidence with the owner. Document a scope change in its issue before treating it as resolved. A passing mock test alone cannot close a field check.

**Zero open issues across the repository** is required before considering an RC. Run [Check RC eligibility](https://github.com/LML-Studio/Pingfist/actions/workflows/rc-review.yml) on main or run `node tools/rc-review.cjs` with the authenticated GitHub CLI. The check reads the full open issue count, including reports without a label or milestone. An incomplete response or any open issue blocks the check. It never creates a tag or publishes a build.

The [verification register](V1-REVIEW.md) maps the original reports to active reviews. Close a reproducible code defect after replaying it. Transfer any outstanding native acceptance criteria to the linked review first. A consolidated issue does not count as a native pass.

## Native checks in order of risk

1. **Protect calls.** Verify the new handling of [unreadable match phase](https://github.com/LML-Studio/Pingfist/issues/23), [stale shortcuts](https://github.com/LML-Studio/Pingfist/issues/24) and [Warsong confirmations](https://github.com/LML-Studio/Pingfist/issues/25). Replay [the early start](https://github.com/LML-Studio/Pingfist/issues/12), [stale Farm preview](https://github.com/LML-Studio/Pingfist/issues/13) and [interrupted flag confirmation](https://github.com/LML-Studio/Pingfist/issues/14). Prove one intended message per activation, recovery after a blocked send and the rolling quota with [consenting teammates](https://github.com/LML-Studio/Pingfist/issues/1).
2. **Trust the map.** Check [carrier transitions](https://github.com/LML-Studio/Pingfist/issues/2), contested sites, final scores, timers and [nearby coverage](https://github.com/LML-Studio/Pingfist/issues/3). Repeat on both factions with incomplete information.
3. **Trust the session.** Check [simultaneous queues](https://github.com/LML-Studio/Pingfist/issues/5), invitations, scorecards, missing reputation and persistence. Compare a personal finishing event with an assist and a teammate's event.
4. **Recover gracefully.** Check [the launcher and native settings](https://github.com/LML-Studio/Pingfist/issues/4), the guide, dock, reduced motion and [compact input](https://github.com/LML-Studio/Pingfist/issues/6). Test fresh and existing profiles.

## Native questions from the map design

| Candidate | Evidence needed |
| --- | --- |
| Direct carrier targeting | The phone reports a position only. Record the targeting decision in [#30](https://github.com/LML-Studio/Pingfist/issues/30) before retiring that request |
| Personal pickup clocks | Alpha.12 adds personal estimates alongside manual notes. Check actual pickups, intervals and expiry on each field before trusting a return time |
| Final score forecasts | Test the conditional Arathi and Darkspear estimates against actual rates, captures and deposits. The [reputation planner](wiki/Queue.md) is already available for testing |
| Other minimap collectors | One working launcher with saved preferences across reloads and profile changes |

## Before a public game package

Keep the strict defect suite passing, document native results on the exact candidate, review performance, rights and recovery, and obtain separate distribution approval. A source merge never publishes a game archive. [Release checklist](wiki/Release-and-Credits.md).
