-- Private fiction, tested with the normal manifest. No live contact, automatic
-- group invitation or external photo is needed for these conversations.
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
local function latest()
    local rows=F.db.partner.guide.rows
    return rows[#rows]
end
local function follow()
    local n=assert(F.notes[#F.notes])
    assert(n.guide and n.app=="messages")
    F:Follow(n)
    assert(F.app=="messages" and F.thread=="partner")
end
-- Every persona keeps full coverage of the old score bands and 60 cheers.
local seen={}
for voice=1,2 do
    local v=C.voices[voice]
    assert(#v.cheers==#P.cheers and #v.cheers==60)
    for i=1,#v.cheers do
        assert(not seen[v.cheers[i]],v.cheers[i])
        seen[v.cheers[i]]=true
    end
    for tier=1,4 do
        assert(#v.results[tier]==20)
        for i=1,20 do
            local line=v.results[tier][i]
            assert(not seen[line] and line:find("{score}",1,true) and #line<138,line)
            seen[line]=true
        end
    end
end
-- No unsolicited navigation. A welcome only on the first unlocked Home.
assert(#F.notes==0)
combat=true
step(3)
assert(#F.notes==0)
combat=false
F:Dock()
step(2)
assert(#F.notes==0)
F:Home()
step(2)
ui.press(P.whatsNew.done)
assert(F.app=="home" and #F.notes==1 and latest().tip=="hello" and latest().id==6 and latest().voice==2)
assert(F:Unread()==1 and F:Previews()[1].guide==latest())
shot("hello")
local oldHello=F.notes[1]
local before=#ui.audio
-- The previous build had a waiting card but no read flag.
latest().unread=nil
reload(F)
step(4)
assert(#F.notes==1 and F.notes[1].guide==latest() and latest().unread and #ui.audio==before)
F:Follow(oldHello)
assert(F.app=="home" and F:Unread()==1)
follow()
assert(F:Unread()==0 and not latest().unread and #F:Previews()==1)
F:Home()
reload(F)
step(5)
assert(#F.notes==0 and not F:Previews()[1].unread and #ui.audio==before)
F:Follow(F:Previews()[1])
assert(key("Pick a portrait") and not key("Send"))
shot("invitation")
ui.press(F.pool.Button[2])
assert(key("Done") and F.app=="messages")
tap("Done")
ui.press(F.pool.Button[1])
assert(F.app=="senderPhoto")
F:Back()
assert(F.thread=="partner")
tap("Pick a portrait")
tap("Drog")
shot("selector")
for _,name in ipairs({"Alden","Mira","Bram","Hildi","Thalen","Selene","Dex","Tilly",
    "Drog","Kora","Silas","Vera","Hanu","Muna","Zalo","Zina"}) do
    tap(name)
    assert(key("Choose "..name) and not F.db.partner.race and not F.db.partner.gender)
end
tap("Drog")
assert(key("Choose Drog") and not F.db.partner.race)
F:Back()
tap("Pick a portrait")
tap("Drog")
tap("Choose Drog")
local p=F.db.partner
assert(p.race==5 and p.gender==1 and p.enabled and latest().id==9 and latest().voice==1)
assert(#p.history==0 and #p.guide.rows==1 and latest().tip=="welcome")
assert(#F:Previews()==1 and F:Previews()[1].guide==latest() and not F:Previews()[1].unread)
shot("welcome")
F:Home()
step(179)
assert(#F.notes==0)
F:Off()
step(3)
assert(#F.notes==0)
reload(F)
F:Home()
step(2)
assert(#F.notes==1 and latest().tip=="match" and F.app=="home" and not F.social.visible)
-- Two Home rows with the same sender must open their own cards.
ticket=1
fire("UPDATE_BATTLEFIELD_STATUS")
step(1)
step(31)
assert(#F.notes==2 and latest().tip=="queue")
reload(F)
F:Home()
local cards=F:Previews()
assert(F:Unread()==2 and cards[1].guide.tip=="match" and cards[2].guide.tip=="queue")
assert(#F.homeData.rows==1 and F.homeData.rows[1].note==cards[2])
F.homeData.rows[1].open.swipe(80,0)
assert(F.homeData.rows[1].note==cards[1] and F:Unread()==2)
ui.press(F.homeData.rows[1].open)
assert(key("Explore Match") and key("See PvP Stats") and F.messageScroll.position<F.messageScroll.max and #F.notes==1)
assert(not cards[1].unread and cards[2].unread and F:Unread()==1)
shot("matchtip")
tap("Explore Match")
assert(F.app=="match" and not F.social.visible)
F:Home()
ui.press(F.homeData.rows[1].open)
assert(key("See PvP Stats") and F.messageScroll.position==F.messageScroll.max and #F.notes==0)
assert(not cards[2].unread and F:Previews()[2]==cards[2])
F:Home()
F:Follow(cards[1])
assert(key("Explore Match") and F:Unread()==0)
F:Home()
ticket=nil
fire("UPDATE_BATTLEFIELD_STATUS")
step(1)
step(1000)
assert(#F.notes==0)
-- The invitation to look at Stats is optional, once for a continuous
-- queue. Paused tickets and live battlegrounds are ineligible.
local function queued(value)
    ticket=value
    fire("UPDATE_BATTLEFIELD_STATUS")
end
queued(1)
assert(not P.lobby:IsShown(),"Automatic tablet while using the phone")
step(1)
step(9)
assert(latest().tip=="queue" and #F.notes==1 and F.app=="home")
reload(F)
step(950)
step(9)
assert(#F.notes==1)
follow()
shot("queuetip")
tap("See PvP Stats")
assert(F.app=="stats" and not P.lobby:IsShown())
F:Home()
queued(nil)
step(1)
step(8)
queued(1)
step(1)
step(9)
assert(#F.notes==1)
follow()
queued(nil)
step(1)
step(8)
queued(1)
step(1)
step(9)
assert(#F.notes==0,"Rate limit did not survive queue churn")
queued(nil)
-- Voice override is independent of the portrait. Past entries never change.
F:Open("partner")
tap("Personality")
assert(C.voice(9)==1)
tap("Personality")
assert(C.voice(9)==2)
shot("personalities")
local old=latest()
-- A legacy fan keeps the recorded voice even after the player changes it.
local archived={avatar=3,voice=2,line=6,at=now-1}
F.db.inbox.cheers[1]=archived
local signals=F:Unread()
F:Credit(1,false,1)
assert(#F.db.inbox.cheers==1 and F.db.inbox.cheers[1]==archived and F:Unread()==signals)
assert(C.cheer(archived)==C.voices[2].cheers[6])
P.db.ledger=P.db.ledger or {}
P.db.ledger.rows={}
for i,k in ipairs({0,1,4,5,9,10,11}) do
    local r={k=k,code="AB",ended=now+i}
    P.db.ledger.rows[i]=r
    F:FinalScore(r)
    F:Deliver()
    local row=F.db.partner.history[i]
    assert(row.id==9 and row.voice==2 and row.k==k)
    assert(row.photo>=9 and k>=10 or row.photo<9 and k<10)
end
assert(old.voice==1)
F:Thread("partner",9)
shot("albumletters")
F:Open("partner")
tap("Personality")
assert(C.voice(9)==1)
reload(F)
assert(F.db.partner.history[7].voice==2 and F.db.inbox.cheers[1].voice==2 and latest().voice==1)
assert(C.cheer(F.db.inbox.cheers[1])==C.voices[2].cheers[6])
F:Home()
F.notes={}
F.db.partner={enabled=false}
reload(F)
step(40)
assert(not F.db.partner.enabled and #F.notes==0)
F.db.partner={gender=1,race=6}
reload(F)
step(10)
assert(F.db.partner.race==6 and #F.notes==0)
F.db.partner={guide={state="new",rows={{id=0,tip="queue",ended=1,line=7,voice=1}}}}
reload(F)
step(2)
assert(#F.notes==1 and #F.db.partner.guide.rows==1)
follow()
tap("Skip partner texts")
assert(not F.db.partner.enabled and not latest() and not F.thread)
assert(#F:Previews()==0 and F:Unread()==0)
reload(F)
F:Home()
step(200)
assert(#F.notes==0)
F.db.theme="Light"
F:Thread("partner")
assert(not key("Choose a portrait") and not key("Pick a portrait"))
assert(not F.db.partner.enabled)
F:Open("partner")
tap("Pick a portrait and enable texts")
tap("Selene")
assert(not key("Choose Selene") and not F.db.partner.enabled)
tap("Enable texts with Selene")
shot("light")
F:Open("partner")
tap("Partner texts")
tap("View thread")
assert(not F.db.partner.enabled and not key("Pick a different portrait") and not key("Pick a portrait"))
tap("Settings")
tap("Partner texts")
assert(F.db.partner.enabled)
tap("Match & queue tips")
F:Home()
queued(1)
step(1200)
step(5)
assert(#F.notes==0 and F.app=="home" and not F.db.partner.guide.tips)
assert(#ui.sends==0 and not F.social.visible)
F.db.theme="Dark"
queued(nil)
live=true
P.mapCode="AB"
F:NewField("AB")
F:Thread("team")
F:Team("Milo","Can someone watch Farm?",false)
F:Team("You","On my way.",true)
F:Team("Nell","Three crossing the bridge!",false)
F:Team("You","Three at Blacksmith. Need a hand!",true)
F.toast:Hide()
shot("crew")
F:Open("messages")
shot("recent")
print("PASS 16 partner choices, welcome, consent, voice, delayed Match, queue reminder and private history")
