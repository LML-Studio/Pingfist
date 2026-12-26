local addon,P=...
local bus=CreateFrame("Frame")
local previous,previousWarmup

function P:OnSignals()
    local code=self.mapCode
    if self.guide and self.guide:IsShown() then self:GuideCheck() end
    if code~=previous then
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
    P:InitLobby()
    P:InitSettings()
    P:InitCalls()
    P:InitSignals()
    P:InitIntegration()
    P:RefreshConfig()
    if not P.db.locked then P:Open() end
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
    elseif event=="PLAYER_REGEN_DISABLED" then
        P:ClearFocusAction()
    elseif event=="PLAYER_LEAVING_WORLD" then
        P.entered=false
        P:ForgetFieldNotes()
        P:CancelConfirm()
        P:CancelCount()
        P:ClearEffects()
    else
        P:Reflow()
    end
end)
