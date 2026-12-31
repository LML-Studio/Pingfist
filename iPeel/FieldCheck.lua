-- A single opt-in, local field receipt. Reuse existing snapshots only.
-- No new frame ticker, network activity, player identifiers, chat or coordinates.
local _,P=...
local F=P.Phone
local codes={AB=true,DS=true,WSG=true,AV=true}
local function number(v)
    if issecretvalue and issecretvalue(v) or canaccessvalue and not canaccessvalue(v) then return end
    if type(v)=="number" and v>=0 and v<1e8 then return math.floor(v) end
end
local function current()
    local t=F.db and F.db.fieldCheck
    if type(t)=="table" and t.state=="recording" and type(t.samples)=="table" then return t end
end
function F:TraceLabel()
    local t=self.db.fieldCheck
    return type(t)=="table" and ({armed="Armed",recording="Live",done="Saved",left="Partial"})[t.state] or "Off"
end
local function presence()
    local ok,value=pcall(F.social and F.social.Diagnostic)
    return ok and number(value) or 9
end
local function rank()
    local ok,v=pcall(P.ReadRank,P)
    if ok and v then
        return {level=number(v.level),remaining=number(v.remaining),week=number(v.weekLeft),capped=v.capped==true}
    end
end
-- A reload or disconnect ends the recording rather than silently tracing
-- a later visit to the same field. An armed check can cross a reload.
F:Init(function()
    local old=F.db.fieldCheck
    if old~=nil then
        if type(old)~="table" or F:TraceLabel()=="Off" then F.db.fieldCheck=nil
        elseif old.state=="armed" then F.db.fieldCheck={state="armed"}
        elseif not codes[old.code] or type(old.samples)~="table" or #old.samples>180 then F.db.fieldCheck=nil
        else
            for _,k in ipairs({"sends","declined","received"}) do old[k]=number(old[k]) or 0 end
            old.k,old.d=number(old.k),number(old.d)
        end
    end
    local t=current()
    if t then t.state=t.finished and "done" or "left" end
end)
function F:TraceField(code,same)
    if not self.db then return end
    local t=current()
    if t then
        if same and code==t.code and not t.finished then return end
        t.state=t.finished and "done" or "left"
        return
    end
    -- Login can see a preparation room before the first world entry.
    -- Start once the player arrives, keeping the armed check until then.
    if not self.active or not self.entered or not codes[code] or self:TraceLabel()~="Armed" then return end
    local _,build=self:Read(GetBuildInfo)
    self.db.fieldCheck={state="recording",version=P.version,build=number(tonumber(build)),
        code=code,elapsed=0,samples={},sends=0,declined=0,received=0,deaths=0,identity=presence(),entry=rank()}
end
function F:TraceEvent(key)
    local t=current()
    if t and (key=="sends" or key=="declined" or key=="received" or key=="deaths") then
        t[key]=math.min(65535,(number(t[key]) or 0)+1)
    end
end
function F:TraceResult(row)
    local t=current()
    if not t or t.code~=row.code then return end
    t.finished=true
    for _,key in ipairs({"k","d","hk","honor","rp","rep","seconds"}) do t[key]=number(row[key]) end
    t.result=number(row.result)
    if type(row.rpBonus)=="boolean" then t.bonus=row.rpBonus end
    t.exit=rank()
end
local function sample()
    local t=current()
    if not t or not F.entered or P.mapCode~=t.code then return end
    local coverage=P:KillCoverage()
    local elapsed=number(t.elapsed) or 0
    local pickup=P.personalPickups
    local mask=0
    if pickup and pickup.code==t.code then
        for i=1,2 do
            local slot=pickup.slots[i]
            if slot and slot.ends and slot.ends>GetTime() then mask=mask+i end
        end
    end
    local owners=""
    for i=1,#P.nodes[t.code] do
        local side=P:ObjectiveOwner(i)
        owners=owners..((side=="Alliance" and "A") or (side=="Horde" and "H") or
            (side=="neutral" and "N") or (side=="fight" and "C") or "?")
    end
    -- The live meter resets to zero at completion. Only the recorded final
    -- card can distinguish a real zero from an unavailable measurement.
    local total=coverage.total
    if P.completed then total=t.k end
    local row={at=elapsed,phase=number(P.phase),team=P.teamKnown and true or false,control=owners,
        ko=number(total),life=number(F.life),events=number(coverage.events),
        score=number(coverage.card),stat=number(coverage.stat),effects=number(coverage.effects),pickups=mask,
        deaths=t.deaths,sends=t.sends,declined=t.declined,received=t.received}
    local prev=t.samples[#t.samples]
    local changed=not prev or row.at>=(prev.at or 0)+60
    if not changed then
        for _,k in ipairs({"phase","team","control","ko","life","events","score","stat","effects","pickups","deaths","sends","declined","received"}) do
            if prev[k]~=row[k] then changed=true break end
        end
    end
    if changed then
        if #t.samples>=180 then table.remove(t.samples,2) t.truncated=true end
        t.samples[#t.samples+1]=row
    end
end
local previous,record,started,shown
local function repaint()
    if not F.active or F.mode~="awake" or F.app~="fieldcheck" or not shown then return end
    if shown.state~=F:TraceLabel() then return F:Refresh() end
    local t=F.db.fieldCheck
    if t and shown.summary then
        local n=#t.samples
        local samples=P.L(n==1 and "%d sample" or "%d samples"):format(n)
        local calls=P.L("Calls   %d out    %d in    %d blocked"):format(t.sends,t.received,t.declined)
        local score=t.finished and P.L("Final   %s K.O.    %s deaths"):format(t.k or "?",t.d or "?")
            or P.L(t.state=="recording" and "Waiting for final score" or "No final score recorded")
        P.FitPhone(shown.summary,P.L(P.mapNames[t.code] or "Field").."    /    "..samples,16,true)
        P.FitPhone(shown.calls,calls,16,true)
        P.FitPhone(shown.score,score,16,true)
    end
end
F:Tick(function(_,now)
    local t=current()
    if not t then
        previous,record,started=nil,nil,nil
        if shown and shown.state~=F:TraceLabel() then repaint() end
        return
    end
    if record~=t then record,started,previous=t,now,nil end
    if previous and now-previous<1 then return end
    t.elapsed=math.max(0,math.floor(now-started))
    previous=now
    if t.elapsed>=7200 then t.state=t.finished and "done" or "left" repaint() return end
    -- An unavailable diagnostic must never interrupt gameplay.
    if not pcall(sample) then t.incomplete=true end
    repaint()
end)
F:Register("fieldcheck",function(self)
    self:Title("Field check")
    local state=self:TraceLabel()
    shown={state=state}
    local t=self.db.fieldCheck
    self:Icon("stats",16,24,64)
    self:Text(97,22,260,38,"One battleground",23)
    self:Text(97,63,260,25,state,17,self.accent)
    self:Box(7,112,362,180)
    self:Text(24,121,324,160,"Record score changes, phases, objective states, pickups and call counts on this character. Stops on exit or after two hours. No chat, names, GPS or uploads. Log out to save.",17)
    local status={"Character","Realm","Region","Faction","Transport","Chat locked","Roster","Clock","Unavailable"}
    local access=P.L("Match access").."    /    "..P.L(status[presence()] or "Ready")
    self:Text(15,306,348,38,access,16,self.dim,nil,true)
    if state=="Off" then
        self:Button(9,406,358,59,"Record next match",function()
            if P.mapCode then return self:Toast("Arm before joining your next field.") end
            self.db.fieldCheck={state="armed"}
            self:Refresh()
        end,"185ccc","ffffff",18)
    elseif state=="Armed" then
        self:Button(9,406,358,59,"Cancel recording",function() self.db.fieldCheck=nil self:Refresh() end)
    else
        shown.summary=self:Text(15,352,346,32,"",16)
        shown.calls=self:Text(15,389,346,32,"",16)
        shown.score=self:Text(15,426,346,32,"",16)
        repaint()
        if state=="Live" then
            self:Button(9,490,358,53,"Stop and keep partial check",function() t.state="left" self:Refresh() end)
        else
            self:Button(9,490,358,53,"Delete local check",function()
                self:Toast("Tap here to confirm deletion.",function() if self.db.fieldCheck==t then
                    self.db.fieldCheck=nil self.toast:Hide() self:Refresh()
                end end)
            end)
        end
    end
end)
