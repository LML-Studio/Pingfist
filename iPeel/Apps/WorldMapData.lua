-- Projected UiMapAssignment bounds, Forever 1.60.1.71619, with a shared
-- 25 yards per atlas unit and independent mainland origins. These are
-- coordinates on iPeel's original 1024-unit sheet.
local _, P = ...
local S=P.Mobility
local bounds={
    -- [UiMapID] = { left, top, width, height, AreaTable ID }
    [1411]={264.5,430.6667,211.5,141,14}, -- Durotar
    [1412]={86.8333,492.3334,246.1667,164.0833,215}, -- Mulgore
    [1413]={81.0833,438.5,405.3333,270.25,17}, -- The Barrens
    [1416]={661.6667,231,112,74.6667,36}, -- Alterac Mountains
    [1417]={727.6667,296.3333,144,96,45}, -- Arathi Highlands
    [1418]={776.1667,526.5833,99.5,66.3333,3}, -- Badlands
    [1419]={742.6667,713.6666,134,89.3334,4}, -- Blasted Lands
    [1420]={571.6667,137.5,180.75,120.5,85}, -- Tirisfal Glades
    [1421]={555,224.3333,168,112,130}, -- Silverpine Forest
    [1422]={676.3333,156.3333,172,114.6667,28}, -- Western Plaguelands
    [1423]={783.25,143.3333,172.0834,114.6667,139}, -- Eastern Plaguelands
    [1424]={650.3333,275,128,85.3333,267}, -- Hillsbrad Foothills
    [1425]={756,232.3333,154,102.6667,47}, -- The Hinterlands
    [1426]={620.9167,446.0833,197,131.3333,1}, -- Dun Morogh
    [1427]={705.9167,535,89.25,59.5,51}, -- Searing Gorge
    [1428]={703.6667,572.25,117.1667,78.0833,46}, -- Burning Steppes
    [1429]={631.5833,608.5833,138.8333,92.5833,12}, -- Elwynn Forest
    [1430]={726.3333,685.6666,100,66.6667,41}, -- Deadwind Pass
    [1431]={659.6667,679.6666,108,72,10}, -- Duskwood
    [1432]={772.75,470.5,110.3333,73.5833,38}, -- Loch Modan
    [1433]={760.25,634,86.8334,57.9166,44}, -- Redridge Mountains
    [1434]={604.1667,737.75,255.25,170.1666,33}, -- Stranglethorn Vale
    [1435]={781.9167,675.8333,91.75,61.1667,8}, -- Swamp of Sorrows
    [1436]={572.3333,667,140,93.3333,40}, -- Westfall
    [1437]={708.5833,376.9167,165.4167,110.25,11}, -- Wetlands
    [1438]={33.4167,29.75,203.6667,135.75,141}, -- Teldrassil
    [1439]={68.3333,169.6667,262,174.6667,148}, -- Darkshore
    [1440]={118,316.0833,230.6667,153.75,331}, -- Ashenvale
    [1441]={203.3333,661.6667,176,117.3333,400}, -- Thousand Needles
    [1442]={56.1667,386.3333,195.3333,130.25,406}, -- Stonetalon Mountains
    [1443]={16.6667,484.9167,179.8333,119.9167,405}, -- Desolace
    [1444]={-31.6667,597.6667,278,185.3333,357}, -- Feralas
    [1445]={225,584.3333,210,140,15}, -- Dustwallow Marsh
    [1446]={194.75,738,276,184,440}, -- Tanaris
    [1447]={317.0833,289.3333,202.8333,135.25,16}, -- Azshara
    [1448]={120.3333,217.6667,230,153.3333,361}, -- Felwood
    [1449]={164.6667,741.6667,148,98.6667,490}, -- Un'Goro Crater
    [1450]={241.25,163.3334,92.3333,61.5833,493}, -- Moonglade
    [1451]={84.5,741.3334,139.3334,92.9166,1377}, -- Silithus
    [1452]={198.6667,161.6667,284,189.3333,618}, -- Winterspring
    [1453]={624.0832,610.8332,69.5002,46.3336,1519}, -- Stormwind City
    [1454]={333.224,412.0449,56.1042,37.4167,1637}, -- Orgrimmar
    [1455]={721.5437,473.7696,31.625,21.1042,1537}, -- Ironforge
    [1456]={165.3333,537,41.75,27.8333,1638}, -- Thunder Bluff
    [1457]={68.4655,93.4674,42.3333,28.2292,1657}, -- Darnassus
    [1458]={658.0723,215.8822,38.375,25.6042,1497}, -- Undercity
    [2482]={222.9166,250.8334,138.9167,92.5833,616}, -- Mount Hyjal
    [2548]={768.6666,549.6666,194,129.3334,16591}, -- Riverglades
    [2652]={105,579,82,54.6666,16651}, -- Shen'dralas
}

local extra={
    ["Moonglade"]={map=1450,x=0.5,y=0.5,kind="zone"},
    ["Tidegear Coast"]={map=1426,x=0.1903,y=0.1519,kind="town"},
}

-- The shared Taxi atlas supplies the actual town and entrance coordinates.
-- These AreaTable IDs are matched by area and parent region for this client.
local subareas={
    ["Aerie Peak"]=348,["Astranaar"]=415,["Auberdine"]=442,["Blackfathom Deeps"]=2797,
    ["Blackmaw Hold"]=1216,["Blackrock Mountain"]=254,["Bloodvenom Post"]=1997,["Booty Bay"]=35,
    ["Brackenwall Village"]=496,["Camp Mojache"]=1099,["Camp Taurajo"]=378,
    ["Cenarion Hold"]=3425,["Chillwind Camp"]=3197,["Crossroads"]=380,["Darkshire"]=42,
    ["Dire Maul"]=2577,["Everlook"]=2255,["Excavation Site: Wetlands"]=17732,
    ["Farholde Keep"]=16724,["Feathermoon Stronghold"]=1116,["Flame Crest"]=251,
    ["Freewind Post"]=484,["Gadgetzan"]=976,["Gnomeregan"]=133,["Grom'gol"]=117,
    ["Hammerfall"]=321,["Kargath"]=340,["Krol'dok Stronghold"]=17780,["Lakeshire"]=69,
    ["Light's Hope Chapel"]=2268,["Marshal's Refuge"]=541,["Menethil Harbor"]=150,
    ["Morgan's Vigil"]=2418,["Nethergarde Keep"]=1438,["Nighthaven"]=2361,["Nijel's Point"]=608,
    ["Powderfuse Port"]=16727,["Ratchet"]=392,["Razorfen Downs"]=1316,["Razorfen Kraul"]=1717,
    ["Refuge Pointe"]=320,["Revantusk Village"]=3317,["Rog'mar"]=16743,
    ["Ruins of Lordaeron"]=153,["Rut'theran Village"]=702,["Sentinel Hill"]=108,
    ["Shadowfang Keep"]=236,["Shadowprey Village"]=2408,["Southshore"]=271,
    ["Splintertree Post"]=431,["Stonard"]=75,["Stonetalon Peak"]=467,["Stratholme"]=2279,
    ["Summit of Eternity"]=16849,["Sun Rock Retreat"]=460,["Tainted Foothills"]=16853,
    ["Talonbranch Glade"]=1998,["Talrendis Point"]=3137,["Tarren Mill"]=272,["Thalanaar"]=489,
    ["The Sepulcher"]=228,["The Shaper's Terrace"]=16985,["Thelsamar"]=144,["Theramore"]=513,
    ["Thorium Point"]=1446,["Uldaman"]=1517,["Valormok"]=1237,["Zoram'gar Outpost"]=2897,
    ["Zul'Farrak"]=978,["Zul'Gurub"]=19,
}

-- District names in AreaTable and WMOAreaTable can recur across the world.
-- Only the corresponding city ID plus a live position qualifies a district.
local districts={
    [1453]={"Cathedral of Light","Cathedral Square","Champion's Hall","Command Center",
            "Cut-Throat Alley","Dwarven District","Mage Quarter","Old Town","Petitioner's Chamber",
            "Royal Gallery","Royal Library","SI:7","Stormwind Harbor","Stormwind Keep","The Canals",
            "The Park","The Slaughtered Lamb","Trade District","Valley of Heroes","War Room",
            "Wizard's Sanctum"},
    [1454]={"Cleft of Shadow","Gates of Orgrimmar","Grommash Hold","Hall of Legends",
            "Hall of the Brave","Miwana's Longhouse","The Drag","The Ring of Valor",
            "Valley of Honor","Valley of Spirits","Valley of Strength","Valley of Wisdom"},
    [1455]={"Cask 'n' Anvil","Hall of Arms","Hall of Explorers","Hall of Mysteries",
            "The Forlorn Cavern","The Great Forge","The High Seat","The Library",
            "The Military Ward","The Mystic Ward","The Stonefire Tavern","Tinker Town",
            "Vault of Ironforge"},
    [1456]={"Elder Rise","Spirit Rise","Hunter Rise","The Pools of Vision"},
    [1457]={"Cenarion Enclave","Craftsmen's Terrace","Temple of the Moon","The Temple Gardens",
            "Tradesmen's Terrace","Warrior's Terrace"},
    [1458]={"Canals","Magic Quarter","Rogues' Quarter","Royal Quarter","Ruins of Lordaeron",
            "Sewers","The Apothecarium","Trade Quarter","War Quarter"},
}
local suburbs={[1453]=1429,[1454]=1411,[1455]=1426,[1456]=1412,[1457]=1438,[1458]=1420}

local function key(name)
    return (strlower or string.lower)((name:gsub("’","'")))
end
local function cleanName(value)
    -- Locale-dependent character classes can match UTF-8 continuation bytes.
    if type(value)~="string" or #value>96 or value:find("[%z\001-\031\127|]") then return end
    return value:match("^ *(.-) *$")
end
for map,names in pairs(districts) do
    local lookup={}
    for _,name in ipairs(names) do lookup[key(name)]=true end
    districts[map]=lookup
end

local function project(map,x,y)
    local b=bounds[map]
    if not b or not x or not y or x<0 or x>1 or y<0 or y>1 or x==0 and y==0 then return end
    local u,v=b[1]+b[3]*x,b[2]+b[4]*y
    if u>=0 and u<=1024 and v>=0 and v<=1024 then return u,v end
end

-- Display anchors for the two landmasses are never available as Taxi stops.
local places={
    {name="Kalimdor",kind="continent",map=1414,rank=1,x=235,y=475},
    {name="Eastern Kingdoms",kind="continent",map=1415,rank=1,x=786,y=475},
}
local byName={}
local function register(name,a)
    local x,y=project(a.map,a.x,a.y)
    if not x then return end
    local area=subareas[name]
    if a.kind=="zone" or a.kind=="city" then area=bounds[a.map][5] end
    local rank=a.kind=="city" and 2 or (a.kind=="town" or name=="Teldrassil") and 3 or 4
    places[#places+1]={name=name,x=x,y=y,rank=rank,kind=a.kind,map=a.map,areaID=area}
    byName[key(name)]=a
end
for name,a in pairs(S.Atlas) do register(name,a) end
for name,a in pairs(extra) do register(name,a) end
table.sort(places,function(a,b)
    if a.rank~=b.rank then return a.rank<b.rank end
    if a.rank==3 and a.kind~=b.kind then return a.kind=="zone" end
    return a.name<b.name
end)
S.WorldPlaces=places

-- Use exact names or established alternatives only. Rider's fuzzy search is
-- useful in a list but cannot establish the advertised position of a pin.
local aliases={
    ["Stormwind City"]="Stormwind",["City of Ironforge"]="Ironforge",
    ["The Crossroads"]="Crossroads",["Theramore Isle"]="Theramore",
    ["Grom'gol Base Camp"]="Grom'gol",Feathermoon="Feathermoon Stronghold",
    Riverglades="The Riverglades",sw="Stormwind",org="Orgrimmar",og="Orgrimmar",
    uc="Undercity",tb="Thunder Bluff",darn="Darnassus",ifg="Ironforge",["if"]="Ironforge",
    xr="Crossroads",bb="Booty Bay",brm="Blackrock Mountain",lhc="Light's Hope Chapel",
    sfk="Shadowfang Keep",wc="Wailing Caverns",sm="Scarlet Monastery",zg="Zul'Gurub",
    zf="Zul'Farrak",rfc="Ragefire Chasm",rfk="Razorfen Kraul",bfd="Blackfathom Deeps",
    scholo="Scholomance",strat="Stratholme",
}
for name,target in pairs(aliases) do byName[key(name)]=byName[key(target)] end

-- Resolve native names lazily, once per client session. Ambiguous names
-- (including placeholder API results) must not identify an arbitrary stop.
local nativeNames
local function native(name)
    if not C_Map then return end
    if not nativeNames then
        nativeNames={}
        for _,p in ipairs(places) do
            local label
            if p.kind=="city" or p.kind=="zone" then
                local info=S.Read(C_Map.GetMapInfo,p.map)
                if type(info)=="table" then label=S.Plain(rawget(info,"name")) end
            elseif p.areaID then
                label=S.Read(C_Map.GetAreaInfo,p.areaID)
            end
            label=cleanName(label)
            if label and label~="" and label~="Unknown" and label~=UNKNOWN and label~=UNKNOWNOBJECT then
                local k=key(label)
                if nativeNames[k]==nil then nativeNames[k]=byName[key(p.name)]
                else nativeNames[k]=false end
            end
        end
    end
    return nativeNames[name]
end

local function field(row,k)
    local value=rawget(row,k)
    if issecretvalue and issecretvalue(value) or canaccessvalue and not canaccessvalue(value) then
        return false
    end
    return value
end

-- A nil result leaves the listing in Taxi without inventing a point. The
-- third return marks an approximate catalogue position (no live coordinates).
function S.WorldPoint(row)
    if type(S.Plain(row))~="table" then return end
    local dest,id,x,y=field(row,"dest"),field(row,"map"),field(row,"x"),field(row,"y")
    local map=S.Num(id)
    if id~=nil and not bounds[map] then return end
    local u,v
    if x~=nil or y~=nil then
        x,y=S.Num(x),S.Num(y)
        u,v=project(map,x,y)
        if not u then return end
    end
    if dest==nil and field(row,"name")==nil and field(row,"state")==nil then
        -- The player's current point, supplied without a listing.
        if u then return u,v,false end
        return
    end
    dest=cleanName(dest)
    if not dest or dest=="" then return end
    local k=key(dest)
    if u and districts[map] and districts[map][k] then return u,v,false end
    local a=byName[k]
    if not a then
        local canonical=S.Read(S.WorldAlias,dest)
        a=type(canonical)=="string" and byName[key(canonical)] or native(k)
    end
    if not a then return end
    if map and a.map~=map then
        -- A capital may also be reported in the surrounding zone. Admit
        -- only coordinates that project into the actual city rectangle.
        if not u or suburbs[a.map]~=map then return end
        local city=bounds[a.map]
        if u<city[1] or u>city[1]+city[3] or v<city[2] or v>city[2]+city[4] then return end
    end
    if u then
        -- Match Driver.spot's named-stop tolerance plus wire rounding.
        if (a.kind=="town" or a.kind=="dungeon") and math.abs(a.x-x)+math.abs(a.y-y)>.056 then return end
        return u,v,false
    end
    local cx,cy=project(a.map,a.x,a.y)
    -- The native map uses the resolved zone coordinates, never the pixels of
    -- the illustrated phone atlas. Keep approximations out of the ticket.
    if cx then return cx,cy,true,a.map,a.x,a.y end
end
