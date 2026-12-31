-- Lua 5.1, synthetic events and sound handles only. Never open an audio file.
assert(_VERSION=="Lua 5.1")
local secret,hidden={},{}
local media="Interface\\AddOns\\iPeel\\Media\\"
local silence=media.."Silence.ogg"
local function boot(options)
    local o=options or {}
    local env=setmetatable({},{__index=_G})
    env._G=env
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),env)()
    local p=env.P
    p.media=media
    p.localMusic=o.imports
    p.db={music=o.prefs,hudEnabled=not o.hudOff,phone={compact=o.compact},other="preserved"}
    -- Existing handle-based checks exercise the player's explicit mixing mode.
    if not o.native then
        p.db.music=p.db.music or {}
        p.db.music.mixWithWoW=true
    end
    p.Phone={active=not o.inactive,mode="off"}
    function p.Phone:Tick(fn) self.tick=fn end
    function env.issecretvalue(v) return v==secret end
    function env.canaccessvalue(v) return v~=hidden end
    env.combat=o.combat
    local s={env=env,p=p,ui=ui,plays={},stops={},writes={},timers={},changes=0}
    local timer=env.C_Timer.NewTimer
    function env.C_Timer.NewTimer(dt,fn)
        local t=timer(dt,fn)
        s.timers[#s.timers+1]=t
        return t
    end
    function env.PlaySoundFile(path,channel)
        local n=#s.plays+1
        s.plays[n]={path=path,channel=channel}
        return true,n+100
    end
    function env.StopSound(handle)
        table.insert(s.stops,handle)
        if s.echo then env.fire("SOUNDKIT_FINISHED",handle) end
    end
    -- Even the explicit mix-with-WoW path uses PlayMusic for temporary Stop.
    do
        s.nativeStarts,s.nativeStops={},0
        function env.PlayMusic(path)
            s.attempts=(s.attempts or 0)+1
            if s.refuse or (s.rejectSong and path~=silence) then return false end
            if s.stream then s.overlap=true end
            s.stream=path
            table.insert(s.nativeStarts,path)
            if not o.nilResult then return true end
        end
        function env.StopMusic()
            if s.denyStop then return false end
            if not s.stream then s.strayStop=true end
            s.nativeStops=s.nativeStops+1
            s.stream=nil
        end
        function env.hooksecurefunc(key,hook)
            local old=env[key]
            env[key]=function(...)
                local result=old(...)
                hook(...)
                return result
            end
        end
        s.zone=o.zone or "none"
        env.IsInInstance=function() return s.zone~="none",s.zone end
    end
    s.vars={Sound_MusicVolume="0.37",Sound_EnableMusic="1",Sound_MasterVolume="1",Sound_EnableAllSound="1",
        Sound_EnableSFX="1",Sound_SFXVolume="0.27"}
    function env.GetCVar(key) return s.vars[key] end
    function env.SetCVar(key,value)
        assert(key=="Sound_MusicVolume" or key=="Sound_EnableMusic","unexpected shared audio write")
        s.writes[#s.writes+1]={key,value}
        s.vars[key]=value
        env.fire("CVAR_UPDATE",key)
    end
    setfenv(assert(loadfile("iPeel/Music.lua")),env)("iPeel",p)
    s.m=p.music
    s.m.onChange=function() s.changes=s.changes+1 end
    function s:check(id,mode,err)
        local state=self.m:State()
        assert(state.track==self.m:Tracks()[id],"unexpected active track")
        assert(state.mode==mode,"mode was "..state.mode)
        assert(state.error==err,"unexpected error "..tostring(state.error))
        assert(#self.ui.sends==0)
    end
    if not o.noLogin then
        env.fire("PLAYER_LOGIN")
        env.fire("PLAYER_ENTERING_WORLD")
        if s.m:State().pending then env.advance(2) end
    end
    return s,s.m,env.fire,env.advance
end

-- A silent native loop, including a void PlayMusic result, carries Stop.
-- No timer, mix switch, combat, pending queue or repeated signal can wake it.
for _,native in ipairs({true,false}) do
    local s,m,fire,advance=boot({native=native,nilResult=true,prefs={enabled=true}})
    assert(m:State().enabled and m:Enqueue(3) and m:Stop() and m:Stop())
    assert(s.stream==silence and m:Prefs().enabled and m:State().enabled)
    assert(not m:UpNext() and not m:Previous() and not m:Next() and #m:Queue()==1)
    assert(m:SetEnabled(true) and m:SetMixWithWoW(native) and m:SetMixWithWoW(not native))
    local starts,timers=#s.nativeStarts,#s.timers
    for i=1,30 do
        fire("PLAYER_REGEN_DISABLED")
        s.zone=i%2==0 and "party" or "none"
        fire("ZONE_CHANGED_NEW_AREA")
        fire("PLAYER_REGEN_ENABLED")
        fire("PLAYER_ENTERING_WORLD")
        fire("CVAR_UPDATE","Sound_MusicVolume")
        s.p.Phone.tick()
        advance(6)
    end
    s:check(nil,"stopped")
    assert(s.stream==silence and #s.nativeStarts==starts and #s.timers==timers and #s.writes==0)
    fire("PLAYER_LEAVING_WORLD")
    assert(not s.stream)
    fire("PLAYER_ENTERING_WORLD")
    assert(s.stream==silence and #s.nativeStarts==starts+1)
    fire("PLAYER_REGEN_DISABLED")
    assert(m:Auto() and #m:Queue()==1)
    s:check(2,"auto")
    assert(m:Stop() and s.stream==silence and m:PlayQueue() and #m:Queue()==0)
    s:check(3,"manual")
    assert(m:Stop() and m:SetEnabled(false) and not s.stream)
    assert(not m:State().enabled and not s.overlap and not s.strayStop and #s.writes==0)
end

-- Only the Music controls explicitly borrowed by this login are restored.
-- A loading screen is not a logout. The user's On switch survives logout.
for _,reason in ipairs({"off","logout","compact","hud","inactive"}) do
    local s,m,fire=boot({native=true,noLogin=true,prefs={enabled=true}})
    s.vars.Sound_EnableMusic="0"
    s.vars.Sound_MusicVolume="0.376529"
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    assert(not s.stream and #s.writes==0 and m:EnableChannel(true))
    assert(m:SetVolume(23,true) and m:SetVolume(78,true) and m:SetVolume(78,true))
    assert(#s.writes==3 and s.stream and m:Stop() and s.stream==silence)
    fire("PLAYER_LEAVING_WORLD")
    assert(not s.stream and #s.writes==3 and s.vars.Sound_EnableMusic=="1")
    fire("PLAYER_ENTERING_WORLD")
    fire("CVAR_UPDATE","SOUND_ENABLEMUSIC")
    fire("CVAR_UPDATE","SOUND_MUSICVOLUME")
    assert(s.stream==silence and m:Volume()==78)
    if reason=="off" then assert(m:SetEnabled(false))
    elseif reason=="logout" then fire("PLAYER_LOGOUT")
    elseif reason=="compact" then s.p.db.phone.compact=true
    elseif reason=="inactive" then s.p.Phone.active=false
    else s.p.db.hudEnabled=false end
    for i=1,15 do s.p.Phone.tick() end
    assert(not s.stream and #s.writes==5 and s.vars.Sound_EnableMusic=="0")
    assert(s.vars.Sound_MusicVolume=="0.376529" and s.vars.Sound_SFXVolume=="0.27")
    assert(s.vars.Sound_MasterVolume=="1" and s.vars.Sound_EnableSFX=="1")
    assert(m:Prefs().enabled==(reason~="off") and m:ChannelOff() and m:IsMuted())
    fire("PLAYER_LOGOUT")
    assert(#s.writes==5 and #s.nativeStarts==s.nativeStops and not s.overlap and not s.strayStop)
end

-- Relinquish each setting independently. The latest external value wins,
-- even if a later edit returns to our value or no CVar event arrives.
do
    local s,m,fire=boot({native=true,prefs={enabled=true}})
    s.vars.Sound_EnableMusic="0"
    fire("CVAR_UPDATE","Sound_EnableMusic")
    assert(m:EnableChannel(true) and m:SetVolume(60,true))
    s.vars.Sound_EnableMusic="0"
    fire("CVAR_UPDATE","SOUND_ENABLEMUSIC")
    s.vars.Sound_EnableMusic="1"
    fire("CVAR_UPDATE","Sound_EnableMusic")
    s.vars.Sound_MusicVolume="0.52"
    assert(m:SetEnabled(false) and #s.writes==2)
    assert(s.vars.Sound_EnableMusic=="1" and s.vars.Sound_MusicVolume=="0.52")
    assert(m:SetEnabled(true) and m:SetVolume(61,true))
    s.vars.Sound_MusicVolume="0.46"
    fire("CVAR_UPDATE","Sound_MusicVolume")
    assert(m:SetVolume(70,true) and m:SetEnabled(false) and m:Volume()==46)
    assert(#s.writes==5)
end

-- A failed override is reported. Do not mask a failure by muting the game
-- or keep retrying when unrelated sound settings change.
do
    local s,m,fire=boot({native=true,prefs={enabled=true}})
    s.refuse=true
    assert(not m:Stop())
    s:check(nil,"stopped","Playback unavailable")
    for i=1,6 do
        fire("CVAR_UPDATE","Sound_MasterVolume")
        fire("PLAYER_REGEN_DISABLED")
        fire("PLAYER_REGEN_ENABLED")
        s.p.Phone.tick()
    end
    assert(s.attempts==2 and #s.writes==0 and not s.stream)
    s.refuse=false
    assert(m:Stop() and s.stream==silence)
    s.denyStop=true
    assert(not m:Auto() and s.stream==silence)
    s:check(nil,"stopped","Cannot stop track")
    s.denyStop=false
    assert(m:Auto() and m:Stop() and s.stream==silence)
    s.env.PlayMusic("external")
    s:check(nil,"stopped","Playback unavailable")
    local stops=s.nativeStops
    assert(m:Stop() and m:SetEnabled(false))
    fire("PLAYER_LOGOUT")
    assert(s.stream=="external" and s.nativeStops==stops and #s.writes==0)
end

-- A mixed handle never owns an unrelated native music stream. This holds
-- even when the other addon starts before our first Play or during combat.
for _,first in ipairs({true,false}) do
    local s,m,fire,advance=boot()
    if first then s.env.PlayMusic("foreign") end
    assert(m:SetEnabled(true) and m:Prefs().mixWithWoW)
    if not first then s.env.PlayMusic("foreign") end
    s:check(1,"auto")
    fire("PLAYER_REGEN_DISABLED")
    assert(m:Stop() and #s.stops==2 and s.stream=="foreign")
    fire("PLAYER_REGEN_ENABLED")
    advance(60)
    assert(m:SetEnabled(false))
    assert(s.stream=="foreign" and #s.nativeStarts==1 and s.nativeStops==0 and not s.overlap)
    assert(m:SetMixWithWoW(false) and not m:SetEnabled(true))
    assert(s.stream=="foreign" and s.nativeStops==0)
    s.env.StopMusic()
    assert(m:Auto() and m:Stop() and s.stream==silence and m:SetEnabled(false))
    assert(not s.stream and not s.strayStop)
end

-- Temporary Stop remains armed if another owner takes the native stream.
-- Exercise both operation orders and both successful and refused handoffs.
for _,native in ipairs({false,true}) do
    for _,denied in ipairs({false,true}) do
        local s,m,fire,advance=boot({native=native,prefs={enabled=true}})
        if native then
            assert(m:Stop() and s.stream==silence)
            s.env.PlayMusic("external")
        else
            s.env.PlayMusic("external")
            assert(m:Stop())
        end
        assert(m:Enqueue(1) and m:Clear())
        s:check(nil,"stopped","Playback unavailable")
        assert(not m:State().silenced and s.stream=="external")
        local count=s.attempts
        advance(80)
        assert(s.stream=="external" and s.attempts==count)
        s.env.StopMusic()
        assert(m:Clear())
        s:check(nil,"stopped","Playback unavailable")
        s.refuse=denied
        fire("PLAYER_REGEN_DISABLED")
        advance(80)
        fire("PLAYER_REGEN_ENABLED")
        advance(80)
        assert(s.attempts==count+1 and #s.writes==0 and m:Volume()==37)
        assert(m:State().silenced==not denied)
        if denied then
            assert(not s.stream and m:Enqueue(1) and m:Clear())
            s:check(nil,"stopped","Playback unavailable")
            s.refuse=false
            assert(m:Stop() and s.stream==silence)
        end
        s:check(nil,"stopped")
        assert(s.stream==silence and m:SetEnabled(false) and not s.stream)
    end
end

-- A seamless third-party track change, Play or power off wins over a
-- pending handoff. No late callback may seize or restart playback.
for _,action in ipairs({"replace","play","off","logout","compact"}) do
    local s,m,fire,advance=boot({native=true,prefs={enabled=true}})
    assert(m:Stop())
    s.env.PlayMusic("first")
    s.env.StopMusic()
    if action=="replace" then s.env.PlayMusic("next")
    elseif action=="play" then assert(m:Auto())
    elseif action=="off" then assert(m:SetEnabled(false))
    elseif action=="compact" then s.p.db.phone.compact=true
    else fire("PLAYER_LOGOUT") end
    local count,stream=s.attempts,s.stream
    advance(.4)
    assert(s.attempts==count and s.stream==stream and #s.writes==0)
    if action=="replace" then
        s.env.StopMusic()
        advance(.21)
        assert(s.stream==silence and m:State().silenced)
    end
end

-- SMBHUD's own player uses different channels and emits no StopMusic hook.
do
    local s,m=boot({native=true,prefs={enabled=true}})
    assert(m:Stop())
    local busy=true
    s.env.SMBHUD={modules={Music={Instance={IsPlaying=function() return busy end}}}}
    s.p.Phone.tick()
    assert(m:Clear() and not s.stream)
    s:check(nil,"stopped","SMBHUD is playing")
    busy=false
    s.p.Phone.tick()
    s:check(nil,"stopped")
    assert(s.stream==silence and m:State().silenced and #s.writes==0)
end
print("PASS SpotiFight external handoff, 160 s combat cycle, refusal and stale callback guards")

-- A rejected queue item remains queued. Restore the temporary silent
-- override once. If that also fails, edits cannot hide the failure.
for _,native in ipairs({true,false}) do
    for _,rejectSilence in ipairs({true,false}) do
        local s,m,fire,advance=boot({native=native,prefs={enabled=true}})
        local play=s.env.PlaySoundFile
        assert(m:Stop() and s.stream==silence and m:Enqueue(1))
        s.refuse,s.rejectSong=rejectSilence,true
        s.env.PlaySoundFile=function() return false end
        assert(not m:PlayQueue() and #m:Queue()==1)
        assert((s.stream==silence)==not rejectSilence)
        local attempts=s.attempts
        assert(m:Clear() and m:Enqueue(2) and m:Remove(1))
        fire("PLAYER_REGEN_DISABLED")
        fire("PLAYER_REGEN_ENABLED")
        fire("CVAR_UPDATE","Sound_MasterVolume")
        advance(90)
        s:check(nil,"stopped",rejectSilence and "Playback unavailable" or "Track unavailable")
        assert(s.attempts==attempts and #s.writes==0 and not s.overlap)
        s.refuse,s.rejectSong=false,false
        s.env.PlaySoundFile=play
        assert(m:Auto())
        s:check(1,"auto")
        assert(m:SetEnabled(false) and not s.stream and not s.strayStop)
    end
end

-- An unsuccessful power-off keeps its own recovery state until a retry.
-- Ordinary queue and category edits must not dismiss either failure.
do
    local s,m,fire=boot({native=true,prefs={enabled=true}})
    assert(m:SetVolume(51,true) and m:Stop() and s.stream==silence)
    local set=s.env.SetCVar
    s.denyStop=true
    s.env.SetCVar=function() return false end
    assert(not m:SetEnabled(false) and m:Enqueue(1))
    s:check(nil,"off","Cannot stop track")
    assert(m:State().retryRelease and s.stream==silence and m:Volume()==51)
    s.denyStop=false
    assert(not m:Stop() and m:Clear() and m:SetCategory("Boss",false))
    s:check(nil,"off","Volume unavailable")
    assert(m:State().retryRelease and not s.stream)
    s.env.SetCVar=set
    assert(m:SetEnabled(false) and m:Volume()==37 and not m:State().retryRelease)
    s:check(nil,"off")
    fire("PLAYER_LOGOUT")
    assert(#s.writes==2 and not s.strayStop)
end
print("PASS SpotiFight mixed ownership, quiet queue refusal and persistent power-off recovery")

-- The Music checkbox is separate from its volume. Only the player's explicit
-- confirmation enables it. Preserve Stop and respect other shared mute flags.
do
    local s,m,fire=boot({native=true,noLogin=true,prefs={enabled=true}})
    s.vars.Sound_EnableMusic="0"
    assert(m:ChannelOff() and not m:EnableChannel(true))
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    s:check(nil,"auto","Music is muted")
    assert(not m:EnableChannel() and not m:EnableChannel(false) and not m:EnableChannel(secret))
    assert(#s.writes==0 and m:EnableChannel(true))
    s:check(1,"auto")
    assert(not m:ChannelOff() and not m:EnableChannel(true))
    assert(#s.writes==1 and s.writes[1][1]=="Sound_EnableMusic" and s.writes[1][2]=="1")
    assert(s.vars.Sound_MusicVolume=="0.37" and #s.nativeStarts==1)
    assert(m:Stop())
    s.vars.Sound_EnableMusic="0"
    fire("CVAR_UPDATE","Sound_EnableMusic")
    assert(m:EnableChannel(true))
    s:check(nil,"stopped")
    s.vars.Sound_EnableMusic="0"
    s.vars.Sound_EnableAllSound="0"
    assert(not m:EnableChannel(true) and s.vars.Sound_EnableAllSound=="0")
    s:check(nil,"stopped","Music is muted")
    s.vars.Sound_EnableMusic="0"
    s.env.SetCVar=function() return false end
    assert(not m:EnableChannel(true) and m:ChannelOff())
    assert(m:SetEnabled(false) and not m:EnableChannel(true))
end

-- A new or corrupted profile is silent. No owner settings or queue are saved.
do
    local s,m,fire=boot({prefs={enabled="yes",Chill=false,Battle=0,other="kept"}})
    assert(not m:Prefs().enabled and not m:Prefs().Chill and m:Prefs().Battle and m:Prefs().Fanfare)
    assert(m:Prefs().other=="kept" and s.p.db.other=="preserved")
    assert(not m:SetEnabled(1) and not m:SetCategory("enabled",true))
    assert(m:Enqueue(1) and not m:PlayQueue() and not m:Play(1) and not m:Next() and not m:Auto())
    assert(not m:SetVolume(25,true) and m:Stop())
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    s:check(nil,"off")
    assert(#s.plays==0 and #s.writes==0 and #s.timers==0 and #m:Queue()==1 and not m:Prefs().queue)
    assert(#m:Tracks()==3 and m:Tracks()==m:Tracks())
    for i,name in ipairs({"Rested XP","Pull First","Loot Window"}) do
        local t=m:Tracks()[i]
        assert(t.id==i and t.title==name and t.artist=="The Innkeepers" and t.album=="One More Pull")
        assert(t.duration==({24,20,4.8})[i] and not t.localFile)
    end
end

-- Login order, hidden playback, duplicate events, re-entry and a single coda.
do
    local s,m,fire,advance=boot({noLogin=true,prefs={enabled=true}})
    fire("PLAYER_ENTERING_WORLD")
    assert(#s.plays==0 and not m:Play(1))
    fire("PLAYER_LOGIN")
    assert(#s.plays==0)
    fire("PLAYER_ENTERING_WORLD")
    fire("PLAYER_ENTERING_WORLD")
    fire("PLAYER_REGEN_ENABLED")
    s:check(1,"auto")
    assert(#s.plays==1 and s.plays[1].path==media.."Music\\Chill.ogg")
    advance(2)
    assert(m:State().elapsed==2 and not m:State().combat)
    s.echo=true
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_DISABLED")
    s.timers[1].fn()
    s:check(2,"auto")
    assert(m:State().combat and #s.plays==2 and s.stops[1]==101 and s.timers[1].off)
    advance(20)
    s:check(2,"auto")
    fire("PLAYER_REGEN_ENABLED")
    fire("PLAYER_REGEN_ENABLED")
    s:check(3,"auto")
    advance(1)
    fire("PLAYER_REGEN_DISABLED")
    s.timers[4].fn()
    s:check(2,"auto")
    fire("PLAYER_REGEN_ENABLED")
    advance(4.8)
    s:check(1,"auto")
    assert(#s.plays==7)
    for _,call in ipairs(s.plays) do assert(call.channel=="Music") end
    assert(m:Stop())
    local count=#s.stops
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    fire("PLAYER_LEAVING_WORLD")
    assert(not m:Play(2))
    fire("PLAYER_ENTERING_WORLD")
    advance(120)
    assert(#s.plays==7 and #s.stops==count and #s.writes==0)
    assert(m:Auto() and m:SetEnabled(false))
    s:check(nil,"off")
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    assert(#s.plays==8 and not m:Prefs().enabled)
end

-- Per-category transitions, including fanfare-only, never mistake login for a win.
do
    local s,m,fire,advance=boot({combat=true,prefs={enabled=true,Chill=false,Battle=false}})
    s:check(nil,"auto")
    assert(m:SetCategory("Battle",true))
    s:check(2,"auto")
    assert(m:SetCategory("Battle",false))
    fire("PLAYER_REGEN_ENABLED")
    s:check(3,"auto")
    advance(4.8)
    s:check(nil,"auto")
    assert(m:SetCategory("Chill",true))
    assert(m:SetCategory("Fanfare",false))
    s:check(1,"auto")
    fire("PLAYER_REGEN_DISABLED")
    s:check(nil,"auto")
    fire("PLAYER_REGEN_ENABLED")
    s:check(1,"auto")
    assert(m:SetCategory("Fanfare",true))
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    s:check(3,"auto")
    assert(m:SetCategory("Fanfare",false))
    s:check(1,"auto")
    assert(m:SetCategory("Chill",false) and m:Play(3))
    s:check(3,"manual")
    advance(4.8)
    s:check(nil,"auto")
    assert(#s.writes==0)
end

-- Queue order, manual library skips, wraparound, capacity and immediate callbacks.
do
    local s,m,fire,advance=boot()
    assert(m:SetEnabled(true) and m:Enqueue(2) and m:Enqueue(3))
    assert(m:PlayQueue(2) and #m:Queue()==1)
    s:check(3,"manual")
    advance(4.8)
    s:check(2,"manual")
    assert(m:Next() and m:Next())
    s:check(1,"manual")
    assert(m:Previous())
    s:check(3,"manual")
    advance(4.8)
    s:check(1,"auto")
    assert(m:Enqueue(3))
    advance(24)
    s:check(3,"manual")
    fire("PLAYER_REGEN_DISABLED")
    s:check(2,"auto")
    assert(m:Enqueue(1) and m:Next())
    s:check(1,"manual")
    assert(not m:Play(999) and not m:Remove(0) and not m:PlayQueue(-1))
    assert(not m:Enqueue(secret) and not m:PlayQueue(hidden))
    for i=1,100 do assert(m:Enqueue(1)) end
    local count=s.changes
    assert(not m:Enqueue(1) and #m:Queue()==100 and s.changes==count+1)
    s:check(1,"manual","Queue full")
    assert(m:Remove(1) and #m:Queue()==99 and m:Clear() and #m:Queue()==0)
    assert(m:SetEnabled(false))
    s:check(nil,"off")
end

-- Validate the importer boundary, including sparse rows and private Unicode tags.
local function localRow(i)
    return {kind="Chill",file="Chill/s_"..i.."-a.ogg",duration=.5,
        title="Préparation "..i,artist="夜",album="Tempo"}
end
-- Repeated previews never consume a queue entry, advance a mix or refresh UI.
do
    local s,m,fire,advance=boot({imports={localRow(1),localRow(2)}})
    local function preview(id)
        local changes,plays,stops,queued,timers=s.changes,#s.plays,#s.stops,#m:Queue(),#s.timers
        local track=m:Tracks()[id]
        assert(m:UpNext()==track and m:UpNext()==track)
        assert(s.changes==changes and #s.plays==plays and #s.stops==stops and #s.writes==0)
        assert(#m:Queue()==queued and #s.timers==timers)
    end
    assert(m:Enqueue(2))
    preview(nil)
    assert(m:SetEnabled(true))
    preview(2)
    s.p.db.hudEnabled=false
    preview(nil)
    s.p.db.hudEnabled=true
    assert(m:Clear())
    preview(5)
    advance(.5)
    s:check(5,"auto")
    fire("PLAYER_REGEN_DISABLED")
    preview(2)
    assert(m:Enqueue(1))
    preview(1)
    fire("PLAYER_REGEN_ENABLED")
    s:check(3,"auto")
    preview(4)
    advance(4.8)
    s:check(4,"auto")
    preview(1)
    assert(m:Play(3))
    preview(1)
    advance(4.8)
    s:check(1,"manual")
    preview(5)
    assert(m:SetCategory("Chill",false))
    preview(nil)
    assert(m:Enqueue(2) and m:Stop())
    preview(nil)
    assert(m:Play(1) and m:SetEnabled(false))
    preview(nil)
end
-- A rejected automatic file pauses until a gesture. Next must escape it.
do
    local s,m,_,advance=boot({imports={localRow(1),localRow(2),localRow(3)},prefs={enabled=true}})
    local play,rejections=s.env.PlaySoundFile,0
    s.env.PlaySoundFile=function(path,channel)
        if path:find("s_2-a.ogg",1,true) then rejections=rejections+1 return false end
        return play(path,channel)
    end
    s:check(4,"auto")
    assert(m:UpNext()==m:Tracks()[5])
    advance(.5)
    s:check(nil,"auto","Track unavailable")
    advance(60)
    assert(rejections==1 and #s.plays==1 and not m:UpNext() and m:Next())
    s:check(6,"auto")
    assert(m:UpNext()==m:Tracks()[4] and rejections==1)
    advance(.5)
    s:check(4,"auto")
    s.vars.Sound_MusicVolume="0"
    assert(not m:Next())
    s:check(nil,"auto","Music is muted")
    s.vars.Sound_MusicVolume="1"
    s.env.PlaySoundFile=play
    assert(m:Next())
    s:check(5,"auto")
end
do
    local imports={localRow(1),localRow(2),localRow(2)}
    imports[2].duration=600
    for _,bad in ipairs({"../a.ogg","Chill/../a.ogg","Chill/a.ogg.exe","Chill/x/y.ogg","Battle/abc.ogg",
        "Chill/"..string.rep("x",97)..".ogg","Chill/a.OGG","Chill/|T.ogg","Chill\\a.ogg"}) do
        local row=localRow(#imports+1)
        row.file=bad
        table.insert(imports,row)
    end
    for _,bad in ipairs({0/0,math.huge,-1,.49,600.01,"1",hidden,secret}) do
        local row=localRow(#imports+1)
        row.duration=bad
        table.insert(imports,row)
    end
    for _,bad in ipairs({"","\n","  ","|TWorld|t","\0ignored","\255","\192\128","\237\160\128",
        "\244\144\128\128",string.rep("a",512),secret,hidden}) do
        local row=localRow(#imports+1)
        row.album=bad
        table.insert(imports,row)
    end
    imports[96]=setmetatable({},{__index=function() error("unexpected metadata access") end})
    imports[97],imports[98],imports[99]=secret,hidden,false
    imports[100]=localRow(100)
    imports[101]=localRow(101)
    local s,m,_,advance=boot({imports=imports,prefs={enabled=true}})
    assert(#m:Tracks()==6 and m:Tracks()[4].localFile and m:Tracks()[4].artist=="夜")
    assert(#m:Mix("Chill")==3 and m:Mix("Battle")[1]==2 and m:Mix("Fanfare")[1]==3)
    s:check(4,"auto")
    assert(s.plays[1].path==media.."LocalMusic\\Chill\\s_1-a.ogg")
    advance(.5)
    s:check(5,"auto")
    assert(m:Previous() and m:Previous())
    s:check(6,"auto")
    assert(m:Next())
    s:check(4,"auto")
    assert(m:Play(1))
    s:check(1,"manual")
end

-- Respect other owners, confirmed writes only, readback, mute and capability loss.
do
    local s,m,fire,advance=boot()
    local get,count=s.env.GetCVar,0
    s.env.GetCVar=function(key) count=count+1 return get(key) end
    for i=1,30 do assert(not m:IsMuted()) end
    assert(count==4 and #s.writes==0 and s.changes==0)
    s.vars.Sound_EnableMusic="0"
    advance(.21)
    assert(m:IsMuted() and #s.plays==0 and #s.writes==0)
    assert(not m:SetEnabled(true))
    s.vars.Sound_EnableMusic="1"
    fire("CVAR_UPDATE","Sound_EnableMusic")
    assert(not m:IsMuted() and #s.plays==0 and #s.writes==0)
end
do
    local s,m,fire=boot({prefs={enabled=true}})
    local e=s.env
    assert(m:Volume()==37 and #s.writes==0)
    assert(not m:SetVolume(45) and not m:SetVolume(-1,true) and not m:SetVolume(100.5,true))
    assert(not m:SetVolume(secret,true) and not m:SetVolume(90,hidden) and #s.writes==0)
    assert(m:SetVolume(42,true))
    assert(#s.writes==1 and s.writes[1][1]=="Sound_MusicVolume" and m:Volume()==42)
    s.vars.Sound_MusicVolume=".71"
    fire("CVAR_UPDATE","SOUND_MUSICVOLUME")
    assert(m:Volume()==71 and #s.writes==1 and #s.plays==1)
    local get,set=e.GetCVar,e.SetCVar
    e.C_CVar={GetCVar=get,SetCVar=set}
    e.GetCVar,e.SetCVar=nil,nil
    assert(m:SetVolume(0,true))
    s:check(nil,"auto","Music is muted")
    assert(not m:Auto() and #s.plays==1)
    s.vars.Sound_EnableMusic="0"
    assert(m:SetVolume(80,true) and not m:Play(1))
    s.vars.Sound_EnableMusic="1"
    fire("CVAR_UPDATE","Sound_EnableMusic")
    assert(#s.plays==1 and m:Auto())
    e.C_CVar.SetCVar=function() end
    assert(not m:SetVolume(50,true) and m:Volume()==80)
    s:check(1,"auto","Volume unavailable")
    e.C_CVar.GetCVar=function() return hidden end
    assert(m:Volume()==nil and not m:SetVolume(70,true))
    e.C_CVar=nil
    assert(not m:SetEnabled(false) and #s.writes==3 and #s.stops==2)
    s:check(nil,"off","Volume unavailable")
    e.GetCVar,e.SetCVar=get,set
    assert(m:SetEnabled(false) and #s.writes==4 and m:Volume()==71)
end
do
    local s,m,fire,advance=boot()
    local e=s.env
    local play,stop=e.PlaySoundFile,e.StopSound
    e.StopSound=nil
    assert(not m:SetEnabled(true) and #s.plays==0)
    e.StopSound=stop
    e.PlaySoundFile=function() return false,777 end
    assert(m:Enqueue(3) and not m:PlayQueue() and #m:Queue()==1)
    e.PlaySoundFile=function() end
    assert(not m:PlayQueue() and m:State().error=="Track unavailable")
    e.PlaySoundFile=function() return true,secret end
    assert(not m:PlayQueue() and not m:SetEnabled(false))
    s:check(nil,"off","Cannot stop track")
    assert(m:Clear() and m:Enqueue(3))
    s:check(nil,"off","Cannot stop track")
    e.PlaySoundFile=play
    assert(not m:Play(2) and #s.stops==0 and #s.plays==0 and m:SetCategory("Chill",false))
    advance(4.8)
    s.p.Phone.tick()
    s:check(nil,"off")
    assert(m:SetEnabled(true))
    assert(m:PlayQueue())
    assert(m:SetCategory("Chill",true))
    fire("SOUNDKIT_FINISHED",secret)
    fire("SOUNDKIT_FINISHED",102)
    s:check(3,"manual")
    e.StopSound=function() return false end
    assert(not m:Play(1) and #s.plays==1)
    assert(not m:SetEnabled(false))
    s:check(3,"off","Cannot stop track")
    e.StopSound=stop
    assert(m:Stop() and s.stops[1]==101)
    s:check(nil,"off")
    assert(m:SetEnabled(true))
    fire("SOUNDKIT_FINISHED",102)
    s:check(nil,"stopped","Playback unavailable")
    advance(100)
    assert(#s.plays==2)
end

-- Never overlap a clip that outlives its metadata. Never stop a retired handle.
for _,playing in ipairs({true,false,secret}) do
    local s,m,fire,advance=boot({noLogin=true,prefs={enabled=true}})
    local checks=0
    s.env.C_Sound={IsPlaying=function(handle)
        assert(handle==101)
        checks=checks+1
        return playing
    end}
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD",true,false)
    fire("LOADING_SCREEN_DISABLED")
    for i=1,16 do advance(.25) s.p.Phone.tick() end
    assert(checks==1 and #s.plays==1 and #s.stops==0)
    if playing==false then s:check(nil,"stopped","Playback unavailable")
    else s:check(1,"auto") end
end
do
    local s,m,fire,advance=boot({prefs={enabled=true}})
    local e=s.env
    e.C_Sound={IsPlaying=function() return false end}
    assert(m:Next() and #s.stops==0)
    e.C_Sound.IsPlaying=function() return true end
    fire("SOUNDKIT_FINISHED",102)
    s:check(1,"auto")
    advance(54)
    assert(s.stops[1]==102 and #s.plays==3)
    local stop=e.StopSound
    e.StopSound=function() error("blocked") end
    advance(24)
    s:check(1,"auto","Cannot stop track")
    assert(#s.plays==3)
    e.StopSound=stop
    assert(m:Stop() and s.stops[2]==103)
    assert(m:Auto())
    fire("PLAYER_LOGOUT")
    assert(s.stops[3]==104 and not m:Play(2) and not m:SetVolume(50,true) and #s.writes==0)
end
do
    local s,m=boot()
    s.env.C_Timer.NewTimer=function() error("timer unavailable") end
    assert(not m:SetEnabled(true) and s.stops[1]==101)
    s:check(nil,"auto","Playback unavailable")
end
for _,key in ipairs({"compact","inactive","hudOff"}) do
    local s,m,fire=boot({prefs={enabled=true},[key]=true})
    fire("PLAYER_REGEN_DISABLED")
    assert(#s.plays==0 and not m:Play(1))
end
do
    local s,m,fire=boot({prefs={enabled=true}})
    s.p.Phone.tick()
    assert(#s.stops==0)
    s.p.db.hudEnabled=false
    s.p.Phone.tick()
    s.p.db.hudEnabled=true
    fire("PLAYER_REGEN_DISABLED")
    assert(#s.plays==1 and #s.stops==1)
    assert(m:Auto())
    s.p.db.phone.compact=true
    s.p.Phone.tick()
    s:check(nil,"stopped")
end
-- Native music is a loop with no sound handle. The duration timer hands off
-- exactly once, even when combat interrupts a cue or the zone changes.
local function preset(kind,index)
    local dir=kind=="OpenWorld" and "Openworld" or kind
    local id=string.rep(tostring(index),24)
    return {kind=kind,source="SMBHUD",artist="Test",album="Sample",title=kind.." "..index,duration=7,
        file=kind=="Fanfare" and "Fanfare/Fanfare_01_abcdef123456.ogg" or dir.."/t_"..id.."_q4_v3.ogg"}
end
local catalog={preset("Boss",1),preset("Dungeon",2),preset("OpenWorld",3),preset("Fanfare",4)}
local root="Interface\\AddOns\\SMBHUD\\Modules\\Music\\"
do
    local s,m,fire,advance=boot({native=true,imports=catalog})
    assert(not m:Prefs().enabled and not m:Prefs().mixWithWoW and not s.stream)
    assert(#m:Tracks()==7 and m:Mix("Battle")==m:Mix("Boss") and m:Mix("Chill")==m:Mix("OpenWorld"))
    assert(m:SetEnabled(true))
    s:check(6,"auto")
    assert(s.stream==root.."Music\\Openworld\\t_"..string.rep("3",24).."_q4_v3.ogg")
    assert(m:State().kind=="OpenWorld" and not m:State().dungeon)
    fire("SOUNDKIT_FINISHED")
    advance(7)
    assert(s.nativeStops==1 and #s.nativeStarts==2)
    s.zone="party"
    fire("ZONE_CHANGED_NEW_AREA")
    fire("PLAYER_ENTERING_WORLD")
    s:check(5,"auto")
    assert(m:State().dungeon and m:State().kind=="Dungeon" and #s.nativeStarts==3)
    fire("PLAYER_REGEN_DISABLED")
    s:check(4,"auto")
    assert(m:State().combat and m:State().kind=="Boss")
    fire("PLAYER_REGEN_ENABLED")
    s:check(7,"auto")
    assert(s.stream==root.."Media\\Fanfare_01_abcdef123456.ogg")
    assert(m:State().kind=="Fanfare" and m:UpNext()==m:Tracks()[5])
    local old=s.timers[#s.timers]
    advance(2)
    fire("PLAYER_REGEN_DISABLED")
    assert(old.off)
    old.fn()
    s:check(4,"auto")
    fire("PLAYER_REGEN_ENABLED")
    advance(7)
    s:check(5,"auto")
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    s.zone="none"
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(7,"auto")
    assert(m:UpNext()==m:Tracks()[6])
    advance(7)
    s:check(6,"auto")
    s.zone="raid"
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(5,"auto")
    s.zone=hidden
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(5,"auto")
    s.zone="pvp"
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(5,"auto")
    s.zone="arena"
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(5,"auto")
    s.zone="none"
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(6,"auto")
    fire("PLAYER_LEAVING_WORLD")
    assert(not s.stream)
    s.zone="scenario"
    fire("PLAYER_ENTERING_WORLD")
    assert(m:State().pending and not m:State().track)
    advance(2)
    s:check(5,"auto")
    assert(m:Stop() and s.stream==silence)
    fire("PLAYER_REGEN_DISABLED")
    fire("PLAYER_REGEN_ENABLED")
    assert(s.stream==silence and m:Auto() and m:SetEnabled(false))
    assert(not s.stream and not s.overlap and not s.strayStop and #s.nativeStarts==s.nativeStops)
    assert(#s.writes==0 and #s.plays==0 and #s.stops==0)
end

-- Old profiles and private imports retain their preferences and paths.
do
    local list={localRow(1),preset("Dungeon",2),preset("Boss",3)}
    list[3].kind,list[3].file,list[3].source="Battle","Battle/three.ogg",nil
    local s,m,fire=boot({native=true,imports=list,prefs={enabled=true,Chill=false,Battle=false,custom=8}})
    assert(not m:Prefs().OpenWorld and not m:Prefs().Dungeon and not m:Prefs().Boss)
    assert(m:Prefs().custom==8 and not s.stream and m:SetCategory("OpenWorld",true))
    assert(m:Prefs().Chill and not m:Prefs().Dungeon)
    assert(s.stream==media.."LocalMusic\\Chill\\s_1-a.ogg")
    s.zone="party"
    fire("ZONE_CHANGED_NEW_AREA")
    assert(not s.stream and m:SetCategory("Dungeon",true))
    s:check(5,"auto")
    fire("PLAYER_REGEN_DISABLED")
    assert(not s.stream and m:SetCategory("Battle",true))
    assert(m:Prefs().Boss and s.stream==media.."LocalMusic\\Battle\\three.ogg")
    assert(m:SetCategory("Fanfare",false))
    fire("PLAYER_REGEN_ENABLED")
    s:check(5,"auto")
    assert(m:SetCategory("Dungeon",false) and not s.stream and m:Prefs().OpenWorld)
    assert(m:Play(2))
    s.zone="none"
    fire("ZONE_CHANGED_NEW_AREA")
    s:check(2,"manual")
    fire("PLAYER_LOGOUT")
    assert(not s.stream and #s.writes==0)
end
do
    local invalid={}
    for _,file in ipairs({"Boss/../a.ogg","Boss/t_123_q4_v3.ogg","Dungeon/t_"..string.rep("1",24).."_q4_v3.ogg",
        "Fanfare/Fanfare_24_abcdef123456.ogg","Fanfare/Fanfare_01_abcdef.ogg","Fanfare/../CombatEnd.ogg"}) do
        local entry=preset(file:find("^Fanfare") and "Fanfare" or "Boss",1)
        entry.file=file
        table.insert(invalid,entry)
    end
    for _,source in ipairs({"external",secret,hidden}) do
        local entry=preset("Boss",1)
        entry.source=source
        table.insert(invalid,entry)
    end
    local s,m=boot({native=true,imports=invalid})
    assert(#m:Tracks()==3 and not s.stream)
end

-- Never silently mix. A missing API, refusal or mute must not start an
-- alternative player or write the user's audio preferences.
do
    local s,m,fire=boot({native=true})
    local e=s.env
    local play,stop=e.PlayMusic,e.StopMusic
    e.PlayMusic=nil
    assert(not m:SetEnabled(true) and #s.plays==0)
    e.PlayMusic,e.StopMusic=play,nil
    assert(not m:Auto() and not s.stream)
    e.StopMusic=stop
    s.vars.Sound_EnableMusic="0"
    assert(not m:Auto() and not s.stream and m:IsMuted())
    s.vars.Sound_EnableMusic="1"
    s.refuse=true
    assert(not m:Auto() and not s.stream and #s.plays==0)
    s.refuse=false
    assert(m:Auto())
    s.denyStop=true
    assert(not m:Next() and #s.nativeStarts==1)
    s:check(1,"auto","Cannot stop track")
    s.denyStop=false
    assert(m:Stop() and s.stream==silence and m:Auto())
    s.vars.Sound_EnableMusic="0"
    fire("CVAR_UPDATE","Sound_EnableMusic")
    assert(not s.stream and m:IsMuted() and s.nativeStops==3 and #s.writes==0)
    s.vars.Sound_EnableMusic="1"
    assert(m:Play(2) and m:SetMixWithWoW(true))
    assert(#s.plays==1 and not s.stream and m:Prefs().mixWithWoW)
    assert(m:SetMixWithWoW(false) and #s.stops==1 and s.stream)
    s:check(2,"manual")
    assert(m:SetEnabled(false) and not s.stream and not s.overlap and not s.strayStop)
    assert(m:SetMixWithWoW(true) and #s.plays==1 and not m:SetMixWithWoW(secret))
end

-- Native results outside the documented boolean or older void return
-- must never install a fake track, even if immediate cleanup also fails.
for _,value in ipairs({hidden,secret,0,""}) do
    local s,m,_,advance=boot({native=true})
    local play=s.env.PlayMusic
    function s.env.PlayMusic(path) play(path) return value end
    s.denyStop=true
    assert(not m:SetEnabled(true) and not m:State().silenced)
    s:check(nil,"auto","Cannot stop track")
    assert(m:Clear() and not m:SetEnabled(false) and m:State().retryRelease)
    s.denyStop=false
    assert(m:SetEnabled(false) and not s.stream and #s.writes==0)
    s:check(nil,"off")
    advance(50)
    assert(#s.nativeStarts==1 and s.nativeStops==1)
end
-- A later PlayMusic belongs to its caller. Stop, stale timers and logout
-- must leave it alone. Never compete for the SMBHUD audio lease.
do
    local s,m,fire,advance=boot({native=true,prefs={enabled=true}})
    local trackTimer=s.timers[#s.timers]
    s.env.PlayMusic("external")
    s:check(nil,"stopped","Playback unavailable")
    assert(trackTimer.off)
    advance(50)
    assert(m:Stop())
    fire("PLAYER_LOGOUT")
    assert(s.stream=="external" and s.nativeStops==0)
end
do
    local s,m,fire=boot({native=true})
    local busy=true
    s.env.SMBHUD={modules={Music={Instance={IsPlaying=function() return busy end}}}}
    assert(not m:SetEnabled(true) and not s.stream and not m:SetVolume(50,true))
    s:check(nil,"auto","SMBHUD is playing")
    busy=false
    assert(m:Auto() and s.stream)
    busy=true
    s.p.Phone.tick()
    assert(not s.stream and #s.writes==0)
    fire("PLAYER_LOGOUT")
end
print("PASS SpotiFight native music ownership, four contexts, library validation, queue, controls and audio fallback")
