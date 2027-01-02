-- Fallback is entered explicitly. Only one view can authorize a call.
local _,P=...
local F=P.Phone
local open,close,toggle,reset,lock,preview,flow=P.Open,P.Close,P.Toggle,P.Reset,P.SetLocked,P.Preview,P.Reflow
function F:Switch(phone)
    if self.FieldLocked and self:FieldLocked() then self:Toast("Switch views after combat.") return end
    if not self.db or type(self.db.version)=="number" and self.db.version>1 then
        P:Print("Newer phone data found. Update iPeel to use this profile.")
        return
    end
    P:CancelConfirm()
    P:CancelCount()
    P:ClearAlert()
    P.config:Hide()
    P:ClearEffects()
    if P.guide then P.guide:Hide() P.guide.pending=false end
    if not phone then
        if self.active then self:Off() end
        self.db.off=nil
        self.db.compact=true
        self.active=false
        if self.SyncFieldDeck then self:SyncFieldDeck(nil) end
        P:EditKO()
        if P.mapCode and not P.completed then open(P)
        else P:Config() P:Print("Compact mode. Use /ipeel phone to return.") end
    else
        P.board:Hide()
        P.dock:Hide()
        P.demo=nil
        P.heading=nil
        P.pressure=nil
        self.db.compact=false
        self.db.off=nil
        P.db.hudEnabled=true
        if not self.root then self:Start() end
        self.active=true
        if self.SyncFieldDeck then self:SyncFieldDeck(P:LiveMap()) end
        P:EditKO()
        self:Home()
    end
    P:FieldBindings()
    P:ProbeEvents()
    P:RefreshConfig()
end
function P:Open(resume)
    if not F.active then return open(self,resume) end
    if not self.db.hudEnabled then return self:Config() end
    F:Home()
end
function P:Close()
    if not F.active then return close(self) end
    F:Off()
end
function P:Toggle()
    if not F.active then return toggle(self) end
    if F.mode=="awake" then F:Dock() else self:Open() end
end
function P:SetLocked(value)
    if not F.active then return lock(self,value) end
    self.db.locked=not not value
    F:ResetRoutes()
    if self.db.hudEnabled then
        if F.mode=="dock" then F:Refresh() else F:Home() end
    end
    self:RefreshConfig()
end
function P:Preview(code)
    if not F.active then return preview(self,code) end
    self:Print("Practice is available in compact mode only. Use /ipeel compact.")
end
function P:Reflow()
    flow(self)
    if F.active then F:Place() end
end
function P:Reset()
    if F.active then F:ResetLayout() end
    reset(self)
end
F:Init(function(self)
    local frame=CreateFrame("Frame")
    local suspended
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("PLAYER_LEAVING_WORLD")
    frame:SetScript("OnEvent",function(_,event)
        -- Compact mode can span a loading screen. Keep the world state fresh
        -- even when the phone has no active screen to redraw.
        F.entered=event=="PLAYER_ENTERING_WORLD"
        if not F.active then return end
        if event=="PLAYER_ENTERING_WORLD" then
            F:Deliver()
            -- Delivery or a field transition may already have rebuilt the controls.
            local stale=suspended==F.generation
            suspended=nil
            if F.mode~="awake" or not F.root:IsShown() or F.cover:IsShown() then return end
            -- A loading screen invalidates timers and touch handlers. Redraw
            -- the visible page without requesting another Taxi search.
            local redraw=F.app=="wartalk" or F.app=="soulber" or F.app=="doughdash"
                or F.app=="home" or F.app=="map" or F.app=="music"
                or F.app=="bank" or F.app=="news" or F.app=="craft"
            if redraw or (stale and F.app=="radio") then F:Refresh()
            elseif stale and F.app=="messages" and F.messageScroll then F:ResumeMessages()
            elseif stale and F.app=="camera" then F:ResumeCamera()
            end
        else
            if F.SuspendApps then F:SuspendApps() end
            if F.app=="wartalk" then F:InterruptKekTap() end
            F:ResetRoutes()
            if F.app=="radio" then
                -- Radio tracks the selected report across consecutive draws.
                -- Cancel the press now and let the return draw advance its generation.
                F:Interrupt()
            else
                F:Blur()
                F.generation=F.generation+1
            end
            suspended=F.generation
            F.powerStart=nil
            if F.dragging then F.root:StopMovingOrSizing() F.dragging=nil F:Place() end
        end
    end)
    -- Escape uses an independent proxy so a viewer can return to its app
    -- without flashing the phone, stealing a text field, or closing a popup.
    local proxy=CreateFrame("Frame","iPeelEscape",UIParent)
    proxy:Hide()
    table.insert(UISpecialFrames,"iPeelEscape")
    proxy:SetScript("OnHide",function()
        if F.active and F.mode=="awake" and F.root:IsVisible() then
            if F.cover:IsShown() then F:Home() else F:Back() end
            C_Timer.After(0,function()
                if F.active and F.mode=="awake" then proxy:Show() end
            end)
        end
    end)
    self.escape=proxy
end)
