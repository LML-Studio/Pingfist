# The PvP report

Use `/pingfist stats` or **View Stats** in `/pingfist config` outside a battleground or invitation. Turn on **Queue stats** to open it when you join a queue. Use `/pingfist stats demo` to try every view without playing a match.

[One ticket](../media/alpha/LobbySolo.png) · [First visit](../media/alpha/LobbyFresh.png) · [Demo entry](../media/alpha/LobbyLog.png) · [Design reference](../media/queues.jpg)

![Offline Lua demo with four tickets, the Alliance sample and the last twelve matches](../media/alpha/Lobby.png)

The Lua screenshots were rendered offline. The linked design reference comes from the English browser storyboard. All example matches are fictional. **Local** reads the current character. **Demo** uses a temporary profile for the player's faction.

## Fit the report to your screen

![Report unlocked with a lower-right diagonal grip, rendered offline](../media/alpha/LobbyEdit.png)

1. Open the padlock beside the queue count. Only the report unlocks. The tactical map, K.O. and chat controls keep their own state.
2. Drag the portrait or left heading. Scroll over that same area to scale the panel. The first downward step starts at the size actually on screen.
3. Pull the striped corner diagonally to resize around the top-left corner. The report fits inside the viewport. Lock again to prevent accidental movement. The map lock does not move it.
4. Minimize to the clock and restore. On the next login your character retains position, scale and lock. `/pingfist reset` restores all layout defaults, including the report.

## One to four waits

- Select a ticket to follow its **WAIT** clock. **AVG** is the game's estimate of the average wait. An invitation can arrive earlier or later. **PAUSED** and **N/A** mean suspended and unavailable respectively.
- Use the minus button to keep a small clock. Click the clock to restore the report. Unlock the header for drag and mouse wheel scaling. Lock it when finished.
- Choose a map in **Overview** to change the history filter independently. You can watch the Alterac clock and compare your Warsong matches. An unrecognized ticket keeps its own name and wait. Select the appropriate map manually to plan its reputation.
- Close the report to hide it. Waiting continues. A real invitation takes priority over the report. If it expires or is declined while another ticket remains, automatic display restores the previous full or compact view unless you dismissed it. Accept or decline in the game itself. Pingfist cannot accept, join or cancel a real queue.

## Overview

The ring shows wins divided by all recorded results, including draws. In the Alliance demo, 91 wins in 154 matches give **59.1%**. The bar for each battleground shows its own results. Select **All BGs** to undo a filter.

Choose **K.O.**, **Deaths**, **Honor** or **Rep** for the latest 12 results. Point at a match to read its map, outcome, value and duration. Click to keep it selected. Missing values leave gaps in the line. The chart reports how many values it measured and compares averages only when both 12-match windows are complete. Lower deaths count as an improvement. The reduced motion option skips the entrance animation.

## Session

![Current session counters and six sample scorecards](../media/alpha/LobbySession.png)

Filter by battleground and use the wheel or **Older** and **Newer** to page through matches, newest first. The coverage line shows which values were readable. A personal killing blow and an honorable kill are different observations. K/D uses paired kills and deaths. Honor per hour uses only matches with both honor and duration. The time is match duration, excluding queue time.

A session starts at login or UI reload. **New session** asks **Reset all BGs?** before clearing the session across all maps, even when a filter is active. The confirmation expires after four seconds. Records, history and reputation remain.

## Records

![Four personal record cards in the Lua demo](../media/alpha/LobbyRecords.png)

Compare highest K.O. count, best finite K/D and its scorecard, best deathless game, overall K/D, longest win streak and highest single-match honor for each map. A 24/0 result competes for the deathless record. It cannot replace a finite ratio. An older best ratio without its source pair is identified as a legacy record.

## Reputations

![Per-map standing, three estimates and the win rate slider](../media/alpha/LobbyRep.png)

Open **Projection** or select **Reputations**. Pick a map for its faction, standing within the rank and points left to Exalted. Pingfist compares the standing observed during the match with the readable result at the end. Joining late, bonus rewards and changes after leaving can affect this measurement.

The model looks back at most 20 recorded matches on this map. It counts measured changes for the matching faction, including measured zeroes. Divide remaining points by average gain and round up. In the example, 1,950 points at 348.6 points per match give **6 matches** at the observed pace.

Compare wins only, observed pace and losses only. Drag the slider, use the wheel or choose **+** and **-** to try another win rate. The scenario combines the two measured averages and excludes draws. It shows an approximate split into wins and losses. Without a required sample or a positive gain the estimate stays unavailable. Exalted needs zero additional matches.

## Try the Lua demo without a queue

1. Open `/pingfist stats demo`. Select **+ BG** then **All four**. Pick Arathi's ticket and Warsong's history.
2. Choose **Mock invite**. Restore the report from the small clock. Only the invited example ticket is removed.
3. Use **+ Demo result**. Cycle map and outcome, enter 24 killing blows and zero deaths, then choose **Add to session**. Check **Records** for a deathless game. The draft survives minimization.
4. Close the demo and open **View Stats** again. The real profile should be unchanged. No demo action sends chat or changes matchmaking.

## Compare the browser demo

Open the [queue storyboard](https://lml-studio.github.io/Pingfist/#queue). On desktop, unlock the report using the padlock on the portrait. Drag the heading to move it. Scroll over the heading or drag the lower-right grip to resize. The tactical panel stays put. On smaller screens the report adjusts to the available space.

Choose **+ Queue** → **All 4 BGs**, select a ticket, then choose **Simulate invite**. Reopen the report from the small clock to see the other three waits continue. In the browser, the report's cross ends the simulated queues. Closing the report in the game only hides it.

[Watch the four views](../media/queue.mp4) · [Explore the browser controls](Storyboard.md)

## What survives a reload in Forever

Per-character totals and records persist. The detailed history retains up to 64 results per map. The session keeps at most 256 detail rows in memory and continues accumulating totals. Earlier versions stored aggregates only. The chart cannot infer the old scores or their order. Pingfist does not import a lifetime match history, character names or opponent lists.

A readable match completion with a known team is required. The result can arrive before the personal scorecard. A later reading can fill in that same result while the match context is available. Restricted values remain unavailable. An empty profile is expected before the first observed match.

[Verify native data](https://github.com/LML-Studio/Pingfist/issues/5) · [Invitation recovery](https://github.com/LML-Studio/Pingfist/issues/16) · [Compare the four views](https://github.com/LML-Studio/Pingfist/issues/39) · [Storyboard audit](https://github.com/LML-Studio/Pingfist/blob/main/docs/PARITY.md)
