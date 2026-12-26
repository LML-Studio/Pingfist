-- Public Forever signals only. Never turn a hidden measurement into a zero,
-- or an assist, a scoreboard refresh or a prediction into a killing blow.
local _, P = ...
local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    if canaccessvalue and not canaccessvalue(v) then return nil end
    return v
end
local function read(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g, h = pcall(fn, ...)
    if not ok then return nil end
    return plain(a), plain(b), plain(c), plain(d), plain(e), plain(f), plain(g), plain(h)
end
local function field(t, key)
    if type(t) ~= "table" or (canaccesstable and not canaccesstable(t)) then return nil end
    return t[key]
end
local function get(t, key)
    return (read(field, t, key))
end
local function number(x)
    return type(x) == "number" and x > -1e10 and x < 1e10
end
local function count(x)
    return number(x) and x >= 0 and math.floor(x) == x
end

local maps = { [30]="AV", [489]="WSG", [2106]="WSG", [529]="AB",
    [2107]="AB", [1681]="AB", [2177]="AB", [2997]="DS" }
local names = { ["Warsong Gulch"]="WSG", ["Arathi Basin"]="AB",
    ["Darkspear Islands"]="DS", ["Darkspear Island"]="DS", ["Alterac Valley"]="AV" }
-- Tickets carry localized labels. An unrecognized queue keeps its own clock.
for code,name in pairs(P.mapNames or {}) do
    for _,alias in ipairs(P.translations and P.translations[name] or {}) do names[alias]=code end
end
names["Goulet des Chanteguerres"]="WSG"
names["Bassin d'Arathi"]="AB"
names["Vallée d'Alterac"]="AV"
local reps = { AB={509,510}, WSG={890,889}, DS={2799,2798}, AV={730,729} }
local session = { wins=0, losses=0, draws=0, kills=0, deaths=0 }
local frame, timer, loading, dead, gateEnd, lastSample, finalTeam, result, entryRep, observed
local recent = {} -- ephemeral duplicate filter, never saved
P.queues = {}
P.preparing, P.completed = false, false

function P:LiveMap()
    if loading or read(C_Commentator and C_Commentator.IsSpectating) == true then return nil end
    local inside, kind = read(IsInInstance)
    if inside ~= true or kind ~= "pvp" then return nil end
    local name, category, _, _, _, _, _, id = read(GetInstanceInfo)
    if category ~= "pvp" then return nil end
    local byName = names[name]
    if count(id) and id > 0 then
        if byName and byName ~= maps[id] then return nil end
        return maps[id]
    end
    return byName
end

-- Immediate effects track confirmed personal events. Dashboard totals come
-- from completed scorecards, so these counters are never added to a card.
function P:GetSession()
    return session
end
function P:ResetObservedSession()
    for k in pairs(session) do session[k]=0 end
    if result then result.careerOnly=true end
end
function P:GetReputation(code)
    if not reps[code] or not self.teamKnown then return nil end
    local id = reps[code][self.horde and 2 or 1]
    local info = read(C_Reputation and C_Reputation.GetFactionDataByID, id)
    local name, rank = get(info,"name"), get(info,"reaction")
    local lo, hi = get(info,"currentReactionThreshold"), get(info,"nextReactionThreshold")
    local value = get(info,"currentStanding")
    if get(info,"factionID") ~= id or type(name) ~= "string" or name=="" or not count(rank)
        or rank < 1 or rank > 8 or not number(value) or not number(lo) or not number(hi) then return nil end
    if rank == 8 then
        return {id=id, name=name, rank=rank, current=1, total=1, remaining=0}
    end
    if hi <= lo or value < lo or value > hi or value < -42000 or value > 42000 then return nil end
    return {id=id, name=name, rank=rank, current=value-lo, total=hi-lo, remaining=42000-value}
end

local function factionIndex()
    local v = read(GetBattlefieldArenaFaction)
    if v == 0 or v == 1 then return v end
end
local function playerGuid(guid)
    return type(guid) == "string" and guid:match("^Player%-%d+%-%x+$") ~= nil
end
local function playerRow(guid)
    if not playerGuid(guid) then return nil end
    local row = read(C_PvP and C_PvP.GetScoreInfoByPlayerGuid, guid)
    if get(row, "guid") == guid then return row end
end
local function isOpponent(guid)
    local token = read(UnitTokenFromGUID, guid)
    if type(token) ~= "string" or read(UnitGUID, token) ~= guid then
        token = read(UnitGUID, "target") == guid and "target" or nil
    end
    if token then
        local enemy = read(UnitIsEnemy, "player", token)
        if enemy ~= nil then return enemy == true end
    end
    -- The token may have disappeared when the opponent died. Accept only
    -- a readable, identity-matched scoreboard row on the opposing team.
    local side = factionIndex()
    return side ~= nil and get(playerRow(guid), "faction") == 1-side
end
local function personalHit(attacker, victim)
    attacker, victim = plain(attacker), plain(victim)
    if not P.mapCode or P.completed or P.preparing or not playerGuid(attacker) or not playerGuid(victim)
        or attacker == victim or attacker ~= read(UnitGUID, "player")
        or P:LiveMap() ~= P.mapCode or not isOpponent(victim) then return end
    local phase = read(C_PvP and C_PvP.GetActiveMatchState)
    if phase == 1 or phase == 2 or phase == 4 or phase == 5 then return end
    local now = GetTime()
    for guid, t in pairs(recent) do
        if now - t > 3 then recent[guid] = nil end
    end
    if recent[victim] then return end
    recent[victim] = now
    session.kills = session.kills + 1
    P:OnSignals()
    P:KillingBlow()
end

local function duration(v)
    if count(v) and v>0 and v<=86400 then return v end
end

-- One outcome, possibly several reads. Never substitute time spent in queue,
-- time since login, an assist, or a faction's total standing for match data.
local function recordResult()
    if not result or not P.mapCode then return false end
    finalTeam = finalTeam or factionIndex()
    if finalTeam==nil then return false end
    local outcome = result.winner==2 and 2 or result.winner==finalTeam and 1 or 0
    local row = {code=P.mapCode, result=outcome, ended=result.ended}
    result.seconds = result.seconds or duration(read(C_PvP and C_PvP.GetActiveMatchDuration))
    row.seconds = result.seconds
    local me = playerRow(read(UnitGUID,"player"))
    if get(me,"faction")==finalTeam then
        row.k,row.honor = get(me,"killingBlows"),get(me,"honorGained")
        if not C_PvP.CanDisplayDeaths or read(C_PvP.CanDisplayDeaths)==true then
            row.d=get(me,"deaths")
        end
        if not C_PvP.CanDisplayHonorableKills or read(C_PvP.CanDisplayHonorableKills)==true then
            row.hk=get(me,"honorableKills")
        end
    end
    if entryRep and entryRep.remaining>0 then
        row.repID = entryRep.id
        local rep = P:GetReputation(P.mapCode)
        if rep and rep.id==entryRep.id then row.rep=entryRep.remaining-rep.remaining end
    end
    local ledger=P:Dashboard()
    if result.saved then return ledger:Amend(result.saved,row) end
    result.saved=ledger:Add(row,result.careerOnly)
    if not result.careerOnly then
        local key = outcome==2 and "draws" or outcome==1 and "wins" or "losses"
        session[key] = session[key]+1
    end
    return true
end

local function seconds(ms)
    if number(ms) and ms >= 0 and ms < 86400000 then return math.floor(ms / 1000) end
end
local function queues()
    local total, entries, invite, active = read(GetMaxBattlefieldID), {}, false, false
    if count(total) then
        for i=1,math.min(total, 16) do
            local state, name, _, _, paused = read(GetBattlefieldStatus, i)
            if state == "confirm" then invite = true end
            if state == "active" then active = true end
            if state == "queued" and type(name) == "string" and name ~= "" then
                local ticket = {slot=i, code=names[name], name=name, suspended=paused == true}
                if not ticket.suspended then
                    ticket.seconds = seconds(read(GetBattlefieldTimeWaited, i))
                    local average = seconds(read(GetBattlefieldEstimatedWaitTime, i))
                    if average and average > 0 then ticket.average = average end
                end
                entries[#entries+1] = ticket
            end
        end
    end
    local changed = P.invited ~= invite or P.activeBattlefield ~= active or #P.queues ~= #entries
    for i,v in ipairs(entries) do
        local last = P.queues[i]
        if not last or v.slot ~= last.slot or v.name ~= last.name or v.seconds ~= last.seconds
            or v.average ~= last.average or v.suspended ~= last.suspended then changed=true end
    end
    P.invited, P.activeBattlefield, P.queues = invite, active, entries
    return changed
end

-- A plate is an observation, not proof of a distance or a clear area.
-- No frame scans, friendly nameplates, targets, casts or settings changes.
local function setting(key)
    return read(C_CVar and C_CVar.GetCVar or GetCVar, key)
end
function P:EnemyPlatesOff()
    for _,key in ipairs({"nameplateShowEnemies","nameplateShowEnemyPlayers"}) do
        local v=setting(key)
        if v=="0" or v==0 or v==false then return true end
    end
    return false
end

-- Pick learned, targeted, zero-minimum 40 yd spells as optional yes/no
-- probes. Spell range may differ from a geometric measurement. Never cast.
local probes
local function learnProbes()
    if probes or read(InCombatLockdown) then return end
    local b,s=C_SpellBook,C_Spell
    local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    if not (b and s and bank and s.IsSpellInRange) then return end
    local lines=read(b.GetNumSpellBookSkillLines)
    if not count(lines) or lines==0 then return end
    probes={}
    local left=320
    for i=1,math.min(lines,20) do
        local line=read(b.GetSpellBookSkillLineInfo,i)
        local off,n=get(line,"itemIndexOffset"),get(line,"numSpellBookItems")
        if count(off) and count(n) then
            for slot=off+1,off+math.min(left,n) do
                left=left-1
                local item=read(b.GetSpellBookItemInfo,slot,bank)
                local id=get(item,"spellID")
                if count(id) and id>0 and get(item,"isPassive")~=true and read(s.SpellHasRange,id)==true then
                    local info=read(s.GetSpellInfo,id)
                    if get(info,"minRange")==0 and get(info,"maxRange")==40 then
                        if read(s.IsSpellHelpful,id)==true then probes.friend=probes.friend or id end
                        if read(s.IsSpellHarmful,id)==true then probes.enemy=probes.enemy or id end
                    end
                end
                if left==0 or probes.friend and probes.enemy then return end
            end
        end
    end
end
local function contacts()
    return {seen=0,direct=0,near=0,checked=0,short=0,missing=false}
end
local function observe(row,unit,limit,ally)
    row.seen=row.seen+1
    local sq,valid=read(UnitDistanceSquared,unit)
    if valid==true and number(sq) and sq>0 then
        row.direct=row.direct+1
        if sq<=limit*limit then row.near=row.near+1 end
        row.checked=row.checked+1
        if sq<=1600 then row.short=row.short+1 end
        return
    end
    local near,checked
    if ally then near,checked=read(UnitInRange,unit) end
    if checked~=true or type(near)~="boolean" then
        local id=probes and probes[ally and "friend" or "enemy"]
        near=nil
        if id and C_Spell then near=read(C_Spell.IsSpellInRange,id,unit) end
        if type(near)=="boolean" then row.spell=true end
    else row.group=true end
    if type(near)=="boolean" then
        row.checked=row.checked+1
        if near then row.short=row.short+1 end
    end
end
local function measureGroup(a,limit)
    local cat=LE_PARTY_CATEGORY_INSTANCE
    local raid,n
    if cat and read(IsInGroup,cat)==true then
        raid,n=read(IsInRaid,cat),read(GetNumGroupMembers,cat)
    else
        raid,n=read(IsInRaid),read(GetNumGroupMembers)
    end
    if type(raid)~="boolean" or not count(n) or n<1 or n>(raid and 40 or 5) then a.missing=true return end
    local selfSeen=not raid
    for i=1,raid and n or n-1 do
        local unit=(raid and "raid" or "party")..i
        local me=read(UnitIsUnit,unit,"player")
        if me==true then selfSeen=true
        elseif me==nil or read(UnitExists,unit)~=true then a.missing=true
        else
            local online,dead=read(UnitIsConnected,unit),read(UnitIsDeadOrGhost,unit)
            if online==true and dead==false then observe(a,unit,limit,true)
            elseif online~=false and dead~=true then a.missing=true end
        end
    end
    if not selfSeen then a.missing=true end
end
local function pressure()
    if not P.mapCode or P.preparing or P.completed or read(UnitIsDeadOrGhost,"player")~=false then return nil end
    if P:EnemyPlatesOff() then return {mode="off"} end
    learnProbes()
    local radius=tonumber((setting("nameplateMaxDistance")))
    local limit=number(radius) and radius>=1 and math.min(80,math.floor(radius)) or 80
    local e,a=contacts(),contacts()
    for i=1,40 do
        local u="nameplate"..i
        local exists=read(UnitExists,u)
        if exists==true then
            local player=read(UnitIsPlayer,u)
            if player==true then
                local hostile,dead=read(UnitIsEnemy,"player",u),read(UnitIsDeadOrGhost,u)
                if hostile==true and dead==false then observe(e,u,limit,false)
                elseif hostile~=false and dead~=true then e.missing=true end
            elseif player==nil then e.missing=true end
        elseif exists==nil then e.missing=true end
    end
    measureGroup(a,limit)
    local r={mode="split",plates=e.seen,partialEnemy=e.missing,partialAlly=a.missing or a.checked<a.seen,
        allies=1+a.short,enemies=e.seen,source=a.group and "group" or a.spell and "spell" or "distance",
        checked=a.checked,group=a.seen,spell=e.spell or a.spell}
    if not e.missing and not a.missing and e.seen>0 then
        if e.direct==e.seen and a.direct==a.seen then
            r.mode,r.range,r.allies,r.enemies="direct",limit,1+a.near,e.near
        elseif limit>=40 and e.checked==e.seen and a.checked==a.seen then
            r.mode,r.range,r.enemies="approx",40,e.short
        end
    end
    return r
end
function P:PressureText()
    local L=self.L
    local r=self.pressure
    if self:EnemyPlatesOff() then
        return L("Enable enemy plates"),L("Enable enemy nameplates in Options. Friendly plates can stay off.")
    end
    if self:IsPreview() then return L("NEARBY   /   PRACTICE"),L("Pressure uses live battleground contacts only.") end
    if not r or r.mode=="off" then return L("NEARBY   /   UNKNOWN"),L("No current contact sample.") end
    if r.range then
        local units=(r.mode=="approx" and "~" or "")..r.range..L(" yd")
        local label = L("A %d   /   E %d    %s"):format(r.allies,r.enemies,units)
        local method=r.mode=="direct" and "checked distances" or r.spell and "spell / group estimates" or "group range estimate"
        return label,L("Allies include you. Enemy plates only. %s, %s."):format(units,L(method)),r
    end
    local foes=r.plates==0 and (r.partialEnemy and "?" or "0") or r.plates..(r.partialEnemy and "+" or "")
    local allies=r.allies..(r.partialAlly and "+" or "")
    local label = L("A %s ~40 yd   /   E %s seen"):format(allies,foes)
    local hint = L("You + nearby teammates (%s/%s checked, %s). %s enemy plates."):format(r.checked,r.group,L(r.checked==0 and "no reading" or r.source),foes)
    return label,hint..L(" Separate counts (4+ per side). No balance estimate."),nil,r
end

local function scoreText(id)
    local info = read(C_UIWidgetManager.GetIconAndTextWidgetVisualizationInfo,id)
    if get(info,"shownState") ~= 1 then return nil end
    local text = get(info,"text")
    if type(text) == "string" then
        local v,m = text:match("(%d+)%s*/%s*(%d+)")
        return tonumber(v), tonumber(m)
    end
end
local scoreBars = {DS=7467, AB=1671, WSG=1681}
local function fitsMatch(a, h, goal)
    if not P.completed then return true end
    -- Resource widgets can still show the previous tick. Warsong can end
    -- on time below the goal, and an explicit draw can finish tied.
    local winner = result and result.winner
    if winner == 2 then return a == h end
    if winner == 1 and a <= h or winner == 0 and h <= a then return false end
    return math.max(a,h) == goal or P.mapCode == "WSG" and winner ~= nil
end
local function scoreboard()
    local code, w = P.mapCode, C_UIWidgetManager
    if not code or not w or code=="AV" then return nil end
    if code=="AB" then
        local a,m1 = scoreText(1893)
        local h,m2 = scoreText(1894)
        if a and h and m1 == m2 and m1 >= 100 and a <= m1 and h <= m1 and fitsMatch(a,h,m1) then
            return {alliance=a,horde=h,goal=m1}
        end
    end
    local widget = scoreBars[code]
    if not widget then return nil end
    local bar = read(w.GetDoubleStatusBarWidgetVisualizationInfo,widget)
    if get(bar,"shownState") ~= 1 then return nil end
    local a,h,max = get(bar,"leftBarValue"),get(bar,"rightBarValue"),get(bar,"leftBarMax")
    if not count(max) or get(bar,"rightBarMax") ~= max then return nil end
    if code=="WSG" and max ~= 3 or code~="WSG" and max < 100 then return nil end
    if count(a) and count(h) and a <= max and h <= max and fitsMatch(a,h,max) then
        return {alliance=a,horde=h,goal=max}
    end
end

-- Match completion, the final widgets and the player's scorecard can arrive
-- in any order. Drop the live sample and keep the first verified final pair.
local function finishMatch()
    local prev = P.scores
    if not P.completed or prev and not fitsMatch(prev.alliance,prev.horde,prev.goal) then P.scores = nil end
    P.completed, P.preparing, P.pressure = true, false, nil
end
local function updateScore()
    local prev = P.scores
    if P.completed and prev then return false end
    local nextScore = scoreboard()
    if (prev == nil) ~= (nextScore == nil) or prev and nextScore and
        (prev.alliance ~= nextScore.alliance or prev.horde ~= nextScore.horde or prev.goal ~= nextScore.goal) then
        P.scores = nextScore
        return true
    end
    return false
end

local function newMatch(code)
    P.mapCode, P.completed, P.preparing = code, false, false
    P.scores, P.pressure = nil, nil
    gateEnd, lastSample, finalTeam, result, entryRep, observed = nil, nil, nil, nil, nil, false
    recent = {}
    dead = read(UnitIsDeadOrGhost,"player")
end
local function refresh(force,event)
    if loading then return end
    local changed = queues() or force
    local code = P:LiveMap()
    local side = read(UnitFactionGroup,"player")
    local known = side == "Horde" or side == "Alliance"
    if known ~= P.teamKnown or (side=="Horde") ~= P.horde then changed = true end
    P.horde, P.teamKnown = side == "Horde", known
    if code ~= P.mapCode then newMatch(code); changed = true end
    if code and P.completed and (event=="PLAYER_ENTERING_WORLD" or event=="PVP_MATCH_ACTIVE") then
        local phase=read(C_PvP and C_PvP.GetActiveMatchState)
        if phase==1 or phase==2 or phase==3 then newMatch(code); changed=true end
    end
    if code and not P.completed then
        learnProbes()
        local now = GetTime()
        local phase = read(C_PvP and C_PvP.GetActiveMatchState)
        -- A reload into the results screen must not record the same result again.
        if phase==1 or phase==2 or phase==3 or event=="PVP_MATCH_ACTIVE" then
            -- An unreadable entry standing must not become a zero-gain result.
            if not observed or not entryRep and (phase==1 or phase==2) then
                entryRep=P:GetReputation(code)
            end
            observed=true
        end
        if phase == 3 or gateEnd and gateEnd <= now then gateEnd = nil end
        local warmup = phase == 1 or phase == 2 or gateEnd ~= nil
        if P.preparing ~= warmup then P.preparing = warmup; changed = true end
        if phase == 5 then
            finishMatch()
            changed = true
        end
        if not lastSample or now - lastSample >= 1.9 or warmup or P.completed then
            local current=pressure()
            local old=P.pressure
            if (old==nil)~=(current==nil) then changed=true
            elseif current then
                for k,v in pairs(current) do if old[k]~=v then changed=true break end end
                if old.range~=current.range or old.spell~=current.spell then changed=true end
            end
            P.pressure, lastSample = current, now
        end
    end
    if result and (event=="UPDATE_FACTION" or event=="PVP_MATCH_STATE_CHANGED") and recordResult() then
        changed=true
    end
    if code and updateScore() then changed = true end
    local running = (code and not P.completed) or #P.queues > 0
    if timer and not running then timer:Cancel(); timer = nil
    elseif running and not timer and C_Timer and C_Timer.NewTicker then
        timer = C_Timer.NewTicker(1, function() refresh(false) end)
    end
    if changed then P:OnSignals() end
end

local function dispatch(_, event, first, second)
    if event == "PLAYER_LEAVING_WORLD" then
        loading = true
        if timer then timer:Cancel(); timer = nil end
        return
    elseif event == "PLAYER_ENTERING_WORLD" then
        loading = false
    elseif loading then return
    elseif event == "SPELLS_CHANGED" then
        probes=nil
        return
    elseif event == "CVAR_UPDATE" then
        local key=plain(first)
        if type(key)~="string" then return end
        key=key:lower()
        if key~="nameplateshowenemies" and key~="nameplateshowenemyplayers" and key~="nameplatemaxdistance" then return end
        lastSample=nil
        refresh(true)
        return
    elseif event == "PARTY_KILL" then
        personalHit(first, second)
        return
    elseif event == "PLAYER_DEAD" then
        if P.mapCode and not P.completed and not P.preparing and not dead then
            session.deaths = session.deaths + 1
            dead, P.pressure = true, nil
            P:OnSignals()
        end
        return
    elseif event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        dead = read(UnitIsDeadOrGhost,"player")
        return
    elseif event == "START_TIMER" then
        local kind, left = plain(first), plain(second)
        if kind ~= 0 or not number(left) or not P.mapCode then return end
        gateEnd = GetTime() + math.max(0,left)
    elseif event == "PVP_MATCH_COMPLETE" then
        local winner = plain(first)
        if not P.mapCode or P:LiveMap() ~= P.mapCode then return end
        if result then
            local changed=updateScore()
            if winner==result.winner then
                result.seconds=duration(plain(second)) or result.seconds
                if recordResult() then changed=true end
            end
            if changed then P:OnSignals() end
            return
        end
        if observed and (winner == 0 or winner == 1 or winner == 2) then
            result = {winner=winner, seconds=duration(plain(second)), ended=read(GetServerTime)}
            recordResult()
        end
        finishMatch()
    elseif event == "UPDATE_BATTLEFIELD_SCORE" or event == "UPDATE_UI_WIDGET" then
        if not P.completed then return end
        if event == "UPDATE_UI_WIDGET" then
            if P.scores or not scoreBars[P.mapCode] then return end
            local id = get(plain(first),"widgetID")
            if id ~= scoreBars[P.mapCode] and not (P.mapCode == "AB" and (id == 1893 or id == 1894)) then return end
        end
        if P:LiveMap() ~= P.mapCode then return end
        local changed = updateScore()
        if event == "UPDATE_BATTLEFIELD_SCORE" and recordResult() then changed = true end
        if changed then P:OnSignals() end
        return
    end
    refresh(event == "PVP_MATCH_COMPLETE" or event == "UPDATE_FACTION",event)
end
function P:InitSignals()
    if frame then return end
    self:Dashboard()
    frame = CreateFrame("Frame")
    for _, event in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","ZONE_CHANGED_NEW_AREA","LOADING_SCREEN_DISABLED",
        "UPDATE_BATTLEFIELD_STATUS","PVP_MATCH_STATE_CHANGED","PVP_MATCH_ACTIVE","START_TIMER",
        "PVP_MATCH_COMPLETE","UPDATE_BATTLEFIELD_SCORE","UPDATE_UI_WIDGET","PARTY_KILL","PLAYER_DEAD",
        "PLAYER_ALIVE","PLAYER_UNGHOST","UPDATE_FACTION","CVAR_UPDATE","SPELLS_CHANGED"}) do
        pcall(frame.RegisterEvent,frame,event)
    end
    frame:SetScript("OnEvent",dispatch)
    refresh(true)
end
