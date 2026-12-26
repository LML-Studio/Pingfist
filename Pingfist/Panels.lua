local _,P=...
local C,art,at,label,button=P.ink,P.art,P.at,P.label,P.button
local function clock(s)
    if not s then return "--:--" end
    return ("%d:%02d"):format(math.floor(s/60),math.floor(s%60))
end
local function shell(key,name,title,height)
    local f=P:Panel(key,380,height,name)
    table.insert(UISpecialFrames,name)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(25)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    local back=art(f,nil,6,12,368,height-20,"BACKGROUND")
    back:SetColorTexture(.072,.027,.128,.97)
    art(f,"Portrait",-2,0,384,61)
    art(f,"Logo",17,6,45,45)
    label(f,"PINGFIST",69,6,187,29,27,C.gold,"LEFT")
    label(f,title,70,32,196,18,14,nil,"LEFT")
    local handle=CreateFrame("Frame",nil,f)
    at(handle,12,2,243,51)
    P:Grip(f,handle)
    f.handle=handle
    f.lock=button(f,290,12,32,32,"","Edit or lock layout",function() P:SetLocked(not P.db.locked) end):Glyph("Keys",0,20)
    button(f,323,12,32,32,"","Close",function() f:Hide() end):Glyph("Keys",4,20)
    return f
end
local function lockArt(f)
    f.handle:EnableMouse(not P.db.locked)
    f.handle:EnableMouseWheel(not P.db.locked)
    P.tile(f.lock.glyph,"Keys",P.db.locked and 0 or 1)
end
function P:RefreshConfig()
    local f=self.config
    lockArt(f)
    lockArt(self.lobby)
    for k,b in pairs(f.switches) do
        local yes=self.db[k]
        if k=="launcher" then yes=self:LauncherVisible() end
        b:Paint(yes and "Sky" or "Plate")
        b.title:SetText((yes and "|cff6dffc1ON|r   " or "|cffcdb5d7OFF|r   ")..b.copy)
    end
    for seconds,b in pairs(f.durations) do b:Paint(self.db.duration==seconds and "Key" or "Plate") end
    f.layout.title:SetText(self.db.locked and "UNLOCK LAYOUT" or "SAVE AND LOCK")
    f.status:SetText(self:LauncherSuppressed() and "SMBHUD active   /   launcher parked" or (self.slash and ("Recover with   "..self.slash.." reset") or "Restore layout with RESET POSITIONS"))
    f.size:SetText(("Panel %d%%     K.O. %d%%"):format(self.db.board.s*100+.5,self.db.ko.s*100+.5))
    f.resume:SetShown(self.demo~=nil and self.mapCode~=nil)
    f.subtitle:SetShown(not f.resume:IsShown())
end
function P:Config()
    self:CancelConfirm()
    self:CancelCount()
    self:RefreshConfig()
    self:Place(self.config)
    self.config:Show()
    self.config:Raise()
end
function P:InitSettings()
    local f=shell("settings","PingfistOptions","PVP BATTLEGROUNDS   /   "..self.version,478)
    self.config=f
    f.switches,f.durations={},{}
    f.layout=button(f,22,68,163,36,"","Move panels and K.O.",function()
        P:SetLocked(not P.db.locked)
        f:Hide()
    end,"Hot",16)
    button(f,191,68,165,36,"RESET POSITIONS","Restore all anchors and sizes",function() P:Reset() end,"Plate",15)
    f.size=label(f,"",22,105,335,20,14,C.dim)
    for i,t in ipairs({{"sound","Game sounds","Pingfist SFX only"},{"voice","K.O. voice","Play the supplied vocal cue"},
        {"bubble","Comic bubble","Personal portrait reactions"},{"reduce","Less motion","Static K.O."},
        {"launcher","Launcher","Show at minimap or collector"},{"auto","Open in BG","Open when entering a supported BG"},
        {"queue","Queue stats","Open the queue report while waiting"}}) do
        local k=t[1]
        local b=button(f,21+((i-1)%2)*169,130+math.floor((i-1)/2)*33,167,32,"",t[3],function()
            if k=="launcher" then P:SetLauncherVisible(not P:LauncherVisible())
            else P.db[k]=not P.db[k] end
            if k=="queue" then P.dismissed=nil P:QueueUpdate(true) end
            if k=="bubble" or k=="reduce" then P:ClearEffects() end
            if (k=="voice" or k=="sound") and not P.db[k] and P.voiceHandle and StopSound then
                pcall(StopSound,P.voiceHandle,60)
                P.voiceHandle=nil
            end
            P:RefreshConfig()
        end)
        b.copy=t[2]
        f.switches[k]=b
    end
    button(f,190,229,167,32,"VIEW STATS","Local match history",function()
        f:Hide()
        P:ShowLobby()
    end,"Alive")
    label(f,"CENTRAL K.O.   /   DURATION",21,269,334,22,15,C.gold,"LEFT")
    for i,v in ipairs({0,3,4,5}) do
        local n=v
        f.durations[n]=button(f,21+(i-1)*60,293,58,32,n==0 and "OFF" or n.." s","Central mark only",function()
            P.db.duration=n P:ClearEffects() P:RefreshConfig()
        end)
    end
    button(f,261,293,96,32,"TEST K.O.","Play one local cue",function()
        if not P.db.locked then P:SetLocked(true) end
        f:Hide() P:TestKO()
    end,"Hot").silent=true
    label(f,"PRACTICE   /   NO CHAT",22,333,335,19,14,C.ice,"LEFT")
    for i,v in ipairs(self.order) do
        local k=v
        button(f,21+(i-1)*84,356,83,36,k,self.mapNames[k],function() f:Hide() P:Preview(k) end,"Key",17)
    end
    f.status=label(f,"",19,397,342,22,14,C.dim)
    f.subtitle=label(f,"Unlock, then drag a header or scroll to resize.",19,424,342,27,14,C.paper)
    f.resume=button(f,24,423,332,34,"RETURN TO LIVE MAP","Leave practice",function()
        f:Hide() P.demo=nil P.drawn=nil P:Open()
    end,"Hot")
end
local function bar(parent,x,y,w,h)
    local strip=art(parent,nil,x,y,w,h)
    strip:SetColorTexture(.25,.12,.33,1)
    local fill=art(parent,nil,x,y,w,h,"OVERLAY")
    fill:SetColorTexture(.16,.86,.97,1)
    return function(ratio)
        fill:SetShown(ratio>0)
        if ratio>0 then fill:SetWidth(math.max(1,w*math.min(ratio,1))) end
    end
end
function P:InitLobby()
    local l=shell("lobby","PingfistLobby","BATTLEGROUND   /   SESSION",449)
    self.lobby=l
    l:SetScript("OnHide",function() if #P.queues>0 then P.dismissed=true end end)
    l.tickets={}
    label(l,"QUEUES",24,66,114,18,14,C.gold,"LEFT")
    label(l,"ELAPSED   /   AVG",200,66,151,18,14,C.gold,"RIGHT")
    for j=1,4 do
        local y=87+(j-1)*22
        l.tickets[j]={label(l,"",24,y,198,21,14,nil,"LEFT"),label(l,"",213,y,138,21,15,C.ice,"RIGHT")}
    end
    l.session=label(l,"",20,180,340,23,17,C.gold)
    l.rows={}
    label(l,"OBSERVED MATCHES",23,210,182,18,13,C.dim,"LEFT")
    label(l,"W  /  L      WIN %       BEST K/D",161,210,191,18,13,C.dim,"RIGHT")
    for i,v in ipairs(self.order) do
        local k=v
        local y=231+(i-1)*33
        local b=button(l,18,y,340,32,"",self.mapNames[k].." reputation",function() l.map=k P:RefreshLobby() end)
        b.map=k
        at(b.title,12,2,55,25)
        b.rate=label(b,"",155,1,171,27,15,nil,"RIGHT")
        b.track=bar(b,64,15,89,4)
        l.rows[k]=b
    end
    l.rep=label(l,"",20,369,340,24,15,C.mint)
    l.progress=bar(l,35,397,310,5)
    l.foot=label(l,"",20,407,340,22,13,C.dim)
end
function P:RefreshLobby()
    local l=self.lobby
    if not l:IsShown() then return end
    local queues=self.queues
    for j,row in ipairs(l.tickets) do
        local q=queues[j]
        row[1]:SetText(q and q.name or j==1 and "No active queue" or "")
        row[2]:SetText(q and (q.suspended and "PAUSED" or clock(q.seconds).."    /    "..clock(q.average)) or "")
    end
    local s=self:GetSession()
    l.session:SetText(("SESSION    %d W   %d L      /      %d KO   %d D"):format(s.wins,s.losses,s.kills,s.deaths))
    local code=l.map or queues[1] and queues[1].code or "AB"
    for k,b in pairs(l.rows) do
        local r=self:GetStats(k)
        local total=r.wins+r.losses+r.draws
        local rate=total>0 and r.wins/total or 0
        b:Paint(k==code and "Sky" or "Plate")
        b.title:SetText(k)
        b.rate:SetText(("%d / %d      %s      %s"):format(r.wins,r.losses,total>0 and ("%.0f%%"):format(rate*100) or "--",r.bestKD and ("%.2f"):format(r.bestKD) or "--"))
        b.track(rate)
    end
    local rep=self:GetReputation(code)
    local r=self:GetStats(code)
    l.rep:SetText(rep and (rep.name.."   /   "..(rep.rank==8 and "EXALTED" or rep.remaining.." to Exalted")) or self.mapNames[code].."   /   Reputation unavailable")
    l.progress(rep and rep.current/rep.total or 0)
    l.foot:SetText(("%s    %d draws    /    %d scorecards    /    Best KO  %s"):format(code,r.draws,r.rated,r.rated>0 and r.bestKills or "--"))
end
function P:ShowLobby()
    if self.invited then return end
    lockArt(self.lobby)
    self:Place(self.lobby)
    self.lobby:Show()
    self:RefreshLobby()
end
function P:QueueUpdate(changed)
    local n=#self.queues
    if n==0 then self.dismissed=nil end
    if self.invited or self.mapCode or n==0 and self.wasQueued or not self.db.queue and changed then
        if self.lobby:IsShown() and (not self.mapCode or self.wasQueued or changed or self.invited) then self.lobby:Hide() end
    elseif self.db.queue and not self.dismissed and n>0 and not self.lobby:IsShown() then
        self:ShowLobby()
    end
    self.wasQueued=n>0
    self:RefreshLobby()
end
