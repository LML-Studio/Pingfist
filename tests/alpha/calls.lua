-- Tactical calls with synthetic objectives, flag chat and a local message sink.
local loadCalls = ...
local sent, now, phase, category, leader, home, real, control = {}, 100, 3, true, false, false, "AB", 33
local secret, forbidden = {}, setmetatable({}, {__index=function() error("inaccessible") end})
local P = {mapCode="AB", demo="AB", horde=false, teamKnown=true}
function P:CurrentMap() return self.demo or self.mapCode or "AB" end
function P:IsPreview() return self.demo ~= nil or not self.mapCode end
function P:LiveMap() return real end
function P:MatchPhase()
    if phase==secret then return self.preparing and 2 or 0 end
    return phase or 0
end
function P:Refresh() assert(not self:IsPreview()) end
function CreateFrame()
    return {RegisterEvent=function()end, SetScript=function(f, _, fn) f.receive=fn end}
end
function issecretvalue(v) return v==secret end
function canaccessvalue(v) return v~=secret end
function canaccesstable(v) return v~=forbidden end
function GetTime() return now end
LE_PARTY_CATEGORY_INSTANCE = 1
LE_PARTY_CATEGORY_HOME = 2
function IsInGroup(k) if k==1 then return category end return home end
function IsInRaid(k) return k==1 end
function UnitIsGroupLeader(unit,k) assert(unit=="player" and k==1) return leader end
C_PvP = {GetActiveMatchState=function()return phase end}
C_AreaPoiInfo = {
    GetAreaPOIForMap=function(m) assert(m==1461 or m==1459) return {1} end,
    GetAreaPOIInfo=function(m,id)
        if m==2524 then return {name=({[8773]="Cove",[8772]="Tower",[8768]="Camp",[8771]="Ruins"})[id]} end
        if control==forbidden then return forbidden end
        return {name="Icewing Bunker",textureIndex=control}
    end,
    GetAreaPOISecondsLeft=function() return 27 end
}
local flagLeft,flagRight,duplicate
C_UIWidgetManager = {
    GetDoubleStateIconRowVisualizationInfo=function(widget)
        assert(widget==7860)
        local function icons(a,b,c,d)
            local items={}
            for i,v in ipairs({a,b,c,d}) do
                items[i]={iconState=v,state2Tooltip="test "..({"Camp","Cove","Ruins","Tower"})[i]}
            end
            return items
        end
        local left,right=icons(1,2,0,0),icons(0,0,0,2)
        if flagLeft then table.insert(left,3,{iconState=flagLeft,state2Tooltip=""}) end
        if flagRight then table.insert(right,1,{iconState=flagRight,state2Tooltip=""}) end
        if duplicate then table.insert(right,{iconState=1,state2Tooltip=""}) end
        return {leftIcons=left,rightIcons=right}
    end
}
local function send(msg,channel)
    sent[#sent+1] = {msg,channel}
end
C_ChatInfo = { SendChatMessage=send }
loadCalls("Pingfist",P)
P:InitCalls()
local frame=P.callObserver
P:InitCalls()
assert(P.callObserver==frame)
local function event(...)frame:receive(...)end
local function switch(map)
    event("PLAYER_LEAVING_WORLD")
    P.mapCode,real,P.demo=map,map,nil
    event("PLAYER_ENTERING_WORLD")
end
local function testCall(expected,channel,...)
    local n=#sent
    local ok,text,where=P:Call(...)
    assert(ok and text==expected and where==channel,tostring(text).." / "..tostring(expected))
    if channel=="PREVIEW" then assert(n==#sent)
    else assert(#sent==n+1 and sent[#sent][1]==text and sent[#sent][2]==channel) end
end
local function blocked(...)
    local n=#sent
    local ok,reason=P:Call(...)
    assert(not ok and type(reason)=="string" and #sent==n,reason)
end
local function wait(n)now=now+n end
local function budget(a,b)
    local left,t=P:Budget()
    assert(left==a and t==b)
end
assert(P:Control(5)=="allied")
testCall("Farm - 12 incoming, send 2!","PREVIEW","inc",5,12,2)
wait(3)
P.demo="WSG"
testCall("EFC in their tunnel!","PREVIEW","efc",2)
budget(0,2)
switch("AB")
budget(2,0)
testCall("Farm - 3 incoming!","INSTANCE_CHAT","inc",5,3)
P.demo="WSG"
budget(0,2)
P.demo=nil
wait(2)
budget(1,0)
testCall("Farm - 1–2 incoming!","INSTANCE_CHAT","inc",5,"1-2")
budget(0,3)
wait(3)
budget(1,0)
blocked("inc",5,"5|T")
blocked("inc",5,1,"3|T")
blocked("inc",5,0)
blocked("inc",5,41)
blocked("inc",5,5,41)
blocked("inc",5,-1)
blocked("inc",5,1.5)
blocked("inc",85,8)
blocked("inc",5,"2\n")
blocked("inc",5,1,"/r")
blocked("attack",5)
assert(P:Describe("inc",5,"3–5")=="Farm - 3–5 incoming!")
assert(P:Describe("inc",5,"10+")=="Farm - 10+ incoming!")
assert(P:Describe("inc",5,"5–10")=="Farm - 5–10 incoming!")
testCall("Could I get a heal, please?","SAY","heal")
wait(6)
testCall("Could I get a dispel, please?","SAY","dispel")
category=false
blocked("help",5)
category,leader=true,true
testCall("HELP Farm! Reinforce now!","RAID_WARNING","help",5)
wait(5)
home=true
testCall("HELP Farm! Reinforce now!","INSTANCE_CHAT","help",5)
leader,home=secret,false
testCall("HELP Farm! Reinforce now!","INSTANCE_CHAT","help",5)
wait(5)
leader=false
P.completed=true
blocked("heal")
P.completed=false
P.preparing=true
blocked("opening")
phase=1
blocked("help",5)
P.teamKnown=false
blocked("opening")
P.teamKnown=true
P.horde=true
testCall("1 Farm, 2 Lumber Mill, everyone else Blacksmith!", "INSTANCE_CHAT", "opening")
-- Validate the live phase even when the HUD has not received its event yet.
for _,warmup in ipairs({1,2}) do
    wait(5)
    phase,P.preparing=warmup,false
    blocked("help",5)
    blocked("dispel")
    budget(2,0)
    testCall("1 Farm, 2 Lumber Mill, everyone else Blacksmith!", "INSTANCE_CHAT", "opening")
    phase,P.preparing=3,true
    blocked("opening")
    testCall("Could I get a heal, please?","SAY","heal")
end
wait(5)
for _,ended in ipairs({4,5}) do
    phase=ended
    blocked("opening")
    blocked("heal")
end
budget(2,0)
phase=secret
blocked("dispel")
testCall("1 Farm, 2 Lumber Mill, everyone else Blacksmith!", "INSTANCE_CHAT", "opening")
phase,P.preparing=0,false
blocked("opening")
blocked("dispel")
budget(1,0)
wait(5)
phase=3
blocked("opening")
real="WSG"
blocked("heal")
real=nil
blocked("dispel")
wait(6)
local function poi(icon,ix,expect,remain)
    control=icon
    event("AREA_POIS_UPDATED")
    local state,s=P:Control(ix)
    assert(state==expect and s==remain,state.." / "..expect)
end
real="AB"
poi(35,5,"allied")
assert(P:ObjectiveOwner(5)=="Horde")
poi(33,5,"enemy")
assert(P:ObjectiveOwner(5)=="Alliance")
P.teamKnown=false
assert(P:Control(5)=="unknown" and P:ObjectiveOwner(5)=="Alliance")
P.teamKnown=true
blocked("inc",5,1)
poi(32,5,"fight",27)
wait(1)
assert(select(2,P:Control(5))==26)
wait(28)
assert(P:Control(5)=="fight" and select(2,P:Control(5))==nil)
poi(31,5,"neutral")
poi(secret,5,"unknown")
poi(forbidden,5,"unknown")
local getPOIs=C_AreaPoiInfo.GetAreaPOIForMap
for id,mapID in pairs({[529]=1461,[1681]=837,[2107]=93,[2177]=1383}) do
    function GetInstanceInfo() return "Arathi Basin","pvp",nil,nil,nil,nil,nil,id end
    function C_AreaPoiInfo.GetAreaPOIForMap(map) assert(map==mapID) return {1} end
    poi(18,4,"enemy")
    poi(25,2,"allied")
    poi(28,3,"enemy")
    poi(40,1,"allied")
end
GetInstanceInfo=nil
C_AreaPoiInfo.GetAreaPOIForMap=getPOIs
switch("AV")
poi(11,6,"enemy")
assert(P:ObjectiveOwner(6)=="Alliance")
poi(10,6,"allied")
assert(P:ObjectiveOwner(6)=="Horde")
poi(12,6,"fight",27)
testCall("Defend Frostwolf Relief Hut!", "INSTANCE_CHAT", "defend",17)
testCall("Attack Vanndar!", "INSTANCE_CHAT", "attack",20)
switch("DS")
wait(6)
event("UPDATE_UI_WIDGET",forbidden)
event("UPDATE_UI_WIDGET",{widgetID=7860})
assert(P:Control(1)=="enemy" and P:Control(2)=="allied")
assert(P:Control(3)=="fight" and P:Control(4)=="neutral")
assert(not P:DarkspearCarrying() and #P:Actions(5)==1)
blocked("hold",5)
blocked("cap",5)
testCall("Take mid! Secure the next flag!", "INSTANCE_CHAT", "mid",5)
blocked("cap",3)
blocked("inc",5,2)
flagLeft,flagRight=0,1
event("UPDATE_UI_WIDGET",{widgetID=7860})
assert(P:DarkspearCarrying() and #P:Actions(5)==2)
assert(P:ObjectiveOwner(5)=="Horde")
blocked("mid",5)
testCall("CAP NOW! Take the next flag!", "INSTANCE_CHAT", "cap",5)
wait(6)
-- A dropped flag can beat its notification. Read it again at dispatch.
flagRight=0
blocked("cap",5)
blocked("hold",5)
budget(2,0)
for _,pair in ipairs({{1,1},{0,secret},{0,2},{1,0},{0,1,true}}) do
    flagLeft,flagRight,duplicate=unpack(pair)
    event("UPDATE_ALL_UI_WIDGETS")
    assert(not P:DarkspearCarrying() and #P:Actions(5)==1)
    blocked("cap",5)
end
P.horde=false
flagLeft,flagRight,duplicate=1,0,false
local mapAPI=C_AreaPoiInfo
C_AreaPoiInfo=nil
event("UPDATE_UI_WIDGET",{widgetID=7860})
assert(P:DarkspearCarrying() and P:ObjectiveOwner(5)=="Alliance")
testCall("HOLD! Do not cap yet!", "INSTANCE_CHAT", "hold",5)
C_AreaPoiInfo=mapAPI
P.horde=true
wait(6)
switch("WSG")
local function flags(msg)
    event("CHAT_MSG_BG_SYSTEM_NEUTRAL",msg)
end
assert(P:FlagState("efc")=="unknown")
blocked("efc",2)
wait(4)
blocked("efc",2)
blocked("efc",14)
testCall("EFC on our ToT!", "INSTANCE_CHAT", "efc",14)
flags("The Alliance Flag was picked up by Stranger!")
flags("The Horde Flag was dropped by Friend!")
assert(P:FlagState("efc")=="ground" and P:FlagState("ffc")=="held")
blocked("efc",2)
blocked("efc",2)
testCall("Support our FC near their Berserker Hut!", "INSTANCE_CHAT", "ffc",7)
wait(6)
flags("The Horde flag was picked up by Stranger!")
testCall("EFC in our tunnel!", "INSTANCE_CHAT", "efc",2)
P.horde=false
testCall("EFC in their tunnel!", "INSTANCE_CHAT", "efc",2)
wait(6)
flags("The Alliance flag was returned to its base by Other!")
assert(P:FlagState("efc")=="base" and P:FlagState("ffc")=="held")
blocked("efc",15)
testCall("Support our FC near our Berserker Hut!","INSTANCE_CHAT","ffc",7)
flags("Hero captured the Horde flag!")
assert(P:FlagState("efc")=="base" and P:FlagState("ffc")=="base")
blocked("guard",5)
flags(secret)
assert(P:FlagState("efc")=="unknown" and P:FlagState("ffc")=="unknown")
P.teamKnown=false
blocked("efc",15)
blocked("efc",15)
P.teamKnown=true
wait(6)
-- Midfield has the same name on both sides. Matching the message alone
-- cannot establish that the player repeated the same observation.
P.preparing=true
blocked("efc",6)
P.horde=true
blocked("efc",6)
flags("Status update")
testCall("EFC at Midfield!", "INSTANCE_CHAT", "efc",6)
P.preparing=false
blocked("efc",6)
flags("Le drapeau de l'Alliance a été pris !")
assert(P:FlagState("ffc")=="held" and P:FlagState("efc")=="unknown")
blocked("efc",6)
flags("Le drapeau de la Horde a été rapporté à sa base !")
assert(P:FlagState("efc")=="base")
blocked("efc",6)
P.horde=false
wait(6)
switch("AB")
control=33
local before=#sent
C_ChatInfo.SendChatMessage=function() error("blocked") end
SendChatMessage=function() error("fallback must not run") end
blocked("inc",5,12)
budget(1,0)
C_ChatInfo.SendChatMessage=function() return false end
blocked("inc",5,12)
budget(0,5)
wait(6)
assert(#sent==before)
switch(nil)
testCall("Farm - 12 incoming!","PREVIEW","inc",5,12)
assert(#sent==before)
print("Lua 5.1 mocks: four maps, no sends in preview, 5s rolling quota, channel and side checks, POI timers and restricted data OK")
