-- One user request, one native screenshot. The unparented worker keeps
-- running while the game's UI is hidden. No CVar, saved view or zoom edits.
local _, P = ...
local F = P.Phone
local worker, shot, countdown, recovery, overlay
local roll, selfie = {}, false
local optics=F.path.."Optics.tga"
local white,gold,ink="FFFFFF","FFDA55","080B11"
local function tile(t,x,y,w,h)
    t:SetTexCoord(x/256,(x+w)/256,y/256,(y+h)/256)
    return t
end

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
local function toggleKey()
    local key=read(GetBindingKey,"TOGGLEUI")
    if type(key)=="string" and #key>0 and #key<=40 and not key:find("[|%c]") then return key end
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
        local key=toggleKey()
        P.Fit(recovery.title,key and P.L("Press %s to restore the UI"):format(key) or P.L("Use Toggle UI to restore the HUD"),true)
        P.Fit(recovery.detail,"iPeel will retry when WoW allows it.")
    else
        P.Fit(recovery.title,"Camera turn pending")
        P.Fit(recovery.detail,"iPeel will restore the angle when allowed.")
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
function F:ResumeCamera()
    -- A pending capture owns its recovery and redraw until finish releases it.
    if not shot and current() then self:Refresh() end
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
            if shown() and current() then F:Refresh() end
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
            if n==2 or n==1 then F:Sound("tap") end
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
            shot.message="Saved to Screenshots. Import for Photos."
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
        overlay:SetSize(230,148)
        overlay:SetPoint("TOP",UIParent,"TOP",0,-28)
        overlay:EnableMouse(false)
        tile(P.art(overlay,"Phone\\Optics",70,0,90,90),128,192,64,64)
        countdown=P.label(overlay,"",70,0,90,90,60,white)
        -- The actual viewfinder is the whole game window. The marks and
        -- Cancel disappear together before the required clean frame.
        local guide=overlay:CreateTexture(nil,"BACKGROUND")
        guide:SetTexture(optics)
        tile(guide,192,128,64,64)
        guide:SetSize(118,118)
        guide:SetPoint("CENTER",UIParent,"CENTER")
        guide:SetAlpha(.8)
        local cancel=CreateFrame("Button",nil,overlay)
        P.at(cancel,0,99,230,46)
        local bg=cancel:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetTexture(F.path.."Row.tga")
        bg:SetVertexColor(.03,.04,.07,.94)
        overlay.cancelText=P.label(cancel,"Cancel",8,0,214,46,20,white)
        cancel:SetScript("OnMouseDown",function(b)
            b.request=shot
            b:SetAlpha(.7)
        end)
        cancel:SetScript("OnMouseUp",function(b) b:SetAlpha(1) end)
        cancel:SetScript("OnHide",function(b) b.request=nil b:SetAlpha(1) end)
        cancel:SetScript("OnClick",function(b)
            if shot and b.request==shot and shot.phase=="count" then F:CancelCamera() end
        end)
    end
    -- The hidden phone cannot handle Back. The player's own Toggle UI
    -- binding cancels before the request, including on the clean frame.
    local key=toggleKey()
    P.Fit(overlay.cancelText,key and #key<=20 and P.L("Cancel or press %s"):format(key) or P.L("Cancel"),true)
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

-- The client has no directory reader. Only the closed-game importer can
-- supply the thumbnail. Never use a log entry as evidence of an import.
local gallery=P.LocalPhotos or {}
local offset,index,fill=0,1,false
local function texture(i)
    return P.media.."Local\\"..gallery[i].key..".tga"
end
local function crop(pic,ratio,target)
    local w,h=math.min(1,target/ratio),math.min(1,ratio/target)
    pic:SetTexCoord((1-w)/2,(1+w)/2,(1-h)/2,(1+h)/2)
end
local function sprite(x,y,w,h,u,v,sw,sh)
    return tile(F:Image(x,y,w,h,optics),u,v,sw,sh)
end
local function plate(x,y,w,h,color,a)
    local t=F:Box(x,y,w,h,color,a)
    t:SetTexCoord(.4,.6,.4,.6)
    return t
end
local function selectMode(front)
    if shot or not current() then return end
    if front and not canTurn() then return F:Toast("Frame yourself manually in Scenery.") end
    if front~=selfie then
        selfie=front
        F:Refresh()
    end
end
local function swipeMode(dx,dy)
    if math.abs(dx)>math.max(34,math.abs(dy)) then selectMode(dx<0) end
end
local function mode(x,name,front)
    local selected=front==selfie
    local b=F:Button(x,409,138,48,name,function() selectMode(front) end,
        selected and gold or false,selected and ink or white,18)
    F:Swipe(b,swipeMode)
end

-- Keep the phone's press validation, focus order and sound settings. The
-- icon belongs to the image pool. No atlas UVs remain on a recycled button.
local function control(cx,title,pic,size,action,hint)
    local generation=F.generation
    local b=F:Button(cx-54,469,108,123,title,action,false,white,16)
    P.at(b.caption,0,95,108,27)
    b.shine:SetAlpha(0)
    local function place(inset)
        local width=size-2*inset
        P.at(pic,cx-width/2,516-width/2,width,width)
    end
    local function release()
        if generation~=F.generation then return end
        place(0)
        pic:SetAlpha(1)
    end
    release()
    b.phoneDown=function(btn)
        if btn.arm then
            place(4)
            pic:SetAlpha(.76)
        end
    end
    local up=b:GetScript("OnMouseUp")
    b:SetScript("OnMouseUp",function(...)
        release()
        up(...)
    end)
    b:SetScript("OnEnter",function(btn)
        place(-2)
        if GameTooltip then
            GameTooltip:SetOwner(btn,"ANCHOR_RIGHT")
            GameTooltip:SetText(hint,1,.94,.77)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave",function(btn)
        release()
        if GameTooltip and GameTooltip:IsOwned(btn) then GameTooltip:Hide() end
    end)
    -- A drag across the shutter must never become a click.
    F:Swipe(b,function() end)
end
local function viewfinder(ready,front)
    -- The illustration teaches framing. It cannot see or crop the world.
    local scene=plate(0,0,376,402,white)
    scene:SetTexture(F.path.."Lake.tga")
    scene:SetTexCoord(.105,.895,.225,.71)
    for _,p in ipairs({1/3,2/3}) do
        plate(math.floor(376*p),0,1,402,white,.22)
        plate(0,math.floor(402*p),376,1,white,.22)
    end
    if selfie then sprite(92,49,176,264,0,0,128,192) end
    sprite(0,0,376,104,195,253,58,-58):SetAlpha(.84)
    sprite(0,238,376,164,195,195,58,58)
    sprite(selfie and 145 or 228,selfie and 107 or 115,98,98,192,128,64,64)
    F:Text(18,24,242,28,"Framing guide",17,white)
    if ready then
        sprite(295,25,25,25,0,192,64,64)
        F:Text(322,23,39,29,"3 s",18,gold)
    end
    local title,line
    if not ready then
        title,line="Automatic capture unavailable","Use the game's screenshot key."
    elseif selfie then
        title,line="Stand still, camera behind you","The view turns 180 degrees and back."
    elseif not front then
        title,line="Frame your shot in WoW","Selfie is unavailable. Aim manually."
    else
        title,line="Frame your shot in WoW","Your whole screen is the photo."
    end
    F:Text(8,306,360,36,title,19,white,"CENTER")
    F:Text(8,341,360,26,line,16,white,"CENTER")
    if ready then F:Text(8,367,360,26,"The UI hides for the countdown.",16,"DFE7F4","CENTER") end
    if ready and front then
        local glass=F:Button(0,0,376,402,"",nil,false)
        glass.shine:SetAlpha(0)
        F:Swipe(glass,swipeMode)
    end
end
F:Register("camera",function(self)
    self:Title("Camera",function()
        self:CancelCamera()
        self:Home()
    end)
    plate(0,0,376,640,ink)
    if shot then
        local counting=shot.phase=="count"
        self:Text(15,166,346,32,shot.selfie and "Selfie" or "Scenery",20,white,"CENTER")
        self:Text(14,203,348,94,counting and tostring(shot.number) or "Waiting for WoW",counting and 74 or 30,gold,"CENTER")
        self:Text(15,312,346,54,counting and "Hold still until the UI returns." or "Checking the screenshot request.",17,white,"CENTER")
        if counting then self:Button(66,409,244,52,"Cancel",function() self:CancelCamera() end,gold,ink) end
        return
    end
    local ready=available()
    local front=ready and canTurn()
    if not front then selfie=false end
    viewfinder(ready,front)
    if ready then
        mode(47,"Scenery",false)
        if front then mode(191,"Selfie",true)
        else self:Text(191,409,138,48,"Selfie off",17,"A4AFC0","CENTER") end
    else
        self:Text(12,414,352,45,"Manual screenshots need a local import.",16,white,"CENTER")
    end
    local thumb
    if gallery[1] then
        self:Text(ready and 11 or 134,465,108,20,"Imported",15,"C6D0DF","CENTER")
        thumb=self:Image(0,0,56,56,texture(1))
        crop(thumb,gallery[1].ratio,1)
    else
        thumb=sprite(0,0,56,56,64,192,64,64)
    end
    control(ready and 65 or 188,"Photos",thumb,56,function() offset=0 self:Open("photos") end,
        gallery[1] and "Most recent import. Open Photos and the capture log." or "Open Photos for import help and the capture log.")
    if ready then
        control(188,"Take photo",sprite(0,0,94,94,128,0,128,128),94,begin,
            "Out of combat. Hold still until the UI returns.")
    end
    if front then
        control(311,"Flip",sprite(0,0,64,64,128,128,64,64),64,function() selectMode(not selfie) end,
            selfie and "Switch to Scenery." or "Switch to Selfie. Start behind your hero.")
    end
    local last=roll[1]
    self:Text(5,601,366,30,last and P.L("Last save   %s   /   Screenshots"):format(last.stamp) or
        "WoW saves photos to Screenshots.",16,last and gold or "C6D0DF","CENTER",last~=nil)
end)

F:Register("photo",function(self)
    if not gallery[index] then return self:Open("photos") end
    self:Title(P.L("%s of %s"):format(index,#gallery),function() self:Open("photos") end,true)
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
        offset=6*math.floor((index-1)/6)
        self:Refresh()
    end
    self:Swipe(self:Button(0,12,376,544,"",function() fill=not fill self:Refresh() end,false),function(dx,dy)
        if -dy>55 and math.abs(dx)<-dy then self:Open("photos")
        elseif math.abs(dx)>52 then step(dx>0 and -1 or 1) end
    end)
    self:Text(0,564,376,27,item.stamp,16,nil,"CENTER",true)
    if index>1 then self:Button(5,595,98,44,"Previous",function() step(-1) end,false,self.accent) end
    self:Button(110,595,156,44,fill and "Fit image" or "Fill screen",function() fill=not fill self:Refresh() end)
    if index<#gallery then self:Button(273,595,98,44,"Next",function() step(1) end,false,self.accent) end
end)
F:Register("importHelp",function(self)
    self:Title("Import photos",function() self:Open("photos") end)
    self:Icon("photos",16,22,62)
    self:Text(94,23,263,32,"From WoW to Photos",21)
    self:Text(94,57,264,22,"Local files. No goblin cloud.",16,self.dim)
    local tips={
        {"Close WoW","WoW keeps the originals in Screenshots. Reloading the UI cannot import them."},
        {"Run Camera Roll.pyw","In iPeel's tools folder, open the picker. Choose up to 20 WoW screenshots and confirm."},
        {"Launch WoW and open Photos","All characters on this installation can see the latest 20 imports."},
    }
    for i,row in ipairs(tips) do
        local top=118+130*(i-1)
        self:Box(10,top,356,120)
        self:Text(26,top+10,317,30,i.."   "..P.L(row[1]),18,self.accent,nil,true)
        self:Text(26,top+44,315,65,row[2],16)
    end
    self:Text(10,518,356,40,"Windows needs Python 3.10+, FFmpeg and ffprobe.",15,self.dim,"CENTER")
    self:Button(11,570,354,52,"Back to Photos",function() self:Open("photos") end)
end)
F:Register("photos",function(self)
    self:Title("Photos")
    self:Text(9,7,183,42,"Imports",25)
    self:Button(201,5,167,44,"Import help",function() self:Open("importHelp") end,self.card,self.accent)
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
            if offset>0 then self:Button(12,260,89,42,"Previous",function() scroll(-1) end,false,self.accent) end
            if offset+6<#gallery then self:Button(275,260,89,42,"Next",function() scroll(1) end,false,self.accent) end
        end
        local range=(offset+1).." - "..math.min(offset+6,#gallery)
        self:Text(109,264,158,31,P.L("%s of %s"):format(range,#gallery),15,self.dim,"CENTER",true)
    else
        sprite(153,67,70,70,64,192,64,64)
        self:Text(10,142,356,31,"No imports yet",20,nil,"CENTER")
        self:Text(16,177,344,79,"WoW keeps photos in Screenshots. Close the game and run Camera Roll.pyw to bring them here.",16,self.dim,"CENTER")
    end
    self:Text(10,301,360,25,"This login   /   Saved in Screenshots",16,self.dim)
    if #roll==0 then
        self:Text(10,381,356,32,"No new captures",19,self.fg,"CENTER")
        self:Text(10,418,356,50,"Even the paparazzi are in queue.",16,self.dim,"CENTER")
    end
    for i,item in ipairs(roll) do
        local y=329+(i-1)*37
        self:Box(9,y,358,34,self.card)
        self:Text(22,y,150,34,item.mode,17)
        self:Text(192,y,155,34,item.stamp,16,self.dim,"RIGHT",true)
    end
    self:Button(9,572,172,55,"Partner album",function()
        if self.apps.album then self:Open("album") end
    end)
    self:Button(193,572,174,55,"Open Camera",function() self:Open("camera") end,self.accent,
        self.db.theme=="Light" and white or ink,18)
end)
