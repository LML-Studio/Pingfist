# Nearby pressure

> **Compact mode only.** The phone leaves the Nearby display and its range sampling inactive. Use `/ipeel compact` to select the earlier panel and `/ipeel phone` to restore the phone. The screenshots below come from the Pingfist alpha.

**Selecting Stables while you defend Farm keeps the reading at Farm.** The map picks the subject of your message. Your character determines which contacts can be observed.

![Three simulated readings showing disabled plates, separate counts, then a shared range](../media/alpha/Pressure.png)

During preparation the meter can already sample group members. An unreadable result is possible until the gates open. Direct distance requires readable observations. A shorter estimate cannot establish 80-yard coverage. Darkspear base selection uses separate position data.

| Display | What you can conclude |
| --- | --- |
| **Enable enemy plates** | Enemy nameplates are off. Enable them in the client if you want an estimate. iPeel leaves your settings alone. |
| **A 3 ~40 yd / E 5 seen** | You and two nearby allies, plus five visible opponents. The two samples cover different populations. Compare the counts cautiously. |
| **A 2 / E 4 ~40 yd** | The available short-range checks are comparable. The colored balance can be shown. |
| **UNKNOWN**, a plus or a question mark | A reading is missing, partial or restricted. A blank sample cannot establish that an area is safe. |

Click the meter to see the method and the two counts. With comparable readings, **No contact** means zero observed opponents. **Low** is below 0.8 opponents per ally, **Even** covers 0.8 through 1.2, **High** is above 1.2 and below 2, and **Critical** starts at 2. Less motion keeps the warning steady. Partial coverage never gets this ratio.

![A critical local sample with two allies and four enemies](../media/alpha/PressureDetail.png)

## What counts

- **You** count as one ally. The add-on samples eligible group or raid members without requiring friendly plates.
- **Opponents** come from at most forty nameplate tokens. Living, hostile players with readable data contribute. Hidden enemies and missing plates remain outside the evidence.
- **Distance** uses checked observations when available, capped at 80 yards and limited by reported nameplate range. A comparable short check can come from group range or a learned spell's range query. No spell is cast. A shared 80-yard radius is never guaranteed.
- **Timing** matters. A fresh sample usually takes about two seconds in active play. Preparation, unavailable data and death can interrupt it. Practice cannot measure nearby players.

Hover over the meter or use `/ipeel range` for a private summary. Compare the same position outside and inside combat. Record whether the sample was measured, approximate, split or unavailable. Never post player names or unit IDs.

[Range evidence](https://github.com/LML-Studio/iPeel/issues/3) · [Signal implementation](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Signals.lua)
