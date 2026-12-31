-- Full-manifest tests for the partner chat and the shared scroll surface.
local ui=dofile("tests/alpha/wow.lua")
local now=1800000000
function GetServerTime() return math.floor(now) end
function UnitRace() return "Night Elf","NightElf" end
function UnitSex() return 2 end
function UnitName(unit) return unit=="player" and "Hero" or "Ally" end
function UnitGUID() return "Player-0-ABC" end
local reload
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then
        assert(loadfile("iPeel/"..name))("iPeel",P)
        if name=="Inbox.lua" then reload=P.Phone.initializers[#P.Phone.initializers] end
    end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
local F=P.Phone
local C=F.letters
local function step(n)
    now=now+n
    advance(n)
end
local function shot(key)
    if dumpPhone then dumpPhone(key,ui.frames,F) end
end
local function find(s)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:GetText()==s then return t end
    end
end
local function key(s)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.caption:GetText()==s then return b end
    end
    local t=find(s)
    if not t then return end
    local x,y=t.point[4]+t.width/2,-t.point[5]+t.height/2
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        local a,c=b.point[4],-b.point[5]
        if x>=a and x<a+b.width and y>=c and y<c+b.height then return b end
    end
end
local function tap(s) ui.press((assert(key(s),"Missing control "..s))) end
local function photo()
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.messagePhoto and b:IsVisible() then return b end
    end
end
local function typeText(txt)
    local box=assert(F.partnerEdit)
    box:SetFocus()
    box:SetText(txt)
    box:run("OnTextChanged",true)
    return box
end
local H=F.heart
assert(H.match("update")<0 and H.match("mission")<0 and H.match("a new update, mission complete")<0)
assert(H.match("Got time for a date?")==11 and H.match("I miss you!")==1)
F.db.theme="Light"
F.db.partner={race=3,gender=2,guide={state="done",tips=false}}
reload(F)
F:Thread("partner",6)
local function archive()
    return F.db.partner.turns[6] or {}
end
local function savedCount(n)
    local turns=archive()
    assert(#turns==n,"Expected "..n.." partner rows, found "..#turns)
    for _,v in ipairs(turns) do
        assert(not v.text and not v.ephemeral and v.id==6 and v.voice==2)
        if v.mine then assert(not v.photo) else assert(H.valid(v.key,v.photo)) end
    end
end
assert(key("+") and key("Send") and not key("Older") and not key("Newer") and F.partnerEdit:IsVisible())
assert(find("Just us   ·   On this phone"))
typeText("é")
tap("Aa")
tap("Del")
tap("Shift")
tap("H")
tap("Shift")
tap("i")
tap("Space")
tap("!")
assert(F.partnerEdit:GetText()=="Hi !" and #ui.sends==0)
shot("keys")
tap("OK")
assert(F.partnerEdit:GetText()=="Hi !")
typeText("")
tap("+")
for _,theme in ipairs(H.themes) do
    assert(key("Next") and key("Prev") and key("×"))
    tap("Next")
end
tap("Next")
shot("drawer")
tap("Dinner tonight?")
savedCount(1)
assert(find("Dinner tonight?") and find("Selene is typing…"))
shot("typing")
local editor=typeText("Draft Canary")
local cursor
editor.GetCursorPosition=function() return 5 end
editor.SetCursorPosition=function(_,n) cursor=n end
local focus=editor.SetFocus
editor.SetFocus=function(b) focus(b) b:run("OnEditFocusGained") end
local sounds=#ui.audio
step(.8)
savedCount(1)
step(.6)
assert(F.partnerEdit:HasFocus() and F.partnerEdit:GetText()=="Draft Canary")
assert(cursor==5 and #ui.audio==sounds+1,"A reply disturbed the caret or replayed the focus sound")
savedCount(2)
assert(archive()[2].photo==11 and not F:Previews()[1].unread)
assert(photo() and F:Unread()==0)
shot("dialogue")
ui.press(photo())
assert(F.app=="attachment" and F.pool.Image[1].file:find("selene-11",1,true))
F:Back()
assert(F.thread=="partner" and F.partnerEdit:GetText()=="Draft Canary")
typeText("A mirror check, please?"):run("OnEnterPressed")
assert(F.partnerEdit:GetText()=="" and find("A mirror check, please?"))
editor.GetCursorPosition=nil
typeText("Fall back")
step(2)
assert(cursor==#"Fall back","Missing caret reading must fall back to end of line")
editor.SetCursorPosition,editor.SetFocus=nil,nil
savedCount(2)
assert(find(H.lines[20][3]) and #ui.sends==0)
-- Entered text and the response to it are session-only.
F:Home()
reload(F)
F:Thread("partner",6)
savedCount(2)
assert(not find("A mirror check, please?") and not find(H.lines[20][3]))
local stale=typeText("Old edit callback"):GetScript("OnEnterPressed")
F:Home()
stale(editor)
step(2)
savedCount(2)
F:Thread("partner",6)
local function spam(txt)
    typeText(txt)
    tap("Send")
    step(2)
    assert(not find(txt))
end
spam("/invite Someone")
spam("|Tbad|t")
savedCount(2)
typeText("")
-- All 72 authored prompts are reachable. The keyboard route can use the
-- same visible controls, and the player can leave before a reply arrives.
for i,r in ipairs(H.lines) do
    tap("+")
    for _=1,math.floor((i-1)/9) do tap("Next") end
    tap(r[1])
    local away=i==9
    if away then F:Home() end
    step(2)
    if away then
        assert(F:Unread("partner6")==1)
        F:Follow(F.notes[#F.notes])
        assert(F.thread=="partner" and F:Unread("partner6")==0)
    end
    local t=archive()
    assert(t[#t-1].mine and t[#t-1].key==i and not t[#t].mine and t[#t].key==i,i)
    assert(find(r[1]) and find(r[3]))
    if i==11 then shot("evening") end
end
savedCount(20)
assert(F.messageScroll.max>700 and F.messageScroll.position==F.messageScroll.max)
local pane=F.messageScroll
local bottom=pane.max
local inputY=F.partnerEdit.point[5]
pane:move(0,true)
assert(pane.position==0 and F.partnerEdit.point[5]==inputY)
pane:move(103,true)
assert(pane.position==103 and F.partnerEdit.point[5]==inputY)
pane:move(bottom,true)
assert(pane.position==bottom)
F:Home()
pane:move(0,true)
assert(pane.position==bottom,"Stale callbacks must not move a recycled frame")
reload(F)
savedCount(20)
F:Thread("partner",6)
assert(find(H.lines[72][3]) and not find(H.lines[62][3]))
F.db.theme="Dark"
F:Refresh()
shot("midnight")
-- Both native clipping and the hide-outside-bounds fallback must let a
-- keyboard reach every single bubble, including the oldest message.
for _,clipped in ipairs({false,true}) do
    F.pool.Frame[1].SetClipsChildren=clipped and function(_,on) assert(on) end or nil
    F:Refresh()
    for _,direction in ipairs({"NEXT","PREV"}) do
        local found,seen=0,{}
        for _=1,2*F.pool.Button.used do
            F:Key(direction)
            local b=F.pool.Button[F.current]
            if b and b.messageReveal and not b.messagePhoto and not seen[b] then
                assert(b:IsVisible() and b.messageY>=F.messageScroll.position)
                assert(b.messageY+b.messageH<=F.messageScroll.position+F.messageScroll.height)
                seen[b]=true
                found=found+1
            end
        end
        assert(found==20,"Inaccessible messages in "..direction..": "..found)
    end
end
F.pool.Frame[1].SetClipsChildren=nil
F:Refresh()
-- A portrait change before a pending answer cancels the answer.
tap("+")
tap(H.lines[2][1])
tap("Portrait")
tap("Mira")
tap("Choose Mira")
step(3)
assert(F.bar.title:GetText()=="Mira" and F:Unread()==0 and not find(H.lines[2][3]))
assert(not F.db.partner.turns[2])
-- Delete while typing. The deferred answer must stay deleted after reload.
tap("+")
tap(H.lines[3][1])
tap("Settings")
tap("Clear partner history")
tap("Delete partner texts")
step(3)
assert(not next(F.db.partner.turns) and #F:Previews()==0)
reload(F)
assert(not next(F.db.partner.turns) and not next(F.db.partner.history))
assert(#ui.sends==0)
print("PASS 72 partner conversations, portraits, attachments, typing, scroll, drafts, reload, clear and transport isolation")
