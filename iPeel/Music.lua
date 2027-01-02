-- SpotiFight has its own playback lifetime. Closing iPeel does not stop a mix.
local _,P=...
local M={}
P.music=M

local function readable(v)
    return (not issecretvalue or not issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v))
end
local function number(v)
    return readable(v) and type(v)=="number" and v==v and math.abs(v)<math.huge
end
local function plain(v)
    return readable(v) and type(v)=="table" and (not canaccesstable or canaccesstable(v))
end
local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,v=pcall(fn,...)
    if ok and readable(v) then return v end
end

-- Keep display metadata separate from paths. Reject broken UTF-8, control
-- bytes and WoW markup before handing private text to a font string.
local function text(s)
    if not readable(s) or type(s)~="string" or #s>=512 or not s:find("%S")
        or s:find("[%z\1-\31\127|]") then return end
    local i=1
    while i<=#s do
        local b=s:byte(i)
        if b<128 then i=i+1
        else
            if b<194 or b>244 then return end
            local n=b<224 and 1 or b<240 and 2 or 3
            if i+n>#s then return end
            for k=i+1,i+n do
                local c=s:byte(k)
                if c<128 or c>191 then return end
            end
            local c=s:byte(i+1)
            if b==194 and c<160 or b==224 and c<160 or b==237 and c>=160
                or b==240 and c<144 or b==244 and c>=144 then return end
            i=i+n+1
        end
    end
    return s
end

local tracks,paths,queue={},{},{}
local mixes={OpenWorld={},Dungeon={},Boss={},Fanfare={}}
local aliases={Chill="OpenWorld",Battle="Boss",Openworld="OpenWorld"}
local function canonical(kind) return aliases[kind] or kind end
local function add(kind,title,artist,album,file,duration,imported,path)
    local id=#tracks+1
    tracks[id]={id=id,kind=kind,title=title,artist=artist,album=album,
        file=file,duration=duration,localFile=imported}
    paths[id]=path or P.media.."Music\\"..file
    if imported then table.insert(mixes[canonical(kind)],id) end
end
local function sample(kind,title,duration)
    add(kind,title,"The Innkeepers","One More Pull",kind..".ogg",duration,false)
end
sample("Chill","Rested XP",24)
sample("Battle","Pull First",20)
sample("Fanfare","Loot Window",4.8)

-- An optional private index can point at the player's existing SMBHUD
-- library. Rebuild the full path from its known layout and exact file IDs.
local library="Interface\\AddOns\\SMBHUD\\Modules\\Music\\"
local function importPath(kind,file,source)
    if not readable(file) or type(file)~="string" or #file>#kind+101 or not readable(source) then return end
    if source==nil then
        if file:match("^"..kind.."/[A-Za-z0-9_-]+%.ogg$") then
            return P.media.."LocalMusic\\"..file:gsub("/","\\")
        end
    elseif source=="SMBHUD" then
        if kind=="Fanfare" then
            local n,id=file:match("^Fanfare/Fanfare_(%d%d)_([0-9a-f]+)%.ogg$")
            if id and #id==12 and tonumber(n)>=1 and tonumber(n)<=23 then
                return library.."Media\\"..file:sub(9)
            end
        elseif kind=="OpenWorld" or kind=="Openworld" or kind=="Dungeon" or kind=="Boss" then
            local folder=kind=="OpenWorld" and "Openworld" or kind
            local id=file:match("^"..folder.."/t_([0-9a-f]+)_q4_v3%.ogg$")
            if id and #id==24 then return library.."Music\\"..file:gsub("/","\\") end
        end
    end
end
if plain(P.localMusic) then
    local seen={}
    for i=1,100 do
        local row=rawget(P.localMusic,i)
        if plain(row) then
            local kind,file,duration=rawget(row,"kind"),rawget(row,"file"),rawget(row,"duration")
            local path=readable(kind) and type(kind)=="string" and mixes[canonical(kind)]
                and importPath(kind,file,rawget(row,"source"))
            if path and not seen[path:lower()] and number(duration) and duration>=.5 and duration<=600 then
                local title,artist,album=text(rawget(row,"title")),text(rawget(row,"artist")),text(rawget(row,"album"))
                if title and artist and album then
                    seen[path:lower()]=true
                    add(kind=="Openworld" and "OpenWorld" or kind,title,artist,album,file,duration,true,path)
                end
            end
        end
    end
end
-- Built-ins remain in the library. A personal mix replaces its own sample.
for i=1,3 do
    local list=mixes[canonical(tracks[i].kind)]
    if #list==0 then list[1]=i end
end
if #mixes.Dungeon==0 then mixes.Dungeon=mixes.OpenWorld end
function M:Tracks() return tracks end
function M:Mix(kind) return mixes[canonical(kind)] end
function M:Queue() return queue end

local defaults={enabled=false,mixWithWoW=false,Chill=true,Battle=true,Fanfare=true}
local migrated={OpenWorld="Chill",Dungeon="Chill",Boss="Battle"}
function M:Prefs()
    local db=P.db
    local prefs=db and db.music
    if not plain(prefs) then
        prefs={}
        if db then db.music=prefs end
    end
    for k,v in pairs(defaults) do
        if not readable(prefs[k]) or type(prefs[k])~="boolean" then prefs[k]=v end
    end
    for k,old in pairs(migrated) do
        if not readable(prefs[k]) or type(prefs[k])~="boolean" then prefs[k]=prefs[old] end
    end
    return prefs
end

local entered,combat,stopped,dungeon=false,false,false,false
local function context()
    return combat and "Boss" or dungeon and "Dungeon" or "OpenWorld"
end
local function insideDungeon()
    local ok,inside,kind=pcall(IsInInstance)
    if not ok or not readable(inside) or not readable(kind) then return dungeon end
    if inside==false then return false end
    if inside~=true or type(kind)~="string" then return dungeon end
    -- Use the instance mix between pulls and between fights in instanced PvP.
    return kind~="" and kind~="none"
end
local current,problem
-- A world entry is not a playing track. Keep only one cancellable request
-- while the client finishes loading its zone soundtrack.
local startup,loading
local function cancelStartup()
    local job=startup
    startup=nil
    if job and job.timer then job.timer:Cancel() end
end
-- A temporary Stop belongs to this login, never to the saved On switch.
-- A silent override is not a song and has no queue position or deadline.
local hold,quiet,controlling=false,false,false
local borrowed,writing={},false
local retryRelease,holdProblem
local blockedUntil=0
local cursor={}
local function accessible()
    return P.db and P.db.hudEnabled~=false and P.Phone.active and not (P.db.phone and P.db.phone.compact)
end
local function change(ok,err)
    problem=err
    if M.onChange then M.onChange() end
    return ok
end
-- Queue edits may clear a transient notification. They never settle an
-- outstanding obligation to stop a stream or restore the Music controls.
local function releaseProblem()
    if not retryRelease then return end
    if current or quiet or GetTime()<blockedUntil then return "Cannot stop track" end
    if next(borrowed) then return "Volume unavailable" end
end
function M:State()
    local mode=not self:Prefs().enabled and "off" or stopped and "stopped"
        or current and current.manual and "manual" or "auto"
    local pending=releaseProblem()
    local err=pending or holdProblem or problem
    if quiet=="unknown" or current and current.interrupted then err="Cannot stop track"
    elseif GetTime()<blockedUntil then err=mode=="off" and "Cannot stop track" or err or "Playback unavailable"
    elseif not current and not quiet and err=="Cannot stop track" then err=nil end
    return {track=current and current.track,mode=mode,combat=combat,error=err,dungeon=dungeon,enabled=mode~="off",
        retryRelease=pending~=nil,silenced=quiet==true,pending=startup~=nil,
        unconfirmed=current and current.unconfirmed or false,
        kind=current and current.kind or context(),
        elapsed=current and math.max(0,math.min(GetTime()-current.start,current.track.duration)) or 0}
end

local volumeKey,channelKey="Sound_MusicVolume","Sound_EnableMusic"
local function cvar(key)
    local value=read(C_CVar and C_CVar.GetCVar or GetCVar,key)
    if type(value)=="string" or type(value)=="number" then return tonumber(value) end
end
function M:Volume()
    local v=cvar(volumeKey)
    if number(v) and v>=0 and v<=1 then return math.floor(v*100+.5) end
end
-- Only confirmed edits can borrow a shared Music control. Keep the original
-- precision in memory, never in SavedVariables. Relinquish an externally
-- changed control independently, even if its update event has yet to arrive.
local function matches(a,b)
    return number(a) and number(b) and math.abs(a-b)<.000001
end
local function observe(key)
    local value=cvar(key)
    local entry=borrowed[key]
    if entry and number(value) and not matches(value,entry.applied) then borrowed[key]=nil end
    return value
end
local function write(key,value)
    local set=C_CVar and C_CVar.SetCVar or SetCVar
    if writing or type(set)~="function" then return false end
    writing=true
    local ok,result=pcall(set,key,tostring(value))
    writing=false
    if not ok or not readable(result) or result==false then return false end
    local actual=cvar(key)
    return matches(actual,value),actual
end
local function borrow(key,value)
    local before=observe(key)
    if not number(before) or before<0 or before>1 then return false end
    if matches(before,value) then return true end
    if not write(key,value) then return false end
    controlling=true
    local original=borrowed[key] and borrowed[key].original or before
    if matches(original,value) then borrowed[key]=nil
    else borrowed[key]={original=original,applied=value} end
    return true
end
local function restore(key)
    if not borrowed[key] then return true end
    local value=observe(key)
    local entry=borrowed[key]
    if not entry then return true end
    if not number(value) or not write(key,entry.original) then return false end
    borrowed[key]=nil
    return true
end
local muteStatus,muteChecked,rockerLevel
local function muted()
    muteStatus=cvar(volumeKey)==0 or cvar(channelKey)==0
        or cvar("Sound_EnableAllSound")==0 or cvar("Sound_MasterVolume")==0
    muteChecked=GetTime()
    return muteStatus
end
-- Idle redraws share one reading per phone tick. Actual playback and CVar
-- events always refresh the snapshot immediately.
function M:IsMuted()
    if muteChecked and GetTime()-muteChecked<.2 then return muteStatus end
    return muted()
end

-- The installed SMBHUD player uses Dialog and Ambience and leases the Music
-- volume while playing. Never force those controls, or stop its handles.
local function otherPlayer()
    local modules=plain(SMBHUD) and rawget(SMBHUD,"modules")
    local music=plain(modules) and rawget(modules,"Music")
    local player=plain(music) and rawget(music,"Instance")
    return plain(player) and read(rawget(player,"IsPlaying"),player)==true
end

-- PlayMusic replaces zone music and loops until stopped. It has no private
-- handle. Relinquish ownership if another addon takes over the music stream.
-- Watch even in mixed mode: our handle can coexist with an independent
-- stream, but temporary Stop must never replace that stream with silence.
local watching,ownCall,foreign=false,false,false
local silence,handoff
local function musicCall(fn,...)
    ownCall=true
    local ok,result=pcall(fn,...)
    ownCall=false
    return ok,result
end
local function externalMusic(playing)
    if ownCall then return end
    local wasPlaying=foreign or quiet
    foreign=playing
    if playing and startup and not M:Prefs().mixWithWoW then
        cancelStartup()
        stopped=true
        return change(false,"Playback unavailable")
    end
    if hold and not current then
        if not playing and not wasPlaying then return end
        quiet,hold=false,true
        holdProblem="Playback unavailable"
        -- An owner may stop one song and start another in the same frame.
        -- Wait for that handoff, then try once if the player still wants Stop.
        local pending={}
        handoff=pending
        if not playing then
            read(C_Timer and C_Timer.NewTimer,.2,function()
                if handoff==pending and hold and stopped and not foreign and not quiet and not current
                    and entered and accessible() and M:Prefs().enabled then change(silence()) end
            end)
        end
        return change(false,holdProblem)
    end
    if not quiet and not (current and current.native) then return end
    if current and current.timer then current.timer:Cancel() end
    current=nil
    quiet,hold,holdProblem=false,false,nil
    stopped=true
    change(false,"Playback unavailable")
end
local function watchMusic()
    if watching or type(hooksecurefunc)~="function" then return end
    watching=true
    pcall(hooksecurefunc,"PlayMusic",function() externalMusic(true) end)
    pcall(hooksecurefunc,"StopMusic",function() externalMusic(false) end)
end

-- Invalidate callbacks before StopSound, which may emit a synchronous event.
-- After an ambiguous play result, wait out the clip without guessing a handle.
local function release()
    cancelStartup()
    if GetTime()<blockedUntil then return false,"Cannot stop track" end
    if quiet then
        local stream=quiet
        quiet=false
        local ok,result=musicCall(StopMusic)
        if not ok or not readable(result) or result==false then
            quiet=stream
            return false,"Cannot stop track"
        end
    end
    local item=current
    if not item then return true end
    current=nil
    local playing
    if not item.native then playing=read(C_Sound and C_Sound.IsPlaying,item.handle) end
    if item.native or playing==true or (playing~=false and GetTime()<item.deadline) then
        local ok,result
        if item.native then ok,result=musicCall(StopMusic)
        else ok,result=pcall(StopSound,item.handle) end
        if not ok or not readable(result) or result==false then
            item.interrupted=true
            current=item
            return false,"Cannot stop track"
        end
    end
    if item.timer then item.timer:Cancel() end
    return true
end
-- StopMusic alone hands the stream back to zone music. A silent local
-- PlayMusic loop keeps both scores quiet without touching effects, volume,
-- the Music checkbox or a timer. Never compete with another music owner.
local function claimSilence()
    if quiet=="unknown" then return false,"Cannot stop track" end
    if quiet then return true end
    if foreign then return true,"Playback unavailable" end
    if otherPlayer() then hold="SMBHUD" return false,"SMBHUD is playing" end
    local channel=cvar(channelKey)
    if channel==0 then hold="channel" return true end
    -- A loading screen can discard the silent override just like a song.
    -- Remember Stop, but do not claim that the zone is already quiet.
    if loading then hold="loading" return true end
    hold=true
    if channel~=1 or type(PlayMusic)~="function" or type(StopMusic)~="function" then
        return false,"Playback unavailable"
    end
    watchMusic()
    local ok,result=musicCall(PlayMusic,P.media.."Silence.ogg")
    if not ok or not readable(result) or result==false then return false,"Playback unavailable" end
    quiet=true
    return true
end
silence=function()
    handoff=nil
    local ok,err=claimSilence()
    holdProblem=err
    return ok,err
end
local function relinquish()
    hold,controlling,holdProblem,handoff=false,false,nil,nil
    local ok,err=release()
    local channel=restore(channelKey)
    local volume=restore(volumeKey)
    retryRelease=not (ok and channel and volume)
    muteChecked=nil
    if not ok then return change(false,err) end
    if not channel or not volume then return change(false,"Volume unavailable") end
    return change(true)
end
local complete
local function start(id,manual,kind)
    local prefs=M:Prefs()
    if not prefs.enabled then return false end
    if not number(id) or not tracks[id] then return false,"Track unavailable" end
    if not entered or not accessible() or not C_Timer or type(C_Timer.NewTimer)~="function" then
        return false,"Playback unavailable"
    end
    local ok,err=release()
    if not ok then return false,err end
    if otherPlayer() then return false,"SMBHUD is playing" end
    if muted() then return false,"Music is muted" end
    local track=tracks[id]
    local now=GetTime()
    local native=not prefs.mixWithWoW
    local success,played,handle
    if native then
        if foreign or type(PlayMusic)~="function" or type(StopMusic)~="function" or cvar(channelKey)~=1 then
            return false,"Playback unavailable"
        end
        watchMusic()
        success,played=musicCall(PlayMusic,paths[id])
    else
        -- Only an explicit choice allows the game soundtrack to keep playing.
        if type(PlaySoundFile)~="function" or type(StopSound)~="function" then return false,"Playback unavailable" end
        success,played,handle=pcall(PlaySoundFile,paths[id],"Music")
    end
    if not success or not native and readable(played) and played==nil then return false,"Track unavailable" end
    if readable(played) and played==false then return false,"Track unavailable",true end
    if not native and (not readable(played) or played~=true or not number(handle) or handle<1 or handle%1~=0) then
        blockedUntil=now+track.duration
        return false,"Playback unavailable"
    end
    -- PlayMusic has no sound handle. A void result needs Stop ownership,
    -- but cannot be advertised as confirmed playback. A protected or
    -- malformed return is never used for track selection or a timer.
    if native and (not readable(played) or played~=nil and played~=true) then
        quiet,controlling="unknown",true
        local _,failure=release()
        return false,failure or "Playback unavailable"
    end
    stopped,hold,controlling,handoff=false,false,true,nil
    local item={track=track,manual=manual,handle=handle,start=now,deadline=now+track.duration,
        native=native,unconfirmed=native and played==nil,kind=kind or canonical(track.kind)}
    current=item
    item.timer=read(C_Timer.NewTimer,track.duration,function() complete(item) end)
    if not item.timer then
        local _,failure=release()
        return false,failure or "Playback unavailable"
    end
    return true
end

-- The preview and the actual transition use the same selection. An automatic
-- Fanfare returns to the player's current location before the queue.
local function selectTrack(delta,fanfare,ending)
    if not entered or stopped or not accessible() or (ending and ending.interrupted) then return end
    local prefs=P.db.music
    if not plain(prefs) or prefs.enabled~=true then return end
    if ending and queue[1] and (ending.manual or ending.track.kind~="Fanfare") then
        return queue[1]
    end
    local kind=not combat and fanfare and prefs.Fanfare and "Fanfare" or context()
    if not prefs[kind] then return end
    local list=mixes[kind]
    local index=((cursor[kind] or (delta<0 and 1 or 0))+delta-1)%#list+1
    return list[index],index,kind
end
function M:UpNext()
    if not current then return nil end
    local id,mixIndex=selectTrack(1,false,current)
    return tracks[id],mixIndex~=nil
end
local function validIndex(i)
    return number(i) and i>=1 and i<=#queue and i%1==0
end
local function playQueued(i)
    local ok,err=start(queue[i],true)
    if ok then table.remove(queue,i) end
    return ok,err
end
local function automatic(delta,fanfare,ending)
    local id,index,kind=selectTrack(delta,fanfare,ending)
    if not id then return release() end
    if not index then return playQueued(1) end
    local ok,err,rejected=start(id,false,kind)
    -- A definite refusal consumes one mix position, never an automatic retry.
    -- Preserve the position for mute, ownership or capability failures.
    if ok or rejected then cursor[kind]=index end
    return ok,err
end

-- Wait for the loading screen to close, then let the zone settle. When
-- neither loading event exists, PLAYER_ENTERING_WORLD starts a short grace
-- period. There is no polling or deadline while a screen is explicitly open.
-- Only a definite refusal or a world that is still unavailable gets a
-- second attempt. Re-read the mix at dispatch and consume its position once.
local function deferEntry(delay,retry,replayKind)
    cancelStartup()
    local job={retry=retry,replayKind=replayKind}
    startup=job
    if loading then return change(true) end
    job.timer=read(C_Timer and C_Timer.NewTimer,delay,function()
        if startup~=job then return end
        startup=nil
        if not entered or stopped or hold or current or not accessible() or not M:Prefs().enabled then
            return change(true)
        end
        if read(IsPlayerInWorld)==false then
            if not retry then return deferEntry(1,true) end
            return change(false,"Playback unavailable")
        end
        dungeon=insideDungeon()
        local id,index,kind=selectTrack(replayKind==context() and 0 or 1)
        if not id then return change(true) end
        local ok,err,rejected=start(id,false,kind)
        if rejected and not retry then return deferEntry(1,true) end
        if ok or rejected then cursor[kind]=index end
        if ok and current.native and not retry and loading==nil then
            -- Only a late first readiness signal can supersede the fallback.
            current.awaitingScreen=true
        end
        return change(ok,err)
    end)
    if not job.timer then
        startup=nil
        return change(false,"Playback unavailable")
    end
    return change(true)
end
-- Play can fail after temporarily releasing the silent stream. Keep the
-- queue untouched and try to re-establish Stop exactly once in that case.
local function resume(action,...)
    local held=hold
    local ok,err=action(...)
    if held then
        if ok then
            hold,holdProblem=false,nil
        else
            stopped,hold=true,held
            if not current and not quiet and GetTime()>=blockedUntil then
                local _,failure=silence()
                err=failure or err
            end
            holdProblem=err
        end
    end
    return change(ok,err)
end
function M:PlayQueue(i)
    if not readable(i) then return change(false,"Track unavailable") end
    if i==nil then i=1 end
    if not validIndex(i) then return change(false,"Track unavailable") end
    return resume(playQueued,i)
end
complete=function(item,finished)
    if item~=current then return end
    -- A metadata deadline is only an estimate. Retire a confirmed long
    -- playback before allowing any successor, even after a delayed timer.
    if finished then current=nil
    else
        item.timer=nil
        local ok,err=release()
        if not ok then return change(false,err) end
    end
    if item.interrupted or stopped or not M:Prefs().enabled or not accessible() then
        change(true)
    elseif GetTime()<item.deadline-.25 then
        -- Another audio owner or device interrupted playback. Do not fight it.
        stopped=true
        change(false,"Playback unavailable")
    else
        change(automatic(1,false,item))
    end
end
function M:Play(id) return resume(start,id,true) end
-- A void native result has no handle to query. Let a deliberate Play
-- retry that exact request without changing the queue or automatic mix.
function M:RetryTrack()
    if not current or not current.unconfirmed or current.interrupted or stopped then return false end
    return change(start(current.track.id,current.manual,current.kind))
end
function M:Stop()
    stopped=true
    if not self:Prefs().enabled or not entered or not accessible() then return relinquish() end
    hold,controlling,holdProblem=true,true,nil
    if quiet==true then return change(true) end
    local ok,err=release()
    if not ok then return change(false,err) end
    return change(silence())
end
function M:Auto()
    if not self:Prefs().enabled then return change(false) end
    stopped=false
    return resume(automatic,1)
end
local function skip(delta)
    if hold then return change(false,problem) end
    if delta>0 and #queue>0 then return M:PlayQueue() end
    if not M:Prefs().enabled then return change(false) end
    if current and current.manual then return M:Play((current.track.id+delta-1)%#tracks+1) end
    stopped=false
    return change(automatic(delta))
end
function M:Next() return skip(1) end
function M:Previous() return skip(-1) end
function M:Enqueue(id)
    if not number(id) or not tracks[id] then return change(false,"Track unavailable") end
    if #queue>=100 then return change(false,"Queue full") end
    queue[#queue+1]=id
    return change(true)
end
function M:Remove(i)
    if not validIndex(i) then return change(false,"Track unavailable") end
    table.remove(queue,i)
    return change(true)
end
function M:Clear()
    for i=#queue,1,-1 do queue[i]=nil end
    return change(true)
end
function M:SetEnabled(value)
    if not readable(value) or type(value)~="boolean" or not P.db then return change(false) end
    local prefs=self:Prefs()
    if not value then
        prefs.enabled=false
        stopped=true
        return relinquish()
    end
    if prefs.enabled then return change(true,problem) end
    if retryRelease and not relinquish() then return false end
    prefs.enabled=true
    return self:Auto()
end
function M:SetCategory(kind,value)
    if not readable(kind) or not mixes[canonical(kind)] or not readable(value) or type(value)~="boolean" then return change(false) end
    local prefs=self:Prefs()
    kind=canonical(kind)
    prefs[kind]=value
    if kind=="OpenWorld" then prefs.Chill=value elseif kind=="Boss" then prefs.Battle=value end
    if startup then return change(true) end
    if prefs.enabled and not stopped and (not current and kind==context()
        or current and not current.manual and current.kind==kind and not value) then
        return change(automatic(1))
    end
    return change(true)
end
function M:SetMixWithWoW(value)
    if not readable(value) or type(value)~="boolean" or not P.db then return change(false) end
    local prefs=self:Prefs()
    if prefs.mixWithWoW==value then return change(true,problem) end
    prefs.mixWithWoW=value
    if current and prefs.enabled and not stopped and not current.interrupted then
        return change(start(current.track.id,current.manual,current.kind))
    end
    return change(true)
end

local function volumeChanged()
    if otherPlayer() then
        local _,err=release()
        if hold and not quiet then hold,holdProblem="SMBHUD","SMBHUD is playing" end
        return change(false,err or "SMBHUD is playing")
    end
    if muted() then
        local ok,err=true
        if hold and M:ChannelOff() then hold="channel" end
        if not quiet or hold=="channel" then ok,err=release() end
        return change(ok,err or "Music is muted")
    end
    if (hold=="channel" or hold=="SMBHUD") and not current then return change(silence()) end
    if hold and not quiet then return change(false,problem) end
    return change(true)
end
function M:SetVolume(percent,confirmed)
    if otherPlayer() then return change(false,"SMBHUD is playing") end
    if not readable(confirmed) or confirmed~=true or not entered or not accessible()
        or not self:Prefs().enabled or not number(percent)
        or percent<0 or percent>100 or percent%1~=0 or not self:Volume() then
        return change(false,"Volume unavailable")
    end
    if not borrow(volumeKey,percent/100) then return change(false,"Volume unavailable") end
    rockerLevel=nil
    return volumeChanged()
end
-- The phone rocker edits WoW Music directly, even with SpotiFight off.
-- A confirmed press supersedes only the app's temporary volume adjustment.
-- Leave its channel lease, playback, pending queue and all other sliders alone.
local function volumeWritable()
    local info=C_CVar and C_CVar.GetCVarInfo
    if not info then return true end
    local ok,_,_,_,_,locked,secure,readOnly=pcall(info,volumeKey)
    return ok and readable(locked) and locked==false and readable(secure) and secure==false
        and readable(readOnly) and readOnly==false
end
function M:StepVolume(direction)
    local unavailable="Volume unavailable"
    if not number(direction) or (direction~=1 and direction~=-1) or writing
        or not entered or not accessible() or (P.Phone.mode~="awake" and P.Phone.mode~="dock") then
        return nil,unavailable
    end
    if otherPlayer() then return nil,"SMBHUD is playing" end
    local before=observe(volumeKey)
    if not number(before) or before<0 or before>1 then return nil,unavailable end
    local target=math.max(0,math.min(1,before+direction*.05))
    if target==before then return math.floor(before*100+.5) end
    if not volumeWritable() then return nil,unavailable end
    local ok,actual=write(volumeKey,target)
    if not ok then return nil,unavailable end
    borrowed[volumeKey]=nil
    rockerLevel=actual
    muteChecked=nil
    if problem=="Volume unavailable" or problem=="Music is muted" and not muted() then problem=nil end
    if self.onChange then self.onChange() end
    return math.floor(actual*100+.5)
end
function M:ChannelOff()
    return cvar(channelKey)==0
end
function M:EnableChannel(confirmed)
    if not readable(confirmed) or confirmed~=true or not entered or not accessible()
        or not self:Prefs().enabled or not self:ChannelOff() then return false end
    if otherPlayer() then return change(false,"SMBHUD is playing") end
    if not borrow(channelKey,1) then return change(false,"Playback unavailable") end
    if muted() then return change(false,"Music is muted") end
    if hold and not current then return change(silence()) end
    if stopped or current then return change(true) end
    return self:Auto()
end

local soundKeys={sound_musicvolume=true,sound_enablemusic=true,sound_enableallsound=true,sound_mastervolume=true}
local function refreshZone()
    local before=dungeon
    dungeon=insideDungeon()
    if before==dungeon or not M:Prefs().enabled or stopped then return end
    if startup or combat or current and (current.manual or current.kind=="Fanfare" or current.interrupted) then
        return change(true,problem)
    end
    change(automatic(1))
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
if pcall(events.RegisterEvent,events,"LOADING_SCREEN_DISABLED") then
    pcall(events.RegisterEvent,events,"LOADING_SCREEN_ENABLED")
end
events:SetScript("OnEvent",function(self,event,value)
    if event=="PLAYER_LOGIN" then
        watchMusic()
        self:UnregisterEvent(event)
        for _,name in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT",
            "ZONE_CHANGED_NEW_AREA","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","CVAR_UPDATE","SOUNDKIT_FINISHED"}) do
            pcall(self.RegisterEvent,self,name)
        end
    elseif event=="LOADING_SCREEN_ENABLED" or event=="LOADING_SCREEN_DISABLED" then
        local shown=event=="LOADING_SCREEN_ENABLED"
        if loading==shown then return end
        loading=shown
        if not shown and hold=="loading" and entered and stopped and not current and not foreign
            and accessible() and M:Prefs().enabled then
            change(silence())
        elseif startup then
            deferEntry(1,startup.retry,startup.replayKind)
        elseif current and current.awaitingScreen and GetTime()-current.start<6
            and not current.interrupted and entered and accessible() and not stopped and M:Prefs().enabled then
            -- A late loading screen can have swallowed an accepted request.
            -- Reissue that same song once, without advancing the queue.
            local kind=current.kind
            local ok,err=release()
            if ok then deferEntry(1,true,kind) else change(false,err) end
        end
    elseif event=="PLAYER_ENTERING_WORLD" then
        if entered then return refreshZone() end
        entered=true
        dungeon=insideDungeon()
        combat=read(InCombatLockdown)==true
        if accessible() and M:Prefs().enabled then
            if hold and not current then change(silence())
            elseif not stopped then
                if otherPlayer() then change(false,"SMBHUD is playing")
                elseif muted() then change(false,"Music is muted")
                elseif not M:Prefs().mixWithWoW or loading then
                    deferEntry(loading==false and 1 or 2)
                else change(automatic(1)) end
            end
        end
    elseif event=="PLAYER_LOGOUT" then
        entered=false
        relinquish()
    elseif event=="PLAYER_LEAVING_WORLD" then
        entered=false
        if not loading then loading=nil end
        if current or quiet or startup then change(release()) end
    elseif event=="SOUNDKIT_FINISHED" then
        if current and not current.native and readable(value) and value==current.handle
            and read(C_Sound and C_Sound.IsPlaying,value)~=true then
            if current.timer then current.timer:Cancel() end
            complete(current,true)
        end
    elseif event=="CVAR_UPDATE" then
        if not writing and readable(value) and type(value)=="string" and soundKeys[value:lower()]
            and M:Prefs().enabled then
            -- A delayed echo of a rocker press, especially at zero, must
            -- not turn that volume adjustment into a transport command.
            if rockerLevel and value:lower()=="sound_musicvolume" then
                if matches(cvar(volumeKey),rockerLevel) then return end
                rockerLevel=nil
            end
            if borrowed[channelKey] then observe(channelKey) end
            if borrowed[volumeKey] then observe(volumeKey) end
            if entered and accessible() then volumeChanged() end
        end
    elseif not entered then return
    elseif event=="ZONE_CHANGED_NEW_AREA" then
        refreshZone()
    else
        local active=event=="PLAYER_REGEN_DISABLED"
        if combat==active then return end
        combat=active
        dungeon=insideDungeon()
        if startup then change(true)
        elseif M:Prefs().enabled and not stopped then change(automatic(1,not active)) end
    end
end)
-- The existing clock survives docking. Compact mode and a disabled HUD
-- remove access to the player, so stop without waiting for the track to end.
P.Phone:Tick(function()
    if blockedUntil>0 and GetTime()>=blockedUntil then
        blockedUntil=0
        if not current and (problem=="Cannot stop track" or problem=="Playback unavailable") then change(true) end
    end
    if (controlling or startup) and not accessible() then
        stopped=true
        relinquish()
    elseif hold=="SMBHUD" and entered and not foreign and not current and not otherPlayer() then
        change(silence())
    elseif (startup or quiet and not retryRelease or current and not current.interrupted) and otherPlayer() then
        volumeChanged()
    elseif current and not current.native and not current.checked and not current.interrupted
        and GetTime()-current.start>=.4 then
        -- Mixed playback has a real handle. A single delayed check catches
        -- a dropped start even when the client sends no finish event.
        current.checked=true
        if GetTime()<current.deadline-.25 and read(C_Sound and C_Sound.IsPlaying,current.handle)==false then
            current.timer:Cancel()
            complete(current,true)
        end
    end
end)
