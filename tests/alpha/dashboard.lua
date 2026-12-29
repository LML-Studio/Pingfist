-- Run the real panel, event handlers and bindings in one simulated UI session.
-- These checks inspect frame state. They cannot certify native input or rendering.
local ui = ...
local press, frames = ui.press, ui.frames
local attempts = 0
local function forbidden() attempts = attempts + 1 end
AcceptBattlefieldPort, JoinBattlefield, LeaveBattlefield = forbidden, forbidden, forbidden
C_PvP = {JoinBattlefield=forbidden, LeaveBattlefield=forbidden, AcceptBattlefieldPort=forbidden}
C_ChatInfo = {SendChatMessage=forbidden, SendAddonMessage=forbidden}
PingfistWelcomeDB = {version=P.version}
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
local cmd, l, real = SlashCmdList.PINGFIST, P.lobby, P:Dashboard()
local function contains(text, part) return text:find(part,1,true) ~= nil end
local function visibleLabel(text)
    for _,frame in ipairs(frames) do
        if frame.kind=="FontString" and frame.text==text and frame:IsVisible() then return frame end
    end
end
local function expect(text) return assert(visibleLabel(text),"Missing visible label "..text) end
local function page(key)
    assert(l:IsVisible() and not l.mini:IsVisible() and l.page==key and l.views[key]:IsVisible(), key)
    for id,view in pairs(l.views) do
        assert(view:IsVisible()==(id==key), "Only the active report page should be visible")
    end
    for id,tab in pairs(l.tabs) do
        local active = id==key or (key=="log" and id=="session")
        assert(tab:IsVisible() and tab.skin.file==P.media..(active and "Tablet\\Focus" or "Tablet\\Tab")..".tga")
    end
    return l.views[key]
end
local function tab(key)
    press(l.tabs[key])
    return page(key)
end
local function hidden()
    assert(not l:IsVisible() and not l.mini:IsVisible())
end
local function noDemo()
    assert(not l.fake and not l.demoData and not l.ticker and l.data==real)
end

-- Manual history works before any queue, score or standing is readable.
hidden()
cmd("  StAtS  ")
local board = page("board")
local graph, points = board.right, board.right.points
-- The arc atlas has three independently rounded layers, four sectors each.
local slices=0
for _,t in ipairs(frames) do
    if t.file==P.media.."DashSlices.tga" and t.width>1 then
        assert(t.width==77 and t.height==77,"Arc edges must overlap inside the 152px ring")
        slices=slices+1
    end
end
assert(slices==12)
assert(l.data==real and l.lab:IsVisible() and not l.log:IsVisible() and not l.add:IsVisible())
expect("NO ACTIVE QUEUE")
expect("Finish a battleground to start tracking.")
for _,point in ipairs(points) do assert(not point:IsVisible()) end
for _,code in ipairs(P.order) do
    local b = board.left.rows[code]
    assert(b.rate.text=="N/A" and not b.win:IsVisible() and not b.loss:IsVisible())
end
local session = tab("session")
expect("No completed matches in this selection.")
local records = tab("best")
for _,b in pairs(records.cards) do assert(b.kd.text=="N/A" and b[1].text=="N/A") end
local rep = tab("rep")
expect("No readable standing")
expect("Need measured gains")
advance(1.2)
assert(not rep:GetScript("OnUpdate") and rep.alpha==1)
P.db.reduce = true
tab("board")
assert(not board:GetScript("OnUpdate"))
P.db.reduce = false

-- Report editing is independent from HUD/K.O. editing, including a reopen.
assert(P.db.reportLocked and P.db.locked and not P.board:IsShown())
assert(not l.resize:IsVisible() and not l.handle.mouse and not l.handle.wheel)
press(l.lock)
assert(not P.db.reportLocked and P.db.locked and not P.board:IsShown())
assert(l.handle.mouse and l.handle.wheel and l.resize.mouse and l.resize:IsVisible())
assert(l.lock.glyph.tc[1]==.5)
press(l.close)
cmd("stats")
assert(not P.db.reportLocked and l.handle.mouse and l.resize:IsVisible())
l.handle:run("OnDragStart","LeftButton")
ui.cursor(300,350)
advance(.016)
l.handle:run("OnDragStop")
l.handle:run("OnMouseWheel",2)
assert(P.db.lobby.x>0 and P.db.lobby.y>0 and l:GetScale()==1.1)
press(l.lock)
assert(P.db.reportLocked and P.db.locked and not l.handle.mouse and not l.handle.wheel)
assert(not l.resize.mouse and not l.resize:IsVisible() and l.lock.glyph.tc[1]==.25)
l.handle:run("OnMouseWheel",1)
l.resize:run("OnMouseDown","LeftButton")
assert(not l.resize:GetScript("OnUpdate"))
assert(P.db.lobby.s==1.1)
P:SetLocked(false)
assert(P.db.reportLocked and not l.handle.mouse and not l.resize:IsVisible())
press(l.lock)
assert(not P.db.locked and not P.db.reportLocked and l.handle.mouse)
P:SetLocked(true)
assert(not P.db.reportLocked and l.handle.mouse and l.resize:IsVisible())
P:Close()

-- A lower-right drag scales with the UI. It keeps the top left fixed and
-- cannot move the bottom or right edge off screen, even on a small display.
local function pinned()
    local x,y=l:GetCenter()
    return (x-l.width/2)*l:GetScale(),(y+l.height/2)*l:GetScale()
end
local function near(x,y) return math.abs(x-y)<.0001 end
local function checkBounds()
    local left,top=pinned()
    assert(left>=0 and top<=UIParent:GetHeight())
    assert(left+l.width*l:GetScale()<=UIParent:GetWidth() and top-l.height*l:GetScale()>=0)
end
local function resize(delta,finish)
    local left,top=pinned()
    local unit=UIParent:GetEffectiveScale()
    local x,y=(left+l.width*l:GetScale()-20)*unit,(top-l.height*l:GetScale()+20)*unit
    ui.cursor(x,y)
    l.resize:run("OnMouseDown","LeftButton")
    ui.cursor(x+delta*l.width*unit,y-delta*l.height*unit)
    advance(.016)
    local a,b=pinned()
    assert(near(a,left) and near(b,top))
    checkBounds()
    if finish then
        l.resize:run("OnMouseUp","LeftButton")
        assert(not l.resize:GetScript("OnUpdate"))
    end
end
UIParent:SetScale(.8)
resize(-.3,true)
assert(near(l:GetScale(),.8))
resize(-4,true)
assert(l:GetScale()==.5 and P.db.lobby.s==.5)
P:LoadDB()
assert(P.db.lobby.s==.5 and not P.db.reportLocked and P.db.locked)
resize(5,true)
assert(l:GetScale()>1 and l:GetScale()<1.35)
local savedScale=P.db.lobby.s
local savedX,savedY=pinned()
press(l.minimize)
press(l.mini)
local xRestored,yRestored=pinned()
assert(near(l:GetScale(),savedScale) and near(savedX,xRestored) and near(savedY,yRestored))
UIParent:SetScale(1)
UIParent:SetSize(2560,1440)
fire("DISPLAY_SIZE_CHANGED")
resize(5,true)
assert(l:GetScale()==1.35 and P.db.lobby.s==1.35)
l.handle:run("OnMouseWheel",-100)
assert(l:GetScale()==.5)
resize(.2,false)
press(l.lock)
assert(not l.resize:GetScript("OnUpdate"))
press(l.lock)
resize(.1,false)
press(l.close)
assert(not l.resize:GetScript("OnUpdate"))
cmd("stats")
assert(not P.db.reportLocked and l.resize:IsVisible())
l.resize:run("OnMouseDown","RightButton")
assert(not l.resize:GetScript("OnUpdate"))
l.handle:run("OnMouseWheel",100)
assert(l:GetScale()==1.35)
for _,size in ipairs({{1024,600},{1920,1080},{2560,1440},{3840,2160}}) do
    local w,h = unpack(size)
    UIParent:SetSize(w,h)
    fire("DISPLAY_SIZE_CHANGED")
    checkBounds()
    local maxVisible=l:GetScale()
    l.handle:run("OnMouseWheel",-1)
    assert(math.abs(l:GetScale()-maxVisible+.05)<.00001)
    l.handle:run("OnMouseWheel",100)
    local high=l:GetScale()
    l.handle:run("OnMouseWheel",-1)
    assert(math.abs(l:GetScale()-high+.05)<.00001)
    l.handle:run("OnMouseWheel",100)
end
resize(-.2,false)
UIParent:SetSize(1024,600)
fire("DISPLAY_SIZE_CHANGED")
advance(.016)
assert(not l.resize:GetScript("OnUpdate"))
checkBounds()
UIParent:SetSize(1920,1080)
fire("DISPLAY_SIZE_CHANGED")
cmd("reset")
assert(l:GetScale()==1 and P.db.lobby.x==0 and P.db.lobby.y==0)
assert(P.db.reportLocked and not l.resize:IsVisible() and not l.handle.wheel)
P:Close()
press(l.close)
hidden()

-- Real queue events never expose removal or practice-only controls.
local slots, paused, waits, averages = {}, {}, {50000,61000,0,3601000}, {65000,0,78000,3732000}
function GetBattlefieldStatus(i)
    return slots[i] or "none",P.mapNames[P.order[i]],nil,nil,paused[i]
end
function GetBattlefieldTimeWaited(i) return waits[i] end
function GetBattlefieldEstimatedWaitTime(i) return averages[i] end
local function update(...)
    slots = {...}
    fire("UPDATE_BATTLEFIELD_STATUS")
end
local q = "queued"
local getTicket=GetBattlefieldStatus
function GetBattlefieldStatus(i)
    if i==1 then return q,"Goulet des Chanteguerres" end
end
update(q)
assert(l.selected=="WSG")
function GetBattlefieldStatus(i)
    if i==1 then return q,"Unrecognized instance" end
end
update(q)
assert(not l.selected)
expect("Select a battleground")
GetBattlefieldStatus=getTicket
update("active")
cmd("stats")
hidden()
update()
for n=1,4 do
    slots[n] = q
    fire("UPDATE_BATTLEFIELD_STATUS")
    page("board")
    assert(l.count.text==n.."/4" and #P.queues==n and not l.add:IsVisible() and not l.log:IsVisible())
    for i,b in ipairs(l.tickets) do
        assert(b:IsVisible()==(i<=n) and not b.remove:IsVisible())
        if i<=n then
            local name=b[1].text..(n>1 and b.state:IsVisible() and " "..b.state.text or "")
            assert(name==P.mapNames[P.order[i]] and b.single:IsVisible()==(n==1))
            press(b)
            assert(l.slot==i and l.selected==P.order[i] and not l.filter)
        end
    end
end
local tickets = l.tickets
assert(tickets[1][2].text=="00:50" and tickets[1].avg.text=="01:05")
assert(tickets[2].avg.text=="N/A" and tickets[3][2].text=="00:00")
assert(tickets[4][2].text=="1:00:01" and tickets[4].avg.text=="1:02:12")
tickets[2]:run("OnEnter")
assert(GameTooltip:IsVisible() and contains(GameTooltip.text,"Arathi Basin") and contains(GameTooltip.text,"N/A"))
tickets[2]:run("OnLeave")
assert(not GameTooltip:IsVisible())

-- A tick only updates the clocks. A closed report stays idle until requested.
local paints, paint = 0, board.paint
board.paint = function(...) paints=paints+1 return paint(...) end
local frameCount = #frames
paused[2], waits[1], waits[3] = true,51000,nil
advance(1)
assert(tickets[2][2].text=="PAUSED" and tickets[2].avg.text=="N/A")
assert(tickets[1][2].text=="00:51" and tickets[3][2].text=="N/A" and paints==0)
press(l.action,"RightButton")
page("board")
press(l.action)
assert(l.mini:IsVisible() and not l:IsVisible() and contains(l.mini.title.text,"AV"))
waits[4] = 3602000
advance(1)
assert(contains(l.mini.title.text,"1:00:02") and paints==0 and #frames==frameCount)
update(nil,q,q,"confirm")
hidden()
cmd("stats demo")
cmd("stats")
hidden()
noDemo()
update(nil,q,q)
assert(l.mini:IsVisible() and not l:IsVisible() and contains(l.mini.title.text,"PAUSED"))
press(l.mini)
page("board")
assert(l.slot==2 and l.selected=="AB")
update(nil,"confirm","confirm")
hidden()
update(nil,q,"confirm")
hidden()
update(nil,q)
page("board")
assert(l.tickets[1].state.text=="PAUSED")
press(l.close)
local closedPaints = paints
paused[2],waits[2] = false,65000
advance(1)
fire("UPDATE_FACTION")
update(nil,"confirm")
update(nil,q)
hidden()
assert(paints==closedPaints and not board:GetScript("OnUpdate"))
board.paint = paint
cmd("stats")
assert(tickets[1][2].text=="01:05")
press(l.minimize)
update(nil,"confirm")
cmd("config")
press(P.config.switches.queue)
update(nil,q)
hidden()
assert(not P.db.queue)
press(expect("VIEW STATS"):GetParent())
page("board")
press(l.close)
cmd("config")
press(P.config.switches.queue)
P.config:Hide()
page("board")
press(l.minimize)
update(nil,"confirm")
update(nil,"active")
hidden()
cmd("stats demo")
hidden()
update()
noDemo()
print("PASS queue report, four waits, selection, pause, invitation recovery, visibility, settings and scale")

-- A missing card leaves a gap, while a measured zero keeps its marker.
local cards = {
    {code="AB",result=1,k=8,d=2,hk=20,honor=500,seconds=900,rep=400},
    {code="AB",result=0,k=0,d=2,hk=3,honor=0,seconds=300,rep=200},
    {code="AB",result=2},
    {code="AB",result=1,k=7,d=0,seconds=720},
    {code="AB",result=0,k=3,d=1,seconds=600},
    {code="DS",result=0},
    {code="DS",result=1,k=4,d=0},
}
for _,row in ipairs(cards) do real:Add(row) end
local standing = 41400
C_Reputation = {GetFactionDataByID=function(id)
    if id~=509 then return end
    return {name="The League of Arathor",factionID=id,reaction=standing==42000 and 8 or 7,
            currentStanding=standing,currentReactionThreshold=21000,nextReactionThreshold=42000}
end}
cmd("stats")
press(board.left.rows.AB)
assert(l.filter=="AB" and board.left.rows.AB.rate.text=="40.0%")
expect("Last 5   /   4 measured")
expect("Average  4.5 K.O.")
assert(points[2].dot:IsVisible() and points[2].y>points[1].y)
assert(points[3]:IsVisible() and not points[3].dot:IsVisible() and points[3].outcome.text=="L")
assert(not points[6]:IsVisible() and l.pick==5)
local function segments(expected)
    local n = 0
    for _,line in ipairs(frames) do
        if line.kind=="Line" and line.parent==graph and line:IsVisible() then
            n = n+1
            local i = assert(expected[n],"Unexpected line across a missing value")
            assert(line.startPoint[3]==points[i].x and line.startPoint[4]==-points[i].y)
            assert(line.endPoint[3]==points[i+1].x and line.endPoint[4]==-points[i+1].y)
        end
    end
    assert(n==#expected)
end
segments({1,4})
press(points[3])
assert(points[3].cursor:IsVisible() and not points[3].halo:IsVisible())
expect("N/A K.O.    N/A")
points[4]:run("OnEnter")
expect("7 K.O.    12 min")
points[4]:run("OnLeave")
expect("AB   /   Loss")
for i,average in ipairs({"4.5 K.O.","1.2 Deaths","250.0 Honor","300.0 Rep"}) do
    press(graph.metrics[i])
    advance(1.2)
    assert(l.metric==i and l.pick==3)
    expect("Average  "..average)
    segments(i<=2 and {1,4} or {1})
end
press(board.left.rows.DS)
expect("No readings for this metric yet.")
segments({})
press(board.left.rows.AB)
press(board.foot.detail)
page("rep")

-- The three scenarios, target mix and standing must refer to the same map.
assert(l.rep=="AB" and l.goal==50)
expect("600 points left")
expect("1 W   /   1 L")
expect("2 matches")
expect("WINS ONLY")
expect("OBSERVED PACE")
expect("LOSSES ONLY")
press(rep.less)
assert(l.goal==49)
press(rep.more)
assert(l.goal==50)
local slider = rep.slider
slider:run("OnMouseWheel",-100)
assert(l.goal==0)
expect("3 matches")
-- Inject the track origin, since the fixture has no native layout engine.
function slider:GetLeft() return 80 end
UIParent:SetScale(.8)
ui.cursor(210*slider:GetEffectiveScale(),0)
slider:run("OnMouseDown","LeftButton")
assert(l.goal==50)
ui.cursor(500,0)
advance(.016)
slider:run("OnMouseUp","LeftButton")
assert(l.goal==100 and not slider:GetScript("OnUpdate"))
slider:run("OnMouseDown","LeftButton")
IsMouseButtonDown=function() return false end
ui.cursor(0,0)
advance(.016)
assert(l.goal==100 and not slider:GetScript("OnUpdate"))
IsMouseButtonDown=nil
UIParent:SetScale(1)
expect("2 W   /   0 L")
press(rep.maps.WSG)
assert(l.rep=="WSG" and l.filter=="AB")
expect("Need measured gains")
press(rep.maps.AB)
standing = 42000
fire("UPDATE_FACTION")
expect("EXALTED!")
assert(not rep.more:IsVisible() and not slider:IsVisible() and not visibleLabel("WINS ONLY"))
standing = 41400
fire("UPDATE_FACTION")
assert(rep.more:IsVisible() and slider:IsVisible())
tab("best")
local ab = records.cards.AB
assert(ab.kd.text=="4.00" and ab[1].text=="8" and ab[2].text=="7 KO" and ab[5].text=="500")
assert(records.cards.DS.kd.text=="N/A" and records.cards.DS[3].text=="Deathless")
tab("session")
assert(l.filter=="AB" and session.rows[3][2].text=="Loss" and session.rows[3][3].text=="N/A")
assert(session.rows[2][5].text=="Deathless" and session.rows[4][7].text=="0")
press(session.filters[0])
assert(not l.filter and session.rows[1][1].text=="Darkspear Islands")
press(session.next)
assert(session.rows[6][3].text=="8" and not session.next:IsVisible())
press(session.back)
assert(l.scroll==0)
local tableArea = session.rows[1]:GetParent()
tableArea:run("OnMouseWheel",-1)
assert(l.scroll==1)
press(session.filters[3])
assert(l.filter=="DS" and l.scroll==0 and not session.rows[3]:IsVisible())
tab("board")
assert(l.filter=="DS")
press(board.left.all)
assert(not l.filter)
print("PASS report history, graph gaps, measured zeroes, records, filters, paging, projections and Exalted")

-- Compare every saved and in-session value before and after the sandbox.
local function snapshot(v)
    if type(v)~="table" then return v end
    local out = {}
    for k,x in pairs(v) do out[k]=snapshot(x) end
    return out
end
local function same(a,b)
    if type(a)~="table" then return a==b end
    if type(b)~="table" then return false end
    for k,x in pairs(a) do if not same(x,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil then return false end end
    return true
end
local saved, current = snapshot(PingfistDB), snapshot(real.session)
press(l.lab)
page("board")
local demo, timer = l.demoData, l.ticker
assert(demo==l.data and demo~=real and #l.fake==1 and l.selected=="AV" and #P.queues==0)
assert(l.log:IsVisible() and not l.lab:IsVisible() and tickets[1].avg.text=="08:11")
expect("ALLIANCE   /   DEMO")
expect("Last 12   /   12 measured")
expect("+1.4  vs previous 12")
assert(demo:Stats().n==154 and demo:Stats(nil,true).k==52)
assert(board:GetScript("OnUpdate") and points[12].dot.alpha==0 and points[12].halo.alpha==0)
advance(.8)
assert(points[12].dot.alpha==1 and points[12].halo.alpha==1)
advance(.4)
assert(not board:GetScript("OnUpdate"))
local function add(id)
    press(l.add)
    press(l.picker[id])
    assert(not l.picker:IsVisible())
end
add(1)
add(1)
assert(#l.fake==2 and tickets[2].avg.text=="04:12")
add(2)
assert(#l.fake==3 and tickets[3].avg.text=="03:22")
add(5)
assert(#l.fake==4 and not l.add:IsVisible() and tickets[4].avg.text=="N/A")
press(points[5])
press(graph.metrics[3])
press(tickets[4])
assert(l.selected=="DS" and l.pick==5 and l.metric==3 and not l.filter)
press(board.foot.detail)
assert(l.rep=="DS")
press(rep.maps.WSG)
slider:run("OnMouseWheel",100)
expect("14 matches")
press(tickets[2])
assert(l.goal==100 and l.selected=="WSG" and l.rep=="WSG")
press(tickets[1].remove)
assert(l.selected=="WSG" and #l.fake==3)
press(l.action)
assert(not l:IsVisible() and l.mini:IsVisible() and #l.fake==2 and l.selected=="AB")
assert(l.fake[1].code=="AB" and l.fake[2].code=="DS")
advance(2)
assert(contains(l.mini.title.text,"DEMO") and contains(l.mini.title.text,"00:02"))
press(l.mini)
page("rep")
assert(l.goal==100 and l.rep=="WSG")
press(l.log)
local log = page("log")
local fields = log.fields
assert(log.map.title.text=="Arathi Basin" and log.result.title.text=="Win")
fields[1]:SetFocus()
for i,box in ipairs(fields) do
    assert(box.focused)
    box:run("OnTabPressed")
    assert(fields[i%6+1].highlighted)
end
fields[1]:run("OnEscapePressed")
assert(not fields[1].focused)
press(log.map)
press(log.result)
assert(log.map.title.text=="Darkspear Islands" and log.result.title.text=="Draw")
fields[1]:SetText("91")
press(l.minimize)
press(l.mini)
page("log")
assert(fields[1].text=="91" and log.result.title.text=="Draw" and log.map.title.text=="Darkspear Islands")
advance(3)
press(tickets[2])
assert(fields[1].text=="91" and log.result.title.text=="Draw")
press(log.cancel)
page("session")
assert(demo:Stats().n==154)
press(session.filters[1])
press(l.log)
assert(log.map.title.text=="Warsong Gulch" and fields[1].text=="15")
for i,invalid in ipairs({"","-1","2.5","100000","42001","0"}) do
    local old = fields[i].text
    fields[i]:SetText(invalid)
    press(log.add)
    page("log")
    assert(log.error.text~="" and demo:Stats().n==154)
    fields[i]:SetText(old)
end
for i,value in ipairs({"40","0","48","1234","42000","61"}) do fields[i]:SetText(value) end
press(log.add)
page("session")
assert(not l.filter and contains(l.change,"deathless") and demo:Stats(nil,true).n==7)
for j,text in ipairs({"Warsong Gulch","Win","40","0","Deathless","48","1,234","+4,440","1h 01m"}) do
    assert(session.rows[1][j].text==text)
end
tab("best")
assert(records.cards.WSG[2].text=="40 KO" and records.cards.WSG[5].text=="1,234")
tab("rep")
expect("EXALTED!")
tab("session")
press(session.reset)
expect("Reset all BGs?")
advance(5)
flush()
assert(session.reset.title.text=="New session" and demo:Stats(nil,true).n==7)
press(session.reset)
tab("board")
tab("session")
press(session.reset)
assert(demo:Stats(nil,true).n==7)
press(session.reset)
assert(demo:Stats(nil,true).n==0 and demo:Stats().n==155 and demo:Rep("WSG").remaining==0)
expect("No completed matches in this selection.")
press(l.close)
hidden()
noDemo()
assert(timer.off)
log.add:run("OnClick","LeftButton")
assert(demo:Stats().n==155 and same(saved,PingfistDB) and same(current,real.session))

-- A fresh demo gets a new profile. No queue may be joined, accepted or declined.
horde = true
fire("PLAYER_ENTERING_WORLD")
cmd("stats demo")
expect("HORDE   /   DEMO")
assert(l.data~=demo and l.data:Stats(nil,true).k==58 and l.data:Rep("AV").name=="Frostwolf Clan")
press(l.action)
hidden()
noDemo()
cmd("stats demo")
l.action:run("OnMouseDown","LeftButton")
update(q)
l.action:run("OnMouseUp","LeftButton")
l.action:run("OnClick","LeftButton")
page("board")
noDemo()
press(l.lab)
press(l.minimize)
update("confirm",q)
hidden()
noDemo()
update(q)
assert(l.mini:IsVisible() and not l:IsVisible())
press(l.mini)
page("board")
assert(l.selected=="WSG" and #P.queues==1)
press(l.lab)
timer = l.ticker
press(l.minimize)
update()
hidden()
noDemo()
assert(timer.off,"Ending a real wait must also stop a hidden practice clock")
cmd("stats")
page("board")
assert(l.lab:IsVisible() and real:Stats(nil,true).n==#cards)
update(q,q)
press(l.lab)
press(l.log)
update("confirm",q)
hidden()
noDemo()
update(nil,q)
page("board")
assert(l.selected=="AB" and not l.log:IsVisible())
update()
hidden()
assert(same(saved,PingfistDB) and same(current,real.session))
assert(attempts==0 and #ui.sends==0 and P:Budget()==2)
print("PASS demo queues, two profiles, mock invites, result entry, session reset, cleanup and isolation")
