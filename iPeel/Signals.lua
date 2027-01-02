-- Public Forever signals only. Never turn a hidden measurement into a zero,
-- or an assist, an unchanged score or a prediction into a killing blow.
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
local frame, timer, loading, dead, gateEnd, lastSample, finalTeam, result, observed
local entryRep, entryRank, entryBonus, engaged
local eventStart, ending, countdown
-- The direct event, personal scorecard and character counter observe the
-- same kills. Each source keeps its own high water mark within this match.
local kills
local overlapSeconds=3
local function resetKills()
    kills={events=0,eventFloor=0,announced=0,effects=0,reasons=0,covered={}}
    P.matchKills=0
end
resetKills()
local recent = {} -- ephemeral duplicate filter, never saved
P.queues = {}
P.phase, P.preparing, P.completed = 0, false, false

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

-- Re-read at the gesture, even if the last display tick was recent. Only
-- the active event can stand in for a missing state on an event-only client.
-- The end of a countdown is never evidence that the gates actually opened.
local function phaseNow(raw)
    if loading or not P.mapCode then return 0 end
    if raw~=nil then eventStart=nil end
    if raw==4 or raw==5 then ending=true end
    if P.completed or raw==5 then return 5 end
    if ending then return 4 end
    if raw==1 or raw==2 or raw==3 then return raw end
    if raw~=nil and raw~=0 then return 0 end
    if gateEnd and gateEnd>GetTime() then return 2 end
    return eventStart and 3 or 0
end
function P:MatchPhase()
    return phaseNow(read(C_PvP and C_PvP.GetActiveMatchState))
end
function P:PreparationSeconds()
    if not gateEnd or not self.preparing then return nil end
    local phase=self:MatchPhase()
    if phase~=1 and phase~=2 then return nil end
    local left=math.ceil(gateEnd-GetTime())
    if left>0 then return left end
end
local phaseNames={[0]="PHASE UNKNOWN","PREPARATION","PREPARATION","LIVE","ENDING","MATCH OVER"}
function P:PhaseLabel()
    local caption=self.L(phaseNames[self:MatchPhase()])
    local left=self:PreparationSeconds()
    if left then return ("%s  %d:%02d"):format(caption,math.floor(left/60),left%60) end
    return caption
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
function P:GetReputationID(code)
    if not reps[code] or not self.teamKnown then return nil end
    return reps[code][self.horde and 2 or 1]
end
function P:GetReputation(code)
    local id = self:GetReputationID(code)
    if not id then return nil end
    local info = read(C_Reputation and C_Reputation.GetFactionDataByID, id)
    local name, rank = get(info,"name"), get(info,"reaction")
    local lo, hi = get(info,"currentReactionThreshold"), get(info,"nextReactionThreshold")
    local value = get(info,"currentStanding")
    if get(info,"factionID") ~= id or type(name) ~= "string" or name=="" or not count(rank)
        or rank < 1 or rank > 8 or not number(value) or value~=math.floor(value)
        or not number(lo) or not number(hi) then return nil end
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
local function playerRow(guid, final)
    if not playerGuid(guid) then return nil end
    local row = read(C_PvP and C_PvP.GetScoreInfoByPlayerGuid, guid)
    if get(row, "guid") == guid then return row end
    -- Some clients populate the final list before the GUID lookup. Only
    -- inspect public rows after completion and require the same player GUID.
    if final and C_PvP and C_PvP.GetScoreInfo then
        local n=read(GetNumBattlefieldScores)
        if count(n) and n<=80 then
            for i=1,n do
                row=read(C_PvP.GetScoreInfo,i)
                if get(row,"guid")==guid then return row end
            end
        end
    end
end
local function rememberTeam(me)
    -- A masked end-of-match read must not erase a known match assignment.
    -- UnitFactionGroup is the character's faction, not a match assignment.
    if finalTeam~=nil then
        -- A preparation assignment may change. Require independent agreement
        -- from the final player row and the live match before replacing it.
        if me then
            local side=factionIndex()
            if side~=nil and side==get(me,"faction") then finalTeam=side end
        end
        return
    end
    finalTeam=factionIndex()
    if finalTeam==nil then
        local side=get(me or playerRow(read(UnitGUID,"player")), "faction")
        if side==0 or side==1 then finalTeam=side end
    end
end
-- On-demand aggregate coverage. Never retain or print a player identifier.
function P:KillCoverage()
    return {map=self.mapCode,phase=self.phase,events=kills.events,card=kills.card,stat=kills.stat,
        total=self.matchKills,effects=kills.effects,reasons=kills.reasons}
end

-- Read only the matching row of the character's Killing Blows category.
-- The ordinal can change. Check its ID every time. Missing, skipped and
-- protected readings are not zero, including the pre-match baseline.
local killIDs={WSG=1497,AB=1496,DS=64181,AV=1495}
local function characterKills()
    local id=killIDs[P.mapCode]
    if not id or type(GetStatistic)~="function" then return end
    local function lookup(i)
        local ok,n,skip,key=pcall(GetStatistic,137,i)
        key=plain(key)
        if type(key)=="string" and key:match("^%d+$") then key=tonumber(key) end
        if not ok or key~=id then return end
        kills.slot=i
        if (issecretvalue and issecretvalue(skip)) or (canaccessvalue and not canaccessvalue(skip)) or skip then return end
        n=plain(n)
        if type(n)=="string" and n:match("^%d+$") then n=tonumber(n) end
        if count(n) then return n end
    end
    if kills.slot then
        local i=kills.slot
        kills.slot=nil
        local v=lookup(i)
        if kills.slot then return v end
    end
    -- If the client does not expose this category, avoid scanning every
    -- row on every live tick. A valid cached slot still gets checked above.
    if kills.retry and GetTime()<kills.retry then return end
    kills.retry=GetTime()+5
    local size=read(GetCategoryNumAchievements,137)
    if not count(size) or size>128 then return end
    for i=1,size do
        local v=lookup(i)
        if kills.slot then kills.retry=nil return v end
    end
end
local function celebrate(silent)
    if P.matchKills<=kills.announced then return end
    local delta=P.matchKills-kills.announced
    if P.Phone and P.Phone.active then
        P.Phone:Credit(delta,dead or silent or kills.cold)
        kills.cold=nil
    end
    session.kills=session.kills+delta
    kills.announced,kills.due=P.matchKills,nil
    if silent or P.demo or P.db.hudEnabled==false or P.db.locked==false then return end
    kills.effects=kills.effects+1
    if P.Phone and P.Phone.active then
        if P.Phone.mode~="off" then P:Audio("KO") end
        return
    end
    if P.UpdateHeat then P:UpdateHeat(true) end
    P:KillingBlow()
end
-- A score increase can precede PARTY_KILL or replace it entirely. Allow a
-- late event to fill that gap. Once its window closes, the next direct hit
-- starts from the verified total. Later batches do not extend older windows.
local function settleEvents(now)
    for floor,deadline in pairs(kills.covered) do
        if floor<=kills.eventFloor or now>deadline then
            kills.eventFloor=math.max(kills.eventFloor,floor)
            kills.covered[floor]=nil
        end
    end
end
-- The scanner shares the match lifetime but never changes the counters used
-- by heat, rewards or the ledger. Only public class and level leave this file.
local function reportKO(n,source,guid,unit,row)
    if not P.Phone or not P.Phone.RecordGuardKO or P.demo or not count(n) or n>9999 then return end
    kills.radio=kills.radio or {floor=0}
    local class,level
    if guid then
        if unit and read(UnitGUID,unit)==guid then
            local _,token=read(UnitClass,unit)
            local value=read(UnitLevel,unit)
            if read(UnitGUID,unit)==guid then class,level=token,value end
        end
        -- A score row can confirm class. Its honor level is not unit level.
        if not class then class=get(row or playerRow(guid),"classToken") end
    end
    P.Phone:RecordGuardKO(kills.radio,P.mapCode,n,source,class,level,n==kills.eventFloor+1)
end
local function advanceFloor(n,seed,source)
    if n<=P.matchKills then return false end
    P.matchKills=n
    if seed then
        -- First readable row after entering an already active game. These
        -- points may predate login, so restore them silently.
        kills.eventFloor,kills.announced,kills.due=n,n,nil
        kills.radio={floor=n}
    else
        -- Allow the direct event to win either arrival order. A delayed
        -- batch plays one reaction, never a manufactured series of hits.
        local now=GetTime()
        settleEvents(now)
        kills.covered[n]=now+overlapSeconds
        reportKO(n,source)
        if dead then kills.cold=true end
        if not kills.due or now>kills.due+overlapSeconds then kills.due=now+.25 end
    end
    return true
end
local function reconcileKills()
    local side=factionIndex() or finalTeam
    local row=playerRow(read(UnitGUID,"player"))
    if side==nil or get(row,"faction")~=side then return false end
    if not C_PvP.CanDisplayDeaths or read(C_PvP.CanDisplayDeaths)==true then
        local deaths=get(row,"deaths")
        if count(deaths) and deaths>0 then kills.died=true end
    end
    local n=get(row,"killingBlows")
    if not count(n) or kills.card and n<=kills.card then return false end
    local seed=not kills.fromStart and not kills.card
    kills.card=n
    return advanceFloor(n,seed,"Scoreboard")
end
local function sampleKills(phase,event,now)
    -- No extra timers. Scope all reads to the match ticker and transitions.
    if phase==1 or phase==2 then
        if engaged then return false end
        kills.fromStart=true
        if not kills.nextStat or now>=kills.nextStat then
            kills.nextStat=now+2
            kills.baseline=characterKills() or kills.baseline
        end
        return false
    end
    -- A masked phase suspends a confirmed reaction. Only resume it during
    -- live play, and account for an old hit without replaying it.
    if phase==0 then return false end
    if phase~=3 then kills.due=nil return false end
    if not engaged and (event=="PVP_MATCH_ACTIVE" or read(C_PvP and C_PvP.GetActiveMatchDuration)==0) then
        kills.fromStart=true
        kills.retry=nil
        kills.baseline=kills.baseline or characterKills()
    end
    if kills.due and now>=kills.due then celebrate(now>kills.due+overlapSeconds) end
    if kills.nextCheck and now<kills.nextCheck then return false end
    kills.nextCheck=now+.95
    local changed=reconcileKills()
    if kills.baseline then
        local total=characterKills()
        if total and total<kills.baseline then
            kills.baseline=nil
        elseif total then
            local delta=total-kills.baseline
            if not kills.stat or delta>kills.stat then
                kills.stat=delta
                changed=advanceFloor(delta,false,"Statistics") or changed
            end
        end
    end
    -- Mirror the native scoreboard request at a much lower cadence. Do not
    -- open the score frame, set a faction filter or mutate queue state.
    if not kills.nextRequest or now>=kills.nextRequest then
        kills.nextRequest=now+5
        read(RequestBattlefieldScoreData)
    end
    return changed
end
local function isOpponent(guid)
    local token = read(UnitTokenFromGUID, guid)
    if type(token) ~= "string" or read(UnitGUID, token) ~= guid then
        token = read(UnitGUID, "target") == guid and "target" or nil
    end
    if token then
        local enemy = read(UnitIsEnemy, "player", token)
        if enemy ~= nil then return enemy == true,token end
    end
    -- The token may have disappeared when the opponent died. Accept only
    -- a readable, identity-matched scoreboard row on the opposing team.
    local side = factionIndex()
    local row=side~=nil and playerRow(guid)
    return side~=nil and get(row,"faction")==1-side,token,row
end
local function personalHit(attacker, victim)
    if not P.mapCode or P.completed or P:MatchPhase()~=3 or P:LiveMap()~=P.mapCode then return end
    attacker, victim = plain(attacker), plain(victim)
    if not attacker or not victim then kills.reasons=kills.reasons+1 return end
    if not playerGuid(attacker) or not playerGuid(victim) or attacker==victim
        or attacker~=read(UnitGUID,"player") then return end
    local enemy,unit,row=isOpponent(victim)
    if not enemy then return end
    local now = GetTime()
    for guid, t in pairs(recent) do
        if now - t > overlapSeconds then recent[guid] = nil end
    end
    if recent[victim] then return end
    recent[victim] = now
    kills.events=kills.events+1
    settleEvents(now)
    kills.eventFloor=kills.eventFloor+1
    P.matchKills=math.max(P.matchKills,kills.eventFloor)
    reportKO(kills.eventFloor,"Direct",victim,unit,row)
    P:OnSignals()
    celebrate()
end

local function duration(v)
    if count(v) and v>0 and v<=86400 then return v end
end
-- Reuse the inbox's continuity rule. Both sides of a loading screen must
-- identify live play and the same start, allowing for whole-second clocks.
local function liveStart()
    local elapsed=duration(read(C_PvP and C_PvP.GetActiveMatchDuration))
    local now=elapsed and read(GetServerTime)
    if count(now) and now>elapsed and now<=4294967295 then return now-elapsed end
end

local function rankSample()
    local sample=read(P.ReadRank,P)
    if not sample then return nil end
    local total,season,cap,capped=get(sample,"total"),get(sample,"season"),get(sample,"cap"),get(sample,"capped")
    if not count(total) or (season~=nil and not count(season)) or (cap~=nil and not count(cap))
        or type(capped)~="boolean" then return nil end
    return {total=total,season=season,capped=capped or get(sample,"maxed")==true
        or (cap~=nil and cap>0 and total>=cap)}
end
local function observeMatch(code,phase,event)
    rememberTeam()
    if not observed then
        local bonus=read(P.BonusMap,P,code)
        if type(bonus)=="boolean" then entryBonus=bonus end
        observed=true
    end
    -- Retrying a hidden baseline is safe before the gates open. A reload
    -- into a running match supplies a result but no full-match reward sample.
    if engaged then return end
    if phase~=3 or event=="PVP_MATCH_ACTIVE" or read(C_PvP and C_PvP.GetActiveMatchDuration)==0 then
        entryRep=entryRep or P:GetReputation(code)
        entryRank=entryRank or rankSample()
    end
    if phase==3 then engaged=true end
end
local function outcomeIndex(value)
    if value==0 or value==1 or value==2 then return value end
end

-- The final score may overtake the delayed combat feedback or be amended
-- after the field meter has already reset. Settle only previously unseen
-- credits from this match. Never revive a combat effect on the results page.
local function settleMail(sample)
    local saved=result.saved
    if count(sample.d) and sample.d>0 then kills.died=true end
    if saved and sample.k==saved.k and (kills.fromStart or kills.card~=nil) then
        reportKO(sample.k,"Final score")
    end
    if not (P.Phone and P.Phone.active and saved and count(saved.k)) then return end
    if kills.died or result.verifiedKills~=saved.k then result.verifiedKills=nil end
    if sample.k==saved.k and sample.d==0 and not kills.died then result.verifiedKills=saved.k end
    if count(sample.k) and sample.k==saved.k and saved.k>kills.announced then
        if kills.fromStart or kills.card~=nil then
            P.Phone:Credit(saved.k-kills.announced,true,saved.k)
        end
        kills.announced=saved.k
    end
    P.Phone:FinalScore(saved,result.verifiedKills==saved.k,result.mailStarted)
    result.mailStarted=true
end

-- One outcome, possibly several reads. Never substitute time spent in queue,
-- time since login, an assist, or a faction's total standing for match data.
local function recordResult()
    if not result or not P.mapCode or GetTime()>result.untilTime then return false end
    if result.winner==nil and read(C_PvP and C_PvP.GetActiveMatchState)==5 then
        result.winner=outcomeIndex(read(C_PvP and C_PvP.GetActiveMatchWinner))
            or outcomeIndex(read(GetBattlefieldWinner))
    end
    if result.winner==nil then return false end
    local me = playerRow(read(UnitGUID,"player"),true)
    rememberTeam(me)
    if finalTeam==nil then return false end
    local outcome = result.winner==2 and 2 or result.winner==finalTeam and 1 or 0
    local row = {code=P.mapCode, result=outcome, ended=result.ended, rpBonus=entryBonus,
        repID=entryRep and entryRep.id or P:GetReputationID(P.mapCode)}
    result.seconds = result.seconds or duration(read(C_PvP and C_PvP.GetActiveMatchDuration))
    row.seconds = result.seconds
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
        local rep = P:GetReputation(P.mapCode)
        if rep and rep.id==entryRep.id and rep.remaining<=entryRep.remaining then
            row.rep=entryRep.remaining-rep.remaining
        end
    end
    if entryRank and not entryRank.capped then
        local rank=rankSample()
        -- A weekly ceiling can hide part of the reward. Exclude that match
        -- even when a provisional zero was readable before the award.
        if rank and rank.capped then result.clipped=true end
        if result.clipped then
            row.rpClipped=true
        elseif rank and rank.season==entryRank.season and rank.total>=entryRank.total then
            row.rp=rank.total-entryRank.total
        end
    end
    local ledger=P:Dashboard()
    if result.saved then
        local old=result.saved.result
        local changed=ledger:Amend(result.saved,row,true)
        if changed and P.Phone and P.Phone.TraceResult then P.Phone:TraceResult(result.saved) end
        if changed or row.k~=nil and row.d~=nil then settleMail(row) end
        if changed and old~=outcome and not result.careerOnly then
            local keys={[0]="losses","wins","draws"}
            session[keys[old]]=math.max(0,session[keys[old]]-1)
            session[keys[outcome]]=session[keys[outcome]]+1
        end
        return changed
    end
    result.saved=ledger:Add(row,result.careerOnly)
    if not result.saved then return false end
    if P.Phone and P.Phone.TraceResult then P.Phone:TraceResult(result.saved) end
    settleMail(row)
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
    return {seen=0,direct=0,near=0,checked=0,short=0,wide=0,missing=false}
end
local function observe(row,unit,limit,ally)
    row.seen=row.seen+1
    local sq,valid=read(UnitDistanceSquared,unit)
    if valid==true and number(sq) and sq>0 then
        row.direct=row.direct+1
        if sq<=limit*limit then row.near=row.near+1 end
        if ally and sq<=6400 then row.wide=row.wide+1 end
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
local function contactsAllowed(phase)
    return phase==1 or phase==2 or phase==3
end
local function pressure()
    if not contactsAllowed(P.phase) or read(UnitIsDeadOrGhost,"player")~=false then return nil end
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
    -- A short plate horizon must not throw away verified teammate ranges.
    -- Only report the wider count separately, never divide it by plate count.
    if r.mode=="split" and not a.missing and a.seen>0 and a.direct==a.seen then
        r.allyRange,r.allies=80,1+a.wide
    end
    return r
end

-- The segmented balance only applies to a common range. A plate outside
-- that range is still an observation, never an assertion of a safe area.
function P:PressureLevel(r)
    if not r or not r.range or r.partialAlly or r.partialEnemy or
        (r.mode~="direct" and r.mode~="approx") or not count(r.allies) or r.allies<1
        or not count(r.enemies) then return r and r.mode=="split" and "Partial" or "Unknown",0 end
    local a,e=r.allies,r.enemies
    if e==0 then return "No contact",0 end
    if e>=2*a then return "Critical",8 end
    local level=e*5>a*6 and "High" or e*5>=a*4 and "Even" or "Low"
    return level,math.max(1,math.min(7,math.floor(.5+8*e/(a+e))))
end
if P.RegisterTranslations then P.RegisterTranslations{
    ["A %s 80 yd   /   E %s seen"]={"A %s 80 m   /   E %s vus","A %s 80 m   /   E %s vistos","С %s 80м   /   В %s вид.","V %s 80 m   /   F %s Sicht","友%s 80码   /   敌%s可见","아%s 80m   /   적%s감지"},
} end
function P:PressureText()
    local L=self.L
    local r=self.pressure
    if self:EnemyPlatesOff() then
        return L("Enable enemy plates"),L("Enable enemy nameplates in Options. Friendly plates can stay off.")
    end
    if self:IsPreview() then return L("Nearby"),L("Pressure uses live battleground contacts only.") end
    if not r or r.mode=="off" or not contactsAllowed(self.phase) or self:MatchPhase()~=self.phase then
        return L("NEARBY   /   UNKNOWN"),L("No current contact sample.")
    end
    if r.range then
        local units=(r.mode=="approx" and "~" or "")..r.range..L(" yd")
        local label = L("A %d   /   E %d    %s"):format(r.allies,r.enemies,units)
        local method=r.mode=="direct" and "checked distances" or r.spell and "spell / group estimates" or "group range estimate"
        local level=L(self:PressureLevel(r))
        return level.."  "..label,L("Allies include you. Enemy plates only. %s, %s."):format(units,L(method)),r
    end
    local foes=r.plates==0 and (r.partialEnemy and "?" or "0") or r.plates..(r.partialEnemy and "+" or "")
    local allies=r.allies..(r.partialAlly and "+" or "")
    local label = L(r.allyRange==80 and "A %s 80 yd   /   E %s seen" or "A %s ~40 yd   /   E %s seen"):format(allies,foes)
    local hint = L("You + nearby teammates (%s/%s checked, %s). %s enemy plates."):format(r.checked,r.group,L(r.checked==0 and "no reading" or r.source),foes)
    return label,hint..L(" Separate counts (4+ per side). No balance estimate."),nil,r
end

local function scoreText(id)
    local info = read(C_UIWidgetManager.GetIconAndTextWidgetVisualizationInfo,id)
    if get(info,"shownState") ~= 1 then return nil end
    local text = get(info,"text")
    if type(text) == "string" and #text<=1024 then
        local before,v,m,after=text:match("^(.-)(%d+)%s*/%s*(%d+)(.*)$")
        if v and not before:match("[-+.,%d]$") and not before:match("%d%s+$") and not after:match("^[.,]%d")
            and not after:match("%d%s*/%s*%d") then
            return tonumber(v),tonumber(m)
        end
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
    local pair
    if code=="AB" then
        local a,m1 = scoreText(1893)
        local h,m2 = scoreText(1894)
        if count(a) and count(h) and count(m1) and m1 == m2 and m1 >= 100 and a <= m1 and h <= m1 and fitsMatch(a,h,m1) then
            pair={alliance=a,horde=h,goal=m1,source=1893}
            if P.phase~=3 then return pair end
        end
    end
    local widget = scoreBars[code]
    if not widget then return nil end
    local bar = read(w.GetDoubleStatusBarWidgetVisualizationInfo,widget)
    if get(bar,"shownState") ~= 1 then return pair end
    local a,h,max = get(bar,"leftBarValue"),get(bar,"rightBarValue"),get(bar,"leftBarMax")
    if not count(max) or get(bar,"rightBarMax") ~= max then return pair end
    if code=="WSG" and max ~= 3 or code~="WSG" and max < 100 then return pair end
    if count(a) and count(h) and a <= max and h <= max and fitsMatch(a,h,max) then
        -- Independent visible sources sometimes update on separate frames.
        if pair and (pair.alliance~=a or pair.horde~=h or pair.goal~=max) then return nil end
        return pair or {alliance=a,horde=h,goal=max,source=widget}
    end
    return pair
end

-- A conditional estimate of resource ticks, never a predicted match result.
-- Keep only a running sample per side. Do not import a scoring table from
-- another client, infer ownership from scores or extrapolate flag captures.
local pace
local function ownership()
    if not P.teamKnown or not P.Control or P.demo then return end
    local key,alliance="",0
    local total=P.mapCode=="AB" and 5 or 4
    for i=1,total do
        local owner=P:Control(i)
        if owner~="allied" and owner~="enemy" then return end
        local a=(owner=="enemy")==P.horde
        key=key..(a and "A" or "H")
        if a then alliance=alliance+1 end
    end
    if alliance>0 and alliance<total then return key,alliance,total-alliance end
end
local function step(row,value,now)
    local gain=value-row.value
    local elapsed=row.last and now-row.last
    if gain==0 then return not elapsed or elapsed<=(row.period and row.period+.75 or 20) end
    if gain<0 or row.gain and gain~=row.gain then return false end
    if elapsed then
        if elapsed<.5 or elapsed>20 or row.period and math.abs(elapsed-row.period)>.75 then return false end
        row.period=row.period and (.75*row.period+.25*elapsed) or elapsed
    end
    row.value,row.last,row.gain,row.ticks=value,now,gain,row.ticks+1
    return true
end
local function sampleScore()
    local s=P.scores
    if not s or P.phase~=3 or (P.mapCode~="AB" and P.mapCode~="DS") or
        s.alliance>=s.goal or s.horde>=s.goal then pace=nil return end
    local key,a,h=ownership()
    if not key then pace=nil return end
    local now=GetTime()
    -- Invalidate on *which* bases changed, even if their totals did not.
    -- A Darkspear deposit or skipped tick must start a fresh sample.
    if not pace or key~=pace.key or s.goal~=pace.goal or s.source~=pace.source or
        not step(pace.a,s.alliance,now) or not step(pace.h,s.horde,now) then
        pace={key=key,goal=s.goal,source=s.source,a={value=s.alliance,ticks=0,bases=a},
            h={value=s.horde,ticks=0,bases=h}}
    end
end
local function finishTime(row,now)
    if row.ticks<4 or now-row.last>row.period+.75 then return end
    return row.last+row.period*math.ceil((pace.goal-row.value)/row.gain)
end
function P:ScoreProjection()
    if not pace or self.phase~=3 or self:MatchPhase()~=3 or pace.key~=ownership() then return nil,"Unknown" end
    local now=GetTime()
    local a,h=finishTime(pace.a,now),finishTime(pace.h,now)
    if not a or not h then return nil,"Changing" end
    local finish=math.min(a,h)
    if finish<=now or finish-now>7200 then return nil,"Unknown" end
    local function estimate(row)
        local ticks=math.floor((finish-row.last)/row.period+.00001)
        return math.min(pace.goal,row.value+ticks*row.gain)
    end
    return {alliance=estimate(pace.a),horde=estimate(pace.h),seconds=math.ceil(finish-now),
        basesA=pace.a.bases,basesH=pace.h.bases},"Stable"
end

-- Match completion, the final widgets and the player's scorecard can arrive
-- in any order. Drop the live sample and keep the first verified final pair.
local function finishMatch()
    kills.due,P.matchKills=nil,0
    local prev = P.scores
    if not P.completed or prev and not fitsMatch(prev.alliance,prev.horde,prev.goal) then P.scores = nil end
    P.phase, P.completed, P.preparing, P.pressure = 5, true, false, nil
    if P.Phone and P.Phone.ResetPickups then P.Phone:ResetPickups() end
    gateEnd,countdown,eventStart,pace=nil,nil,nil,nil
    if P.CancelConfirm then P:CancelConfirm() end
    if P.CancelCount then P:CancelCount() end
end
local function updateScore()
    local prev = P.scores
    if P.completed and prev then return false end
    local nextScore = scoreboard()
    if (prev == nil) ~= (nextScore == nil) or prev and nextScore and
        (prev.alliance ~= nextScore.alliance or prev.horde ~= nextScore.horde or prev.goal ~= nextScore.goal or
         prev.source ~= nextScore.source) then
        P.scores = nextScore
        return true
    end
    return false
end

local function beginResult(winner,seconds)
    if not observed then return end
    if not result then
        result={ended=read(GetServerTime),untilTime=GetTime()+12}
        -- A few one-shot reads cover delayed awards without leaving an idle
        -- ticker. A newer match invalidates every callback from this match.
        if C_Timer and C_Timer.NewTimer then
            local pending=result
            for _,delay in ipairs({0.5,2,5,10}) do
                C_Timer.NewTimer(delay,function()
                    if result~=pending or loading or GetTime()>pending.untilTime
                        or P:LiveMap()~=P.mapCode then return end
                    local changed=recordResult()
                    if updateScore() or changed then P:OnSignals() end
                end)
            end
        end
    end
    if GetTime()>result.untilTime or winner~=nil and result.explicit and result.winner~=winner then return end
    -- A state-change notification can precede the final winner. The first
    -- explicit completion wins over a provisional terminal-state read.
    if winner~=nil then result.winner,result.explicit=winner,true end
    result.seconds=seconds or result.seconds
    recordResult()
end

local function enterField(code,raw)
    local start=raw==3 and liveStart()
    local same=code and code==P.mapCode and not P.completed and not ending
        and start and kills.start and math.abs(start-kills.start)<=2
    if P.Phone and P.Phone.TraceField then P.Phone:TraceField(code,same) end
    if not same then
        if P.Phone and P.Phone.ResetPickups then P.Phone:ResetPickups(code) end
        resetKills()
        kills.start=start
        finalTeam, result, observed = nil, nil, false
        entryRep, entryRank, entryBonus, engaged = nil, nil, nil, false
        recent = {}
    end
    -- Rebind the chat and clear drafts and pending gestures even on a
    -- confirmed return. The score and reward baselines above stay intact.
    local life=same and P.Phone and P.Phone.life
    if P.Phone and P.Phone.root then P.Phone:NewField(code) end
    P.practiceKills=0
    if P.ForgetFieldNotes then P:ForgetFieldNotes() end
    if P.readings then P.readings:Hide() end
    P.mapCode, P.completed, P.preparing, P.phase = code, false, false, 0
    P.scores, P.pressure = nil, nil
    eventStart, ending, countdown, pace = nil, nil, nil, nil
    gateEnd, lastSample = nil, nil
    dead = read(UnitIsDeadOrGhost,"player")
    if same and dead==true then kills.died=true end
    if life and dead==false then P.Phone.life=life end
end
local function refresh(force,event)
    if loading then return end
    local changed = queues() or force
    local code = P:LiveMap()
    local side = read(UnitFactionGroup,"player")
    local known = side == "Horde" or side == "Alliance"
    if known ~= P.teamKnown or (side=="Horde") ~= P.horde then changed = true end
    P.horde, P.teamKnown = side == "Horde", known
    local raw=code and read(C_PvP and C_PvP.GetActiveMatchState)
    if code ~= P.mapCode or code and event=="PLAYER_ENTERING_WORLD" or
        code and P.completed and event=="PVP_MATCH_ACTIVE" and raw==3 then
        enterField(code,raw)
        changed = true
    elseif raw==3 and not P.completed and not ending and not kills.start then
        kills.start=liveStart()
    end
    local phone=P.Phone and P.Phone.active
    if phone and not code and P.Phone.entered then P.Phone:Deliver() end
    if code and not P.completed then
        if not phone then learnProbes() end
        local now = GetTime()
        if event=="PVP_MATCH_ACTIVE" and raw==nil and not ending then eventStart=true end
        if raw~=nil then eventStart=nil end
        if raw==3 or raw==4 or raw==5 or eventStart or gateEnd and gateEnd<=now then gateEnd=nil end
        local phase=phaseNow(raw)
        if P.phase~=phase then
            if P.CancelConfirm then P:CancelConfirm() end
            if P.CancelCount then P:CancelCount() end
            P.phase, P.preparing = phase, phase==1 or phase==2
            if P.preparing and P.readings then P.readings:Hide() end
            lastSample, changed=nil,true
        end
        local left=P:PreparationSeconds()
        if left~=countdown then countdown,changed=left,true end
        if sampleKills(phase,event,now) then changed=true end
        -- A reload into the results screen must not record the same result again.
        if phase==1 or phase==2 or phase==3 then observeMatch(code,phase,event) end
        if phase == 5 then
            beginResult()
            finishMatch()
            changed = true
        end
        if not phone and (not lastSample or now - lastSample >= 1.9) then
            local current=pressure()
            local old=P.pressure
            if (old==nil)~=(current==nil) then changed=true
            elseif current then
                for k,v in pairs(current) do if old[k]~=v then changed=true break end end
                if old.range~=current.range or old.allyRange~=current.allyRange or old.spell~=current.spell then changed=true end
            end
            P.pressure, lastSample = current, now
        end
    end
    if result and (event=="UPDATE_FACTION" or event=="MAJOR_FACTION_RENOWN_LEVEL_CHANGED"
        or event=="PVP_MATCH_STATE_CHANGED") and recordResult() then
        changed=true
    end
    if code and updateScore() then changed = true end
    local previous=pace
    sampleScore()
    if previous~=pace then changed=true end
    local running = (code and not P.completed) or #P.queues > 0
    if timer and not running then timer:Cancel(); timer = nil
    elseif running and not timer and C_Timer and C_Timer.NewTicker then
        timer = C_Timer.NewTicker(1, function() refresh(false) end)
    end
    if not phone and P.CheckLocalDrift and P:CheckLocalDrift() then changed=true end
    if changed then P:OnSignals()
    elseif pace and P.readings and P.readings.view=="score" and P.readings:IsVisible() then
        P:RefreshReadings()
    end
end

local function dispatch(_, event, first, second)
    if event == "PLAYER_LEAVING_WORLD" then
        loading = true
        eventStart,gateEnd,pace=nil,nil,nil
        P.phase,P.preparing,P.pressure=0,false,nil
        if P.Phone and P.Phone.ResetPickups then P.Phone:ResetPickups() end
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
        if P:MatchPhase()==3 and not dead then
            kills.died=true
            if P.Phone and P.Phone.active then
                P.Phone.life=0
                if kills.due then kills.cold=true end
            end
            if P.Phone and P.Phone.TraceEvent then P.Phone:TraceEvent("deaths") end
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
        if kind~=0 or not number(left) or left<0 or left>600 or not P.mapCode or
            P.completed or ending or P:LiveMap()~=P.mapCode then return end
        gateEnd,eventStart=GetTime()+left,nil
    elseif event == "PVP_MATCH_COMPLETE" then
        if not P.mapCode or P:LiveMap() ~= P.mapCode then return end
        beginResult(outcomeIndex(plain(first)),duration(plain(second)))
        finishMatch()
    elseif event=="AREA_POIS_UPDATED" then
        if P.completed or (P.mapCode~="AB" and P.mapCode~="DS") then return end
    elseif event == "UPDATE_BATTLEFIELD_SCORE" or event == "UPDATE_UI_WIDGET" then
        if event == "UPDATE_UI_WIDGET" then
            if P.completed and P.scores or not scoreBars[P.mapCode] then return end
            local id = get(plain(first),"widgetID")
            if id ~= scoreBars[P.mapCode] and not (P.mapCode == "AB" and (id == 1893 or id == 1894))
                and not (P.mapCode=="DS" and id==7860 and not P.completed) then return end
            if not P.completed then refresh(false,event) return end
        end
        if not P.completed then
            if event=="UPDATE_BATTLEFIELD_SCORE" and P.mapCode and P:LiveMap()==P.mapCode
                and P:MatchPhase()==3 and reconcileKills() then P:OnSignals() end
            return
        end
        if P:LiveMap() ~= P.mapCode then return end
        local changed = updateScore()
        if event == "UPDATE_BATTLEFIELD_SCORE" and recordResult() then changed = true end
        if changed then P:OnSignals() end
        return
    end
    refresh(event == "PVP_MATCH_COMPLETE" or event == "UPDATE_FACTION",event)
end
function P:ProbeEvents()
    if not frame then return end
    local listen=not (self.Phone and self.Phone.active)
    for _,event in ipairs({"CVAR_UPDATE","SPELLS_CHANGED"}) do
        pcall(listen and frame.RegisterEvent or frame.UnregisterEvent,frame,event)
    end
    probes=nil
end
function P:InitSignals()
    if frame then return end
    self:Dashboard()
    frame = CreateFrame("Frame")
    for _, event in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","ZONE_CHANGED_NEW_AREA","LOADING_SCREEN_DISABLED",
        "UPDATE_BATTLEFIELD_STATUS","PVP_MATCH_STATE_CHANGED","PVP_MATCH_ACTIVE","START_TIMER",
        "PVP_MATCH_COMPLETE","UPDATE_BATTLEFIELD_SCORE","UPDATE_UI_WIDGET","PARTY_KILL","PLAYER_DEAD",
        "PLAYER_ALIVE","PLAYER_UNGHOST","UPDATE_FACTION","MAJOR_FACTION_RENOWN_LEVEL_CHANGED",
        "AREA_POIS_UPDATED"}) do
        pcall(frame.RegisterEvent,frame,event)
    end
    self:ProbeEvents()
    frame:SetScript("OnEvent",dispatch)
    refresh(true)
end

-- Forever's rank bar uses progression within a rank. Match deltas and the
-- weekly ceiling use cumulative points instead, including across rank-ups.
local rankFaction = 2800
local function rankFloor(level)
    if level==0 then return 0 end
    local total = read(C_MajorFactions.GetTotalReputationForRenownLevel,rankFaction,level)
    if count(total) and total>0 then return total end
end
function P:ReadRank()
    local api = C_MajorFactions
    local info = read(api and api.GetMajorFactionProgressionInfo,rankFaction)
    if not info then return nil end
    local level,current = get(info,"renownLevel"),get(info,"renownReputationEarned")
    local threshold,last = get(info,"renownLevelThreshold"),get(info,"maxLevel")
    if not count(level) or not count(current) or not count(threshold) then return nil end
    if not count(last) or last==0 then last=nil end
    if last and level>last then return nil end
    local floor = rankFloor(level)
    local maxed = level==last
    if not maxed and (threshold==0 or current>threshold) then return nil end
    local total = floor and floor+current
    local week = get(info,"currentWeekProgressiveMaxLevel")
    -- A zero limit on the native panel means no progressive cap.
    if not count(week) or week==0 or last and week>last then week=nil end
    local cap = week and rankFloor(week)
    local season = read(GetCurrentArenaSeason)
    local capped = maxed or (week and level>=week) or (cap and total and total>=cap)
        or read(api.IsWeeklyRenownCapped,rankFaction)==true
    return {level=level, current=current, threshold=threshold, total=total, maxLevel=last,
        maxed=maxed, remaining=maxed and 0 or threshold-current, cap=cap,
        weekLeft=cap and total and math.max(0,cap-total), capped=capped, season=count(season) and season or nil}
end

-- BattlemasterList IDs on Forever 1.60.1.71619. A missing or conflicting
-- listing leaves the bonus unknown. Do not infer holidays from the date.
local rankMaps = {[1]="AV",[2]="WSG",[3]="AB",[1157]="DS"}
function P:BonusMap(code)
    local info = C_PvP and C_PvP.GetBattlegroundInfo
    if not info or not reps[code] then return nil end
    local size = read(GetNumBattlegroundTypes)
    if not count(size) or size>128 then return nil end
    local bonus
    for i=1,size do
        local bg = read(info,i)
        if bg and get(bg,"isRandom")==false and get(bg,"isTrainingGround")==false then
            local id,map = get(bg,"battlegroundID"),maps[get(bg,"mapID")]
            local key = rankMaps[id]
            if (key==code and (not map or map==code)) or (not id and map==code) then
                local flag = get(bg,"isHoliday")
                if type(flag)~="boolean" or bonus~=nil and bonus~=flag then return nil end
                bonus=flag
            elseif key==code or map==code then
                return nil
            end
        end
    end
    return bonus
end

-- Keep integer totals until the last division. The estimate is a pace, not
-- an exact list of future results. A measured zero is never a default reward.
local function rankPace(points,percent,s,win,loss)
    local nw,nl = s.w>0 and s.w or 1, s.l>0 and s.l or 1
    local sw = s.w>0 and (s.sumV or s.gainV*nw) or win
    local sl = s.l>0 and (s.sumD or s.gainD*nl) or loss
    local gain = percent*sw*nl + (100-percent)*sl*nw
    if gain>0 then return math.ceil(points*100*nw*nl/gain) end
end

function P:RankPlan(rank,code,percent,ledger,context)
    local plan={status="unknown",w=0,l=0,n=0}
    if not rank or not reps[code] or not count(percent) or percent>100 then return plan end
    if rank.maxed then plan.status="max" return plan end
    if rank.capped then plan.status="capped" return plan end
    local left=rank.remaining
    if not count(left) or left==0 then return plan end
    if rank.weekLeft and rank.weekLeft<left then plan.status="capped" return plan end
    if context then
        plan.bonus=context.bonus
    elseif rank.demo then
        if rank.bonus then plan.bonus=rank.bonus[code] end
    else
        plan.bonus=self:BonusMap(code)
    end
    local s = ledger and ledger:RankSample(code,plan.bonus) or {n=0,w=0,l=0}
    plan.w,plan.l,plan.n,plan.gainV,plan.gainD=s.w,s.l,s.n,s.gainV,s.gainD
    local measured = (percent==0 or s.w>0) and (percent==100 or s.l>0)
    plan.status="unavailable"
    if not measured and code=="AV" then return plan end
    -- Community estimates on these three maps disagree. Never write these
    -- assumptions to the ledger. Measured outcomes replace them individually.
    local fast=rankPace(left,percent,s,150,35)
    local slow=rankPace(left,percent,s,100,25)
    if plan.bonus==true then slow=fast elseif plan.bonus==false then fast=slow end
    if fast and slow then
        plan.status=measured and "measured" or "provisional"
        plan.low,plan.high=fast,slow
    end
    return plan
end
