# Controls and accessibility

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

## Access planned for the add-on

| Entry point | Intended behavior to verify in Forever |
| --- | --- |
| Minimap | One draggable Pingfist launcher, visible by default. Temporarily hide only this launcher while SMBHUD is active. An installed but inactive suite has no effect. Restore the player's position and visibility preference afterwards. |
| Esc → Settings → AddOns | A lightweight page opens the custom panel in front and offers recovery. |
| Esc → AddOns | The enable/disable list shows one emblem and a searchable branded title with readable native states. |
| Command and keybinding | The proposed `/pingfist` command and an optional unassigned binding should reopen the same panel even with the launcher hidden. |

These entry points must open silently, without announcing anything to teammates. The preview only simulates them.

[Recover the panel](Troubleshooting.md) · [Review the planned checks](Validation.md)
