-- One optional, private display for a teammate's explicit iPeel call.
-- The transport is the client's logged instance addon channel. Nothing
-- received here is a command, a chat send, a target or a map observation.
local _,P=...
local prefix="Pingfist1"
local C=P.ink
P.RegisterTranslations{
    ["TEAM CALL"]={"APPEL ALLIÉ","AVISO ALIADO","СИГНАЛ КОМАНДЫ","TEAMRUF","队友呼叫","아군 알림"},
    ["ALERT TEST"]={"TEST D’ALERTE","PRUEBA DE AVISO","ПРОВЕРКА СИГНАЛА","TESTALARM","测试警报","알림 테스트"},
    ["Open and lock the map to test an alert."]={"Ouvre et verrouille la carte pour tester une alerte.","Abre y bloquea el mapa para probar un aviso.","Открой и закрепи карту для проверки сигнала.","Zum Testen Karte öffnen und sperren.","请打开并锁定地图以测试警报。","지도를 열고 잠근 후 알림을 테스트하세요."},
}

local function readable(value)
    return not (issecretvalue and issecretvalue(value)) and (not canaccessvalue or canaccessvalue(value))
end
local function read(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b=pcall(fn,...)
    if ok and readable(a) and readable(b) then return a,b end
end
local function stamp()
    local t=read(GetServerTime)
    if type(t)=="number" and t>0 and t<1e10 and t%1==0 then return t end
end
local function validText(s)
    return type(s)=="string" and #s<=255 and not s:find("[{}]") and P.PlainCallText(s)
end

-- Do not strip realm names to match unqualified senders across realms.
-- The roster, not the packet, supplies the name we paint on screen.
local function teammate(sender)
    if type(sender)~="string" or #sender>128 then return end
    local cat=LE_PARTY_CATEGORY_INSTANCE
    local size,raid=read(GetNumGroupMembers,cat),read(IsInRaid,cat)
    if type(raid)~="boolean" or type(size)~="number" or size<2 or size>40 or size%1~=0 then return end
    local home=read(GetNormalizedRealmName)
    if type(home)~="string" or home=="" then home=read(GetRealmName) end
    local social=P.Phone and P.Phone.social
    local surnames=social and social.addresses()
    local function address(unit)
        if surnames then
            -- On Forever the second unmodified name is a surname. The
            -- client helper builds the address and rejects foreign units.
            if type(home)~="string" or home=="" then return end
            return social.unitName(unit,home),home
        end
        return read(UnitFullName,unit)
    end
    local function key(name,realm)
        if type(name)~="string" or name=="" then return end
        if realm==nil or realm=="" then realm=home end
        if type(realm)=="string" and realm~="" then
            return (name.."-"..realm:gsub("%s+","")):lower()
        end
    end
    local name,realm=sender:match("^([^%-]+)%-(.+)$")
    local who=key(name or sender,realm)
    local me=key(address("player"))
    if not me or not who or who==me then return end
    local stem=raid and "raid" or "party"
    for i=1,raid and size or math.min(size-1,4) do
        local token=stem..i
        local short,world=address(token)
        if key(short,world)==who and validText(short) then
            if C_FriendList and C_FriendList.IsIgnored and read(C_FriendList.IsIgnored,token)~=false then return end
            if C_FriendList and C_FriendList.IsOnIgnoredList and read(C_FriendList.IsOnIgnoredList,sender)~=false then return end
            return who,short
        end
    end
end

-- Only named team actions are eligible. In particular, never relay SAY.
local eligible={
    AB={inc=true,help=true,clear=true,attack=true},
    DS={inc=true,help=true,clear=true,attack=true,hold=true,mid=true,cap=true},
    AV={inc=true,help=true,clear=true,attack=true,defend=true},
    WSG={guard=true,push=true,efc=true,ffc=true},
}
local function enabled(code,action)
    if not P.alert or not P.alert.ready or not P.db.alerts or not P.db.hudEnabled or not P.db.locked
        or P:IsPreview() or code~=P.mapCode or not eligible[code]
        or not (action=="opening" or eligible[code][action]) or not LE_PARTY_CATEGORY_INSTANCE
        or not C_ChatInfo then return false end
    if P.Phone and P.Phone.active then
        if not P.Phone:CanCall(action,true) then return false end
    elseif P.db.collapsed or not P.board:IsVisible() then return false end
    -- Realm policy is distinct from the current lockdown state. Never
    -- resend or change channels when the client refuses a request.
    local locked=C_ChatInfo.InChatMessagingLockdown
    if locked and read(locked)~=false then return false end
    return read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE)==true and P:CallAvailability(action)
end

-- Most calls fit one packet. Split only long custom text, at a complete
-- UTF-8 boundary. Neither fragment is ever displayed on its own.
local serial=0
function P:RelayCall(action,text,where)
    local code=self.mapCode
    if (where~="INSTANCE_CHAT" and where~="RAID_WARNING") or not enabled(code,action)
        or not validText(text) then return false end
    local now=stamp()
    if not now then return false end
    serial=serial%9999+1
    local header=code..":"..action..":"..now..":"..serial..":"
    local function send(part,line)
        local result=read(C_ChatInfo.SendAddonMessageLogged,prefix,header..part..":"..line,"INSTANCE_CHAT")
        return result==0 or result==true
    end
    if #text<=210 then return send(0,text) end
    local cut=211
    while text:byte(cut)>=128 and text:byte(cut)<192 do cut=cut-1 end
    return send(1,text:sub(1,cut-1)) and send(2,text:sub(cut))
end

local function rest(f)
    f:SetScript("OnUpdate",nil)
    if f.timeout then f.timeout:Cancel() f.timeout=nil end
    if f.fade then f.fade:Cancel() f.fade=nil end
    f:SetAlpha(1)
    f.flash:Hide()
    f.line:SetText("")
    f.tag:SetText("")
end
local function animate(f)
    local age=GetTime()-f.start
    if age>=f.life then f:Hide() return end
    if P.db.reduce or not P.db.impacts then
        f.flash:Hide()
        f:SetAlpha(1)
        f:SetScript("OnUpdate",nil)
        return
    end
    if age<.52 then
        f.flash:SetAlpha(.6*math.sin(age*math.pi/.52))
    elseif age<f.life-.3 then
        f.flash:Hide()
        f:SetScript("OnUpdate",nil)
    else
        f.flash:Hide()
        f:SetAlpha((f.life-age)/.3)
    end
end

-- Prefer the space immediately below the map. Keep the warning inside
-- the viewport at every edge, even on a full-height board.
local function position(f,height)
    local board=P.board
    local x,y=board:GetCenter()
    if not x or not y then return false end
    local scale=board:GetEffectiveScale()/UIParent:GetEffectiveScale()
    if scale<=0 then return false end
    local w,h=UIParent:GetWidth()/scale,UIParent:GetHeight()/scale
    local half=board:GetHeight()/2
    f:ClearAllPoints()
    f:SetScale(1)
    if y-half>=height+4 then
        f:SetPoint("TOP",board,"BOTTOM",0,-2)
    elseif h-y-half>=height+4 then
        f:SetPoint("BOTTOM",board,"TOP",0,2)
    else
        local left=x>w/2
        local room=math.max(x,w-x)-board:GetWidth()/2-4
        if room>=f:GetWidth()*.72 then
            f:SetScale(math.min(1,room/f:GetWidth()))
            f:SetPoint(left and "BOTTOMRIGHT" or "BOTTOMLEFT",board,left and "BOTTOMLEFT" or "BOTTOMRIGHT",left and -3 or 3,0)
        else
            -- At full-screen scale the other three edges may all be
            -- occupied. The transient overlay always passes clicks through.
            f:SetPoint("BOTTOM",board,"BOTTOM",0,0)
        end
    end
    return true
end

-- A teammate's writing system can differ from the local client's.
-- Try the same bundled game fonts as the language selector when available.
local function fontFor(label,line,size)
    local font=label.pfFont
    if line:find("[\234-\237][\128-\191][\128-\191]") then font="Fonts\\2002.ttf"
    elseif line:find("[\228-\233][\128-\191][\128-\191]") then font="Fonts\\ARKai_T.ttf"
    elseif line:find("[\208-\211][\128-\191]") then font="Fonts\\FRIZQT___CYR.TTF" end
    if not label:SetFont(font,size,"") then label:SetFont(label.pfFont,size,"") end
end
local function show(text,sender)
    local f=P.alert
    f:Hide()
    local line=f.line
    local width=f:GetWidth()-88
    line:SetSize(width,0)
    line:SetText(text)
    local height
    for _,size in ipairs({19,16,14}) do
        fontFor(line,text,size)
        local measured=line.GetStringHeight and line:GetStringHeight()
        if not measured or measured<=0 then
            local advance=line:GetUnboundedStringWidth()
            local rows=advance<=width and 1 or math.ceil(advance/(width*.82))
            measured=rows*size*1.23
        end
        height=math.max(23,math.ceil(measured)+4)
        if height<55 then break end
    end
    local pad=math.max(7,math.ceil(height*.09))
    local total=math.max(60,height+16+pad*2)
    f:SetSize(f:GetWidth(),total)
    f.ink:SetSize(f:GetWidth(),total)
    P.at(f.tag,65,pad,width,16)
    P.at(line,65,pad+16,width,height)
    local tag=sender and (P.L("TEAM CALL").."   /   "..sender) or P.L("ALERT TEST")
    fontFor(f.tag,tag,14)
    P.Fit(f.tag,tag,true)
    P.at(f.accent,7,(total-47)/2,53,47)
    P.at(f.flash,7,(total-47)/2,53,47)
    P.at(f.horn,7,(total-49)/2,49,49)
    if not position(f,total) then return false end
    f.start,f.life=GetTime(),math.min(6,3.5+#text/90)
    f:Show()
    f.timeout=C_Timer.NewTimer(f.life,function() f:Hide() end)
    if not P.db.reduce and P.db.impacts and (not f.nextFlash or f.start>=f.nextFlash) then
        f.nextFlash=f.start+.9
        f.flash:SetAlpha(0)
        f.flash:Show()
        f:SetScript("OnUpdate",animate)
        f.fade=C_Timer.NewTimer(f.life-.3,function()
            f.fade=nil
            if f:IsVisible() and not P.db.reduce and P.db.impacts then f:SetScript("OnUpdate",animate) end
        end)
    end
    P:Audio("Warhorn")
    return true
end

-- A complete alert may replace a previous one, never queue behind it.
-- Drop duplicates, out-of-window timestamps and incomplete transfers.
local recent,partial={},{}
local entered
local function clearPart(key)
    if partial[key] then
        partial[key].expire:Cancel()
        partial[key]=nil
    end
end
local function receive(tag,packet,channel,sender)
    if not readable(tag) or tag~=prefix or not readable(channel) or channel~="INSTANCE_CHAT"
        or not readable(packet) or type(packet)~="string" or #packet>244 or not readable(sender) then return end
    local code,action,sent,id,part,line=packet:match("^([A-Z]+):([a-z]+):(%d+):(%d+):([012]):(.+)$")
    if not line or #line>210 or #id>4 or id:sub(1,1)=="0" or #sent>10 or not enabled(code,action) then return end
    local clock=stamp()
    local when=tonumber(sent)
    if not clock or when<clock-5 or when>clock+1 or (entered and when<entered) then return end
    local now=GetTime()
    local count=0
    for i=#recent,1,-1 do
        local entry=recent[i]
        if now-entry.at>=8 then table.remove(recent,i)
        elseif now-entry.at<5 then count=count+1 end
    end
    if count>=5 then return end
    local key,name=teammate(sender)
    if not key then return end
    local playerCount=0
    for _,entry in ipairs(recent) do
        if entry.key==key then
            if entry.when==when and entry.id==id then return end
            if now-entry.at<5 then playerCount=playerCount+1 end
        end
    end
    if playerCount>=2 then return end
    local first=partial[key]
    if part=="1" then
        if #line<207 then return end
        clearPart(key)
        local pending={line=line,at=now,when=when,id=id,code=code,action=action}
        partial[key]=pending
        pending.expire=C_Timer.NewTimer(2,function()
            if partial[key]==pending then partial[key]=nil end
        end)
        return
    elseif part=="2" then
        if not first or now-first.at>2 or first.when~=when or first.id~=id
            or first.code~=code or first.action~=action then return end
        clearPart(key)
        line=first.line..line
    end
    if not validText(line) then return end
    recent[#recent+1]={key=key,at=now,when=when,id=id}
    if P.Phone and P.Phone.active then P.Phone:Team(name,line,false)
    else show(line,name) end
end

function P:ClearAlert()
    if self.alert then self.alert:Hide() end
    for key in pairs(partial) do clearPart(key) end
end

function P:TestAlert()
    if not self.db.hudEnabled or not self.board:IsVisible() or not self.db.locked then
        self:Print("Open and lock the map to test an alert.")
        return false
    end
    local code=self:CurrentMap()
    local action=code=="WSG" and "guard" or code=="DS" and "mid" or "attack"
    return show(self:FormatMessage(self:MessageTemplate(action),self:CallLocation(code,4)))
end

function P:InitAlerts()
    if self.alert then return end
    local f=CreateFrame("Frame",nil,self.board)
    self.alert=f
    f:Hide()
    f:EnableMouse(false)
    f:SetClampedToScreen(true)
    f:SetSize(self.board:GetWidth(),60)
    f:SetFrameLevel(self.board:GetFrameLevel()+9)
    f.ink=P.art(f,"Call",0,0,356,60,"BACKGROUND")
    f.accent=P.art(f,"Hot",0,0,56,48,"BORDER")
    f.flash=P.art(f,"Key",0,0,56,48,"BORDER")
    f.flash:Hide()
    f.horn=P.art(f,nil,0,0,53,53)
    P.tile(f.horn,"Moves",11)
    f.tag=P.label(f,"",65,7,268,16,14,C.gold,"LEFT")
    f.line=P.label(f,"",65,23,268,23,19,C.paper,"LEFT")
    f.line:SetWordWrap(true)
    if f.line.SetNonSpaceWrap then f.line:SetNonSpaceWrap(true) end
    f:SetScript("OnHide",rest)
    local api=C_ChatInfo
    if not api or type(api.SendAddonMessageLogged)~="function" then return end
    local result=read(api.RegisterAddonMessagePrefix,prefix)
    if result~=true and result~=0 and not (result==1 and read(api.IsAddonMessagePrefixRegistered,prefix)==true) then return end
    local ok,registered=pcall(f.RegisterEvent,f,"CHAT_MSG_ADDON_LOGGED")
    if not ok or registered==false then return end
    for _,name in ipairs({"PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PVP_MATCH_COMPLETE","PVP_MATCH_ACTIVE"}) do
        pcall(f.RegisterEvent,f,name)
    end
    f.ready=true
    f:SetScript("OnEvent",function(_,event,...)
        if event=="CHAT_MSG_ADDON_LOGGED" then return receive(...) end
        P:ClearAlert()
        if event=="PLAYER_ENTERING_WORLD" or event=="PVP_MATCH_ACTIVE" then entered=stamp()
        elseif event=="PLAYER_LEAVING_WORLD" then entered,recent=nil,{}
        end
    end)
end
