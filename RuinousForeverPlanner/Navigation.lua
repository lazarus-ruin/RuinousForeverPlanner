local _,P=...
P.GearSlots={{'All slots',0},{'Head',1},{'Neck',2},{'Shoulders',3},{'Back',15},{'Chest',5},{'Wrists',9},{'Hands',10},{'Waist',6},{'Legs',7},{'Feet',8},{'Rings',11},{'Trinkets',13},{'Main hand',16},{'Off hand',17},{'Ranged / relic',18}}
function P.DisplayGearTargets(level,sortOverride)
    local list={}
    local sort=sortOverride or P.gearSort
    local preferences=P.PlayerPreferences()
    local candidates=P.Targets(level)
    if preferences.showFuture then
        local horizon=math.min(60,level+P.PlanningHorizon())
        for _,g in ipairs(P.GearCandidates()) do
            if g.min>level and g.min<=horizon and g.min<=g.max and (P.char.mode=='group' or g.mode=='solo') and (not g.faction or g.faction==P.Safe(UnitFactionGroup,'player')) then candidates[#candidates+1]=g end
        end
    end
    for _,g in ipairs(candidates) do
        if (not P.gearSlotFilter or P.gearSlotFilter==0 or g.slot==P.gearSlotFilter) and P.ContentAllowed(g) then
            local estimate=P.UpgradeEstimate(g)
            local advice=P.GearAdvice(g)
            local rank=({Upgrade=1,['Group needed']=2,['Prepare first']=3,['Inspect first']=4,['Scan needed']=4,Similar=5,['Level first']=6,['Lower stats']=7,['In your bags']=8,Equipped=9})[advice.badge] or 4
            if not preferences.hideInferior or not estimate.percent or estimate.percent>=-.05 then list[#list+1]={item=g,percent=estimate.percent,rank=rank} end
        end
    end
    table.sort(list,function(a,b)
        if sort~='Name' then
            if a.rank~=b.rank then return a.rank<b.rank end
            if (a.percent~=nil)~=(b.percent~=nil) then return a.percent~=nil end
            if a.percent and b.percent and a.percent~=b.percent then return a.percent>b.percent end
        end
        if a.item.name~=b.item.name then return a.item.name<b.item.name end
        if a.item.id~=b.item.id then return a.item.id<b.item.id end
        return a.item.slot<b.item.slot
    end)
    local result={}
    for _,entry in ipairs(list) do result[#result+1]=entry.item end
    return result
end
function P.HighestPriorityGear()
    return P.DisplayGearTargets(P.Safe(UnitLevel,'player') or 1,'Priority')[1]
end
function P.JumpToGear(id)
    for i,g in ipairs(P.DisplayGearTargets(P.Safe(UnitLevel,'player') or 1)) do
        if g.id==id then
            P.inspectIndex=i;P.gearCardExpanded=P.gearCardExpanded or {};P.gearCardExpanded[id]=true
            P.OpenPage('Gear');return true
        end
    end
    return false
end
local pages={
    ['Track targets']={Preparation=true},['Quest catalogue']={Quests=true,['Class quests']=true},
    ['Page -']={Gear=true},['Page +']={Gear=true},
    ['Previous item']={Sell=true},['Next item']={Sell=true},
    ['Profession v']={Professions=true},['Scan gear']={Now=true,Gear=true,Inventory=true,Rating=true},
    ['Content v']={Gear=true,Guide=true,Group=true},['Mode v']={Gear=true,Quests=true,Guide=true,Group=true},
    ['Checklist']={Guide=true,Professions=true},['Dungeon comparison']={Guide=true,Group=true},
    ['All slots v']={Gear=true},['Priority v']={Gear=true},
    ['Import route']={Now=true,Guide=true},['Map waypoint']={Now=true},['Manual next']={Now=true},['Undo']={Now=true},['Auto progress']={Now=true},
    ['Start XP sample']={Now=true},['Finish sample']={Now=true},['Launch checks / report']={Help=true}}
local always={Overview=true,Gear=true,Quests=true,Guide=true,['More v']=true,Settings=true,X=true,['Spec v']=true}
function P.UpdateNavigation(page)
    local footer={}
    for _,entry in ipairs(P.navigationButtons or {}) do
        local name,b=entry.name,entry.button
        local visible=always[name] or pages[name] and pages[name][page]
        local index=tonumber(name:match('^Toggle (%d)$'))
        if index then
            visible=page=='Sell' and index==1
            b:SetText(page=='Sell' and 'Keep item' or 'Complete step '..index)
        end
        if name=='Track top upgrade' then visible=page=='Now' or page=='Gear' or page=='Quests' or page=='Guide' or page=='Sell' or page=='Class quests' end
        if name=='Map waypoint' or name=='Manual next' or name=='Undo' or name=='Auto progress' then visible=visible and P.char.route~=nil end
        if name=='Finish sample' then visible=visible and P.sessionSample~=nil end
        if name=='Mode v' then b:SetText(P.char.context..' / '..P.PlaystyleLabel()..' v') end
        if name=='Content v' then b:SetText(P.ContentSummary(true)..' v') end
        if name=='Scan gear' then b:SetText('Refresh') end
        if name=='Page -' or name=='Page +' then
            b:SetText(name=='Page -' and '<' or '>')
            b:ClearAllPoints();b:SetWidth(32)
            b:SetPoint('BOTTOM',P.plannerWindow,'BOTTOM',name=='Page -' and -80 or 80,10)
        end
        if name=='All slots v' then
            local label='All slots'
            for _,slot in ipairs(P.GearSlots) do if slot[2]==P.gearSlotFilter then label=slot[1] end end
            b:SetText(label..' v')
        end
        if name=='Priority v' then b:SetText((P.gearSort or 'Priority')..' v') end
        if name=='Overview' or name=='Gear' or name=='Quests' or name=='Guide' or name=='More v' then
            local active=(page=='Now' and name=='Overview') or page==name or name=='More v' and page~='Now' and page~='Gear' and page~='Quests' and page~='Guide'
            b:SetText(active and '|cffffaa00'..name..'|r' or name)
        end
        if visible then
            b:Show()
            if entry.footer and name~='Page -' and name~='Page +' then footer[#footer+1]=b end
        else b:Hide() end
    end
    local rows=math.ceil(#footer/5)
    for i,b in ipairs(footer) do
        b:ClearAllPoints();b:SetWidth(144)
        b:SetPoint('TOPLEFT',12+((i-1)%5)*150,-(690-16-rows*32)-math.floor((i-1)/5)*32)
    end
    if P.plannerScroll then
        P.plannerScroll:ClearAllPoints()
        P.plannerScroll:SetPoint('TOPLEFT',16,-148)
        P.plannerScroll:SetPoint('BOTTOMRIGHT',-36,rows*32+26)
    end
    if P.paginationLabel then if page=='Gear' then P.paginationLabel:Show() else P.paginationLabel:Hide() end end
end
local efficiency=P.EfficiencyCandidates
function P.EfficiencyCandidates()
    local result={}
    for _,g in ipairs(efficiency()) do if P.ContentAllowed(g) then result[#result+1]=g end end
    return result
end
