-- Synthetic public widgets and event-only match phases. No tactical message
-- is allowed to reach even the mock chat transport during this fixture.
local ui=...
local state,id=nil,529
local secret={}
function issecretvalue(v) return v==secret end
function GetInstanceInfo() return "", "pvp",nil,nil,nil,nil,nil,id end
function GetBattlefieldArenaFaction() return horde and 0 or 1 end
C_PvP={GetActiveMatchState=function() return state end}
local function enter(map,phase,side)
    fire("PLAYER_LEAVING_WORLD")
    id,state,live,horde=map,phase,true,side or false
    fire("PLAYER_ENTERING_WORLD")
end
local function contains(f,str) assert(f:GetText():find(str,1,true),f:GetText().." lacks "..str) end
fire("PLAYER_LOGIN")
local h,f=P.board,P.readings
enter(529,nil)
for _,phase in ipairs({false,secret,0,6}) do
    state=phase or nil
    fire("PVP_MATCH_STATE_CHANGED")
    assert(P:MatchPhase()==0 and not P.preparing and not P.completed and not P.pressure)
    contains(h.score,"PHASE UNKNOWN")
    assert(not P:Call("help",5) and not P:Call("heal") and not P:Call("opening"))
end
fire("START_TIMER",1,65)
fire("START_TIMER",0,secret)
fire("START_TIMER",0,3601)
assert(not P:PreparationSeconds())
state=nil
fire("START_TIMER",0,65)
assert(P:PreparationSeconds()==65 and P.preparing)
contains(h.score,"1:05")
advance(1)
contains(h.score,"1:04")
advance(64)
assert(not P.preparing and not P:PreparationSeconds() and P:MatchPhase()==0)
assert(not P:Call("help",5))
fire("PVP_MATCH_ACTIVE")
assert(P:MatchPhase()==3 and P:CallAvailability("help") and #ui.sends==0)
contains(h.score,"LIVE")
enter(529,nil)
assert(P:MatchPhase()==0 and not P:Call("help",5))
enter(529,2)
assert(P.preparing and not P:PreparationSeconds() and P:CallAvailability("opening"))
fire("START_TIMER",0,2)
advance(2.1)
assert(P.preparing and not P:PreparationSeconds() and not P:Call("help",5))
state=3
fire("PVP_MATCH_STATE_CHANGED")
assert(not P.preparing and P:CallAvailability("help"))
state=4
assert(not P:Call("help",5))
P:Refresh()
contains(h.score,"ENDING")
fire("PVP_MATCH_STATE_CHANGED")
contains(h.score,"ENDING")
state=nil
advance(1)
assert(P:MatchPhase()==4 and not P:Call("heal") and not P.pressure)
state=5
fire("PVP_MATCH_STATE_CHANGED")
contains(h.score,"MATCH OVER")
enter(529,3)
assert(P.phase==3 and P:Budget()==2 and #ui.sends==0)
print("PASS #12 #23 #28 phase evidence, event-only start, expiry, re-entry, late join and ending")

-- The thresholds apply only to a common range. Selection must leave the
-- sample alone even when a player picks a remote hostile objective.
for _,side in ipairs({true,false}) do
    enter(529,3,side)
    for _,row in ipairs({{0,"No contact",0},{3,"Low",3},{4,"Even",4},{6,"Even",4},{7,"High",5},{9,"High",5},{10,"Critical",8}}) do
        P.pressure={mode="direct",allies=5,enemies=row[1],range=80,plates=10}
        local level,n=P:PressureLevel(P.pressure)
        assert(level==row[2] and n==row[3])
        P:Refresh()
        contains(h.near,row[2])
    end
    advance(.15)
    assert(h.details:GetScript("OnUpdate") and h.segments[8].alpha<1)
    local sample=P.pressure
    P:Choose(1)
    assert(P.pressure==sample)
    P.db.reduce=true
    P:Refresh()
    assert(not h.details:GetScript("OnUpdate") and h.segments[8].alpha==1)
    contains(h.near,"Critical")
    ui.press(h.details)
    assert(f:IsVisible() and f.view=="pressure")
    contains(f.heading,"Critical")
    assert(f.a.text=="5" and f.h.text=="10")
    P.pressure={mode="split",allies=1,plates=0,partialAlly=true,partialEnemy=true,checked=1,group=2,source="group"}
    P:Refresh()
    contains(f.heading,"Partial")
    assert(f.a.text=="1+" and f.h.text=="?" and not h.details:GetScript("OnUpdate"))
    P.pressure=nil
    P:Refresh()
    contains(f.heading,"Unknown")
    C_CVar={GetCVar=function(k) if k=="nameplateShowEnemies" then return "0" end end}
    fire("CVAR_UPDATE","nameplateShowEnemies")
    contains(f.main,"Enable enemy plates")
    ui.press(f.close)
    assert(not f:IsShown())
    C_CVar=nil
    P.db.reduce=false
end
print("PASS #3 #35 local pressure, boundaries, both factions, partial and missing plates, movement preference")

local a,b,shown=1000,900,true
local conflict
local icons={38,23,28,20,35}
local sites={8773,8772,8768,8771}
C_AreaPoiInfo={
    GetAreaPOIForMap=function(map) assert(map==1461) return {1,2,3,4,5} end,
    GetAreaPOIInfo=function(map,i)
        if map==1461 then return {textureIndex=icons[i]} end
        if map==2524 then return {name="Site "..i} end
    end,
}
local ds={2,2,0,0}
C_UIWidgetManager={
    GetIconAndTextWidgetVisualizationInfo=function(widget)
        if not shown then return end
        if widget==1893 or widget==1894 then
            return {shownState=1,text=tostring(widget==1893 and a or b).."/2000"}
        end
    end,
    GetDoubleStatusBarWidgetVisualizationInfo=function(widget)
        if widget==1671 and conflict then
            return {shownState=1,leftBarValue=a+1,rightBarValue=b,leftBarMax=2000,rightBarMax=2000}
        end
        if not shown or (widget~=7467 and widget~=1681) then return end
        local goal=widget==1681 and 3 or 2000
        return {shownState=1,leftBarValue=a,rightBarValue=b,leftBarMax=goal,rightBarMax=goal}
    end,
    GetDoubleStateIconRowVisualizationInfo=function(widget)
        assert(widget==7860)
        local t={leftIcons={},rightIcons={}}
        for i,v in ipairs(sites) do
            t.leftIcons[i]={iconState=ds[i],state2Tooltip="Site "..v}
            t.rightIcons[i]={iconState=2-ds[i],state2Tooltip="Site "..v}
        end
        return t
    end,
}
local function tick(x,y,seconds)
    a,b=a+x,b+y
    advance(seconds or 2)
end
local function steady(x,y)
    for _=1,4 do tick(x,y) end
    local proj,status=P:ScoreProjection()
    assert(proj and status=="Stable",status)
    return proj
end
enter(529,3)
ui.press(h.scoreDetails)
assert(f:IsVisible() and f.view=="score")
assert(f.a.text=="1000" and f.h.text=="900")
contains(f.heading,"2000")
for _=1,3 do tick(10,5) assert(not P:ScoreProjection()) end
tick(10,5)
local p=P:ScoreProjection()
assert(p.alliance==2000 and p.horde==1400 and p.seconds==192 and p.basesA==3 and p.basesH==2)
contains(f.detail,"Stable")
contains(f.main,"3:12")
icons[1],icons[5]=40,33
fire("AREA_POIS_UPDATED")
assert(not P:ScoreProjection())
contains(f.detail,"Changing")
steady(10,5)
icons[1]=39
fire("AREA_POIS_UPDATED")
assert(not P:ScoreProjection())
icons[1]=40
fire("AREA_POIS_UPDATED")
steady(10,5)
tick(10,5,4)
assert(not P:ScoreProjection())
steady(10,5)
advance(4)
assert(not P:ScoreProjection())
steady(10,5)
shown=false
fire("UPDATE_UI_WIDGET",{widgetID=1893})
assert(not P.scores and not P:ScoreProjection() and f.a.text=="?")
shown=true
fire("UPDATE_UI_WIDGET",{widgetID=1894})
assert(not P:ScoreProjection())
steady(10,5)
conflict=true
fire("UPDATE_UI_WIDGET",{widgetID=1671})
assert(not P.scores and not P:ScoreProjection())
conflict=false
fire("UPDATE_UI_WIDGET",{widgetID=1671})
steady(10,5)
P:Preview("AB")
assert(not f:IsShown() and not P:ScoreProjection())
P:Close()
a,b=940,860
enter(2997,3,true)
ui.press(h.scoreDetails)
p=steady(4,4)
assert(p.alliance==2000 and p.horde==1920 and p.basesA==2 and p.basesH==2)
contains(f.note,"no further deposits")
a=a+100
fire("UPDATE_UI_WIDGET",{widgetID=7467})
assert(not P:ScoreProjection())
contains(f.main,"No projection")
steady(4,4)
ds[2]=1
fire("UPDATE_UI_WIDGET",{widgetID=7860})
assert(not P:ScoreProjection())
ds[2]=2
fire("UPDATE_UI_WIDGET",{widgetID=7860})
steady(4,4)
a,b=2000,2000
fire("PVP_MATCH_COMPLETE",2,460)
assert(not P:ScoreProjection() and P.scores.alliance==2000 and P.scores.horde==2000)
fire("PVP_MATCH_COMPLETE",2,460)
assert(P:GetStats("DS").draws==1)
a,b=1,2
enter(489,3)
assert(P.scores.alliance==1 and P.scores.horde==2 and not P:ScoreProjection())
contains(h.score,"LIVE")
enter(30,3)
assert(not P.scores and not P:ScoreProjection())
assert(P:Budget()==2 and #ui.sends==0)
print("PASS #15 #34 score widgets, regular gains, control swaps, missing input, stalls, deposits and draw")

-- Replay a quiet Darkspear spawn through the HUD and the normal signal
-- ticker. No character name, map target, visible enemy or chat is needed.
function UnitExists(u) return u=="raid1" or u=="raid2" end
function UnitIsUnit(a,b) return a=="raid1" and b=="player" end
function IsInRaid() return true end
function GetNumGroupMembers() return 2 end
function UnitIsConnected() return true end
function UnitIsDeadOrGhost() return false end
function UnitInRange(u) return u=="raid2",true end
local lifetime=12
function GetCategoryNumAchievements(category) return category==137 and 1 or 0 end
function GetStatistic() return lifetime,false,64181 end
enter(2997,2)
contains(h.near,"A 2")
ui.press(h.details)
assert(f:IsVisible() and f.a.text=="2" and f.h.text=="0")
ui.press(f.close)
state=3
fire("PVP_MATCH_ACTIVE")
fire("PARTY_KILL",secret,secret)
assert(P.matchKills==0 and not P.ko:IsShown())
lifetime=13
advance(1.1)
assert(P.matchKills==1 and h.heat.number:GetText()=="x1")
advance(1.1)
assert(P.ko:IsShown() and P.balloon:IsShown() and P:KillCoverage().effects==1 and not P.lastTest)
advance(5)
assert(not P.ko:IsShown() and P:KillCoverage().effects==1 and #ui.sends==0)
print("PASS Darkspear warmup contact display, live personal counter, private K.O. and no chat")
