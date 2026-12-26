# Battleground atlas

Four boards offer **48 selectable positions**. The illustrations below use the local test renderer. Each practice command stays private. Lock the layout first. A proposed opening always requires a click. Wait for the actual start before ordinary calls.

## Warsong Gulch · 17 positions

[Open the storyboard](https://lml-studio.github.io/Pingfist/#WSG) · `/pingfist test WSG`

![Warsong board with distinct tunnel and ToT points](../media/alpha/WSG.png)

- **Left** reports the enemy flag carrier. **Right** requests support for yours. Point at the same location and change only the mouse button.
- The Horde end stays north. “Our” and “their” follow your side. At each base, distinguish flag room, second floor, roof, graveyard, ramp, Berserker Hut, tunnel and **ToT**. The last means **top of tunnel**, on the ledge. Midfield is shared.
- Live calls for a flag known to be home or dropped stop there. Unknown possession asks for a second identical input within three seconds. Unrelated system messages leave that choice intact. Recheck the state before repeating. [Confirmation checks](https://github.com/LML-Studio/Pingfist/issues/14)
- Use **OFFENSE** or **PROTECT** for a team instruction. The opening proposes grouping at midfield. Direct targeting remains a storyboard experiment.

## Arathi Basin · 5 sites

[Open the storyboard](https://lml-studio.github.io/Pingfist/#AB) · `/pingfist test AB`

![Farm and the four other positions around the two approaches to Blacksmith](../media/alpha/Farm.png)

Stables, Mine, Farm and Lumber Mill form the perimeter. Two branches cross the bridges to Blacksmith. Select a base for the large controls or use its adjacent icons. [Practice the twelve-and-two call](First-Call.md).

| Ownership reading | Actions at Arathi and the outer Darkspear bases |
| --- | --- |
| Friendly | INC, Help, Clear |
| Opposing or neutral | Attack |
| Contested or unavailable | All four actions. Check the actual situation before calling. |

The opening proposes one at Stables and two at Mine for Alliance, or one at Farm and two at Lumber Mill for Horde. The rest go to Blacksmith.

## Darkspear Islands · 4 bases and midfield

[Open the storyboard](https://lml-studio.github.io/Pingfist/#DS) · `/pingfist test DS`

![Darkspear mid crossing with Hold, Take Mid and Cap Now](../media/alpha/DS.png)

Shipwreck Cove and Abandoned Tower sit across from Camp and Ruins. At the center, **HOLD** asks the carrier to wait, **TAKE MID** requests control of the next spawn and **CAP NOW** calls the capture. None of the three touches the flag. The opening asks the team to secure its bases and then approach mid.

## Alterac Valley · 21 sites

[Open the storyboard](https://lml-studio.github.io/Pingfist/#AV) · `/pingfist test AV`

![Vertical Alterac Valley board with the northern bridge and southern Relief Hut](../media/alpha/AV.png)

Select **Dun Baldar North Bunker** in the north or **Frostwolf Relief Hut** in the south. The bridge is a landmark. Hover to confirm the name. The two mines are Irondeep and Coldtooth. The action row offers **INC**, **Help**, **Clear**, **Attack** and **Defend**. Only use siege timing when an observation is available.

The Alliance opening suggests Galv, towers and Relief Hut. Horde gets Balinda, bunkers and Aid Station. These are editable design decisions in the project, with no automatic send. [Location definitions and messages](https://github.com/LML-Studio/Pingfist/blob/main/Pingfist/Calls.lua)
