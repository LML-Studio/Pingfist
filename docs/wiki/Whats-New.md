# What's new in iPeel

Use `/ipeel whatsnew` to open the illustrated release notes. Choose a picture to see the story. Switching pictures stays local. It never searches for drivers, contacts a mage or joins a market.

Drag the title to move the tablet. Scroll over the title, use the size buttons or drag the lower right corner to resize it. The padlock holds the layout in place. Minimize keeps the current picture and the checkbox state. Click the small banner to return.

Choose **Got it**, the fingerprint, the close button or Escape to dismiss the edition. **Don't show again for this version** starts unchecked for a new edition. Leave it clear to see the tablet again on login or reload. Check it before closing to hide only this version across your account. The next version returns automatically. You can always reopen it manually.

## First look after an update

Stay on Home in town with the phone awake. When the world is ready, a new partner's first greeting can arrive from five seconds onward. The phone gives its usual two pulses about six seconds after loading. The tablet follows about four seconds later. An existing partner does not send a new introduction at every login.

An open app, a queue or an invitation can delay the tablet. It retries for about a minute, then waits for a return to Home. Combat and battlegrounds take priority. If combat interrupts the tablet, the edition stays unread. The compact guide and Daily Crit keep their own shortcuts.

## Field check

1. Compare login and `/reload` in town. Time from the end of the loading screen. Check that the buzz plays once. A later trip through a portal must not replay it.
2. Check audio off with motion on, then audio on with **Reduce motion** enabled. Neither choice should change the other.
3. Switch between all four illustrations. Move, resize, lock, minimize and restore. Confirm the [PvP report](Queue.md) retains its own placement and its results.
4. Close the tablet with the box checked. Reload and check that only the phone wakes. Use `/ipeel whatsnew`, uncheck the box and close. Reload on a quiet Home screen and check the tablet returns.

## Updating the edition

Edit the four entries in `edition` near the end of [Dashboard.lua](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Dashboard.lua). Each entry supplies a short tab label, an accent, existing artwork, two headline lines and three lines of body text. Keep [Core.lua](https://github.com/LML-Studio/iPeel/blob/main/iPeel/Core.lua) and the [manifest](https://github.com/LML-Studio/iPeel/blob/main/iPeel/iPeel.toc) on the same version when releasing. Reusing a version will preserve dismissals for that edition. The [startup test](https://github.com/LML-Studio/iPeel/blob/main/tests/wake.lua) covers the phone cue.

The [edition test](https://github.com/LML-Studio/iPeel/blob/main/tests/edition.lua) covers eight startup and dismissal cases, including an account that hid the previous edition.
