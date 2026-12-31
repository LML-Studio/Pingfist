-- Optional interop with the Wuber team protocol. Crew data is advisory.
local _, P = ...
local S=P.Mobility
local D, B = S.Driver, {}
S.Bell=B
local now,key,read,clean=S.Now,S.Key,S.Read,S.Clean
local db, cfg, prefixReady
local out,alerts,peers,recent,offers={},{},{},{},{}
local helloFor,helloAt,sendAt,receivedAt,partyAt=nil,-600,0,-10,0
local function enabled()
    return prefixReady and S.db.network and S.db.network.compat and not S.Loaded("Wuber")
end
local function wire(x,n)
    return (clean(x,n):gsub("~"," "))
end
local function send(line,route,name)
    if not enabled() or #line>250 then return end
    local ok,result=pcall(C_ChatInfo.SendAddonMessage,"WUBERT",line,route,name)
    result=S.Plain(result)
    local codes=Enum and Enum.SendAddonMessageResult
    if not ok or result==false or codes and codes.Success and type(result)=="number" and result~=codes.Success then
        S.Note("Wuber message could not be sent.")
        return
    end
    return true
end
local function linked(name)
    return db and db.monitor and db.alert~="" and D.BellPeer(name) and key(name)==key(db.alert)
end
local function once(kind,delay)
    if (recent[kind] or 0)>now() then return end
    recent[kind]=now()+delay
    return true
end
local banner
local function countText()
    return #alerts==1 and "1 alert" or #alerts.." alerts"
end
local function display()
    if not cfg.banner or #alerts==0 then
        if banner then banner:Hide() end
        return
    end
    if not banner then
        banner=CreateFrame("Button",nil,UIParent)
        banner:SetPoint("TOP",UIParent,"TOP",0,-48)
        banner:SetSize(402,48)
        banner:SetFrameStrata("HIGH")
        local bg=banner:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(.027,.078,.105,.96)
        local edge=banner:CreateTexture(nil,"ARTWORK")
        edge:SetPoint("TOPLEFT")
        edge:SetPoint("BOTTOMLEFT")
        edge:SetWidth(4)
        edge:SetColorTexture(.40,.96,.77,1)
        banner.text=banner:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        banner.text:SetPoint("CENTER")
        banner.text:SetSize(380,40)
        banner:RegisterForClicks("LeftButtonUp","RightButtonUp")
        banner:SetScript("OnClick",function(self,button)
            if button=="RightButton" then alerts={} S.Refresh()
            elseif S.Open then S.Open("bellDesk") end
            self:Hide()
        end)
    end
    banner.text:SetText("Soulber • "..countText().."\n"..clean(alerts[1],48))
    banner:Show()
end
function B.Status()
    return #alerts>0 and countText().." • "..alerts[1] or "No unread alerts"
end
function B.Receive(from,text)
    if not linked(from) or not text or text=="" or now()-receivedAt<1 or not once("in"..text,5) then return end
    receivedAt=now()
    local line=clean(from,60).." • "..clean(text,136)
    table.insert(alerts,1,line)
    alerts[21]=nil
    S.Note(line)
    display()
    if cfg.sound then
        read(PlaySound,8959,"Master")
        read(FlashClientIcon)
    end
    S.Refresh()
end
function B.Ring(reason,primary)
    if not db or not linked(db.alert) or not primary and not cfg.activity then return end
    if not once("out"..reason,reason=="New lead" and 15 or 5) then return end
    if not cfg.legacy then
        S.Net.Post("DRBELL",db.alert,tostring(D.Count()))
        return
    end
    if not enabled() then return S.Note("Wuber alerts need compatibility mode and Wuber unloaded.") end
    local target=db.alert
    local self=wire(S.Name(),60)
    if self=="" or #out>6 then return end
    local function push(line)
        out[#out+1]={target=target,line=line,at=now()}
    end
    if helloFor~=target or now()-helloAt>=600 then
        push("BH~1~Soulber~"..self.."~"..wire(self,24).."~"..S.version)
        helloFor,helloAt=target,now()
    end
    push("BE~1~"..wire(self,24).."~"..reason.." • "..D.Count().." in line")
end
local function trusted(name)
    if not cfg.watch then return end
    local ok,grouped,member=D.BellPeer(name)
    return ok and grouped and member
end
local function crew(name,f)
    if not trusted(name) then return end
    local k=key(name)
    local p=peers[k] or {name=name,queue={},n=0}
    local action=f[1]
    if action=="HI" then
        p.role=f[8]=="L" and "Warlock" or "Helper"
        p.zone=wire(f[10],48)
        p.shards=tonumber(f[4])
        p.raid=f[12]=="R"
        p.ready=f[14]~="0"
    elseif action=="CFG" then
        p.zone=wire(f[8],48)
        p.open=f[3]=="1"
        p.raid=f[10]=="raid" and f[11]=="1"
        p.price=tonumber(f[4])
        p.stations=wire(f[9],100)
    elseif action=="SVC" then
        p.service=wire(f[3],30)
        p.caster=wire(f[5],55)
    elseif action=="PAU" then p.paused=f[3]=="1"
    elseif action=="CRW" then p.names=wire(f[3],140)
    elseif action=="ADD" or action=="ST" or action=="RA" or action=="DROP" or action=="RD" then
        local rider=wire(f[3],60)
        if rider=="" or not rider:match("^[%a\128-\255' %d%-]+$") then return end
        local id=key(rider)
        local row=p.queue[id]
        if action=="DROP" or action=="RD" then
            if row then p.queue[id]=nil p.n=p.n-1 end
        else
            if not row and p.n>=40 then return end
            local state=action=="ST" and wire(f[4],24) or "Waiting"
            if not row then p.n=p.n+1 end
            p.queue[id]={name=rider,state=state,at=now(),
                zone=wire(action=="ST" and f[9] or action=="ADD" and f[4] or p.zone,44),
                caster=action=="ST" and wire(f[5],44) or ""}
        end
    else return end
    p.at=now()
    peers[k]=p
    S.Refresh()
end
S.On("CHAT_MSG_ADDON",function(prefix,line,route,from)
    prefix,line,route,from=S.Plain(prefix),S.Plain(line),S.Plain(route),S.Plain(from)
    if prefix~="WUBERT" or not enabled() or type(line)~="string" or #line>255 or line:find("[%c|]") then return end
    if route~="WHISPER" and route~="RAID" and route~="PARTY" then return end
    if not D.BellPeer(from) then return end
    local f={}
    for part in (line.."~"):gmatch("(.-)~") do
        if #f>=20 then return end
        f[#f+1]=part
    end
    if f[2]~="1" then return end
    if route=="WHISPER" then
        if f[1]=="TO" and trusted(from) then
            if cfg.captain and cfg.captain~="" then return end
            local k=key(from)
            offers[k]={name=from,raid=f[3]=="raid",at=now()}
            if once("offer"..k,60) then S.Note(from.." invited you to a Wuber crew. Open Bell and Wuber crew.") end
            S.Refresh()
            return
        elseif f[1]=="TL" then
            offers[key(from)]=nil
            if cfg.captain and key(cfg.captain)==key(from) then cfg.captain=nil S.Refresh() end
            return
        end
        if not cfg.legacy or not linked(from) then return end
        if f[1]=="BE" then B.Receive(from,f[4])
        elseif f[1]=="BH" and f[4] then
            for n in f[4]:gmatch("[^,]+") do
                if key(from)==key(n) then B.hello=from B.at=now() S.Refresh() break end
            end
        end
        return
    end
    if f[1]=="RQ" or f[1]=="RN" then
        local _,grouped=D.BellPeer(from)
        if cfg.raid and grouped then D.BellRaid(from,f[1]=="RN") end
    else crew(from,f) end
end)
S.On("READY",function()
    db=S.db.driver
    db.bell=type(db.bell)=="table" and db.bell or {}
    cfg=db.bell
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix and C_ChatInfo.SendAddonMessage then
        local ok,result=pcall(C_ChatInfo.RegisterAddonMessagePrefix,"WUBERT")
        prefixReady=ok and S.Plain(result)~=false
    end
end)
S.On("SECOND",function()
    if not cfg then return end
    local t=now()
    for k,at in pairs(recent) do if at<t then recent[k]=nil end end
    if #out>0 and t>=sendAt then
        local item=table.remove(out,1)
        if cfg.legacy and linked(item.target) and t-item.at<=12 then
            send(item.line,"WHISPER",item.target)
            sendAt=t+1
        end
    end
    for k,v in pairs(offers) do
        if not enabled() or t-v.at>300 or not trusted(v.name) then offers[k]=nil S.Refresh() end
    end
    for k,p in pairs(peers) do
        if not enabled() or t-p.at>120 or not trusted(p.name) then
            peers[k]=nil
            S.Refresh()
        else
            for id,row in pairs(p.queue) do
                if t-row.at>180 then p.queue[id]=nil p.n=p.n-1 S.Refresh() end
            end
        end
    end
end)
local function announce(kind)
    if not enabled() or not cfg.watch or now()<partyAt then return S.Note("Check compatibility or wait a few seconds.") end
    local raid=read(IsInRaid)
    if not raid and not read(IsInGroup) then return S.Note("Join a group first.") end
    local line=kind.."~1"
    if kind=="HI" then
        local _,class=read(UnitClass,"player")
        local zone,map=S.Location()
        local shards=read(C_Item and C_Item.GetItemCount or GetItemCount,6265)
        local role=class=="WARLOCK" and "L" or "H"
        line=table.concat({"HI","1","Soulber",shards or -1,0,1,0,cfg.captain and "H" or role,class or "",wire(zone,42),map or "","","","",""},"~")
    end
    partyAt=now()+5
    send(line,raid and "RAID" or "PARTY")
end
-- WUBERT status packets are visible to the entire group. Only a roster
-- consisting of this one rider and individually permitted crew can receive
-- a snapshot. Rebuild the complete roster on the confirmation click.
local mapped={Booked="queued",Invited="invited",["In group"]="joined",Casting="summoning",
    Pending="waiting",Retry="joined",Assigned="joined",Arrived="arrived"}
local function exportData(r)
    if S.Busy() or not enabled() or not cfg.watch or not mapped[r.state] then return end
    local raid=read(IsInRaid)
    if not raid and not read(IsInGroup) then return end
    local n=S.Num(read(GetNumGroupMembers))
    if not n or n<3 or n>(raid and 40 or 5) then return end
    local names,rider,leader={},false,key(S.Name())
    for i=1,raid and n or n-1 do
        local name=S.Unit((raid and "raid" or "party")..i)
        if not name then return end
        local k=key(name)
        if k==r.key then rider=true
        elseif k~=leader then
            local m=trusted(name)
            if not m or m.share~=true then return end
            names[#names+1]=k
        end
    end
    if not rider or #names~=n-2 then return end
    table.sort(names)
    local line=table.concat({"ST","1",wire(r.name,64),mapped[r.state],wire(r.caster,64),
        "","",r.gift and "G" or "",wire(r.dest,52),r.price,r.id},"~")
    if #line>250 then return end
    return line,raid and "RAID" or "PARTY",table.concat(names,"/")
end
function B.Export(ui,r,valid)
    if not cfg.watch or not enabled() or not mapped[r.state] or not valid() then return end
    ui:Action("Share ticket with Wuber crew",function()
        if not valid() then return end
        local line,lane,people=exportData(r)
        if not line then
            S.Note("Only this rider and crew with queue sharing enabled may be in your group.")
            return
        end
        S.Confirm("Send "..r.name.."'s ticket ID, fare, stop, status and caster to the entire "..lane:lower()..", including the rider?",function()
            if not valid() then return end
            local check,route,roster=exportData(r)
            if check~=line or route~=lane or roster~=people then return S.Note("The group or ticket changed.") end
            if not once("export",3) then return S.Note("Allow three seconds between updates.") end
            if send(line,lane) then S.Note("Ticket sent. Each crew window checks its own permissions.") end
        end)
    end)
end
local function toggle(ui,k,text)
    ui:Toggle(text,cfg[k]==true,function(on)
        cfg[k]=on==true
        if k=="watch" and not on then peers={} offers={} end
        if k=="banner" then display() end
        if k=="legacy" then out={} helloFor=nil end
        S.Refresh()
    end)
end
local function invitation(ui,v)
    local k=key(v.name)
    local function answer(accept)
        if cfg.captain or not enabled() or offers[k]~=v or now()-v.at>300 or not trusted(v.name) then
            return S.Note("Check the invitation and your current group.")
        end
        if not send(accept and "TY~1~H" or "TN~1","WHISPER",v.name) then return end
        offers[k]=nil
        if accept then cfg.captain=v.name offers={} end
        S.Refresh()
    end
    ui:Text(v.name..(v.raid and " • Raid invitation" or " • Crew invitation"))
    ui:Pair("Join as helper",function()
        S.Confirm("Tell "..v.name.." you will help click portals? You stay in control of Soulber.",function() answer(true) end)
    end,"Decline",function() answer(false) end)
end
S.Page("bellDesk",function(ui)
    ui:Title("Second window")
    ui:Text(db.monitor and db.alert~="" and "Linked to "..db.alert or "Link one trusted character in Crew.")
    toggle(ui,"sound","Play a sound and flash the client")
    toggle(ui,"banner","Show a banner until clicked")
    if cfg.banner then ui:Text("Click to read. Right-click to clear all.") end
    toggle(ui,"activity","Also ring for leads, casts and payments")
    if #alerts>0 then
        ui:Action("Clear "..countText(),function() alerts={} display() S.Refresh() end)
        for _,line in ipairs(alerts) do ui:Text(line) end
    end
    ui:Title("Wuber interop")
    if not enabled() then ui:Text("Enable compatibility and unload Wuber to use its crew channel.") end
    ui:Text("Use the Wuber bell only for a Wuber contact. Sends your identity, activity type and queue count. Other names in their greeting never grant access.")
    toggle(ui,"legacy","Use Wuber for the linked character")
    if B.hello==db.alert and now()-B.at<600 then ui:Text("Greeting received from "..B.hello) end
    toggle(ui,"raid","Accept Wuber requests during raid duty")
    toggle(ui,"watch","Read Wuber updates from grouped crew")
    if cfg.captain then
        local captain=cfg.captain
        ui:Text("Helping "..captain.." click portals.")
        ui:Action("Leave Wuber crew",function()
            S.Confirm("Stop helping "..captain.."? A leave notice goes to that character when available.",function()
                if cfg.captain~=captain then return end
                if enabled() and D.BellPeer(captain) then send("TL~1","WHISPER",captain) end
                cfg.captain=nil
                S.Refresh()
            end)
        end)
    end
    if not cfg.watch or not enabled() then return end
    for _,v in pairs(offers) do invitation(ui,v) end
    ui:Text("Group actions are visible to every member. A presence update shares your class, location and shard count and requests a refresh.")
    ui:Action("Share presence with group",function()
        S.Confirm("Share presence with your whole current group?",function() announce("HI") end)
    end)
    ui:Pair("Ask for summon",function() announce("RQ") end,"Cancel request",function() announce("RN") end)
    ui:Title("Crew reports")
    ui:Text("Read-only. Missing updates may leave gaps. Reports expire after two minutes.")
    for _,p in pairs(peers) do
        if trusted(p.name) then
            ui:Title(p.name)
            local state=p.paused and "Paused" or p.raid and "Raid" or p.open and "Open" or p.open==false and "Closed" or p.role or "Crew"
            ui:Text(state.." • "..(p.zone or "").." • "..p.n..(p.n==1 and " rider" or " riders"))
            if p.service then ui:Text("Service • "..p.service.." • "..p.caster) end
            if p.shards and p.shards>=0 and p.shards<1000 then ui:Text(p.shards.." shards"..(p.ready and "" or " • Ritual unavailable")) end
            if p.price and p.price>=0 and p.price<100000000 then ui:Text("Fare • "..S.Gold(p.price)) end
            if p.stations and p.stations~="" then ui:Text("Stations • "..p.stations) end
            if p.names then ui:Text("Crew • "..p.names) end
            for _,row in pairs(p.queue) do
                ui:Text(row.name.." • "..row.state.." • "..row.zone.." "..row.caster)
            end
        end
    end
end)
