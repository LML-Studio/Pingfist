# Pingfist project handoff

[Try the phone](https://lml-studio.github.io/Pingfist/phone/) · [Walkthrough](PHONE.md) · [Decisions](decisions.md) · [Open issues](https://github.com/LML-Studio/Pingfist/issues?q=is%3Aissue%20is%3Aopen) · [Release milestone](https://github.com/LML-Studio/Pingfist/milestone/1)

## Start here

**Decision.** The phone is **iPeel**. Its fictional maker is **Tel'Abim Mobile**. Use **Peel to unlock** and the gold banana in the [animated storyboard](https://lml-studio.github.io/Pingfist/phone/#ipeel). The [Forever alpha](../Pingfist) remains Pingfist. Keep its package, repository, profiles, launcher and old commands compatible. The 128 name studies are history, not an open vote.

**Next build.** Use [Build plan](https://lml-studio.github.io/Pingfist/phone/#build) to walk through 11 features, 22 previews and 33 native checks. Read the [native migration plan](IPEEL-MIGRATION.md) and [device specification](../design/ipeel/README.md). Start with a reversible, practice-only Arathi test using both routes to Blacksmith. Separate call permission from Board visibility before hiding it. Do not use a browser demo as evidence that chat, score updates or invites work in Forever.

| Question | Where to look |
| --- | --- |
| What should it feel like? | [Interactive design](https://lml-studio.github.io/Pingfist/phone/#direction), [walkthrough and screenshots](PHONE.md) and [current source](../storyboard/phone) |
| What can I try in Forever? | [Alpha guide](LOCAL-ALPHA.md), [native test plan](PLAYTEST.md) and the installed version on the test machine |
| What still needs proof? | [Phone qualification](https://github.com/LML-Studio/Pingfist/issues/53), [open work](roadmap.md) and the [issue-by-issue review](PHONE.md#regression-and-issue-audit) |
| What changed and why? | [Change log](../CHANGELOG.md), [decision history](decisions.md) and the [140 previous studies](PLAYBOOK.md) |
| How do I reproduce a failure? | [Build and test commands](../CONTRIBUTING.md), [drills](qa.md) and [workflow](../.github/workflows/storyboard.yml) |

## Decisions to carry forward

- **Phone layout.** Realistic mobile controls, region and realm in the status bar, recent messages above total K.O.s, heat and personal pickup timers from study 125. Keep the four dock actions and Heal and Dispel on the left edge. A three-second hold powers down the preview. Swiping a notification clears its preview without losing the conversation.
- **Calls.** Call starts with the action and never opens a map. Map starts with a landmark. Share one template and send once at the final required selection. Use **INC → Blacksmith → 3** and **Blacksmith → INC → 3** as the paired check. No reinforcement step, heading toggle or separate confirmation.
- **Fields.** Check Arathi Basin, Warsong Gulch, Darkspear Island and Alterac Valley. The 48 destinations include 17 enemy carrier locations in Warsong. Protect asks for support in one tap. Gate Darkspear carrier orders by possession. Illustrated terrain and Explore views need comparison with real routes. Blue denotes Alliance and red denotes Horde.
- **Match.** Opt-in profiles and mutual interest save a contact. Four quick messages and free text are separate from Invite. Allow discovery in an existing group. Check realm, region, presence and capacity again before inviting. A pending invitation reserves a place temporarily. Keep Battle.net, WoW, Guild and Match sources distinct.
- **Heat.** Each new personal K.O. contributes to the match total and this life. Five fills the bar. Fire grows through ten and stays there. Death cools only the streak. The browser omits the portrait, Nearby telemetry, Focus switch and old palette restriction. Native removal remains a migration task.
- **Private cheers.** One new K.O. generates one clearly labeled simulation in a separate inbox, including during bursts. Shuffle 60 lines independently of the sample teammate pool. Exclude self, ignore add-on ownership and keep the team feed, invitations and statistics independent. Death keeps history. A new field, team, match or page load clears it. No backfill from the starting tally.
- **End match.** One simulated partner text reacts to the final match total. Zero triggers a playful breakup, one to four disappointment, five to ten admiration, and eleven or more a swooning response. Eight sample races have two illustrated adult selfies each. Each score range rotates through 20 lines. Auto pairs the same race with the opposite gender. Allow independent overrides and opt-out in Settings. Keep preferences and the latest 20 partner texts in local browser storage when available. Open at the latest message and scroll up. Tap an attachment for the full phone viewer. Swipe down or press Escape to return to the same row. Old messages keep their portraits.
- **Partner photos.** [Twelve scenes per sender](PARTNER-ART.md) rotate in sets of three by match total, with boundaries at 1, 5 and 10. The most affectionate photos start at ten. The text changes again at eleven. **Settings → Partner texts → Preview album** shows the whole set without a match. Keep image selection tied to the stored sender and score. Store indices and rotation state, never image data or external URLs in history. Confirm before clearing the thread. Muting skips new messages and keeps previous ones. No social interaction or invitation.
- **Utilities.** Clock replaces Wuber on page one. Retain the four minute presets, custom duration, split times and local daily alarms. Timer state can survive a same-tab reload. Stopwatch laps cannot. Local phone sounds have separate mute and volume. The page must stay open for alerts.
- **Add-ons.** Page two presents twelve sample shortcuts with search. Compare DBM rehearsal, Details! drill-down and AtlasLoot gesture variants with Wuber's explicit Ride or Drive handoff and the Leatrix Plus fallback. Use supported actions, preserve other owners' controls and degrade gracefully when data is missing. No real owner settings are read or written.
- **Naming.** [The final fifty studies](WORLD-NAMES.md) follow 78 earlier proposals. No direct WoW match surfaced for iPeel in the incomplete sample. Recheck the listing and command conflicts before distribution. The browser recognizes `/ipeel` and `/pingfist` as examples. The native alpha still uses `/pingfist`.

## What a browser pass cannot establish

| Area | Next evidence |
| --- | --- |
| Combat and stats | Compare live events with the scoreboard. Test delayed or duplicate credits, death and two matches in sequence. Preserve native history, session, rank and reputation sources. Confirm personal Regen and Berserking respawns. |
| Private reactions | In a future client build, select readable same-team roster entries only, deduplicate and exclude self. If identity is uncertain, use a generic attribution. Keep the simulation label, avoid storing real names and send nothing to any player. |
| Social and external buttons | Verify consent, presence and actual grouping restrictions with willing testers. Check supported launcher actions, disabled or missing dependencies, combat and recovery. A browser sample does not prove access to another add-on. |
| Partner texts | Verify character identity when available, safe manual fallback, the real exit event, late final scores, unfinished games and duplicate notifications across reloads. Never invent a zero when the score is missing. Verify the 20-text limit, per-character storage, local clearing and photo placement in the client. Check native texture support and memory use before porting the WebP collection. |
| Phone utilities | Check timing through reload and sleep, audible versus visual alerts, mute and sound limits. Camera currently uses bundled art. Verify UI restoration and screenshot support before promising a gallery. Music remains a placeholder. |
| Release | Keep native results distinct from browser, packaging and installation checks. Record the Forever build, revision, scenario and observed evidence in the relevant issue. Review all issues and reach zero open issues before proposing a release candidate. |

## Continuing the work

1. Check the current branch, working tree, open pull requests, issues and latest published revision. Preserve new edits. Use the current phone sources for design changes and the alpha sources for separately scoped game work.
2. Record changed decisions, replaced controls, limitations and the next test in this file and the linked feature guide. Connect unresolved behavior to an issue. Keep historical studies accessible and clearly labeled.
3. Regenerate both builds. Run the applicable suites in [Contributing](../CONTRIBUTING.md). Review English screenshots at phone and desktop sizes with fictional data. Keep local saves, personal audio and diagnostic exports private.
4. Publish the reviewed change through GitHub. Verify the hosted phone and synchronize the wiki from [its source pages](wiki) at the merged revision. The generated site and wiki copy are outputs. Keep edits in the source tree.
