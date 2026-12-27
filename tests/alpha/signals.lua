-- Public, restricted and unavailable values are simulated independently.
local loadSignals = ...
local active, seconds, phase, side, map, hero, kind, zone = nil, 1, 0, "Alliance", 0, "Player-12-C001", "none", ""
local v, other = "Player-12-F002", "Player-12-ACAB"
local restricted = setmetatable({}, {__tostring=function() error("coerced a secret") end})
local inaccessible = {}
local function denied() error("client denied the read") end
function issecretvalue(x) return rawequal(x,restricted) end
function canaccessvalue(x) return not rawequal(x,restricted) end
function canaccesstable(x) return not rawequal(x,inaccessible) end
local frame
function CreateFrame()
    frame = {registered={},RegisterEvent=function(self, e) self.registered[e] = true end,
        SetScript=function(self,script,fn) assert(script=="OnEvent"); self.fn=fn end}
    return frame
end
local function emit(event,...)
    assert(frame.registered[event],event)
    frame.fn(frame,event,...)
end
function GetTime() return seconds end
C_Timer = {NewTicker=function(interval,callback)
    assert(not active and interval==1)
    active = {callback=callback,Cancel=function(self) assert(self==active);active=nil end}
    return active
end}
local function advance(n)
    for i=1,n do seconds=seconds+1; if active then active.callback() end end
end
function IsInInstance() return kind~="none",kind end
function GetInstanceInfo() return zone,kind,nil,nil,nil,nil,nil,map end
function UnitFactionGroup() return side end
local units = {player=hero,target=v,nameplate1=v,raid1=hero,raid2="Player-12-FFEE"}
function UnitExists(u) return units[u]~=nil end
function UnitIsPlayer(u) return UnitExists(u) end
function UnitGUID(u) return units[u] end
function UnitIsUnit(a,b) return units[a]==units[b] end
function UnitTokenFromGUID(id) for u,g in pairs(units) do if g==id then return u end end end
local friendly = {}
function UnitIsEnemy(u,t) return not friendly[units[t]] end
function UnitIsConnected() return true end
function UnitIsDeadOrGhost() return false end
function IsInRaid() return true end
function GetNumGroupMembers() return 2 end
local dist = {raid2=6400,nameplate1=400}
function UnitDistanceSquared(u) return dist[u],true end
local levels = { }
function GetMaxBattlefieldID() return 4 end
function GetBattlefieldStatus(i)
    local q = levels[i]
    if not q then return "none" end
    return q[1],q[2],0,false,q[3]
end
function GetBattlefieldTimeWaited(i) return (i+seconds)*1000 end
function GetBattlefieldEstimatedWaitTime(i) return i==1 and 120000 or 0 end
function GetBattlefieldArenaFaction() return side=="Horde" and 0 or 1 end
local rows = {}
C_PvP = { GetActiveMatchState=function() return phase end, GetScoreInfoByPlayerGuid=function(g) return rows[g] end }
local fact
C_Reputation={GetFactionDataByID=function(id) fact=id;return {name="Guild",factionID=id,reaction=6,currentReactionThreshold=9000,nextReactionThreshold=21000,currentStanding=17901} end}
local info = { [1893]={shownState=1,text="Bases: 3  Resources: 1375/2000"}, [1894]={shownState=1,text="715/2000"},
               [7467]={shownState=1,leftBarValue=400,rightBarValue=360,leftBarMax=2000,rightBarMax=2000} }
C_UIWidgetManager={GetIconAndTextWidgetVisualizationInfo=function(id) return info[id] end,GetDoubleStatusBarWidgetVisualizationInfo=function(id) return info[id] end}
local calls,knockouts=0,0
local P={db={stats="broken save"},OnSignals=function() calls=calls+1 end,KillingBlow=function() knockouts=knockouts+1 end}
loadSignals("Pingfist",P)
P:InitSignals();P:InitSignals()
assert(not active and not P.mapCode and P.teamKnown and not P.horde and #P.queues==0 and calls==1)
assert(P:GetReputation("DS").remaining==24099 and fact==2799)
levels={{"queued","Warsong Gulch"},{"queued","Arathi Basin"},{"queued","Darkspear Islands",true},{"queued","Alterac Valley"}}
emit("UPDATE_BATTLEFIELD_STATUS")
assert(active and #P.queues==4 and P.queues[1].average==120 and not P.queues[2].average and P.queues[3].suspended and not P.queues[3].seconds)
advance(3)
assert(P.queues[1].seconds==5 and P.queues[2].seconds==6)
levels[2][1]="confirm";emit("UPDATE_BATTLEFIELD_STATUS")
assert(P.invited and #P.queues==3 and P.queues[2].code=="DS")
levels[2][1]="active";emit("UPDATE_BATTLEFIELD_STATUS")
assert(P.activeBattlefield and not P.invited and #P.queues==3)
local updates=calls
levels[2][1]="none";emit("UPDATE_BATTLEFIELD_STATUS")
assert(not P.activeBattlefield and calls==updates+1 and #P.queues==3)
levels={}; emit("UPDATE_BATTLEFIELD_STATUS")
assert(not active and #P.queues==0)
local function hit(a,b,expected)
    emit("PARTY_KILL",a,b)
    assert(knockouts==expected and P:GetSession().kills==expected,"unexpected hit count "..knockouts)
end
hit(hero,v,0)
local function enter(id,name,state,zoneKind)
    emit("PLAYER_LEAVING_WORLD")
    map,zone,phase,kind=id,name,state,zoneKind or "pvp"
    emit("PLAYER_ENTERING_WORLD")
end
enter(529,"Conflit",2)
assert(P.mapCode=="AB" and P.preparing and P.pressure.allies==2 and P.scores.alliance==1375 and P.scores.horde==715)
function P:IsPreview() return false end
assert(select(3,P:PressureText())==P.pressure)
hit(hero,v,0)
for _,state in ipairs({1,2}) do
    phase=state; emit("START_TIMER",0,1); advance(2)
    assert(P.preparing and P.pressure.range==80 and P.pressure.allies==2)
end
-- A quiet spawn with no hostile plates must still show checked friends.
units.nameplate1,dist.raid2=nil,900
advance(2)
assert(P.pressure.mode=="split" and P.pressure.allies==2 and P.pressure.plates==0)
assert(select(4,P:PressureText())==P.pressure)
dist.raid2=6400
advance(2)
assert(P.pressure.allies==2 and P.pressure.allyRange==80 and P:PressureText():find("80 yd"))
dist.raid2=6401
advance(2)
assert(P.pressure.allies==1)
units.nameplate1,dist.raid2=v,6400
emit("START_TIMER",0,45)
phase=3; emit("PVP_MATCH_ACTIVE"); assert(not P.preparing)
phase=restricted; advance(1); assert(not P.preparing)
emit("START_TIMER",0,2); advance(1); assert(P.preparing); advance(1); assert(not P.preparing)
phase=0; emit("START_TIMER",0,2); advance(1);assert(P.preparing);advance(1);assert(not P.preparing)
phase=3; emit("PVP_MATCH_ACTIVE");advance(2)
assert(P.pressure.allies==2 and P.pressure.enemies==1 and P.pressure.range==80)
-- An enemy plate still counts when the direct measurement is blocked.
dist.nameplate1=restricted; advance(2)
assert(P.pressure.mode=="split" and P.pressure.plates==1 and P.pressure.allies==2 and P.pressure.allyRange==80)
assert(not select(3,P:PressureText()))
dist.nameplate1=6401; advance(2); assert(P.pressure.enemies==0 and P.pressure.plates==1)
dist.nameplate1=6400;dist.raid2=6401;advance(2);assert(P.pressure.allies==1 and P.pressure.enemies==1)
dist.raid2=restricted;advance(2);assert(P.pressure.mode=="split" and P.pressure.partialAlly)
local cv={nameplateShowEnemies="0",nameplateShowFriendlyPlayers="0",nameplateMaxDistance="60"}
C_CVar={GetCVar=function(v) return cv[v] end}
emit("CVAR_UPDATE","nameplateShowEnemies")
assert(P.pressure.mode=="off" and P:PressureText()=="Enable enemy plates")
cv.nameplateShowEnemies="1"
emit("CVAR_UPDATE","nameplateShowEnemies")
assert(P.pressure.mode=="split" and P.pressure.plates==1)
cv.nameplateShowEnemyPlayers="0"
emit("CVAR_UPDATE","nameplateShowEnemyPlayers")
assert(P.pressure.mode=="off")
cv.nameplateShowEnemyPlayers=nil
dist.nameplate1=nil
function UnitInRange(u) assert(u=="raid2") return true,true end
advance(2);assert(P.pressure.mode=="split" and P.pressure.allies==2 and P.pressure.source=="group")
function UnitInRange()return restricted,true end
advance(2);assert(P.pressure.partialAlly and P.pressure.allies==1)
function UnitInRange()return true,false end
advance(2);assert(P.pressure.partialAlly and P.pressure.allies==1)
units.nameplate2="Player-12-9876";units.nameplate3="Player-12-3210"
friendly[units.nameplate3]=true
advance(2);assert(P.pressure.plates==2)
local fighting=true
function InCombatLockdown()return fighting end
Enum={SpellBookSpellBank={Player=0}}
local scans=0
C_SpellBook={GetNumSpellBookSkillLines=function() scans=scans+1 return 1 end,
    GetSpellBookSkillLineInfo=function()return {itemIndexOffset=0,numSpellBookItems=3} end,
    GetSpellBookItemInfo=function(i) return {spellID=i} end}
local legal=true
C_Spell={SpellHasRange=function()return true end,
    IsSpellHelpful=function(i)return i==1 or i==2 end, IsSpellHarmful=function(i)return i==3 end,
    GetSpellInfo=function(i)return {minRange=i==1 and 5 or 0,maxRange=40} end,
    IsSpellInRange=function(id,u)
        if not legal then return nil end
        if id==2 and u=="raid2" then return true end
        if id==3 and u:match("^nameplate") then return u=="nameplate1" end
    end}
advance(2);assert(scans==0 and P.pressure.mode=="split")
fighting=false;emit("SPELLS_CHANGED");advance(2)
assert(scans==1 and P.pressure.mode=="approx" and P.pressure.allies==2 and P.pressure.enemies==1 and P.pressure.plates==2)
fighting=true;advance(2);assert(scans==1 and select(3,P:PressureText()).range==40)
legal=false;advance(2);assert(P.pressure.mode=="split" and P.pressure.partialAlly)
cv.nameplateMaxDistance="20";legal=true;advance(2);assert(P.pressure.mode=="split")
dist.nameplate1=400;dist.nameplate2=401;dist.raid2=399;advance(2)
assert(P.pressure.range==20 and P.pressure.allies==2 and P.pressure.enemies==1)
units.nameplate1=nil;units.nameplate2=nil;units.nameplate3=nil
advance(2);assert(P.pressure.mode=="split" and P.pressure.plates==0 and not select(3,P:PressureText()))
units.nameplate1=v;dist.nameplate1=400;dist.raid2=6400
cv.nameplateMaxDistance=nil;fighting=false
print("PASS enemy plate CVar, group range without friendly plates, secrets, checked=false, spell probe, dead zone, distinct ranges, cap, no plates")
hit(restricted,v,0);hit(hero,restricted,0);hit(other,v,0);hit(hero,hero,0);hit("Pet-1-222",v,0)
hit(hero,"Creature-1-22",0)
friendly[v]=true;hit(hero,v,0);friendly[v]=nil
hit(hero,v,1);hit(hero,v,1);advance(2);hit(hero,v,1)
hit(hero,other,1)
rows[other]=inaccessible;hit(hero,other,1)
rows[other]={guid=other,faction=restricted};hit(hero,other,1)
rows[other]={guid=other,faction=1};hit(hero,other,1)
rows[other]={guid=other,faction=0};hit(hero,other,2)
advance(2);hit(hero,v,3)
emit("PLAYER_DEAD");emit("PLAYER_DEAD");assert(P:GetSession().deaths==1)
emit("PLAYER_ALIVE");emit("PLAYER_DEAD");assert(P:GetSession().deaths==2)
phase=5;emit("PVP_MATCH_STATE_CHANGED");assert(not active and P.completed and not P.scores)
rows[hero]={guid=hero,faction=1,killingBlows=restricted,deaths=2}
info[1893].text=restricted
emit("PVP_MATCH_COMPLETE",1,220);emit("PVP_MATCH_COMPLETE",1,220)
assert(not P.scores and P:GetStats("AB").wins==1 and P:GetSession().wins==1 and P:GetStats("AB").rated==0)
info[1893].text="2000/2000"
rows[hero].killingBlows=7;emit("UPDATE_BATTLEFIELD_SCORE");emit("UPDATE_BATTLEFIELD_SCORE")
local stats=P:GetStats("AB")
assert(P.scores.alliance==2000 and P.scores.horde==715 and stats.wins==1 and not active)
assert(stats.rated==1 and stats.kills==7 and stats.deaths==2 and stats.bestKD==3.5)
hit(hero,v,3)
side="Horde";enter(2997,"Darkspear Islands",3)
assert(P.mapCode=="DS" and P.scores.alliance==400 and P.scores.horde==360 and P.horde)
assert(P:GetReputation("DS").current==8901 and fact==2798)
info[7467] = inaccessible;advance(1);assert(not P.scores)
rows[hero]={guid=hero,faction=0,killingBlows=10,deaths=0}
emit("PVP_MATCH_COMPLETE",1,310)
assert(P:GetStats("DS").losses==1 and P:GetStats("DS").deathless==10 and P:GetStats("DS").bestKD==nil)
assert(not P.scores and not active)
info[7467]={shownState=1,leftBarValue=400,rightBarValue=2000,leftBarMax=2000,rightBarMax=2000}
emit("UPDATE_UI_WIDGET",{widgetID=7467})
assert(not P.scores, "The widgets contradict the announced winner")
info[7467].leftBarValue,info[7467].rightBarValue=2000,360
emit("UPDATE_UI_WIDGET",restricted);emit("UPDATE_UI_WIDGET",{widgetID=restricted})
emit("UPDATE_UI_WIDGET",{widgetID=1681});assert(not P.scores)
emit("UPDATE_UI_WIDGET",{widgetID=7467})
assert(P.scores.alliance==2000 and P.scores.horde==360)
info[7467].rightBarValue=380
emit("UPDATE_UI_WIDGET",{widgetID=7467});emit("UPDATE_BATTLEFIELD_SCORE");emit("PVP_MATCH_COMPLETE",1,310)
assert(P.scores.horde==360 and P:GetStats("DS").rated==1 and P:GetStats("DS").losses==1 and not active)
enter(489,"Warsong Gulch",3);assert(P.mapCode=="WSG" and not P.scores)
info[1681]={shownState=1,leftBarValue=1,rightBarValue=2,leftBarMax=3,rightBarMax=3}
advance(1);assert(P.scores.horde==2)
emit("PVP_MATCH_COMPLETE",0,1500)
assert(P.scores.horde==2 and P.scores.alliance==1 and P:GetStats("WSG").wins==1 and not active)
-- Phase 5 can arrive first. Recheck the provisional pair against the winner
-- and fall back to the final bar if the text widgets have not caught up.
enter(529,"Arathi Basin",3)
phase=5;emit("PVP_MATCH_STATE_CHANGED");assert(P.scores.alliance==2000)
emit("PVP_MATCH_COMPLETE",0,620);assert(not P.scores)
info[1671]={shownState=1,leftBarValue=1998,rightBarValue=2000,leftBarMax=2000,rightBarMax=2000}
emit("UPDATE_UI_WIDGET",{widgetID=1671})
assert(P.scores.alliance==1998 and P.scores.horde==2000 and stats.wins==2 and stats.rated==2)
enter(489,"Warsong Gulch",3)
emit("PVP_MATCH_COMPLETE",2,1500);assert(not P.scores)
info[1681].leftBarValue=2
emit("PVP_MATCH_COMPLETE",2,1500);assert(P.scores.alliance==2)
emit("UPDATE_BATTLEFIELD_SCORE")
assert(P.scores.alliance==2 and P.scores.horde==2 and P:GetStats("WSG").draws==1 and not active)
enter(30,"Alterac Valley",3);assert(P.mapCode=="AV" and not P.scores)
emit("PLAYER_LEAVING_WORLD");assert(not active and P:LiveMap()==nil);hit(hero,v,3)
enter(30,"Arathi Basin",3);assert(P.mapCode==nil)
enter(489,"Warsong Gulch",3,"arena");assert(P.mapCode==nil)
enter(2997,"Darkspear Islands",5)
emit("PVP_MATCH_COMPLETE",1,310)
assert(P:GetStats("DS").losses==1 and P.completed)
C_Commentator={IsSpectating=function() return true end}
enter(529,"Arathi Basin",3);assert(P.mapCode==nil)
C_Commentator=nil
enter(2997,"Darkspear Islands",3);assert(P.mapCode=="DS")
local old = UnitGUID
UnitGUID=denied;hit(hero,v,3);UnitGUID=old
UnitTokenFromGUID=denied; C_PvP.GetScoreInfoByPlayerGuid=denied; units.target=nil;hit(hero,v,3)
enter(0,"",0,"none");assert(not active and not P.pressure and not P.mapCode)
local saved=P.db.stats
local function check(t)
    for k,v in pairs(t) do
        assert(type(k)=="string" and not k:match("Player"))
        if type(v)=="table" then check(v) else assert(type(v)=="number") end
    end
end
check(saved)
print("PASS · 4 BGs, 4 queues, score widgets, warmup, direct 80 yd, restricted values, exact KOs, duplicate/assist rejection, session & result integrity, no active timers")

-- The state, event, scorecard and awards can settle in different frames.
local jobs={}
function C_Timer.NewTimer(delay,fn)
    assert(delay>0 and delay<=12)
    jobs[#jobs+1]={due=seconds+delay,fn=fn}
end
local function run(n)
    advance(n)
    for i=#jobs,1,-1 do
        if jobs[i].due<=seconds then table.remove(jobs,i).fn() end
    end
end
local rank,bonus,standing,assigned,winner,elapsed,card
function P:ReadRank() return rank end
function P:BonusMap(code) assert(code=="AB") return bonus end
function GetBattlefieldArenaFaction() return assigned end
function C_PvP.GetActiveMatchWinner() return winner end
function C_PvP.GetActiveMatchDuration() return elapsed end
function C_PvP.GetScoreInfoByPlayerGuid() return card end
function C_Reputation.GetFactionDataByID(id)
    if standing==restricted then return restricted end
    return {name="League",factionID=id,reaction=6,currentStanding=standing,
        currentReactionThreshold=9000,nextReactionThreshold=21000}
end
local function current(total,season,capped)
    return {level=4,current=0,threshold=100,total=total,cap=1000,season=season,capped=capped or false}
end
local history=P.db.ledger.rows
local function latest() return history[#history] end
local function play()
    enter(529,"Arathi Basin",2)
    phase=3
    emit("PVP_MATCH_ACTIVE")
end
local before=#history
side,assigned,rank,bonus,standing="Alliance",1,current(420,7),false,14000
play()
assert(P:GetReputationID("AB")==509)
phase,assigned,rank,bonus,standing,winner,elapsed=5,restricted,restricted,true,restricted,restricted,restricted
emit("PVP_MATCH_STATE_CHANGED")
emit("PVP_MATCH_COMPLETE",restricted,restricted)
assert(#history==before and not active and #jobs==4)
winner,elapsed=1,720
run(1)
local r=latest()
assert(#history==before+1 and r.result==1 and r.seconds==720 and r.repID==509)
assert(r.rpBonus==false and not r.rep and not r.rp and not r.k)
rank,standing=current(461,7),14125
function GetNumBattlefieldScores() return 3 end
function C_PvP.GetScoreInfo(i)
    if i==1 then return inaccessible end
    return {guid=i==2 and other or hero,faction=1,killingBlows=i==2 and 100 or 4,
        deaths=1,honorableKills=9,honorGained=130}
end
run(1)
assert(r.rep==125 and r.rp==41 and r.k==4 and r.d==1 and r.hk==9 and r.honor==130)
rank=current(465,7)
emit("MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
emit("PVP_MATCH_COMPLETE",1,720)
emit("PVP_MATCH_COMPLETE",0,100)
assert(r.rp==45 and r.seconds==720 and latest()==r and #history==before+1 and #jobs==2)
run(11)
standing,rank=16000,current(500,7)
emit("UPDATE_FACTION")
emit("UPDATE_BATTLEFIELD_SCORE")
emit("PVP_MATCH_COMPLETE",1,721)
assert(#jobs==0 and r.rp==45 and r.rep==125 and r.seconds==720)

-- The GUID-matched row is valid team evidence even if arena faction is absent.
C_PvP.GetScoreInfo=nil
winner,elapsed,card=nil,200,{guid=hero,faction=0}
enter(529,"Arathi Basin",3)
card,rank,standing=nil,current(510,7),16050
emit("PVP_MATCH_COMPLETE",0,410)
assert(latest().result==1 and latest().rpBonus==true and not latest().rp and not latest().rep,
    "A mid-game join has no full-match baseline")
local partial=latest()
assigned,bonus,rank,standing=1,restricted,current(900,7),17500
play()
run(12)
assert(latest()==partial and not partial.rep and not partial.rp)
rank,standing=current(1000,7,true),17510
emit("PVP_MATCH_COMPLETE",2,410)
assert(latest().result==2 and latest().rp==nil and latest().rpBonus==nil and latest().rep==10)
rank=current(990,7)
play()
emit("PVP_MATCH_COMPLETE",1,415)
assert(latest().rp==0)
rank=current(1000,7,true)
emit("UPDATE_FACTION")
assert(latest().rp==nil and latest().rpClipped==nil,"A delayed cap invalidates a provisional zero")

for _,pair in ipairs({
    {current(1000,7,true),current(1000,7,true)},
    {current(900,7),current(920,8)},
    {current(900,7),current(888,7)},
    {current(900,7),current(restricted,7)},
    {inaccessible,current(910,7)},
    {current(910,7),inaccessible},
    {current(910,7),current(910,7,true)},
}) do
    rank=pair[1]
    play()
    rank=pair[2]
    emit("PVP_MATCH_COMPLETE",0,205)
    assert(latest().rp==nil,"Unavailable, negative or capped gain must stay unknown")
end
rank,standing=current(100),restricted
play()
standing=18000
emit("PVP_MATCH_COMPLETE",0,315)
assert(latest().rp==0 and latest().rep==nil)
local last=latest()
enter(0,"",0,"none")
rank=current(200)
run(13)
assert(latest()==last and last.rp==0 and not active and #jobs==0)
-- A delayed official result supersedes an early winner, once only.
assigned,card,winner,elapsed=1,nil,0,nil
play()
local base=P:Dashboard():Stats()
phase=5
emit("PVP_MATCH_STATE_CHANGED")
local provisional=latest()
assert(provisional.result==0)
emit("PVP_MATCH_COMPLETE",1,600)
emit("PVP_MATCH_COMPLETE",0,800)
local corrected=P:Dashboard():Stats()
assert(latest()==provisional and latest().result==1 and latest().seconds==600)
assert(corrected.n==base.n+1 and corrected.w==base.w+1 and corrected.streak==(base.streak or 0)+1)
play()
assigned,card=0,{guid=hero,faction=0,killingBlows=12}
emit("PVP_MATCH_COMPLETE",0,421)
assert(latest().result==1 and latest().k==12)
print("PASS cached team, native winner fallback, late score list, bounded awards, season, cap, mid-game joins and ties")

-- The player's own per-map K.O. total can advance while the scoreboard and
-- the identities of the party event are unavailable. Never combine totals.
local prior,priorEvents=knockouts,P:GetSession().kills
local total,skip,swapped,requests=127,false,false,0
local reads=0
function GetCategoryNumAchievements(category)
    assert(category==137)
    return 2
end
function GetStatistic(category,i)
    assert(category==137)
    reads=reads+1
    if i==(swapped and 2 or 1) then return total,skip,swapped and "64181" or 64181 end
    return 831,false,1496
end
function RequestBattlefieldScoreData()
    requests=requests+1
    if requests%2==0 then error("Unavailable scoreboard request") end
end
function P:BonusMap() return false end
assigned,card,elapsed=1,restricted,0
enter(2997,"Darkspear Islands",2)
advance(4)
assert(requests==0 and P.matchKills==0 and P.pressure)
phase=3
emit("PVP_MATCH_ACTIVE")
assert(P:KillCoverage().stat==0 and requests==1)
emit("PARTY_KILL",restricted,restricted)
total,swapped="128",true
advance(1)
assert(P.matchKills==1 and P:KillCoverage().reasons==1)
advance(1)
assert(knockouts==prior+1 and P:GetSession().kills==priorEvents+1)
card={guid=hero,faction=1,killingBlows=1}
emit("UPDATE_BATTLEFIELD_SCORE")
units.target=v
emit("PARTY_KILL",hero,v)
advance(3)
assert(P.matchKills==1 and knockouts==prior+1 and requests==2 and P:KillCoverage().events==1)
-- One growth can arrive on every path, including a delayed batch. The HUD
-- displays all points but the batch cannot manufacture a multi-hit combo.
card.killingBlows=4
emit("UPDATE_BATTLEFIELD_SCORE")
assert(P.matchKills==4 and knockouts==prior+1)
total=131
advance(2)
assert(knockouts==prior+2 and P:GetSession().kills==priorEvents+4)
assert(P:KillCoverage().effects==2 and P:KillCoverage().stat==4 and P:KillCoverage().card==4)
skip,total=restricted,147
advance(2)
skip=true
advance(1)
total,skip=restricted,false
advance(2)
assert(P.matchKills==4 and knockouts==prior+2)
total=126
advance(1)
total=149
advance(1)
assert(P.matchKills==4,"A counter reset must disable that delta")
card.killingBlows=5
emit("UPDATE_BATTLEFIELD_SCORE")
phase=5
emit("PVP_MATCH_COMPLETE",0,550)
advance(2)
assert(not active and P.matchKills==0 and knockouts==prior+2)
-- A delayed first row after a reload is only a baseline. The next score
-- increase should work without a score event, while old values stay silent.
card,elapsed=restricted,420
enter(2997,"Darkspear Islands",3)
local baseReads=reads
card={guid=hero,faction=1,killingBlows=8}
advance(2)
assert(P.matchKills==8 and knockouts==prior+2 and reads==baseReads)
card.killingBlows=9
advance(2)
assert(P.matchKills==9 and knockouts==prior+3 and P:GetSession().kills==priorEvents+5)
card.killingBlows=8
advance(2)
assert(P.matchKills==9)
enter(0,"",0,"none")
local stopped=requests
advance(10)
assert(not active and requests==stopped and not P:KillCoverage().card and P:KillCoverage().total==0)
-- A category can become available only as the gates open. Retry then,
-- without treating an unreadable starting value as zero.
local ready=false
function GetCategoryNumAchievements(category) return ready and 2 or restricted end
card,total,elapsed=restricted,200,0
enter(2997,"Darkspear Islands",2)
ready,phase=true,3
emit("PVP_MATCH_ACTIVE")
assert(P:KillCoverage().stat==0 and P.matchKills==0)
P.db.locked=false
total=201
advance(2)
assert(P.matchKills==1 and P:KillCoverage().effects==0 and knockouts==prior+3)
P.db.locked=true
advance(2)
assert(knockouts==prior+3)
total=restricted
enter(2997,"Darkspear Islands",2)
phase=3
emit("PVP_MATCH_ACTIVE")
total=203
advance(5)
assert(P.matchKills==0 and not P:KillCoverage().stat and knockouts==prior+3)
enter(0,"",0,"none")
print("PASS Darkspear personal K.O. fallback, restricted identity, one reaction, no replay, quiet rejoin, match bounds")

-- A temporarily unreadable phase must neither trigger an effect nor lose
-- one that was already confirmed during play. Old credit stays silent.
local function startCard()
    assigned,elapsed,total=1,0,restricted
    card={guid=hero,faction=1,killingBlows=0}
    enter(2997,"Darkspear Islands",2)
    phase=3
    emit("PVP_MATCH_ACTIVE")
    card.killingBlows=1
    emit("UPDATE_BATTLEFIELD_SCORE")
    assert(P.matchKills==1 and P:KillCoverage().effects==0)
end
startCard()
phase=restricted
advance(1)
assert(P.phase==0 and P:KillCoverage().effects==0)
phase=3
advance(2)
assert(P.matchKills==1 and P:KillCoverage().effects==1,"One hidden tick lost a confirmed hit")
startCard()
phase=restricted
advance(5)
phase=3
advance(2)
assert(P.matchKills==1 and P:KillCoverage().effects==0,"Do not play a stale hit")
card=restricted
units.target=v
emit("PARTY_KILL",hero,v)
assert(P.matchKills==2 and P:KillCoverage().effects==1,"A stale reaction cannot swallow a new hit")

-- Match a late event to a recently recovered point, then let later direct
-- hits take over if the scorecard disappears entirely.
startCard()
advance(3)
units.target=v
emit("PARTY_KILL",hero,v)
assert(P.matchKills==1 and P:KillCoverage().events==1 and P:KillCoverage().effects==1)
startCard()
card.killingBlows=3
emit("UPDATE_BATTLEFIELD_SCORE")
advance(2)
emit("PARTY_KILL",hero,v)
emit("PARTY_KILL",hero,v)
assert(P.matchKills==3 and P:KillCoverage().effects==1)
card=restricted
advance(3)
units.target=other
emit("PARTY_KILL",hero,other)
assert(P.matchKills==4 and P:KillCoverage().effects==2,"Missing events swallowed a later direct hit")
card={guid=hero,faction=1,killingBlows=4}
emit("UPDATE_BATTLEFIELD_SCORE")
advance(2)
assert(P.matchKills==4 and P:KillCoverage().effects==2 and P:KillCoverage().events==2)
-- A new score increase must not keep an older gap open indefinitely.
startCard()
advance(2)
card.killingBlows=2
emit("UPDATE_BATTLEFIELD_SCORE")
advance(2)
units.target=v
emit("PARTY_KILL",hero,v)
assert(P.matchKills==2 and P:KillCoverage().effects==2)
units.target=other
emit("PARTY_KILL",hero,other)
assert(P.matchKills==3 and P:KillCoverage().effects==3)
enter(0,"",0,"none")
print("PASS short phase dropout, stale reactions, bounded late events and direct recovery")
