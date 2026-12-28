# Troubleshooting

> **Forever alpha.12** · If you see a phone, you are using the browser preview. If you see a compact in-game map, follow this alpha guide. No new install is required to review the phone. [Phone guide](Storyboard.md)

| Symptom | First check |
| --- | --- |
| Missing from Esc → AddOns | Close the client. Confirm the manifest sits one folder below AddOns and restart Forever. [Installation](Installation.md) |
| No first-run card | Lock the layout, leave queues and combat, close settings and use `/pingfist guide`. [Interrupted tutorial](https://github.com/LML-Studio/Pingfist/issues/17) |
| Minimap fist is missing | Check a collector first. Open Options → AddOns → Pingfist to inspect visibility. The launcher can be parked while SMBHUD is active. |
| Lost panel or unusable scale | `/pingfist reset` restores the layout. The folded panel also has a small fist at the screen edge. |
| Corner grip missing | Open the report padlock. Unlocking the tactical map only affects the map, settings and K.O. |
| Language unchanged | Check the language in Settings, then reload outside combat. Restart if upgrading with new files. Verify font availability on the target client. |
| Cannot save an edit | Check token spelling and duplicates, the worst-case byte count, markup, slash commands and invisible characters. Revert cancels the draft. |
| Command already owned | Try `/pingfistui`, native Options or **Toggle Pingfist** in Key Bindings. |
| Practice opens but no actions work | Choosing a practice map locks the layout. If you unlocked it again, use `/pingfist lock`. [Issue](https://github.com/LML-Studio/Pingfist/issues/18) |
| No one saw my call | Check practice, match phase, selected side, charge availability and group eligibility. No automatic retry. Verify with one consenting recipient. |
| Carrier request asks again | If the flag is unknown, recheck the observation. A drop or return blocks it. A fresh input is required after three seconds. |
| No nearby balance | [Check the observation method](Nearby-Pressure.md). Friendly plates can stay off. |
| No teammate banner | First try `/pingfist alert` with the panel expanded and locked. Check both players' Team alerts, instance group and match phase. The client may restrict logged messages even when ordinary chat works. |
| Wrong base at Arathi | Check the label above the action keys. Choose the base directly to pin it. Click the name to follow recognized local readings. Last and Default do not establish proximity. |
| Missing padlock | While locked the multiplier occupies the corner. Right-click the minimap fist and choose Unlock Layout. If HUD is off, enable it first. |
| No K.O. or sound | Lock the board, enable a duration, check the SFX channel and try `/pingfist ko`. The developer kit has an effect only. Restricted attribution may suppress a live reaction. |
| K.O. missing in a match | Compare `/pingfist coverage` with your own row while still in the match. [Interpret the counters](Arcade-and-Layout.md). |
| Buff clock missing | Only readable personal gains in active play start an estimate. Check the matching [objective and buff guide](Battlegrounds.md). |
| Queue report or final score seems wrong | Use **VIEW STATS** and compare the native scoreboard. [Field checks](https://github.com/LML-Studio/Pingfist/blob/main/docs/qa.md) |

## One launcher

The standalone launcher is visible by default. Pingfist can use LibDataBroker and LibDBIcon when available or create a discoverable standalone button. No collector is required. When SMBHUD is active, its effective collection or suppression takes priority. The saved visibility and orbit return when the suite is inactive. An installed but inactive suite does not trigger suppression.

Test EllesmereUI and ElvUI separately. Check free placement, one collected icon, hidden preference, drag without activation and recovery after reload. Integration with a particular profile still needs a client check. [Track compatibility](https://github.com/LML-Studio/Pingfist/issues/4)

[Report a reproducible problem](https://github.com/LML-Studio/Pingfist/issues/new/choose) · [Keep sensitive evidence private](https://github.com/LML-Studio/Pingfist/blob/main/SECURITY.md)
