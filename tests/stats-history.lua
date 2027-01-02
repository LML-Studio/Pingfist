-- Fresh Lua globals per boot. Only in-memory fictional character profiles cross boots.
local files,perCharacter={},false
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file then files[#files+1]="iPeel/"..file end
    if line:match("^## SavedVariablesPerCharacter:%s*PingfistDB%s*$") then perCharacter=true end
end
assert(perCharacter and files[#files]=="iPeel/Main.lua")

local function snapshot(value)
    if type(value)~="table" then
        assert(value==nil or type(value)=="string" or type(value)=="number" or type(value)=="boolean")
        return value
    end
    local copy={}
    for k,v in pairs(value) do copy[k]=snapshot(v) end
    return copy
end

local epoch=1800000000
local function boot(saved,reload)
    local g=setmetatable({},{__index=_G})
    g._G=g
    local function load(path,...) return setfenv(assert(loadfile(path)),g)(...) end
    local ui=load("tests/alpha/wow.lua")
    local phase,start=0,0
    local card={guid="Player-1-AABB",faction=1}
    function g.GetServerTime() return epoch+math.floor(g.GetTime()) end
    function g.UnitGUID() return card.guid end
    function g.GetBattlefieldArenaFaction() return 1 end
    g.C_PvP={
        GetActiveMatchState=function() return phase end,
        GetActiveMatchDuration=function() return phase==3 and g.GetServerTime()-start or 0 end,
        GetScoreInfoByPlayerGuid=function(id) if id==card.guid then return card end end,
    }
    g.PingfistDB=snapshot(saved)
    for _,path in ipairs(files) do load(path,"iPeel",g.P) end
    g.fire("PLAYER_LOGIN")
    g.fire("PLAYER_ENTERING_WORLD",not reload,reload==true)
    g.advance(4)
    local d=g.P:Dashboard()
    assert(d.db==g.PingfistDB and d.db==g.P.db and not g.P.lobby.demoData)
    assert(not d.db.ledger.checkpoint)
    function g.match(code,winner,k,died,late)
        local before=d:Stats().n
        epoch=epoch+700
        card.killingBlows,card.deaths,card.honorableKills=nil,nil,nil
        g.live,g.wsg,phase=true,code=="WSG",2
        g.fire("PLAYER_ENTERING_WORLD",false,false)
        phase,start=3,g.GetServerTime()
        g.fire("PVP_MATCH_ACTIVE")
        g.advance(5)
        card.killingBlows,card.deaths,card.honorableKills=k,died,42
        phase=5
        g.fire("PVP_MATCH_COMPLETE",winner,g.GetServerTime()-start)
        if late~=nil then card.killingBlows=late end
        g.fire("UPDATE_BATTLEFIELD_SCORE")
        g.fire("PVP_MATCH_COMPLETE",winner,g.GetServerTime()-start)
        g.advance(2)
        g.fire("PLAYER_LEAVING_WORLD")
        g.live,phase=false,0
        g.fire("PLAYER_ENTERING_WORLD",false,false)
        assert(d:Stats().n==before+1 and #ui.sends==0)
    end
    function g.logout()
        g.fire("PLAYER_LOGOUT")
        assert(#ui.sends==0)
        return snapshot(g.PingfistDB)
    end
    return g,d
end

local function check(d,n,w,known,total,session)
    local stats=d:Stats(nil,session)
    assert(stats.n==n and stats.w==w and stats.l==n-w and stats.kN==known and stats.k==total)
end

local g,d=boot()
check(d,0,0,0,nil)
assert(#d:Rows()==0 and #d:Rows(nil,true)==0)
local demo=g.P:NewDashboard()
demo:Add({code="AB",result=1,k=99})
check(d,0,0,0,nil)
g.match("WSG",0,7,3)
g.match("AB",1,0,1)
check(d,2,1,2,7)
local first=g.logout()
assert(#first.ledger.checkpoint.rows==2 and #first.ledger.rows==2)
g,d=boot(first,true)
check(d,2,1,2,7)
check(d,2,1,2,7,true)
g.fire("PLAYER_ENTERING_WORLD",false,true)
check(d,2,1,2,7,true)
g.match("AB",1,nil,0)
assert(d:Rows()[3].k==nil and d:Rows()[3].hk==42)
local three=g.logout()
g,d=boot(three,false)
check(d,3,2,2,7)
check(d,0,0,0,nil,true)
g.match("WSG",1,0,2,11)
check(d,4,3,3,18)
check(d,1,1,1,11,true)
local four=g.logout()
assert(#four.ledger.rows==4 and #four.ledger.checkpoint.rows==1)
g,d=boot(four,true)
check(d,4,3,3,18)
check(d,1,1,1,11,true)
assert(d:Rows("AB")[1].k==0 and d:Rows("AB")[2].k==nil and d:Rows("WSG")[2].k==11)
d:ResetSession()
check(d,0,0,0,nil,true)
check(d,4,3,3,18)
local profile=g.logout()
assert(not profile.ledger.checkpoint)
g,d=boot()
check(d,0,0,0,nil)
g.match("AB",2,1,0)
local second=g.logout()
g,d=boot(profile)
check(d,4,3,3,18)
check(d,0,0,0,nil,true)
assert(d:Stats("WSG").w==1 and d:Stats("AB").w==2 and d:Stats().draws==0)
g,d=boot(second)
check(d,1,0,1,1)
assert(d:Stats().draws==1 and d:Rows()[1].rawResult==2)
print("PASS full manifest, signals, duplicate and late events, reload, reset, four matches, two characters")

-- Legacy totals do not imply individual readings. Migrate paired scores once.
local old={opacity=.8,stats={AB={wins=15,losses=4,rated=8,kills=32,deaths=8}}}
g,d=boot(old)
check(d,19,15,8,32)
assert(#d:Rows()==0 and d:Stats().kd==4 and d.db.opacity==.8)
assert(d:Stats().max==nil,"Missing record inferred from a lifetime sum")
old.ledger={schema=1,rows={{code="AB",result=0,k=4,d=2},{code="AB",result=1,k=6}}}
for i=1,3 do
    g,d=boot(old)
    check(d,19,15,9,38)
    assert(d:Stats().kd==4 and d.db.ledger.schema==2 and #d:Rows()==2)
    old=g.logout()
end

-- The lifetime scorecard outlives the bounded career and session windows.
g,d=boot()
for i=1,270 do d:Add({code="AV",result=1,k=1}) end
g,d=boot(g.logout(),true)
check(d,270,270,270,270)
check(d,270,270,270,270,true)
assert(#d:Rows()==64 and #d:Rows(nil,true)==256)
g,d=boot(g.logout())
check(d,270,270,270,270)
check(d,0,0,0,nil,true)
assert(#d:Rows()==64)
print("PASS totals-only profile, legacy paired scores, idempotence, lifetime totals and retention windows")

-- Missing slots must not hide later valid rows or be filled with imaginary games.
local sparse={ledger={schema=2,rows={
    [1]={code="AB",result=1,k=0},
    [3]={code="AV",result=1,k=5},
    [8]={code="bad",result=1,k=300},
    [14]={code="WSG",result=0,k=-2},
    [255]={code="DS",result=1,k=4},
}}}
sparse.ledger.checkpoint={schema=2,rows=snapshot(sparse.ledger.rows)}
for i=1,2 do
    g,d=boot(sparse,true)
    assert(#d:Rows()==4,"A gap truncated the saved career")
    check(d,4,3,3,9)
    assert(#d:Rows(nil,true)==4,"A gap truncated the saved checkpoint")
    check(d,4,3,3,9,true)
    local rows=d:Rows()
    assert(rows[1].k==0 and rows[2].k==5 and rows[3].k==nil and rows[4].k==4)
    sparse=g.logout()
end
print("PASS sparse career and checkpoint, invalid entries, zero and absent values")

-- A sample count on its own cannot supply a missing measurement.
local partial={ledger={schema=2},stats={
    AB={wins=2,losses=1,kN=3,dN=3,hkN=3,repN=2,honorN=2,rated=3,seconds=200,timeN=3},
    DS={wins=1,kN=1,kills=0,dN=1,deaths=0,hk=0,hkN=1,rep=0,repN=1,honor=0,honorN=1},
}}
for i=1,2 do
    g,d=boot(partial)
    local a,b=d:Stats("AB"),d:Stats("DS")
    assert(a.n==3 and not a.k and not a.max and not a.d and not a.hk and not a.rep and not a.honor)
    assert(a.rated==0 and a.seconds==200 and not a.kd)
    assert(b.n==1 and b.k==0 and b.max==0 and b.d==0 and b.hk==0 and b.rep==0 and b.honor==0)
    partial=g.logout()
end
print("PASS absent saved measures, real zeros and incomplete record coverage")

-- Orphaned halves of different measures never join a new observation.
for _,n in ipairs({0,1}) do
    g,d=boot({ledger={schema=2},stats={AB={wins=1,kN=1,kills=30,rated=n,pairedK=30,
        paired=n,pairedHonor=500,honor=500,honorN=1}}})
    d:Add({code="AB",result=1,k=2,d=1,honor=50,seconds=3600})
    local a=d:Stats()
    assert(a.k==32 and a.honor==550 and a.rated==1 and a.kd==2 and a.hour==50)
end
print("PASS orphaned pair recovery and next match correction")

-- Preserve an unverified aggregate as evidence, never charge it to a
-- new measurement. Reconnecting again must not promote it to a counter.
local orphan={ledger={schema=2},stats={AB={wins=3,kills=7,deaths=2,honor=300,
    rep=44,seconds=3600,hk=18,kN=0,pairedK=7,rated=3}}}
g,d=boot(orphan)
assert(not d:Stats().k and not d:Stats().d and not d:Stats().honor)
d:Add({code="AB",result=1,k=1,d=0,honor=55,hk=2,rep=0,seconds=700})
for i=1,2 do
    g,d=boot(g.logout())
    local a=d:Stats()
    assert(a.n==4 and a.k==1 and a.kN==1 and a.d==0 and a.dN==1)
    assert(a.honor==55 and a.honorN==1 and a.hk==2 and a.rep==0 and a.seconds==700)
    local saved=d.db.stats.AB.unverified
    assert(saved.kills==7 and saved.deaths==2 and saved.honor==300 and saved.hk==18 and saved.rep==44)
end
print("PASS retained unverified sums and two reconnects after a new measurement")
