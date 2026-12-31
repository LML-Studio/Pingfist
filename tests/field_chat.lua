-- Actual phone buttons, synthetic Arathi and memory-only chat APIs.
-- Run from the repository root with Lua 5.1. Never load in the client.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
function api:StartMoving() self.moving=true end
function api:StopMovingOrSizing() self.moving=false end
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
        if response=="block" then
            fire("ADDON_ACTION_BLOCKED","iPeel","C_ChatInfo.SendChatMessage()")
            return
        end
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
    ui.press(control(app=="call" and "INC" or "Blacksmith"))
    ui.press(control(app=="call" and "Blacksmith" or "INC"))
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

-- A refused API request is never retried. Only an empty editor can receive
-- a draft, and it must never increment the team's successful request count.
local drafts,receipts={},0
local box={value=""}
function box:HasFocus() return false end
function box:GetText() return self.value end
ChatFrameUtil={
    ChooseBoxForSend=function() return box end,
    OpenChat=function(line) drafts[#drafts+1]=line return box end
}
SLASH_INSTANCE_CHAT1,SLASH_INSTANCE_CHAT2="/i","/bg"
SLASH_RAID_WARNING1="/rw"
local team=F.Team
function F:Team(...)
    receipts=receipts+1
    return team(self,...)
end
local function prepare(app)
    F:Home()
    advance(6)
    F:Open(app)
    ui.press(control(app=="call" and "INC" or "Blacksmith"))
    ui.press(control(app=="call" and "Blacksmith" or "INC"))
    return control("3")
end
local n=#calls
groups,leader,assistant,locked,response={[instance]="raid"},nil,false,true,nil
ui.press(prepare("map"))
assert(#drafts==1 and drafts[1]=="/bg Blacksmith - 3 incoming!" and P:Budget()==2)
assert(F.toast.caption:GetText()=="Press Enter in chat." and #calls==n and receipts==0)
box.value="existing draft"
ui.press(prepare("call"))
assert(#drafts==1 and box.value=="existing draft" and F.toast.caption:GetText()=="Finish your chat first.")
box.value=""
CHAT_FOCUS_OVERRIDE={}
ui.press(prepare("call"))
CHAT_FOCUS_OVERRIDE=nil
assert(#drafts==1 and #calls==n)
local held=prepare("call")
held:run("OnMouseDown","LeftButton")
locked=false
held:run("OnMouseUp","LeftButton")
held:run("OnClick","LeftButton")
assert(#drafts==1 and #calls==n)
leader=instance
for i,reason in ipairs({false,"throw","block"}) do
    response=reason
    ui.press(prepare("call"))
    assert(#calls==n+i and P:Budget()==1 and #drafts==1+i and receipts==0, tostring(reason))
    assert(drafts[#drafts]=="/rw Blacksmith - 3 incoming!")
end
response=nil
C_SocialRestrictions={CanSendChat=function() return false end}
ui.press(prepare("call"))
assert(#calls==n+3 and #drafts==4 and receipts==0)
C_SocialRestrictions=nil
print("PASS Incoming drafts, existing text, account restrictions, changed lock and explicit or event-based refusal")

-- Model only attribute preparation and cleanup around the physical release.
-- No secure template, macro execution or real chat is simulated by Lua.
local create,pad=CreateFrame
function api:GetFrameStrata() return self.strata or "HIGH" end
function api:SetAttribute(name,value)
    assert(not combat,"protected field changed in combat")
    self.attrs=self.attrs or {}
    self.attrs[name]=value
end
function api:GetHighlightTexture() return self end
function CreateFrame(kind,name,parent,template)
    local b=create(kind,name,parent)
    if template=="SecureActionButtonTemplate" then
        assert(parent==pad and not combat)
        b:SetScript("OnClick",function() error("The addon must not invoke OnClick") end)
    end
    return b
end
function RegisterStateDriver(frame,name,driver)
    assert(frame:GetParent()==UIParent and name=="visibility" and driver=="[combat] hide")
    pad=frame
end
local function countClick(app,expected,change)
    prepare(app)
    local b=pad.keys[3]
    assert(b:IsVisible() and b.attrs["*type1"]=="macro" and b.attrs.useOnKeyDown==false)
    assert(not b.attrs["*macrotext1"])
    local before,previousDrafts=receipts,#drafts
    b:run("OnMouseDown","LeftButton")
    if change then change() end
    assert(not b.attrs["*macrotext1"])
    b:run("OnMouseUp","LeftButton")
    b:run("PreClick","LeftButton")
    assert(b.attrs["*macrotext1"]==expected,tostring(b.attrs["*macrotext1"]))
    assert(receipts==before)
    b:run("PostClick","LeftButton")
    assert(not b.attrs["*macrotext1"] and not b.finish and receipts==before+(expected and 1 or 0))
    b:run("PreClick","LeftButton")
    b:run("PostClick","LeftButton")
    assert(not b.attrs["*macrotext1"] and #calls==n+3 and #drafts==previousDrafts)
end
countClick("call","/rw Blacksmith - 3 incoming!")
leader=nil
countClick("map","/bg Blacksmith - 3 incoming!")
countClick("map",nil,function() assistant=true end)
countClick("call",nil,function() F:Home() end)
assistant=false
countClick("call",nil,function() combat=true pad:Hide() end)
locked=true
ui.press(prepare("map"))
assert(#calls==n+3 and #drafts==5 and not pad:IsVisible())
combat,locked=false,false
local describe=P.Describe
function P:Describe() return "INC\n/say unsafe" end
countClick("call",nil)
P.Describe=describe
assert(receipts==2)
local function restricted(rejected)
    locked=not rejected
    prepare("map")
    local b=pad.keys[3]
    local previous=#drafts
    b:run("OnMouseDown","LeftButton")
    b:run("OnMouseUp","LeftButton")
    b:run("PreClick","LeftButton")
    if rejected then
        assert(b.attrs["*macrotext1"]=="/bg Blacksmith - 3 incoming!")
        fire("ADDON_ACTION_FORBIDDEN","iPeel","C_Macro.RunMacroText()")
    else
        assert(not b.attrs["*macrotext1"])
    end
    b:run("PostClick","LeftButton")
    assert(not b.attrs["*macrotext1"] and receipts==2 and #drafts==previous+1)
    assert(P:Budget()==(rejected and 1 or 2) and #calls==n+3)
end
restricted(false)
restricted(true)
print("PASS Native count key preparation, post-click cleanup, combat handoff, stale presses and single-line validation")
