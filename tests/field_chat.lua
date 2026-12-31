-- Actual phone buttons, synthetic Arathi and memory-only chat APIs.
-- Run from the repository root with Lua 5.1. Never load in the client.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
function api:StartMoving() self.moving=true end
function api:StopMovingOrSizing() self.moving=false end
-- Record the template contract without executing macros. Catch protected
-- writes even if the caller uses pcall and swallows a client refusal.
local create,secure=CreateFrame,{}
local violations,drafts={},0
ChatFrameUtil={OpenChat=function() drafts=drafts+1 end}
combat=false
function InCombatLockdown() return combat end
function api:SetAttribute(name,value)
    self.attrs=self.attrs or {}
    self.attrs[name]=value
end
function api:GetAttribute(name) return self.attrs and self.attrs[name] end
local function protected(frame)
    if secure[frame] then return end
    secure[frame]=true
    for _,method in ipairs({"SetAttribute","Show","Hide","SetPoint","ClearAllPoints","SetSize","SetScale","SetParent"}) do
        local original=frame[method]
        frame[method]=function(self,...)
            if combat then violations[#violations+1]=method end
            return original(self,...)
        end
    end
end
function CreateFrame(kind,name,parent,template)
    local frame=create(kind,name,parent)
    if template and template:find("SecureActionButtonTemplate",1,true) then
        if combat then violations[#violations+1]="CreateFrame" end
        protected(frame)
        if parent and parent~=UIParent then protected(parent) end
        frame.secureAction=true
        function frame:RegisterForClicks(...) self.releases={...} end
    end
    return frame
end
SLASH_INSTANCE_CHAT1,SLASH_INSTANCE_CHAT2="/i","/bg"
SLASH_RAID_WARNING1="/rw"
local instance,home=LE_PARTY_CATEGORY_INSTANCE,LE_PARTY_CATEGORY_HOME
local groups,leader,assistant,locked,response={[instance]="raid"},nil,false,false,nil
local calls={}
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function IsInGroup(cat) return groups[cat]~=nil end
function IsInRaid(cat) return groups[cat]=="raid" end
function GetNumGroupMembers(cat) return IsInGroup(cat or instance) and 4 or 0 end
function UnitIsGroupLeader(unit,cat)
    return unit=="player" and IsInGroup(cat) and cat==leader
end
function UnitIsGroupAssistant(unit) return unit=="player" and assistant end
C_PvP={GetActiveMatchState=function() return live and 3 or 0 end}
C_ChatInfo={
    InChatMessagingLockdown=function() return locked end,
    SendChatMessage=function(text,channel)
        calls[#calls+1]={text=text,channel=channel}
        if response=="throw" then error("Synthetic client refusal") end
        return response
    end,
}
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
fire("PLAYER_LOGIN")
live=true
fire("PLAYER_ENTERING_WORLD")
advance(6)
assert(#calls==0 and #ui.sends==0 and drafts==0,"Unexpected send at initialization")
assert(P.instantBar and P.instantBar:IsVisible(),"The bar must appear on entry without opening the phone")
local F=P.Phone
local sendBoardCall=P.SendBoardCall
local accepted
function P:SendBoardCall(...)
    local ok,text,channel,notice=sendBoardCall(self,...)
    accepted=ok
    return ok,text,channel,notice
end
local function control(label)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        local caption=b.caption:GetText()
        if b:IsVisible() and (caption==label or caption:sub(-#label-1)=="\n"..label) then return b end
    end
    -- Map pins and speed-dial locations can use text above a transparent target.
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
    error("Missing "..label.." in "..F.app)
end

local failures,trials={},0
local function trial(name,app,expected,change)
    F:Home()
    advance(6)
    local n=#calls
    accepted=nil
    assert(P:Budget()==2)
    F:Open(app)
    ui.press(control(app=="call" and "INC #" or "Blacksmith"))
    ui.press(control(app=="call" and "Blacksmith" or "INC #"))
    local b=control("3")
    b:run("OnMouseDown","LeftButton")
    assert(#calls==n and #ui.sends==0,"Sent before release")
    if change then change() end
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    local spent=2-P:Budget()
    b:run("OnClick","LeftButton") -- no second press
    advance(6) -- a refusal must not trigger a delayed retry
    local event=calls[n+1]
    local count=expected and 1 or 0
    -- The native API can succeed without returning a value. A client refusal
    -- still costs a charge, but must not be reported as a successful request.
    local success=expected~=nil and response==nil
    if (accepted==true)~=success or #calls-n~=count or spent~=count or #ui.sends~=0 or
        expected and (not event or event.channel~=expected or event.text~="Blacksmith - 3 incoming!") then
        failures[#failures+1]=("%s via %s expected %s, saw %s, API %d, global %d, charges %d, accepted %s"):format(
            name,app,expected or "silence",event and event.channel or "silence",#calls-n,#ui.sends,spent,tostring(accepted))
    end
    trials=trials+1
end
for _,app in ipairs({"call","map"}) do
    groups,leader,assistant,locked,response={[instance]="raid"},nil,false,false,nil
    trial("instance member",app,"INSTANCE_CHAT")
    leader=instance
    trial("instance leader",app,"RAID_WARNING")
    leader,assistant=nil,true
    trial("instance assistant",app,"RAID_WARNING")
    groups[home]="raid"
    trial("ambiguous assistant",app,"INSTANCE_CHAT")
    leader,assistant=home,false
    trial("home leader in an instance",app,"INSTANCE_CHAT")
    groups[instance],leader=nil,nil
    trial("only raid",app,"RAID")
    groups[home]="party"
    trial("only party",app,"PARTY")
    groups[home]=nil
    trial("no group",app,nil)
    groups[instance]="raid"
    trial("promotion during press",app,nil,function() leader=instance end)
    trial("demotion during press",app,nil,function() leader=nil end)
    trial("category changed during press",app,nil,function() groups={[home]="party"} end)
    groups={[instance]="raid"}
    locked=true
    trial("chat locked",app,nil)
    locked=nil
    trial("unknown chat restriction",app,nil)
    locked=false
    response=false
    trial("explicit refusal",app,"INSTANCE_CHAT")
    leader,response=instance,"throw"
    trial("warning refused without fallback",app,"RAID_WARNING")
end
assert(#failures==0,table.concat(failures,"\n"))
print("PASS "..trials.." Incoming scenarios via Call and Map with one chat API and no retries")

-- The short path ends at the second button, including in layout mode.
ChatFrameUtil={
    ChooseBoxForSend=function() return {GetText=function() return "" end,HasFocus=function() return false end} end,
    OpenChat=function() drafts=drafts+1 end
}
groups,leader,assistant,locked,response={[instance]="raid"},nil,false,false,nil
for _,layoutLocked in ipairs({true,false}) do
    P.db.locked=layoutLocked
    for _,app in ipairs({"call","map"}) do
        F:Home()
        advance(6)
        local n=#calls
        F:Open(app)
        ui.press(control(app=="call" and "INC" or "Farm"))
        local b=control(app=="call" and "Farm" or "INC")
        b:run("OnMouseDown","LeftButton")
        assert(#calls==n,"Incoming sent before the final release")
        b:run("OnMouseUp","LeftButton")
        b:run("OnClick","LeftButton")
        assert(#calls==n+1 and calls[n+1].text=="Incoming Farm" and calls[n+1].channel=="INSTANCE_CHAT",
            "Expected a single Incoming Farm via "..app..", layout locked="..tostring(layoutLocked))
        b:run("OnClick","LeftButton")
        advance(6)
        assert(#calls==n+1 and #ui.sends==0 and drafts==0,"Unexpected duplicate, fallback or draft")
    end
end
print("PASS Immediate Incoming Farm from Call and Map, both locked and unlocked")

-- Both mouse buttons are usable on entry. Inspect what the client would
-- execute, with no addon click interception or fabricated chat receipt.
local n=#calls
P:SyncInstantCalls()
local bar=assert(P.instantBar,"Missing permanent incoming bar")
local function checkBar()
    assert(P.instantBar==bar and bar:IsVisible(),"Lost incoming bar")
    local farm=false
    for i,site in ipairs(P.nodes.AB) do
        local b=assert(bar.keys[i],"Missing key for "..site.name)
        assert(b.secureAction and b:IsVisible() and b:IsEnabled(),site.name)
        assert(b.releases and table.concat(b.releases,",")=="LeftButtonUp,RightButtonUp"
            and b:GetAttribute("useOnKeyDown")==false,"Expected both physical releases")
        assert(not b:GetScript("OnClick") and not b:GetScript("PreClick"),"Intercepted secure release")
        for j,slash in ipairs({"/bg","/rw"}) do
            assert(b:GetAttribute("type"..j)=="macro",site.name)
            assert(b:GetAttribute("macrotext"..j)==slash.." Incoming "..site.name,site.name)
        end
        if site.name=="Farm" then farm=true end
    end
    assert(farm and #calls==n and #ui.sends==0 and drafts==0,"Unexpected automatic send or missing Farm")
    assert(#violations==0,table.concat(violations,", "))
end
checkBar()
combat=true
fire("PLAYER_REGEN_DISABLED")
checkBar()
for _,app in ipairs({"map","call","home"}) do
    F:Open(app)
    F:ToggleLayout()
    F:Refresh()
    P:SyncInstantCalls()
    advance(1)
    checkBar()
end
combat=false
fire("PLAYER_REGEN_ENABLED")
checkBar()
live=false
fire("PLAYER_ENTERING_WORLD")
advance(6)
P:SyncInstantCalls()
assert(not bar:IsVisible(),"Bar stayed visible outside the battleground")

-- A loading screen can straddle combat lockdown. The first unlocked
-- event must reconcile visibility without a manual app or settings visit.
for _,inside in ipairs({true,false}) do
    combat=true
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_LEAVING_WORLD")
    live=inside
    fire("PLAYER_ENTERING_WORLD")
    advance(1)
    assert(#violations==0,table.concat(violations,", "))
    combat=false
    fire("PLAYER_REGEN_ENABLED")
    if inside then checkBar() else assert(not bar:IsVisible(),"Stale incoming bar after combat") end
end
assert(#calls==n and #ui.sends==0 and drafts==0 and #violations==0)
print("PASS Permanent AB macros for both buttons, combat stability, silent refresh and exit")

-- Reproduce the observed Forever zone. No objectives, team widgets or
-- native chat editor are needed to tell the team where someone is going.
local zone,id="DS",2997
function GetInstanceInfo() return P.mapNames[zone],"pvp",nil,nil,nil,nil,nil,id end
local function enter(code,number)
    fire("PLAYER_LEAVING_WORLD")
    zone,id,live=code,number,true
    fire("PLAYER_ENTERING_WORLD")
    advance(6)
    assert(P.mapCode==code and bar.map==code and bar:IsVisible())
end
enter("DS",2997)
assert(not bar.keys[6] or not bar.keys[6]:IsVisible())
locked,combat,P.db.locked=true,true,false
fire("PLAYER_REGEN_DISABLED")
local start=#calls
for i,site in ipairs(P.nodes.DS) do
    local b=bar.keys[i]
    assert(b:IsVisible() and b:GetAttribute("macrotext1")=="/bg Incoming "..site.name)
    assert(b:GetAttribute("macrotext2")=="/rw Incoming "..site.name)
    assert(P:Control(i)=="unknown")
    F:Open("call")
    ui.press(control("INC"))
    ui.press(control(site.name))
    assert(#calls==start+i and calls[#calls].channel=="INSTANCE_CHAT")
    assert(calls[#calls].text=="Incoming "..site.name)
end
assert(P:Budget()==2 and #violations==0 and drafts==0)
combat,locked=false,false
fire("PLAYER_REGEN_ENABLED")
for _,location in ipairs({{"AV",30},{"WSG",489},{"DS",2997}}) do
    enter(unpack(location))
    local count=#P.nodes[zone]+(zone=="WSG" and 1 or 0)
    for i,b in ipairs(bar.keys) do
        assert(b:IsVisible()==(i<=count))
        if i<=count then
            assert(b:GetAttribute("macrotext1"):match("^/bg [^\n\r]+$"))
            assert(b:GetAttribute("macrotext2"):match("^/rw [^\n\r]+$"))
        end
    end
end
assert(#calls==start+5 and #violations==0 and drafts==0)
print("PASS All five Darkspear locations without owner data, static keys in all four battlegrounds and no stale labels")
