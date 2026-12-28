# Interactive storyboard

[Open Farm](https://lml-studio.github.io/Pingfist/#AB) · [Try four queues](https://lml-studio.github.io/Pingfist/#queue) · [See the design studies](https://lml-studio.github.io/Pingfist/#styles)

The storyboard runs in your browser. All calls, alerts, targets, matches, timers and scores are simulated. You can try a difficult call without joining a team or sending chat. For the controls available inside Forever, see [First call](First-Call.md) and [Controls](Controls.md).

## Take the first call

1. Choose **Arathi Basin**. In **Studio**, inspect Farm on the map beside the portrait. In **Game size**, check that the portrait and actions stay together above the map.
2. With Farm selected, click **INC**, choose **2** under **Send help**, check **12** in **Exact count**, then click **Call exact**. Look for **Farm - 12 incoming, send 2!** in the portrait bubble.
3. Press **A** or click **Alert** to preview **Attack Mine!** from a teammate. Look for the brief horn card. Your own calls appear in the portrait bubble. Neither action sends anything outside this page.

[![Simulated Farm call shown in the portrait bubble](../media/sent.jpg)](../media/farm-call.gif)

The action row follows the objective named above it. On Arathi, choose your faction button in the bottom bar, then set **Local objective** to Stables. Select Farm manually and compare **Selected** with **Local**. Click **Local** to follow Stables again. **Nearby pressure** stays with the player throughout.

## Test your inputs

| Gesture | Result in the browser |
| --- | --- |
| Point at an icon or focus it with Tab | Read its short hint where you are looking. |
| Click a Warsong location or press Enter | Report the enemy flag carrier. |
| Right-click a Warsong location or press Shift + Enter | Request support for your carrier. On touch, hold for about half a second and release. |
| Click **Report** on Warsong | Switch between the carrier's position and heading. **ToT** means Top of Tunnel. |
| Hold Shift when confirming **INC** | Request two allies. Release Shift before confirming to restore your previous choice. |
| Press Esc | Cancel the count or dismiss the current layer. With nothing open in Game size, hide the panel. |
| Press **K** on the map | Simulate a personal killing blow. **A** and **K** are browser shortcuts. |

Click the Warsong title to change possession. Select **Unknown** and repeat the same report within three seconds to confirm it. A flag at home or on the ground blocks its carrier report. The browser can simulate targeting. Check [Battlegrounds](Battlegrounds.md) before trying a carrier action in the client.

## Read the portrait

- **Nearby pressure** compares nearby enemies and allies, including you. Click the gauge, choose **Critical**, then switch objectives. Try partial and unavailable readings too. The example counts do not establish a detection radius in Forever.
- **Heal** and **Dispel** preview nearby requests in `/say`. They share the two-call limit per five seconds. Reaching the limit leaves the K.O. tally unchanged.
- **K.O.** counts personal finishing blows in the simulated match. Try five hits for the stronger effect, then ten for flames. A pause longer than four seconds ends the short streak without clearing that total. Choose another battleground to start over.
- Click a pickup to change its observation. **~** indicates an estimate, **OK** means seen ready and **?** means unknown. An expired timer returns to **?**. On Warsong the two green leaves mark restoration huts. Each Berserker hut has its own timer.

## Move, fold and recover

Open **Settings** with the sliders at the top right. In **Display**, choose **Unlock layout**. Drag the portrait across the screen in **Game size**, then click the open padlock. It disappears once locked.

On the right half of the screen, look for left-facing chevrons on the left of the map. On the left half, look for right-facing chevrons on the right. The chevrons keep their orientation as the panel folds to the nearest edge. Drag the folded tab vertically or focus it and use the up and down arrow keys. A click restores the panel. The tab moves independently even while the layout is locked.

Use **Display** to fold, hide or disable the HUD, adjust width and opacity, restore the panel or center it. The separate launcher is draggable. Right-click it to reopen Settings. The optional **Demo shortcut** starts unassigned and works in Game size.

## Tune calls and effects

- Under **Display**, select **Customize 25 calls**. Pick a call, retain its required placeholders and check the sample before saving. **Restore default** loads the original text for review. Choose **Save** to keep it. The channel and cue follow the action.
- Under **Sound & effects**, adjust **Interface**, **Tactical calls** and **Killing blows** separately. **Warhorn** and **Charge** share a five-second sound cooldown. The preview uses public studio effects.
- Toggle portrait bubbles, impacts or ambient effects. **Center K.O.** lasts three seconds by default. Choose four or five seconds or **Off**. The mark is private and takes no clicks. **Reduce motion** keeps the feedback still. System motion preferences also apply.

## Compare the entry points

| Preview | What to check in Forever |
| --- | --- |
| **Show launcher** and **SMBHUD active this session** | One branded launcher, hidden while SMBHUD is active. Check that its position and visibility preference return afterwards. |
| **Options** → **Open Pingfist settings** | The Blizzard AddOns settings entry opens the custom panel. |
| **AddOns** | The activation list shows one emblem and a searchable branded title. |
| **Demo shortcut** | In the client, try `/pingfist` and the optional keybinding with the launcher hidden. |

Opening settings or restoring a panel should never announce anything to teammates. [Recovery](Troubleshooting.md) · [Native checks](Validation.md)

## Explore the queue simulation

The **PvP queue** button opens a fictional match history for your faction. Each **Wait** clock measures elapsed time. **Average** is a reference. **N/A** indicates a missing estimate.

1. Start on Warsong. Wait a few seconds and choose **+ Queue** to add Arathi.
2. Choose **+ Queue** → **All 4 BGs**. The first two clocks keep running. The other two start together.
3. Select the Arathi ticket, then filter **Overview** to Warsong. Check that the invitation still names Arathi.
4. Choose **Simulate invite**. Reopen the report from the clock. The three other tickets retain their waits.

[![Four simultaneous tickets above the Overview chart](../media/queues.jpg)](../media/queue.mp4)

The minus sign minimizes. Esc dismisses the queue chooser first, then minimizes the report. A ticket's cross removes that queue. The report's cross ends all simulated queues. Switching faction or starting an opening rehearsal also clears them.

On desktop, unlock the report at the portrait. Drag the heading to move it. Scroll over the heading or drag the lower-right grip to resize. The focused grip also accepts arrow keys. Narrow screens use a scrolling layout. This lock is independent of the tactical panel.

| View | What the sample measures |
| --- | --- |
| **Overview** | Wins divided by all tracked matches, including draws. Point to a chart marker for one of the latest twelve results. |
| **Session** | Matches, wins, losses, killing blows, deaths and other totals since the session began. Honorable kills and killing blows are separate measures. |
| **Records** | A finite K/D record needs at least one death. Deathless matches have a separate record. Overall K/D divides total killing blows by total deaths. |
| **Reputation** | Up to twenty recent results for the chosen battleground inform the **Wins only**, **Current pace** and **Losses only** estimates. |

Try **+ Add result** with 24 killing blows and zero deaths. Check **Records** for a deathless result. **New session** in **Session** resets the session totals and keeps records and reputation during this visit.

For a projection, divide remaining reputation by points per match and round up. At 4,440 points left and 300 points per match, the result is 15 games. The slider mixes gains from wins and losses using a hypothetical win rate for decisive matches. Missing samples can make an estimate unavailable.

Reloading restores the sample profiles and clears added matches and simulated queues. [The native report](Queue.md) uses different controls and saves local records.

## Compare Quiet Hours phones

**[Twenty new phones, one familiar home screen](https://lml-studio.github.io/Pingfist/playbook/#121).** The portrait tracks your current streak beside your match total. Try **Next tier**, then **Death**. In Warsong, **Protect** sends one practice call. **Map** only shows the 17 enemy carrier positions when you need them.

[![Quiet Hours studies showing a character card, streak meter, side keys, team messages and tactical dock](../media/alpha/Playbook-V.jpg)](https://lml-studio.github.io/Pingfist/playbook/#121)

Try [Ready Reply](https://lml-studio.github.io/Pingfist/playbook/#132) to answer an ally, [Keepsake](https://lml-studio.github.io/Pingfist/playbook/#137) to make a practice selfie your wallpaper, or [Meet Again](https://lml-studio.github.io/Pingfist/playbook/#140) to invite a saved Duo teammate. Profiles, photos, Wuber and all invitations are simulated. The add-on stays unchanged.

Open **All 140**, then **121 - 140**. Try the four K.O. steps at 3, 5, 10 and 20 in one life. A death keeps the total. The side keys call Heal and Dispel even with the phone docked. There is no nearby meter on these screens.

Open Duo and activate the practice profile. Like Vesper, add a friend and reload. Test one online invitation and an offline contact. The app remembers sample friends and direct messages in this browser. Camera saves clean artwork after its countdown. Pictures disappear on reload unless exported. Use fictional text. No request reaches a player, camera or game client.

## Try an everyday phone

Open [Volume IV](https://lml-studio.github.io/Pingfist/playbook/#101) or choose **All 140**, then **101 - 120**. The upper left switch calls for a heal. The lower one requests a dispel. Both work from Home, an app or the dock. Test each with the phone locked and check that the two newest calls appear without waking it.

[![Five Pingfist homes with a widget stack, focus mode, flower clock, grouped notifications and a dot clock](../media/alpha/Playbook-IV.jpg)](https://lml-studio.github.io/Pingfist/playbook/#101)

Tap a notification to open the phone. Tap the bottom gesture bar to return to Home. Edit the messages and sound level in **Settings**. Tap the right button to dock or hold for three seconds to close. Reopen with the practice minimap icon or the simulated `/pingfist` command.

Try [Afterglow](https://lml-studio.github.io/Pingfist/playbook/#107) with one hand, [Call Shade](https://lml-studio.github.io/Pingfist/playbook/#111) for grouped alerts and [Wide Angle](https://lml-studio.github.io/Pingfist/playbook/#118) for resizable widgets. The [comparison guide](https://github.com/LML-Studio/Pingfist/blob/main/docs/PLAYBOOK.md) covers every layout. All calls and character data are simulated.

## Try a tactical phone

[Volume III](https://lml-studio.github.io/Pingfist/playbook/#81) opens on Warsong Gulch. Tap **Dock** to leave the two latest notifications at the bottom of the practice area. Tap the visible part to return to the launcher.

[![Five phones showing a call timeline, a stained glass dial, pinball controls, floating islands and a K.O. finish line](../media/alpha/Playbook-III.jpg)](https://lml-studio.github.io/Pingfist/playbook/#81)

1. Press **Protect** for one support message. Choose **Enemy FC** and pick a landmark to share the enemy carrier's location. Escape cancels. **Heal** and **Dispel** work from every app.
2. On the other three battlegrounds, tap the site name to change targets. **Call** keeps the current target. Read the available orders again after changing control.
3. Simulate an **Ally call**. Open Chat to see allies on the left and your own messages on the right. Compare [Wicklight](https://lml-studio.github.io/Pingfist/playbook/#87), which remembers one message per ally, with [Split Signal](https://lml-studio.github.io/Pingfist/playbook/#83), which holds the nearby counts with a call.
4. Open PvP stats and reputation for sample progress. In Settings, change a message. Volume III keeps the earlier side volume keys. Hold the side power key for three seconds to close the phone, then tap the simulated minimap icon or type `/pingfist` and press Enter in the practice field.

## Compare complete HUDs

[Playbook Volume II](https://lml-studio.github.io/Pingfist/playbook/#31) opens with fifty complete layouts. [Volume I](https://lml-studio.github.io/Pingfist/playbook/#01) keeps the original portrait strip. The **All 140** gallery filters to any of the five collections. Save at least two, use **Next pick** to try the same call in each, then **Compare** for a side-by-side view. Your picks stay in this browser when local storage is available.

1. Try [Glasswing](https://lml-studio.github.io/Pingfist/playbook/#43) on Darkspear. Read the location on each wing before trying Help. Press **Flip control** to change the selected location.
2. In [The Night Watch](https://lml-studio.github.io/Pingfist/playbook/#39), choose Tower and use **Pressure** to try four groups. The bell suggests a call. The nearby counts always refer to the player.
3. Use [Blind Spot](https://lml-studio.github.io/Pingfist/playbook/#50) to see how folding affects the screen. Cycle **Arena**, **Daylight** and **Night** to check contrast. Test **Game size**, both support buttons, **K.O. +1** and two personal pickups.

[Study notes, design review and individual links](https://github.com/LML-Studio/Pingfist/blob/main/docs/PLAYBOOK.md). All exercises are private browser simulations. Choosing a HUD leaves the layout in Forever unchanged.

## Review a design

Open **Fieldbook** for the current terrain, **Routes**, **10 ideas** and **Sources**. Compare the 40 panels in **Styles** with study 26, **Counterattack**. **Names** preserves the 36 naming proposals. **My notes** can export and import your review. Your own text stays in its original language.

[How data stays local](Architecture.md) · [Validation checklist](Validation.md)
