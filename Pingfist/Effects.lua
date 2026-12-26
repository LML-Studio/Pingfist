-- Unparented from the HUD: its origin is always the player's screen.
local _, P=...
local C=P.ink
local lines={
    {"FAST TRAVEL, ON THE HOUSE!","SIGNED, SEALED, RESPAWNED.","THAT ONE HAD STYLE!"},
    {"TWO FOR ONE. KEEP THE CHANGE!","TWICE AS NICE!"},
    {"SOMEBODY CLIP THAT!","I'M JUST WARMING UP!"}
}
local function paint(f,scale)
    f.mark:SetSize(384*scale,202*scale)
end
local function stop(f)
    f:SetScript("OnUpdate",nil)
    f:Hide()
    f:SetAlpha(1)
    if f.mark then paint(f,1) end
end
local function step(f,dt)
    f.age=f.age+dt
    local t=f.age
    if t>=f.life then stop(f) return end
    if P.db.reduce then return end
    if f.mark then
        local k=t<.14 and (.48+.64*math.sin(t/.14*1.57))
              or t<.29 and (1.12-.18*((t-.14)/.15))
              or t<.42 and (.94+.06*((t-.29)/.13))
              or t<.76 and (1-.32*((t-.42)/.34)) or .68
        paint(f,k)
    end
    f:SetAlpha(math.min(1,t/.065,(f.life-t)/.34))
end
local function animate(f,life)
    f.age,f.life=0,life
    f:SetAlpha(1)
    f:Show()
    step(f,0)
    f:SetScript("OnUpdate",step)
end
function P:InitKO()
    local f=self:Panel("ko",384,208)
    self.ko=f
    f:SetFrameStrata("DIALOG")
    f.mark=self.art(f,"KO0",0,0,384,202)
    f.mark:ClearAllPoints()
    f.mark:SetPoint("CENTER")
    f.mark:SetRotation(math.rad(6))
    f.help=self.label(f,"DRAG   /   SCROLL TO RESIZE",45,181,294,23,15,C.dark)
    f.hint=self.art(f,"Key",62,180,260,26)
    self:Grip(f,f)
    local b=CreateFrame("Frame",nil,UIParent)
    b:Hide()
    b:SetSize(244,55)
    b:SetFrameStrata("HIGH")
    b:SetFrameLevel(self.board:GetFrameLevel()+9)
    self.balloon=b
    b:SetScript("OnHide",function(s) s:SetScript("OnUpdate",nil) end)
    self.art(b,"Hot",0,0,244,55)
    b.tag=self.label(b,"",14,4,216,19,14,C.gold)
    b.line=self.label(b,"",14,20,216,26,15)
    self:EditKO()
end
function P:EditKO()
    local f=self.ko
    local edit=not self.db.locked
    stop(f)
    stop(self.balloon)
    f:EnableMouse(edit)
    f:EnableMouseWheel(edit)
    f.help:SetShown(edit)
    f.hint:SetShown(edit)
    self:Place(f)
    if edit then
        self.tile(f.mark,"KO0")
        f:Show()
    end
end
function P:KillingBlow(test)
    if not self.ko or not self.db.locked then return end
    local now=GetTime()
    self.chain=(now-(self.lastHit or -10)<4 and test==self.lastTest) and self.chain+1 or 1
    self.lastHit,self.lastTest=now,test
    local tier=math.min(3,self.chain)
    local f=self.ko
    if self.db.duration>0 then
        self.tile(f.mark,"KO"..(tier-1))
        paint(f,self.db.reduce and .80 or 1)
        animate(f,self.db.duration)
    end
    self:Audio("KO",test)
    local b=self.balloon
    if self.db.bubble and self.board:IsShown() then
        local center=self.board:GetCenter()
        local left=center and (center*self.board:GetScale()>UIParent:GetWidth()*.5)
        b:ClearAllPoints()
        b:SetPoint(left and "TOPRIGHT" or "TOPLEFT",self.board,left and "TOPLEFT" or "TOPRIGHT",left and -5 or 5,0)
        b:SetClampedToScreen(true)
        P.Fit(b.tag,(test and P.L("TEST").."   /   " or "")..(tier==1 and P.L("KILLING BLOW") or P.L("COMBO").."  x"..self.chain))
        self.quip=(self.quip or 0)+1
        P.Fit(b.line,lines[tier][1+(self.quip-1)%#lines[tier]])
        animate(b,2.1)
    end
end
function P:TestKO()
    if not self.db.locked then self:Print("Lock the layout to play the test. The mark stays visible during editing.") return end
    self:KillingBlow(true)
end
function P:ClearEffects()
    if not self.ko then return end
    if self.db.locked then stop(self.ko) end
    stop(self.balloon)
    self.lastHit,self.chain=nil,0
end
