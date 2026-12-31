# Media and Camera

## Apps

The native [Apps folder](../media/apps/apps.png) contains **KekTok**, **SpotiFight**, **Soulber** and **DoughDash**. The browser demo and older screenshots show the earlier folder. Disable the standalone Soulber add-on for this build. Each app uses the phone's own back arrow. Use the home grip to leave.

**Soulber** groups listings by destination. Compare driver, fare and queue, select one, then confirm your request. A search for multiple drivers contacts up to three, one at a time. Dispatch manages the warlock's price, crew and queue. Only the game can complete a summon or trade. Verify the payment contact and amount in the trade window.

**DoughDash** shows each mage's current zone and service fee. Choose a kitchen, select a usable rank, then add stacks of food and water. One order uses one rank per type, up to six stacks of 20 items in total. The fee covers the whole order. Review the cart before confirming. A mage can use **Kitchen** to set a price in silver and choose **Travel anywhere at no extra cost**. Otherwise the offer is local. Accept an order to begin a manual handoff. Check the items and money on both sides.

Opening either new app starts discovery through game channels. A pending ride can reconnect on login. The menu shows the mage's zone and an order shares its delivery zone. Sharing precise positions is off by default. Older Wuber clients have limited rank and travel information. Verify their terms by whisper. A zero-price kitchen is visible to other iPeel clients only. [Test checklist](Validation.md)

[Music library](../media/apps/open-world.png) · [SpotiFight player and private music](SpotiFight.md) · [Camera](Media.md#camera)

## KekTok

Open **Apps → KekTok** or type `/ipeel kektok` in phone mode. The old `/ipeel wartalk` shortcut still works. The first chef has a frying pan, a pancake and an alarming amount of faith in his hat.

- **For You** has 20 local shorts. Swipe vertically, use the wheel or tap the arrows. Watch a pancake land, inspect a goblin roadster, ask an alchemist about invisibility and catch a runaway cart.
- **Tap the scene** to pause or play. **Double-tap** to like without leaving the clip. The heart also toggles your like.
- **Tap the portrait** to follow or unfollow its creator. **Following** shows their clips. The bookmark adds or removes a clip in **Saved**. Removing the last clip returns you to **For You**.
- **Tap the caption or speech bubble** for three comments. Close with the cross or Back to return to the same moment. These characters, comments and popularity counts are fictional. Likes, follows and bookmarks last for this session. No player receives a notification.
- **Settings → Reduce motion** starts each clip as a still. Tap the scene once to play just that clip. Your global preference stays on. Docking or leaving stops playback. Reopening the app clears a manual pause.
- **After a loading screen**, a playing clip should continue and a paused clip should stay paused. If a new scene is blank after updating, restart Forever once to let it discover the new files. If it still fails, note the clip number, footer text and whether the progress bar moves.

[![Offline sample of the first KekTok clip, a pancake toss by FlipWhisk.](../media/one/kektok.png)](../media/one/kektok.png)

[Read the comments](../media/one/comments.png) · [Check the controls](Troubleshooting.md) · [Play music while docked](SpotiFight.md)

On the previous KekTok build the player saw clips 1 to 7 move, reported controls disappearing until interaction and suspected clip 8 was still. The current build needs a fresh check. With **Reduce motion** off, watch the cat in clip 8 travel from the [lower portal](../media/one/portals.png) to the [upper portal](../media/one/portals-later.png). These two frames come from the offline simulation. Confirm movement in the scene and check the controls before touching them. A moving progress bar alone cannot prove the clip is moving.

## Camera

1. Find your game's **Toggle UI** key first. Stand somewhere safe, outside combat. Frame the shot with your game camera.
2. Open [Camera](../media/one/camera.png). The grid is a framing guide. WoW captures the full game screen. Use **Flip** to change modes when available. **Scenery** keeps your view. For **Selfie**, start directly behind your character. The camera turns around for the shot if the client allows it. Use Scenery and frame yourself manually if needed.
3. Press **Take photo**. The HUD hides during the three-second countdown. Use **Cancel** before the shot to back out. Hold still until the HUD and camera return.
4. Check **Photos** for a confirmation and `_forever_/Screenshots` for the actual picture. If automatic capture is unavailable, use WoW's screenshot key. If the HUD stays hidden, press **Toggle UI** and stop camera testing.

The session log can show six recent confirmations. A confirmation records time and mode. It cannot open the screenshot file. To see thumbnails, [import selected pictures with WoW closed](https://github.com/LML-Studio/iPeel/blob/main/docs/INSTALL.md#private-camera-roll). Reopen **Photos** after restarting Forever. Look in **Partner album** for [fictional attachments](Messages.md) instead.

[Get back to Home](Home.md) · [Fix missing photos](Troubleshooting.md) · [Phone layout](Arcade-and-Layout.md)
