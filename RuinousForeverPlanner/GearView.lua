local _,P=...
local gold='|cffffdf70'
local orange='|cffffaa00'
local cyan='|cff55dfff'
local reset='|r'
local function field(label,value)
    return gold..label..': '..reset..tostring(value or 'Pending / unavailable')
end
function P.ThemedLines(lines)
    local result={}
    for i,line in ipairs(lines) do
        if i==1 then result[i]=cyan..line..reset
        elseif i==2 then result[i]='|cffc76cff'..line..reset
        elseif not line:find('|c',1,true) and not line:find('https://',1,true) then
            local label,value=line:match('^([^:]+): (.+)$')
            result[i]=label and field(label,value) or line
        else result[i]=line end
    end
    return result
end
local function outline(parent,r,g,b)
    for _,edge in ipairs({'TOP','BOTTOM','LEFT','RIGHT'}) do
        local texture=parent:CreateTexture(nil,'BORDER')
        texture:SetColorTexture(r,g,b,1)
        if edge=='TOP' or edge=='BOTTOM' then
            texture:SetHeight(1)
            texture:SetPoint(edge..'LEFT',parent,edge..'LEFT',0,0)
            texture:SetPoint(edge..'RIGHT',parent,edge..'RIGHT',0,0)
        else
            texture:SetWidth(1)
            texture:SetPoint('TOP'..edge,parent,'TOP'..edge,0,0)
            texture:SetPoint('BOTTOM'..edge,parent,'BOTTOM'..edge,0,0)
        end
    end
end
local function text(parent,template,width)
    local font=parent:CreateFontString(nil,'OVERLAY',template)
    font:SetWidth(width)
    font:SetJustifyH('LEFT')
    font:SetJustifyV('TOP')
    font:SetSpacing(3)
    return font
end
function P.HideGearCards()
    if P.gearCardView then P.gearCardView:Hide() end
end
local green='|cff40e080'
local red='|cffff6060'
local function iconFor(id,size)
    local icon=P.Safe(C_Item and C_Item.GetItemIconByID,id)
    if type(icon)~='string' and type(icon)~='number' then icon='Interface\\Icons\\INV_Misc_QuestionMark' end
    return '|T'..icon..':'..size..'|t'
end
function P.GearAdvice(g)
    local estimate=P.UpgradeEstimate(g)
    local state=P.CandidateOwned(g)
    local replacement=P.ShortTermReplacement(g)
    local details=P.CandidateDetails(g)
    local level=P.Safe(UnitLevel,'player') or 0
    local advice={estimate=estimate,details=details,replacement=replacement,badge='Inspect first',color=gold,
        gain='Gain unknown',why='Compare the item tooltip with your equipped gear before spending time or gold.'}
    if estimate.percent then
        advice.gain=P.UpgradeDisplay({percent=estimate.percent,text=string.format('%+.1f%% estimated weighted stats',estimate.percent)})
        if estimate.percent>=.05 then
            advice.badge='Upgrade';advice.color=green
            advice.why='A positive weighted-stat gain. Check the source, requirements and cost before pursuing it.'
        elseif estimate.percent<=-.05 then
            advice.badge='Lower stats';advice.color=red
            advice.why='Lower weighted stats than your current equipment. Keep your current item unless another effect matters more.'
        else
            advice.badge='Similar';advice.color=cyan
            advice.why='Very little weighted-stat gain. Prioritize larger upgrades or continue leveling.'
        end
    end
    if P.scanStale or P.deferred or not P.snapshot or #P.snapshot.errors>0 then
        advice.badge='Scan needed';advice.color=gold
        advice.why='Scan your gear outside combat before choosing an upgrade.'
    elseif state=='Equipped' then
        advice.badge='Equipped';advice.color=cyan;advice.why='You already have this item equipped.'
    elseif state=='In bags (not equipped)' then
        advice.badge='In your bags';advice.color=cyan;advice.why='Inspect the item already in your bags before planning another trip.'
    elseif g.min>level or details and details.minLevel and details.minLevel>level then
        advice.badge='Level first';advice.color=cyan
        advice.why='Plan for level '..math.max(g.min,details and details.minLevel or 0)..' before pursuing this item.'
    elseif replacement then
        advice.badge='Level first';advice.color=cyan;advice.why=replacement.text
    elseif P.profile.gates[tostring(g.id)]=='blocked' then
        advice.badge='Prepare first';advice.color=gold;advice.why='You marked this target as blocked. Finish its prerequisites first.'
    elseif g.sourceKnown==false then
        advice.badge='Inspect first';advice.color=gold
        advice.why='The acquisition source is still unknown. Confirm where it comes from before planning a trip.'
    elseif g.mode=='group' and P.char.mode=='solo' and estimate.percent and estimate.percent>0 then
        advice.badge='Group needed';advice.color=gold;advice.why='A positive weighted-stat gain, but this source requires a group. Prepare its quests before joining a run.'
    end
    if not estimate.percent then advice.gain='Estimate unavailable â€” inspect both items' end
    local source=P.FilteredAcquisition and P.FilteredAcquisition(g) or g.acquire or ''
    if source=='' or source:find('source incomplete',1,true) or source:find('Inspect source and live tooltip',1,true) then
        source='Source not yet confirmed. Check Details before traveling.'
    end
    source=source:gsub('recipe spell %d+','recipe (see Details)'):gsub(' %[%d+%]','')
    advice.source=source
    return advice
end
local function statChanges(g,details,worn)
    if g.randomSuffix then return 'Inspect the exact item variant before comparing stats.' end
    if g.slot==16 or g.slot==17 then return 'Weapon set: inspect both hands.' end
    if not details or not details.stats or not worn or not worn.details or not worn.details.stats or P.scanStale or P.deferred or not P.snapshot or #P.snapshot.errors>0 then return 'Detailed comparison needs a complete gear scan.' end
    local lines={}
    for _,stat in ipairs(P.UpgradeStats) do
        local before=worn.details.stats[stat[1]] or 0
        local after=details.stats[stat[1]] or 0
        if type(before)=='number' and type(after)=='number' and before==before and after==after then
            local difference=after-before
            if difference~=0 and #lines<4 then
                lines[#lines+1]=(difference>0 and green or red)..string.format('%+g %s',difference,stat[2])..reset
            end
        end
    end
    return #lines>0 and table.concat(lines,'\n') or 'No change in compared stats.'
end
local function panel(parent,width,r,g,b)
    local f=CreateFrame('Frame',nil,parent)
    f:SetWidth(width)
    local bg=f:CreateTexture(nil,'BACKGROUND')
    bg:SetAllPoints();bg:SetColorTexture(.035,.045,.06,1)
    outline(f,r or .65,g or .49,b or .18)
    return f
end
local function createView(parent)
    local view=CreateFrame('Frame',nil,parent)
    view:SetPoint('TOPLEFT');view:SetWidth(704)
    view.banner=panel(view,704,.12,.55,.85)
    view.banner:SetPoint('TOPLEFT')
    view.header=text(view.banner,'GameFontHighlight',440)
    view.header:SetPoint('TOPLEFT',12,-12)
    view.summary=text(view.banner,'GameFontNormalLarge',220)
    view.summary:SetPoint('TOPLEFT',474,-12)
    view.bar=panel(view.banner,210)
    view.bar:SetHeight(12);view.bar:SetPoint('TOPLEFT',476,-58)
    view.fill=view.bar:CreateTexture(nil,'ARTWORK')
    view.fill:SetPoint('TOPLEFT',2,-2);view.fill:SetHeight(8)
    view.fill:SetColorTexture(.12,.85,.08,1)
    view.coverage=text(view.banner,'GameFontHighlightSmall',218)
    view.coverage:SetPoint('TOPLEFT',476,-80)
    view.cards={}
    for i=1,6 do
        local card=panel(view,704)
        card.title=text(card,'GameFontNormalLarge',490)
        card.title:SetPoint('TOPLEFT',12,-12)
        card.badge=text(card,'GameFontNormal',140)
        card.badge:SetPoint('TOPRIGHT',-48,-14)
        card.icon=CreateFrame('Button',nil,card)
        card.icon:SetSize(44,44);outline(card.icon,.65,.49,.18)
        card.iconText=text(card.icon,'GameFontHighlight',44)
        card.iconText:SetPoint('TOPLEFT',1,-1)
        card.icon:SetScript('OnEnter',function(self) if card.item then P.ItemTooltip({mode='target',id=card.item.id},self) end end)
        card.icon:SetScript('OnLeave',function() P.HideItemTooltip() end)
        card.icon:SetScript('OnClick',function() P.JumpToGear(card.item.id) end)
        card.targetHit=CreateFrame('Button',nil,card)
        card.targetHit:SetWidth(168)
        card.targetHit:SetScript('OnEnter',function(self) if card.item then P.ItemTooltip({mode='target',id=card.item.id},self) end end)
        card.targetHit:SetScript('OnLeave',P.HideItemTooltip)
        card.targetHit:SetScript('OnClick',function()P.JumpToGear(card.item.id)end)
        card.currentHit=CreateFrame('Button',nil,card)
        card.currentHit:SetWidth(220)
        card.currentHit:SetScript('OnEnter',function(self)
            if card.item and P.snapshot and P.snapshot.equipped[card.item.slot] then P.ItemTooltip({mode='equipped',slot=card.item.slot},self) end
        end)
        card.currentHit:SetScript('OnLeave',P.HideItemTooltip)
        card.track=CreateFrame('Button',nil,card,'UIPanelButtonTemplate')
        card.track:SetSize(32,26);card.track:SetPoint('TOPRIGHT',-8,-8)
        card.track:SetScript('OnClick',function()
            P.ToggleTracked(card.item.id);P.UIOptions().tracker=true;P.UpdateControls();P.Render()
        end)
        card.target=text(card,'GameFontHighlight',168)
        card.comparison=text(card,'GameFontHighlight',220)
        card.current=text(card,'GameFontHighlight',220)
        card.dividers={}
        for _,x in ipairs({236,464}) do
            local divider=card:CreateTexture(nil,'BORDER')
            divider:SetWidth(1);divider:SetColorTexture(.25,.36,.42,1)
            card.dividers[#card.dividers+1]={texture=divider,x=x}
        end
        card.why=text(card,'GameFontHighlight',676)
        card.details=text(card,'GameFontHighlightSmall',676)
        card.toggle=CreateFrame('Button',nil,card,'UIPanelButtonTemplate')
        card.toggle:SetSize(100,24)
        card.toggle:SetScript('OnClick',function()
            P.gearCardExpanded=P.gearCardExpanded or {}
            local current=P.gearCardExpanded[card.item.id]
            if current==nil then current=P.PlayerPreferences().detailedStats end
            P.gearCardExpanded[card.item.id]=not current
            P.Render()
        end)
        card.alternatives=CreateFrame('Button',nil,card,'UIPanelButtonTemplate')
        card.alternatives:SetSize(160,24)
        card.alternatives:SetScript('OnClick',function()
            P.gearBagExpanded=P.gearBagExpanded or {}
            P.gearBagExpanded[card.item.id]=not P.gearBagExpanded[card.item.id];P.Render()
        end)
        card.jump=CreateFrame('Button',nil,card,'UIPanelButtonTemplate')
        card.jump:SetSize(180,24)
        card.jump:SetScript('OnClick',function(self)
            if card.futureID and not P.JumpToGear(card.futureID) then P.ItemTooltip({mode='target',id=card.futureID},self) end
        end)
        card.bagButtons={}
        view.cards[i]=card
    end
    view.footer=panel(view,704,.14,.5,.7)
    view.notes=text(view.footer,'GameFontHighlight',676)
    view.notes:SetPoint('TOPLEFT',12,-12)
    return view
end
local function place(font,x,y,value)
    font:ClearAllPoints();font:SetPoint('TOPLEFT',x,-y);font:SetText(value)
end
function P.RenderGearCards(parent,body,scroll,headers)
    local view=P.gearCardView
    if not view then view=createView(parent);P.gearCardView=view end
    body:Hide();view:Show()
    local level=P.Safe(UnitLevel,'player') or 1
    local class=P.char.class:sub(1,1)..P.char.class:sub(2):lower()
    local header={headers[1],headers[2],field('Character',class..' | Actual level '..level)}
    local targets=P.DisplayGearTargets(level)
    P.inspectIndex=math.max(1,math.min(#targets,P.inspectIndex))
    local start=math.floor((P.inspectIndex-1)/6)*6+1
    header[#header+1]=field('Page',math.floor((start-1)/6)+1)..' / '..math.max(1,math.ceil(#targets/6))
    if P.paginationLabel then P.paginationLabel:SetText('Page '..(math.floor((start-1)/6)+1)..' of '..math.max(1,math.ceil(#targets/6))) end
    if #targets==0 then
        header[#header+1]='No verified current-level gear targets in this profile / activity filter.'
        for _,line in ipairs(P.ClassLevelNotes(level)) do header[#header+1]=line end
        for _,line in ipairs(P.UpcomingTargetLines(level)) do header[#header+1]=line end
        header[#header+1]='Equipped items below are this character inventory, not recommended targets.'
        for _,slot in ipairs(P.slotOrder) do
            local worn=P.snapshot and P.snapshot.equipped[slot]
            if worn then header[#header+1]=field(P.slotNames[slot],worn.name or ('Item '..worn.id)) end
        end
    end
    view.header:SetText(table.concat(P.ThemedLines(header),'\n'))
    local rating=P.OptimizationReport()
    local percent=rating.percent
    view.summary:SetText(gold..'Gear Summary'..reset..'\n'..(percent and string.format('%.1f%%',percent) or 'Scan needed'))
    view.fill:SetWidth(math.max(1,206*math.min(1,math.max(0,(percent or 0)/100))))
    if percent then view.fill:Show() else view.fill:Hide() end
    view.coverage:SetText('Partial weighted-stat rating\n'..rating.ratedSlots..' / '..rating.totalSlots..' positions evaluated')
    local bannerHeight=math.max(116,view.header:GetStringHeight()+24)
    view.banner:SetHeight(bannerHeight)
    local y=bannerHeight+14
    for i,card in ipairs(view.cards) do
        local g=targets[start+i-1]
        if g then
            card.item=g;card.index=start+i-1
            card:ClearAllPoints();card:SetPoint('TOPLEFT',0,-y);card:Show()
            local advice=P.GearAdvice(g)
            card.track:SetText(P.profile.tracked[tostring(g.id)] and '|cffffdf70[*]|r' or '[+]')
            card.title:SetText(orange..'Candidate '..card.index..': '..g.name..reset)
            card.badge:SetText(advice.color..advice.badge..reset)
            local top=card.title:GetStringHeight()+26
            card.icon:ClearAllPoints();card.icon:SetPoint('TOPLEFT',12,-top)
            card.iconText:SetText(iconFor(g.id,42))
            place(card.target,64,top,gold..'Target'..reset..'\n'..g.name..'\n'..P.slotNames[g.slot]..' | level '..math.max(g.min,advice.details and advice.details.minLevel or 0))
            local worn=P.snapshot and P.snapshot.equipped[g.slot]
            place(card.comparison,248,top,cyan..'Compared with yours'..reset..'\n'..advice.gain..'\n'..statChanges(g,advice.details,worn))
            local current=worn and (iconFor(worn.id,28)..' '..(worn.name or ('Item '..worn.id))) or 'Empty / scan unavailable'
            place(card.current,476,top,cyan..'Your Gear'..reset..'\n'..current)
            local rowHeight=math.max(48,card.target:GetStringHeight(),card.comparison:GetStringHeight(),card.current:GetStringHeight())
            card.targetHit:ClearAllPoints();card.targetHit:SetPoint('TOPLEFT',64,-top);card.targetHit:SetHeight(rowHeight)
            card.currentHit:ClearAllPoints();card.currentHit:SetPoint('TOPLEFT',476,-top);card.currentHit:SetHeight(rowHeight)
            for _,divider in ipairs(card.dividers) do
                divider.texture:ClearAllPoints();divider.texture:SetPoint('TOPLEFT',divider.x,-top)
                divider.texture:SetHeight(rowHeight)
            end
            local whyY=top+rowHeight+16
            place(card.why,12,whyY,field('Get it',advice.source)..'\n'..field('Worth it now',advice.color..advice.why..reset))
            local expanded=P.gearCardExpanded and P.gearCardExpanded[g.id]
            if expanded==nil then expanded=P.PlayerPreferences().detailedStats end
            card.toggle:SetText(expanded and 'Less' or 'Details')
            local height=whyY+math.max(24,card.why:GetStringHeight())+16
            card.toggle:ClearAllPoints();card.toggle:SetPoint('TOPLEFT',592,-height)
            local alternatives=P.BagAlternatives(g.slot)
            card.alternatives:ClearAllPoints();card.alternatives:SetPoint('TOPLEFT',12,-height)
            card.alternatives:SetText('Alternatives ('..#alternatives..')')
            card.futureID=advice.replacement and advice.replacement.item and advice.replacement.item.id
            card.jump:ClearAllPoints();card.jump:SetPoint('TOPLEFT',184,-height);card.jump:SetText('View future upgrade')
            if card.futureID then card.jump:Show() else card.jump:Hide() end
            height=height+34
            for _,b in ipairs(card.bagButtons) do b:Hide() end
            if P.gearBagExpanded and P.gearBagExpanded[g.id] then
                for n,item in ipairs(alternatives) do
                    local b=card.bagButtons[n]
                    if not b then
                        b=CreateFrame('Button',nil,card,'UIPanelButtonTemplate');b:SetSize(676,24)
                        b:SetScript('OnEnter',function(self)if self.bagItem then P.ItemTooltip({mode='bag',bag=self.bagItem.bag,slot=self.bagItem.slot},self) end end)
                        b:SetScript('OnLeave',P.HideItemTooltip)
                        card.bagButtons[n]=b
                    end
                    b.bagItem=item;b:ClearAllPoints();b:SetPoint('TOPLEFT',12,-height)
                    b:SetText((item.name or ('Item '..item.id))..' — bag '..item.bag..' / '..item.slot..' (inspect usability)');b:Show()
                    height=height+30
                end
            end
            local details={field('State',P.CandidateOwned(g)),field('Estimate',advice.estimate.text),
                field('Candidate stats',P.StatSummary(advice.details)),field('Requirements',g.levelNote or 'Verify the live tooltip'),
                field('Acquisition',g.acquire),field('Reference',cyan..g.source..reset)}
            if g.materials and g.materials~='' then details[#details+1]=field('Materials',g.materials) end
            if P.PlayerPreferences().diagnostics then details[#details+1]=field('Diagnostics','Item '..g.id..' | slot '..g.slot..' | '..P.char.class..' / '..P.char.spec) end
            local quest=P.RewardQuestID(g)
            if quest then
                local nextQuest=P.QuestNext(quest)
                details[#details+1]=field('Quest',P.QuestText(nextQuest and nextQuest.name or ('Quest '..quest)))
                details[#details+1]=P.QuestStatus(quest)
            end
            place(card.details,12,height,table.concat(details,'\n'))
            if expanded then card.details:Show();height=height+card.details:GetStringHeight()+16 else card.details:Hide() end
            card:SetHeight(height);y=y+height+12
        else card:Hide();card.item=nil end
    end
    view.footer:ClearAllPoints();view.footer:SetPoint('TOPLEFT',0,-y)
    view.notes:SetText(gold..'Notes & Legend'..reset..'\n'..green..'Upgrade / higher weighted stats'..reset..' | '..cyan..'Similar / already owned'..reset..' | '..gold..'Inspect / prepare first'..reset..'\nPercentages estimate weighted stats. Procs, set effects, weapon DPS and acquisition time need your judgment. Details contains full sources and requirements.')
    local footerHeight=view.notes:GetStringHeight()+24
    view.footer:SetHeight(footerHeight);y=y+footerHeight+12
    view:SetHeight(y);parent:SetHeight(math.max(400,y))
    scroll:SetVerticalScroll(math.min(scroll:GetVerticalScroll() or 0,math.max(0,y-scroll:GetHeight())))
end
P.OutlinePlanner=outline
