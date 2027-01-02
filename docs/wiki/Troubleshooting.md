# Troubleshooting

| Symptom | First check |
| --- | --- |
| Missing from Esc → AddOns | Close the client and verify `Interface/AddOns/iPeel/iPeel.toc`. Restart Forever after adding a folder or new media. [Installation](Installation.md) |
| Older settings appear missing | Check the account and character saves against the scoped [migration guide](Installation.md#moving-from-pingfist). Preserve both copies. |
| Phone missing or compact panel shown | Try `/ipeel phone`. Check **Esc → Options → AddOns → iPeel** for recovery and launcher visibility. |
| Placement or scale makes controls unreachable | Try **Settings → More settings → Reset size and position** for just the phone and dock. Outside combat, switch to `/ipeel phone` before using `/ipeel reset`. If the commands are taken, go to **Esc → Options → AddOns → iPeel** and choose **Use iPeel phone**, then **Recover panel positions**. Both routes also reset panel layout, opacity and lock. |
| Command already owned | Try `/ipeelui`, native Options or **Toggle iPeel** in Key Bindings. |
| In town, Call offers a taxi | This is expected. Use **Call a taxi** to open [Taxi](Taxi-and-DoughDash.md). Use a supported live field for battlefield keys or the [private exercise](First-Call.md) to rehearse. |
| Full bars but no battlefield keys | In town this is normal. The signal art does not guarantee membership, permissions or a connection. Outdoor [Map](Street-Map.md) and Taxi can search for drivers. |
| Fewer cab pins than offers | Allow the search to finish. Nearby offers can share a pin. A known place may have only an approximate marker. An unknown location can have none. Check [the rider list](Taxi-and-DoughDash.md#need-a-ride) for other destinations. |
| **Check Chat** after leaving BonkBay | Local activity has stopped. A late join or earlier channel membership can leave you in **iPeelBonkBay**. Verify your channels in WoW Chat and leave there if needed. [Market consent](BonkBay.md#choose-who-hears-you) |
| Empty BonkBay stall | Open your own supported profession window. Check learned recipes and enable individual offers. Check group membership or opt in to the temporary market before sharing. [BonkBay](BonkBay.md) |
| Gold changed but no auction appeared | Compare the in-game wallet with [ClamCents](ClamCents.md). Collecting seller mail and matching a readable change matter. Check mixed payments and missing periods. Never repeat a transaction to fill a chart. |
| Today's story is old | [Daily Crit](Daily-Crit.md) carries a fixed edition. Check the date and section. Reopening the phone cannot fetch an update. |
| Music missing on login | Check Automatic music, the current mix, WoW Music and competing players. Compare the [widget with Library](SpotiFight.md#on-home). |
| Missing in-phone keys | Open **Call** on the phone in a supported battleground. If you entered in combat, the game can delay button setup until combat ends. The layout lock does not control sending. |
| No line in team chat | Left-click one useful location in **Call**. Right-click asks for a raid warning and needs the appropriate role. Check the battleground chat tab with a teammate. No automatic retry. |
| Taxi or DoughDash unavailable | Disable the standalone Soulber preview and restart Forever. Check **Apps** for the yellow cab and red D. If another add-on owns `/taxi`, try `/ipeel taxi` or `/ipeelui taxi`. [Installation](Installation.md) |
| No destinations or kitchens | Clear filters and check **More → Network**. [Shared offers](Taxi-and-DoughDash.md#compatible-drivers) start on. Check for a previous opt-out or a channel mismatch. Try **Find drivers** or **Find mages** after the cooldown. Check **DoughDash → Options**. Keep the app open while it checks the connection. [A wider driver search](Taxi-and-DoughDash.md#compatible-drivers) can take 45 seconds. A quiet board is possible. |
| Go live unavailable | Check the reason below the button, the detected location, warlock, Soul Shards and nearby crew. Finish an active search or ride. Leave combat and instances. [Driver guide](Taxi-and-DoughDash.md#offer-a-ride) |
| Ticket or receipt looks wrong | Check the partner, items, wallet and earlier trades directly in WoW before trying again. A receipt can be incomplete. |
| Faction missing from EQuestFax | Check the native reputation list and expand relevant groups yourself. Reopen [the report](EQuestFax.md). Unreadable standings stay out of the score. |
| Teammate missed an alert | Verify ordinary chat and the optional relay separately. Check Team alerts and the instance roster. Some clients restrict logged messages. |
| Carrier report asks again | Recheck possession. A drop or return blocks the report. [Field notes](Battlegrounds.md) |
| No nearby meter | Only the [compact fallback](Nearby-Pressure.md) samples it. |
| Missing K.O. or pickup clock | Compare your scoreboard row and `/ipeel coverage`. Pickup estimates require a new readable personal gain. [Home and K.O.s](Arcade-and-Layout.md) |
| Contacts empty | Check the corresponding native roster. Use `/ipeel fieldcheck` for the missing Match capability. Do not share names. |
| Match deck empty | Both players must opt in this login, be online in a compatible realm and share a supported roster or direct offer. Try **All classes** and allow one profile refresh. |
| Invite unavailable | Check the current party, leader, combat state, capacity, local holds and contact presence. Saved matches need fresh mutual interest. [Social guide](Controls.md#match-and-contacts) |
| Shortcut missing or blocked | Check that its owner is loaded. Use the original control when the phone cannot offer a supported action. |
| Phone shakes or seems smaller | Set **Reduce motion** and adjust **Phone audio** separately. [Unlock and resize](Arcade-and-Layout.md#phone-layout) the phone and dock independently. |
| KekTok looks frozen | If the footer says **Still frame** or **Paused**, tap the scene above the caption. Use the wheel over the scene if the side arrows disappear. If new images are blank, restart Forever once. Record the clip number and whether the bar moves. [Browse clips](Media.md#kektok). |
| Music continues after docking | Use `/ipeel music`. **Stop** keeps both soundtracks quiet this session. Switch **Automatic music** to **Off** to return control to WoW. [Shared volume and recovery](SpotiFight.md#shared-volume) |
| Stop leaves the zone audible | Check for **WoW music may still play**. Review other players and the WoW Music setting. [What the warning means](SpotiFight.md#if-music-keeps-playing) |
| Off leaves an error in the player | Hover over the icon on the right. **Retry** asks SpotiFight to finish stopping or restoring Music settings. Verify the result in WoW. [Recovery](SpotiFight.md#if-music-keeps-playing) |
| SpotiFight is quiet | Check **Automatic music**, then **Play** (triangle). Check the current mix, WoW Music channel and any other player. [Test a bundled track](SpotiFight.md#if-the-room-goes-quiet). |
| Imported songs missing | Restart Forever after the [closed-client import](SpotiFight.md#bring-your-own-tracks). Look under Tracks. Keep your personal files private. |
| Labels or calls in an unexpected language | Run `/reload` after saving drafts. Compare [Current language and Chat templates](Controls.md#language-and-call-wording). Missing labels or unsupported fonts can fall back to English. |
| Partner won't reply | Open the current **Sweetheart** thread with partner texts enabled and finish the portrait choice. Fan club threads are read-only. [Message guide](Messages.md). |
| Missing special photo | Check the chosen portrait, partner texts and milestone photos. Look for the tenth K.O. in your partner's thread or album. A flawless finish requires 11 or more and zero confirmed deaths. Old Fan club threads receive no new entries. |
| No report on Guard Radio | Open [Apps → Guard Radio](Guard-Radio.md). Compare your personal killing blows with the scoreboard. Assists, a score already on the board when you joined and missing data do not generate new cases. |
| Photo missing | Open **Photos > Import help**. Reload cannot import a file. Check the game's Screenshots folder. Photos lists confirmations separately. Use the [offline import](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-camera-roll) to add actual thumbnails. |
| Queue report or final score seems wrong | Compare the [report](Queue.md) with native statistics and the final scoreboard. Include missing readings in the test result. |

## One launcher

The standalone launcher is visible by default. iPeel can use LibDataBroker and LibDBIcon when available or create a discoverable standalone button. No collector is required. When SMBHUD is active, its effective collection or suppression takes priority. The saved visibility and orbit return when the suite is inactive. An installed but inactive suite does not trigger suppression.

Test EllesmereUI and ElvUI separately. Check free placement, one collected icon, hidden preference, drag without activation and recovery after reload. Integration with a particular profile still needs a client check. [Track compatibility](https://github.com/LML-Studio/iPeel/issues/4)

[Report a reproducible problem](https://github.com/LML-Studio/iPeel/issues/new/choose) · [Keep sensitive evidence private](https://github.com/LML-Studio/iPeel/blob/main/SECURITY.md)
