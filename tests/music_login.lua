-- Lua 5.1. Simulate login and the zone soundtrack without opening audio files.
assert(_VERSION=="Lua 5.1")
local media="Interface\\AddOns\\iPeel\\Media\\"
local first=media.."LocalMusic\\Chill\\first.ogg"
local second=media.."LocalMusic\\Chill\\second.ogg"
local silence=media.."Silence.ogg"

local function login(options)
    local o=options or {}
    local env=setmetatable({},{__index=_G})
    env._G=env
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),env)()
    local p=env.P
    p.media=media
    p.db={music={enabled=not o.off,mixWithWoW=false},phone={off=true}}
    p.Phone={active=true,mode="off"}
    function p.Phone:Tick(fn) self.tick=fn end
    p.localMusic={}
    for i,name in ipairs({"first","second"}) do
        p.localMusic[i]={kind="Chill",title=name,artist="Test",album="Fixture",
            file="Chill/"..name..".ogg",duration=120}
    end
    local s={p=p,env=env,fire=env.fire,loading=not o.noScreen,requests={},writes=0,stops=0,
        vars={Sound_EnableMusic="1",Sound_EnableAllSound="1",Sound_MusicVolume=".37",Sound_MasterVolume=".42"}}
    if o.mute then s.vars[o.mute]="0" end
    function env.GetCVar(key) return s.vars[key] end
    function env.SetCVar() s.writes=s.writes+1 end
    function env.PlaySoundFile() s.unexpectedMix=true return false end
    function env.PlayMusic(path)
        if path=="foreign" then s.stream=path return end
        if path~=silence then
            table.insert(s.requests,path)
            if #s.requests<=(o.reject or 0) then return false end
        end
        -- A request during the loading screen returns void and leaves no
        -- audible song. The zone takes the channel before the player arrives.
        if not s.loading then
            if s.stream then s.overlap=true end
            s.stream=path
            if o.ack then return true end
        end
    end
    function env.StopMusic() s.stops=s.stops+1 s.stream=nil end
    function env.hooksecurefunc(key,hook)
        local original=env[key]
        env[key]=function(...)
            local result=original(...)
            hook(...)
            return result
        end
    end
    local timer=env.C_Timer.NewTimer
    function env.C_Timer.NewTimer(delay,fn)
        if delay<10 then s.wake=fn end
        return timer(delay,fn)
    end
    function s:wait(seconds)
        for i=1,seconds*8 do
            env.advance(.125)
            p.Phone.tick()
        end
        assert(self.writes==0 and #ui.sends==0 and not self.unexpectedMix and not self.overlap,
            "unexpected write, chat, mixing or overlap")
    end
    function s:finishLoading()
        self.loading=false
        self.fire("LOADING_SCREEN_DISABLED")
    end
    function s:idle()
        for i=1,30 do
            self.fire("LOADING_SCREEN_DISABLED")
            self.fire("PLAYER_ENTERING_WORLD",false,false)
            self.fire("ZONE_CHANGED_NEW_AREA")
            self.fire("CVAR_UPDATE","Sound_MusicVolume")
            self:wait(1)
        end
    end
    setfenv(assert(loadfile("iPeel/Music.lua")),env)("iPeel",p)
    s.m=p.music
    s.fire("PLAYER_LOGIN")
    if s.loading then s.fire("LOADING_SCREEN_ENABLED") end
    s.fire("PLAYER_ENTERING_WORLD",true,false)
    return s,s.m
end

for _,seconds in ipairs({6,31}) do
    local s,m=login()
    s:wait(seconds)
    local state=m:State()
    assert(not state.track and state.pending and #s.requests==0,"loading screen swallowed the initial song")
    s:finishLoading()
    s:wait(4)
    assert(s.stream==first and #s.requests==1 and not m:State().pending)
    assert(m:State().track==m:Tracks()[4] and m:State().unconfirmed and m:State().elapsed<=4)
    s:idle()
    assert(#s.requests==1 and s.stops==0 and m:State().elapsed>=30,"startup kept interrupting a valid stream")
    assert(m:Next() and s.stream==second)
end

-- A late instance classification can replace the initial open-world mix.
-- The Dungeon mix falls back to these same fixture songs.
do
    local s,m=login()
    s.env.live=true
    s.fire("ZONE_CHANGED_NEW_AREA")
    s.fire("PLAYER_ENTERING_WORLD",false,false)
    s:wait(3)
    assert(#s.requests==0 and m:State().pending,"zone change bypassed loading")
    s:finishLoading()
    s:wait(4)
    assert(s.stream==first and #s.requests==1 and m:State().kind=="Dungeon")
end
do
    local s,m=login()
    s.fire("PLAYER_REGEN_DISABLED")
    s:wait(3)
    assert(#s.requests==0 and m:State().pending,"combat bypassed loading")
    s:finishLoading()
    s:wait(4)
    assert(#s.requests==1 and m:State().kind=="Boss" and m:State().track==m:Tracks()[2])
end

-- One more readiness check when the client is still entering the world.
for _,arrives in ipairs({true,false}) do
    local s,m=login({ack=true})
    local checks=0
    function s.env.IsPlayerInWorld()
        checks=checks+1
        return arrives and checks>1
    end
    s:finishLoading()
    s:wait(1.25)
    assert(checks==1 and #s.requests==0 and m:State().pending and not m:State().track)
    s:wait(5)
    assert(checks==2 and not m:State().pending)
    if arrives then
        assert(#s.requests==1 and s.stream==first and not m:State().unconfirmed)
    else
        assert(#s.requests==0 and m:State().error and not m:State().track)
    end
end

-- With no loading event, fall back once. Late loading signals can suggest
-- a lost request, but must never keep restarting the soundtrack.
for _,scenario in ipairs({"late close","late pair","settled"}) do
    local s,m=login({noScreen=true})
    assert(m:State().pending and not m:State().track and #s.requests==0)
    s:wait(4)
    assert(s.stream==first and #s.requests==1 and not m:State().pending)
    assert(m:Enqueue(3))
    local expected=scenario=="settled" and 1 or 2
    if scenario=="late close" then
        s.stream=nil
    elseif scenario=="late pair" then
        s.loading=true
        s.fire("LOADING_SCREEN_ENABLED")
        s.stream=nil
        s:wait(7)
        assert(m:State().pending and not m:State().track and #s.requests==1)
    else
        s:wait(7)
    end
    s:finishLoading()
    s:wait(4)
    assert(s.stream==first and #s.requests==expected and m:Queue()[1]==3)
    s:idle()
    assert(s.stream==first and #s.requests==expected and m:State().elapsed>=30)
    assert(m:Clear() and m:Next() and s.stream==second)
end

-- Stop during loading defers only the silence request. Never resume a song.
for _,action in ipairs({"stop","off","foreign","logout","channel"}) do
    local s,m=login()
    assert(m:Stop() and not m:State().silenced and not m:State().pending)
    if action=="off" then assert(m:SetEnabled(false))
    elseif action=="foreign" then s.env.PlayMusic("foreign")
    elseif action=="logout" then s.fire("PLAYER_LOGOUT")
    elseif action=="channel" then
        s.vars.Sound_EnableMusic="0"
        s.fire("CVAR_UPDATE","Sound_EnableMusic")
    end
    s:finishLoading()
    s:idle()
    assert(#s.requests==0 and not m:State().track and s.stops==0)
    assert(s.stream==(action=="stop" and silence or action=="foreign" and "foreign" or nil))
    assert(m:State().silenced==(action=="stop"))
end

-- A definite refusal may be retried once without advancing the mix cursor.
local function refused(reject)
    local s,m=login({reject=reject})
    s:finishLoading()
    for i=1,32 do
        s:wait(.125)
        if #s.requests>0 then break end
    end
    assert(#s.requests==1 and s.requests[1]==first and not s.stream)
    assert(m:State().pending and not m:State().track,"the refusal was reported as an active song")
    return s,m
end
for _,reject in ipairs({1,99}) do
    local s,m=refused(reject)
    s:wait(4)
    assert(#s.requests==2 and s.requests[2]==first and not m:State().pending)
    if reject==1 then
        assert(s.stream==first and m:State().track==m:Tracks()[4] and not m:State().error)
    else
        assert(not s.stream and not m:State().track and m:State().error)
    end
    s:idle()
    assert(#s.requests==2 and s.stops==0,"retry budget reset by an unrelated notification")
end

-- Cancel both the initial delay and the one permitted retry. A timer
-- already dispatched just before cancellation must still be harmless.
local actions={"stop","off","manual","auto","mute","foreign","suite","compact","leave","logout"}
for _,retry in ipairs({false,true}) do
    for _,action in ipairs(actions) do
        local s,m
        if retry then s,m=refused(1)
        else s,m=login() s:finishLoading() end
        local stale=assert(s.wake,"missing pending timer")
        assert(m:State().pending and m:Enqueue(3))
        if action=="stop" then assert(m:Stop() and s.stream==silence)
        elseif action=="off" then assert(m:SetEnabled(false))
        elseif action=="manual" then assert(m:Play(5) and s.stream==second and m:State().mode=="manual")
        elseif action=="auto" then assert(m:Auto() and s.stream)
        elseif action=="foreign" then s.env.PlayMusic("foreign")
        elseif action=="leave" then s.fire("PLAYER_LEAVING_WORLD")
        elseif action=="logout" then s.fire("PLAYER_LOGOUT")
        elseif action=="suite" then
            s.env.SMBHUD={modules={Music={Instance={IsPlaying=function() return true end}}}}
            s:wait(.125)
            s.env.SMBHUD=nil
        elseif action=="compact" then
            s.p.db.phone.compact=true
            s:wait(.125)
            s.p.db.phone.compact=false
        elseif action=="mute" then
            s.vars.Sound_MasterVolume="0"
            s.fire("CVAR_UPDATE","Sound_MasterVolume")
            assert(m:IsMuted() and not m:State().pending)
            s.vars.Sound_MasterVolume=".42"
            s.fire("CVAR_UPDATE","Sound_MasterVolume")
        end
        assert(not m:State().pending,"startup still pending after "..action)
        local stream,count,stops=s.stream,#s.requests,s.stops
        stale()
        s:wait(8)
        assert(not m:State().pending and s.stream==stream and #s.requests==count and s.stops==stops,
            "stale startup survived "..action)
        assert(m:Prefs().enabled==(action~="off") and m:Queue()[1]==3)
    end
end

for _,key in ipairs({"Sound_MasterVolume","Sound_EnableAllSound","Sound_EnableMusic","Sound_MusicVolume",false}) do
    local s,m=login({mute=key,off=not key})
    s:finishLoading()
    s:wait(8)
    assert(not m:State().track and not m:State().pending and #s.requests==0 and s.stops==0)
    assert(m:Prefs().enabled==(key~=false) and (not key or m:IsMuted()))
end
print("PASS SpotiFight login readiness, zone takeover, bounded retry, mute and stale callbacks")
