# The PvP report

[Results](../media/native/performance.png) · [Next rank](../media/native/rank.png) · [Scenarios](../media/native/scenarios.png) · [Trends](../media/native/trends.png) · [Map comparison](../media/native/fields.png)

Use the four phone tabs. Tap the Results ring to switch between wins and losses. Select a field or source. Rank uses the current session and comparable bonus periods. A measured pace gives a rounded mix that covers the actual target. No eligible sample means no pace. Compare rank scenarios separately using logged results. In Trends, pick a metric and a game to inspect it. Maps compares fields. All linked renders use synthetic data.

**The tablet opens on request.** With no active field or invitation, choose **PvP Stats → Results → Open full PvP report**. A fresh report opens on Overview with your field filter. The first phone source is Session if it has games, then Forever if it has readable results, otherwise iPeel. The Overview pictured below uses Forever and All BGs. Select iPeel for local results.

To start on Reputations, open **EQuestFax → Battlegrounds → Open full PvP report** from the field list. An existing minimized report keeps its view. Use the fingerprint or **Return to phone** to go back. A private suggestion while queuing never opens the tablet by itself.

[Field list](../media/dispatch/equestfax-pvp.png) · [Progress](../media/dispatch/faction-progress.png) · [Measured pace](../media/dispatch/faction-forecast.png) · [Recent gains](../media/dispatch/faction-history.png)

[EQuestFax](EQuestFax.md) groups readable standings for your character. Its score is a local joke. The **Battlegrounds** tab keeps the measured estimates. Choose the next standing or Exalted. Select a field and compare Progress, Forecast and History. An observed zero counts. Gaps and different factions cannot substitute for a measured gain. Estimates use reputation for the selected field, independently of rank and honor.

Open `/ipeel stats` or choose **PvP Stats**. Review the full report outside an active battleground or invitation. To rehearse the earlier demo, first enter `/ipeel compact`, then use `/ipeel stats demo`. Return with `/ipeel phone`.

[Earlier compact examples](https://github.com/LML-Studio/iPeel/blob/main/docs/LOCAL-ALPHA.md)

![Overview with the Forever win rate, field objectives and reputation projection](../media/native/tablet-overview.png)

The Lua screenshots were rendered offline. The linked design reference comes from the English browser storyboard. All example matches are fictional. **Forever** shows character totals where the client exposes them. **iPeel** shows your local log. **Demo** uses a temporary profile for the player's faction.

## Fit the report to your screen



1. Open the padlock beside the queue count. Only the report unlocks. The tactical map, K.O. and chat controls keep their own state.
2. Drag the left heading. Scroll over that same area to scale the panel. The first downward step starts at the size actually on screen.
3. Pull the striped corner diagonally to resize around the top-left corner. The report fits inside the viewport. Lock again to prevent accidental movement. The map lock does not move it.
4. Minimize to the clock and restore. On the next login your character retains position, scale and lock. Use `/ipeel reset` for panel and report placement. To include the phone, switch to `/ipeel phone` outside combat before resetting.

## One to four waits

- Select a ticket to follow its **WAIT** clock. **AVG** is the game's estimate of the average wait. An invitation can arrive earlier or later. **PAUSED** and **N/A** mean suspended and unavailable respectively.
- Use the minus button to keep a small clock. Click the clock to restore the report. Unlock the header for drag and mouse wheel scaling. Lock it when finished.
- Choose a map in **Overview** to change the history filter independently. You can watch the Alterac clock and compare your Warsong matches. An unrecognized ticket keeps its own name and wait. Select the appropriate map manually to plan its reputation.
- Close the report to hide it. Waiting continues. A real invitation takes priority over the report. When another ticket remains after expiry or decline, the minimized clock can return. Phone mode keeps the full tablet closed until you ask for it. Compact mode can restore the report automatically unless dismissed. Accept or decline in the game itself. iPeel cannot accept, join or cancel a real queue.

## Overview



**Forever** uses the counters from the character's Statistics tab. Check wins, matches and map objectives even before your first local match. Choose **iPeel** for the local trend and session summary. Counters from the two sources never add together. A missing reading stays unavailable. Select **Forever** to retry a read if the report opens on the local view.

| Map | Statistic IDs (battles / wins) | Other counters |
| --- | --- | --- |
| Warsong Gulch | 52 / 105 | Flags captured and returned |
| Arathi Basin | 55 / 51 | Bases assaulted and defended |
| Darkspear Islands | 64179 / 64176 | Bases assaulted, bases defended and flags captured |
| Alterac Valley | 53 / 49 | Towers captured and defended |

The IDs come from [Forever build 71619](https://wago.tools/db2/Achievement/csv?build=1.60.1.71619). The reader follows [Blizzard's statistics panel](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Statistics/Camelot/StatisticsFrame.lua). It uses all four map totals when complete, or the client's overall counters when available. It never treats a partial set of maps as a complete total.

**Losses include draws.** Subtract wins from matches played. If you won 12 games out of 20, the report shows 12 wins, 8 losses and 60%, even if one game ended in a draw. A missing win counter is different from a measured zero.

The ring shows wins divided by all recorded results. In the Alliance demo, 91 wins in 154 matches give **59.1%**. The bar for each battleground shows its own results. Select **All BGs** to undo a filter.

In **iPeel**, choose **K.O.**, **Deaths**, **Honor**, **Rep** or **RP** (rank points) for the latest 12 results. Point at a match to read its map, outcome, value and duration. Click to keep it selected. Missing values leave gaps in the line. The chart reports how many values it measured and compares averages only when both 12-match windows are complete. Lower deaths count as an improvement. The reduced motion option skips the entrance animation.

## Session

![Current session counters and six scorecards](../media/native/tablet-session.png)

Filter by battleground and use the wheel or **Older** and **Newer** to page through matches, newest first. The coverage line shows which values were readable. A personal killing blow and an honorable kill are different observations. K/D uses paired kills and deaths. Honor per hour uses only matches with both honor and duration. The time is match duration, excluding queue time.

**History** opens saved local results, up to 64 per battleground. The totals above the table span the entire tracked period. Choose **Session** to switch back. Each column uses the readings available to it. For example, nine K.O.s can count even when deaths and K/D are unavailable.

A normal login starts a new session. A confirmed UI reload restores the previous session when the client saved a checkpoint. **New session** asks **Reset all BGs?** before clearing the session across all maps, even when a filter is active. The confirmation expires after four seconds. Records, history and reputation remain.

## Records

![Four personal record cards in the Lua demo](../media/native/tablet-best.png)

Compare highest K.O. count, best finite K/D and its scorecard, best deathless game, overall K/D, longest win streak and highest single-match honor for each map. A 24/0 result competes for the deathless record. It cannot replace a finite ratio. An older best ratio without its source pair is identified as a legacy record.

## Reputations

![Per-map standing, three estimates and the win rate slider](../media/native/tablet-rep.png)

Open **Projection** or select **Reputations**. Pick a map for its faction, standing within the rank and points left to Exalted. iPeel compares the starting standing to the same faction at match end. Joining in progress without a starting reading still gives a result but no full-match gain. Bonuses can affect the sample. Changes after leaving may be missed.

The model looks back at most 20 recorded matches on this map. It counts measured changes for the matching faction, including measured zeroes. Divide remaining points by average gain and round up. In the example, 1,950 points at 348.6 points per match give **6 matches** at the observed pace.

Compare wins only, observed pace and losses only. Drag the slider, use the wheel or choose **+** and **-** to try another win rate. The scenario uses both measured averages. A draw uses its actual gain in the losses column. The displayed whole-game split must cover the goal at those averages. For example, with 900 left, 300 per win, 50 per loss and 40% selected, six games rounded to two wins and four losses yield only 800. Seven games with three wins and four losses cover the goal. Without a required sample or a positive gain the estimate stays unavailable. Exalted needs zero additional matches.

## PvP rank

![PvP rank, current progress, weekly limit and four map estimates](../media/native/tablet-rank.png)

Use **PvP Rank** to check the next rank, season total and weekly ceiling. This page reads the [same progression as the native PvP panel](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UIPanels_Game/Camelot/PVPRankFrame.lua) for faction 2800. Rank points (RP), spendable honor and progress to Exalted are separate. The cap or maximum rank stops the forecast.

Each line estimates matches at three win rates. Compare winning every game, your current map rate and losing every game. iPeel uses your character's rate when readable, then your tracked rate, then an explicit 50% scenario. These projections describe an average pace. A particular run can differ.

- **Measured** uses up to 20 readable RP changes on that map in the same bonus context. Normal, Call to Arms and unknown weeks stay separate. Only uncapped readings from a known match start and end qualify. Late changes can update one scorecard for up to 12 seconds in the same match.
- A **~** before the win rate indicates a 50% assumption. A **~** before a match count indicates provisional rewards. [WoW Honor](https://wowhonor.com/guides/honor-and-rank-points/) reports 100/25 points per win/loss or 150/35 during Call to Arms. [Wowhead](https://www.wowhead.com/forever/guide/pvp-overview-ranking-rewards) lists 150/35. When the bonus state is unknown, provisional estimates show a range if the rounded totals differ. A measured win or loss replaces only its own assumption.
- **Alterac Valley** has no preset rate. Its projections require measured gains. A zero gain cannot support a time-to-rank estimate on its own. Quest rewards and level restrictions may affect actual progress.

## Try the Lua demo without a queue

1. Switch to `/ipeel compact` and open `/ipeel stats demo`. Select **+ BG** then **All four**. Pick Arathi's ticket and Warsong's history.
2. Choose **Mock invite**. Restore the report from the small clock. Only the invited example ticket is removed.
3. Use **+ Demo result**. Cycle map and outcome, enter 24 killing blows and zero deaths, then choose **Add to session**. Check **Records** for a deathless game. The draft survives minimization.
4. Close the demo and open **View Stats** again. The real profile should be unchanged. No demo action sends chat or changes matchmaking.

## Compare the browser demo

Open the [queue storyboard](https://lml-studio.github.io/iPeel/#queue). On desktop, unlock the report using the padlock on the portrait. Drag the heading to move it. Scroll over the heading or drag the lower-right grip to resize. The tactical panel stays put. On smaller screens the report adjusts to the available space.

Choose **+ Queue** → **All 4 BGs**, select a ticket, then choose **Simulate invite**. Reopen the report from the small clock to see the other three waits continue. In the browser, the report's cross ends the simulated queues. Closing the report in the game only hides it.

[Watch the four views](../media/queue.mp4) · [Explore the browser controls](Storyboard.md)

## What survives a reload in Forever

Per-character totals and records persist. The detailed history retains up to 64 results per map. The session keeps at most 256 detail rows and continues accumulating totals. Its checkpoint belongs to this character. Old aggregate-only records remain available in totals. The chart cannot infer the old scores or their order. Native totals never generate synthetic match rows. Player names and opponent lists stay out of the ledger.

A readable match completion with a known team is required. The result can arrive before the personal scorecard. A later reading can fill in that same result while the match context is available. Restricted values remain unavailable. A new character may see native totals alongside an empty iPeel chart until a match is recorded.

[Verify native data](https://github.com/LML-Studio/iPeel/issues/5) · [Invitation recovery](https://github.com/LML-Studio/iPeel/issues/16) · [Original layout review](https://github.com/LML-Studio/iPeel/issues/39) · [Storyboard audit](https://github.com/LML-Studio/iPeel/blob/main/docs/PARITY.md)
