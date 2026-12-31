-- Unit probes for the public contracts only. No protected-frame simulation.
local frames, timers = {}, {}
local API = {}
strmatch=string.match
local function nop() end
function API:GetName() return self.name end
function API:GetVertexColor() return 1,1,1,1 end
function API:SetTexture(s) self.file=s end
function API:SetDrawLayer(layer,sublevel)
    assert(not sublevel or (sublevel>=-8 and sublevel<=7),"invalid texture sublevel")
    self.layer,self.sublevel=layer,sublevel or 0
end
function API:GetDrawLayer() return self.layer,self.sublevel or 0 end
function API:RegisterEvent(event) self.events[event]=true end
function API:SetScript(event,f) self.scripts[event]=f end
function API:GetScript(event) return self.scripts[event] end
function API:HookScript(event,f)
    local before=self:GetScript(event)
    self:SetScript(event,function(b,...) if before then before(b,...) end;f(b,...) end)
end
function API:run(event,...) local f=self:GetScript(event);if f then f(self,...) end end
function API:Hide()
    if self.shown then self.shown=false;self:run("OnHide") end
end
function API:Show()
    if not self.shown then self.shown=true;self:run("OnShow") end
end
function API:IsShown() return self.shown end
function API:IsOwned(w) return self.owner==w end
function API:SetOwner(w) self.owner=w end
function API:SetPoint(...) self.point={...} end
function API:SetSize(w,h) self.width=w;self.height=h end
function API:GetWidth() return self.width end
function API:GetHeight() return self.height end
function API:GetParent() return self.parent end
function API:SetParent(b) self.parent=b end
function API:AddLine(text) table.insert(self.lines,text) end
function API:CreateAnimationGroup() return CreateFrame("AnimationGroup",nil,self) end
function API:CreateAnimation() return CreateFrame("Animation",nil,self) end
for _,fn in ipairs({"ClearAllPoints","SetAllPoints","SetFixedFrameStrata","SetFixedFrameLevel",
  "RegisterForClicks","RegisterForDrag","SetHighlightTexture",
  "SetOrder","SetDuration","SetFromAlpha","SetToAlpha","SetStartDelay","SetToFinalAlpha","LockHighlight","UnlockHighlight"}) do
    API[fn]=nop
end
function CreateFrame(kind,name,parent)
    local b=setmetatable({kind=kind,parent=parent,name=name,shown=true,events={},scripts={},lines={}}, {__index=API})
    table.insert(frames,b)
    if name then assert(not _G[name], "duplicate "..name);_G[name]=b end
    return b
end
function hooksecurefunc(b,key,fn)
    local old=b[key]
    b[key]=function(...) old(...);fn(...) end
end
function securecallfunction(fn,...) return fn(...) end
function InCombatLockdown() return combat end
function GetMinimapShape() return shape or "ROUND" end
C_AddOns={IsAddOnLoaded=function(a) assert(a=="SMBHUD");return suite or loading or false,suite or false end}
C_Timer={After=function(t,f) table.insert(timers,f) end}
function flush()
    local count=0
    while #timers>0 do
        count=count+1
        assert(count<20,"refresh loop")
        table.remove(timers,1)()
    end
end
function fire(event,...)
    for _,b in ipairs(frames) do if b.events[event] then b:run("OnEvent",event,...) end end
    flush()
end
SlashCmdList,hash_SlashCmdList,hash_ChatTypeInfoList={},{},{}
function IsSecureCmd(c) return c=="/HELP" end
local registered=0
function settings()
    Settings={RegisterCanvasLayoutCategory=function(f,t)
        assert(t=="iPeel");page=f;return {name=t}
    end, RegisterAddOnCategory=function(category)
        registered=registered+1;assert(category.name=="iPeel");assert(registered==1)
    end}
end
UIParent=CreateFrame("Frame","UIParent");UIParent:SetSize(1920,1080)
Minimap=CreateFrame("Frame","Minimap",UIParent);Minimap:SetSize(140,140)
GameTooltip=CreateFrame("GameTooltip","GameTooltip",UIParent)

-- Stateful mock of the subset of public frame methods used in the HUD.
settings()
P={}
date=os.date
time=os.time
function API:SetMovable(v) self.movable=v end
function API:SetTextInsets(...) self.insets={...} end
function API:Enable() self.disabled=false end
function API:Disable() self.disabled=true end
function API:IsEnabled() return not self.disabled end
function API:SetEnabled(v) self.disabled=not v end
function API:SetCursorPosition(i) self.position=i end
function API:SetBlendMode(v) self.blend=v end
function API:HasFocus() return self.focused end
function API:GetAlpha() return self.alpha or 1 end
STANDARD_TEXT_FONT='std.ttf'
UISpecialFrames={}
function API:SetShown(v) if v then self:Show() else self:Hide() end end
function API:SetScale(v) self.scale=v end
function API:GetScale() return self.scale or 1 end
function API:GetEffectiveScale() return self:GetScale()*(self.parent and self.parent:GetEffectiveScale() or 1) end
function API:GetCenter()
 local p=self.point
 if self==UIParent then return self.width/2,self.height/2 end
 if p and p[1]=='CENTER' and p[2]==UIParent then
  return UIParent.width/(2*self:GetScale())+p[4],UIParent.height/(2*self:GetScale())+p[5]
 end
 return 300,500
end
function API:CreateFontString(_,l) local t=CreateFrame("FontString",nil,self);t.layer=l;return t end
-- Approximate text width for control flow only. No fonts or media are rendered.
function API:GetUnboundedStringWidth()
 local text=self.text or ''
 return #text*(self.fs or 14)*.49
end
function API:GetText()return self.text or '' end
function API:SetText(s) self.text=s self:run('OnTextChanged',false) end
function API:GetFrameLevel()return self.level or (self.parent and self.parent:GetFrameLevel()+1 or 1) end
function API:SetFrameLevel(v)self.level=v end
function API:SetFrameStrata(s)self.strata=s end
function API:SetWidth(w) self.width=w end
function API:SetAlpha(s) self.alpha=s end
function API:SetColorTexture(r,g,b,a) self.color={r,g,b,a} end
function API:SetTexCoord(l,r,t,b)self.tc={l,r,t,b}end
function API:SetRotation(r) self.r=r end
function API:SetTextColor(r,g,b) self.color={r,g,b,1} end
function API:SetJustifyH(s) self.align=s end
function API:SetFont(s,n) self.font=s self.fs=n return true end
function API:SetWordWrap(s) self.wrap=s end
function API:SetVertexColor(...)self.tint={...} end
function API:EnableMouse(v)self.mouse=v end
function API:EnableMouseWheel(v)self.wheel=v end
function API:UnregisterEvent(k)self.events[k]=nil end
function API:CreateTexture(_,l) local t=CreateFrame('Texture',nil,self);t.layer=l;return t end
function API:CreateLine(_,l) local t=CreateFrame("Line",nil,self);t.layer=l;return t end
function API:SetStartPoint(...) self.startPoint={...} end
function API:SetEndPoint(...) self.endPoint={...} end
function API:SetThickness(n) self.thickness=n end
local focus
function API:SetFocus() if focus then focus:ClearFocus() end;focus=self;self.focused=true end
function API:ClearFocus() if focus==self then focus=nil end;self.focused=false;self.highlighted=false end
function API:HighlightText() self.highlighted=true end
function API:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
for _,k in ipairs({'SetAutoFocus','SetNumeric','SetMaxLetters','SetShadowColor','SetShadowOffset','SetJustifyV','SetClampedToScreen','Raise'})do API[k]=nop end
local time,cx,cy=121,200,300
local tickers={}
function GetTime()return time end
function IsShiftKeyDown()return shift end
function GetCursorPosition()return cx,cy end
local function timer(s,fn,rep)
 local h={due=time+s,fn=fn,rep=rep}
 function h:Cancel() self.off=true end
 tickers[#tickers+1]=h
 return h
end
function C_Timer.NewTimer(s,fn)return timer(s,fn)end
function C_Timer.NewTicker(s,fn)return timer(s,fn,s)end
function advance(dt)
 time=time+dt
 for _,f in ipairs(frames)do if f:IsVisible() then f:run('OnUpdate',dt) end end
 for _,h in ipairs(tickers) do if not h.off and h.due<=time then
   if h.rep then h.due=time+h.rep else h.off=true end
   h.fn()
 end end
end
local audio={}
function PlaySoundFile(id,c) assert(c=='SFX') audio[#audio+1]=id return true,#audio end
function StopSound()end
local sends={}
function SendChatMessage(text,route) sends[#sends+1]=route..':'..text end
function IsInInstance() return live or false,live and 'pvp' or 'none' end
function GetInstanceInfo() return wsg and 'Warsong Gulch' or 'Arathi Basin','pvp',nil,nil,nil,nil,nil,wsg and 489 or 529 end
function UnitFactionGroup() return horde and "Horde" or "Alliance" end
function GetMaxBattlefieldID()return 4 end
function GetBattlefieldStatus(i) if ticket and i<=ticket then return 'queued',({'Arathi Basin','Darkspear Islands','Warsong Gulch','Alterac Valley'})[i] end return "none" end
function GetBattlefieldTimeWaited(i)return 50000*i end
function GetBattlefieldEstimatedWaitTime(i)return 65000*i end
function IsInGroup(n)return n==2 end
LE_PARTY_CATEGORY_INSTANCE=2
LE_PARTY_CATEGORY_HOME=1
local function press(b,key)
 assert(b and b:IsVisible(),'missing control')
 key=key or 'LeftButton'
 b:run('OnMouseDown',key)
 b:run('OnMouseUp',key)
 b:run('OnClick',key)
end

return {press=press, frames=frames, audio=audio, sends=sends,
        cursor=function(x,y) cx,cy=x,y end}
