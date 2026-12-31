-- Offline phone contracts. All scores, faction names and dates here are fixtures.
local ui=dofile("tests/alpha/wow.lua")
function UnitSex() return 2 end
function UnitName() return "Scout" end
function UnitGUID() return "Player-1-AAAA" end
function UnitRace() return "Night Elf","NightElf" end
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
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F=P.Phone
local ledger=P:Dashboard()
local function record(name)
    for _,kind in ipairs({"Text","Button","Image","Box"}) do
        local p=F.pool[kind]
        for i=1,p.used do
            local o=p[i]
            local x,y=o.point[4],-o.point[5]
            assert(x>=0 and y>=0 and x+o.width<=376 and y+o.height<=640,kind)
            assert(o.width>0 and o.height>0,kind)
            if kind=="Button" then
                for j=i+1,p.used do
                    local other=p[j]
                    local l,t=other.point[4],-other.point[5]
                    assert(x+o.width<=l or y+o.height<=t or l+other.width<=x or t+other.height<=y,"hit overlap")
                end
            end
        end
    end
    if dumpPhone and name then dumpPhone(name,ui.frames,F) end
end
local function find(caption,x,y)
    local p=F.pool.Button
    for i=1,p.used do
        local b=p[i]
        local l,t=b.point[4],-b.point[5]
        if caption and b.caption:GetText()==caption or x and x>=l and y>=t and x<l+b.width and y<t+b.height then return b end
    end
    error(caption or "No hit")
end
local function tap(label) ui.press(find(label)) end
local function hit(x,y) ui.press(find(nil,x,y)) end
local function shows(str)
    local t=F.pool.Text
    for i=1,t.used do if t[i]:GetText():find(str,1,true) then return true end end
    return false
end
local function fixture(id,name,rank,lo,hi,n)
    return {factionID=id,name=name,reaction=rank,currentReactionThreshold=lo,nextReactionThreshold=hi,currentStanding=n}
end
local roster={
    [890]=fixture(890,"Silverwing Sentinels",7,21000,42000,36035),
    [509]=fixture(509,"The League of Arathor",6,9000,21000,16500),
    [2799]=fixture(2799,"Theramore Expeditionary Force",5,3000,9000,4200),
    [730]=fixture(730,"Stormpike Guard",8,42000,43000,42000)
}
local reads=0
C_Reputation={GetFactionDataByID=function(id) reads=reads+1 return roster[id] end}
P.horde,P.teamKnown=false,true
F:Open("reputation")
assert(F.app=="reputation" and F.bar.title:GetText()=="EQuestFax")
tap("Battlegrounds")
assert(F.app=="equestPvP")
advance(.5)
assert(shows("Silverwing") and shows("63%") and shows("Exalted"))
record("factions-new")
local count=reads
advance(1)
assert(reads==count,"idle reputation scans")
hit(60,80)
assert(F.app=="factionDetail")
tap("History")
assert(shows("No games"))
record("faction-empty")
F:Back()
assert(F.app=="equestPvP")
-- Twenty observed games at most, keep zero and missing values distinct.
for i=1,21 do
    ledger:Add({code="AB",result=i%3==0 and 2 or 1,rep=i==1 and 7500 or i%3==0 and 50 or 225,
        repID=i==19 and 510 or 509,seconds=870+i,ended=1800000000+i*4000})
end
ledger:Add({code="WSG",result=0,rep=0,repID=890})
ledger:Add({code="DS",result=1,rep=240,repID=2799})
ledger:Add({code="DS",result=1,repID=2799})
ledger:Add({code="AV",result=1,rep=0,repID=730})
local s=F:FactionSnapshot("AB",true)
assert(s.n==19 and s.played==20 and #s.rows==20 and s.rows[3].other and not s.rows[3].gain)
assert(s.plans[2].timed==19 and s.plans[1].timed==12 and s.plans[3].timed==7)
assert(s.current==7500 and s.total==12000 and s.toNext==4500 and s.remaining==25500)
assert(s.plans[1].next==20 and s.plans[3].next==90 and s.plans[2].exalted==s.mixed)
assert(s.l==7 and s.draws==7 and s.w==12 and s.gainD==50 and s.gainV==225)
local ds=F:FactionSnapshot("DS",true)
assert(ds.n==1 and ds.played==2 and ds.plans[2].next==20 and not ds.plans[3].next)
assert(ds.plans[1].exalted==158 and ds.plans[2].exalted==158)
local done=F:FactionSnapshot("AV")
assert(done.plans[1].next==0 and done.plans[3].exalted==0 and done.progress==1)
local flat=F:FactionSnapshot("WSG")
assert(flat.gain==0 and flat.n==1 and not flat.plans[2].next)
ledger:Add({code="WSG",result=1,rep=450,repID=890})
ledger:Add({code="WSG",result=1,rep=245,repID=890})
ledger:Add({code="AB",result=0,rep=0,repID=509,seconds=730,ended=1800088000})
ledger:Add({code="AB",result=1,rep=330,repID=509,seconds=866,ended=1800092000})
ledger:Add({code="AB",result=1,rep=255,repID=509,seconds=998,ended=1800096000})
advance(1)
advance(1)
assert(shows("~20 BGs"))
record("factions")
tap("Exalted")
assert(shows("~158 BGs"))
record("factions-goal")
tap("Next standing")
hit(62,210)
assert(F.app=="factionDetail" and shows("Road to Exalted") and shows("4,500 rep left"))
record("faction-progress")
hit(90,440)
assert(shows("To Friendly") and shows("Done") and shows("Reset goal"))
hit(90,553)
assert(shows("To Exalted") and shows("25,500 rep left") and shows("39%"))
record("faction-milestone")
hit(70,288)
assert(shows("To Revered") and shows("4,500 rep left"))
hit(76,304)
assert(shows("25,500 rep left"))
record("faction-long")
tap("Forecast")
assert(shows("19 of 20 measured") and shows("19 timed") and shows("~28 BGs"))
record("faction-forecast")
tap("Losses only")
assert(shows("~105 BGs") and shows("~595 BGs"))
record("faction-loss")
hit(128,449)
assert(shows("~20 BGs") and shows("~108 BGs"))
record("faction-win")
tap("History")
assert(shows("+255 rep"))
record("faction-history")
hit(120,315)
assert(shows("Other faction"))
tap("Older")
assert(shows("5 to 12 of 20"))
tap("Older")
assert(shows("1 to 4 of 20"))
record("faction-older")
tap("Newer")
tap("Newer")
tap("DS")
assert(shows("Gain unknown"))
hit(156,300)
assert(shows("+240 rep"),"Two untimed games must be individually selectable")
tap("Forecast")
tap("Losses only")
assert(shows("Need a loss"))
local hero=find(nil,150,92)
ui.cursor(188,600)
hero:run("OnMouseDown","LeftButton")
ui.cursor(66,597)
hero:run("OnMouseUp","LeftButton")
hero:run("OnClick","LeftButton")
assert(shows("Stormpike Guard"))
tap("Progress")
assert(shows("Complete"))
record("faction-done")
tap("AB")
F.db.theme="Light"
F:Refresh()
record("faction-light")
F:Back()
record("factions-light")
-- Faction deltas and game records must update without leaving the app.
roster[509].currentStanding=20000
fire("UPDATE_FACTION")
advance(1)
tap("Next standing")
assert(shows("1,000 rep left"))
P.teamKnown=false
advance(1)
advance(1)
assert(shows("Faction unavailable"))
record("factions-unavailable")
hit(22,210)
assert(shows("No standing") and shows("N/A"))
tap("Forecast")
assert(shows("Standing unavailable"))
record("faction-unavailable")
P.teamKnown=true
-- Reading the selected Horde faction must ignore prior Alliance deltas.
P.horde=true
roster[510]=fixture(510,"The Defilers",5,3000,9000,5500)
local other=F:FactionSnapshot("AB",true)
assert(other.name=="The Defilers" and other.n==1 and other.plans[1].timed==1)
assert(not other.rows[1].gain and other.rows[1].other)
P.horde=false
roster[509]=fixture(509,"The League of Arathor",3,-3000,0,-1300)
F:Refresh()
tap("Progress")
assert(shows("To Neutral") and shows("1,300 rep left"))
hit(65,293)
assert(shows("43,300 rep left"))
F:Back()
-- A visible report must not consume stale reward data or stale taps.
local stale=find(nil,40,192)
stale:run("OnMouseDown","LeftButton")
roster[509].currentStanding=0
fire("UPDATE_FACTION")
advance(1)
stale:run("OnMouseUp","LeftButton")
stale:run("OnClick","LeftButton")
assert(F.app=="equestPvP")
local previous=P.lobby.page
P.invited=true
tap("Open full PvP report")
assert(not P.lobby:IsShown() and F.app=="equestPvP" and P.lobby.page==previous)
P.invited=nil
hit(60,340)
F:Back()
tap("Open full PvP report")
assert(P.lobby:IsShown() and not P.lobby.fake and F.mode=="dock")
assert(P.lobby.page=="rep" and P.lobby.rep=="DS")
ui.press(P.lobby.phone)
assert(not P.lobby:IsShown() and F.app=="reputation")
P.lobby.mini:Show()
P.lobby.goal=70
F:Open("reputation")
tap("Battlegrounds")
hit(60,210)
F:Back()
tap("Open full PvP report")
assert(P.lobby:IsShown() and P.lobby.rep=="DS" and P.lobby.goal==70)
assert(#ui.sends==0)
print("PASS Factions, four fields, standing and Exalted estimates, award changes, real zeros, gaps and interactive history")
