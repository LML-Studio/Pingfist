-- Run the add-on in TOC order and drive only the fake frame API.
local ui, version = ...
local press, frames, sends, audio = ui.press, ui.frames, ui.sends, ui.audio

fire('PLAYER_LOGIN')
local function cmd(v)SlashCmdList.PINGFIST(v)end
assert(P.version==version and P.board and PINGFIST_MinimapButton:IsVisible())
assert(not P.board:IsShown())
UIParent:SetSize(1440,900)
local playerName="Scout"
function UnitName(unit) assert(unit=="player");return playerName,"FakeRealm" end
fire("PLAYER_ENTERING_WORLD")
local g=P.guide
assert(g:IsShown() and g.intro:IsShown() and g.suppress and #audio==0)
assert(g.head.text=="LET'S GO, Scout!" and g.sub.text:find("K.O.",1,true))

press(g.check); assert(not g.suppress)
press(g.close); assert(not g:IsShown() and PingfistWelcomeDB.remind==P.version)
g.pending=true
P:GuideCheck(); assert(g:IsShown() and not g.suppress and g.tour)
press(g.check); press(g.dismiss); P:GuideCheck()
assert(not g:IsShown() and not g.pending and not PingfistWelcomeDB.remind and PingfistWelcomeDB.tourSeen)
playerName="River"
cmd('news')
assert(g.head.text=="BACK FOR MORE, River?")
assert(g:IsShown() and not g.intro:IsShown() and not g.try:IsVisible())
press(g.close)
playerName="Wwwwwwwwwwww"
cmd('news');assert(g.head.text:find(playerName,1,true))
press(g.close)
playerName="Écho"
cmd('guide');assert(g.head.text=="LET'S GO, Écho!")
press(g.close)
playerName="Scout"
cmd('guide'); assert(g:IsShown() and g.tour)
press(g.try); assert(P.board:IsShown() and P:IsPreview() and #sends==0)
P:Close()
g.pending=true
combat=true;fire('PLAYER_REGEN_DISABLED');P:GuideCheck();assert(not g:IsShown())
combat=false;fire('PLAYER_REGEN_ENABLED');assert(g:IsShown() and not g.tour)
combat=true;fire('PLAYER_REGEN_DISABLED');assert(not g:IsShown() and g.pending)
combat=false;fire('PLAYER_REGEN_ENABLED');press(g.dismiss)
local show='0'
C_CVar={GetCVar=function(k) if k=='nameplateShowEnemies' then return show end end}
cmd('test AB')
assert(P.board.near.text=='Enable enemy plates')

show='1';fire('CVAR_UPDATE','nameplateShowEnemies')
assert(P.board.near.text=='Nearby' and P.board.score.text:find('PRACTICE'))
cmd('range');assert(#sends==0)
print('PASS welcome, version suppression, opt-in repeat, updates, safe Farm entry, interrupt, recovery and plate hint')
cmd('test AB')
assert(P:IsPreview() and P.chosen==5)

local inc=P.board.row[1]
assert(inc.action=='inc')
inc:run('OnEnter')
inc:run('OnMouseDown','LeftButton')
inc:run('OnMouseUp','LeftButton'); inc:run('OnLeave')
press(inc)
assert(P.picker:IsShown())
P.picker.input:SetText('12')
press(P.picker.allies[2])

local exact
for _,f in ipairs(frames) do if f.parent==P.picker and f.title and f.title.text=='CALL EXACT' then exact=f end end
press(exact)
assert(P.board.message.text=='Farm - 12 incoming, send 2!' and #sends==0)

advance(5.2)
assert(P:Budget()==2 and P.board.heat.number:GetText()=='x0')
cmd('ko')
assert(P.ko:IsShown() and not P.ko.mouse and audio[#audio]:match('KO%.ogg'))
local x,y=P.ko:GetCenter()
assert(x==720 and y==450)
advance(.14)
advance(.9)
assert(P.ko:IsShown())
advance(2.1) assert(not P.ko:IsShown() and not P.ko:GetScript('OnUpdate'))
P:Config() press(P.config.layout)
assert(not P.db.locked and P.ko.mouse and P.ko.wheel and not P.board.fold:IsShown())
advance(7) assert(P.ko:IsShown())

local function drag(f,dx,dy)
 f:run('OnDragStart','LeftButton')
 local cx,cy=GetCursorPosition()
 ui.cursor(cx+dx,cy+dy)
 advance(.016)
 f:run('OnDragStop')
 assert(f:GetScript('OnUpdate')==nil)
end
drag(P.ko,-216,135)
P.ko:run("OnMouseWheel",-1)
assert(P.db.ko.s==.95 and math.abs(P.db.ko.x+.15)<1e-6 and math.abs(P.db.ko.y-.15)<1e-6)
local k=P.db.ko.x
drag(P.board.grip,-840,-80)
assert(P.db.board.x<0 and P.db.ko.x==k)

local last=P.db.board.x
press(P.board.lock)
assert(not P.ko.mouse and not P.ko.wheel and not P.ko:IsShown())
press(P.board.fold)
assert(P.dock:IsShown() and P.dock.point[1]=='LEFT' and not P.board:IsShown())
cmd('ko') advance(.14)
assert(P.ko:IsShown() and P.ko.point[4]<0)
press(P.dock)
assert(not P.dock:IsShown() and P.board:IsShown() and P.db.board.x==last)
cmd('reset')
assert(P.db.ko.x==0 and P.db.ko.s==1 and P.db.board.x>0)
cmd('config')
press(P.config.durations[4])
assert(P.db.duration==4)
P.config:Hide()
cmd('ko') advance(3.4) assert(P.ko:IsShown()) advance(.61) assert(not P.ko:IsShown())
for _,code in ipairs({'WSG','AB','DS','AV'})do
 advance(5.2) cmd('test '..code)
 assert(P:CurrentMap()==code and P:IsPreview())
 if code=='AV' then
   P:Choose(21)
   for _,s in ipairs({.75,1.35})do
    P.db.board.s=s P:Reflow()
    assert(P.chosen==21 and P.board:IsVisible())
   end
   P.db.board.s=1 P:Reflow()
 end
 for i,b in ipairs(P.board.maps[code].points)do
   b:run('OnEnter'); b:run('OnLeave'); press(b)
   if code=='WSG' then press(b,'RightButton') end
 end
end
assert(#sends==0)
advance(6)
horde=true fire('PLAYER_ENTERING_WORLD')
cmd('test WSG')
local north=P.board.maps.WSG.points[2]
press(north)
assert(P.board.message.text:find('our tunnel'))

cmd('')
ticket=4 fire('UPDATE_BATTLEFIELD_STATUS')
assert(P.lobby:IsShown())

P.lobby:Hide() advance(1.1) assert(not P.lobby:IsShown())
ticket=nil fire('UPDATE_BATTLEFIELD_STATUS')
cmd('test AB')
inc:run('OnMouseDown','LeftButton')
C_PvP={GetActiveMatchState=function() return 3 end}
live=true fire('PLAYER_ENTERING_WORLD')
assert(not P:IsPreview())
inc:run('OnMouseUp','LeftButton'); inc:run('OnClick','LeftButton')
assert(not P.picker:IsShown() and #sends==0)
P.pressure={mode='split',plates=5,partialAlly=false,source='group',allies=3,checked=4,group=4}
P:Refresh()
assert(P.board.near.text:find("5 seen"))
P.pressure={mode='approx',range=40,plates=5,enemies=4,allies=2}
P:Refresh()
assert(P.board.near.text:find("~40 yd"))
P.pressure=nil;P:Refresh()

advance(5.1)
press(P.board.row[2])
assert(#sends==1,sends[1] or P.board.message.text)
cmd('unlock')
press(P.board.row[2]) assert(#sends==1)
cmd('lock')
cmd('test DS')
press(P.board.row[1]) assert(#sends==1)
press(P.board.row[1]) assert(#sends==1 and P:Budget()==0)
P:Close() P:Open() assert(P:Budget()==1)
cmd('reset')
wsg=true;fire('PLAYER_ENTERING_WORLD')
local t=P.board.maps.WSG.points[2]
local function marker()
  press(t)
  assert(P.board.message.text=='EFC seen? Click again.',P.board.message.text)
  assert(#sends==1)
end
advance(5.1)
marker()
P:Close() P:Open()
marker()
P:Collapse(true) P:Collapse(false)
marker()
P:SetLocked(false) P:SetLocked(true)
marker()
P:Config() P.config:Hide()
marker()
cmd('test AB') P:Close() P:Open()
marker()
press(t)
assert(#sends==2 and sends[2]=='INSTANCE_CHAT:EFC in our tunnel!',sends[2] or P.board.message.text)
print('Confirmed two NEW inputs required after hide/close, fold, edit, config and practice changes')
UIParent:SetSize(1024,600) P:Reflow()
for _,key in ipairs({'board','ko','config','lobby'}) do
 local f=P[key]
 local x,y=f:GetCenter()
 assert((x-f.width/2)*f:GetScale()>=0 and (x+f.width/2)*f:GetScale()<=1024 and (y-f.height/2)*f:GetScale()>=0 and (y+f.height/2)*f:GetScale()<=600)
end
print('UI OK: TOC, first login, Farm, preview, scale, lock, dock, 4s, map and side changes, suppressed layout sends, queue, small viewport')
