# Queue and statistics

**File PvP** opens a dashboard with fictional match histories for each faction. The clocks measure elapsed time since each simulated entry. An average wait is a reference, never a countdown to a guaranteed invitation. A dash means the average is unavailable.

## Try four queues

1. Open **File PvP** on Warsong. Wait a few seconds, then use **+ File** to add Arathi.
2. Choose **+ File → Les 4 BG**. The original clocks keep running. Only the missing battlegrounds join.
3. Select the Arathi ticket, then filter the chart to Warsong. Arathi remains the ticket used for the minimized clock and the next simulated invitation.
4. Choose **Simuler l’invitation**. The dashboard hides. Reopen it to check that the three remaining tickets kept their clocks.

The minus button minimizes. **Esc** closes the queue chooser first if it is open, then minimizes the panel. A ticket's small cross removes that queue. The panel's cross ends all simulated queues. Switching faction or starting a preparation rehearsal also clears the queues.

## Read the sample

| View | What the figures mean |
| --- | --- |
| **Vue d’ensemble** | Wins divided by all tracked matches, including draws. The trend covers up to twelve recent matches in the selected filter. Hover over a point for that match. |
| **Session** | Matches, wins, losses, killing blows (KO), deaths and other totals since the session start. Honorable kills and killing blows are separate measures. |
| **Records** | Best single-match K/D requires at least one death. Deathless matches have their own record. Overall K/D divides total killing blows by total deaths. |
| **Réputations** | The last twenty matches at most for the selected battleground drive three estimates for reaching Exalted. Compare wins only, observed pace and losses only. |

Use **+ Bilan simulé** to add a result with 24 killing blows and zero deaths. Check **Records**. A deathless result should never turn the numeric K/D record into infinity. In **Session**, **Nouvelle session** resets the session counters while preserving records and reputation for the rest of the page session.

## Understand the projection

The model divides remaining reputation by points per match and rounds up. At 4,440 points left and 300 points per match, that gives 15 games. The slider mixes average gains for wins and losses using a hypothetical win rate among decisive matches. Missing samples can make an estimate unavailable.

The sample profiles, added matches and queues last for this page session. Reloading restores the seeded data. The actual number of simultaneous queues, invitation behavior, reputation sources and historical coverage still need verification in Forever.

[How the data stays local](Architecture.md) · [Validation checklist](Validation.md)
