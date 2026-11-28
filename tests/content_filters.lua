local P=TEST_P
local originalUI,originalMode=P.char.ui,P.char.mode
P.char.ui={preferredContent='Quests'}
local u=P.PlayerPreferences()
assert(u.contentSources.quests and not u.contentSources.dungeons,'old quest-only selection migrates without resetting to all')
P.char.ui={preferredContent='All content'};u=P.PlayerPreferences();P.SetPlaystyle('Both')
for _,choice in ipairs(P.ContentSourceChoices) do assert(u.contentSources[choice[1]],'all-content migration includes every source type') end
P.SetAllContent(false);u.contentSources.quests=true;u.contentSources.dungeons=true
local quest={mode='solo',acquisitionRoutes={{kind='quests',label='Quest reward'}}}
local dungeon={mode='group',acquisitionRoutes={{kind='dungeons',label='Dungeon boss'}}}
local craft={name='Rare-quality item',quality=3,mode='solo',effort='craft',acquire='Crafted by Tailoring'}
assert(P.ContentAllowed(quest) and P.ContentAllowed(dungeon) and not P.ContentAllowed(craft),'quest and dungeon choices combine with OR semantics')
u.contentSources.crafting=true
assert(P.ContentAllowed(craft),'adding crafting retains other selections')
u.excludeRareSpawns=true
assert(P.ContentAllowed(craft),'rare item quality is not a rare spawn')
local rare={mode='group',acquisitionRoutes={{kind='dungeons',rare=true,label='Rare dungeon boss'}}}
assert(not P.ContentAllowed(rare) and P.ContentAllowed(dungeon),'rare exclusion preserves ordinary dungeon drops')
local provider=P.baselineProvider
u.contentSources.outdoor=true
P.baselineProvider={Npc={rank=function(id)return id==123 and 2 or id==456 and 4 or 1 end}}
assert(not P.ContentAllowed({mode='group',acquisitionRoutes={{kind='dungeons',npcID=123}}}),'QuestieDB rare-elite classification is used when available')
assert(not P.ContentAllowed({mode='solo',acquisitionRoutes={{kind='outdoor',npcID=456}}}),'QuestieDB rare classification is supported')
assert(P.ContentAllowed({mode='group',acquisitionRoutes={{kind='dungeons',npcID=789}}}),'ordinary elite is not mistaken for a rare spawn')
P.baselineProvider=provider
local humar={id=285331,mode='solo',effort='purchase',acquire='Humar the Pridelord, the rare black lion of the Barrens'}
u.contentSources.outdoor=true
assert(not P.ContentAllowed(humar),'published rare-spawn reference and legacy acquisition text are supported')
local world={mode='solo',acquisitionRoutes={{kind='outdoor',world=true,label='World drop'}}}
assert(P.ContentAllowed(world),'world drop allowed before exclusion')
u.excludeWorldDrops=true
assert(not P.ContentAllowed(world),'world exclusion works independently of other source selections')
local mixed={mode='solo',acquisitionRoutes={{kind='outdoor',world=true,rare=true,label='Rare world source'},{kind='quests',label='Allowed quest reward'}}}
assert(P.ContentAllowed(mixed),'an allowed alternative keeps a mixed-source item available')
assert(P.FilteredAcquisition(mixed)=='Allowed quest reward','primary acquisition text excludes the rejected source')
local unknown={mode='solo',effort='purchase',acquire='Source unclassified'}
assert(not P.ContentAllowed(unknown),'unclassified sources can be excluded')
u.contentSources.unknown=true
assert(P.ContentAllowed(unknown),'unknown sources remain independent of known rare/world flags')
P.SetAllContent(false)
assert(not P.ContentAllowed(quest) and P.ContentSummary():find('No sources',1,true),'empty selection stays empty instead of silently enabling everything')

-- Exercise the normal multi-select popup. Selecting one option must not close it
-- or clear a previously selected option.
local owner=CreateFrame('Button',nil,P.plannerWindow)
P.ShowContentFilters(owner)
local popup=P.contentFilterPopup
local function control(name)
    for _,font in ipairs(TEST_FONTS) do
        if font.text==name and font.parent and font.parent.parent==popup then return font.parent end
    end
    error('Missing source checkbox '..name)
end
control('Quests').scripts.OnClick(control('Quests'))
control('Dungeons').scripts.OnClick(control('Dungeons'))
assert(popup:IsShown() and u.contentSources.quests and u.contentSources.dungeons,'popup stays open for multiple selections')
assert(not u.contentSources.crafting,'unchecked options remain excluded')
popup:Hide()

-- Restricted selections must refill the visible shortlist, while keeping the
-- unfiltered rating benchmarks and pinned targets in the underlying catalogue.
local originalData,originalTracked=P.EndgameData,P.profile.tracked
local level=TEST_LEVEL;TEST_LEVEL=60
P.profile.tracked={};P.EndgameData={items={}}
for i=1,12 do
    local kind=i<=6 and 'outdoor' or 'quests'
    P.EndgameData.items[i]={id=980000+i,name='Source fixture '..i,slot=1,min=31,max=60,
        sourceMinLevel=31,sourceEquipLoc='INVTYPE_HEAD',equipLoc='INVTYPE_HEAD',
        sourceStats={ITEM_MOD_INTELLECT_SHORT=100-i},classIDs={},armorType=1,weaponType=0,handType=0,rangedType=0,
        mode='solo',sourceKnown=true,confirmed=true,questIDs={},
        acquire='Fixture source',acquisitionRoutes={{kind=kind,label='Fixture source'}}}
end
P.SetAllContent(true);u.excludeRareSpawns=false;u.excludeWorldDrops=false;P.endgameCache=nil
local originalBenchmarks={}
for _,g in ipairs(P.ProfileCandidates()) do if g.id>980000 then originalBenchmarks[g.id]=true end end
assert(originalBenchmarks[980001] and not originalBenchmarks[980012],'fixture starts with the highest-stat unfiltered shortlist')
P.SetAllContent(false);u.contentSources.quests=true
local candidates=P.ProfileCandidates();local ids={}
for _,g in ipairs(candidates) do ids[g.id]=true end
assert(ids[980012],'lower-ranked allowed quest choices refill the shortlist')
for id in pairs(originalBenchmarks) do assert(ids[id],'source filters preserve the rating benchmark catalogue') end
P.profile.tracked['980012']=true;P.SetAllContent(false)
local kept=false
for _,g in ipairs(P.ProfileCandidates()) do if g.id==980012 then kept=true end end
assert(kept,'changing filters does not erase a pinned target from tracker lookup')
P.EndgameData=originalData;P.profile.tracked=originalTracked;P.endgameCache=nil;TEST_LEVEL=level
P.char.ui=originalUI;P.char.mode=originalMode;P.OpenPage('Gear')
print('PASS: multi-select source migration, exclusions, alternate routes, popup, shortlist refill and pinned benchmark preservation; APIs mocked')
