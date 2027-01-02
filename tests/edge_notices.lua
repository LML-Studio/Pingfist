-- Synthetic conversations, no real characters or network traffic.
local ui=dofile("tests/alpha/wow.lua")
PingfistDB={phone={startup=false,partner={race=3,gender=2,guide={state="done",rows={}}}}}
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function UnitRace() return "Night Elf","NightElf" end
function UnitSex() return 2 end
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:match("^(%w+%.lua)")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(2)
local F=P.Phone
local layer=assert(F.noticeLayer)
local function check(n)
    local r=assert(F.noticeRow)
    assert(F:Unread()==n and layer==F.noticeLayer and layer.parent==F.root and not layer.mouse)
    assert(layer:GetEffectiveScale()==F.root:GetEffectiveScale())
    assert(layer.point[4]*2+layer.width==F.root.width and layer.point[5]-layer.height==8)
    assert(layer.point[5]<=86 and layer.width<=360)
    assert(layer:IsVisible()==(n>0) and r.dot:IsVisible()==(n>0) and r.number:IsVisible()==(n>0))
    assert(r.open:IsVisible()==(n>0) and r.close:IsVisible()==(n>0))
    assert(r.open.parent==layer and r.close.parent==layer and r.panel.parent==layer)
    assert(r.open.point[4]+r.open.width==r.close.point[4] and r.open.width+r.close.width==r.panel.width)
    assert(r.number.point[4]+r.number.width<=r.title.point[4])
    assert(r.title.point[4]+r.title.width<=r.time.point[4] and r.time.point[4]+r.time.width<r.close.point[4])
    assert(r.text.point[4]+r.text.width<r.close.point[4])
    assert(r.stack[1]:IsVisible()==(n>1) and r.stack[2]:IsVisible()==(n>1))
    if n>0 then assert(tonumber(r.number:GetText())==n and r.note.unread) end
    return r
end
local function focus(b)
    for _=1,F.pool.Button.used do
        F:Key("NEXT")
        if F.pool.Button[F.current]==b then
            assert(F.focusRing:IsVisible() and F.focusRing.point[2]==b)
            return
        end
    end
    error("Missing keyboard route")
end
local function release(b)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
end
check(0)
F:Team("Scout","Watch the river.")
local r=check(1)
local first=r.note
r.open:run("OnMouseDown","LeftButton")
F:Team("Captain","Hold the bridge.")
release(r.open)
assert(F.app=="home" and check(2).under==first)
focus(r.close)
F:Team("Scout","East road.")
F:Key("USE")
assert(not F.current and check(3).note.text=="East road.")
ui.press(r.close,"RightButton")
assert(check(3).note.text=="East road.")
ui.cursor(45,44)
r.open:run("OnMouseDown","LeftButton")
ui.cursor(162,44)
release(r.open)
assert(check(3).note.text=="Hold the bridge.")
ui.press(r.close)
assert(check(2).note.text=="East road." and r.under==first)
F:Open("launchers")
r=check(2)
F:Team("Scout","No duplicate toast.")
assert(not F.toast:IsVisible() and check(3).note.text=="No duplicate toast.")
focus(r.open)
F:Key("USE")
assert(F.app=="messages" and F.thread=="team" and not layer:IsVisible() and not F.noticeRow)
F:Home()
check(0)
F:Team("Scout","Case geometry.")
local old=check(1).open
old:run("OnMouseDown","LeftButton")
F:Dock()
release(old)
assert(F.mode=="dock" and F.app=="home")
for _,size in ipairs({.55,.714,1.1}) do
    F.db.scale,F.db.dockScale=size,size
    F.db.x,F.db.y,F.db.dockX,F.db.dockY=.49,.49,-.49,.95
    F:Home()
    check(1)
    assert((F.rest[3]+410+layer.point[5])*F.root:GetScale()<=UIParent:GetHeight()/2)
    F:Dock()
    check(1)
    assert((F.rest[3]+400+layer.point[5])*F.root:GetScale()<=UIParent:GetHeight())
end
local previous=F.thread
F.fieldDeck={IsShown=function() return false end}
combat=true
ui.press(check(1).open)
assert(F.thread==previous and F.mode=="dock" and check(1).note.text=="Case geometry.")
combat,F.fieldDeck=false,nil
ui.press(check(1).open)
assert(F.app=="messages" and not layer:IsVisible())
F:Home()
check(0)
P.db.reduce=true
for i=1,12 do F:Team("Scout","Unread "..i) end
assert(check(12).note.text=="Unread 12" and not F.arrival)
local total=#ui.frames
for i=1,20 do F:UpdateHome(true) end
assert(check(12).note.text=="Unread 12" and #ui.frames==total)
F:Open("clock")
F:Team("Scout","Open this toast.")
assert(not layer:IsVisible() and F.toast:IsVisible())
ui.press(F.toast)
assert(F.app=="messages" and F.thread=="team")
F:Home()
check(0)
local match=F:Notify("match","You matched!","Open Match.","match",true)
assert(layer:IsVisible() and F.noticeRow.note==match and not F.noticeRow.dot:IsVisible())
F:Team("Scout","A text takes priority.")
assert(check(1).note~=match)
ui.press(F.noticeRow.close)
assert(F.noticeRow.note==match and F:Unread()==0)
ui.press(F.noticeRow.open)
assert(F.app=="match" and not layer:IsVisible() and not match.unread)
F:Home()
check(0)
local name,body=string.rep("É",52),string.rep("界",72)
F:Team(name,body)
r=check(1)
assert(r.note.text==body and r.note.row.text==body and r.note.title==name)
for label,full in pairs({[r.title]=name,[r.text]=body}) do
    local prefix=assert(label:GetText():match("^(.*)…$"))
    assert(#prefix>0 and label.fs>=14 and full:sub(1,#prefix)==prefix)
    assert(prefix==name:sub(1,#prefix) and #prefix%2==0 or prefix==body:sub(1,#prefix) and #prefix%3==0)
end
ui.press(r.close)
check(0)
F:Team("Scout","Power test.")
F:Off()
assert(not layer:IsVisible() and not F.noticeRow)
P.db.reduce=false
F:Boot()
assert(F.cover:IsVisible() and not layer:IsVisible())
F:Home()
assert(check(1).note.text=="Power test.")
assert(#ui.sends==0)
print("PASS external notices, counts, targeting, focus, stale gestures, secure dock guard, scale and power")
