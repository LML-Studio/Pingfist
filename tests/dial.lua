-- Run from the repository root with Lua 5.1. Real shell and dispatch code,
-- synthetic instance data and a memory-only chat sink. Never load in WoW.
local ui=dofile("tests/alpha/wow.lua")
local API=getmetatable(UIParent).__index
for _,method in ipairs({"SetBlendMode","SetTextInsets","SetCursorPosition","SetMovable","StartMoving","StopMovingOrSizing","Enable"}) do
    API[method]=API[method] or function() end
end
API.IsEnabled=API.IsEnabled or function() return true end
local real,phase,locked,mid="AB",3,false,"neutral"
local sends,packets,received=ui.sends,{},{}
local id={AB=529,WSG=489,AV=30,DS=2997}
local objects={38,21,27,20,35}
C_AreaPoiInfo={
    GetAreaPOIForMap=function() return {1,2,3,4,5} end,
    GetAreaPOIInfo=function(_,i)
        if real=="AB" then return {textureIndex=objects[i]} end
    end,
}
C_UIWidgetManager={GetDoubleStateIconRowVisualizationInfo=function()
    local function row(allied)
        local icons={}
        for i,title in ipairs({"Camp","Shipwreck Cove","Ruins","Abandoned Tower"}) do
            icons[i]={state2Tooltip=title,iconState=allied and 2 or 0}
        end
        if mid then icons[5]={state2Tooltip="",iconState=(mid=="Alliance" and allied or mid=="Horde" and not allied) and 1 or 0} end
        return icons
    end
    return {leftIcons=row(true),rightIcons=row(false)}
end}
function IsInInstance() return real~=nil,"pvp" end
function GetInstanceInfo() return P.mapNames[real],"pvp",nil,nil,nil,nil,nil,id[real] end
function GetServerTime() return 1000000+math.floor(GetTime()) end
function GetNumGroupMembers() return 2 end
function GetNormalizedRealmName() return "Local" end
function UnitFullName(unit)
    if unit=="player" then return "Self","Local" end
    if unit=="party1" then return "Friend","Local" end
end
function IsInRaid() return false end
C_PvP={GetActiveMatchState=function() return phase end}
C_ChatInfo={
    InChatMessagingLockdown=function() return locked end,
    RegisterAddonMessagePrefix=function(key) assert(key=="Pingfist1") return 0 end,
    SendAddonMessageLogged=function(key,text,channel)
        assert(key=="Pingfist1" and channel=="INSTANCE_CHAT")
        packets[#packets+1]=text
        return 0
    end,
}
for _,file in ipairs({"Language","Locales","Core","Calls","Messages","Signals","Board","Alerts","Phone","Dial","Atlas"}) do
    assert(loadfile("iPeel/"..file..".lua"))("iPeel",P)
end
P:LoadDB()
P.db.phone={startup=false}
P.board=CreateFrame("Frame",nil,UIParent)
P.board:SetWidth(356)
P.board:Hide()
P:InitCalls()
P:InitAlerts()
local F=P.Phone
function F:Team(sender,text,mine) received[#received+1]={sender,text,mine} end
F:Register("home",function() end)
function F:UpdateHome() end
F:Start()
local function field(map)
    F:Home()
    real,P.mapCode,P.teamKnown,P.horde,horde,phase=map,map,true,false,false,3
    fire("PLAYER_ENTERING_WORLD")
    advance(6)
end
local function find(label)
    local buttons=F.pool.Button or {used=0}
    for i=1,buttons.used do
        local b=buttons[i]
        local text=b.caption:GetText()
        if b:IsVisible() and (text==label or text:sub(-#label-1)=="\n"..label) then return b end
    end
    for i=1,F.pool.Text.used do
        local text=F.pool.Text[i]
        if text:GetText()==label then
            local x,y=text.point[4]+text:GetWidth()/2,-text.point[5]+text:GetHeight()/2
            for k=1,buttons.used do
                local b=buttons[k]
                local left,top=b.point[4],-b.point[5]
                if b:IsVisible() and x>left and x<left+b:GetWidth() and y>top and y<top+b:GetHeight() then return b end
            end
        end
    end
end
local function hit(label)
    local b=assert(find(label),"Missing control "..label.." in "..F.app)
    ui.press(b)
end
local function hover(label,text,where)
    local b=assert(find(label),label)
    local before,available=#sends,P:Budget()
    GameTooltip.lines={}
    b:run("OnEnter")
    assert(GameTooltip:IsOwned(b) and GameTooltip:IsShown())
    assert(GameTooltip:GetText()==text,GameTooltip:GetText().." / "..text)
    assert(GameTooltip.lines[1]:find(where,1,true) and not GameTooltip.lines[2])
    b:run("OnLeave")
    assert(not GameTooltip:IsShown() and #sends==before and P:Budget()==available)
end
local function hold(label,fn)
    local b=assert(find(label),label)
    b:run("OnMouseDown","LeftButton")
    fn(b)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
end
local function count()
    F:Home()
    F:Open("call")
    hit("INC #")
    hit("Blacksmith")
end
field(nil)
F:Open("map")
assert(not find("Blacksmith"))
ui.press(F.volumeUp)
assert(#sends==0)
field("AB")
assert(not P.board:IsVisible())
assert(P:SetMessage("inc","INC {site} x{count}!"))
F:Open("call")
hover("Team","Team calls","Choose details")
hit("Team")
hover("Heal",P:QuickCallText("heal"),"Instance")
hover("Mana",P:QuickCallText("mana"),"Instance")
hover("Disease",P:QuickCallText("disease"),"Instance")
F:Back()
count()
assert(#sends==0 and not find("16"))
hover("2-3","INC Blacksmith x2-3!","Instance")
hit("2-3")
assert(F.app=="home" and sends[1]=="INSTANCE_CHAT:INC Blacksmith x2-3!")
advance(3)
F:Open("map")
hit("Blacksmith")
hit("INC #")
hit("2-3")
assert(#sends==2 and sends[1]==sends[2] and #packets==2 and #received==2 and received[2][3])
advance(1)
ui.press(F.volumeUp)
assert(#sends==2 and P:Budget()==0)
advance(1)
assert(P:Budget()==1)
advance(3)
assert(P:Budget()==2)
local function relay(name)
    fire("CHAT_MSG_ADDON_LOGGED","Pingfist1","AB:attack:"..GetServerTime()..":12:0:Attack Mine!","INSTANCE_CHAT",name)
end
relay("Outside-Local")
relay("Self-Local")
relay("Friend-Local")
relay("Friend-Local")
assert(#received==3 and received[3][1]=="Friend" and not received[3][3] and #sends==2)
F:Dock()
ui.press(F.volumeUp)
ui.press(F.volumeDown)
assert(#sends==2 and #packets==2 and #received==3 and P:Budget()==2)
advance(6)
F.volumeUp:run("OnMouseDown","LeftButton")
F:Off()
F.volumeUp:run("OnMouseUp","LeftButton")
F.volumeUp:run("OnClick","LeftButton")
assert(#sends==2)
F:Home()
count()
F:Back()
hit("Cancel")
assert(F.app=="home")
count()
hold("2-3",function() F.root:Hide() F.root:Show() end)
count()
hold("2-3",function() F:Place() end)
count()
hold("2-3",function() phase=2 end)
phase=3
count()
hold("2-3",function() P:SetMessage("inc","{site} INC {count}!") end)
count()
hold("2-3",function() objects[3]=28 end)
count()
hold("2-3",function() objects[3]=30 fire("AREA_POIS_UPDATED") objects[3]=28 fire("AREA_POIS_UPDATED") end)
count()
hold("2-3",function() fire("PLAYER_ENTERING_WORLD") end)
count()
hold("2-3",function() horde=true end)
horde=false
count()
hold("2-3",function() real="AV" end)
real="AB"
count()
hold("2-3",function() locked=true end)
locked=false
assert(#sends==2 and P:Budget()==2)
F:Home()
F:Open("call")
hit("INC #")
hit("Farm")
hit("13-15")
assert(sends[3]=="INSTANCE_CHAT:Farm INC 13-15!")
phase=2
F:Open("call")
hit("Opening")
assert(#sends==4 and sends[4]:find("1 Stables",1,true))
phase=0
F:Open("call")
assert(not find("Opening") and not find("INC"))
field("DS")
mid=nil
F:Open("call")
assert(not find("Hold the flag") and not find("Take mid") and not find("Cap now"))
mid="Alliance"
fire("UPDATE_UI_WIDGET",{widgetID=7860})
hold("Hold the flag",function() mid="Horde" end)
assert(#sends==4)
hit("Take mid")
assert(#sends==5)
mid="Alliance"
F:Open("map")
hit("Midfield")
hit("Cap now")
assert(#sends==6 and sends[6]:match("CAP NOW"))
field("WSG")
P.heading=true
F:Open("call")
hit("Enemy carrier")
hover("North tunnel","EFC in their tunnel!","Instance")
hit("North tunnel")
assert(not P:PendingCall() and #sends==7)
assert(sends[7]=="INSTANCE_CHAT:EFC in their tunnel!")
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Horde flag was picked up by Someone!")
F:Open("call")
hover("Protect","Protect our flag carrier!","Instance")
hit("Protect")
assert(sends[8]=="INSTANCE_CHAT:Protect our flag carrier!")
advance(6)
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was picked up by Someone!")
F:Open("map")
hold("N Roof",function(b)
    ui.cursor(230,260)
    b:run("OnUpdate",.1)
    ui.cursor(200,300)
end)
assert(#sends==8)
hit("Explore")
hit("North tunnel")
hit("Map")
hit("Layers")
hit("+")
hit("150%")
hit("Simple")
hit("Done")
hit("Places")
assert(#sends==8)
hit("South Berserker Hut")
assert(sends[9]=="INSTANCE_CHAT:EFC near our Berserker Hut!")
field("AV")
F:Open("call")
hit("INC #")
hit("Stonehearth Graveyard")
assert(not find("41"))
hit("31-40")
assert(sends[10]=="INSTANCE_CHAT:Stonehearth Graveyard INC 31-40!")
F:Open("map")
hit("Places")
hit(">")
hit(">")
hit("Drek'Thar")
hit("Defend")
assert(sends[11]=="INSTANCE_CHAT:Defend Drek'Thar!")
assert(not P.board:IsVisible())
assert(not P:SendTeamText("Wait"))
advance(6)
F:Register("messages",function() end)
F:Open("messages")
F.thread="team"
local packetCount=#packets
for _,text in ipairs({"","     ","/leave"," /invite Player","x\n/leave","|cffaabbcc","{rt1}","x\0","x\255",("x"):rep(256)}) do
    assert(not P:SendTeamText(text))
end
phase=2
assert(not P:SendTeamText("Wait"))
phase=3
P.db.hudEnabled=false
assert(not P:SendTeamText("Wait"))
P.db.hudEnabled=true
P.db.locked=false
assert(not P:SendTeamText("Wait"))
P.db.locked=true
local group=IsInGroup
IsInGroup=function() return false end
assert(not P:SendTeamText("Wait"))
IsInGroup=group
assert(P:Budget()==2 and P:SendTeamText("Wait by the bridge."))
assert(sends[12]=="INSTANCE_CHAT:Wait by the bridge." and #packets==packetCount)
ui.press(F.volumeDown)
assert(P:Budget()==1 and P:SendTeamText("Hold the bridge."))
assert(P:Budget()==0 and not P:SendTeamText("Too soon") and #sends==13)
advance(6)
local called=0
C_ChatInfo.SendChatMessage=function() called=called+1 error("blocked") end
assert(not P:SendTeamText("Wait") and P:Budget()==1 and called==1 and #sends==13)
C_ChatInfo.SendChatMessage=nil
field("AB")
count()
local three=find("2-3")
for i=1,F.pool.Button.used do
    F:Key("NEXT")
    if F.pool.Button[F.current]==three then break end
end
assert(F.pool.Button[F.current]==three)
F:Key("USE")
assert(#sends==14 and sends[14]=="INSTANCE_CHAT:Blacksmith INC 2-3!")
for _,map in ipairs(P.order) do
    field(map)
    F:Open("map")
    local n=#P.nodes[map]
    for i=1,n do
        local b=F.pool.Button[i+1]
        assert(b:IsVisible() and b.phoneDown and b.phoneMove and b.swipe)
        local x,y=b.point[4],-b.point[5]
        assert(x>=-11 and y>=56 and x+b:GetWidth()<=387 and y+b:GetHeight()<=569)
        for j=1,i-1 do
            local a=F.pool.Button[j+1]
            local l,t=a.point[4],-a.point[5]
            assert(x>=l+a:GetWidth() or l>=x+b:GetWidth() or y>=t+a:GetHeight() or t>=y+b:GetHeight(),
                map.." pins overlap "..i.." and "..j)
        end
    end
end
assert(#sends==14)
ui.press(F.backKey)
assert(F.app=="home" and #sends==14)
print("PASS synthetic fields, both call routes, roster alerts, rolling charges, side keys, stale input, Explore and explicit team text")
