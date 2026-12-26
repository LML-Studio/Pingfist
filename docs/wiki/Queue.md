# Queue report

Enable **Queue stats** in `/pingfist config` for automatic display while waiting. Use **VIEW STATS** any time you want the report manually. A game invitation takes priority. Pingfist never joins or accepts a queue.

![Four fictional queue tickets in the offline client layout](../media/alpha/Lobby.png)

## Read the clock

Each of up to four reported tickets keeps its own elapsed time and average. In the sample, Arathi shows **0:50 / 1:05**. Fifty seconds have elapsed. The reported average is 65 seconds. The invitation could arrive much earlier or later. A suspended ticket is marked **PAUSED**.

If you decline an invitation or it expires, a previously visible report returns when another queue remains and **Queue stats** is enabled. If you closed it yourself, use **VIEW STATS** to reopen it. [Invitation checks](https://github.com/LML-Studio/Pingfist/issues/16).

## Three different records

| Row | What it measures | Lifetime |
| --- | --- | --- |
| SESSION | Observed wins, losses, personal K.O.s and deaths | Current UI session. Reloading resets these counters. |
| OBSERVED MATCHES | Per-map wins, losses, draws and the share won | Saved on this character. No imported lifetime history. |
| SCORECARDS | Readable final rows, best confirmed killing-blow count and best finite K/D | A missing row can leave the result recorded without a performance record. |

The native win percentage is wins divided by wins, losses **and draws**, rounded to a whole percent. Three wins, one loss and one draw display **60%**. A dash means no eligible sample. A deathless result cannot produce an infinite K/D record.

Select a map to inspect its reputation when available. The bar follows the observed faction. Missing reputation remains unavailable. Projections for matches until Exalted exist in the [browser study](Storyboard.md). The native board makes no prediction.

[Field checks](Validation.md) · [Reporting late final scores](https://github.com/LML-Studio/Pingfist/issues/15)
