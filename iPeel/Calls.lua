-- iPeel map vocabulary, guarded observations and one explicit dispatch per gesture.
local _, P = ...
local function L(key) return P.L and P.L(key) or key end
if P.RegisterTranslations then P.RegisterTranslations{
    ["heading to %s"]={"en route vers %s","dirección a %s","направление к цели %s","unterwegs zu %s","前往%s的路上","%s 방향으로 이동 중"},
    ["Choose a range or 1–15 enemies."]={"Choisis une tranche ou saisis 1 à 15 ennemis.","Elige un intervalo o indica de 1 a 15 enemigos.","Выбери диапазон или укажи от 1 до 15 врагов.","Wähle eine Spanne oder 1 bis 15 Gegner.","选择人数范围或输入 1 至 15 名敌人。","범위를 고르거나 적 1~15명을 입력하세요."},
    ["Choose 1–4 or 1–2 reinforcements."]={"Choisis 1 à 4 renforts ou la tranche 1–2.","Elige de 1 a 4 refuerzos o el intervalo 1–2.","Выбери от 1 до 4 союзников или диапазон 1–2.","Wähle 1 bis 4 Helfer oder die Spanne 1–2.","选择 1 至 4 人或 1–2 人增援。","지원군 1~4명 또는 1~2명 범위를 선택하세요."},
} end

-- The site atlas starts at zero. Positions are fractions of the drawn map,
-- not world coordinates. The Horde end of Warsong is always at the top.
local function site(name, x, y, icon, short)
    return { name = name, short = short or name, x = x/100, y = y/100, icon = icon }
end

local function spot(north, name, x, y, short, preposition)
    local node = site(name, x, y, nil, short)
    node.north, node.preposition = north, preposition
    return node
end

P.nodes = {
    WSG = {
        spot(true,  "roof",          62, 16, "Roof",    "on"),
        spot(true,  "tunnel",        44, 29, "Tunnel",  "in"),
        spot(true,  "ramp",          83, 24, "Ramp",    "on"),
        spot(true,  "graveyard",     16, 18, "GY",      "near"),
        spot(true,  "Berserker Hut", 76, 38, "Berserk", "near"),
        spot(nil,   "Midfield",      50, 50, "Mid",     "at"),
        spot(false, "Berserker Hut", 24, 62, "Berserk", "near"),
        spot(false, "graveyard",     84, 82, "GY",      "near"),
        spot(false, "ramp",          17, 76, "Ramp",    "on"),
        spot(false, "tunnel",        44, 71, "Tunnel",  "in"),
        spot(false, "roof",          62, 84, "Roof",    "on"),
        spot(true,  "flag room",     38, 16, "Flag",    "in"),
        spot(true,  "second level",  50, 16, "2F",      "on"),
        spot(true,  "ToT",           56, 29, "ToT",     "on"),
        spot(false, "flag room",     38, 84, "Flag",    "in"),
        spot(false, "second level",  50, 84, "2F",      "on"),
        spot(false, "ToT",           56, 71, "ToT",     "on"),
    },
    AB = {
        site("Stables",     21, 21, 0),
        site("Lumber Mill", 20, 72, 4, "Mill"),
        site("Blacksmith",  48, 48, 2, "BS"),
        site("Mine",        80, 26, 1),
        site("Farm",        78, 73, 3),
    },
    DS = {
        site("Shipwreck Cove",  19, 24, 5, "Cove"),
        site("Abandoned Tower", 81, 24, 6, "Tower"),
        site("Camp",            19, 76, 7),
        site("Ruins",           81, 76, 8),
        site("Midfield",        50, 50, 9, "Mid"),
    },
    AV = {
        site("Stormpike Aid Station",  13, 18, 14, "Aid Station"),
        site("Dun Baldar North Bunker",37,  7, 13, "North bunker"),
        site("Dun Baldar South Bunker",34, 18, 13, "South bunker"),
        site("Irondeep Mine",          84,  7,  1, "Irondeep"),
        site("Stormpike Graveyard",    67, 14, 14, "Stormpike GY"),
        site("Icewing Bunker",         61, 24, 13, "Icewing"),
        site("Stonehearth Graveyard",  81, 32, 14, "Stonehearth GY"),
        site("Stonehearth Bunker",     65, 39, 13, "Stonehearth"),
        site("Snowfall Graveyard",     18, 41, 14, "Snowfall"),
        site("Iceblood Tower",         47, 50, 12, "Iceblood"),
        site("Iceblood Graveyard",     76, 52, 14, "Iceblood GY"),
        site("Tower Point",            56, 61, 12),
        site("Coldtooth Mine",         16, 65,  1, "Coldtooth"),
        site("Frostwolf Graveyard",    73, 69, 14, "Frostwolf GY"),
        site("East Frostwolf Tower",   59, 78, 12, "East Tower"),
        site("West Frostwolf Tower",   32, 76, 12, "West Tower"),
        site("Frostwolf Relief Hut",   51, 95, 15, "Relief Hut"),
        site("Balinda",                35, 31, 11),
        site("Galvangar",              23, 53, 10),
        site("Vanndar",                17,  8, 11),
        site("Drek'Thar",              36, 87, 10),
    },
}

local function knownTeam()
    return type(P.horde) == "boolean" and (P.teamKnown == true or P:IsPreview())
end

-- Reuse the same map vocabulary for chat, the HUD and sample messages.
-- The editor can preview either side without changing the active match.
function P:CallLocation(map, index, horde, position, heading, display)
    -- Outgoing templates and their previews share one vocabulary even when the
    -- player chooses a newer interface locale without its own call templates.
    local L = display and L or P.CallL or L
    local list = self.nodes[map]
    local n = list and list[index]
    if not n then return "" end
    local name = L(n.name)
    if n.north ~= nil then
        local side
        if horde == nil then side = n.north and "north %s" or "south %s"
        else side = n.north == horde and "our %s" or "their %s" end
        name = L(side):format(name)
    end
    if position and heading and n.preposition then return L("heading to %s"):format(name) end
    if position and n.preposition and (not self.locale or self.locale == "enUS") then
        return n.preposition .. " " .. name
    end
    return name
end

function P:NodeName(index)
    local horde
    if knownTeam() then horde = self.horde end
    return self:CallLocation(self:CurrentMap(), index, horde, nil, nil, true)
end

local function readable(v)
    return not (issecretvalue and issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v))
        and (type(v) ~= "table" or not canaccesstable or canaccesstable(v))
end

local function read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok and readable(value) then return value end
end

-- The map POIs change ownership. Observe only known Forever icon families.
-- Keys below describe the absolute faction, before mapping it to this player.
local preview = {
    AB = { "allied", "allied", "fight", "enemy", "allied" },
    DS = { "allied", "enemy", "allied", "fight" },
}
local worldMap = { AB = 1461, AV = 1459, DS = 2524 }
local points, pointMap, dirty = {}, nil, true
local arathi = { [36] = 1, [21] = 2, [26] = 3, [16] = 4, [31] = 5 }
local arathiMaps = { [529]=1461, [1681]=837, [2107]=93, [2177]=1383 }
local function instanceID()
    if GetInstanceInfo then return select(8,GetInstanceInfo()) end
end
local battleIcon = {
    [1]="neutral", [2]="Horde", [3]="Alliance", [8]="neutral",
    [4]="fight", [14]="fight", [15]="Alliance", [13]="Horde",
    [9]="fight", [12]="fight", [11]="Alliance", [10]="Horde",
}
local valley = {}
for i,n in ipairs(P.nodes.AV) do
    valley[n.name] = i
    for _,name in ipairs(P.translations and P.translations[n.name] or {}) do valley[name]=i end
end
local darkPOI = { 8773, 8772, 8768, 8771 }
local darkAliases = {}
for i,node in ipairs(P.nodes.DS) do
    local aliases={node.name}
    for _,name in ipairs(P.translations and P.translations[node.name] or {}) do
        if name~=node.name then aliases[#aliases+1]=name end
    end
    darkAliases[i]=aliases
end

-- These POIs and the two rows of widget 7860 are independent. A missing
-- map API must not hide a readable flag carrier, or vice versa.
local function darkSite(index)
    local info=read(C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo,worldMap.DS,darkPOI[index])
    if type(info)=="table" then return info end
end
local function siteName(info)
    local name=info and info.name
    if readable(name) and type(name)=="string" and name~="" then return name end
end

-- Zone names can be localized independently of the addon's language. Use
-- only exact matches. If none is available, compare live player and POI
-- coordinates in yards. Never measure the decorative map in this addon.
local function position(v)
    if not readable(v) or type(v)~="table" then return end
    local x,y=v.x,v.y
    if not readable(x) or not readable(y) then return end
    if x==nil and y==nil and type(v.GetXY)=="function" then x,y=v:GetXY() end
    if readable(x) and readable(y) and type(x)=="number" and type(y)=="number"
        and x>0 and x<1 and y>0 and y<1 then return x,y end
end
local function darkLocal()
    local a,b=read(GetSubZoneText),read(GetMinimapZoneText)
    local matched,sites=nil,{}
    for i,aliases in ipairs(darkAliases) do
        if darkPOI[i] then sites[i]=darkSite(i) end
        local name=siteName(sites[i])
        local found=name and (name==a or name==b)
        for _,alias in ipairs(aliases) do
            if alias==a or alias==b then found=true break end
        end
        if found then
            if matched and matched~=i then return end
            matched=i
        end
    end
    if matched then return matched end
    if not C_Map or not C_Map.GetMapWorldSize then return end
    local map=worldMap.DS
    local x,y=position(read(C_Map.GetPlayerMapPosition,map,"player"))
    if not x then return end
    local w,h=C_Map.GetMapWorldSize(map)
    if not readable(w) or not readable(h) or type(w)~="number" or type(h)~="number"
        or not (w>0 and h>0 and w<math.huge and h<math.huge) then return end
    local nearest,distance,second=nil,math.huge,math.huge
    for i=1,4 do
        local px,py=position(sites[i] and sites[i].position)
        if not px then return end
        local d=math.sqrt(((x-px)*w)^2+((y-py)*h)^2)
        if d<distance then nearest,distance,second=i,d,distance
        elseif d<second then second=d end
    end
    -- Treat only a close, unambiguous objective as local. These are UI
    -- cutoffs in yards, independent of the Nearby meter's sensor range.
    if distance<=80 and second-distance>=5 then return nearest end
end
function P:DarkspearBase()
    if self.mapCode~="DS" or self:IsPreview() then return end
    local ok,index=pcall(darkLocal)
    if ok then return index end
end

local function observation(data, index, state, id)
    if not (state and index) then return end
    local expiry
    if state == "fight" then
        local s = read(C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOISecondsLeft, id)
        if type(s) == "number" and s > 0 and s <= 600 then expiry = GetTime() + s end
    end
    data[index] = { state = state, expiry = expiry }
end

local function iconSite(tooltip,names)
    if tooltip=="" then return 5 end -- Only the flag lacks a second-state tooltip.
    local found
    for i=1,#darkPOI do
        local match=names[i] and tooltip:find(names[i],1,true)
        for _,alias in ipairs(darkAliases[i]) do
            if tooltip:find(alias,1,true) then match=true break end
        end
        if match then
            if found and found~=i then return end
            found=i
        end
    end
    return found
end
local function iconStates(icons,names)
    local states={}
    if not readable(icons) or type(icons)~="table" then return states end
    for _,icon in ipairs(icons) do
        if readable(icon) and type(icon)=="table" then
            local tip,state=icon.state2Tooltip,icon.iconState
            if readable(tip) and type(tip)=="string" then
                local i=iconSite(tip,names)
                if i then
                    -- Duplicate or malformed entries cannot confirm possession.
                    if states[i]~=nil or not readable(state) or type(state)~="number" then states[i]=false
                    else states[i]=state end
                end
            end
        end
    end
    return states
end
local function readDarkspear(data)
    local rows = read(C_UIWidgetManager and C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo,7860)
    if type(rows)~="table" or not readable(rows.shownState) or rows.shownState~=nil and rows.shownState~=1 then return end
    local names={}
    for i=1,#darkPOI do names[i]=siteName(darkSite(i)) end
    local left,right=iconStates(rows.leftIcons,names),iconStates(rows.rightIcons,names)
    for index,id in ipairs(darkPOI) do
        local a,h=left[index],right[index]
        local state
        if (a==1 and h==0) or (h==1 and a==0) then state="fight"
        elseif a==2 and h==0 then state="Alliance"
        elseif h==2 and a==0 then state="Horde"
        elseif a==0 and h==0 then state="neutral" end
        observation(data,index,state,id)
    end
    if left[5]==1 and right[5]==0 then observation(data,5,"Alliance")
    elseif left[5]==0 and right[5]==1 then observation(data,5,"Horde")
    elseif left[5]==0 and right[5]==0 then observation(data,5,"neutral") end
end

local function scan(map)
    local data, mapID = {}, worldMap[map]
    if not mapID then return data end
    if map == "DS" then readDarkspear(data) return data end
    if not C_AreaPoiInfo then return data end
    if map=="AB" then
        local current=arathiMaps[read(instanceID)]
        if not current then current=read(C_Map and C_Map.GetBestMapForUnit,"player") end
        if current==837 or current==93 or current==1383 then mapID=current end
    end
    for _,id in ipairs(read(C_AreaPoiInfo.GetAreaPOIForMap, mapID) or {}) do
        if readable(id) then
            local info = read(C_AreaPoiInfo.GetAreaPOIInfo, mapID, id)
            local icon = info and info.textureIndex
            if readable(icon) and type(icon) == "number" then
                if map == "AB" then
                    local phase = (icon - 16) % 5
                    local state = (phase == 0 and "neutral") or (phase == 2 and "Alliance")
                        or (phase == 4 and "Horde") or "fight"
                    observation(data, arathi[icon - phase], state, id)
                elseif readable(info.name) then
                    observation(data, valley[info.name], battleIcon[icon], id)
                end
            end
        end
    end
    return data
end

function P:ObjectiveOwner(index)
    local map = self:CurrentMap()
    if self:IsPreview() then
        local state=preview[map] and preview[map][index]
        if state=="enemy" or state=="allied" then
            return (state=="allied")==self.horde and "Horde" or "Alliance"
        end
        return state or "unknown"
    end
    if not worldMap[map] or map ~= self.mapCode then return "unknown" end
    if dirty or pointMap ~= map then
        local ok, data = pcall(scan, map)
        points, pointMap, dirty = ok and data or {}, map, false
    end
    local record = points[index]
    if not record then return "unknown" end
    local left = record.expiry and math.ceil(record.expiry - GetTime())
    return record.state, (left and left > 0) and left or nil
end
function P:Control(index)
    local state,left=self:ObjectiveOwner(index)
    if state == "Alliance" or state == "Horde" then
        if not knownTeam() then return "unknown" end
        return ((state == "Horde") == self.horde) and "allied" or "enemy"
    end
    return state,left
end
-- A release can precede the next POI notification. Re-read once for the
-- entire gesture. A failed observation remains unknown, never an owned base.
function P:RescanObjectives()
    dirty=true
end
function P:DarkspearCarrying()
    return self.mapCode=="DS" and not self:IsPreview() and self:Control(5)=="allied"
end

-- Index by flag owner. A carrier's faction is the opposite of its flag.
-- Keep neither the system text nor a player name. Never infer an arena token.
local flags, confirm, sightings = {}, nil, {}
function P:CancelConfirm()
    self.callGeneration=(self.callGeneration or 0)+1
    confirm=nil
    if self.RetirePrompt then self:RetirePrompt() end
end
function P:PendingCall()
    if confirm and confirm.untilTime <= GetTime() then self:CancelConfirm() end
    return confirm
end
function P:ClearSightings()
    sightings = {}
    self.heading = false
end
local function flagOwner(action, horde)
    return ((action == "efc") == horde) and "Horde" or "Alliance"
end
local function invalidate(owner)
    for key, record in pairs(sightings) do
        if not record.practice and (not owner or owner == flagOwner(key, record.horde)) then
            sightings[key] = nil
        end
    end
end
local function flagUpdate(text)
    if not readable(text) or type(text) ~= "string" then flags={} invalidate() P:CancelConfirm() return end
    -- Locale-sensitive lowercasing of individual UTF-8 bytes can corrupt accents.
    local msg = text:gsub("[A-Z]+", string.lower)
    local reset = msg:find("placed at their bases",1,true)
    if not reset and not msg:find("%f[%a]flags?%f[%A]") and not msg:find("%f[%a]drapeaux?%f[%A]") then return end
    P:CancelConfirm()
    if reset or msg:find("captured the",1,true) or msg:find("capturé le drapeau",1,true) then
        flags = { Alliance = "base", Horde = "base" }
        invalidate()
        return
    end
    local a = msg:find("alliance flag",1,true) or msg:find("drapeau de l'alliance",1,true)
    local h = msg:find("horde flag",1,true) or msg:find("drapeau de la horde",1,true)
    if (a and h) or not (a or h) then flags = {} invalidate() return end
    local owner = a and "Alliance" or "Horde"
    -- A second pickup can represent a different carrier even when still "held".
    invalidate(owner)
    local state
    if msg:find("picked up",1,true) or msg:find("a été pris",1,true) then state = "held"
    elseif msg:find("dropped",1,true) or msg:find("lâché",1,true) then state = "ground"
    elseif msg:find("returned",1,true) or msg:find("rapporté",1,true) then state = "base" end
    flags[owner] = state
end

-- The click can arrive before the next signal refresh. Prefer its live phase
-- and never use a countdown to authorize ordinary calls.
function P:CallPhase()
    if self:IsPreview() then return 3 end
    if self.completed then return 5 end
    if self.MatchPhase then return self:MatchPhase() or 0 end
    local phase = read(C_PvP and C_PvP.GetActiveMatchState)
    if phase == 1 or phase == 2 or phase == 3 or phase == 4 or phase == 5 then return phase end
    return self.preparing and 2 or 0
end

function P:CallAvailability(action)
    if self:IsPreview() then return true, nil, 3 end
    if not self.mapCode or self:LiveMap() ~= self.mapCode then return false, L("No active battleground.") end
    local phase = self:CallPhase()
    if phase >= 4 then return false, L("Match has ended.") end
    if phase == 0 then return false, L("Wait for the start.") end
    if action == "opening" then
        if phase ~= 1 and phase ~= 2 then return false, L("Opening has ended.") end
    elseif phase ~= 3 then return false, L("Wait for the start.") end
    return true, nil, phase
end

function P:FlagState(action, phase)
    if self:CurrentMap() ~= "WSG" or (action ~= "efc" and action ~= "ffc") then return "unknown" end
    if self:IsPreview() then return "held" end
    if self.mapCode ~= "WSG" or not knownTeam() then return "unknown" end
    phase = phase or self:CallPhase()
    if phase == 1 or phase == 2 then return "base" end
    if phase ~= 3 then return "unknown" end
    return flags[flagOwner(action, self.horde)] or "unknown"
end

-- Only local observations. A report never upgrades the client's possession
-- evidence or supplies a target. Forget positions after 30 seconds.
local function remember(action,index)
    if action ~= "efc" and action ~= "ffc" then return end
    sightings[action] = {index=index, at=GetTime(), heading=P.heading, horde=P.horde, practice=P:IsPreview()}
end
function P:LastSighting(action,phase)
    local record = sightings[action]
    if not record then return end
    local now = GetTime()
    if now < record.at or now >= record.at+30 or self:CurrentMap() ~= "WSG" or record.practice ~= self:IsPreview()
        or not knownTeam() or self.horde ~= record.horde or (phase or self:CallPhase()) ~= 3 then
        sightings[action]=nil
        return
    end
    return record, math.floor(now-record.at)
end

local actions = {
    allied = { "inc", "help", "clear" },
    fight = { "inc", "help", "clear", "attack" },
    enemy = { "attack" }, neutral = { "attack" },
    AV = { "inc", "help", "clear", "attack", "defend" },
    WSG = { "push", "guard" }, mid = { "hold", "mid", "cap" },
    deposit = { "hold", "cap" }, take = { "mid" },
    midHeld = { "inc", "hold", "cap" }, midOpen = { "inc", "mid" },
    incoming = { "inc" }, offense = { "inc", "attack" }, unavailable = {},
}

function P:Actions(index)
    local map = self:CurrentMap()
    if map == "WSG" then return actions.WSG end
    if not self.nodes[map] or not self.nodes[map][index] then return {} end
    if map == "AV" then return actions.AV end
    local phone=self.Phone and self.Phone.active and not self:IsPreview()
    if map == "DS" and index == 5 then
        if self:IsPreview() then return actions.mid end
        if phone then
            if self:Control(5)=="unknown" then return actions.incoming end
            return self:DarkspearCarrying() and actions.midHeld or actions.midOpen
        end
        return self:DarkspearCarrying() and actions.deposit or actions.take
    end
    local state=self:Control(index)
    -- Incoming reports describe movement even at an enemy base. Other phone
    -- orders require known control. Preserve the compact board rules.
    if phone then
        if state=="enemy" or state=="neutral" then return actions.offense end
        if state=="unknown" then return actions.incoming end
    end
    return actions[state] or actions.fight
end

function P:CheckIncoming(index, owner)
    local ok, reason = self:CallAvailability("inc")
    if not ok then return false, reason end
    dirty = true
    local state = self:Control(index)
    if not owner or owner == state then
        for _,key in ipairs(self:Actions(index)) do
            if key == "inc" then return true, state end
        end
    end
    return false, L("Check the selected objective.")
end

-- Keep routing independent of editable text. These defaults also serve
-- the standalone call engine when the message editor is absent.
local localSay = { heal = true, dispel = true }
P.defaultMessages = {
    WSGA = "Stack mid at the start! Let's take control together!",
    WSGH = "Stack mid at the start! Let's take control together!",
    ABA = "1 Stables, 2 Mine, everyone else Blacksmith!",
    ABH = "1 Farm, 2 Lumber Mill, everyone else Blacksmith!",
    DSA = "Secure our bases, then take mid together!",
    DSH = "Secure our bases, then take mid together!",
    AVA = "Together on Galv! Secure the towers, then Relief Hut.",
    AVH = "Together on Balinda! Secure the bunkers, then Aid Station.",
    heal = "Could I get a heal, please?", dispel = "Could I get a dispel, please?",
    inc = "{site} - {count} incoming!", reinforce = "{site} - {count} incoming, send {support}!",
    help = "HELP {site}! Reinforce now!", clear = "{site} clear.", attack = "Attack {site}!", defend = "Defend {site}!",
    hold = "HOLD! Do not cap yet!", mid = "Take mid! Secure the next flag!", cap = "CAP NOW! Take the next flag!",
    guard = "Protect our flag carrier!", push = "Go offense! Take their flag!",
    intercept = "Go offense! Intercept the EFC!", offense = "Go offense together!",
    efc = "EFC {position}!", ffc = "Support our FC {position}!",
}

-- Substitute literally. Never use player-entered text as a format string.
function P:FormatMessage(template, location, count, support)
    local fields = {site=location, position=location, count=count, support=support}
    return (template:gsub("{([a-z]+)}", fields))
end

local function message(id, ...)
    local template = P.MessageTemplate and P:MessageTemplate(id) or P.defaultMessages[id]
    local text = P:FormatMessage(template, ...)
    if #text > 255 or text:find("[{}|%z\1-\31\127]") then return nil, L("Check the message.") end
    return text
end

local arathiBands = {"1-2","3-5","5-10","10+"}
local commonBands = {"1-2","3-5","6-9","10+"}
local supportBand = {"1-2"}
-- The phone shows a small, non-overlapping set of estimates. Keep the
-- separate tactical board's exact input and saved ranges compatible.
local speedDial = {"1","2-3","4-5","6-8","9-12","13-15"}
local valleyDial = {"1","2-3","4-5","6-8","9-12","13-15","16-20","21-30","31-40"}
function P:SpeedDialCounts(map)
    return map == "AV" and valleyDial or speedDial
end
P.supportChoices = {0,1,2,"1-2",3,4}
function P:CountRules()
    local map = self:CurrentMap()
    return map == "AB" and arathiBands or commonBands, map == "AV" and 40 or 15
end
local function amount(value, bands, limit)
    if type(value) == "string" then
        value = value:gsub("–","-")
        for _,band in ipairs(bands) do
            if value == band then return (band:gsub("-","–")) end
        end
        if not value:match("^[1-9]%d?$") then return end
        value = tonumber(value)
    end
    if type(value) == "number" and value >= 1 and value <= limit and value % 1 == 0 then return tostring(value) end
end

function P:Describe(action, index, count, reinforcements, phase)
    local map = self:CurrentMap()
    if not self.nodes[map] then return nil, L("Unsupported battleground.") end
    if localSay[action] then return message(action) end
    if action == "opening" then
        -- A shared opener stays usable without faction data until it is
        -- customized differently for the two teams.
        if not knownTeam() and (map == "AB" or map == "AV" or message(map.."A") ~= message(map.."H")) then
            return nil, L("Team unknown.")
        end
        return message(map..(self.horde and "H" or "A"))
    end
    if map == "WSG" then
        if not knownTeam() then return nil, L("Team unknown.") end
        if action == "push" then
            if self:FlagState("efc", phase) == "held" then return message("intercept") end
            if self:FlagState("ffc", phase) == "base" then return message("push") end
            return message("offense")
        end
        if action == "guard" then return message("guard") end
        local node = self.nodes.WSG[index]
        if (action == "efc" or action == "ffc") and node then
            return message(action, self:CallLocation("WSG", index, self.horde, true, self.heading))
        end
        return nil, L("Choose a flag position.")
    end
    local allowed
    for _,key in ipairs(self:Actions(index)) do if key == action then allowed = true break end end
    if not allowed then return nil, L("Check the selected objective.") end
    local name = self:CallLocation(map,index)
    if action == "inc" then
        local bands, limit = self:CountRules()
        local incoming
        for _,label in ipairs(self:SpeedDialCounts(map)) do
            if label == count then incoming = label break end
        end
        incoming = incoming or amount(count, bands, limit)
        if not incoming then return nil, L(limit == 15 and "Choose a range or 1–15 enemies." or "Choose a range or 1–40 enemies.") end
        if reinforcements ~= nil and reinforcements ~= "" and reinforcements ~= 0 and reinforcements ~= "0" then
            local n = amount(reinforcements, supportBand, 4)
            if not n then return nil, L("Choose 1–4 or 1–2 reinforcements.") end
            return message("reinforce", name, incoming, n)
        end
        return message("inc", name, incoming)
    end
    return message(action, name)
end

-- Practice cannot consume live slots. Switching maps or testing cannot refill them.
local practice, live = {}, {}
function P:Budget()
    local used = self:IsPreview() and practice or live
    local now = GetTime()
    while used[1] and now >= used[1] do table.remove(used, 1) end
    local nextCharge = used[1] and used[1] - now or 0
    return 2 - #used, #used >= 2 and nextCharge or 0, nextCharge
end

local function teamChannel(action)
    local categories = Enum and Enum.PartyCategory
    local category = LE_PARTY_CATEGORY_INSTANCE or categories and categories.Instance
    local home = LE_PARTY_CATEGORY_HOME or categories and categories.Home
    if not category then return end
    local instance = read(IsInGroup, category)
    if action == "inc" then
        -- Match the client's /bg routing. A missing or protected category
        -- is not proof that we should speak to a different group.
        local joined = home and read(IsInGroup, home)
        if instance == true and joined ~= false then return "INSTANCE_CHAT" end
        if instance == false and joined == true then
            category = home
        elseif instance ~= true then
            return
        end
        local raid = read(IsInRaid, category)
        if raid == true and (read(UnitIsGroupLeader, "player", category) == true
            or read(UnitIsGroupAssistant, "player") == true) then return "RAID_WARNING" end
        if instance then return "INSTANCE_CHAT" end
        if raid == true then return "RAID" end
        if raid == false then return "PARTY" end
        return
    end
    if instance ~= true then return end
    -- An ambiguous group must never route a warning into a home raid.
    if (action == "help" or action == "opening") and home
        and read(IsInGroup, home) == false and read(IsInRaid, category) == true
        and read(UnitIsGroupLeader, "player", category) == true then
        return "RAID_WARNING"
    end
    return "INSTANCE_CHAT"
end

-- A press may inspect the intended channel without spending a call.
function P:CallDestination(action)
    return localSay[action] and "SAY" or teamChannel(action)
end

-- Only one generated line goes into each button. On clients without /bg
-- use the built-in instance channel alias (usually /i).
local aliases={INSTANCE_CHAT="/bg",RAID_WARNING="/rw"}
local function chatLine(channel,text)
    local preferred=aliases[channel]
    if not preferred or not P.PlainCallText or not P.PlainCallText(text)
        or text:find("[{}%[%];]") then return end
    local first
    for i=1,10 do
        local alias=_G["SLASH_"..channel..i]
        if readable(alias) and type(alias)=="string" and alias:match("^/[^%s%z%c/|]+$") then
            first=first or alias
            if alias:lower()==preferred then first=alias break end
        end
    end
    local line=(first or preferred).." "..text
    if #line<=255 then return line end
end

P.FieldChatLine=chatLine

function P:IncomingMode()
    local canChat=C_SocialRestrictions and C_SocialRestrictions.CanSendChat
    if canChat and read(canChat)~=true then return end
    local check=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if not check then return "direct" end
    local locked=read(check)
    if locked==false then return "direct" end
end

local sending,denied
local function attempt(text,channel,instant)
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if type(send) ~= "function" then return false, L("Chat unavailable.") end
    if not instant then live[#live+1] = GetTime()+5 end
    sending,denied=true,false
    local ok, result = pcall(send, text, channel)
    sending=nil
    if denied or not ok or not readable(result) or result == false then return false, L("Chat blocked. No retry.") end
    return true
end

-- Quick calls use the explicit group destination. No fallback to Say or raid warnings.
function P:QuickChannel()
    local categories=Enum and Enum.PartyCategory
    local instance=LE_PARTY_CATEGORY_INSTANCE or categories and categories.Instance
    local home=LE_PARTY_CATEGORY_HOME or categories and categories.Home
    if self.demo or self.mapCode or not instance or not home then return end
    local joined=read(IsInGroup,instance)
    if joined==true then return "INSTANCE_CHAT" end
    if joined~=false or read(IsInGroup,home)~=true then return end
    local raid=read(IsInRaid,home)
    if raid==true then return "RAID" end
    if raid==false then return "PARTY" end
end
local requests={
    mana="I am low on mana.", backup="I need backup!", retreat="Fall back and regroup!",
    magic="Dispel magic on me, please!", curse="Remove my curse, please!",
    poison="Cure poison on me, please!", disease="Cure disease on me, please!",
    bleed="I am bleeding. Help!", purge="Purge their buffs!", enrage="Remove enrage!",
    inc="Incoming!", clear="Area clear.", attack="Attack my target!", defend="Defend this position!",
    regroup="Group up!",
}
local mobile={heal=true,dispel=true,hold=true,cap=true,mid=true,guard=true,push=true,
    intercept=true,offense=true}
function P:QuickCallText(action)
    if mobile[action] then return message(action) end
    if requests[action] then return (P.CallL or L)(requests[action]) end
end
function P:SendQuickCall(action,destination,shown)
    local phone=self.Phone
    local field=self.mapCode and self.nodes[self.mapCode] and phone and not phone.fieldDeck
        and not self.demo and self:LiveMap()==self.mapCode and phone:CanCall("inc",false,true)
    local current=field and teamChannel("text") or self:QuickChannel()
    if not destination or destination~=current or not self:IncomingMode()
        or not phone or phone.app~="call" or not phone.active or phone.mode~="awake" or not self.db.hudEnabled
        or not phone.root:IsVisible() or phone.cover:IsShown() or phone.entered==false
        or not field and (not self.Mobility or not self.Mobility.IsTownMap or not self.Mobility.IsTownMap()) then
        return false,L("Chat is unavailable.")
    end
    local text=self:QuickCallText(action)
    if not text or text~=shown or not self.PlainCallText or not self.PlainCallText(text)
        or #text>255 or text:find("[{}|]") then return false,L("Check the message.") end
    -- Town is a preview for the PvP board. These are real sends and consume real slots.
    local now=GetTime()
    while live[1] and now>=live[1] do table.remove(live,1) end
    if #live>=2 then return false,L("Ready in %.1fs"):format(live[1]-now) end
    return attempt(text,destination)
end

-- Render and dispatch check the same conditions. This never consumes a slot.
function P:TeamTextAvailability()
    local allowed,why=self.Phone:CanCall("inc")
    if not allowed then return false,why end
    if teamChannel("text")~="INSTANCE_CHAT" then return false,L("No instance channel.") end
    local left,wait=self:Budget()
    if left<=0 then return false,L("Ready in %.1fs"):format(wait) end
    return true
end

-- Explicit Enter or Send in the live team thread only. Free text has no
-- tactical action ID and cannot trigger a warning or an addon relay.
function P:SendTeamText(text)
    local phone=self.Phone
    if not phone or phone.app~="messages" or phone.thread~="team" then return false,"Open team messages." end
    if not readable(text) or type(text)~="string" or #text>255 or text:find("[{}|%z\1-\31\127]")
        or not self.PlainCallText or not self.PlainCallText(text) then return false,L("Check the message.") end
    local allowed,why=self:TeamTextAvailability()
    if not allowed then return false,why end
    return attempt(text,"INSTANCE_CHAT")
end

-- Only a current user action enters this function. No event, delayed dispatch,
-- automatic resend or second channel attempt.
function P:Call(action, index, count, reinforcements, owner, phone)
    local rehearsal = self:IsPreview()
    local used = rehearsal and practice or live
    local previous = confirm
    -- A different explicit input retires any mouse press still in flight.
    self:CancelConfirm()
    local available, reason, phase = self:CallAvailability(action)
    if not available then return false, reason end
    if phone and not rehearsal and action=="inc" and not count then
        local site=self.nodes[self.mapCode][index]
        if not site then return false,L("Check the selected objective.") end
        local text="Incoming "..site.name
        local ok,why=attempt(text,"INSTANCE_CHAT",true)
        if ok then return true,text,"INSTANCE_CHAT" end
        return false,why
    end
    if not rehearsal then
        dirty = true
        if owner and owner ~= self:Control(index) then
            return false, L("Check the selected objective.")
        end
    end
    local text, reason = self:Describe(action, index, count, reinforcements, phase)
    if not text then return false, reason end
    local left, wait = self:Budget()
    if left <= 0 then return false, L("Ready in %.1fs"):format(wait), nil, "budget" end
    if rehearsal then
        used[#used+1] = GetTime() + 5
        remember(action,index)
        return true, text, "PREVIEW"
    end
    if not phone and (action == "efc" or action == "ffc" or action == "guard") then
        local key = action == "efc" and "efc" or "ffc"
        local state = self:FlagState(key, phase)
        if state == "base" then return false, L("Flag at base.") end
        if state == "ground" then return false, L("Flag on ground.") end
        if state == "unknown" and not (previous and previous.action == action and previous.index == index
            and previous.horde == self.horde and previous.heading == self.heading and previous.untilTime > GetTime()) then
            confirm = { action = action, index = index, horde = self.horde, heading=self.heading, untilTime = GetTime()+3 }
            return false, L(key == "efc" and "EFC seen? Click again." or "Our FC seen? Click again."), nil, "confirm"
        end
    end
    local channel = self:CallDestination(action)
    if not channel then return false, L("No instance channel.") end
    local ok,blocked=attempt(text,channel)
    if not ok then return false,blocked end
    remember(action,index)
    return true, text, channel
end

function P:InitCalls()
    if self.callObserver then return end
    local frame = CreateFrame("Frame")
    self.callObserver = frame
    local system = { CHAT_MSG_BG_SYSTEM_ALLIANCE=true, CHAT_MSG_BG_SYSTEM_HORDE=true, CHAT_MSG_BG_SYSTEM_NEUTRAL=true }
    for event in pairs(system) do pcall(frame.RegisterEvent, frame, event) end
    for _,event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "PVP_MATCH_ACTIVE",
        "PVP_MATCH_COMPLETE", "AREA_POIS_UPDATED", "UPDATE_UI_WIDGET", "UPDATE_ALL_UI_WIDGETS",
        "PVP_MATCH_STATE_CHANGED", "LOADING_SCREEN_DISABLED", "GROUP_ROSTER_UPDATE", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }) do
        pcall(frame.RegisterEvent, frame, event)
    end
    frame:SetScript("OnEvent", function(_, event, value, name)
        if event=="GROUP_ROSTER_UPDATE" then
            local phone=P.Phone
            if phone and phone.app=="call" and not P.mapCode and phone.RoutesChanged then phone:RoutesChanged(true) end
            return
        elseif event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
            if sending and readable(value) and value=="iPeel" and readable(name) and type(name)=="string"
                and (name:find("SendChatMessage",1,true) or name:find("RunMacroText",1,true)) then denied=true end
            return
        elseif system[event] then
            if P.mapCode ~= "WSG" then return end
            flagUpdate(value)
        elseif event=="AREA_POIS_UPDATED" or event=="UPDATE_ALL_UI_WIDGETS"
            or event=="PVP_MATCH_STATE_CHANGED" or event=="LOADING_SCREEN_DISABLED" then
            if not worldMap[P.mapCode] then return end
            dirty = true
        elseif event == "UPDATE_UI_WIDGET" then
            if P.mapCode ~= "DS" or not readable(value) or type(value) ~= "table"
                or not readable(value.widgetID) or value.widgetID ~= 7860 then return end
            dirty = true
        else
            flags, dirty = {}, true
            P:CancelConfirm()
            P:ClearSightings()
            if P.CancelCount then P:CancelCount() end
            if P.Phone and P.Phone.active and P.Phone.RoutesChanged then P.Phone:RoutesChanged(true) end
            return
        end
        if not P:IsPreview() then P:Refresh() end
        if P.Phone and P.Phone.active and P.Phone.RoutesChanged then P.Phone:RoutesChanged() end
    end)
end
