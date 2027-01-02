-- A female gnome picks Mira. A friendly male gnome must never become a fan.
-- Use a fresh manifest and synthetic character data on every login.
local function last(rows) return rows[#rows] end
local function login(saved,k)
    local g=setmetatable({},{__index=_G})
    g._G=g
    local function load(path,...) return setfenv(assert(loadfile(path)),g)(...) end
    local ui=load("tests/alpha/wow.lua")
    g.PingfistDB=saved or {phone={startup=false}}
    local me="Player-1-ABCD"
    local card={guid=me,faction=1,killingBlows=k or 0,deaths=0}
    local phase=k and 3 or 0
    g.live=k~=nil
    function g.GetServerTime() return 1800000000+(k or 0)*100+math.floor(g.GetTime()) end
    function g.UnitGUID(unit) return unit=="player" and me or "Player-1-DCBA" end
    function g.UnitRace() return "Gnome","Gnome" end
    function g.UnitSex(unit) return unit=="player" and 3 or 2 end
    function g.UnitIsFriend() return true end
    function g.UnitIsUnit(a,b) return a==b end
    function g.GetNumGroupMembers() return 1 end
    function g.GetBattlefieldArenaFaction() return 1 end
    g.C_PvP={
        GetActiveMatchState=function() return phase end,
        GetActiveMatchDuration=function() return 120 end,
        GetScoreInfoByPlayerGuid=function(id) if id==me then return card end end,
    }
    g.C_ChatInfo={SendAddonMessage=g.SendChatMessage,SendChatMessage=g.SendChatMessage}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
        if file then load("iPeel/"..file,"iPeel",g.P) end
    end
    g.fire("PLAYER_LOGIN")
    g.fire("PLAYER_ENTERING_WORLD")
    g.advance(3)
    if not g.live then ui.press(g.P.whatsNew.done) end
    local F=g.P.Phone
    g.F,g.ui=F,ui
    function g.tap(text)
        for i=1,F.pool.Button.used do
            local b=F.pool.Button[i]
            if b.caption:GetText()==text then return ui.press(b) end
        end
        error("Missing control "..text)
    end
    function g.enter()
        g.live,phase=true,2
        card.killingBlows,card.deaths=0,0
        g.fire("PLAYER_ENTERING_WORLD")
        phase=3
        g.fire("PVP_MATCH_ACTIVE")
    end
    function g.score(n)
        local preview,unread=last(F:Previews()),F:Unread()
        local count=#F.db.inbox.cheers
        card.killingBlows=n
        g.fire("UPDATE_BATTLEFIELD_SCORE")
        g.advance(1.1)
        assert(#ui.sends==0)
        assert(last(F:Previews())==preview and F:Unread()==unread,"A KO created an alert")
        assert(#F.db.inbox.cheers==count and F:Unread("cheer")==0,"Unexpected Fan club text")
        return last(F.db.partner.milestones)
    end
    function g.leave(complete)
        if complete then
            phase=5
            g.fire("PVP_MATCH_COMPLETE",1,120)
        end
        g.fire("PLAYER_LEAVING_WORLD")
        g.live,phase=false,0
        g.fire("PLAYER_ENTERING_WORLD")
        assert(#ui.sends==0)
    end
    return g
end
local function mira(g,n)
    local F=g.F
    local r=assert(g.score(n),"Missing milestone at "..n)
    assert(r.id==2 and not r.avatar and r.voice==2 and r.total==n and r.photo>=12 and r.photo<=16)
    F:Thread("partner",r.id,r)
    assert(F.thread=="partner" and F.bar.title:GetText()=="Mira" and F:Unread("partner2")==0)
    local reward=F.heart.reward(r)
    local found
    for i=1,F.pool.Text.used do
        local text=F.pool.Text[i]
        if text:IsVisible() and text:GetText()==reward then found=true end
    end
    assert(found and reward:find(tostring(n),1,true))
    local portrait=F.pool.Image[F.pool.Image.used]
    assert(portrait.file==g.P.media.."Album\\romance.blp" and portrait:IsVisible())
    local tc=portrait.tc
    assert(tc[1]>.25 and tc[2]<.5 and tc[3]>0 and tc[4]<.25)
    local pic
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.messagePhoto and b:IsVisible() then pic=b end
    end
    g.ui.press(assert(pic))
    assert(F.app=="attachment" and F.bar.title:GetText()=="Mira")
    assert(F.pool.Image[1].file==g.P.media..("Album\\mira-%02d.blp"):format(r.photo))
    F:Home()
    return r
end

local a=login()
a.F:Home()
a.advance(2)
local first=last(a.F:Previews())
assert(first.row.tip=="hello" and first.row.id==7)
a.F:Follow(first)
a.tap("Pick a portrait")
a.ui.press(a.F.pool.Button[2])
a.tap("Choose Mira")
local p=a.F.db.partner
assert(p.race==1 and p.gender==2 and last(p.guide.rows).id==2)
a.F:Home()
a.enter()
assert(not a.score(4) and #a.F.db.inbox.cheers==0)
a.fire("PLAYER_DEAD")
a.fire("PLAYER_ALIVE")
local five=mira(a,5)
assert(#p.milestones==1 and #a.F.db.inbox.cheers==0)
a.score(5)
a.score(9)
assert(#p.milestones==1)

local b=login({phone={startup=false,partner={race=5,gender=1,voice=2}}})
b.enter()
local other=assert(b.score(5))
assert(other.id==9 and other.voice==2 and other.total==5)
b.F:Thread("partner",other.id,other)
assert(b.F.bar.title:GetText()=="Drog")
local box=b.F.partnerEdit
box:SetFocus()
box:SetText("Still typing")
box:run("OnTextChanged",true)
box.GetCursorPosition=function() return 5 end
b.score(10)
assert(b.F.partnerEdit:HasFocus() and b.F.partnerEdit:GetText()=="Still typing" and b.F.partnerEdit.position==5)
b.leave(false)
assert(#b.F.db.partner.history==0 and #b.F.db.partner.milestones==2)

a=login(a.P.db,9)
p=a.F.db.partner
assert(a.P.matchKills==9 and #p.milestones==1 and p.milestones[1].photo==five.photo)
assert(a.F:Unread("partner2")==0 and p.race==1 and p.gender==2)
local seen={[five.photo]=true}
for _,n in ipairs({10,15,20,25}) do
    local r=mira(a,n)
    assert(not seen[r.photo] and #p.milestones==n/5)
    seen[r.photo]=true
end
a.leave(true)
assert(#p.history==1 and p.history[1].id==2 and p.history[1].k==25)
a.F:Open("album")
assert(a.F.pool.Image.used==6)
for i=1,6 do assert(a.F.pool.Image[i].file:find("Album\\mira-",1,true)) end
a.F.letters.choose(9)
a.F:Thread("partner")
assert(a.F.bar.title:GetText()=="Drog")
a.F:Home()
a.enter()
assert(a.score(5).id==9)
assert(p.milestones[5].id==2 and p.milestones[6].id==9 and p.history[1].id==2)
a.leave(false)
a.F:Open("eraseCheers")
a.tap("Delete cheers")
assert(#p.milestones==0 and #p.history==1 and p.race==5 and p.gender==1)

-- Read only the missing part of a partial setting. A fixed portrait needs neither API.
for _,setting in ipairs({{race=1,title="Alden"}, {gender=2,title="Tilly"}, {race=1,gender=2,title="Mira"}}) do
    local g=login({phone={startup=false,partner=setting}})
    g.enter()
    if setting.race then g.UnitRace=nil end
    if setting.gender then g.UnitSex=nil end
    local r=assert(g.score(5))
    g.F:Thread("partner",r.id,r)
    assert(g.F.bar.title:GetText()==setting.title)
    g.leave(false)
end

-- Missing, invalid and muted partner settings never fall back to fans.
for _,profile in ipairs({{}, {race=false,gender=88}, {race=1,gender=2,enabled=false}}) do
    local g=login({phone={startup=false,partner=profile}})
    g.enter()
    assert(not g.score(5) and #g.F.db.partner.milestones==0 and #g.F.db.inbox.cheers==0)
    g.leave(false)
end
local c=login({phone={startup=false,partner={race=1,gender=2,milestones={
    {id=2,ended=1,total=4,photo=12,voice=2}, {id=2,ended=1,total=5,photo=17,voice=2},
    {id=99,ended=1,total=5,photo=12,voice=2}, {id=2,ended=1,total=5,photo=12,voice=2},
}},inbox={cheers={{avatar=7,id=7,at=1,line=1,total=5,photo=12}}},cheers=false}})
assert(#c.F.db.partner.milestones==1 and c.F.db.inbox.cheers[1].avatar==7)
c.enter()
c.score(5)
assert(#c.F.db.partner.milestones==1 and #c.F.db.inbox.cheers==1)
c.F.db.cheers=true
c.score(110)
assert(#c.F.db.partner.milestones==20 and last(c.F.db.partner.milestones).total==110)
c.F:Open("confirmClear")
c.tap("Delete partner texts")
assert(#c.F.db.partner.milestones==0 and #c.F.db.inbox.cheers==1)
local saved=c.F.db.inbox.cheers[1]
assert(saved.avatar==7 and saved.total==5 and saved.photo==12 and saved.line==1)
print("PASS chosen partner, milestones, portrait, photos, reload, retention and independent characters")
