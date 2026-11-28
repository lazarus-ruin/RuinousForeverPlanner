# Changelog

## 0.23.5 — 27 November 2026

### Content filters

- Select multiple acquisition types together, including quests, dungeons, crafting, vendors/reputation, open-world drops and PvP rewards.
- Exclude identified rare-spawn drops and random world drops independently.
- Include or exclude unclassified sources explicitly. Rare identification uses bundled source facts and installed QuestieDB NPC ranks when available. Coverage remains partial.
- Keep an item eligible when another selected acquisition route remains available, and show the allowed route in its acquisition advice.
- Migrate the previous single-choice preference into equivalent checkbox selections.
- Refill filtered gear shortlists with matching alternatives while retaining underlying rating benchmarks and previously pinned goals.

### Validation

Lua 5.1 syntax, native Lua 5.1 mocked integration tests, Fengari checks, source-filter migration, mixed-source exclusions, checkbox interaction and shortlist preservation checks passed. The ZIP was checked against the shipped source files. Live-client behavior and visual acceptance of this release remain pending guild testing.

## 0.23.4 — 26 November 2026

- Reorganized navigation into Overview, Gear, Quests, Guide and More, with controls specific to the selected page.
- Added gear slot filters, priority/name sorting, compact paging arrows and manual refresh alongside automatic gear scanning.
- Added per-item tracking, target/equipped hover areas, expandable carried alternatives and future-upgrade inspection.
- Consolidated preferences for game mode, Solo/Group/Both playstyles, content, display options and feature toggles.
- Added named leveling/profession checklists and configurable current/5/10/20-level planning windows. Ten levels remains the default.
- Included the rating summary in Overview and Gear, retaining the detailed breakdown under More.

## 0.23.3 — 26 November 2026

- Made gear cards lead with the target, estimated gain, acquisition source and whether to pursue it now.
- Added side-by-side target/current equipment comparisons and a partial rating bar.
- Added actionable Upgrade, Similar, Lower stats, Level first, Prepare first, Inspect first and Scan needed states.
- Collapsed detailed calculations, source links and requirements behind Details.

## 0.23.2 — 26 November 2026

- Added structured gear cards with item icons, colored headings, gold labels/dividers and source/status styling.
- Added item icon selection and tooltips, reusable card frames and explicit empty-result guidance.

## 0.23.1 — 26 November 2026

- Added orange quest titles and extra spacing between quest and gear objectives across the planner and tracker.

## 0.23.0 — 25 November 2026

- Added 5,531 pinned, client-derived phase-one base item records through wear level 60, including earlier gear that can remain useful.
- Added higher-level gear shortlists for supported class/spec profiles, faction restrictions, armor transitions and both weapon hands.
- Connected higher-level acquisition and quest-source records to existing gear, priority and rating flows.
- Updated installation to locate the live `_forever_` client folder and verify copied files.

## Known data and testing limits

Recommendations and ratings use editable weighted-stat estimates. Weapon DPS, procs, set effects, random suffixes and some secondary/school-specific stats remain outside those estimates. Acquisition, class training, profession, unique-item and quest requirements can require live inspection. Rare-spawn/source classification is incomplete. A complete certified level-60 BiS set and complete level-60 enchant benchmarks are unavailable. QuestieDB is an independent optional dependency for the broader quest baseline and NPC metadata.

The 0.23 series builds on the previously published 0.22.2 source update. The earlier GitHub tags v0.22.2 and v0.22.6 distributed the same ZIP, whose internal version was 0.22.2.
