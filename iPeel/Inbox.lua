-- Team call archive, session-only direct chats and two private fiction channels.
local _,P=...
local F=P.Phone
local races={"Human","Dwarf","Night Elf","Gnome","Orc","Undead","Tauren","Troll"}
local raceIndex={Human=1,Dwarf=2,NightElf=3,Gnome=4,Orc=5,Scourge=6,Undead=6,Tauren=7,Troll=8}
local senders={"Alden","Mira","Bram","Hildi","Thalen","Selene","Dex","Tilly","Drog","Kora","Silas","Vera","Hanu","Muna","Zalo","Zina"}
local tones={"Heartbreak","Try again","Proud","Smitten"}
local team,cheers,bag={},{},{}
local offset,photo,history,partner=0,nil
local albumPage,origin=1,"messages"
local function integer(v,lo,hi)
    return type(v)=="number" and v>=lo and v<=hi and math.floor(v)==v
end
local function band(k) return k==0 and 1 or k<5 and 2 or k<=10 and 3 or 4 end
local function album(k) return k==0 and 0 or k<5 and 3 or k<10 and 6 or 9 end
local function who()
    local _,race=F:Read(UnitRace,"player")
    local gender=F:Read(UnitSex,"player")
    local r=partner.race or raceIndex[race]
    local g=partner.gender or gender==2 and 2 or gender==3 and 1
    return r and g and (r-1)*2+g
end
local function portrait(id,x,y,size)
    local i=id-1
    local u,v=(i%4)/4,math.floor(i/4)/4
    local t=F:Image(x,y,size,size,P.media.."Album\\romance.blp")
    t:SetTexCoord(u+.006,u+.244,v+.006,v+.244)
end
local function scene(row,x,y,w)
    F:Image(x,y,w,w*1.5,P.media.."Album\\"..senders[row.id]:lower()..("-%02d.blp"):format(row.photo))
end
local function phrase(row)
    return (P.postcards[band(row.k)][row.line]:gsub("{score}",row.k..(row.k==1 and " K.O." or " K.O.s")))
end
local function soundName()
    local eligible={}
    local hero=F:Read(UnitName,"player")
    for i=1,math.min(40,F:Read(GetNumGroupMembers,LE_PARTY_CATEGORY_INSTANCE) or 0) do
        local unit="raid"..i
        local n=F:Read(UnitName,unit)
        if hero and n and n~=hero and F:Read(UnitIsUnit,"player",unit)==false
            and F:Read(UnitIsFriend,"player",unit)==true and not n:find("|",1,true) then
            eligible[#eligible+1]=n
        end
    end
    return #eligible>0 and eligible[math.random(#eligible)] or "Teammate"
end
-- Only calls accepted by iPeel enter this archive. Incoming roster names,
-- manual drafts and direct whispers never go into SavedVariables.
local battles,field={},nil
local selected,selectedId,opening,scroll=nil,nil,nil,0
local expanded
local names=setmetatable({},{__mode="k"})
local function clock()
    local t=F:Read(GetServerTime) or F:Read(time)
    return integer(t,1,4294967295) and t or nil
end
local function dateAt(fmt,t)
    return t and F:Read(date,fmt,t) or ""
end
local function safeBody(text)
    return (not issecretvalue or not issecretvalue(text)) and (not canaccessvalue or canaccessvalue(text))
        and type(text)=="string" and #text<=255 and not text:find("[{}]") and P.PlainCallText(text)
end
local function push(rows,row)
    if #rows>=20 then table.remove(rows,1) end
    rows[#rows+1]=row
end
local function capArchive()
    local seen,slots={},20-(#cheers>0 and 1 or 0)
    for _,r in ipairs(history) do
        if not seen[r.id] then seen[r.id]=true slots=slots-1 end
    end
    while #battles>slots do table.remove(battles,1) end
end
local function loadInbox(self)
    local old=type(self.db.inbox)=="table" and self.db.inbox or {}
    -- A disabled archive must never reattach a stale saved table to the
    -- live chat. Subsequent pushes would write through that reference.
    local logs=old.save~=false and type(old.battles)=="table" and old.battles or {}
    local lines=type(old.cheers)=="table" and old.cheers or {}
    battles,cheers={},{}
    for i=math.max(1,#logs-19),#logs do
        local b=logs[i]
        if type(b)=="table" and type(b.code)=="string" and P.mapNames[b.code] and integer(b.at,1,4294967295)
            and type(b.rows)=="table" then
            local v={code=b.code,at=b.at,rows={}}
            if integer(b.start,1,b.at+86400) then v.start=b.start end
            for j=math.max(1,#b.rows-19),#b.rows do
                local r=b.rows[j]
                if type(r)=="table" and integer(r.at,1,4294967295) and safeBody(r.text) then
                    push(v.rows,{at=r.at,mine=r.mine==true,text=r.text})
                end
            end
            if #v.rows>0 then push(battles,v) end
        end
    end
    for i=math.max(1,#lines-19),#lines do
        local row=lines[i]
        if type(row)=="table" and integer(row.at,1,4294967295) and integer(row.line,1,#P.cheers) then
            push(cheers,{line=row.line,at=row.at})
        end
    end
    capArchive()
    self.db.inbox={battles=battles,cheers=cheers,save=old.save~=false}
end
-- Reconnect after /reload only with the same field and a confirmed match
-- start. A match name, date or elapsed local time alone is not enough.
local function matchStart(at)
    local seconds=F:Read(C_PvP and C_PvP.GetActiveMatchDuration)
    if at and integer(seconds,1,86400) and at>seconds and F:Read(C_PvP and C_PvP.GetActiveMatchState)==3 then
        return at-seconds
    end
end
local function beginField(code)
    local at=clock()
    local start=code and matchStart(at)
    local recent=battles[#battles]
    field=nil
    team={}
    if not code or not P.mapNames[code] then return end
    if start and recent and recent.start and recent.code==code and math.abs(start-recent.start)<=2 then
        field=recent
        team=field.rows
    else
        field={at=at,code=code,rows=team,start=start}
    end
end
local function remember()
    if not (F.db.inbox.save and field and field.at and #team>0) then return end
    if not field.start then field.start=matchStart(clock()) end
    if battles[#battles]~=field then push(battles,field) capArchive() end
end
local function anchor(kind,n)
    if F.app=="messages" and F.thread==kind and offset>0 then offset=offset+n end
end
local function refreshInbox(kind)
    if F.app~="messages" then return end
    if not F.thread then F:Refresh()
    elseif F.thread==kind then
        if kind=="team" and F.teamEdit and F.teamEdit:HasFocus() then F.teamPending=true
        else F:Refresh() end
    end
end
function F:Team(sender,text,isMine)
    if not safeBody(text) then return end
    if not isMine and self.TraceEvent then self:TraceEvent("received") end
    if not field and P.mapCode then beginField(P.mapCode) end
    anchor("team",1)
    local row={text=text,mine=isMine==true,at=clock()}
    names[row]=isMine and "You" or safeBody(sender) and sender or "Teammate"
    push(team,row)
    if row.at then remember() end
    self:Notify("team",names[row],text,"messages",isMine)
    refreshInbox("team")
end
local function openThread()
    opening=true
    F:Open("messages")
    opening=nil
end
local function forPartner(kind)
    return type(kind)=="string" and kind:match("^partner%d*$")
end
function F:Credit(n,cold)
    if not self.active or P.demo or not integer(n,1,500) then return end
    if not cold then self.life=(self.life or 0)+n end
    if self.db.cheers~=false then
        anchor("cheer",n)
        for i=1,n do
            if #bag==0 then for j=1,#P.cheers do bag[j]=j end end
            local index=math.random(#bag)
            if #bag>1 and bag[index]==self.lastLine then index=index%#bag+1 end
            self.lastLine=table.remove(bag,index)
            local name,text=soundName(),P.cheers[self.lastLine]
            local row={line=self.lastLine,at=clock()}
            names[row]=name
            push(cheers,row)
            self:Notify("cheer","Simulated / "..name,text,"messages",i~=n)
        end
        capArchive()
        refreshInbox("cheer")
    end
    self:UpdateHome()
end
local function eligible(row)
    return type(row)=="table" and P.mapNames[row.code] and integer(row.ended,1,4294967295)
        and integer(row.k,0,9999)
end
function F:FinalScore(row)
    if not self.active or not eligible(row) then return end
    self.final=row.k
    if not partner or not partner.enabled then return end
    partner.pending={code=row.code,ended=row.ended,k=row.k}
end
function F:Deliver()
    local row=partner and partner.pending
    if not row then return end
    local inside,kind=self:Read(IsInInstance)
    if inside==nil or inside and kind=="pvp" then return end
    partner.pending=nil
    if not self.active or not partner.enabled or not eligible(row) then return end
    local ledger=P.db.ledger and P.db.ledger.rows
    local saved=ledger and ledger[#ledger]
    if not saved or saved.code~=row.code or saved.ended~=row.ended or saved.k~=row.k then return end
    local id=who()
    if not id then return end
    local start,tier=album(row.k),band(row.k)
    local used,unseen={},{}
    local previous
    for i=#history,1,-1 do
        local old=history[i]
        if old.code==row.code and old.ended==row.ended then return end
        if old.id==id and album(old.k)==start and not previous then
            previous=old.photo
            for k=0,2 do if math.floor(old.mask/2^k)%2==1 then used[k]=true end end
        end
        if band(old.k)==tier then unseen[old.line]=true end
    end
    local choices={}
    if used[0] and used[1] and used[2] then used={} end
    for k=0,2 do if not used[k] and start+k~=previous then table.insert(choices,k) end end
    local slot=choices[math.random(#choices)]
    used[slot]=true
    row.mask=(used[0] and 1 or 0)+(used[1] and 2 or 0)+(used[2] and 4 or 0)
    row.id,row.photo=id,start+slot
    choices={}
    for k=1,20 do if not unseen[k] then table.insert(choices,k) end end
    row.line=#choices>0 and choices[math.random(#choices)] or history[1].line
    if selectedId==id then anchor("partner",1) end
    if #history==20 then table.remove(history,1) end
    table.insert(history,row)
    capArchive()
    self:Notify("partner"..id,senders[id].." / Fiction",phrase(row),"messages")
    if not self.thread or selectedId==id then refreshInbox("partner") end
end
function F:NewField(code)
    self.teamGeneration=(self.teamGeneration or 0)+1
    self.final,self.life=nil,0
    local old=field
    beginField(code)
    bag={}
    self.draft,self.teamPending=nil,nil
    for i=#self.notes,1,-1 do
        local k=self.notes[i].kind
        if k=="cheer" or k=="team" then table.remove(self.notes,i) end
    end
    if code and partner and partner.pending and self:Read(IsInInstance) and self:Read(C_PvP and C_PvP.GetActiveMatchState)~=5 then partner.pending=nil end
    self:ResetRoutes()
    if self.toast then self.toast:Hide() self.toast.arm=nil end
    if self.app=="messages" then
        if self.thread=="team" then
            offset,expanded=0,nil
            if not field then
                if old and #old.rows>0 and self.db.inbox.save then self.thread,selected="archive",old
                else self.thread,selected,scroll=nil,nil,0 end
            end
        end
        self:Refresh()
    end
    self:UpdateHome(true)
end
F:Init(function(self)
    local old=type(self.db.partner)=="table" and self.db.partner or {}
    history={}
    partner={enabled=old.enabled~=false,history=history}
    if integer(old.race,1,8) then partner.race=old.race end
    if integer(old.gender,1,2) then partner.gender=old.gender end
    if eligible(old.pending) then partner.pending={code=old.pending.code,k=old.pending.k,ended=old.pending.ended} end
    local rows=type(old.history)=="table" and old.history or {}
    for i=math.max(1,#rows-19),#rows do
        local v=rows[i]
        if eligible(v) and integer(v.id,1,16) and integer(v.line,1,20) and integer(v.photo,album(v.k),album(v.k)+2) then
            local k=v.photo-album(v.k)
            local mask=integer(v.mask,1,7) and math.floor(v.mask/2^k)%2==1 and v.mask or 2^k
            table.insert(history,{code=v.code,ended=v.ended,k=v.k,id=v.id,line=v.line,photo=v.photo,mask=mask})
        end
    end
    self.db.partner=partner
    loadInbox(self)
    beginField(P.mapCode)
    self.thread=nil
end)
local function clearAsk(self)
    self:Title("Delete partner history?",function() self:Open("partner") end)
    self:Text(18,114,340,82,"This permanently clears all fictional texts and attachments for this character.",18,nil,"CENTER")
    self:Button(18,235,340,50,"Delete partner texts",function()
        history={} partner.history=history partner.pending=nil photo=nil albumPage=1
        for i=#self.notes,1,-1 do if forPartner(self.notes[i].kind) then table.remove(self.notes,i) end end
        self:Open("partner")
    end,"b92245","ffffff")
    self:Button(18,300,340,50,"Cancel",function() self:Open("partner") end)
end
F:Register("confirmClear",clearAsk)
F:Register("partner",function(self)
    self:Title("Partner",function() self:Open("settings") end)
    local id=who()
    if id then portrait(id,128,10,120) end
    self:Text(10,133,356,34,id and senders[id] or "Choose a race and gender",20,self.accent,"CENTER")
    self:Text(6,172,364,60,"Fictional, private reactions to your score. No contact or whisper is created.",15,self.dim,"CENTER")
    local function option(n,text,fn)
        self:Button(9,240+n*57,358,49,text,function() fn() self:Refresh() end)
    end
    option(0,"Partner texts    "..(partner.enabled and "On" or "Off"),function() partner.enabled=not partner.enabled partner.pending=nil end)
    option(1,"Race    "..(races[partner.race] or "Same as my character"),function() partner.race=(partner.race or 0)+1 if partner.race>8 then partner.race=nil end end)
    option(2,"Gender    "..(({"Male","Female"})[partner.gender] or "Opposite"),function() partner.gender=partner.gender==1 and 2 or not partner.gender and 1 or nil end)
    option(3,"Simulated K.O. cheers    "..(self.db.cheers==false and "Off" or "On"),function() self.db.cheers=self.db.cheers==false end)
    local n=0
    for _,row in ipairs(history) do if row.id==id then n=n+1 end end
    self:Button(9,480,358,50,"View thread   ("..n.."/20)",function() self:Thread("partner",id) end)
    self:Button(9,543,358,49,"Clear partner history",function() self:Open("confirmClear") end)
end)
-- Only attachments already earned from actual results are visible.
F:Register("album",function(self)
    self:Title("Partner album",function() self:Open("photos") end)
    local pages=math.max(1,math.ceil(#history/12))
    albumPage=math.min(pages,albumPage)
    self:Text(10,10,356,42,#history==0 and "No partner photos yet" or "Private   /   Newest first",17,self.dim,"CENTER")
    for j=0,11 do
        local row=history[#history-j-12*(albumPage-1)]
        if not row then break end
        local x,y=9+(j%4)*91,61+math.floor(j/4)*159
        scene(row,x,y,84)
        self:Text(x,y+126,84,24,row.k.." K.O.",14,self.dim,"CENTER")
        self:Button(x,y,84,151,"",function()
            photo,origin=row,"album"
            self:Open("attachment")
        end,false)
    end
    if pages>1 then
        self:Button(8,566,360,50,albumPage==1 and "Older photos" or "Latest photos",function()
            albumPage=3-albumPage
            self:Refresh()
        end)
    end
end)
F:Register("attachment",function(self)
    self:Title(photo and senders[photo.id] or "Photo",function() if origin=="messages" then openThread() else self:Open(origin) end end)
    if photo then
        scene(photo,0,17,376)
        local image=self:Button(0,17,376,564,"",self.back,false)
        self:Swipe(image,function(dx,dy)
            if dy < -54 and -dy>math.abs(dx) then self:Back() return end
            if math.abs(dx)<55 or math.abs(dy)>=math.abs(dx) then return end
            for i,item in ipairs(history) do
                if item==photo then
                    local step=dx<0 and 1 or -1
                    local j=i+step
                    while origin=="messages" and history[j] and history[j].id~=selectedId do j=j+step end
                    local nextItem=history[j]
                    if nextItem then photo=nextItem self:Refresh() else self:Toast(dx<0 and "Latest photo" or "Oldest photo") end
                    break
                end
            end
        end)
        self:Text(6,589,364,34,dateAt("%b %d  /  %H:%M",photo.ended),15,self.dim,"CENTER")
    end
end)
function F:EnterMessages()
    if opening then return end
    self.thread,selected,selectedId,expanded,offset,scroll=nil,nil,nil,nil,0,0
end
function F:Thread(k,ref)
    local id=type(k)=="string" and tonumber(k:match("^partner(%d+)$"))
    if id then k="partner" ref=id end
    selected,selectedId,expanded,offset=nil,nil,nil,0
    if k=="archive" and ref then selected=ref
    elseif k=="partner" then
        selectedId=ref or history[#history] and history[#history].id or who()
    elseif k~="team" and k~="cheer" then return self:Open("messages") end
    self.thread=k
    openThread()
end
local function updateSend(self)
    if expanded or self.app~="messages" or self.thread~="team" or self.mode~="awake" or not self.active
        or not self.sendKey or not self.sendKey:IsVisible() then return end
    local enabled,why=P:TeamTextAvailability()
    if enabled==self.sendReady and why==self.sendWhy then return end
    self.sendReady,self.sendWhy=enabled,why
    self.sendKey:SetEnabled(enabled==true)
    self.sendKey:SetAlpha(enabled and 1 or .44)
    self.teamStatus:SetText(enabled and "Battleground calls  /  Current field" or why or "Chat unavailable")
end
F:Tick(function(self,now)
    if self.app=="messages" and now>=(self.nextSendCheck or 0) then
        self.nextSendCheck=now+.5
        if self.teamPending and self.active and self.mode=="awake" and self.thread=="team" and not self.teamEdit:HasFocus() then
            self:Refresh()
        end
        updateSend(self)
    end
end)

local function browse(btn,fn)
    btn:EnableMouseWheel(true)
    btn:SetScript("OnMouseWheel",function(_,n) fn(n>0 and 1 or -1) end)
    F:Swipe(btn,function(dx,dy)
        if math.abs(dy)>30 and math.abs(dy)>math.abs(dx) then fn(dy<0 and 1 or -1) end
    end)
end
local function line(x,y,w,h,text,size,color,align)
    local label=F:Text(x,y,w,h,text,size,color,align)
    label:SetWordWrap(false)
    -- Trim at a UTF-8 boundary instead of shrinking message previews.
    local limit=math.floor(w/(size*.54))
    local i=0
    local function trim()
        local last=text:match("()[^\128-\191][\128-\191]*$")
        text=last and text:sub(1,last-1) or ""
        label:SetText(text.."…")
    end
    if #text>limit then
        for p in text:gmatch("()[^\128-\191]") do
            i=i+1
            if i>limit then text=text:sub(1,p-1) trim() break end
        end
    end
    if label.GetUnboundedStringWidth then
        while #text>0 and (label:GetUnboundedStringWidth() or 0)>w do trim() end
    end
    return label
end
local function index()
    F.thread,selected,selectedId,offset=nil,nil,nil,0
    F:Refresh()
end
local function historySettings() F:Open("inboxSettings") end
local function clearAction(title,description,action)
    F:Title("History",historySettings)
    F:Text(24,116,328,130,description,19,nil,"CENTER")
    F:Button(24,280,328,49,title,action,"bc2546","ffffff")
    F:Button(24,342,328,49,"Cancel",historySettings)
end
local function removeNotes(kind)
    for i=#F.notes,1,-1 do
        if F.notes[i].kind==kind then table.remove(F.notes,i) end
    end
end
local function clearCalls(off)
    if off then F.db.inbox.save=false end
    battles,team={},{}
    F.db.inbox.battles=battles
    if field then field.rows=team end
    F.draft=nil
    F.teamGeneration=(F.teamGeneration or 0)+1
    removeNotes("team")
    historySettings()
end
F:Register("stopCallHistory",function()
    clearAction("Stop saving and delete","Stop saving team calls? This also clears all your previous battleground conversations and the current draft.",function() clearCalls(true) end)
end)
F:Register("eraseCallHistory",function()
    clearAction("Delete team calls","Clear every archived and current team conversation, including your draft? Your PvP Stats stay intact.",function() clearCalls(false) end)
end)
F:Register("eraseCheers",function()
    clearAction("Delete cheers","Clear all local K.O. cheers? This keeps your scores and settings.",function()
        cheers={}
        F.db.inbox.cheers=cheers
        removeNotes("cheer")
        historySettings()
    end)
end)
F:Register("inboxSettings",function(self)
    self:Title("Message history",function() self:Open("messages") end)
    self:Text(14,8,348,35,"On this character",21)
    self:Text(14,47,348,90,"Up to 20 conversations and 20 messages each. Team history stores iPeel call text and your team messages without sender names.",16,self.dim)
    self:Button(12,153,352,49,"Save team history    "..(self.db.inbox.save and "On" or "Off"),function()
        if self.db.inbox.save then self:Open("stopCallHistory")
        else
            team={}
            if field then field.rows=team end
            removeNotes("team")
            self.db.inbox.save=true
            self:Refresh()
        end
    end)
    self:Button(12,214,352,49,"Clear team calls",function() self:Open("eraseCallHistory") end)
    self:Text(14,279,348,69,"Whispers from chats you open stay in this session. Clear a chat in Contacts.",16,self.dim)
    self:Text(14,368,348,36,"Private fiction",21)
    self:Text(14,410,348,64,"Cheers and partner texts are simulated. They never send a message to anyone.",16,self.dim)
    self:Button(12,485,352,49,"Clear K.O. cheers",function() self:Open("eraseCheers") end)
    self:Button(12,546,352,49,"Partner and cheers settings",function() self:Open("partner") end)
end)
local function previewRow(kind,id,r)
    if not r then
        if kind=="team" then return "Write to your team or make a call." end
        return id and "A message after your next result." or "Get a cheer for each K.O."
    end
    if kind=="partner" then return phrase(r) end
    if kind=="cheer" then return P.cheers[r.line] end
    return (r.mine and "You   " or "")..r.text
end
local function recent()
    local entries,found={},{}
    local function add(kind,title,caption,r,ref,at)
        local id=kind=="partner" and ref or nil
        entries[#entries+1]={kind=kind,title=title,caption=caption,ref=ref,at=at or 0,
            text=previewRow(kind,id,r),order=#entries+1}
    end
    local function pushBattle(record)
        local current=record==field
        local row=record.rows[#record.rows]
        add(current and "team" or "archive",P.mapNames[record.code],
            current and "Live team chat" or "Team   "..dateAt("%b %d, %Y",record.at),row,record,row and row.at or record.at)
    end
    if field then pushBattle(field) end
    for i=#battles,1,-1 do
        local battle=battles[i]
        if battle~=field then pushBattle(battle) end
    end
    for i=#history,1,-1 do
        local row=history[i]
        if not found[row.id] then
            found[row.id]=true
            add("partner",senders[row.id],"Private fiction",row,row.id,row.ended)
        end
    end
    local id=partner.enabled and who()
    if id and not found[id] then add("partner",senders[id],"Private fiction",nil,id) end
    local last=cheers[#cheers]
    if last or F.db.cheers~=false then add("cheer","Announcer","Simulated cheers",last,nil,last and last.at) end
    if F.MessageContacts then
        local sources={wow="WoW",guild="Guild",bnet="Battle.net",match="Match"}
        for _,entry in ipairs(F:MessageContacts() or {}) do
            add("direct",entry.name,(sources[entry.source] or "Whisper").."   /   Session only",entry,entry,entry.at)
        end
    end
    table.sort(entries,function(a,b)
        if a.kind=="team" or b.kind=="team" then return a.kind=="team" and b.kind~="team" end
        if a.at==b.at then return a.order<b.order end
        return a.at>b.at
    end)
    return entries
end
local function conversationList(self)
    self:Title("Messages")
    local entries=recent()
    local n=math.min(20,#entries)
    local cap=6
    scroll=math.max(0,math.min(scroll,n-cap))
    local function move(step)
        local target=math.max(0,math.min(scroll-step,n-cap))
        if target~=scroll then scroll=target self:Refresh() end
    end
    self:Text(9,4,125,38,"Recent",24)
    if n>cap then
        self:Button(141,3,110,38,"Contacts",function() self:NewContactMessage() end,self.card,self.accent,16)
    end
    self:Button(261,3,107,38,"History",historySettings,self.card,self.accent,16)
    local now=clock()
    for i=1,math.min(n,cap) do
        local item=entries[i+scroll]
        local y=49+(i-1)*84
        local kind=item.kind
        local at=item.at~=0 and item.at or nil
        local sameDay=now and at and dateAt("%Y%j",now)==dateAt("%Y%j",at)
        local stamp=dateAt((sameDay or kind=="archive") and "%H:%M" or "%b %d",at)
        if kind=="partner" then portrait(item.ref,10,y+14,54)
        elseif kind=="direct" and self.social and self.social.Face then self.social.Face(item.title,10,y+14,54)
        else self:Icon(kind=="cheer" and "stats" or kind=="team" and "call" or "map",10,y+14,54) end
        line(78,y+3,203,25,item.title,17)
        line(278,y+4,76,24,stamp,14,self.dim,"RIGHT")
        line(78,y+29,274,18,item.caption,14,self.accent)
        line(78,y+48,274,25,item.text,15,self.dim)
        self:Text(351,y+23,23,35,">",18,self.dim,"CENTER")
        self:Box(77,y+80,288,2,self.dim,.2)
        browse(self:Button(2,y,372,82,"",function()
            if kind=="direct" then item.ref.open()
            else self:Thread(kind,item.ref) end
        end,false),move)
    end
    if n==0 then
        self:Text(16,180,344,115,"Start a conversation in Contacts or join a battleground to see team calls here.",18,self.dim,"CENTER")
    elseif n<=2 and not field and #battles==0 and entries[1].at==0 then
        self:Text(13,316,350,35,"Team conversations",18,nil,"CENTER")
        self:Text(21,356,334,79,self.db.inbox.save
            and "Each battleground gets a dated thread. Find your last 20 calls there after the match."
            or "Team calls appear here during a match. Saving is off in History.",16,self.dim,"CENTER")
    end
    if n>cap then
        if scroll>0 then self:Button(6,565,103,43,"Newer",function() move(cap) end) end
        self:Text(111,565,154,43,(scroll+1).." - "..(scroll+cap).." / "..n,15,self.dim,"CENTER")
        if scroll<n-cap then self:Button(267,565,103,43,"Older",function() move(-cap) end) end
    else
        self:Button(7,565,362,43,"New message in Contacts",function() self:NewContactMessage() end,self.card,self.accent,16)
    end
end

local function renderThread(self)
    local key=self.thread
    local archived=key=="archive"
    local isPartner=key=="partner"
    local ref=archived and selected or field
    local rows=archived and selected.rows or key=="team" and team or cheers
    local title=ref and P.mapNames[ref.code] or "Team"
    local hint=archived and dateAt("%b %d, %Y  /  %H:%M",ref.at).."   ·   Archived" or "Current field"
    if isPartner then
        title=senders[selectedId] or "Partner"
        hint="Private fiction"
        rows={}
        for _,row in ipairs(history) do
            if row.id==selectedId then rows[#rows+1]=row end
        end
    elseif key=="cheer" then
        title="Announcer"
        hint="Simulated cheers   /   Only you see these"
    end
    self:Title(title,index)
    local cap=isPartner and 2 or 4
    offset=math.min(offset,math.max(#rows-cap,0))
    self.teamStatus=self:Text(8,7,360,44,hint,15,self.dim,"CENTER")
    if #rows==0 then
        self:Text(18,165,340,100,isPartner and "A private text arrives after a completed battleground with a known score." or key=="cheer" and "Your next killing blow starts the thread." or "Team calls appear here during a battleground.",17,self.dim,"CENTER")
    end
    local function shift(n)
        local target=math.min(math.max(0,#rows-cap),math.max(0,offset+n))
        if offset~=target then offset=target self:Refresh() end
    end
    for i=1,math.min(cap,#rows) do
        local row=rows[math.max(0,#rows-cap-offset)+i]
        local y=56+(i-1)*(isPartner and 230 or 115)
        if isPartner then
            self:Box(2,y,372,220)
            portrait(row.id,13,y+11,43)
            self:Text(66,y+7,296,25,senders[row.id].."   /   "..tones[band(row.k)],16,self.accent)
            self:Text(66,y+31,296,24,dateAt("%b %d  %H:%M",row.ended).."   "..row.code.."   "..row.k.." K.O.",14,self.dim)
            scene(row,13,y+63,96)
            self:Text(120,y+55,238,154,phrase(row),15)
            browse(self:Button(2,y,372,220,"",function() photo,origin=row,"messages" self:Open("attachment") end,false),shift)
        else
            local x=row.mine and 40 or 2
            local text=row.line and P.cheers[row.line] or row.text
            local name=row.mine and "You" or names[row] or (row.line and "Announcer" or "Teammate")
            self:Box(x,y,332,107,row.mine and "175ca3" or self.card)
            line(x+12,y+3,198,25,name,14,row.mine and "d0ebff" or self.accent)
            line(x+207,y+3,113,25,dateAt(row.line and "%b %d  %H:%M" or "%H:%M",row.at),14,row.mine and "d0ebff" or self.dim,"RIGHT")
            self:Text(x+12,y+27,310,76,text,15,row.mine and "ffffff" or nil)
            browse(self:Button(x,y,332,107,"",function()
                -- Long calls can occupy more than a bubble.
                expanded={text=text,at=row.at,name=name}
                self:Refresh()
            end,false),shift)
        end
    end
    if #rows>cap then
        if offset<#rows-cap then self:Button(3,524,116,39,"Older",function() shift(cap) end) end
        self:Text(123,524,128,39,(#rows-offset).." / "..#rows,15,nil,"CENTER")
        if offset>0 then self:Button(256,524,116,39,"Newer",function() shift(-cap) end) end
    end
    if key=="team" then
        local e
        local epoch,screen,owner=self.teamGeneration,self.generation,field
        local function submit(text)
            if owner~=field or epoch~=self.teamGeneration or screen~=self.generation or not e:IsVisible() or
                self.app~="messages" or self.thread~="team" then return end
            local enabled,why=P:TeamTextAvailability()
            if not enabled then self:Toast(why or "Team chat unavailable.") return end
            local ok,reason=P:SendTeamText(text)
            if ok then self.draft=nil self:Sound("send") self:Team("You",text,true) offset=0 self:Refresh()
            else self:Toast(reason) end
        end
        e=self:Input(4,580,277,47,self.draft,150,submit,"Message team")
        self.teamEdit=e
        local changed=e:GetScript("OnTextChanged")
        e:SetScript("OnTextChanged",function(s,user)
            changed(s,user)
            if user then self.draft=s:GetText() end
        end)
        self.sendKey=self:Button(290,580,81,47,"Send",function() submit(e:GetText()) end)
        self.sendReady,self.sendWhy=nil,nil
        updateSend(self)
    elseif archived then
        self:Button(6,579,365,46,"Back to conversations",index,self.card,self.accent)
    else
        self:Button(6,579,365,46,"Private text settings",function() self:Open("partner") end)
    end
end
F:Register("messages",function(self)
    self.teamPending=nil
    if expanded then
        local function dismiss() expanded=nil self:Refresh() end
        self:Title(expanded.name,dismiss)
        self:Text(8,10,360,30,dateAt("%b %d, %Y  /  %H:%M",expanded.at),15,self.dim,"CENTER")
        self:Box(8,59,360,455)
        local body=self:Text(27,77,322,418,expanded.text,17)
        if body.SetNonSpaceWrap then body:SetNonSpaceWrap(true) end
        self:Button(8,532,360,48,"Done",dismiss)
    elseif not self.thread then conversationList(self)
    else renderThread(self) end
end)
