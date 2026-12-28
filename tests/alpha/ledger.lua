-- Only this fixture provides examples. The live model starts from this
-- character's old aggregate counters, with no reconstructed match history.
PingfistDB={phone={compact=true},stats={
    AB={wins=7,losses=3,draws=1,kills=32,deaths=8,rated=9,bestKills=12,bestKD=7,deathless=5},
    DS="damaged", AV={bestKD=0/0, wins=-4},
}}
P:LoadDB()
local changes=0
P.OnSignals=function() changes=changes+1 end
P:InitSignals()
local real=P:Dashboard()
assert(P.ledger==real and real==P:Dashboard())
local s=real:Stats()
assert(s.w==7 and s.l==4 and s.t==0 and s.draws==1 and s.n==11 and s.wr==7/11 and s.kd==4)
assert(s.kN==9 and s.dN==9 and s.pairedK==32 and s.pairedD==8)
assert(P:GetStats("AB").draws==1 and P:GetStats("AB").losses==3)
assert(s.max==12 and s.clean==5 and s.bestKD==7 and not s.bestK and not s.bestD)
assert(not s.hour and not s.hk and not s.best and #real:Rows()==0 and real:Stats(nil,true).n==0)
assert(not P:GetStats("AV").bestKD and P:GetStats("DS").rated==0)

-- Reproduce queue.js's first profile and the guided example from design 12.
local sim=P:NewDashboard()
local seed=62099
local function rand(n)
    seed=seed*16807%2147483647
    return math.floor(n*seed/2147483647)
end
local codes={"WSG","AB","DS","AV"}
local function add(map,result,k,d,hk,honor,minutes,rep)
    return sim:Add({code=codes[map],result=result,k=k,d=d,hk=hk,honor=honor,seconds=60*minutes,rep=rep})
end
local odds,length,victory,loss={66,54,58,48},{12,15,13,22},{295,363,254,460},{98,163,117,210}
for i=0,147 do
    local m=(i*3+math.floor(i/9))%4+1
    local win=rand(100)<odds[m] and 1 or 0
    local k,d=rand(13)+win*3,rand(6)+1-win
    add(m,win,k,d,k+rand(31)+1,rand(400)+98,length[m]+rand(11),(win==1 and victory[m] or loss[m])+rand(64))
end
sim:ResetSession()
add(2,1,8,2,28,375,16,370)
add(1,0,4,4,16,117,14,105)
add(4,1,14,3,42,501,24,545)
add(3,0,6,5,18,150,13,142)
add(1,1,9,1,31,319,11,330)
add(2,1,11,2,35,381,18,395)
s=sim:Stats(nil,true)
assert(s.w==4 and s.l==2 and s.t==0 and s.k==52 and s.d==17 and s.kd==52/17 and s.n==6)
assert(s.streak==2 and s.best==2 and s.hk==170 and s.honor==1843 and s.seconds==96*60 and s.hour==1152)
assert(s.rep==1887 and #sim:Rows()==154 and sim:Stats("AB",true).streak==2)
assert(sim:Rows("WSG",true)[1].k==4 and sim:Rows("WSG",true)[2].k==9)
sim:SetRep("WSG",{name="Silverwing Sentinels",rank=7,current=16560,total=21000,remaining=4440})
local rep=sim:Rep("WSG")
assert(rep.n==20 and rep.v==14 and rep.mixed==16 and rep.d==36 and rep.rate==rep.w/20)
assert(sim:Forecast("WSG",100)==14 and sim:Forecast("WSG",0)==36)
local n,w,l=sim:Forecast("WSG",50)
assert(n==math.ceil(4440/((rep.gainV+rep.gainD)/2)) and w==math.floor(n/2+.5) and l==n-w)
add(1,1,24,0,25,600,12,300)
add(1,1,32,2,34,800,17,320)
sim:ResetSession()
s=sim:Stats("WSG")
assert(s.max==32 and s.clean==24 and s.bestKD==16 and s.bestK==32 and s.bestD==2 and s.bestHonor==800)
assert(#sim:Rows(nil,true)==0 and sim:Stats(nil,true).n==0 and sim:Stats().n==156)
assert(real:Stats().n==11 and #real:Rows()==0 and not real:Rep("WSG").name)

local sample=P:NewDashboard()
sample:SetRep("AB",{remaining=2000})
assert(not sample:Add({code="AB",result=3}) and not sample:Add({code="unknown",result=0}))
sample:Add({code="AB",result=1,rep=250,k=2,d=1,honor=40})
sample:Add({code="AB",result=2,rep=0,k=4,d=2,seconds=30})
assert(sample:Rep("AB").mixed==16 and sample:Rep("AB").l==1 and sample:Rep("AB").draws==1 and sample:Rep("AB").rate==.5)
assert(sample:Forecast("AB",100)==8 and sample:Forecast("AB",99)==9)
assert(sample:Rows("AB")[2].result==0 and sample:Rows("AB",true)[2].rawResult==2)
assert(sample.db.ledger.rows[2].result==2 and sample.db.stats.AB.draws==1)
assert(sample:Stats().l==1 and sample:Stats(nil,true).l==1 and sample:Stats().t==0)
assert(sample:Stats().streak==0 and sample:Stats().best==1 and sample:Stats().bestK==4)
assert(not sample:Stats().hour and not sample:Stats().clean)
sample:Add({code="AB",result=0,rep=0,honor=0,seconds=100})
assert(sample:Stats().hour==0 and sample:Stats().paired==1)
assert(not sample:Forecast("AB",0) and sample:Forecast("AB",50)==16)
for i=1,19 do sample:Add({code="AB",result=1}) end
assert(sample:Rep("AB").n==1 and sample:Rep("AB").gain==0 and not sample:Rep("AB").mixed)
sample:SetRep("AB",{rank=8,remaining=0})
assert(sample:Forecast("AB",50)==0 and sample:Rep("AB").mixed==0)
for _,code in ipairs(codes) do
    for i=1,80 do sample:Add({code=code,result=1,k=i,d=0}) end
    assert(#sample:Rows(code)==64 and sample:Rows(code)[1].k==17)
end
assert(#sample:Rows()==256 and #sample:Rows(nil,true)==256)
assert(sample:Stats().n==342 and sample:Stats().streak==339 and sample:Stats(nil,true).best==339)
assert(sample:Stats("AB").n==102 and sample:Stats("AB").streak==99)

-- Independent fields must survive late corrections, without ever pairing
-- a kill from one scorecard with a death from a different scorecard.
do
    local d=P:NewDashboard()
    d:Add({code="AB",result=1,k=9})
    d:Add({code="AB",result=0,d=3})
    local a=d:Stats()
    assert(a.k==9 and a.d==3 and a.max==9 and a.kN==1 and a.dN==1)
    assert(a.rated==0 and not a.kd and not a.clean and not a.pairedK and not a.pairedD)
    local r=d:Add({code="DS",result=2,k=0})
    assert(d:Stats("DS").k==0 and not d:Stats("DS").d and d:Stats("DS").kN==1)
    assert(d:Amend(r,{code="DS",result=2,k=4,d=1}))
    assert(d:Amend(r,{code="DS",result=2,d=2}))
    for _,session in ipairs({true,false}) do
        a=d:Stats(nil,session)
        assert(a.k==13 and a.d==5 and a.kN==2 and a.dN==2 and a.rated==1)
        assert(a.pairedK==4 and a.pairedD==2 and a.kd==2 and a.max==9 and a.bestKD==2)
        assert(a.n==3 and a.w==1 and a.l==2 and a.draws==1 and a.streak==0 and a.best==1)
    end
end

-- Replay a damaged save in isolation, then reload it again. Preserve larger
-- career totals, recover missing maps and count old partial cards once.
do
    local db={stats={AB={wins=60,losses=40,kills=50,deaths=10,rated=10,bestKills=8}},ledger={schema=1,rows={
        {code="AB",result=0,k=5,d=1},{code="AB",result=1,k=9},{code="AB",result=1,d=4},
        {code="DS",result=2,k=11,d=3,rep=120,rp=4,rpBonus=false},{code="DS",result=1,k=3,d=0},
    }}}
    local owner={db=db}
    for i=1,2 do
        owner.ledger=nil
        local d=P.Dashboard(owner)
        local a=d:Stats("AB")
        assert(a.n==100 and a.k==59 and a.d==14 and a.max==9 and a.kd==5 and a.rated==10)
        assert(a.kN==11 and a.dN==11 and a.pairedK==50 and a.pairedD==10)
        a=d:Stats("DS")
        assert(a.n==2 and a.l==1 and a.k==14 and a.d==3 and a.rep==120 and a.clean==3)
        assert(a.streak==1 and a.best==1 and a.bestKD==11/3 and not d:Stats().best)
        assert(d:RankSample("DS",false).gainD==4 and d:Stats(nil,true).n==0)
    end
    local rowsOnly=P.Dashboard({db={ledger={rows={{code="DS",result=1},{code="AB",result=1}}}}})
    assert(rowsOnly:Stats().n==2 and rowsOnly:Stats().streak==2 and rowsOnly:Stats().best==2)
end

-- Forecasts use integer sums and a feasible split, including when the lower
-- win-rate scenario has the higher measured gain.
do
    local d=P:NewDashboard()
    d:SetRep("WSG",{remaining=17})
    for i=1,7 do d:Add({code="WSG",result=1,rep=i==1 and 17 or 0}) end
    assert(d:Rep("WSG").mixed==7 and d:Rep("WSG").v==7 and d:Forecast("WSG",100)==7)
    assert(not d:Forecast("WSG",99) and not d:Forecast("WSG",101) and not d:Forecast("WSG",.5))
    d:SetRep("AB",{remaining=900,id=509})
    d:Add({code="AB",result=0,rep=999,repID=510})
    d:Add({code="AB",result=1,rep=300,repID=509})
    d:Add({code="AB",result=2,rep=50,repID=509})
    d:Add({code="AB",result=1})
    local r=d:Rep("AB")
    assert(r.played==4 and r.n==2 and r.w==1 and r.l==1 and r.draws==1 and r.sum==350)
    assert(r.v==3 and r.d==18 and r.mixed==6)
    local games,wins,losses=d:Forecast("AB",40)
    assert(games==7 and wins==3 and losses==4 and wins*300+losses*50>=900)
    for p=0,100 do
        games,wins,losses=d:Forecast("AB",p)
        assert(games==wins+losses and wins==math.floor((games*p+50)/100))
        assert(wins*300+losses*50>=900)
    end
    d:SetRep("AB",nil)
    r=d:Rep("AB")
    assert(r.n==2 and r.gain==175 and not r.remaining and not r.mixed and not d:Forecast("AB",40))
    d:SetRep("DS",{remaining=1})
    d:Add({code="DS",result=1,rep=0})
    d:Add({code="DS",result=0,rep=1000})
    games,wins,losses=d:Forecast("DS",99)
    assert(games==51 and wins==50 and losses==1)
end

-- Keep bonus, regular and unknown RP observations separate. A measured zero
-- is meaningful. An unmeasured match does not displace a measured sample.
do
    local d=P:NewDashboard()
    d:Add({code="AB",result=1,rp=900,rpBonus=true})
    d:Add({code="AB",result=1,rp=401})
    d:Add({code="DS",result=1,rp=120,rpBonus=false})
    d:Add({code="AB",result=1,rp=-1,rpBonus=true})
    d:Add({code="AB",result=1,rp=1.25,rpBonus=true})
    d:Add({code="AB",result=1,rp=0,rpBonus=false})
    local r=d:Add({code="AB",result=2,rpBonus=false})
    assert(r.rpBonus==false and d:Amend(r,{code="AB",result=2,rp=100,rep=80,repID=509}))
    assert(d:Amend(r,{code="AB",result=2,rp=110,honor=0}))
    assert(not d:Amend(r,{code="AB",result=2,rp=-2,rep=900,repID=510}))
    assert(r.rp==110 and r.rpBonus==false and r.rep==80 and r.repID==509)
    local a=d:RankSample("AB",false)
    assert(a.n==2 and a.w==1 and a.l==1 and a.draws==1 and a.gainV==0 and a.gainD==110 and a.gain==55)
    assert(d:RankSample("AB",true).n==1 and d:RankSample("AB",true).gainV==900)
    assert(d:RankSample("AB").n==1 and d:RankSample("AB").gainV==401 and d:RankSample(nil,false).n==3)
    local late=d:Add({code="AB",result=1,rp=41})
    assert(d:Amend(late,{code="AB",result=1,rpBonus=false}) and late.rp==41 and late.rpBonus==false)
    local capped=d:Add({code="AV",result=0,rp=18,rpClipped=true,rpBonus=false})
    assert(not capped.rp and capped.rpClipped==nil)
    capped=d:Add({code="AV",result=1,rp=0,rpBonus=false})
    assert(d:RankSample("AV",false).n==1)
    assert(d:Amend(capped,{code="AV",result=1,rpClipped=true}))
    assert(d:RankSample("AV",false).n==0 and not capped.rp and capped.rpClipped==nil)
    for i=1,20 do
        d:Add({code="AB",result=1,rp=i,rpBonus=false})
        d:Add({code="AB",result=1,rpBonus=false})
    end
    a=d:RankSample("AB",false)
    assert(a.n==20 and a.w==20 and a.l==0 and not a.gainD and a.sum==210 and a.gain==10.5)
end

-- Real event adapter, with guarded API values. No data comes from a player.
local hidden,private={},{}
function issecretvalue(v) return rawequal(v,hidden) end
function canaccesstable(v) return not rawequal(v,private) end
local phase,side,elapsed,card,standing,allowed=2,1,hidden,private,20800,false
local me="Player-1-FABC"
function UnitGUID() return me end
function GetBattlefieldArenaFaction() return side end
function GetServerTime() return 1234567 end
C_PvP={
    GetActiveMatchState=function() return phase end,
    GetActiveMatchDuration=function() return elapsed end,
    CanDisplayDeaths=function() return allowed end,
    CanDisplayHonorableKills=function() return allowed end,
    GetScoreInfoByPlayerGuid=function(guid) assert(guid==me) return card end,
}
C_Reputation={GetFactionDataByID=function(id)
    if standing==hidden then return hidden end
    local higher=standing>=21000
    return {name="Observed",factionID=id,reaction=higher and 7 or 6,currentStanding=standing,
        currentReactionThreshold=higher and 21000 or 9000,nextReactionThreshold=higher and 42000 or 21000}
end}
live=true
fire("PLAYER_ENTERING_WORLD")
phase=3
fire("PVP_MATCH_ACTIVE")
phase=5
fire("PVP_MATCH_STATE_CHANGED")
fire("PVP_MATCH_COMPLETE",1,hidden)
assert(real:Stats().n==12 and real:Stats().rated==9 and real:Stats(nil,true).rep==0)
assert(not real:Rows()[1].k and not real:Rows()[1].seconds and real:Rows()[1].ended==1234567)
card={guid=me,faction=0,killingBlows=30,deaths=0,honorGained=500}
fire("UPDATE_BATTLEFIELD_SCORE")
assert(not real:Rows()[1].k and not real:Stats().honor)
card={guid=me,faction=1,killingBlows=hidden,deaths=2,honorGained=0,honorableKills=30}
fire("UPDATE_BATTLEFIELD_SCORE")
assert(real:Stats().honor==0 and not real:Rows()[1].d and not real:Stats().hk)
allowed,elapsed,standing=true,900,21200
card.killingBlows,card.honorGained=20,420
fire("UPDATE_BATTLEFIELD_SCORE")
fire("UPDATE_FACTION")
fire("PVP_MATCH_COMPLETE",1,900)
s=real:Stats(nil,true)
assert(s.n==1 and s.k==20 and s.d==2 and s.hk==30 and s.honor==420 and s.seconds==900 and s.hour==1680)
assert(s.rep==400 and s.repN==1 and real:Rep("AB").gainV==400 and real:Stats().bestKD==10)
card.killingBlows,card.honorGained,card.honorableKills=8,430,hidden
fire("UPDATE_BATTLEFIELD_SCORE")
assert(real:Stats().bestKD==7 and real:Stats().max==12 and real:Stats().k==40)
assert(real:Stats().bestHonor==430 and real:Stats().honor==430 and real:Stats().hk==30)
local before=changes
fire("UPDATE_BATTLEFIELD_SCORE")
assert(changes==before)
real:ResetSession()
standing=21250
fire("UPDATE_FACTION")
assert(real:Stats().rep==450 and real:Stats(nil,true).n==0 and P:GetSession().wins==0)
-- Same map, next game, no entry standing. No second sample or invented score.
standing,phase,side,card,elapsed=hidden,3,hidden,private,0
fire("PVP_MATCH_ACTIVE")
standing,phase=21500,5
fire("PVP_MATCH_COMPLETE",0,600)
assert(real:Stats().n==12)
real:ResetSession()
side=1
fire("UPDATE_BATTLEFIELD_SCORE")
assert(real:Stats().n==13 and real:Stats().l==5 and real:Stats(nil,true).n==0)
assert(real:Rep("AB").n==1 and not real:Rows()[2].rep and real:Rows()[2].seconds==600)
assert(real:Stats().timeN==2 and real:Stats().hour==1720)
live=false
fire("PLAYER_ENTERING_WORLD")
live=true
fire("PLAYER_ENTERING_WORLD")
fire("PVP_MATCH_COMPLETE",0,600)
assert(real:Stats().n==13,"Reloading into a completed match must not duplicate its result")
for _,r in ipairs(PingfistDB.ledger.rows) do
    for key,value in pairs(r) do
        assert(key=="code" or type(value)=="number" or key=="rpBonus" and type(value)=="boolean")
    end
end
PingfistDB.ledger.rows[3]={code="invalid",result=1}
P.ledger=nil
real=P:Dashboard()
assert(real:Stats().n==13 and real:Stats().k==40 and #real:Rows()==2 and real:Stats(nil,true).n==0)
assert(real:Stats().best==1 and real:Stats().streak==0 and real:Rep("AB").gain==450)

-- A UI reload restores the real session, including rows evicted from the
-- career window. A login, zone change, demo or manual reset cannot revive it.
do
    live=false
    local function boot(db,initial,reload)
        local player={db=db,Dashboard=P.Dashboard}
        P.InitSessionCheckpoint(player)
        local f=player.checkpointFrame
        P.InitSessionCheckpoint(player)
        assert(f==player.checkpointFrame and f.events.PLAYER_ENTERING_WORLD and f.events.PLAYER_LOGOUT)
        fire("PLAYER_ENTERING_WORLD",initial,reload)
        assert(not f.events.PLAYER_ENTERING_WORLD and db.ledger.checkpoint==nil)
        local function logout()
            fire("PLAYER_LOGOUT")
            f:UnregisterEvent("PLAYER_LOGOUT")
        end
        return player:Dashboard(),logout,player
    end
    local db={}
    local d,logout,player=boot(db,true,false)
    for i=1,260 do d:Add({code="AB",result=1,k=i,d=1,rp=i,rpBonus=false}) end
    local demo=P:NewDashboard()
    demo:Add({code="DS",result=0,k=9999})
    player.lobby={data=demo}
    logout()
    local saved=db.ledger.checkpoint
    assert(#saved.rows==256 and saved.rows[1].k==5 and saved.rows[256].rpBonus==false)
    assert(#db.ledger.rows==64 and saved.rows[256]~=db.ledger.rows[64] and saved.rows[256]~=d.session.rows[256])
    assert(saved.stats.AB~=db.stats.AB and saved.stats.AB~=d.session.stats.AB)
    saved.rows[1].extra="ignore"
    saved.stats.AB.unknown="ignore"
    saved.stats.AB.bestKills=-3
    saved.stats.DS="broken"
    d,logout=boot(db,false,true)
    local a=d:Stats(nil,true)
    assert(a.n==260 and a.best==260 and a.max==260 and a.k==260*261/2 and a.rated==260)
    assert(#d:Rows("AB",true)==256 and #d:Rows("AB")==64 and d:Stats("DS",true).n==0)
    assert(not d.session.stats.AB.unknown and not d.session.rows[1].extra)
    assert(d.session.rows[256]~=saved.rows[256] and d.session.rows[256]~=db.ledger.rows[64])
    local added=d:Add({code="AB",result=2,k=2})
    assert(d:Amend(added,{code="AB",result=2,d=1}))
    assert(d:Stats(nil,true).n==261 and d:Stats(nil,true).l==1 and d:Stats(nil,true).streak==0)
    logout()
    d,logout=boot(db,true,false)
    assert(d:Stats().n==261 and d:Stats(nil,true).n==0)
    d:Add({code="AV",result=1})
    logout()
    d,logout=boot(db,false,true)
    assert(d:Stats(nil,true).n==1)
    d:ResetSession()
    fire("PLAYER_ENTERING_WORLD",false,true)
    logout()
    assert(db.ledger.checkpoint==nil and d:Stats(nil,true).n==0 and d:Stats().n==262)
    for _,flags in ipairs({{true,true},{false,false},{false,hidden},{}}) do
        db.ledger.checkpoint=saved
        d,logout=boot(db,flags[1],flags[2])
        assert(d:Stats(nil,true).n==0 and d:Stats().n==262)
        logout()
    end
end
print("PASS bounded session checkpoint, reload, login, reset, sanitization and demo isolation")
print("PASS dashboard totals, history, records, practice isolation, forecasts, migration, restricted and late fields")
