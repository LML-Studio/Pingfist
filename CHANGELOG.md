# iPeel changelog

## Apps update · Taxi, EQuestFax and a quieter ride

**Forever test build.** Check the [manifest](iPeel/iPeel.toc) and commit before updating. [Installation and backup](docs/INSTALL.md) · [Field checks](docs/PLAYTEST.md) · [Release criteria](docs/wiki/Release-and-Credits.md)

- In town, open **Call → Call a taxi**. [Taxi](docs/wiki/Taxi-and-DoughDash.md) replaces the Soulber tile. Compare destinations and fares as a rider. As a driver, review your detected location and price before you confirm **Go live**. Look under **More** for travel tools, the trip log and Network.
- Use `/ipeel taxi` or `/taxi` where available. Earlier Soulber aliases and the existing protocol still work. Leave standalone Soulber disabled so both embedded services can start.
- Open [Apps](docs/media/dispatch/apps.png) over your wallpaper. Look for the yellow cab and the red DoughDash D. Tap the wallpaper to close the folder.
- Open **[EQuestFax](docs/wiki/EQuestFax.md)** for your Faction Credit Report. Review detected standings, distinctions, collections and PvP forecasts. Try `/ipeel equestfax` or the existing `/ipeel factions`.
- [SpotiFight](docs/wiki/SpotiFight.md) fills the phone. **Stop** silences the player and zone music while **Automatic music** stays on. **Play** resumes the current mix. The power icon on the right can also turn the player on. A warning tells you when WoW music may still play. Hover to identify **Retry** after a failed shutdown. **Off** gives the soundtrack back to WoW and restores temporary settings that SpotiFight still controls.
- Try the [browser demos](docs/wiki/Storyboard.md) with fictional data. Check live calls, prices, trades, reputation readings and actual sound in Forever separately.

## 1.0.0-apps.1 · First native Apps preview

- Gave [SpotiFight](docs/wiki/SpotiFight.md) four automatic mixes, a green wave icon and a new library. Boss takes over in combat. One fanfare leads into Dungeon or Open World. Zone music gives way during playback unless you choose Mix with WoW.
- Added a fourth folder to [Studio](tools/SpotiFight/README.md). A private Dungeon playlist can replace the Open World fallback in instances.
- Grouped incoming estimates on Call and Map. Six keys cover 1 to 15, starting with 1 and 2-3. Alterac Valley adds three groups up to 40.
- Moved native battleground macros into **Call**. Open the app and left-click Farm for `/bg Incoming Farm`, or right-click to request a raid warning. The map tab and optional **#** counts use the same native controls. Back, Home and docking close the call surface. [Controls](docs/wiki/Controls.md#who-hears-a-call).
- Renamed the phone folder to Apps, preserving the Media shortcut and existing player routes.
- Added native Soulber destinations, tickets, dispatch, route comparisons and trip history. Added a separate DoughDash kitchen, menu, rank selector, cart, delivery status, receipt and review flow.
- Kept personal imports outside the distribution. Existing saved variable names and phone controls are unchanged. A standalone Soulber conflict is reported in the phone.
- [Earlier offline travel views](design/apps/journey.png) · [Earlier offline delivery views](design/apps/delivery.png) · [Field checklist](docs/PLAYTEST.md#native-apps-preview).

## 1.0.0-rc.1 · Love in a low-signal area

**Forever test candidate.** [Tour and kit changes](docs/RC1.md) · [Keep your music, photos and settings](docs/INSTALL.md) · [In-game checks still needed](docs/PLAYTEST.md)

- Start with a smaller phone and dock, a brief login buzz and a no-signal screen between battlegrounds. Sound and motion have separate switches.
- Text a fictional partner. Pick from 72 prompts or write your own. Two personalities answer in words and pictures. The 16 illustrated albums gain 160 square photos.
- Revisit named Fan club threads. Every five personal K.O.s in a match earn a picture with cheers on. Finish above ten with verified zero deaths for a private partner bonus.
- Find teammates through redesigned Match profiles. Browse three local illustrations, check the party count and invite separately. Our parody sponsors accept neither gold nor responsibility.
- War Talk is now KekTok. Find 20 shorts in Media, including four new frame animations. Follow a creator, double-tap to like and open comments. The player separates scene and control layers. Tap the scene to play a still with reduced motion enabled. Check controls during playback and after zoning in Forever.
- Open [SpotiFight](docs/wiki/SpotiFight.md) in Media. Tap the current song to reach its artist, album or queue. Find import help under **?** in Library. Three original tracks can follow combat while docked. Playback starts off. A confirmed volume change affects WoW's shared Music channel.
- Import personal playlists outside the game using [SpotiFight Studio for Windows](tools/SpotiFight/README.md). Keep the converter and your imported songs separate from the test kit.
- Choose from [12 interface locales](docs/wiki/Controls.md#language-and-call-wording) and check which of the seven call languages your teammates will see. Save drafts and run `/reload` to apply. Some text can remain English.
- Check a call again when the button is released. Cancel stale actions after a map drag, a permission change or an interrupted hold. Keep confirmed match credit through a loading screen and preserve unknown scores.
- Added initial battleground macro support and incoming calls for all five Darkspear sites, including when objective data is unavailable.
- Ask for new mutual interest after a Match profile expires. Keep your place in a conversation when new whispers arrive.
- Frame a photo or selfie with the camera and bring [selected screenshots](docs/INSTALL.md#private-camera-roll) into Photos between sessions.

## 0.9.0-beta.4 · First impressions

- Find iPeel by its new [banana crescent](design/ipeel/README.md) on the launcher, in the AddOns list, at startup and on the back of the phone.
- See the first fictional text, read it and find it again on Home. Track incoming texts on Messages and beside the clock while docked. [Welcome defect](https://github.com/LML-Studio/iPeel/issues/81).
- Follow a new five-segment heat display, with the full match score separate from this life.
- Return to the phone from the tablet's fingerprint button. The earbuds are included. Untangling them costs extra. [Illustrated tour](docs/BETA4.md).

## 0.9.0-beta.3 · Pocket studio

- Choose a fictional guide, edit their personality and read separate messages and photos. Get a stats suggestion while queuing. Open the tablet on demand.
- Compare field reputation with measured gains and estimates. Inspect five detailed tablet views, sortable history and individual records.
- Browse three local illustrations per Match profile. An offer no longer automatically shares a profile in return. Skip disconnected peers. Hear a stronger phone tap.
- Find import help in Photos. Use the optional Windows picker between sessions. [Tour and upgrade details](docs/BETA3.md).

## 0.9.0-beta.2

- Resize the phone and its dock separately. Browse twelve add-on shortcuts at a time. Use one back arrow inside apps.
- Follow individual conversations, past battleground calls and named fictional senders. Use available rosters even if Match is still checking your identity.
- Try the new PvP report, compare your pace with the next rank and optionally record a single [private field check](docs/BETA2.md#one-match-in-forever).
- Set up the camera during the countdown and bring selected screenshots into Photos with the [offline importer](docs/BETA2.md#private-camera-roll).
- Revisit the [interactive storyboard](docs/PHONE.md) and [town review](docs/BETA2.md). These are changes for the next native test.

## 0.9.0-beta.1

The phone is the default interface. The new folder uses the existing save keys and optional compact controls. See the [native guide](docs/HANDOFF.md), [installation](docs/INSTALL.md) and [qualification checklist](docs/PLAYTEST.md).

## Development history

# Pingfist history

## iPeel by Tel'Abim Mobile · Browser and migration planning

- Start the device, flip the gold case and peel the lock screen up to reveal Home. Short gestures cancel. Tap, keyboard and reduced motion are supported.
- Review 11 features, 22 previews and 33 Forever checks in [Build plan](https://lml-studio.github.io/iPeel/phone/#build). Compare all 48 sites and 12 call template formats to the alpha before porting the UI.
- Keep all 50 new [name studies](docs/WORLD-NAMES.md) alongside the previous 78. The selected identity is iPeel. The Forever package and saved data remain unchanged.

## Partner albums · Browser only

- Each of 16 fictional partners has 12 illustrated photos. End a match for one photo from a shuffled set of three. The final set unlocks at ten K.O.s.
- Browse the [album preview](docs/PHONE.md#preview-the-photos) in Settings. Tap an attachment to open the full phone viewer and swipe between saved photos. Earlier messages keep their original portraits.
- Web photos load on demand. The offline phone includes all 192 photos.

## End-of-match texts and 50 new names · Browser only

- Scroll back through the last 20 partner texts in the same browser, enlarge a selfie or confirm clearing the history. Each score range now has 20 reactions.
- Choose a fictional partner in Settings. End a match for one private reaction based on your match total, even after a death. Compare 16 illustrated selfies, automatic choices and independent overrides.
- Browse [50 new names](docs/NAMING.md), five families and 28 earlier candidates. Keep a shortlist, test the name on the phone and repeat the CurseForge search for each option.
- The installed game panel and technical project name stay unchanged.

## Clock, K.O. texts and names · Browser only

- Open Clock on page one for presets, custom countdowns, laps and daily alarms. Adjust interaction sounds in Settings.
- Swipe to page two for the Wuber practice handoff. Explore the embedded add-on samples without touching a real installation.
- Read private simulated cheers after each new K.O. The phone draws from 60 different lines and excludes the player.
- Compare twenty new names, two starting ideas and six earlier options. The [handoff](docs/HANDOFF.md) keeps the review separate from the installed alpha.

## Phone maps and minimap shortcuts · Browser only

- Redraw the four battlegrounds with roads, terrain, building outlines and a simpler layer. Explore original eye-level scenes at all 48 stops.
- Fill the heat bar at five K.O.s this life. Grow the flames up to ten. Keep the total after death.
- Give Settings a gear and Match two people with hearts. Swipe left to search a second home screen of simulated minimap shortcuts. Try alternate actions, missing artwork and unavailable shortcuts.
- Keep the [Forever integration](https://github.com/LML-Studio/iPeel/issues/53) open. The prototype uses no installed add-on data.

## Phone studio · Browser only

- Open [the new phone](docs/PHONE.md) by default. Preserve the original map links and all 140 studies under Archive.
- Start with an action in Call or a place in Map. Search, zoom or visit an illustrated scene. The last choice posts to the practice thread.
- Dismiss notifications with a swipe. Track K.O.s across lives and personal pickup estimates separately.
- Explore Match and Contacts with fictional players, four short replies and a separate invitation. Try themes, camera practice and six possible names.
- Keep Forever alpha.12, its settings, distribution and repository name intact.

## Playbook Volume II · Browser only

- Add fifty complete heads-up displays. Compare all eighty studies on four simulated battlegrounds and cycle saved choices at game size.
- Test nearby pressure and visibility. Rework the portrait, support targets, K.O. count and objectives together in each new study.
- Keep the installed alpha, its artwork, audio and settings unchanged. [Try the studies](docs/PLAYBOOK.md).

## Native alpha · WoW Forever

### 0.1.0-alpha.12 · Darkspear field feedback

- Keep the index closed at the gate. Left-click the opening to request it and right-click to edit it. Allow nearby readings in preparation when the client exposes them.
- Follow an unambiguous Darkspear objective, keep deliberate pins, cancel stale gestures and reset between matches. Color owned sites by faction. The center can call Take Mid. Reserve Hold and Cap Now for confirmed friendly possession.
- Estimate personal Berserking and Regen spawns from recognized gains. Retain manual notes behind the index. Reconcile live K.O. observations with personal scores and expose aggregate coverage locally.
- Overlap the win-rate ring sectors and inset the texture coordinates. Compare [30 interactive alternatives](docs/PLAYBOOK.md) without changing your installed layout.

### 0.1.0-alpha.11 · Character stats and PvP rank

- Compare **Forever** wins, losses and objectives across four battlegrounds with the local log. Draws count as losses. Missing data stays unknown. The two sources never count the same battle twice.
- Open [PvP Rank](docs/wiki/Queue.md) to check progress, the weekly cap when available and matches to the next rank. Estimates identify measured and provisional gains. Alterac Valley requires observed gains.
- Inspect previous results under Session. A UI reload can restore a session saved by this version. A new login starts a new session. The first upgrade cannot recover an earlier in-memory session.
- Fixed forecasts that could fall short of Exalted, omitted partial K.O. and death counts, and missed results when the team reading disappeared at the end of a match. Late score changes update a single record.
- Upgrade from alpha.10 with `/reload` outside combat. Verify native readings against your character with the [field checklist](docs/PLAYTEST.md).

### Previous builds

- **0.1.0-alpha.10 · Handle revision** · The open map now matches the [folded tab](docs/media/alpha/Rails.png). Both point left on the right side of the screen and right on the left. The fold destination, click area and saved positions stay the same.

- **0.1.0-alpha.10** · The portrait, nearby meter, K.O. multiplier and action strip now sit above all four maps. Check the Arathi target, pin a different base or follow a recognized subzone. Losing the reading cancels a pending automatic call.
- Fold toward the nearest side. The lock disappears after saving. The minimap fist and Blizzard panel lead back to Settings, including visibility, HUD and Team alerts controls.
- A compatible teammate can see a transient horn banner for an eligible call. Try `/pingfist alert` privately. [Two-player checks](docs/PLAYTEST.md) still require Forever.
- Explore the [English storyboard](https://lml-studio.github.io/iPeel/#AB), refreshed map previews and the [first call walkthrough](docs/wiki/First-Call.md).

- **0.1.0-alpha.9** · Hear Warhorn for defense and Charge for attacks, including enemy carrier reports. Both share a five-second timer. No delayed playback or extra chat. Customize each cue in the [mixer](docs/wiki/Arcade-and-Layout.md).
- Restart Forever for the new sounds. The developer kit uses non-vocal studio effects. [Try both cues in practice](docs/PLAYTEST.md).

- **0.1.0-alpha.8** · The portrait speaks your actual call in a private bubble. The eight heroes have separate mouth poses for calls and K.O.s. A tactical line stays readable through a simultaneous K.O.
- Count personal killing blows in the map header. Hit five for a larger gold badge and ten for flames. The tally resets per battleground and stays separate from short combos, chat limits and practice.
- Restart Forever for both new texture sheets. [Try the reactions](docs/wiki/Arcade-and-Layout.md) · [Check the match tally](docs/PLAYTEST.md).

- **0.1.0-alpha.7** · Confirm the actual start before ordinary calls. Cancel stale counts and expired carrier confirmations, retire spent cooldown messages and preserve the live K.O. chain through a tactical interruption.
- Select objectives by name, inspect Alterac sieges and keep independent local pickup notes. Read the score and nearby samples separately. Edit faction openings from the map and distinguish where a carrier is from where they are heading.
- Set HUD width and opacity, assign optional keys and mix twelve cues. [Controls](docs/wiki/Controls.md) · [Evidence for all 35 reports](docs/V1-REVIEW.md) · [Forever checks](docs/PLAYTEST.md). Restart Forever to load the new modules, bindings and sound files.

- **0.1.0-alpha.6** · Fold the map toward its nearest screen edge, drag the tab vertically and click to restore. New lock, gear and close controls. [Move and resize the report](docs/wiki/Queue.md) independently, including at small UI scales.
- [Edit 25 calls](docs/wiki/Controls.md) per character and language. English, French, Spanish, Russian, German, Simplified Chinese and Korean are available. Objective states use consistent capitalization. A held gesture cannot silently change its message when a flag changes.
- [Test in Forever](docs/PLAYTEST.md). The native language, layout and chat checks remain open. The source update does not authorize a public release.

- **0.1.0-alpha.5** · Restored [Overview, Session, Records and Reputations](docs/wiki/Queue.md). Track four waits, filter the 12-match chart, compare personal bests and estimate progress toward Exalted. Retained earlier totals without inventing missing matches. Added a private demo with editable results, the [full storyboard audit](docs/PARITY.md) and a separate [RC check](docs/roadmap.md).

- **0.1.0-alpha.4** · The reported match phase takes priority over an expired timer. A change of control clears outdated calls. Unrelated chat no longer cancels a Warsong confirmation. Final scores can refresh after completion. Queue reports and interrupted guides return when appropriate. Practice locks the layout and the K.O. switch reports playback availability. [Eight regression checks](docs/qa.md) are now mandatory.

- **0.1.0-alpha.3** · Character greeting, short update card and private practice entry. First source publication with [test kit](docs/wiki/Installation.md), [QA findings](docs/qa.md), [field guide](docs/wiki/Home.md) and a separate public audio effect.
- **0.1.0-alpha.2** · Versioned onboarding and separate readings for enemy nameplates and group range.
- **0.1.0-alpha.1** · Four tactical boards, manual call routes, charge budget, queue and match observations, eight portraits, independent layout and private K.O. mark. Added launcher, native Settings and keybinding support.

These milestones describe development builds. The first client release awaits [field validation](docs/validation.md).

## Browser storyboard

| Iteration | What changed |
| --- | --- |
| 14 | Simplified the Arathi perimeter and both Blacksmith approaches. Added a private K.O. overlay across all four scenes with adjustable timing and reduced motion. |
| 13 | Selected Pingfist after the identity review. Added brief mouse and keyboard hints and one to four simultaneous simulated queues, each with its own clock. Prepared the editable preview, project decisions and field guide. |
| 12 | Added a queue dashboard with session results, record comparisons, win rates and reputation scenarios. |
| 11 | Added original sound cues, a private portrait reaction and motion controls. |
| 10 | Separated left and right carrier reports from target buttons. Distinguished ToT from the tunnel. |
| 09 | Expanded to eight faction portraits, nearby pressure, charge recovery, Heal and Dispel. |
| 08 | Rebuilt terrain silhouettes, portrait panels, call controls and review tools around Contre-attaque. |
| 05–07 | Tested incoming ranges and interface directions. Replaced the illustration gallery with 40 interactive panel studies. Chose study 26 and rejected a color-only adaptation. |
| 01–04 | Mapped player observations, elevation and routes. Developed transparent terrain cutouts, smaller targets and compact gestures. |

[Design archive](design/README.md) · [Decision log](docs/decisions.md) · [Playtest roadmap](docs/roadmap.md)
