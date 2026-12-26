-- Each map owns its silhouettes. Only the visible map receives clicks.
local _, P=...
local C,art,label,button,at=P.ink,P.art,P.label,P.button,P.at
local L,fit=P.L,P.Fit
local function initial(s) return (s:gsub("^[a-z]",string.upper)) end
local function upper(s) return P.locale=="enUS" and s:upper() or s end
local start={WSG=6,AB=5,DS=5,AV=17}
local buttons={
    inc={"INC",0},help={"HELP",1},clear={"CLEAR",2},attack={"ATTACK",3},
    defend={"DEFEND",4},mid={"TAKE MID",5},hold={"HOLD",6},cap={"CAP NOW",7},
    push={"OFFENSE",3},guard={"PROTECT",4},opening={"OPENING",11},
}
local function background(key)
    if key=="hold" or key=="help" then return "Hot" end
    if key=="cap" or key=="clear" then return "Alive" end
    if key=="mid" or key=="defend" or key=="guard" then return "Sky" end
    return "Key"
end
local function actionTip(b)
    if b.action=="inc" then return L("Incoming at %s  /  Choose count"):format(P:NodeName(b.index)) end
    local line,err=P:Describe(b.action,b.index)
    return line or err
end
local function clock(s) return ("%d:%02d"):format(math.floor(math.ceil(s)/60),math.ceil(s)%60) end
local function resetBudget()
    local n,wait=P:Budget()
    P.board.stock:SetText(n>0 and ("x"..n) or L("%.1fs"):format(wait))
    if n==2 or not P.board:IsShown() then return end
    if not P.recover then
        P.recover=C_Timer.NewTimer(n==0 and .1 or math.max(.25,wait+.02),function()
            P.recover=nil
            if P.board:IsShown() then resetBudget() end
        end)
    end
end
function P:Feedback(line,kind,raw)
    local h=self.board
    h.message:SetText(raw and line or L(line))
    fit(h.source,kind or (self:IsPreview() and "PRACTICE  /  NO CHAT" or L("LIVE").."  /  "..self:CurrentMap()))
end
local function send(action,index,count,extra,owner)
    if not P.db.locked or not P.board:IsShown() then return end
    P:ClearEffects()
    local ok,text,where=P:Call(action,index,count,extra,owner)
    if not ok and owner then P:Refresh() end
    P:Feedback(text,ok and (where=="PREVIEW" and "PRACTICE  /  NO CHAT" or L("REQUEST").."  /  "..L(where)) or "CHECK",ok)
    P:Audio(not ok and "Blocked" or action=="help" and "Shield" or action=="heal" and "Mend" or action=="dispel" and "Cleanse" or "Call")
    resetBudget()
end
function P:CancelCount()
    if self.picker then self.picker:Hide() end
end
local function validateCount()
    local b=P.picker
    if not b:IsShown() then return false end
    if b.map~=P:CurrentMap() or b.selected~=P.chosen or b.demo~=P:IsPreview()
        or b.owner~=P:Control(b.selected) or (not b.demo and P.completed) then
        P:CancelCount()
        return false
    end
    return true
end
local function extra()
    return IsShiftKeyDown() and 2 or P.picker.extra
end
local function previewAmount()
    local b=P.picker
    if not b:IsVisible() then return end
    local v=b.hover or b.input:GetText()
    local txt,reason=P:Describe("inc",b.selected,v,extra())
    fit(b.out,txt or L(reason or "Choose incoming count"),true)
    for i=0,4 do b.allies[i]:Paint(i==extra() and "Hot" or "Plate") end
end
local function commit(amount)
    local b=P.picker
    if not validateCount() then return end
    local v=amount or b.input:GetText()
    local e,i,owner=extra(),b.selected,b.owner
    if not P:Describe("inc",i,v,e) then previewAmount() return end
    P:CancelCount()
    send("inc",i,v,e,owner)
end
local function fullLine(parent,text,x,y,w,h)
    local region=CreateFrame("Frame",nil,parent)
    at(region,x,y,w,h)
    region:EnableMouse(true)
    region.rawTip=true
    region:SetScript("OnEnter",function(s)
        if text.IsTruncated and text:IsTruncated() then s.tip=text:GetText() P:Tip(s) end
    end)
    region:SetScript("OnLeave",function(s) if GameTooltip and GameTooltip:IsOwned(s) then GameTooltip:Hide() end end)
    region:SetScript("OnHide",region:GetScript("OnLeave"))
end
local function picker(board)
    local b=CreateFrame("Frame","PingfistIncoming",board)
    P.picker=b
    b:Hide()
    b:SetFrameLevel(board:GetFrameLevel()+12)
    at(b,0,321,356,226)
    b:EnableMouse(true)
    art(b,"Call",-4,-2,364,231,"BACKGROUND")
    b.name=label(b,"",27,17,259,23,21,C.gold,"LEFT")
    button(b,298,15,30,28,"","Cancel",function() P:CancelCount() end):Glyph("Keys",4,20)
    for i,v in ipairs({"1-2","3-5","5-10","10+"}) do
        local a=button(b,21+(i-1)*79,46,78,40,v,nil,function() commit(v) end,"Key",21)
        a.silent,a.tactical=true,true
        a:HookScript("OnEnter",function() b.hover=v previewAmount() end)
        a:HookScript("OnLeave",function() b.hover=nil previewAmount() end)
    end
    label(b,"SEND",23,92,52,31,16,C.ice)
    b.allies={}
    for i=0,4 do
        local v=i
        b.allies[v]=button(b,79+i*50,90,49,34,i==0 and "-" or tostring(i),"Reinforcements",function() b.extra=v previewAmount() end)
    end
    label(b,"EXACT",26,133,55,32,16,C.paper)
    local t=CreateFrame("EditBox",nil,b,"InputBoxTemplate")
    b.input=t
    t:SetAutoFocus(false)
    t:SetMaxLetters(2)
    t:SetNumeric(true)
    at(t,93,135,38,28)
    t:SetScript("OnTextChanged",function() b.hover=nil previewAmount() end)
    t:SetScript("OnEscapePressed",function() P:CancelCount() end)
    -- Enter never sends a call while editing the number.
    t:SetScript("OnEnterPressed",function(s) s:ClearFocus() end)
    local exact=button(b,140,131,188,36,"CALL EXACT","1-40 enemies  /  Shift adds 2 allies",function() commit() end,"Hot",17)
    exact.silent,exact.tactical=true,true
    b.out=label(b,"",20,170,316,39,15,C.gold)
    b.out:SetWordWrap(true)
    fullLine(b,b.out,20,170,316,39)
    b:SetScript("OnShow",function(s) s:RegisterEvent("MODIFIER_STATE_CHANGED") end)
    b:SetScript("OnEvent",previewAmount)
    b:SetScript("OnHide",function(s)
        s:UnregisterEvent("MODIFIER_STATE_CHANGED")
        s.map,s.selected,s.demo,s.owner=nil,nil,nil,nil
        s.extra,s.hover=nil,nil
        t:ClearFocus()
        t:SetText("")
        s.out:SetText("")
    end)
    table.insert(UISpecialFrames,"PingfistIncoming")
end
local function perform(b)
    if not P.db.locked or b.code~=P:CurrentMap() then return end
    local i,key=b.index,b.action
    if i~=P.chosen then P:Choose(i) else P:CancelCount() end
    if key~="inc" then send(key,i) return end
    P:ClearEffects()
    local q=P.picker
    q.map,q.selected,q.extra,q.demo=b.code,i,0,P:IsPreview()
    q.owner=P:Control(i)
    fit(q.name,upper(P:NodeName(i)).."   /   "..L("INC"))
    q.input:SetText("")
    q:Show()
    previewAmount()
end
local function row(parent,count)
    local r={}
    for j=1,count do
        local b=button(parent,0,0,22,22,"",actionTip,perform)
        b.silent,b.tactical=true,true
        b.rawTip=true
        b.intent=actionTip
        b:Glyph("Moves",0,21)
        r[j]=b
    end
    return r
end
local function fill(r,list,index,cx,y,small)
    local n=#list
    for j,b in ipairs(r) do
        local key=list[j]
        b:SetShown(key~=nil)
        if key then
            local w=small and 26 or math.floor(348/n)
            local h=small and 26 or 42
            local a=buttons[key]
            b.index,b.action,b.code=index,key,P:CurrentMap()
            at(b,math.floor(cx-n*w*.5+(j-1)*w),y,w-1,h)
            at(b.skin,0,0,w-1,h)
            b:Paint(background(key))
            local inline=n<=3 and not small
            local sz=small and 19 or inline and 27 or 20
            b:Glyph("Moves",a[2],sz,inline and (w*.5-40) or nil)
            b.glyph:ClearAllPoints()
            b.glyph:SetPoint("CENTER",b,"CENTER",inline and -28 or 0,n>=4 and not small and 7 or 0)
            if inline then at(b.title,w*.5-14,2,w*.5+3,h-5)
            else at(b.title,3,19,w-7,20) end
            fit(b.title,not small and a[1] or "")
            if GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(b) then P:Tip(b) end
        end
    end
end
local shades={allied="Sky",enemy="Hot",fight="Key",neutral="Plate",unknown="Plate"}
local spotTypes={Roof=8,Tunnel=9,Ramp=10,Flag=11,["2F"]=12,ToT=13}
local function pointTip(b)
    if b.code=="WSG" then
        local name=P:NodeName(b.index)
        if P.locale=="enUS" then name=name:gsub("%f[%a][a-z]",string.upper) end
        return initial(name).."\n"..L("Left: EFC  /  Right: our FC")
    end
    local owner=P:Control(b.index)
    return initial(P:NodeName(b.index)).."  /  "..L(initial(owner)).."  /  "..L("Select")
end
local function onPoint(b,key)
    if not P.db.locked or b.code~=P:CurrentMap() then return end
    P:Choose(b.index)
    if b.code=="WSG" then send(key=="RightButton" and "ffc" or "efc",b.index) end
end
local function addMap(code)
    local h=P.board
    local pane=CreateFrame("Frame",nil,h)
    pane:Hide()
    local valley=code=="AV"
    local w,height=valley and 226 or 340,340
    at(pane,(356-w)/2,100,w,height)
    art(pane,code,0,0,w,height,"BACKGROUND")
    pane.points={}
    if code=="WSG" then
        for _,xy in ipairs({{.24,.38},{.76,.62}}) do
            P.tile(art(pane,nil,w*xy[1]-10,height*xy[2]-10,20,20),"Moves",9)
        end
    end
    for i,node in ipairs(P.nodes[code]) do
        local x,y=math.floor(w*node.x),math.floor(height*node.y)
        local ws=code=="WSG"
        local bw=ws and ((node.short=="Berserk" or node.short=="Tunnel") and 40 or 37) or valley and 25 or 84
        local bh=ws and 36 or valley and 25 or 53
        local b=button(pane,x-bw/2,y-bh/2,bw,bh,"",pointTip,onPoint,"Plate",ws and 12 or 14)
        b.code,b.index,b.right,b.silent,b.tactical=code,i,ws,ws,ws
        if ws then
            local sym=spotTypes[node.short]
            if sym then b:Glyph("Keys",sym,19)
            elseif node.short=="GY" then b:Glyph("Sites",14,19)
            else b:Glyph("Moves",i==6 and 3 or 8,19) end
            at(b.glyph,(bw-19)/2,2,19,19)
            at(b.title,0,18,bw,16)
            fit(b.title,node.short)
        elseif valley then
            b:Glyph("Sites",node.icon,22)
            local left=(i==17 and 24 or i==21 and -60 or -20)
            local top=(i==17 or i==21) and 4 or 22
            b.back=art(b,"Plate",left-2,top-1,69,18,"ARTWORK")
            b.name=label(b,node.short,left,top,65,15,12,C.gold)
            b.name:SetShadowColor(0,0,0,1)
            b.name:SetShadowOffset(1,-1)
            if i>17 then label(b,"*",16,-5,12,14,18,C.gold) end
            b.avClock=label(b,"",22,4,34,16,13,C.gold)
            b.avClock:SetShadowColor(0,0,0,1)
            b.avClock:SetShadowOffset(1,-1)
        else
            b:Glyph("Sites",node.icon,39)
            at(b.glyph,23,0,39,39)
            at(b.skin,0,31,84,21)
            at(b.title,0,31,84,20)
            fit(b.title,(code=="DS" and i==1 and "SHIPWRECK" or code=="DS" and i==2 and "TOWER" or node.name):upper())
            b.quick=row(pane,4)
            b.stopwatch=label(b,"",61,2,33,17,14,C.gold)
            b.stopwatch:SetShadowColor(0,0,0,1)
            b.stopwatch:SetShadowOffset(1,-1)
        end
        pane.points[i]=b
    end
    h.maps[code]=pane
    return pane
end
function P:Choose(i)
    self:CancelCount()
    self.chosen=i
    self:Refresh()
    self:Feedback(L("%s selected"):format(self:NodeName(i)))
end
local function status(h,code)
    local score=P.scores
    local preview=P:IsPreview()
    local st=preview and "|cffffe441"..L("PRACTICE   /   NO CHAT").."|r" or P.completed and "MATCH OVER" or P.preparing and "PREPARATION" or "LIVE"
    if not P.db.locked then st="DRAG THE HEADER   /   SCROLL TO RESIZE" end
    st=L(st)
    if preview or not P.db.locked then fit(h.score,st)
    elseif score then fit(h.score,"|cff6ee6ffA  "..score.alliance.."|r   "..st.."   |cffff79b6H  "..score.horde.."|r")
    elseif code=="WSG" then fit(h.score,L("EFC").."  "..upper(L(initial(P:FlagState("efc")))).."    /    "..L("OUR FC").."  "..upper(L(initial(P:FlagState("ffc")))))
    else fit(h.score,st.."    /    "..L(P.mapNames[code]:upper())) end
    local line,hint,pressure,split=P:PressureText()
    local n=0
    if pressure and pressure.enemies>0 then n=math.ceil(8*pressure.enemies/(pressure.allies+pressure.enemies)) end
    fit(h.near,line)
    h.near:SetTextColor(P.rgb(P:EnemyPlatesOff() and C.gold or C.ice))
    h.details.tip=hint
    h.details:EnableMouse(P.db.locked)
    for i,seg in ipairs(h.segments) do
        if split and i<=4 and i<=split.allies then seg:SetColorTexture(P.rgb(C.ice))
        elseif split and i>=5 and i-4<=split.plates then seg:SetColorTexture(P.rgb(C.rose))
        elseif i<=n then seg:SetColorTexture(P.rgb(n<4 and C.mint or n<6 and C.gold or "ff425b"))
        else seg:SetColorTexture(.20,.10,.29,1) end
    end
    resetBudget()
end
function P:Refresh()
    local h=self.board
    if not h or not h:IsShown() then return end
    local code=self:CurrentMap()
    if h.horde~=self.horde or h.teamKnown~=self.teamKnown then
        self:CancelConfirm()
        h.horde,h.teamKnown=self.horde,self.teamKnown
    end
    if code~=self.drawn then
        self:CancelCount()
        self.chosen=start[code]
        self.drawn=code
        self:Feedback(code=="WSG" and "Left: EFC   /   Right: our flag carrier" or "Select an objective or use its shortcuts.")
    end
    local pane=h.maps[code] or addMap(code)
    validateCount()
    local counting=false
    for key,f in pairs(h.maps) do f:SetShown(code==key) end
    self.tile(h.portrait,code..(self.horde and "H" or "A"))
    fit(h.map,self.mapNames[code]:upper())
    local site=self.nodes[code][self.chosen]
    local title=self:NodeName(self.chosen)
    if P.locale=="enUS" and #title>15 then title=site.short end
    if code=="WSG" and site.name=="Berserker Hut" then title=site.north==self.horde and "Our Berserker" or "Their Berserker" end
    fit(h.place,upper(L(title)))
    if h.place.GetUnboundedStringWidth and h.place:GetUnboundedStringWidth()>h.place:GetWidth() then fit(h.place,site.short) end
    for i,b in ipairs(pane.points) do
        local n=self.nodes[code][i]
        local selected=i==self.chosen
        if GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(b) then self:Tip(b) end
        if code=="WSG" then
            b:Paint(selected and "Key" or n.north==nil and "Plate" or n.north==self.horde and "Sky" or "Hot")
        else
            local state,t=self:Control(i)
            b:Paint(selected and "Key" or shades[state] or "Plate")
            if t then counting=true end
            if b.name then
                local named=i==4 or i==13 or i==17 or i==20 or i==21
                b.name:SetShown(named)
                b.back:SetShown(named)
                b.avClock:SetText(t and clock(t) or "")
            end
            if b.quick then
                b.stopwatch:SetText(t and clock(t) or "")
                fill(b.quick,self:Actions(i),i,math.floor(340*n.x),math.floor(340*n.y)+27,true)
            end
        end
    end
    fill(h.row,self.preparing and not self:IsPreview() and {"opening"} or self:Actions(self.chosen),self.chosen,178,451,false)
    status(h,code)
    if counting and not h.counting then
        h.counting=C_Timer.NewTimer(1,function() h.counting=nil P:Refresh() end)
    end
    h.fold:SetShown(self.db.locked)
    self.tile(h.lock.glyph,"Edge",self.db.locked and 0 or 1)
    h.grip:EnableMouse(not self.db.locked)
    h.grip:EnableMouseWheel(not self.db.locked)
end

function P:InitBoard()
    local h=self:Panel("board",356,548,"PingfistBoard")
    self.board=h
    h.maps={}
    art(h,"Portrait",1,6,354,67,"BACKGROUND")
    h.portrait=art(h,"ABA",6,-3,70,70)
    h.map=label(h,"",80,16,153,15,13,C.gold,"LEFT")
    h.place=label(h,"",80,29,145,26,18,C.paper,"LEFT")
    h.grip=CreateFrame("Frame",nil,h)
    at(h.grip,3,1,225,67)
    self:Grip(h,h.grip)
    local function icon(x,y,tile,tip,fn,skin)
        local a=button(h,x,y,28,28,"",tip,fn,skin or "Plate")
        return a:Glyph("Keys",tile,19)
    end
    -- The fold follows the inside edge. Keep the header clear for dragging.
    h.lock=button(h,235,17,33,34,"",function() return P.db.locked and "Unlock HUD and K.O." or "Lock layout" end,
        function() P:SetLocked(not P.db.locked) end,false):Glyph("Edge",0,32)
    h.gear=button(h,272,17,33,34,"","Settings",function() P:Config() end,false):Glyph("Edge",2,32)
    h.close=button(h,310,14,34,36,"","Hide panel",function() P:Close() end,false):Glyph("Edge",3,33)
    h.fold=button(h,-26,231,28,74,"","Collapse to screen edge",function() P:Collapse(true) end,false)
    h.fold.skin:Show()
    h.near=label(h,"",80,54,135,16,12,C.ice,"LEFT")
    h.details=CreateFrame("Frame",nil,h)
    at(h.details,80,52,254,18)
    h.details:SetScript("OnEnter",function(f) P:Tip(f) end)
    h.details:SetScript("OnLeave",function(f) if GameTooltip:IsOwned(f) then GameTooltip:Hide() end end)
    h.segments={}
    for i=1,8 do h.segments[i]=art(h,nil,218+(i-1)*13+(i>4 and 5 or 0),58,11,7) end
    for j,k in ipairs({"heal","dispel"}) do
        local a=icon(9+(j-1)*29,53,4+j,function() return "/say  •  "..(self:Describe(k,1) or L("Chat unavailable.")) end,function() send(k) end,j==1 and "Alive" or "Sky")
        a.silent,a.tactical=true,true
    end
    art(h,"Plate",72,70,270,23,"BACKGROUND")
    h.score=label(h,"",77,70,260,22,13)
    h.row=row(h,5)
    art(h,"Call",0,495,356,52,"BACKGROUND")
    h.source=label(h,"",19,500,265,14,13,C.gold,"LEFT")
    h.message=label(h,"",19,514,284,27,14,C.paper,"LEFT")
    h.message:SetWordWrap(true)
    fullLine(h,h.message,19,514,277,27)
    h.stock=label(h,"",298,502,42,31,18,C.gold)
    picker(h)
    h:SetScript("OnHide",function()
        P:CancelConfirm()
        P:CancelCount()
        if P.balloon then P.balloon:Hide() end
        if h.counting then h.counting:Cancel() h.counting=nil end
        if P.recover then P.recover:Cancel() P.recover=nil end
    end)
    local d=button(UIParent,0,0,44,92,"","Click to expand. Drag up or down.",function(s)
        if not s.dragged then P:Collapse(false) end
    end,false,15)
    d:Hide()
    d.skin:Show()
    d:SetFrameStrata("HIGH")
    d:Glyph("Logo",nil,31)
    d:RegisterForDrag("LeftButton")
    d:HookScript("OnMouseDown",function(s) s.dragged=nil end)
    local function stop(s)
        s:SetScript("OnUpdate",nil)
        s:SetAlpha(1)
    end
    d:SetScript("OnDragStart",function(s)
        if not s:IsVisible() then return end
        local _,startY=GetCursorPosition()
        local scale=UIParent:GetEffectiveScale()
        if scale<=0 then return end
        local H=UIParent:GetHeight()
        local y=s.offset
        s.dragged=true
        s:SetScript("OnUpdate",function()
            if (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) or scale~=UIParent:GetEffectiveScale() or H~=UIParent:GetHeight() then stop(s) return end
            local _,cy=GetCursorPosition()
            P:Dock(y+(cy-startY)/scale)
        end)
    end)
    d:SetScript("OnDragStop",stop)
    d:HookScript("OnHide",stop)
    self.dock=d
    self:Dock()
end
function P:Dock(y)
    local d,b=self.dock,self.board
    local left=self.db.board.x<0
    local side=left and "LEFT" or "RIGHT"
    local H=UIParent:GetHeight()
    if not d or H<=0 then return end
    if d.side~=side then
        d.side=side
        at(b.fold,left and 354 or -26,231,28,74)
        self.tile(b.fold.skin,"Edge",left and 4 or 5)
        self.tile(d.skin,"Edge",left and 6 or 7)
        at(d.glyph,left and 3 or 10,7,31,31)
        at(d.title,left and 0 or 6,37,38,22)
    end
    local limit=math.max(0,(H-d:GetHeight())/2-2)
    d.offset=self.clamp(y or (self.db.dockY or self.db.board.y)*H,-limit,limit,0)
    if y then self.db.dockY=d.offset/H end
    d:ClearAllPoints()
    d:SetPoint(side,UIParent,side,0,d.offset)
    d.title:SetText(self:CurrentMap())
end
function P:Collapse(on)
    if not self.db.locked then return end
    self:CancelConfirm()
    self.db.collapsed=not not on
    self:CancelCount()
    self:Dock()
    self.board:SetShown(not on)
    self.dock:SetShown(on)
    if not on then
        self:Place(self.board)
        self:Refresh()
        self:Feedback("Panel restored.")
    end
end
function P:Open(resume)
    if self.guide then self.guide:Hide() end
    self:CancelConfirm()
    self:CancelCount()
    self:Place(self.board)
    self.board:SetFrameStrata(SettingsPanel and SettingsPanel:IsShown() and "DIALOG" or "HIGH")
    if not resume then self.db.collapsed=false end
    self:Dock()
    self.dock:SetShown(self.db.collapsed)
    self.board:SetShown(not self.db.collapsed)
    self:Refresh()
    if self.board:IsShown() and self.board.source:GetText()==L("CHECK") then self:Feedback("Select a location.") end
end
function P:Close()
    if not self.db.locked then self:SetLocked(true) end
    self:CancelCount()
    self.board:Hide()
    self.dock:Hide()
    self.demo=nil
    self.drawn=nil
end
function P:Toggle()
    if self.dock:IsShown() then self:Collapse(false)
    elseif self.board:IsShown() then self:Close()
    else self:Open() end
end
function P:SetLocked(locked)
    self.db.locked=not not locked
    self:CancelCount()
    self:Open()
    self:EditKO()
    if locked then self:Feedback("Layout saved.",not self.demo and "LAYOUT")
    else self:Feedback("Drag the header and K.O. separately.","LAYOUT") end
    if self.config then self:RefreshConfig() end
    if self.lobby and self.lobby:IsShown() then self.lobby:Raise() end
end
function P:Preview(code)
    if not self.nodes[code] then return end
    self:CancelConfirm()
    self:ClearEffects()
    self.demo=code
    self.drawn=nil
    if self.db.locked then self:Open() else self:SetLocked(true) end
end
function P:Reset()
    self.db.dockY=nil
    self:SetReportLocked(true)
    for _,key in ipairs({"board","lobby","settings","ko"}) do
        local d=self.db[key]
        d.x,d.y,d.s=key=="board" and .345 or key=="settings" and -.24 or 0,0,1
    end
    self:SetLocked(true)
    self:Reflow()
end
function P:Reflow()
    for _,f in ipairs({self.board,self.ko,self.config,self.lobby}) do self:Place(f) end
    self:Dock()
    if self.guide then self:FitGuide() end
end
