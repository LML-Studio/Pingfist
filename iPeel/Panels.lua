local _,P=...
local L,fit=P.L,P.Fit
local C,art,at,label,button=P.ink,P.art,P.at,P.label,P.button
local function shell(key,name,title,height)
    local f=P:Panel(key,380,height,name)
    table.insert(UISpecialFrames,name)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(25)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    local back=art(f,nil,6,12,368,height-20,"BACKGROUND")
    back:SetColorTexture(.072,.027,.128,.97)
    art(f,"Portrait",-2,0,384,61)
    art(f,"Phone\\Key",17,6,45,45)
    label(f,"iPeel",69,6,187,29,27,C.gold,"LEFT")
    label(f,title,70,32,196,18,14,nil,"LEFT")
    local handle=CreateFrame("Frame",nil,f)
    at(handle,12,2,243,51)
    P:Grip(f,handle)
    f.handle=handle
    f.lock=button(f,285,12,32,32,"","Edit or lock layout",function() P:SetLocked(not P.db.locked) end,false):Glyph("Edge",0,31)
    button(f,323,12,32,32,"","Close",function() f:Hide() end,false):Glyph("Edge",3,31)
    return f
end
local function lockArt(f)
    f.handle:EnableMouse(not P.db.locked)
    f.handle:EnableMouseWheel(not P.db.locked)
    P.tile(f.lock.glyph,"Edge",P.db.locked and 0 or 1)
end
local function placeButton(b,x,y,w,h)
    at(b,x,y,w,h)
    at(b.skin,0,0,w,h)
    at(b.title,1,0,w-2,h-1)
end
local function configMode(f,phone)
    if f.phoneMode==phone then return end
    f.phoneMode=phone
    f.practice:SetShown(not phone)
    for _,b in ipairs(f.practiceButtons) do b:SetShown(not phone) end
    f.testKO:SetShown(not phone)
    f.alertTest:SetShown(not phone)
    f.tune:SetShown(not phone)
    f.tuneBox:Hide()
    f.phoneSettings:SetShown(phone)
    f.phoneSize:SetShown(phone)
    f.smaller:SetShown(phone)
    f.larger:SetShown(phone)
    for i,n in ipairs({0,3,4,5}) do
        local step=phone and 84 or 60
        placeButton(f.durations[n],21+(i-1)*step,293,step-2,32)
    end
    placeButton(f.visibility,21,582,phone and 167 or 110,33)
    placeButton(f.fold,phone and 190 or 133,582,phone and 167 or 110,33)
    fit(f.subtitle,phone and "Unlock to drag the status bar. Drops void the warranty." or "Unlock, then drag a header or scroll to resize.")
end
function P:RefreshConfig()
    local f=self.config
    local phone=not not P.Phone.active
    configMode(f,phone)
    self:SyncReportMode()
    lockArt(f)
    for k,b in pairs(f.switches) do
        local yes=self.db[k]
        if k=="launcher" then yes=self:LauncherVisible() end
        local state=yes and "|cff6dffc1"..L("ON").."|r" or "|cffcdb5d7"..L("OFF").."|r"
        if k=="voice" and yes then
            if not self.db.sound or (self.db.muted.KO and not self.db.streakSounds) then state=L("MUTED")
            elseif self.koPlayable==false then state="|cffffdf28"..L("N/A").."|r"
            elseif self.koPlayable==nil then state=L("AUTO") end
            yes=self.db.sound and self.koPlayable~=false and (not self.db.muted.KO or self.db.streakSounds)
        end
        b:Paint(yes and "Sky" or "Plate")
        fit(b.title,state.."   "..L(b.copy))
    end
    for seconds,b in pairs(f.durations) do b:Paint(self.db.duration==seconds and "Key" or "Plate") end
    fit(f.layout.title,self.db.locked and "UNLOCK LAYOUT" or "SAVE AND LOCK")
    fit(f.practice,self.db.locked and "PRACTICE   /   NO CHAT" or "LOCK LAYOUT AND PRACTICE   /   NO CHAT")
    fit(f.status,self:LauncherSuppressed() and "SMBHUD active   /   launcher parked" or (self.slash and (L("Recover with   %s reset"):format(self.slash)) or "Restore layout with RESET POSITIONS"))
    fit(f.size,L("Panel %d%%     K.O. %d%%"):format((phone and P.Phone.db.scale or self.db.board.s)*100+.5,self.db.ko.s*100+.5))
    if phone then fit(f.phoneSize,("Tel'Abim Mobile   /   Phone size   %d%%"):format(P.Phone.db.scale*100+.5)) end
    local language=L("Automatic")
    for i,code in ipairs(P.uiLanguages) do if self.db.language==code then language=L(P.uiLanguageNames[i]) end end
    if self.fontFallback and self.fontFallback==self.db.language then
        fit(f.language.title,language.."  /  English active")
    else fit(f.language.title,L("Language").."  /  "..language) end
    for _,b in ipairs(f.choices) do b:Paint(self.db.language==b.locale and "Key" or "Plate") end
    fit(f.visibility.title,(P.Phone.active and P.Phone.mode~="off" or self.board:IsShown() or self.dock:IsShown()) and "Hide" or "Show")
    fit(f.fold.title,(P.Phone.active and P.Phone.mode=="dock" or self.dock:IsShown()) and "Expand" or "Fold")
    f.resume:SetShown(not phone and self.demo~=nil and self.mapCode~=nil)
    f.subtitle:SetShown(not f.resume:IsShown())
end
function P:Config()
    if self.mixer then self.mixer:Hide() end
    if self.field then self.field:Hide() end
    if self.messages then self.messages:Hide() end
    if self.guide then self.guide:Hide() end
    self:CancelConfirm()
    self:CancelCount()
    self:RefreshConfig()
    self:Place(self.config)
    self.config:Show()
    self.config:Raise()
end
function P:InitSettings()
    local f=shell("settings","iPeelOptions",L("PvP BATTLEGROUNDS").."   /   "..self.version,639)
    self.config=f
    f.switches,f.durations={},{}
    f.layout=button(f,22,68,163,36,"","Move panels and K.O.",function()
        if not P.db.hudEnabled then P:Print(L("Enable tactical panel")) return end
        P:SetLocked(not P.db.locked)
        f:Hide()
    end,"Hot",16)
    button(f,191,68,165,36,"RESET POSITIONS","Restore all anchors and sizes",function() P:Reset() end,"Plate",15)
    f.size=label(f,"",22,105,335,20,14,C.dim)
    for i,t in ipairs({{"sound","Game sounds","iPeel SFX only"},{"voice","K.O. sound",function()
        if not P.db.sound then return "Enable Game sounds first" end
        if P.db.voice and P.koPlayable==false then
            return P.Phone.active and "Audio unavailable. Check Sound & effects." or "Audio unavailable. Use TEST K.O. to retry."
        end
        return "Play the installed K.O. sound, if available"
    end},
        {"bubble","Comic bubble","Personal portrait reactions"},{"reduce","Less motion","Static K.O."},
        {"launcher","Launcher","Show at minimap or collector"},{"auto","Open in BG","Open when entering a supported BG"},
        {"queue","Queue stats",P.uiLocale=="enUS" and "Auto-open the queue report in compact mode only."
            or "Open the queue report while waiting"}}) do
        local k=t[1]
        local b=button(f,21+((i-1)%2)*169,130+math.floor((i-1)/2)*33,167,32,"",t[3],function()
            if k=="launcher" then P:SetLauncherVisible(not P:LauncherVisible())
            else P.db[k]=not P.db[k] end
            if k=="queue" then P:QueueUpdate(true) end
            if k=="bubble" or k=="reduce" then P:ClearEffects() end
            if k=="reduce" and P.Phone and P.Phone.RefreshMotion then P.Phone:RefreshMotion() end
            if k=="reduce" and P.board:IsVisible() then P:RefreshReadings() end
            if (k=="voice" or k=="sound") and P.db[k] then P.koPlayable=nil end
            if (k=="voice" or k=="sound") and not P.db[k] then
                if P.StopAudio then P:StopAudio(k=="voice" and "ko" or nil)
                elseif P.voiceHandle and StopSound then pcall(StopSound,P.voiceHandle,60) P.voiceHandle=nil end
            end
            P:RefreshConfig()
        end)
        b.copy=t[2]
        f.switches[k]=b
    end
    button(f,190,229,167,32,"VIEW STATS","Local match history",function()
        f:Hide()
        P:ShowLobby()
    end,"Alive")
    label(f,"CENTRAL K.O.   /   DURATION",21,269,334,22,15,C.gold,"LEFT")
    for i,v in ipairs({0,3,4,5}) do
        local n=v
        f.durations[n]=button(f,21+(i-1)*60,293,58,32,n==0 and "OFF" or n..L(" s"),"Central mark only",function()
            P.db.duration=n P:ClearEffects() P:RefreshConfig()
        end)
    end
    f.testKO=button(f,261,293,96,32,"TEST K.O.","Play one local cue",function()
        if P.Phone.active then return end
        if not P.db.locked then P:SetLocked(true) end
        f:Hide() P:TestKO()
    end,"Hot")
    f.testKO.silent=true
    f.practice=label(f,"",22,333,335,19,14,C.ice,"LEFT")
    f.practiceButtons={}
    for i,v in ipairs(self.order) do
        local k=v
        f.practiceButtons[i]=button(f,21+(i-1)*84,356,83,36,k,self.mapNames[k],function()
            if P.Phone.active then return end
            f:Hide()
            P:Preview(k)
        end,"Key",17)
    end
    local function phoneScale(step)
        local phone=P.Phone
        if not phone.active then return end
        phone.db.scale=P.clamp(phone.db.scale+step,.55,1.1,.714)
        phone:Place()
        P:RefreshConfig()
    end
    f.phoneSize=label(f,"",22,333,335,19,15,C.ice,"LEFT")
    f.smaller=button(f,21,356,167,36,"Smaller","Shrink iPeel. Fits most gnome pockets.",function() phoneScale(-.05) end,"Sky",16)
    f.larger=button(f,190,356,167,36,"Larger","Enlarge iPeel. Tauren thumbs welcome.",function() phoneScale(.05) end,"Sky",16)
    f.phoneSettings=button(f,190,462,167,35,"Phone settings","Wallpaper, sound and other raid essentials.",function()
        if P.Phone.active then f:Hide() P.Phone:Open("settings") end
    end,"Sky",16)
    -- Hiding lasts until the next open. HUD Off survives a new battleground.
    local function switch(k,text,x,y,tip)
        local b=button(f,x,y,167,32,"",tip,function()
            if k=="hudEnabled" and P.Phone.FieldLocked and P.Phone:FieldLocked() then
                P:Print("Change HUD visibility after combat.")
                return
            end
            if k=="hudEnabled" and P.db[k] and not P.db.locked then P:SetLocked(true) end
            P.db[k]=not P.db[k]
            if k=="hudEnabled" then
                if P.db[k] then P:Open() else P:Close() end
            elseif not P.db[k] and P.ClearAlert then P:ClearAlert() end
            P:RefreshConfig()
        end)
        b.copy=text
        f.switches[k]=b
    end
    switch("hudEnabled","HUD",21,546,"Enable tactical panel")
    switch("alerts","Team alerts",190,546,"Send and receive team alerts")
    f.visibility=button(f,21,582,110,33,"","HUD",function()
        if not P.db.hudEnabled then P.db.hudEnabled=true P:Open()
        elseif P.Phone.active and P.Phone.mode~="off" or P.board:IsShown() or P.dock:IsShown() then P:Close()
        else P:Open() end
        P:RefreshConfig()
    end,"Sky")
    f.fold=button(f,133,582,110,33,"","Collapse to screen edge",function()
        if not P.db.hudEnabled then P.db.hudEnabled=true end
        if not P.db.locked then P:SetLocked(true) end
        if P.Phone.active then
            if P.Phone.mode=="dock" then P.Phone:Home() else P.Phone:Dock() end
            P:RefreshConfig()
            return
        end
        if not P.board:IsShown() and not P.dock:IsShown() then P:Open() end
        P:Collapse(not P.dock:IsShown())
        P:RefreshConfig()
    end,"Key")
    f.alertTest=button(f,245,582,112,33,"ALERT TEST","Team alerts",function()
        if P.Phone.active then return end
        if not P.db.hudEnabled or not P.db.locked or not P.TestAlert then
            P:Print(L(not P.db.hudEnabled and "Enable tactical panel" or "Lock layout"))
            return
        end
        if not P.board:IsVisible() then P:Open() end
        f:Hide()
        P:TestAlert()
    end,"Hot",14)
    f.alertTest.silent=true
    f.editor=button(f,21,503,167,35,"Customize messages","Customize messages",function() P:OpenMessages() end,"Hot",16)
    self:FieldSettings(f)
    local menu=CreateFrame("Frame",nil,f)
    f.language=button(f,190,503,167,35,"","Change language after /reload",function() menu:SetShown(not menu:IsShown()) end,"Sky",15)
    menu:SetScript("OnShow",function() f.tuneBox:Hide() end)
    f.tuneBox:HookScript("OnShow",function() menu:Hide() end)
    menu:Hide()
    menu:SetFrameLevel(f:GetFrameLevel()+15)
    at(menu,15,187,350,315)
    menu:EnableMouse(true)
    art(menu,nil,0,0,350,315,"BACKGROUND"):SetColorTexture(.09,.025,.16,.99)
    label(menu,"Language after /reload",10,4,330,25,17,C.gold)
    f.choices={}
    for i=0,#P.uiLanguages do
        local code=P.uiLanguages[i]
        local choice=button(menu,8+i%2*168,31+math.floor(i/2)*40,166,38,P.uiLanguageNames[i] or "Automatic",nil,function()
            P.db.language=code
            menu:Hide()
            P:RefreshConfig()
            P:Print("Language after /reload")
        end)
        choice.locale=code
        f.choices[i+1]=choice
    end
    f:HookScript("OnHide",function() menu:Hide() end)
    f.status=label(f,"",19,397,342,22,14,C.dim)
    f.subtitle=label(f,"Unlock, then drag a header or scroll to resize.",19,424,342,27,14,C.paper)
    f.resume=button(f,24,423,332,34,"RETURN TO LIVE MAP","Leave practice",function()
        f:Hide() P:ClearEffects() P.demo=nil P.drawn=nil P:Open()
    end,"Hot")
end
function P:ShowLobby()
    if self.guide then self.guide:Hide() end
    if self.invited then return end
    if self.mapCode or self.activeBattlefield then
        self:Print("Open the report after leaving the battleground.")
        return
    end
    self:Place(self.lobby)
    self:RestoreReport()
    self.lobby:Show()
    self:RefreshLobby()
end
function P:QueueUpdate(settingChanged)
    local queued=#self.queues>0
    local active=self.activeBattlefield or self.mapCode
    self:ReportQueueState(queued,active,settingChanged)
    local visible=self.lobby:IsShown()
    -- Remember the report only when an invitation actually hid it.
    if active or not self.db.queue then self.resumeQueue=nil
    elseif self.invited and visible then self.resumeQueue=true end
    local waitingEnded=self.wasQueued and (not queued or active)
    -- The phone offers a private queue prompt. The full tablet is always opt-in.
    local openRequested=not (self.Phone and self.Phone.active) and (not self.wasQueued or settingChanged or self.resumeQueue)
    if self.invited or waitingEnded or (settingChanged and (active or not self.db.queue)) then
        if visible then self.lobby:Hide() end
    elseif openRequested and self.db.queue and queued and not active and not visible then
        self:ShowLobby()
    end
    if not self.invited then self.resumeQueue=nil end
    -- An invitation can temporarily remove the last ticket. Keep manual closes
    -- in effect until this wait ends or the player enables automatic stats.
    self.wasQueued=queued or self.invited
    self:RefreshLobby()
end

-- One compact, account-wide introduction. Opening a guide never sends a call.
-- Keep exactly three release highlights. The tutorial is independent of them.
P.RegisterTranslations{
    ["Right-click the plan to edit."]={"Clic droit pour modifier le plan.","Clic derecho para editar el plan.","ПКМ меняет план.","Rechtsklick zum Bearbeiten.","右键修改开场计划。","우클릭으로 작전 수정."},
    ["Track your own pickups."]={"Suis tes bonus ramassés.","Controla los bonus que recoges.","Таймеры твоих усилений.","Eigene Boni im Blick.","跟踪你拾取的增益。","직접 얻은 강화 효과를 추적하세요."},
    ["Check your score in combat."]={"Suis ton score en combat.","Sigue tu marcador en combate.","Счёт во время боя.","Punktestand im Kampf.","查看战斗中的个人得分。","전투 중 점수를 확인하세요."},
    ["Arathi"]={"Arathi","Arathi","Арати","Arathi","阿拉希","아라시"},
}
local highlights={
    {"DashGlyphs",0,"Opening","Right-click the plan to edit."},
    {"DashGlyphs",2,"Pickups","Track your own pickups."},
    {"DashGlyphs",1,"K.O.","Check your score in combat."},
}
local function mark(f)
    f.check.glyph:SetShown(f.suppress)
    f.check:Paint(f.suppress and "Alive" or "Plate")
end
function P:FitGuide()
    local f=self.guide
    f:SetScale(math.min(1,(UIParent:GetHeight()-14)/f:GetHeight(),(UIParent:GetWidth()-14)/f:GetWidth()))
end
function P:GuideBlocked()
    if P.Phone.active then return true end
    local inInstance,kind=IsInInstance()
    return InCombatLockdown() or (self.mixer and self.mixer:IsShown()) or (inInstance and (kind=="pvp" or kind=="arena")) or self.mapCode
        or self.activeBattlefield or self.invited or #self.queues>0 or not self.db.locked
end
function P:GuideCheck()
    local f=self.guide
    if not f then return end
    if f:IsShown() then
        if self:GuideBlocked() then
            f.interrupted=true
            f:Hide()
        end
        return
    end
    if not self.entered or not f.pending or f.scheduled or self:GuideBlocked() then return end
    if self.messages and self.messages:IsShown() then return end
    for _,panel in ipairs(f.blockers) do
        if panel:IsShown() then return end
    end
    self:ShowGuide(not PingfistWelcomeDB.tourSeen or PingfistWelcomeDB.replayTour==self.version,false)
end
-- Read the active character at display time. Never persist, print or send it.
local function guideName()
    if type(UnitName)~="function" then return L("Champ") end
    local ok,name=pcall(UnitName,"player")
    if not ok or (issecretvalue and issecretvalue(name)) or (canaccessvalue and not canaccessvalue(name))
        or type(name)~="string" or name=="" or name==UNKNOWNOBJECT or name==UNKNOWN
        or #name>64 or name:find("[|%z\1-\31\127]") then return L("Champ") end
    return name:match("^([^%-]+)") or L("Champ")
end
local function headline(f)
    local name=guideName()
    local greeting=L(f.tour and "LET'S GO, %s!" or "BACK FOR MORE, %s?")
    local font=P.uiLocale~="enUS" and P.font or name:find("[\196-\255]") and STANDARD_TEXT_FONT or P.media.."BarlowCondensed-Bold.ttf"
    local title=f.head
    local function fit(text)
        title:SetText(text)
        for size=29,15,-1 do
            if not title:SetFont(font,size,"") then title:SetFont(STANDARD_TEXT_FONT,size,"") end
            local w=title.GetUnboundedStringWidth and title:GetUnboundedStringWidth()
            if (not w or w<=title:GetWidth()-3) and (not title.IsTruncated or not title:IsTruncated()) then return true end
        end
    end
    if not fit(greeting:format(name)) then fit(name.."!") end
    if f.tour then
        P.Fit(f.sub,"You call the shots. I call the K.O.")
    else
        P.Fit(f.sub,"I saved you a few new moves.")
    end
end
function P:ShowGuide(tour,manual)
    if self:GuideBlocked() then
        if manual then self:Print("Lock your layout and leave combat, queues and battlegrounds to open this guide.") end
        return
    end
    local f=self.guide
    if not f then return end
    self:CancelConfirm()
    self:CancelCount()
    self:ClearEffects()
    self.config:Hide()
    if self.messages then self.messages:Hide() end
    self.lobby:Hide()
    f.tour=not not tour
    f.interrupted=false
    f.suppress=PingfistWelcomeDB.remind~=self.version
    f.intro:SetShown(f.tour)
    local y=f.tour and 203 or 84
    f:SetSize(416,y+237)
    f.back:SetSize(396,y+207)
    at(f.news,0,y,416,232)
    P.tile(f.portrait,self.horde and "WSGH" or "WSGA")
    f.try:SetShown(f.tour)
    fit(f.dismiss.title,tour and "GOT IT" or "LET'S GO")
    at(f.dismiss,f.tour and 27 or 119,168,177,43)
    mark(f)
    self:FitGuide()
    f:Show()
    headline(f)
    f:Raise()
end
function P:InitGuide()
    if type(PingfistWelcomeDB)~="table" then PingfistWelcomeDB={} end
    local db=PingfistWelcomeDB
    if self.db.welcome and db.tourSeen==nil then db.tourSeen=true end
    local f=CreateFrame("Frame","iPeelWelcome",UIParent)
    self.guide=f
    f:Hide()
    f:SetSize(416,440)
    f:SetPoint("CENTER",UIParent,"CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(50)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    table.insert(UISpecialFrames,"iPeelWelcome")
    f.pending=not P.Phone.active and (db.version~=self.version or db.remind==self.version)
    -- A close can lead straight to another panel. Check once after the handoff.
    local function checkSoon()
        if f.scheduled then return end
        f.scheduled=true
        C_Timer.After(0,function()
            f.scheduled=nil
            P:GuideCheck()
        end)
    end
    local function panelClosed()
        if f.pending and not f:IsShown() then checkSoon() end
    end
    f.blockers={self.config,self.lobby,self.board,self.dock,self.ko,self.balloon}
    for _,panel in ipairs(f.blockers) do panel:HookScript("OnHide",panelClosed) end
    f.back=art(f,nil,10,18,396,411,"BACKGROUND")
    f.back:SetColorTexture(.066,.024,.112,.975)
    art(f,"Portrait",-5,2,426,79)
    f.portrait=art(f,"WSGA",3,-9,91,91)
    f.head=label(f,"",98,10,259,36,29,C.gold,"LEFT")
    f.sub=label(f,"",98,44,259,22,17,nil,"LEFT")
    f.close=button(f,361,25,32,32,"","Close",function() f:Hide() end,false):Glyph("Edge",3,30)
    local g=CreateFrame("Frame",nil,f)
    f.intro=g
    at(g,0,82,416,120)
    label(g,"MAKE YOUR FIRST CALL",29,0,351,24,19,C.ice,"LEFT")
    for i,line in ipairs({"Pick a base on the map and hit INC.",
        "Choose support, then the enemy count.",
        "Practice is private. LIVE uses chat."}) do
        local y=25+(i-1)*28
        art(g,"Key",29,y,32,25)
        label(g,tostring(i),29,y,32,25,17,C.dark)
        label(g,line,69,y,321,24,16,nil,"LEFT")
    end
    local n=CreateFrame("Frame",nil,f)
    f.news=n
    label(n,"WHAT'S NEW",30,0,156,22,18,C.rose,"LEFT")
    label(n,"iPeel    /    "..self.version,187,1,198,20,14,C.dim,"RIGHT")
    for i,row in ipairs(highlights) do
        local y=26+(i-1)*32
        local box=art(n,"Plate",23,y,370,32)
        box:SetAlpha(.92)
        local icon=art(n,nil,34,y+5,22,22)
        if not row[2] then at(icon,31,y+2,28,28) end
        P.tile(icon,row[1],row[2])
        label(n,row[3],62,y+1,99,28,15,C.gold,"LEFT")
        label(n,row[4],164,y+1,221,28,14,nil,"LEFT")
    end
    local function flip()
        f.suppress=not f.suppress
        mark(f)
    end
    f.check=button(n,32,133,25,25,"","Only show new releases",flip,"Alive",18):Glyph("Moves",7,18)
    local caption=button(n,64,131,312,29,"Don't show again for this version","Uncheck to see it again at login",flip,false,15)
    caption.title:SetJustifyH("LEFT")
    local edge=art(n,nil,16,224,384,2)
    edge:SetColorTexture(.85,.17,.62,.88)
    f.dismiss=button(n,27,168,177,43,"","Close",function() f:Hide() end,"Key",21)
    f.try=button(n,207,168,181,43,"TRY A CALL","Practice without chat",function()
        f:Hide()
        P:Preview("AB")
    end,"Hot",21)
    f:SetScript("OnHide",function()
        if f.interrupted then f.interrupted=false return end
        if f.tour then db.tourSeen=true end
        db.version=P.version
        db.remind,db.replayTour=nil,nil
        if not f.suppress then
            db.remind=P.version
            if f.tour then db.replayTour=P.version end
        end
        f.pending=false
    end)
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_ENTERING_WORLD" then P.entered=true end
        if event=="PLAYER_REGEN_DISABLED" then
            if f:IsShown() then f.interrupted=true f:Hide() end
        else
            checkSoon()
        end
    end)
end
