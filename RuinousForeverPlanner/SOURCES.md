# Sources and evidence

Reviewed October 20, 2026. Primary index: https://foreverchanges.pro/bis . All 38 English list variants linked there were crawled, followed by 634 distinct item pages and 111 linked quest URLs. Every bundled candidate retains its item URL, source-list URL, confirmation flag, source wear requirement when supplied, and random-suffix status. Numeric stats come from the Forever-labeled tooltip, excluding deleted Classic lines. 621 of 634 item pages labeled the record beta-confirmed; 110 quest pages were accessible. research/crawl/report.json records failures. "Confirmed" is the source's claim, not an author-run client test.

Full crawl inputs and compiler are in the developer archive. Item/list facts are source data; no website UI or article narrative is bundled. List order is preserved as source rank, not asserted as a universal upgrade score. Shared class/role mappings are explicit. Source pages and values may change.

Questie baseline integration was checked against the installed QuestieDB 1.0.6 Forever public interface, contract 4, build commit 36ca1ca86f6c1838de479c7c7452eb0a57d5c135. Its baked numeric registry exposes 5,226 quest IDs. Quest.GetAllIds(), Quest.GetAll(id, keys), and RequireContract(4) were reviewed in the provider's API/types. Upstream consumer reference: https://github.com/Questie/Questie/blob/876731025e1e02248c6b19afb46027fd4cf69766/Database/QuestieDB.lua . The provider remains a separate installed addon; no Questie code/database copy is redistributed. Names/objectives are read in memory from the user's provider. Availability is not inferred solely from false completion flags.

Client APIs: APIDocumentation export https://atraeau.github.io/WoW-Addons/ , build 70170/interface 16001, and https://github.com/Gethe/wow-ui-source/tree/forever . Source presence is evidence of a symbol/contract, not proof of restricted behavior, combat safety or visual correctness. Source-confirmed stats remain separate from actual equipped/bag snapshots.

Classic-derived 1-60 leveling references and per-stage provenance remain in Data.lua and the PRD. All nonverified Forever route details are planning guidance. The original nine-page v0.5 was reconciled and preserved in the updated PDF. Its historical planning-only instruction was superseded by the user's implementation request. Its linked YouTube channel did not expose a reviewable gameplay catalogue; no gameplay fact is attributed to it.

Tooltip integration reviewed against Forever branch TooltipDataHandler.lua (AddTooltipPostCall and SetLootItem/GetLootItem delegation) and GameTooltip.lua (GetItem wrapper):
https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua
https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_GameTooltip/Mainline/GameTooltip.lua

## Ten-level efficiency / five-player data (reviewed October 20, 2026)
https://foreverchanges.pro/dungeons and its 35 linked detail pages: factual level bands, quest IDs, faction, beta reference XP and reward/drop item IDs only. The offline compiler excludes Upper Blackrock Spire; 34 dungeon/wing rows, 331 quest rows and 2,058 reward/drop rows remain. Quest XP records without beta evidence remain unknown. Classic dungeon bands are expressly unconfirmed in Forever. No source prose, upstream addon code, assumed drop odds or clear times are redistributed. Cached inputs and compiler are in the source archive.
https://www.icy-veins.com/wow-classic/leveling-guide reviewed for the general policy of batching objectives, accounting for travel/group quality, and distinguishing prepared quest runs from prolonged farming; exact policy thresholds are RFP heuristics.
C_Map.GetAreaInfo, GetRealZoneText, UnitXP, UnitXPMax, GetTime, C_TooltipInfo.GetHyperlink and PLAYER_XP_UPDATE were verified against the supplied Forever API export. English base-DPS text parsing is guarded and not guaranteed in a live client. No character-DPS simulation or ten-level time-to-level forecast is claimed.

Enchant and off-hand correction (v0.18): https://foreverchanges.pro/professions/enchanting supplies 165 factual enchant records and published-profile associations. 103 effects are recognized static numeric stats; others remain explicitly unscored. Candidate enchant benchmarks use only matching published level-30 profile references, not arbitrary level eligibility inferred from maker skill. Base-versus-exact item-link stat reads prevent double counting; a guarded English permanent-enchant tooltip parser is the fallback. ItemEnchantmentPermanent is documented in the Forever UI source: https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TooltipInfoSharedDocumentation.lua . The import correction recognizes slot-held, slot-shield, slot-two-hand and slot-relic; unknown future slot-* sections now stop the crawl rather than silently disappearing. Current crawl: 38 lists, 634 item records (621 source-confirmed), 111 linked quest URLs, 110 accessible pages; quest 79242 returns 404. This is source verification, not live client testing.


## v0.20 professions / active spec / world tooltips
Reviewed 2026-10-21: https://www.wow-professions.com/forever and its ten linked Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking, Tailoring, Mining, First Aid, Cooking and Fishing guides. Herbalism/Skinning summaries use their /classic/ guides. ProfessionData.lua contains concise attributed summaries; research/professions.json records provenance. Later missing recipe routes remain incomplete; changed skill ranges must not be replaced with unverified Classic recipes. No exact shopping list, learned-recipe scan, measured prices, or optimal-time claim.

The local Forever API export includes GetProfessions, GetProfessionInfo, C_SpecializationInfo.GetSpecialization/GetSpecializationInfo, hooksecurefunc, GetLootSlotLink and C_Container.GetContainerItemLink. Export presence verifies symbols/signatures where documented, not live operation. GameTooltip method hooks are individually guarded and secured; loot/bag paths and spec detection need live QA.


## v0.21 class quests, merchant data and QuestieDB bundle
Class quest data is read live through QuestieDB contract 4 named fields. QuestieDB source schema and runtime method declarations were checked in the installed 1.0.6 distribution. No upstream quest table is copied into planner code. The separate combined bundle carries unchanged QuestieDB runtime, GPL/licensing/provenance notices, contributor credits in upstream files, and corresponding source from commit 36ca1ca86f6c1838de479c7c7452eb0a57d5c135. See third_party/manifest.json for file hashes. Licensing notice reviewed 2026-10-21: https://github.com/Questie/QuestieDB/blob/master/LICENSE.md .
Vendor values are local client observations, not web market prices. Verified export symbols include C_MerchantFrame.GetItemInfo, GetMerchantNumItems, GetMerchantItemLink, UnitName/time, merchant events and C_SpellBook.ContainsAnyDisenchantSpell. Legacy GetMerchantItemInfo is absent and not used. Expected AH/DE net values are manual; no Forever disenchant yield table has been established.


## v0.22 route compatibility and launch review
Factoruide JSON route format reviewed at https://github.com/brouznouf/factoruide/tree/db1fd579c3a3dec7fd4d503cc3bab5e784a013a9 (October 30, 2026). Independent data-only converter; no upstream implementation or sample route is bundled. Inputs are restricted to explicitly Forever single-character .fgguide JSON versions 1/2, not executable Lua. Fields were checked against export/types.rs, export/lua.rs and the upstream 870-step example. Retained semantics and unsupported cases are documented in usage section 20.

Druid Cat Form source: https://foreverchanges.pro/druid-cat-form ; level-20 class chain with race/faction variants. The https://foreverchanges.pro/bis index still labels its gear lists level 30 on October 30; cached item facts are October 20 evidence, not a refreshed launch database. Native map-point construction is runtime-guarded; export presence alone does not certify that helper in the launch client.


## Level 31–60 gear update, v0.23.0

After level 30, gear targets use the WoWSims Forever client-derived database pinned to commit 59b8622e7631bb30698a54c38230201a39045f53 and reviewed on 25 November 2026. The offline catalogue contains 5,531 phase-one base item records through wear level 60, including lower-level gear that remains useful. Raid-only sources, unknown phases and random-suffix comparisons are excluded from recommendations.

The planner builds a weighted-stat shortlist for your class, spec, faction and level, including the next ten levels and a level-60 planning milestone. Each slot retains up to six known-source options and two options with incomplete acquisition data at each planning level. Dungeon, quest, crafted, reputation and vendor source labels appear alongside targets. Both weapon hands are represented. Some requirements still need live verification, including training, profession skill, unique-equipped rules and quest prerequisites. Source presence does not guarantee current live availability.

Upgrade percentages and the partial rating use the planner's editable stat weights. Weapon DPS, secondary ratings, procs, school-specific bonuses and set effects remain outside that estimate. The level-30 enchant reference remains partial at higher levels. These targets do not certify a complete BiS set. Existing levels 1–30 retain their previous source windows.

WoWSims Forever is MIT licensed. See WOWSIMS-LICENSE.txt.
https://github.com/wowsims/forever

This update passed offline Lua 5.1 and mocked integration checks. Live-client behavior needs guild testing.
