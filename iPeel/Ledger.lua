-- Per-character totals, bounded match history and a single reload checkpoint.
-- Live observations and practice use separate instances of this model.
local _, P = ...
local Ledger = {}
Ledger.__index = Ledger
local codes = { "WSG", "AB", "DS", "AV" }
local valid = { WSG=true, AB=true, DS=true, AV=true }
local historyLimit, sessionLimit, sampleLimit = 64, 256, 20
local outcomes = { [0]="losses", "wins", "draws" }
local measures = { "k", "d", "hk", "honor", "seconds", "rep", "rp" }
local totals = { "wins", "losses", "draws", "kills", "deaths", "rated", "bestKills", "deathless",
    "kN", "dN", "pairedK", "pairedD",
    "hk", "hkN", "honor", "honorN", "rep", "repN", "seconds", "timeN", "paired", "pairedHonor", "pairedSeconds" }

local function count(n)
    return type(n) == "number" and n >= 0 and n < 1e14 and n == math.floor(n)
end
local function copy(t)
    local result = {}
    for k,v in pairs(t) do result[k]=v end
    return result
end
local function ratio(n,d)
    if d > 0 then return n/d end
end
local function rowOf(data)
    if type(data) ~= "table" or not valid[data.code] or not outcomes[data.result] then return nil end
    local row = {code=data.code, result=data.result}
    for _,k in ipairs(measures) do
        local v = data[k]
        if count(v) and v < 1e10 then row[k]=v end
    end
    if row.seconds and (row.seconds < 1 or row.seconds > 86400) then row.seconds=nil end
    if row.rep and row.rep > 84000 then row.rep=nil end
    if data.rpClipped==true then row.rp=nil end
    if count(data.repID) and data.repID>0 then row.repID = data.repID end
    if type(data.rpBonus)=="boolean" then row.rpBonus=data.rpBonus end
    if count(data.ended) then row.ended = data.ended end
    return row
end
local function repairStreak(t)
    if not count(t.streak) then t.streak=nil end
    if not count(t.best) then t.best=nil end
end
local observations={kills="kN",deaths="dN",honor="honorN",hk="hkN",rep="repN",seconds="timeN"}
-- A partial profile can contain a sum with no sample count, or a count
-- with no sum. Keep the original numbers separately on the affected map.
-- They must never become the numerator of the next measured match.
local function isolate(t,key)
    if count(t[key]) and t[key]>0 then
        local prior=type(t.unverified)=="table" and t.unverified or {}
        if prior[key]==nil then prior[key]=t[key] end
        t.unverified=prior
    end
    t[key]=nil
end
local function scorecard(t,legacy)
    -- Earlier builds counted paired K/D without storing individual counts.
    -- restoreTotals migrates those intact pairs after reading the rows.
    t = type(t)=="table" and t or {}
    local oldPair=legacy and count(t.rated) and t.rated>0
    if oldPair and (not count(t.kills) or not count(t.deaths)) then
        if count(t.kills) then t.kN=t.rated end
        if count(t.deaths) then t.dN=t.rated end
        isolate(t,"rated")
        oldPair=false
    end
    for value,n in pairs(observations) do
        local paired=oldPair and (value=="kills" or value=="deaths")
        if not count(t[value]) or not paired and (not count(t[n]) or t[n]==0) then
            isolate(t,value)
            isolate(t,n)
        end
    end
    if not oldPair and (not count(t.rated) or t.rated==0 or not count(t.pairedK) or not count(t.pairedD)) then
        isolate(t,"rated")
        isolate(t,"pairedK")
        isolate(t,"pairedD")
    end
    if not count(t.paired) or t.paired==0 or not count(t.pairedHonor)
        or not count(t.pairedSeconds) or t.pairedSeconds==0 then
        isolate(t,"paired")
        isolate(t,"pairedHonor")
        isolate(t,"pairedSeconds")
    end
    for _,k in ipairs(totals) do if not count(t[k]) then t[k]=0 end end
    for _,k in ipairs({"bestK","bestD","bestHonor"}) do if not count(t[k]) then t[k]=nil end end
    if type(t.bestKD)~="number" or not (t.bestKD>=0 and t.bestKD<1e10) then t.bestKD=nil end
    if not t.bestKD or not t.bestK or not t.bestD or t.bestD==0 then t.bestK,t.bestD=nil,nil end
    repairStreak(t)
    return t
end
local function newTotals(t,legacy)
    t = type(t)=="table" and t or {}
    for _,code in ipairs(codes) do t[code]=scorecard(t[code],legacy) end
    return t
end
local function history(data,limit)
    limit=limit or historyLimit
    local rows,counts = {},{}
    if type(data) == "table" then
        -- Lua 5.1 may report any border for a table with holes. Check every
        -- slot in the bounded window, including entries after an empty slot.
        local last=math.max(sessionLimit,#data)
        for offset=0,sessionLimit-1 do
            local r = rowOf(data[last-offset])
            if r and (counts[r.code] or 0) < limit then
                counts[r.code] = (counts[r.code] or 0)+1
                table.insert(rows,1,r)
            end
        end
    end
    return rows
end
local function streak(t,result)
    t.streak = result==1 and (t.streak or 0)+1 or 0
    t.best = math.max(t.streak,t.best or 0)
end
local function bestRatio(t,kd,k,d)
    if kd and (not t.bestKD or kd>t.bestKD or kd==t.bestKD and (k or -1)>(t.bestK or -1)) then
        t.bestKD,t.bestK,t.bestD = kd,k,d
    end
end
local function accumulate(t,r)
    local result = outcomes[r.result]
    t[result]=t[result]+1
    streak(t,r.result)
    if r.k then
        t.kills,t.kN = t.kills+r.k,t.kN+1
        t.bestKills = math.max(t.bestKills,r.k)
    end
    if r.d then t.deaths,t.dN = t.deaths+r.d,t.dN+1 end
    if r.k and r.d then
        t.rated,t.pairedK,t.pairedD = t.rated+1,t.pairedK+r.k,t.pairedD+r.d
        if r.d==0 then t.deathless = math.max(t.deathless,r.k)
        else bestRatio(t,r.k/r.d,r.k,r.d) end
    end
    if r.hk then t.hk,t.hkN = t.hk+r.hk,t.hkN+1 end
    if r.rep then t.rep,t.repN = t.rep+r.rep,t.repN+1 end
    if r.seconds then t.seconds,t.timeN = t.seconds+r.seconds,t.timeN+1 end
    if r.honor then
        t.honor,t.honorN = t.honor+r.honor,t.honorN+1
        t.bestHonor = math.max(t.bestHonor or 0,r.honor)
        if r.seconds then
            t.paired,t.pairedHonor,t.pairedSeconds = t.paired+1,t.pairedHonor+r.honor,t.pairedSeconds+r.seconds
        end
    end
end

local function restoreTotals(saved,stats)
    -- The retained rows may cover only part of a career. Their sums are
    -- lower bounds, never additional matches on top of the saved totals.
    local recent,run = newTotals(),{}
    for _,r in ipairs(saved.rows) do
        accumulate(recent[r.code],r)
        streak(run,r.result)
    end
    local complete=true
    for _,code in ipairs(codes) do
        local t,seen=stats[code],recent[code]
        if (not count(saved.schema) or saved.schema<2) and t.kN==0 and t.dN==0 then
            -- Before schema 2 only paired K/D was counted. Recover individual
            -- readings still present in history exactly once.
            t.pairedK,t.pairedD=t.kills,t.deaths
            t.kills,t.deaths=t.kills+(seen.kills-seen.pairedK),t.deaths+(seen.deaths-seen.pairedD)
            t.kN,t.dN=t.rated+(seen.kN-seen.rated),t.rated+(seen.dN-seen.rated)
        end
        for _,k in ipairs(totals) do t[k]=math.max(t[k],seen[k]) end
        bestRatio(t,seen.bestKD,seen.bestK,seen.bestD)
        if seen.bestHonor then t.bestHonor=math.max(t.bestHonor or 0,seen.bestHonor) end
        if seen.best then t.best=math.max(t.best or 0,seen.best) end
        if not t.streak then t.streak=seen.streak end
        if t.wins~=seen.wins or t.losses~=seen.losses or t.draws~=seen.draws then complete=false end
    end
    -- Per-map eviction can create a false cross-map streak in old rows.
    if complete then
        saved.streak=saved.streak or run.streak
        saved.best=saved.best or run.best
    end
end
local function new(db,player)
    local saved = type(db.ledger)=="table" and db.ledger or {}
    db.stats = newTotals(db.stats,not count(saved.schema) or saved.schema<2)
    saved.rows = history(saved.rows)
    repairStreak(saved)
    restoreTotals(saved,db.stats)
    if not count(saved.schema) or saved.schema<2 then saved.schema=2 end
    db.ledger = saved
    return setmetatable({db=db, player=player, standing={}, session={stats=newTotals(),rows={}}}, Ledger)
end
function P:NewDashboard()
    return new({})
end
function P:Dashboard()
    if not self.ledger or self.ledger.db ~= self.db then self.ledger = new(self.db,self) end
    return self.ledger
end
function P:GetStats(code)
    if valid[code] then return self:Dashboard().db.stats[code] end
end
function Ledger:ResetSession()
    self.session={stats=newTotals(),rows={}}
    self.revision=(self.revision or 0)+1
    self.db.ledger.checkpoint=nil
    self.beforeSession=nil
    if self.player and self.player.ResetObservedSession then self.player:ResetObservedSession() end
end

-- Copy only ledger data. No frame, player object, live match, history row
-- reference or unchecked saved key crosses the session boundary.
local function checkpoint(session)
    local saved={schema=2,rows=history(session.rows,sessionLimit),stats={},
        streak=session.streak,best=session.best}
    repairStreak(saved)
    local stats=type(session.stats)=="table" and session.stats or {}
    for _,code in ipairs(codes) do
        local src,t=stats[code],{}
        if type(src)=="table" then
            for _,key in ipairs(totals) do t[key]=src[key] end
            t.bestK,t.bestD,t.bestKD,t.bestHonor=src.bestK,src.bestD,src.bestKD,src.bestHonor
            t.streak,t.best=src.streak,src.best
        end
        saved.stats[code]=scorecard(t)
    end
    restoreTotals(saved,saved.stats)
    return saved
end
function P:InitSessionCheckpoint()
    if self.checkpointFrame then return end
    local frame=CreateFrame("Frame")
    self.checkpointFrame=frame
    frame:RegisterEvent("PLAYER_LOGOUT")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:SetScript("OnEvent",function(f,event,initial,reload)
        local data=self:Dashboard()
        local saved=data.db.ledger
        if event=="PLAYER_LOGOUT" then
            saved.checkpoint=#data.session.rows>0 and checkpoint(data.session) or nil
            return
        end
        -- Zone changes must never reapply a checkpoint or undo a reset.
        f:UnregisterEvent("PLAYER_ENTERING_WORLD")
        local previous=saved.checkpoint
        saved.checkpoint=nil
        if issecretvalue and (issecretvalue(initial) or issecretvalue(reload)) then return end
        if canaccessvalue and (not canaccessvalue(initial) or not canaccessvalue(reload)) then return end
        if reload~=true or initial==true or type(previous)~="table" or previous.schema~=2
            or #data.session.rows>0 then return end
        data.session=checkpoint(previous)
        data.revision=(data.revision or 0)+1
        data.beforeSession=nil
        if self.lobby and self.lobby.data==data and self.lobby:IsShown() then self:DrawReport() end
    end)
end

local function recalculate(t,base,r)
    -- Recalculate just the last match from its pre-match totals. A delayed
    -- scoreboard can change zero to a number or correct a provisional record.
    for _,k in ipairs(totals) do t[k]=base[k] end
    t.bestKD,t.bestK,t.bestD,t.bestHonor = base.bestKD,base.bestK,base.bestD,base.bestHonor
    t.streak,t.best = base.streak,base.best
    accumulate(t,r)
end
local function commit(self,r)
    recalculate(self.db.stats[r.code],self.before,r)
    if self.beforeSession then recalculate(self.session.stats[r.code],self.beforeSession,r) end
    self.revision=(self.revision or 0)+1
end
function Ledger:Add(data,careerOnly)
    local r = rowOf(data)
    if not r then return nil end
    local saved,session = self.db.ledger,self.session
    local n = 0
    for i=#saved.rows,1,-1 do
        if saved.rows[i].code==r.code then
            n=n+1
            if n==historyLimit then table.remove(saved.rows,i) break end
        end
    end
    saved.rows[#saved.rows+1]=r
    self.previousRun={streak=saved.streak,best=saved.best}
    self.previousSessionRun={streak=session.streak,best=session.best}
    streak(saved,r.result)
    self.before,self.beforeSession = copy(self.db.stats[r.code]),nil
    if not careerOnly then
        if #session.rows==sessionLimit then table.remove(session.rows,1) end
        session.rows[#session.rows+1]=r
        streak(session,r.result)
        self.beforeSession=copy(session.stats[r.code])
    end
    commit(self,r)
    return r
end
function Ledger:Amend(row,data,correctOutcome)
    local rows = self.db.ledger.rows
    if not self.before or row~=rows[#rows] then return false end
    local nextRow = rowOf(data)
    if not nextRow or row.code~=nextRow.code then return false end
    local changed = false
    if row.result~=nextRow.result then
        if not correctOutcome then return false end
        -- Only the same last result can be corrected. Rewind cross-map
        -- streaks too, then let commit rebuild its original map totals.
        local function restore(run,previous)
            run.streak,run.best=previous.streak,previous.best
            streak(run,nextRow.result)
        end
        restore(self.db.ledger,self.previousRun)
        if self.beforeSession then restore(self.session,self.previousSessionRun) end
        row.result,changed=nextRow.result,true
    end
    -- A later cap notification invalidates even a provisional zero. The
    -- clipping signal belongs only to the observation and is never saved.
    if data.rpClipped==true and row.rp~=nil then row.rp,changed=nil,true end
    if row.repID and nextRow.repID and row.repID~=nextRow.repID then
        nextRow.rep=nil
    elseif not row.repID and nextRow.repID then
        row.repID,changed=nextRow.repID,true
    end
    if nextRow.rpBonus~=nil and nextRow.rpBonus~=row.rpBonus then
        row.rpBonus,changed=nextRow.rpBonus,true
    end
    for _,k in ipairs(measures) do
        if nextRow[k] and nextRow[k]~=row[k] then row[k],changed = nextRow[k],true end
    end
    if changed then commit(self,row) end
    return changed
end
function Ledger:Rows(code,session)
    local list = session and self.session.rows or self.db.ledger.rows
    local rows = {}
    for _,r in ipairs(list) do
        if not code or code==r.code then
            -- A tie is a loss in every report. Keep the original result for
            -- late amendments and for saved histories from earlier builds.
            if r.result==2 then
                r=copy(r)
                r.result,r.rawResult=0,2
            end
            rows[#rows+1]=r
        end
    end
    return rows
end

function Ledger:Stats(code,session)
    local stats = session and self.session.stats or self.db.stats
    local run = session and self.session or self.db.ledger
    if code then run=stats[code] or {} end
    local s = {w=0,l=0,t=0,draws=0,kN=0,dN=0,rated=0,hkN=0,honorN=0,repN=0,timeN=0,
        paired=0,streak=run.streak,best=run.best}
    local pairedHonor,pairedSeconds = 0,0
    for _,id in ipairs(codes) do
        if not code or code==id then
            local t=stats[id]
            s.w,s.l,s.draws = s.w+t.wins,s.l+t.losses+t.draws,s.draws+t.draws
            if t.kN>0 then
                s.k,s.kN=(s.k or 0)+t.kills,s.kN+t.kN
                if t.bestKills>0 or t.kills==0 then s.max=math.max(s.max or 0,t.bestKills) end
            end
            if t.dN>0 then s.d,s.dN=(s.d or 0)+t.deaths,s.dN+t.dN end
            if t.rated>0 then
                s.rated=s.rated+t.rated
                s.pairedK,s.pairedD=(s.pairedK or 0)+t.pairedK,(s.pairedD or 0)+t.pairedD
                if t.deathless>0 then s.clean=math.max(s.clean or 0,t.deathless) end
                bestRatio(s,t.bestKD,t.bestK,t.bestD)
            end
            if t.hkN>0 then s.hk,s.hkN=(s.hk or 0)+t.hk,s.hkN+t.hkN end
            if t.repN>0 then s.rep,s.repN=(s.rep or 0)+t.rep,s.repN+t.repN end
            if t.timeN>0 then s.seconds,s.timeN=(s.seconds or 0)+t.seconds,s.timeN+t.timeN end
            if t.honorN>0 then s.honor,s.honorN=(s.honor or 0)+t.honor,s.honorN+t.honorN end
            if t.bestHonor then s.bestHonor=math.max(s.bestHonor or 0,t.bestHonor) end
            s.paired = s.paired+t.paired
            if t.paired>0 then
                pairedHonor,pairedSeconds=pairedHonor+t.pairedHonor,pairedSeconds+t.pairedSeconds
            end
        end
    end
    s.n=s.w+s.l
    if s.max==0 and s.k and s.k>0 then s.max=nil end
    s.wr=ratio(s.w,s.n)
    if s.rated>0 then s.kd=ratio(s.pairedK,s.pairedD) end
    if pairedSeconds>0 then s.hour=math.floor(pairedHonor*3600/pairedSeconds+.5) end
    return s
end

function Ledger:SetRep(code,rep)
    if valid[code] and not self.player then self.standing[code]=type(rep)=="table" and copy(rep) or nil end
end
local function estimate(remaining,sum,n)
    if remaining==0 then return 0 end
    -- Keep integer sums until the final division. Dividing by a rounded
    -- average can add a match when the target is an exact multiple.
    if remaining and sum>0 and n>0 then return math.ceil(remaining*n/sum) end
end
local function sample()
    return {n=0,played=0,w=0,l=0,t=0,draws=0,sumV=0,sumD=0}
end
local function measure(s,result,gain)
    s.n=s.n+1
    if result==1 then
        s.w,s.sumV=s.w+1,s.sumV+gain
    else
        s.l,s.sumD=s.l+1,s.sumD+gain
        if result==2 then s.draws=s.draws+1 end
    end
end
local function averages(s)
    s.sum=s.sumV+s.sumD
    s.rate,s.gain=ratio(s.w,s.n),ratio(s.sum,s.n)
    s.gainV,s.gainD=ratio(s.sumV,s.w),ratio(s.sumD,s.l)
    return s
end
function Ledger:RankSample(code,bonus)
    local s=sample()
    local rows=self.db.ledger.rows
    for i=#rows,1,-1 do
        local r=rows[i]
        -- A missing bonus flag is its own group. Never treat it as false.
        if (not code or r.code==code) and r.rpBonus==bonus then
            s.played=s.played+1
            if r.rp then measure(s,r.result,r.rp) end
            if s.n==sampleLimit then break end
        end
    end
    return averages(s)
end

-- The phone estimates the next rank from this session only. A filtered
-- slice must keep each field's current bonus status (including unknown).
-- Keep partially scored results in the win rate, but never convert a
-- missing rank delta to zero. Draws take the loss branch.
function Ledger:SessionPlan(rank,code,bonus)
    bonus=bonus or {}
    local s=sample()
    s.won,s.lost,s.filtered=0,0,0
    local timed,seconds=0,0
    for _,r in ipairs(self.session.rows) do
        if not code or code==r.code then
            if r.rpBonus==bonus[r.code] then
                s.played=s.played+1
                if r.result==1 then s.won=s.won+1 else s.lost=s.lost+1 end
                if r.rp then
                    measure(s,r.result,r.rp)
                    if r.seconds then timed,seconds=timed+1,seconds+r.seconds end
                end
            else
                s.filtered=s.filtered+1
            end
        end
    end
    averages(s)
    s.rate=ratio(s.won,s.played)
    if not rank then s.state="unknown" return s end
    if rank.maxed then s.state="max" return s end
    local left=rank.remaining
    if rank.capped or rank.weekLeft and left and rank.weekLeft<left then
        s.state="capped" return s
    end
    if not count(left) or left==0 then s.state="pending" return s end
    s.allWins=estimate(left,s.sumV,s.w)
    s.allLosses=estimate(left,s.sumD,s.l)
    if s.played==0 then s.state="empty" return s end
    if s.won>0 and not s.gainV or s.lost>0 and not s.gainD then
        s.state="missing" return s
    end
    -- Compute in integer sample units to avoid under-counting at an exact
    -- threshold. The rounded win/loss split has to reach the target too.
    local w,l=math.max(s.w,1),math.max(s.l,1)
    local win,loss,target=s.sumV*l,s.sumD*w,left*w*l
    local pace=s.won*win+s.lost*loss
    if pace==0 then s.state="flat" return s end
    local first=math.ceil(target*s.played/pace)
    for total=first,first+s.played do
        local wins=math.floor((total*s.won+s.played*.5)/s.played)
        if wins*win+(total-wins)*loss>=target then
            s.matches,s.wins,s.losses=total,wins,total-wins
            if timed>0 then s.playTime=math.ceil(seconds*total/timed) end
            s.state="measured"
            return s
        end
    end
    s.state="pending"
    return s
end

function Ledger:Rep(code)
    local src = self.standing[code]
    if self.player then src = self.player:GetReputation(code) end
    local s = sample()
    if src then
        s.name,s.rank,s.current,s.total,s.remaining=src.name,src.rank,src.current,src.total,src.remaining
    end
    local id=src and src.id
    if not id and self.player and self.player.GetReputationID then id=self.player:GetReputationID(code) end
    local rows = self.db.ledger.rows
    for i=#rows,1,-1 do
        local r=rows[i]
        if r.code==code then
            s.played=s.played+1
            if r.rep then
                -- Keep measured gains visible during a missing standing.
                -- If the faction is also unknown, use the latest measured ID.
                id=id or r.repID
                if not r.repID or r.repID==id then measure(s,r.result,r.rep) end
            end
            if s.played==sampleLimit then break end
        end
    end
    averages(s)
    s.v,s.d,s.mixed=estimate(s.remaining,s.sumV,s.w),estimate(s.remaining,s.sumD,s.l),estimate(s.remaining,s.sum,s.n)
    return s
end
function Ledger:Forecast(code,percent)
    if not count(percent) or percent>100 then return nil end
    local s=self:Rep(code)
    if s.remaining==0 then return 0,0,0 end
    if not s.remaining or (percent>0 and s.w==0) or (percent<100 and s.l==0) then return nil end
    -- Express both gains in the same integer units. The endpoint scenarios
    -- require only their own sample.
    local w,l=math.max(1,s.w),math.max(1,s.l)
    local win,loss,goal=s.sumV*l,s.sumD*w,s.remaining*w*l
    local weighted=percent*win+(100-percent)*loss
    if weighted==0 then return nil end
    local first=math.ceil(goal*100/weighted)
    -- Rounding the split can leave a shortfall of up to half a win or loss.
    -- Even a 1% share covers that gap within 50 additional matches.
    for n=first,first+50 do
        local wins=math.floor((n*percent+50)/100)
        if wins*win+(n-wins)*loss>=goal then return n,wins,n-wins end
    end
end
