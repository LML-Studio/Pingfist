local addon, P = ...
local S = {}
P.Mobility=S
S.version = P.version
local slots, pending, pages = {}, {}, {}
local bus = CreateFrame("Frame")
local function plain(x)
    if issecretvalue and issecretvalue(x) then return nil end
    if canaccessvalue and not canaccessvalue(x) then return nil end
    if type(x) == "table" and canaccesstable and not canaccesstable(x) then return nil end
    return x
end
S.Plain = plain
function S.Num(x)
    x = plain(x)
    if type(x) ~= "string" and type(x) ~= "number" then return nil end
    local n = tonumber(x)
    if n and n == n and math.abs(n) < math.huge then return n end
    return nil
end
function S.Read(fn,...)
    if type(fn) ~= "function" then return nil end
    local ok,x,y,z,w = pcall(fn,...)
    if ok then return plain(x),plain(y),plain(z),plain(w) end
    return nil
end
function S.Clean(text,limit)
    text = plain(text)
    if type(text) ~= "string" then return "" end
    -- Some Lua 5.1 hosts classify UTF-8 continuation bytes as controls.
    -- Only strip ASCII controls and the WoW formatting delimiter.
    text = text:gsub("[%z\001-\031\127|]"," "):gsub(" +"," "):match("^ *(.-) *$")
    limit = limit or 160
    if #text > limit then
        local i=limit+1
        while i>1 and text:byte(i)>=128 and text:byte(i)<192 do i=i-1 end
        text = text:sub(1,i-1):gsub(" +$","")
    end
    return text
end
function S.Now() return GetTime() end
function S.Time() return time() end
function S.Busy() return InCombatLockdown and InCombatLockdown() and true or false end
function S.Unit(unit)
    local n,r = S.Read(UnitName,unit)
    n,r = S.Clean(n,96), S.Clean(r,64)
    if n == "" or n==UNKNOWN or n==UNKNOWNOBJECT or n=="Unknown" then return nil end
    local ct=Constants and Constants.CharacterNameSeparatorConsts
    local sep=ct and ct.CHARACTERNAME_SURNAME_SEPARATOR
    if type(sep)~="string" or sep=="" then sep=" " end
    if r~="" and not n:find(" ",1,true) then n=n..sep..r end
    return n
end
function S.Name() return S.Unit("player") or "" end
function S.Key(value)
    local n=S.Clean(value,160)
    local base,r=n:match("^(.+)%-(.-)$")
    if base and r~="" then
        local own=S.Read(GetNormalizedRealmName) or S.Read(GetRealmName)
        -- Forever can include a different CAMWOW node on the very same
        -- sender's channel and whisper messages. Keep the wire address intact
        -- and normalize just the lookup key, including macro surnames.
        local tail=r:lower():gsub("%s","")
        if tail:match("^camwow%a*%d[%w]*$") or type(own)=="string" and tail==own:lower():gsub("%s","") then n=base end
    end
    if not n:find(" ",1,true) then
        local first,last=n:match("^(.+)%-([%a\128-\255][%a\128-\255']*)$")
        if first and not last:lower():match("^camwow") then n=first.." "..last end
    end
    return (strlower or string.lower)(n)
end
function S.Gold(n)
    n=S.Num(n)
    if not n then return "?" end
    if n<0 then return "-"..S.Gold(-n) end
    n=math.floor(n)
    if n==0 then return "0c" end
    local a={}
    if n>=10000 then a[#a+1]=math.floor(n/10000).."g" end
    if n%10000>=100 then a[#a+1]=(math.floor(n/100)%100).."s" end
    if n%100>0 then a[#a+1]=(n%100).."c" end
    return table.concat(a," ")
end
local function position(p)
    if p.GetXY then return p:GetXY() end
end
function S.Location(allowFields)
    local zone=S.Clean(S.Read(GetRealZoneText) or S.Read(GetZoneText),90)
    local map=C_Map and S.Num(S.Read(C_Map.GetBestMapForUnit,"player"))
    local p=map and S.Read(C_Map.GetPlayerMapPosition,map,"player")
    local x,y
    if p then
        if allowFields and type(p)=="table" then
            x,y=S.Num(rawget(p,"x")),S.Num(rawget(p,"y"))
        end
        if not x or not y then x,y=S.Read(position,p) end
    end
    x,y=S.Num(x),S.Num(y)
    if not x or not y or x<0 or x>1 or y<0 or y>1 or (x==0 and y==0) then x,y=nil,nil end
    return zone,map,x,y
end
function S.Icon(key) return "Interface\\AddOns\\"..addon.."\\Apps\\Art\\"..key..".tga" end
-- The wire name also identifies existing tickets, channels and integrations.
function S.SourceName(source) return (source=="Soulber" or source=="Wuber") and "Taxi" or source end
-- Keep state comparisons and the wire protocol in English. "Live" elsewhere
-- in the phone is a recording indicator, not a confirmed taxi listing.
function S.ShiftLabel(status)
    if status=="Live" and P.uiLocale and P.uiLocale~="enUS" and P.uiLocale~="enGB" then
        return P.L("Listing live")
    end
    return P.L(status)
end
function S.Loaded(name)
    local a,b=S.Read((C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded,name)
    return b==true or b==nil and a==true
end
function S.Legacy()
    if S.Loaded("Wuber") and type(Wuber)=="table" then return Wuber end
end
function S.Note(text)
    text=S.Clean(text,340)
    if text=="" then return end
    if S.Toast and S.Toast(text) then return end
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff82cfffiPeel|r  "..text) end
end
local lastError, lastAt, refreshing
function S.Guard(fn,...)
    local ok,a,b,c=pcall(fn,...)
    if ok then return a,b,c end
    local msg=S.Clean(a,200)
    local now=S.Now()
    if msg~=lastError or now-(lastAt or 0)>60 then
        lastError,lastAt=msg,now
        if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffffaa95iPeel Apps|r  "..msg) end
    end
    S.errorCount=(S.errorCount or 0)+1
    return nil
end
function S.On(event,fn)
    if not slots[event] then
        slots[event]={}
        if event:find("_",1,true) and event~="ADDON_LOADED" and event~="WUBER_AUX" and event~="SUMMON_ACCEPTED" then
            if S.ready then pcall(bus.RegisterEvent,bus,event) else pending[event]=true end
        end
    end
    table.insert(slots[event],fn)
end
function S.Emit(event,...)
    local list=slots[event]
    if list then for i=1,#list do S.Guard(list[i],...) end end
end
function S.Refresh()
    if refreshing or not S.ready or not S.Visible or not S.Visible() then return end
    refreshing=true
    C_Timer.After(.12,function()
        refreshing=nil
        if S.Visible() then S.Guard(S.Paint,false) end
    end)
end
function S.Page(key,render)
    assert(not pages[key],"Duplicate iPeel page "..key)
    pages[key]=render
end
function S.Renderer(key) return pages[key] end
local function tableOrEmpty(t) if type(t)=="table" then return t end return {} end
function P:StartApps()
    if S.ready then return end
    if S.Loaded("Soulber") or type(_G.Soulber_Open)=="function" then
        S.conflict=true
        return
    end
    PingfistWelcomeDB=tableOrEmpty(PingfistWelcomeDB)
    local d,a=tableOrEmpty(self.db.mobility),tableOrEmpty(PingfistWelcomeDB.mobility)
    if (S.Num(d.schema) or 0)>1 or (S.Num(a.schema) or 0)>1 then
        S.Note("Newer saved data detected. Update iPeel before opening Taxi.")
        return
    end
    d.schema,a.schema=1,1
    d.prefs=tableOrEmpty(d.prefs)
    d.history=tableOrEmpty(d.history)
    for i=#d.history,1,-1 do
        local r=d.history[i]
        if type(r)~="table" or not S.Num(r.at) or type(r.kind)~="string" or i>300 then
            table.remove(d.history,i)
        else
            r.at,r.copper=S.Num(r.at),S.Num(r.copper)
            r.name,r.dest,r.detail=S.Clean(r.name),S.Clean(r.dest),S.Clean(r.detail)
        end
    end
    S.db,S.account,S.prefs=d,a,d.prefs
    self.db.mobility,PingfistWelcomeDB.mobility=d,a
    for key in pairs(pending) do pcall(bus.RegisterEvent,bus,key) end
    S.ready=true
    if _G.SoulberAPI==nil then _G.SoulberAPI=S.API end
    S.Emit("READY")
    S.Emit("RESUME")
    C_Timer.NewTicker(1,function() S.Emit("SECOND",S.Now()) end)
end
bus:RegisterEvent("ADDON_LOADED")
bus:SetScript("OnEvent",function(_,event,...)
    if S.ready then S.Emit(event,...) end
end)
function S.History() return S.db.history end
function S.Record(kind,name,dest,copper,detail,completed)
    local list=S.db.history
    table.insert(list,1,{at=S.Time(),kind=S.Clean(kind,30),name=S.Clean(name,140),
        dest=S.Clean(dest,100),copper=S.Num(copper),detail=S.Clean(detail,180)})
    while #list>300 do table.remove(list) end
    list[1].completed=completed
    S.Emit("RECORDED",list[1])
    S.Refresh()
end
local talks={WHISPER=true,PARTY=true,RAID=true,GUILD=true,SAY=true,CHANNEL=true,YELL=true,INSTANCE_CHAT=true}
function S.SendChat(text,route,target)
    local send=(C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    text=S.Clean(text,240)
    if not send or not talks[route] or text=="" or S.Busy() then return false end
    if route=="WHISPER" then
        if not target or S.Clean(target,160)=="" or S.Clean(target,160)~=target then return false end
    elseif route=="CHANNEL" and not S.Num(target) then return false end
    local ok,result=pcall(send,text,route,nil,target)
    return ok and plain(result)~=false
end
