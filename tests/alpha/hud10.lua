-- Position detection only consumes unambiguous, readable game subzone names.
local ui=...
local press=ui.press
local zone,mini="The Stables"
function GetSubZoneText() return zone end
function GetMinimapZoneText() return mini end
local hidden={}
function issecretvalue(s) return rawequal(s,hidden) end
C_PvP={GetActiveMatchState=function() return 3 end}
C_AreaPoiInfo={GetAreaPOIForMap=function()return {38,28,18,33,23} end,
    GetAreaPOIInfo=function(_,id) return {textureIndex=id} end}
fire("PLAYER_LOGIN")
local h=P.board
for _,code in ipairs(P.order) do
    P:Preview(code)
    assert(not h.lock:IsShown() and not h.gear and not h.close)
    assert(not h.notice:IsShown() and h.target:IsShown())
    assert(h.heat.number.text=="x0" and h.heat.point[4]>250)
    assert(h.segments[1].width>=24 and h.segments[1].height>=14)
    assert(h.near.text=="Nearby" and not h.near.text:find("PRACTICE"))
    assert(h.maps[code].point[5]-h.maps[code].height>=-h.height)
    assert(h.row[1].point[5]-h.row[1].height>h.maps[code].point[5])
    h.row[1]:run("OnEnter")
    assert(not h.notice:IsVisible() and GameTooltip:IsShown())
    h.row[1]:run("OnLeave")
    assert(not h.notice:IsVisible())
end
-- The same Warsong point can have two keyboard destinations. The visible
-- tooltip must identify the selected carrier without changing the call itself.
P:Preview("WSG")
local spot=h.maps.WSG.points[P.chosen]
spot:run("OnEnter")
local both=GameTooltip.text
assert(both==spot.intent(spot) and not both:find("\n> ",1,true))
spot:run("OnLeave")
local function focused(key,active,other)
    Pingfist_FieldKey("FOCUS")
    assert(h.hover==spot and h.hoverKey==key and not h.notice:IsVisible())
    assert(GameTooltip:IsVisible() and GameTooltip:IsOwned(spot))
    assert(GameTooltip.text:find("\n> "..P.L(active),1,true))
    assert(GameTooltip.text:find("\n"..P.L(other),1,true))
    assert(spot.intent(spot)==both)
end
focused("LeftButton","Left · EFC","Right · Our FC")
focused("RightButton","Right · Our FC","Left · EFC")
P:Refresh()
assert(GameTooltip.text:find("\n> "..P.L("Right · Our FC"),1,true))
assert(P:Budget()==2 and #ui.sends==0)
Pingfist_FieldKey("USE")
assert(P:LastSighting("ffc") and not P:LastSighting("efc"))
spot:run("OnEnter")
assert(GameTooltip.text==both)
spot:run("OnMouseDown","LeftButton")
assert(GameTooltip.text:find("\n> "..P.L("Left · EFC"),1,true))
spot:run("OnMouseUp","LeftButton")
assert(GameTooltip.text==both)
spot:run("OnClick","LeftButton")
assert(P:LastSighting("efc") and P:Budget()==0 and #ui.sends==0)
spot:run("OnLeave")
P:Preview("AB")
assert(P.chosen==5 and h.origin.text=="Selected")
live=true
fire("PLAYER_ENTERING_WORLD")
local function check(site,which)
    assert(h.place.text==P.nodes.AB[site].name:upper(),h.place.text)
    assert(h.origin.text==which,h.origin.text)
    for i=1,3 do assert(h.row[i].index==site and h.row[i]:IsVisible()) end
end
local function move(a,b)
    zone,mini=a,b
    fire("ZONE_CHANGED")
end
check(1,"Local")
press(h.row[1])
assert(P.picker.selected==1)
move("Blacksmith")
check(3,"Local")
assert(not P.picker:IsShown())
local help=h.row[2]
help:run("OnMouseDown","LeftButton")
move("Gold Mine")
help:run("OnMouseUp","LeftButton")
help:run("OnClick","LeftButton")
check(4,"Local")
assert(#ui.sends==0)
move("Gold Mine","Stables")
check(4,"Last")
move(hidden)
check(4,"Last")
move("The Stables")
for _,a in ipairs({"Road","Gold Mine"}) do
    press(h.row[1])
    assert(P.picker:IsVisible())
    move(a,"Gold Mine"==a and "Stables" or nil)
    assert(not P.picker:IsShown())
    check(1,"Last")
    move("The Stables")
end
press(h.row[1])
zone="Road"
press(P.picker.bands[1])
assert(not P.picker:IsShown())
check(1,"Last")
move("The Stables")
help:run("OnMouseDown","LeftButton")
zone="Blacksmith"
help:run("OnMouseUp","LeftButton")
help:run("OnClick","LeftButton")
check(3,"Local")
help:run("OnMouseDown","LeftButton")
move("The Stables")
help:run("OnMouseDown","RightButton")
help:run("OnMouseUp","RightButton")
help:run("OnClick","RightButton")
help:run("OnMouseUp","LeftButton")
help:run("OnClick","LeftButton")
assert(#ui.sends==0)
for _,notify in ipairs({true,false}) do
    move("Stables")
    h.target:run("OnMouseDown","LeftButton")
    zone="Blacksmith"
    if notify then fire("ZONE_CHANGED") end
    h.target:run("OnMouseUp","LeftButton")
    h.target:run("OnClick","LeftButton")
    check(3,"Local")
    assert(not P.pinSite)
end
move(nil,"Écuries")
check(1,"Local")
press(h.maps.AB.points[5])
move("Lumber Mill")
P:Close()
P:Open()
check(5,"Selected")
press(h.row[2])
assert(ui.sends[1]=="INSTANCE_CHAT:HELP Farm! Reinforce now!")
press(h.target)
check(2,"Local")
press(h.row[3])
assert(ui.sends[2]=="INSTANCE_CHAT:Lumber Mill clear.")
move("Road")
check(2,"Last")
press(h.row[3])
assert(h.notice:IsVisible())
advance(5.1)
assert(not h.notice:IsVisible() and #ui.sends==2)
P:Config()
local c=P.config
press(c.layout)
assert(not P.db.locked and h.lock:IsVisible() and not h.heat:IsVisible())
press(h.lock)
assert(P.db.locked and not h.lock:IsShown() and h.heat:IsVisible())
P:Config()
press(c.fold) assert(P.dock:IsShown())
press(c.fold) assert(h:IsShown())
press(c.visibility) assert(not h:IsShown() and not P.dock:IsShown())
press(c.visibility) assert(h:IsShown())
press(c.switches.hudEnabled)
assert(not h:IsShown() and not P.db.hudEnabled)
press(c.layout)
assert(P.db.locked and c:IsVisible())
P:Open(true)
assert(not h:IsShown())
press(c.switches.hudEnabled)
assert(h:IsShown())
press(c.switches.alerts) assert(not P.db.alerts)
press(c.switches.alerts) assert(P.db.alerts)
assert(#ui.sends==2)
print("PASS compact HUD, subzone and pinned target, interrupted gestures, configuration and recovery")
