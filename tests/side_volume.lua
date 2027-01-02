-- Lua 5.1. In-memory WoW settings, streams and events, no audio or network.
assert(_VERSION=="Lua 5.1")
local volume,channel="Sound_MusicVolume","Sound_EnableMusic"
local secret,hidden={},{}
local function boot(legacy)
    local s={vars={[volume]="0.376529",[channel]="1",Sound_EnableAllSound="1",Sound_MasterVolume="1"},
        writes={},plays=0,stops=0,changes=0}
    local env=setmetatable({},{__index=_G})
    env._G=env
    local p={Phone={active=true,mode="awake"},db={phone={}},media="fixture/"}
    function p.Phone:Tick(fn) self.tick=fn end
    function env.issecretvalue(v) return v==secret end
    function env.canaccessvalue(v) return v~=hidden end
    function env.CreateFrame()
        return {RegisterEvent=function() end,UnregisterEvent=function() end,
            SetScript=function(frame,key,fn)
                assert(key=="OnEvent")
                s.fire=function(...) fn(frame,...) end
            end}
    end
    function env.GetTime() return 0 end
    function env.IsInInstance() return false,"none" end
    env.C_Timer={NewTimer=function() return {Cancel=function() end} end}
    function env.PlayMusic(path) s.plays=s.plays+1 s.stream=path return true end
    function env.PlaySoundFile(path,key)
        s.plays=s.plays+1
        s.bus=key
        return true,17
    end
    function env.StopMusic() s.stops=s.stops+1 s.stream=nil end
    function env.StopSound() s.stops=s.stops+1 end
    local api=legacy and env or {}
    if not legacy then
        env.C_CVar=api
        function api.GetCVarInfo(key)
            return s.vars[key],"1",false,false,false,false,false
        end
    end
    function api.GetCVar(key) return s.vars[key] end
    function api.SetCVar(key,value)
        table.insert(s.writes,key)
        s.vars[key]=value
        s.fire("CVAR_UPDATE",key)
        if not legacy then return true end
    end
    setfenv(assert(loadfile("iPeel/Music.lua")),env)("iPeel",p)
    local m=p.music
    function m.onChange() s.changes=s.changes+1 end
    function s:step(direction,expected,reason)
        local count=#self.writes
        local value,issue=m:StepVolume(direction)
        assert(value==expected and issue==reason,tostring(value).." / "..tostring(issue))
        assert(#self.writes<=count+1)
        if #self.writes>count then assert(self.writes[count+1]==volume) end
    end
    s.fire("PLAYER_LOGIN")
    s.fire("PLAYER_ENTERING_WORLD")
    return s,m,p,api,env
end

local unavailable="Volume unavailable"
for _,legacy in ipairs({false,true}) do
    local s,m,p=boot(legacy)
    assert(m:Volume()==38 and not m:State().enabled and s.changes==0)
    s:step(1,43)
    assert(tonumber(s.vars[volume])==.426529)
    p.Phone.mode="dock"
    s:step(-1,38)
    assert(tonumber(s.vars[volume])==.376529)
    s.vars[volume]="0.98"
    s:step(1,100)
    s:step(1,100)
    s.vars[volume]="0.02"
    s:step(-1,0)
    s:step(-1,0)
    assert(#s.writes==4 and s.changes==4 and m:IsMuted())
    s.vars[channel]="0"
    s:step(1,5)
    assert(m:IsMuted() and not m:State().enabled and s.vars[channel]=="0")
    s.fire("PLAYER_LOGOUT")
    assert(m:Volume()==5 and #s.writes==5 and s.plays==0 and s.stops==0)
end

-- Both playback paths share Music. No stop or restart even at zero or
-- on a delayed CVar echo. A later temporary edit restores the rocker value.
for _,mix in ipairs({true,false}) do
    local s,m,_,api=boot()
    if mix then api.GetCVarInfo=nil end
    assert(m:SetMixWithWoW(mix) and m:SetEnabled(true) and m:Enqueue(2))
    if mix then assert(s.bus=="Music") else assert(s.stream and not s.bus) end
    local track=m:State().track
    assert(track and m:SetVolume(5,true))
    assert(not m:IsMuted())
    s:step(-1,0)
    assert(s.vars[volume]=="0" and m:IsMuted())
    s.fire("CVAR_UPDATE","SOUND_MUSICVOLUME")
    assert(m:IsMuted() and m:State().track==track)
    s:step(1,5)
    s.fire("CVAR_UPDATE",volume)
    assert(tonumber(s.vars[volume])==.05 and not m:IsMuted() and m:State().track==track)
    assert(#m:Queue()==1 and s.plays==1 and s.stops==0)
    assert(m:SetVolume(35,true) and m:SetEnabled(false))
    assert(m:Volume()==5 and s.stops==1)
end
do
    local s,m=boot()
    s.vars[volume]="0"
    assert(not m:SetEnabled(true) and m:IsMuted() and m:State().error=="Music is muted")
    s:step(1,5)
    assert(not m:IsMuted() and not m:State().error and s.plays==0)
    assert(m:Auto() and m:State().track and s.plays==1)
end
do
    local s,m=boot()
    s.vars[channel]="0"
    assert(not m:SetEnabled(true) and m:EnableChannel(true) and m:SetVolume(20,true))
    assert(m:Stop() and m:State().silenced)
    local plays,stops=s.plays,s.stops
    s:step(1,25)
    assert(s.plays==plays and s.stops==stops and m:State().silenced)
    assert(m:SetEnabled(false) and m:Volume()==25 and m:ChannelOff())
    assert(#s.writes==4 and s.writes[4]==channel)
end

-- Invalid inputs and absent, locked, secure or unreadable capabilities.
do
    local s,m,p,api,env=boot()
    for _,bad in ipairs({false,2,0,1.5,secret,hidden,"1",0/0}) do s:step(bad,nil,unavailable) end
    env.SMBHUD={modules={Music={Instance={IsPlaying=function() return true end}}}}
    s:step(1,nil,"SMBHUD is playing")
    env.SMBHUD=nil
    p.Phone.mode="off"
    s:step(1,nil,unavailable)
    p.Phone.mode="awake"
    p.db.phone.compact=true
    s:step(1,nil,unavailable)
    p.db.phone.compact=false
    s.fire("PLAYER_LEAVING_WORLD")
    s:step(1,nil,unavailable)
    s.fire("PLAYER_ENTERING_WORLD")
    for _,bad in ipairs({"",false,"oops",secret,hidden,-.01,1.01,0/0,math.huge}) do
        s.vars[volume]=bad
        s:step(1,nil,unavailable)
    end
    s.vars[volume]="0.5"
    for i=5,7 do
        local fields={"0.5","1",false,false,false,false,false}
        api.GetCVarInfo=function() return unpack(fields) end
        for _,flag in ipairs({true,secret,hidden}) do
            fields[i]=flag
            s:step(1,nil,unavailable)
        end
    end
    api.GetCVarInfo=function() error("denied") end
    s:step(1,nil,unavailable)
    api.GetCVarInfo=nil
    api.SetCVar=nil
    s:step(1,nil,unavailable)
    api.GetCVar=function() error("denied") end
    s:step(1,nil,unavailable)
    api.GetCVar=nil
    s:step(1,nil,unavailable)
    assert(#s.writes==0 and s.changes==0)
end
do
    local s,m,_,api=boot()
    assert(m:SetEnabled(true) and m:SetVolume(30,true))
    local set=api.SetCVar
    for _,refusal in ipairs({function() return false end,function() return secret end,
        function() error("denied") end,function() return true end}) do
        api.SetCVar=refusal
        s:step(1,nil,unavailable)
    end
    assert(m:Volume()==30)
    api.SetCVar=set
    assert(m:SetEnabled(false) and tonumber(s.vars[volume])==.376529)
end
print("PASS phone rocker, both SpotiFight paths, CVar readback and independent restoration")
