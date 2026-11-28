local P=TEST_P
TEST_LEVEL=60
P.char.mode='group'
P.OpenPage('Gear')
local view=P.gearCardView
assert(view and view:IsShown(),'gear cards visible through the normal Gear tab')
assert(view.header:GetText():find('|cff55dfff',1,true),'cyan character heading')
local first=view.cards[1]
assert(first:IsShown() and first.item,'populated item card')
assert(first.title:GetText():find('|cffffaa00Candidate 1: '..first.item.name,1,true),'orange heading uses the actual target name')
assert(first.details:GetText():find('|cffffdf70State: |r',1,true),'gold labels separate values')
assert(not first.details:IsShown(),'diagnostic details are collapsed by default')
first.toggle.scripts.OnClick()
assert(first.details:IsShown() and first.details:GetText():find(first.item.source,1,true),'details exposes the full item source on request')
assert(first.why:GetText():find('Get it',1,true) and first.why:GetText():find('Worth it now',1,true),'primary card answers acquisition and timing')
assert(first.comparison:GetText():find('Compared with yours',1,true),'primary card shows the comparison')
first.icon.scripts.OnClick()
assert(P.InspectTarget().id==first.item.id,'card icon selection feeds existing target actions')
P.OpenPage('Rating')
assert(not view:IsShown(),'cards hide when changing tabs')
P.OpenPage('Gear')
assert(P.gearCardView==view,'card frames are reused')
local targets=P.Targets
P.Targets=function() return {} end
P.Render()
assert(not first:IsShown() and first.item==nil,'empty results clear stale item cards')
assert(view.header:GetText():find('No verified current-level gear targets',1,true),'empty result coverage remains visible')
P.Targets=targets
P.Render()
print('PASS: 14 structured gear card, title color, tab, source, selection and empty-state assertions; UI APIs mocked')

