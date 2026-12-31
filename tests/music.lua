-- Full-client fixture. Run from the repository root with Lua 5.1.
-- The private index is replaced in memory. Never open a player's manifest.
local function session(saved, imports)
    local env=setmetatable({}, {__index=_G})
    env._G,env.PingfistDB=env,saved
    local function run(file,...)
        return setfenv(assert(loadfile(file)),env)(...)
    end
    local ui=run("tests/alpha/wow.lua")
    local P=env.P
    local files={}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:match("^([%w_]+%.lua)%s*$")
        if file then
            assert(not files[file],"duplicate module "..file)
            files[file]=true
            if file=="LocalMusic.lua" then
                assert(files["WarTalk.lua"] and not files["Music.lua"])
                P.localMusic=imports or {}
            else
                if file=="Music.lua" then assert(P.localMusic,"missing LocalMusic.lua") end
                if file=="MusicUI.lua" then assert(P.music,"missing Music.lua") end
                if file=="Factions.lua" then assert(files["MusicUI.lua"],"missing MusicUI.lua") end
                run("iPeel/"..file,"iPeel",P)
            end
        end
    end
    local F,M=P.Phone,P.music
    local log={starts={},stops={},writes=0}
    local active,deadline
    local cvars={Sound_EnableAllSound="1", Sound_EnableMusic="1", Sound_MusicVolume="0.4", Sound_MasterVolume="1"}
    env.GetCVar=function(k) return cvars[k] end
    env.SetCVar=function() log.writes=log.writes+1 end
    env.C_CVar={GetCVar=env.GetCVar,SetCVar=env.SetCVar}
    local sfx=env.PlaySoundFile
    local function expire()
        if active and env.GetTime()>=deadline then
            log.ended=(log.ended or 0)+1
            active=nil
        end
    end
    env.C_Sound={IsPlaying=function(handle) expire() return active==handle end}
    env.PlaySoundFile=function(path,channel)
        if channel=="SFX" then return sfx(path,channel) end
        expire()
        if channel~="Music" or active then
            log.unsafe=true
            return false
        end
        log.starts[#log.starts+1]=path
        active=10000+#log.starts
        deadline=env.GetTime()+(path:match("Fanfare%.ogg$") and 4.8
            or path:match("Battle%.ogg$") and 20 or path:match("Chill%.ogg$") and 24 or imports[1].duration)
        return true,active
    end
    env.StopSound=function(handle)
        if handle and handle<10000 then return end -- Handset buzz.
        if not active or handle~=active then log.unsafe=true return false end
        log.stops[#log.stops+1]=handle
        active=nil
    end
    env.PlayMusic=function() log.unsafe=true end
    env.StopMusic=env.PlayMusic
    env.UnitAffectingCombat=function(unit) return unit=="player" and not not env.combat end
    local function check()
        assert(not log.unsafe and log.writes==0 and #ui.sends==0,
            "unowned stop, overlap, shared setting write or chat attempt")
    end
    local function playing(kind)
        check()
        local now=M:State()
        assert(now.track and now.track.kind==kind and active,"expected "..kind)
    end
    local function silent()
        check()
        assert(not active and not M:State().track,"unrequested music")
    end
    local function battle(enter)
        env.combat=enter
        env.fire(enter and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
    end
    env.fire("PLAYER_LOGIN")
    env.fire("PLAYER_ENTERING_WORLD")
    env.advance(4)
    return env,ui,F,M,log,playing,silent,battle
end

local e,ui,F,M,log,playing,silent,battle=session()
assert(F.active and F.apps.music and M and not M:Prefs().enabled)
-- Ordinary browse and keyboard navigation never start audio.
e.SlashCmdList.IPEEL("media")
assert(F.app=="media")
local launcher
for i=1,F.pool.Button.used do
    local b=F.pool.Button[i]
    if b.point[4]==198 and -b.point[5]==236 then launcher=b end
end
assert(launcher,"SpotiFight missing from Media")
ui.press(launcher)
assert(F.app=="music" and F.bar.title:GetText()=="SpotiFight")
e.Pingfist_FieldKey("NEXT")
assert(F.current and F.focusRing:IsShown())
e.Pingfist_FieldKey("BACK")
assert(F.app=="media")
e.SlashCmdList.IPEEL("music")
assert(F.app=="music")
F:Off()
battle(true)
battle(false)
silent()
assert(#log.starts==0)

-- A hidden handset does not interrupt music. No overlapping combat retries.
e.SlashCmdList.IPEEL("music")
M:SetEnabled(true)
playing("Chill")
F:Dock()
battle(true)
playing("Battle")
battle(true)
assert(#log.starts==2)
F:Off()
battle(false)
battle(false)
playing("Fanfare")
assert(#log.starts==3 and F.mode=="off" and not F.root:IsVisible())
e.advance(5.2)
playing("Chill")
assert(#log.starts==4 and not F.root:IsVisible())
battle(true)
battle(false)
playing("Fanfare")
battle(true)
e.advance(6)
playing("Battle")
assert(#log.starts==7,"interrupted fanfare restarted music")
M:Stop()
battle(false)
e.fire("PLAYER_LEAVING_WORLD")
e.fire("PLAYER_ENTERING_WORLD")
e.advance(30)
silent()
assert(#log.starts==7,"a stale event undid Stop")

-- Compact mode and turning the entire HUD off remove access to the
-- transport. Music must go quiet. A normally closed phone still has access.
M:Auto()
playing("Chill")
F:Switch(false)
e.advance(.3)
silent()
F:Switch(true)
M:Auto()
playing("Chill")
e.P.db.hudEnabled=false
e.advance(.3)
silent()
e.P.db.hudEnabled=true
M:SetEnabled(false)
e.advance(50)
silent()
assert(not e.P.db.music.enabled and #log.starts==#log.stops+(log.ended or 0))

-- Restore a fresh Lua session, including a completely powered-off phone.
-- An explicit preference can start on login. A session queue cannot.
local song={kind="Chill",artist="Play",album="Artists",title="Settings",
    duration=13,file="Chill/00112233445566778899aabbccddeeff.ogg"}
local saved={phone={off=true},music={enabled=true,Battle=false},untouched=41}
local a,_,phone,player,events,heard,quiet,combat=session(saved,{song})
assert(phone.mode=="off" and not phone.root:IsVisible())
heard("Chill")
assert(events.starts[1]==a.P.media.."LocalMusic\\"..song.file:gsub("/","\\"))
assert(#player:Tracks()==4 and #player:Queue()==0 and saved.untouched==41)
player:Enqueue(2)
player:Clear()
combat(true)
quiet()
combat(false)
heard("Fanfare")
player:SetEnabled(false)
quiet()
assert(not saved.music.enabled and saved.music.Battle==false)
local _,_,_,second,again,_,muted=session(saved,{song})
muted()
assert(#again.starts==0 and #second:Queue()==0)
for _,profile in ipairs({
    {phone={compact=true},music={enabled=true}},
    {phone={version=999},music={enabled=true}},
    {hudEnabled=false,music={enabled=true}},
    {music={enabled="yes"}},
}) do
    local _,_,_,_,calls,_,off,change=session(profile)
    change(true)
    change(false)
    off()
    assert(#calls.starts==0)
end
-- Natural redraws must not force the keyboard back to the first item.
-- Exercise a loop shorter than the time required to traverse the buttons.
song.duration=.5
local short,_,shell,loop,trace=session({music={enabled=true}},{song})
short.SlashCmdList.IPEEL("spotifight")
local reached=false
for i=1,30 do
    short.Pingfist_FieldKey("NEXT")
    short.advance(.27)
    local focus=shell.current and shell.pool.Button[shell.current]
    if focus and focus.caption:GetText()=="Turn off" then
        reached=true
        short.Pingfist_FieldKey("USE")
        break
    end
end
assert(reached and not loop:Prefs().enabled and trace.ended>=3 and not trace.unsafe,
    "short loops locked out the keyboard transport")
-- Reusing a queue row for the same song must not preserve permission to
-- remove the next occurrence. The old keyboard action and mouse press expire.
loop:SetEnabled(true)
loop:Enqueue(4)
loop:Enqueue(4)
local function target(x,y)
    for i=1,shell.pool.Button.used do
        local b=shell.pool.Button[i]
        if b.point[4]==x and -b.point[5]==y then return b end
    end
    error("Missing music control")
end
local function focus(b)
    for i=1,shell.pool.Button.used do
        short.Pingfist_FieldKey("NEXT")
        if shell.pool.Button[shell.current]==b then return end
    end
    error("Keyboard target unavailable")
end
focus(target(94,584))
short.Pingfist_FieldKey("USE")
local row=target(283,63)
row:run("OnMouseDown","LeftButton")
focus(row)
short.advance(.6)
assert(#loop:Queue()==1 and not shell.current)
short.Pingfist_FieldKey("USE")
row:run("OnMouseUp","LeftButton")
row:run("OnClick","LeftButton")
assert(#loop:Queue()==1 and not trace.unsafe)
print("SpotiFight passed. Media, keyboard, hidden phone, combat, ownership, compact mode and profile recovery.")
