-- Lua 5.1, synthetic Forever events only. No client, network or character files.
local me,enemy="Player-7-AA","Player-8-BB"
local secret,blocked={},{}
local maps={WSG=489,AB=529,DS=2997,AV=30}
local function login(initial)
    local g=setmetatable({},{__index=_G})
    g._G=g
    local function load(path,...) return setfenv(assert(loadfile(path)),g)(...) end
    local ui=load("tests/alpha/wow.lua")
    local api=getmetatable(g.UIParent).__index
    if measure then
        function api:GetUnboundedStringWidth() return measure(self) end
        function api:GetStringHeight() return measureHeight(self) end
        function api:SetJustifyV(v) self.valign=v end
    end
    local date=g.date
    function g.date(fmt,t) if fmt=="%H:%M" then return "14:08" end return date(fmt,t) end
    g.PingfistDB={reduce=true,phone={startup=false,partner={guide={state="done",tips=false}},
        inbox={cheers={{avatar=3,line=2,at=100}},fanArchive={[3]={{avatar=3,line=1,at=95}}}}}}
    g.phase,g.live,g.map,g.target=initial and 3 or 0,initial~=nil,"WSG",enemy
    g.card={guid=me,faction=1,killingBlows=initial,deaths=0}
    g.class,g.level,g.hostile="PALADIN",60,true
    g.enemyRow={guid=enemy,faction=0,classToken="PALADIN",honorLevel=53}
    function g.issecretvalue(v) return rawequal(v,secret) end
    function g.canaccessvalue(v) return not rawequal(v,blocked) end
    function g.canaccesstable(t) return not rawequal(t,g.privateRow) end
    function g.GetServerTime() return 1810000000+math.floor(g.GetTime()) end
    function g.GetBattlefieldArenaFaction() return g.horde and 0 or 1 end
    function g.UnitGUID(u)
        if u=="player" then return me end
        if u=="target" then return g.target end
    end
    function g.UnitClass(u)
        if u=="player" then return "Priest",g.ownClass or "PRIEST" end
        return "Translated",g.class
    end
    function g.UnitLevel(u)
        if u=="player" then return g.ownLevel or 57 end
        if g.changed then g.target="Player-8-CC" end
        return g.level
    end
    function g.UnitIsEnemy(_,u) return g.hostile end
    function g.UnitIsDeadOrGhost() return false end
    function g.UnitRace() return "Gnome","Gnome" end
    function g.UnitSex() return 3 end
    function g.GetInstanceInfo()
        return g.P.mapNames[g.map],"pvp",nil,nil,nil,nil,nil,g.mapID or maps[g.map]
    end
    function g.GetCategoryNumAchievements(id) return id==137 and 1 or 0 end
    function g.GetStatistic(id,index) if id==137 then return g.stat,false,1497 end end
    g.start=g.GetServerTime()-120
    g.C_PvP={
        GetActiveMatchState=function() return g.phase end,
        GetActiveMatchDuration=function() return g.GetServerTime()-g.start end,
        GetScoreInfoByPlayerGuid=function(id) if id==me then return g.card end return g.enemyRow end,
    }
    local function trap() ui.sends[#ui.sends+1]="blocked" end
    g.C_ChatInfo={SendChatMessage=trap,SendAddonMessage=trap,SendAddonMessageLogged=trap}
    g.SendChatMessage,g.SendAddonMessage,g.BNSendWhisper,g.InviteUnit=trap,trap,trap,trap
    g.C_PartyInfo={InviteUnit=trap}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
        if file=="LocalMusic.lua" then g.P.localMusic={}
        elseif file=="LocalPhotos.lua" then g.P.LocalPhotos={}
        elseif file then load("iPeel/"..file,"iPeel",g.P) end
    end
    g.fire("PLAYER_LOGIN")
    g.fire("PLAYER_ENTERING_WORLD")
    g.advance(3)
    local F=g.P.Phone
    g.F,g.ui=F,ui
    assert(F.active and F.apps.radio)
    function g.enter(code)
        g.map,g.live,g.phase=code,true,2
        g.card.killingBlows,g.card.faction=0,g.GetBattlefieldArenaFaction()
        g.fire("PLAYER_ENTERING_WORLD")
        g.phase,g.start=3,g.GetServerTime()
        g.fire("PVP_MATCH_ACTIVE")
        g.advance(2)
        assert(g.P.mapCode==code)
    end
    function g.score(n)
        g.card.killingBlows=n
        g.fire("UPDATE_BATTLEFIELD_SCORE")
    end
    function g.hit(v)
        g.target=v or enemy
        g.fire("PARTY_KILL",me,g.target)
    end
    function g.find(kind,predicate)
        local pool=F.pool[kind]
        for i=1,pool.used do
            local obj=pool[i]
            if obj:IsVisible() and predicate(obj) then return obj end
        end
    end
    function g.has(value) return g.find("Text",function(o) return o.text==value end) end
    function g.button(value)
        return (assert(g.find("Button",function(o) return o.caption.text==value end),value))
    end
    function g.show(n,total)
        if F.app~="radio" then g.SlashCmdList.IPEEL("radio") end
        g.advance(.32)
        assert(F.app=="radio" and F.bar.title.text=="Guard Radio" and g.has("Police Scanner"))
        assert(n==0 and g.has("STANDBY") or g.has("#"..n.."   14:08"),"Expected report "..n)
        if total then assert(g.has("1 of "..total.."   /   This session")) end
        assert(#ui.sends==0)
    end
    function g.shot(name)
        if dumpPhone then dumpPhone(name,ui.frames,F) end
        if F.app~="radio" then return end
        for _,kind in ipairs({"Button","Image","Text","Box"}) do
            local pool=F.pool[kind]
            for i=1,pool.used do
                local obj=pool[i]
                local x,y=obj.point[4],-obj.point[5]
                if obj.point[1]=="CENTER" then x,y=x-obj.width*.5,y-obj.height*.5 end
                assert(x>=0 and x+obj.width<=376 and y>=0 and y+obj.height<=640,kind)
                if kind=="Button" then assert(obj.width>=44 and obj.height>=44) end
            end
        end
    end
    function g.quiet()
        assert(#F.db.inbox.cheers==1 and F.db.inbox.cheers[1].line==2)
        assert(#F.db.inbox.fanArchive[3]==1 and F.db.inbox.fanArchive[3][1].line==1)
        assert(F:Unread("cheer")==0 and #ui.sends==0 and not F.collectNotes)
        assert(not F.db.radio and not g.P.db.radio)
    end
    return g
end

local a=login()
local F=a.F
a.SlashCmdList.IPEEL("apps")
assert(F.app=="media" and a.has("Guard Radio") and a.has("Daily Crit"))
a.shot("Apps")
local label=a.has("Guard Radio")
a.ui.press(a.find("Button",function(b) return b.point[4]==label.point[4] and b.point[5]==label.point[5]+77 end))
assert(F.app=="radio")
a.show(0)
a.shot("Standby")
F:Back()
assert(F.app=="media")
F:Key("PREV")
assert(F.current==8 and not F.pool.Button[F.current].folderDismiss)
F:Key("USE")
assert(F.app=="radio")
a.hit()
a.show(0)
for i,code in ipairs({"WSG","AB","AV","DS"}) do
    a.horde=i%2==0
    a.enter(code)
    a.show(i-1)
    local before=F:Unread()
    a.fire("PARTY_KILL",enemy,me)
    a.fire("PARTY_KILL",me,me)
    a.fire("PARTY_KILL",me,secret)
    a.fire("PARTY_KILL",blocked,enemy)
    a.fire("PARTY_KILL",me,"Creature-0-1")
    a.hostile=false
    a.hit()
    a.hostile=true
    a.mapID=9999
    a.hit()
    a.mapID=nil
    a.show(i-1)
    a.hit()
    a.hit()
    a.score(1)
    a.score(0)
    a.show(i,i)
    assert(a.has(a.P.mapNames[code]) and a.has("Level 60 Paladin") and a.has("You, Level 57 Priest"))
    assert(a.has("Killing blow  /  Direct") and a.P.matchKills==1 and F.life==1)
    assert(F:Unread()==before)
    a.shot(code)
    a.quiet()
    a.fire("PLAYER_LEAVING_WORLD")
    a.hit("Player-8-CC")
    a.advance(2)
    a.fire("PLAYER_ENTERING_WORLD")
    a.score(1)
    a.show(i,i)
    assert(F.life==1)
end
print("PASS Guard Radio - Apps, slash, four fields, both sides, attribution, duplicates, continuity, archive")

F.db.theme="Light"
F:Refresh()
a.shot("Light")
a.ui.press(a.button("Older"))
assert(a.has("PLAYBACK") and a.has("Alterac Valley"))
a.score(4)
a.show(3)
assert(a.has("5 of 7   /   This session"))
a.shot("Playback")
F:Key("NEXT")
F:Key("NEXT")
F:Key("USE")
a.show(7,7)
assert(a.has("Unidentified") and a.has("Killing blow  /  Scoreboard"))
a.shot("Scoreboard")
a.hit("Player-9-DD")
a.show(7,7)
a.ui.press(a.button("Older"))
a.ui.press(a.button("Older"))
assert(a.has("Unidentified") and a.has("Killing blow  /  Scoreboard"))
a.ui.press(a.button("Newer"))
assert(a.has("#6   14:08"))
a.ui.press(a.button("Latest"))
a.show(7,7)
a.advance(4)
a.score(5)
a.hit("Player-9-EE")
a.show(8,8)
assert(a.has("Level 60 Paladin") and a.has("Killing blow  /  Direct"))
local goBack=a.button("Older")
a.hit("Player-9-FF")
a.ui.press(goBack)
assert(a.has("#7   14:08"))
a.quiet()
print("PASS Guard Radio - pinned playback, late direct detail, batch, controls and keyboard")

local s=login()
s.stat=50
s.enter("WSG")
s.show(0)
s.stat=52
s.advance(1.1)
s.show(2,2)
assert(s.has("Killing blow  /  Statistics"))
s.score(2)
s.hit()
s.hit("Player-8-AC")
s.show(2,2)
s.fire("PLAYER_DEAD")
s.score(3)
s.advance(1.1)
s.show(3,3)
assert(s.F.life==0)
s.fire("PLAYER_ALIVE")
s.phase=5
s.card.killingBlows=4
s.fire("PVP_MATCH_COMPLETE",1,120)
s.score(5)
s.score(5)
s.show(5,5)
assert(s.has("Killing blow  /  Final score"))
local rows=s.P.db.ledger.rows
assert(#rows==1 and rows[1].code=="WSG" and rows[1].k==5 and rows[1].result==1)
s.fire("PLAYER_LEAVING_WORLD")
s.live,s.phase=false,0
s.fire("PLAYER_ENTERING_WORLD")
s.show(5,5)
assert(#s.F.db.partner.history==1 and s.F.db.partner.history[1].k==5)
s.quiet()
print("PASS Guard Radio - statistic, death, final amendment, one ledger row and one exit letter")

local b=login(12)
b.show(0)
b.score(12)
b.show(0)
b.score(13)
b.show(1,1)
b.advance(4)
b.ownClass,b.ownLevel,b.class,b.level=secret,blocked,blocked,secret
b.enemyRow.classToken=secret
b.hit()
b.show(2,2)
assert(b.has("Unidentified") and b.has("You"))
b.target=nil
b.enemyRow.classToken="MAGE"
b.fire("PARTY_KILL",me,"Player-8-CC")
b.show(2,2)
b.enemyRow.guid="Player-8-CC"
b.fire("PARTY_KILL",me,"Player-8-CC")
b.show(3,3)
assert(b.has("Mage") and not b.has("Level 53 Mage"))
b.privateRow=b.enemyRow
b.enemyRow.guid="Player-8-DD"
b.fire("PARTY_KILL",me,"Player-8-DD")
b.show(3,3)
b.changed,b.class,b.level=true,"HUNTER",42
b.hit("Player-8-FF")
b.show(4,4)
assert(b.has("Unidentified"))
b.score(secret)
b.score(blocked)
b.show(4,4)
b.changed,b.level,b.class=false,37,secret
b.hit("Player-8-F1")
b.show(5,5)
assert(b.has("Level 37"))
b.class,b.level="DRUID",-1
b.hit("Player-8-F2")
b.show(6,6)
assert(b.has("Druid") and not b.has("Level -1 Druid"))
b.card.faction=0
b.score(50)
b.show(6,6)
b.quiet()
print("PASS Guard Radio - active login seed, restricted values, row identity, token reuse, no invented levels")

local c=login()
c.enter("AB")
c.F.db.partner.race,c.F.db.partner.gender=1,2
c.F:Open("messages")
c.F:Team("Fixture","Private test",false)
local unread=c.F:Unread()
assert(unread>0)
c.score(15)
c.advance(1.2)
assert(c.F:Unread()==unread and c.F.app=="messages" and #c.F.db.partner.milestones==3)
c.F.db.cheers=false
c.F:Off()
c.score(80)
c.advance(1.2)
assert(c.F.mode=="off" and #c.F.db.partner.milestones==3)
c.show(80,32)
c.quiet()
c.F:Thread("cheer",3)
assert(c.F.app=="messages" and c.F.bar.title.text=="Tarn Brass")
c.F:Switch(false)
c.score(81)
c.F:Switch(true)
c.show(81,32)
c.P.db.reduce=false
c.advance(4)
c.hit()
c.show(82,32)
local driver=c.F.pool.GuardRadio[1]
assert(driver:GetScript("OnUpdate"))
c.advance(2)
assert(driver:GetScript("OnUpdate") and not c.button("Older"):GetScript("OnUpdate"))
c.F:Back()
assert(not driver:GetScript("OnUpdate"))
c.quiet()
print("PASS Guard Radio - no KO alerts, selected photos, original messages, compact, off, animation and 32-case limit")

local d=login()
local D=d.F
local played,stopped,active=0,0
local original=d.PlaySoundFile
function d.PlaySoundFile(asset,bus)
    if not asset:match("Phone\\Static") then return original(asset,bus) end
    assert(bus=="SFX" and d.P.db.sound and D.db.audio~=0)
    assert(D.mode=="awake" and D.app=="radio" and D.body:IsVisible() and not D.cover:IsShown())
    assert(asset==D.path..(D.db.audio==1 and "StaticSoft.ogg" or "Static.ogg"))
    assert(not active or d.GetTime()>=active.deadline)
    played=played+1
    active={id=9000+played,deadline=d.GetTime()+2.2}
    return true,active.id
end
function d.StopSound(id)
    assert(active and id==active.id)
    active=nil
    stopped=stopped+1
end
assert(not D.pool.GuardRadio)
D.db.audio=2
d.P.db.reduce=false
d.show(0)
assert(d.has("Tel'Abim Mobile") and d.has("CH 01") and d.has("Warsong Gulch"))
assert(not d.has("Tel'Abim Mobile  /  Local simulation"))
for _,code in ipairs(d.P.order) do
    assert(not d.find("Image",function(o) return o.file==d.P.media..code..".tga" end))
end
local scanner=D.pool.GuardRadio[1]
local first=D.pool.Image[D.pool.Image.used]
local frameCount=#d.ui.frames
local function shapes()
    local v={}
    for i=D.pool.Image.used-80,D.pool.Image.used do
        local o=D.pool.Image[i]
        v[#v+1]=o.height.."/"..o.alpha
    end
    return table.concat(v,",")
end
local initial=shapes()
d.shot("Scanning")
assert(played==1 and scanner:GetScript("OnUpdate"))
d.advance(.02)
assert(initial==shapes())
d.advance(.1)
assert(initial~=shapes())
d.advance(1.7)
d.shot("Tuned")
assert(d.has("Darkspear Islands"))
for _=1,4 do D:Refresh() end
assert(first==D.pool.Image[D.pool.Image.used] and #d.ui.frames==frameCount)
assert(played==1 and stopped==0)
d.advance(1.5)
assert(played==2)
d.P.db.reduce=true
d.advance(.22)
local held=shapes()
d.advance(.34)
assert(held==shapes() and not scanner:GetScript("OnUpdate"))
d.P.db.reduce=false
d.P.db.sound=false
d.advance(.22)
assert(not active and scanner:GetScript("OnUpdate"))
D.db.audio=0
d.P.db.sound=true
d.advance(4)
assert(played==2)
D.db.audio=1
d.advance(.24)
assert(played==3)
D.cover:Show()
assert(not active and not scanner:GetScript("OnUpdate"))
d.advance(6)
assert(played==3)
D.cover:Hide()
d.advance(.22)
assert(played==4)
D.root:Hide()
assert(not active and not scanner:GetScript("OnUpdate"))
d.advance(4)
assert(played==4)
D.root:Show()
d.advance(.22)
assert(played==5)
d.fire("LOADING_SCREEN_ENABLED")
assert(not active and not scanner:GetScript("OnUpdate"))
d.fire("PLAYER_LEAVING_WORLD")
d.fire("PLAYER_ENTERING_WORLD")
d.advance(5)
assert(played==5)
d.fire("LOADING_SCREEN_DISABLED")
d.advance(.28)
assert(played==6)
d.UIParent:Hide()
d.advance(.24)
assert(not active)
D:Off()
assert(not next(scanner.events))
d.UIParent:Show()
D:Open("radio")
assert(played==7)
for _,route in ipairs({"Back","Home","Dock","Off"}) do
    D[route](D)
    assert(not active and not scanner:GetScript("OnUpdate") and not next(scanner.events))
    local last=played
    d.advance(5)
    assert(played==last)
    D:Open("radio")
    assert(played==last+1)
end
d.fire("PLAYER_LOGOUT")
local last=played
d.advance(5)
assert(played==last and not active and not scanner:GetScript("OnUpdate"))
d.quiet()
print("PASS Guard Radio - dial, pooled frames, motion, SFX gates, no layering, Back, Dock, Off, cover, zoning and logout")

for _,invalid in ipairs({"missing","secret","blocked","void","refused","error"}) do
    local e=login()
    local hits=0
    if invalid=="missing" then e.StopSound=nil end
    function e.PlaySoundFile(file,bus)
        if file:match("Phone\\Static") then
            hits=hits+1
            if invalid=="error" then error("playback unavailable") end
            if invalid=="refused" then return false end
            if invalid=="secret" then return true,secret end
            if invalid=="blocked" then return true,blocked end
            return true
        end
    end
    e.show(0)
    e.advance(4.1)
    assert(hits==(invalid=="missing" and 0 or 1))
    e.F:Home()
    e.advance(7)
    assert(hits==(invalid=="missing" and 0 or 1))
end
print("PASS Guard Radio - absent stop API, unreadable and malformed SFX handles, refused playback")

local motion=login()
motion.P.db.reduce=false
motion.F.db.audio=0
motion.show(0)
local images=motion.F.pool.Image
local count,generation=images.used,motion.F.generation
local stations,paints={},0
for i=1,600 do
    local prior=images[count].alpha
    motion.advance(1/60)
    assert(count==images.used and motion.F.generation==generation)
    if images[count].alpha~=prior then paints=paints+1 end
    for _,code in ipairs(motion.P.order) do
        if motion.has(motion.P.mapNames[code]) then stations[code]=true end
    end
end
assert(paints>105 and paints<=125)
for _,code in ipairs(motion.P.order) do assert(stations[code]) end
motion.F:Open("messages")
local idle=motion.F.pool.GuardRadio[1]
assert(not idle:GetScript("OnUpdate") and not next(idle.events))
print("PASS Guard Radio - 600 frames, "..paints.." wave updates, four stations, stable pool and direct navigation")
