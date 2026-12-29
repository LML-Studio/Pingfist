-- Exercise the released TOC and real tablet in the offline UI harness.
-- No names, captures or scorecards from the player's SavedVariables.
local ui=dofile("tests/alpha/wow.lua")
local press=ui.press
function UnitSex() return 2 end
function UnitName() return "Scout" end
function UnitGUID() return "Player-1-AAA" end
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

local catalog={{64179,12},{64176,6},{49,0},{52,20},{51,2},{55,5},{105,12},{53,4},
    {395,16},{586,10},{64352,9},{64348,3},{64349,7},{394,20},{393,8},{64350,5},{64351,2},
    {1497,28},{1496,24},{64181,35},{1495,11},{56,28},{57,11},{59,18},{64182,25},
    {1115,200},{1113,50},{1114,100},{64180,89}}
local scans=0
function GetCategoryNumAchievements(id)
    if id==153 then scans=scans+1 return #catalog end
    return 0
end
function GetStatistic(_,i) return catalog[i][2],false,catalog[i][1] end
local levels={
    [890]={"Silverwing Sentinels",39319},[509]={"The League of Arathor",35941},
    [2799]={"Theramore Expeditionary Force",25728},[730]={"Stormpike Guard",34123},
}
C_Reputation={GetFactionDataByID=function(id)
    local info=levels[id]
    if info then
        return {name=info[1],factionID=id,reaction=7,currentStanding=info[2],
            currentReactionThreshold=21000,nextReactionThreshold=42000}
    end
end}
local rank={renownLevel=1,renownReputationEarned=335,renownLevelThreshold=900,currentWeekProgressiveMaxLevel=2,maxLevel=14}
C_MajorFactions={
    GetMajorFactionProgressionInfo=function() return rank end,
    GetTotalReputationForRenownLevel=function(_,level) return level==1 and 750 or 1650 end,
}
function GetBattlefieldTimeWaited(i) return 73000*i end
function GetBattlefieldEstimatedWaitTime(i) return 195000*i end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)

local d,l,F=P:Dashboard(),P.lobby,P.Phone
local function shot(name)
    advance(1.25)
    local panel=l.views[l.page]
    assert(panel:IsVisible() and not panel:GetScript("OnUpdate"))
    if dumpPhone then dumpPhone("tablet-"..name,ui.frames,F) end
end
d:Add({code="DS",result=1,rp=100,k=12,honor=785,d=0,seconds=755},true)
for i,k in ipairs({12,10,3,8,7,14,3,10,2,15,4}) do
    local won=i%3~=0
    d:Add({code=P.order[1+(i-1)%4],result=won and 1 or i==6 and 2 or 0,
        rp=won and 100 or 25,k=k,d=i%5+1,seconds=645+i*24,hk=14+i,
        honor=({415,704,285,976,445,505,236,774,180,979,832})[i],
        rep=won and 120+i*3 or i*8,ended=1800000000+i*980})
end
assert(F.active and not l:IsShown())
F:Dock()
P:ShowLobby()
assert(l:IsShown() and not l.fake and l.phone:IsVisible() and not l.lab:IsVisible())
assert(l.tickets[1].state.text=="NO ACTIVE QUEUE" and l.tickets[1][2].text=="9" and l.tickets[1].avg.text=="3")
local board=l.views.board
assert(board.native:IsVisible() and board.left.rows.AB.rate.text=="40.0%")
assert(not l.mouse and l.screen.mouse and l.home:IsVisible())
assert(l.home.skin.file==P.media.."Tablet\\Home.tga")
for key,art in pairs({Shell=l.shell,Lead=l.lead,Buds=l.buds}) do
    assert(art.kind=="Texture" and art.file==P.media.."Tablet\\"..key..".tga")
    assert(not art.mouse and not art:GetScript("OnUpdate"))
    local x,y=art.point[4],-art.point[5]
    assert(x>=0 and y>=0 and x+art.width<=l.width and y+art.height<=l.height)
end
assert(l.home.point[4]+l.home.width/2==l.shell.point[4]+l.shell.width/2)
assert(-l.home.point[5]>=-l.screen.point[5]+747+l.action.height)
assert(l.buds.height<-l.screen.point[5]-l.handle.point[5])
for _,size in ipairs({{800,480},{1024,600},{1920,1080},{2560,1440},{3840,2160}}) do
    local w,h=unpack(size)
    UIParent:SetSize(w,h)
    P:Place(l,w,h)
    local x,y=l:GetCenter()
    local scale=l:GetScale()
    assert((x-l.width/2)*scale>=0 and (y-l.height/2)*scale>=0)
    assert((x+l.width/2)*scale<=w and (y+l.height/2)*scale<=h)
end
UIParent:SetSize(1920,1080)
P:Place(l)
shot("idle")
press(l.lock)
l.home:run("OnEnter")
assert(l.home.tip=="Return to phone" and l.home.skin.tint[1]<1)
shot("unlocked")
l.home:run("OnLeave")
assert(l.home.skin.tint[1]==1)
press(l.lock)
press(l.close)
ticket=1
fire("UPDATE_BATTLEFIELD_STATUS")
advance(1.4)
assert(not l:IsShown(),"A queue should never open a full-screen report on the phone")
P:ShowLobby()
local previous=scans
shot("native")
assert(l.tickets[1][2].text=="01:13" and l.tickets[1].avg.text=="03:15")
local audio=F.db.audio
F.db.audio=2
local before=#ui.audio
press(board.native.rows.DS.filter)
assert(#ui.audio==before+1 and ui.audio[#ui.audio]==P.media.."touch.ogg")
assert(l.filter=="DS" and l.rep=="DS" and board.native.rows.DS.mark:IsVisible())
F.db.audio=0
press(board.native.rows.DS.filter)
assert(#ui.audio==before+1)
F.db.audio=audio
assert(not l.filter)
press(board.left.localLog)
shot("overview")
assert(l.useLocal and board.right:IsVisible() and not board.native:IsVisible())
assert(board.left.rows.AB.rate.text=="66.7%" and scans==previous)
press(l.tabs.session)
local s=l.views.session
assert(s.rows[1][3].text=="4" and s.rows[1].mark:IsVisible())
assert(s.coverage.text:find("All 11 matches measured",1,true),s.coverage.text)
shot("session")
local function sort(column)
    press(s.sortButtons[column])
    assert(l.scroll==0)
end
sort(3)
assert(s.rows[1][3].text=="15" and s.rows[2][3].text=="14" and s.next.title.text=="Next")
shot("sorted")
press(s.next)
assert(l.scroll>0)
sort(3)
assert(s.rows[1][3].text=="2" and s.rows[2][3].text=="3" and s.rows[2][4].text=="3")
sort(3)
assert(not l.sortColumn and s.rows[1][3].text=="4" and s.next.title.text=="Older")
for _,key in ipairs({4,6,7,8,9,10}) do
    sort(key)
    assert(l.sortColumn==key and not l.lowFirst)
    sort(key)
    assert(l.lowFirst)
    sort(key)
end
assert(d:Rows(nil,true)[1].k==12 and d:Rows(nil,true)[11].k==4)
press(l.tabs.best)
shot("best")
press(l.views.best.cards.AB.open)
assert(l.page=="session" and l.history and l.filter=="AB" and not s.reset:IsVisible())
press(s.filters[0])
press(l.tabs.rep)
shot("rep")
assert(l.views.rep.maps.AB.rankText.text:match("6,059"))
press(l.tabs.rank)
local r=l.views.rank
assert(r.rows.WSG.share:IsVisible() and not r.rows.AV.share:IsVisible())
press(r.rows.AB.inspect)
assert(r.notice.text:find("AB",1,true) and r.notice.text:find("5 W   3 L",1,true),r.notice.text)
assert(r.rows.AB.mark:IsVisible())
shot("rank")
press(r.rows.AB.inspect)
assert(not r.rows.AB.mark:IsVisible() and r.notice.text:find("Rank points",1,true))
advance(1.3)
press(l.minimize)
assert(l.mini:IsVisible() and not l:IsVisible())
press(l.mini)
assert(l:IsVisible() and l.page=="rank")
local count=#ui.frames
for i=1,4 do
    for _,key in ipairs({"board","session","best","rep","rank"}) do press(l.tabs[key]) end
    advance(1.35)
end
assert(#ui.frames==count,"Redraw must reuse frames")
-- Missing values should always come last, even in ascending order.
d:Add({code="AB",result=0,rp=0})
press(l.tabs.session)
press(s.now)
sort(7)
assert(s.rows[1][7].text=="979")
assert(s.coverage.text:find("Partial samples out of 12",1,true) and s.coverage.text:find("Honor/h 11",1,true),s.coverage.text)
sort(7)
assert(s.rows[1][7].text=="180")
press(s.next)
assert(s.rows[6][7].text=="N/A" and not s.rows[6].mark:IsVisible())
press(l.tabs.board)
for _,nextPage in ipairs({"session","best","rep","rank","board"}) do
    Pingfist_FieldKey("REPORT")
    assert(l.page==nextPage,"Keyboard missed "..nextPage)
end
press(l.phone)
assert(F.app=="stats" and F.mode=="awake" and not l:IsShown() and not l.mini:IsShown())
F:Dock()
Pingfist_FieldKey("REPORT")
assert(F.app=="stats" and F.mode=="awake")
F:Dock()
Pingfist_FieldKey("INDEX")
assert(F.app=="map" and F.mode=="awake")
SlashCmdList.IPEEL("factions")
assert(F.app=="reputation" and F.mode=="awake")
F:Dock()
l.returnApp="reputation"
P:ShowLobby()
press(l.home,"RightButton")
assert(l:IsShown())
P.invited=true
press(l.home)
assert(l:IsShown() and F.mode=="dock")
P.invited=nil
press(l.home)
assert(F.app=="reputation" and F.mode=="awake" and not l:IsShown())
F:Dock()
P:ShowLobby()
press(l.home)
assert(F.app=="stats" and F.mode=="awake" and not l:IsShown())
F:Switch(false)
P:ShowLobby()
assert(l.home.tip=="Minimize report")
press(l.home)
assert(not l:IsShown() and l.mini:IsVisible() and not F.active)
press(l.mini)
assert(l:IsShown() and not l.mini:IsShown())
assert(#ui.sends==0)
print("PASS iPeel tablet, queue opt-in, real page routes, shared drill-downs, stable sorting, rank preview and frame reuse")
