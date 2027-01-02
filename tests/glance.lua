-- Delivery, glance, read and dismiss are separate operations. No saved player data.
local ui=dofile("tests/alpha/wow.lua")
local now=1800000000
function GetServerTime() return now end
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
step(3)
assert(P.whatsNew:IsVisible() and #F.notes==0)
ui.press(P.whatsNew.done)
step(2)
local function first() return F.homeData.rows[1] end
local function under() return first().under end
local function count(n)
    assert(F:Unread()==n)
    local badge,label=F.noticeRow.dot,F.noticeRow.number
    assert(badge:IsShown()==(n>0) and label:IsShown()==(n>0))
    if n>0 then assert(tonumber(label:GetText())==n) end
    if F.mode=="awake" then
        assert(F.desktopBadge.disc:IsVisible()==(n>0))
        if n>0 then assert(tonumber(F.desktopBadge.number:GetText())==n) end
    end
end
assert(F.homeData and F.statusTime:IsVisible())
assert(first().note and first().note.guide.tip=="hello")
local hello=first().note
assert(first().dot:IsVisible() and #F.homeData.rows==1 and first().open:GetParent()==F.noticeLayer)
assert(not under() and not first().stack[1]:IsVisible())
assert(F.desktopBadge.layer:GetFrameLevel()>F.body:GetFrameLevel()+1)
assert(F.desktopBadge.disc:GetParent()==F.desktopBadge.layer and not F.desktopBadge.layer.mouse)
count(1)
-- The whole red badge, including its top edge, is inside the Messages hit area.
local disc=F.desktopBadge.disc
local covered=false
for i=1,F.pool.Button.used do
    local b=F.pool.Button[i]
    local x,y=disc.point[4]-b.point[4],b.point[5]-disc.point[5]
    if b:IsVisible() and b.parent==F.body and x>=0 and y>=0 and x+disc.width<=b.width and y+disc.height<=b.height then
        covered=true
    end
end
assert(covered)
shot("hello")
F:Dock()
count(1)
assert(not disc:IsVisible() and first().open:IsVisible())
shot("dock")
ui.press(first().open)
assert(F.app=="messages" and F:Unread()==0)
F:Home()
step(.5)
count(0)
assert(not first().note and not hello.unread and not F.noticeLayer:IsVisible())
shot("read")
F:Team("Captain","Cover the tunnel. I brought snacks.")
assert(F.arrival and first().dot:IsVisible() and not under())
assert(not first().stack[1]:IsVisible() and not first().stack[2]:IsVisible() and #F.homeData.rows==1)
count(1)
step(2)
assert(not F.arrival)
shot("two")
F:Open("launchers")
count(1)
F:Home()
F:Dock()
F:Team("Scout","The flag just passed the river.")
count(2)
assert(F.arrival and first().light:IsVisible())
assert(first().stack[1]:IsVisible() and first().stack[2]:IsVisible() and under().unread)
step(2)
assert(not F.arrival and not first().light:IsShown())
shot("compact")
ui.press(first().open)
assert(F.thread=="team")
F:Home()
count(0)
assert(not first().note and not under() and not first().open:IsVisible())
F:Team("Scout","Dismiss this preview.")
first().open.swipe(-75,0)
assert(not first().note and not under() and F:Unread()==0)
P.db.reduce=true
F:Team("Rook","INC Blacksmith. Three at the bridge!")
count(1)
assert(not F.arrival and not first().light:IsShown())
P.mapCode="AB"
P.matchKills=9999
F:UpdateHome()
assert(F.homeData.count:GetText()=="9999" and F.homeData.count.fs==48)
P.matchKills=0
F:UpdateHome()
assert(F.homeData.count:GetText()=="0" and F.homeData.count.fs==65)
P.matchKills=14
for _,n in ipairs({1,5,10,0}) do
    F.life=n
    F:UpdateHome()
    local t=F.homeData
    assert(t.emblem:IsVisible() and t.fire[1]:IsShown()==(n>=5) and t.count:GetText()=="14")
    assert(t.rail:IsShown()==(n>0) and t.rail:GetWidth()==math.max(1,324*math.min(1,n/5)))
    assert(t.energy==(n==10 and 10 or n==5 and 1 or 0) and not F.flame)
    if n==10 then shot("heat") end
end
P.db.reduce=false
F.life=10
F:UpdateHome()
step(.3)
assert(F.flame and F.homeData.sparks[20]:IsVisible())
shot("sparks")
F.life=0
F:UpdateHome()
step(.5)
assert(not F.flame and not F.homeData.sparks[1]:IsShown())
assert(#ui.sends==0)
print("PASS Home, compact, launchers, read, swipe, still and live K.O. meter")
