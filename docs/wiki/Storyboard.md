# Interactive storyboard · browser only

[Open the preview](https://lml-studio.github.io/Pingfist/#AB). All calls, K.O. events and matches are simulated. The browser also explores targeting and predictions. For actual Lua inputs see [the client controls](Controls.md).

**Atelier** gives you room to inspect an action. **À l’échelle** places the panel in a corner over the combat scene. Switch between them to judge what you can read during play. Both are browser views.

## Input reference

| Gesture | Result in the preview |
| --- | --- |
| Hover over an icon or focus it with Tab | Read a short hint. The larger panel can show the proposed message. |
| Left click or Enter on a Warsong location | Report the enemy flag carrier. |
| Right click or Shift + Enter on a Warsong location | Request support for your carrier. On touch, hold for about half a second, then release. |
| Hold Shift while confirming **INC** | Request two reinforcements. Release Shift to return to the previous choice before committing. |
| Esc | Cancel a pending input or dismiss the current layer. In the unobstructed corner view, hide the panel. |
| Drag the handle or the launcher | Move that element independently. |
| **K** on the unobstructed map | Simulate a personal killing blow. This shortcut belongs to the storyboard only. |

## Read the portrait

**Nearby pressure** compares nearby enemies and allies, including you. Click the gauge and try **Critique**, then switch the selected objective from Farm to Stables. The gauge still describes your surroundings. An incomplete observation gets its own state. Treat the 80-yard radius as a design question until Forever testing establishes what the client exposes.

**Heal** and **Dispel** preview a polite request in nearby speech (`/say`). They share the tactical message limit and never route to the raid or battleground in the simulation.

**Bonus** lets you change an observation. A tilde marks an estimate, **OK** means observed available, and **?** means unknown. An expired countdown returns to **?** until another observation. On Warsong the two green leaves are landmarks. Each Berserker hut has its own status.

## Tune the experience

Open **Réglages et intégration** using the sliders at the upper right. **Affichage** controls panel width, opacity, launcher visibility and an optional demonstration key for the corner view. The key starts unassigned.

Under **Son & effets**, adjust interface, tactical and KO volumes separately. Toggle portrait bubbles, impacts or ambient effects, or select **Réduire les mouvements** to keep the cues readable at rest. To hear a sample streak, press **K** three times one second apart. Wait more than four seconds to start a fresh sequence. The bubble and the central **K.O.** are private. Neither spends a call, changes the score or triggers extra audio.

**K.O. au centre** lasts three seconds by default. Choose four or five seconds, or **Masqué** to hide the mark independently of the portrait bubble and sound. Each new hit replaces the previous mark. Tactical input clears it immediately. Reduced motion keeps the lettering still. The demo uses a keyboard shortcut for testing. Actual killing-blow attribution in Forever remains unverified.

## Native entry points modeled by the browser

| Entry point | Intended behavior to verify in Forever |
| --- | --- |
| Minimap | One draggable Pingfist launcher, visible by default. Temporarily hide only this launcher while SMBHUD is active. An installed but inactive suite has no effect. Restore the player's position and visibility preference afterwards. |
| Esc → Settings → AddOns | A lightweight page opens the custom panel in front and offers recovery. |
| Esc → AddOns | The enable/disable list shows one emblem and a searchable branded title with readable native states. |
| Command and keybinding | The `/pingfist` command and an optional unassigned binding should reopen the same panel even with the launcher hidden. |

These entry points must open silently, without announcing anything to teammates. The preview only simulates them.

[Recover the panel](Troubleshooting.md) · [Review the planned checks](Validation.md)

## Explore the queue simulation

**File PvP** opens a dashboard with fictional match histories for each faction. The clocks measure elapsed time since each simulated entry. An average wait is a reference, never a countdown to a guaranteed invitation. A dash means the average is unavailable.

### Try four queues

1. Open **File PvP** on Warsong. Wait a few seconds, then use **+ File** to add Arathi.
2. Choose **+ File → Les 4 BG**. The original clocks keep running. Only the missing battlegrounds join.
3. Select the Arathi ticket, then filter the chart to Warsong. Arathi remains the ticket used for the minimized clock and the next simulated invitation.
4. Choose **Simuler l’invitation**. The dashboard hides. Reopen it to check that the three remaining tickets kept their clocks.

The minus button minimizes. **Esc** closes the queue chooser first if it is open, then minimizes the panel. A ticket's small cross removes that queue. The panel's cross ends all simulated queues. Switching faction or starting a preparation rehearsal also clears the queues.

### Read the sample

| View | What the figures mean |
| --- | --- |
| **Vue d’ensemble** | Wins divided by all tracked matches, including draws. The trend covers up to twelve recent matches in the selected filter. Hover over a point for that match. |
| **Session** | Matches, wins, losses, killing blows (KO), deaths and other totals since the session start. Honorable kills and killing blows are separate measures. |
| **Records** | Best single-match K/D requires at least one death. Deathless matches have their own record. Overall K/D divides total killing blows by total deaths. |
| **Réputations** | The last twenty matches at most for the selected battleground drive three estimates for reaching Exalted. Compare wins only, observed pace and losses only. |

Use **+ Bilan simulé** to add a result with 24 killing blows and zero deaths. Check **Records**. A deathless result should never turn the numeric K/D record into infinity. In **Session**, **Nouvelle session** resets the session counters while preserving records and reputation for the rest of the page session.

### Understand the projection

The model divides remaining reputation by points per match and rounds up. At 4,440 points left and 300 points per match, that gives 15 games. The slider mixes average gains for wins and losses using a hypothetical win rate among decisive matches. Missing samples can make an estimate unavailable.

The sample profiles, added matches and queues last for this page session. Reloading restores the seeded data. The actual number of simultaneous queues, invitation behavior, reputation sources and historical coverage still need verification in Forever.

[How the data stays local](Architecture.md) · [Validation checklist](Validation.md)
