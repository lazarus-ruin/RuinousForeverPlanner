local _,P=...
P.ContentSourceChoices={{'quests','Quests'},{'dungeons','Dungeons'},{'crafting','Crafting'},{'vendors','Vendors / reputation'},{'outdoor','Open-world drops'},{'pvp','PvP rewards'},{'unknown','Unclassified sources'}}
function P.PlayerPreferences()
    if not P.char then return {} end
    if type(P.char.ui)~='table' then P.char.ui={} end
    local u=P.char.ui
    if u.planningHorizon~=0 and u.planningHorizon~=5 and u.planningHorizon~=10 and u.planningHorizon~=20 then u.planningHorizon=10 end
    if type(u.contentSources)~='table' then
        local old=({Quests='quests',Dungeons='dungeons',Crafting='crafting'})[u.preferredContent]
        u.contentSources={}
        for _,choice in ipairs(P.ContentSourceChoices) do u.contentSources[choice[1]]=not old or old==choice[1] end
    end
    for _,choice in ipairs(P.ContentSourceChoices) do
        if type(u.contentSources[choice[1]])~='boolean' then u.contentSources[choice[1]]=false end
    end
    u.preferredContent=nil
    if u.playstyle~='Solo' and u.playstyle~='Group' and u.playstyle~='Both' then u.playstyle=P.char.mode=='group' and 'Both' or 'Solo' end
    for key,value in pairs({showFuture=true,hideInferior=false,detailedStats=false,diagnostics=false,excludeRareSpawns=false,excludeWorldDrops=false}) do
        if type(u[key])~='boolean' then u[key]=value end
    end
    return u
end
function P.PlanningHorizon() return P.PlayerPreferences().planningHorizon or 10 end
function P.PlaystyleLabel()
    if P.char.mode=='solo' then return 'Solo' end
    return P.PlayerPreferences().playstyle=='Group' and 'Group' or 'Both'
end
function P.SetPlaystyle(value)
    P.PlayerPreferences().playstyle=value
    P.char.mode=value=='Solo' and 'solo' or 'group'
end
function P.ContentAllowed(g)
    if P.PlaystyleLabel()=='Group' and g.mode~='group' then return false end
    local u=P.PlayerPreferences()
    for _,route in ipairs(P.AcquisitionRoutes(g)) do if P.RouteAllowed(route,u) then return true end end
    return false
end
function P.SetAllContent(value)
    local u=P.PlayerPreferences()
    for _,choice in ipairs(P.ContentSourceChoices) do u.contentSources[choice[1]]=value end
end
function P.ContentSummary(compact)
    local u=P.PlayerPreferences();local selected={}
    for _,choice in ipairs(P.ContentSourceChoices) do if u.contentSources[choice[1]] then selected[#selected+1]=choice[2] end end
    local result=#selected==#P.ContentSourceChoices and 'All source types' or #selected==0 and 'No sources selected' or #selected<=2 and table.concat(selected,' + ') or #selected..' source types'
    if compact and #result>22 then result=#selected..' source types' end
    if u.excludeRareSpawns or u.excludeWorldDrops then result=result..(compact and ' *' or ' (filtered)') end
    return result
end
function P.ContentFilterSignature()
    local u=P.PlayerPreferences();local parts={P.PlaystyleLabel(),tostring(u.excludeRareSpawns),tostring(u.excludeWorldDrops)}
    parts[#parts+1]=tostring(P.baselineProvider and P.baselineProvider.Npc)
    for _,choice in ipairs(P.ContentSourceChoices) do parts[#parts+1]=tostring(u.contentSources[choice[1]]) end
    return table.concat(parts,':')
end
