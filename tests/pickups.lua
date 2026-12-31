-- Only public synthetic events. Exercise the real personal aura owner,
-- signal bus, phone ticker, inbox, Home and partner settings together.
local function client(db,initial)
    local env=setmetatable({},{__index=_G})
    env._G=env
    local function run(file,...) return setfenv(assert(loadfile(file)),env)(...) end
    local ui=run("tests/alpha/wow.lua")
    local P=env.P
    env.PingfistDB=db or {phone={partner={race=2,gender=2},startup=false}}
    env.live,env.map,env.phase=initial~=nil,initial,initial and 3 or 0
    env.GetServerTime=function() return 1800000000+math.floor(env.GetTime()) end
    env.UnitRace=function() return "Night Elf","NightElf" end
    env.UnitSex=function() return 2 end
    local ids={WSG=489,AB=529,DS=2997,AV=30}
    env.GetInstanceInfo=function() return P.mapNames[env.map],"pvp",nil,nil,nil,nil,nil,ids[env.map] end
    env.C_PvP={GetActiveMatchState=function() return env.phase end}
    env.UnitIsDeadOrGhost=function() return env.dead or false end
    local secret={}
    env.issecretvalue=function(v) return v==secret end
    env.secret=secret
    env.C_Spell={GetSpellTexture=function(id)
        if id==23505 or id==24378 or id==1286304 then return 136012 end
        if id==23493 or id==24379 or id==1286344 then return 134062 end
        error("not a pickup")
    end}
    env.stops={}
    env.StopSound=function(handle,fade)
        env.stops[#env.stops+1]={handle=handle,fade=fade}
    end
    env.packets=0
    local function send() env.packets=env.packets+1 end
    env.C_ChatInfo={SendAddonMessageLogged=send,SendAddonMessage=send,SendChatMessage=send}
    env.C_PartyInfo={InviteUnit=send}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:match("^(%w+%.lua)")
        if file then run("iPeel/"..file,"iPeel",P) end
    end
    env.fire("PLAYER_LOGIN")
    env.fire("PLAYER_ENTERING_WORLD")
    env.advance(1)
    local F=P.Phone
    if F.db.compact then F:Switch(true) env.advance(1) end
    assert(F.DrawPickups and F.homeData and F.homeData.pickups,"Integrate Pickups.lua and awake Home")
    env.ui,env.F,env.C=ui,F,F.letters
    function env.enter(code,phase)
        env.fire("PLAYER_LEAVING_WORLD")
        env.live,env.map,env.phase=code~=nil,code,phase or 3
        env.fire("PLAYER_ENTERING_WORLD")
        assert(P.mapCode==code)
    end
    function env.gain(id,instance,unit)
        env.fire("UNIT_AURA",unit or "player",{addedAuras={{spellId=id,auraInstanceID=instance}}})
    end
    function env.quiet()
        assert(#ui.sends==0 and env.packets==0,"No traffic or invitations")
    end
    function env.shot(name)
        if dumpPhone then dumpPhone(name,ui.frames,F) end
    end
    return env
end

local e=client()
local F,P,C,ui=e.F,e.P,e.C,e.ui
local function latest()
    local cards=F:Previews()
    return cards[#cards]
end
local function visible(text)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==text then return true end
    end
end
local function assertBuzz(before,soft)
    assert(#ui.audio==before+1 and ui.audio[#ui.audio]==P.media..(soft and "BuzzSoft" or "Buzz")..".ogg")
    local stopped=e.stops[#e.stops]
    assert(stopped and stopped.handle==#ui.audio and stopped.fade==155,"Use only the first vibration")
end
-- Two independently focusable hit areas. Neither covers its neighbour or
-- steals gestures from the launcher. The tooltip retires with the pool slot.
local function geometry()
    local cells=assert(F.homeData.pickups)
    for k,c in ipairs(cells) do
        local x=k==1 and 192 or 12
        assert(c.button.point[4]==x and c.button.point[5]==-346)
        assert(c.button.width==172 and c.button.height==46)
        for _,v in ipairs({c.icon,c.name,c.value}) do
            assert(v.point[4]>=x and v.point[4]+v.width<=x+172)
            assert(-v.point[5]>=346 and -v.point[5]+v.height<=392)
        end
        c.button:run("OnEnter")
        assert(e.GameTooltip:IsOwned(c.button) and e.GameTooltip:GetText()==c.name:GetText())
        local tip=e.GameTooltip.lines[#e.GameTooltip.lines]
        assert(tip and #tip>30)
        c.button:run("OnLeave")
        assert(not e.GameTooltip:IsShown() and not c.button:GetScript("OnHide"))
    end
    return cells
end
local cells=geometry()
assert(cells[1].icon.file==136012 and cells[2].icon.file==134062)
assert(cells[1].name.text=="Berserking" and cells[2].name.text=="Restoration")
assert(cells[1].value.text=="Off" and cells[2].value.text=="Off")
for k,c in ipairs(cells) do
    ui.press(c.button)
    assert(F.toast:IsShown() and F.toast.caption:GetText():find(k==1 and "30%%" or "mana"))
end
cells[2].button:run("OnEnter")
F:Open("settings")
assert(not e.GameTooltip:IsShown() and not cells[2].button:GetScript("OnHide"))
F:Home()
local spell=e.C_Spell
e.C_Spell={GetSpellTexture=function(id) if id==23505 then error("not public") end return e.secret end}
F:Refresh()
cells=geometry()
assert(cells[1].icon.file==P.media.."Moves.tga" and cells[2].icon.file==P.media.."Moves.tga")
e.shot("idle")
e.C_Spell=nil
F:Refresh()
assert(geometry()[1].icon.file==P.media.."Moves.tga")
e.C_Spell=spell
F:Refresh()
for i=1,F.pool.Button.used do
    F:Key("NEXT")
    if F.pool.Button[F.current]==F.homeData.pickups[1].button then break end
end
assert(F.current and F.pool.Button[F.current]==F.homeData.pickups[1].button)
F:Key("USE")
assert(F.toast.caption:GetText():find("120"))
F.homeData.pickups[2].button.swipe(-66,0)
assert(F.app=="launchers")
F:Home()
print("PASS two Home cells, client icons, safe fallback, hover, keyboard, swipe and pooled cleanup")

e.enter("WSG",2)
e.gain(23505,1)
e.phase=3
e.fire("PVP_MATCH_ACTIVE")
e.gain(20554,2) -- Troll racial
e.gain(11359,3) -- Potion
e.gain(23505,4,"target")
e.gain(e.secret,5)
e.C_Secrets={ShouldSpellAuraBeSecret=function() return true end}
e.gain(23493,6)
e.C_Secrets=nil
e.advance(30)
assert(not latest() and #C.pickupRows==0 and not P.personalPickups.slots[1].start)
local before=#ui.audio
e.gain(23505,7)
e.gain(23493,8)
F:UpdateHome()
cells=F.homeData.pickups
assert(cells[1].value.text=="~2:00" and cells[2].value.text=="~0:30")
e.advance(6)
e.fire("UNIT_AURA","player",{removedAuraInstanceIDs={8}})
e.dead=true
e.fire("PLAYER_DEAD")
e.gain(23493,8)
e.advance(13.5)
assert(not latest())
e.advance(.5)
local warning=assert(latest())
assert(warning.kind=="partner4" and warning.title=="Hildi" and warning.row==C.pickupRows[1])
assert(warning.text:find("Restoration") and warning.text:find("10") and #ui.audio==before)
assert(not warning.guide and not warning.row.photo and warning.row.ephemeral)
assert(F:Unread()==1 and #F.db.partner.history==0 and #F.db.partner.guide.rows==0 and not next(F.db.partner.turns))
e.shot("warning")
F:Follow(warning)
assert(F.app=="messages" and F.thread=="partner" and visible(warning.text) and F:Unread()==0)
F:Back()
F:Home()
F:Dock()
assert(F.mode=="dock" and not F.homeData.pickups)
for i=1,6 do e.advance(.25) F:Refresh() end
assert(#C.pickupRows==1 and #ui.audio==before)
e.dead=false
e.fire("PLAYER_ALIVE")
e.advance(8.5)
local zero=assert(latest())
assert(zero.kind=="partner4" and zero.row==C.pickupRows[2] and zero.text:find("Restoration"))
assertBuzz(before)
assert(F.mode=="dock" and F.app=="home" and F:Unread()==1)
F:Follow(zero)
assert(F.app=="messages" and visible(zero.text) and visible(warning.text))
F:Home()
e.advance(.3)
assert(F.homeData.pickups[2].value.text=="Off" and F.homeData.pickups[1].value.text=="~1:30")
assertBuzz(before)
e.advance(11)
assert(not latest())
F:Open("clock")
before=#ui.audio
e.advance(68.7)
assert(F.app=="clock" and latest().text:find("Berserking") and latest().text:find("10"))
assert(F.toast:IsShown() and #ui.audio==before)
e.advance(10.2)
assertBuzz(before)
assert(latest().text:find("Berserking") and #C.pickupRows==4 and F.app=="clock")
e.fire("PVP_MATCH_COMPLETE",1)
assert(#C.pickupRows==0 and not latest() and not F.toast:IsShown())
e.quiet()
print("PASS real aura admission, personal deadlines through death and removal, exact local thread rows, dock and Back")

-- Same-map re-entry without continuity proof, expired warnings, power off,
-- missed windows, and a stale pre-login aura must never queue a later ping.
e.enter("DS")
e.gain(1286344,12)
e.advance(20)
assert(latest())
e.fire("PLAYER_ENTERING_WORLD")
e.advance(10)
assert(#C.pickupRows==0 and not latest() and F.homeData.pickups[2].value.text=="Off")
e.gain(1286344,13)
e.advance(28)
assert(not latest(),"no very late ten second warning")
e.advance(5)
assert(not latest(),"no late zero")
e.gain(1286344,14)
e.advance(20)
assert(latest())
local old=latest()
F:Follow(old)
assert(visible(old.text))
e.gain(1286344,15)
e.advance(.5)
assert(not visible(old.text),"Replaced pickup still on screen")
F:Home()
e.advance(9.5)
assert(not latest(),"new observation replaces an old estimate")
F:Off()
before=#ui.audio
e.advance(10)
e.advance(10)
F:Home()
e.advance(.3)
assert(not latest() and #ui.audio==before)
e.gain(1286344,16)
e.advance(20)
assert(latest())
e.fire("PLAYER_LEAVING_WORLD")
assert(not latest() and #C.pickupRows==0)
e.fire("PLAYER_ENTERING_WORLD")
e.advance(10)
assert(not latest())
local function saved(value)
    if type(value)~="table" then return value end
    local copy={}
    for k,v in pairs(value) do copy[k]=saved(v) end
    return copy
end
local reload=client(saved(e.PingfistDB),"DS")
reload.C_UnitAuras={GetPlayerAuraBySpellID=function(id)
    if id==1286304 then return {spellId=id,duration=60,expirationTime=reload.GetTime()+30,auraInstanceID=77} end
    if id==1286344 then
        return {spellId=id,duration=10,expirationTime=reload.P.personalPickups.since+9.5,auraInstanceID=78}
    end
end}
reload.fire("UNIT_AURA","player",{isFullUpdate=true})
reload.advance(18.5)
assert(reload.F.homeData.pickups[2].value.text=="Off" and #reload.C.pickupRows==0,"Pre-login aura")
reload.advance(71.5)
assert(not reload.P.personalPickups.slots[1].start and #reload.C.pickupRows==0 and reload.F:Unread()==0)
reload.quiet()
local compact=client({phone={compact=true,startup=false,partner={race=3,gender=2}}},"DS")
compact.gain(1286344,81)
compact.advance(20)
assert(#compact.C.pickupRows==1 and compact.C.pickupRows[1].id==6,"Switching during play must enable reminders")
compact.advance(10)
assert(#compact.C.pickupRows==2 and #compact.stops==1)
compact.quiet()
local fresh=client({phone={startup=false}},"WSG")
assert(fresh.F.db.partner.guide.state=="new")
fresh.gain(23493,83)
fresh.advance(20)
assert(fresh.C.pickupRows[1].id==6,"Default portrait follows the in-game partner settings")
fresh.enter("WSG")
fresh.F.db.partner.guide.state="waiting"
fresh.gain(23493,84)
fresh.advance(20)
fresh.advance(10)
assert(#fresh.C.pickupRows==0 and #fresh.stops==0,"Respect a pending portrait choice")
fresh.quiet()
print("PASS replacement, re-entry, late ticks, power, departure and fresh login without replay")

e.enter("AB")
F.db.audio=1
before=#ui.audio
e.gain(24378,20)
e.gain(24379,21)
assert(P.personalPickups.slots[1].ends==e.GetTime()+90 and P.personalPickups.slots[2].ends==e.GetTime()+90)
e.advance(1)
cells=geometry()
assert(cells[1].value.text=="~1:29" and cells[2].value.text=="~1:29")
assert(e.GameTooltip.lines[#e.GameTooltip.lines]:find("random"))
e.advance(79)
assert(#C.pickupRows==2 and latest().text:find("Random") and #ui.audio==before)
e.combat=true
e.advance(10)
assertBuzz(before,true)
assert(#C.pickupRows==4 and latest().text:find("New buff") and F:Unread()==2)
for i=1,12 do F:Refresh() e.advance(.25) end
assertBuzz(before,true)
e.combat=false
e.enter("AV")
e.gain(24379,22)
e.advance(20)
assert(not latest() and F.homeData.pickups[2].value.text=="Off")
e.enter("WSG")
e.gain(23493,23)
e.phase=e.secret
e.advance(20)
e.phase=3
e.fire("PVP_MATCH_STATE_CHANGED")
e.advance(6)
assert(not latest())
e.map="AB"
e.advance(4)
assert(not latest(),"fresh map check")
e.enter("DS")
e.gain(1286344,24)
e.advance(20)
assert(latest())
e.phase=e.secret
e.fire("PVP_MATCH_STATE_CHANGED")
e.advance(25)
assert(not latest() and F:Unread()==0,"Elapsed warning persisted in an unknown phase")
e.phase=3
e.fire("PVP_MATCH_STATE_CHANGED")
e.advance(1)
assert(not latest(),"Do not replay a missed estimate on recovery")
e.quiet()
print("PASS random Arathi estimates, simultaneous soft buzz, combat, unsupported map, hidden phase and fresh map guard")

e.enter("DS")
local p=F.db.partner
p.enabled=false
before=#ui.audio
e.gain(1286344,30)
e.advance(20)
e.advance(10)
assert(not latest() and #ui.audio==before)
p.enabled=true
F.db.audio=0
e.gain(1286344,31)
e.advance(20)
assert(latest().kind=="partner4")
C.choose(15)
e.advance(10)
assert(latest().kind=="partner15" and latest().title=="Zalo" and #ui.audio==before)
assert(F:Unread("partner4")==0)
e.enter("DS")
F.db.audio=2
P.db.sound=false
P.db.reduce=true
e.gain(1286344,32)
e.advance(20)
e.advance(10)
assert(latest().kind=="partner15" and #ui.audio==before and not F.arrival)
C.clear()
assert(not latest() and #C.pickupRows==0 and F:Unread()==0)
e.gain(1286344,33)
e.advance(20)
old=latest()
F:Follow(old)
local edit=F.partnerEdit
edit:SetFocus()
edit:SetText("A local draft")
edit:run("OnTextChanged",true)
e.gain(1286344,34)
e.advance(.5)
assert(edit:HasFocus() and edit:GetText()=="A local draft" and not latest())
edit:ClearFocus()
e.advance(.5)
assert(not visible(old.text) and F.partnerEdit:GetText()=="A local draft","Refresh after typing")
F:Home()
e.quiet()
print("PASS partner identity and consent, both mute controls, reduced motion, clear, no persisted pickup data or sends")

-- Keep localized estimates separate from outgoing language templates.
e.C_Spell=nil
for i,locale in ipairs(P.uiLanguages) do
    P.db.language=locale
    P:InitLanguage()
    assert(P.uiLocale==locale)
    F.db.theme=i%2==0 and "Light" or "Lake"
    e.enter("DS")
    F:Home()
    local pair=geometry()
    assert(pair[1].name.text~="" and pair[2].name.text~="")
    if locale~="enGB" and locale~="enUS" then assert(pair[2].name.text~="Restoration") end
    e.gain(1286344,60+i)
    e.gain(1286304,80+i)
    e.advance(20)
    local n=assert(latest())
    assert(n.text:find(pair[2].name.text,1,true) and n.text:find("10"))
    e.shot("pair-"..locale)
    e.advance(10)
    assert(latest()~=n and latest().text:find(pair[2].name.text,1,true))
end
e.enter(nil,0)
e.quiet()
assert(not latest() and #C.pickupRows==0)
print("PASS all 12 phone locales, both themes, both estimates, no chat or addon traffic")
