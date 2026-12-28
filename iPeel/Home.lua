-- Phone widgets consume native snapshots. An empty field never opens a practice game.
local _,P=...
local F=P.Phone
local apps={"stats","reputation","match","contacts","photos","clock","music","settings","call","messages","map","camera"}
local names={"PvP Stats","Factions","Match","Contacts","Photos","Clock","Music","Settings","Call","Messages","Map","Camera"}
local function switch(dx,dy)
    if dx < -50 and math.abs(dx)>math.abs(dy) then F:Open("launchers") end
end
local function tap(x,y,w,h,fn,swipe)
    local b=F:Button(x,y,w,h,"",fn,false)
    F:Swipe(b,swipe or switch)
    return b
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
    t.regen:SetText(pick(2))
    t.berserk:SetText(pick(1))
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
        row.open=tap(5,y,322,62,function()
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
    self:Box(6,347,364,45,"132543",.9)
    self:Text(19,348,96,43,"Regen",15,"7bffde")
    t.regen=self:Text(108,348,66,43,"",15,nil,"RIGHT")
    self:Text(197,348,96,43,"Berserking",14,"ffc87a")
    t.berserk=self:Text(296,348,61,43,"",15,nil,"RIGHT")
    tap(6,347,364,45,function() F:Toast("Estimates from your own pickups only.") end)
    self:Box(0,603,376,106,"43567a",.88)
    for i,key in ipairs(apps) do
        local x,y=20+((i-1)%4)*92,i>8 and 614 or 406+math.floor((i-1)/4)*93
        self:Icon(key,x,y,59)
        self:Text(x-16,y+60,91,24,names[i],14,"ffffff","CENTER")
        tap(x-13,y-1,85,87,function() F:Open(key) end)
    end
    self:Box(167,589,21,6,"ffffff")
    self:Box(203,589,7,6,"b6bdd3")
    tap(140,580,95,23,function() F:Open("launchers") end)
    self:Box(124,724,128,5,"f7f7ff")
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
for _,key in ipairs({"stats","reputation"}) do
    F:Register(key,function(self)
        local rep=key=="reputation"
        self:Title(rep and "Factions" or "PvP Stats")
        self:Icon(key,9,12,52)
        self:Text(74,10,292,29,rep and "Faction progress" or "Personal record",21)
        self:Text(74,40,293,27,rep and "Current standing" or "Completed games logged by iPeel",14,self.dim)
        for i,code in ipairs(P.order) do
            local y=82+(i-1)*112
            self:Box(3,y,370,101)
            self:Text(19,y+7,340,29,P.mapNames[code],18,self.accent)
            if rep then
                local entry=P:GetReputation(code)
                self:Text(19,y+38,340,26,entry and entry.name or "Reputation unavailable",16)
                if entry then
                    self:Text(19,y+65,334,22,entry.remaining==0 and "Exalted" or entry.current.." / "..entry.total.."    "..entry.remaining.." to Exalted",14,self.dim)
                    self:Box(17,y+91,math.max(1,336*entry.current/entry.total),4,"46cbaa")
                end
            else
                local stats=P:Dashboard():Stats(code)
                self:Text(19,y+38,334,27,stats.n.." played     "..stats.w.." wins     "..stats.l.." losses",16)
                self:Text(19,y+66,334,25,stats.n>0 and string.format("%.1f%% win rate",100*stats.w/stats.n) or "Complete a match to see your record.",14,self.dim)
            end
        end
        self:Button(3,541,370,52,"Open full PvP report",report)
        self:Text(6,605,364,24,"Forever, session, rewards and match history",14,self.dim,"CENTER")
    end)
end
local function cycle(cur,choices)
    for i,v in ipairs(choices) do if v==cur then return choices[1+i%#choices] end end
    return choices[1]
end
F:Register("settings",function(self)
    self:Title("Settings")
    local db=self.db
    local function entry(i,title,fn)
        local x,y=3+187*((i-1)%2),10+math.floor((i-1)/2)*68
        self:Button(x,y,181,58,title,fn,nil,nil,15)
    end
    entry(1,"Theme   "..db.theme,function() db.theme=cycle(db.theme,{"Lake","Light","Dusk","Lagoon"}) self:Refresh() end)
    entry(2,"Phone audio   "..({"Off","Soft","Full"})[db.audio+1],function() db.audio=(db.audio+1)%3 self:Refresh() end)
    entry(3,P.db.reduce and "Reduced motion" or "Full motion",function() P.db.reduce=not P.db.reduce self:Refresh() end)
    entry(4,P.db.locked and "Unlock layout" or "Lock layout",function() P.db.locked=not P.db.locked self:Refresh() end)
    entry(5,"Smaller",function() db.scale=math.max(.55,db.scale-.05) self:Place() end)
    entry(6,"Larger",function() db.scale=math.min(1.1,db.scale+.05) self:Place() end)
    entry(7,"Partner texts",function() self:Open("partner") end)
    entry(8,"Call wording",function() P:OpenMessages() end)
    entry(9,"Sound mixer",function() P:ShowMixer() end)
    entry(10,"Advanced settings",function() P:Config() end)
    entry(11,db.startup==false and "Startup   Off" or "Startup   On",function() db.startup=db.startup==false self:Refresh() end)
    entry(12,db.peel and "Peel lock   On" or "Peel lock   Off",function() db.peel=not db.peel self:Refresh() end)
    entry(13,"Replay startup",function() self:Boot() end)
    entry(14,"View back",function() self:Boot(true) end)
    entry(15,"Add-on shortcuts",function() self:Open("launchers") end)
    entry(16,"Compact panel",function() self:Switch(false) end)
    self:Button(4,565,368,52,"Reset size and position",function() db.x,db.y,db.scale=.3,0,.84 self:Place() end)
end)
