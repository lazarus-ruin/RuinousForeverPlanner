# Ruinous Forever Planner — Usage Guide

Version 0.23.5 · WoW Forever · Guild testing build

## 1. Install and open
Fully exit WoW. Copy the RuinousForeverPlanner folder into your Forever client's Interface/AddOns folder, then restart. Enable it in the AddOns list. Open /rfp or click the RFP minimap button. Your settings save through normal logout or reload.

## 2. Navigation
Overview, Gear, Quests and Guide are the main tabs. More contains professions, inventory, selling, class quests, group planning, preparation, priorities, detailed rating, manual class preview and help. Settings is at the upper right. X closes the window. Each tab displays its relevant controls.

## 3. Character and planning profiles
Login detects the actual character class and attempts supported active-spec detection. The spec dropdown changes the planning profile. More → Class profile provides manual class previews. Previewing a profile never changes talents or equipment. Another-class previews cannot establish that your character can use an item.

## 4. Overview
Start with the suggested next action and partial gear rating. An imported route appears when present. The page also offers relevant route controls and XP sampling. Route controls need an imported route. Finish sample appears while a sample is active.

## 5. Gear cards
Each card answers what to target, how much better it appears, how to obtain it and whether to pursue it now. Supported stat differences appear beside your equipped item. Upgrade estimates use editable stat weights. A green badge requires a positive comparison. Unknown data stays labeled for inspection.

## 6. Hovering and inspecting
Hover a target icon or its name area for the target tooltip. Click it to select and expand the item. Hover Your Gear for the equipped tooltip when that slot contains an item. Details expands the full source, requirements and comparison notes.

## 7. Tracking a target
Use the [+] button on a card to track that item. [*] marks a tracked target. Clicking again untracks it. Track priority target offers one-click tracking of the highest-ranked target within your filters, independently of name sorting. Tracking enables the objective tracker.

## 8. Bag alternatives and future replacements
Alternatives expands carried items matching the comparison slot. Hover an alternative for its exact bag-slot tooltip. Slot matching does not establish training or other usability requirements. View future upgrade opens the recommended alternative when visible, or its item tooltip when filters prevent navigation.

## 9. Gear filters and pages
Use the playstyle, equipment-slot and sort dropdowns. Priority puts actionable gains ahead of weaker or already-owned choices. Name sorts alphabetically. Small arrows navigate groups of six cards. Refresh performs a manual gear scan. Equipment and bag changes trigger automatic scans when enabled.

## 10. Game mode, playstyle and content
Settings combines PvE/PvP, Solo/Group/Both and preferred content. Solo uses solo sources. Group focuses on group sources. Both includes both kinds. Older inclusive Group settings are presented as Both.

Preferred Content is a multi-select checkbox panel, also available from Gear's source filter. Combine Quests, Dungeons, Crafting, Vendors / reputation, Open-world drops, PvP rewards and Unclassified sources. All source types selects or clears the full set. A completely empty selection intentionally shows no matching recommendations.

Exclude rare-spawn drops and Exclude random world drops are independent switches. An item remains eligible when another selected acquisition source is available. The primary acquisition text follows the allowed sources. Existing single-choice preferences migrate to matching checkboxes.

Rare identification uses the bundled source reference and NPC rank information from installed QuestieDB when available. Coverage is partial. Unclassified sources can include rare or world drops, so untick that option for a stricter list. Item rarity (green/blue/purple) is separate from rare NPC classification.

Filters apply to visible recommendations and guide detours. Allowed alternatives refill the shortlist. Filtering does not erase pinned goals or remove the underlying unfiltered rating benchmarks.

## 11. Planning horizon and future items
The default is the next ten levels. Choose current level, five, ten or twenty levels in Settings. The horizon affects future gear targets and the gear-aware leveling plan, capped at 60. Show future upgrades controls future gear visibility. An explicit legacy /rfp target milestone remains available until a horizon is selected in Settings.

## 12. Timing advice
Level first identifies a known wear-level requirement or a supported stronger nearby replacement. Prepare first respects a manually blocked prerequisite. Similar and Lower stats favor larger gains or continued leveling. A positive stat estimate alone does not measure travel time, drop chances, gold cost or combat performance.

## 13. Rating and enchants
Overview and Gear show the partial weighted-stat rating. The Gear bar represents that rating; evaluated-position counts are shown separately. More → Rating contains the breakdown. Equipment in bags does not count as worn. Resolved equipped enchants and weapon-hand comparisons are included where supported. Level-60 enchant benchmarks remain incomplete. Full BiS and the level-60 easter egg require a complete verified item-and-enchant set; the bundled data does not certify one.

## 14. Quest recommendations and catalogue
Quests recommends unfinished source-linked gear rewards using character gear and observed quest completion. Its catalogue button opens search and tracking for the installed QuestieDB baseline. Track suggested quest pins the leading quest recommendation. Quest titles are orange. Prerequisites, availability and newer quests can remain unresolved.

## 15. Class quests
More → Class quests shows supported class-chain progression, favoring active and required steps. Track class quest pins the leading step. The installed QuestieDB supplies masks, known prerequisites and completion information. Spell unlocks, class rewards and live access requirements still need inspection.

## 16. Leveling, dungeons and checklists
Guide combines stage hubs, class guidance, gear detours and professions. Content preferences narrow its gear detours. Dungeon comparison estimates a single run against grinding using quest XP and your supplied travel, waiting, clear-time and XP inputs. Defaults are not measured run times. Open Checklist to mark named leveling objectives complete.

## 17. Ordered routes and XP samples
Use the bundled ROUTE-CONVERTER.html to convert a single-character Forever Factoruide .fgguide JSON file. Import the RFP1 text through Import route. Supported observed quest steps can advance automatically. Manual next acknowledges a step. Undo pauses progression for review. Map waypoint requests a destination marker. XP samples count all earned XP and elapsed time, including travel and rest. At least a minute is required. Samples are observations, not route-speed guarantees.

## 18. Professions
Choose More → Professions and select a profession. Open Checklist for named skill-band objectives. Completion is manual. Recipe availability, actual skill gains, materials, specialization and profession requirements need live checks. Gather materials along your leveling route when useful.

## 19. Selling, vendors and disenchanting
More → Sell browses your bag items. Keep item protects a selection. The advisor compares known vendor values with manually supplied net auction and disenchant estimates. Vendor visits record observed stock and prices. Unknown market value is not assumed to be lower. No selling, buying, auction scanning or disenchanting is automated.

## 20. Display and feature settings
Settings contains automatic scans, future upgrades, hiding inferior items, expanded calculations and developer diagnostics. Hiding inferior items only removes measurable negative comparisons; unknowns remain visible. Feature checkboxes control the tracker, minimap button, tooltips and recommendation groups. Named leveling and profession checklists replace numbered action buttons. Stat weights and the dungeon comparison remain available here.

## 21. Sources, limits and testing
Levels 1–30 retain their audited source-list windows. Later gear uses the pinned WoWSims Forever database reviewed 25 November 2026, with 5,531 phase-one base item records through wear level 60. Item presence does not prove current live acquisition. Raid-only sources and unknown phases are excluded. Random suffixes, procs, set effects, weapon DPS and some secondary or school-specific stats are outside the weighted comparisons. Details retains source links and requirements.

QuestieDB is an independent dependency that supplies a quest baseline, not the complete Questie map UI. Classic-derived leveling stages and many profession/dungeon facts remain partial. No talent changes, movement, equipping, quest acceptance, turn-in, purchasing or party messaging is automated.

This release passed offline Lua 5.1 syntax and mocked integration checks. In-game layout, tooltip behavior and source availability still need guild testing. Report your class, spec, level, tab, item or quest and screenshot with any issue.

WoWSims source and MIT attribution: https://github.com/wowsims/forever
See WOWSIMS-LICENSE.txt for the bundled database license.


Rare-source reference: https://foreverchanges.pro/rares
