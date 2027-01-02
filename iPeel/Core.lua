local _, P = ...
P.media = "Interface\\AddOns\\iPeel\\Media\\"
P.version = "1.0.0-apps.3"
P.mapNames = { AB="Arathi Basin", WSG="Warsong Gulch", DS="Darkspear Islands", AV="Alterac Valley" }
P.order = { "WSG", "AB", "DS", "AV" }
P.ink = { paper="fff5df", dark="160925", gold="ffdf28", ice="5ee6ff", rose="ff7cbb", mint="88ffd7", dim="d1bcdf" }
local media, C = P.media, P.ink
local display = media.."BarlowCondensed-Bold.ttf"
local function safe(v)
    return not issecretvalue or not issecretvalue(v)
end
local function clamp(v, lo, hi, fallback)
    if not safe(v) or type(v) ~= "number" or v ~= v then return fallback end
    return math.max(lo,math.min(hi,v))
end
P.clamp = clamp
function P:Print(msg)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffff67b9iPeel|r  "..P.L(tostring(msg))) end
end
function P:CurrentMap() return self.demo or self.mapCode or "AB" end
function P:IsPreview() return self.demo ~= nil or not self.mapCode end
function P:LoadDB()
    if type(PingfistDB)~="table" then PingfistDB={} end
    local db=PingfistDB
    self.db=db
    db.opacity=clamp(db.opacity,.6,1,1)
    db.schema=1
    self:InitLanguage()
    self:InitAudio()
    if db.dockY~=nil then db.dockY=clamp(db.dockY,-.5,.5,nil) end
    for key,value in pairs({alerts=true,hudEnabled=true,locked=true,reportLocked=true,collapsed=false,auto=true,queue=true,sound=true,voice=true,bubble=true,reduce=false}) do
        if type(db[key])~="boolean" then db[key]=value end
    end
    if not db.hudEnabled then db.locked=true end
    if not db.locked then db.collapsed=false end
    if db.duration~=0 and db.duration~=4 and db.duration~=5 then db.duration=3 end
    for _,id in ipairs({"board","ko","lobby","settings"}) do
        local d=type(db[id])=="table" and db[id] or {}
        d.x=clamp(d.x,-.5,.5,id=="board" and .345 or id=="settings" and -.24 or 0)
        d.y=clamp(d.y,-.5,.5,0)
        d.s=clamp(d.s,id=="ko" and .45 or id=="lobby" and .5 or .75,id=="ko" and 1.8 or 1.35,1)
        db[id]=d
    end
end
local function rgb(c)
    return tonumber(c:sub(1,2),16)/255,tonumber(c:sub(3,4),16)/255,tonumber(c:sub(5,6),16)/255
end
P.rgb=rgb
function P.at(f,x,y,w,h)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT",f:GetParent(),"TOPLEFT",x,-y)
    if w then f:SetSize(w,h) end
    return f
end
function P.art(parent,file,x,y,w,h,layer)
    local t=parent:CreateTexture(nil,layer or "ARTWORK")
    P.at(t,x,y,w,h)
    if file then t:SetTexture(media..file..".tga") end
    return t
end
function P.tile(t,file,num)
    t:SetTexture(media..file..".tga")
    if num then
        local x,y=(num%4)*.25,math.floor(num/4)*.25
        t:SetTexCoord(x,x+.25,y,y+.25)
    else t:SetTexCoord(0,1,0,1) end
end
function P.label(parent,txt,x,y,w,h,size,color,align,body)
    local f=parent:CreateFontString(nil,"OVERLAY","GameFontNormal")
    P.at(f,x,y,w,h)
    f.pfSize=size
    f.pfFont=body and (P.uiLocale or P.locale)=="enUS" and STANDARD_TEXT_FONT or P.font or display
    if not f:SetFont(f.pfFont,size,"") then f.pfFont=STANDARD_TEXT_FONT f:SetFont(f.pfFont,size,"") end
    f:SetJustifyH(align or "CENTER")
    f:SetJustifyV("MIDDLE")
    f:SetWordWrap(false)
    f:SetTextColor(rgb(color or C.paper))
    f:SetShadowOffset(0,0)
    P.Fit(f,txt)
    return f
end
function P:Tip(b)
    local tip=b.tip
    if type(tip)=="function" then tip=tip(b) end
    if not tip or not GameTooltip then return end
    tip=b.rawTip and tip or P.L(tip)
    if GameTooltip:IsOwned(b) and GameTooltip:IsShown() and b.shownTip==tip then return end
    b.shownTip=tip
    GameTooltip:SetOwner(b,"ANCHOR_TOP")
    GameTooltip:SetText(tip,1,.94,.77)
    GameTooltip:Show()
end
function P.button(parent,x,y,w,h,txt,tip,click,bg,size)
    local b=CreateFrame("Button",nil,parent)
    P.at(b,x,y,w,h)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b.tip=tip
    b.skin=P.art(b,nil,0,0,w,h,"BACKGROUND")
    b.title=P.label(b,txt,1,0,w-2,h-1,size or 15)
    local function tintSkin(s,hot)
        -- Keep the faction on hover and after the cursor leaves a selected site.
        local r,g,b=1,1,1
        if s.teamColor=="Horde" then g,b=.70,.26
        elseif s.teamColor=="Alliance" then r,g=.40,.92 end
        s.skin:SetVertexColor(r*(hot and .92 or 1),g,b*(hot and .78 or 1))
    end
    function b:Paint(name,teamColor)
        if self.teamColor~=teamColor then self.teamColor=teamColor tintSkin(self,self.highlighted) end
        self.skin:SetShown(name~=false)
        if name then P.tile(self.skin,name) end
        self.title:SetTextColor(rgb(name=="Key" and C.dark or C.paper))
    end
    b:Paint(bg==nil and "Plate" or bg)
    function b:Glyph(file,num,width,left)
        local a=self.glyph or P.art(self,nil,0,0,1,1)
        self.glyph=a
        P.at(a,left or (self:GetWidth()-width)/2,(self:GetHeight()-width)/2,width,width)
        P.tile(a,file,num)
        return self
    end
    b:SetScript("OnEnter",function(s)
        if P.ClearFocusAction then P:ClearFocusAction() end
        s.highlighted=true
        tintSkin(s,true)
        if s.glyph then s.glyph:SetAlpha(.83) end
        s.title:SetShadowColor(.75,.04,.45,.65)
        s.title:SetShadowOffset(1,-1)
        P:Tip(s)
    end)
    b:SetScript("OnLeave",function(s)
        s.highlighted=nil
        tintSkin(s,false)
        if s.glyph then s.glyph:SetAlpha(1) end
        s.title:SetShadowOffset(0,0)
        if GameTooltip and GameTooltip:IsOwned(s) then GameTooltip:Hide() end
    end)
    b:SetScript("OnMouseDown",function(s,key)
        if P.ClearFocusAction then P:ClearFocusAction() end
        s:SetAlpha(.72)
        s.press={key=key,generation=P.callGeneration,preview=s.intent and s.intent(s),map=P:CurrentMap(),practice=P:IsPreview(),action=s.action,index=s.index,locked=P.db.locked}
    end)
    b:SetScript("OnMouseUp",function(s) s:SetAlpha(1) end)
    b:SetScript("OnHide",function(s)
        s:SetAlpha(1)
        if s.press then s.press.cancelled=true end
        s:GetScript("OnLeave")(s)
    end)
    b:SetScript("OnClick",function(s,key)
        local p=s.press
        s.press=nil
        if s.tactical and (not p or p.key~=key) then return end
        if p and (p.cancelled or (s.tactical and p.generation~=P.callGeneration) or (s.intent and p.preview~=s.intent(s))
            or p.locked~=P.db.locked or p.action~=s.action or p.index~=s.index or p.map~=P:CurrentMap() or p.practice~=P:IsPreview()) then return end
        if key~="LeftButton" and not s.right then return end
        if not s.silent then P:Audio("Tap") end
        click(s,key)
    end)
    return b
end
-- Only bundled IDs can become file paths. The local KO slot may have a
-- different duration. Its quiet alternative is always the studio effect.
local cueGroup,active={},{}
local groups={"keys","calls","ko"}
local taps={"TapA","TapB","TapC"}
local lengths={TapA=.08,TapB=.08,TapC=.08,Focus=.17,Call=.22,Warhorn=4.85,Charge=1.77,Blocked=.13,
    Mend=.40,Cleanse=.42,KO=2,Double=.83,Surge=.93}
-- Route by intent, never by words in a localized or edited chat line.
local routes={
    inc="Warhorn",help="Warhorn",defend="Warhorn",hold="Warhorn",guard="Warhorn",protect="Warhorn",ffc="Warhorn",
    attack="Charge",mid="Charge",cap="Charge",push="Charge",efc="Charge",
    heal="Mend",dispel="Cleanse",
}
local function rally(id) return id=="Warhorn" or id=="Charge" end
-- One start-to-start interval across maps, both directions and previews.
-- It owns no timer. Closing the HUD or stopping a cue cannot grant a replay.
local nextRally=0
P.cues={keys={"TapA","TapB","TapC","Focus"},calls={"Warhorn","Charge","Call","Blocked","Mend","Cleanse"},ko={"KO","Double","Surge"}}
for group,list in pairs(P.cues) do
    for _,id in ipairs(list) do cueGroup[id]=group end
end
function P:InitAudio()
    local db=self.db
    if type(db.mix)~="table" then db.mix={} end
    if type(db.muted)~="table" then db.muted={} end
    if not db.rallyCues then
        if db.muted.Shield==true then db.muted.Warhorn=true end
        if db.muted.Call==true then db.muted.Charge=true end
        db.rallyCues=true
    end
    for _,group in ipairs(groups) do
        local level=db.mix[group]
        -- The existing voice switch owns the K.O. group's on/off state.
        if level~=1 and (group=="ko" or level~=0) then db.mix[group]=2 end
        for _,id in ipairs(self.cues[group]) do
            if db.muted[id]~=true then db.muted[id]=nil end
        end
    end
    if type(db.streakSounds)~="boolean" then db.streakSounds=false end
end
local function stopGroup(group,now)
    local current=active[group]
    if not current then return true end
    if current.untilTime>now then
        -- A missing handle cannot be replaced safely. Wait out this cue.
        if not current.handle or type(StopSound)~="function" then return false end
        local ok,result=pcall(StopSound,current.handle,25)
        if not ok or not safe(result) or (canaccessvalue and not canaccessvalue(result)) or result==false then return false end
    end
    active[group]=nil
    if group=="ko" then P.voiceHandle=nil end
    return true
end
function P:StopAudio(group)
    local now=GetTime()
    if group then return stopGroup(group,now) end
    for _,key in ipairs(groups) do stopGroup(key,now) end
end
function P:StopPreviews()
    for _,group in ipairs(groups) do
        if active[group] and active[group].preview then self:StopAudio(group) end
    end
end
function P:PhoneRally(action)
    local cue=routes[action]
    if rally(cue) and self.Phone and self.Phone.db and self.Phone.db.audio~=0 then self:Audio(cue) end
end
function P:CallCue(action,ok)
    self:Audio(ok and (routes[action] or "Call") or "Blocked")
    if self.CallFX then self:CallFX(action,ok) end
end
function P:Audio(id,retry,preview)
    local db=self.db
    if not db.sound then return false,"MUTED" end
    if id=="Tap" then
        for _=1,#taps do
            self.tapIndex=(self.tapIndex or 0)%#taps+1
            id=taps[self.tapIndex]
            if not db.muted[id] then break end
        end
    end
    local group=cueGroup[id]
    if not group then return false,"N/A" end
    local level=db.mix[group]
    if level==0 or db.muted[id] or (group=="ko" and not db.voice) then return false,"MUTED" end
    local now=GetTime()
    local isRally=rally(id)
    if isRally and now<nextRally then
        return false,self.L("Ready in %.1fs"):format(math.ceil((nextRally-now)*10)/10)
    end
    local call=active.calls
    -- A rejected third action must not cut off a horn already in progress.
    if call and call.untilTime>now and (call.rally or not call.preview and (preview or group~="calls")) then
        return false,"Calls first"
    end
    if preview then self:StopPreviews() end
    if group=="calls" then
        stopGroup("ko",now)
        stopGroup("keys",now)
    elseif group=="ko" then
        if not preview and active.ko and not active.ko.preview and now-(self.lastKOAudio or -1)<.175 then return false,"Busy" end
        if id=="KO" and self.koPlayable==false and not retry then return false,"N/A" end
    end
    if not stopGroup(group,now) then return false,"Busy" end
    -- PlaySoundFile has no per-file gain. Both assets use the player's
    -- existing SFX channel without changing any game or system settings.
    local path=media..id..(level==1 and "Soft.ogg" or ".ogg")
    local ok,playing,handle=pcall(PlaySoundFile,path,"SFX")
    local known=ok and safe(playing) and (not canaccessvalue or canaccessvalue(playing))
    local accepted=known and playing==true
    -- Do not try another rally over an unobservable playback result.
    if isRally and ok and (not known or playing~=false) then nextRally=now+5 end
    if accepted then
        handle=safe(handle) and (not canaccessvalue or canaccessvalue(handle))
            and type(handle)=="number" and handle>0 and handle<math.huge and handle or nil
        active[group]={handle=handle,untilTime=now+lengths[id],preview=preview,rally=isRally}
        if group=="ko" then
            self.voiceHandle=handle
            if not preview then self.lastKOAudio=now end
        end
    end
    if id=="KO" then
        self.koPlayable=accepted
        if self.config and self.config:IsShown() then self:RefreshConfig() end
    end
    if not accepted then return false,"N/A" end
    return true
end
function P:Place(f,px,py,remember)
    local d=self.db[f.placeId]
    if f.placeId=="board" then f:SetAlpha(self.db.opacity) end
    local W,H=UIParent:GetWidth(),UIParent:GetHeight()
    if W<=0 or H<=0 then return end
    local span=f:GetWidth()+(f.placeId=="board" and 52 or 0)
    local scale=math.min(d.s,(W-8)/span,(H-8)/f:GetHeight())
    if scale<=0 then return end
    f:SetScale(scale)
    local mx,my=math.max(0,(W-f:GetWidth()*scale)*.5-3),math.max(0,(H-f:GetHeight()*scale)*.5-3)
    local x,y=clamp(px or d.x*W,-mx,mx,0),clamp(py or d.y*H,-my,my,0)
    f:ClearAllPoints()
    f:SetPoint("CENTER",UIParent,"CENTER",x/scale,y/scale)
    if remember then d.x,d.y=x/W,y/H end
    if f==self.board and self.dock then self:Dock() end
end
function P:SizePanel(f,step)
    local d=self.db[f.placeId]
    local k=f.placeId=="ko"
    local hi=k and 1.8 or 1.35
    local span=f:GetWidth()+(f.placeId=="board" and 52 or 0)
    local visible=math.min(hi,(UIParent:GetWidth()-8)/span,(UIParent:GetHeight()-8)/f:GetHeight())
    local tablet=f.placeId=="lobby" or f.placeId=="whatsNew"
    d.s=clamp(f:GetScale()+step,k and .45 or tablet and .5 or .75,visible,1)
    self:Place(f)
end
local function cursor()
    local x,y=GetCursorPosition()
    local s=UIParent:GetEffectiveScale()
    return x/s,y/s
end
function P:Grip(f,bar,always)
    local function unlocked()
        if f.placeId=="lobby" then return not P.db.reportLocked end
        if f.placeId=="whatsNew" then return not P.db.whatsNew.locked end
        return always or not P.db.locked
    end
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    local function release(s)
        s:SetScript("OnUpdate",nil)
        if GameTooltip and GameTooltip:IsOwned(s) then GameTooltip:Hide() end
    end
    bar:SetScript("OnDragStart",function(s)
        if not unlocked() then return end
        local x,y=cursor()
        local cx,cy=f:GetCenter()
        if not cx then return end
        local sx=cx*f:GetScale()-UIParent:GetWidth()/2
        local sy=cy*f:GetScale()-UIParent:GetHeight()/2
        s:SetScript("OnUpdate",function()
            if not unlocked() or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then release(s) return end
            local u,v=cursor()
            P:Place(f,sx+u-x,sy+v-y,true)
        end)
    end)
    bar:SetScript("OnDragStop",release)
    bar:SetScript("OnHide",release)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel",function(_,delta)
        if unlocked() then
            P:SizePanel(f,delta*.05)
            if P.config and P.config:IsShown() then P:RefreshConfig() end
        end
    end)
    bar.tip="Drag to move  /  Scroll to resize"
    bar:SetScript("OnEnter",function(s) if unlocked() then P:Tip(s) end end)
    bar:SetScript("OnLeave",function(s) if GameTooltip:IsOwned(s) then GameTooltip:Hide() end end)
end
function P:Panel(id,w,h,name)
    local f=CreateFrame("Frame",name,UIParent)
    f:Hide()
    f.placeId=id
    f:SetSize(w,h)
    f:SetFrameStrata("HIGH")
    self:Place(f)
    return f
end
