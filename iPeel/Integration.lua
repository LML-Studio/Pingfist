-- One launcher, one set of controls. The collector owns its flyout and drag mode.
local ADDON, P = ...
local logo = P.media .. "Phone\\Key.tga"
local title = "|cffffda55iPeel|r   |cff82cfffTel'Abim Mobile|r"
local button, category, status, slash, started
local applied, deferred, queued, dragged

BINDING_HEADER_PINGFIST = "iPeel"
BINDING_NAME_PINGFIST_TOGGLE = "Toggle iPeel"
function Pingfist_Toggle()
    if started then P:Toggle() end
end

local function prefs()
    local db = P.db.minimap
    if type(db) ~= "table" then db = {}; P.db.minimap = db end
    local angle = db.minimapPos
    if type(angle) ~= "number" or not (angle >= 0 and angle < 360) then db.minimapPos = 225 end
    db.hide = db.hide == true
    return db
end

local function suiteLoaded()
    local check = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    if not check then return false end
    local pending, loaded = check("SMBHUD")
    if loaded ~= nil then return loaded end
    return pending
end

function P:LauncherVisible()
    return not prefs().hide
end

function P:LauncherSuppressed()
    if not suiteLoaded() then return false end
    -- Only an actual reparenting into this drawer indicates SMB collection.
    return not (button and SMBMinimapiconsPopup and button:GetParent() == SMBMinimapiconsPopup)
end

local function launcherStatus()
    if P.config and P.config:IsShown() then P:RefreshConfig() end
    if not status then return end
    if deferred then
        status:SetText(P.L("Launcher preference saved. Visibility updates after combat."))
    elseif not P:LauncherVisible() then
        status:SetText(P.L("Launcher hidden by preference."))
    elseif P:LauncherSuppressed() then
        status:SetText(P.L("Launcher paused while SMBHUD is active. Your preference is saved."))
    elseif not button then
        status:SetText(P.L("Launcher unavailable. Open iPeel here or use the key binding."))
    elseif button:GetParent() ~= Minimap then
        status:SetText(P.L("Launcher managed by a minimap collector."))
    else
        status:SetText(P.L("Launcher enabled. Check the addon drawer if your UI groups icons."))
    end
end

-- Never save a temporary suppression to the player's hide flag. Avoid calling
-- LibDBIcon:Show/Refresh, which also moves the button out of a collector's grid.
function P:RefreshLauncher()
    if not button then return end
    if InCombatLockdown() then deferred = true; return end
    deferred = false
    local wanted = self:LauncherVisible() and not self:LauncherSuppressed()
    if wanted ~= applied or (not wanted and button:IsShown()) then
        applied = wanted
        if wanted then button:Show() else button:Hide() end
    end
    launcherStatus()
end

function P:SetLauncherVisible(show)
    prefs().hide = not show
    self:RefreshLauncher()
    if deferred or not button then launcherStatus() end
end

local function refreshSoon()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = false
        P:RefreshLauncher()
    end)
end

local function tooltip(tip)
    tip:AddLine(title)
    tip:AddLine(P.L("Left click: toggle    Right click: settings"), 1, 1, 1)
    if button and button:GetParent() == Minimap then
        tip:AddLine(P.L("Drag to move around the minimap."), 1, .84, .28)
    end
    tip:AddLine(slash and (slash .. " icon   •   " .. slash .. " reset") or P.L("Options > AddOns > iPeel"), .5, .88, 1)
end

local function clicked(_, key)
    if dragged then return end
    if key == "LeftButton" then P:Toggle()
    elseif key == "RightButton" then P:Config() end
end

local function brokerButton(db)
    if not (LibStub and LibStub.GetLibrary) then return end
    local data = LibStub:GetLibrary("LibDataBroker-1.1", true)
    local icons = LibStub:GetLibrary("LibDBIcon-1.0", true)
    if not (data and data.NewDataObject and icons and icons.GetMinimapButton and icons.Register) then return end
    if icons:GetMinimapButton(ADDON) then return end
    local source = data:NewDataObject(ADDON, {
        type = "launcher", label = ADDON, icon = logo,
        OnClick = clicked, OnTooltipShow = tooltip,
    })
    if not source then return end
    -- LibDBIcon also supports a second button in the addon compartment.
    -- This launcher exclusively uses the minimap and the player's collector.
    db.showInCompartment, db.lock = nil, nil
    icons:Register(ADDON, source, db)
    return icons:GetMinimapButton(ADDON)
end

-- A named 32px child with .icon is discoverable without LibDBIcon. EllesmereUI
-- filters names beginning with "Pin" as map POIs. Use the device name
-- and its standard _MinimapButton suffix so the drawer label is iPeel.
local function place(b)
    if b:GetParent() ~= Minimap or InCombatLockdown() then return end
    local a = math.rad(prefs().minimapPos)
    local x, y = math.cos(a), math.sin(a)
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then
        local edge = math.max(math.abs(x), math.abs(y))
        x, y = x / edge, y / edge
    end
    b:ClearAllPoints()
    b:SetPoint("CENTER", Minimap, "CENTER", x * (Minimap:GetWidth()/2 + 4), y * (Minimap:GetHeight()/2 + 4))
end

local function nativeButton()
    local b = CreateFrame("Button", "iPeel_MinimapButton", Minimap)
    b:SetSize(32, 32)
    b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexture(logo)
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnClick", clicked)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        tooltip(GameTooltip)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    local function move(self)
        if self:GetParent() ~= Minimap or InCombatLockdown() then
            self:SetScript("OnUpdate", nil)
            return
        end
        local x, y = GetCursorPosition()
        local cx, cy = Minimap:GetCenter()
        if not cx or not cy then return end
        local scale = Minimap:GetEffectiveScale()
        prefs().minimapPos = math.deg(math.atan2(y / scale - cy, x / scale - cx)) % 360
        place(self)
    end
    b:SetScript("OnDragStart", function(self)
        if self:GetParent() ~= Minimap or InCombatLockdown() then return end
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        self:SetScript("OnUpdate", move)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    place(b)
    return b
end

local function installLauncher()
    if button or not Minimap then return end
    if InCombatLockdown() then deferred = true; return end
    local db = prefs()
    -- A stale or partial third-party library must not break slash/settings.
    local ok, b = pcall(brokerButton, db)
    if ok then button = b end
    if not button then
        if _G["LibDBIcon10_" .. ADDON] or _G.iPeel_MinimapButton then return end
        button = nativeButton()
    end
    -- A fresh mouse press resets the guard even if a collector replaced DragStop.
    button:HookScript("OnMouseDown", function() dragged = false end)
    button:HookScript("OnDragStart", function() dragged = true end)
    button:HookScript("OnDragStop", function()
        C_Timer.After(0, function() dragged = false end)
    end)
    button:HookScript("OnShow", function(self)
        if applied == false then refreshSoon() end
    end)
    -- A flyout can defer Hide while its grid is open. Retry only after the
    -- parent closes, without changing the collector's hooks or layout.
    button:HookScript("OnHide", function(self)
        if applied == false and self:IsShown() and self:GetParent() ~= Minimap then
            applied = nil
            refreshSoon()
        end
    end)
    hooksecurefunc(button, "SetParent", refreshSoon)
    P:RefreshLauncher()
end

local function slashTaken(key, cmd)
    local upper = cmd:upper()
    if SlashCmdList[key] or _G["SLASH_" .. key .. "1"]
        or (hash_SlashCmdList and hash_SlashCmdList[upper])
        or (hash_ChatTypeInfoList and hash_ChatTypeInfoList[upper])
        or (hash_EmoteTokenList and hash_EmoteTokenList[upper])
        or (IsSecureCmd and IsSecureCmd(upper)) then return true end
    -- Pending aliases have not yet been imported into Blizzard's hash tables.
    for id in pairs(SlashCmdList) do
        local i = 1
        while type(_G["SLASH_" .. id .. i]) == "string" do
            if _G["SLASH_" .. id .. i]:upper() == upper then return true end
            i = i + 1
        end
    end
end

local function command(text)
    local cmd, extra = text:lower():match("^%s*(%S*)%s*(.-)%s*$")
    local phone=P.Phone
    if cmd == "" then P:Toggle()
    elseif cmd=="whatsnew" and P.ShowWhatsNew then P:ShowWhatsNew()
    elseif cmd=="phone" then phone:Switch(true)
    elseif cmd=="compact" then phone:Switch(false)
    elseif phone.active and (cmd=="factions" or cmd=="equestfax") then phone:Open("reputation")
    elseif phone.active and cmd=="apps" then phone:Open("media")
    elseif P.AppCommand and (cmd=="taxi" or cmd=="soulber" or cmd=="doughdash") then
        P:AppCommand(cmd=="taxi" and "soulber" or cmd,extra)
    elseif phone.active and cmd=="kektok" then phone:Open("wartalk")
    elseif phone.active and cmd=="spotifight" then phone:Open("music")
    elseif phone.active and cmd=="bonkbay" then phone:Open("craft")
    elseif phone.active and cmd=="clamcents" then phone:Open("bank")
    elseif phone.active and cmd=="dailycrit" then phone:Open("news")
    elseif phone.active and phone.apps[cmd] then phone:Open(cmd)
    elseif phone.active and (cmd=="test" or cmd=="alert" or cmd=="ko" or cmd=="guide" or cmd=="pickups" or cmd=="index" or cmd=="opening" or cmd=="range") then
        if cmd=="index" or cmd=="opening" then phone:Open(cmd=="index" and "map" or "call")
        else P:Print("Phone mode uses live data. Use /ipeel compact for legacy tools.") end
    elseif cmd == "alert" and P.TestAlert then
        if not P.db.hudEnabled then P:Config() return end
        if not P.board:IsVisible() then P:Open() end
        P:TestAlert()
    elseif cmd == "config" then P:Config()
    elseif cmd == "messages" then P:OpenMessages()
    elseif cmd=="index" or cmd=="pickups" or cmd=="opening" then
        if not P.board:IsVisible() then P:Open() end
        if P.db.locked then P:ShowField(cmd=="pickups" and "bonus" or cmd=="opening" and "plan" or "names")
        else P:Print("Lock layout") end
    elseif cmd=="mix" then P:ShowMixer()
    elseif cmd == "guide" or cmd == "news" then P:ShowGuide(cmd=="guide",true)
    elseif cmd == "stats" then
        if extra == "demo" then P:DemoReport() else P:ShowLobby() end
    elseif cmd == "coverage" and P.KillCoverage then
        local s=P:KillCoverage()
        P:Print(("K.O.  %s  /  %s  •  Events %s  •  Score %s  •  Stats %s  •  HUD %s  •  FX %s  •  Masked %s")
            :format(s.map or "N/A",s.phase or "?",s.events or "?",s.card or "?",s.stat or "?",s.total or "?",s.effects or "?",s.reasons or "?"))
    elseif cmd == "range" then
        local title,detail=P:PressureText()
        P:Print(title.."    /    "..detail)
    elseif cmd == "ko" then P:TestKO()
    elseif cmd == "reset" then P:Reset()
    elseif cmd == "lock" or cmd == "unlock" then P:SetLocked(cmd == "lock")
    elseif cmd == "icon" then
        P:SetLauncherVisible(not P:LauncherVisible())
        P:Print(deferred and "Launcher preference saved. Visibility updates after combat."
            or not P:LauncherVisible() and "Launcher hidden." or P:LauncherSuppressed()
            and "Launcher enabled, paused while SMBHUD is active." or "Launcher enabled.")
    elseif cmd == "test" and (extra == "" or extra == "ab" or extra == "wsg" or extra == "ds" or extra == "av") then
        P:Preview(extra == "" and "AB" or extra:upper())
    elseif phone.active then
        P:Print(slash .. "  phone | compact | whatsnew | messages | call | map | stats | match | camera | clock | apps | kektok | spotifight | taxi | doughdash | bonkbay | clamcents | dailycrit | radio | equestfax | settings")
    else
        P:Print(slash .. "  phone | compact | config | alert | messages | stats [demo] | index | pickups | opening | mix | guide | news | range | coverage | lock | unlock | reset | icon | ko | test [AB, WSG, DS, AV]")
    end
end

local function installSlash()
    for _, cmd in ipairs({ "/ipeel", "/ipeelui", "/pingfist", "/pingfistui" }) do
        local key = cmd:sub(2):upper()
        if not slashTaken(key, cmd) then
            _G["SLASH_" .. key .. "1"] = cmd
            SlashCmdList[key] = command
            if not slash then
                slash,P.slash=cmd,cmd
                if cmd~="/ipeel" then P:Print(P.L("Command in use. Use %s instead."):format(cmd)) end
            end
        end
    end
    if slash then return end
    P:Print("Command in use. Open iPeel from Options > AddOns or assign a key binding.")
end

local function installPage()
    if category or not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame", nil, UIParent)
    panel:Hide()
    local art = panel:CreateTexture(nil, "ARTWORK")
    art:SetTexture(logo)
    art:SetSize(52, 52)
    art:SetPoint("TOPLEFT", 22, -20)
    local function row(y, font, text)
        local line = panel:CreateFontString(nil, "OVERLAY", font)
        line:SetPoint("TOPLEFT", 24, y)
        line:SetPoint("TOPRIGHT", -24, y)
        line:SetJustifyH("LEFT")
        line:SetText(P.L(text))
        return line
    end
    local name = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    name:SetPoint("LEFT", art, "RIGHT", 14, 0)
    name:SetText(title)
    row(-88, "GameFontHighlight", slash and (P.L("Toggle with %s or assign a key under Key Bindings."):format(slash)) or "Assign a shortcut under Key Bindings.")
    -- The house panels are independently owned by UIParent. Leave native dialogs
    -- and unapplied Settings edits untouched when launching or reopening.
    local function action(y, text, fn)
        local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        b:SetPoint("TOPLEFT", 24, y)
        b:SetSize(270, 32)
        b:SetText(P.L(text))
        b:SetScript("OnClick", fn)
    end
    action(-126, "Open iPeel", function() P:Open() end)
    action(-166, "iPeel settings", function() P:Config() end)
    action(-206, "Recover panel positions", function() P:Reset() end)
    action(-246, "Toggle minimap launcher", function() P:SetLauncherVisible(not P:LauncherVisible()) end)
    action(-291, "Use iPeel phone", function() P.Phone:Switch(true) end)
    action(-332, "Use compact panel", function() P.Phone:Switch(false) end)
    status = row(-384, "GameFontHighlight", "")
    panel:SetScript("OnShow", launcherStatus)
    category = Settings.RegisterCanvasLayoutCategory(panel, ADDON)
    Settings.RegisterAddOnCategory(category)
end

function P:InitIntegration()
    if started then return end
    started = true
    BINDING_NAME_PINGFIST_TOGGLE=P.L("Toggle iPeel")
    self:FieldBindings()
    title=title:gsub("Battlegrounds",P.L("Battlegrounds"))
    installSlash()
    if P.AppCommand and P.Mobility.ready then
        for _,app in ipairs({"taxi","soulber","doughdash"}) do
            local id,alias="IPEEL_"..app:upper(),"/"..app
            if not slashTaken(id,alias) then
                _G["SLASH_"..id.."1"]=alias
                SlashCmdList[id]=function(msg) P:AppCommand(app=="taxi" and "soulber" or app,msg) end
            end
        end
    end
    installLauncher()
    installPage()
    local events = CreateFrame("Frame")
    events:RegisterEvent("ADDON_LOADED")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent", function(_, event, name)
        if event == "ADDON_LOADED" then
            if not category then installPage() end
            if name == "SMBHUD" then refreshSoon() end
        elseif event == "PLAYER_ENTERING_WORLD" or deferred then
            installLauncher()
            P:RefreshLauncher()
        end
    end)
end
