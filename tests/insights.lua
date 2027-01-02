-- All values in this fixture are synthetic, including rank and objectives.
local ui=dofile("tests/alpha/wow.lua")
function UnitSex() return 2 end
function UnitName() return "Scout" end
function UnitGUID() return "Player-1-AAAA" end
function UnitClass() return "Priest","PRIEST" end
function UnitLevel() return 60 end
function GetRealmID() return 7 end
function UnitFullName() return "Scout","Test" end
function GetCurrentRegion() return 1 end
function GetRealmName() return "Test PvP" end
function GetNormalizedRealmName() return "Test" end

for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
local F=P.Phone
local function record(name)
    if dumpPhone then dumpPhone(name,ui.frames,F) end
end

-- The selected mix must cover the whole next rank even after rounding.
local d=P:NewDashboard()
d:Add({code="WSG",result=1,rp=400,rpBonus=false},true)
assert(d:SessionPlan({remaining=900}).state=="empty")
d:Add({code="AB",result=1,rp=800,rpBonus=true})
d:Add({code="AB",result=0,rp=0,rpBonus=true})
d:Add({code="AV",result=0,rp=77})
local first=d:SessionPlan({remaining=900},"AB",{AB=true})
assert(first.matches==3 and first.wins==2 and first.losses==1)
assert(first.allWins==2 and not first.allLosses and first.gainD==0)
assert(d:SessionPlan({remaining=900},"AB",{AB=false}).filtered==2)
assert(d:SessionPlan({remaining=900},nil,{AB=true}).n==3)
assert(d:SessionPlan({remaining=900},nil,{}).n==1)
assert(d:SessionPlan({remaining=900},"AB").state=="empty")
d:Add({code="AB",result=2,rp=0,rpBonus=false})
assert(d:SessionPlan({remaining=900},"AB",{AB=false}).state=="flat")
local r=d:Add({code="AB",result=1,rpBonus=false})
assert(d:SessionPlan({remaining=900},"AB",{AB=false}).state=="missing")
assert(d:Amend(r,{code="AB",result=1,rpBonus=false,rp=100}))
local changed=d:SessionPlan({remaining=900},"AB",{AB=false})
assert(changed.won==1 and changed.lost==1 and changed.matches==18)
assert(d:SessionPlan(nil).state=="unknown")
assert(d:SessionPlan({maxed=true}).state=="max")
assert(d:SessionPlan({capped=true}).state=="capped")
assert(d:SessionPlan({weekLeft=89,remaining=90}).state=="capped")
assert(d:SessionPlan({remaining=0}).state=="pending")
d:ResetSession()
assert(d:SessionPlan({remaining=900},"AV").state=="empty")
for wins=0,10 do
    local sample=P:NewDashboard()
    for i=1,10 do
        sample:Add({code="AV",result=i<=wins and 1 or 2,rp=i<=wins and 150 or 35})
    end
    for goal=1,5000,17 do
        local p=sample:SessionPlan({remaining=goal})
        assert(p.matches==p.wins+p.losses and p.wins*150+p.losses*35>=goal)
        assert(p.wins==math.floor(p.matches*wins/10+.5))
        assert(p.matches>=math.ceil(goal*10/(wins*150+(10-wins)*35)))
    end
end

fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
local function find(label)
    local p=F.pool.Button
    for i=1,p.used do
        if p[i].caption:GetText()==label then return p[i] end
    end
end
local function tap(label)
    ui.press((assert(find(label),label)))
end
local function choose(current,target)
    tap(current)
    tap(target)
end
local function shows(str)
    local t=F.pool.Text
    for i=1,t.used do
        if t[i]:GetText():find(str,1,true) then return true end
    end
    return false
end
local function hit(x,y)
    local p=F.pool.Button
    for i=1,p.used do
        local b=p[i]
        local l,t=b.point[4],-b.point[5]
        if x>=l and y>=t and x<l+b.width and y<t+b.height then return ui.press(b) end
    end
    error("Missing target")
end
local function inBounds()
    for _,name in ipairs({"Text","Button","Image","Box"}) do
        local pool=F.pool[name]
        for i=1,pool.used do
            local v=pool[i]
            assert(v.point[4]>=0 and -v.point[5]>=0 and v.point[4]+v.width<=376 and -v.point[5]+v.height<=640,name)
        end
    end
end
F:Open("stats")
advance(.6)
assert(shows("Rank unavailable") and shows("No finished games"))
inBounds()
tap("Trends")
assert(shows("No matches in this view"))
tap("View Forever totals")
assert(shows("No outcome data") and not shows("0%"))
tap("Rank")
assert(shows("Waiting for Forever rank data"))
tap("Maps")
choose("All","DS")
assert(shows("Flags captured"))
choose("DS","All")
tap("Results")
F:Home()
advance(1)
local scans=0
local raw={{64179,12},{64176,6},{49,0},{52,"20"},{51,2},{55,5},{105,12},{53,4},{395,16},{586,10},
    {64352,33},{64348,3},{64349,7},{394,20},{393,8},{64350,5},{64351,2},{1497,20},{1496,4},{64181,5},
    {1495,11},{56,8},{57,1},{59,1},{64182,0},{1115,200},{1113,5},{1114,10},{64180,59}}
function GetCategoryNumAchievements(cat)
    if cat==153 then scans=scans+1 return #raw end
    return 0
end
function GetStatistic(_,i) return raw[i][2],false,raw[i][1] end
local rank={renownLevel=1,renownReputationEarned=335,renownLevelThreshold=900,currentWeekProgressiveMaxLevel=2,maxLevel=14}
C_MajorFactions={
    GetMajorFactionProgressionInfo=function() return rank end,
    GetTotalReputationForRenownLevel=function(_,level) return level==1 and 750 or 1650 end,
}
function GetText(k)
    if k=="PVP_RANK_6_1" then return "Corporal" end
    return k
end
local ledger=P:Dashboard()
ledger:Add({code="DS",result=1,rp=125,k=12},true)
for i,k in ipairs({12,10,3,8,7,14,3,10,2,15,4}) do
    ledger:Add({code=P.order[1+(i-1)%4],result=i%3==0 and 2 or 1,
        rp=i%3==0 and 25 or 100,k=k,d=i%5+1,seconds=645+i,hk=14+i,honor=i*100,rep=i*12,ended=1800000000+i*980})
end
F:Open("stats")
advance(.6)
assert(shows("41 played") and shows("Corporal") and scans==1)
choose("All","WSG")
assert(shows("20 played") and shows("60.0%"))
hit(70,170)
assert(shows("40.0%") and shows("Loss rate"))
hit(71,130)
assert(shows("60.0%") and shows("Win rate"))
choose("WSG","All")
choose("Forever","iPeel")
assert(shows("12 played"))
choose("iPeel","Session")
assert(shows("11 played") and shows("Last 8") and scans==1)
record("performance")
inBounds()
hit(154,198)
assert(shows("4-11 of 11") and shows("Alterac Valley"))
tap("Results")
hit(348,198)
assert(shows("4-11 of 11") and shows("Darkspear Islands"))
tap("Results")
hit(150,265)
assert(shows("Duration") and shows("Honor/h"))
hit(150,265)
hit(290,365)
assert(shows("Session pace") and shows("~8 BGs") and shows("6 W  ·  2 L"))
assert(shows("~1h 26m in play"))
inBounds()
record("rank")
tap("Compare rank scenarios")
assert(shows("Estimated BGs by win rate"))
inBounds()
record("scenarios")
hit(42,320)
assert(shows("Session pace  ·  AB"))
choose("AB","All")
tap("Trends")
assert(shows("1") and shows("4-11 of 11"))
inBounds()
record("trends")
tap("Older")
assert(shows("1-3 of 11") and shows("Loss (draw)"))
hit(90,210)
assert(shows(P.mapNames.WSG))
tap("RP")
tap("Newer")
assert(shows("4-11 of 11") and scans==1)
F.db.theme="Light"
tap("Maps")
choose("Session","Forever")
assert(shows("6 W") and scans==2)
hit(202,246)
assert(shows("33") and shows("Flags captured"))
inBounds()
record("fields")
local prev=scans
advance(2)
assert(scans==prev)
for i=1,10 do fire("CRITERIA_UPDATE") end
advance(1)
assert(scans==prev+1)
tap("Results")
choose("DS","All")
tap("Rank")
rank.currentWeekProgressiveMaxLevel=1
fire("MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
advance(.85)
assert(shows("Weekly limit blocks this rank"))
assert(not find("Compare rank scenarios"))
rank.currentWeekProgressiveMaxLevel=2
choose("All","AB")
tap("Results")
choose("Forever","Session")
local before=ledger:Stats("AB",true).n
ledger:Add({code="AB",result=1,rp=100})
advance(1)
advance(1)
assert(shows((before+1).." played"))
tap("Trends")
tap("K.O.")
assert(shows("No date") and shows("N/A"))
tap("Results")
P.invited=true
tap("Open full PvP report")
assert(not P.lobby:IsShown() and F.app=="stats")
P.invited=nil
tap("Open full PvP report")
assert(P.lobby:IsShown() and not P.lobby.fake and F.mode=="dock")
assert(P.lobby.filter=="AB" and P.lobby.useLocal)
ui.press(P.lobby.phone)
assert(F.app=="stats" and F.mode=="awake")
assert(#ui.sends==0)
print("PASS PvP Stats, separate native sources, filters, interactive charts, rank transitions and 3,245 session projections")
