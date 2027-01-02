local _, P = ...
local S=P.Mobility
local N = {drivers = {}}
S.Net = N

-- Transport. One queue serves both protocols. WoW returns send status, never a receipt.
local versions, peers = {}, {}
local relay = {}
local HOME, OTHER = "Soulber", "Wuber"
local prefixes = {[HOME]="SOULBER", [OTHER]="WUBER"}
local lanes = {[HOME]={}, [OTHER]={}}
local cfg, active, readyAt, nextJoin, scanAt = {}, false, 0, 0, 0
local queue, tokens, refilled, retryAt = {}, 4, 0, 0
local counts = {received=0, submitted=0, blocked=0, dropped=0, retried=0}
local outError, onDrop, offer, lastAd, advertiseAt
local scan,startup
local scanSeconds=15
local function oldBusy()
    return S.OldBusy and S.OldBusy()
end
local first, last = math.min, math.max
local function call(fn,...)
    if type(fn) == "function" then
        local ok, x = pcall(fn,...)
        if ok then return S.Plain(x) end
    end
end
-- Interactive searches belong to one visible app. The single login sample
-- below has a separate lifetime and no group, contact or directory queries.
local function shown(owner)
    local f=P.Phone
    return S.ready and f and f.app==owner
        and f.active and f.entered~=false and f.mode=="awake" and P.db.hudEnabled
        and f.root and call(f.root.IsVisible,f.root)==true
        and f.cover and call(f.cover.IsShown,f.cover)==false
        and call(S.IsTownMap)==true and (owner~="map" or call(IsInInstance)==false)
end
local function foreground(owner)
    return (owner=="soulber" or owner=="map") and shown(owner)
end
local function available()
    local locked=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    return not S.Busy() and (not locked or call(locked)==false)
        and not offer and not N.ride and not N.Searching() and not oldBusy()
        and not (S.Driver and S.Driver.Active())
end
local function discovering()
    return scan and not scan.done and S.Now()<scan.untilAt
        and foreground(scan.owner) and available()
end
local function integer(n,lo,hi)
    if type(n) == "string" and (#n > 12 or not n:match("^%d+$")) then return nil end
    n = S.Num(n)
    if n and n >= lo and n <= hi and n % 1 == 0 then return n end
end
local function address(a)
    a = S.Plain(a)
    if type(a) ~= "string" or #a > 80 or not a:match("^[%a\128-\255][%w\128-\255 '%-]*$") then return end
    if a:find("  ") or a:find(" $") then return end
    local k = S.Key(a)
    if k and k ~= "" and k ~= S.Key(S.Name()) then return k end
end
local function clean(v,limit)
    v = S.Plain(v)
    if v == nil then return "" end
    return (S.Clean(tostring(v),limit):gsub("[~|%z\001-\031\127]"," "))
end
local function stamp()
    return integer(call(GetServerTime),0,9999999999) or S.Time()
end
local function side()
    local f = call(UnitFactionGroup,"player")
    return f == "Horde" and "H" or f == "Alliance" and "A" or ""
end
function S.PreloadValid(job)
    if not job or job~=startup or S.Now()>=job.untilAt or cfg.preload==false then return false end
    local f=P.Phone
    if not S.ready or not P.db.hudEnabled or not f or not f.active or f.entered~=true
        or (f.mode~="awake" and f.mode~="dock") or not f.cover or call(f.cover.IsShown,f.cover)~=false
        or P.invited or P.activeBattlefield or call(IsInInstance)~=false or call(S.IsTownMap)~=true
        or side()=="" or (job.team and side()~=job.team) or not available() then return false end
    local page=S.Current()
    return page~="network" and page~="legacy" and page~="foodsettings"
end
local function cap(t,limit)
    local n,old,age = 0,nil,math.huge
    for key,row in pairs(t) do
        n = n+1
        local at = type(row) == "table" and (row.seen or row.at) or row
        at = S.Num(at) or 0
        if at < age then age,old = at,key end
    end
    if n > limit and old then t[old]=nil end
end
local function legacy()
    return (S.Legacy and S.Legacy()) or type(_G.Wuber) == "table"
end
-- Either historical opt-out applies whichever addon owns the transport.
function S.WuberEnabled()
    return cfg.compat~=false and S.prefs~=nil and S.prefs.bridge~=false
end
local function allowed(source)
    return active and (source == HOME or (source == OTHER and S.WuberEnabled() and not legacy()))
end
local function transport(source)
    return allowed(source) and lanes[source].registered
end
local function register(source)
    local l = lanes[source]
    if not allowed(source) or l.registered then return end
    local ci = C_ChatInfo
    if type(ci)~="table" or type(ci.SendAddonMessage)~="function" then return end
    if ci.RegisterAddonMessagePrefix then
        local ok, value = pcall(ci.RegisterAddonMessagePrefix,prefixes[source])
        if not ok or S.Plain(value) == false then
            if call(ci.IsAddonMessagePrefixRegistered,prefixes[source]) ~= true then return end
        end
    end
    l.registered=true
end
local words = {"Ride","Lift","Road","Trip","Fare","Route","Wheel","Lane","Mile","Path","Hop","Way"}
local function laneName(source,pick)
    if source == HOME then return "Soulber" end
    pick=pick or cfg.channel
    if pick == 0 then return "WuberNet" end
    local f = side()
    if f == "" then return nil end
    local slot = pick - 1
    local round = math.floor(slot / #words) + 1
    return "Wuber"..words[1+slot%#words]..f..(round > 1 and tostring(round) or "")
end
local function channelNumber(name)
    if not name then return nil end
    return integer(call(GetChannelName,name),1,1000)
end
local function leaveWindow(l,now)
    if l~=lanes[OTHER] or not l.number then return end
    -- The long interval only applies while listening to that faction lane.
    -- A recent direct reply stays valid independently of the channel.
    for _,d in pairs(N.drivers) do
        if d.lane==l.name then
            d.lane=nil
            d.channelUntil=first(d.channelUntil,now+150)
        end
    end
end
local function release(l)
    leaveWindow(l,S.Now())
    if l.own and l.name and channelNumber(l.name) then call(LeaveChannelByName,l.name) end
    l.name,l.number,l.own,l.attempt,l.pause = nil,nil,nil,nil,nil
    l.echo,l.sent,l.heard,l.channelAt=nil,nil,nil,nil
end
local fallbackCount=0
local function look(source,now)
    local l = lanes[source]
    if not allowed(source) then
        -- Do not leave a channel another addon has just begun using.
        if source == OTHER and legacy() then l.own=nil end
        if l.name then release(l) end
        return
    end
    register(source)
    if not l.registered then return end
    local name = laneName(source)
    if not name then return end
    if l.name ~= name then release(l) l.name=name end
    if l.restricted or l.leftUntil and now<l.leftUntil then return end
    local was = l.number
    local number=channelNumber(name)
    if not number then leaveWindow(l,now) end
    l.number=number
    if was and was~=l.number and offer then
        if offer.sentBy then offer.sentBy[source]=nil end
        S.Refresh()
    end
    if l.number then
        l.attempt=0
        if not was then
            -- Reconnecting one route must not repeat a just-sent listing
            -- on the other or bypass the existing five-second cooldown.
            if offer then advertiseAt=last(now,(lastAd or 0)+5) end
            S.Refresh()
        end
    elseif not l.restricted and now >= nextJoin and now >= (l.pause or readyAt) and not S.Busy() then
        -- A second channel is never held for probing. Do not rotate while serving or
        -- after a moderation notice, and never touch a channel we did not join.
        if source==OTHER and cfg.fallback and discovering() and (l.attempt or 0)>=2
            and fallbackCount<3 and not offer and not N.ride and cfg.channel>0 then
            fallbackCount=fallbackCount+1
            release(l)
            cfg.channel=relay.choose() or cfg.channel%(#words*3)+1
            scanAt=now+5
            S.Refresh()
            return
        end
        local join = JoinTemporaryChannel or JoinChannelByName
        if type(join) ~= "function" then return end
        nextJoin=now+2
        l.attempt=(l.attempt or 0)+1
        l.pause=now+first(180,10*2^first(l.attempt-1,5))
        local ok, result = pcall(join,name)
        if ok and S.Plain(result) ~= false then
            l.own=true
            l.number=channelNumber(name)
            if l.number then S.Refresh() end
        end
    end
end
local function encode(kind,...)
    local fields={kind,"1"}
    if select("#",...) > 40 then return end
    for i=1,select("#",...) do
        local value = S.Plain(select(i,...))
        if value == nil then value=""
        elseif type(value) == "boolean" then value=value and "1" or "0"
        elseif type(value) == "number" and S.Num(value) then value=tostring(value)
        elseif type(value) ~= "string" then return end
        if #value > 100 or value:find("[~|%z\001-\031\127]") then return end
        fields[#fields+1]=value
    end
    local text=table.concat(fields,"~")
    if #text<=250 then return text end
end
local function decode(text)
    if type(text)~="string" or #text>255 or text:find("[|%z\001-\031\127]") then return end
    local kind,tail=text:match("^([A-Z][A-Z0-9]*)~1(.*)$")
    if not kind or #kind>8 or (tail~="" and tail:sub(1,1)~="~") then return end
    local args={}
    for v in tail:gmatch("~([^~]*)") do
        if #args>=40 or (#v>100 and not (kind=="D" and #args==34 and #v<=200)) then return end
        args[#args+1]=v
    end
    return kind,args
end
local function drop(m,reason)
    counts.dropped=counts.dropped+1
    outError=reason
    if m.meal then call(S.MealProcessed,m.meal,false) end
    if m.listing and m.listing==offer then
        offer.sentBy[m.source]=nil
        offer.failed=true
        S.Refresh()
    end
    if onDrop then onDrop(m,reason) end
end
local function trySend(m,now)
    local target=m.addr
    if m.route=="CHANNEL" then
        local lane=lanes[m.source]
        if lane.restricted or lane.leftUntil and now<lane.leftUntil then return "failed" end
        target=channelNumber(lane.name)
        if not target then return "skip" end
    end
    local ci = C_ChatInfo
    if not ci or type(ci.SendAddonMessage)~="function" then return "failed" end
    local ok,a,b=pcall(ci.SendAddonMessage,prefixes[m.source],m.text,m.route,target)
    local res=S.Plain(a)
    if S.Plain(b)~=nil then res=S.Plain(b) end
    if ok and (res==nil or res==true or res==0) then
        counts.submitted=counts.submitted+1
        if m.meal then call(S.MealProcessed,m.meal,true) end
        if m.scan and m.kind=="Q" then
            m.scan.submitted=true
            m.scan[m.source]=true
        end
        lanes[m.source].sent=now
        if m.listing and m.listing==offer then
            offer.sentBy[m.source]={at=now,channel=target,accepted=res~=nil}
            offer.failed=nil
            S.Refresh()
        end
        if m.route=="WHISPER" then
            local p=peers[S.Key(m.addr)]
            if p then p.sent=now end
        end
        return "submitted"
    end
    local e=Enum and Enum.SendAddonMessageResult or {}
    if ok and (res==(e.AddonMessageThrottle or 3) or res==(e.ChannelThrottle or 8) or res==11) and m.tries<3 then
        m.tries=m.tries+1
        counts.retried=counts.retried+1
        retryAt=now+2^m.tries
        return "later"
    end
    if ok and res==(e.InvalidChannel or 7) then
        leaveWindow(lanes[m.source],now)
        lanes[m.source].number=nil
    end
    return "failed"
end
local flushing=false
local function flush()
    if flushing or #queue==0 then return end
    flushing=true
    local now=S.Now()
    tokens=first(4,tokens+last(0,now-refilled))
    refilled=now
    local i=1
    while i<=#queue do
        local m=queue[i]
        if now>=m.untilAt or not transport(m.source) or not relay.eligible(m)
            or (m.mealQuery and call(S.MealQueryValid,m.mealQuery)~=true) then
            table.remove(queue,i)
            m.failed=true
            drop(m,"Message expired")
        elseif tokens<1 or retryAt>now then break
        else
            local stale=m.meal and call(S.MealAllowed,m.meal)~=true
            if m.kitchen=="1" then
                local _,fields=decode(m.text)
                if call(S.KitchenAllowed,fields,m.source==OTHER)~=true then stale=true end
            end
            local status=stale and "failed" or trySend(m,now)
            if status=="skip" then i=i+1
            else
                tokens=tokens-1
                if status=="later" then break end
                table.remove(queue,i)
                if status=="failed" then
                    m.failed=true
                    drop(m,stale and "Delivery changed" or "WoW refused a message")
                end
            end
        end
    end
    flushing=false
end
local function submit(ticket,meal,source,kind,target,route,prio,...)
    if not transport(source) or (target~=nil and not address(target)) then return false end
    local text=encode(kind,...)
    if not text then return false end
    route=route or (target and "WHISPER" or "CHANNEL")
    local now=S.Now()
    local ad=kind=="D" or kind=="X"
    -- A throttled directory response may outlive the screen that allowed it.
    -- Driver shifts have their own permission and continue independently.
    local searchReply=not offer and (kind=="K" or kind=="RX" or kind=="M")
    local flag=(kind=="E" or kind=="EXE") and select(2,...)
    local item={source=source,kind=kind,addr=target,route=route,text=text,priority=prio,tries=0,meal=meal,
        kitchen=(flag=="1" or flag=="0") and flag or nil,
        mealQuery=(kind=="E" or kind=="EXE") and select(2,...)=="a" and S.MealQueryID or nil,
        listing=kind=="D" and route=="CHANNEL" and offer or nil,
        scan=(kind=="Q" or searchReply) and ticket or nil,
        generation=relay.generation(),directory=kind=="Q" and (source==HOME and select("#",...)>7 or select(5,...)=="l"),
        untilAt=now+(route=="CHANNEL" and 18 or 12)}
    for i=#queue,1,-1 do
        local old=queue[i]
        if old.source==source and old.addr==target and old.route==route then
            if old.text==text and not meal and old.mealQuery==item.mealQuery and now<old.untilAt then
                old.listing=item.listing
                return true
            end
            if ad and (old.kind=="D" or old.kind=="X") or item.kitchen and old.kitchen then table.remove(queue,i) end
        end
    end
    if #queue>=40 then
        if queue[#queue].priority<=prio then counts.dropped=counts.dropped+1 return false end
        drop(table.remove(queue),"Capacity reached")
    end
    local at=#queue+1
    while at>1 and queue[at-1].priority>prio do at=at-1 end
    table.insert(queue,at,item)
    flush()
    return not item.failed
end
local function send(...) return submit(scan,nil,...) end
function N.PostMeal(meal,...)
    local o=meal.order
    if not o.name or o.bridge then return false end
    return submit(nil,meal,o.old and OTHER or HOME,o.old and "O" or "EXO",o.name,"WHISPER",2,meal.verb,"e1",o.id,...)
end
local aux={E=true,O=true,W=true,H=true,G=true,F=true,V=true,J=true}
local publicAux={E=true,H=true,W=true}
function N.WuberPost(kind,target,...)
    if not aux[kind] or (not target and not publicAux[kind]) then return false end
    return send(OTHER,kind,target,nil,target and 2 or 3,...)
end
local function extension(kind)
    return type(kind)=="string" and #kind<=8 and kind:match("^[A-Z][A-Z0-9]+$")
        and (kind:sub(1,2)=="DR" or kind:sub(1,2)=="EX")
end
function N.Post(kind,target,...)
    if kind=="V" or kind=="J" then return N.WuberPost(kind,target,...) end
    if not extension(kind) then return false end
    return send(HOME,kind,target,nil,target and 2 or 3,...)
end

-- Discovery. A contact is a lead. Only the person behind a quoted fare can publish it.
local routes={"EU-PvE","EU-PvP","EU-RP","EU-RPPvP","EU-HC","US-PvE","US-PvP","US-RP","US-RPPvP","US-HC"}
local function realmCode(name)
    if not name and cfg.world>0 then return string.char(64+cfg.world) end
    local realm=clean(name or call(GetRealmName),64):upper()
    local start=realm:match("%f[%a]EU%f[%A]") and 0 or realm:match("%f[%a]US%f[%A]") and 5
    if not start then return "" end
    local t=realm:gsub("ROLEPLAY","RP"):gsub("[^A-Z]","")
    local tag=(t:find("RPPVP") and 4) or (t:find("PVP") and 2) or (t:find("RP") and 3)
        or ((t:find("HARDCORE") or t:find("HC$")) and 5) or ((t:find("NORMAL") or t:find("PVE")) and 1)
    return tag and string.char(64+start+tag) or ""
end
N.RealmCode=realmCode
local function ownWorld(theirs)
    if not theirs or theirs=="" then return true end
    local here=realmCode()
    return here=="" or here==theirs
end
function N.BridgeMatch(name,key,faction,world)
    local owner=address(name)
    if not owner or owner~=address(key) then return false end
    if faction and faction~="" and side()~="" and faction~=side() then return false end
    if not world or world=="" then return true end
    local code=type(world)=="string" and (world:match("^[A-J]$") or realmCode(world))
    return code and code~="" and ownWorld(code)
end
local function marker()
    local n=last(stamp()-1793491200,1)
    if cfg.sequence and cfg.sequence>=n and cfg.sequence<n+180 then n=cfg.sequence+1 end
    cfg.sequence=n
    return n
end
local function markPoint(x)
    x=S.Num(x)
    if x and x>=0 and x<=1 then return math.floor(x*1000+0.5) end
end
local function readPoint(x)
    x=integer(x,0,1000)
    if x then return x/1000 end
end
local function announce(source,to,closed)
    if not transport(source) or (not closed and not offer) then return false end
    local fields={}
    for i=1,31 do fields[i]="" end
    fields[26]=marker()
    if closed then return send(source,"X",to,nil,2,unpack(fields)) end
    local d=offer
    if source==OTHER and d.price<5000 then return false end
    fields[1]=d.dest
    fields[2]=integer(d.map,1,999999) or ""
    fields[3]=markPoint(d.x) or ""
    fields[4]=markPoint(d.y) or ""
    fields[5]=d.price
    fields[6]=clean(d.service,26)
    fields[7]=d.state
    fields[8]=integer(d.team,1,3) or 1
    fields[9]=integer(d.seats,0,40) or ""
    fields[10]=side()
    fields[11]="Soulber"
    fields[13]=integer(d.queue,0,40) or 0
    fields[14]=lanes[source].number and "1" or ""
    fields[15]=clean(call(GetRealmName),20)
    fields[16]=cfg.directory and "1" or "0"
    fields[17]=clean(d.summoner,36)
    if integer(d.danger,1,2) then fields[18]=d.danger..":"..(integer(d.dangerSecs,0,3600) or 0) end
    fields[19]=d.showPass and "1" or ""
    fields[21]=integer(d.avgSummon,20,900) or ""
    fields[23]=clean(d.note,46)
    fields[24]=d.onCall and "1" or ""
    if source==OTHER and cfg.channel>0 and lanes[OTHER].number and S.Now()-(lanes[OTHER].echo or -10000)<180 then
        fields[27]=cfg.channel
    end
    if d.state=="open" then fields[28]=integer(d.queue,1,2) or "" end
    fields[29]=realmCode()
    fields[31]=d.guildHouse and "1" or ""
    if not encode("D",unpack(fields)) then fields[23]="" end
    return send(source,"D",to,nil,3,unpack(fields))
end
local function silence()
    for i=#queue,1,-1 do
        if queue[i].kind=="D" then table.remove(queue,i) end
    end
    announce(HOME,nil,true)
    announce(OTHER,nil,true)
end
local function broadcast()
    local now=S.Now()
    lastAd=now
    advertiseAt=now+math.random(50,68)
    local a=announce(HOME)
    local b=announce(OTHER)
    return a or b
end
local function validOffer(d)
    return type(d)=="table" and (d.state=="open" or d.state=="busy" or d.state=="paused")
        and type(d.dest)=="string" and #d.dest>0 and d.dest==clean(d.dest,60) and integer(d.price,0,99999999)~=nil
end
function N.Offer(d)
    if not active then return false,"Not connected" end
    if d==nil or (type(d)=="table" and d.state=="closed") then
        if offer then silence() end
        offer,advertiseAt=nil,nil
        return true
    end
    if oldBusy() or N.ride then
        if offer then silence() offer,advertiseAt=nil,nil end
        return false,"Finish the active service first"
    end
    if not validOffer(d) then return false,"Check your destination and fare" end
    if not transport(HOME) then return false,"Addon messages unavailable" end
    local old=offer
    offer={}
    for k,v in pairs(d) do offer[k]=v end
    offer.price=tonumber(d.price)
    if old and old.price>=5000 and offer.price<5000 then announce(OTHER,nil,true) end
    local changed=not old
    for _,field in ipairs({"dest","price","state","queue","seats","map","service","note","danger","team","showPass","onCall"}) do
        if old and old[field]~=offer[field] then changed=true break end
    end
    if not changed then
        offer.sentBy,offer.failed=old.sentBy,old.failed
        for _,m in ipairs(queue) do if m.listing==old then m.listing=offer end end
        return true
    end
    offer.sentBy,offer.failed={},nil
    -- A queued announcement for a previous fare must not leave during cooldown.
    if old then
        for i=#queue,1,-1 do
            if queue[i].kind=="D" then table.remove(queue,i) end
        end
    end
    if lastAd and S.Now()<lastAd+5 then advertiseAt=lastAd+5 return true end
    if broadcast() then return true end
    offer,advertiseAt=nil,nil
    return false,"No public channel available"
end
local function peer(k)
    if not peers[k] then
        peers[k]={at=S.Now(),budget=12}
        cap(peers,480)
        if not peers[k] then return nil end
    end
    return peers[k]
end
local function inbound(key)
    local p=peer(key)
    if not p then return end
    local now=S.Now()
    p.budget=first(12,p.budget+last(0,now-p.at)*2)
    p.at=now
    if p.budget<1 then return end
    p.budget=p.budget-1
    return p
end
local function remove(key,source)
    local d=N.drivers[key]
    if d and (not source or d.source==source) then
        relay.invalidate(d)
        N.drivers[key]=nil
        S.Emit("DRIVERS",nil,key)
        S.Refresh()
    end
end
function N.OfferExpiry(d)
    if type(d)~="table" or type(d.seen)~="number" then return end
    return last(d.seen+(d.via=="WHISPER" and 660 or 150),d.channelUntil or 0,d.whisperUntil or 0)
end
local function current(d)
    local expiry=N.OfferExpiry(d)
    return expiry and S.Now()<expiry
end
local function recordDriver(source,name,key,fields,route,closed)
    local currentRow=N.drivers[key]
    local seq=integer(fields[26],1,999999999)
    if fields[26] and fields[26]~="" and not seq then return end
    local now=S.Now()
    -- Separate implausible clocks from ordinary order numbers. A fast
    -- clock must neither erase a normal withdrawal nor block fresh updates.
    local clock=stamp()-1793491200
    local ahead=seq and clock>0 and seq>clock+120
    local suffix=(ahead and ":fast:" or ":")..key
    local identity=source..suffix
    local old=versions[identity]
    -- A Taxi seller numbers both channels together. A standalone Wuber
    -- seller owns a different sequence. Older X frames carry no app tag.
    local shared=source==HOME or fields[11]==HOME or closed and old and old.shared
    local other=versions[(source==HOME and OTHER or HOME)..suffix]
    local withdrawn=closed or fields[7]=="paused" or fields[7]=="closed"
    if seq then
        local function stale(v)
            return v and now-v.at<(v.ahead and 6 or v.closed and 300 or 960)
                and (seq<v.n or seq==v.n and (v.closed or not withdrawn))
        end
        if stale(old) or shared and other and other.shared and stale(other) then return end
    end
    -- Two different realm types can have a character with the same name.
    -- A foreign advertisement is not a withdrawal of a local one.
    local faction=side()
    if faction~="" and (fields[10]=="A" or fields[10]=="H") and fields[10]~=faction then return end
    local world=fields[29]
    if not world or world=="" then world=realmCode(fields[15] or "")
    elseif not world:match("^[A-J]$") then
        world=realmCode(world)
        if world=="" then return end
    end
    if not ownWorld(world) then return end
    if withdrawn then
        relay.closed(key,source)
        if seq then versions[identity]={n=seq,at=now,closed=true,shared=shared,ahead=ahead} cap(versions,600) end
        if shared and seq and other and other.shared then remove(key)
        else remove(key,source) end
        return
    end
    if source==OTHER and currentRow and currentRow.source==HOME and current(currentRow) and (not shared or not seq) then return end
    local raw=fields[7]
    if raw~="open" and raw~="busy" then return end
    local price=integer(fields[5],source==OTHER and 5000 or 0,99999999)
    local dest=clean(fields[1],60)
    if not price or dest=="" or dest~=fields[1] then return end
    if seq then versions[identity]={n=seq,at=now,shared=shared,ahead=ahead} cap(versions,600) end
    local risk,elapsed=(fields[18] or ""):match("^([12]):(%d+)$")
    local d={name=name,dest=dest,price=price,source=source,seen=now,via=route,key=key,
        map=integer(fields[2],1,999999),x=readPoint(fields[3]),y=readPoint(fields[4]),
        service=clean(fields[6],40),state=raw,team=integer(fields[8],1,3) or 1,
        seats=integer(fields[9],0,40),queue=integer(fields[13],0,40) or 0,
        note=clean(fields[23],60),realm=clean(fields[15],32),summoner=clean(fields[17],64),
        danger=tonumber(risk) or 0,dangerAt=now-(integer(elapsed,0,3600) or 0),showPass=fields[19]=="1",
        avgSummon=integer(fields[21],20,900),onCall=fields[24]=="1",guildHouse=fields[31]=="1",
        share=fields[16]=="1",world=world,ahead=integer(fields[28],1,2),hour=fields[33]=="1"}
    if d.state=="open" and d.ahead then d.queue=last(d.queue,d.ahead) end
    if d.x==nil or d.y==nil then d.x,d.y=nil,nil end
    if source==OTHER then
        if currentRow and currentRow.source==source then
            d.whisperUntil=currentRow.whisperUntil
        end
        if route=="WHISPER" then
            d.whisperUntil=now+660
        elseif cfg.channel~=0 then
            d.lane,d.channelUntil=lanes[OTHER].name,now+660
        end
    end
    -- A newer compatible advertisement refreshes the route and expiry even
    -- when the fare is unchanged. Only the rider notification is deduplicated.
    if currentRow and (not d.share or d.state~="open" or d.source~=currentRow.source
        or d.price~=currentRow.price or d.dest~=currentRow.dest) then
        relay.invalidate(currentRow)
    end
    N.drivers[key]=d
    relay.confirmed(d,fields)
    cap(N.drivers,300)
    if cfg.remember and d.share then
        cfg.contacts[key]={name=name,source=source,at=S.Time(),world=world}
        cap(cfg.contacts,60)
    elseif not d.share then cfg.contacts[key]=nil end
    if not currentRow or currentRow.price~=d.price or currentRow.dest~=d.dest or currentRow.state~=d.state then
        S.Emit("DRIVER",d,currentRow)
    end
    S.Emit("DRIVERS",d,key)
    S.Refresh()
end

-- Discovery traffic is bounded independently from ride control. No public chat messages.
local findAt,followUntil,questions,windowStart,rotation = -1000,0,0,-1000,0
local function fresh(d,showFull)
    return validOffer(d) and d.state~="paused" and (showFull or d.seats~=0) and type(d.seen)=="number"
        and d.seen<=S.Now() and current(d)
end
function N.ActiveOffer(d)
    if not fresh(d) or not address(d.name) or S.IsBlocked and S.IsBlocked(d.name) then return false end
    if d.bridge then return d.source==OTHER and S.WuberEnabled() and not not S.Legacy() end
    return transport(d.source)==true
end
function N.Listings(showFull)
    -- Direct rows have already passed address, self, world and wire checks
    -- at ingress. Reuse their canonical keys for this read-only snapshot.
    local out={}
    local home,other,me=transport(HOME),transport(OTHER),S.Key(S.Name())
    for key,d in pairs(N.drivers) do
        if key~=me and (d.source==HOME and home or d.source==OTHER and other) and d.key==key
            and fresh(d,showFull) and not (S.IsBlocked and S.IsBlocked(d.name,key)) then out[key]=d end
    end
    if S.ready and S.WuberEnabled() and S.Legacy() then
        local complete=S.ImportListings(out)
        if scan and scan.owner=="soulber" then scan.catalog=complete==true end
        for key,d in pairs(out) do
            -- A live native quote has priority even when its last seat
            -- just filled. Ignore stale rows from a previous channel owner.
            local primary=N.drivers[key]
            if d.bridge and (primary and transport(primary.source) and current(primary)
                or not fresh(d,showFull) or not address(d.name)) then out[key]=nil end
        end
    end
    return out
end
function N.ActiveOffers() return N.Listings(false) end
local function finish(reason)
    if not scan or scan.done then return end
    scan.done=true
    local limited=scan.owner=="soulber" and (not scan[HOME] or S.WuberEnabled() and not scan[OTHER])
    scan.reason=reason or not scan.submitted and "unavailable" or limited and "partial" or nil
    -- Leave the shared transport, driver advertisements and every ticket
    -- untouched. A stale query must not escape on a subsequent app open.
    for i=#queue,1,-1 do
        if queue[i].scan==scan then table.remove(queue,i) end
    end
    relay.stop()
end
function S.DiscoveryClose()
    finish()
    scan=nil
end
local function updateScan()
    if not scan then return end
    if not foreground(scan.owner) then S.DiscoveryClose()
    elseif not scan.done then
        if S.Now()>=scan.untilAt then finish()
        elseif not available() then finish("busy") end
    end
end
S.On("PLAYER_LEAVING_WORLD",S.DiscoveryClose)
S.On("PLAYER_REGEN_DISABLED",function() finish("busy") end)
function S.DiscoveryStatus()
    updateScan()
    if not scan then return nil,0,false end
    -- A remembered contact or directory hint never counts.
    local n=0
    for _ in pairs(N.ActiveOffers()) do n=n+1 end
    -- GetTime is fractional. Crossing a floating-point boundary while adding
    -- the deadline must not show a spurious sixteenth second on first paint.
    local now=S.Now()
    local remaining=first(scanSeconds,last(0,math.ceil(scan.untilAt-now)))
    local reason=scan.reason
    -- The owner can pace its own questions beyond our 15 s send window.
    -- Observe late replies without extending the native query or its queue.
    if scan.watchUntil and now<scan.watchUntil and (not reason or reason=="partial")
        and S.WuberEnabled() and available() then
        return last(remaining,math.ceil(scan.watchUntil-now)),n,false
    end
    if scan.done and not reason and scan.owner=="soulber" and S.WuberEnabled() and legacy() then
        local w=call(S.Legacy)
        -- Ping and WhisperRound report work accepted, not channel delivery.
        -- A hidden owner can suppress public questions even when connected.
        local ui=w and S.Plain(w.UI)
        if not scan.catalog or not w or call(S.Plain(w.AskingDrivers))==true
            or type(ui)=="table" and call(S.Plain(ui.IsShown))~=true then reason="partial" end
    end
    if reason=="cooldown" and remaining==0 then reason="ready" end
    return scan.done and 0 or remaining,n,scan.done,reason,reason=="cooldown" and remaining or nil
end
local function beginScan(owner)
    S.DiscoveryClose()
    scan={owner=owner,untilAt=S.Now()+scanSeconds,done=false}
end
local function directCheck()
    if not foreground("soulber") or not available() then return false end
    if not discovering() or scan.owner~="soulber" then beginScan("soulber") end
    return true
end
local function ask(source,target,route,round,sample)
    if not transport(source) then return false end
    if sample then
        if target or route or round or not S.PreloadValid(startup) or sample~=startup.taxi then return false end
    elseif not discovering() then return false end
    local now=S.Now()
    if now-windowStart>=60 then windowStart,questions=now,0 end
    if target then
        if questions>=10 then return false end
        local k=address(target)
        local p=k and peer(k)
        if not p or now<(p[source] or -1000)+28 or now<(p.away or 0) then return false end
        questions=questions+1
        p[source]=now
    end
    local heard=lanes[source].number and "1" or ""
    if round and cfg.follow then
        if source==HOME then
            return send(HOME,"Q",target,route,4,heard,"","","","","","Soulber",round,side(),realmCode())
        elseif target then
            local p=peers[S.Key(target)]
            if p then p.listAt=now end
            return send(OTHER,"Q",target,nil,4,heard,"","","","l","","Soulber")
        end
    end
    -- Wuber 2.9.28 recognizes a four-character request token on the
    -- faction channel. Its first reply can then be a private listing.
    -- This is not a directory request and creates no background retries.
    if source==OTHER and not target and not route and cfg.channel~=0 then
        local id=""
        for i=1,4 do id=id..string.char(math.random(65,90)) end
        return submit(sample or scan,nil,source,"Q",nil,nil,4,"","","","","","","Soulber",id)
    end
    return submit(sample or scan,nil,source,"Q",target,route,4,heard,"","","","","","Soulber")
end
function N.Ask(target)
    if not address(target) or (S.IsBlocked and S.IsBlocked(target)) then return false,"Choose a different character" end
    if not directCheck() then return false,P.L("Messages unavailable") end
    local round=relay.start(target)
    local a=ask(HOME,target,nil,round)
    local b=ask(OTHER,target,nil,round)
    if a or b then return true end
    return false,"Please wait before asking again"
end
local function groupRoute()
    if call(IsInRaid) then return "RAID" end
    if call(IsInGroup) then return "PARTY" end
end
local function hints(source,target)
    if not cfg.share then return end
    local list,cost={},0
    for k,d in pairs(N.drivers) do
        if d.share and d.source==source and d.state=="open" and k~=S.Key(target) and S.Now()-d.seen<150
            and not (S.IsBlocked and S.IsBlocked(d.name)) then
            local name=d.name..":"..math.floor((S.Now()-d.seen)/60)
            if cost+#name<230 then
                list[#list+1]=name
                cost=cost+#name+1
                if #list>=6 then break end
            end
        end
    end
    if #list>0 then return send(source,"K",target,nil,4,unpack(list)) end
end
local function requests(source,name,who,route,fields)
    local now=S.Now()
    relay.answer(source,name,who,route,fields)
    if now<(who.replied or -1000)+15 then return end
    if route=="CHANNEL" then
        if offer and (not lastAd or now-lastAd>=15) then
            advertiseAt=first(advertiseAt or math.huge,now+math.random(1,4))
        end
    else
        who.replied=now
        if offer then announce(source,name) end
    end
end
local function referrals(source,who,fields,origin)
    local now=S.Now()
    if not cfg.follow or now>=followUntil or not discovering() or now<(who.tips or -1000)+60 then return end
    who.tips=now
    for i=1,first(6,#fields) do
        local name=fields[i]:gsub(":%d+$","")
        local key=address(name)
        if key and not N.drivers[key] then relay.suggest(origin,source,name) end
    end
end
local function helperLeads()
    if not cfg.helper or not transport(OTHER) then return end
    local helper=rawget(_G,"WuberHelperData")
    if type(helper)~="table" or helper.v~=1 then return end
    local made=integer(helper.made,0,9999999999)
    if not made or math.abs(S.Time()-made)>86400 then return end
    local code=realmCode()
    local group=code~="" and helper[routes[code:byte()-64]]
    local list=type(group)=="table" and group[side()]
    if type(list)~="table" then return end
    for i=1,first(200,#list) do
        local line=S.Plain(list[i])
        local name=type(line)=="string" and #line<=140 and line:match("^([^|]+)|d|%d+|%d+$")
        local k=name and address(name)
        if k and not N.drivers[k] and not (S.IsBlocked and S.IsBlocked(name)) then ask(OTHER,name) end
        if questions>=9 then break end
    end
end
local function helperLane()
    if not cfg.helper or not transport(OTHER) then return end
    local code=realmCode()
    local model=rawget(_G,"WuberHelperData")
    if code=="" or type(model)~="table" or model.v~=1 or type(model.channels)~="table" then return end
    local world=model.channels[routes[code:byte()-64]]
    local entry=type(world)=="table" and world[side()]
    if type(entry)~="table" or type(entry.live)~="string" then return end
    local when=integer(entry.made,0,S.Time()+3600)
    if not when or S.Time()-when>86400 then return end
    for slot=0,#words*3 do
        local name=laneName(OTHER,slot)
        if name and name:lower()==entry.live:lower() then return slot,name end
    end
end
-- Wuber owns its channels, including all slot, role and reconnect decisions.
-- Recheck its connection for a visible request or the single login sample.
local lastWake=-math.huge
local function canWake(owner,w)
    if type(w)~="table" or type(S.Plain(w.db))~="table" or not S.WuberEnabled()
        or side()=="" or not available() then return false end
    if owner=="startup" then
        if not S.PreloadValid(startup) then return false end
    elseif not shown(owner) then return false end
    local net=S.Plain(w.net)
    if type(net)=="table" and S.Plain(net.cantSend) then return false end
    return owner=="startup" or owner=="soulber" or (owner=="doughdash" and S.MealQueryID~=nil
        and call(S.MealQueryValid,S.MealQueryID)==true)
end
function S.WakeWuber(owner,foodListener)
    if owner~="soulber" and owner~="doughdash" and owner~="startup" then return end
    local w=call(S.Legacy)
    if not canWake(owner,w) then return end
    local api=S.Plain(w.API) or S.Plain(WuberAPI)
    local online=call(type(api)=="table" and S.Plain(api.IsOnNetwork) or S.Plain(w.OnNetwork))
    local check=S.Plain(w.CheckChannel)
    local now=S.Now()
    -- The five-second Taxi sample may have checked an idle owner with
    -- no channel role. A newly registered food listener can now ask it
    -- to re-evaluate. The owner's own join throttle remains authoritative.
    local newRole=foodListener and foodListener.owner==w and foodListener.listening
        and not foodListener.ended and (owner=="startup" or owner=="doughdash")
    if online~=true and type(check)=="function" and (newRole or now-lastWake>=10) and canWake(owner,w) then
        lastWake=now
        online=call(check,true)
    end
    if type(online)=="boolean" then return online end
end
-- A Ping already starts its own forced round before testing its channel.
-- Delegate once per Taxi gesture. If its own login round is not ready,
-- keep the intent only until this visible Taxi scan closes or expires.
local lastPing,lastOpen,watchUntil=-math.huge,-math.huge,0
local function ping(owner,now,manual,pending)
    if owner~="soulber" or now-lastPing<20 or now<watchUntil or not S.WuberEnabled() then return false end
    local reader,fn,w=S.Read(S.LegacyReader)
    if not reader or not canWake(owner,w) then return false end
    if pending and pending~=w then return false end
    local opening,handled,state
    if not manual then
        opening,handled,state=S.Read(S.LegacyOpening,w,now)
        if now-lastOpen<=120 then return false end
        if state=="starting" then return false,nil,w end
        if handled or pending and not opening then return false end
    end
    if not opening and type(fn)~="function" then return false end
    local online=S.WakeWuber(owner)
    if w~=call(S.Legacy) or not canWake(owner,w) then return false end
    lastPing=now
    if opening then
        lastOpen=now
        local count=integer(call(opening,"full",false,true),1,40)
        if not count then return false end
        -- One planned whisper per second, plus time to receive the last reply.
        watchUntil=now+count+5
        return true,online==true
    end
    local accepted,why=S.Read(fn)
    return accepted==true,online==true and why~="recent"
end
local function noteOwner(currentScan,online)
    currentScan.submitted=true
    currentScan[OTHER]=online
    currentScan.watchUntil=watchUntil
end
local function find(owner,manual)
    if not foreground(owner) then return false,P.L("Messages unavailable") end
    local now=S.Now()
    if startup then
        startup.rideDone=true
        local sample=startup.taxi
        if sample and not scan and now<sample.untilAt and S.PreloadValid(startup) then
            -- Adopt even a throttled channel question. Leave it subject to
            -- the same close, combat and session checks as a visible search.
            scan,scanAt=sample,now
            scan.owner=owner
        end
        startup.taxi=nil
    end
    if now-findAt<scanSeconds then
        -- Entering Taxi from Map may share the native cooldown. Map never
        -- asked the other owner. Only an eligible Taxi gesture can do so.
        local accepted,online,pending=ping(owner,now,manual)
        if (accepted or pending) and foreground(owner) then
            if not scan or scan.owner~=owner or scan.done then beginScan(owner) end
            scan.pending=pending
            if accepted then noteOwner(scan,online) end
            return true
        end
        if not scan or scan.owner~=owner then
            beginScan(owner)
            scan.untilAt=findAt+scanSeconds
            finish("cooldown")
        end
        return false,S.WorldL("Retry in %ds"):format(math.ceil(scanSeconds-now+findAt))
    end
    beginScan(owner)
    if not available() then finish("busy") return false,P.L("Messages unavailable") end
    N.Connect()
    register(HOME)
    register(OTHER)
    -- Only Find follows iPeel's remembered people, helpers or directories.
    local round=manual and relay.start() or nil
    local sent=false
    for _,p in ipairs({HOME,OTHER}) do
        if transport(p) then
            if ask(p,nil,nil,round) then sent=true end
            if cfg.group and groupRoute() and ask(p,nil,groupRoute(),round) then sent=true end
            if cfg.guild and call(IsInGuild) and ask(p,nil,"GUILD",round) then sent=true end
        end
    end
    if manual and cfg.remember then
        local list={}
        for key,e in pairs(cfg.contacts) do
            if not (S.IsBlocked and S.IsBlocked(e.name)) and not N.drivers[key] and ownWorld(e.world) then list[#list+1]=e end
        end
        table.sort(list,function(a,b) return a.at>b.at end)
        for i=1,first(5,#list) do
            local lead=list[(rotation+i-1)%#list+1]
            if ask(lead.source,lead.name,nil,round) then sent=true end
        end
        rotation=rotation+5
    end
    if manual then
        relay.reach(round)
        helperLeads()
    end
    if sent then findAt=now end
    local currentScan=scan
    if currentScan and not currentScan.done then
        local accepted,online,pending=ping(owner,now,manual)
        currentScan.pending=pending
        if accepted then
            noteOwner(currentScan,online)
            sent=true
        elseif owner=="soulber" and now<watchUntil then
            currentScan.watchUntil=watchUntil
        end
    end
    if not sent and currentScan and currentScan.pending then return true end
    if not sent then finish("unavailable") return false,P.L("Messages unavailable") end
    return sent
end
function S.DiscoveryOpen(owner)
    return find(owner,false)
end
function N.Find()
    return find(P.Phone.app,true)
end
S.DiscoveryRetry=N.Find

-- Rides. Bind every reply to both the sender and a fresh ticket.
local function validID(id)
    return type(id)=="string" and #id==6 and id:match("^[A-Za-z]+$")
end
local function newID()
    local out=""
    for i=1,6 do
        local v=math.random(0,51)
        out=out..string.char(v<26 and v+65 or v+71)
    end
    return out
end
local function validTicket(r)
    return type(r)=="table" and validID(r.id) and address(r.name) and transport(r.source)
end
local function copyRide(r)
    local t={}
    for _,key in ipairs({"source","name","id","dest","price","state","stage","position","voucher","voucherTaken",
        "cover","fare","at","changed","eta","etaAt","summoner","confirmed","proof","marked","message",
        "payee","collectors","localPaid","gift"}) do
        if r[key]~=nil then t[key]=r[key] end
    end
    return t
end
local function update(r)
    r.changed=S.Now()
    if N.ride==r then
        cfg.pending=copyRide(r)
        cfg.pending.saved=S.Time()
    else
        cfg.pending=nil
    end
    S.Emit("RIDE",r)
    S.Refresh()
end
-- Only local trade evidence calls this. Messages cannot set localPaid.
function N.SaveReceipt(r,amount)
    if not r or (r~=N.ride and r~=N.lastRide) or not integer(amount,1,9999999999) then return end
    r.localPaid=(r.localPaid or 0)+amount
    if r==N.ride and cfg.pending and cfg.pending.id==r.id then cfg.pending.localPaid=r.localPaid end
end
local function ticket(r,kind,...)
    if not validTicket(r) then return false end
    return send(r.source,kind,r.name,nil,1,r.id,...)
end
local function discard(r)
    for i=#queue,1,-1 do
        local m=queue[i]
        if m.kind=="R" and m.source==r.source and m.addr==r.name and m.text:sub(5,10)==r.id then
            table.remove(queue,i)
        end
    end
end
local later, cancelNext
local function ended(r,state,reason,allowNext)
    if N.ride~=r then return end
    discard(r)
    r.state,r.reason=state,reason
    r.remaining=nil
    N.ride,N.lastRide=nil,r
    if allowNext and later and #later>0 then r.remaining=#later else later=nil end
    update(r)
    if N.ride or not r.remaining or not later then return end
    cancelNext=S.Now()+1
end
local function requestFrame(r)
    return ticket(r,"R",r.dest,r.fare,0,0,"Soulber",r.voucher or "",r.bid or "")
end
local function sameGroup(name)
    local group=groupRoute()
    if not group then return true end
    local prefix=group=="RAID" and "raid" or "party"
    local key=S.Key(name)
    for i=1,(prefix=="raid" and 40 or 4) do
        local n=S.Unit(prefix..i)
        if n and S.Key(n)==key then return true end
    end
    return false
end
local function check(d,pending,snapshot)
    if not active or N.ride and N.ride~=pending then return nil,"Finish your current ride first" end
    if S.Busy() or oldBusy() or offer or (S.Driver and S.Driver.Active and S.Driver.Active()) then
        return nil,"Check your combat and service status"
    end
    local key=type(d)=="table" and address(d.name)
    local row=key and N.drivers[key]
    if not row or not current(row) or not transport(row.source) then return nil,"That listing expired" end
    if (S.IsBlocked and S.IsBlocked(d.name)) then return nil,"Blocked driver" end
    if not validOffer(row) or d.price~=row.price or d.dest~=row.dest or d.source~=row.source then
        return nil,"The offer changed. Review the listing."
    end
    local point=snapshot or pending and pending.mapQuote
    if point and (call(S.IsTownMap)~=true or not S.SameWorldOffer(row,point)) then
        return nil,S.WorldL("Offer changed. Check again.")
    end
    if row.seats==0 or row.state=="paused" then return nil,"No seats available" end
    local money=S.Num(call(GetMoney))
    if money and money<row.price then return nil,"Insufficient funds" end
    local destination=S.Location()
    if destination~="" and destination==row.dest then return nil,"Already at this destination" end
    if not sameGroup(row.name) then return nil,"You are already in another group" end
    return row
end
local function begin(d,booking,snapshot)
    local row,why=check(d,nil,snapshot)
    if not row then return false,why end
    local now=S.Now()
    local r={id=newID(),name=row.name,dest=row.dest,price=row.price,source=row.source,at=now,
        fare=row.price,summoner=row.summoner,changed=now,state="requesting",stage="requesting",
        bid=integer(d.bid,0,row.price),expires=now+(booking and 20 or 40)}
    if snapshot then
        -- In memory only. Keep the reviewed pin stable through throttles and
        -- the single request retry without extending the ticket or save format.
        r.mapQuote={name=row.name,key=row.key,source=row.source,dest=row.dest,price=row.price,
            state=row.state,map=row.map,x=row.x,y=row.y}
    end
    if S.Driver and S.Driver.Voucher then
        local id,cover=S.Guard(S.Driver.Voucher,row.name)
        if type(id)=="string" and #id==8 and id:match("^%w+$") then
            r.voucher,r.cover=id,integer(cover,0,99999999) or 0
        end
    end
    if booking then r.remaining=#later end
    if not requestFrame(r) then return false,"Could not send the request" end
    N.ride=r
    update(r)
    return true
end
function N.Request(d,snapshot)
    if later and cancelNext then return false,"Cancel the pending search first" end
    return begin(d,false,snapshot)
end
local function stepBooking()
    cancelNext=nil
    if N.ride or not later then return false end
    local why
    while #later>0 do
        local row=table.remove(later,1)
        local ok,reason=begin(row,true)
        if ok then return true end
        why=reason
    end
    later=nil
    return false,why or "No matching drivers"
end
function N.Book(list,maxCopper)
    if N.ride or later then return false,"A search is already in progress" end
    local ceiling=integer(maxCopper,0,99999999)
    if type(list)~="table" or not ceiling then return false,"Choose a maximum fare" end
    local seen,dest={},nil
    later={}
    for _,d in ipairs(list) do
        local row=check(d)
        if row and row.price<=ceiling and not seen[row.key] and (not dest or row.dest==dest) then
            dest=row.dest
            seen[row.key]=true
            later[#later+1]={name=row.name,price=row.price,source=row.source,dest=row.dest}
            if #later>=3 then break end
        end
    end
    return stepBooking()
end
function N.Searching()
    return later~=nil
end
function N.Cancel()
    local r,held=N.ride,later
    later,cancelNext=nil,nil
    if not r then return held~=nil end
    discard(r)
    local ok=ticket(r,"C")
    ended(r,"cancelled",ok and "Cancelled locally" or "Cancelled locally. Driver may not know.")
    return true
end
function N.MarkArrived()
    local r=N.ride
    if not r or r.state=="requesting" then return false end
    if r.marked then return true end
    r.state,r.stage,r.position,r.message="arrived","arrived",nil,nil
    r.marked=ticket(r,"L")
    update(r)
    return r.marked
end
function N.SummonAccepted()
    local r=N.ride
    if not r or r.state=="requesting" or r.confirmed then return false end
    r.confirmed=ticket(r,"Y")
    if r.confirmed then update(r) end
    return r.confirmed
end
function N.Finish()
    local r=N.ride
    if not r or r.state=="requesting" then return false end
    if not r.marked then N.MarkArrived() end
    ended(r,"done","Completed by rider")
    return true
end
function N.Rate(stars)
    local r=N.lastRide
    stars=integer(stars,1,5)
    if not r or r.state~="done" or not stars or r.rating or S.Now()-r.changed>900 then return false end
    if not ticket(r,"T",stars) then return false end
    r.rating=stars
    S.Refresh()
    return true
end
local reasons={price=true,full=true,busy=true,closed=true,paused=true,blocked=true,group=true,away=true,declined=true,
    crew=true,helper=true,hold=true,invite=true,cancelled=true}
local stages={invited=1,summoning=2,portal=3,arrived=4,paid=5,done=6}
local function acceptFrame(r,f)
    local fare=integer(f[2],0,r.fare)
    if not fare then
        if r.state=="requesting" then
            ticket(r,"C")
            ended(r,"declined","Price changed",true)
        end
        return
    end
    if r.voucher and f[4]=="1" then
        r.redeemed,r.voucherTaken=true,true
        fare=last(0,fare-(r.cover or 0))
    end
    r.price=first(fare,r.price)
    if r.state=="requesting" then r.state,r.stage="accepted","accepted" end
    if r.state=="accepted" and r.stage=="accepted" then
        r.eta=integer(f[3],0,3600)
        r.etaAt=r.eta and S.Now()+r.eta or nil
    end
    r.expires,r.remaining=nil,nil
    update(r)
    return true
end
local function stageFrame(r,f)
    local v=f[2]
    if v=="waiting" then v="portal" end
    if v=="gift" or v=="crew" then
        r.price=0
        r.gift=true
        update(r)
        return true
    end
    if v=="failed" and r.state=="summoning" and not r.confirmed and not r.driverClosed then
        r.stage,r.state,r.message="invited","accepted","Ritual interrupted"
        update(r)
        return true
    end
    if not stages[v] or stages[v]<(stages[r.stage] or 0) then return end
    if (v=="arrived" or v=="paid" or v=="done") and r.state=="requesting" then return end
    r.stage,r.message=v,nil
    if address(f[3]) and not (S.IsBlocked and S.IsBlocked(f[3])) then r.payee=f[3] end
    if f[4]~=nil then
        r.collectors={}
        for i=4,math.min(#f,9) do
            if address(f[i]) and not (S.IsBlocked and S.IsBlocked(f[i])) then
                r.collectors[#r.collectors+1]=f[i]
            end
        end
    end
    if v=="invited" then
        r.state,r.position,r.eta,r.etaAt="accepted",nil,nil,nil
    elseif v=="summoning" or v=="portal" then
        r.state,r.position="summoning",nil
    elseif v=="arrived" then
        -- The driver cannot confirm on the rider's behalf or spend a credit.
        if not r.marked then
            r.message="Driver reports arrival. Check the destination and confirm."
        end
    else
        -- A driver may close a trip. The packet is not evidence of payment or arrival.
        r.driverClosed=true
        if not r.marked then
            r.message="Driver closed the ride. Confirm arrival or cancel."
            update(r)
            return true
        end
        ended(r,"done","Driver closed the ride")
        return
    end
    update(r)
    return true
end
local function response(source,name,key,kind,f)
    if not validID(f[1]) then return end
    local r=N.ride
    if not r or r.source~=source or S.Key(r.name)~=key or r.id~=f[1] then
        local old=N.lastRide
        if kind=="A" and old and old.id==f[1] and old.source==source and S.Key(old.name)==key
            and old.state~="done" and not old.answeredLate and S.Now()-old.changed<90 then
            old.answeredLate=true
            ticket(old,"C")
        end
        return
    end
    if kind=="N" then
        -- Wuber may answer the original request again after the rider was
        -- invited. Closing the queue does not recall an existing ritual.
        if source==OTHER and (r.state=="summoning" or r.confirmed or r.driverClosed
            or (f[2]=="closed" or f[2]=="paused") and (r.stage=="invited" or groupRoute() and sameGroup(r.name))) then return end
        if r.state~="arrived" then
            local text=reasons[f[2]] and f[2] or "declined"
            ended(r,"declined",text,r.state=="requesting")
        end
    elseif kind=="A" then
        if not acceptFrame(r,f) then return end
    elseif kind=="P" then
        local place=integer(f[2],1,40)
        if not place or stages[r.stage] or r.state=="arrived" or r.state=="summoning" or r.confirmed then return end
        if r.position~=place then
            r.eta=integer(f[3],0,3600)
            r.etaAt=r.eta and S.Now()+r.eta or nil
        end
        r.position,r.state,r.stage=place,"queued","queued"
        update(r)
    elseif kind=="S" then
        if not stageFrame(r,f) then return end
    end
    if N.ride==r and r.state~="requesting" then
        later,cancelNext,r.remaining=nil,nil,nil
        if r.quiet and r.message=="No recent reply. Check with the driver." then r.message=nil end
        r.quiet,r.lastReply=nil,S.Now()
        discard(r)
    end
end

-- The driver's ticket table also handles resends after a dropped answer and late ratings.
local tickets={}
local function tag(source,key,id) return source.."/"..key.."/"..id end
local function acceptPrice(req)
    local price=req.voucherTaken and req.fare or req.price
    return integer(price,0,99999999)
end
local function answer(r,status,detail,req)
    local quote=acceptPrice(req)
    if status=="declined" or status=="cancelled" then
        return ticket(r,"N",reasons[detail] and detail or (status=="cancelled" and "closed" or "busy"))
    elseif status=="accepted" then
        if not quote or quote>r.fare then return false end
        return ticket(r,"A",quote,integer(detail,0,3600) or 60,req.voucherTaken and "1" or "")
    elseif status=="queued" then
        local n=integer(detail,1,40)
        if not n then return false end
        return ticket(r,"P",n,integer(req.eta,0,3600) or n*60)
    elseif stages[status] or status=="gift" or status=="crew" or status=="failed" then
        local caster=address(req.caster) and req.caster or nil
        local payee=address(req.payee) and req.payee or ""
        if caster and caster~=payee then return ticket(r,"S",status,payee,caster) end
        return ticket(r,"S",status,payee)
    end
    return false
end
function N.Answer(req,status,detail)
    if not validTicket(req) then return false end
    local code=tag(req.source,S.Key(req.name),req.id)
    local r=tickets[code]
    if r and r.final then return status==r.status or (r.status=="paid" and status=="done") end
    if not r then
        local price=integer(req.fare or req.price,0,99999999)
        if not price then return false end
        r={id=req.id,name=req.name,source=req.source,fare=price}
        tickets[code]=r
    end
    r.at=S.Now()
    cap(tickets,220)
    if status=="queued" and not r.taken then
        if not integer(detail,1,40) or not answer(r,"accepted",req.eta,req) then return false end
        r.taken=true
    end
    if not answer(r,status,detail,req) then return false end
    r.status,r.detail=status,detail
    if status=="accepted" or status=="queued" then
        r.taken=true
        r.price,r.voucherTaken,r.eta=acceptPrice(req),req.voucherTaken,req.eta
    end
    if status=="cancelled" or status=="declined" or status=="done" or status=="paid" then
        r.final=true
    end
    return true
end
function N.RecoverTicket(req)
    if not validTicket(req) or not req.remote then return false end
    local code=tag(req.source,S.Key(req.name),req.id)
    if tickets[code] then return false end
    local fare=integer(req.fare or req.price,0,99999999)
    local price=integer(req.price,0,fare or 0)
    if not price or not fare then return false end
    tickets[code]={id=req.id,name=req.name,source=req.source,at=S.Now(),price=price,fare=fare,
        taken=req.accepted==true,voucherTaken=req.voucherTaken==true,arrived=req.arrived~=nil,
        status=req.accepted and "accepted" or nil,eta=req.eta}
    cap(tickets,220)
    return true
end
local function receiveRequest(source,name,key,p,f)
    local id=f[1]
    if not validID(id) then return end
    local now=S.Now()
    local code=tag(source,key,id)
    local old=tickets[code]
    if old then
        if now-(old.responded or -1000)<5 then return end
        old.responded=now
        if old.status and not (old.final and old.taken) then
            if old.taken and old.status~="accepted" then answer(old,"accepted",old.eta,old) end
            answer(old,old.status,old.detail,old)
        end
        return
    end
    if f[9]=="g" or now<(p.nextRide or 0) then return end
    p.nextRide=now+3
    local price=integer(f[3],0,99999999)
    if not price or not f[2] or f[2]=="" then return end
    local req={name=name,id=id,source=source,price=price,dest=clean(f[2],60),at=now}
    local declined
    if not offer or oldBusy() or offer.state=="paused" or (source==OTHER and offer.price<5000) then declined="closed"
    elseif offer.dest~=f[2] or price<5000 and source==OTHER then declined="price"
    elseif offer.seats==0 then declined="full" end
    if declined then ticket(req,"N",declined) return end
    if type(f[7])=="string" and #f[7]==8 and f[7]:match("^%w+$") then req.voucher=f[7] end
    req.bid,req.offer=integer(f[8],0,price),integer(f[8],0,price)
    req.rides=integer(f[5],0,9999)
    req.tier=integer(f[4],0,3)
    tickets[code]={name=name,id=id,source=source,at=now,fare=price}
    cap(tickets,220)
    S.Emit("REQUEST",req)
end
local function driverReply(source,name,key,kind,f)
    if not validID(f[1]) then return end
    local code=tag(source,key,f[1])
    local r=tickets[code]
    if not r then
        -- Out-of-order cancellation must not create a late booking.
        if kind=="C" and offer then
            tickets[code]={id=f[1],source=source,name=name,at=S.Now(),final=true}
            cap(tickets,220)
        end
        return
    end
    if kind=="C" and not r.final then
        r.final,r.status=true,"cancelled"
        S.Emit("CANCEL",name,r.id)
    elseif kind=="L" and r.taken and not r.arrived and (not r.final or r.status=="done" or r.status=="paid") then
        r.arrived=true
        S.Emit("ARRIVAL",name,r.id)
    elseif kind=="Y" and r.taken and not r.final and not r.confirmed then
        r.confirmed=true
        S.Emit("SUMMON_ACCEPTED",name,r.id)
    elseif kind=="T" and r.taken and not r.rated and (r.arrived or r.status=="done" or r.status=="paid") then
        local stars=integer(f[2],1,5)
        if not stars then return end
        r.rated=true
        S.Emit("RATING",name,r.id,stars)
    end
end
onDrop=function(m,msg)
    local r=N.ride
    if r and r.state=="requesting" and m.kind=="R" and m.addr==r.name and
        m.source==r.source and m.text:sub(5,10)==r.id then
        ended(r,"failed",msg,true)
    end
end

-- WoW supplies the origin independently of the packet. Keep private steps off public channels.
local function blocked(key,name)
    return S.IsBlocked and S.IsBlocked(name)
end
local function onPacket(prefix,text,route,name,_,__,channelID,channelName)
    prefix,route,name=S.Plain(prefix),S.Plain(route),S.Plain(name)
    local source=prefix==prefixes[HOME] and HOME or prefix==prefixes[OTHER] and OTHER
    if not source or not transport(source) then return end
    local team=(route=="GUILD" and cfg.guild) or ((route=="RAID" or route=="PARTY") and cfg.group)
    local direct=route=="WHISPER"
    if not team and not direct and route~="CHANNEL" then return end
    local lane=lanes[source]
    if route=="CHANNEL" then
        local n=integer(S.Plain(channelID),1,1000)
        local tagName=S.Plain(channelName)
        if source==OTHER then
            local named=type(tagName)=="string" and tagName~=""
            if not lane.name or lane.restricted or not (n or named) then return end
            if named then tagName=tagName:gsub("^%d+%.%s*","") end
            if named and tagName:lower()~=lane.name:lower() then return end
            if not n and not channelNumber(lane.name) then return end
        end
        if n and n~=channelNumber(lane.name) then return end
        if not n and type(tagName)=="string" and tagName~="" and lane.name and tagName:lower()~=lane.name:lower() then return end
        if S.Key(name)==S.Key(S.Name()) then lane.echo=S.Now() return end
    end
    local key=address(name)
    if not key or blocked(key,name) then return end
    local kind,f=decode(S.Plain(text))
    if not kind or (team and kind~="Q" and kind~="K") then return end
    local person=inbound(key)
    if not person then counts.blocked=counts.blocked+1 return end
    counts.received=counts.received+1
    lane.heard=S.Now()
    if route=="CHANNEL" then lane.channelAt=lane.heard end
    if direct then person.away=nil end
    if kind=="D" or kind=="X" then
        recordDriver(source,name,key,f,route,kind=="X")
    elseif kind=="Q" then
        requests(source,name,person,route,f)
    elseif kind=="K" and (direct or team) then
        referrals(source,person,f,key)
    elseif direct and source==HOME and kind=="RX" then
        relay.read(key,person,f)
    elseif direct and source==OTHER and (kind=="M" or kind=="Z" or kind=="I") then
        relay.wuber(key,person,kind,f)
    elseif source==HOME and extension(kind) then
        if direct or kind:sub(1,2)=="EX" then S.Emit("WIRE",kind,name,f,direct) end
    elseif source==OTHER and aux[kind] and (direct or publicAux[kind]) then
        local event=(kind=="V" or kind=="J") and "WIRE" or "WUBER_AUX"
        S.Emit(event,kind,name,f,direct)
    elseif direct then
        if kind=="R" then receiveRequest(source,name,key,person,f)
        elseif kind=="C" or kind=="T" or kind=="Y" or kind=="L" then driverReply(source,name,key,kind,f)
        elseif kind=="P" or kind=="A" or kind=="N" or kind=="S" then response(source,name,key,kind,f) end
    end
end
S.On("CHAT_MSG_ADDON",onPacket)

-- Only react to a failed whisper about a player we addressed recently.
S.On("CHAT_MSG_SYSTEM",function(text)
    local fmt=S.Plain(ERR_CHAT_PLAYER_NOT_FOUND_S)
    text=S.Plain(text)
    if type(fmt)~="string" or type(text)~="string" then return end
    local prefix,suffix=fmt:match("^(.-)%%s(.*)$")
    if not prefix or (#prefix+#suffix==0) or text:sub(1,#prefix)~=prefix or text:sub(#text-#suffix+1)~=suffix then return end
    local key=address(text:sub(#prefix+1,#text-#suffix))
    local p=key and peers[key]
    if not p or not p.sent or S.Now()-p.sent>12 then return end
    p.away=S.Now()+300
    relay.offline(key)
    remove(key)
    local r=N.ride
    if r and r.state=="requesting" and S.Key(r.name)==key then ended(r,"failed","Driver offline",true) end
end)

S.On("CHAT_MSG_CHANNEL_NOTICE",function(kind,_,__,fullName,_,__,___,id,baseName)
    kind=S.Plain(kind)
    if kind~="WRONG_PASSWORD" and kind~="BANNED" and kind~="YOU_LEFT" and kind~="KICKED" and kind~="NOT_MODERATOR" then return end
    local channel=clean(baseName,64)
    if channel=="" then channel=clean(fullName,64):gsub("^%d+%.?%s*","") end
    for source,l in pairs(lanes) do
        if l.name and channel:lower()==l.name:lower() and allowed(source) then
            leaveWindow(l,S.Now())
            l.number,l.own=nil,nil
            if kind~="YOU_LEFT" then l.restricted=true else l.leftUntil=S.Now()+300 end
            if offer then offer.sentBy[source]=nil end
            l.pause=S.Now()+300
            outError="Check channel access for "..S.SourceName(l.name)
            S.Refresh()
        end
    end
end)
local function cleanSaved()
    local cached=type(cfg.contacts)=="table" and cfg.contacts or {}
    cfg.contacts={}
    local t=S.Time()
    if cfg.remember then
        for key,e in pairs(cached) do
            local canonical=type(e)=="table" and address(e.name)
            if canonical and type(key)=="string" and canonical==S.Key(key) and prefixes[e.source]
                and integer(e.at,0,t) and t-tonumber(e.at)<1209600 and (e.world==nil or type(e.world)=="string") then
                if not cfg.contacts[canonical] or tonumber(e.at)>cfg.contacts[canonical].at then
                    cfg.contacts[canonical]={name=e.name,source=e.source,at=tonumber(e.at),world=e.world}
                end
                cap(cfg.contacts,60)
            end
        end
    end
end
local function restore()
    local d=cfg.pending
    cfg.pending=nil
    if type(d)~="table" or not validID(d.id) or not address(d.name) or not d.saved then return end
    if d.source~=HOME and (d.source~=OTHER or not S.WuberEnabled() or legacy()) then return end
    local at=integer(d.saved,0,S.Time())
    if not at or S.Time()-at>600 or blocked(S.Key(d.name),d.name) then return end
    if d.state~="accepted" and d.state~="queued" and d.state~="summoning" and d.state~="arrived" then return end
    local price=integer(d.price,0,99999999)
    local fare=integer(d.fare,0,99999999)
    if not price or not fare or price>fare or clean(d.dest,60)=="" then return end
    local now=S.Now()
    local r={name=d.name,source=d.source,id=d.id,price=price,fare=fare,dest=clean(d.dest,60),
        state=d.state,stage=clean(d.stage,20),summoner=clean(d.summoner,64),position=integer(d.position,1,40),
        at=now,changed=now,confirmed=d.confirmed==true,marked=d.marked==true,restored=true,
        message="Restored locally. Check with the driver."}
    r.localPaid=integer(d.localPaid,0,9999999999)
    r.gift=d.gift==true
    if address(d.payee) and not blocked(S.Key(d.payee),d.payee) then r.payee=d.payee end
    if type(d.collectors)=="table" then
        r.collectors={}
        for i=1,math.min(#d.collectors,6) do
            local name=d.collectors[i]
            if address(name) and not blocked(S.Key(name),name) then r.collectors[#r.collectors+1]=name end
        end
    end
    if type(d.voucher)=="string" and d.voucher:match("^%w+$") and #d.voucher==8 then
        r.voucher=d.voucher
        r.cover=integer(d.cover,0,99999999)
        r.voucherTaken=d.voucherTaken==true
    end
    N.ride=r
    update(r)
end
local function serviceRide(now)
    if later and cancelNext and now>=cancelNext and not N.ride then
        local ok,why=stepBooking()
        if not ok then S.Note(why or "No more drivers in this search") S.Refresh() end
        return
    end
    local r=N.ride
    if not r then return end
    if r.state=="requesting" then
        if now>=r.expires then
            discard(r)
            ticket(r,"C")
            ended(r,"timeout","No reply",true)
        elseif now-r.at>=8 and not r.repeated then
            r.repeated=true
            requestFrame(r)
        end
        return
    end
    local age=now-(r.lastReply or r.changed)
    if age>150 and not r.quiet and (r.state=="queued" or r.state=="accepted") then
        r.quiet=true
        r.message="No recent reply. Check with the driver."
        S.Emit("RIDE",r)
        S.Refresh()
    end
    if age>1800 then ended(r,"timeout","Ride inactive") end
end
local function prune(now)
    for key,d in pairs(N.drivers) do
        if not current(d) or not transport(d.source) or blocked(key,d.name) then
            remove(key)
        end
    end
    for k,p in pairs(peers) do if now-p.at>900 then peers[k]=nil end end
    for k,v in pairs(versions) do if now-v.at>(v.ahead and 6 or v.closed and 300 or 960) then versions[k]=nil end end
    for k,r in pairs(tickets) do
        if now-r.at>(r.final and 900 or 1800) then tickets[k]=nil end
    end
end
local checkAt=0
-- An expired background sample must not trigger a join before flush drops it.
local function needsChannel(now)
    for _,item in ipairs(queue) do
        if item.route=="CHANNEL" and now<item.untilAt and transport(item.source)
            and (item.kind~="Q" or relay.eligible(item))
            and (not item.mealQuery or call(S.MealQueryValid,item.mealQuery)==true) then return true end
    end
end
S.On("SECOND",function(now)
    updateScan()
    if not active then return end
    now=S.Num(now) or S.Now()
    local currentScan=scan
    if currentScan and not currentScan.done and currentScan.pending then
        local accepted,online,pending=ping(currentScan.owner,now,false,currentScan.pending)
        currentScan.pending=pending
        if accepted then noteOwner(currentScan,online) end
    end
    if now>=scanAt and (scan and not scan.done or offer or N.ride or needsChannel(now)
        or S.Visible() and (P.Phone.app=="doughdash" or S.Current()=="network")) then
        look(HOME,now)
        look(OTHER,now)
        scanAt=now+5
    end
    serviceRide(now)
    if offer and oldBusy() then
        N.Offer(nil)
        S.Note("Listing withdrawn while Wuber is active. Resume the shift after closing Wuber.")
    end
    if advertiseAt and offer and now>=advertiseAt then broadcast() end
    flush()
    if now>=checkAt then
        prune(now)
        relay.tick(now)
        checkAt=now+5
        if S.Current()=="network" then S.Refresh() end
    end
end)
S.On("READY",function()
    if type(S.db.network)~="table" then S.db.network={} end
    cfg=S.db.network
    for _,k in ipairs({"compat","remember","directory","group","preload"}) do cfg[k]=cfg[k]~=false end
    for _,k in ipairs({"guild","follow","share","helper","fallback","readAds"}) do cfg[k]=cfg[k]==true end
    cfg.channel=integer(cfg.channel,0,#words*3) or 1
    cfg.world=integer(cfg.world,0,#routes) or 0
    cfg.sequence=integer(cfg.sequence,1,999999999)
    cleanSaved()
end)
S.On("RESUME",function()
    restore()
    if N.ride then N.Connect() end
end)

-- Joining is shared by explicit opens, restored rides and startup discovery.
function N.Connect()
    if active or not S.ready then return end
    active=true
    readyAt=S.Now()
    scanAt=readyAt+3
    look(HOME,readyAt)
    look(OTHER,readyAt)
end

-- PLAYER_ENTERING_WORLD includes the initial-login and UI-reload flags.
-- No speculative search on ordinary zone changes or unknown event data.
-- Reuse the service clock. One channel sample per service, staggered so
-- the second lane can join and a slow login cannot send a burst at once.
do
    local entered
    S.On("PLAYER_ENTERING_WORLD",function(initial,reload)
        if entered then return end
        entered=true
        if cfg.preload==false or (S.Plain(initial)~=true and S.Plain(reload)~=true) then return end
        local now=S.Now()
        startup={at=now+5,untilAt=now+28}
    end)
    local function cancel()
        if startup and startup.taxi and not startup.taxi.submitted then findAt=-1000 end
        startup=nil
    end
    S.On("PLAYER_LEAVING_WORLD",cancel)
    S.On("PLAYER_LOGOUT",cancel)
    S.On("PLAYER_REGEN_DISABLED",cancel)
    S.On("SECOND",function(now)
        local job=startup
        if not job or now<job.at then return end
        if not S.PreloadValid(job) then cancel() return end
        if not job.mealAt then
            job.team,job.mealAt=side(),now+2
            if not job.rideDone and not scan and now-findAt>=scanSeconds then
                N.Connect()
                local ticket={untilAt=now+scanSeconds,done=false}
                job.taxi=ticket
                local own=ask(HOME,nil,nil,nil,ticket)
                local shared=ask(OTHER,nil,nil,nil,ticket)
                if own or shared then findAt=now else job.taxi=nil end
                -- Wuber already runs its own login round. Do not start a
                -- second whisper round or consume the visible opening budget.
                S.WakeWuber("startup")
            end
        elseif not job.mealDone and now>=job.mealAt then
            job.mealDone=true
            if S.FoodDiscovery then S.FoodDiscovery(true,job) end
        end
    end)
end

-- Diagnostics and deliberate routing choices.
local function statusLine(source)
    local l=lanes[source]
    if not allowed(source) then
        if source==OTHER and S.WuberEnabled() and legacy() then return "Managed by Wuber" end
        return "Off"
    end
    if not l.registered then return P.L("Messages unavailable") end
    if l.restricted then return "Access declined by WoW" end
    if not l.number then return P.L("Waiting for channel") end
    if l.channelAt then return "Last channel signal "..math.floor(S.Now()-l.channelAt).."s ago" end
    if l.echo then return "Connected, no other activity yet" end
    return "Joined, awaiting a signal"
end
-- Only a channel submission for the current listing counts. It is not a receipt.
function N.Listing()
    if not offer then return "Not listed" end
    local available,unconfirmed
    for source,lane in pairs(lanes) do
        if transport(source) and not lane.restricted and not (lane.leftUntil and S.Now()<lane.leftUntil)
            and (source==HOME or offer.price>=5000) then
            local currentID=channelNumber(lane.name)
            local submitted=offer.sentBy[source]
            if currentID then
                available=true
                if submitted and currentID==submitted.channel and S.Now()-submitted.at<150 then
                    if submitted.accepted then return "Live" end
                    unconfirmed=true
                end
            end
        end
    end
    if not available then return "Waiting for channel" end
    if unconfirmed then return "Send unconfirmed" end
    if offer.failed then return "Retry pending" end
    return "Sending"
end
function N.Status()
    if not active then return P.L("Connecting") end
    local n,managed=0,false
    for _,d in pairs(N.Listings(true)) do
        n=n+1
        if d.bridge then managed=true end
    end
    if not transport(HOME) and n==0 then return P.L("Messages unavailable") end
    local channels=lanes[HOME].number or (transport(OTHER) and lanes[OTHER].number)
    local status=offer and N.Listing() or S.Driver.Active() and S.Driver.Status()
    if not channels and not status and not managed then return n==0 and P.L("Waiting for channel") or P.L("%d by whisper"):format(n) end
    return (n==1 and P.L("1 driver") or P.L("%d drivers"):format(n)).." • "..S.ShiftLabel(status or "Listening")
end
local function swap()
    if N.ride or offer or later then S.Note("Finish your ride or shift first.") return false end
    if legacy() then S.Note("Wuber handles this channel.") return false end
    return true
end
function S.SetWuberEnabled(v)
    if not S.ready or type(v)~="boolean" or S.Busy() then return false end
    if N.ride or offer or later or S.Driver.Active() or (S.MealsBusy and S.MealsBusy()) then
        S.Note("Finish your ride, order or shift first.")
        return false
    end
    cfg.compat,S.prefs.bridge=v,v
    if legacy() then lanes[OTHER].own=nil end
    release(lanes[OTHER])
    if not v then
        if scan then scan.pending=nil end
        S.Emit("SHAREDOFF")
        for i=#queue,1,-1 do
            if queue[i].source==OTHER then table.remove(queue,i) end
        end
        for k,d in pairs(N.drivers) do
            if d.source==OTHER then remove(k,OTHER) end
        end
        relay.clear()
    end
    scanAt=0
    S.Refresh()
    return true
end
local function change(name,v)
    if name=="directory" and offer then
        advertiseAt=last(S.Now(),(lastAd or 0)+5)
    elseif name=="remember" and not v then
        cfg.contacts={}
    end
    cfg[name]=v
    if name=="follow" and not v then relay.clear() end
    S.Refresh()
end
local function toggle(ui,key,label)
    ui:Toggle(label,cfg[key],function(v) change(key,v) end)
end
local function rotate(delta)
    if not swap() then return end
    release(lanes[OTHER])
    lanes[OTHER].restricted=nil
    cfg.channel=(cfg.channel+delta)%(#words*3+1)
    scanAt=0
    S.Refresh()
end
S.Page("network",function(ui)
    ui:Title("Connections")
    if offer or S.Driver.Active() then ui:Text(P.L("Taxi listing").."   /   "..S.ShiftLabel(offer and N.Listing() or S.Driver.Status())) end
    for _,source in ipairs({HOME,OTHER}) do
        local lane=lanes[source]
        local channel=lane.name or laneName(source) or source
        ui:Row(S.SourceName(channel),statusLine(source),nil,lane.number and "#"..lane.number or nil,S.Icon("bolt"))
    end
    ui:Pair("Search now",function()
        local ok,msg=N.Find()
        S.Note(ok and "Searching for drivers" or msg or "Unable to search")
    end,"Retry channels",function()
        for _,lane in pairs(lanes) do lane.pause=nil end
        scanAt=0
        S.Note("Checking channel availability")
    end)
    ui:Row("Other leads","Chat, community and Group Finder",function() S.Go("signals") end,nil,"search")
    ui:Row("Shared directory","Relay reports and channel health",function() S.Go("relays") end,nil,"crew")
    ui:Input("Ask a driver","",function(name)
        local ok,msg=N.Ask(name)
        S.Note(ok and "Checking availability" or msg)
    end,64)
    ui:Title("Reach")
    toggle(ui,"preload","Check rides and mages at login")
    toggle(ui,"group","Search my party or raid")
    toggle(ui,"guild","Search my guild")
    toggle(ui,"remember","Remember public drivers for 14 days")
    toggle(ui,"follow","Check shared directories")
    toggle(ui,"directory","Allow drivers to share my listing")
    toggle(ui,"share","Share drivers and channel reports")
    ui:Text("Only the driver's own reply can add a listing. A search can send private addon messages to remembered contacts.")
    ui:Title("Wuber compatibility")
    ui:Toggle("Shared offers (Taxi + food)",S.WuberEnabled(),S.SetWuberEnabled)
    if legacy() then
        ui:Text("With compatibility on, opening Taxi or using Find lets Wuber search its channel and contacts.")
    else
        if S.WuberEnabled() then
            ui:Text("Use the same channel as other players. WuberNet serves older clients.")
            ui:Pair("Previous channel",function() rotate(-1) end,"Next channel",function() rotate(1) end)
            toggle(ui,"fallback","Try another channel if unavailable")
            toggle(ui,"helper","Read existing Helper lists")
            if cfg.helper then
                ui:Text("Uses optional local data from the past day. No download or feedback is sent.")
                local slot,name=helperLane()
                if slot and slot~=cfg.channel then
                    ui:Action("Try "..name,function()
                        if slot==helperLane() then rotate(slot-cfg.channel) end
                    end)
                end
            end
        end
    end
    local code=realmCode()
    ui:Row("Realm type",cfg.world>0 and routes[cfg.world] or ("Automatic • "..(code~="" and routes[code:byte()-64] or "Unknown")),
        function()
            if offer or N.ride or later then S.Note("Finish your ride or shift first.") return end
            cfg.world=(cfg.world+1)%(#routes+1)
            relay.clear()
            for k,d in pairs(N.drivers) do if not ownWorld(d.world) then remove(k) end end
            S.Refresh()
        end,"Cycle",S.Icon("map"))
    ui:Title("This session")
    ui:Text(string.format("%d messages submitted, %d received, %d waiting. %d retries, %d dropped and %d filtered. Submission does not confirm delivery.",
        counts.submitted,counts.received,#queue,counts.retried,counts.dropped,counts.blocked))
    if outError then ui:Text(outError) end
end)

-- Additional sources stay separate from confirmed offers. Nothing here publishes or joins a group.
do
local sightings, muted, whispers = {}, {}, {}
local waiting, lastSearch, resultText, categoryIndex = nil,-60,nil,1
local function redraw()
    if S.Current()=="signals" or S.Current()=="signalDetails" then S.Refresh() end
end
local function hasTag(text)
    return text:find("soulber",1,true) or text:find("wuber",1,true)
end
local function addLead(name,source,detail,why)
    local key=address(name)
    if not key or blocked(key,name) or muted[key] then return false end
    detail=clean(detail,150)
    if detail=="" then return false end
    sightings[key]={key=key,name=name,from=source,detail=detail,at=S.Now(),why=clean(why,48)}
    cap(sightings,40)
    redraw()
    return true
end
local function watch(text,sender,where,guid)
    if not cfg.readAds or not (discovering() or S.Current()=="signals") then return end
    text,guid=S.Plain(text),S.Plain(guid)
    if type(guid)~="string" or not guid:match("^Player%-") or type(text)~="string" or #text>420 then return end
    local line=text:lower()
    if line:find("https?",1) or line:find("www.",1,true) or line:find("discord",1,true) then return end
    local tagged=hasTag(line)
    local offerWords=line:find("summon",1,true) or line:find("invocation",1,true) or line:find("%f[%a]tp%f[%A]")
    local buying=line:find("%f[%a]wtb%f[%A]") or line:find("looking for",1,true) or line:find("need a",1,true)
    if buying or not (tagged or (offerWords and (line:find("wts",1,true) or line:find("%d+%s*[gs]%f[%A]")))) then return end
    local name=S.Plain(sender)
    if address(name) then addLead(name,"Chat",text,where) end
end
S.On("CHAT_MSG_CHANNEL",function(text,name,_,channel,_,_,_,_,base,_,_,guid)
    watch(text,name,S.Plain(base) or S.Plain(channel),guid)
end)
S.On("CHAT_MSG_SAY",function(text,name,_,_,_,_,_,_,_,_,_,guid) watch(text,name,"Nearby",guid) end)
S.On("CHAT_MSG_YELL",function(text,name,_,_,_,_,_,_,_,_,_,guid) watch(text,name,"Yell",guid) end)

local function memberHints()
    if not C_Club or S.Busy() then return S.Note("Community data unavailable.") end
    local subscribed=call(C_Club.GetSubscribedClubs)
    if type(subscribed)~="table" then return S.Note("No accessible communities.") end
    local off=Enum and Enum.ClubMemberPresence and Enum.ClubMemberPresence.Offline or 3
    local guild=Enum and Enum.ClubType and Enum.ClubType.Guild or 2
    local n=0
    for i=1,first(100,#subscribed) do
        local c=S.Plain(subscribed[i])
        if type(c)=="table" and S.Plain(c.clubType)~=guild then
            local title,id=clean(c.name,40):lower(),S.Plain(c.clubId)
            if id and (title=="soulber" or title=="wuber") then
                local ids=call(C_Club.GetClubMembers,id)
                if type(ids)=="table" then
                    for j=1,first(500,#ids) do
                        local info=call(C_Club.GetMemberInfo,id,S.Plain(ids[j]))
                        if type(info)=="table" and S.Plain(info.isSelf)~=true and S.Plain(info.classID)==9 then
                            local status=integer(S.Plain(info.presence),1,100)
                            if status and status~=off and addLead(S.Plain(info.name),"Community","Warlock in "..clean(c.name,40),"Online") then n=n+1 end
                            if n>=15 then break end
                        end
                    end
                end
            end
        end
    end
    S.Note(n>0 and (n.." warlock contacts. Check availability individually.") or "No online warlocks found in compatible communities.")
end

local function categories()
    local out,seen={},{}
    local api=C_LFGList
    if not api then return out end
    local function append(id)
        id=integer(S.Plain(id),1,1000000)
        if not id or seen[id] then return end
        local category=call(api.GetCategoryInfo,id)
        local title=clean(type(category)=="table" and category.name or category,44)
        seen[id]=true
        out[#out+1]={id=id,title=title~="" and title or "Category "..id}
    end
    local ids=call(api.GetAvailableCategories)
    if type(ids)=="table" then
        for i=1,first(64,#ids) do append(ids[i]) end
    end
    if #out==0 then
        local acts=call(api.GetAvailableActivities)
        if type(acts)=="table" then
            for i=1,first(128,#acts) do
                local a=call(api.GetActivityInfoTable,S.Plain(acts[i]))
                if type(a)=="table" then append(a.categoryID) end
            end
        end
    end
    return out
end
local function search(category)
    local api=C_LFGList
    if S.Busy() or not (api and type(api.Search)=="function") then return S.Note("Group Finder unavailable.") end
    local now=S.Now()
    if waiting or now-lastSearch<15 then return S.Note("Wait for the current search to finish.") end
    lastSearch,waiting,resultText=now,now+15,"Checking Group Finder..."
    local ok,res=pcall(api.Search,category.id)
    if not ok or S.Plain(res)==false then
        waiting,resultText=nil,"Search unavailable. Open Group Finder in WoW."
    end
    redraw()
end
S.On("LFG_LIST_SEARCH_RESULTS_RECEIVED",function()
    if not waiting then return end
    waiting=nil
    local api=C_LFGList
    local a,b=S.Read(api and api.GetSearchResults)
    local ids=type(a)=="table" and a or b
    local n=0
    if type(ids)=="table" then
        for i=1,first(100,#ids) do
            local info=call(api.GetSearchResultInfo,S.Plain(ids[i]))
            if type(info)=="table" and S.Plain(info.isDelisted)~=true then
                local title=clean(info.name,52)
                local note=title.." "..clean(info.comment,100)
                if hasTag(note:lower()) and addLead(S.Plain(info.leaderName),"Group Finder",note,"Listing") then n=n+1 end
            end
        end
        resultText=n==0 and "No matching public listings in this category." or (n.." matching listings.")
    else resultText="Search results unavailable." end
    redraw()
end)
S.On("LFG_LIST_SEARCH_FAILED",function()
    if waiting then waiting,resultText=nil,"The game declined this search." redraw() end
end)
local chosen
local function currentLead(row)
    return row and sightings[row.key]==row and S.Now()-row.at<300 and not blocked(row.key,row.name)
end
local function askLead(row,chat)
    if not currentLead(row) then return S.Note("That lead is no longer current.") end
    if not chat then
        local ok,why=N.Ask(row.name)
        return S.Note(ok and "Checking for a current offer." or why)
    end
    local now=S.Now()
    local recent=0
    for k,t in pairs(whispers) do
        if now-t<60 then recent=recent+1 else whispers[k]=nil end
    end
    if whispers[row.key] or recent>=3 then return S.Note("Please wait before whispering again.") end
    if S.SendChat("Hi! Are you offering summons? Which destination and fare?","WHISPER",row.name) then
        whispers[row.key]=now
        S.Note("Question sent to WoW chat.")
    else S.Note("Whisper unavailable.") end
end
S.Page("signalDetails",function(ui)
    local row=chosen
    if not currentLead(row) then return ui:Text("This lead has expired.") end
    ui:Title(row.from)
    ui:Row(row.name,row.why,nil,math.floor(S.Now()-row.at).."s","pin")
    ui:Text(row.detail)
    local d=N.drivers[row.key]
    if d and current(d) then
        ui:Row(d.dest,"Confirmed offer in Rides",function() S.Go("stops") end,S.Gold(d.price),"ticket")
    else
        ui:Text("No current quote. A lead does not confirm availability or price.")
        ui:Action("Check for an addon offer",function() askLead(row,false) end,"primary")
        ui:Text("Hi! Are you offering summons? Which destination and fare?")
        ui:Action("Whisper this question",function() askLead(row,true) end)
    end
    ui:Action("Hide for this session",function()
        if currentLead(row) then
            muted[row.key]=S.Now()
            cap(muted,100)
            sightings[row.key]=nil
        end
        S.Back()
    end)
end)
S.Page("signals",function(ui)
    ui:Title("Other leads")
    ui:Text("Listings here are unverified and disappear in five minutes. Select one to contact its author.")
    ui:Toggle("Show public summon ads",cfg.readAds==true,function(v)
        cfg.readAds=v
        if not v then
            for k,r in pairs(sightings) do if r.from=="Chat" then sightings[k]=nil end end
        end
        redraw()
    end)
    if C_Club and C_Club.GetSubscribedClubs then
        ui:Action("Find community warlocks",memberHints)
    end
    local rows={}
    for _,row in pairs(sightings) do if currentLead(row) then rows[#rows+1]=row end end
    table.sort(rows,function(a,b) return a.at>b.at end)
    if #rows==0 then ui:Text("No recent leads.") end
    for _,v in ipairs(rows) do
        local r=v
        ui:Row(r.name,r.detail,function() chosen=r S.Go("signalDetails") end,r.from,"search")
    end
    ui:Title("Group Finder")
    if not C_LFGList or not C_LFGList.Search then
        ui:Text("Search unavailable on this client.")
    else
        local list=categories()
        local choice=list[categoryIndex] or list[1]
        if choice then
            ui:Row(choice.title,"Select a category",function()
                categoryIndex=categoryIndex%#list+1
                redraw()
            end,"Next","map")
            ui:Action("Search this category",function() search(choice) end)
            if resultText then ui:Text(resultText) end
        else ui:Text("No available categories. Open Group Finder in WoW.") end
    end
    if offer then
        ui:Text("You can list your service manually in Group Finder. Suggested note")
        ui:Text("Taxi summons to "..offer.dest.." for "..S.Gold(offer.price))
    end
end)
S.On("SECOND",function(t)
    if waiting and t>=waiting then waiting,resultText=nil,"Group Finder did not answer." redraw() end
    if math.floor(t)%5==0 then
        for k,r in pairs(sightings) do if not currentLead(r) then sightings[k]=nil end end
        redraw()
    end
end)
end

-- One-hop directories. The only sources of current fares are direct D frames.
-- Every relay response is private, a lead cannot be relayed and a query that
-- checks a lead has no relay token. Directory traffic yields to ride messages.
do
local rounds, hintsByName, scores, votes, withdrawn = {},{},{},{},{}
local stats={sent=0,received=0,checked=0,confirmed=0}
local quotaAt,quota,lastLookup = -60,0,-10
local generation=0
local function muted(k)
    local p=scores[k]
    return p and p.untilAt and S.Now()<p.untilAt
end
local function judge(k,accepted)
    local p=scores[k] or {ok=0,bad=0}
    p.at=S.Now()
    if accepted then p.ok=p.ok+1 else p.bad=p.bad+1 end
    if p.bad>=4 and p.bad>=p.ok*2 then
        p.untilAt=p.at+1800
        p.ok,p.bad=0,0
        votes[k]=nil
    end
    scores[k]=p
    cap(scores,120)
end
local function known(k)
    local d=N.drivers[k]
    return d and current(d) and not blocked(k,d.name) and not muted(k)
end
local function tally(row)
    local trusted,n=0,0
    for origin in pairs(row.origins) do
        if not muted(origin) then
            n=n+1
            if known(origin) then trusted=trusted+1 end
        end
    end
    return n,trusted
end
local function leadID(source,k) return source..":"..k end
local function askLead(row,manual)
    local now=S.Now()
    if not cfg.follow or hintsByName[leadID(row.source,row.key)]~=row or now-row.at>120
        or not transport(row.source) or N.drivers[row.key] or blocked(row.key,row.name) then return false end
    local n,knownCount=tally(row)
    if n<1 or (not manual and knownCount<1 and n<2) then return false end
    if manual then
        if not directCheck() then return false end
    elseif now>=followUntil or now-lastLookup<2 or #queue>=10 or not discovering() then return false end
    if ask(row.source,row.name) then
        row.checked=now
        local p=peers[row.key]
        if p then p.probeAt,p.listAt=now,nil end
        stats.checked=stats.checked+1
        lastLookup=now
        return true
    end
    return false
end
function relay.suggest(origin,source,name)
    local k=address(name)
    local sender=peers[origin]
    if sender and sender.probeAt and S.Now()-sender.probeAt<=45 then return end
    if not cfg.follow or S.Now()>=followUntil or not discovering() or not k or not transport(source) or muted(origin)
        or k==origin or N.drivers[k] or blocked(k,name) or (peers[k] and S.Now()<(peers[k].away or 0)) then return end
    local id=leadID(source,k)
    if withdrawn[id] and S.Now()-withdrawn[id]<120 then return end
    local row=hintsByName[id] or {name=name,key=k,source=source,origins={},at=S.Now()}
    if row.origins[origin] or tally(row)>=5 then return end
    local n=0
    for _,v in pairs(hintsByName) do if v.origins[origin] then n=n+1 end end
    if n>=8 then return end
    row.origins[origin]=true
    hintsByName[id]=row
    cap(hintsByName,64)
end
function relay.stop()
    rounds,hintsByName={},{}
    followUntil=0
    for _,p in pairs(peers) do p.listAt=nil end
end
function relay.clear()
    generation=generation+1
    votes={}
    relay.stop()
end
function relay.invalidate(d)
    if d.share and d.state=="open" then generation=generation+1 end
end
function relay.closed(k,source)
    local id=leadID(source,k)
    withdrawn[id]=S.Now()
    cap(withdrawn,200)
    hintsByName[id]=nil
    votes[k]=nil
end
function relay.offline(k)
    for _,source in ipairs({HOME,OTHER}) do
        local id=leadID(source,k)
        local row=hintsByName[id]
        if row and row.checked and S.Now()-row.checked<=15 then
            for origin in pairs(row.origins) do judge(origin,false) end
            hintsByName[id]=nil
        end
    end
end
function relay.start(target)
    if not cfg.follow or side()=="" or not discovering() then return end
    local now=S.Now()
    local token=newID()
    rounds[token]={at=now,to=target and S.Key(target),seen={},count=0}
    followUntil=scan.untilAt
    cap(rounds,4)
    return token
end
function relay.reach(token)
    if not token or N.ride or not cfg.follow then return end
    local seeds={}
    for k,d in pairs(N.drivers) do
        if known(k) and d.share and d.state=="open" then seeds[#seeds+1]=d end
    end
    table.sort(seeds,function(a,b)
        local pa,pb=peers[a.key],peers[b.key]
        local x,y=(pa and pa[a.source] or -1),(pb and pb[b.source] or -1)
        if x==y then return a.seen>b.seen end
        return x<y
    end)
    for i=1,first(2,#seeds) do ask(seeds[i].source,seeds[i].name,nil,token) end
end

-- A channel observation expires and replaces the previous one by this sender.
-- A reply by whisper alone says nothing about the health of a public channel.
local function live(l,t)
    return l.number and not l.restricted and t-last(l.echo or -10000,l.channelAt or -10000)<180
end
local function vote(k,slot,signal)
    if not cfg.follow or not transport(OTHER) or not slot or not known(k) then return end
    votes[k]={slot=slot,signal=signal,at=S.Now()}
    cap(votes,120)
end
function relay.choose()
    local t=S.Now()
    if not cfg.follow or not transport(OTHER) or live(lanes[OTHER],t) then return nil end
    local agreed,loss={},{}
    for k,val in pairs(votes) do
        if val.slot~=cfg.channel and t-val.at<180 and known(k) then
            local set=val.signal and agreed or loss
            set[val.slot]=(set[val.slot] or 0)+1
        end
    end
    local winner,n=nil,1
    for i=0,3*#words do
        local total=(agreed[i] or 0)-(loss[i] or 0)
        if total>n then winner,n=i,total end
    end
    return winner,n
end
local function channelReport()
    local l=lanes[OTHER]
    if not transport(OTHER) or not l.name then return "" end
    if live(l,S.Now()) then return "+"..cfg.channel end
    if not l.number and (l.attempt or 0)>=2 and not l.restricted then return "-"..cfg.channel end
    return ""
end
local function localRows(target,onlyWuber,filter)
    local rows={}
    for k,d in pairs(N.drivers) do
        if k~=target and known(k) and d.share and d.state=="open" and S.Now()-d.seen<=150
            and (not onlyWuber or d.source==OTHER) and (not filter or filter=="" or filter==d.dest)
            and transport(d.source) then
            rows[#rows+1]=d
        end
    end
    table.sort(rows,function(a,b) return a.seen>b.seen end)
    return rows
end
local function wuberList(to,place)
    if not offer or offer.state~="open" or offer.price<5000 then return false end
    local rows=localRows(S.Key(to),true,place)
    local places,refs,entries={},{},{}
    for _,d in ipairs(rows) do
        if #d.dest<=32 and not d.dest:find(";") and #d.name<=36 and d.price>=5000 then
            local idx=refs[d.dest]
            if not idx then
                idx=#places+1
                refs[d.dest]=idx
                places[idx]=d.dest
            end
            local destinations=table.concat(places,";")
            if #destinations>60 then break end
            local line=d.name..":o:"..d.price..":"..math.floor(S.Now()-d.seen)..":1:"..idx
            entries[#entries+1]=line
            local text=encode("M",lanes[OTHER].number and "1" or "","f",destinations,"",unpack(entries))
            if not text then entries[#entries]=nil break end
            entries.place=destinations
            if #entries>=6 then break end
        end
    end
    return #entries>0 and send(OTHER,"M",to,nil,4,lanes[OTHER].number and "1" or "","f",entries.place,"",unpack(entries))
end
local function sharedList(to,token)
    local data={token,side(),realmCode(),channelReport()}
    local rows=localRows(S.Key(to))
    for _,d in ipairs(rows) do
        local flag=d.source==HOME and "S" or "W"
        local age=math.floor((S.Now()-d.seen)/10)
        data[#data+1]=flag..string.format("%x",age)..d.name
        if not encode("RX",unpack(data)) then data[#data]=nil break end
        if #data>=12 then break end
    end
    return (#data>4 or data[4]~="") and send(HOME,"RX",to,nil,4,unpack(data))
end
function relay.eligible(m)
    if m.kind=="Q" then
        if startup and m.scan and m.scan==startup.taxi then
            if not S.PreloadValid(startup) or S.Now()>=m.scan.untilAt or m.route~="CHANNEL" then return false end
        elseif m.scan~=scan or not discovering() then return false end
    elseif m.kind=="D" then
        if not offer or m.listing and m.listing~=offer or not S.Driver.CanAdvertise(offer) then return false end
    elseif m.kind=="R" then
        -- A delayed whisper is still a booking. Recheck the current quote
        -- after a throttle, a withdrawal, or a change of service.
        local r=N.ride
        local _,f=decode(m.text)
        if not f or r and (r.id~=f[1] or r.state~="requesting" or S.Now()>=r.expires) then return false end
        local d={name=m.addr,dest=f[2],price=integer(f[3],0,99999999),source=m.source}
        return check(d,r)~=nil
    end
    if m.directory and not cfg.follow then return false end
    if m.kind=="Q" and m.addr and blocked(S.Key(m.addr),m.addr) then return false end
    if m.route=="GUILD" and not cfg.guild then return false end
    if (m.route=="PARTY" or m.route=="RAID") and not cfg.group then return false end
    if m.kind=="K" or m.kind=="RX" or m.kind=="M" then
        if not cfg.share or not (offer or discovering()) or blocked(S.Key(m.addr),m.addr) or m.generation~=generation then return false end
        if m.kind=="M" and (not offer or offer.state~="open" or offer.price<5000) then return false end
        for key,d in pairs(N.drivers) do
            if blocked(key,d.name) and m.text:find(d.name,1,true) then return false end
        end
    end
    return true
end
function relay.generation() return generation end
function relay.answer(source,name,p,route,fields)
    if not cfg.share or not (offer or discovering()) then return end
    local soul=source==HOME
    local token=fields[8]
    if soul then
        -- A follow-up probe asks for a single direct signal, never for another list.
        if not validID(token) or fields[9]~=side() or fields[9]=="" or not ownWorld(fields[10]) then return true end
    elseif route=="CHANNEL" then return end
    local t=S.Now()
    if #queue>8 or (p.shareAt and t-p.shareAt<45) or S.Busy() or N.ride or oldBusy() then return true end
    if t-quotaAt>=60 then quotaAt,quota=t,0 end
    if quota>=6 then return true end
    local k=S.Key(name)
    if muted(k) or blocked(k,name) then return true end
    if soul and route=="CHANNEL" then
        -- Rotate a small set of responders when the channel is busy.
        local population=0
        for _,d in pairs(N.drivers) do if d.source==HOME and current(d) then population=population+1 end end
        if population>5 and math.random(population)>4 then return true end
    end
    p.shareAt=t
    local posted
    if soul then posted=sharedList(name,token)
    elseif route=="WHISPER" and fields[5]=="l" then posted=wuberList(name,fields[4])
    elseif not p.referred or t-p.referred>300 then
        p.referred=t
        posted=hints(source,name)
    end
    if posted then stats.sent=stats.sent+1 quota=quota+1 end
    return true
end
function relay.read(k,p,f)
    local round=rounds[f[1]]
    if not cfg.follow or not round or not discovering() or round.count>=20 or S.Now()-round.at>=35 or round.seen[k] or muted(k)
        or (round.to and k~=round.to) or f[2]~=side() or f[2]=="" or not ownWorld(f[3]) then return end
    round.seen[k]=true
    round.count=round.count+1
    if #f<4 or #f>12 then judge(k,false) return end
    local mark,slot=f[4]:match("^([+-])(%d+)$")
    if f[4]~="" and not mark then judge(k,false) return end
    if mark and not integer(slot,0,#words*3) then judge(k,false) return end
    local names={}
    for i=5,#f do
        local letter,age,name=f[i]:match("^([SW])([0-9a-f])(.+)$")
        if not letter or not address(name) then judge(k,false) return end
        names[i]={source=letter=="S" and HOME or OTHER,name=name}
    end
    if mark then vote(k,tonumber(slot),mark=="+") end
    for i=5,#f do relay.suggest(k,names[i].source,names[i].name) end
    stats.received=stats.received+1
end

-- Protocol 1 interoperability. A packed name is useful without decoding a
-- destination dictionary. A code-only delta is not an identity or a quote.
local base62 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local function number62(s)
    if #s==0 or #s>6 then return nil end
    local value=0
    for idx=1,#s do
        local digit=base62:find(s:sub(idx,idx),1,true)
        if not digit then return nil end
        value=value*62+digit-1
    end
    return value
end
local function packedName(bytes,previous)
    if #bytes<5 or #bytes>60 then return end
    local flags=number62(bytes:sub(1,1))
    local place=number62(bytes:sub(2,2))
    local seconds=number62(bytes:sub(3,4))
    if not flags or flags>55 or not place or place<1 or not seconds then return end
    local digits=math.floor(flags/8)
    local state=flags%8
    if state>=6 then return nil,previous end
    local price=previous
    if digits>0 then price=number62(bytes:sub(5,4+digits)) end
    if not integer(price,5000,99999999) then return end
    if seconds<=150 and state==1 then return bytes:sub(5+digits),price end
    return nil,price
end
function relay.wuber(key,p,kind,f)
    if not cfg.follow or S.Now()>=followUntil or not discovering() or not p.listAt or S.Now()-p.listAt>35 or muted(key) then return end
    if not p.packetAt or p.packetAt~=p.listAt then p.packetAt,p.packets=p.listAt,0 end
    if p.packets>=3 then return end
    p.packets=p.packets+1
    if kind=="I" then
        if not (f[2] or ""):match("^[fc]%w%w$") then return end
    elseif not (f[2] or ""):match("^[fcs]$") then return end
    if #f>16 or not f[3] or #f[3]>60 then return end
    local price
    for i=kind=="I" and 4 or 5,#f do
        local name
        if kind=="M" then
            local raw,fare,age,tail=f[i]:match("^([^:]+):o:(%d+):(%d+):1(.*)$")
            if raw and integer(fare,5000,99999999) and integer(age,0,150)
                and (tail=="" or tail:match("^:%d%d?$")) then name=raw end
        elseif f[i]:sub(1,1)~="=" then
            name,price=packedName(f[i],price)
        end
        if name then relay.suggest(key,OTHER,name) end
    end
    stats.received=stats.received+1
end
function relay.confirmed(d,f)
    local k=d.key
    local id=leadID(d.source,k)
    withdrawn[id]=nil
    local row=hintsByName[id]
    if row then
        if row.checked then
            stats.confirmed=stats.confirmed+1
            for origin in pairs(row.origins) do judge(origin,true) end
        end
        hintsByName[id]=nil
    end
    if not cfg.follow or d.source~=OTHER or not discovering() then return end
    local slot=integer(f[27],1,#words*3)
    if slot then vote(k,slot,true) end
    if f[35] and S.Now()<followUntil then
        local i=0
        for segment in f[35]:gmatch("[^;]+") do
            i=i+1
            if i>6 then break end
            local part=segment:match("^([^@]+)@.+$")
            local name=part and packedName(part)
            if name then relay.suggest(k,OTHER,name) end
        end
    end
end
function relay.tick(t)
    if not active then return end
    for id,part in pairs(rounds) do if t-part.at>35 then rounds[id]=nil end end
    for id,when in pairs(withdrawn) do if t-when>120 then withdrawn[id]=nil end end
    for id,v in pairs(votes) do if t-v.at>180 then votes[id]=nil end end
    for id,p in pairs(scores) do if t-p.at>1800 then scores[id]=nil end end
    for id,v in pairs(hintsByName) do
        if t-v.at>120 or blocked(v.key,v.name) or N.drivers[v.key] or not transport(v.source) then
            hintsByName[id]=nil
        elseif not v.checked then askLead(v,false) end
    end
    if S.Current()=="relays" then S.Refresh() end
end
S.Page("relays",function(ui)
    ui:Title("One-hop relay")
    ui:Text("Find drivers through an existing contact, party or guild. Only a driver can confirm an offer. A shared name is a lead, never a fare.")
    toggle(ui,"follow","Check shared directories")
    toggle(ui,"share","Share public drivers and channel status")
    ui:Text("Shares only drivers who allow listing. When checking directories, Taxi can ask a name mentioned by a known driver or by two independent senders.")
    if cfg.follow then
        ui:Action("Check the network",function()
            local ok,why=N.Find()
            S.Note(ok and "Checking available contacts." or why or "No route available.")
        end,"primary")
        local channel,n=relay.choose()
        if channel then
            local title=laneName(OTHER,channel)
            if title then
                ui:Row(title,n.." supporting channel reports",function()
                    if channel==relay.choose() and title==laneName(OTHER,channel) then rotate(channel-cfg.channel) end
                end,"Try","bolt")
            end
        end
        local rows={}
        for _,r in pairs(hintsByName) do
            if tally(r)>0 and not blocked(r.key,r.name) then rows[#rows+1]=r end
        end
        table.sort(rows,function(a,b) return a.at>b.at end)
        if #rows==0 then ui:Text("No pending leads.") end
        for _,entry in ipairs(rows) do
            local row=entry
            ui:Row(row.name,S.SourceName(row.source).." • "..tally(row).." reports",function()
                S.Note(askLead(row,true) and "Checking availability." or "No fresh check available.")
            end,row.checked and "Asked" or "Check","search")
        end
    end
    ui:Title("This session")
    local quiet=0
    for k in pairs(scores) do if muted(k) then quiet=quiet+1 end end
    ui:Text(string.format("%d replies queued, %d received. %d checks and %d direct confirmations. %d unreliable sources paused.",
        stats.sent,stats.received,stats.checked,stats.confirmed,quiet))
end)
end
