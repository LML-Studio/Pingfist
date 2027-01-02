-- A single live phone. App renderers borrow controls from the current screen.
-- Nothing in the shell manufactures a battleground, an ally, or a chat receipt.
local _,P=...
local F={apps={},initializers={},ticks={},pool={},notes={},mode="off",app="",generation=0,
    fg="f7f9ff",dim="becbe1",card="283853",accent="83ceff"}
P.Phone=F
local path=P.media.."Phone\\"
F.path=path
local at,rgb=P.at,P.rgb
local function valid(v) return (not issecretvalue or not issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v)) end
function F:Read(fn,...)
    if type(fn)~="function" then return end
    local ok,a,b,c=pcall(fn,...)
    if ok and valid(a) and valid(b) and valid(c) then return a,b,c end
end
function F:Register(name,render) self.apps[name]=render end
function F:Init(fn) table.insert(self.initializers,fn) end
function F:Tick(fn) table.insert(self.ticks,fn) end
local audio={buzz="Buzz",tap="touch",send="sentmsg",recv="incmsg",camera="camerashutter",alarm="incmsg"}
local fallback={buzz="TapB",tap="TapA",send="Mend",recv="Focus",camera="TapC",alarm="Surge"}
function F:Sound(key)
    if not self.db or not P.db.sound or self.db.audio==0 or not audio[key] or not PlaySoundFile then return end
    local suffix=self.db.audio==1 and "Soft.ogg" or ".ogg"
    local ok,played,handle=pcall(PlaySoundFile,P.media..audio[key]..suffix,"SFX")
    if not ok or not played then ok,played,handle=pcall(PlaySoundFile,P.media..fallback[key]..suffix,"SFX") end
    if ok and played then return handle end
end
local function skin(w,h)
    return path..(w<h*1.55 and "App" or w<h*3 and "Card" or "Row")..".tga"
end
local function label(f,text,size,color,align,raw)
    f:SetTextColor(rgb(color or F.fg))
    f:SetJustifyH(align or "LEFT")
    f:SetJustifyV("MIDDLE")
    f:SetShadowOffset(0,0)
    P.FitPhone(f,text,size or 16,raw)
end
local function acquire(kind)
    local parent=F.messageParent or F.body
    local p=F.pool[kind]
    if not p then p={used=0}; F.pool[kind]=p end
    p.used=p.used+1
    local obj=p[p.used]
    if not obj then
        if kind=="Text" then obj=parent:CreateFontString(nil,"OVERLAY","GameFontNormal")
        elseif kind=="Image" or kind=="Box" then obj=parent:CreateTexture(nil,kind=="Box" and "BACKGROUND" or "ARTWORK")
        else obj=CreateFrame(kind,nil,parent) end
        p[p.used]=obj
    elseif obj:GetParent()~=parent then
        obj:SetParent(parent)
    end
    if kind=="Button" then obj.messageReveal,obj.messagePhoto=nil,nil end
    obj.messageY,obj.messageH,obj.messageHidden=nil,nil,nil
    obj:SetAlpha(1)
    obj:Show()
    return obj
end
function F:Text(x,y,w,h,text,size,color,align,raw)
    local f=at(acquire("Text"),x,y,w,h)
    label(f,text,size,color,align,raw)
    f:SetShadowOffset(0,0)
    if self:IsDesktop() then f:SetShadowColor(0,0,0,.7) f:SetShadowOffset(0,-1) end
    return f
end
function F:Box(x,y,w,h,c,a)
    local f=at(acquire("Box"),x,y,w,h)
    f:SetTexture(skin(w,h))
    f:SetVertexColor(rgb(c or self.card))
    f:SetAlpha(a or 1)
    f:SetTexCoord(0,1,0,1)
    return f
end
function F:Image(x,y,w,h,file,layer,sublevel)
    local f=at(acquire("Image"),x,y,w,h)
    -- The pool is shared with apps that use explicit film and control planes.
    if f.SetDrawLayer then f:SetDrawLayer(layer or "ARTWORK",sublevel or 0) end
    if f.letterMask and f.RemoveMaskTexture then f:RemoveMaskTexture(f.letterMask) f.letterMask=nil end
    f:SetTexture(file)
    f:SetVertexColor(1,1,1)
    f:SetTexCoord(0,1,0,1)
    f:SetBlendMode("BLEND")
    return f
end
function F:Icon(key,x,y,size) return self:Image(x,y,size,size,path..key..".tga") end
local function cursor()
    local x,y=GetCursorPosition()
    local k=F.root:GetEffectiveScale()
    return x/k,y/k
end
local function delta(b)
    local x,y=cursor()
    return x-b.startX,y-b.startY
end
local function drag(b)
    if b.arm~=F.generation or b.gesture~=F.gesture then
        b:SetScript("OnUpdate",nil)
    elseif b.phoneMove then b.phoneMove(b,delta(b)) end
end
local function down(b,key)
    key=key or "LeftButton"
    if key~="LeftButton" and not (b.phoneRight and key=="RightButton") then
        b.arm=nil
        return
    end
    F:Blur()
    b.phoneKey=key
    b.arm=F.generation
    b.gesture=F.gesture
    b.startX,b.startY=cursor()
    b:SetAlpha(.68)
    if b.phoneDown then b.phoneDown(b,key) end
    if b.phoneMove then b:SetScript("OnUpdate",drag) end
end
local function moved(b,x,y)
    if b.panDistance then return x*x+y*y>=b.panDistance*b.panDistance end
    return math.abs(x)>10 or math.abs(y)>10
end
local function up(b,key)
    b:SetAlpha(1)
    if b.phoneMove then b:SetScript("OnUpdate",nil) end
    if b.phoneKey~=(key or "LeftButton") or not b:IsVisible() then b.arm=nil return end
    if b.arm~=F.generation or b.gesture~=F.gesture then return end
    local x,y=delta(b)
    if b.swipe and moved(b,x,y) then
        b.arm=nil
        if b.phoneKey~="LeftButton" then return end
        F:Sound("tap")
        b.swipe(x,y)
    elseif b.phoneMove then b.phoneMove(b,0,0) end
end
local function click(b,key)
    if b.phoneKey~=(key or "LeftButton") then b.arm=nil return end
    if b.arm~=F.generation or b.gesture~=F.gesture or not b:IsVisible() then return end
    local x,y=delta(b)
    if b.swipe and moved(b,x,y) then up(b,key) return end
    b.arm=nil
    F:Sound("tap")
    if b.fn then b.fn(b,key) end
end
local function setupButton(b,x,y,w,h,text,fn,bg,fg,size,raw)
    at(b,x,y,w,h)
    if not b.face then
        b.face=b:CreateTexture(nil,"BACKGROUND")
        b.face:SetAllPoints()
        b.caption=b:CreateFontString(nil,"OVERLAY","GameFontNormal")
        b.shine=b:CreateTexture(nil,"HIGHLIGHT")
        b.shine:SetAllPoints()
        b.shine:SetAlpha(.12)
    end
    b.shine:ClearAllPoints()
    b.shine:SetAllPoints(b)
    b.shine:SetAlpha(.12)
    b:SetFrameLevel(b:GetParent():GetFrameLevel()+1)
    b.face:SetTexture(skin(w,h))
    b.shine:SetTexture(skin(w,h))
    b.face:SetVertexColor(rgb(bg or F.card))
    b.face:SetShown(bg~=false)
    at(b.caption,3,0,w-6,h)
    label(b.caption,text,size or 16,fg,"CENTER",raw)
    b.fn,b.swipe,b.phoneMove,b.phoneDown,b.arm=fn,nil,nil,nil,nil
    b.quickId=nil
    b.phoneKey,b.phoneRight,b.panDistance,b.folderDismiss=nil,nil,nil,nil
    b:Enable()
    b:EnableMouseWheel(false)
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("OnMouseWheel",nil)
    b:SetScript("OnMouseDown",down)
    b:SetScript("OnMouseUp",up)
    b:SetScript("OnClick",click)
    b:SetScript("OnEnter",nil)
    b:SetScript("OnLeave",nil)
    return b
end
function F:Button(...) return setupButton(acquire("Button"),...) end
function F:MessageClip(x,y,w,h) return at(acquire("Frame"),x,y,w,h) end
function F:Swipe(b,fn) b.swipe=fn return b end
function F:Input(x,y,w,h,text,max,fn,hint)
    local e=at(acquire("EditBox"),x,y,w,h)
    e:SetAutoFocus(false)
    e:SetScript("OnTabPressed",nil)
    e:SetFont(P.PhoneFont or STANDARD_TEXT_FONT or P.font,16,"")
    e:SetTextColor(rgb(self.fg))
    e:SetTextInsets(12,12,0,0)
    e:SetMaxLetters(max or 100)
    if not e.hint then
        e.fill=e:CreateTexture(nil,"BACKGROUND")
        e.fill:SetAllPoints()
        e.hint=e:CreateFontString(nil,"ARTWORK","GameFontNormal")
    end
    e.fill:SetTexture(skin(w,h))
    e.fill:SetVertexColor(rgb(self.card))
    at(e.hint,12,0,w-24,h)
    label(e.hint,hint,15,self.dim)
    e:SetScript("OnTextChanged",function(s,user)
        s.hint:SetShown(s:GetText()=="")
        if user then F:Sound("tap") end
    end)
    e:SetText(text or "")
    e.hint:SetShown(e:GetText()=="")
    e:SetCursorPosition(0)
    e:SetScript("OnEscapePressed",function(s) s:ClearFocus() end)
    e:SetScript("OnEditFocusGained",function() F:Sound("tap") end)
    local function submit(s)
        if not F.active or F.mode~="awake" or not s:IsVisible() or s:GetScript("OnEnterPressed")~=submit then return end
        local v=s:GetText()
        s:ClearFocus()
        F:Sound("tap")
        if fn then fn(v) end
    end
    e:SetScript("OnEnterPressed",submit)
    return e
end
function F:Blur()
    self.current,self.selectedAt=nil,nil
    if self.quickPreview then self.quickPreview() end
    if self.focusRing then self.focusRing:Hide() end
    if self.focusBase then self.focusBase:Hide() end
end
local function clear()
    if F.DisarmApps then F:DisarmApps() end
    F.powerStart=nil
    if F.power then F.power.arm=nil end
    if F.hold then F.hold:Hide() end
    F.messageParent,F.messageScroll=nil,nil
    F.generation=F.generation+1
    F.quickPreview=nil
    F:Blur()
    F.writing=nil
    F.slide=nil
    F.focusRing:Hide()
    F.homeData,F.flame,F.desktopBadge,F.arrival=nil,nil,nil,nil
    if F.unreadLayer then F.unreadLayer.layer:Hide() end
    if F.HideNotices then F:HideNotices() end
    for kind,p in pairs(F.pool) do
        for i=1,p.used do
            local obj=p[i]
            if kind=="EditBox" then obj:ClearFocus() obj:SetScript("OnTextChanged",nil) obj:SetText("")
            elseif kind=="Button" then
                obj.arm=nil
                obj:SetScript("OnUpdate",nil)
                obj:SetScript("OnMouseWheel",nil)
            elseif kind=="Image" then obj:SetTexture(nil) end
            obj:Hide()
        end
        p.used=0
    end
end
function F:Title(name,fn,raw)
    P.FitPhone(self.bar.title,name,21,raw,P.font)
    self.back=fn
end
function F:Back()
    if self.app=="home" then self:Dock()
    elseif self.back then self.back()
    else self:Home() end
end
function F:Toast(text,fn,raw)
    if not self.root or not self.root:IsShown() then return end
    self.toast.arm=nil
    -- Leave the physical Back key and the field tabs clear during a call.
    local inCall=self.fieldDeck and self.fieldDeck:IsShown()
    local w,h=inCall and 312 or 360,inCall and 38 or 56
    at(self.toast,inCall and 107 or 55,inCall and 61 or 68,w,h)
    at(self.toast.caption,3,0,w-6,h)
    P.FitPhone(self.toast.caption,text,15,raw)
    self.toast.fn=fn
    self.toast:Show()
    self.toast.ends=GetTime()+3
    self.toast:Raise()
    self:Animate()
end
-- Home keeps the arrival order even after a conversation is read. Only
-- pending entries belong in notes. Neither collection is a saved chat log.
local cards={}
function F:Previews()
    local recent={}
    for i=math.max(1,#cards-1),#cards do recent[#recent+1]=cards[i] end
    return recent
end
function F:Unread(kind,contains)
    local count=0
    for _,n in ipairs(self.notes) do
        if n.unread and n.app=="messages" and (not kind or n.kind==kind)
            and (not contains or contains(n.row)) then count=count+1 end
    end
    return count
end
local function readNote(n)
    n.unread=false
    if n.guide then n.guide.unread=false end
end
function F:MarkRead(test)
    local changed=false
    for i=#self.notes,1,-1 do
        if test(self.notes[i]) then
            readNote(table.remove(self.notes,i))
            changed=true
        end
    end
    if changed then self:UpdateHome(true) end
end
function F:RemoveNotes(test,suspend)
    local removed={}
    for i=#cards,1,-1 do
        local n=cards[i]
        if test(n) then
            table.remove(cards,i)
            removed[n]=true
            if not suspend then
                readNote(n)
                if n.guide then n.guide.dismissed=true end
            end
            if n.open and self.toast.fn==n.open then
                self.toast:Hide()
                self.toast.fn,self.toast.arm=nil,nil
            end
        end
    end
    if not next(removed) then return end
    for i=#self.notes,1,-1 do
        if removed[self.notes[i]] then table.remove(self.notes,i) end
    end
    if not self.collectNotes then self:UpdateHome(true) end
end
function F:DismissNote(note)
    self:RemoveNotes(function(n) return n==note end)
end
function F:Notify(kind,title,text,app,quiet,row,restore)
    if not self.active then return end
    if restore then
        for _,n in ipairs(cards) do if n.row==row then return n end end
    end
    if #cards>=30 then self:DismissNote(cards[1]) end
    local n={kind=kind,title=title,text=text,app=app or "messages",row=row,
        guide=row and row.tip and row or nil,unread=not restore or row.unread==true,
        stamp=restore and date("%H:%M",row.ended) or date("%H:%M")}
    if n.guide then n.guide.unread=n.unread end
    cards[#cards+1]=n
    if n.unread then self.notes[#self.notes+1]=n end
    if self.collectNotes then return n end
    self:UpdateHome(true)
    if restore or self.mode=="off" then return n end
    if self.Signal then self:Signal(n) end
    if not quiet then self:Sound("recv") end
    if not self:IsDesktop() then
        n.open=function() self:Follow(n) end
        self:Toast(title.."   "..text,n.open,true)
    end
    return n
end
function F:Follow(n)
    if not self.active or not n then return end
    for _,item in ipairs(cards) do
        if item==n then
            if n.kind=="contacts" then self:OpenWhisper(n.row)
            elseif n.app=="messages" then self:Thread(n.kind,nil,n.row)
            else
                self:Open(n.app)
                if self.app==n.app then self:MarkRead(function(other) return other==n end) end
            end
            return
        end
    end
end
function F:Home()
    self:Open("home")
    if self.pendingEdition and self.app=="home" and P.ShowWhatsNew then
        self.pendingEdition=P:ShowWhatsNew(true)=="busy" or nil
    end
end
function F:IsDesktop()
    return self.app=="home" or self.app=="launchers"
end
-- The field controls live in the phone case, outside the recycled app pool.
-- Only real button releases may switch the protected surface in combat.
function F:FieldLocked()
    return self.fieldDeck and InCombatLockdown()
end
-- Reserve the same space for the notification and pickup edges before combat.
-- Receiving either one must never move the phone or its secure controls.
local above,right=86,48
local function fitScale(dock)
    return math.min((UIParent:GetHeight()-8)/((dock and 400 or 820)+above),
        (UIParent:GetWidth()-8)/(470+right),1.1)
end
local function geometry(dock)
    local height=dock and 400 or 820
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local t=F.db
    local scale=math.max(.2,math.min(fitScale(dock),dock and t.dockScale or t.scale))
    local dx=w/2/scale-238
    local dy=h/2/scale-412
    local x=math.max(-dx,math.min(dx-right,(dock and t.dockX or t.x)*w/scale))
    if dock then
        return {"BOTTOM",x,math.max(0,math.min(h/scale-height-above,t.dockY*h/scale))},scale
    end
    return {"CENTER",x,math.max(-dy,math.min(dy-above,t.y*h/scale))},scale
end
local function savePositions(nav)
    for _,mode in ipairs({"awake","dock"}) do
        local pos,scale=geometry(mode=="dock")
        nav.power:SetAttribute(mode.."x",pos[2])
        nav.power:SetAttribute(mode.."y",pos[3])
        nav.power:SetAttribute(mode.."scale",scale)
    end
    nav.power:SetAttribute("docked",F.mode=="dock")
    nav.launch:SetShown(F.mode=="awake")
end
local function fieldButton(parent,x,y,w,h,script,finish)
    local b=at(CreateFrame("Button",nil,parent,"SecureHandlerClickTemplate"),x,y,w,h)
    b:RegisterForClicks("LeftButtonUp")
    b:SetAttribute("_onclick",[[if button~="LeftButton" or down or not self:IsVisible() then return end
]]..script)
    b:SetScript("PostClick",function(_,key,held)
        if key=="LeftButton" and not held then F:Sound("tap") finish() end
    end)
    return b
end
local function fieldNavigation(r)
    local nav=CreateFrame("Frame",nil,r,"SecureHandlerBaseTemplate")
    nav:Hide()
    nav.decks={}
    nav.launch=fieldButton(nav,54,673,85,87,[[
        local deck=self:GetFrameRef("deck")
        for i=2,deck:GetAttribute("total") do
            deck:GetFrameRef("page"..i):Hide()
        end
        deck:GetFrameRef("page1"):Show()
        deck:Show()
    ]],function() F:Open("call") end)
    local glow=P.art(nav.launch,"Phone\\App",13,1,59,59,"HIGHLIGHT")
    glow:SetAlpha(.15)
    -- The app surface sits above the launcher. Even a gap between controls
    -- belongs to the open app. Only the desktop exposes the Call target.
    nav.shield=at(CreateFrame("Frame",nil,r),54,673,85,87)
    nav.shield:EnableMouse(true)
    nav.shield:SetScript("OnMouseUp",function()
        if F.fieldExpired and F:IsDesktop() then F:Toast("Calls will refresh after combat.") end
    end)
    nav.shield:Hide()
    nav.power=fieldButton(nav,442,209,28,104,[[
        local phone=self:GetFrameRef("phone")
        local launch=self:GetFrameRef("launch")
        local dock=not self:GetAttribute("docked")
        local mode=dock and "dock" or "awake"
        local point=dock and "BOTTOM" or "CENTER"
        self:GetFrameRef("deck"):Hide()
        if dock then launch:Hide() else launch:Show() end
        phone:ClearAllPoints()
        phone:SetHeight(dock and 400 or 820)
        phone:SetScale(self:GetAttribute(mode.."scale"))
        phone:SetPoint(point,"$parent",point,self:GetAttribute(mode.."x"),self:GetAttribute(mode.."y"))
        self:SetAttribute("docked",dock)
    ]],function()
        if nav.power:GetAttribute("docked") then F:Dock() else F:Home() end
    end)
    SecureHandlerSetFrameRef(nav.power,"phone",r)
    SecureHandlerSetFrameRef(nav.power,"launch",nav.launch)
    nav.power:SetScript("OnMouseDown",function(_,key)
        if key=="LeftButton" and not InCombatLockdown() then F.powerStart=GetTime() F:Animate() end
    end)
    local function release() F.powerStart=nil end
    nav.power:SetScript("OnMouseUp",release)
    nav.power:SetScript("OnLeave",release)
    nav.power:SetScript("OnHide",release)
    -- A zone can disappear while the client still owns the combat lock.
    -- Block every old action immediately and retain the physical exits.
    nav.closed=at(CreateFrame("Frame",nil,r),47,100,376,640)
    nav.closed:EnableMouse(true)
    local bg=nav.closed:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.06,.10,.19,1)
    P.label(nav.closed,"No signal",0,255,376,46,24,"ffffff")
    P.label(nav.closed,"Tap Back or Home.",0,304,376,34,17,"becbe1")
    nav.closed:Hide()
    return nav
end
local function attachDeck(nav,map)
    local deck=nav.decks[map]
    if not deck then
        deck=F:BuildFieldDeck(map,nav)
        if not deck then return end
        at(deck,47,100,376,640)
        local function exit() F:Home() end
        local hide=[[self:GetFrameRef("deck"):Hide()]]
        deck.phoneBack=fieldButton(deck,0,-40,56,40,hide,exit)
        deck.phoneHome=fieldButton(deck,114,675,148,26,hide,exit)
        SecureHandlerSetFrameRef(deck.phoneBack,"deck",deck)
        SecureHandlerSetFrameRef(deck.phoneHome,"deck",deck)
        nav.decks[map]=deck
    end
    deck:SetFrameLevel(F.root:GetFrameLevel()+8)
    nav.back,nav.home=deck.phoneBack,deck.phoneHome
    SecureHandlerSetFrameRef(nav.launch,"deck",deck)
    SecureHandlerSetFrameRef(nav.power,"deck",deck)
    return deck
end
function F:SyncFieldDeck(map)
    if not self.root or not UIParent.SetAttribute or not SecureHandlerSetFrameRef or not self.BuildFieldDeck then return end
    if not self.active or P.demo or P.completed or not P.nodes[map] then map=nil end
    local nav=self.fieldNav
    if InCombatLockdown() then
        if self.fieldDeck and self.fieldMap~=map then
            self.fieldExpired=true
            nav.shield:Show()
            nav.closed:SetShown(self.fieldDeck:IsShown())
        end
        return
    end
    if self.fieldMap==map and not self.fieldExpired then
        if self.fieldDeck then
            if self.fieldDeck.messageRevision~=P.fieldMessageRevision then self.fieldDeck:UpdateMessages() end
            if P.preparing or self.fieldPreparing then self.fieldDeck:UpdateOpening() end
            self.fieldPreparing=P.preparing
        end
        if self.fieldReflow then self:Place() end
        return
    end
    self.fieldExpired=nil
    if self.fieldDeck then
        self.fieldDeck:Hide()
        nav:Hide()
        nav.shield:Hide()
        nav.closed:Hide()
        nav:ClearAllPoints()
        nav:SetParent(nil)
        self.fieldDeck,self.fieldMap=nil,nil
    end
    if map then
        self:EndBuzz()
        nav=nav or fieldNavigation(self.root)
        self.fieldNav=nav
        nav:SetParent(self.root)
        nav:SetAllPoints(self.root)
        local base=self.root:GetFrameLevel()
        nav.launch:SetFrameLevel(base+2)
        nav.shield:SetFrameLevel(base+3)
        self.body:EnableMouse(false)
        self.body:SetFrameLevel(base+4)
        nav.power:SetFrameLevel(base+6)
        nav.closed:SetFrameLevel(base+26)
        local deck=attachDeck(nav,map)
        if not deck then nav:ClearAllPoints() nav:SetParent(nil) return end
        self.fieldMap,self.fieldDeck=map,deck
        if deck.messageRevision~=P.fieldMessageRevision then deck:UpdateMessages() end
        deck:UpdateOpening()
        self.fieldPreparing=P.preparing
        savePositions(nav)
        nav.shield:SetShown(not self:IsDesktop())
        if self.mode=="awake" and self.app=="call" then deck:Reset() deck:Show() end
        nav:Show()
    end
    if self.fieldReflow then self:Place() end
    if self.app=="call" or self:IsDesktop() then self:Refresh() end
end
local function draw()
    clear()
    local home=F:IsDesktop()
    -- A folder borrows the wallpaper only. Keep the field launcher shielded.
    local wallpaper=home or F.app=="media"
    local light=F.db.theme=="Light"
    F.fg,F.dim,F.card,F.accent="f8faff","b9cce2","273957","8cdcff"
    if light and not wallpaper then F.fg,F.dim,F.card,F.accent="152745","495a70","d4e4f6","105bab" end
    F.case:SetTexture(path..(wallpaper and (light and "Lake" or F.db.theme) or light and "Light" or "Night")..".tga")
    F.bar:SetShown(not wallpaper)
    F.backGlyph:SetVertexColor(rgb(F.accent))
    F.lockGlyph:SetTexture(path..(P.db.locked and "Locked" or "Unlocked")..".tga")
    F.lockGlyph:SetVertexColor(rgb(not P.db.locked and (light and not wallpaper and "965016" or "ffcf5c") or F.fg))
    F.grip:SetShown(F.mode~="dock")
    F.grip.mark:SetVertexColor(rgb(F.fg))
    if not F:FieldLocked() then F.root:EnableMouseWheel(not P.db.locked) end
    F.dragger:EnableMouseWheel(not P.db.locked)
    F.statusTime:SetTextColor(rgb(F.fg))
    F.back=nil
    F.bar.title:SetTextColor(rgb(F.fg))
    at(F.body,47,home and 60 or 100,376,home and 751 or 640)
    F:Title("iPeel")
    if F.fieldDeck then
        F.fieldNav.shield:SetShown(not home or F.fieldExpired==true)
        F.fieldNav.closed:SetShown(F.fieldExpired and F.fieldDeck:IsShown() or false)
        if F.app=="call" and F.fieldDeck:IsShown() then
            F:Title(P.mapNames[F.fieldMap])
            return
        end
    end
    F.apps[F.app](F)
end
function F:Refresh()
    if not self.active or self.mode=="off" or self.cover:IsShown() then return end
    if P.db.reduce and self.fade then
        self.fade=nil
        self.body:SetAlpha(1)
    end
    draw()
    if self.UpdateNotices and self.app=="launchers" then self:UpdateNotices() end
    if self.UpdatePickups then self:UpdatePickups() end
end
-- The mixer and advanced settings can overlay a running app. Repaint only
-- screens whose controls change with motion, leaving other editors alone.
function F:RefreshMotion()
    if self.app=="wartalk" then self:ResetKekMotion() end
    if self.app=="wartalk" or self.app=="settings" then self:Refresh() end
end
function F:Open(name)
    if not self.active or not self.apps[name] then return end
    if not P.db.hudEnabled then P:Config() return end
    local locked=self:FieldLocked()
    if locked then
        if not self.root:IsShown() then P:Print("Open iPeel after combat.") return end
        if self.mode=="dock" and self.fieldNav.power:GetAttribute("docked") then
            self:Toast("Tap the side button to wake iPeel.") return
        end
        if self.fieldDeck:IsShown() and name~="call" then
            self:Toast("Tap Back or Home to leave Calls.") return
        end
        if name=="call" and not self.fieldDeck:IsShown() then
            self:Toast("Tap Call on the Home screen.") return
        end
    elseif self.fieldDeck then
        if name=="call" then self.fieldDeck:Reset() self.fieldDeck:Show()
        else self.fieldDeck:Hide() end
    end
    if self.app=="camera" and name~="camera" then self:CancelCamera() end
    local last=self.app
    self.taxiFromCall=name=="soulber" and (last=="call" or last=="soulber" and self.taxiFromCall) or nil
    if self.RouteApps then self:RouteApps(name) end
    if name=="wartalk" then self:EnterKekTok() end
    if name=="music" and self.EnterMusic then self:EnterMusic() end
    if self.ResetRoutes then self:ResetRoutes() end
    if self.mode~="awake" then self.mode="awake" self:Place() end
    self.db.off=nil
    self.db.docked=nil
    if name=="launchers" and last~="wuber" then self.firstPage=true end
    if name=="settings" then self.settingStart=nil end
    if name=="messages" and self.EnterMessages then self:EnterMessages() end
    if self.social and last~=name and (name=="contacts" or name=="match") then self.social.lastApp=nil end
    self.app=name
    self.cover:Hide()
    self.toast:Hide()
    if not locked then
        self.root:SetFrameStrata(SettingsPanel and SettingsPanel:IsShown() and "DIALOG" or "HIGH")
        self.root:Show()
        self.root:Raise()
    end
    if self.escape then self.escape:Show() end
    self:Refresh()
    self.body:SetAlpha(P.db.reduce and 1 or .48)
    self:Animate()
    self.fade=not P.db.reduce and GetTime() or nil
    if name=="media" or last=="media" and name=="home" then
        self.slide=nil
    elseif self.fade then self.slide=(last=="launchers" or name=="home") and -1 or 1 end
end
function F:Dock()
    if not self.active then return end
    if self:FieldLocked() and not self.fieldNav.power:GetAttribute("docked") then
        self:Toast("Tap the side button to dock iPeel.") return
    end
    self:Home()
    self.mode="dock"
    self.db.docked=true
    if self.escape then self.escape:Hide() end
    self:Place()
    self:Refresh()
end
function F:Off()
    if self:FieldLocked() then
        self.powerStart=nil
        self:Toast("Tap the side button to dock during combat.") return
    end
    if self.fieldDeck then self.fieldDeck:Hide() end
    if self.RouteApps then self:RouteApps() end
    -- An immediate wake must not preserve a stall or a pending market join.
    -- Docking keeps the session. Switching to compact passes through Off.
    local wire=P.Craft and P.Craft.Wire
    if wire and wire.active then wire.Stop() end
    if self.cancelWake then self.cancelWake() end
    self.pendingEdition=nil
    self:EndBuzz()
    if self.social and self.social.visible then self.social.Hide() end
    if self.app=="camera" then self:CancelCamera() end
    self.db.off=true
    self.mode="off"
    if self.escape then self.escape:Hide() end
    if self.ResetRoutes then self:ResetRoutes() end
    clear()
    self.root:Hide()
    self.powerStart=nil
    if self.hold then self.hold:Hide() end
end
function F:Interrupt()
    if self.DisarmApps then self:DisarmApps(true) end
    self:EndBuzz()
    if self.app=="wartalk" then self:InterruptKekTap() end
    self:Blur()
    self.gesture=(self.gesture or 0)+1
    self.powerStart=nil
end
function F:ResetLayout()
    if self:FieldLocked() then self:Toast("Move or resize after combat.") return end
    local t=self.db
    t.x,t.y,t.scale=.3,0,.714
    t.dockX,t.dockY,t.dockScale=.3,0,.714
    self:Place()
end
function F:Place()
    self:Interrupt()
    local r=self.root
    local dock=self.mode=="dock"
    local height=dock and 400 or 820
    self.case:SetSize(470,height)
    self.case:SetTexCoord(0,1,0,height/820)
    if self:FieldLocked() then self.fieldReflow=true return end
    self.fieldReflow=nil
    if self.dragging then r:StopMovingOrSizing() self.dragging=nil end
    r:ClearAllPoints()
    r:SetSize(470,height)
    local pos,scale=geometry(dock)
    self.rest=pos
    r:SetScale(scale)
    r:SetPoint(self.rest[1],UIParent,self.rest[1],self.rest[2],self.rest[3])
    if self.fieldDeck then savePositions(self.fieldNav) end
end
function F:Resize(delta)
    if self.dragging or delta==0 then return end
    if self:FieldLocked() then self:Toast("Move or resize after combat.") return end
    local k=self.mode=="dock" and "dockScale" or "scale"
    local t=self.db
    local fit=fitScale(self.mode=="dock")
    t[k]=math.max(.55,math.min(fit,math.min(fit,t[k])+(delta>0 and .05 or -.05)))
    self:Place()
end
function F:ToggleLayout()
    if self:FieldLocked() then self:Toast("Move or resize after combat.") return end
    self:Interrupt()
    P.db.locked=not P.db.locked
    if self.ResetRoutes then self:ResetRoutes() end
    self:Refresh()
    if P.config and P.config:IsShown() then P:RefreshConfig() end
end
function F:Key(key)
    if not self.active or self.mode=="off" or not self.root:IsVisible() then self:Blur() return end
    if self.cover:IsShown() then self:Home() return end
    if key=="BACK" then self:Back() return end
    if key=="INDEX" then self:Open("map") return end
    if key=="REPORT" then self:Open("stats") return end
    if self.mode=="dock" then self:Home() return end
    if key=="FOCUS" then
        if self.FocusAppField and self:FocusAppField() then return end
        local inputs=self.pool.EditBox
        for i=1,inputs and inputs.used or 0 do
            local e=inputs[i]
            if e:IsVisible() and (not e.IsEnabled or e:IsEnabled()) then
                self:Blur()
                e:SetFocus()
                return
            end
        end
    end
    local p=self.pool.Button
    if not p or p.used==0 then return end
    if self.selectedAt and GetTime()-self.selectedAt>=8 then self:Blur() end
    if key=="USE" then
        if not self.current then return end
        local b=p[self.current]
        self:Blur()
        if b and b:IsVisible() and b:IsEnabled() then
            self:Sound("tap")
            if b.phoneDown then b.phoneDown(b,"LeftButton") end
            if b.fn then b.fn(b,"LeftButton") end
        end
        return
    end
    local d=key=="PREV" and -1 or 1
    for i=1,p.used do
        self.current=((self.current or (d==1 and 0 or 1))+d-1)%p.used+1
        local b=p[self.current]
        local canReveal=b.messageReveal and not b.messageHidden and b:GetParent():IsVisible()
        if not b.folderDismiss and (b:IsVisible() or canReveal) and b:IsEnabled() and b.fn then
            self.selectedAt=GetTime()
            if self.quickPreview then self.quickPreview(b.quickId) end
            if b.messageReveal then b.messageReveal() end
            self.focusRing:ClearAllPoints()
            self.focusRing:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",2,0)
            self.focusRing:SetSize(b:GetWidth()-4,3)
            self.focusBase:ClearAllPoints()
            self.focusBase:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",0,0)
            self.focusBase:SetSize(b:GetWidth(),5)
            self.focusBase:Show()
            self.focusRing:Show()
            break
        end
    end
end
local function button(parent,...)
    return setupButton(CreateFrame("Button",nil,parent),...)
end
-- The two keys are part of the case, independent of app controls and chat.
-- A completed press changes Music once. No sound cue, repeat or queued retry.
local function showLevel(b,value,why)
    if not GameTooltip then return end
    GameTooltip:SetOwner(b,"ANCHOR_LEFT")
    GameTooltip:SetText(P.L("WoW music volume").."  "..b.sign,1,.94,.77)
    if value and P.music.ChannelOff and P.music:ChannelOff() then
        GameTooltip:AddLine(P.L("WoW music is off"),1,.79,.40,true)
    end
    GameTooltip:AddLine(value and value.."%" or P.L(why or "Volume unavailable"),1,1,1,true)
    GameTooltip:Show()
end
local function releaseVolume(b)
    b.arm=nil
    b.press:Hide()
    b:SetAlpha(1)
    if GameTooltip and F:Read(GameTooltip.IsOwned,GameTooltip,b) then GameTooltip:Hide() end
end
local function volumeKey(r,top,step)
    local b=button(r,0,top,32,80,"",nil,false)
    b.sign=step>0 and "+" or "-"
    -- Sample the clean metal just above the old engraving. Leave the
    -- original rounded ends and specular highlight in the case artwork.
    local cap=P.art(b,"Phone\\Lake",12,28,14,24,"BACKGROUND")
    cap:SetTexCoord(12/470,26/470,174/820,182/820)
    b.shine:SetAlpha(.32)
    at(b.shine,12,8,13,63)
    b.shine:SetTexture(path.."App.tga")
    b.press=P.art(b,"Phone\\App",12,8,13,63,"ARTWORK")
    b.press:SetVertexColor(.20,.11,.03)
    b.press:SetAlpha(.58)
    b.press:Hide()
    -- Keep the metal cap opaque throughout the press.
    b.phoneDown=function(key) key:SetAlpha(1) key.press:Show() end
    b:HookScript("OnMouseUp",function(key) key.press:Hide() end)
    local function stroke(x,y,w,h)
        local mark=at(b:CreateTexture(nil,"OVERLAY"),x,y,w,h)
        mark:SetColorTexture(1,.98,.87)
    end
    stroke(14,39,10,2)
    if step>0 then stroke(18,35,2,10) end
    b:SetScript("OnEnter",function(key)
        showLevel(key,P.music and P.music.Volume and P.music:Volume())
    end)
    b:SetScript("OnLeave",releaseVolume)
    b:SetScript("OnHide",releaseVolume)
    b:SetScript("OnClick",function(key,mouse)
        local held=key.arm
        key.arm=nil
        if mouse~="LeftButton" or key.phoneKey~=mouse or held~=F.generation or key.gesture~=F.gesture
            or not key:IsVisible() or not F.active or F.mode=="off" or F.cover:IsShown()
            or F.dragging or not P.db.hudEnabled or moved(key,delta(key)) then return end
        local value,why
        if P.music and P.music.StepVolume then value,why=P.music:StepVolume(step) end
        showLevel(key,value,why)
    end)
    return b
end
local function initControls(r)
    F.case=P.art(r,"Phone\\Lake",0,0,470,820,"BACKGROUND")
    F.body=at(CreateFrame("Frame",nil,r),47,60,376,751)
    local focus=CreateFrame("Frame",nil,F.body)
    focus:SetAllPoints()
    focus:SetFrameLevel(r:GetFrameLevel()+20)
    focus:EnableMouse(false)
    -- The ink edge keeps the gold keyboard mark legible on pale controls.
    F.focusBase=focus:CreateTexture(nil,"ARTWORK")
    F.focusBase:Hide()
    F.focusBase:SetColorTexture(.025,.045,.085)
    F.focusRing=focus:CreateTexture(nil,"OVERLAY")
    F.focusRing:Hide()
    F.focusRing:SetColorTexture(.98,.8,.25)
    local bar=at(CreateFrame("Frame",nil,r),47,60,376,40)
    F.bar=bar
    bar.title=P.label(bar,"",63,0,250,40,21,"ffffff")
    F.backKey=button(bar,0,0,56,40,"",function() F:Back() end,false)
    F.backGlyph=P.art(F.backKey,"Phone\\Chevron",5,5,30,30)
    F.toast=button(r,55,68,360,56,"",nil,"0f3058","ffffff",15)
    F.toast:Hide()
    F.toast:SetFrameLevel(r:GetFrameLevel()+28)
    -- All cases carry the camera island and battery in the artwork.
    F.statusTime=P.label(r,date("%H:%M"),80,21,77,31,21,"ffffff")
    local dragger=button(r,79,16,342,43,"",function()
        if F.mode=="dock" and P.db.locked then F:Home() end
    end,false)
    dragger.shine:SetAlpha(0)
    F.dragger=dragger
    F.layoutKey=button(r,44,16,35,43,"",function() F:ToggleLayout() end,false)
    F.lockGlyph=P.art(F.layoutKey,"Phone\\Locked",8,10,20,22)
    F.layoutKey.tip=function() return P.db.locked and "Unlock to move and resize" or "Drag the status bar. Scroll to resize. Tap to lock." end
    F.layoutKey.rawTip=false
    F.layoutKey:SetScript("OnEnter",function(b) P:Tip(b) end)
    F.layoutKey:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    local function wheel(_,delta)
        if not P.db.locked and F.active and not F.cover:IsShown() then F:Resize(delta) end
    end
    r:SetScript("OnMouseWheel",wheel)
    dragger:SetScript("OnMouseWheel",wheel)
    dragger:RegisterForDrag("LeftButton")
    dragger:SetScript("OnDragStart",function(b)
        if F.mode~="off" and not P.db.locked and not F:FieldLocked() then
            F:Interrupt()
            b.arm=nil
            r:StartMoving()
            F.dragging=true
        end
    end)
    dragger:SetScript("OnDragStop",function()
        if not F.dragging then return end
        if F:FieldLocked() then F.fieldReflow=true return end
        r:StopMovingOrSizing()
        F.dragging=nil
        local x,y=r:GetCenter()
        if x and y then
            local nx=x*r:GetScale()/UIParent:GetWidth()-.5
            if F.mode=="dock" then
                F.db.dockX,F.db.dockY=nx,math.max(0,(y-200)*r:GetScale()/UIParent:GetHeight())
            else
                F.db.x,F.db.y=nx,y*r:GetScale()/UIParent:GetHeight()-.5
            end
        end
        F:Place()
        if F.RouteApps and (F.app=="soulber" or F.app=="doughdash") then F:Refresh() end
    end)
    r:SetScript("OnShow",function()
        if F.resumeCast then F.resumeCast=nil P.Mobility.Refresh() end
    end)
    r:SetScript("OnHide",function()
        if F.StopTaxiDiscovery then F:StopTaxiDiscovery() end
        if F.dragging and not F:FieldLocked() then r:StopMovingOrSizing() F.dragging=nil end
        if F.fieldDeck and not F:FieldLocked() and not r:IsShown() then F.fieldDeck:Hide() end
        F:Interrupt()
    end)
    r:SetScript("OnMouseDown",function(_,key)
        if key=="LeftButton" and F:IsDesktop() then
            F.startX,F.startY=cursor()
            F.arm,F.pressGesture=F.generation,F.gesture
        end
    end)
    r:SetScript("OnMouseUp",function(_,key)
        if F.arm==F.generation and F.gesture==F.pressGesture and F.PageSwipe and key=="LeftButton" then
            F:PageSwipe(delta(F))
        end
        F.arm=nil
    end)
    F.volumeUp=volumeKey(r,155,1)
    F.volumeDown=volumeKey(r,239,-1)
    local power=button(r,442,209,28,104,"",function()
        if F.mode=="dock" then F:Home() else F:Dock() end
    end,false)
    power.shine:SetAlpha(.04)
    power.phoneDown=function() F.powerStart=GetTime() F:Animate() end
    power:HookScript("OnMouseUp",function() F.powerStart=nil end)
    power:SetScript("OnLeave",function() F.powerStart=nil power.arm=nil end)
    power:SetScript("OnHide",function() F.powerStart=nil end)
    F.power=power
    F.hold=P.art(r,"Phone\\Row",441,213,3,1)
    F.hold:SetVertexColor(1,.8,.18)
    F.hold:Hide()
    F.grip=button(r,161,775,148,26,"",function() if F:IsDesktop() then F:Dock() else F:Home() end end,false)
    F.grip.mark=P.art(F.grip,"Phone\\Row",10,10,128,5)
end
local function bootTick(f,dt)
    if P.db.reduce then
        f:SetScript("OnUpdate",nil)
        f.track:Hide()
        f.mark:SetAlpha(1)
        return
    end
    local v=math.min(1,(GetTime()-f.since)/2.18)
    f.track:SetWidth(math.max(2,168*v*v*(3-2*v)))
    f.mark:SetAlpha(math.min(1,v*1.25+.16))
    if GetTime()-f.since>=2.45 then f:SetScript("OnUpdate",nil) F:Unlock() end
end
function F:Unlock()
    if not self.db.peel or P.db.reduce or InCombatLockdown() then self:Home() return end
    local c=self.cover
    c:SetScript("OnUpdate",nil)
    c.bg:SetTexture(path.."Lock.tga")
    P.FitPhone(c.logo,"Peel to unlock",38,false,P.font)
    c.logo:SetTextColor(.19,.1,.02)
    c.track:Hide()
    c.mark:SetVertexColor(.18,.09,.01)
    c.mark:SetAlpha(1)
    c.footer:SetText("TEL'ABIM MOBILE")
    c.footer:SetTextColor(.22,.13,.02)
    c.fn=function() F:Home() end
    c.swipe=function(dx,dy)
        if dy>158 and dy>math.abs(dx) then F:Home() else c.phoneMove(c,0,0) end
    end
    c.phoneMove=function(_,_,dy)
        at(c.mark,170,283-math.min(140,math.max(0,dy*.6)),130,130)
        c.mark:SetAlpha(math.max(.28,1-dy/420))
    end
end
function F:Boot(back)
    if InCombatLockdown() then self:Home() return end
    self:Home()
    local c=self.cover
    c:Show()
    c:Raise()
    c.bg:SetTexture(path..(back and "Back" or "Boot")..".tga")
    c.mark:SetShown(not back)
    at(c.mark,170,283,130,130)
    c.mark:SetVertexColor(1,.84,.26)
    c.logo:SetShown(not back)
    P.FitPhone(c.logo,"iPeel",38,true,P.font)
    c.logo:SetTextColor(1,1,1)
    c.footer:SetShown(not back)
    c.footer:SetText("TEL'ABIM MOBILE")
    c.footer:SetTextColor(1,.88,.6)
    c.track:SetShown(not back)
    c.since=GetTime()
    c.swipe,c.phoneMove=nil,nil
    c.fn=function() if back then F:Home() else F:Unlock() end end
    if not back then c:SetScript("OnUpdate",bootTick) bootTick(c,0) end
end
local function initCover(r)
    local c=button(r,0,0,470,820,"",nil,false)
    F.cover=c
    c:SetScript("OnShow",function()
        if F.StopTaxiDiscovery then F:StopTaxiDiscovery() end
    end)
    c:SetFrameLevel(r:GetFrameLevel()+30)
    c.shine:SetAlpha(0)
    c.bg=P.art(c,"Phone\\Boot",0,0,470,820,"BACKGROUND")
    c.mark=P.art(c,"Phone\\Peel256",170,283,130,130)
    c.logo=P.label(c,"iPeel",55,434,360,50,38,"ffffff")
    c.footer=P.label(c,"",55,690,360,40,17,"fff0ad")
    c.track=P.art(c,"Phone\\Row",151,585,1,6)
    c.track:SetVertexColor(1,.85,.33)
    c:SetScript("OnHide",function(s) s:SetScript("OnUpdate",nil) end)
    c:Hide()
end
local function animate(r)
    local now=GetTime()
    if F.fade then
        local p=P.db.reduce and 1 or math.min(1,(now-F.fade)/.19)
        F.body:SetAlpha(.48+.52*(1-(1-p)^3))
        if F.slide and not (F.fieldDeck and F:IsDesktop()) then
            at(F.body,47+F.slide*18*(1-p)^3,F:IsDesktop() and 60 or 100)
        end
        if p>=1 then F.fade,F.slide=nil,nil end
    end
    F.hold:SetShown(F.powerStart~=nil)
    if F.powerStart then F.hold:SetSize(3,math.min(98,1+32*(now-F.powerStart))) end
    if F.powerStart and now-F.powerStart>=3 then F.power.arm=nil F:Off() return end
    if F.toast:IsShown() and now>=F.toast.ends then
        if F.toast.IsMouseOver and F.toast:IsMouseOver() then F.toast.ends=now+1 else F.toast:Hide() end
    end
    if F.homeData and F.flame and not P.db.reduce and not F.cover:IsShown() and F.mode=="awake" then F:AnimateHeat(now) end
    if F.arrival then F:AnimateSignal(now) end
    if not (F.arrival or F.fade or F.powerStart or F.toast:IsShown() or F.flame and not P.db.reduce and F.mode=="awake" and not F.cover:IsShown()) then r:SetScript("OnUpdate",nil) end
end
function F:Animate() self.body:SetScript("OnUpdate",animate) end
-- A two-pulse wake cue on the shell only. Stop before any user placement.
function F:EndBuzz()
    if not self.buzzAt then return end
    self.buzzAt=nil
    self.ripple:SetScript("OnUpdate",nil)
    self.ripple:Hide()
    if self:FieldLocked() then self.fieldReflow=true return end
    local a=self.rest
    self.root:ClearAllPoints()
    self.root:SetPoint(a[1],UIParent,a[1],a[2],a[3])
end
local function pulse(r)
    local t=GetTime()-F.buzzAt
    if t>=.48 or P.db.reduce or InCombatLockdown() then F:EndBuzz() return end
    local beat=t<.24 and t or t-.24
    local gain=math.sin(math.pi*math.min(1,beat/.19))
    local a=F.rest
    F.root:ClearAllPoints()
    F.root:SetPoint(a[1],UIParent,a[1],a[2]+2.6*gain*math.sin(112*t),a[3])
    for i=1,4 do
        local p=(beat/.24+(i>2 and .5 or 0))%1
        local x=(i%2==1 and 19-19*p or 436+19*p)
        local h=52+80*p
        at(r[i],x,F.root:GetHeight()*.44-h/2,15,h)
        r[i]:SetAlpha(.76*math.sin(math.pi*p))
    end
end
function F:WakeBuzz()
    if self.woke or self.dragging or self.powerStart or not self.rest or InCombatLockdown()
        or not self.active or self.mode=="off" or not self.root:IsVisible() then return end
    self.woke=true
    self:Sound("buzz")
    if P.db.reduce then return end
    local r=CreateFrame("Frame",nil,self.root)
    r:SetAllPoints(self.root)
    for i=1,4 do
        r[i]=P.art(r,"Phone\\Dot",0,0,1,1,"OVERLAY")
        r[i]:SetVertexColor(.53,.91,1)
        r[i]:SetAlpha(0)
    end
    self.ripple,self.buzzAt=r,GetTime()
    r:SetScript("OnUpdate",pulse)
end
-- Login can precede the visible world by many seconds. On clients that
-- signal the loading screen, take the later of entry and screen dismissal.
-- No recurring timer and no new wake on a subsequent zone transition.
do
    -- Catch a loading screen that starts before PLAYER_LOGIN. The first
    -- world entry also retires this listener for compact or powered-off UI.
    local events=CreateFrame("Frame")
    local entered,loading,job
    local function stop()
        local old=job
        job=nil
        if old and old.timer then old.timer:Cancel() end
        F.introAt=math.huge
    end
    local function finish()
        stop()
        F.introAt,F.cancelWake=nil,nil
        events:SetScript("OnEvent",nil)
        for _,name in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT",
            "LOADING_SCREEN_ENABLED","LOADING_SCREEN_DISABLED"}) do
            pcall(events.UnregisterEvent,events,name)
        end
    end
    local function later(seconds,fn)
        local token={}
        job=token
        local function run()
            if job~=token then return end
            job=nil
            fn()
        end
        if C_Timer.NewTimer then token.timer=C_Timer.NewTimer(seconds,run)
        else C_Timer.After(seconds,run) end
    end
    local retries=0
    local function edition()
        if P:ShowWhatsNew(true)=="busy" then
            if retries<15 then
                retries=retries+1
                later(4,edition)
                return
            end
            F.pendingEdition=true
        end
        finish()
    end
    local function wake()
        if not F.active or not P.db.hudEnabled or F.mode=="off" then finish() return end
        if not InCombatLockdown() and not P.invited and not P.mapCode and not P.activeBattlefield then
            F:WakeBuzz()
        end
        if not P.ShowWhatsNew then finish() return end
        -- Give the first greeting its own moment before opening the tablet.
        later(4.25,edition)
    end
    F.cancelWake=finish
    F.introAt=math.huge
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_LEAVING_WORLD")
    events:RegisterEvent("PLAYER_LOGOUT")
    if pcall(events.RegisterEvent,events,"LOADING_SCREEN_DISABLED") then
        pcall(events.RegisterEvent,events,"LOADING_SCREEN_ENABLED")
    end
    events:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_LOGOUT" then finish() F.introAt=math.huge return end
        if event=="PLAYER_LEAVING_WORLD" then
            entered=false
            if not loading then loading=nil end
        elseif event=="PLAYER_ENTERING_WORLD" then
            if not F.active or F.mode=="off" or not P.db or not P.db.hudEnabled then finish() return end
            if entered then return end
            entered=true
        elseif event=="LOADING_SCREEN_ENABLED" then loading=true
        else
            if loading==false then return end
            loading=false
        end
        stop()
        if entered and not loading then
            if F.woke and P.ShowWhatsNew then later(4.25,edition)
            else
                F.introAt=GetTime()+5
                later(6.25,wake)
            end
        end
    end)
end
function F:Start()
    local db=P.db
    if type(db.phone)~="table" then db.phone={} end
    self.db=db.phone
    local t=self.db
    if type(t.version)=="number" and t.version>1 then return end
    t.version=1
    t.x,t.y=P.clamp(t.x,-.5,.5,.3),P.clamp(t.y,-.5,.5,0)
    -- Compact only the original factory sizes once. Keep independent custom sizes.
    if not t.pocketSize then
        if t.scale==.84 then t.scale=.714 end
        if t.dockScale==.84 then t.dockScale=.714 end
        t.pocketSize=1
    end
    t.scale=P.clamp(t.scale,.55,1.1,.714)
    if t.theme~="Lagoon" and t.theme~="Dusk" and t.theme~="Light" then t.theme="Lake" end
    t.dockX,t.dockY=P.clamp(t.dockX,-.5,.5,t.x),P.clamp(t.dockY,0,1,0)
    t.dockScale=P.clamp(t.dockScale,.55,1.1,t.scale)
    t.audio=math.floor(P.clamp(t.audio,0,2,2))
    if t.compact then self.active=false return end
    self.active=true
    if P.ko then P:EditKO() end
    local r=CreateFrame("Frame","iPeelPhone",UIParent)
    self.root=r
    r:SetFrameStrata("HIGH")
    r:SetMovable(true)
    r:SetSize(470,820)
    r:EnableMouse(true)
    r:Hide()
    initControls(r)
    initCover(r)
    for _,fn in ipairs(self.initializers) do fn(self) end
    C_Timer.NewTicker(.2,function()
        local now=GetTime()
        if F.selectedAt and now-F.selectedAt>=8 then F:Blur() end
        for _,fn in ipairs(F.ticks) do fn(F,now) end
    end)
    self:Place()
    if self.active and db.hudEnabled and not t.off then
        if t.docked then self:Dock()
        elseif db.reduce or InCombatLockdown() or t.startup==false then self:Home()
        else self:Boot() end
    end
end
