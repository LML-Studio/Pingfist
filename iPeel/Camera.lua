-- One user request, one native screenshot. The unparented worker keeps
-- running while the game's UI is hidden. No CVar, saved view or zoom edits.
local _, P = ...
local F = P.Phone
local worker, shot, countdown, recovery
local roll, selfie = {}, false
local INK = "172033"

local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if not ok or (issecretvalue and issecretvalue(value)) or
        (canaccessvalue and not canaccessvalue(value)) then return end
    return value,true
end
local function outOfCombat()
    local locked,known=read(InCombatLockdown)
    return known and (locked==nil or locked==false)
end
local function shown()
    return read(UIParent.IsShown,UIParent)
end
local function current()
    return F.active and F.mode=="awake" and F.app=="camera"
end
local function available()
    return type(Screenshot)=="function" and type(SetUIVisibility)=="function" and
        UIParent and type(UIParent.IsShown)=="function" and type(InCombatLockdown)=="function" and
        C_Timer and type(C_Timer.After)=="function"
end
local function canTurn()
    return type(FlipCameraYaw)=="function" and type(GetCameraZoom)=="function"
        and type(IsMouselooking)=="function" and type(GetUnitSpeed)=="function"
end
local function blocked(turn)
    if not available() then return "Use the game's screenshot key." end
    if not outOfCombat() then return "Camera is unavailable in combat." end
    if P.invited then return "Check your queue invitation first." end
    if GetMaxBattlefieldID and GetBattlefieldStatus then
        local slots=read(GetMaxBattlefieldID)
        if type(slots)~="number" or not (slots>=0 and slots<=32) then return "Queue status unavailable." end
        for i=1,slots do
            local status,known=read(GetBattlefieldStatus,i)
            if not known or status=="confirm" then return "Check your queue invitation first." end
        end
    end
    if turn then
        local zoom=read(GetCameraZoom)
        local mousing,known=read(IsMouselooking)
        if not canTurn() then return "Automatic turn unavailable." end
        if type(zoom)~="number" or not (zoom>0) then return "Zoom out of first person." end
        if not known or mousing or read(GetUnitSpeed,"player")~=0 then return "Stand still and release the mouse." end
    end
end

-- A combat transition can prevent both native UI restoration and a camera
-- turn. Build this unparented, noninteractive notice before hiding anything.
local function buildRecovery()
    local panel=CreateFrame("Frame")
    panel:Hide()
    panel:SetFrameStrata("DIALOG")
    panel:SetSize(386,70)
    panel:SetPoint("BOTTOM",UIParent,"BOTTOM",0,182)
    panel:SetClampedToScreen(true)
    panel:EnableMouse(false)
    local bg=panel:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints(panel)
    bg:SetColorTexture(.04,.07,.13,.98)
    panel.title=P.label(panel,"",10,6,366,28,20,"FFCE55")
    panel.detail=P.label(panel,"",10,35,366,26,16,"FFFFFF")
    return panel
end
local function updateRecovery(s)
    if not s.hidden and not s.turned then
        recovery:Hide()
        return
    end
    if s.hidden then
        local key=read(GetBindingKey,"TOGGLEUI")
        local bound=type(key)=="string" and #key>0 and #key<=40 and not key:find("[|%c]")
        P.Fit(recovery.title,bound and "Press "..key.." to restore the UI" or "Use Toggle UI to restore the HUD",true)
        P.Fit(recovery.detail,"iPeel will retry when WoW allows it.",true)
    else
        P.Fit(recovery.title,"Camera turn pending",true)
        P.Fit(recovery.detail,"iPeel will restore the angle when allowed.",true)
    end
    recovery:Show()
end

-- Restore only changes that this request made. A new fight can block
-- visibility changes until PLAYER_REGEN_ENABLED. Never retry capture.
local function restore(s)
    if s.hidden then
        if shown()==false and outOfCombat() then
            read(s.visibility,true)
            if shown()==false then read(UIParent.Show,UIParent) end
        end
        if shown() then s.hidden=nil end
    end
    if s.turned and outOfCombat() then
        local result,ok=read(s.turn,-180)
        if ok and result~=false then s.turned=nil end
    end
    updateRecovery(s)
    return not s.hidden and not s.turned
end
local function finish(message,saved)
    local s=shot
    if not s then return end
    s.phase="restore"
    s.message=s.message or message
    if saved then s.saved=true end
    if not restore(s) then
        s.retry=GetTime()+.5
        return
    end
    shot=nil
    worker:SetScript("OnUpdate",nil)
    if s.saved then
        table.insert(roll,1,{stamp=s.stamp,mode=s.selfie and "Selfie" or "Scenery"})
        roll[7]=nil
        F:Sound("camera")
    end
    if current() then
        F:Refresh()
        F:Toast(s.message)
    elseif F.app=="photos" and F.mode=="awake" and F.active then
        F:Refresh()
    end
end
function F:CancelCamera()
    if not shot then return end
    -- After the request the game owns the file write. Navigation must still
    -- release the UI, but can't retract it or invent an unsuccessful result.
    if shot.phase=="requested" then shot.released=restore(shot)
    else finish("Capture canceled.") end
end

local function watch()
    local s=shot
    if not s then return end
    local now=GetTime()
    if s.phase=="restore" then
        if now>=s.retry then finish(s.message) end
        return
    end
    if s.phase=="requested" then
        -- Return the HUD immediately after the capture frame, even if the
        -- client never confirms a write. Events carry no filename or token.
        if not s.released and (not s.retry or now>=s.retry) then
            s.released=restore(s)
            s.retry=now+.5
        end
        if now>=s.timeout then finish("No confirmation. Check Screenshots.") end
        return
    end
    if not current() or not F.root:IsShown() then return F:CancelCamera() end
    if s.phase=="count" then
        if not shown() then return F:CancelCamera() end
        local n=math.max(0,math.ceil(s.at-now))
        if s.number~=n then
            s.number=n
            if countdown then countdown:SetText(tostring(n)) end
            if n==0 then s.zero=now end
            return
        end
        if n>0 or now-s.zero<.22 then return end
        local reason=blocked(s.selfie)
        if reason then return finish(reason) end
        s.phase="blank"
        s.hidden=true
        local result,ok=read(s.visibility,false)
        if not ok or result==false or shown()~=false then return finish("Could not hide the UI.") end
        if s.selfie then
            local moved,accepted=read(s.turn,180)
            if not accepted or moved==false then return finish("Automatic turn unavailable.") end
            s.turned=true
        end
        -- This OnUpdate completes with the UI hidden. The next frame may
        -- request the shot only if that hidden state still belongs to us.
        return
    end
    if s.phase=="blank" then
        if shown()~=false then return F:CancelCamera() end
        local reason=blocked(s.selfie)
        if reason then return finish(reason) end
        s.stamp=read(date,"%H:%M:%S") or "This session"
        s.phase,s.timeout="requested",now+2
        if countdown then countdown:SetText("") end
        local result,ok=read(Screenshot)
        if shot==s and (not ok or result==false) then finish("Screenshot request failed.") end
    end
end
local function guardedWatch()
    if not pcall(watch) then finish("Capture interrupted.") end
end
local function onEvent(_,event)
    if not shot then return end
    if event=="SCREENSHOT_SUCCEEDED" or event=="SCREENSHOT_FAILED" then
        if shot.phase~="requested" then return end
        if event=="SCREENSHOT_SUCCEEDED" then finish("Screenshot saved.",true)
        else finish("Screenshot failed.") end
    elseif event=="PLAYER_REGEN_ENABLED" then
        if shot.phase=="restore" then finish(shot.message) end
    else
        finish("Capture interrupted.")
    end
end
local function begin()
    if shot or not current() then return end
    local reason=blocked(selfie)
    if reason then return F:Toast(reason) end
    if not shown() then return end
    if not recovery then recovery=buildRecovery() end
    if not worker then
        worker=CreateFrame("Frame")
        worker:SetScript("OnEvent",onEvent)
        for _,event in ipairs({"SCREENSHOT_SUCCEEDED","SCREENSHOT_FAILED","PLAYER_REGEN_DISABLED",
            "PLAYER_REGEN_ENABLED","PLAYER_DEAD","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT"}) do
            pcall(worker.RegisterEvent,worker,event)
        end
    end
    local request={at=GetTime()+3,phase="count",number=3,selfie=selfie,turn=FlipCameraYaw,visibility=SetUIVisibility}
    local armed=pcall(C_Timer.After,6,function()
        if shot==request then finish("Capture timed out. Check Screenshots.") end
    end)
    if not armed then return F:Toast("Recovery timer unavailable.") end
    shot=request
    worker:SetScript("OnUpdate",guardedWatch)
    F:Refresh()
end

F:Register("camera",function(self)
    INK=self.db.theme=="Light" and "FFFFFF" or "172033"
    self:Title("Camera",function()
        self:CancelCamera()
        self:Home()
    end)
    self:Box(18,78,340,278,self.card)
    if shot then
        local counting=shot.phase=="count"
        self:Text(25,108,326,30,shot.selfie and "SELFIE" or "SCENERY",18,self.dim,"CENTER")
        countdown=self:Text(24,138,328,137,counting and tostring(shot.number) or "Saving",counting and 104 or 42,
            self.accent,"CENTER")
        self:Text(26,289,324,34,counting and "Hold still until the UI returns." or "Waiting for WoW",18,self.fg,"CENTER")
        if counting then
            self:Button(42,409,292,52,"Cancel",function() self:CancelCamera() end)
            self:Text(19,483,338,47,"If combat starts, use your Toggle UI key to bring the HUD back.",15,self.dim,"CENTER")
        end
        return
    end
    countdown=nil
    self:Icon("camera",148,103,80)
    self:Text(24,205,328,34,selfie and "Front view" or "Current view",26,self.fg,"CENTER")
    self:Text(25,252,326,25,selfie and "Start directly behind your character." or "Frame the scene with your mouse.",17,self.fg,"CENTER")
    self:Text(25,279,326,25,selfie and "The camera turns 180 degrees and back." or "Your camera stays where you put it.",16,self.dim,"CENTER")
    self:Text(25,306,326,26,"The game UI hides for the shot.",16,self.dim,"CENTER")
    self:Button(18,372,164,44,"Scenery",function()
        selfie=false
        self:Refresh()
    end,not selfie and self.accent or self.card,not selfie and INK or self.fg,18)
    self:Button(194,372,164,44,canTurn() and "Selfie" or "Selfie unavailable",function()
        if not canTurn() then return self:Toast("Frame yourself manually in Scenery.") end
        selfie=true
        self:Refresh()
    end,selfie and self.accent or self.card,selfie and INK or self.fg,18)
    if available() then
        self:Button(18,441,340,56,"Take photo   /   3s",begin,self.accent,INK,21)
        self:Text(16,509,344,35,"Out of combat. Saved by WoW to Screenshots.",15,self.dim,"CENTER")
    else
        self:Text(16,450,344,32,"Automatic capture unavailable",20,self.fg,"CENTER")
        self:Text(16,483,344,32,"Use the game's screenshot key.",17,self.dim,"CENTER")
    end
    self:Button(18,558,340,46,"Photos",function() self:Open("photos") end)
end)

F:Register("photos",function(self)
    INK=self.db.theme=="Light" and "FFFFFF" or "172033"
    self:Title("Photos")
    self:Icon("photos",155,77,66)
    self:Text(18,154,340,34,"Screenshots",26,self.fg,"CENTER")
    self:Text(10,193,356,24,"Open _forever_ / Screenshots on your PC.",16,self.dim,"CENTER")
    self:Text(10,219,356,24,"WoW cannot display saved files here.",16,self.dim,"CENTER")
    self:Text(20,266,336,24,"Recent captures this session",17,self.dim)
    if #roll==0 then self:Text(18,367,340,35,"No captures yet",20,self.fg,"CENTER") end
    for i,item in ipairs(roll) do
        local y=299+(i-1)*40
        self:Box(18,y,340,36,self.card)
        self:Text(31,y,147,36,item.mode,18)
        self:Text(191,y,154,36,item.stamp,17,self.dim,"RIGHT")
    end
    if self.apps.album then
        self:Button(18,555,166,51,"Partner album",function() self:Open("album") end)
        self:Button(192,555,166,51,"Open Camera",function() self:Open("camera") end,self.accent,INK,18)
        return
    end
    self:Button(18,560,340,48,"Open Camera",function() self:Open("camera") end,self.accent,INK,18)
end)
