-- BonkBay. Explicit group or market query. Market stalls introduce themselves
-- on the same channel first. All rows and decisions travel by add-on whisper.
local _,P=...
local C,F=P.Craft,P.Phone
local S=F.social -- reuse the phone's Camelot surname, realm and ignore rules
local W={active=false,sharing=false,searching=false,market=false,joining=false}
C.Wire=W

local prefix="iPeelBonk1"
local marketName="iPeelBonkBay"
local owned,joinEnd,marketEnd,nextJoin=false,0,0,0
local pins,joinContext={},nil
local maxRows,maxOffers,maxOrders=160,800,16
local group,frame,query
local offers,books,quotes,queue,orders={},{},{},{},{}
-- A name may be cold in the local cache. Retry only the local lookup,
-- never send a second query. Unresolved IDs cannot become requestable.
local waiting,admitted={},0
local function clearNames()
    waiting,admitted,W.partial,W.unresolved,W.truncated={},0,false,false,false
    pins={}
end
local nextFind,nextRequest,nextReply,nextPage,nextCheck=0,0,0,0,0
local shareEnd,findEnd,sequence=0,0,0

local function changed(reason)
    if C.Changed then C.Changed(reason) end
end
local function number(v,lo,hi)
    return S.safe(v) and type(v)=="number" and v>=lo and v<=hi and v%1==0
end
local function stamp()
    local t=S.read(GetServerTime)
    if number(t,1000000000,9999999999) then return t end
end
local function token()
    local t=stamp()
    if not t then return end
    sequence=(sequence+1)%1000000
    return t..string.format("%06d",(math.floor(GetTime()*1000)+sequence)%1000000)
end
local function fresh(id,seconds)
    local t=stamp()
    return t and #id==16 and id:match("^%d+$") and math.abs(t-tonumber(id:sub(1,10)))<=seconds
end

-- The channel index is local to this client. Check it again before each
-- use. A zero means absent, nil means unreadable or conflicting evidence.
local function channel()
    local id,name=S.read(GetChannelName,marketName)
    if not number(id,0,1000) then return end
    if name~=nil and name~="" and (type(name)~="string" or name:lower()~=marketName:lower()) then return end
    return id
end
local function marketContext()
    if S and S.open() and S.chat() and S.read(InCombatLockdown)==false and stamp()
        and LE_PARTY_CATEGORY_INSTANCE and S.read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE)==false then
        local c=S.context()
        if c and c.realm then return c end
    end
end

-- Pin the exact roster. Never carry consent to a different group, a different
-- character, an instance channel, or an unreadable/ambiguous roster.
local function roster()
    if W.joining then return nil,"joining" end
    if W.market then
        local c,id=marketContext(),channel()
        if not c or not id or id==0 or GetTime()>=marketEnd then return nil,"unavailable" end
        return {c=c,key=id,route="CHANNEL"}
    end
    if not S or not S.open() or not S.chat() or S.read(InCombatLockdown)~=false
        or not stamp() then return nil,"offline" end
    local c=S.context()
    local cat=LE_PARTY_CATEGORY_HOME
    if not c or not c.realm or not cat or not LE_PARTY_CATEGORY_INSTANCE
        or S.read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE)~=false
        or S.read(IsInGroup,cat)~=true then return nil,"group" end
    local raid,n=S.read(IsInRaid,cat),S.read(GetNumGroupMembers,cat)
    if type(raid)~="boolean" or not number(n,2,raid and 40 or 5) then return nil,"group" end
    local units,names={},{}
    for i=1,raid and n or n-1 do
        local unit=(raid and "raid" or "party")..i
        local name=S.unitName(unit,c.realm)
        if not name or units[name] or not raid and name==c.name then return nil,"group" end
        units[name],names[i]=unit,name
    end
    if raid and not units[c.name] then return nil,"group" end
    table.sort(names)
    return {c=c,route=raid and "RAID" or "PARTY",units=units,key=table.concat(names,";")}
end
local function live(g,peer)
    if peer==g.c.name or S.blocked[peer] or not S.allowed(peer) then return false end
    if g.route=="CHANNEL" then return true end -- sender and nonce gates in receive
    local unit=g.units[peer]
    return unit and S.read(UnitIsConnected,unit)==true and S.read(UnitFactionGroup,unit)==g.c.team
end
local function reset()
    local market=W.market or W.joining
    local pending=W.joining
    local id=owned and channel()
    local leave=id and (pending or group and group.key==id)
    owned,W.market,W.joining,joinContext,joinEnd,marketEnd=false,false,false,nil,0,0
    clearNames()
    group,query,shareEnd,findEnd=nil,nil,0,0
    offers,books,quotes,queue,orders={},{},{},{},{}
    W.active,W.sharing,W.searching=false,false,false
    if leave then S.read(LeaveChannelByName,marketName) end
    -- A pending join can complete after cancellation. Never remove a channel
    -- of uncertain ownership. Tell the player when departure is unconfirmed.
    if market then W.checkExit=pending and id==0 or channel()~=0 end
    -- Preserve local send cooldowns across Stop and immediate reopen.
end
function W.Stop()
    reset()
    changed()
    return true
end
local function current()
    local g,reason=roster()
    if group and (not g or g.key~=group.key or g.route~=group.route or not S.same(g.c,group.c)) then
        local market=W.market
        reset()
        changed(market and "unavailable" or nil)
        return nil,market and "unavailable" or reason or "group"
    end
    return g,reason
end
local function expire(now)
    if W.market and now>=marketEnd then W.Stop() return true end
    local dirty=false
    if W.sharing and now>=shareEnd then
        W.sharing,quotes,queue=false,{},{}
        dirty=true
    end
    if W.searching and now>=findEnd then
        W.searching,query,offers,books=false,nil,{},{}
        clearNames()
        dirty=true
    end
    for peer,job in pairs(quotes) do
        if now>=job.at+90 then quotes[peer]=nil end
    end
    for i=#orders,1,-1 do
        local r=orders[i]
        if r.state=="pending" and (now>=r.deadline or r.incoming and not W.sharing) then
            r.state="expired"
            dirty=true
        end
        if now>=r.removeAt then table.remove(orders,i) dirty=true end
    end
    W.active=W.joining or W.market or W.searching or W.sharing or #orders>0
    if not W.active then group=nil end
    if dirty then changed() end
end
local function left(untilTime) return math.max(0,math.ceil(untilTime-GetTime()-.000001)) end
function W.ShareLeft() return left(shareEnd) end
function W.FindLeft() return left(nextFind) end
function W.MarketLeft() return left(marketEnd) end
local function visible(rows)
    local result={}
    local g=W.active and #rows>0 and current()
    if g then
        local checked={}
        for _,r in ipairs(rows) do
            if checked[r.peer]==nil then checked[r.peer]=live(g,r.peer) or false end
            if checked[r.peer] then result[#result+1]=r end
        end
    end
    return result
end
function W.Offers() expire(GetTime()) return visible(offers) end
function W.Orders() expire(GetTime()) return visible(orders) end

-- A quote is one or more compact, independently parseable pages. Require
-- canonical unsigned decimal bytes, including 0 for tips and "-" for no rate.
local function pack(r)
    if type(r)~="table" or (r.kind~="B" and r.kind~="E") or not number(r.id,1,9999999)
        or not number(r.own,0,999999999) or r.supplied~=nil and not number(r.supplied,0,999999999)
        or r.stock~=nil and type(r.stock)~="boolean"
        or (r.supplied~=nil)~=(r.stock==true) then return end
    return table.concat({r.kind..r.id,r.own,r.supplied or "-",r.stock==nil and "u" or r.stock and "y" or "n"},",")
end
local function label(id,kind)
    local name=S.read(C.Resolve,id,kind)
    if S.plain(name,220) and name~="" then return name end
end
local function unpackRow(s)
    local kind,id,own,supplied,stock=s:match("^([EB])(%d+),(%d+),([%d%-]+),([ynu])$")
    if not kind or #id>7 or #own>9 or #supplied>9 then return end
    local r={kind=kind,id=tonumber(id),own=tonumber(own),supplied=tonumber(supplied)}
    if stock~="u" then r.stock=stock=="y" end
    if pack(r)==s then return r end
end
local function catalog(check)
    local rows=S.read(C.Listings,check)
    return type(rows)=="table" and rows or {}
end
local function selected(r,provided)
    if not provided then return r.own end
    if r.stock==true then return r.supplied end
end
local function stillListed(order)
    for _,r in ipairs(catalog(order.provided and order or nil)) do
        if pack(r) and r.kind==order.kind and r.id==order.id then
            return selected(r,order.provided)==order.price
        end
    end
end

local receive
local function notice(kind,_,__,full,_,__,___,id,name)
    if not (W.market or W.joining) or not S.safe(kind) or not S.safe(id)
        or not S.safe(name) or not S.safe(full) then return end
    if kind~="NOT_ALLOWED_IN_CHANNEL" and kind~="WRONG_PASSWORD" and kind~="BANNED"
        and kind~="YOU_LEFT" and kind~="KICKED" and kind~="NOT_MODERATOR" then return end
    if (not name or name=="") and type(full)=="string" then name=full:gsub("^%d+%.%s*","") end
    if type(name)~="string" or name:lower()~=marketName:lower() then return end
    if group and id and id~=0 and group.key~=id then return end
    if kind~="NOT_ALLOWED_IN_CHANNEL" and kind~="NOT_MODERATOR" then owned=false end
    reset()
    changed("unavailable")
end
local function listen()
    if frame then return true end
    local api=C_ChatInfo
    if not api or type(api.SendAddonMessage)~="function" then return false end
    local status=S.read(api.RegisterAddonMessagePrefix,prefix)
    if status~=true and status~=0 and not (status==1 and S.read(api.IsAddonMessagePrefixRegistered,prefix)==true) then
        return false
    end
    local f=S.read(CreateFrame,"Frame")
    if not f then return false end
    for _,event in ipairs({"CHAT_MSG_ADDON","GROUP_ROSTER_UPDATE","IGNORELIST_UPDATE",
        "PLAYER_LEAVING_WORLD","PLAYER_REGEN_DISABLED"}) do
        local ok,v=pcall(f.RegisterEvent,f,event)
        if not ok or v==false then return false end
    end
    f:SetScript("OnEvent",function(_,event,...)
        if not W.active then return end
        if event=="CHAT_MSG_ADDON" then receive(...)
        elseif event=="CHAT_MSG_CHANNEL_NOTICE" then notice(...)
        elseif event=="GROUP_ROSTER_UPDATE" or event=="IGNORELIST_UPDATE" then
            if current() then changed() end
        else W.Stop() end
    end)
    frame=f
    return true
end
local function send(g,body,peer)
    if #body>240 or not C_ChatInfo or peer and not live(g,peer) then return false end
    local target=peer or (g.route=="CHANNEL" and g.key or nil)
    local result=S.read(C_ChatInfo.SendAddonMessage,prefix,body,peer and "WHISPER" or g.route,target)
    return result==0 or result==true -- API submission only
end
local function finishJoin(now)
    local c,id=marketContext(),channel()
    if not id or not S.same(c,joinContext) or now>=joinEnd then
        reset()
        changed("unavailable")
        return false,"unavailable"
    end
    if id==0 then return false,"joining" end
    W.joining,W.market,joinContext,marketEnd=false,true,nil,now+600
    group={c=c,key=id,route="CHANNEL"}
    changed("market")
    return true
end
-- Called from the consent button only. Never join a permanent channel or
-- remove a pre-existing membership. The tick polls one attempt, never retries.
function W.Join()
    if W.joining then return false,"joining" end
    if W.market then
        if current() then return true end
        return false,"unavailable"
    end
    if W.active then return false,"busy" end
    local now,c=GetTime(),marketContext()
    if not c then return false,"offline" end
    if now<nextJoin then return false,"cooldown" end
    local id=channel()
    if not id or not listen() then return false,"unavailable" end
    local registered,enabled=pcall(frame.RegisterEvent,frame,"CHAT_MSG_CHANNEL_NOTICE")
    if not registered or enabled==false then return false,"unavailable" end
    if id==0 then
        if type(JoinTemporaryChannel)~="function" or type(LeaveChannelByName)~="function" then
            return false,"unavailable"
        end
        nextJoin=now+10
        local ok,result=pcall(JoinTemporaryChannel,marketName)
        if not ok or not S.safe(result) or result==false then return false,"unavailable" end
        owned=true
    end
    W.active,W.joining,joinContext,joinEnd,W.checkExit=true,true,c,now+8,nil
    return finishJoin(now)
end
function W.Find()
    local now=GetTime()
    if expire(now) then return false,"unavailable" end
    if now<nextFind then return false,"cooldown" end
    local g,reason=current()
    if not g then return false,reason end
    local id=token()
    if not id or not listen() then return false,"offline" end
    nextFind=now+15
    if not send(g,"Q:"..id) then return false,"failed" end
    if W.market then marketEnd=now+600 end
    group,query,findEnd,offers,books=g,id,now+90,{},{}
    clearNames()
    W.searching,W.active=true,true
    changed()
    return true
end
function W.Share(on)
    local now=GetTime()
    if on~=true then
        shareEnd=0
        expire(now)
        return true
    end
    if expire(now) then return false,"unavailable" end
    local g,reason=current()
    if not g then return false,reason end
    local rows=catalog()
    if #rows==0 then return false,"empty" end
    if #rows>maxRows then return false,"limit" end
    for _,r in ipairs(rows) do if not pack(r) then return false,"stale" end end
    if not listen() then return false,"offline" end
    group,shareEnd,W.sharing,W.active=g,now+600,true,true
    if W.market then marketEnd=shareEnd end
    changed()
    return true
end

-- At most three concurrent readers. One page per tick budget, round robin.
-- Build from current listings at send time so disabled rows cannot leak from
-- a queued copy. Only rows actually submitted may generate a request.
local function enqueue(peer,q,now)
    local old=quotes[peer]
    -- Allow modest delivery jitter around the sender's 15-second cooldown.
    if #queue>=3 or old and (q==old.q or now<old.at+12) or not fresh(q,10) then return end
    if W.market and not old and S.total(quotes)>=40 then return end
    local sid=token()
    if not sid then return end
    local job={peer=peer,q=q,sid=sid,at=now,sent={},used={},count=0,intro=W.market}
    quotes[peer]=job
    queue[#queue+1]=job
end
local function page(now)
    local job=table.remove(queue,1)
    local g=current()
    if not g or job~=quotes[job.peer] or now>=job.at+60 or not live(g,job.peer) then return end
    if job.intro then
        nextPage=now+.5
        if send(g,"I:"..job.q..":"..job.sid) then
            job.intro=false
            queue[#queue+1]=job
        end
        return
    end
    local body="O:"..job.q..":"..job.sid..":"
    local batch,more={},false
    for _,r in ipairs(catalog()) do
        local encoded=pack(r)
        if encoded then
            local key=r.kind..r.id
            if not job.sent[key] and not batch[key] then
                if #body+#encoded+1>240 then more=true break end
                body=body..encoded..";"
                batch[key]=encoded
                job.count=job.count+1
                if job.count>=maxRows then break end
            end
        end
    end
    if not next(batch) then return end
    nextPage=now+.5
    if not send(g,body,job.peer) then return end
    for k,v in pairs(batch) do job.sent[k]=v end
    if more then queue[#queue+1]=job end
end
local function incomplete()
    if not W.truncated then
        W.truncated=true
        changed()
    end
end
local function takePage(peer,q,sid,payload)
    if q~=query or not fresh(sid,70) or payload:sub(-1)~=";" then return end
    local b=books[peer] or {sid=sid,seen={},count=0}
    if b.sid~=sid then return end
    local batch,keys={},{}
    for s in payload:gmatch("([^;]*);") do
        local r=unpackRow(s)
        if not r then return end
        local key=r.kind..r.id
        if b.seen[key] or keys[key] then return end
        keys[key],batch[#batch+1]=true,r
    end
    if #batch+b.count>maxRows then return end
    if admitted+#batch>maxOffers then return incomplete() end
    admitted=admitted+#batch
    books[peer],b.count=b,b.count+#batch
    for _,r in ipairs(batch) do
        b.seen[r.kind..r.id]=r
        r.peer,r.name=peer,label(r.id,r.kind)
        if r.name then offers[#offers+1]=r
        else
            waiting[#waiting+1]={row=r,due=GetTime()+2,tries=0}
            W.partial=true
        end
    end
    changed()
end
local function retryNames(now)
    local left=8
    for i=#waiting,1,-1 do
        local entry=waiting[i]
        if entry.due<=now then
            local r=entry.row
            r.name=label(r.id,r.kind)
            entry.tries=entry.tries+1
            if r.name then
                table.remove(waiting,i)
                offers[#offers+1]=r
                if #waiting==0 and not W.unresolved then W.partial=false end
                changed()
            elseif entry.tries==3 then
                table.remove(waiting,i)
                W.unresolved=true
            else entry.due=now+3 end
            left=left-1
            if left==0 then break end
        end
    end
end

local function busy(peer,incoming)
    if #orders>=maxOrders then return true end
    for _,r in ipairs(orders) do
        if r.peer==peer and r.incoming==incoming and r.state=="pending" then return true end
    end
end
local function record(peer,row,provided,incoming,key,now)
    table.insert(orders,1,{peer=peer,name=row.name,kind=row.kind,id=row.id,price=selected(row,provided),
        provided=provided,incoming=incoming,state="pending",key=key,deadline=now+90,removeAt=now+270})
    changed(incoming and "incoming" or nil)
end
function W.Request(row,provided)
    local now=GetTime()
    expire(now)
    if type(row)~="table" or type(provided)~="boolean" or not W.searching then return false,"stale" end
    local b=books[row.peer]
    if not b or not pack(row) or b.seen[row.kind..row.id]~=row or not row.name
        or not selected(row,provided) then return false,"stale" end
    if busy(row.peer,false) then return false,"busy" end
    if now<nextRequest then return false,"cooldown" end
    local g,reason=current()
    if not g then return false,reason end
    local rid=token()
    if not rid then return false,"offline" end
    local key=table.concat({query,b.sid,rid,row.kind..row.id,provided and "P" or "C",selected(row,provided)},":")
    nextRequest=now+3
    if not send(g,"R:"..key,row.peer) then return false,"failed" end
    record(row.peer,row,provided,false,key,now)
    return true
end
local function takeRequest(peer,key,now)
    local job=quotes[peer]
    if not job or now>=job.at+90 or now<(job.nextOrder or 0) or busy(peer,true) then return end
    local q,sid,rid,sku,mode,price=key:match("^(%d+):(%d+):(%d+):([EB]%d+):([PC]):(%d+)$")
    if q~=job.q or sid~=job.sid or not fresh(rid,10) or job.used[rid] or not job.sent[sku] then return end
    local row=unpackRow(job.sent[sku])
    local provided=mode=="P"
    if not row or tostring(selected(row,provided))~=price then return end
    row.name=label(row.id,row.kind)
    if not row.name or not stillListed({kind=row.kind,id=row.id,price=tonumber(price),provided=provided}) then return end
    job.nextOrder,job.used[rid]=now+2,true
    record(peer,row,provided,true,key,now)
end
function W.Answer(order,accept)
    local now=GetTime()
    expire(now)
    local known=false
    for _,r in ipairs(orders) do if order==r then known=true break end end
    if not known or not W.sharing or not order.incoming or order.state~="pending"
        or type(accept)~="boolean" or accept and not stillListed(order) then return false,"stale" end
    if now<nextReply then return false,"cooldown" end
    local g,reason=current()
    if not g then return false,reason end
    nextReply=now+1
    if not send(g,(accept and "A:" or "D:")..order.key,order.peer) then return false,"failed" end
    order.state=accept and "accepted" or "declined"
    changed()
    return true
end

-- Only Blizzard's event sender can own a quote, request or decision. Match
-- the full request bytes on reply, never a peer-supplied display name.
-- Forever CHAT_MSG_ADDON fields 7 and 8 are the local channel index and
-- channel name. Field 6 is the zone ID and does not identify a custom lane.
local function marketPacket(op,peer,data,id,name)
    if op=="O" then return W.searching and pins[peer] end
    if op=="R" then return W.sharing and quotes[peer] end
    if op=="A" or op=="D" then
        for _,r in ipairs(orders) do
            if not r.incoming and r.peer==peer and r.key==data and r.state=="pending" then return true end
        end
        return false
    end
    if not S.safe(id) or not S.safe(name) then return false end
    local byID=id~=nil and id~=0
    local byName=name~=nil and name~=""
    if byID and id~=group.key or byName and (type(name)~="string" or name:lower()~=marketName:lower())
        or not byID and not byName then return false end
    if op=="Q" then return W.sharing and fresh(data,10) end
    local q,sid=data:match("^(%d+):(%d+)$")
    if not W.searching or q~=query or pins[peer] or not fresh(sid,15) then return false end
    if S.total(pins)>=40 then return incomplete() end
    return true
end
local budgetAt,budget,decisions=0,0,0
receive=function(tag,msg,route,sender,_,__,id,name)
    if not S.safe(tag) or tag~=prefix or not S.safe(route) or not S.safe(sender)
        or not S.safe(msg) or type(msg)~="string" or #msg>240 or msg:find("[^A-Z0-9:;,ynu%-]") then return end
    local now=GetTime()
    local op,data=msg:match("^([QIORAD]):(.+)$")
    if not op or not group or route~=(((op=="Q" or op=="I") and group.route) or "WHISPER") then return end
    local peer=S.localName(sender,group.c.realm)
    if not peer or peer==group.c.name then return end
    if W.market then
        if not marketPacket(op,peer,data,id,name) then return end
    elseif op=="I" or not group.units[peer] then return end
    if now>=budgetAt then budgetAt,budget,decisions=now+1,24,4 end
    if budget>0 then budget=budget-1
    elseif decisions>0 and (op=="A" or op=="D") then
        local pending=false
        for _,r in ipairs(orders) do
            if not r.incoming and r.peer==peer and r.state=="pending" and r.key==data then pending=true break end
        end
        if not pending then return end
        decisions=decisions-1
    elseif W.searching and (op=="I" or op=="O") then return incomplete()
    else return end
    expire(now)
    if not group then return end
    local g=current()
    if not g or not live(g,peer) then return end
    if op=="Q" and W.sharing then enqueue(peer,data,now)
    elseif op=="I" and W.market and W.searching then pins[peer]=data:match(":(%d+)$")
    elseif op=="O" and W.searching then
        local q,sid,payload=data:match("^(%d+):(%d+):(.+)$")
        if q and (not W.market or pins[peer]==sid) then takePage(peer,q,sid,payload) end
    elseif op=="R" and W.sharing then takeRequest(peer,data,now)
    elseif op=="A" or op=="D" then
        for _,r in ipairs(orders) do
            if not r.incoming and r.state=="pending" and r.peer==peer and r.key==data then
                r.state=op=="A" and "accepted" or "declined"
                changed("answer")
                return
            end
        end
    end
end
F:Tick(function(_,now)
    if not W.active then return end
    if not S.open() then W.Stop() return end
    if W.joining then finishJoin(now) return end
    expire(now)
    if W.searching and #waiting>0 then retryNames(now) end
    if #queue>0 and now>=nextPage then page(now)
    elseif W.active and now>=nextCheck then
        nextCheck=now+2
        current()
    end
end)
