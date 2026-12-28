-- Phone widgets consume native snapshots. An empty field never opens a practice game.
local _,P=...
local F=P.Phone
local apps={"stats","reputation","match","contacts","photos","clock","music","settings","call","messages","map","camera"}
local names={"PvP Stats","Factions","Match","Contacts","Photos","Clock","Music","Settings","Call","Messages","Map","Camera"}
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
        tap(x-13,613,85,87,function() F:Open(apps[i]) end,swipe)
    end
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
local function heat(now)
    local t=F.homeData
    local n=F.life or 0
    local total=P.matchKills
    if P.completed then total=F.final end
    local active=P.mapCode and not P.demo
    t.count:SetText(active and tostring(total or "?") or "0")
    t.phase:SetText(not active and "Off duty" or P.completed and "Final" or P.preparing and "Get ready"
        or n>=10 and "Unstoppable" or n>=5 and "On fire" or n>=3 and "Heating up" or n>0 and "Spark" or "Ready")
    t.life:SetText((active and n or 0).." this life")
    local energy=math.min(10,math.max(0,(n-5)*2+1))
    local pct=math.min(1,n/5)
    if P.db.reduce or not active or F.mode~="awake" then t.pct=pct end
    t.goal=pct
    if not t.pct then t.pct=0 end
    t.rail:SetWidth(math.max(1,324*t.pct))
    t.rail:SetShown(active and n>0)
    t.phase:SetTextColor(P.rgb(n>=5 and "ffbd5c" or n>0 and "ffe7a4" or "cfe9ff"))
    t.energy=energy
    F.flame=active and (energy>0 or t.pct~=pct)
    if F.flame and not P.db.reduce and F.mode=='awake' then F:Animate() end
    for i,s in ipairs(t.fire) do
        s:SetShown(active and n>=5)
        if n>=5 then s:SetAlpha(.18+energy*.068) end
    end
    if not F.flame or P.db.reduce or F.mode~="awake" then
        for _,s in ipairs(t.sparks) do s:Hide() end
        t.aura:SetAlpha(energy*.05)
    end
end
function F:AnimateHeat(now)
    local t=self.homeData
    t.pct=t.pct+(t.goal-t.pct)*math.min(1,14*(now-(t.tick or now-.016)))
    t.tick=now
    if math.abs(t.goal-t.pct)<.002 then t.pct=t.goal end
    t.rail:SetWidth(math.max(1,324*t.pct))
    t.aura:SetAlpha(t.energy*(.044+.011*math.sin(now*7)))
    for i,s in ipairs(t.fire) do
        local height=6+t.energy*(1.42+.62*math.sin(now*8+i*2.5))
        P.at(s,21+(i-1)*44,310-height,62,height)
    end
    for i,s in ipairs(t.sparks) do
        local a=(now*(1+i%3*.26)+i*.73)%1
        s:SetShown(i<=t.energy*2 and t.energy>0)
        if s:IsShown() then
            local k=(1-a)*(14+t.energy)+4
            P.at(s,22+(i*109)%306+5*math.cos(i+now*4),307-a*(10+t.energy*3),k,k*1.25)
            s:SetAlpha(math.sin(a*math.pi))
        end
    end
    if t.energy==0 and t.pct==t.goal then self.flame=nil end
end
local function pick(k)
    local v=P.personalPickups
    local slot=v and v.code==P.mapCode and v.slots[k]
    local t=P.phase==3 and slot and slot.ends and math.ceil(slot.ends-GetTime())
    if not t or t<=0 then return "Off" end
    return ("~%d:%02d"):format(math.floor(t/60),t%60)
end
function F:UpdateHome(notes)
    local t=self.homeData
    if not t then return end
    local stamp=date("%H:%M")
    if t.last~=stamp then
        t.last=stamp
        t.hour:SetText(stamp)
        t.date:SetText(date("%A, %B %d"))
    end
    if t.regen then
        t.regen:SetText(pick(2))
        t.berserk:SetText(pick(1))
    end
    heat()
    if not notes then return end
    for i,row in ipairs(t.rows) do
        local n=self.notes[#self.notes+1-i]
        if row.note~=n then
            local b=self.current and self.pool.Button[self.current]
            if b and (b==row.open or b==row.close) then self:Blur() end
            row.open.arm,row.close.arm=nil,nil
            row.open.phoneMove(nil,0)
        end
        row.note=n
        row.title:SetText(n and n.title or i==1 and "Messages" or "Tel'Abim Mobile")
        row.text:SetText(n and n.text or i==1 and "No recent notifications" or P.mapCode and (P.mapNames[P.mapCode].."   /   "..P:PhaseLabel()) or "Open the phone to view your apps")
        row.time:SetText(n and n.stamp or "")
        row.close:SetShown(n~=nil)
    end
end
F:Register("home",function(self)
    local t={rows={},sparks={},fire={}}
    self.homeData=t
    t.hour=self:Text(12,4,128,76,"",43)
    t.date=self:Text(145,14,225,27,"",16)
    self:Text(145,41,225,24,"iPeel  /  Tel'Abim Mobile",14,"e0ecff")
    tap(8,0,358,80,function() if F.mode=="dock" then F:Home() else F:Open("clock") end end)
    for i=1,2 do
        local y=92+(i-1)*68
        local row={}
        t.rows[i]=row
        row.panel=self:Box(6,y,364,62,"122446",.84)
        self:Icon("messages",17,y+12,38)
        row.title=self:Text(66,y+3,206,24,"",15)
        row.text=self:Text(66,y+26,260,32,"",14,"edf3ff")
        row.text:SetWordWrap(false)
        row.time=self:Text(269,y+3,57,23,"",12,"c7d4f4","RIGHT")
        local function dismiss()
            for k,n in ipairs(F.notes) do
                if n==row.note then table.remove(F.notes,k) break end
            end
            F:UpdateHome(true)
        end
        row.open=tap(6,y,364,62,function()
            local n=row.note
            if not n then if F.mode=="dock" then F:Home() else F:Open("messages") end return end
            F:Follow(n)
        end,function(dx,dy) row.open.phoneMove(nil,0) if dx < -60 and math.abs(dx)>math.abs(dy) then dismiss() end end)
        row.open.phoneMove=function(_,dx)
            if P.db.reduce then return end
            local a=math.max(.26,1+math.min(0,dx)/106)
            row.title:SetAlpha(a) row.time:SetAlpha(a) row.text:SetAlpha(a) row.panel:SetAlpha(.84*a)
        end
        row.close=self:Button(328,y+7,41,48,"x",dismiss,false,"ccd9ed",17)
        row.close:SetFrameLevel(row.open:GetFrameLevel()+1)
        row.close.shine:ClearAllPoints()
        row.close.shine:SetAllPoints(row.open)
        row.close.shine:SetTexture(self.path.."Row.tga")
    end
    self:Box(6,234,364,102,"101d38",.9)
    t.aura=self:Image(0,239,375,121,self.path.."Spark.tga")
    t.aura:SetVertexColor(1,.23,.02)
    t.count=self:Text(22,240,75,54,"0",42)
    self:Text(99,258,70,30,"K.O.",18)
    t.phase=self:Text(155,242,195,28,"",19,nil,"RIGHT")
    t.life=self:Text(185,270,165,21,"",14,nil,"RIGHT")
    self:Box(26,304,324,10,"4a5677")
    t.rail=self:Image(26,304,1,10,self.path.."Rail.tga")
    for i=1,7 do
        local s=self:Image(21+(i-1)*44,297,62,13,P.media.."Heat.tga")
        local cell=i%2==0 and 7 or 3
        local v=math.floor(cell/4)*.25
        s:SetTexCoord(.75,1,v,v+.25)
        s:SetBlendMode("ADD")
        t.fire[i]=s
    end
    for i=1,20 do
        local s=self:Image(22,304,1,1,self.path.."Spark.tga")
        s:SetVertexColor(1,i%2==0 and .5 or .81,.2)
        s:SetBlendMode("ADD")
        s:Hide()
        t.sparks[i]=s
    end
    tap(6,234,364,102,function() F:Open("stats") end)
    if self.mode=="dock" then
        t.regen,t.berserk=nil,nil
        self:UpdateHome(true)
        return
    end
    self:Box(6,347,364,45,"132543",.9)
    self:Text(19,348,96,43,"Regen",15,"7bffde")
    t.regen=self:Text(108,348,66,43,"",15,nil,"RIGHT")
    self:Text(197,348,96,43,"Berserking",14,"ffc87a")
    t.berserk=self:Text(296,348,61,43,"",15,nil,"RIGHT")
    tap(6,347,364,45,function() F:Toast("Estimates from your own pickups only.") end)
    for i=1,8 do
        local x,y=20+((i-1)%4)*92,406+math.floor((i-1)/4)*93
        self:Icon(apps[i],x,y,59)
        self:Text(x-16,y+60,91,24,names[i],14,"ffffff","CENTER")
        tap(x-13,y-1,85,87,function() F:Open(apps[i]) end)
    end
    self:DesktopDock(1,1+(self.addonPages or 1),switch,function() F:Open("launchers") end)
    self:UpdateHome(true)
end)
F:Tick(function(self,now)
    if self.active and self.mode~="off" and self.homeData and now>=(self.nextHome or 0) then
        self.nextHome=now+.9
        self:UpdateHome()
    end
end)
F:Register("music",function(self)
    self:Title("Music")
    self:Icon("music",145,125,86)
    self:Text(18,224,340,72,"Music is coming later.",19,nil,"CENTER")
end)
local function report()
    if P.mapCode or P.activeBattlefield or P.invited then F:Toast("Full reports open after leaving the battleground.") return end
    F:Dock()
    P:ShowLobby()
end
F:Register("reputation",function(self)
    self:Title("Factions")
    self:Icon("reputation",9,12,52)
    self:Text(74,10,292,29,"Faction progress",21)
    self:Text(74,40,293,27,"Current standing",14,self.dim)
    for i,code in ipairs(P.order) do
        local y=82+(i-1)*112
        self:Box(3,y,370,101)
        self:Text(19,y+7,340,29,P.mapNames[code],18,self.accent)
        local entry=P:GetReputation(code)
        self:Text(19,y+38,340,26,entry and entry.name or "Reputation unavailable",16)
        if entry then
            self:Text(19,y+65,334,22,entry.remaining==0 and "Exalted" or entry.current.." / "..entry.total.."    "..entry.remaining.." to Exalted",14,self.dim)
            self:Box(17,y+91,math.max(1,336*entry.current/entry.total),4,"46cbaa")
        end
    end
    self:Button(3,541,370,52,"Open full PvP report",report)
    self:Text(6,605,364,24,"Forever, session, rewards and match history",14,self.dim,"CENTER")
end)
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
    add("music","Phone audio",({"Off","Soft","Full"})[db.audio+1],function() db.audio=(db.audio+1)%3 self:Refresh() end)
    add("map","Reduce motion",on(P.db.reduce),function() P.db.reduce=not P.db.reduce self:Refresh() end)
    add("settings","Lock position",on(P.db.locked),function() self:ToggleLayout() end)
    add("Key","Show startup",on(db.startup~=false),function() db.startup=db.startup==false self:Refresh() end)
    add("Key","Peel lock",on(db.peel),function() db.peel=not db.peel self:Refresh() end)
    add("match","Partner texts",nil,function() self:Open("partner") end)
    add("call","Call wording",nil,function() P:OpenMessages() end)
    add("music","Sound mixer",nil,function() P:ShowMixer() end)
    add("stats","Field check",self:TraceLabel(),function() self:Open("fieldcheck") end)
    add("contacts","Add-on shortcuts",nil,function() self:Open("launchers") end)
    add("Key","Replay startup",nil,function() self:Boot() end)
    add("Key","View back",nil,function() self:Boot(true) end)
    add("settings","Smaller",math.floor(db.scale*100+.5).."%",function() self:Resize(-1) self:Refresh() end)
    add("settings","Larger",math.floor(db.scale*100+.5).."%",function() self:Resize(1) self:Refresh() end)
    add("settings","Reset size and position",nil,function() self:ResetLayout() self:Refresh() end)
    add("settings","Advanced settings",nil,function() P:Config() end)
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
        self:Text(64,y,219,56,item[2],17)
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
