> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](HANDOFF.md) for current behavior.

# Pingfist for Forever · 0.1.0-alpha.12

This guide covers the compact Lua alpha. The [interactive phone](PHONE.md) runs independently in a browser and has no effect on installed files.

Test target on Forever 1.60.1.71619, Interface 16001. The [browser storyboard](../storyboard/README.md) remains a simulation. The game build can request real chat messages on deliberate clicks. No chat action occurs on login, opening a panel, joining a queue, entering a battleground or scoring a K.O.

## New controls

- The index opens on demand. During preparation, left-click the plan to request chat or right-click to edit. Click the map title for a private selection.
- At Darkspear, check the local objective and the flag first. **Take Mid** can send immediately. Blue represents Alliance and red represents Horde regardless of your side. Only a verified friendly carrier unlocks **Hold** and **Cap Now**.
- Personal pickup clocks estimate the next spawn. Compare the player's live tally with the private `/pingfist coverage` readout and the final report. See [the field checks](PLAYTEST.md).
- [Eighty layout studies](PLAYBOOK.md) run in a browser. They do not install into your game.

From alpha.10, use `/reload` outside combat. Compare **Overview → Forever** with your character's Statistics tab and **PvP Rank** with the game's rank panel. **Pingfist** shows the local log. Missing values appear as N/A. Draws count as losses. A tilde marks provisional point estimates. See the [report guide](wiki/Queue.md) before comparing reputation, honor and rank points.

For older installations, restart after adding new files. If the new alert test or edge artwork is missing, restart Forever to load the new module and textures. Use the locked practice board to check that the portrait repeats your call in a private bubble. The multiplier in the upper right counts personal K.O.s for this match. The call limiter still shows a countdown after a blocked attempt. In practice, run `/pingfist ko` ten times to see the higher tiers without changing live statistics.

[Full field checklist](PLAYTEST.md) · [Map controls](wiki/Arcade-and-Layout.md) · [Call editor](wiki/Controls.md) · [Report sizing](wiki/Queue.md)

The default language follows the client where supported. This guide uses the English defaults. Choose a language in Settings and use `/reload` outside combat. Restart the client after adding the new modules, bindings and media. Check the version under the Pingfist heading.

## First sign-in and updates

The portrait greets the current character by name on the first quiet sign-in and on each new release. The name stays in the greeting and is never saved. If unavailable, the portrait calls you Champ. The first visit includes a short tutorial and three highlights. **TRY A CALL** opens practice without sending anything. Keep **Don't show again for this version** checked to dismiss the card across characters. A different version shows the three new lines only. Uncheck it before closing to bring the card back on the next sign-in. Combat, a match, an invitation and queues have priority. Reopen the tutorial with `/pingfist guide` and the release card with `/pingfist news`.

## First minute

1. Check **Esc → AddOns** for the fist emblem and the searchable pink, purple and blue title. Enable Pingfist. Use **Esc → Options → AddOns → Pingfist** to open its own controls. You can also assign **Toggle Pingfist** under Key Bindings.
2. Use `/pingfist test AB`. Confirm **PRACTICE / NO CHAT**. At Farm choose **INC**, set **SEND** to 2 and **EXACT** to 12, then **CALL EXACT**. With the English default, expect “Farm - 12 incoming, send 2!” in the panel. Enter alone leaves the number field. Shift held when confirming requests two reinforcements. Practice has its own rolling two-in-five-second budget.
3. Lock the panel and enter `/pingfist ko`. Look at the center of the screen for three seconds and listen on the game's SFX channel. Try `/pingfist config` for motion, K.O. sound, portrait bubble and 3/4/5 s or Off. Turning off the central mark leaves separate sound and bubble preferences intact.
4. Unlock in Settings or `/pingfist unlock`. Drag the HUD, settings header and persistent K.O. separately. The report has its own padlock. Scroll over their handles to resize. `/pingfist lock` saves and dismisses the mark. Click the handle to fold the panel to the closest side. The chevrons face inward in both states. Click the fist tab to reopen. Check positions after a reload and login.
5. `/pingfist reset` restores position, size and lock. `/pingfist icon` toggles the launcher. If the primary command is taken, look for `/pingfistui` or use the native Options page. The launcher toggles the panel on left click and opens preferences on right click.

## Playtest matrix

| Mode | Evidence to collect on the actual client |
| --- | --- |
| Practice | Try `/pingfist test WSG`, `/pingfist test DS` and `/pingfist test AV`. Hover each icon. At Warsong compare left for their carrier and right to support ours on both ramps, tunnel and ToT. |
| Map title | Open the index, pick a name privately and try **Opening**. Use **Sieges** at Alterac and **Pickups** elsewhere. |
| Score and pressure | Click each strip to inspect the two sources and the conditions behind a reading. |
| `/pingfist mix` | Listen privately, adjust levels or right-click to mute one cue. Warhorn and Charge share a five-second timer. |
| `/pingfist alert` | Try a private alert on an expanded locked HUD. Check the sender with a teammate during a match. |
| `/pingfist messages` | Preview, edit and restore tactical lines, faction openings and personal requests. No automatic chat. |
| `/pingfist stats` | [Five-view report](wiki/Queue.md) outside a match or invitation. Choose a clock and an independent map filter. |
| `/pingfist stats demo` | Disposable sample results, four simulated queues, invitation rehearsal and manual scorecards. |
| Queued | Compare elapsed and average wait for one to four queues. The report yields to the invitation. Inspect the session, observed results and available reputations. Forever can show earlier character totals and objectives. Pingfist keeps individual match history only for observed results. |
| Live | Close practice or choose **RETURN TO LIVE MAP**. Check the LIVE banner, selected map, faction and match phase before using a call. Confirm the route with a teammate. Help and opening can use a leader warning. Heal and Dispel request Say. No automatic retry. |
| Flag | A known return or drop blocks the call. With incomplete information, an identical second input within three seconds reports the player's observation. Closing, editing or folding cancels confirmation. Check after a mid-match reload. |
| K.O. | Compare a personal killing blow with an assist, teammate kill and NPC. A private effect requires readable personal attribution and an opposing player on a supported map. Manual tests never change match stats. |
| Integration | Verify the free launcher or the collector in use. SMBHUD active parks the launcher unless its own drawer has collected it. Check reappearance with SMBHUD inactive. Test settings, list, fallback command and unbound shortcut independently. |

## Boundaries

Hover over the pressure meter or use `/pingfist range` for a private snapshot. **Enable enemy plates** reports a disabled setting without changing it. Friendly nameplates are optional. Allies include you and nearby party or raid members. A plus indicates a lower bound. Blue and pink blocks are separate observed counts capped at four blocks per side, with the numbers above that cap still shown in text. **Seen** counts enemy players with readable living enemy nameplate tokens, regardless of distance. Zero observations do not establish safety.

Only comparable checks can produce a single balance bar. The alpha accepts checked direct distance data up to 80 yards where available. It may instead get a common approximate 40-yard check using group range or known zero-minimum-range spells. The add-on never casts these spells. A group response must be readable and checked. A spell must return a readable boolean for that unit. Instance restrictions, spellbook differences, nameplate range and server visibility may all prevent comparison. The add-on never treats inaccessible contacts as confirmed outside the radius. Map identifiers, flag events, ownership, availability of authenticated match signals and actual message delivery need native checks. Manual target selection stays pinned. Arathi can follow a local name and Darkspear can also compare readable POI distances. The eleven pickup notes use your own observations. Conditional score projections require stable observed gains at Arathi or Darkspear. See the [limits and remaining decisions](V1-REVIEW.md). The reputation planner uses the last 20 tracked results per map where standing changes are available. [Review the remaining gaps](PARITY.md).

The package contains the single [Pingfist runtime](../iPeel/iPeel.toc). The supplied recordings stay private. Build the [developer kit](wiki/Installation.md) to include studio substitutes for the K.O., Warhorn and Charge slots. The sound control reports availability after a playback attempt. See [the thirteen regression checks](qa.md) and confirm behavior in Forever. Wait for the actual start before normal calls. See [credits](../NOTICE.md). To stop using the alpha, disable Pingfist. To uninstall, close the client and move only the Pingfist folder out of AddOns. Leave saved variables untouched to preserve preferences.
