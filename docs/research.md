> **Design archive** · This record describes the earlier design or compact alpha. Use the [iPeel beta handoff](HANDOFF.md) for current behavior.

# Research ledger

This record preserves early map research. Use the [phone review](PHONE.md) for the current design, illustrated routes and client limitations.

This page links the design choices to their original leads. Repository history records decisions. External listings, community strategies and moving source branches can change.

## Where the project fits

| Reference | What to compare in a hands-on review |
| --- | --- |
| [BG Callouts](https://www.curseforge.com/wow/addons/bg-callouts) and [Battleground Commander Forever](https://www.curseforge.com/wow/addons/battleground-commander-all-inclusive-bg-helper) | How many actions communicate a location, a count of twelve and exactly two reinforcements? Both listings use `/bgc`. |
| [CallMap](https://www.curseforge.com/wow/addons/callmap-battleground-map-and-quick-calls) and [Battleground Map Forever](https://www.curseforge.com/wow/addons/battleground-map-forever) | Screen area, side mistakes, route recognition and time to issue a second call. |
| [BG Journal](https://www.curseforge.com/wow/addons/bg-journal) and [WarJournal](https://www.curseforge.com/wow/addons/warjournal) | Which records survive a missing scoreboard? Is sample size visible? |
| [ShotCaller](https://www.curseforge.com/wow/addons/shotcaller) and [WarHorn](https://www.curseforge.com/wow/addons/warhorn) | Names excluded during the identity review. |

The design review used published descriptions. A controlled comparison still needs the same scenario and screen size in each tool. Record time, actions, wrong-side reports, accidental sends, area covered and what a teammate understood. There is no superiority claim.

The initial name review checked indexed titles and compound forms, long command candidates, a public [slash reference](https://addonstudio.org/wiki/WoW%3ASlash_commands) and literal names in one installation. No obvious collision surfaced for Pingfist. Indexing, locale and runtime registration limit this result. Recheck before distribution.

## Four terrain studies

[Read the map notebook in French](../design/history/terrain.fr.md) or [open the English guide](wiki/Battlegrounds.md). Each terrain has three route overlays under **Carnet → Parcours**. The [map records](../storyboard/src/carnet.json) retain sources, adjustments and limits. Elevation, faction landmarks and paths are navigation aids. Real coordinates, movement time and sight lines require client confirmation.

## Client leads

- **Queues and results.** Follow the [queue display](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_QueueStatusFrame/Mainline/QueueStatusFrame.lua#L740-L766), [match event documentation](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/PvpInfoDocumentation.lua#L1354-L1363) and [scoreboard handling](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_PVPMatch/PVPMatchTable.lua#L402-L433). Check what the actual client exposes at match end.
- **Local pressure.** [Unit position](https://warcraft.wiki.gg/wiki/API%3AUnitPosition) and [distance](https://warcraft.wiki.gg/wiki/API%3AUnitDistanceSquared) are investigation leads. Presence, identity and measurable range need separate tests. [Earlier notes](../design/history/09.fr.md)
- **Native surfaces.** Check [the add-on list](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_AddOnList/AddonList.lua#L355-L384) and [Settings](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Settings.lua#L126-L158) separately on the chosen build.
- **Options for later.** The [comparison notebook](../storyboard/src/sources.json) preserves ten proposals with trade-offs, including inbound calls, responder acknowledgments and objectives needed to win. A saved vote is a design preference only.
