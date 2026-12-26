-- Local animation, sound and simulated player-attribution checks. No media
-- files are opened by this fixture. See the kit inventory for file coverage.
local ui=...
local press,audio=ui.press,ui.audio
local stopped={}
function StopSound(handle,fade)
    assert(audio[handle] and fade<=60)
    stopped[handle]=true
end
PingfistDB={mix={keys="broken",calls=-1,ko=0},muted="bad",mixer={s=0/0},glints=false}
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
press(P.guide.dismiss)
assert(P.db.mix.keys==2 and P.db.mix.calls==2 and P.db.mix.ko==2 and P.db.mixer.s==1)
assert(not P.db.glints and not P.db.streakSounds and P.db.impacts)
local function latest(id)
    assert(audio[#audio]==P.media..id..".ogg",(audio[#audio] or "none").." / "..id)
end
local function none(before)
    assert(#audio==before,"Unexpected audio")
end
P:Config()
press(P.config.mix)
local m=P.mixer
assert(m:IsVisible() and not P.config:IsVisible())
local function finishRally(id)
    if id=="Warhorn" or id=="Charge" then advance(5) end
end
local seen=0
for group,cues in pairs(P.cues) do
    for _,id in ipairs(cues) do
        local before=#audio
        local b=m.sounds[id]
        b:run("OnEnter") b:run("OnLeave")
        none(before)
        press(b)
        assert(#audio==before+1)
        latest(id)
        press(b,"RightButton")
        press(b)
        none(before+1)
        assert(P.db.muted[id] and m.notice.text:find("MUTED"))
        press(b,"RightButton")
        assert(not P.db.muted[id])
        finishRally(id)
        seen=seen+1
    end
    press(m.levels[group][1])
    for _,id in ipairs(cues) do press(m.sounds[id]) latest(id.."Soft") finishRally(id) end
    press(m.levels[group][0])
    local before=#audio
    press(m.sounds[cues[1]])
    none(before)
    press(m.levels[group][2])
end
assert(seen==13 and P:GetSession().kills==0 and not P.lastHit)
press(m.options.sound)
local before=#audio
for _,b in pairs(m.sounds) do press(b) end
none(before)
press(m.options.sound)
press(m.options.glints)
press(m.options.streakSounds)
m:Hide()
assert(P.db.streakSounds and P.db.glints and P.db.sound and P.db.voice)
for _=1,4 do P:Audio("Tap") end
assert(audio[#audio-3]==audio[#audio] and audio[#audio-2]~=audio[#audio] and audio[#audio-1]~=audio[#audio])
P:Preview("AB")
press(P.board.maps.AB.points[5])
latest("Focus")
-- #27. Exercise the actual call path, interruption and the exact cutoff.
P:TestKO()
latest("KO")
local handle=P.voiceHandle
assert(handle and P.chain==1 and P.ko:IsVisible() and P.balloon:IsVisible())
assert(P:SendBoardCall("help",5))
latest("Warhorn")
assert(stopped[handle] and not P.voiceHandle and not P.ko:IsShown() and P.balloon:IsVisible() and P.balloon.kind=="call")
local tactical=P.balloon.line:GetText()
advance(1)
P:TestKO()
-- The visual double survives, but the active horn owns the sound channel.
latest("Warhorn")
assert(P.chain==2 and P.ko.mark.file:find("KO1.tga",1,true) and P.balloon.line:GetText()==tactical and P.balloon.kind=="call")
advance(3.99)
P:TestKO()
latest("Surge")
assert(P.chain==3)
advance(4)
P:TestKO()
latest("KO")
assert(P.chain==1)
P:SendBoardCall("help",5)
before=#audio
P:TestKO()
assert(P.chain==2 and P.ko:IsVisible() and not P.voiceHandle)
none(before)
P:ShowMixer()
press(m.sounds.KO)
none(before)
assert(m.notice.text:find("Calls first"))
m:Hide()
advance(5)
P:Audio("KO")
for _,action in ipairs({"defend","guard","help","protect","hold","heal","dispel","inc","failed"}) do
    P:CallCue(action,action~="failed")
    local id=({heal="Mend",dispel="Cleanse",failed="Blocked"})[action] or "Warhorn"
    latest(id)
    finishRally(id)
end
advance(1)
P:TestKO()
P:Preview("WSG")
P:TestKO()
assert(P.chain==1 and P.balloon.tag.text:find("TEST") and P:GetSession().kills==0)
-- Preview cannot prime a live combo, nor pollute a completed scorecard.
live=true
function UnitGUID(unit) return unit=="player" and "Player-1-AA" or unit=="target" and "Player-2-BB" end
function UnitIsEnemy(_,unit) return unit=="target" end
C_PvP={GetActiveMatchState=function() return 3 end}
fire("PLAYER_ENTERING_WORLD")
assert(not P:IsPreview() and not P.lastHit)
P:TestKO()
fire("PARTY_KILL","Player-3-CC","Player-2-BB")
assert(P:GetSession().kills==0)
fire("PARTY_KILL","Player-1-AA","Player-2-BB")
assert(P:GetSession().kills==1 and P.chain==1 and not P.lastTest)
fire("PARTY_KILL","Player-1-AA","Player-2-BB")
assert(P.chain==1 and P:GetSession().kills==1)
P:TestKO()
assert(P.chain==2 and P.lastTest and P:GetSession().kills==1)
function UnitGUID(unit) return unit=="player" and "Player-1-AA" or unit=="target" and "Player-4-DD" end
fire("PARTY_KILL","Player-1-AA","Player-4-DD")
assert(P.chain==2 and not P.lastTest and P:GetSession().kills==2)
live=false
fire("PLAYER_ENTERING_WORLD")
P:Preview("AB")
-- Exact local controls stay independent of the chosen duration or screen size.
P.db.board.x=0
P.db.ko.x=0
P:Reflow()
for _,reduced in ipairs({false,true}) do
    P.db.reduce=reduced
    for _,life in ipairs({0,3,4,5}) do
        P.db.duration=life
        P:TestKO()
        assert(P.ko:IsShown()==(life>0) and not P.ko.mouse and not P.ko.wheel and not P.balloon.mouse)
        if life>0 then
            assert(P.ko.mark.point[4]~=0 or P.ko.mark.point[5]~=0,"Avoid the board")
            assert(P.db.ko.x==0 and P.db.ko.y==0)
            if reduced then assert(not P.ko:GetScript("OnUpdate") and not P.ko.echo:IsShown()) end
            advance(life-.1)
            assert(P.ko:IsShown())
            advance(.11)
            assert(not P.ko:IsShown() and not P.ko.timeout and not P.ko:GetScript("OnUpdate"))
        end
    end
    P:TestKO()
    P:InterruptKO()
    advance(1)
    P:TestKO()
    assert(P.chain==2)
end
P:Collapse(true)
P:TestKO()
assert(P.ko:IsVisible() and not P.balloon:IsVisible())
P:Collapse(false)
P.db.reduce=false
-- Each tier rotates independently, including a different seventh line per map.
local lines={}
for _,code in ipairs(P.order) do
    P:Preview(code)
    for _=1,7 do
        advance(4.01)
        P:TestKO()
        assert(P.chain==1)
        lines[P.balloon.line.text]=true
    end
    for _=1,3 do
        advance(4.01)
        P:TestKO()
        advance(.25)
        P:TestKO()
        assert(P.chain==2)
        lines[P.balloon.line.text]=true
    end
    for _=1,4 do
        advance(.25)
        P:TestKO()
        lines[P.balloon.line.text]=true
    end
end
local total=0
for text in pairs(lines) do
    assert(#P.translations[text]==6,text)
    total=total+1
end
assert(total==17,total)
-- A confirmed pickup and a replenished call each play one short accent.
local function activeFX(parent)
    for _,f in ipairs(ui.frames) do
        if f.parent==parent and f.rays and f:GetScript("OnUpdate") then return f end
    end
end
P:Preview("AB")
local pin=P.board.maps.AB.pickups[1]
P:BonusFX(pin,true)
local spark=activeFX(pin)
assert(spark and not spark.mouse)
advance(.25)
P:BonusFX(pin,true)
advance(.25)
assert(not activeFX(pin))
P:ChargeFX(1)
P:ChargeFX(2)
assert(activeFX(P.board))
advance(.50)
assert(not activeFX(P.board))
P.db.glints=false
P:BonusFX(pin,false)
P:BonusFX(pin,true)
assert(not activeFX(pin))
P:ClearEffects()
P:KillingBlow(false)
before=#audio
local count=#ui.frames
for i=1,100 do P:KillingBlow(false) end
assert(P.chain==101 and #ui.frames==count)
none(before)
advance(.18)
P:KillingBlow(false)
assert(#audio==before+1)
advance(6)
assert(not P.ko:IsShown() and not P.balloon:IsShown() and not P.ko:GetScript("OnUpdate"))
assert(not activeFX(P.board))
-- No retrigger while a cue cannot be stopped, and no unsafe handle access.
P:ClearEffects()
local play=PlaySoundFile
function PlaySoundFile(path,channel) play(path,channel) return true end
P:Audio("Call")
before=#audio
P:Audio("Mend")
P:Audio("KO")
none(before)
advance(.5)
P:Audio("Mend")
latest("Mend")
advance(.5)
PlaySoundFile=function() error("missing media") end
P:ShowMixer()
press(m.sounds.Surge)
assert(m.notice.text:find("N/A") and P.db.voice)
PlaySoundFile=play
press(m.sounds.Surge)
latest("Surge")
m:Hide()
local secret={}
function issecretvalue(value) return value==secret end
function PlaySoundFile() return true,secret end
assert(P:Audio("KO",true) and not P.voiceHandle)
assert(not P:StopAudio("ko"))
advance(2.01)
function PlaySoundFile() return secret,secret end
assert(not P:Audio("KO",true) and not P.voiceHandle)
PlaySoundFile=play
assert(#ui.sends==0 and P:GetSession().kills==2)
print("PASS 13 cues, soft levels, priorities, muted and missing audio, #27, reduced motion, placement and duplicate rejection")
