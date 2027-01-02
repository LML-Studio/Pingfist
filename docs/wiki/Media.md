# Media and Camera

## Apps

Open **Apps** on Home or use `/ipeel apps`. Your wallpaper stays visible behind eight icons. The old `/ipeel media` shortcut still opens this folder. Tap the wallpaper outside the folder to return Home. [Earlier seven-icon layout](../media/city/apps.png) · [Light theme](../media/city/apps-light.png) · [Earlier four-icon folder](../media/dispatch/apps-dusk.png) · Offline examples

| Icon | Where it leads |
| --- | --- |
| Yellow cab | [Taxi](Taxi-and-DoughDash.md). Compare summon fares or offer a ride from your location. In town, **Call → Call a taxi** also gets you there. |
| Red D | [DoughDash](Taxi-and-DoughDash.md#doughdash). Order water and food or run a mage kitchen. |
| Green waves | [SpotiFight](SpotiFight.md). Choose a mix, build a queue or import your own tracks. |
| Bright K | [KekTok](Media.md#kektok). Watch a cat dispute a portal toll. |
| Hammer | [BonkBay](BonkBay.md). Compare offers or offer your services to your group or the optional market. |
| Clam | [ClamCents](ClamCents.md). Check your wallet and last recorded character balances. |
| Newspaper | [Daily Crit](Daily-Crit.md). Read the bundled edition or turn to Tavern Talk. |
| Gold shield | [Guard Radio](Guard-Radio.md). Read the guards' latest report on your PvP killing blows. |

[The login check](Taxi-and-DoughDash.md#the-first-search), Taxi and DoughDash can ask real drivers or mages for offers. The outdoor [street map](Street-Map.md) can also search for drivers. Disable standalone Soulber before using them. Check [what you share](Taxi-and-DoughDash.md#what-you-share) and verify all trades in WoW. For a private rehearsal use the [browser demo](Storyboard.md).

## KekTok

[Watch for the controls](../media/city/kektok.png) during a loop. The player tries to keep a picture on screen while the next sheet loads. [KekTok playback report](https://github.com/LML-Studio/iPeel/issues/90) If a flash or freeze survives, record the clip, whether it was the first loop, the action just before it and whether the progress bar kept moving. [What to check in Forever](https://github.com/LML-Studio/iPeel/blob/main/docs/PLAYTEST.md#city-checks)

Open **Apps → KekTok** or type `/ipeel kektok` in phone mode. The old `/ipeel wartalk` shortcut still works. CaptainVolley, GearFever and NightGrind lead the feed. Each film lasts six seconds. FlipWhisk's pancake lands next.

- **For You** has 23 local shorts. Swipe vertically, use the wheel or tap the arrows. Watch a pancake land, inspect a goblin roadster, ask an alchemist about invisibility and catch a runaway cart.
- **Tap the scene** to pause or play. **Double-tap** to like without leaving the clip. The heart also toggles your like.
- **Tap the portrait** to follow or unfollow its creator. **Following** shows their clips. The bookmark adds or removes a clip in **Saved**. Removing the last clip returns you to **For You**.
- **Tap the caption or speech bubble** for three comments. Close with the cross or Back to return to the same moment. These characters, comments and popularity counts are fictional. Likes, follows and bookmarks last for this session. No player receives a notification.
- **Settings → Reduce motion** starts each clip as a still. Tap the scene once to play just that clip. Your global preference stays on. Docking or leaving stops playback. Reopening the app clears a manual pause.
- **After a loading screen**, a playing clip should continue and a paused clip should stay paused. If a new scene is blank after updating, restart Forever once to let it discover the new files. If it still fails, note the clip number, footer text and whether the progress bar moves.

[![Offline sample of a KekTok clip, a pancake toss by FlipWhisk.](../media/one/kektok.png)](../media/one/kektok.png)

[Read the comments](../media/one/comments.png) · [Check the controls](Troubleshooting.md) · [Play music while docked](SpotiFight.md)

On the previous KekTok build the player saw clips 1 to 7 move, reported controls disappearing until interaction and suspected clip 8 was still. The current build needs a fresh check. With **Reduce motion** off, watch the cat in clip 11 (formerly 8) travel from the [lower portal](../media/one/portals.png) to the [upper portal](../media/one/portals-later.png). These two frames come from the offline simulation. Confirm movement in the scene and check the controls before touching them. A moving progress bar alone cannot prove the clip is moving.

## Camera

1. Find your game's **Toggle UI** key first. Stand somewhere safe, outside combat. Frame the shot with your game camera.
2. Open [Camera](../media/one/camera.png). The grid is a framing guide. WoW captures the full game screen. Use **Flip** to change modes when available. **Scenery** keeps your view. For **Selfie**, start directly behind your character. The camera turns around for the shot if the client allows it. Use Scenery and frame yourself manually if needed.
3. Press **Take photo**. The HUD hides during the three-second countdown. Use **Cancel** before the shot to back out. Hold still until the HUD and camera return.
4. Check **Photos** for a confirmation and `_forever_/Screenshots` for the actual picture. If automatic capture is unavailable, use WoW's screenshot key. If the HUD stays hidden, press **Toggle UI** and stop camera testing.

The session log can show six recent confirmations. A confirmation records time and mode. It cannot open the screenshot file. To see thumbnails, [import selected pictures with WoW closed](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-camera-roll). Reopen **Photos** after restarting Forever. Look in **Partner album** for [fictional attachments](Messages.md) instead.

[Get back to Home](Home.md) · [Fix missing photos](Troubleshooting.md) · [Phone layout](Arcade-and-Layout.md)
