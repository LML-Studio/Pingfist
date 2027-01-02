-- Dated team calls, direct chats and local conversations.
local _,P=...
local F=P.Phone
local races={"Human","Dwarf","Night Elf","Gnome","Orc","Undead","Tauren","Troll"}
local raceIndex={Human=1,Dwarf=2,NightElf=3,Gnome=4,Orc=5,Scourge=6,Undead=6,Tauren=7,Troll=8}
local senders={"Alden","Mira","Bram","Hildi","Thalen","Selene","Dex","Tilly","Drog","Kora","Silas","Vera","Hanu","Muna","Zalo","Zina"}
local team,cheers,bag={},{},{}
local photo,history,partner
local fanArchive={}
local albumPage,origin=1,"messages"
local function integer(v,lo,hi)
    return type(v)=="number" and v>=lo and v<=hi and math.floor(v)==v
end
local function band(k) return k==0 and 1 or k<5 and 2 or k<=10 and 3 or 4 end
local function album(k) return k==0 and 0 or k<5 and 3 or k<10 and 6 or 9 end
local function who()
    local r,g=partner.race,partner.gender
    if not r then
        local _,race=F:Read(UnitRace,"player")
        r=raceIndex[race]
    end
    if not g then
        local gender=F:Read(UnitSex,"player")
        g=gender==2 and 2 or gender==3 and 1
    end
    return r and g and (r-1)*2+g
end
local C,H=F.letters,F.heart
local turns,drafts,typing,suggestions,drawer,focusRow,view={},{}
local function resetTalk() turns,drafts,typing,suggestions,drawer,focusRow,view={},{},nil,nil,nil,nil,nil end
local art=P.media.."Letters\\"
local function palette()
    if F.db.theme=="Light" then return "0863c6","e1e9f3","ab235c","e9d7e6" end
    return "1464c9","263852","ff9ec2","52304c"
end
-- Optional masks belong to pooled phone textures only. F:Image removes an
-- attached mask before reassigning that slot to another app.
local function attachMask(t,file)
    local m=t.letterShape
    if not m then
        m=F.body:CreateMaskTexture()
        t.letterShape=m
    end
    if m:SetTexture(file)==false then return end
    m:ClearAllPoints()
    m:SetAllPoints(t)
    t:AddMaskTexture(m)
    t.letterMask=m
end
local function mask(t,file)
    if F.body.CreateMaskTexture and t.AddMaskTexture and t.RemoveMaskTexture then
        -- Older clients may expose this API without supporting file masks.
        pcall(attachMask,t,file)
    end
end
local function portrait(id,x,y,size,large)
    local i=id-1
    local u,v=(i%4)/4,math.floor(i/4)/4
    local t=F:Image(x,y,size,size,P.media.."Album\\romance.blp")
    t:SetTexCoord(u+.006,u+.244,v+.006,v+.244)
    mask(t,large and F.path.."App.tga" or art.."Avatar.tga")
    return t
end
local function scene(row,x,y,w,h)
    local full=row.photo>=12 and w or w*1.5
    local t=F:Image(x,y,w,h or full,P.media.."Album\\"..senders[row.id]:lower()..("-%02d.blp"):format(row.photo))
    if h then
        -- The complete frame stays available in the full-screen viewer.
        local span=math.min(1,h/full)
        local top=(1-span)*.22
        t:SetTexCoord(0,1,top,top+span)
        mask(t,F.path.."App.tga")
    end
end
local function phrase(row)
    if row.key then return H.message(row) end
    if row.total then return H.reward(row) end
    if row.d==0 then return H.perfect(row) end
    if row.tip then return C.text(row,senders[row.id]) end
    local lines=row.voice and C.voices[row.voice].results or P.postcards
    return (lines[band(row.k)][row.line]:gsub("{score}",row.k..(row.k==1 and " K.O." or " K.O.s")))
end
-- Use the same rounded silhouettes for real whispers and the partner thread,
-- with a distinct tail direction for the player's own outgoing requests.
function F:ShapeBubble(b,mine,color)
    local sent,received=palette()
    b:SetTexture(art.."Bubble.tga")
    b:SetTexCoord(mine and 1 or 0,mine and 0 or 1,0,1)
    b:SetVertexColor(P.rgb(color or (mine and sent or received)))
end
function F:Bubble(x,y,w,h,mine,color)
    local b=self:Box(x,y,w,h)
    self:ShapeBubble(b,mine,color)
    return b
end
local function chip(x,y,w,h,caption,fn,bg,fg,size)
    local b=F:Button(x,y,w,h,caption,fn,bg,fg,size)
    b.face:SetTexture(art.."Pill.tga")
    b.shine:SetTexture(art.."Pill.tga")
    return b
end
local function paragraph(x,y,w,h,text,size,mine)
    local t=F:Text(x,y,w,h,text,size,mine and "ffffff" or F.fg,nil,true)
    if t.SetNonSpaceWrap then t:SetNonSpaceWrap(true) end
    return t
end
-- The roster contributes portrait types, never player names or GUIDs.
-- Supporters have their own names and no link to the whisper transport.
local fans={"Pip Finch","Nell Vale","Tarn Brass","Winnie Flint","Fenn Oak","Lua Bloom","Bolt Mox","Penny Zip",
    "Rok Iron","Rika Ash","Mort Gray","Vee Cinder","Horn Reed","Mika Dawn","Zim Echo","Nala Moon"}
local crowd,previousFan={},nil
local function sampleCrowd()
    local count=F:Read(GetNumGroupMembers,LE_PARTY_CATEGORY_INSTANCE)
    if not integer(count,1,40) then return end
    for i=1,count do
        local unit="raid"..i
        if not crowd[i] and F:Read(UnitIsUnit,"player",unit)==false and F:Read(UnitIsFriend,"player",unit)==true then
            local _,race=F:Read(UnitRace,unit)
            local sex=F:Read(UnitSex,unit)
            if raceIndex[race] and integer(sex,2,3) then crowd[i]=(raceIndex[race]-1)*2+sex-1 end
        end
    end
end
local function fanPool(excluded)
    local pool,seen={},{}
    for i=1,40 do
        local id=crowd[i]
        if id and id~=excluded and not seen[id] then
            seen[id]=true
            pool[#pool+1]=id
        end
    end
    if #pool==0 then for id=1,#fans do if id~=excluded then pool[#pool+1]=id end end end
    return pool
end
local function fan(pool)
    local i=math.random(#pool)
    if pool[i]==previousFan then i=i%#pool+1 end
    previousFan=pool[i]
    return previousFan
end
local function cheerText(row)
    return row.photo and H.reward(row) or C.cheer(row)
end
local function pickFrame(rows,first)
    local taken,last={},nil
    for i=#rows,1,-1 do
        local photo=rows[i].photo
        if photo and photo>=first and photo<first+5 then
            if taken[photo] then break end
            taken[photo],last=true,last or photo
        end
    end
    local options={}
    for i=first,first+4 do if not taken[i] then options[#options+1]=i end end
    if #options==0 then for i=first,first+4 do if i~=last then options[#options+1]=i end end end
    return options[math.random(#options)]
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
    if #rows>=20 then
        local old=table.remove(rows,1)
        F:RemoveNotes(function(n) return n.row==old end)
    end
    rows[#rows+1]=row
end
-- Only the last twenty arrivals take part in badge and preview handling.
-- Older fan messages belong to the sender, capped with those arrivals at 20.
local function fanRows(id)
    local rows={}
    for _,r in ipairs(fanArchive[id] or {}) do rows[#rows+1]=r end
    for _,r in ipairs(cheers) do if r.avatar==id then rows[#rows+1]=r end end
    return rows
end
local function trimFans(id)
    local older=fanArchive[id]
    if not older then return end
    local cap=20
    for _,r in ipairs(cheers) do if r.avatar==id then cap=cap-1 end end
    while #older>cap do table.remove(older,1) end
end
local function fanPost(row)
    local old=#cheers>=20 and cheers[1]
    if old then
        fanArchive[old.avatar]=fanArchive[old.avatar] or {}
        push(fanArchive[old.avatar],old)
    end
    push(cheers,row)
    trimFans(row.avatar)
end
local function cleanFan(row)
    if type(row)~="table" or not integer(row.at,1,4294967295) or not integer(row.line,1,#P.cheers) then return end
    local avatar=integer(row.avatar,1,16) and row.avatar or 1+(row.line-1)%16
    local entry={avatar=avatar,line=row.line,at=row.at,voice=integer(row.voice,1,2) and row.voice or nil}
    if row.avatar==avatar and row.id==avatar and integer(row.photo,12,16) and integer(row.total,5,9999) and row.total%5==0 then
        entry.id,entry.photo,entry.total=avatar,row.photo,row.total
    end
    return entry
end
-- The conversation index is limited to twenty. Do not let stale fan
-- threads evict a new team archive when changing companion portraits.
local function capArchive()
    while #battles>0 do
        local newest=battles[1].rows[#battles[1].rows]
        local at=newest and newest.at or battles[1].at
        local recent,slots={},20
        local function count(key,time)
            if not recent[key] and time and time>=at then recent[key]=true slots=slots-1 end
        end
        for _,r in ipairs(cheers) do count("fan"..r.avatar,r.at) end
        for id,rows in pairs(fanArchive) do if #rows>0 then count("fan"..id,rows[#rows].at) end end
        for id,rows in pairs(turns) do if #rows>0 then count(id,rows[#rows].ended) end end
        for _,r in ipairs(partner.milestones) do count(r.id,r.ended) end
        for _,r in ipairs(history) do count(r.id,r.ended) end
        for _,r in ipairs(partner.guide.rows) do count(r.id,r.ended) end
        if #battles<=math.max(1,slots) then break end
        table.remove(battles,1)
    end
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
        local row=cleanFan(lines[i])
        if row then push(cheers,row) end
    end
    fanArchive={}
    if type(old.fanArchive)=="table" then
        for id=1,16 do
            local entries=old.fanArchive[id]
            if type(entries)=="table" then
                fanArchive[id]={}
                for j=math.max(1,#entries-19),#entries do
                    local r=cleanFan(entries[j])
                    if r and r.avatar==id then push(fanArchive[id],r) end
                end
                trimFans(id)
            end
        end
    end
    capArchive()
    self.db.inbox={battles=battles,cheers=cheers,fanArchive=fanArchive,save=old.save~=false}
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
    field,team=nil,{}
    crowd,previousFan={},nil
    if code then sampleCrowd() end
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
-- A milestone can arrive while a reply is being typed. Preserve its draft
-- and caret through the same pooled-control refresh as a local chat answer.
local function refreshPartner(self)
    local edit=self.partnerEdit
    local focus=edit and edit:HasFocus()
    local cursor=focus and self:Read(edit.GetCursorPosition,edit)
    self:Refresh()
    local box=self.partnerEdit
    if focus and box and box:IsVisible() then
        local onFocus=box:GetScript("OnEditFocusGained")
        box:SetScript("OnEditFocusGained",nil)
        box:SetFocus()
        box:SetScript("OnEditFocusGained",onFocus)
        local value=self:Read(box.GetText,box)
        local tail=type(value)=="string" and #value or 0
        box:SetCursorPosition(integer(cursor,0,tail) and cursor or tail)
    end
end
local function refreshInbox(kind)
    if F.app~="messages" then return end
    if not F.thread then F:Refresh()
    elseif F.thread==kind then
        if kind=="partner" then refreshPartner(F)
        elseif kind=="team" and F.teamEdit and F.teamEdit:HasFocus() then F.teamPending=true
        else F:Refresh() end
    end
end
function F:Team(sender,text,isMine)
    if not safeBody(text) then return end
    if not isMine and self.TraceEvent then self:TraceEvent("received") end
    if not field and P.mapCode then beginField(P.mapCode) end
    local row={text=text,mine=isMine==true,at=clock()}
    names[row]=isMine and "You" or safeBody(sender) and sender or "Teammate"
    push(team,row)
    if row.at then remember() end
    if not row.mine then self:Notify("team",names[row],text,"messages",false,row) end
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
local function partnerItems(filter)
    local rows={}
    local function add(row)
        if not filter or row.id==filter then
            -- Stable insertion keeps arrival order on equal timestamps.
            -- Milestones precede a final score received in the same second.
            local i=#rows+1
            while i>1 and rows[i-1].ended>row.ended do rows[i]=rows[i-1] i=i-1 end
            rows[i]=row
        end
    end
    for _,row in ipairs(partner.milestones) do add(row) end
    for _,row in ipairs(history) do add(row) end
    for _,row in ipairs(partner.guide.rows) do add(row) end
    for _,row in ipairs(C.pickupRows or {}) do add(row) end
    if filter then
        for _,row in ipairs(turns[filter] or {}) do add(row) end
    else
        for _,rows in pairs(turns) do for _,row in ipairs(rows) do add(row) end end
    end
    if filter then while #rows>20 do table.remove(rows,1) end end
    return rows
end
local function notifyPartner(row,restore)
    local kind="partner"..row.id
    -- A separate guide and album share the same twenty places in a chat.
    if #history+#partner.milestones+#partner.guide.rows+#(C.pickupRows or {})+#(turns[row.id] or {})>20 then
        local visible={}
        for _,item in ipairs(partnerItems(row.id)) do visible[item]=true end
        F:RemoveNotes(function(n) return n.kind==kind and not visible[n.row] end)
        if not visible[row] then return end
    end
    local text=row.tip and C.preview(row) or phrase(row)
    return F:Notify(kind,senders[row.id],text,"messages",row.pickup~=nil,row,restore)
end
function F:Credit(n,cold,finalTotal)
    if not self.active or P.demo or not integer(n,1,500) then return end
    if not cold then self.life=(self.life or 0)+n end
    if self.db.cheers~=false then
        sampleCrowd()
        local identity=who()
        local voice=partner.enabled and C.voice(identity) or nil
        -- A selected partner owns the whole milestone, including its thread.
        -- Keep ordinary cheers and unconfigured or muted profiles with fans.
        local chosen=partner.enabled and (partner.race or partner.gender) and identity
        local pool=fanPool(identity)
        local stamp=clock()
        local delivered
        for i=1,n do
            self.collectNotes=i~=n
            local total=(finalTotal or P.matchKills or 0)-n+i
            local milestone=total>0 and total%5==0
            if milestone and chosen then
                if stamp then
                    local row={id=chosen,voice=voice,ended=stamp,total=total,photo=pickFrame(partner.milestones,12)}
                    push(partner.milestones,row)
                    notifyPartner(row)
                    delivered=true
                end
            else
                if #bag==0 then for j=1,#P.cheers do bag[j]=j end end
                local index=math.random(#bag)
                if #bag>1 and bag[index]==self.lastLine then index=index%#bag+1 end
                self.lastLine=table.remove(bag,index)
                local id=fan(pool)
                local row={line=self.lastLine,at=stamp,voice=voice,avatar=id}
                if milestone then row.id,row.total,row.photo=id,total,pickFrame(cheers,12) end
                fanPost(row)
                self:Notify("cheer",fans[id],cheerText(row),"messages",i~=n,row)
            end
        end
        capArchive()
        refreshInbox(delivered and self.thread=="partner" and selectedId==chosen and "partner" or "cheer")
    end
    self:UpdateHome()
end
local function eligible(row)
    return type(row)=="table" and P.mapNames[row.code] and integer(row.ended,1,4294967295)
        and integer(row.k,0,9999)
end
function F:FinalScore(row,verified,reread)
    if not self.active or not eligible(row) then return end
    self.final=row.k
    if not partner or not partner.enabled then return end
    local previous=partner.pending
    local same=previous and previous.code==row.code and previous.ended==row.ended
    -- Late scoreboard reads may correct a letter, never recreate one that
    -- the recipient has already dismissed by clearing or muting their chat.
    if reread and not same then return end
    local id=same and previous.id or who()
    if not id then return end
    partner.pending={code=row.code,ended=row.ended,k=row.k,id=id,voice=same and previous.voice or C.voice(id),
        flawless=verified==true and row.k>10 and row.d==0 or nil}
end
function F:Deliver()
    local row=partner and partner.pending
    if not row then return end
    local inside,kind=self:Read(IsInInstance)
    if inside~=false and not (inside==true and type(kind)=="string" and kind~="" and kind~="pvp") then return end
    partner.pending=nil
    if not self.active or not partner.enabled or not eligible(row) then return end
    local ledger=P.db.ledger and P.db.ledger.rows
    local saved=ledger and ledger[#ledger]
    if not saved or saved.code~=row.code or saved.ended~=row.ended or saved.k~=row.k then return end
    local id=row.id
    if not id then return end
    local start,tier=album(row.k),band(row.k)
    local used,unseen={},{}
    local previous
    for i=#history,1,-1 do
        local old=history[i]
        if old.code==row.code and old.ended==row.ended then return end
        if old.id==id and old.d~=0 and album(old.k)==start and not previous then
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
    row.photo=start+slot
    if row.flawless and row.k>10 and saved.d==0 then row.photo,row.d=pickFrame(history,17),0 end
    row.flawless=nil
    choices={}
    for k=1,20 do if not unseen[k] then table.insert(choices,k) end end
    row.line=#choices>0 and choices[math.random(#choices)] or history[1].line
    push(history,row)
    capArchive()
    notifyPartner(row)
    if not self.thread or selectedId==id then refreshInbox("partner") end
end
function F:NewField(code)
    if code then C.field() end
    self.teamGeneration=(self.teamGeneration or 0)+1
    self.final,self.life=nil,0
    local old=field
    beginField(code)
    bag={}
    self.draft,self.teamPending=nil,nil
    self:RemoveNotes(function(n) return n.kind=="cheer" or n.kind=="team" end)
    if not code and old then C.restore() end
    if code and partner and partner.pending and self:Read(IsInInstance)==true then
        local phase=self:Read(C_PvP and C_PvP.GetActiveMatchState)
        if phase==1 or phase==2 or phase==3 then partner.pending=nil end
    end
    self:ResetRoutes()
    if self.toast then self.toast:Hide() self.toast.arm=nil end
    if self.app=="messages" then
        if self.thread=="team" then
            view,expanded=nil,nil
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
    resetTalk()
    partner={enabled=old.enabled~=false,history=history,milestones={}}
    if integer(old.race,1,8) then partner.race=old.race end
    if integer(old.gender,1,2) then partner.gender=old.gender end
    -- Keep previous senders and the result archive independent of new choices.
    local milestones=type(old.milestones)=="table" and old.milestones or {}
    for i=math.max(1,#milestones-19),#milestones do
        local v=milestones[i]
        if type(v)=="table" and integer(v.id,1,16) and integer(v.voice,1,2) and integer(v.ended,1,4294967295)
            and integer(v.total,5,9999) and v.total%5==0 and integer(v.photo,12,16) then
            table.insert(partner.milestones,{id=v.id,voice=v.voice,ended=v.ended,total=v.total,photo=v.photo})
        end
    end
    local rows=type(old.history)=="table" and old.history or {}
    for i=math.max(1,#rows-19),#rows do
        local v=rows[i]
        if eligible(v) and integer(v.id,1,16) and integer(v.line,1,20) and v.k>10 and v.d==0
            and integer(v.photo,17,21) and integer(v.voice,1,2) then
            table.insert(history,{code=v.code,ended=v.ended,k=v.k,id=v.id,line=v.line,photo=v.photo,d=0,voice=v.voice})
        elseif eligible(v) and integer(v.id,1,16) and integer(v.line,1,20) and integer(v.photo,album(v.k),album(v.k)+2) then
            local k=v.photo-album(v.k)
            local mask=integer(v.mask,1,7) and math.floor(v.mask/2^k)%2==1 and v.mask or 2^k
            table.insert(history,{code=v.code,ended=v.ended,k=v.k,id=v.id,line=v.line,photo=v.photo,mask=mask,voice=integer(v.voice,1,2) and v.voice or nil})
        end
    end
    C.load(old,partner,who,notifyPartner)
    if partner.enabled and eligible(old.pending) then
        local r=old.pending
        local id=integer(r.id,1,16) and r.id or r.id==nil and who()
        if id then
            partner.pending={code=r.code,k=r.k,ended=r.ended,id=id,voice=integer(r.voice,1,2) and r.voice or C.voice(id),
                flawless=r.flawless==true and r.k>10 and r.id==id or nil}
        end
    end
    partner.turns={}
    for id=1,16 do
        local saved=type(old.turns)=="table" and old.turns[id]
        if type(saved)=="table" then
            local entries={}
            for j=math.max(1,#saved-19),#saved do
                local r=saved[j]
                if type(r)=="table" and integer(r.key,1,#H.lines) and integer(r.ended,1,4294967295)
                    and integer(r.voice,1,2) and (r.mine==true and r.photo==nil or r.mine==false and H.valid(r.key,r.photo)) then
                    entries[#entries+1]={key=r.key,id=id,mine=r.mine,photo=r.photo,voice=r.voice,ended=r.ended}
                end
            end
            turns[id],partner.turns[id]=entries,{}
            for _,entry in ipairs(entries) do table.insert(partner.turns[id],entry) end
        end
    end
    self.db.partner=partner
    loadInbox(self)
    beginField(P.mapCode)
    self.thread=nil
    self:RemoveNotes(function(n) return n.app=="messages" end,true)
    if not field then C.restore() end
end)
local function clearAsk(self)
    self:Title("Delete partner history?",function() self:Open("partner") end)
    self:Text(18,114,340,82,"This deletes all partner texts and photos for this character.",18,nil,"CENTER")
    self:Button(18,235,340,50,"Delete partner texts",function()
        history={} partner.history=history partner.pending=nil photo=nil albumPage=1
        resetTalk()
        partner.turns,partner.milestones={},{}
        C.clear()
        self:RemoveNotes(function(n) return forPartner(n.kind) end)
        self:Open("partner")
    end,"b92245","ffffff")
    self:Button(18,300,340,50,"Cancel",function() self:Open("partner") end)
end
F:Register("confirmClear",clearAsk)
local pendingId,fromSettings
local function pickPortrait(id,settings)
    pendingId,fromSettings=id or who() or 2,settings
    F:Open("partnerPicker")
end
F:Register("partnerPicker",function(self)
    local function leave()
        if fromSettings then self:Open("partner") else openThread() end
    end
    self:Title("Pick a portrait",leave)
    local focus=pendingId or who() or 2
    local blue,card,pink,tint=palette()
    self:Text(7,3,362,33,"Who’s on the other side?",22,nil,"CENTER")
    self:Text(7,37,362,40,"Pick your favorite. You can change your mind.",15,self.dim,"CENTER")
    for i=1,16 do
        local id=i
        local x,y=4+(id-1)%4*92,84+math.floor((id-1)/4)*99
        if id==focus then self:Box(x+1,y-3,88,98,tint) end
        portrait(id,x+13,y+1,64)
        self:Text(x,y+67,90,24,senders[id],15,id==focus and pink or self.fg,"CENTER")
        self:Button(x,y-2,90,96,"",function()
            pendingId=id
            self:Refresh()
        end,false)
    end
    local label=races[math.ceil(focus/2)].."   ·   "..(focus%2==1 and "Male" or "Female")
    self:Text(6,479,364,34,label,17,self.fg,"CENTER")
    chip(10,520,356,49,(partner.enabled and "Choose " or "Enable texts with ")..senders[focus],function()
        typing,suggestions=nil,nil
        C.choose(focus)
        capArchive()
        self:Thread("partner",focus)
    end,"b3215d","ffffff",18)
    chip(10,579,356,44,fromSettings and "Cancel" or "Back to message",leave,card,self.accent,16)
end)
F:Register("partner",function(self)
    self:Title("Partner",function() self:Open("settings") end)
    local id=who()
    local blue,card,pink,tint=palette()
    if id then portrait(id,15,6,78) end
    self:Text(108,7,256,33,id and senders[id] or "Pick a portrait",23)
    self:Text(108,43,256,39,"Your favorite distraction.",15,self.dim)
    chip(11,97,354,44,partner.enabled and "Choose a portrait" or "Pick a portrait and enable texts",
        function() pickPortrait(id,true) end,tint,pink,16)
    local function option(n,text,value,fn)
        local y=154+n*51
        self:Text(21,y,159,46,text,16)
        self:Text(175,y,177,46,value,16,self.accent,"RIGHT")
        self:Box(21,y+46,331,1,self.dim,.22)
        self:Button(9,y,358,47,"",function() fn() self:Refresh() end,false)
    end
    option(0,"Partner texts",partner.enabled and "On" or "Off",function()
        partner.enabled=not partner.enabled
        partner.pending=nil
        typing=nil
        C.stopTutorial()
    end)
    option(1,"Race",races[partner.race] or "Same as mine",function()
        partner.race=(partner.race or 0)+1
        if partner.race>8 then partner.race=nil end
        typing=nil
        C.stopTutorial()
    end)
    option(2,"Gender",({"Male","Female"})[partner.gender] or "Opposite",function()
        partner.gender=partner.gender==1 and 2 or not partner.gender and 1 or nil
        typing=nil
        C.stopTutorial()
    end)
    option(3,"Personality",({"Masculine","Feminine"})[partner.voice] or "Follow portrait",function()
        partner.voice=partner.voice==1 and 2 or not partner.voice and 1 or nil
    end)
    option(4,"Match & queue tips",partner.guide.tips and "On" or "Off",C.quiet)
    option(5,"K.O. cheers",self.db.cheers==false and "Off" or "On",function() self.db.cheers=self.db.cheers==false end)
    self:Text(13,463,350,40,"Personality changes only future texts and cheers.",14,self.dim,"CENTER")
    chip(10,512,356,49,"View thread",function() self:Thread("partner",id) end,blue,"ffffff")
    chip(10,571,356,48,"Clear partner history",function() self:Open("confirmClear") end,card,pink,16)
end)
local function albumRows()
    local result={}
    for _,r in ipairs(partnerItems()) do if r.photo then result[#result+1]=r end end
    while #result>20 do table.remove(result,1) end
    return result
end
F:Register("album",function(self)
    local history=albumRows()
    self:Title("Partner album",function() self:Open("photos") end)
    local pages=math.max(1,math.ceil(#history/12))
    albumPage=math.min(pages,albumPage)
    self:Text(10,10,356,42,#history==0 and "No partner photos yet" or "Private   /   Newest first",17,self.dim,"CENTER")
    for j=0,11 do
        local row=history[#history-j-12*(albumPage-1)]
        if not row then break end
        local x,y=9+(j%4)*91,61+math.floor(j/4)*159
        scene(row,x,y,84)
        self:Text(x,y+126,84,24,row.k and row.k.." K.O." or senders[row.id],14,self.dim,"CENTER")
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
    local history=origin=="messages" and (photo and photo.avatar and fanRows(selectedId) or partnerItems(selectedId)) or albumRows()
    self:Title(photo and (photo.avatar and fans[photo.avatar] or senders[photo.id]) or "Photo",function() if origin=="messages" then openThread() else self:Open(origin) end end)
    if photo then
        scene(photo,0,photo.photo>=12 and 111 or 17,376)
        local image=self:Button(0,17,376,564,"",self.back,false)
        self:Swipe(image,function(dx,dy)
            if dy < -54 and -dy>math.abs(dx) then self:Back() return end
            if math.abs(dx)<55 or math.abs(dy)>=math.abs(dx) then return end
            for i,item in ipairs(history) do
                if item==photo then
                    local step=dx<0 and 1 or -1
                    local j=i+step
                    while history[j] and (not history[j].photo or origin=="messages" and history[j].id~=selectedId) do j=j+step end
                    local nextItem=history[j]
                    if nextItem then photo=nextItem self:Refresh() else self:Toast(dx<0 and "Latest photo" or "Oldest photo") end
                    break
                end
            end
        end)
        self:Text(6,589,364,34,dateAt("%b %d  /  %H:%M",photo.ended or photo.at),15,self.dim,"CENTER")
    end
end)
function F:EnterMessages()
    if opening then return end
    focusRow,view,drawer=nil,nil,nil
    self.thread,selected,selectedId,expanded,scroll=nil,nil,nil,nil,0
end
function F:Thread(k,ref,target)
    local id=type(k)=="string" and tonumber(k:match("^partner(%d+)$"))
    if id then k="partner" ref=id end
    local archive,person
    if k=="archive" and ref then archive=ref
    elseif k=="partner" then
        person=ref or who() or history[#history] and history[#history].id
        -- A conversation can contain multiple cards from the same sender.
        -- Resolve the actual row, never just a sender or a timestamp.
        if target then
            local rows=partnerItems(person)
            local i=#rows
            while i>0 and rows[i]~=target do i=i-1 end
            if i==0 then return end
        end
    elseif k=="cheer" then
        person=target and target.avatar or ref or cheers[#cheers] and cheers[#cheers].avatar
        if not person then return self:Open("messages") end
    elseif k~="team" then return self:Open("messages") end
    self.thread,selected,selectedId,expanded=k,archive,person,nil
    focusRow,view,drawer=target,nil,nil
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
    P.FitPhone(self.teamStatus,enabled and "Battleground calls  /  Current field" or why or "Chat unavailable",15)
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

local function line(x,y,w,h,text,size,color,align)
    local label=F:Text(x,y,w,h,text,size,color,align,true)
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
    focusRow,view,drawer=nil,nil,nil
    F.thread,selected,selectedId=nil,nil,nil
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
    F:RemoveNotes(function(n) return n.kind==kind end)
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
        cheers,fanArchive={},{}
        F.db.inbox.cheers,F.db.inbox.fanArchive=cheers,fanArchive
        partner.milestones={}
        F:RemoveNotes(function(n) return n.kind=="cheer" or forPartner(n.kind) and n.row and n.row.total end)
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
    self:Text(14,368,348,36,"On this phone",21)
    self:Text(14,410,348,64,"Quick replies stay here. Custom partner texts clear when you sign out.",16,self.dim)
    self:Button(12,485,352,49,"Clear K.O. cheers",function() self:Open("eraseCheers") end)
    self:Button(12,546,352,49,"Partner and cheers settings",function() self:Open("partner") end)
end)
local function previewRow(kind,id,r)
    if not r then
        if kind=="team" then return "Write to your team or make a call." end
        return id and "A message after your next result." or "Get a cheer for each K.O."
    end
    if kind=="partner" then return phrase(r) end
    if kind=="cheer" then return cheerText(r) end
    return (r.mine and "You   " or "")..r.text
end
local function recent()
    local entries,found={},{}
    local function add(kind,title,caption,r,ref,at)
        local id=kind=="partner" and ref or nil
        local key=id and "partner"..id or kind=="direct" and "contacts" or kind
        entries[#entries+1]={kind=kind,title=title,caption=caption,ref=ref,at=at or 0,
            text=previewRow(kind,id,r),order=#entries+1,
            unread=F:Unread(key,kind=="direct" and ref.contains or kind=="cheer" and function(row) return row and row.avatar==ref end)}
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
    local partnerRows=partnerItems()
    for i=#partnerRows,1,-1 do
        local row=partnerRows[i]
        if not found[row.id] then
            found[row.id]=true
            add("partner",senders[row.id],"Sweetheart",row,row.id,row.ended)
        end
    end
    local id=partner.enabled and who()
    if id and not found[id] then add("partner",senders[id],"Sweetheart",nil,id) end
    local support={}
    for i=#cheers,1,-1 do
        local row=cheers[i]
        if not support[row.avatar] then
            support[row.avatar]=true
            add("cheer",fans[row.avatar],"Fan club",row,row.avatar,row.at)
        end
    end
    for id,entries in pairs(fanArchive) do
        local last=entries[#entries]
        if last and not support[id] then add("cheer",fans[id],"Fan club",last,id,last.at) end
    end
    if F.MessageContacts then
        local sources={wow="WoW",guild="Guild",bnet="Battle.net",match="Match"}
        for _,entry in ipairs(F:MessageContacts() or {}) do
            add("direct",entry.name,(sources[entry.source] or "Whisper").."   /   Session only",entry,entry,entry.at)
        end
    end
    table.sort(entries,function(a,b)
        if a.kind=="team" or b.kind=="team" then return a.kind=="team" and b.kind~="team" end
        if (a.unread>0)~=(b.unread>0) then return a.unread>0 end
        if a.at==b.at then return a.order<b.order end
        return a.at>b.at
    end)
    return entries
end
-- A single moving canvas keeps the header and composer stationary. The
-- pooled textures move with their parent, even while a drag is in progress.
function F:BeginMessages(y,height)
    local clip=self:MessageClip(0,y,376,height)
    local native=clip.SetClipsChildren and pcall(clip.SetClipsChildren,clip,true)
    self.messageParent=clip
    local bar=self:Box(372,0,3,30,self.dim,.55)
    local pad=self:MessageClip(0,0,376,height)
    self.messageParent=pad
    local api={position=0,height=height,max=0,items={},generation=self.generation}
    function api:move(value,gesture)
        if F.generation~=self.generation then return end
        local previous=self.position
        local pos=math.max(0,math.min(self.max,math.floor(value+.5)))
        self.position=pos
        P.at(pad,0,-pos,376,height+self.max)
        if self.max>0 then
            local h=math.max(22,height*height/(height+self.max))
            P.at(bar,372,pos*(height-h)/self.max,3,h)
        end
        bar:SetShown(self.max>0)
        if not native then
            -- Older clients without frame clipping use whole controls only.
            for _,obj in ipairs(self.items) do
                obj:SetShown(obj.messageY>=pos and obj.messageY+obj.messageH<=pos+height and not obj.messageHidden)
            end
        end
        if self.moved then self.moved(self,pos,gesture) end
        return pos~=previous
    end
    function api:anchor(obj,x,top,w,h)
        P.at(obj,x,top,w,h)
        obj.messageY,obj.messageH=top,h
        return obj
    end
    function api:touch(b,top,h)
        local start
        b.messageY,b.messageH=top,h
        b.messageReveal=function()
            local a,z=b.messageY,b.messageY+b.messageH
            if a<self.position then self:move(a,true)
            elseif z>self.position+height then self:move(z-height,true) end
        end
        b.phoneDown=function() start=self.position end
        b.phoneMove=function(_,dx,dy)
            if start and math.abs(dy)>8 and math.abs(dy)>math.abs(dx) then self:move(start+dy,true) end
        end
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",function(_,n)
            if self:move(self.position-n*72,true) then F:Sound("tap") end
        end)
        F:Swipe(b,function(dx,dy)
            if math.abs(dy)>math.abs(dx) then self:move((start or self.position)+dy,true) end
            start=nil
        end)
        return b
    end
    function api:finish(total,position,moved)
        F.messageParent=nil
        self.max=math.max(0,total-height)
        self.moved=moved
        if not native and #self.items==0 then
            for _,pool in pairs(F.pool) do
                for i=1,pool.used do
                    local obj=pool[i]
                    if obj:GetParent()==pad then
                        obj.messageY=obj.messageY or -(obj.point and obj.point[5] or select(5,obj:GetPoint(1)))
                        obj.messageH=obj.messageH or obj:GetHeight()
                        table.insert(self.items,obj)
                    end
                end
            end
        end
        self:move(position or self.max)
        F.messageScroll=self
    end
    return api
end
local function conversationList(self)
    self:Title("Messages")
    local entries=recent()
    local n=math.min(20,#entries)
    local now=clock()
    local pane=self:BeginMessages(49,509)
    for i=1,n do
        local item=entries[i]
        local y=(i-1)*84
        local kind=item.kind
        local at=item.at~=0 and item.at or nil
        local sameDay=now and at and dateAt("%Y%j",now)==dateAt("%Y%j",at)
        local stamp=dateAt((sameDay or kind=="archive") and "%H:%M" or "%b %d",at)
        if kind=="partner" or kind=="cheer" then portrait(item.ref,10,y+14,54)
        elseif kind=="direct" and self.social and self.social.Face then self.social.Face(item.title,10,y+14,54)
        else self:Icon(kind=="cheer" and "stats" or kind=="team" and "call" or "map",10,y+14,54) end
        line(78,y+3,item.unread>0 and 158 or 196,25,item.title,17)
        if item.unread>0 then
            self:Box(240,y+3,34,25,"bd1646"):SetTexture(art.."Pill.tga")
            self:Text(240,y+3,34,25,tostring(item.unread),15,"ffffff","CENTER")
        end
        line(278,y+4,76,24,stamp,14,self.dim,"RIGHT")
        line(78,y+29,274,18,item.caption,14,self.accent)
        line(78,y+48,274,25,item.text,15,self.dim)
        local arrow=self:Icon("Chevron",353,y+31,18)
        arrow:SetTexCoord(1,0,0,1)
        arrow:SetVertexColor(P.rgb(self.dim))
        self:Box(77,y+80,288,2,self.dim,.2)
        pane:touch(self:Button(2,y,372,82,"",function()
            if kind=="direct" then return item.ref.open() end
            if kind=="partner" and item.unread>0 then
                local key="partner"..item.ref
                for j=#self.notes,1,-1 do
                    if self.notes[j].kind==key then return self:Follow(self.notes[j]) end
                end
            end
            self:Thread(kind,item.ref)
        end,false),y,82)
    end
    pane:finish(n*84,scroll,function(_,pos) scroll=pos end)
    self:Text(9,4,125,38,"Recent",24)
    self:Button(141,3,110,38,"Contacts",function() self:NewContactMessage() end,self.card,self.accent,16)
    self:Button(261,3,107,38,"History",historySettings,self.card,self.accent,16)
    if n==0 then
        self:Text(16,180,344,115,"Start a conversation in Contacts or join a battleground to see team calls here.",18,self.dim,"CENTER")
    elseif n<=2 and not field and #battles==0 and entries[1].at==0 then
        self:Text(13,316,350,35,"Team conversations",18,nil,"CENTER")
        self:Text(21,356,334,79,self.db.inbox.save
            and "Each battleground gets a dated thread. Find your last 20 calls there after the match."
            or "Team calls appear here during a match. Saving is off in History.",16,self.dim,"CENTER")
    end
    chip(7,571,362,46,"New message in Contacts",function() self:NewContactMessage() end,self.card,self.accent,16)
end

F:Register("senderPhoto",function(self)
    local id=self.senderPhoto
    self:Title(senders[id] or "Photo",openThread)
    if id then
        portrait(id,0,112,376,true)
        self:Button(0,112,376,376,"",openThread,false)
        self:Text(11,513,354,38,senders[id],17,self.dim,"CENTER")
    end
end)
-- A partner exchange never invokes the chat or addon-message transports.
-- Custom text is session-only, including the response that would reveal it.
local function appendTurn(row,persist)
    local id=row.id
    turns[id]=turns[id] or {}
    push(turns[id],row)
    if persist then
        local saved={}
        for _,item in ipairs(turns[id]) do if not item.ephemeral then saved[#saved+1]=item end end
        partner.turns[id]=saved
    else row.ephemeral=true end
    capArchive()
end
local function available(id)
    return partner and partner.enabled and id and who()==id and partner.guide.state~="waiting"
end
local function sendLove(id,key,text)
    if F.mode~="awake" or not F.active or F.app~="messages" or F.thread~="partner"
        or not available(id) or selectedId~=id then return end
    if typing then F:Toast(senders[id].." is typing…") return end
    if not key then
        if not safeBody(text) or not text:find("%S") then return F:Toast("Write a short message or tap +") end
        key=H.match(text)
    end
    local stamp=clock()
    if not stamp then return F:Toast("Try again in a moment.") end
    local v=C.voice(id)
    local row={id=id,mine=true,ended=stamp,key=key,voice=v,text=text}
    appendTurn(row,text==nil)
    local last
    for i=#turns[id],1,-1 do if turns[id][i].photo then last=turns[id][i].photo break end end
    typing={at=GetTime()+1.2,id=id,key=key,stamp=stamp,voice=v,save=text==nil,photo=H.scene(key,last)}
    drafts[id],suggestions,drawer,view=nil,nil,nil,nil
    F:Sound("send")
    F:Refresh()
end
F:Tick(function(self,now)
    if not typing or now<typing.at then return end
    local t=typing
    typing=nil
    if not self.active or not available(t.id) then return end
    local row={id=t.id,mine=false,ended=clock() or t.stamp,key=t.key,voice=t.voice,photo=t.photo}
    appendTurn(row,t.save)
    local reading=self.app=="messages" and self.thread=="partner" and selectedId==t.id
        and self.mode=="awake" and not expanded and not drawer and (not view or view.bottom)
    if reading then
        -- A foreground answer updates the home preview without a second toast.
        self:Notify("partner"..t.id,senders[t.id],phrase(row),"messages",true,row,true)
        self:Sound("recv")
    else notifyPartner(row) end
    if not self.thread or selectedId==t.id then refreshInbox("partner") end
end)
local function shuffled(id)
    if suggestions and suggestions.id==id then return suggestions end
    local recent={}
    for _,row in ipairs(turns[id] or {}) do recent[row.key]=true end
    local deck={}
    for index=1,#H.lines do if not recent[index] then deck[#deck+1]=index end end
    suggestions={id=id}
    for i=1,2 do
        local at=math.random(#deck)
        for _=1,#deck do
            if #H.lines[deck[at]][1]<=20 then break end
            at=at%#deck+1
        end
        suggestions[i]=table.remove(deck,at)
    end
    return suggestions
end
local function loveComposer(id)
    local blue,card,pink,tint=palette()
    local generation=F.generation
    local function redraw(topic)
        drawer=topic
        F:Refresh()
    end
    if drawer=="keys" then
        -- The optional thumb keyboard mirrors the physical editor. Only
        -- Send or the native Enter handler can submit the finished text.
        local shift=false
        local keys={}
        local function append(ch)
            if generation~=F.generation then return end
            local box=F.partnerEdit
            if not box or not box:IsVisible() then return end
            local value=F:Read(box.GetText,box)
            if type(value)~="string" then return end
            if ch=="Del" then value=value:gsub("[^\128-\191][\128-\191]*$","")
            elseif #value<150 then value=value..(shift and ch:upper() or ch) end
            box:SetText(value)
            box:SetCursorPosition(#value)
            drafts[id]=F:Read(box.GetText,box)
        end
        local function key(x,y,w,caption,value)
            local b=F:Button(x,y,w,42,caption,function() append(value) end,card,F.fg,18)
            return b
        end
        for i,row in ipairs({"qwertyuiop","asdfghjkl","zxcvbnm"}) do
            for j=1,#row do
                local ch=row:sub(j,j)
                keys[ch]=key(5+(10-#row)*18.5+(j-1)*37,375+(i-1)*49,33,ch,ch)
            end
        end
        F:Button(5,473,51,42,"Shift",function()
            shift=not shift
            for ch,b in pairs(keys) do b.caption:SetText(shift and ch:upper() or ch) end
        end,card,F.accent,15)
        key(319,473,51,"Del","Del")
        key(5,522,36,"'","'")
        key(46,522,36,"!","!")
        key(87,522,149,"Space"," ")
        key(241,522,36,".",".")
        key(282,522,36,"?","?")
        F:Button(323,522,47,42,"OK",function() redraw(nil) end,tint,pink,15)
    elseif drawer then
        local first=(drawer-1)*9
        chip(9,263,66,34,"Prev",function() redraw((drawer-2)%#H.themes+1) end,card,F.accent,14)
        F:Text(79,263,218,34,H.themes[drawer].."  "..drawer.."/"..#H.themes,17,pink,"CENTER")
        chip(301,263,66,34,"Next",function() redraw(drawer%#H.themes+1) end,card,F.accent,14)
        for i=1,9 do
            local key=first+i
            local b=chip(10,302+(i-1)*30,356,28,H.lines[key][1],function()
                if generation==F.generation then sendLove(id,key) end
            end,card,F.fg,15)
            F:Swipe(b,function(dx,dy)
                if math.abs(dx)>34 and math.abs(dx)>math.abs(dy) then redraw((drawer-1+(dx<0 and 1 or -1))%#H.themes+1) end
            end)
        end
    elseif typing and typing.id==id then
        F:Text(15,533,346,31,senders[id].." is typing…",15,pink)
    else
        local options=shuffled(id)
        for i=1,2 do
            local key=options[i]
            chip(6+(i-1)*160,519,155,48,H.lines[key][1],function()
                if generation==F.generation then sendLove(id,key) end
            end,tint,pink,14)
        end
        chip(326,519,44,48,"Aa",function() redraw("keys") end,card,F.accent,16)
    end
    local e
    local function submit(text)
        if generation==F.generation and e:IsVisible() then sendLove(id,nil,text) end
    end
    local more=chip(7,579,43,43,drawer and "×" or "+",function() redraw(not drawer and 1 or nil) end,card,F.accent,25)
    more.face:SetTexture(art.."Avatar.tga")
    e=F:Input(56,578,228,45,drafts[id],150,submit,"Message "..senders[id])
    F.partnerEdit=e
    e.fill:SetTexture(art.."Pill.tga")
    local changed=e:GetScript("OnTextChanged")
    e:SetScript("OnTextChanged",function(s,user)
        changed(s,user)
        if user and generation==F.generation then drafts[id]=F:Read(s.GetText,s) end
    end)
    chip(290,578,80,45,"Send",function() submit(F:Read(e.GetText,e)) end,blue,"ffffff")
end

local function rowLabel(text,mine)
    local label=paragraph(0,0,249,280,text,16,mine)
    local raw=F:Read(label.GetUnboundedStringWidth,label) or #text*9
    local width=math.min(300,math.max(90,math.ceil(raw)+49))
    local actual=F:Read(label.GetStringHeight,label)
    local h=actual and actual>0 and math.ceil(actual)+20 or math.ceil(raw/(width-45))*21+21
    return label,width,math.max(42,math.min(358,h))
end
local function addRow(pane,row,key,y,previous)
    local mine=row.mine
    local isPartner=key=="partner"
    local body=isPartner and phrase(row) or key=="cheer" and cheerText(row) or row.text
    local name=mine and "You" or isPartner and senders[row.id] or row.avatar and fans[row.avatar] or names[row] or "Teammate"
    local stamp=row.ended or row.at
    local blue,card,pink,tint=palette()
    local function hit(x,top,w,h,fn)
        return pane:touch(F:Button(x,top,w,h,"",fn,false),top,h)
    end
    local dateText=dateAt(isPartner and "%b %d   %H:%M" or "%H:%M",stamp)
    if row.k then dateText=dateText.."   ·   "..row.code.."   ·   "..row.k.." K.O." end
    if isPartner or row.avatar then
        local last=previous and (previous.ended or previous.at)
        if not last or not stamp or stamp-last>=120 or row.k or row.tip or row.total then
            F:Text(9,y,358,22,dateText,13,F.dim,"CENTER")
            y=y+25
        end
    else
        line(15,y,260,22,name,14,F.accent)
        F:Text(278,y,78,22,dateText,13,F.dim,"RIGHT")
        y=y+25
    end
    local preview=row.tip=="hello" or row.tip=="welcome"
    if row.photo or preview then
        local w=preview and 215 or 193
        local h=preview and 215 or row.photo>=12 and 193 or 216
        if preview then portrait(row.id,47,y,w,true) else scene(row,47,y,w,h) end
        local b=hit(47,y,w,h,function()
            if preview then F.senderPhoto=row.id F:Open("senderPhoto")
            else photo,origin=row,"messages" F:Open("attachment") end
        end)
        b.messagePhoto=true
        y=y+h+6
    end
    local label,width,h=rowLabel(body,mine)
    local x=mine and 370-width or 40
    F:Bubble(x,y,width,h,mine)
    pane:anchor(label,x+(mine and 15 or 23),y+4,width-40,h-8)
    -- A client with no native clipping must hide a whole speech bubble,
    -- including the inset text and its portrait at the edge of the view.
    label.messageY,label.messageH=y,h
    if not mine then
        if isPartner or row.avatar then
            local face=portrait(row.id or row.avatar,4,y+h-34,33)
            face.messageY,face.messageH=y,h
        elseif F.social and F.social.Face and names[row] then F.social.Face(name,4,y+h-34,33)
        else F:Icon("call",4,y+h-34,33) end
    end
    hit(x,y,width,h,function()
        expanded={text=body,at=stamp,name=name}
        F:Refresh()
    end)
    y=y+h+5
    if row.tip=="match" or row.tip=="queue" then
        local match=row.tip=="match"
        local app=match and "match" or "stats"
        F:Icon(app,48,y,41)
        pane:touch(chip(96,y,242,41,match and "Explore Match" or "See PvP Stats",
            function() F:Open(app) end,match and tint or card,match and pink or F.accent,16),y,41)
        y=y+44
    end
    return y+6
end
local function threadCanvas(rows,key,height)
    local localChat=key=="partner"
    if localChat then height=height-19 end
    local pane=F:BeginMessages(localChat and 82 or 63,height)
    local positions={}
    local y=2
    local anchor
    for i,row in ipairs(rows) do
        local start=y
        y=addRow(pane,row,key,y,rows[i-1])
        positions[row]={top=start,last=y}
        if row==focusRow then anchor=y-height end
    end
    if #rows==0 then
        local tip=key=="partner" and (partner.enabled and "Say hello. The first text is always the hardest."
            or "Partner texts are off. Turn them back on in Settings.") or "Your team calls will appear here."
        F:Text(24,85,328,82,tip,17,F.dim,"CENTER")
    end
    -- The clicked notification gets priority over adjacent unread cards.
    local target=focusRow
    focusRow=nil
    local pos=anchor or view and not view.bottom and view.position or nil
    pane:finish(y,pos,function(api,p,gesture)
        view={position=p,bottom=p>=api.max}
        local function seen(row)
            local bound=positions[row]
            if not bound then return false end
            if key=="partner" and target and not gesture then return row==target end
            if key=="team" and view.bottom then return true end
            return bound.last-10<=p+height and bound.last-10>=p
        end
        if gesture then target=nil end
        F:MarkRead(function(n) return seen(n.row) end)
    end)
end
local function renderThread(self)
    local key=self.thread
    local archived=key=="archive"
    local isPartner=key=="partner"
    local ref=archived and selected or field
    local rows=archived and selected.rows or key=="team" and team or {}
    local title=ref and P.mapNames[ref.code] or "Team"
    local hint=archived and dateAt("%b %d, %Y  /  %H:%M",ref.at).."   ·   Archived" or "Current field"
    if isPartner then
        title=senders[selectedId] or "Partner"
        rows=partnerItems(selectedId)
    elseif key=="cheer" then
        title=fans[selectedId]
        rows=fanRows(selectedId)
    end
    self:Title(title,function()
        if drawer then drawer=nil self:Refresh() else index() end
    end,isPartner or key=="cheer")
    local intro=isPartner and partner.enabled and partner.guide.state=="waiting"
    local active=isPartner and available(selectedId)
    local height=intro and 441 or active and (drawer=="keys" and 304 or drawer and 195 or 452) or 505
    threadCanvas(rows,key,height)
    local blue,card,pink,tint=palette()
    if (isPartner or key=="cheer") and selectedId then
        portrait(selectedId,161,3,52)
        if isPartner then
            chip(265,9,101,36,"Settings",function() self:Open("partner") end,card,self.accent,15)
            if not intro then chip(10,9,105,36,"Portrait",function() pickPortrait(selectedId,false) end,tint,pink,15) end
        else
            self:Text(236,12,127,34,"Fan club",15,self.dim,"CENTER")
        end
    else
        self.teamStatus=self:Text(8,7,360,44,hint,15,self.dim,"CENTER")
    end
    if isPartner then
        self:Text(13,55,350,22,"Just us   ·   On this phone",14,self.dim,"CENTER")
    end
    self:Box(6,isPartner and 79 or 60,364,1,self.dim,.25)
    if key=="team" then
        local e
        local epoch,screen,owner=self.teamGeneration,self.generation,field
        local function submit(text)
            if owner~=field or epoch~=self.teamGeneration or screen~=self.generation or not e:IsVisible() or
                self.app~="messages" or self.thread~="team" then return end
            local enabled,why=P:TeamTextAvailability()
            if not enabled then self:Toast(why or "Team chat unavailable.") return end
            local ok,reason=P:SendTeamText(text)
            if ok then self.draft=nil self:Sound("send") self:Team("You",text,true) view=nil self:Refresh()
            else self:Toast(reason) end
        end
        e=self:Input(4,580,277,47,self.draft,150,submit,"Message team")
        self.teamEdit=e
        local changed=e:GetScript("OnTextChanged")
        e:SetScript("OnTextChanged",function(s,user)
            changed(s,user)
            if user then self.draft=s:GetText() end
        end)
        e.fill:SetTexture(art.."Pill.tga")
        self.sendKey=chip(290,580,81,47,"Send",function() submit(e:GetText()) end,blue,"ffffff")
        self.sendReady,self.sendWhy=nil,nil
        updateSend(self)
    elseif intro then
        chip(13,514,350,49,"Pick a portrait",function() pickPortrait(selectedId,false) end,"b3215d","ffffff",17)
        chip(13,571,350,44,"Skip partner texts",function()
            partner.enabled=false
            partner.pending=nil
            C.clear()
            index()
        end,card,self.accent,16)
    elseif active then loveComposer(selectedId)
    elseif archived then
        chip(6,579,365,46,"Back to conversations",index,card,self.accent)
    elseif key=="cheer" then
        chip(6,579,365,46,"Back to conversations",index,card,self.accent)
    else
        chip(6,579,365,46,"Partner settings",function() self:Open("partner") end,card,self.accent)
    end
end
F:Register("messages",function(self)
    self.teamPending,self.partnerEdit=nil,nil
    if expanded then
        local function dismiss() expanded=nil self:Refresh() end
        self:Title(expanded.name,dismiss,true)
        self:Text(8,10,360,30,dateAt("%b %d, %Y  /  %H:%M",expanded.at),15,self.dim,"CENTER")
        self:Box(8,59,360,455)
        local body=self:Text(27,77,322,418,expanded.text,17,nil,nil,true)
        if body.SetNonSpaceWrap then body:SetNonSpaceWrap(true) end
        self:Button(8,532,360,48,"Done",dismiss)
    elseif not self.thread then conversationList(self)
    else renderThread(self) end
end)
