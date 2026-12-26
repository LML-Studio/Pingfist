local _, P = ...
P.media = "Interface\\AddOns\\Pingfist\\Media\\"
P.version = "0.1.0-alpha.6"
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
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffff67b9Pingfist|r  "..P.L(tostring(msg))) end
end
function P:CurrentMap() return self.demo or self.mapCode or "AB" end
function P:IsPreview() return self.demo ~= nil or not self.mapCode end
function P:LoadDB()
    if type(PingfistDB)~="table" then PingfistDB={} end
    local db=PingfistDB
    self.db=db
    db.schema=1
    self:InitLanguage()
    if db.dockY~=nil then db.dockY=clamp(db.dockY,-.5,.5,nil) end
    for key,value in pairs({locked=true,reportLocked=true,collapsed=false,auto=true,queue=true,sound=true,voice=true,bubble=true,reduce=false}) do
        if type(db[key])~="boolean" then db[key]=value end
    end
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
    f.pfFont=body and P.locale=="enUS" and STANDARD_TEXT_FONT or P.font or display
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
    function b:Paint(name)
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
        s.skin:SetVertexColor(.92,1,.78)
        if s.glyph then s.glyph:SetAlpha(.83) end
        s.title:SetShadowColor(.75,.04,.45,.65)
        s.title:SetShadowOffset(1,-1)
        P:Tip(s)
    end)
    b:SetScript("OnLeave",function(s)
        s.skin:SetVertexColor(1,1,1)
        if s.glyph then s.glyph:SetAlpha(1) end
        s.title:SetShadowOffset(0,0)
        if GameTooltip and GameTooltip:IsOwned(s) then GameTooltip:Hide() end
    end)
    b:SetScript("OnMouseDown",function(s)
        s:SetAlpha(.72)
        s.press={generation=P.callGeneration,preview=s.intent and s.intent(s),map=P:CurrentMap(),practice=P:IsPreview(),action=s.action,index=s.index,locked=P.db.locked}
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
        if p and (p.cancelled or (s.tactical and p.generation~=P.callGeneration) or (s.intent and p.preview~=s.intent(s))
            or p.locked~=P.db.locked or p.action~=s.action or p.index~=s.index or p.map~=P:CurrentMap() or p.practice~=P:IsPreview()) then return end
        if key~="LeftButton" and not s.right then return end
        if not s.silent then P:Audio("TapA") end
        click(s,key)
    end)
    return b
end
function P:Audio(id, retry)
    if not self.db.sound or (id=="KO" and not self.db.voice) then return end
    -- A rejected cue may be missing or temporarily muted. Keep the player's
    -- preference and let TEST K.O. check again without retrying on every kill.
    if id=="KO" and self.koPlayable==false and not retry then return end
    if id=="KO" and self.voiceHandle and StopSound then pcall(StopSound,self.voiceHandle,60) end
    local ok,playing,handle=pcall(PlaySoundFile,media..id..".ogg","SFX")
    if id~="KO" then return end
    local accepted=ok and safe(playing) and playing==true
    self.voiceHandle=accepted and safe(handle) and type(handle)=="number" and handle or nil
    self.koPlayable=accepted
    if self.config and self.config:IsShown() then self:RefreshConfig() end
end
function P:Place(f,px,py,remember)
    local d=self.db[f.placeId]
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
    d.s=clamp(f:GetScale()+step,k and .45 or f.placeId=="lobby" and .5 or .75,visible,1)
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
