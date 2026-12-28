# Review checklist

[Run the V1 playtest checklist](https://github.com/LML-Studio/Pingfist/blob/main/docs/PLAYTEST.md) · Separate solo checks, native queue observations, consenting team tests and unresolved implementation work.

**Source alpha** · Begin with [the private exercise](First-Call.md). Consult the [thirteen regression checks](https://github.com/LML-Studio/Pingfist/blob/main/docs/qa.md) before testing. Start with layout locked. A live call may request a real message. For delivery checks, use a consenting test group.

[Current review register](https://github.com/LML-Studio/Pingfist/blob/main/docs/V1-REVIEW.md) · Attach evidence to the linked open review. A reproduced failure deserves its own report. Global issue count and field evidence remain separate requirements.

## Phone rehearsal

[Run both call paths](Storyboard.md). Include a cancellation, a custom template and a group at capacity. Capture only artificial data. Keep [native migration](https://github.com/LML-Studio/Pingfist/issues/53) separate.

## Archived map rehearsal

Start with a fresh [storyboard](https://lml-studio.github.io/Pingfist/#AB). Use both the workspace and corner views. Repeat faction-dependent cases on Alliance and Horde. Keep the browser result separate from a WoW test.

### Five repeatable scenarios in the browser

| Scenario | Exercise | Pass condition |
| --- | --- | --- |
| Farm under pressure | Choose four reinforcements. Hold Shift, move focus among ranges, then release Shift. Confirm the exact count with Shift held. | Preview returns to four on release. Final confirmation requests two and reports twelve enemies. |
| Carrier ambiguity | Compare **Tunnel** with **ToT**. Change faction without rotating the map. Set one flag to unknown. | Inside and above remain distinct. Relative wording switches. Only the unknown carrier loses its report. |
| Timing the middle | Try Hold, Take mid and Cap now within five seconds. Wait until one slot returns. | The third attempt is blocked. No delayed call fires. A fresh click works when a slot is available. |
| Valley in miniature | Pick Frostwolf Relief Hut by name and then on the terrain. Try a different site before committing. | Both access paths select the same location. Selection alone spends no call. The next action names the final site. |
| Four queues | Join at different times. Filter statistics to another map. Simulate an invitation. | Only the active ticket disappears. The remaining clocks keep their individual start times. |

Also try the compact panel with sound muted and motion reduced. Check that short hints remain readable, controls are reachable by keyboard, and the result is clear without an animation.

## Record the evidence

For each case, record revision, environment, preconditions, input, expected output, actual output and a repeatable way to verify any fix. For browser reports include viewport and zoom. Share only sanitized evidence.

## Questions for the first Forever test

1. Which channels are available to each role in combat? Confirm one permitted route per gesture, including instance chat when the sender lacks warning permission and no retries after a rejected request. Keep Heal and Dispel local.
2. Can the client reliably identify each carrier through pickup, drop, return and immediate pickup by a new player? Check targeting separately.
3. Which nearby units can be identified and measured in combat? Record missing or restricted observations before considering a pressure estimate.
4. Which timers, score changes, queue data and match results can be observed reliably? Verify each battleground independently, including draws and missing data.
5. Can the player reopen the panel after hiding it, reloading and changing UI scale? Test both native menus, the launcher with SMBHUD active and inactive, command access and keybinding separately.

For native results also include the exact client build, add-on revision and combat state. A browser pass cannot answer these questions. See the [repository validation plan](https://github.com/LML-Studio/Pingfist/blob/main/docs/validation.md).
