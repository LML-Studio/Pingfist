# First native QA pass · 0.1.0-alpha.3

**Scope** — [Eight Lua modules at the first personalized build](https://github.com/LML-Studio/Pingfist/tree/1711592f4d5fa42cbe26b14f5218bd061cc1ae22/Pingfist). The reference client for field checks is WoW Forever 1.60.1.71619, interface 16001. The results below come from offline tests. No player performance or message delivery has been measured.

## How to read the checks

| Layer | What the check establishes | What it cannot establish |
| --- | --- | --- |
| [Lua smoke suite](../tests/alpha/run.lua) | The TOC loads in order against synthetic frames. Four maps, channel selection, separate budgets, layout recovery, queue samples, range guards and personal effects run through their ordinary paths. | Whether a live client exposes a particular unit, callback or channel. |
| [Browser checks](../tests/storyboard.cjs) | File and HTTP builds, simulated gestures and rendering of the design. | Native combat behavior or timing. |
| [Developer kit](../tools/kit.py) | One root, 45 committed runtime files and one public non-vocal cue. Each extracted byte matches its declared input. | Audio routing on a player's system or distribution approval. |
| [Field validation](validation.md) | A repeatable protocol with an actual build, faction and scenario. | Pending until someone reports a real run. |

## Eight reproducible defects

Three reviews exercised field controls, match signals and integration. Two reviewers independently reproduced the first problem. It appears once below. Each ticket includes the setup, observed result, expected behavior, code references and a temporary workaround.

| Priority | Ticket and trigger | Until resolved |
| --- | --- | --- |
| High | [#12 · Timer expires during preparation](https://github.com/LML-Studio/Pingfist/issues/12) | Wait for the match to actually start. A deliberate normal click can reach the chat API too early. |
| Medium | [#13 · Ownership changes with INC open](https://github.com/LML-Studio/Pingfist/issues/13) | Cancel and rebuild the call. |
| Medium | [#14 · Unrelated Warsong system text](https://github.com/LML-Studio/Pingfist/issues/14) | Recheck the carrier before confirming. |
| Medium | [#15 · Last score update arrives at completion](https://github.com/LML-Studio/Pingfist/issues/15) | Use the native final scoreboard. |
| Medium | [#16 · Another queue survives a declined invite](https://github.com/LML-Studio/Pingfist/issues/16) | Open **VIEW STATS** manually. |
| Medium | [#17 · Settings remain open as combat ends](https://github.com/LML-Studio/Pingfist/issues/17) | Reopen `/pingfist guide` at a quiet moment. |
| Low | [#18 · Practice entered from edit mode](https://github.com/LML-Studio/Pingfist/issues/18) | Lock the layout first. |
| Low | [#19 · Voice option with missing media](https://github.com/LML-Studio/Pingfist/issues/19) | The developer kit supplies an effect only. The current voice label can be misleading. |

## Repeat the pass

Use Lua 5.1 from the root. All chat calls terminate in memory.

```sh
lua5.1 tests/alpha/run.lua
lua5.1 tests/alpha/run.lua --audit
lua5.1 tests/alpha/run.lua --regressions
```

The first command tests ordinary behavior. The second lists the open observations in the Actions job summary. Only named assertions mapped to the tickets above are allowed to stay open there. Setup errors and new failures stop the job. **The third command is strict. All eight cases fail on the first revision.** A green smoke check cannot clear this release gate. Run it again after fixes and move resolved cases into mandatory coverage. See [match](../tests/alpha/regressions.lua), [field](../tests/alpha/field.lua) and [integration](../tests/alpha/surfaces.lua) fixtures.

## Next evidence

1. Clear the preparation guard first, including blocked calls, an actual start and missing phase data.
2. Repeat on a quiet test profile, then with a consenting group. Begin with [practice](wiki/First-Call.md).
3. Link the tested commit, exact client build, locale, map, faction, combat state and anonymized result. Leave unresolved issues open until the relevant evidence is attached. [Field milestone](https://github.com/LML-Studio/Pingfist/milestone/1) · [Report a finding](https://github.com/LML-Studio/Pingfist/issues/new/choose).
