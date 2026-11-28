local _,P=...
local classIDs={WARRIOR=1,PALADIN=2,HUNTER=3,ROGUE=4,PRIEST=5,SHAMAN=7,MAGE=8,WARLOCK=9,DRUID=11}
local armor={WARRIOR=4,PALADIN=4,HUNTER=3,ROGUE=2,PRIEST=1,SHAMAN=3,MAGE=1,WARLOCK=1,DRUID=2}
-- Conservative weapon families. Training, profession and unique-item gates
-- still require the live tooltip; an item-table record cannot prove them.
local weapons={
    WARRIOR={1,2,3,4,6,7,8,9},PALADIN={1,4,6,7,9},HUNTER={1,2,3,6,8,9},
    ROGUE={2,3,4,9},PRIEST={2,4,5,8},SHAMAN={1,2,3,4,5,7,8},
    MAGE={2,5,8,9},WARLOCK={2,5,8,9},DRUID={2,3,4,5,6,8}}
local ranged={WARRIOR={1,2,3,4},HUNTER={1,2,3,4},ROGUE={1,2,3,4},PRIEST={5},MAGE={5},WARLOCK={5},DRUID={6},PALADIN={7},SHAMAN={8}}
local function contains(list,value)
    for _,v in ipairs(list or {}) do if v==value then return true end end
    return false
end
function P.EndgameEligible(g,class,level)
    if #g.classIDs>0 and not contains(g.classIDs,classIDs[class]) then return false end
    local maximum=armor[class] or 0
    if level<40 and (class=='WARRIOR' or class=='PALADIN' or class=='HUNTER' or class=='SHAMAN') then maximum=maximum-1 end
    if g.armorType>maximum then return false end
    if g.weaponType>0 and not contains(weapons[class],g.weaponType) then return false end
    if g.rangedType>0 and not contains(ranged[class],g.rangedType) then return false end
    if g.handType==3 and g.weaponType~=5 and g.weaponType~=7 and class~='WARRIOR' and class~='ROGUE' and class~='HUNTER' then return false end
    return not g.faction or g.faction==P.Safe(UnitFactionGroup,'player')
end
local original=P.ProfileCandidates
function P.ProfileCandidates()
    local legacy=original()
    if not P.EndgameData or not P.char or not P.WeightedStatScore then return legacy end
    local level=P.Safe(UnitLevel,'player') or 1
    if level<=30 then return legacy end
    local horizon=P.PlanningHorizon and P.PlanningHorizon() or 10
    local weights=P.UpgradeWeights()
    local key=P.char.class..':'..P.char.spec..':'..P.char.context..':'..level..':'..horizon..':'..tostring(P.Safe(UnitFactionGroup,'player'))
    if P.ContentFilterSignature then key=key..':'..P.ContentFilterSignature() end
    for _,stat in ipairs(P.UpgradeStats) do key=key..':'..tostring(weights[stat[1]]) end
    if P.endgameCache and P.endgameCache.key==key then return P.endgameCache.rows end
    local result={}
    -- Keep the earlier lists within their audited window. Higher-level rows
    -- come exclusively from the newer database, never an extended level-30 list.
    for _,g in ipairs(legacy) do result[#result+1]=g end
    local eligible={}
    for _,fact in ipairs(P.EndgameData.items) do
        if P.EndgameEligible(fact,P.char.class,60) and not fact.randomSuffix then
            local g={};for field,value in pairs(fact) do g[field]=value end
            local class=P.char.class
            if (class=='WARRIOR' or class=='PALADIN' or class=='HUNTER' or class=='SHAMAN') and g.armorType==armor[class] then g.min=math.max(g.min,40) end
            local value=P.WeightedStatScore(g.sourceStats)
            if value and value>0 then
                local allowed=not P.ContentAllowed or P.ContentAllowed(g)
                eligible[#eligible+1]={item=g,value=value,allowed=allowed}
                if g.equipLoc=='INVTYPE_WEAPON' and (class=='WARRIOR' or class=='ROGUE' or class=='HUNTER') then
                    local off={};for field,v in pairs(g) do off[field]=v end
                    off.slot=17;eligible[#eligible+1]={item=off,value=value,allowed=allowed}
                end
            end
        end
    end
    table.sort(eligible,function(a,b) if a.value~=b.value then return a.value>b.value end return a.item.id<b.item.id end)
    local seen={}
    -- Retain alternatives throughout the ten-level planning horizon, plus 60.
    -- Slot shortlists bound UI work while the entire source database stays local.
    for milestone=level,60 do
        local count,filteredCount={},{}
        if milestone<=level+horizon or milestone==60 then
            for _,entry in ipairs(eligible) do
                local g=entry.item
                if g.min<=milestone and P.EndgameEligible(g,P.char.class,milestone) then
                    local slot=g.slot..(g.sourceKnown and ':known' or ':unknown')
                    local limit=g.sourceKnown and 6 or 2
                    local include=(count[slot] or 0)<limit
                    if include then
                        count[slot]=(count[slot] or 0)+1
                    end
                    -- Add matching alternatives without removing the unfiltered
                    -- benchmarks or previously pinned goals from the catalogue.
                    if entry.allowed and (filteredCount[slot] or 0)<limit then
                        filteredCount[slot]=(filteredCount[slot] or 0)+1;include=true
                    end
                    if include or P.profile and P.profile.tracked and P.profile.tracked[tostring(g.id)] then
                        local identity=g.slot..':'..g.id
                        if not seen[identity] then result[#result+1]=g;seen[identity]=true end
                    end
                end
            end
        end
    end
    P.endgameCache={key=key,rows=result}
    return result
end
local coverage=P.CoverageMessage
function P.CoverageMessage()
    if P.EndgameData and (P.Safe(UnitLevel,'player') or 1)>30 then
        return 'Level 31â€“60 client-derived gear; reviewed '..P.EndgameData.reviewed..'. Weighted-stat shortlist, partial acquisition data. Verify training, profession, quest and unique-item requirements. WoWSims Forever: https://github.com/wowsims/forever'
    end
    return coverage()
end
