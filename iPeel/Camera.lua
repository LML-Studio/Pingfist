-- One user request, one native screenshot. The unparented worker keeps
-- running while the game's UI is hidden. No CVar, saved view or zoom edits.
local _, P = ...
local F = P.Phone
local worker, shot, countdown, recovery, overlay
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
    if overlay then overlay:Hide() end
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
        -- Let the client finish drawing and saving before moving the view.
        if now<s.releaseAt then return end
        if s.saved then return finish("Screenshot saved.",true) end
        if not s.released and (not s.retry or now>=s.retry) then
            s.released=restore(s)
            s.retry=now+.5
        end
        if now>=s.timeout then finish("No confirmation. Check Screenshots.") end
        return
    end
    if not current() or not F.root:IsShown() then return F:CancelCamera() end
    if s.phase=="count" then
        if shown()~=false then return F:CancelCamera() end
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
        overlay:Hide()
        s.phase="blank"
        -- Leave one clean frame between the countdown and the capture.
        return
    end
    if s.phase=="blank" then
        if shown()~=false then return F:CancelCamera() end
        local reason=blocked(s.selfie)
        if reason then return finish(reason) end
        s.stamp=read(date,"%H:%M:%S") or "This session"
        s.phase,s.timeout,s.releaseAt="requested",now+3,now+1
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
        if shot.saved then return end
        if event=="SCREENSHOT_SUCCEEDED" then
            shot.saved=true
            shot.message="Screenshot saved."
            if GetTime()>=shot.releaseAt then finish(shot.message,true) end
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
    if not overlay then
        overlay=CreateFrame("Frame")
        overlay:Hide()
        overlay:SetFrameStrata("DIALOG")
        overlay:SetSize(230,134)
        overlay:SetPoint("TOP",UIParent,"TOP",0,-42)
        countdown=P.label(overlay,"",0,0,230,82,70,"ffffff")
        countdown:SetShadowOffset(1,-2)
        local cancel=CreateFrame("Button",nil,overlay)
        P.at(cancel,53,88,124,40)
        local bg=cancel:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetTexture(F.path.."Row.tga")
        bg:SetVertexColor(.08,.13,.21,.85)
        P.label(cancel,"Cancel",0,0,124,40,18,"ffffff")
        cancel:SetScript("OnClick",function() F:CancelCamera() end)
    end
    local request={at=GetTime()+3,phase="count",number=3,selfie=selfie,turn=FlipCameraYaw,visibility=SetUIVisibility}
    local armed=pcall(C_Timer.After,8,function()
        if shot==request then finish("Capture timed out. Check Screenshots.") end
    end)
    if not armed then return F:Toast("Recovery timer unavailable.") end
    shot=request
    worker:SetScript("OnUpdate",guardedWatch)
    request.hidden=true
    local result,ok=read(request.visibility,false)
    if not ok or result==false or shown()~=false then return finish("Could not hide the UI.") end
    if selfie then
        local moved,accepted=read(request.turn,180)
        if not accepted or moved==false then return finish("Automatic turn unavailable.") end
        request.turned=true
    end
    countdown:SetText("3")
    overlay:Show()
    F.captureOverlay=overlay
    F.captureNumber=countdown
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
        self:Text(24,138,328,137,counting and tostring(shot.number) or "Saving",counting and 104 or 42,
            self.accent,"CENTER")
        self:Text(26,289,324,34,counting and "Hold still until the UI returns." or "Waiting for WoW",18,self.fg,"CENTER")
        if counting then
            self:Button(42,409,292,52,"Cancel",function() self:CancelCamera() end)
            self:Text(19,483,338,47,"If combat starts, use your Toggle UI key to bring the HUD back.",15,self.dim,"CENTER")
        end
        return
    end
    self:Icon("camera",148,103,80)
    self:Text(24,205,328,34,selfie and "Front view" or "Current view",26,self.fg,"CENTER")
    self:Text(25,252,326,25,selfie and "Start directly behind your character." or "Frame the scene with your mouse.",17,self.fg,"CENTER")
    self:Text(25,279,326,25,selfie and "The camera turns 180 degrees and back." or "Your camera stays where you put it.",16,self.dim,"CENTER")
    self:Text(25,306,326,26,"The UI hides for the countdown.",16,self.dim,"CENTER")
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

-- The client has no directory reader. A player may convert selected
-- screenshots locally while WoW is closed. Original files stay untouched.
local gallery=P.LocalPhotos or {}
local offset,index,fill=0,1,false
local function texture(i)
    return P.media.."Local\\"..gallery[i].key..".tga"
end
local function crop(pic,ratio,target)
    local w,h=math.min(1,target/ratio),math.min(1,ratio/target)
    pic:SetTexCoord((1-w)/2,(1+w)/2,(1-h)/2,(1+h)/2)
end
F:Register("photo",function(self)
    if not gallery[index] then return self:Open("photos") end
    self:Title(index.." of "..#gallery,function() self:Open("photos") end)
    local item=gallery[index]
    local w,h=376,540
    if not fill then
        w=math.min(w,h*item.ratio)
        h=w/item.ratio
    end
    self:Box(0,12,376,544,"050911")
    local pic=self:Image((376-w)/2,14+(540-h)/2,w,h,texture(index))
    if fill then crop(pic,item.ratio,376/540) end
    local function step(d)
        index=math.min(#gallery,math.max(1,index+d))
        self:Refresh()
    end
    self:Swipe(self:Button(0,12,376,544,"",function() fill=not fill self:Refresh() end,false),function(dx,dy)
        if -dy>55 and math.abs(dx)<-dy then self:Open("photos")
        elseif math.abs(dx)>52 then step(dx>0 and -1 or 1) end
    end)
    self:Text(0,564,376,27,item.stamp,16,nil,"CENTER")
    self:Button(5,605,98,44,"Previous",function() step(-1) end,false,self.accent)
    self:Button(110,605,156,44,fill and "Fit image" or "Fill screen",function() fill=not fill self:Refresh() end)
    self:Button(273,605,98,44,"Next",function() step(1) end,false,self.accent)
end)
F:Register("importHelp",function(self)
    self:Title("Import photos",function() self:Open("photos") end)
    self:Icon("photos",16,22,62)
    self:Text(94,23,263,32,"From WoW to Photos",21)
    self:Text(94,57,264,22,"A private roll on this computer",15,self.dim)
    local tips={
        {"Keep the originals","Your shots are in Screenshots. Reloading the UI cannot import them."},
        {"Close the game","Run Camera Roll.pyw in the iPeel tools folder. Choose up to 20 WoW screenshots."},
        {"Open Photos next login","The latest 20 imports appear here for all characters on this computer."},
    }
    for i,row in ipairs(tips) do
        local top=118+130*(i-1)
        self:Box(10,top,356,120)
        self:Text(26,top+10,317,30,i.."   "..row[1],18,self.accent)
        self:Text(26,top+44,315,65,row[2],16)
    end
    self:Button(11,546,354,56,"Back to Photos",function() self:Open("photos") end)
end)
F:Register("photos",function(self)
    self:Title("Photos")
    self:Text(9,10,355,36,"Camera roll",25)
    self:Button(193,7,175,38,"Import help",function() self:Open("importHelp") end,self.card,self.accent)
    if #gallery>0 then
        local function scroll(d)
            offset=math.min(6*math.floor((#gallery-1)/6),math.max(0,offset+d*6))
            self:Refresh()
        end
        for i=offset+1,math.min(offset+6,#gallery) do
            local n=i-offset-1
            local x,y=7+n%3*122,58+math.floor(n/3)*103
            crop(self:Image(x,y,118,99,texture(i)),gallery[i].ratio,118/99)
            local b=self:Button(x,y,118,99,"",function() index,fill=i,false self:Open("photo") end,false)
            b:EnableMouseWheel(true)
            b:SetScript("OnMouseWheel",function(_,d) scroll(d>0 and -1 or 1) end)
            self:Swipe(b,function(dx,dy)
                if math.abs(dy)>32 then scroll(dy>0 and 1 or -1)
                elseif math.abs(dx)>38 then scroll(dx<0 and 1 or -1) end
            end)
        end
        if #gallery>6 then
            self:Button(12,264,89,31,"Previous",function() scroll(-1) end,false,self.accent)
            self:Button(275,264,89,31,"Next",function() scroll(1) end,false,self.accent)
        end
        self:Text(109,264,158,31,(offset+1).." - "..math.min(offset+6,#gallery).." of "..#gallery,15,self.dim,"CENTER")
    else
        self:Icon("photos",156,83,64)
        self:Text(10,158,356,31,"No imports yet",19,nil,"CENTER")
        self:Text(11,191,354,67,"Your shots live in WoW's Screenshots folder. Import selected photos while the game is closed.",15,self.dim,"CENTER")
    end
    self:Text(10,300,360,25,"This login   /   Files saved by WoW",16,self.dim)
    if #roll==0 then self:Text(10,366,354,35,"No new captures",18,self.fg,"CENTER") end
    for i,item in ipairs(roll) do
        local y=329+(i-1)*37
        self:Box(9,y,358,34,self.card)
        self:Text(22,y,150,34,item.mode,17)
        self:Text(192,y,155,34,item.stamp,16,self.dim,"RIGHT")
    end
    self:Button(9,572,172,55,"Partner album",function()
        if self.apps.album then self:Open("album") end
    end)
    self:Button(193,572,174,55,"Open Camera",function() self:Open("camera") end,self.accent,INK,18)
end)
