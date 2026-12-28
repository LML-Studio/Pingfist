-- Two private fiction channels. No incoming player text or roster name is persisted.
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
local function anchor(kind,n)
    if F.app=="messages" and F.thread==kind and offset>0 then offset=offset+n end
end
local function push(thread,row)
    if #thread>=60 then table.remove(thread,1) end
    thread[#thread+1]=row
end
function F:Team(sender,text,isMine)
    anchor("team",1)
    push(team,{sender=sender,text=text,mine=isMine,stamp=date("%H:%M")})
    self:Notify("team",sender,text,"messages",isMine)
    if self.app=="messages" and self.thread=="team" then
        if self.teamEdit and self.teamEdit:HasFocus() then self.teamPending=true
        else self:Refresh() end
    end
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
            push(cheers,{sender=name,text=text,stamp=date("%H:%M")})
            self:Notify("cheer","Simulated / "..name,text,"messages",i~=n)
        end
        if self.app=="messages" and self.thread=="cheer" then self:Refresh() end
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
    anchor("partner",1)
    if #history==20 then table.remove(history,1) end
    table.insert(history,row)
    self:Notify("partner",senders[id].." / Fiction",phrase(row),"messages")
    if self.app=="messages" and self.thread=="partner" then self:Refresh() end
end
function F:NewField(code)
    self.teamGeneration=(self.teamGeneration or 0)+1
    self.final,self.life=nil,0
    team,cheers,bag={},{},{}
    self.draft,self.teamPending=nil,nil
    for i=#self.notes,1,-1 do
        local k=self.notes[i].kind
        if k=="cheer" or k=="team" then table.remove(self.notes,i) end
    end
    if code and partner and partner.pending and self:Read(IsInInstance) and self:Read(C_PvP and C_PvP.GetActiveMatchState)~=5 then partner.pending=nil end
    self:ResetRoutes()
    if self.toast then self.toast:Hide() self.toast.arm=nil end
    if self.app=="messages" and self.thread~="partner" then offset=0 self:Refresh() end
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
    self.thread="team"
end)
local function clearAsk(self)
    self:Title("Delete partner history?",function() self:Open("partner") end)
    self:Text(18,114,340,82,"This permanently clears all fictional texts and attachments for this character.",18,nil,"CENTER")
    self:Button(18,235,340,50,"Delete partner texts",function()
        history={} partner.history=history photo=nil albumPage=1
        for i=#self.notes,1,-1 do if self.notes[i].kind=="partner" then table.remove(self.notes,i) end end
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
    self:Button(9,480,358,50,"View thread   ("..#history.."/20)",function() offset=0 self.thread="partner" self:Open("messages") end)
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
    self:Title(photo and senders[photo.id] or "Photo",function() self:Open(origin) end)
    if photo then
        scene(photo,0,17,376)
        local image=self:Button(0,17,376,564,"",self.back,false)
        self:Swipe(image,function(dx,dy)
            if dy < -54 and -dy>math.abs(dx) then self:Back() return end
            if math.abs(dx)<55 or math.abs(dy)>=math.abs(dx) then return end
            for i,item in ipairs(history) do
                if item==photo then
                    local nextItem=history[i+(dx<0 and 1 or -1)]
                    if nextItem then photo=nextItem self:Refresh() else self:Toast(dx<0 and "Latest photo" or "Oldest photo") end
                    break
                end
            end
        end)
        self:Text(6,589,364,34,date("%b %d  /  %H:%M",photo.ended),15,self.dim,"CENTER")
    end
end)
function F:Thread(k)
    offset=0
    self.thread=k=="partner" and "partner" or k=="cheer" and "cheer" or "team"
    self:Open("messages")
end
local function selectThread(k)
    offset=0
    F.thread=k
    F:Refresh()
end
local function updateSend(self)
    if self.app~="messages" or self.thread~="team" or self.mode~="awake" or not self.active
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
F:Register("messages",function(self)
    self.teamPending=nil
    self:Title("Messages")
    local key=self.thread
    local rows=key=="team" and team or key=="cheer" and cheers or history
    for i,k in ipairs({"team","cheer","partner"}) do
        self:Button(3+(i-1)*125,5,120,38,({"Team","K.O. texts","Partner"})[i],function() selectThread(k) end,
            k==key and "2066ae" or nil,k==key and "ffffff" or nil)
    end
    local isPartner=key=="partner"
    local cap=isPartner and 2 or 4
    offset=math.min(offset,math.max(#rows-cap,0))
    self.teamStatus=self:Text(5,45,365,28,key=="team" and "Battleground calls  /  Current field" or isPartner and "Private fiction  /  Last 20 results" or "Simulated  /  Private cheers",14,self.dim,"CENTER")
    if #rows==0 then
        self:Text(18,165,340,100,isPartner and "A private text arrives after a completed battleground with a known score." or key=="cheer" and "Your next killing blow starts the thread." or "Team calls appear here during a battleground.",17,self.dim,"CENTER")
    end
    local function shift(n)
        offset=math.min(math.max(0,#rows-cap),math.max(0,offset+n))
        self:Refresh()
    end
    local function browse(btn)
        btn:EnableMouseWheel(true)
        btn:SetScript("OnMouseWheel",function(_,n) shift(n>0 and 1 or -1) end)
        self:Swipe(btn,function(_,dy) if math.abs(dy)>30 then shift(dy<0 and 1 or -1) end end)
    end
    for i=1,math.min(cap,#rows) do
        local row=rows[math.max(0,#rows-cap-offset)+i]
        local y=78+(i-1)*(isPartner and 220 or 108)
        if isPartner then
            self:Box(2,y,372,210)
            portrait(row.id,13,y+11,43)
            self:Text(66,y+7,296,25,senders[row.id].."   /   "..tones[band(row.k)],16,self.accent)
            self:Text(66,y+31,296,24,date("%m/%d  %H:%M",row.ended).."   "..row.code.."   "..row.k.." K.O.",14,self.dim)
            scene(row,13,y+61,92)
            self:Text(114,y+55,246,148,phrase(row),15)
            browse(self:Button(2,y,372,210,"",function() photo,origin=row,"messages" self:Open("attachment") end,false))
        else
            local x=row.mine and 40 or 2
            self:Box(x,y,332,102,row.mine and "175ca3" or self.card)
            self:Text(x+12,y+3,303,25,row.sender.."    "..row.stamp,14,row.mine and "d0ebff" or self.accent)
            self:Text(x+12,y+26,310,74,row.text,15,row.mine and "ffffff" or nil)
            browse(self:Button(x,y,332,102,"",function() self:Toast(row.text) end,false))
        end
    end
    if #rows>cap then
        self:Button(3,524,116,39,"Older",function() shift(cap) end)
        self:Text(123,524,128,39,(#rows-offset).." / "..#rows,15,nil,"CENTER")
        self:Button(256,524,116,39,"Newer",function() shift(-cap) end)
    end
    if key=="team" then
        local e
        local epoch,screen=self.teamGeneration,self.generation
        local function submit(text)
            if epoch~=self.teamGeneration or screen~=self.generation or not e:IsVisible() or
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
    else
        self:Button(6,579,365,46,"Private text settings",function() self:Open("partner") end)
    end
end)
