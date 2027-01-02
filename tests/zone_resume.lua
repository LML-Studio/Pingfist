-- Lua 5.1. A loading screen must not replay an action or leave old controls armed.
local ui=dofile("tests/alpha/wow.lua")
local now=1800000000
local packets,searches,shots=0,0,0
function GetServerTime() return now end
function UnitRace() return "Night Elf","NightElf" end
function UnitSex() return 2 end
function UnitName() return "Scout" end
function UnitFullName() return "Scout","Test" end
function UnitGUID() return "Player-0-ABC" end
function GetRealmName() return "Test" end
function GetRealZoneText() return "Darnassus" end
function GetChannelName() return 7 end
function IsInGroup() return false end
function IsInRaid() return false end
function GetNumGroupMembers() return 0 end
function C_AddOns.IsAddOnLoaded() return false,false end
function Screenshot() shots=shots+1 end
function SetUIVisibility(show) UIParent:SetShown(show) end
C_Timer.After=C_Timer.NewTimer
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return true end,
    SendAddonMessage=function() packets=packets+1 return 0 end,
}
local initInbox
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file=="LocalMusic.lua" then P.localMusic={}
    elseif file=="LocalPhotos.lua" then P.LocalPhotos={}
    elseif file then
        assert(loadfile("iPeel/"..file))("iPeel",P)
        if file=="Inbox.lua" then initInbox=P.Phone.initializers[#P.Phone.initializers] end
    end
end
local F,S=P.Phone,P.Mobility
local function search() searches=searches+1 end
S.DiscoveryOpen,S.FoodDiscovery=search,search
local function button(label)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() and b.caption:GetText()==label then return b end
    end
    error("Missing control "..label)
end
local function selectControl(label)
    local b=button(label)
    for i=1,F.pool.Button.used do
        Pingfist_FieldKey("NEXT")
        if F.current and F.pool.Button[F.current]==b then return end
    end
    error("Unreachable control "..label)
end
local function zone()
    local before,traffic=searches,packets
    fire("PLAYER_LEAVING_WORLD")
    assert(not F.current and not F.selectedAt and not F.focusRing:IsShown() and not F.focusBase:IsShown())
    advance(1)
    fire("PLAYER_ENTERING_WORLD")
    advance(.2)
    assert(searches==before and packets==traffic and #ui.sends==0 and shots==0 and not S.errorCount)
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
assert(S.ready and searches==0)

-- A focused destructive action expires even if the same screen remains visible.
F:Open("clock")
ui.press(button("Alarms"))
F.pool.EditBox[1]:SetText("12:34")
ui.press(button("Add alarm"))
selectControl("Remove")
zone()
Pingfist_FieldKey("USE")
assert(#F.db.clock.alarms==1,"Stale keyboard action removed the alarm")
selectControl("Remove")
Pingfist_FieldKey("USE")
assert(#F.db.clock.alarms==0)

-- Returning is not a gesture on the neighboring unread card.
F.db.partner={race=3,gender=2,guide={state="done",rows={
    {id=6,tip="match",ended=now,voice=2,line=1,unread=true},
    {id=6,tip="queue",ended=now,voice=2,line=1,unread=true},
}}}
initInbox(F)
local cards=F:Previews()
F:Follow(cards[#cards])
assert(F.thread=="partner" and F:Unread("partner6")==1)
local function typeText(text)
    local e=assert(F.partnerEdit)
    e:SetFocus()
    e:SetText(text)
    e:run("OnTextChanged",true)
    return e
end
local e=typeText("A")
e.GetCursorPosition=function(self) return self.position end
e:SetCursorPosition(1)
local enter=e:GetScript("OnEnterPressed")
local oldPane=F.messageScroll
zone()
assert(F.thread=="partner" and F:Unread("partner6")==1 and F.partnerEdit:HasFocus())
assert(F.partnerEdit.position==1 and F.partnerEdit:GetText()=="A")
assert(F.messageScroll~=oldPane and F.messageScroll.position==oldPane.position)
local generation=F.generation
fire("PLAYER_ENTERING_WORLD")
assert(F.generation==generation,"Duplicate world entry repainted the editor")
typeText("AB")
enter(e)
assert(F.generation==generation,"Old editor submitted a new draft")
ui.press(button("Aa"))
assert(F.partnerEdit:GetText()=="AB")
zone()
ui.press(button("c"))
assert(F.partnerEdit:GetText()=="ABc")
ui.press(button("OK"))
F.partnerEdit:run("OnEnterPressed")
assert(F.partnerEdit:GetText()=="")
advance(2)
assert(not F.db.partner.turns[6] and #ui.sends==0)
-- A local reply that arrived during loading already replaced the editor.
typeText("Another message")
ui.press(button("Send"))
fire("PLAYER_LEAVING_WORLD")
advance(2)
local repainted=F.generation
fire("PLAYER_ENTERING_WORLD")
assert(F.generation==repainted and F.partnerEdit:GetText()=="")

-- Rebuild the scroll handlers without snapping a long conversation to its end.
for i=1,7 do
    typeText("Local draft "..i)
    ui.press(button("Send"))
    advance(2)
end
oldPane=F.messageScroll
assert(oldPane.max>100)
oldPane:move(64,true)
zone()
assert(F.messageScroll.position==64)
oldPane:move(0,true)
assert(oldPane.position==64 and F.messageScroll:move(0,true))

-- Changing field identity clears team input only. Keep the local conversation.
F:Thread("partner",6)
local editor=typeText("Across fields")
editor.GetCursorPosition=function(self) return self.position end
editor:SetCursorPosition(3)
P.db.auto=false
fire("PLAYER_LEAVING_WORLD")
live=true
advance(1)
fire("PLAYER_ENTERING_WORLD")
advance(.2)
assert(F.thread=="partner" and F.partnerEdit:GetText()=="Across fields")
assert(F.partnerEdit:HasFocus() and F.partnerEdit.position==3,"Lost partner caret in field")
fire("PLAYER_LEAVING_WORLD")
live=false
advance(1)
fire("PLAYER_ENTERING_WORLD")
advance(.2)
assert(F.thread=="partner" and F.partnerEdit:GetText()=="Across fields")
assert(F.partnerEdit:HasFocus() and F.partnerEdit.position==3,"Lost partner caret after field")

-- The conversation list, an archive, old fan mail and Team share the canvas.
F:Home()
local battles,fans={},{}
for i=1,10 do
    local rows={}
    for j=1,20 do rows[j]={at=now+i*60+j,text="Call "..j} end
    battles[i]={at=now+i*60,code="AB",rows=rows}
end
for i=1,20 do fans[i]={avatar=3,line=i,at=now-i} end
F.db.inbox={battles=battles,fanArchive={[3]=fans}}
initInbox(F)
local function scrollCheck(thread)
    local old=assert(F.messageScroll)
    assert(old.max>100 and old:move(64,true))
    zone()
    local fresh=assert(F.messageScroll)
    assert(F.app=="messages" and F.thread==thread and fresh~=old)
    assert(fresh.generation==F.generation and fresh.position==64)
    old:move(0,true)
    assert(old.position==64 and fresh.position==64 and fresh:move(0,true))
end
F:Open("messages")
scrollCheck(nil)
F:Thread("archive",F.db.inbox.battles[2])
scrollCheck("archive")
F:Thread("cheer",3)
scrollCheck("cheer")
for i=1,20 do F:Team("Scout","Line "..i,true) end
F:Thread("team")
local box=F.teamEdit
box:SetFocus()
box:SetText("Local draft")
box:run("OnTextChanged",true)
box:SetCursorPosition(3)
box.GetCursorPosition=function(self) return self.position end
local oldChange=box:GetScript("OnTextChanged")
scrollCheck("team")
assert(F.teamEdit:HasFocus() and F.teamEdit.position==3 and F.teamEdit:GetText()=="Local draft")
F.teamEdit:SetText("Updated")
F.teamEdit:run("OnTextChanged",true)
F:NewField("AB")
oldChange(box,true)
assert(not F.draft,"An old field restored a team draft")
F:NewField(nil)

-- Release outside the icon after zoning. No open, no stuck press and no shot.
F:Open("camera")
local shutter=button("Take photo")
shutter:run("OnMouseDown","LeftButton")
zone()
shutter:run("OnMouseUp","LeftButton")
shutter:run("OnClick","LeftButton")
assert(UIParent:IsShown() and not F.captureOverlay)
local b=button("Photos")
local pic
for i=1,F.pool.Image.used do
    local image=F.pool.Image[i]
    if image:GetWidth()==56 and image:GetHeight()==56 then pic=image end
end
assert(pic,"Missing Photos icon")
b:run("OnMouseDown","LeftButton")
assert(pic:GetWidth()==48)
ui.cursor(350,380)
b:run("OnMouseUp","LeftButton")
b:run("OnLeave")
assert(F.app=="camera" and pic:GetWidth()==56 and pic:GetAlpha()==1)
ui.press(button("Take photo"))
assert(not UIParent:IsShown())
zone()
advance(9)
assert(UIParent:IsShown() and not F.captureOverlay:IsShown() and shots==0)

-- Explicit opens exercise the search spies. Neither re-entry nor a delayed
-- timer may issue another search on any of the three discovery surfaces.
for _,app in ipairs({"soulber","map","doughdash"}) do
    local before=searches
    F:Open(app)
    assert(F.app==app and searches==before+1,app)
    zone()
    advance(17)
    assert(searches==before+1 and not S.errorCount,app)
end
-- A held report key must expire, but the selected report must not reset.
F:RecordGuardKO({floor=0},"AB",3,"Direct")
F:Open("radio")
local function report(index)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==index.." of 3   /   This session" then return end
    end
    error("Expected report "..index)
end
ui.press(button("Older"))
report(2)
local older=button("Older")
older:run("OnMouseDown","LeftButton")
zone()
older:run("OnMouseUp","LeftButton")
older:run("OnClick","LeftButton")
report(2)
ui.press(button("Older"))
report(3)
F:Off()
zone()
assert(F.mode=="off" and not F.root:IsShown())
assert(#ui.sends==0 and packets==0 and shots==0)
print("Zone resume passed for Clock, Messages, Camera, discovery and Guard Radio")
