local P=TEST_P
local originalUI,originalMode,originalContext=P.char.ui,P.char.mode,P.char.context
P.char.ui={};P.UIOptions();P.SetPlaystyle('Both')
local u=P.PlayerPreferences()
assert(P.PlanningHorizon()==10,'existing ten-level planning default preserved')
local controls={}
for _,entry in ipairs(P.navigationButtons) do controls[entry.name]=entry.button end
P.OpenPage('Gear')
assert(controls['All slots v']:IsShown() and controls['Priority v']:IsShown(),'Gear filters visible')
assert(not controls['Target tooltip']:IsShown() and not controls['Next bag item']:IsShown(),'legacy tooltip controls hidden')
assert(not controls['Track targets']:IsShown() and not controls['Toggle 1']:IsShown(),'tracking and checklist controls moved into content')
assert(controls['Scan gear']:GetText()=='Refresh','manual refresh remains available')
P.OpenPage('Quests')
assert(controls['Quest catalogue']:IsShown() and not controls['All slots v']:IsShown(),'quest-specific controls')
P.OpenPage('Overview')
assert(controls['Import route']:IsShown() and not controls['Quest catalogue']:IsShown(),'Overview-specific controls')
local overviewText=''
for _,font in ipairs(TEST_FONTS) do
    local parent=font.parent
    if parent and parent.parent and parent.parent.parent==P.plannerWindow then overviewText=font:GetText() or '' end
end
assert(overviewText:find('rating',1,true),'Overview includes gear rating')
controls['More v'].scripts.OnClick(controls['More v'])
assert(P.profileMenuEntries.Professions and P.profileMenuEntries.Rating and P.profileMenuEntries['Class profile'],'advanced pages and manual class override under More')
P.HideProfileMenu()
P.ShowOptions()
local options=P.activeDialog
local function option(name)
    for _,font in ipairs(TEST_FONTS) do
        if font.text==name and font.parent and font.parent.parent==options then return font.parent end
    end
    error('Option missing: '..name)
end
local future=option('Show future upgrades')
future.scripts.OnClick(future)
assert(u.showFuture==false and future:GetChecked()==false,'named preference changes saved UI state')
option('Group').scripts.OnClick(option('Group'))
assert(P.PlaystyleLabel()=='Group' and not P.ContentAllowed({mode='solo'}),'Group filters solo sources')
option('Both').scripts.OnClick(option('Both'))
assert(P.PlaystyleLabel()=='Both' and P.ContentAllowed({mode='solo'}),'Both includes solo and group sources')
options:Hide()
local saved={targets=P.Targets,candidates=P.GearCandidates,estimate=P.UpgradeEstimate,advice=P.GearAdvice,level=TEST_LEVEL}
TEST_LEVEL=30
local a={id=91001,name='Alpha',slot=1,min=30,max=60,mode='solo',effort='quest'}
local b={id=91002,name='Beta',slot=2,min=30,max=60,mode='group',effort='dungeon'}
local c={id=91003,name='Future',slot=1,min=35,max=60,mode='solo',effort='craft'}
local d={id=91004,name='Unknown',slot=13,min=30,max=60,mode='solo',effort='craft'}
P.Targets=function()return {a,b,d}end
P.GearCandidates=function()return {a,b,c,d}end
P.UpgradeEstimate=function(g)return {percent=g==a and 20 or g==b and -10 or nil}end
P.GearAdvice=function(g)return {badge=g==a and 'Upgrade' or g==b and 'Lower stats' or g==c and 'Level first' or 'Inspect first'}end
u.showFuture=true;u.planningHorizon=5;u.hideInferior=false;P.gearSlotFilter=0;P.gearSort='Priority'
assert(#P.DisplayGearTargets(30)==4,'future item included within five-level horizon')
u.planningHorizon=0
assert(#P.DisplayGearTargets(30)==3,'current-level horizon excludes future targets')
u.planningHorizon=10;u.hideInferior=true
assert(#P.DisplayGearTargets(30)==3,'inferior item hidden while unknown estimates remain')
P.gearSlotFilter=1
assert(#P.DisplayGearTargets(30)==2,'slot filter includes current and future options')
P.SetAllContent(false);u.contentSources.quests=true
assert(#P.DisplayGearTargets(30)==1 and P.HighestPriorityGear()==a,'content preference and priority targeting use the filtered list')
P.SetAllContent(true);P.gearSlotFilter=0;P.gearSort='Name'
local sorted=P.DisplayGearTargets(30)
assert(sorted[1]==a and sorted[2]==c,'name sort is consistent')
assert(P.HighestPriorityGear()==a,'priority target is independent of presentation sort')
P.Targets=saved.targets;P.GearCandidates=saved.candidates;P.UpgradeEstimate=saved.estimate;P.GearAdvice=saved.advice;TEST_LEVEL=saved.level
P.char.ui=originalUI;P.char.mode=originalMode;P.Context(originalContext);P.gearSlotFilter=0;P.gearSort=nil
P.OpenPage('Gear')
local first=P.gearCardView.cards[1]
local tracked=P.profile.tracked[tostring(first.item.id)]
first.track.scripts.OnClick()
assert(P.profile.tracked[tostring(first.item.id)]~=tracked,'inline bookmark toggles tracking')
P.profile.tracked[tostring(first.item.id)]=tracked
first.alternatives.scripts.OnClick()
assert(P.gearBagExpanded[first.item.id],'bag alternatives expand inline')
assert(first.currentHit.scripts.OnEnter and first.targetHit.scripts.OnEnter,'hover regions attached to target and equipped content')
print('PASS: contextual navigation, saved preferences, horizon, sorting, filters and inline controls; APIs mocked')
