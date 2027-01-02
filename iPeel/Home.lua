-- Phone widgets consume native snapshots. An empty field never opens a practice game.
local _,P=...
local F=P.Phone
P.RegisterLanguagePage(F)
local apps={"stats","reputation","match","contacts","photos","clock","media","settings","call","messages","map","camera"}
local names={"PvP Stats","EQuestFax","Match","Contacts","Photos","Clock","Apps","Settings","Call","Messages","Map","Camera"}
local function switch(dx,dy)
    if F.mode=="awake" and dx < -50 and math.abs(dx)>math.abs(dy) then F:Open("launchers") end
end
local function tap(x,y,w,h,fn,swipe)
    local b=F:Button(x,y,w,h,"",fn,false)
    F:Swipe(b,swipe or switch)
    return b
end
-- Shared launcher grid chrome. App pages use the same wallpaper, dock,
-- status strip and gesture bar, with no extra navigation page in between.
function F:DesktopDock(page,count,swipe,go)
    self:Box(0,603,376,106,"6284ad",.42)
    for i=9,12 do
        local x=20+((i-1)%4)*92
        self:Icon(apps[i],x,614,59)
        self:Text(x-16,674,91,24,names[i],14,"ffffff","CENTER")
        local y=i==10 and 605 or 613
        -- In a live field the case owns the one real Call button here.
        if apps[i]~="call" or not self.fieldDeck then
            tap(x-13,y,85,700-y,function() F:Open(apps[i]) end,swipe)
        end
    end
    -- Keep both pieces above the icon and its hover frame without taking its clicks.
    local badge=self.unreadLayer
    if not badge then
        local layer=CreateFrame("Frame",nil,self.body)
        layer:SetAllPoints(self.body)
        layer:EnableMouse(false)
        badge={layer=layer,disc=P.art(layer,"Phone\\Dot",149,605,30,30),
            number=P.label(layer,"",149,605,30,29,15,"ffffff")}
        badge.disc:SetVertexColor(P.rgb("ed163d"))
        self.unreadLayer=badge
    end
    badge.layer:SetFrameLevel(self.body:GetFrameLevel()+3)
    badge.layer:Show()
    self.desktopBadge=badge
    self:ShowUnread()
    local step=math.min(19,300/count)
    for i=1,count do
        local w=i==page and step*.8 or 6
        self:Box(188+(i-(count+1)*.5)*step-w/2,589,w,6,i==page and "ffffff" or "b6bdd3")
    end
    tap(96,577,184,24,go,swipe)
end
function F:PageSwipe(dx,dy)
    if self.mode=="dock" then return end
    if self.app=="home" then switch(dx,dy)
    elseif self.app=="launchers" and self.launchSwipe then self.launchSwipe(dx,dy) end
end
local display=P.media.."BarlowCondensed-Bold.ttf"
local function tall(x,y,w,h,str,size,tint,align)
    local f=F:Text(x,y,w,h,str,size,tint,align)
    P.FitPhone(f,str,size,false,display)
    return f
end
local function red(b,count)
    if not b then return end
    b.disc:SetShown(count>0)
    b.number:SetShown(count>0)
    if count>0 then b.number:SetText(count) end
end
function F:ShowUnread()
    red(self.desktopBadge,self:Unread())
end
local function sizeFlame(t,s)
    if t.size==s then return end
    t.size=s
    P.at(t.emblem,299-s/2,293-s,s,s)
end
local function heat()
    local t=F.homeData
    local active=P.mapCode and not P.demo
    local n=active and math.max(0,F.life or 0) or 0
    local total=P.matchKills
    if P.completed then total=F.final end
    local smooth=active and not P.db.reduce and F.mode=="awake"
    local digits=active and tostring(total or "?") or "0"
    local size=#digits>=4 and 48 or 65
    if t.typeSize~=size then
        t.typeSize=size
        t.count:SetFont(display,size,"")
    end
    t.count:SetText(digits)
    local phase=not active and "Off duty" or P.completed and "Final" or P.preparing and "Get ready"
        or n>=10 and "Unstoppable" or n>=5 and "On fire" or n>=3 and "Heating up" or n>0 and "Spark" or "Ready"
    if t.phaseKey~=phase then
        t.phaseKey=phase
        P.FitPhone(t.phase,phase,25,false,display)
    end
    if t.lifeCount~=n then
        t.lifeCount=n
        P.FitPhone(t.life,P.L("%d this life"):format(n),16,true)
    end
    local energy=math.min(10,math.max(0,(n-5)*2+1))
    local pct=math.min(1,n/5)
    if not smooth or not t.pct or n==0 then t.pct=pct end
    t.goal=pct
    t.rail:SetWidth(math.max(1,324*t.pct))
    t.rail:SetShown(n>0)
    t.phase:SetTextColor(P.rgb(n>=5 and "ffcf73" or n>0 and "ffe7a4" or "cfe9ff"))
    t.emblem:SetAlpha(n==0 and .52 or 1)
    t.emblem:SetVertexColor(P.rgb(n==0 and "99beff" or "ffffff"))
    for i,s in ipairs(t.fire) do
        s:SetShown(energy>0)
        if energy>0 then
            s:SetAlpha(.52+energy*.042)
            if not smooth then
                local h=8+energy*.95
                P.at(s,26+(i-1)*54,302-h,54,h)
            end
        end
    end
    t.energy=energy
    t.base=60+math.min(n,5)*4+energy*1.8
    F.flame=smooth and (energy>0 or t.pct~=pct)
    if F.flame then
        if not t.tick then t.tick=GetTime() sizeFlame(t,t.base) end
        F:Animate()
    else
        t.tick=nil
        sizeFlame(t,t.base)
        for _,s in ipairs(t.sparks) do s:Hide() end
        t.aura:SetAlpha(energy*.05)
    end
end
function F:AnimateHeat(now)
    local t=self.homeData
    t.pct=t.pct+(t.goal-t.pct)*math.min(1,14*math.max(0,now-(t.tick or now)))
    t.tick=now
    if math.abs(t.goal-t.pct)<.002 then t.pct=t.goal end
    t.rail:SetWidth(math.max(1,324*t.pct))
    local wave=math.sin(now*6)
    t.aura:SetAlpha(t.energy*(.05+.012*wave))
    sizeFlame(t,t.base+t.energy*.58*wave)
    for i,s in ipairs(t.fire) do
        if t.energy>0 then
            local h=8+t.energy*(1+.35*math.sin(7*now+2.5*i))
            P.at(s,26+(i-1)*54,302-h,54,h)
        end
    end
    for i,s in ipairs(t.sparks) do
        local a=(now*(.64+i%3*.2)+i*.73)%1
        s:SetShown(i<=t.energy*2)
        if i<=t.energy*2 then
            local k=(1-a)*8+4
            P.at(s,247+(i*73)%94+6*math.cos(i+now*4),288-a*(63+t.energy*3),k,k*1.32)
            s:SetAlpha(math.sin(a*math.pi))
        end
    end
    if t.energy==0 and t.pct==t.goal then self.flame=nil t.tick=nil end
end
local function meter(t)
    F:Image(6,182,364,148,F.path.."Ridge.tga"):SetAlpha(.80)
    tall(26,195,106,25,"MATCH K.O.",18,"bed3ff")
    t.count=tall(24,214,102,76,"0",65)
    t.phase=tall(128,220,130,34,"",25)
    t.life=F:Text(129,254,123,24,"",16,"dbe6ff")
    t.aura=F:Image(209,182,158,146,F.path.."Spark.tga")
    t.aura:SetVertexColor(1,.34,.04)
    t.aura:SetBlendMode("ADD")
    t.emblem=F:Image(268,235,60,60,F.path.."Flare.tga")
    for i=1,20 do
        local s=F:Image(260,277,1,1,F.path.."Spark.tga")
        s:SetVertexColor(1,i%2==0 and .5 or .89,.21)
        s:SetBlendMode("ADD")
        s:Hide()
        t.sparks[i]=s
    end
    for i=0,4 do
        local track = F:Image(26+64.8*i,299,61,11,F.path.."Row.tga")
        track:SetVertexColor(P.rgb("48567a"))
    end
    t.fire={}
    for i=1,6 do
        local s=F:Image(26+(i-1)*54,289,54,13,P.media.."Heat.tga")
        local v=i%2==0 and .25 or 0
        s:SetTexCoord(.75,1,v,v+.25)
        s:SetBlendMode("ADD")
        t.fire[i]=s
    end
    t.rail=F:Image(26,299,1,11,F.path.."Rail.tga")
    for i=1,4 do
        local cut=F:Image(24+324*i/5,298,4,13,F.path.."App.tga")
        cut:SetVertexColor(P.rgb("111b36"))
    end
    tap(6,182,364,148,function() F:Open("stats") end)
end
-- A preview is a shortcut to a specific item. Resolve its photo without
-- borrowing any social profile or storing a contact name on disk.
local function sender(row,n)
    local id=n and tonumber(n.kind:match("^partner(%d+)$"))
    if n and n.kind=="cheer" and n.row then id=n.row.avatar end
    local t=row.photo
    if t.letterMask then t:RemoveMaskTexture(t.letterMask) t.letterMask=nil end
    if id and id>=1 and id<=16 then
        local x,y=((id-1)%4)/4,math.floor((id-1)/4)/4
        t:SetTexture(P.media.."Album\\romance.blp")
        t:SetTexCoord(x+.006,x+.244,y+.006,y+.244)
        if F.noticeLayer.CreateMaskTexture and t.AddMaskTexture and t.RemoveMaskTexture then
            pcall(function()
                local m=F.noticeLayer.shape or F.noticeLayer:CreateMaskTexture()
                F.noticeLayer.shape=m
                if m:SetTexture(P.media.."Letters\\Avatar.tga")==false then return end
                m:ClearAllPoints()
                m:SetAllPoints(t)
                t:AddMaskTexture(m)
                t.letterMask=m
            end)
        end
    else
        local kind=n and n.kind
        t:SetTexture(F.path..(kind=="match" and "match" or kind=="cheer" and "stats" or "messages")..".tga")
        t:SetTexCoord(0,1,0,1)
    end
end
function F:UpdateHome(notes)
    if notes then
        self:ShowUnread()
        self:UpdateNotices()
    end
    if self.homeData then heat() end
end
-- Keep the banner on the case. App content can slide and fade independently.
-- Borrow only the current desktop's pool entries to retain gesture and keyboard handling.
local function messageRow()
    local layer=F.noticeLayer
    if not layer then
        layer=P.at(CreateFrame("Frame",nil,F.root),55,-84,360,76)
        layer:EnableMouse(false)
        F.noticeLayer=layer
        F.cover:HookScript("OnShow",function() layer:Hide() end)
    end
    layer:Hide()
    local previous=F.messageParent
    F.messageParent=layer
    local row={stack={}}
    for i=2,1,-1 do
        local sheet=F:Image(12*i,6-i*3,360-24*i,54,F.path.."Row.tga","BACKGROUND",-i)
        sheet:SetVertexColor(P.rgb(i==1 and "6786b3" or "344a72"))
        row.stack[i]=sheet
    end
    row.edge=F:Box(0,6,360,70,"66d9ff",.92)
    row.light=F:Box(0,6,360,70,"ffffff")
    row.panel=F:Box(1,7,358,68,"102543",.98)
    row.bloom=F:Image(6,9,64,64,F.path.."Spark.tga")
    row.bloom:SetBlendMode("ADD")
    row.light:Hide()
    row.bloom:Hide()
    row.photo=F:Icon("messages",12,16,50)
    row.dot=F:Image(43,44,28,28,F.path.."Dot.tga","OVERLAY",-1)
    row.dot:SetVertexColor(P.rgb("ed163d"))
    row.number=F:Text(43,44,28,27,"",15,"ffffff","CENTER")
    row.title=F:Text(78,11,176,22,"",17,"ffffff")
    row.text=F:Text(78,33,236,37,"",15,"dbeaff")
    row.time=F:Text(258,11,56,22,"",14,"b8cce7","RIGHT")
    local function dismiss()
        if row.note then F:DismissNote(row.note) end
    end
    row.open=tap(1,7,316,68,function()
        -- A failed secure dock transition must not read the card or change threads.
        if F.mode=="dock" and F:FieldLocked() then
            return F:Toast("Tap the side button to wake iPeel.")
        end
        if row.note and row.note.unread then F:Follow(row.note) end
    end,function(dx,dy)
        row.open.phoneMove(nil,0)
        if math.abs(dx)<=math.abs(dy) then return end
        if dx < -60 then dismiss()
        elseif dx>60 and row.under then
            row.previous=not row.previous
            F:UpdateNotices()
        end
    end)
    row.open.phoneMove=function(_,dx)
        local a=P.db.reduce and 1 or math.max(.26,1+math.min(0,dx)/106)
        for _,o in ipairs(row.fade) do o:SetAlpha(a) end
    end
    row.close=F:Button(317,7,42,68,"x",dismiss,false,"dbeaff",18,true)
    row.fade={row.title,row.text,row.photo,row.time,row.dot,row.number}
    F.messageParent=previous
    return row
end

function F:HideNotices()
    if self.noticeLayer then self.noticeLayer:Hide() end
    local row=self.noticeRow
    if row then
        local t=row.photo
        if t.letterMask then t:RemoveMaskTexture(t.letterMask) t.letterMask=nil end
        row.note,row.newest,row.under=nil,nil,nil
    end
    self.noticeRow,self.arrival=nil,nil
end

-- Leave the actual message intact. Shorten the preview at UTF-8 boundaries
-- before a long sender or body shrinks below a readable size.
local function excerpt(label,text,size)
    local function fits(s)
        local actual,cut=P.FitPhone(label,s,size,true)
        return actual>=14 and not cut
    end
    if fits(text) then return end
    local ends={}
    for pos in text:gmatch("()[^\128-\191]") do ends[#ends+1]=pos-1 end
    local lo,hi=1,#ends
    while lo<hi do
        local i=math.ceil((lo+hi)/2)
        if fits(text:sub(1,ends[i]).."…") then lo=i else hi=i-1 end
    end
    fits(text:sub(1,ends[lo]).."…")
end

-- History can include cards that the player has already opened. Only the
-- pending queue belongs here. Keep Match available when Messages is quiet.
function F:UpdateNotices()
    if not self.active or self.mode=="off" or not self:IsDesktop() or self.cover:IsShown() then return end
    local row=self.noticeRow or messageRow()
    self.noticeRow=row
    if self.homeData then
        self.homeData.rows=self.homeData.rows or {}
        self.homeData.rows[1]=row
    end
    local newest,older,other
    for i=#self.notes,1,-1 do
        local n=self.notes[i]
        if n.unread then
            if n.app=="messages" then
                if newest then older=n break end
                newest=n
            elseif not other then other=n end
        end
    end
    newest=newest or other
    if newest~=row.newest or not older or row.note~=newest and row.note~=older then row.previous=false end
    row.newest=newest
    row.under=older and (row.previous and newest or older)
    for _,card in ipairs(row.stack) do card:SetShown(row.under~=nil) end
    local n=row.previous and older or newest
    if n~=row.note then
        local focused=self.current and self.pool.Button[self.current]
        if focused==row.open or focused==row.close then self:Blur() end
        row.open.arm,row.close.arm=nil,nil
        row.open:SetScript("OnUpdate",nil)
        row.open:SetAlpha(1)
        row.close:SetAlpha(1)
        row.open.phoneMove(nil,0)
        row.note,self.arrival=n,nil
        row.light:Hide()
        row.bloom:Hide()
        if n then
            sender(row,n)
            local intro=n.guide and n.guide.tip=="hello"
            row.edge:SetVertexColor(P.rgb(intro and "ff8cbb" or "66d9ff"))
            row.panel:SetVertexColor(P.rgb(intro and "43203f" or "102543"))
            excerpt(row.title,n.title,17)
            row.title:SetWordWrap(false)
            excerpt(row.text,intro and P.L("Tap to choose my portrait") or n.text,15)
            row.time:SetText(n.stamp)
        end
    end
    local count=self:Unread()
    row.dot:SetShown(count>0)
    row.number:SetShown(count>0)
    if count>0 then row.number:SetText(count) end
    self.noticeLayer:SetShown(n~=nil)
end

-- Only a fresh delivery pulses. Redrawing or reopening never replays a ping.
function F:Signal(note)
    if not self.noticeRow or self.noticeRow.note~=note or P.db.reduce or self.cover:IsShown() then return end
    self.arrival={note=note,since=GetTime(),length=note.guide and note.guide.tip=="hello" and 3.6 or 1.65}
    self:AnimateSignal(GetTime())
    self:Animate()
end
function F:AnimateSignal(now)
    local a=self.arrival
    local row=self.noticeRow
    local t=(now-a.since)/a.length
    if not row or row.note~=a.note or not a.note.unread or P.db.reduce or t>=1 or self.cover:IsShown() then
        self.arrival=nil
        if row then row.light:Hide() row.bloom:Hide() end
        return
    end
    row.light:Show()
    local pulse=(.5+.5*math.cos(t*math.pi*(a.length>2 and 6 or 4)))*(1-t)
    row.light:SetAlpha(pulse)
    row.bloom:Show()
    local size=58+pulse*10
    P.at(row.bloom,37-size/2,41-size/2,size,size)
    row.bloom:SetAlpha(.87*pulse)
end
F:Register("home",function(self)
    local t={rows={},sparks={},hour=self.statusTime}
    self.homeData=t
    if self.DrawMusicWidget then self:DrawMusicWidget(6,10,364,152) end
    meter(t)
    if self.mode=="dock" then
        self:UpdateHome(true)
        return
    end
    for i=1,8 do
        local x,y=16+((i-1)%4)*92,354+math.floor((i-1)/4)*116
        if apps[i]=="media" then self:Image(x,y,66,66,"Interface\\AddOns\\iPeel\\Apps\\Art\\folder.tga")
        else self:Icon(apps[i],x,y,66) end
        self:Text(x-12,y+68,90,25,names[i],16,"ffffff","CENTER")
        tap(x-10,y-3,86,98,function() F:Open(apps[i]) end)
    end
    self:DesktopDock(1,1+(self.addonPages or 1),switch,function() F:Open("launchers") end)
    self:UpdateHome(true)
end)
F:Tick(function(self,now)
    if self.active and self.mode~="off" and now>=(self.nextHome or 0) then
        self.nextHome=now+.9
        self.statusTime:SetText(date("%H:%M"))
        self:UpdateHome()
    end
end)
local function report()
    if P.mapCode or P.activeBattlefield or P.invited then F:Toast("Full reports open after leaving the battleground.") return end
    F:Dock()
    P:ShowLobby()
end
F:Register("reputation",function(self) self:DrawFactions(report) end)
local function cycle(cur,choices)
    for i,v in ipairs(choices) do if v==cur then return choices[1+i%#choices] end end
    return choices[1]
end
F:Register("settings",function(self)
    self:Title("Settings")
    local db=self.db
    local fields={}
    local function add(icon,title,value,fn)
        fields[#fields+1]={icon,title,value,fn}
    end
    local function on(value) return value and "On" or "Off" end
    add("photos","Wallpaper",db.theme,function() db.theme=cycle(db.theme,{"Lake","Light","Dusk","Lagoon"}) self:Refresh() end)
    add("settings","Phone audio",({"Off","Soft","Full"})[db.audio+1],function() db.audio=(db.audio+1)%3 self:Refresh() end)
    add("map","Reduce motion",on(P.db.reduce),function() P.db.reduce=not P.db.reduce self:Refresh() end)
    add("settings","Lock position",on(P.db.locked),function() self:ToggleLayout() end)
    add("Key","Show startup",on(db.startup~=false),function() db.startup=db.startup==false self:Refresh() end)
    add("Key","Peel lock",on(db.peel),function() db.peel=not db.peel self:Refresh() end)
    add("match","Partner texts",nil,function() self:Open("partner") end)
    add("call","Call wording",nil,function() P:OpenMessages() end)
    add("settings","Sound mixer",nil,function() P:ShowMixer() end)
    add("stats","Field check",self:TraceLabel(),function() self:Open("fieldcheck") end)
    add("contacts","Add-on shortcuts",nil,function() self:Open("launchers") end)
    add("Key","Replay startup",nil,function() self:Boot() end)
    add("Key","View back",nil,function() self:Boot(true) end)
    add("settings","Smaller",math.floor(db.scale*100+.5).."%",function() self:Resize(-1) self:Refresh() end)
    add("settings","Larger",math.floor(db.scale*100+.5).."%",function() self:Resize(1) self:Refresh() end)
    add("settings","Reset size and position",nil,function() self:ResetLayout() self:Refresh() end)
    add("settings","Advanced settings",nil,function() P:Config() end)
    add("settings","Language",P.db.language or P.L("Automatic"),function() self:Open("language") end)
    add("music","SpotiFight",nil,function() self:Open("music") end)
    add("map","Compact panel",nil,function() self:Switch(false) end)
    local start=math.min(#fields-9,self.settingStart or 1)
    local function move(d)
        local n=math.max(1,math.min(#fields-9,start+d))
        if n~=start then self.settingStart=n self:Refresh() end
    end
    local function bind(b)
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",function(_,d) move(-d) end)
        self:Swipe(b,function(_,dy) if math.abs(dy)>18 then move((dy>0 and 1 or -1)*math.ceil(math.abs(dy)/57)) end end)
    end
    for i=start,start+9 do
        local y=8+(i-start)*57
        local item=fields[i]
        self:Box(5,y,362,56,self.card,.82)
        self:Icon(item[1],17,y+11,34)
        self:Text(64,y,item[3] and 200 or 258,56,item[2],17)
        if item[3] then self:Text(273,y,76,56,item[3],16,self.accent,"RIGHT")
        else
            local icon=self:Icon("Chevron",331,y+19,17)
            icon:SetTexCoord(1,0,0,1)
            icon:SetVertexColor(P.rgb(self.dim))
        end
        bind(self:Button(5,y,362,56,"",item[4],false))
    end
    self:Box(371,8+(start-1)*570/#fields,4,5700/#fields,self.dim,.6)
    local nav=self:Button(6,589,361,42,start<#fields-9 and "More settings" or "Back to top",function()
        move(start<#fields-9 and 10 or -#fields)
    end,false,self.accent,15)
    bind(nav)
end)
