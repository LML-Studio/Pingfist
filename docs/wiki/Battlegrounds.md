# Battleground atlas

> **Forever alpha.12** · In the phone Map app, tap a pin, use Places or explore illustrated landmarks. Call starts with the action and keeps the map closed. [Phone guide](Storyboard.md)

Four boards offer **48 selectable positions**. The illustrations below use the local test renderer. Each practice command stays private. Lock the layout first. A proposed opening always requires a click. Wait for the actual start before ordinary calls.

## Select before you call

Click the map title for **Map index**. Choosing a name changes the selection privately. The arrow marks the selected site. **A** means allied, **E** means enemy, **!** is a fight, **o** is neutral and **?** means unknown. On Warsong, the [carrier index](../media/alpha/CarrierNames.png) gives the relative side of each position.

**Opening** shows the plan for this faction. During preparation the map stays visible. Left-click the plan to request one opening or right-click to edit. Editing never requests chat. The index waits for your click. Edit it, save or reset the template, or skip the card. A readable timer can count down during preparation. Only a deliberate activation requests the opening. A clock reaching zero cannot authorize ordinary calls.

[![Arathi opening with no readable starting time](../media/alpha/Opening.png)](Controls.md)

**Pickups** keeps eleven independent notes across the three applicable layouts. Choose one of five Arathi sites and, if known, its type, or use a marked hut on Warsong or Darkspear. Enter 1 to 600 seconds yourself for **Took it** or **Estimate**. A tilde marks an estimate. **Seen ready** records your observation. **Unknown** clears it. Expiry, leaving the map or reloading returns a clock to unknown. These manual notes remain available in the index. They are separate from automatic estimates. Practice can still show sample pins.

**Personal pickup estimates.** In an active match a recognized new buff on your character starts a private timer for that type. Berserking starts at approximately two minutes and Regen at approximately thirty seconds. A tilde marks a provisional interval. A clock can survive folding the panel. It cannot establish that the pickup is available, where another player was or what they took. Hidden auras may produce no clock. Compare each interval with a real spawn.

**Score details** opens from the strip under the header. Arathi and Darkspear can show an estimate after four regular score increases per team with all scoring bases accounted for. It assumes unchanged holdings and pace, and no further Darkspear deposits. A change in control, conflicting or missing data, an irregular gain, a scoring pause or the match ending withdraws the forecast. Warsong and Alterac have no projected finish.

## Warsong Gulch · 17 positions

[Open the storyboard](https://lml-studio.github.io/Pingfist/#WSG) · `/pingfist test WSG`

![Warsong board with distinct tunnel and ToT points](../media/alpha/WSG.png)

- **Left** reports the enemy flag carrier. **Right** requests support for yours. Point at the same location and change only the mouse button.
- The Horde end stays north. “Our” and “their” follow your side. At each base, distinguish flag room, second floor, roof, graveyard, ramp, Berserker Hut, tunnel and **ToT**. The last means **top of tunnel**, on the ledge. Midfield is shared.
- Live calls for a flag known to be home or dropped stop there. Unknown possession asks for a second identical input within three seconds. Unrelated system messages leave that choice intact. Recheck the state before repeating. [Confirmation checks](https://github.com/LML-Studio/Pingfist/issues/14)
- Switch **Position** to **Heading** before reporting movement. Each side has its own observation and age. Reports expire after 30 seconds and clear on relevant flag changes. The two Berserker sites accept pickup notes. Healing huts remain landmarks.
- Use **OFFENSE** or **PROTECT** for a team instruction. The opening proposes grouping at midfield. Direct targeting remains a storyboard experiment.

## Arathi Basin · 5 sites

[Open the storyboard](https://lml-studio.github.io/Pingfist/#AB) · `/pingfist test AB`

![Farm and the four other positions around the two approaches to Blacksmith](../media/alpha/Farm.png)

Stables, Mine, Farm and Lumber Mill form the perimeter. Two branches cross the bridges to Blacksmith. The strip above the actions shows where the next call will go. The target and the Nearby gauge can describe different places.

| Label | Which objective receives the call? |
| --- | --- |
| **Local** | A recognized base from the game’s subzone or minimap text. Distance to the nearest flag is unknown. |
| **Selected** | Pick a map point, shortcut or index entry to keep calling that base as you move. Click the name above the keys to follow the local base again. Practice uses manual selection. |
| **Last** | Between bases, when readings conflict or when data is hidden, the last known target stays visible. |
| **Default** | No local reading or prior choice. Verify the starting objective before calling. |

[Follow Stables](../media/alpha/LocalBase.png) · [Keep Farm selected](../media/alpha/Pinned.png)

Changing or losing an automatic target cancels pending input. Check the new label and click again. A local reading cannot replace an explicit selection. [Practice the twelve-and-two call](First-Call.md).

| Ownership reading | Actions at Arathi and the outer Darkspear bases |
| --- | --- |
| Friendly | INC, Help, Clear |
| Opposing or neutral | Attack |
| Contested or unavailable | All four actions. Check the actual situation before calling. |

The opening proposes one at Stables and two at Mine for Alliance, or one at Farm and two at Lumber Mill for Horde. The rest go to Blacksmith.

## Darkspear Islands · 4 bases and midfield

| Opening | Fight for mid | Friendly possession |
| --- | --- | --- |
| ![Preparation](../media/alpha/DSPrep.png) | ![Local Tower](../media/alpha/DSMid.png) | ![Carrier controls and pickup estimates](../media/alpha/DSFlag.png) |

These three synthetic client renders show distinct match states. **In live play, clicking the center flag can request Take Mid immediately.** This is an order to secure mid, even when possession is unknown. Only confirmed friendly possession offers Hold and Cap Now. Then the flag selects midfield and the two buttons send the order you choose. Use the index for a private selection. A change of state during a gesture invalidates a stale call.

A recognized local zone can select a destination. If the zone is inconclusive, all four base positions, the player position and map dimensions must be readable to compare distances. The closest base must be within 80 yards and at least 5 yards closer than the runner-up. Conflicting names suppress automatic selection. The current label identifies a manual pick or fallback. Click the target strip to resume local tracking. This is separate from Nearby.

Alliance holdings are blue and Horde holdings are red on Darkspear, Arathi and Alterac where ownership is readable. The plus and minus indicate friendly and opposing control. A gold pointer marks your selection. A question mark means Pingfist cannot verify ownership. The sample below keeps all three buttons available in practice.

[Open the storyboard](https://lml-studio.github.io/Pingfist/#DS) · `/pingfist test DS`

![Darkspear mid crossing with Hold, Take Mid and Cap Now](../media/alpha/DS.png)

Shipwreck Cove and Abandoned Tower sit across from Camp and Ruins. At the center, **HOLD** asks the carrier to wait, **TAKE MID** requests control of the next spawn and **CAP NOW** calls the capture. None of the three touches the flag. There are separate Alliance and Horde observations for both healing and rage. [Open the notes panel](../media/alpha/Pickups.png). The opening asks the team to secure its bases and then approach mid.

## Alterac Valley · 21 sites

[Open the storyboard](https://lml-studio.github.io/Pingfist/#AV) · `/pingfist test AV`

![Vertical Alterac Valley board with the northern bridge and southern Relief Hut](../media/alpha/AV.png)

Select **Dun Baldar North Bunker** in the north or **Frostwolf Relief Hut** in the south. The bridge is a landmark. Hover to confirm the name. The two mines are Irondeep and Coldtooth. The action row offers **INC**, **Help**, **Clear**, **Attack** and **Defend**. Only use siege timing when an observation is available.

[Select by name](../media/alpha/Index.png). Four crowns identify the commanders. **Sieges** sorts known contested timers first, then untimed fights. A countdown expiring never establishes ownership.

The Alliance opening suggests Galv, towers and Relief Hut. Horde gets Balinda, bunkers and Aid Station. You can change both suggestions in the message editor, with no automatic send. [Location definitions and messages](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Calls.lua)
