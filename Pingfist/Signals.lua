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
local reps = { AB={509,510}, WSG={890,889}, DS={2799,2798}, AV={730,729} }
local session = { wins=0, losses=0, draws=0, kills=0, deaths=0 }
local frame, timer, loading, dead, gateEnd, lastSample, finalTeam, result, recorded, observed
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

function P:GetStats(code)
    if not reps[code] then return nil end
    local stats = self.db.stats
    if type(stats[code]) ~= "table" then stats[code] = {} end
    local row = stats[code]
    for _, key in ipairs({"wins","losses","draws","kills","deaths","rated","bestKills","deathless"}) do
        if not count(row[key]) then row[key] = 0 end
    end
    if not number(row.bestKD) or row.bestKD < 0 then row.bestKD = nil end
    return row
end
function P:GetSession()
    return session
end
function P:GetReputation(code)
    if not reps[code] or not self.teamKnown then return nil end
    local id = reps[code][self.horde and 2 or 1]
    local info = read(C_Reputation and C_Reputation.GetFactionDataByID, id)
    local name, rank = get(info,"name"), get(info,"reaction")
    local lo, hi = get(info,"currentReactionThreshold"), get(info,"nextReactionThreshold")
    local value = get(info,"currentStanding")
    if get(info,"factionID") ~= id or type(name) ~= "string" or not count(rank)
        or rank < 1 or rank > 8 or not number(value) or not number(lo) or not number(hi) then return nil end
    if rank == 8 then
        return {name=name, rank=rank, current=1, total=1, remaining=0}
    end
    if hi <= lo or value < lo or value > hi or value > 42000 then return nil end
    return {name=name, rank=rank, current=value-lo, total=hi-lo, remaining=42000-value}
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

-- Commit at most one result and one final score row per observed match.
-- The scoreboard may still be restricted at the instant of completion.
local function recordResult()
    if not result or not P.mapCode or recorded then return false end
    local side = finalTeam or factionIndex()
    if side == nil then return false end
    local row = P:GetStats(P.mapCode)
    local changed = false
    if not result.saved then
        local outcome = result.winner == 2 and "draws" or result.winner == side and "wins" or "losses"
        row[outcome], session[outcome] = row[outcome]+1, session[outcome]+1
        result.saved, changed = true, true
    end
    local me = playerRow(read(UnitGUID,"player"))
    local kills, deaths = get(me,"killingBlows"), get(me,"deaths")
    if get(me,"faction") ~= side or not count(kills) or not count(deaths) then return changed end
    row.rated, row.kills, row.deaths = row.rated+1, row.kills+kills, row.deaths+deaths
    row.bestKills = math.max(row.bestKills, kills)
    if deaths > 0 then
        row.bestKD = math.max(row.bestKD or 0, kills / deaths)
    else
        row.deathless = math.max(row.deathless, kills)
    end
    recorded = true
    return true
end

local function seconds(ms)
    if number(ms) and ms >= 0 and ms < 86400000 then return math.floor(ms / 1000) end
end
local function queues()
    local total, entries, invite = read(GetMaxBattlefieldID), {}, false
    if count(total) then
        for i=1,math.min(total, 16) do
            local state, name, _, _, paused = read(GetBattlefieldStatus, i)
            if state == "confirm" then invite = true end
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
    local changed = P.invited ~= invite or #P.queues ~= #entries
    for i,v in ipairs(entries) do
        local last = P.queues[i]
        if not last or v.slot ~= last.slot or v.name ~= last.name or v.seconds ~= last.seconds
            or v.average ~= last.average or v.suspended ~= last.suspended then changed=true end
    end
    P.invited, P.queues = invite, entries
    return changed
end

-- A detected contact is not proof of full enemy coverage. Never infer safety
-- from an empty set, mix a spell range with yards or add a target twice.
local function within80(token)
    local sq, valid = read(UnitDistanceSquared, token)
    if valid == true and number(sq) and sq > 0 then return sq <= 6400 end
end
local function pressure()
    if not P.mapCode or P.preparing or P.completed or not UnitDistanceSquared
        or read(UnitIsDeadOrGhost,"player") ~= false then return nil end
    local allies, enemies = 1, 0
    for n=1,40 do
        local unit = "nameplate"..n
        local exists = read(UnitExists,unit)
        if exists == nil then return nil end
        if exists then
            local player = read(UnitIsPlayer, unit)
            if player == nil then return nil end
            if player then
                local enemy = read(UnitIsEnemy,"player",unit)
                local gone = read(UnitIsDeadOrGhost,unit)
                if enemy == nil or gone == nil then return nil end
                if enemy and not gone then
                    local near = within80(unit)
                    if near == nil then return nil end
                    if near then enemies = enemies+1 end
                end
            end
        end
    end
    if enemies == 0 then return nil end
    local raid, size = read(IsInRaid), read(GetNumGroupMembers)
    if raid == nil or not count(size) or size < 2 or size > 40 then return nil end
    for n=1,raid and size or size-1 do
        local unit = (raid and "raid" or "party")..n
        if not read(UnitExists,unit) then return nil end
        local me = read(UnitIsUnit,unit,"player")
        local online, gone = read(UnitIsConnected,unit), read(UnitIsDeadOrGhost,unit)
        if me == nil or online == nil or gone == nil then return nil end
        if not me and online and not gone then
            local near = within80(unit)
            if near == nil then return nil end
            if near then allies = allies+1 end
        end
    end
    return {allies=allies,enemies=enemies,range=80,observed=true}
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
local function scoreboard()
    local code, w = P.mapCode, C_UIWidgetManager
    if not code or not w or code=="AV" then return nil end
    if code=="AB" then
        local a,m1 = scoreText(1893)
        local h,m2 = scoreText(1894)
        if a and h and m1 == m2 and m1 >= 100 and a <= m1 and h <= m1 then
            return {alliance=a,horde=h,goal=m1}
        end
    end
    local widget = code=="DS" and 7467 or code=="AB" and 1671 or code=="WSG" and 1681
    if not widget then return nil end
    local bar = read(w.GetDoubleStatusBarWidgetVisualizationInfo,widget)
    if get(bar,"shownState") ~= 1 then return nil end
    local a,h,max = get(bar,"leftBarValue"),get(bar,"rightBarValue"),get(bar,"leftBarMax")
    if not count(max) or get(bar,"rightBarMax") ~= max then return nil end
    if code=="WSG" and max ~= 3 or code~="WSG" and max < 100 then return nil end
    if count(a) and count(h) and a <= max and h <= max then
        return {alliance=a,horde=h,goal=max}
    end
end

local function newMatch(code)
    P.mapCode, P.completed, P.preparing = code, false, false
    P.scores, P.pressure = nil, nil
    gateEnd, lastSample, finalTeam, result, recorded, observed = nil, nil, nil, nil, false, false
    recent = {}
    dead = read(UnitIsDeadOrGhost,"player")
end
local function refresh(force)
    if loading then return end
    local changed = queues() or force
    local code = P:LiveMap()
    local side = read(UnitFactionGroup,"player")
    local known = side == "Horde" or side == "Alliance"
    if known ~= P.teamKnown or (side=="Horde") ~= P.horde then changed = true end
    P.horde, P.teamKnown = side == "Horde", known
    if code ~= P.mapCode then newMatch(code); changed = true end
    if code and not P.completed then
        local now = GetTime()
        local phase = read(C_PvP and C_PvP.GetActiveMatchState)
        -- A reload into the results screen must not record the same result again.
        if phase ~= 4 and phase ~= 5 then observed = true end
        if phase == 3 then gateEnd = nil end
        local warmup = phase == 1 or phase == 2 or (gateEnd ~= nil and gateEnd > now)
        if gateEnd and gateEnd <= now then warmup = false end
        if P.preparing ~= warmup then P.preparing = warmup; changed = true end
        if phase == 5 then P.completed = true; P.preparing = false; changed = true end
        local prev, nextScore = P.scores, scoreboard()
        if (prev == nil) ~= (nextScore == nil) or prev and nextScore and
            (prev.alliance ~= nextScore.alliance or prev.horde ~= nextScore.horde or prev.goal ~= nextScore.goal) then
            P.scores, changed = nextScore, true
        end
        if not lastSample or now - lastSample >= 1.9 or warmup or P.completed then
            local old, current = P.pressure, pressure()
            if (old == nil) ~= (current == nil) or old and current and
                (old.allies ~= current.allies or old.enemies ~= current.enemies) then changed = true end
            P.pressure, lastSample = current, now
        end
    end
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
        if not P.mapCode or P:LiveMap() ~= P.mapCode or result then return end
        if observed and (winner == 0 or winner == 1 or winner == 2) then
            result, finalTeam = {winner=winner}, factionIndex()
            recordResult()
        end
        P.completed, P.preparing, P.pressure = true, false, nil
    elseif event == "UPDATE_BATTLEFIELD_SCORE" then
        if result and not recorded and P:LiveMap()==P.mapCode and recordResult() then P:OnSignals() end
        return
    end
    refresh(event == "PVP_MATCH_COMPLETE" or event == "UPDATE_FACTION")
end
function P:InitSignals()
    if frame then return end
    if type(self.db.stats) ~= "table" then self.db.stats = {} end
    frame = CreateFrame("Frame")
    for _, event in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","ZONE_CHANGED_NEW_AREA","LOADING_SCREEN_DISABLED",
        "UPDATE_BATTLEFIELD_STATUS","PVP_MATCH_STATE_CHANGED","PVP_MATCH_ACTIVE","START_TIMER",
        "PVP_MATCH_COMPLETE","UPDATE_BATTLEFIELD_SCORE","PARTY_KILL","PLAYER_DEAD",
        "PLAYER_ALIVE","PLAYER_UNGHOST","UPDATE_FACTION"}) do
        pcall(frame.RegisterEvent,frame,event)
    end
    frame:SetScript("OnEvent",dispatch)
    refresh(true)
end
