local P=TEST_P
local saved={estimate=P.UpgradeEstimate,owned=P.CandidateOwned,replacement=P.ShortTermReplacement,details=P.CandidateDetails,
    snapshot=P.snapshot,stale=P.scanStale,deferred=P.deferred}
local estimate={percent=15,text='+15%'}
local owned='Not found in carried gear'
local replacement=nil
P.UpgradeEstimate=function()return estimate end
P.CandidateOwned=function()return owned end
P.ShortTermReplacement=function()return replacement end
P.CandidateDetails=function()return {minLevel=1}end
P.snapshot={errors={}};P.scanStale=false;P.deferred=false
local g={id=987654321,min=1,acquire='Crafted; recipe spell 1234',mode='solo'}
assert(P.GearAdvice(g).badge=='Upgrade','positive measured gain can be recommended')
assert(not P.GearAdvice(g).source:find('spell 1234',1,true),'technical recipe ID stays out of primary acquisition text')
estimate={text='Unknown baseline'}
assert(P.GearAdvice(g).badge=='Inspect first','missing comparison never becomes an upgrade')
estimate={percent=-15,text='-15%'}
assert(P.GearAdvice(g).badge=='Lower stats','negative comparison is explicit')
estimate={percent=0,text='0%'}
assert(P.GearAdvice(g).badge=='Similar','zero gain is a sidegrade')
estimate={percent=15,text='+15%'}
replacement={text='Reach level 30 first.'}
assert(P.GearAdvice(g).badge=='Level first','short-lived upgrade is deferred')
owned='Equipped'
assert(P.GearAdvice(g).badge=='Equipped','owned goal takes precedence over farming')
P.scanStale=true
assert(P.GearAdvice(g).badge=='Scan needed','stale gear takes precedence over recommendations')
P.UpgradeEstimate=saved.estimate;P.CandidateOwned=saved.owned;P.ShortTermReplacement=saved.replacement;P.CandidateDetails=saved.details
P.snapshot=saved.snapshot;P.scanStale=saved.stale;P.deferred=saved.deferred
print('PASS: 8 actionable gear advice and incomplete-data guard assertions; APIs mocked')
