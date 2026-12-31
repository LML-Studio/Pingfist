local addon,P=...
local bus=CreateFrame("Frame")
local previous,previousWarmup

function P:OnSignals()
    local code=self.mapCode
    if self.Phone and self.Phone.SyncFieldDeck then self.Phone:SyncFieldDeck(code) end
    if self.SyncPersonalPickups then self:SyncPersonalPickups() end
    if self.guide and self.guide:IsShown() then self:GuideCheck() end
    if self.Phone and self.Phone.active then
        if self.invited and self.Phone.mode=="awake" then self.Phone:Dock() end
        if code~=previous then
            self:ClearAlert()
            self:ForgetFieldNotes()
            self:CancelConfirm()
            self:CancelCount()
            self.Phone:RoutesChanged(true)
            if code and self.db.auto and self.db.hudEnabled and self.Phone.mode~="off" and not self.invited then self.Phone:Home() end
        else self.Phone:RoutesChanged() end
        previous=code
        self.Phone:UpdateHome(true)
        self:QueueUpdate()
        if self.config:IsShown() then self:RefreshConfig() end
        return
    end
    if code~=previous then
        if self.ClearAlert then self:ClearAlert() end
        self:ForgetFieldNotes()
        self:ClearEffects()
        self:CancelCount()
        self.demo=nil
        self.drawn=nil
        if code then
            if self.db.auto or not self.db.locked then self:Open(true)
            else self:Close() end
        elseif previous then
            self:Close()
        end
        previous=code
    end
    if previousWarmup~=self.preparing then
        self:CancelConfirm()
        self:CancelCount()
        previousWarmup=self.preparing
    end
    self:Refresh()
    self:QueueUpdate()
    if self.guide and self.guide.pending and not self.guide:IsShown() then self:GuideCheck() end
    if self.config:IsShown() then self:RefreshConfig() end
end

local function login()
    P:LoadDB()
    P:InitBoard()
    P:InitKO()
    P:InitSessionCheckpoint()
    P:InitLobby()
    P:InitSettings()
    P:InitCalls()
    if P.StartApps then P.Mobility.Guard(P.StartApps,P) end
    P:InitIntegration()
    P.Phone:Start()
    P:FieldBindings()
    P:InitSignals()
    if P.InitAlerts then P:InitAlerts() end
    P:RefreshConfig()
    if not P.db.locked and not P.Phone.active then P:Open() end
    P:InitGuide()
end

bus:RegisterEvent("PLAYER_LOGIN")
bus:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_LOGIN" then
        bus:UnregisterEvent(event)
        login()
        bus:RegisterEvent("UI_SCALE_CHANGED")
        bus:RegisterEvent("DISPLAY_SIZE_CHANGED")
        bus:RegisterEvent("PLAYER_LEAVING_WORLD")
        bus:RegisterEvent("PLAYER_REGEN_DISABLED")
        bus:RegisterEvent("PLAYER_REGEN_ENABLED")
        bus:RegisterEvent("PLAYER_ENTERING_WORLD")
    elseif event=="PLAYER_REGEN_ENABLED" or event=="PLAYER_ENTERING_WORLD" then
        if P.Phone.SyncFieldDeck then P.Phone:SyncFieldDeck(P:LiveMap()) end
    elseif event=="PLAYER_REGEN_DISABLED" then
        P:ClearFocusAction()
        P.Phone:Interrupt()
        if P.Phone.active and P.Phone.cover:IsVisible() then P.Phone:Home() end
    elseif event=="PLAYER_LEAVING_WORLD" then
        if P.Phone.SyncFieldDeck then P.Phone:SyncFieldDeck(nil) end
        if P.ClearAlert then P:ClearAlert() end
        if P.Phone.active then P.Phone:ResetRoutes() P.Phone.powerStart=nil end
        P.entered=false
        P:ForgetFieldNotes()
        P:CancelConfirm()
        P:CancelCount()
        P:ClearEffects()
    else
        P:Reflow()
    end
end)
