-- The tablet receives only a synthetic log and a simulated Forever catalogue.
local ui=dofile("tests/alpha/wow.lua")
local press=ui.press
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:gsub("\\","/"):match("^([%w/]+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
local data,scans={},0
local lifetime=12345
function GetPVPLifetimeStats() return lifetime,2 end
function GetCategoryNumAchievements(cat)
    if cat==153 then scans=scans+1 return #data end
    return 0
end
function GetStatistic(_,i)
    local t=data[i]
    return t[2],t[3],t[1]
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD",true,false)
advance(3)
local F,l,d=P.Phone,P.lobby,P:Dashboard()
F:Dock()
P.db.reduce=true
-- First open can happen before the APIs answer. Coalesce a burst of
-- invalidations, and discard queued reads when the report closes.
local statistic,hk=GetStatistic,GetPVPLifetimeStats
GetStatistic,GetPVPLifetimeStats=nil,nil
P:ShowLobby()
assert(l.views.board.right:IsVisible() and l.useLocal==nil and not l.native and not l.lifetime)
GetStatistic,GetPVPLifetimeStats=statistic,hk
data={{839,15},{840,10}}
local initial=scans
l:run("OnEvent","CRITERIA_UPDATE")
l:run("OnEvent","CRITERIA_UPDATE")
l:run("OnEvent","PLAYER_ENTERING_WORLD")
flush()
assert(scans==initial+1 and l.views.board.native:IsVisible() and l.lifetime==12345)
assert(l.views.board.left.games.text=="15" and l.views.board.left.wins.text=="10")
l:run("OnEvent","CRITERIA_UPDATE")
press(l.close)
flush()
advance(5)
assert(scans==initial+1 and d:Stats().n==0)
data={}
do
    -- Empty on open, no criteria event. The second and last retry sees
    -- the catalogue. No ticker survives a good reading.
    for _,fragment in ipairs({false,true}) do
        if fragment then data={{52,7}} else GetStatistic=nil end
        P:ShowLobby()
        assert(not l.native or not l.native.all.w)
        GetStatistic=statistic
        data={{52,7},{105,5},{839,7},{840,5}}
        local before=scans
        advance(11)
        assert(scans==before+1 and not l.startup)
        assert(l.views.board.left.games.text=="7" and l.views.board.left.wins.text=="5")
        press(l.close)
        data={}
    end
    P:ShowLobby()
    local atOpen=scans
    advance(2.1)
    assert(scans==atOpen+1 and not l.native)
    data={{839,7},{840,4}}
    advance(8)
    assert(scans==atOpen+2 and l.views.board.native:IsVisible() and l.views.board.left.games.text=="7")
    advance(90)
    assert(scans==atOpen+2 and not l.startup)
    press(l.close)
    P:ShowLobby()
    atOpen=scans
    advance(10)
    assert(scans==atOpen and not l.startup)
    press(l.close)
    data={}
    P:ShowLobby()
    atOpen=scans
    data={{839,5},{840,3}}
    advance(2.1)
    advance(8)
    assert(scans==atOpen+1 and not l.startup and l.native.all.n==5)
    press(l.close)
    data={}
    P:ShowLobby()
    atOpen=scans
    advance(11)
    advance(120)
    assert(scans==atOpen+2 and not l.startup)
    press(l.close)
    P:ShowLobby()
    atOpen=scans
    press(l.minimize)
    advance(10)
    assert(l.mini:IsVisible() and scans==atOpen and not l.startup)
    press(l.mini)
    atOpen=scans
    press(l.close)
    advance(10)
    assert(scans==atOpen and not l.startup)
    F.active=false
    P:DemoReport()
    advance(10)
    assert(l.fake and scans==atOpen and not l.startup)
    press(l.close)
    F.active=true
end
-- Reconstruct an existing ledger on a fresh login, without a session.
for _,row in ipairs({
    {code="DS",result=1,k=0,d=0,seconds=654},
    {code="AB",result=0,k=9,d=3,seconds=715},
    {code="WSG",result=1},
    {code="AB",result=1,k=2,d=1,seconds=845},
}) do assert(d:Add(row,true)) end
P.ledger=nil
d=P:Dashboard()
assert(d:Stats().n==4 and d:Stats(nil,true).n==0)
P:ShowLobby()
local board=l.views.board
local left,right=board.left,board.right
local function shot(name)
    if dumpPhone then dumpPhone("tablet-"..name,ui.frames,F) end
end
assert(right:IsVisible() and left.games.text=="4" and left.wins.text=="3" and left.losses.text=="1")
assert(right.scope.text:find("iPeel",1,true) and right.compare.source=="iPeel")
assert(l.tag.text:find("12,345 Lifetime HKs",1,true))
assert(l.tabs.board.glyph.file==P.media.."Stats\\Results.tga")
assert(l.tabs.board.tick:IsVisible() and not l.tabs.rank.tick:IsVisible())
local a,b,c,e=unpack(right.points)
assert(a.dot:IsVisible() and a.reading.text=="0" and a.y==310)
assert(b.dot:IsVisible() and b.reading.text=="9" and b.y>204 and b.y<e.y)
assert(not c.dot:IsVisible() and c.reading.text=="N/A" and c.outcome.text=="W")
assert(e.dot:IsVisible() and e.reading.text=="2" and e.y<a.y)
local function paths()
    local n=0
    for _,v in ipairs(ui.frames) do
        if v.kind=="Line" and v.parent==right and v:IsVisible() then n=n+1 end
    end
    return n
end
assert(paths()==1,"the chart must not connect across a gap")
shot("four")
assert(not l.activeView:GetScript("OnUpdate"))
P.db.reduce=false
P:DrawReport(true)
assert(l.activeView:GetScript("OnUpdate") and l.activeView:GetAlpha()<1)
advance(.08)
shot("motion-080")
advance(.25)
shot("motion-330")
advance(.85)
assert(not l.activeView:GetScript("OnUpdate") and l.activeView:GetAlpha()==1)
shot("motion-1180")
P:DrawReport(true)
advance(.07)
P.db.reduce=true
F:RefreshMotion()
advance(.03)
assert(not l.activeView:GetScript("OnUpdate") and l.activeView:GetAlpha()==1)
press(right.compare)
assert(l.history and l.page=="session" and l.views.session.rows[1]:IsVisible())
assert(l.views.session.symbol.file==P.media.."Stats\\Source.tga")
press(l.views.session.now)
assert(l.views.session.symbol.file==P.media.."Stats\\Session.tga")
press(l.views.session.history)
press(l.tabs.board)
press(left.rows.DS)
assert(l.tag.text:find("12,345 Lifetime HKs",1,true) and d:Stats("DS").hk==nil)
assert(a.dot:IsVisible() and a.x==281 and a.y==310 and not b:IsVisible() and paths()==0)
press(left.rows.WSG)
assert(not a.dot:IsVisible() and not a.reading:IsVisible())
press(left.all)
press(right.metrics[3])
assert(not b.dot:IsVisible() and paths()==0)
press(right.metrics[1])
assert(paths()==1)
local before=scans
advance(10)
assert(scans==before,"filters, chart selection and idle ticks must reuse the snapshot")

-- A delayed partial catalogue does not suppress history. Readable zeros
-- survive independently of hidden wins and inconsistent aggregates.
data={{55,8},{51,3},{52,7},{105,0,true},{64181,0},{839,2},{840,1}}
lifetime=0
fire("CRITERIA_UPDATE")
assert(l.tag.text:find("0 Lifetime HKs",1,true))
assert(scans==before+1 and l.native.coverage==1)
assert(l.native.known.n==8 and l.native.known.l==5 and not l.native.all.n)
assert(right:IsVisible() and right.scope.text:find("1/4 maps",1,true))
assert(right.summary.text:find("8 matches",1,true) and left.games.text=="4")
shot("partial")
press(right.compare)
assert(board.native:IsVisible() and left.games.text=="8" and left.scope.text:find("1/4 maps",1,true))
assert(left.rows.DS.tally.text=="0 KO" and left.rows.DS.rate.text=="N/A")
local reads=scans
press(left.localLog)
press(left.character)
assert(scans==reads,"a source toggle must reuse a valid catalogue")
press(left.rows.DS)
assert(left.games.text=="N/A" and left.summary.text:find("0 KO",1,true))
press(left.all)
data={{55,8},{51,3},{52,7},{53,0},{64179,2}}
lifetime=nil
fire("CRITERIA_UPDATE")
assert(not l.tag.text:find("Lifetime",1,true))
assert(l.native.all.n==17 and not l.native.all.w and left.games.text=="17" and left.losses.text=="N/A")
data[6],data[7]={839,17},{840,9}
fire("CRITERIA_UPDATE")
assert(left.games.text=="17" and left.wins.text=="9" and left.losses.text=="8")
press(left.localLog)
fire("CRITERIA_UPDATE")
assert(right:IsVisible() and left.games.text=="4" and right.summary.text:find("17 matches",1,true))
assert(d:Stats().n==4 and d:Stats(nil,true).n==0 and #d:Rows()==4)
press(l.close)
before=scans
fire("CRITERIA_UPDATE")
assert(scans==before and #ui.sends==0)
print("PASS tablet fresh history, sparse chart, valid zero, bounded startup, partial Forever counters and source isolation")
