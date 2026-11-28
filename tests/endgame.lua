local P=TEST_P
local count=0
local function check(value,message) count=count+1;assert(value,message) end
check(P.EndgameData and #P.EndgameData.items>4000,'new offline client database loaded')
local ids={WARRIOR=1,PALADIN=2,HUNTER=3,ROGUE=4,PRIEST=5,SHAMAN=7,MAGE=8,WARLOCK=9,DRUID=11}
for class,specs in pairs(P.SourceData.profiles) do
    UnitClass=function() return class,class,ids[class] end
    TEST_GUID='endgame-'..class
    for _,level in ipairs(TEST_ENDGAME_FAST and {60} or {31,35,40,50,60}) do
        TEST_LEVEL=level;P.Init();P.Scan();P.char.mode='group'
        for _,spec in ipairs(TEST_ENDGAME_FAST and {specs[1]} or specs) do
            check(P.Profile(class,spec),'class profile accepted')
            for _,context in ipairs({'PvE','PvP'}) do
                P.char.context=context
                local candidates=P.AllTargets(level)
                check(#candidates>0,class..' '..spec..' has current-level candidates at '..level)
                local covered={}
                for _,g in ipairs(candidates) do
                    check(g.endgame and g.min<=level and g.max==60,'higher-level window and current wear level')
                    check(P.EndgameEligible(g,class,level),'class, armor, weapon and faction constraints')
                    check(type(g.acquire)=='string' and #g.acquire>0,'source or incomplete source message')
                    covered[g.slot]=true
                end
                check(covered[16],class..' has a main-hand recommendation')
                check(covered[17] or class=='HUNTER',class..' has an off-hand option when supported')
            end
        end
        check(#P.Plan()>0,'normal priority planner remains populated')
        local report=P.OptimizationReport()
        check(report.sourceLevel==60,'rating points at new level-60 source')
    end
end
UnitClass=function()return 'Priest','PRIEST',5 end
TEST_GUID='endgame-priest';TEST_LEVEL=60;P.Init();P.Profile('PRIEST','Holy');P.char.mode='group';P.Scan()
local found
for _,g in ipairs(P.AllTargets(60)) do if g.slot==5 and next(g.sourceStats) then found=g;break end end
check(found,'Priest chest candidate exists')
P.snapshot={equipped={[5]={id=1,details={equipLoc='INVTYPE_CHEST',minLevel=1,stats={ITEM_MOD_INTELLECT_SHORT=1}}}},bags={},errors={}}
P.deferred=false;P.scanStale=false
local candidateDetails=P.CandidateDetails
P.CandidateDetails=function(g)return {minLevel=g.min,equipLoc=g.equipLoc,stats=g.sourceStats}end
local gain=P.UpgradeEstimate(found)
check(type(gain.percent)=='number' and gain.percent>0,'higher-level stat upgrade uses equipped baseline')
P.CandidateDetails=candidateDetails
P.page='Gear';P.Show();P.Render()
check(P.CoverageMessage():find('31',1,true),'visible coverage description reflects new catalogue')
print('PASS: '..count..' level 31–60 all-class/spec/context, equipment, priority, rating and UI assertions; APIs mocked')
