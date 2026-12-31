# iPeel roadmap

Test [1.0.0-apps.2](CITY.md) in **WoW Forever 1.60.1.71619**. Begin with the [field checklist](PLAYTEST.md). The [earlier RC1 review](https://github.com/LML-Studio/iPeel/issues/53) stays separate from verification of this build. Keep the compact fallback available. The [handoff](HANDOFF.md) identifies the current sources.

## What changed from the storyboard

The [browser phone](../storyboard/phone) is a design reference. This table describes the candidate. See the [current decisions](decisions.md#the-phone-in-forever), [beta 4 review](BETA4.md), [welcome and reports](BETA3.md) and [previous town review](BETA2.md).

| Area | What to expect in Forever |
| --- | --- |
| Device and language | The gold startup, optional Peel lock, dock, power hold, themes and sizing use WoW frames and textures. The status bar relies on the client region and realm name. A realm name alone cannot establish grouping eligibility. The [language picker](wiki/Controls.md#language-and-call-wording) offers 12 locales, with English fallback and seven sets of call templates. Check native glyphs, label fit and outgoing text separately. |
| Practice and calls | The browser and compact practice use synthetic data. In town, Call opens a Taxi shortcut. In a supported field, the native keys in Call send macros. The separate Map app and compact panel retain their ordinary call budget. Carrier reports never target a unit. |
| [Taxi and DoughDash](wiki/Taxi-and-DoughDash.md) | Verify a fresh offer and changed quote, group and crew requirements, an interrupted booking and actual delivery. Check publication, expiry, sharing choices, compatibility and payment with consenting peers. The browser's sample menu cannot place an order. |
| [EQuestFax](wiki/EQuestFax.md) | Compare detected standings with the game's reputation list. Keep its local score and playful rewards separate from battleground gains. Verify missing readings, updates, the report tablet and both factions. |
| [Outdoor Map](wiki/Street-Map.md) | Check the 15-second discovery window, real offers, map bounds, missing coordinates, clustered stops, cancellation and a return to the four field maps. The signal graphic cannot establish service availability. |
| [BonkBay](wiki/BonkBay.md) | Confirm learned services, materials, fees, group and market consent, channel cleanup and stale order rejection. The actual enchant, attachment and payment remain manual. |
| [ClamCents](wiki/ClamCents.md) | Reconcile opening and closing balances, observed changes, mixed events and stale alts. Only collected and verified proceeds can count as auction mail. |
| [Daily Crit](wiki/Daily-Crit.md) | Verify dated sources, fiction labels, optional local copy, text size and navigation. This is an offline edition. |
| Battleground Map | All 48 destinations have illustrated views. Pins, Places, pan, zoom and the detail layer require comparison with real landmarks. The art supplies no player position or line of sight. The phone omits Nearby sampling. The compact board retains its own controls. |
| Messages and scores | A dated field conversation shows local requests and eligible add-on alerts. Team history is on by default and configurable in Messages. Use native chat to check actual delivery. Personal pickup clocks and partner reminders are estimates. Check one stack, the badge count and the visible music controls. PvP Stats separates Forever, iPeel and Session. Rank projections require measured session gains. A [one-match check](BETA2.md#one-match-in-forever) is optional. Phone mode leaves the tablet closed until requested. EQuestFax forecasts progress by field. The full report opens outside a battleground when no invitation is pending. |
| Private fiction | [Messages](wiki/Messages.md) offers 72 presets, two written voices and local custom replies. A named fan sends a photo at each multiple of five personal match K.O.s. A completed result above ten with zero verified deaths earns a private partner bonus. Each of 16 identities has 12 regular images and 10 new square ones. |
| Match and Contacts | Discovery uses eligible players who opt in on the same realm and faction. Match shows three local illustrations, party status and inert sponsor jokes. A direct card needs an explicit response to renew. Only **Save name** keeps a matched identity across logins. Quick phrases send real character whispers. An invitation reserves a local seat for up to 35 seconds. **Release hold** leaves the game's invitation alone. |
| Clock and Apps | Timer state and alarm settings can survive a reload. Stopwatch laps are session-only. A powered-down phone can still show a Clock alert while WoW is running. [Apps](wiki/Media.md) holds 20 local KekTok shorts. Check clip 8 and the visibility of the side controls on the new build. Watch cold and warm loops for flashes. |
| SpotiFight | [Music](wiki/SpotiFight.md) is opt-in. The three included tracks cover travel, combat and a single fanfare after combat. Check automatic login with the saved switch both ways. Verify Home controls, the docked player, queue and imports. Check silence after Stop and restoration of the shared Music controls after Off. |
| Camera and Photos | Supported clients can request a screenshot and optionally turn the camera for a selfie. Photos lists the six latest confirmed captures this session by time and mode. Inspect the actual files in `_forever_/Screenshots`. An optional [closed-client importer](INSTALL.md#private-camera-roll) supplies up to 20 viewable photos. Live file reading and face tracking are unavailable. |
| Home pages | [Add-ons](../iPeel/Launchers.lua) paginates known integrations and available minimap buttons in groups of 12. The dock stays on these pages only and Home. A recognized handoff opens the owner's UI. DBM and Details! open settings. Wuber opens Ride or Drive. The browser's embedded examples do not imply support for arbitrary buttons. |

## Qualification order

The earlier reviews are grouped under [#53](https://github.com/LML-Studio/iPeel/issues/53). Their original reports remain useful for reproductions. Consolidation records a change of scope, never a field pass.

1. **Recover the interface.** Compare a new profile with a migrated one. Exercise startup, keyboard, font coverage, scaling, launcher collection, optional audio and rollback. See [#4](https://github.com/LML-Studio/iPeel/issues/4) and [#43](https://github.com/LML-Studio/iPeel/issues/43).
2. **Verify delivery.** Confirm both Blacksmith paths, stale presses, roles, flag transitions and both factions with a willing teammate. Retain the reporting-only carrier decision. See [#1](https://github.com/LML-Studio/iPeel/issues/1), [#2](https://github.com/LML-Studio/iPeel/issues/2) and [#30](https://github.com/LML-Studio/iPeel/issues/30).
3. **Reconcile results.** Compare objectives, personal timers, queues, scores, K.O. attribution and rewards with the native displays. Measure idle and combat cost, including the compact fallback and repeated album browsing. See [#3](https://github.com/LML-Studio/iPeel/issues/3), [#5](https://github.com/LML-Studio/iPeel/issues/5) and [#40](https://github.com/LML-Studio/iPeel/issues/40).
4. **Check optional actions.** Verify actual social visibility, opt-out, invite handling, Clock, camera recovery and each installed add-on handoff. Record unavailable APIs and owner versions. Check media playback, local imports, real font coverage and each UI language against its call wording. Agree on any remaining limits before promotion.
5. **Review the services.** Run the [City checks](PLAYTEST.md#city-checks) with consenting rider, driver, buyer and seller roles. Compare both clients. Review money observations separately from service quotes.

Repeat the [regression cases](PLAYTEST.md#regressions-to-replay) after related changes. Report new failures separately and link the affected field check.

## Release decision

Acceptance of a release candidate requires **zero open issues across the repository**. Check the [live queue](https://github.com/LML-Studio/iPeel/issues?q=is%3Aissue%20is%3Aopen) and run `node tools/rc-review.cjs` with an authenticated GitHub CLI. An incomplete response blocks review. A zero count permits a review only.

Before distribution, review the native evidence on the exact revision, any accepted feature limits, media permissions, package identity, migration and rollback. Verify the [test kit](../tools/kit.py) against a clean build. Exclude private media, populated indexes and the separate desktop tools. Record the archive's SHA-256. Distribution needs a separate decision. The [eligibility check](../tools/rc-review.cjs) never creates a tag or publishes a release.
