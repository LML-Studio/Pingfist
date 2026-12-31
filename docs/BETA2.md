# iPeel beta 2 field guide

**WoW Forever 1.60.1.71619 · Interface 16001** · [Test build](INSTALL.md) · [Rehearse in a browser](https://lml-studio.github.io/iPeel/phone/) · [Human review](https://github.com/LML-Studio/iPeel/issues/53)

[Home](media/native/home.png) · [Settings](media/native/settings.png) · [Contacts with partial identity](media/native/contacts.png) · [Recent messages](media/native/threads.png) · [Live field check](media/native/check.png)

## From the first walk around town

During the previous beta review, a daily alarm appeared, could be dismissed and could be switched or removed. Stopwatch laps and controls worked. Music was a placeholder in that build. [SpotiFight](wiki/SpotiFight.md) came later. The phone logged both camera modes. The player saw an abrupt camera turn, no thumbnails, missing contacts and an identity warning while out of combat. This was a town review. The current build still needs its own in-game check.

| Report | Decision | Reproduce the check |
| --- | --- | --- |
| [Home and navigation](https://github.com/LML-Studio/iPeel/issues/68) | Lock beside the realm, slimmer side keys, independent dock placement, full notification highlights and a smoother timer face. Scroll Settings as one list. | Unlock, move by the top strip and use the wheel. Repeat docked, relock, wake and verify both sizes. Click signal bars without covering the time. |
| [Addresses and Match](https://github.com/LML-Studio/iPeel/issues/69) | Read each available roster separately. Keep the pink Match card hidden until explicit consent. Use the Forever character name and realm fallbacks. | Outside combat, compare available WoW, Battle.net and guild entries with the game. If Match cannot start, note only the missing capability in Field check. |
| [Camera](https://github.com/LML-Studio/iPeel/issues/70) | Set up the view before counting, remove zero and the overlay before requesting a screenshot, hold the frame for one more second. | Stand still, try Cancel and check both game files. Confirm the view and UI return. See the private import below. |
| [Messages](https://github.com/LML-Studio/iPeel/issues/71) | One conversation list with a separate dated field, Announcer, named fictional sender and recent contacts. | Open a message, return, open a different thread and verify the correct draft and destination. Check History before the match. |
| [Stats and evidence](https://github.com/LML-Studio/iPeel/issues/72) | Inspect the scoreboard, session pace, rank and recent trends. Keep a single optional local diagnostic. | Compare the visible results and current field snapshot after one complete match. |

### Twelve apps at a time

Home and each add-on page share the wallpaper, status bar, four shortcuts and bottom grip. Swipe between pages. Thirteen installed shortcuts take two extra pages. Twenty-five take three. Each add-on still owns its button and settings. Some unmapped buttons can only explain where to find the original action. Inside an app the dock yields to the content. Use the upper-left chevron to return.

### Who actually sent that?

The active field collects your iPeel calls, team messages you submit through the app and compatible incoming alerts. A local request cannot prove delivery. The phone does not copy the entire game's chat. **Messages → History** controls saved team history. By default it keeps the text without sender labels. Typed text can contain sensitive information. Direct conversations are session-only. The Announcer and named partner are private fiction. Messages shows up to 20 conversations of up to 20 entries. Existing partner photos and saved Match contacts have separate controls. Keep character files private.

## One match in Forever

1. Before joining, use `/ipeel fieldcheck` in phone mode. Pick **Record next match**. The check starts off. If a previous check is saved, read it before confirming deletion. You can cancel an armed check.
2. In preparation, compare the field and controls. In combat, make a useful call only if one is needed. For Arathi try **Call → INC → Blacksmith → 3**. Map starts from a pin. If the point alone defines a report, like a known enemy carrier position in Warsong, it can send on that tap. Otherwise choose the order and any required count. The final choice returns Home when accepted. Back from the map sends nothing.
3. Play normally through the result. If available, compare the personal score, death reset, pickup timers and actual team receipt. Note the final scoreboard. Do not reload mid-match. Leave the field, open **PvP Stats → Rank** and compare **Messages** with the field you just left.
4. Open **Field check**. A completed check should say **Saved**. A departure without a confirmed result, a stop or an interrupted recording may be partial. Log out normally so the client writes the character save.

**Private review.** Run the [offline reader](../tools/read-field-check.py) against that character's own saved file after logout. The tool reads plain data. It never runs the file as Lua.

```text
python -B tools/read-field-check.py "<character SavedVariables folder>/iPeel.lua"
```

One check stores up to 180 samples for at most two hours. It reuses existing readings and records changes or a minute heartbeat. It keeps the entry and latest changes if full. It has no chat text, player IDs, coordinates or network upload. The reader reports phases, readable objective changes, personal credit sources, call counts, score and rank snapshots. Pickup counts measure samples with an active timer. A null value is unknown. Record the client build, revision, field and observed mismatch in the [review register](https://github.com/LML-Studio/iPeel/issues/53). Never attach the save itself.

## Is the next rank really eight games away?

[Results](media/native/performance.png) · [Rank](media/native/rank.png) · [Compare](media/native/scenarios.png) · [Trends](media/native/trends.png) · [Maps](media/native/fields.png)

Choose **Session**, **iPeel** history or **Forever** character totals. Each source stands alone. On Results, tap the ring to switch between wins and losses. Draws count as losses. Trends lets you select a single logged game. Maps narrows the view to one battleground.

Rank uses the session's measured gains under comparable bonus conditions. The rounded win and loss mix must actually reach the points left. With 960 RP left, 165 RP per win and 30 per loss, five wins and three losses yield 915. The estimate moves to nine matches with six wins and three losses. **Compare rank scenarios** uses local history and marks assumptions with a tilde. Missing samples, a weekly limit or maximum rank can prevent an estimate. A single game cannot establish both sides of the forecast.

## Private camera roll

WoW owns the original files in `_forever_/Screenshots`. In-game Lua can request a screenshot and record its confirmation, but cannot directly enumerate and display the resulting files. [WoW Photographer](https://www.curseforge.com/wow/addons/wow-photographer) describes a similar boundary. The phone separates the latest six confirmations this session from imported images and the illustrated partner album.

The optional [Windows importer](../tools/import-photos.py) needs Python 3.10+, FFmpeg and ffprobe. Close all game clients. Back up `iPeel/LocalPhotos.lua` and `iPeel/Media/Local` together before upgrading or changing the roll. From the repository root, pass exact WoW screenshot basenames in chronological order. Replace the sample values below. Run once to preview, then add `--apply` to write.

```text
python tools/import-photos.py "<path to _forever_>" "WoWScrnShot_010126_120000.jpg"
```

The importer leaves originals untouched. It indexes the latest 20 unique selections, makes local textures and verifies their bytes. Older unlisted textures may remain on disk. On the next launch, open **Photos**, scroll the tiles, tap one, switch between fit and fill, swipe sideways or pull down. Imports are shared by characters using the installation. Never share your installed folder. The public test ZIP contains an empty index and no personal photos.

## Acceptance boundary

Images in this guide are test renders from the native Lua frame definitions. They show the intended layout with synthetic data. The [browser](PHONE.md) uses examples. Neither proves live client rendering, contact visibility, screenshot framing, chat receipt or rank rewards. [Check the source and tests](PARITY.md) before recording a new result.
