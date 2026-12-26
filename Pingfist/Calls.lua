-- Pingfist: map vocabulary, guarded observations and one explicit dispatch per gesture.
local _, P = ...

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

function P:NodeName(index)
    local list = self.nodes[self:CurrentMap()]
    local n = list and list[index]
    if not n then return "" end
    if n.north == nil then return n.name end
    if not knownTeam() then return (n.north and "north " or "south ") .. n.name end
    return (n.north == self.horde and "our " or "their ") .. n.name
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
local battleIcon = {
    [4]="fight", [14]="fight", [15]="Alliance", [13]="Horde",
    [9]="fight", [12]="fight", [11]="Alliance", [10]="Horde",
}
local valley = {}
for i,n in ipairs(P.nodes.AV) do valley[n.name] = i end
local darkPOI = { 8773, 8772, 8768, 8771 }

local function observation(data, index, state, id)
    if not (state and index) then return end
    local expiry
    if state == "fight" then
        local s = read(C_AreaPoiInfo.GetAreaPOISecondsLeft, id)
        if type(s) == "number" and s > 0 and s <= 600 then expiry = GetTime() + s end
    end
    data[index] = { state = state, expiry = expiry }
end

local function readDarkspear(data)
    local rows = read(C_UIWidgetManager and C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo, 7860)
    if not rows or not readable(rows.leftIcons) or not readable(rows.rightIcons) then return end
    for index, id in ipairs(darkPOI) do
        local info = read(C_AreaPoiInfo.GetAreaPOIInfo, worldMap.DS, id)
        local name = info and info.name
        if readable(name) and type(name) == "string" and name ~= "" then
            -- Match the localized POI name on *both* sides. Ignore the flag icon.
            local function match(icons)
                for _,v in ipairs(icons) do
                    if readable(v) and readable(v.state2Tooltip) and type(v.state2Tooltip) == "string"
                        and v.state2Tooltip:find(name, 1, true) and readable(v.iconState) then
                        return v.iconState
                    end
                end
            end
            local a, h = match(rows.leftIcons), match(rows.rightIcons)
            local state
            if (a == 1 and h == 0) or (h == 1 and a == 0) then state = "fight"
            elseif a == 2 and h == 0 then state = "Alliance"
            elseif h == 2 and a == 0 then state = "Horde"
            elseif a == 0 and h == 0 then state = "neutral" end
            observation(data, index, state, id)
        end
    end
end

local function scan(map)
    local data, mapID = {}, worldMap[map]
    if not mapID or not C_AreaPoiInfo then return data end
    if map == "DS" then readDarkspear(data) return data end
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

function P:Control(index)
    local map = self:CurrentMap()
    if self:IsPreview() then return (preview[map] and preview[map][index]) or "unknown" end
    if not worldMap[map] or map ~= self.mapCode then return "unknown" end
    if dirty or pointMap ~= map then
        local ok, data = pcall(scan, map)
        points, pointMap, dirty = ok and data or {}, map, false
    end
    local record = points[index]
    if not record then return "unknown" end
    local state = record.state
    if state == "Alliance" or state == "Horde" then
        if not knownTeam() then return "unknown" end
        return ((state == "Horde") == self.horde) and "allied" or "enemy"
    end
    local left = record.expiry and math.ceil(record.expiry - GetTime())
    return state, (left and left > 0) and left or nil
end

-- Index by flag owner. A carrier's faction is the opposite of its flag.
-- Keep neither the system text nor a player name. Never infer an arena token.
local flags, confirm = {}, nil
function P:CancelConfirm()
    confirm=nil
end
local function flagUpdate(text)
    if not readable(text) or type(text) ~= "string" then flags, confirm = {}, nil return end
    -- Locale-sensitive lowercasing of individual UTF-8 bytes can corrupt accents.
    local msg = text:gsub("[A-Z]+", string.lower)
    local reset = msg:find("placed at their bases",1,true)
    if not reset and not msg:find("%f[%a]flags?%f[%A]") and not msg:find("%f[%a]drapeaux?%f[%A]") then return end
    confirm = nil
    if reset or msg:find("captured the",1,true) or msg:find("capturé le drapeau",1,true) then
        flags = { Alliance = "base", Horde = "base" }
        return
    end
    local owner
    if msg:find("alliance flag",1,true) or msg:find("drapeau de l'alliance",1,true) then owner = "Alliance"
    elseif msg:find("horde flag",1,true) or msg:find("drapeau de la horde",1,true) then owner = "Horde" end
    if not owner then flags = {} return end
    local state
    if msg:find("picked up",1,true) or msg:find("a été pris",1,true) then state = "held"
    elseif msg:find("dropped",1,true) or msg:find("lâché",1,true) then state = "ground"
    elseif msg:find("returned",1,true) or msg:find("rapporté",1,true) then state = "base" end
    flags[owner] = state
end

-- The click can arrive before the next signal refresh. Prefer its live phase
-- and keep the timer-based state when the client has no usable phase.
local function preparing(phase)
    return phase == 1 or phase == 2 or (phase ~= 3 and P.preparing)
end

function P:FlagState(action, phase)
    if self:CurrentMap() ~= "WSG" or (action ~= "efc" and action ~= "ffc") then return "unknown" end
    if self:IsPreview() then return "held" end
    if self.mapCode ~= "WSG" or not knownTeam() then return "unknown" end
    if preparing(phase) then return "base" end
    return flags[((action == "efc") == self.horde) and "Horde" or "Alliance"] or "unknown"
end

local actions = {
    allied = { "inc", "help", "clear" },
    fight = { "inc", "help", "clear", "attack" },
    enemy = { "attack" }, neutral = { "attack" },
    AV = { "inc", "help", "clear", "attack", "defend" },
    WSG = { "push", "guard" }, mid = { "hold", "mid", "cap" },
}

function P:Actions(index)
    local map = self:CurrentMap()
    if map == "WSG" then return actions.WSG end
    if not self.nodes[map] or not self.nodes[map][index] then return {} end
    if map == "AV" then return actions.AV end
    if map == "DS" and index == 5 then return actions.mid end
    -- With no reliable ownership observation, leave the decision to the caller.
    return actions[self:Control(index)] or actions.fight
end

local opening = {
    WSG = { "Stack mid at the start! Let's take control together!" },
    AB = { "1 Stables, 2 Mine, everyone else Blacksmith!", "1 Farm, 2 Lumber Mill, everyone else Blacksmith!" },
    DS = { "Secure our bases, then take mid together!" },
    AV = { "Together on Galv! Secure the towers, then Relief Hut.", "Together on Balinda! Secure the bunkers, then Aid Station." },
}
local localSay = { heal = "Could I get a heal, please?", dispel = "Could I get a dispel, please?" }
local lines = {
    help = "HELP %s! Reinforce now!", clear = "%s clear.", attack = "Attack %s!", defend = "Defend %s!",
    hold = "HOLD! Do not cap yet!", mid = "Take mid! Secure the next flag!", cap = "CAP NOW! Take the next flag!",
    guard = "Protect our flag carrier!", push = "Go offense! Take their flag!",
}
local bands = { ["1-2"]="1–2", ["3-5"]="3–5", ["5-10"]="5–10", ["10+"]="10+" }
local function amount(value, exact)
    if type(value) == "string" then
        if not exact then
            local band = bands[(value:gsub("–","-"))]
            if band then return band end
        end
        if not value:match("^%d%d?$") then return end
        value = tonumber(value)
    end
    if type(value) == "number" and value >= 1 and value <= 40 and value % 1 == 0 then return tostring(value) end
end

function P:Describe(action, index, count, reinforcements, phase)
    local map = self:CurrentMap()
    if not opening[map] then return nil, "Unsupported battleground." end
    if localSay[action] then return localSay[action] end
    if action == "opening" then
        if opening[map][2] and not knownTeam() then return nil, "Team unknown." end
        return self.horde and opening[map][2] or opening[map][1]
    end
    if map == "WSG" then
        if not knownTeam() then return nil, "Team unknown." end
        if action == "push" then
            if self:FlagState("efc", phase) == "held" then return "Go offense! Intercept the EFC!" end
            if self:FlagState("ffc", phase) == "base" then return lines.push end
            return "Go offense together!"
        end
        if action == "guard" then return lines.guard end
        local node = self.nodes.WSG[index]
        if (action == "efc" or action == "ffc") and node then
            return (action == "efc" and "EFC " or "Support our FC ") .. node.preposition .. " " .. self:NodeName(index) .. "!"
        end
        return nil, "Choose a flag position."
    end
    local allowed
    for _,key in ipairs(self:Actions(index)) do if key == action then allowed = true break end end
    if not allowed then return nil, "Check the selected objective." end
    local name = self:NodeName(index)
    if action == "inc" then
        local incoming, extra = amount(count), ""
        if not incoming then return nil, "Choose a range or 1–40 enemies." end
        if reinforcements ~= nil and reinforcements ~= "" and reinforcements ~= 0 and reinforcements ~= "0" then
            local n = amount(reinforcements, true)
            if not n then return nil, "Choose 1–40 reinforcements." end
            extra = ", send " .. n
        end
        return name .. " - " .. incoming .. " incoming" .. extra .. "!"
    end
    return lines[action]:format(name)
end

-- Practice cannot consume live slots. Switching maps or testing cannot refill them.
local practice, live = {}, {}
function P:Budget()
    local used = self:IsPreview() and practice or live
    local now = GetTime()
    while used[1] and now >= used[1] do table.remove(used, 1) end
    return 2 - #used, #used >= 2 and used[1] - now or 0
end

local function teamChannel(action)
    local category = LE_PARTY_CATEGORY_INSTANCE
    if not category or read(IsInGroup, category) ~= true then return end
    -- An ambiguous group must never route a warning into a home raid.
    if (action == "help" or action == "opening") and LE_PARTY_CATEGORY_HOME
        and read(IsInGroup, LE_PARTY_CATEGORY_HOME) == false and read(IsInRaid, category) == true
        and read(UnitIsGroupLeader, "player", category) == true then
        return "RAID_WARNING"
    end
    return "INSTANCE_CHAT"
end

-- Only a current user action enters this function. No event, delayed dispatch,
-- automatic resend, user-provided chat text or fallback to party/guild chat.
function P:Call(action, index, count, reinforcements, owner)
    local map, rehearsal = self:CurrentMap(), self:IsPreview()
    local used = rehearsal and practice or live
    local previous = confirm
    confirm = nil
    local phase
    if not rehearsal then
        if not map or map ~= self.mapCode or self:LiveMap() ~= map or self.completed then
            return false, "No active battleground."
        end
        phase = read(C_PvP and C_PvP.GetActiveMatchState)
        if phase == 4 or phase == 5 then return false, "Match has ended." end
        local warmup = preparing(phase)
        if action == "opening" and not warmup then return false, "Opening has ended." end
        if warmup and action ~= "opening" then return false, "Wait for the start." end
        dirty = true
        if action == "inc" and owner and owner ~= self:Control(index) then
            return false, "Check the selected objective."
        end
    end
    local text, reason = self:Describe(action, index, count, reinforcements, phase)
    if not text then return false, reason end
    local left, wait = self:Budget()
    if left <= 0 then return false, ("Ready in %.1fs"):format(wait) end
    if rehearsal then
        used[#used+1] = GetTime() + 5
        return true, text, "PREVIEW"
    end
    if action == "efc" or action == "ffc" or action == "guard" then
        local key = action == "efc" and "efc" or "ffc"
        local state = self:FlagState(key, phase)
        if state == "base" then return false, "Flag at base." end
        if state == "ground" then return false, "Flag on ground." end
        if state == "unknown" and not (previous and previous.action == action and previous.index == index
            and previous.horde == self.horde and previous.untilTime > GetTime()) then
            confirm = { action = action, index = index, horde = self.horde, untilTime = GetTime()+3 }
            return false, key == "efc" and "EFC seen? Click again." or "Our FC seen? Click again."
        end
    end
    local channel = localSay[action] and "SAY" or teamChannel(action)
    if not channel then return false, "No instance channel." end
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if type(send) ~= "function" then return false, "Chat unavailable." end
    -- Consume a slot at the attempt. A nil API return is not proof of delivery.
    used[#used+1] = GetTime()+5
    local ok, result = pcall(send, text, channel)
    if not ok or not readable(result) or result == false then return false, "Chat blocked. No retry." end
    return true, text, channel
end

function P:InitCalls()
    if self.callObserver then return end
    local frame = CreateFrame("Frame")
    self.callObserver = frame
    local system = { CHAT_MSG_BG_SYSTEM_ALLIANCE=true, CHAT_MSG_BG_SYSTEM_HORDE=true, CHAT_MSG_BG_SYSTEM_NEUTRAL=true }
    for event in pairs(system) do pcall(frame.RegisterEvent, frame, event) end
    for _,event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "PVP_MATCH_ACTIVE",
        "PVP_MATCH_COMPLETE", "AREA_POIS_UPDATED", "UPDATE_UI_WIDGET" }) do
        pcall(frame.RegisterEvent, frame, event)
    end
    frame:SetScript("OnEvent", function(_, event, value)
        if system[event] then
            if P.mapCode ~= "WSG" then return end
            flagUpdate(value)
        elseif event == "AREA_POIS_UPDATED" then
            if not worldMap[P.mapCode] then return end
            dirty = true
        elseif event == "UPDATE_UI_WIDGET" then
            if P.mapCode ~= "DS" or not readable(value) or type(value) ~= "table"
                or not readable(value.widgetID) or value.widgetID ~= 7860 then return end
            dirty = true
        else
            flags, confirm, dirty = {}, nil, true
            return
        end
        if not P:IsPreview() then P:Refresh() end
    end)
end
