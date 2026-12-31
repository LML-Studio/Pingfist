# Troubleshooting

| Symptom | First check |
| --- | --- |
| Missing from Esc → AddOns | Close the client and verify `Interface/AddOns/iPeel/iPeel.toc`. Restart Forever after adding a folder or new media. [Installation](Installation.md) |
| Older settings appear missing | Check the account and character saves against the scoped [migration guide](Installation.md#moving-from-pingfist). Preserve both copies. |
| Phone missing or compact panel shown | Try `/ipeel phone`. Check **Esc → Options → AddOns → iPeel** for recovery and launcher visibility. |
| Placement or scale makes controls unreachable | Try **Settings → More settings → Reset size and position** for just the phone and dock. If unreachable, `/ipeel reset` or **Recover panel positions** also resets panel layout, opacity and lock. |
| Command already owned | Try `/ipeelui`, native Options or **Toggle iPeel** in Key Bindings. |
| Call says **No signal** | Check that you are inside a supported field with a known, active phase. Outside it, the crossed bars are normal. Use the [private exercise](First-Call.md) to rehearse. |
| Missing in-phone keys | Open **Call** on the phone in a supported battleground. If you entered in combat, the game can delay button setup until combat ends. The layout lock does not control sending. |
| No line in team chat | Left-click one useful location in **Call**. Right-click asks for a raid warning and needs the appropriate role. Check the battleground chat tab with a teammate. No automatic retry. |
| Soulber or DoughDash unavailable | Disable the standalone Soulber preview and restart Forever. Open **Apps** on the phone. Check [installation](Installation.md) if the folder still says Media. |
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
| Music continues after docking | Use `/ipeel music`, then **Stop** for this session or **Turn off** to disable it. [Shared volume](SpotiFight.md#shared-volume) stays at its last applied value. |
| SpotiFight is quiet | Check **Turn on**, active mixes and WoW sound settings. [Test a bundled track](SpotiFight.md#if-the-room-goes-quiet). |
| Imported songs missing | Restart Forever after the [closed-client import](SpotiFight.md#bring-your-own-tracks). Look under Tracks. Keep your personal files private. |
| Labels or calls in an unexpected language | Run `/reload` after saving drafts. Compare [Current language and Chat templates](Controls.md#language-and-call-wording). Missing labels or unsupported fonts can fall back to English. |
| Partner won't reply | Open the current **Sweetheart** thread with partner texts enabled and finish the portrait choice. Fan club threads are read-only. [Message guide](Messages.md). |
| Missing special photo | Check the final personal total, confirmed deaths and partner setting. Ten K.O.s qualify for a fan photo with cheers on. A flawless finish requires 11 or more. |
| Photo missing | Open **Photos > Import help**. Reload cannot import a file. Check the game's Screenshots folder. Photos lists confirmations separately. Use the [offline import](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-camera-roll) to add actual thumbnails. |
| Queue report or final score seems wrong | Compare the [report](Queue.md) with native statistics and the final scoreboard. Include missing readings in the test result. |

## One launcher

The standalone launcher is visible by default. iPeel can use LibDataBroker and LibDBIcon when available or create a discoverable standalone button. No collector is required. When SMBHUD is active, its effective collection or suppression takes priority. The saved visibility and orbit return when the suite is inactive. An installed but inactive suite does not trigger suppression.

Test EllesmereUI and ElvUI separately. Check free placement, one collected icon, hidden preference, drag without activation and recovery after reload. Integration with a particular profile still needs a client check. [Track compatibility](https://github.com/LML-Studio/iPeel/issues/4)

[Report a reproducible problem](https://github.com/LML-Studio/iPeel/issues/new/choose) · [Keep sensitive evidence private](https://github.com/LML-Studio/iPeel/blob/main/SECURITY.md)
