-- Offline geography tests. Synthetic destinations and public API facades.
dofile("tests/alpha/wow.lua")
assert(loadfile("iPeel/Language.lua"))("iPeel",P)
local function loadApp(name)
    assert(loadfile("iPeel/Apps/"..name..".lua"))("iPeel",P)
end
loadApp("Core")
loadApp("ExtrasRoutes")
loadApp("WorldMapData")
local S=P.Mobility
local function near(a,b)
    assert(a and math.abs(a-b)<.01,tostring(a).." differs from "..tostring(b))
end
local function verify(row,x,y,approx)
    local u,v,coarse,map,px,py=S.WorldPoint(row)
    near(u,x)
    near(v,y)
    assert(coarse==approx)
    if approx then
        local ox,oy=S.WorldPoint({map=map,x=px,y=py})
        near(ox,u)
        near(oy,v)
    else assert(not map and not px and not py) end
end
local function skip(row)
    assert(S.WorldPoint(row)==nil,"unexpected location")
end

-- Mainlands have separate origins. The island, capital and port must be
-- three distinct points, all north of the Darkshore ferry landing.
local seen,ranks={},{}
local lastRank=0
for _,p in ipairs(S.WorldPlaces) do
    assert(not seen[p.name] and p.x>0 and p.y>0 and p.x<1024 and p.y<1024)
    assert(lastRank<=p.rank and p.rank<=4)
    lastRank=p.rank
    seen[p.name]=p
    ranks[p.rank]=(ranks[p.rank] or 0)+1
    if p.kind=="continent" then
        skip({dest=p.name})
    else
        verify({dest=p.name},p.x,p.y,true)
        if p.kind=="city" or p.kind=="zone" then assert(p.areaID and p.areaID>0) end
    end
end
assert(ranks[1]==2 and ranks[2]==6 and ranks[3]>50 and ranks[4]>60)
assert(seen["Kalimdor"].x<seen["Eastern Kingdoms"].x)
assert(seen["Darnassus"].map==1457 and seen["Teldrassil"].map==1438)
assert(seen["Darnassus"].x<seen["Teldrassil"].x)
assert(seen["Darnassus"].y<seen["Rut'theran Village"].y)
assert(seen["Rut'theran Village"].y<seen.Auberdine.y)
assert(seen["Mount Hyjal"].map==2482 and seen["The Riverglades"].map==2548)
assert(seen["Shen'dralas"].map==2652 and seen["Tidegear Coast"].map==1426)
for name,p in pairs(S.Atlas) do
    -- Zephras is its own instance. There is no anchor on either mainland.
    if p.map==2521 then skip({dest=name,map=p.map,x=p.x,y=p.y})
    else
        local spot=assert(seen[name],name)
        verify({dest=name,map=p.map,x=p.x,y=p.y},spot.x,spot.y,false)
    end
end

-- Independent controls from the Forever UiMapAssignment north/west limits.
verify({dest="Darnassus"},186-(2938.3628+1880.0295)/50,503-(10238.316+9532.587)/50,true)
verify({dest="Teldrassil"},186-(3814.5833-1277.0833)/50,503-(11831.25+8437.5)/50,true)
verify({map=1429,x=1,y=1},693+1935.4166/25,291+10254.166/25,false)
verify({map=1457,x=.25,y=.75},79.0488,114.6393,false)
verify({dest="Stormwind City",map=1453,x=.67,y=.2},670.6483,620.0999,false)
verify({dest="sw",map=1429,x=.20,y=.46},659.35,651.17,false)
verify({dest="Darnassus",map=1438,x=.28,y=.54},90.4434,103.055,false)
verify({dest="The Barrens",map=1413,x=.70,y=.12},364.8166,470.93,false)
verify({dest="Ratchet",map=1413,x=.63,y=.37},336.4433,538.4925,false)
verify({dest="Rut’theran Village"},seen["Rut'theran Village"].x,seen["Rut'theran Village"].y,true)
verify({dest="Riverglades"},seen["The Riverglades"].x,seen["The Riverglades"].y,true)

for _,test in ipairs({
    {1453,"Trade District"},{1454,"Valley of Honor"},{1455,"The Great Forge"},
    {1456,"Elder Rise"},{1457,"Tradesmen's Terrace"},{1458,"Trade Quarter"},
}) do
    local x,y=S.WorldPoint({map=test[1],x=.46,y=.38})
    verify({map=test[1],dest=test[2],x=.46,y=.38},x,y,false)
    skip({map=test[1],dest=test[2]})
    skip({map=1413,dest=test[2],x=.46,y=.38})
end

-- Unknown, unsupported, ambiguous, incomplete or contradictory signals.
for _,row in ipairs({
    {},{dest=""},{dest="DM"},{dest="Stromwind"},{dest="Stormwind|r"},
    {dest="Trade District"},{dest="Azeroth"},{dest="Custom Stop",map=1453,x=.6,y=.4},
    {dest="Stormwind City",map=1457},{dest="Stormwind City",map=1429,x=.92,y=.25},
    {dest="Darnassus",map=1438,x=.88,y=.54},{dest="Ironforge",map=1457,x=.3,y=.5},
    {dest="Ratchet",map=1413,x=.1,y=.2},{dest="The Barrens",map=1413,x=0,y=0},
    {dest="Stormwind",x=.5,y=.5},{dest="Stormwind",map=1453,y=.5},
    {dest="Darnassus",map=1457,x=1.1,y=.5},{dest="Darnassus",map=1457,x=-.1,y=.5},
    {dest="Darnassus",map=1457,x=0/0,y=.5},{dest="Darnassus",map=1457,x=.3,y=math.huge},
    {map=1444,x=0,y=.5},{map=1457,x=.2,y=.2,state="open"},
}) do skip(row) end
for _,id in ipairs({0,1414,1415,1459,1460,1461,1463,1464,2521,2524,2665,999999,1457.1}) do
    skip({dest="Darnassus",map=id,x=.5,y=.5})
    skip({map=id,x=.5,y=.5})
end

-- The phone dictionary and the native client language can be different.
loadApp("WorldMapLocales")
-- Lua 5.1 on Windows can classify the last UTF-8 byte of Дарнас as a
-- control. A real listing must survive cleaning before any map lookup.
for _,name in ipairs({"Дарнас","達納蘇斯","다르나서스","泰达希尔","La Croisée","Baie-du-Butin"}) do
    assert(S.Clean("  "..name.."\t",60)==name)
end
assert(S.Clean("A\000B\001C\031D\127E|F\n\tG")=="A B C D E F G")
assert(S.Clean("Дарнас",11)=="Дарна" and S.Clean("達納蘇斯",8)=="達納")
skip({dest="Darnassus\000"})
skip({dest="Darnassus\127"})
skip({dest="D\208\176rnassus"}) -- Cyrillic small a embedded in the English name.
verify({dest="Hurlevent"},seen.Stormwind.x,seen.Stormwind.y,true)
verify({dest="Дарнас"},seen.Darnassus.x,seen.Darnassus.y,true)
verify({dest="達納蘇斯"},seen.Darnassus.x,seen.Darnassus.y,true)
verify({dest="Village de Rut’theran"},seen["Rut'theran Village"].x,seen["Rut'theran Village"].y,true)
for _,locale in ipairs(P.uiLanguages) do
    P.uiLocale=locale
    for _,p in ipairs(S.WorldPlaces) do
        if p.kind~="continent" then verify({dest=S.WorldL(p.name)},p.x,p.y,true) end
    end
end
P.uiLocale="enUS"
local checks=0
local blocked={}
function issecretvalue(value) return value==blocked end
function canaccessvalue(value) return value~="denied" end
function canaccesstable(t) return not t.private end
C_Map={
    GetMapInfo=function(id)
        checks=checks+1
        if id==1413 then return {name="Les Tarides"} end
        if id==1457 then return {name=blocked} end
        if id==1453 then error("unavailable") end
        if id==1438 or id==1439 then return {name="Ambiguous"} end
        return {private=true,name="Hidden"}
    end,
    GetAreaInfo=function(id)
        checks=checks+1
        if id==380 then return "La Croisée" end
    end,
}
verify({dest="Les Tarides",map=1413,x=.7,y=.12},364.8166,470.93,false)
local initial=checks
assert(initial>0 and initial<#S.WorldPlaces)
verify({dest="La Croisée"},seen.Crossroads.x,seen.Crossroads.y,true)
skip({dest="La Croisée",map=1457})
skip({dest="Ambiguous"})
skip({dest="Hidden"})
skip({dest="denied",map=1457,x=.2,y=.2})
skip({dest="Darnassus",map=blocked})
skip({dest="Darnassus",map=1457,x=blocked,y=.4})
skip({dest=blocked,map=1457,x=.2,y=.2})
skip({private=true,dest="Darnassus"})
skip(blocked)
assert(initial==checks,"native name lookup repeated")
print("World geography OK",#S.WorldPlaces,"labels",#P.uiLanguages,"locales",checks,"cached name probes")
