-- Full-client fixture. Run from the repository root with Lua 5.1.
-- The private index is replaced in memory. Never open a player's manifest.
local function session(saved, imports, native)
    local env=setmetatable({}, {__index=_G})
    -- Legacy handle scenarios explicitly opt into simultaneous playback.
    saved=saved or {}
    saved.music=saved.music or {}
    if not native then saved.music.mixWithWoW=true end
    env._G,env.PingfistDB=env,saved
    local function run(file,...)
        return setfenv(assert(loadfile(file)),env)(...)
    end
    local ui=run("tests/alpha/wow.lua")
    function env.C_AddOns.IsAddOnLoaded() return false,false end
    local P=env.P
    local files={}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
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
        if native then log.unsafe=true return false end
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
    -- A completely silent loop temporarily owns the WoW stream on Stop,
    -- regardless of which channel carries the actual tracks.
    local silence=P.media.."Silence.ogg"
    do
        env.PlayMusic=function(path)
            if active or log.quiet then log.unsafe=true end
            if path==silence then
                log.quiet=true
                log.holds=(log.holds or 0)+1
                return
            end
            if not native then log.unsafe=true return false end
            log.starts[#log.starts+1]=path
            active=path
            return true
        end
        env.StopMusic=function()
            if log.quiet then log.quiet=false return end
            if not active then log.unsafe=true return end
            log.stops[#log.stops+1]=active
            active=nil
        end
        env.zone="none"
        env.IsInInstance=function() return env.zone~="none",env.zone end
    end
    env.UnitAffectingCombat=function(unit) return unit=="player" and not not env.combat end
    local function check()
        assert(not log.unsafe and log.writes==0 and #ui.sends==0,
            "unowned stop, overlap, shared setting write or chat attempt")
    end
    local function playing(kind)
        check()
        local now=M:State()
        assert(now.track and now.track.kind==kind and active and not log.quiet,"expected "..kind)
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
    assert(P.Mobility.ready and F.apps.soulber and F.apps.doughdash,"Missing nested apps")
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
    if b.point[4]==135 and -b.point[5]==180 then launcher=b end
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
assert(M:Stop() and log.quiet and M:Prefs().enabled)
battle(false)
e.fire("PLAYER_LEAVING_WORLD")
e.fire("PLAYER_ENTERING_WORLD")
e.advance(30)
silent()
assert(#log.starts==7 and log.quiet and log.holds==2,"a stale event undid Stop")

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
    if focus and focus.point[4]==284 and -focus.point[5]==518 then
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

-- Synthetic private library, all phone modules and the native Music stream.
-- The client controls zone music. These tests observe ownership and timing.
local library={}
for _,kind in ipairs({"OpenWorld","Dungeon","Boss","Fanfare"}) do
    for i=1,10 do
        local folder=kind=="OpenWorld" and "Openworld" or kind
        local file=kind=="Fanfare" and ("Fanfare/Fanfare_%02d_%012x.ogg"):format(i,i)
            or ("%s/t_%024x_q4_v3.ogg"):format(folder,i)
        library[#library+1]={source="SMBHUD",kind=kind,file=file,artist="Test",album="Fixture",
            title=kind.." "..i,duration=kind=="Fanfare" and 7.252 or 24}
    end
end
local world,_,phone,mixer,history,expect,still,engage=session({music={enabled=true}},library,true)
assert(#mixer:Tracks()==43 and not mixer:Prefs().mixWithWoW)
world.SlashCmdList.IPEEL("music")
assert(phone.app=="music")
local heard={}
local function current(kind)
    expect(kind)
    local state=mixer:State()
    assert(state.kind==kind and state.track.localFile and state.track.id>3)
    heard[state.track.id]=true
end
for cycle=1,12 do
    current("OpenWorld")
    world.zone="party"
    world.fire("ZONE_CHANGED_NEW_AREA")
    current("Dungeon")
    engage(true)
    current("Boss")
    engage(false)
    current("Fanfare")
    local count=#history.starts
    -- Alternate the actual destination during the cue. Duplicate zone and
    -- combat-end notifications must never restart or shorten a fanfare.
    for tick=1,28 do
        world.zone=tick%2==0 and "raid" or "none"
        world.fire("ZONE_CHANGED_NEW_AREA")
        world.fire("PLAYER_ENTERING_WORLD")
        world.fire("PLAYER_REGEN_ENABLED")
        world.advance(.25)
    end
    world.advance(.251)
    current("Fanfare")
    assert(#history.starts==count and mixer:State().elapsed>7.25)
    world.advance(.002)
    current("Dungeon")
    assert(#history.starts==count+1)
    world.zone="none"
    world.fire("ZONE_CHANGED_NEW_AREA")
    if cycle==1 then phone:Dock() elseif cycle==2 then phone:Off() end
end
for i=4,43 do assert(heard[i],"Skipped private track "..i) end
for _,path in ipairs(history.starts) do
    assert(path:find("Interface\\AddOns\\SMBHUD\\Modules\\Music\\",1,true)==1,"Unexpected demo playback")
end
assert(mixer:SetEnabled(false) and #history.starts==#history.stops)
assert(not world.P.Mobility.errorCount)
still()
print("PASS Four private mixes, full-length fanfares through frequent zone changes and no demo playback")
print("SpotiFight passed. Media, keyboard, hidden phone, combat, ownership, compact mode and profile recovery.")
