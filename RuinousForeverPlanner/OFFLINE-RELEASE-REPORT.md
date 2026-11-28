# Ruinous Forever Planner 0.23.5 — offline test report

Preferred Content now supports multiple source types, rare-spawn and world-drop exclusions, and optional exclusion of unclassified sources. Old single-choice settings migrate without resetting the selected category.

The compiler preserves individual WoWSims acquisition routes and NPC IDs. The rare reference includes 40 explicitly classified rare NPCs from ForeverChanges. Installed QuestieDB NPC rank information supplements this when available. Rare-spawn classification remains incomplete.

Tests cover combined source types, independent exclusions, mixed-source alternatives, legacy migration, checkbox interaction, preservation of pinned goals and unfiltered benchmarks, and shortlist refill for selected methods. Existing gear, quest, guide, profile and tooltip suites remain covered. Live UI and provider behavior still require guild testing.

Sources
https://foreverchanges.pro/rares
https://github.com/wowsims/forever
QuestieDB installed Types/Npc.t.lua and src/meta/npcMeta.lua
https://github.com/cmangos/issues/wiki/creature_template#rank
