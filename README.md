# Ruinous Forever Planner

A gear-aware progression planner for WoW Forever, built for the Ruinous guild.

**Current version: 0.23.5 - offline-tested launch candidate.** Live-client acceptance of this version is pending. Prior guild testing does not certify the newer features.

[Download the latest release](https://github.com/lazarus-ruin/RuinousForeverPlanner/releases/latest) · [Read the changelog](CHANGELOG.md)

## What it does

- Provides an **Overview** with current-character next actions and a movable objective tracker.
- Supports combined content filters and independent rare-spawn/world-drop exclusions, with partial source coverage clearly indicated.
- Scans equipped and carried gear, estimates weighted-stat upgrades, and displays a partial optimization rating.
- Connects leveling priorities, class quest chains, professions and dungeon-versus-grinding decisions.
- Imports ordered single-character Factoruide `.fgguide` routes through a local data-only converter.
- Advances supported imported quest steps from observed acceptance, objective and completion state.
- Records vendor observations and compares sell options using transparent manual market estimates.
- Measures actual session XP separately from the grinding baseline.

## Install

1. Close WoW.
2. Copy the **RuinousForeverPlanner** folder into your Forever client's `Interface/AddOns` directory.
3. Enable the addon and a compatible **QuestieDB** installation for the full installed quest catalogue.
4. Open `/rfp`, verify your character profile, and scan gear.

Read the [usage guide](RuinousForeverPlanner/USAGE_GUIDE.md) or open [START-HERE.html](RuinousForeverPlanner/START-HERE.html) locally. Route imports use [ROUTE-CONVERTER.html](RuinousForeverPlanner/ROUTE-CONVERTER.html). The [offline release report](RuinousForeverPlanner/OFFLINE-RELEASE-REPORT.md) includes launch acceptance checks.

## Important limits

External BiS references concentrate on level 30; complete level-60 BiS and all-class unlock mappings are not bundled. Ratings are partial stat estimates, not combat simulations. Imported routes preserve ordered advice, not Factoruide's simulator, pathfinding or automation. Unavailable data remains explicit. The addon does not automatically move, equip, accept quests, sell or disenchant items.

## Development

The addon targets the reviewed Forever interface `16001` and Lua 5.1. Runtime guards do not establish compatibility with an untested client build.

```sh
cd tools
npm install
cd ..
node tools/test.js
```

For the independent native Lua suite, install `tools/requirements-dev.txt` into your Python environment, then run `python tools/test_lua51.py`.

Generated addon data and structured research inputs are included. Local dependency folders, cached web pages, original private document inputs, installation backups and large third-party archives are excluded. The complete document/release pipeline additionally requires those local inputs and the matching QuestieDB source/runtime described in `third_party/manifest.json`.

## Sources and third-party projects

See [SOURCES.md](RuinousForeverPlanner/SOURCES.md) and the upstream notices in [third_party](third_party). QuestieDB and Factoruide are independent projects; their names, data and code retain their respective ownership and licensing. This repository is not an official Blizzard product.


## Level 31–60 gear update, v0.23.0

After level 30, gear targets use the WoWSims Forever client-derived database pinned to commit 59b8622e7631bb30698a54c38230201a39045f53 and reviewed on 25 November 2026. The offline catalogue contains 5,531 phase-one base item records through wear level 60, including lower-level gear that remains useful. Raid-only sources, unknown phases and random-suffix comparisons are excluded from recommendations.

The planner builds a weighted-stat shortlist for your class, spec, faction and level, including the next ten levels and a level-60 planning milestone. Each slot retains up to six known-source options and two options with incomplete acquisition data at each planning level. Dungeon, quest, crafted, reputation and vendor source labels appear alongside targets. Both weapon hands are represented. Some requirements still need live verification, including training, profession skill, unique-equipped rules and quest prerequisites. Source presence does not guarantee current live availability.

Upgrade percentages and the partial rating use the planner's editable stat weights. Weapon DPS, secondary ratings, procs, school-specific bonuses and set effects remain outside that estimate. The level-30 enchant reference remains partial at higher levels. These targets do not certify a complete BiS set. Existing levels 1–30 retain their previous source windows.

WoWSims Forever is MIT licensed. See WOWSIMS-LICENSE.txt.
https://github.com/wowsims/forever

This update passed offline Lua 5.1 and mocked integration checks. Live-client behavior needs guild testing.
