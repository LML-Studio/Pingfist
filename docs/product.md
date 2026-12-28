# iPeel · Product brief

[Try the phone](https://lml-studio.github.io/Pingfist/phone/) · [Design decisions](https://lml-studio.github.io/Pingfist/phone/#direction) · [Build plan](https://lml-studio.github.io/Pingfist/phone/#build) · [Phone guide](PHONE.md)

**iPeel by Tel'Abim Mobile** is an in-game smartphone. Tactical calls are the first use. The same device holds conversations, friends, Clock and add-on shortcuts. The [Forever migration](IPEEL-MIGRATION.md) starts in private practice. The installed alpha is still Pingfist.

A defender sees three enemies approaching Blacksmith. The goal is one readable team message in a few taps, **INC Blacksmith ×3!**

## Two ways to make the same call

| What the player knows first | Arathi Basin example |
| --- | --- |
| The call | **Call → INC → Blacksmith → 3** |
| The landmark | **Map → Blacksmith → INC → 3** |

The last tap posts one simulated line using the player’s saved wording. **Back** revisits the previous choice and **Cancel** exits without posting. The phone asks for an exact count, skips the reinforcement picker and returns home. The dock keeps Call, Messages, Map and Camera in reach. Heal and Dispel have separate keys on the left edge.

## What changes by battleground

- **Warsong Gulch** · Protect requests support for our carrier in one tap. Only a report about the enemy carrier needs a location. Use the named list or one of 17 map pins. Report the current position. Leave direction, targeting and offensive plans out of this flow.
- **Arathi Basin** · Report 1 to 15 incoming at any of five objectives. Help and Clear apply to allied or contested bases. Attack applies to enemy, neutral or contested bases.
- **Darkspear Islands** · Choose a base or midfield. Take mid is available until your team holds the flag. Possession offers Hold the flag and Cap now instead. Incoming counts run from 1 to 15 at eligible bases.
- **Alterac Valley** · Search **Places** or use the compact list of 21 landmarks, including commanders. Incoming counts run from 1 to 40.

## Between calls

Home shows the two latest undismissed calls. Swipe left to hide a notification and find its text again in Messages. The match K.O. total survives death. Only the streak resets. The heat bar fills at **five** K.O.s in one life. Flames grow on every kill up to **ten**.

Swipe left on the apps for **Minimap**. The second page shows sample add-on shortcuts in a searchable grid, with a letter tile for missing art. A tap, right-click or Shift-click can open a different preview for the same add-on. The browser cannot inspect a player's installed buttons.

The personal Regen and Berserking timers come from [Green Valley, study 125](https://lml-studio.github.io/Pingfist/playbook/#125). They illustrate estimates for the player’s own pickups. Home drops the portrait, Focus and nearby pressure to give calls and timers more space.

**Match** lets players opt in to finding PvP teammates. Mutual interest saves a contact. The player decides whether to message or invite. **Contacts** separates Match from sample Battle.net, WoW and Guild lists. Compare an available player with an offline player and a full group before judging the flow.

## What the preview can prove

A rehearsal can reveal a confusing tap or an unclear call. Live delivery, access to game data and permission to invite a player need separate tests in Forever.

The phone uses sample data. Camera captures bundled artwork, Wuber simulates a handoff and Music is a placeholder. Clock, sound feedback and simulated K.O. texts run locally in the browser. A fictional partner reacts once to the final K.O. total. The [128 name previews](https://lml-studio.github.io/Pingfist/phone/#names) preserve the design history. The [name decision](WORLD-NAMES.md) is separate from the future technical migration.

The [Forever alpha.12 guide](LOCAL-ALPHA.md) covers the Lua add-on, including [map actions](wiki/Battlegrounds.md), [queue reports](wiki/Queue.md), opening plans, pressure and message controls. Check the [offline findings](qa.md) first. Follow the [field protocol](validation.md) for live checks. The [original maps](https://lml-studio.github.io/Pingfist/#AB), [140 archived studies](PLAYBOOK.md) and [decision history](decisions.md) explain earlier choices. The [roadmap](roadmap.md) separates that evidence from the next design review.
