-- All data is fictional. The unattended paths must show useful readings
-- without playing or resetting anything, even on a cold login.
local ui=dofile("tests/alpha/wow.lua")
local raw,scans={},0
function GetCategoryNumAchievements(cat)
    if cat==153 then scans=scans+1 return #raw end
    return 0
end
function GetStatistic(_,i) return raw[i][2],raw[i][3],raw[i][1] end
local unknown={}
function issecretvalue(v) return v==unknown end
local lifetime,yesterday
function GetPVPLifetimeStats() return lifetime,11 end
function GetPVPYesterdayStats() return yesterday,0 end
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD",true,false)
advance(4)
P.db.reduce=true
local F,d=P.Phone,P:Dashboard()
local function capture(name)
    if dumpPhone then dumpPhone(name,ui.frames,F) end
end
local function find(name)
    local p=F.pool.Button
    for i=1,p.used do
        if p[i]:IsVisible() and p[i].caption:GetText()==name then return p[i] end
    end
end
local function shows(value)
    local t=F.pool.Text
    for i=1,t.used do
        if t[i]:IsVisible() and t[i]:GetText():find(value,1,true) then return true end
    end
end
local function tap(value) ui.press((assert(find(value),value))) end
local function refresh()
    fire("CRITERIA_UPDATE")
    advance(.8)
end
F:Open("stats")
advance(.5)
assert(scans==1 and shows("No finished games") and shows("Finish a BG") and find("iPeel"))
assert(not shows("0%") and not shows("Lifetime HKs"))
capture("login-none")
-- Even a missing global can appear without a criteria event. Hiding
-- the phone and later returning starts a new bounded readiness window.
F:Home()
advance(1)
local getter=GetStatistic
GetStatistic=nil
F:Open("stats")
advance(.5)
assert(find("iPeel"))
GetStatistic=getter
lifetime=91
raw={{839,7},{840,5}}
advance(1)
assert(shows("7 played") and shows("5 W") and shows("Lifetime HKs  91"))
F:Home()
advance(1)
raw,scans={},0
F:Open("stats")
advance(.5)
-- A lifetime HK total is readable independently of the statistics catalogue.
lifetime,yesterday=408,0
F:Refresh()
assert(shows("Lifetime HKs") and shows("408") and shows("No finished games") and not shows("0 played"))
assert(shows("BG totals unavailable") and not shows("Forever totals unavailable"))
capture("login-lifetime")
-- No event. Timed rechecks are bounded and visible only.
lifetime,yesterday=1287,0
raw={{1497,0},{105,unknown},{52,3,true},{56,4}}
advance(1)
assert(scans==2 and find("Forever") and shows("Warsong Gulch") and shows("No outcome data"))
assert(shows("Lifetime HKs  1287") and shows("Yesterday  0") and not shows("0 played"))
capture("login-partial")
raw={{52,17},{105,11},{1497,42},{1496,13},{55,8},{51,4}}
advance(3.1)
assert(scans==3 and shows("25 played") and shows("2/4 maps") and shows("60.0%"))
advance(7)
assert(scans==3)
capture("login-subset")
raw={{395,33},{586,0}}
refresh()
assert(shows("Warsong Gulch") and shows("Flags captured") and shows("33") and shows("Flags returned"))
capture("login-objectives")
lifetime,yesterday=unknown,unknown
refresh()
assert(not shows("Yesterday") and not shows("Lifetime HKs"))
lifetime=-1
assert(P:ReadLifetimeKills()==nil)
lifetime=0
assert(P:ReadLifetimeKills()==0)
lifetime,yesterday=1287,17
C_MajorFactions={
    GetMajorFactionProgressionInfo=function()
        return {renownLevel=3,renownReputationEarned=1830,renownLevelThreshold=2500,maxLevel=14}
    end,
}
raw={{52,17},{105,11},{1497,42},{1496,13},{55,8},{51,4},{64179,5},{64176,4},
    {64181,12},{53,8},{49,3},{1495,11},{56,8},{57,1},{59,1},{64182,0},
    {1115,200},{1113,5},{1114,10},{64180,59},{839,38},{840,22},
    {395,7},{586,2},{64348,8},{64349,2},{64350,5},{64351,1},{64352,3},{394,1},{393,0}}
refresh()
assert(find("Forever") and shows("38 played") and shows("22 W") and shows("16 L"))
assert(shows("78") and shows("274") and shows("Lifetime HKs  1287") and shows("670 RP left"))
assert(d:Stats().n==0 and #d:Rows()==0)
capture("login-native")
tap("Trends")
assert(find("iPeel") and shows("No matches in this view") and shows("Forever provides totals only."))
tap("Results")
assert(find("Forever") and shows("38 played"))
tap("Open full PvP report")
assert(P.lobby:IsShown() and not P.lobby.useLocal and not P.lobby.fake)
capture("tablet-login-native")
ui.press(P.lobby.phone)
advance(1)
assert(find("Forever") and d:Stats().n==0)
-- Rebuild the player dashboard from saved rows, without a current session.
for i,k in ipairs({3,9,13,6}) do
    d:Add({code=P.order[i],result=i==1 and 0 or 1,k=k,d=i-1,honor=250*i,
        hk=12+i,rep=0,seconds=685+i*60,ended=1800000000+i*1200},true)
end
F:Home()
advance(1)
raw={{52,2},{105,1},{1497,5}}
P.ledger=nil
d=P:Dashboard()
F:Open("stats")
advance(1)
assert(d:Stats().n==4 and d:Stats(nil,true).n==0)
assert(find("iPeel") and shows("4 played") and shows("3 W") and shows("1 L") and shows("75.0%"))
assert(shows("31") and shows("2 played") and not shows("6 played"))
capture("login-history")
F.db.theme="Light"
F:Refresh()
capture("login-history-light")
tap("iPeel")
capture("login-sources")
tap("Back")
tap("All")
capture("login-fields")
tap("Back")
tap("Trends")
assert(shows("1-4 of 4") and shows("3 W") and shows("1 L"))
tap("Results")
tap("Open full PvP report")
assert(P.lobby:IsShown() and P.lobby.useLocal==nil and P.lobby.views.board.right:IsVisible() and not P.lobby.fake)
capture("tablet-login-history")
ui.press(P.lobby.phone)
advance(1)
-- A new read during handoff can lose the catalogue. Preserve automatic
-- mode and expose the saved log immediately instead of pinning a blank.
raw={{839,40},{840,32}}
refresh()
assert(find("Forever") and shows("40 played"))
raw={}
tap("Open full PvP report")
assert(P.lobby.useLocal==nil and P.lobby.views.board.right:IsVisible())
assert(P.lobby.views.board.left.games.text=="4")
ui.press(P.lobby.phone)
advance(1)
tap("iPeel")
tap("Session")
assert(find("Session") and shows("No finished games") and shows("4 played"))
raw={{839,40},{840,32}}
refresh()
assert(find("Session") and shows("No finished games"))
tap("Session")
tap("iPeel")
assert(shows("4 played") and shows("40 played") and not shows("44 played"))
tap("All")
tap("WSG")
assert(shows("1 played") and not shows("Lifetime HKs"))
F:Home()
advance(1)
local before=scans
refresh()
advance(7)
assert(scans==before and d:Stats().n==4 and d:Stats(nil,true).n==0 and #ui.sends==0)
print("PASS Stats login, API readiness, partial and complete counters, saved results, source isolation, report and return")
