-- Only the four map totals and a bounded set of completed matches survive a
-- reload. Live observations and practice use separate instances of this model.
local _, P = ...
local Ledger = {}
Ledger.__index = Ledger
local codes = { "WSG", "AB", "DS", "AV" }
local valid = { WSG=true, AB=true, DS=true, AV=true }
local historyLimit, sessionLimit = 64, 256
local outcomes = { [0]="losses", "wins", "draws" }
local measures = { "k", "d", "hk", "honor", "seconds", "rep" }
local totals = { "wins", "losses", "draws", "kills", "deaths", "rated", "bestKills", "deathless",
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
    if count(data.repID) then row.repID = data.repID end
    if count(data.ended) then row.ended = data.ended end
    return row
end
local function repairStreak(t)
    if not count(t.streak) then t.streak=nil end
    if not count(t.best) then t.best=nil end
end
local function scorecard(t)
    -- Keep the original per-character field names and values. Earlier builds
    -- did not save individual matches, streaks, or the pair behind bestKD.
    t = type(t)=="table" and t or {}
    for _,k in ipairs(totals) do if not count(t[k]) then t[k]=0 end end
    for _,k in ipairs({"bestK","bestD","bestHonor"}) do if not count(t[k]) then t[k]=nil end end
    if type(t.bestKD)~="number" or not (t.bestKD>=0 and t.bestKD<1e10) then t.bestKD=nil end
    if not t.bestKD or not t.bestK or not t.bestD or t.bestD==0 then t.bestK,t.bestD=nil,nil end
    repairStreak(t)
    return t
end
local function newTotals(t)
    t = type(t)=="table" and t or {}
    for _,code in ipairs(codes) do t[code]=scorecard(t[code]) end
    return t
end
local function history(data)
    local rows,counts = {},{}
    if type(data) == "table" then
        for i=#data,math.max(1,#data-sessionLimit+1),-1 do
            local r = rowOf(data[i])
            if r and (counts[r.code] or 0) < historyLimit then
                counts[r.code] = (counts[r.code] or 0)+1
                table.insert(rows,1,r)
            end
        end
    end
    return rows
end
local function new(db,player)
    db.stats = newTotals(db.stats)
    local saved = type(db.ledger)=="table" and db.ledger or {}
    saved.schema,saved.rows = 1,history(saved.rows)
    repairStreak(saved)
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
    self.beforeSession=nil
    if self.player and self.player.ResetObservedSession then self.player:ResetObservedSession() end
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
local function accumulate(t,base,r)
    -- Recalculate just the last match from its pre-match totals. A delayed
    -- scoreboard can change zero to a number or correct a provisional record.
    for _,k in ipairs(totals) do t[k]=base[k] end
    t.bestKD,t.bestK,t.bestD,t.bestHonor = base.bestKD,base.bestK,base.bestD,base.bestHonor
    t.streak,t.best = base.streak,base.best
    local result = outcomes[r.result]
    t[result]=t[result]+1
    streak(t,r.result)
    if r.k and r.d then
        t.rated,t.kills,t.deaths = t.rated+1,t.kills+r.k,t.deaths+r.d
        t.bestKills = math.max(t.bestKills,r.k)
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
local function commit(self,r)
    accumulate(self.db.stats[r.code],self.before,r)
    if self.beforeSession then accumulate(self.session.stats[r.code],self.beforeSession,r) end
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
function Ledger:Amend(row,data)
    local rows = self.db.ledger.rows
    if not self.before or row~=rows[#rows] then return false end
    local nextRow = rowOf(data)
    if not nextRow or row.code~=nextRow.code or row.result~=nextRow.result then return false end
    local changed = false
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
        if not code or code==r.code then rows[#rows+1]=r end
    end
    return rows
end

function Ledger:Stats(code,session)
    local stats = session and self.session.stats or self.db.stats
    local run = session and self.session or self.db.ledger
    if code then run=stats[code] or {} end
    local s = {w=0,l=0,t=0,rated=0,hkN=0,honorN=0,repN=0,timeN=0,paired=0,streak=run.streak,best=run.best}
    local pairedHonor,pairedSeconds = 0,0
    for _,id in ipairs(codes) do
        if not code or code==id then
            local t=stats[id]
            s.w,s.l,s.t = s.w+t.wins,s.l+t.losses,s.t+t.draws
            if t.rated>0 then
                s.rated,s.k,s.d = s.rated+t.rated,(s.k or 0)+t.kills,(s.d or 0)+t.deaths
                s.max = math.max(s.max or 0,t.bestKills)
                if t.deathless>0 then s.clean=math.max(s.clean or 0,t.deathless) end
                bestRatio(s,t.bestKD,t.bestK,t.bestD)
            end
            if t.hkN>0 then s.hk,s.hkN=(s.hk or 0)+t.hk,s.hkN+t.hkN end
            if t.repN>0 then s.rep,s.repN=(s.rep or 0)+t.rep,s.repN+t.repN end
            if t.timeN>0 then s.seconds,s.timeN=(s.seconds or 0)+t.seconds,s.timeN+t.timeN end
            if t.honorN>0 then s.honor,s.honorN=(s.honor or 0)+t.honor,s.honorN+t.honorN end
            if t.bestHonor then s.bestHonor=math.max(s.bestHonor or 0,t.bestHonor) end
            s.paired = s.paired+t.paired
            pairedHonor,pairedSeconds=pairedHonor+t.pairedHonor,pairedSeconds+t.pairedSeconds
        end
    end
    s.n=s.w+s.l+s.t
    s.wr=ratio(s.w,s.n)
    if s.rated>0 then s.kd=ratio(s.k,s.d) end
    if pairedSeconds>0 then s.hour=math.floor(pairedHonor*3600/pairedSeconds+.5) end
    return s
end

function Ledger:SetRep(code,rep)
    if valid[code] and not self.player then self.standing[code]=type(rep)=="table" and copy(rep) or nil end
end
local function estimate(remaining,gain)
    if remaining==0 then return 0 end
    if remaining and gain and gain>0 then return math.ceil(remaining/gain) end
end
function Ledger:Rep(code)
    local src = self.standing[code]
    if self.player then src = self.player:GetReputation(code) end
    local s = {n=0,w=0,l=0,t=0}
    if src then
        s.name,s.rank,s.current,s.total,s.remaining=src.name,src.rank,src.current,src.total,src.remaining
    end
    local rows = self.db.ledger.rows
    local played,sum,wins,losses = 0,0,0,0
    for i=#rows,1,-1 do
        local r=rows[i]
        if r.code==code then
            played=played+1
            if r.rep and (not r.repID or src and src.id==r.repID) then
                sum,s.n=sum+r.rep,s.n+1
                if r.result==1 then wins,s.w=wins+r.rep,s.w+1
                elseif r.result==0 then losses,s.l=losses+r.rep,s.l+1
                else s.t=s.t+1 end
            end
            if played==20 then break end
        end
    end
    s.rate,s.gain,s.gainV,s.gainD=ratio(s.w,s.w+s.l),ratio(sum,s.n),ratio(wins,s.w),ratio(losses,s.l)
    s.v,s.d,s.mixed=estimate(s.remaining,s.gainV),estimate(s.remaining,s.gainD),estimate(s.remaining,s.gain)
    return s
end
function Ledger:Forecast(code,percent)
    if not count(percent) or percent>100 then return nil end
    local s=self:Rep(code)
    if s.remaining==0 then return 0,0,0 end
    if (percent>0 and not s.gainV) or (percent<100 and not s.gainD) then return nil end
    local n=estimate(s.remaining,(percent*(s.gainV or 0)+(100-percent)*(s.gainD or 0))/100)
    if n then
        local wins=math.floor(n*percent/100+.5)
        return n,wins,n-wins
    end
end
