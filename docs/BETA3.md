# iPeel pocket studio

**WoW Forever · 0.9.0-beta.3 · 1.60.1.71619 · Interface 16001**

[Try the interactive phone](https://lml-studio.github.io/iPeel/phone/) · [Install](INSTALL.md) · [Town and field checks](PLAYTEST.md) · [Native evidence](https://github.com/LML-Studio/iPeel/issues/53)

The second town review confirmed that Contacts populated and that the selfie sequence appeared to work in beta 2. Reloading did not turn a capture into an imported photo. Everything below describes the beta 3 implementation and its test plan. Images show the real Lua layouts rendered offline with synthetic fixtures. Font metrics, textures, latency, sound mix and combat behavior still need Forever.

## One phone, two voices

[First choice](media/native/selector.png) · [Welcome](media/native/welcome.png) · [Match tip](media/native/matchtip.png) · [Queue tip](media/native/queuetip.png) · [Preferences](media/native/personalities.png)

1. Wake a new phone, stay on Home and open the fictional greeting. Pick one of 16 named adults across eight races, or skip partner texts. Confirm the portrait. Existing choices, disabled texts, history and pending results survive the upgrade. An existing setup can go straight to the partner settings.
2. **Personality** follows the selected portrait by default. Choose Feminine or Masculine independently. One voice rehearses a casual selfie until she needs a priest. The other treats a stats date like a training montage. Each has a separate introduction, Match jokes, queue invitations, K.O. cheers and 20 post-match lines in each of four bands. The saved voice stays with the text. Old texts keep their original wording. The portrait and personality say nothing about the person playing.
3. Leave the phone on Home. A Match tip is eligible about three minutes after confirming the choice. It never enables discovery. In an active queue, a stats invitation can appear after eight seconds. Guides are spaced by at least 30 seconds and the queue reminder has a 15-minute cooldown. Invitations, combat, an open app and the report defer or suppress prompts. Disable **Match & queue tips** separately. No guide automatically opens a report or sends anything.
4. A chat now reads as incoming and outgoing bubbles. Tap a separate attachment to inspect it. Recent whispers remain session-only. The partner archive keeps 20 results and up to four separate guide entries. Replies follow total finishing blows at 0, 1 to 4, 5 to 10 and 11 or more. A death cools the meter. It does not erase match credit.

## Numbers with a view

[![Inspect an outcome on the iPeel tablet](media/native/tablet-overview.png)](media/native/tablet-overview.png)

- On **PvP Stats**, use Results, Rank, Trends and Maps. Check the source before comparing. Session uses recent play, iPeel uses its own ledger and Forever depends on available character statistics. Open the tablet explicitly. Inspect [session](media/native/tablet-session.png), [records](media/native/tablet-best.png), [reputation](media/native/tablet-rep.png) and [rank](media/native/tablet-rank.png). The report retains queue selection, filters, resize, lock and its minimized clock.
- **Factions** opens four illustrated routes. Choose next standing or Exalted. Open [Progress](media/native/faction-progress.png), [Forecast](media/native/faction-forecast.png) and [History](media/native/faction-history.png). Compare wins only, measured pace and losses only. The sample covers up to 20 recent results for that field. A different faction or an unreadable award leaves a gap. A measured zero counts. No positive rate means no prediction. Estimated games round up. A fresh jump to the tablet opens the selected reputation. A minimized report resumes its previous state.
- In phone mode a queue should never steal the screen. [Read the calculations](wiki/Queue.md). The compact view remains a separate fallback.

## Three pictures, zero uploads

[Hidden](media/native/match.png) · [Story](media/native/discover.png) · [Album](media/native/match-album.png)

Match starts hidden at login. Opting in shares a character name, class, level, goal, group status, short bio and, when available, a race and appearance code via logged add-on messages. Guild and group members with a listener can read these fields. A direct offer also shares them with the intended contact. Keep personal details out of the bio. Hiding stops discovery. A remote card can take 95 seconds to expire.

Swipe or tap the art to change pictures. Tap the bio for all three and the full note. Swipe the bio or use **Pass** and **Like** to decide. Mutual interest still requires a separate tap to whisper, invite or save a name. The roster contains only eligible opt-in players in game. The [storyboard](PHONE.md) supplies fictional practice cards.

- The 25 local sheets contain 20 scenes each. Sixteen sets cover character appearances, nine cover class life. A profile draws two different character scenes and one class scene. This shared library avoids shipping a separate set for every combination. Selection varies by profile and discovery session, then stays stable as you browse.
- An optional seven-byte appearance tag fits inside the existing 144-byte note field if the note uses at most 137 bytes. Older readers may show that tag. A longer note, missing appearance or older profile gets three different class illustrations. No screenshot, texture or partner preference travels over the wire.
- The 500 scenes take 13,136,500 bytes in game. The phone samples one cell at a time from BC1 textures. Only the storyboard uses WebP. [Rebuild the artwork](../tools/match-blp.py) with Pillow 12 if needed.

## Private camera roll

**A shutter confirmation records a capture.** WoW saves the picture in its Screenshots folder. A UI reload does not convert or register that file. No automatic folder scans, background service or uploads.

1. Close every WoW client. Use Windows with Python 3.10 or newer, Tk, FFmpeg and ffprobe on PATH. Keep the full source checkout available. The public add-on ZIP contains no desktop programs.
2. Double-click [Camera Roll.pyw](../tools/Camera%20Roll.pyw) in the tools folder. Choose one to twenty original WoWScrnShot files from the Forever Screenshots folder. Review the selection. Cancel leaves the roll untouched.
3. Confirm. The picker backs up the previous index under **iPeel Camera Rolls** in your user folder and converts selected files into private textures. Restart Forever and open **Photos**. The latest 20 imports are visible to every character using that installation. Removing an item from the visible roll leaves the source file and older textures intact.
4. Keep **LocalPhotos.lua** and **Media/Local** together before updating. Restore a previous index only with WoW closed and the matching textures in place. Never commit these files. The [command-line procedure](BETA2.md#private-camera-roll) is still available using the matching version of the tool.

## Sound check

Keep game and device volume fixed. Try the same tap in **Full** and **Soft**, then check that **Off** is silent. The studio click is louder. The game mix and other add-ons stay under player control. Public builds contain only studio effects. Private replacements stay local.

## Where to continue

The [handoff](HANDOFF.md) links the active code, [automated checks](../CONTRIBUTING.md) and [release criteria](roadmap.md#release-decision). One private [field check](BETA2.md#one-match-in-forever) can collect useful evidence. Keep the saved file, names and chat local. No release candidate until the open native review is complete.

Design references informed the conversation hierarchy, separate photo surfaces and the split between browsing a picture and choosing a person. See [Apple Messages](https://support.apple.com/en-gb/104982), [Google Messages](https://www.android.com/google-messages/), [Samsung Messages](https://www.samsung.com/au/support/mobile-devices/send-text-message/) and [Tinder profile navigation](https://www.tinderpressroom.com/tap-into-a-new-look-on-tinder). The artwork and controls belong to this project.
