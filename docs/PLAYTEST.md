# Pingfist V1 playtest card

**Forever only. Start in a safe spot.** Tick a line in your own test notes after seeing the expected result on the identified build. Use **blocked** if the signal, a second player, an account, or the implementation is missing. The [live queue of issues](https://github.com/LML-Studio/Pingfist/issues?q=is%3Aopen%20is%3Aissue) takes precedence over this checklist. A check in a browser or a green build cannot replace a player observation.

**Record once per run** · Add-on version and source revision, Forever build, client language, chosen Pingfist language, resolution, UI scale, faction, map and addons affecting the UI. Record each scenario as **pass**, **fail** or **blocked**, with the exact input, observed screen or channel, expected outcome and an anonymized crop if useful. Keep names, logs, voice recordings and saved profiles private.

## 1. Solo, outside combat and queues

These checks need no teammates. Use `/pingfistui` if another addon owns `/pingfist`. The [control guide](wiki/Controls.md) and [report guide](wiki/Queue.md) show the expected controls.

- [ ] [Launcher and recovery](https://github.com/LML-Studio/Pingfist/issues/4) · Start Forever after installing the new files. Look for one icon and a legible title in AddOns. Try the minimap fist, Options > AddOns and a temporary Toggle Pingfist binding. Repeat with the available collector, EllesmereUI, ElvUI and active SMBHUD separately. Expect no duplicate, a parked or collected icon with SMBHUD and restored preferences afterwards.
- [ ] [Welcome](https://github.com/LML-Studio/Pingfist/issues/17) · On a fresh profile, check the active character and three highlights. Interrupt with combat, keep Settings open on exit, then dismiss Settings. The pending welcome returns once. Opt out, reload and check the same version stays quiet. On an upgrade check the shorter card. Use `/pingfist guide` and `/pingfist news` to reopen.
- [ ] [Edge controls](https://github.com/LML-Studio/Pingfist/issues/41) · In `/pingfist test AB`, unlock and move left. Lock. The right-side arrow points left. Fold, drag the tab vertically, push it past both ends and try to pull it inward. It stays on the left. Releasing after a drag does not restore the HUD. Click to restore its former position. Repeat on the right with the arrow on the left. Check persistence after reload, UI scaling and resolution changes. The red X hides the panel. The binding or slash command restores it. Reset restores placement.
- [ ] [Report sizing](https://github.com/LML-Studio/Pingfist/issues/41) · Open `/pingfist stats demo`. Leave the map locked. Unlock the report, drag its portrait header, scroll there and pull the bottom-right grip diagonally. The opposite corner stays put and the report stays on screen. Release outside. Lock, try dragging and scrolling, minimize and restore, then reload. Check the saved size and position with `/pingfist stats`. Repeat with the HUD unlocked and report locked.
- [ ] [Practice recovery](https://github.com/LML-Studio/Pingfist/issues/18) · Unlock, try the practice entries in Settings and verify the layout locks before a call. On the map, unlock again. The header explains layout editing and call buttons do not send.
- [ ] [Message editor](https://github.com/LML-Studio/Pingfist/issues/42) · Use Settings > Customize messages or `/pingfist messages`. Try all five categories, both teams' openings and both portrait requests. Edit **Incoming + help**. Try `{site}: send {support} for {count} incoming!` in the field. Preview, change row, return and save. Try Enter, Revert, Reset then Save. Test missing, duplicate and unknown tokens, text too long after expansion and a leading slash command. Invalid edits must never replace a working template.
- [ ] [Private first call](https://github.com/LML-Studio/Pingfist/issues/1) · Verify **PRACTICE / NO CHAT** before clicking. Select Farm, INC, SEND 2, type 12, then CALL EXACT. Check the result against the saved text. Repeat on Stables. No requested chat. A third attempt inside five seconds must wait. Reload and verify saved edits survive while uncommitted work does not. Change characters and check isolation. Closing a rehearsal can return you to a live map.
- [ ] [Compact input](https://github.com/LML-Studio/Pingfist/issues/6) · At small, normal and large scale, on each of AB, WSG, DS and AV, hover every icon and try adjacent shortcuts. Check for correct owner and location, clipped text, accidental clicks, cursor feedback, typed input, Shift and Escape. Verify **Mine / Enemy / Select**, **Farm / Allied / Select** and **Fight**. Compare keyboard support with [remaining controls](https://github.com/LML-Studio/Pingfist/issues/36).
- [ ] [Personal feedback](https://github.com/LML-Studio/Pingfist/issues/19) · While locked, try `/pingfist ko` with sound on, muted and sound unavailable. Compare 3, 4 and 5 seconds, Off, reduced motion, bubble, repositioning and reset. No chat or real statistics. Distinguish the public short effect from any locally supplied recording. Check [streaks](https://github.com/LML-Studio/Pingfist/issues/27), [audio](https://github.com/LML-Studio/Pingfist/issues/37) and [effects](https://github.com/LML-Studio/Pingfist/issues/38) below.

### Language and font review

[Language ticket](https://github.com/LML-Studio/Pingfist/issues/43) · Select **Language** at the bottom of Settings. Choose a language, then use `/reload` outside combat. Return to Automatic afterwards. The game language and the chosen interface language can differ. Verify a saved message stays in its original language slot. Repeat on the corresponding native client when available. An unavailable font or an untranslated game event needs its own observation.

| UI language | Menu, guide and long names | Four maps and four clocks | Editor and chat vocabulary | Native font and event text |
| --- | --- | --- | --- | --- |
| English | [ ] | [ ] | [ ] | [ ] |
| French | [ ] | [ ] | [ ] | [ ] |
| Spanish, including Mexican client mapping | [ ] | [ ] | [ ] | [ ] |
| Russian | [ ] | [ ] | [ ] | [ ] |
| German | [ ] | [ ] | [ ] | [ ] |
| Simplified Chinese | [ ] | [ ] | [ ] | [ ] |
| Korean | [ ] | [ ] | [ ] | [ ] |

## 2. Queue and recorded results

- [ ] [Report parity](https://github.com/LML-Studio/Pingfist/issues/39) · In demo, inspect Overview, Session, Records and Reputations. Toggle factions through available characters, select a ticket independently of a map, inspect the last 12, pin a result, change graph metric and page through the log. Add a sample result, try an invalid value, cancel, then verify closing the demo leaves local totals unchanged. Compare zero deaths, draws, empty history, missing honor, measured zero gain and Exalted.
- [ ] [Queues](https://github.com/LML-Studio/Pingfist/issues/5) · Join normally. Compare the selected clock and reported average with Blizzard's UI. If possible repeat with two to four waits and a suspended slot. Changing the chart must not change the chosen ticket. The real UI never joins or leaves a queue.
- [ ] [Invitation handoff](https://github.com/LML-Studio/Pingfist/issues/16) · Observe an invitation with another queue active. When the invitation expires or is declined in normal play the remaining queue comes back, unless manually dismissed. Accepting should keep it hidden during transfer. Record how many slots the client actually exposes.
- [ ] [Final result](https://github.com/LML-Studio/Pingfist/issues/15) · Compare the last live score with the final scoreboard and recorded outcome. Inspect kills, deaths, honor, reputation, duration, totals and the next session. A delayed correction should count once. Repeat after reload and with a late join. Missing values stay unknown.

## 3. In a real battleground

Use only true, helpful messages with consenting teammates. Never use live chat to stress-test a quota. Observe unexpected state privately and stop if channel or timing looks wrong.

- [ ] [Start](https://github.com/LML-Studio/Pingfist/issues/12) · Compare warmup with the real gate. Look for a stale elapsed timer. Never send an ordinary message before the actual opening. Document unreadable phases or a late end under [phase ambiguity](https://github.com/LML-Studio/Pingfist/issues/23).
- [ ] [Delivery](https://github.com/LML-Studio/Pingfist/issues/1) · With an eligible group, verify one intentional action requests one matching line and the intended channel. Include the [saved template](https://github.com/LML-Studio/Pingfist/issues/42), instance leadership, local Say for Heal or Dispel, no automatic retry and correct charge recovery. Compare rejected requests against [stale feedback](https://github.com/LML-Studio/Pingfist/issues/26).
- [ ] [Farm](https://github.com/LML-Studio/Pingfist/issues/13) · Leave the private count picker open across a control change. The old draft must stop. Recheck available actions after the point changes. Document other stale shortcuts under [input changes](https://github.com/LML-Studio/Pingfist/issues/24).
- [ ] [Warsong](https://github.com/LML-Studio/Pingfist/issues/2) · On both factions compare left and right reports, Tunnel versus ToT and known flag states. Observe pickup, drop, return, transfer and reload. Check that unrelated system text does not cancel a valid confirmation [between clicks](https://github.com/LML-Studio/Pingfist/issues/14). Record stale prompts [after expiry](https://github.com/LML-Studio/Pingfist/issues/25). Do not invent a location to test chat.
- [ ] [Pressure](https://github.com/LML-Studio/Pingfist/issues/3) · Compare the gauge with enemy plates on and off, friendly plates off, another group member at the range boundary, then in combat. Use `/pingfist range`. Unknown coverage must stay distinct from a measured zero. Review [critical feedback](https://github.com/LML-Studio/Pingfist/issues/35).
- [ ] [Personal K.O.](https://github.com/LML-Studio/Pingfist/issues/38) · Distinguish your own finishing event from an assist, teammate event and duplicate. Record behavior during an interrupting call, fast streak, muted sounds and folded or hidden HUD. Compare [chain continuity](https://github.com/LML-Studio/Pingfist/issues/27) and [cue priority](https://github.com/LML-Studio/Pingfist/issues/37).

## 4. Work still needing a fix, evidence or a product decision

Do not sign off missing behavior through a successful demo. The linked issues own each remaining decision. Repeat each relevant check after the changes land.

| Area | Required before acceptance |
| --- | --- |
| Calls | [Phase uncertainty](https://github.com/LML-Studio/Pingfist/issues/23), [stale INC](https://github.com/LML-Studio/Pingfist/issues/24), [confirmation expiry](https://github.com/LML-Studio/Pingfist/issues/25), [charge recovery](https://github.com/LML-Studio/Pingfist/issues/26) and [streak continuity](https://github.com/LML-Studio/Pingfist/issues/27) need regression and field evidence. |
| Opening | [Opening control](https://github.com/LML-Studio/Pingfist/issues/28) now has eight editable faction/map templates. Preparation timing and live availability still need review. |
| Warsong | [Two independent sightings and direction](https://github.com/LML-Studio/Pingfist/issues/29) and [safe carrier targeting](https://github.com/LML-Studio/Pingfist/issues/30) require evidence or a documented scope decision. |
| Map controls | Review [objective list and ownership](https://github.com/LML-Studio/Pingfist/issues/31), [per-map counts](https://github.com/LML-Studio/Pingfist/issues/32), [pickup timers](https://github.com/LML-Studio/Pingfist/issues/33), [score projections](https://github.com/LML-Studio/Pingfist/issues/34) and [pressure](https://github.com/LML-Studio/Pingfist/issues/35). Generic ranges are not proof of map-specific behavior. |
| Usability | Review [keyboard, hover and layout parity](https://github.com/LML-Studio/Pingfist/issues/36), [audio mixing](https://github.com/LML-Studio/Pingfist/issues/37), [portrait and effects](https://github.com/LML-Studio/Pingfist/issues/38), [statistics](https://github.com/LML-Studio/Pingfist/issues/39), [edge behavior](https://github.com/LML-Studio/Pingfist/issues/41), [edited messages](https://github.com/LML-Studio/Pingfist/issues/42) and [languages](https://github.com/LML-Studio/Pingfist/issues/43). |
| Distribution | [Build and recovery](https://github.com/LML-Studio/Pingfist/issues/40) needs a clean test install, frame-time and memory checks during play and idle, rights review, media inventory and a reversible upgrade. Never publish private audio or saved data. |

**Release rule** · Recheck all open issues, including new ones outside the milestone. Resolve or explicitly review the scope of each one. Run the [eligibility check](roadmap.md) on the intended commit. Only consider a candidate at zero open issues with native evidence. No automatic public release.
