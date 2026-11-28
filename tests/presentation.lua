local P=TEST_P
assert(P.QuestText('Quest title')=='|cffff9900Quest title|r','orange quest title resets its color')
local lines={'First objective'}
P.ObjectiveBreak(lines)
lines[#lines+1]='Second objective'
assert(table.concat(lines,'\n')=='First objective\n \n \nSecond objective','two empty rows separate objectives')
local original=P.ClassQuestPlan
P.ClassQuestPlan=function()
    return {lastLevel=60,rows={
        {kind='Continue',quest={id=1,name='First quest'},min=10,status='active',goals=1},
        {kind='Prepare',quest={id=2,name='Second quest'},min=20,status='available',goals=1}}}
end
local quests=P.ClassQuestLines(true)
P.ClassQuestPlan=original
assert(quests[4]=='|cffff9900Continue: First quest [1]|r | minimum level 10','quest title is orange while metadata remains outside the color')
assert(quests[5]==' ' and quests[6]==' ' and quests[7]:find('|cffff9900Prepare: Second quest',1,true),'class quests have separate spaced blocks')
assert(P.UpgradeDisplay({percent=10,text='+10%'}):find('|cff40e080',1,true),'positive upgrade retains green')
assert(P.UpgradeDisplay({percent=-10,text='-10%'}):find('|cffff6060',1,true),'negative upgrade retains red')
print('PASS: 6 quest color, objective spacing and upgrade color presentation assertions; UI APIs mocked')
