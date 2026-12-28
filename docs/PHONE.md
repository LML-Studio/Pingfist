# Battleground phone · Design review

[Open the phone](https://lml-studio.github.io/Pingfist/phone/) · [Try a name](https://lml-studio.github.io/Pingfist/phone/#names) · [Compare archived studies](https://lml-studio.github.io/Pingfist/phone/#archive) · [Native migration](https://github.com/LML-Studio/Pingfist/issues/53)

The phone is the design to review. The [Lua alpha](LOCAL-ALPHA.md) still uses a compact map. The [140 studies](PLAYBOOK.md) explain the alternatives, including [Green Valley](https://lml-studio.github.io/Pingfist/playbook/#125) and its pickup timers. The palette and arcade framing of study 26 no longer constrain the phone.

[![Current phone studio](media/phone/studio.jpg)](https://lml-studio.github.io/Pingfist/phone/)

## Two ways to warn a team

Start in Arathi Basin with the default English wording. Use a new browser profile if you want to avoid overwriting earlier custom text.

1. Choose **Call → INC → Blacksmith → 3**. Confirm one **INC Blacksmith ×3!** in Messages. A list opens inside Call. No map, reinforcement question or extra confirmation is needed.
2. Choose **Map → Blacksmith → INC → 3**. Expect the same text once more. The order of your first two choices is the only difference.
3. Change the template in **Settings**, keeping `{place}` and `{count}`. Try Farm through both paths. Go back before choosing a number, or switch battlegrounds. Neither should leave an extra message.
4. Repeat as Horde. Blue marks Alliance, red Horde, purple contested and grey neutral. Review ownership in **Places**. Use zoom or drag to inspect the terrain. Distances and ownership are simulated.
5. Tap the layers icon to simplify the terrain. Pan with a drag or arrow keys. Use the wheel, pinch or tap **+** to zoom in. Tap the percentage to fit the battlefield. Use **Places** for full names and a keyboard search.

[![The four battlefield maps with roads, bridges and objective markers](media/phone/maps.jpg)](https://lml-studio.github.io/Pingfist/phone/)

Try **Map → Explore**. Choose a landmark and step to an adjacent location. Each of the 48 stops has a locally drawn scene. The illustrations and routes are original interpretations, with no live imagery, tracking or distance estimates. Return to **Map** to find the place you last visited. Tap **Call here** to use the same action choices. In Warsong, **Report EFC here** posts the selected position immediately.

[![Four illustrated scenes in Explore](media/phone/explore.jpg)](https://lml-studio.github.io/Pingfist/phone/)

| Battleground | Test |
| --- | --- |
| Warsong Gulch | **Call → Protect** supports our carrier immediately. **Map → North tunnel** reports the enemy position. Try the same report from the action list. There are 17 places and no heading or targeting step. |
| Arathi Basin | Compare the five bases. Test an exact count of 1, 3 and 15. Attack, Help and Clear depend on control. |
| Darkspear Islands | Check four bases and Midfield. Toggle the flag in the studio. Take mid gives way to Hold or Cap now when your team carries it. A field change clears stale choices. |
| Alterac Valley | Search 21 landmarks including commanders. Compare an incoming call of 40 from the list and from a pin. |

[![Action list, interactive map, Match and Contacts](media/phone/routes.jpg)](https://lml-studio.github.io/Pingfist/phone/)

## One life, one match

- **Ally call** adds a notification above the match counter. Drag left to clear it or use its close control. The thread keeps the message. Tap it to reply in the practice chat.
- **New game** clears the match. **K.O. +1** adds a finishing blow. **Next tier** jumps to 3, 5 or 10 this life. The bar fills by one fifth per K.O. At five it is full. Use **K.O. +1** to see the fire grow with each additional kill through ten. Inferno holds above ten. **Death** extinguishes the bar and preserves the match total. These are sample events, independent of the native scoreboard.
- **Regen** and **Berserking** start personal countdowns of approximately 30 and 120 seconds. These are estimates for local pickups. They do not confirm an item is available. An expired timer returns to Off.
- The portrait, Focus toggle, Nearby gauge and range sampler have no place on this home screen. The native retirement needs a separate implementation and evidence. Preserve genuine match and objective signals.
- The left buttons call for Heal and Dispel, including while docked. Tap the right power key to dock or wake. Hold for three seconds to close. Use the simulated minimap icon or type `/pingfist` in the recovery field. The bottom gesture returns home or docks the device.

## Minimap shortcuts on page two

Swipe left across the home apps or tap the second page indicator. With a keyboard, focus a page indicator and press the left or right arrow. Swipe a notification instead to dismiss just that message. The four dock apps remain in place.

[![Inferno, the add-on grid, a settings preview and AtlasLoot favorites](media/phone/launchers.jpg)](https://lml-studio.github.io/Pingfist/phone/)

1. Search for **DBM** and tap its icon to try a setting. Tap the close control to return to the list.
2. Tap **AtlasLoot** to browse. Star an item. Right-click or hold its icon to see Favorites. Shift-click opens Options. The keyboard alternatives are **Shift+F10** and **Shift+Enter**.
3. Search for **Leatrix Plus** or **LP**. This example uses initials when art is missing. If the action is unavailable, the preview points back to the original control.
4. On page one, enable the Wuber sample in **Settings**. Page two now includes Wuber. Compare Ride and Drive. No request leaves the browser.

The 11 default examples and optional Wuber use fictional data and original icons. Their panels illustrate how a shortcut might behave. The browser cannot enumerate your installed add-ons or change their settings.

### What to verify in Forever

- For buttons registered with LibDBIcon, test `GetButtonList` and `GetMinimapButton` when available. Prefer the owner's readable icon and texture coordinates. Use a named tile with initials if the art cannot be read.
- Some add-ons create custom minimap buttons. Test a documented integration for each supported owner. Keep the original control untouched, avoid duplicates and respect existing visibility choices. Never assume installation alone provides an action.
- Preserve each supported shortcut's left, right and modified clicks. Require player input, use an explicit supported action and respect combat restrictions. Leave an unavailable shortcut inert with a reason. Never execute text from another add-on or move its frame.
- Verify this against a real client before advertising compatibility. See [migration review #53](https://github.com/LML-Studio/Pingfist/issues/53).

## Match and Contacts

1. Choose **NA**, **PvP** and **3 / 5**. Open Match. Your profile starts hidden in a fresh browser. Edit its message, turn on discovery and swipe right on Vesper. The first sample like is reciprocal.
2. A match saves a contact. Choose **Hey, up for a group?**, **Want to duo?**, **Join our five-player group?** or **One more game?**. A typed message also works. No choice sends an invite.
3. Tap **Invite** deliberately. Only a pending practice invitation reserves a place, for up to 60 seconds. Cancel it. An invitation never counts as a confirmed join.
4. Visit Contacts. The sample Battle.net, WoW, Guild and Match lists have independent entries. Save a friend and reload the same browser. Try an offline contact, an incompatible region and a different realm type. At **5 / 5**, discovery stays available while invitations stop.
5. Change the studio region or realm type. The discovery pool and browser profile for that selection are separate. This is a conservative design rule. Real eligibility, presence, leader permissions, party capacity and social APIs still need verification.

Use fictional text. The browser stores the selected name, theme, call templates, practice profile, match history, friends and sample direct messages when storage is available. Clear site data to remove those local choices. Team events, the photo roll and match counters reset on reload. Nothing connects to Battle.net, game chat, the local client, a device camera or a matchmaking service.

## What the other icons do

| App | Scope |
| --- | --- |
| PvP Stats and Factions | Sample win rates and reputation by battleground. All non-wins count as losses. The [native report](wiki/Queue.md) has deeper queue, rank, history and projection tools. Preserve those during migration. |
| Camera and Photos | Take a selfie or scenery shot from two bundled art layers. The countdown disappears before capture. Click or press Escape to cancel. Export a PNG or keep six temporary photos. Actual client framing, screenshots, UI restoration and gallery access are unverified. |
| Wuber | Toggle the installed fixture in Settings. The preview shows a practice handoff or an installation prompt. In Forever, check availability before attempting an explicit open. Never request a ride automatically. |
| Settings | Compare Twilight, Lagoon and Dusk. Edit templates for the phone’s actions. Installing external skins and porting all 25 native templates are separate work. |
| Music | A placeholder icon only. No playback or audio access. |

## Identity review

[Names](https://lml-studio.github.io/Pingfist/phone/#names) changes the preview and sample add-on listing. The common subtitle **PvP Battlegrounds** describes the category even when a player has never heard the brand. Also include **battleground calls**, **maps**, **team finder** and **PvP stats** in a future listing where accurate.

| Candidate | Best fit | Risk |
| --- | --- | --- |
| **RallyDial** | The act of calling a team together | Needs a line about finding partners |
| Flagline | Flag carriers and team chat | Can sound specific to Warsong |
| HonorCall | PvP and quick calls | Could imply an honor calculator |
| FrontSignal | Timely tactical reports | Phone identity is less obvious |
| Battletone | Memorable sound and rhythm | Could suggest a sound pack |
| HonorWire | Friends, messages and parties | Needs the PvP descriptor |

These are proposals. Name, domain and store availability remain unverified. After selection, check conflicting projects and handles, rehearse saved-data migration and rollback, keep the old command usable, protect existing bindings and test upgrades on a separate profile. Inventory the folder, manifest, package, translations, repository, remotes, Pages paths, wiki links, issue templates and release automation. Verify redirects, installation and access to prior history before retiring any old route. No rename is part of this review.

## Regression and issue audit

The [review register](V1-REVIEW.md) retains all 35 original reports. **27 closed** reports preserve their historical evidence. The eight continuing reviews have a phone-specific scope note. The [migration checklist](https://github.com/LML-Studio/Pingfist/issues/53) tracks the additional work as one item. No native pass is inferred. See the [live list](https://github.com/LML-Studio/Pingfist/issues?q=is%3Aissue%20is%3Aopen) for current state.

| Review | What still matters |
| --- | --- |
| [#1](https://github.com/LML-Studio/Pingfist/issues/1) | The phone sends on the last choice. Compare both routes with `INC Blacksmith ×3!`. Check that editing a template does not change its channel. Keep phase, delivery, recovery and duplicate prevention as native checks. |
| [#2](https://github.com/LML-Studio/Pingfist/issues/2) | The phone uses Protect without a location and one current enemy position from 17 landmarks. Heading, friendly position and offense are historical alpha controls. Keep both factions and flag resets in the field test. |
| [#3](https://github.com/LML-Studio/Pingfist/issues/3) | The phone drops the Nearby gauge and range telemetry. Native removal is tracked in #53. Validate control colors, unavailable signals, personal Regen and Berserking pickups, expiration and match reset. Do not spend a phone playtest measuring nearby range. |
| [#4](https://github.com/LML-Studio/Pingfist/issues/4) | Keep the alpha recovery checks. For the phone, compare waking, three-second shutdown, launcher recovery, left-side Heal and Dispel, keyboard and pointer cancellation. The browser verifies simulated actions only. |
| [#5](https://github.com/LML-Studio/Pingfist/issues/5) | Phone summaries use sample data. Preserve the native queue, rank, source separation and reputation checks. Verify that death resets the current life streak while the match total remains intact. |
| [#30](https://github.com/LML-Studio/Pingfist/issues/30) | The phone only posts a report. No map pin should target a unit. Keep the existing targeting decision separate from reporting and record explicit deferral or validated native support before closure. |
| [#40](https://github.com/LML-Studio/Pingfist/issues/40) | The phone separates total K.O.s and heat this life. Verify attribution, life reset, reduced motion, field reset and input latency in Forever. No audio, camera or optional add-on rights are inferred from a mockup. |
| [#43](https://github.com/LML-Studio/Pingfist/issues/43) | Phone labels and screenshots are English design references. Test long localized place names, plural forms, custom call placeholders and fallback fonts independently of the existing alpha language tests. |

The archive still includes automatic Duo invitations and layouts with pressure, portraits, reinforcements and direction buttons. These behaviors are historical comparison material. The current storyboard and regression tests define the new interactions. Run the [browser suites](../CONTRIBUTING.md) in both builds before proposing a native port.

The atlas reinterprets [the project’s four reference layouts](../storyboard/src/carnet.json) as original schematic drawings. See [Classic battleground context](https://www.warcrafttavern.com/wow-classic/guides/pvp/) and [Darkspear background](https://warcraft.wiki.gg/wiki/Darkspear_Islands_%28battleground%29) for orientation. Check actual routes, phase and objective ownership in Forever.
