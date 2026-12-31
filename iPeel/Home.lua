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
    self:Box(0,603,376,106,"43567a",.88)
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
    local n=self:Unread()
    red(self.desktopBadge,n)
    if self.compactBadge then
        local seen=self.homeData and self.mode=="dock" and n>0
        self.compactBadge:SetShown(not not seen)
        self.compactNumber:SetShown(not not seen)
        if seen then self.compactNumber:SetText(n) end
    end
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
    F:Image(6,182,364,148,F.path.."Ridge.tga")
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
        if F.body.CreateMaskTexture and t.AddMaskTexture and t.RemoveMaskTexture then
            pcall(function()
                local m=t.letterShape or F.body:CreateMaskTexture()
                t.letterShape=m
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
local function preview(row,n,single)
    if n~=row.note or row.single~=single then
        local b=F.current and F.pool.Button[F.current]
        if b and (b==row.open or b==row.close) then F:Blur() end
        row.open.arm,row.close.arm=nil,nil
        row.open.phoneMove(nil,0)
        sender(row,n)
    end
    row.note,row.single=n,single
    local show=n~=nil or row.y==5
    for _,obj in ipairs(row.parts) do obj:SetShown(show) end
    if not show then return end
    local y=row.y
    local unread=n and n.unread
    local intro=n and n.guide and n.guide.tip=="hello"
    local accent=intro and "ff80b3" or "57d6ff"
    local h=single and 156 or 72
    local face=single and 80 or 50
    local left=single and 122 or 86
    local top=y+(single and 25 or 5)
    local file=F.path..(single and "Card" or "Row")..".tga"
    for _,obj in ipairs({row.panel,row.open}) do P.at(obj,6,y,364,h) end
    P.at(row.edge,4,y-2,368,h+4)
    P.at(row.light,4,y-2,368,h+4)
    row.open.shine:SetTexture(file)
    row.close.shine:SetTexture(file)
    row.panel:SetTexture(file)
    row.edge:SetTexture(file)
    row.light:SetTexture(file)
    row.edge:SetVertexColor(P.rgb(accent))
    row.edge:SetShown(not not unread)
    row.light:Hide()
    row.bloom:Hide()
    row.panel:SetVertexColor(P.rgb(unread and (intro and "482044" or "143465") or "101e38"))
    row.panel:SetAlpha(unread and 1 or .88)
    P.at(row.photo,21,y+(single and 25 or 11),face,face)
    P.at(row.title,left,top,(single and 319 or 262)-left,23)
    P.at(row.text,left,top+24,334-left,single and 49 or 38)
    P.at(row.time,single and 16 or 267,single and y+119 or y+7,single and 90 or 58,23)
    P.at(row.dot,single and 87 or 59,y+(single and 25 or 9),15,15)
    P.FitPhone(row.title,n and n.title or "Messages",17,n~=nil)
    row.title:SetTextColor(P.rgb(unread and "ffffff" or "d7e5f9"))
    local prompt=intro and unread and not single
    P.FitPhone(row.text,prompt and "Tap to choose my portrait" or n and n.text or "Your inbox is quiet. For now.",15,n and not prompt)
    row.text:SetTextColor(P.rgb(unread and "ffffff" or "b7c8e3"))
    row.text:SetWordWrap(true)
    row.time:SetText(n and n.stamp or "")
    row.time:SetShown(n~=nil)
    row.dot:SetShown(not not unread)
    row.close:SetShown(n~=nil)
    row.action:SetShown(single and n~=nil)
    row.pill:SetShown(single and n~=nil)
    if single and n then
        row.pill:SetVertexColor(P.rgb(unread and accent or "304666"))
        row.action:SetTextColor(P.rgb(unread and "141631" or "e0ecff"))
        P.FitPhone(row.action,intro and unread and "Meet your partner" or n.kind=="match" and "Open Match" or "Read conversation",15)
    end
end
function F:UpdateHome(notes)
    if notes then self:ShowUnread() end
    local t=self.homeData
    if not t then return end
    if self.UpdatePickups then self:UpdatePickups() end
    heat()
    if not notes then return end
    local recent=self:Previews()
    local row=t.rows[1]
    local newest=recent[#recent]
    if newest~=row.newest or not recent[2] then row.previous=false end
    row.newest=newest
    row.under=recent[2] and recent[row.previous and 2 or 1] or nil
    for _,card in ipairs(row.stack) do card:SetShown(row.under~=nil) end
    preview(row,row.previous and recent[1] or newest,self.mode=="dock")
end
-- Only a fresh delivery pulses. Redrawing or reopening never replays a ping.
function F:Signal(note)
    if not self.homeData or self.mode=="off" or P.db.reduce or self.cover:IsShown() then return end
    self.arrival={note=note,since=GetTime(),length=note.guide and note.guide.tip=="hello" and 3.6 or 1.65}
    self:AnimateSignal(GetTime())
    self:Animate()
end
function F:AnimateSignal(now)
    local a=self.arrival
    local row=self.homeData and self.homeData.rows[1]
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
    local size=(row.single and 113 or 61)+pulse*14
    local x,y=row.single and 61 or 46,row.single and 70 or 45
    P.at(row.bloom,x-size/2,y-size/2,size,size)
    row.bloom:SetAlpha(.87*pulse)
end
local function messageRow(y)
    local row={y=y}
    local dock=F.mode=="dock"
    local base=dock and 156 or 72
    local file=F.path..(dock and "Card" or "Row")..".tga"
    row.stack={}
    for i=2,1,-1 do
        local sheet=F:Image(6+10*i,y+6*i,364-20*i,base,file,"BACKGROUND",-i)
        sheet:SetVertexColor(P.rgb(i==1 and "39547b" or "263c60"))
        row.stack[i]=sheet
    end
    row.edge=F:Box(4,y-2,368,84,"57d6ff")
    row.light=F:Box(4,y-2,368,84,"ffffff")
    row.bloom=F:Image(11,y,108,80,F.path.."Spark.tga")
    row.bloom:SetBlendMode("ADD")
    row.panel=F:Box(6,y,364,80,"101e38")
    row.photo=F:Icon("messages",21,y+15,50)
    row.dot=F:Image(60,y+10,15,15,F.path.."Dot.tga","OVERLAY",-1)
    row.dot:SetVertexColor(P.rgb("ff2248"))
    row.title=F:Text(86,y+6,200,24,"",17)
    row.title:SetWordWrap(false)
    row.text=F:Text(86,y+31,248,38,"",15)
    row.time=F:Text(20,y+110,75,24,"",14,"c7d4f4","CENTER")
    row.pill=F:Box(120,y+108,216,39,"304666")
    row.action=F:Text(120,y+108,216,39,"",15,"ffffff","CENTER")
    row.action:SetShadowOffset(0,0)
    local function dismiss() if row.note then F:DismissNote(row.note) end end
    row.open=tap(6,y,364,80,function()
        if row.note then F:Follow(row.note)
        elseif F.mode=="dock" then F:Home()
        else F:Open("messages") end
    end,function(dx,dy)
        row.open.phoneMove(nil,0)
        if math.abs(dx)<=math.abs(dy) then return end
        if dx < -60 then dismiss()
        elseif dx>60 and row.under then
            row.previous=not row.previous
            F:UpdateHome(true)
        end
    end)
    row.open.phoneMove=function(_,dx)
        if P.db.reduce then return end
        local a=math.max(.26,1+math.min(0,dx)/106)
        for _,o in ipairs(row.fade) do o:SetAlpha(a) end
    end
    row.close=F:Button(328,y+2,41,48,"x",dismiss,false,"dde7ff",16)
    row.close:SetFrameLevel(row.open:GetFrameLevel()+1)
    row.close.shine:ClearAllPoints()
    row.close.shine:SetAllPoints(row.open)
    row.fade={row.title,row.text,row.photo,row.action,row.time,row.dot}
    row.parts={row.open,row.panel,row.edge,row.light,row.bloom,row.photo,row.title,row.text,
               row.dot,row.time,row.action,row.pill,row.close}
    return row
end
F:Register("home",function(self)
    local t={rows={},sparks={},hour=self.statusTime}
    self.homeData=t
    t.rows[1]=messageRow(5)
    if self.mode=="awake" and self.DrawMusicWidget then self:DrawMusicWidget(12,93,352,88) end
    meter(t)
    if self.mode=="dock" then
        self:UpdateHome(true)
        return
    end
    if self.DrawPickups then self:DrawPickups(12,346,352,46) end
    for i=1,8 do
        local x,y=20+((i-1)%4)*92,406+math.floor((i-1)/4)*93
        if apps[i]=="media" then self:Image(x,y,59,59,"Interface\\AddOns\\iPeel\\Apps\\Art\\folder.tga")
        else self:Icon(apps[i],x,y,59) end
        self:Text(x-16,y+60,91,24,names[i],14,"ffffff","CENTER")
        tap(x-13,y-1,85,87,function() F:Open(apps[i]) end)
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
