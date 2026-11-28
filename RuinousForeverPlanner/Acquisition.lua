local _,P=...
local function knownRare(g,description)
    local data=P.RareSourceData
    if data then
        for _,id in ipairs(data.items) do if id==g.id then return true end end
        for _,name in ipairs(data.names) do if description:find(name,1,true) then return true end end
    end
    return description:find('the rare',1,true)~=nil or description:find('rare spawn',1,true)~=nil or description:find('rare elite',1,true)~=nil or description:find('rare boss',1,true)~=nil
end
function P.AcquisitionRoutes(g)
    if type(g.acquisitionRoutes)=='table' then return g.acquisitionRoutes end
    local description=(g.acquire or ''):lower()
    local rare=knownRare(g,description)
    local world=description:find('world drop',1,true)~=nil
    local routes={}
    local function add(kind,flags)
        flags=flags or {};flags.kind=kind;flags.label=g.acquire or 'Source unclassified'
        routes[#routes+1]=flags
    end
    if g.questID or g.questIDs and #g.questIDs>0 or g.effort=='quest' then add('quests',{dungeon=g.mode=='group'}) end
    if g.effort=='craft' then add('crafting') end
    if g.effort=='dungeon' then add('dungeons',{rare=rare,world=world}) end
    if description:find('vendor',1,true) or description:find('reputation',1,true) or description:find('bought from',1,true) then add('vendors') end
    if description:find('pvp',1,true) or description:find('honor rank',1,true) or description:find('battleground',1,true) then add('pvp') end
    if world or rare or #routes==0 and description:find('drop',1,true) then add('outdoor',{rare=rare,world=world}) end
    if #routes==0 then add('unknown') end
    g.acquisitionRoutes=routes
    return routes
end
local rankProvider,rankCache
function P.RareAcquisitionRoute(route)
    if route.rare then return true end
    local npcs=P.baselineProvider and P.baselineProvider.Npc
    if not route.npcID or type(npcs)~='table' or type(npcs.rank)~='function' then return false end
    if rankProvider~=npcs then rankProvider=npcs;rankCache={} end
    local rank=rankCache[route.npcID]
    if rank==nil then
        rank=P.Safe(npcs.rank,route.npcID)
        if type(rank)=='number' then rankCache[route.npcID]=rank end
    end
    -- QuestieDB's NPC metadata uses CreatureEliteType: 2 rare elite, 4 rare.
    return rank==2 or rank==4
end
function P.RouteAllowed(route,u)
    if u.excludeRareSpawns and P.RareAcquisitionRoute(route) then return false end
    if u.excludeWorldDrops and route.world then return false end
    return u.contentSources[route.kind]==true or route.dungeon and u.contentSources.dungeons==true
end
function P.FilteredAcquisition(g)
    local u=P.PlayerPreferences()
    local labels,seen={},{}
    for _,route in ipairs(P.AcquisitionRoutes(g)) do
        if P.RouteAllowed(route,u) and route.label and not seen[route.label] then
            labels[#labels+1]=route.label;seen[route.label]=true
        end
    end
    return #labels>0 and table.concat(labels,'; ') or 'No acquisition source matches the selected filters.'
end
