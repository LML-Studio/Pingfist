-- Issue 53. Exercise real phone input across simulated field transitions.
-- Run from the repository root with Lua 5.1. All traffic stays in memory.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
function api:StartMoving() self.moving=true end
function api:StopMovingOrSizing() self.moving=false end
local phase,locked,grouped,leader=0,false,true,false
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function GetNumGroupMembers() return grouped and 2 or 0 end
function IsInGroup(category) return grouped and category==LE_PARTY_CATEGORY_INSTANCE end
function IsInRaid(category) return IsInGroup(category) end
function UnitIsGroupLeader(unit,category) return leader and unit=="player" and IsInGroup(category) end
C_PvP={GetActiveMatchState=function() return phase end}
local packets=0
C_ChatInfo={
    InChatMessagingLockdown=function() return locked end,
    RegisterAddonMessagePrefix=function() return 0 end,
    SendAddonMessageLogged=function(key,_,channel)
        assert(key=="Pingfist1" and channel=="INSTANCE_CHAT")
        packets=packets+1
        return 0
    end,
}
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
local F=P.Phone
local function find(label)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        local s=b.caption:GetText()
        if b:IsVisible() and (s==label or s:sub(-#label-1)=="\n"..label) then return b end
    end
    -- Some controls use a separate label over a transparent button.
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==label then
            local x,y=t.point[4]+t:GetWidth()/2,-t.point[5]+t:GetHeight()/2
            for j=1,buttons.used do
                local b=buttons[j]
                local l,top=b.point[4],-b.point[5]
                if b:IsVisible() and x>l and x<l+b:GetWidth() and y>top and y<top+b:GetHeight() then return b end
            end
        end
    end
end
local function hit(label)
    local b=assert(find(label),"Missing "..label.." in "..F.app)
    ui.press(b)
end
local function hold(label,change)
    local b=assert(find(label),label)
    b:run("OnMouseDown","LeftButton")
    change(b)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
end
local function enter(code,state)
    fire("PLAYER_LEAVING_WORLD")
    live,wsg,phase=code~=nil,code=="WSG",state
    fire("PLAYER_ENTERING_WORLD")
    advance(6)
end
local function count(app)
    F:Open(app)
    if app=="call" then hit("INC #") hit("Blacksmith")
    else hit("Blacksmith") hit("INC #") end
end
local failures={}
local function quiet(name,fn)
    local n,p=#ui.sends,packets
    advance(6)
    assert(P:Budget()==2)
    fn()
    if #ui.sends~=n or packets~=p or P:Budget()~=2 then
        failures[#failures+1]=("%s (chat +%d, relays +%d, charges %d)"):format(
            name,#ui.sends-n,packets-p,P:Budget())
    end
    F:Home()
end

quiet("town and side keys",function()
    F:Open("map")
    assert(not F.radio and F.case:IsVisible() and not find("Blacksmith"))
    F:Open("call")
    assert(not find("INC") and not F:CanCall("inc"))
    for _,key in ipairs({"heal","dispel"}) do F:ArmQuick(key) F:Quick(key) end
end)
enter("AB",3)
assert(not F.radio and F.case:IsVisible() and not P.board:IsVisible())
quiet("cancel both drafts",function()
    count("call") hit("Cancel")
    count("map") hit("Cancel")
end)
quiet("combat interrupted a count",function()
    count("call")
    hold("2-3",function() combat=true fire("PLAYER_REGEN_DISABLED") end)
end)
local n,p=#ui.sends,packets
for _,app in ipairs({"call","map"}) do
    count(app)
    local b=assert(find("2-3"))
    ui.press(b)
    b:run("OnClick","LeftButton")
end
assert(#ui.sends==n+2 and ui.sends[n+1]=="INSTANCE_CHAT:Blacksmith - 2-3 incoming!")
assert(ui.sends[n+1]==ui.sends[n+2] and packets==p+2 and P:Budget()==0)
F:Dock()
F:ArmQuick("heal") F:Quick("heal")
assert(#ui.sends==n+2 and packets==p+2)
combat=false
fire("PLAYER_REGEN_ENABLED")
quiet("same field re-entry",function()
    count("map")
    hold("2-3",function() enter("AB",3) end)
end)
quiet("ending during press",function()
    count("map")
    hold("2-3",function()
        phase=5
        fire("PVP_MATCH_COMPLETE",1,400)
    end)
    advance(.25)
    F:Open("call")
    assert(not F.radio and F.case:IsVisible() and not F:CanCall("inc") and not find("INC"))
end)
enter("AB",3)
quiet("old team draft after a field change",function()
    P.db.auto=false
    F:Thread("team")
    local e=F.teamEdit
    local old=e:GetScript("OnEnterPressed")
    e:SetText("Prior field")
    e:run("OnTextChanged",true)
    enter("WSG",3)
    assert(not F.draft and F.teamEdit:GetText()=="")
    old(e)
end)
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was picked up by Someone!")
assert(P:FlagState("efc")=="held")
for _,tick in ipairs({true,false}) do
    quiet("WSG pan, intermediate update = "..tostring(tick),function()
        F:Open("map")
        hit("Layers") hit("+") hit("Done")
        ui.cursor(200,300)
        hold("Midfield",function(b)
            -- Eight phone units exceed the atlas pan threshold of six.
            ui.cursor(200+8*F.root:GetEffectiveScale(),300)
            if tick then b:run("OnUpdate",.016) end
        end)
    end)
end
advance(6)
F:Open("map")
n,p=#ui.sends,packets
hit("Midfield")
assert(#ui.sends==n+1 and ui.sends[n+1]=="INSTANCE_CHAT:EFC at Midfield!" and packets==p+1)
enter("AB",3)
quiet("lockdown lifted during press",function()
    count("call")
    locked=true
    hold("2-3",function() locked=false end)
end)
quiet("instance group acquired during press",function()
    count("map")
    grouped=false
    hold("2-3",function() grouped=true end)
end)
enter("AB",2)
quiet("opening changed to raid warning",function()
    F:Open("call")
    hold("Opening",function() leader=true end)
end)
advance(6)
F:Open("call")
n=#ui.sends
hit("Opening")
assert(#ui.sends==n+1 and ui.sends[n+1]:match("^RAID_WARNING:"))
quiet("unknown phase then town",function()
    enter("AB",0)
    F:Open("call")
    assert(not F.radio and F.case:IsVisible() and not find("Opening") and not find("INC"))
    enter(nil,0)
    F:Open("map")
    assert(not F.radio and F.case:IsVisible() and not find("Blacksmith"))
end)
assert(#failures==0,table.concat(failures,"\n"))
print("PASS #53 synthetic field transitions, combat, stale gestures, signal bars, call parity and channel changes")
