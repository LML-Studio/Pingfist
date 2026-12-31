-- The dispatch desk. A booking, a cast and a payment are independent facts.
local _, P = ...
local S=P.Mobility
local D, N = {}, S.Net
S.Driver = D
local db, shift, published, lastOffer
local me, crew, roster, leads, tr, cast = nil, {}, {}, {}
local q, quotes, closed, requests = {}, {}, {}, {}
local current, contact, selected, focused
local floor, min, max = math.floor, math.min, math.max
local key, num, plain, gold, clean, time, now = S.Key, S.Num, S.Plain, S.Gold, S.Clean, S.Time, S.Now
local refresh, notify, icon = S.Refresh, S.Note, S.Icon
local function go(id) S.Go(id) end
local LOW, HIGH, RITUAL, SHARD, SCROLL = 5000, 99999999, 698, 6265, 434752
local defaults = {
    price=20000, cap=8, target=100000, low=3, line="", name="", aliases="",
    channels="trade, general, services, world, lookingforgroup", adDelay=120, scrollFee=5000,
    halfHour=false, guild=false, ask=true, auto=false, skipLow=true,
    rotate=true, notice=true, public=false, scroll=false, protection=true,
    requireCrew=true, alert="", monitor=false, feeCut=40, byWork=true, inviteDelay=90,
    reply="I can summon you to {zone} for {fare}. Ready for an invite?",
    greet="Welcome {rider}! Your summon to {zone} costs {fare}. Please stay in the group.",
    advert="Summons to {zone} for {fare}. Whisper me for a spot. {wait} waiting.",
    remind="Please trade {due} to {driver} for your summon. Thank you!",
    nextLine="You're next for {zone}. Please stand by for your summon.",
    courtesy="You're all set. Thanks for riding with {driver}!", private=false,
    one=false, splitCaster=false, autoBlock=false, adReminder=false,
}
local limits = {price={LOW,HIGH},cap={1,40},target={1,HIGH},low={1,99},adDelay={60,1800},
    scrollFee={LOW,HIGH},feeCut={0,100},inviteDelay={30,300}}
local function call(fn,...)
    if type(fn) ~= "function" then return end
    local ok,a,b,c,d,e = pcall(fn,...)
    if ok then return plain(a),plain(b),plain(c),plain(d),plain(e) end
end
local function number(a)
    if type(a) == "string" and a:match("^%d+$") and #a <= 10 then a=tonumber(a) end
    local n=num(a)
    if n and n>=0 and n<=9999999999 and n==floor(n) then return n end
end
local function validName(a)
    a=plain(a)
    if type(a) ~= "string" or #a>64 or #a<2 or not a:match("^[%a\128-\255]") or a:find("[^%a\128-\255' %-%d]") then return end
    local n=clean(a,64)
    if n~="" and key(n) and n~=UNKNOWNOBJECT and n~=UNKNOWN and n~="Unknown" then return n end
end
local function who(unit)
    if unit then return validName(S.Unit(unit)) end
end
local function class(unit)
    local _,k=call(UnitClass,unit)
    return k
end
local function shards() return number(call((C_Item and C_Item.GetItemCount) or GetItemCount,SHARD)) end
local function matches(k,u)
    local name=who(u)
    return name and key(name)==k
end
local function count(t)
    local n=0
    for _ in pairs(t) do n=n+1 end
    return n
end
local function push(t,v,n)
    table.insert(t,1,v)
    while #t>n do table.remove(t) end
end
local function oldest(t,n)
    while count(t)>n do
        local k,at
        for id,v in pairs(t) do
            local stamp=type(v)=="table" and number(v.at) or nil
            if not k or (stamp or 0)<at then k,at=id,stamp or 0 end
        end
        t[k]=nil
    end
end
local function rows(t)
    local out={}
    for _,v in pairs(t) do out[#out+1]=v end
    table.sort(out,function(a,b)
        if a.at==b.at then return (a.name or "")<(b.name or "") end
        return (a.at or 0)>(b.at or 0)
    end)
    return out
end
local function stamp(at)
    return call(date,"%d %b %H:%M",at) or ""
end
local function uid(n)
    local a=""
    for i=1,n do a=a..string.char(math.random(65,90)) end
    return a
end
local function validId(s,n)
    return type(s)=="string" and #s==n and s:match("^%w+$")~=nil
end
local function placeLabel(v)
    local name=clean(v,52)
    if name==UNKNOWN or name==UNKNOWNOBJECT or name:lower()=="unknown" then return "" end
    return name
end
-- Use a precise stop only for a matching place name or a close atlas point.
-- Never infer coordinates from the centre of a zone.
local stopsByMap
local function nearbyStop(map,x,y)
    if not map or not x or not y or not S.Atlas then return end
    if not stopsByMap then
        stopsByMap={}
        for name,a in pairs(S.Atlas) do
            if a.kind=="town" or a.kind=="dungeon" then
                local places=stopsByMap[a.map] or {}
                places[name]=a
                stopsByMap[a.map]=places
            end
        end
    end
    local best,limit=nil,.0125^2
    local places=stopsByMap[map]
    if places then
        for name,a in pairs(places) do
            local d=(x-a.x)^2+(y-a.y)^2
            if d<limit then best,limit=name,d end
        end
    end
    return best
end
local function spot()
    local loc,map,x,y=S.Location(true)
    if map and (map<=0 or map~=floor(map)) then map,x,y=nil,nil,nil end
    loc=placeLabel(loc)
    if loc=="" then loc=placeLabel(S.Read(GetZoneText)) end
    local sub=placeLabel(S.Read(GetSubZoneText))
    local a=S.Atlas and S.Atlas[sub]
    if a and (a.kind=="town" or a.kind=="dungeon") and (not map or a.map==map)
        and (not x or math.abs(a.x-x)+math.abs(a.y-y)<.055) then return sub,map,x,y end
    local close=nearbyStop(map,x,y)
    if close then return close,map,x,y end
    if loc=="" and map then
        local info=S.Read(C_Map and C_Map.GetMapInfo,map)
        if type(info)=="table" then loc=placeLabel(rawget(info,"name")) end
    end
    return loc,map,x,y
end
local function forSale()
    return shift and not shift.raid and not shift.unlisted and not shift.paused and not shift.drain
end
function D.Active() return shift~=nil or #q>0 end
local function remember(name)
    local k=key(name)
    if not db.book[k] then
        oldest(db.book,249)
        db.book[k]={name=name,visits=0,total=0,at=time()}
    end
    local c=db.book[k]
    c.at=time()
    return c
end
local function member(k)
    local r=roster[k]
    if r and matches(k,r.unit) then return r.unit end
end
local function gather()
    local raid=call(IsInRaid)
    local all={}
    local n=min(number(call(GetNumGroupMembers)) or 0,raid and 40 or 5)
    for i=1,(raid and n or n-1) do
        local unit=(raid and "raid" or "party")..i
        local name=who(unit)
        if name and key(name)~=me and call(UnitIsUnit,unit,"player")~=true then
            local k=key(name)
            all[k]={name=name,unit=unit,class=class(unit),online=call(UnitIsConnected,unit)~=false,
                dead=call(UnitIsDeadOrGhost,unit)==true,near=call(CheckInteractDistance,unit,2)}
        end
    end
    roster=all
end
local function friend(k)
    return db.team[k] and member(k) and roster[k].online and not roster[k].dead
end
local function assistants()
    local n=0
    for k in pairs(db.team) do
        if friend(k) and roster[k].near==true then n=n+1 end
    end
    return n
end
function S.ClickerNeeds()
    if not shift then return end
    return max(0,2-assistants())
end
local function myProblem()
    if class("player")~="WARLOCK" then return "A Warlock must cast." end
    if call(IsPlayerSpell or IsSpellKnown,RITUAL)==false then return "Learn Ritual of Summoning first." end
    local stock=shards()
    if not stock then return "Soul Shard count unavailable. Check your bags." end
    if stock==0 then return "Out of Soul Shards." end
    if call(UnitIsDeadOrGhost,"player")==true then return "Return to life before casting." end
    return nil
end
local function nextCaster()
    local chosen,best
    local zone=shift and shift.zone or spot()
    if not myProblem() then chosen,best=me,shards() or -1 end
    for k,v in pairs(crew) do
        if friend(k) and v.untilAt>now() and v.zone==zone and not db.team[k].ignoreStation and v.role=="caster"
            and v.shards>0 and roster[k].class=="WARLOCK" and not (db.book[k] and db.book[k].block) then
            if k==db.caster then return k end
            if not chosen or db.rotate and (v.shards>best or v.shards==best and k<chosen) then
                chosen,best=k,v.shards
            end
        end
    end
    if db.caster==me and not myProblem() then return me end
    return chosen
end
local function breakReason()
    if S.OldBusy and S.OldBusy() then return "Finish your Wuber activity before driving." end
    if S.Busy() then return "In combat" end
    if call(UnitIsAFK,"player") then return "Away" end
    if call(UnitOnTaxi,"player") then return "In flight" end
    if call(UnitIsDeadOrGhost,"player") then return "Dead or ghost" end
    if call(IsInInstance) and not (shift and shift.raid) then return "Inside an instance" end
    if shift and shift.zone~=spot() then return "Location changed. Return or update the station." end
    if not nextCaster() and not (shift and shift.raid) then return myProblem() or "No caster ready." end
    if db.requireCrew and not (shift and shift.raid) and assistants()<2 then
        return "Choose two nearby crew members or allow an on-call crew."
    end
end
local function fare(proposed)
    if shift and shift.raid then return 0 end
    local amount=proposed or db.price
    if db.halfHour then
        local h,m=call(GetGameTime)
        if num(h) and num(m) and h*60+m>=980 and h*60+m<1040 then return min(amount,6700) end
    end
    return amount
end
local function publish()
    local reason=shift and breakReason()
    if shift then shift.reason=reason end
    if not forSale() or reason then
        if published then N.Offer(nil) end
        published,lastOffer=nil,nil
        return
    end
    local zone,map,x,y=spot()
    local slots=max(0,(db.one and 1 or db.cap)-#q)
    local price=fare()
    local caster=nextCaster()
    local threat=(shift.dangerUntil or 0)>now() and shift.threat or nil
    local tag=table.concat({zone,price,#q,slots,threat or 0,db.name,db.line,caster or "",
        assistants(),tostring(db.private),tostring(db.guild),floor((x or 0)*100),floor((y or 0)*100)},"/")
    if tag==lastOffer then return end
    local offer={dest=zone,map=map,x=x,y=y,price=price,fare=price,queue=#q,seats=slots,
        state=slots>0 and "open" or "busy",note=db.line,service=db.name~="" and db.name or nil,
        team=min(3,1+assistants()),danger=threat,showPass=db.private,guildHouse=db.guild,
        dangerSecs=threat and max(0,floor(shift.dangerUntil-now())) or 0,onCall=assistants()<2,
        summoner=caster~=me and roster[caster] and roster[caster].name or nil,
        avgSummon=shift.rides>=3 and floor(shift.elapsed/shift.rides) or nil}
    if N.Offer(offer)==false then
        if not shift.failed then notify("Listing could not be sent. Check Network.") end
        published,lastOffer=nil,nil
        shift.failed=true
        return
    end
    shift.failed=nil
    published,lastOffer=true,tag
    quotes[price]=now()+150
end
function D.CanAdvertise(d)
    -- Provider beacons have a separate owner and no local shift.
    return not shift or forSale() and d.dest==shift.zone and d.price==fare() and not breakReason()
end
for _,event in ipairs({"ZONE_CHANGED","ZONE_CHANGED_NEW_AREA","ZONE_CHANGED_INDOORS","PLAYER_ENTERING_WORLD"}) do
    S.On(event,function()
        if shift then publish() end
        if S.Current()=="drive" or S.Current()=="stops" then refresh() end
    end)
end
local function tell(r,status,detail)
    if not r.remote or r.cancelled then return true end
    local ok=N.Answer(r,status,detail)
    if ok==false then r.delivery="No delivery confirmation. Check Network." else r.delivery=nil end
    return ok~=false
end
local function notifyPhase(r,phase)
    if r.remote and S.Ritual then S.Ritual(r,phase,r.taps or 0,2,r.caster or S.Name(),shift and shift.threat) end
end
local function find(k,id)
    for i,r in ipairs(q) do if r.key==k and (not id or r.id==id) then return r,i end end
end
local function live(r)
    return r and find(r.key,r.id)==r
end
local function due(r)
    return max(0,r.price-r.paid)
end
local function position()
    for i,r in ipairs(q) do
        if r.accepted and r.position~=i and r.state=="Booked" then tell(r,"queued",i) end
        r.position=i
    end
    publish()
    refresh()
end
local function update(r,state)
    if not live(r) then return end
    if r.state~=state then r.state=state r.changed=now() end
    refresh()
end
local function log(item)
    push(db.log,item,240)
end
local function requestDetail(r)
    current=r
    go("ticket")
end
local function crewWork(name,role)
    if not shift then return end
    local k=key(name)
    local m=shift.work[k] or {name=name,cast=0,help=0}
    m[role]=m[role]+1
    shift.work[k]=m
end
local function finish(r,why)
    if not live(r) then return end
    local _,index=find(r.key,r.id)
    if not r.arrived and r.casterKey and r.casterKey~=me and friend(r.casterKey) then
        N.Post("DRSTOP",r.caster,r.id,r.name)
    end
    if r.captain and friend(key(r.captain)) then
        N.Post("DRCAST",r.captain,r.id,r.name,r.arrived and "arrival" or "withdraw")
    end
    if tr and tr.row==r then tr=nil end
    if cast and cast.row==r then cast=nil end
    local paid=r.paid
    local c=remember(r.name)
    c.total=(number(c.total) or 0)+paid
    c.dest=r.dest
    if r.arrived then
        c.visits=(number(c.visits) or 0)+1
        if shift then
            shift.rides=shift.rides+1
            shift.elapsed=shift.elapsed+max(0,(r.arrivalTime or time())-r.at)
        end
        if due(r)>0 then
            local old=db.debts[r.key]
            oldest(db.debts,99)
            db.debts[r.key]={name=r.name,due=due(r)+(old and old.due or 0),at=time()}
            if db.autoBlock then c.block=true end
        end
        tell(r,"done")
    elseif r.accepted then
        tell(r,"cancelled")
    else
        tell(r,"declined","declined")
    end
    local total={kind=why,at=time(),tradeAt=r.tradeAt,pending=r.portalUntil and r.portalUntil>now(),name=r.name,id=r.id,fare=r.price,paid=paid,
        dest=r.dest,source=r.source,traded=r.traded,arrived=r.arrived,casts=r.tries,verified=r.verified,
        tip=max(0,paid-r.price),rating=r.rating}
    log(total)
    if r.remote then
        oldest(closed,99)
        closed[r.key.."/"..r.id]=total
    end
    S.Record(r.raid and "Raid" or "Drive",r.name,r.dest,paid,why,r.arrived~=nil and r.arrived~=false)
    table.remove(q,index)
    position()
    if #q==0 and shift and shift.drain then D.Stop() end
end
local function confirmArrival(r,how)
    if not live(r) or r.arrived or not r.accepted then return end
    r.arrived=how
    r.arrivalTime=time()
    if r.voucherTaken and db.credits[r.voucher] then db.credits[r.voucher].state="Used" end
    update(r,"Arrived")
    if cast and cast.row==r then cast=nil end
    tell(r,"arrived")
    if due(r)==0 then
        if r.price==0 then tell(r,"gift") else tell(r,"paid") end
        finish(r,r.price==0 and "Free ride" or "Paid")
    else
        notify(r.name.." arrived. "..gold(due(r)).." due.")
    end
end
local function payment(r,amount,how)
    if not live(r) or not r.accepted or not amount or amount<1 or due(r)==0 or r.raid then return end
    r.paid=r.paid+amount
    if how=="Trade" then r.traded=(r.traded or 0)+amount r.tradeAt=time() end
    local tip=max(0,r.paid-r.price)
    if shift then
        shift.copper=shift.copper+amount
        shift.tips=shift.tips+tip
        if tip>0 then shift.streak=shift.streak+1 end
    end
    notify(how.." from "..r.name.." • "..gold(amount)..(tip>0 and " • Tip "..gold(tip) or ""))
    if S.Bell then S.Bell.Ring("Payment recorded") end
    if r.arrived and due(r)==0 then
        tell(r,"paid")
        finish(r,"Paid")
    else
        refresh()
    end
end
local function approve(r)
    if not live(r) or r.accepted then return end
    if not shift or shift.paused or (not shift.raid and breakReason()) then return notify("Resume service before accepting.") end
    if r.remote and now()-r.changed>=40 then finish(r,"Expired") return notify("Request timed out.") end
    local c=db.book[r.key]
    if c and c.block or (S.IsBlocked and S.IsBlocked(r.name)) then return notify("This customer is blocked.") end
    if not tell(r,"accepted",60*max(1,r.position or 1)) then return notify("Could not send acceptance.") end
    r.accepted=true
    update(r,"Booked")
    if r.position and r.position>1 then tell(r,"queued",r.position) end
    notifyPhase(r,"q")
end
local function admit(req,source)
    if not db or type(req)~="table" or not validName(req.name) or not validId(req.id,6) then return end
    local k=key(req.name)
    local remote=not source
    local function reject(code)
        if remote then N.Answer(req,"declined",code) else notify("Booking refused • "..code) end
    end
    if not k or k==me then return end
    if closed[k.."/"..req.id] then return reject("closed") end
    local existing=find(k)
    if existing then
        if existing.id~=req.id then return reject("busy") end
        if existing.accepted and now()-(existing.ack or 0)>8 then
            existing.ack=now()
            tell(existing,"accepted",60)
        end
        return existing
    end
    if not shift or shift.paused or shift.drain or shift.raid and source~="Raid"
        or remote and (not published or breakReason()) then return reject("closed") end
    if db.book[k] and db.book[k].block or db.team[k] or S.IsBlocked and S.IsBlocked(req.name) then return reject("blocked") end
    if #q>=(shift.raid and 40 or db.one and 1 or db.cap) then return reject("full") end
    local zone=clean(req.dest,52)
    if zone:lower()~=shift.zone:lower() then return reject("closed") end
    local raw=number(req.price)
    local currentPrice=fare()
    if not raw or raw>HIGH or remote and (raw<LOW or raw<currentPrice and (quotes[raw] or 0)<now()) then
        return reject("price")
    end
    local locked=source and raw or min(raw,currentPrice)
    local r={id=req.id,name=req.name,key=k,dest=shift.zone,price=locked,fare=locked,paid=0,at=time(),
        state="Request",tries=0,changed=now(),source=source or req.source,remote=remote,
        raid=shift.raid,position=#q+1,ack=now(),eta=60*(#q+1)}
    local u=member(k)
    local guild=call(GetGuildInfo,"player")
    if db.guild and u and guild and guild==call(GetGuildInfo,u) then r.price=0 r.gift=true end
    local credit=validId(req.voucher,8) and db.credits[req.voucher]
    if credit and credit.state=="Active" and credit.expires>time() and key(credit.name)==k and r.price>0 then
        r.voucher=req.voucher
        r.voucherTaken=true
        r.price=max(0,r.price-credit.cover)
    end
    q[#q+1]=r
    shift.asks=shift.asks+1
    for i=#leads,1,-1 do if key(leads[i].name)==k then table.remove(leads,i) end end
    if remote and db.notice then notify("New request • "..r.name.." • "..gold(r.price)) end
    if db.alert~="" and db.monitor and remote then
        if S.Bell then S.Bell.Ring("New request",true) else N.Post("DRBELL",db.alert,tostring(#q)) end
    end
    if not remote or db.auto then approve(r) end
    position()
    return r
end
local function manual(name,source,price)
    name=validName(name)
    if not name or not shift then return notify("Choose a valid player during an active shift.") end
    local r=admit({name=name,id=uid(6),price=price or fare(),dest=shift.zone},source or "Manual")
    if r then requestDetail(r) end
    return r
end
S.On("REQUEST",function(r)
    if not (S.ProviderActive and S.ProviderActive()) then admit(r) end
end)
S.On("CANCEL",function(name,id)
    local r=find(key(name),id)
    if not r then return end
    if r.arrived or r.paid>0 or r.tries>0 then
        r.cancelled=true
        notify(r.name.." cancelled. Review the booking before closing it.")
        refresh()
    else
        r.remote=false
        finish(r,"Cancelled")
    end
end)
S.On("RATING",function(name,id,stars)
    local v=number(stars)
    if not db or not v or v<1 or v>5 then return end
    local k=key(name)
    local r=find(k,id) or closed[k.."/"..id]
    if r and r.arrived and not r.rating and (r.remote or r.source=="Soulber" or r.source=="Wuber") then
        r.rating=v
        refresh()
    end
end)
S.On("SUMMON_ACCEPTED",function(name,id)
    local r=find(key(name),id)
    if r and r.remote and r.accepted and not r.arrived and not r.cancelled and (r.tries or 0)>0 then
        r.riderAccepted=true
        refresh()
    end
end)
S.On("ARRIVAL",function(name,id)
    local k=key(name)
    local r=find(k,id) or closed[k.."/"..id]
    if not r or r.verified or (r.tries or r.casts or 0)<1 or r.raid then return end
    if not live(r) and not r.arrived then return end
    r.verified=true
    db.verified=db.verified+1
    S.Emit("ENDORSED",k)
    confirmArrival(r,"Rider report")
    refresh()
end)
-- Only a matched, money-only, completed trade can create a verified receipt.
do
    local function offered()
        if not tr or tr.closed then return end
        local buyer=who("NPC")
        if not buyer or key(buyer)~=tr.row.key then tr.amount=nil return end
        local m=number(call(GetTargetTradeMoney))
        if not m or m==0 or number(call(GetPlayerTradeMoney))~=0 then tr.amount=nil return end
        for _,fn in ipairs({"GetTradePlayerItemInfo","GetTradeTargetItemInfo"}) do
            local inspect=_G[fn]
            if type(inspect)~="function" then tr.amount=nil return end
            for i=1,(MAX_TRADABLE_ITEMS or 6) do
                local ok,item=pcall(inspect,i)
                if not ok or (issecretvalue and issecretvalue(item)) or item~=nil then tr.amount=nil return end
            end
        end
        tr.amount=m
        refresh()
    end
    local function settle()
        if not tr or not tr.complete then return end
        local obj=tr
        local wallet=number(call(GetMoney))
        if not obj.amount or not obj.wallet or not wallet or wallet-obj.wallet~=obj.amount then return end
        tr=nil
        payment(obj.row,obj.amount,"Trade")
    end
    S.On("TRADE_SHOW",function()
        tr=nil
        if not shift or shift.raid or #q==0 then return end
        local name=who("NPC")
        local r=name and find(key(name))
        if r and r.accepted and due(r)>0 then
            tr={row=r,wallet=number(call(GetMoney)),started=now()}
            offered()
        end
    end)
    for _,ev in ipairs({"TRADE_MONEY_CHANGED","PLAYER_TRADE_MONEY","TRADE_TARGET_ITEM_CHANGED",
                         "TRADE_PLAYER_ITEM_CHANGED","TRADE_ACCEPT_UPDATE","TRADE_UPDATE"}) do
        S.On(ev,offered)
    end
    S.On("TRADE_CLOSED",function() if tr then tr.closed=now() settle() end end)
    S.On("TRADE_REQUEST_CANCEL",function() tr=nil end)
    S.On("PLAYER_MONEY",settle)
    S.On("UI_INFO_MESSAGE",function(_,msg)
        msg=plain(msg)
        if tr and type(msg)=="string" and msg==ERR_TRADE_COMPLETE then
            tr.complete=true
            tr.closed=tr.closed or now()
            settle()
        end
    end)
    S.On("UI_ERROR_MESSAGE",function(_,msg)
        msg=plain(msg)
        if tr and type(msg)=="string" and (msg==ERR_TRADE_CANCELLED or msg==ERR_TRADE_TOO_FAR or msg==ERR_TRADE_BAG_FULL) then tr=nil end
    end)
    function D.CheckTrade(t)
        if not tr then return end
        if tr.closed and t-tr.closed>4 or t-tr.started>300 then
            if tr.complete then notify("Trade amount unconfirmed. Check your wallet and record it by hand.") end
            tr=nil
            refresh()
        end
    end
    local function readMail()
        if not db or not next(db.debts) or type(GetInboxHeaderInfo)~="function" then return end
        local seen={}
        for i=1,min(number(call(GetInboxNumItems)) or 0,100) do
            local ok,_,_,name,_,money,cod=pcall(GetInboxHeaderInfo,i)
            name=ok and validName(name)
            money=number(plain(money))
            local k=name and key(name)
            if k and db.debts[k] and money and money>0 and number(plain(cod))==0 then
                seen[k]=(seen[k] or 0)+money
            end
        end
        for k,v in pairs(seen) do
            local d=db.debts[k]
            if d.seen~=v then notify("Mail from "..d.name.." • "..gold(v).." • Verify before settling.") end
            d.seen=v
            d.mailAt=time()
        end
        refresh()
    end
    S.On("MAIL_SHOW",readMail)
    S.On("MAIL_INBOX_UPDATE",readMail)
end

-- Crew traffic is opt-in and scoped to a sender still in this group.
local function post(kind,to,...)
    return N.Post("DR"..kind,to,...)
end
local function signal(kind,...)
    local n=0
    for k,c in pairs(crew) do
        if n<5 and c.untilAt>now() and friend(k) then
            post(kind,c.name,...)
            n=n+1
        end
    end
end
-- A station is always staffed by a real member standing in that zone.
-- Presence is shared with selected group members. Requests and spell casts
-- stay on the appropriate client. No client publishes another player's fare.
local Hub={pending={},mirrors={},pulls={},nextSync={},changes={},epoch=uid(6),seq=0}
local pulseAt=0
local function trusted(k)
    return friend(k) and crew[k] and crew[k].untilAt>now() and not (db.book[k] and db.book[k].block)
end
local function stationOpen(k)
    local c=crew[k]
    return trusted(k) and c.status=="open" and c.zone~="" and c.fare and c.fare>=LOW and
        not db.team[k].ignoreStation and (c.seats or 0)>0
end
local function stateCode()
    if not shift then return "off" end
    if shift.drain then return "ending" end
    if shift.paused or shift.reason then return "paused" end
    if shift.raid then return "raid" end
    if shift.unlisted then return "private" end
    if not published then return "off" end
    if #q>=(db.one and 1 or db.cap) then return "full" end
    return "open"
end
local function pulse(name)
    local k=key(name)
    if not db.team[k] or not friend(k) or db.book[k] and db.book[k].block then return end
    local zone=spot()
    local status=stateCode()
    local sharing=db.team[k].share==true
    Hub.seq=Hub.seq+1
    return post("HERE",name,(not myProblem()) and "caster" or "helper",tostring(shards() or 0),zone,
        status,published and fare() or 0,#q,published and max(0,(db.one and 1 or db.cap)-#q) or 0,
        assistants(),sharing and "1" or "0",Hub.epoch,Hub.seq)
end
function Hub.receivePresence(k,from,f)
    local old=crew[k]
    local epoch,seq=f[10],number(f[11])
    if old and old.epoch and old.epoch==epoch and old.seq and seq and seq<=old.seq then return end
    local liveState={off=true,ending=true,paused=true,raid=true,private=true,full=true,open=true}
    local state=liveState[f[4]] and f[4] or "off"
    local charge=number(f[5])
    if charge and charge>HIGH then charge=nil end
    local c={name=from,role=f[1],shards=min(number(f[2]) or 0,999),untilAt=now()+65,
        zone=clean(f[3],52),status=state,fare=charge,waiting=min(40,number(f[6]) or 0),
        seats=min(40,number(f[7]) or 0),nearby=min(8,number(f[8]) or 0),share=f[9]=="1",
        epoch=validId(epoch,6) and epoch or nil,seq=seq}
    crew[k]=c
    if not old or old.untilAt<now() or old.epoch~=c.epoch or old.zone~=c.zone or not c.share or state=="off" then
        Hub.mirrors[k],Hub.pulls[k]=nil,nil
    end
    if not old or old.untilAt<now() then pulse(from) end
    refresh()
end
function Hub.stations()
    local list={}
    for k,c in pairs(crew) do
        if trusted(k) and c.zone~="" then list[#list+1]=c end
    end
    table.sort(list,function(a,b)
        if a.zone~=b.zone then return a.zone<b.zone end
        if a.status~=b.status then return a.status=="open" or b.status~="open" and a.status<b.status end
        return a.name<b.name
    end)
    return list
end
function Hub.shareRequest(k,offset)
    local c=crew[k]
    if not trusted(k) or not c.share or c.status=="off" then return notify("No queue is shared by this station.") end
    if (Hub.nextSync[k] or 0)>now() then return notify("Wait a moment before refreshing this queue.") end
    local token=uid(6)
    if not post("SYNC",c.name,token,offset) then return notify("Queue request could not be sent.") end
    Hub.nextSync[k]=now()+5
    Hub.pulls[k]={token=token,at=now(),start=offset,epoch=c.epoch}
    Hub.mirrors[k]=nil
    refresh()
end
function Hub.read(k,from,kind,f)
    if not trusted(k) then return end
    local c=crew[k]
    local token=f[1]
    if kind=="DRUNLINK" then
        crew[k],Hub.pulls[k],Hub.mirrors[k]=nil,nil,nil
        refresh()
        return
    end
    if not validId(token,6) then return end
    if kind=="DRSYNC" then
        local index=number(f[2])
        local m=db.team[k]
        if not m.share or not shift or not index or index<1 or index>40 or (Hub.changes[k] or 0)>now() then return end
        Hub.changes[k]=now()+5
        -- Four entries per pull. An incomplete reply is labelled as such.
        if not post("HEAD",from,token,#q,index,Hub.epoch) then return end
        for i=index,min(index+3,#q) do
            local r=q[i]
            post("ROW",from,token,i,r.id,r.name,r.dest,r.state,r.price,r.caster or "")
        end
    elseif kind=="DRHEAD" or kind=="DRROW" then
        local pull=Hub.pulls[k]
        if not pull or pull.token~=token or now()-pull.at>18 or not c.share or c.epoch~=pull.epoch then return end
        local i=number(f[2])
        if not i or i>40 then return end
        local pages=Hub.mirrors[k] or {entries={},start=pull.start,at=now()}
        if kind=="DRHEAD" then
            if number(f[3])~=pull.start or f[4]~=c.epoch then return end
            pages.total=i
        else
            if i<pull.start or i>pull.start+3 or not validId(f[3],6) or not validName(f[4]) then return end
            local price=number(f[7])
            if not price or price>HIGH then return end
            pages.entries[i]={id=f[3],name=f[4],zone=clean(f[5],52),state=clean(f[6],25),fare=price,caster=validName(f[8])}
        end
        Hub.mirrors[k]=pages
        refresh()
    elseif kind=="DRLEAD" then
        local name=validName(f[2])
        local rider=name and key(name)
        if not name or rider==me or rider==k or db.team[rider] or db.team[k].ignoreStation or
            (db.book[rider] and (db.book[rider].block or db.book[rider].mute)) or (S.IsBlocked and S.IsBlocked(name)) then return end
        if (Hub.changes["lead/"..k] or 0)>now() then return end
        Hub.changes["lead/"..k]=now()+8
        if stateCode()~="open" or shift.zone~=f[3] or number(f[4])~=fare() or breakReason() or find(rider) then
            post("LINK",from,token,"busy")
            return
        end
        for _,v in ipairs(leads) do if key(v.name)==rider then post("LINK",from,token,"seen") return end end
        local lead={name=name,line="Referred by "..from..". Confirm destination and fare directly.",
            at=now(),match="Referral",why=shift.zone.." • "..gold(fare()),source="Crew",origin=from,
            transfer=token,quoted=fare(),dest=shift.zone}
        push(leads,lead,24)
        post("LINK",from,token,"review")
        if db.notice then notify(from.." referred "..name.." to your station.") end
        refresh()
    elseif kind=="DRLINK" then
        local v=Hub.pending[token]
        local status={busy="Unavailable",seen="Already known",review="Under review",taken="Booked at station",no="Declined"}
        if not v or v.peer~=k or now()-v.at>240 or not status[f[2]] then return end
        if v.state=="taken" or v.state=="no" or v.state=="busy" then return end
        v.state=f[2]
        v.label=status[v.state]
        notify(from.." • "..v.label.." • "..v.name)
        refresh()
    elseif kind=="DRSTOP" and validName(f[2]) then
        local rider=key(f[2])
        local r=find(rider,token)
        if r and r.captain and key(r.captain)==k and not r.arrived and not r.cancelled then
            r.cancelled=true
            notify("Captain withdrew "..r.name..". Check any active summon.")
            refresh()
        end
        if Hub.jobs[k] and Hub.jobs[k].id==token and key(Hub.jobs[k].name)==rider then Hub.jobs[k]=nil refresh() end
    end
end
function Hub.forward(name,c,lead)
    local k=key(c.name)
    local zone,price=c.zone,c.fare
    if not validName(name) or not stationOpen(k) or key(name)==me or key(name)==k or db.team[key(name)] then
        return notify("Choose a rider and an open destination.")
    end
    S.Confirm("Share "..name.."'s name with "..c.name.." for "..zone.." at "..gold(price).."? No chat text is shared.",function()
        if not stationOpen(k) or crew[k].zone~=zone or crew[k].fare~=price or find(key(name))
            or (lead and now()-lead.at>=240) or (db.book[key(name)] and db.book[key(name)].block) then
            return notify("Rider or station changed. Check again.")
        end
        for _,v in pairs(Hub.pending) do
            if key(name)==key(v.name) and now()-v.at<120 and v.state~="no" and v.state~="busy" then
                return notify("This rider already has a pending referral.")
            end
        end
        local token=uid(6)
        if not post("LEAD",c.name,token,name,zone,price) then return notify("Could not send this referral.") end
        local v={name=name,peer=k,station=zone,at=now(),label="Awaiting reply"}
        Hub.pending[token]=v
        if lead then lead.handoff=v end
        oldest(Hub.pending,16)
        refresh()
    end)
end
Hub.jobs={}
function Hub.tick(t)
    local active=false
    for k,v in pairs(Hub.pending) do if t-v.at>240 then Hub.pending[k]=nil active=true end end
    for k,v in pairs(Hub.jobs) do
        if t-v.at>40 or not trusted(k) then Hub.jobs[k]=nil active=true end
    end
    for k,v in pairs(Hub.pulls) do if t-v.at>18 then Hub.pulls[k]=nil active=true end end
    for k,v in pairs(Hub.mirrors) do if t-v.at>45 or not trusted(k) then Hub.mirrors[k]=nil active=true end end
    for k,v in pairs(crew) do if t>v.untilAt or not db.team[k] then crew[k]=nil active=true end end
    for k,v in pairs(Hub.nextSync) do if t>v then Hub.nextSync[k]=nil end end
    for k,v in pairs(Hub.changes) do if t>v then Hub.changes[k]=nil end end
    local status=stateCode()..":"..#q..":"..fare()
    if status~=Hub.last and t>=(Hub.changedAt or 0) then
        Hub.last=status
        Hub.changedAt=t+8
        pulseAt=0
    end
    if active then refresh() end
end
local function invite(name)
    if S.Busy() then return notify("Invites are unavailable in combat.") end
    local k=key(name)
    if not validName(name) or k==me or member(k) or db.book[k] and db.book[k].block then
        return notify("Check the name, group and block list.")
    end
    local n=number(call(GetNumGroupMembers)) or 0
    if n>=((call(IsInRaid) and 40) or 5) then return notify("Group is full.") end
    if n>0 and call(UnitIsGroupLeader,"player")==false and not call(UnitIsGroupAssistant,"player") then
        return notify("Ask a group leader to invite "..name..".")
    end
    local fn=(C_PartyInfo and C_PartyInfo.InviteUnit) or InviteUnit
    if type(fn)~="function" then return notify("Use the group menu to invite "..name..".") end
    local ok,result=pcall(fn,name)
    if not ok or plain(result)==false then return notify("Invitation refused. Use the group menu.") end
    return true
end
function S.Enlist(name)
    if not db or not validName(name) or find(key(name)) or count(db.team)>=8 or (S.IsBlocked and S.IsBlocked(name))
        or db.book[key(name)] and db.book[key(name)].block then
        notify("Check the crew list before adding this player.")
        return false
    end
    local k=key(name)
    if not member(k) and not invite(name) then return false end
    db.team[k]={name=name,at=time()}
    if member(k) then pulse(name) end
    refresh()
    return true
end
local function summonState(u)
    local id=number(call(C_IncomingSummon and C_IncomingSummon.IncomingSummonStatus,u))
    local codes=Enum and Enum.SummonStatus or {}
    if id==(codes.Pending or 1) then return "Pending" end
    if id==(codes.Accepted or 2) then return "Travelling" end
    if id==(codes.Declined or 3) then return "Declined" end
end
local function permission(r,u)
    if not live(r) or not r.accepted or r.arrived or r.cancelled or r.hop then return false,"This ticket has changed." end
    if not shift or shift.paused or S.Busy() then return false,"Service is paused." end
    if not u or not matches(r.key,u) or not member(r.key) then return false,"Wait for this rider to join." end
    if r.state=="Check summon" then return false,"Resolve the previous attempt first." end
    if r.casterKey and r.casterKey~=me and (r.claimUntil or 0)>now() then return false,"Another caster has this rider." end
    if r.captain then
        local k=key(r.captain)
        if not trusted(k) or db.team[k].ignoreStation or crew[k].zone~=shift.zone or (r.assignedUntil or 0)<=now() then
            return false,"Ask the captain for a fresh assignment."
        end
    end
    if call(UnitIsDeadOrGhost,u) or call(UnitIsConnected,u)==false then return false,"The rider is dead or offline." end
    if call(CheckInteractDistance,u,2)==true then return false,"The rider is already nearby." end
    if cast or call(UnitCastingInfo,"player") or call(UnitChannelInfo,"player") then return false,"A cast is in progress." end
    local blocker=myProblem() or breakReason()
    if blocker then return false,blocker end
    if summonState(u)=="Pending" or (r.portalUntil or 0)>now() then return false,"A summon is already pending." end
    if C_Spell and C_Spell.IsSpellUsable and call(C_Spell.IsSpellUsable,RITUAL)==false then return false,"Ritual is unavailable." end
    return true
end
local function handleCast(r,guid,remote)
    if not live(r) or not r.accepted or r.arrived or r.hop then return end
    if not remote then cast={row=r,guid=guid,at=now()} end
    r.caster=remote or S.Name()
    r.casterKey=key(r.caster)
    r.claimUntil=now()+45
    r.tries=r.tries+1
    r.taps,r.helpers=0,{}
    update(r,"Casting")
    tell(r,"summoning")
    notifyPhase(r,"c")
    if not remote and r.captain and trusted(key(r.captain)) then post("CAST",r.captain,r.id,r.name,"start") end
    if not remote then signal("CAST",r.id,r.name,"help") end
end
local function castChanged(r,success)
    if not live(r) or r.arrived then return end
    if cast and cast.row==r then cast=nil end
    if success then
        if r.portalUntil then return end
        r.portalUntil=now()+180
        r.claimUntil=r.portalUntil
        update(r,"Pending")
        tell(r,"portal")
        notifyPhase(r,"s")
        crewWork(r.caster or S.Name(),"cast")
        for _,helper in pairs(r.helpers or {}) do crewWork(helper,"help") end
    else
        r.portalUntil,r.casterKey,r.claimUntil=nil,nil,nil
        update(r,"Retry")
        tell(r,"failed")
        notifyPhase(r,"f")
    end
    if r.captain and trusted(key(r.captain)) then post("CAST",r.captain,r.id,r.name,success and "sent" or "failed") end
end
local function sameCast(unit,guid,id)
    return cast and plain(unit)=="player" and num(id)==RITUAL and (not cast.guid or plain(guid)==cast.guid)
end
S.On("UNIT_SPELLCAST_SENT",function(unit,target,guid,id)
    if not shift or shift.paused or plain(unit)~="player" or num(id)~=RITUAL or cast then return end
    target=validName(target)
    local r=target and find(key(target))
    if not r or not member(r.key) or r.cancelled or r.portalUntil then return end
    handleCast(r,plain(guid))
end)
S.On("UNIT_SPELLCAST_START",function(unit,guid,id)
    if sameCast(unit,guid,id) then notifyPhase(cast.row,"t") end
end)
S.On("UNIT_SPELLCAST_CHANNEL_START",function(unit,guid,id)
    if sameCast(unit,guid,id) then
        cast.channel=true
        update(cast.row,"Clickers needed")
        notifyPhase(cast.row,"w")
    end
end)
S.On("UNIT_SPELLCAST_CHANNEL_STOP",function(unit,guid,id)
    if sameCast(unit,guid,id) then cast.stopped=now() end
end)
S.On("UNIT_SPELLCAST_SUCCEEDED",function(unit,guid,id)
    if sameCast(unit,guid,id) then
        -- A channel starting can trigger success before anyone has clicked.
        cast.success=now()
    elseif shift and db.protection and num(id)==SCROLL and type(plain(unit))=="string" then
        local name=who(unit)
        local r=name and find(key(name))
        if r and not r.hop and member(r.key) and not r.arrived then
            r.scrollWarning=true
            notify(name.." used a travel scroll. Check the booking.")
            refresh()
        end
    end
end)
for _,ev in ipairs({"UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_INTERRUPTED"}) do
    S.On(ev,function(unit,guid,id)
        if sameCast(unit,guid,id) then castChanged(cast.row,false) end
    end)
end
local function monitorRow(r,t)
    if not live(r) then return end
    local u=member(r.key)
    if not r.accepted then
        if t-r.changed>=(r.remote and 40 or 90) then finish(r,"Expired") end
        return
    end
    if r.arrived then return end
    if r.state=="Assigned" and t>(r.claimUntil or 0) then
        r.casterKey,r.caster,r.claimUntil=nil,nil,nil
        update(r,"In group")
    end
    if not u then
        if r.state=="Invited" and t-r.changed>db.inviteDelay then update(r,"No reply") end
        if r.state=="Invited" and r.invitedAt and t-r.invitedAt>=15 and not r.canRetry then r.canRetry=true refresh() end
        if r.joined and not r.left then
            r.left=true
            notify(r.name.." left the group.")
            refresh()
        end
        return
    end
    if not r.joined or r.left then
        r.joined=true
        r.left=nil
        update(r,"In group")
        if db.guild and not r.voucherTaken and r.paid==0 then
            local guild=call(GetGuildInfo,"player")
            if guild and guild==call(GetGuildInfo,u) then
                r.gift=true
                r.price=0
                tell(r,"gift")
            end
        end
    end
    local status=summonState(u)
    if r.tries>0 and (r.state=="Casting" or r.state=="Clickers needed" or r.state=="Check summon" or r.portalUntil) then
        if status=="Pending" or status=="Travelling" then
            if not r.portalUntil then castChanged(r,true) end
            if r.state~=status then update(r,status) end
        elseif status=="Declined" and r.portalUntil or r.portalUntil and t>r.portalUntil then
            castChanged(r,false)
        end
    end
    local close=call(CheckInteractDistance,u,2)
    if close==false then r.distant=true end
    if close==true and r.distant and (r.portalUntil or r.hop) and not r.scrollWarning then
        confirmArrival(r,"Group distance")
    end
end
S.On("NAME_PLATE_UNIT_ADDED",function(unit)
    if not shift or type(plain(unit))~="string" then return end
    if call(UnitIsPlayer,unit) and call(UnitCanAttack,"player",unit) then
        shift.dangerUntil=now()+25
        shift.threat=S.Busy() and 2 or 1
    end
end)
S.On("PLAYER_REGEN_DISABLED",function()
    if shift and (shift.dangerUntil or 0)>now() then shift.threat=2 shift.dangerUntil=now()+45 end
    if shift then publish() end
end)
S.On("GROUP_ROSTER_UPDATE",function()
    if db then gather() if shift then publish() end refresh() end
end)
S.On("BAG_UPDATE_DELAYED",function()
    if not shift then
        if S.Current()=="drive" then refresh() end
        return
    end
    local n=shards()
    if n and n<=db.low and n~=(shift.shards or -1) and class("player")=="WARLOCK" then
        notify("Soul Shards remaining • "..n)
    end
    shift.shards=n
    publish()
    refresh()
end)
-- Credits are offers in a local ledger. No item, trade or mail is sent here.
local function aux(r,kind,...)
    return N.Post(r.source=="Wuber" and kind or "DR"..kind,r.name,...)
end
local function currentCredit(v)
    return v and v.expires>time() and (v.state=="Active" or v.state=="Offered" and time()-v.at<1800)
end
function D.Voucher(name)
    if db then
        local v=db.tickets[key(name)]
        if currentCredit(v) and v.state=="Active" and not v.hold then return v.id,v.cover end
    end
    return "",0
end
local function eligible(e)
    if not e or e.credit or e.arrived or e.pending or not e.tradeAt or time()-e.tradeAt>=1800 or
        e.fare<1 or (e.traded or 0)<e.fare or not (e.source=="Soulber" or e.source=="Wuber") then return false end
    local n=0
    for _,v in pairs(db.credits) do
        if key(v.name)==key(e.name) and currentCredit(v) then return false end
        if time()-v.at<86400 and (currentCredit(v) or v.state=="Used") then n=n+1 end
    end
    return n<3
end
local function issue(e)
    if not eligible(e) then return notify("This trip is no longer eligible.") end
    local id=uid(8)
    if db.credits[id] then return notify("Try again.") end
    local expires=time()+604800
    if not aux(e,"V","give",e.id,id,tostring(expires),tostring(e.fare),clean(db.name,32)) then
        return notify("The credit could not be sent.")
    end
    e.credit=id
    db.credits[id]={name=e.name,id=id,ride=e.id,state="Offered",at=time(),expires=expires,cover=e.fare,source=e.source}
    oldest(db.credits,32)
    refresh()
end
local function settleCredit(v,yes)
    if db.tickets[key(v.name)]~=v or v.state~="Offered" or not currentCredit(v) then return end
    if not aux(v,"V",yes and "ok" or "no",v.id) then return notify("No reply sent.") end
    v.state=yes and "Active" or "Declined"
    refresh()
end
local lastRide,hop,waitingHelp
S.On("RIDE",function(r)
    if not db or type(r)~="table" or not validName(r.name) then return end
    if r.state=="done" or r.state=="arrived" then
        local v=db.tickets[key(r.name)]
        if v and v.state=="Active" and r.voucherTaken and r.voucher==v.id then v.state="Used" end
    end
    lastRide={name=r.name,id=r.id,source=r.source,at=time(),state=r.state}
end)
local function voucherMessage(k,from,f,source)
    local op,id=f[1],f[2]
    if op=="ask" and validId(id,6) then
        local row=closed[k.."/"..id]
        if eligible(row) and not row.asked then
            row.asked=true
            notify(from.." requested a raincheck. See the ledger.")
        end
    elseif op=="give" and validId(id,6) and validId(f[3],8) then
        local e,amount=number(f[4]),number(f[5])
        if not lastRide or key(lastRide.name)~=k or lastRide.id~=id or time()-lastRide.at>1800 or
            not e or e<=time() or e>time()+604900 or not amount or amount<1 or amount>HIGH then return end
        if currentCredit(db.tickets[k]) then return end
        db.tickets[k]={id=f[3],name=from,cover=amount,state="Offered",expires=e,source=source,at=time()}
        oldest(db.tickets,20)
        notify("Raincheck from "..from..". Open Credits to review.")
    elseif validId(id,8) then
        local v=db.credits[id]
        if v and key(v.name)==k and currentCredit(v) and v.state=="Offered" then
            if op=="ok" then v.state="Active" elseif op=="no" then v.state="Declined" end
        end
        if op=="void" and db.tickets[k] and db.tickets[k].id==id then db.tickets[k].state="Void" end
    end
    refresh()
end
local function hopMessage(k,from,f,source)
    local op,id,fee=f[1],f[2],number(f[3])
    if not validId(id,6) then return end
    if op=="ask" and db.scroll and forSale() and published and not breakReason() and call(IsResting)
        and f[4]=="MAGE" and fee and fee>=db.scrollFee and fee<=HIGH and not find(k) then
        local req={id=id,name=from,price=fee,dest=shift.zone,source=source}
        local r=admit(req,"Scroll")
        if r then
            r.hop=true
            if not aux(req,"J","accept",id,tostring(fee)) then finish(r,"Scroll not sent") end
        else aux(req,"J","decline",id,"busy") end
    elseif hop and key(hop.name)==k and hop.id==id and hop.state=="Pending" and time()-hop.at<45 then
        if op=="accept" and fee==hop.price then hop.state="Accepted"
        elseif op=="decline" then hop.state="Declined" else return end
        notify("Scroll hop • "..hop.state)
        refresh()
    end
end
function D.Hop(driver,amount)
    if not driver or not validName(driver.name) or class("player")~="MAGE" then return notify("Only mages can request a scroll hop.") end
    if D.Active() or N.ride or hop and time()-hop.at<15 or S.Busy() then return notify("Another trip or action is in progress.") end
    if (number(call((C_Item and C_Item.GetItemCount) or GetItemCount,213548)) or 0)<1 then
        return notify("Scroll of Liminal Passage required.")
    end
    if not number(amount) or amount<LOW or amount>HIGH then return notify("Invalid scroll fare.") end
    local h={name=driver.name,id=uid(6),at=time(),price=amount,source=driver.source,state="Pending"}
    if aux(h,"J","ask",h.id,tostring(amount),"MAGE") then
        hop=h
        notify("Waiting for a scroll hop reply.")
    else notify("Request could not be sent.") end
end
S.On("WIRE",function(kind,from,f,private)
    if not db or private~=true or not validName(from) or type(f)~="table" then return end
    local k=key(from)
    if k==me or db.book[k] and db.book[k].block then return end
    if kind=="V" or kind=="DRV" then return voucherMessage(k,from,f,kind=="V" and "Wuber" or "Soulber") end
    if kind=="J" or kind=="DRJ" then return hopMessage(k,from,f,kind=="J" and "Wuber" or "Soulber") end
    if kind=="DRBELL" and db.monitor and k==key(db.alert) then
        if S.Bell then return S.Bell.Receive(from,min(number(f[1]) or 0,40).." in line") end
        if not D.ringAt or now()-D.ringAt>8 then
            notify(from.." needs help • "..min(number(f[1]) or 0,40).." in line")
            D.ringAt=now()
        end
        return
    end
    if not member(k) then return end
    if kind=="DRHERE" and (f[1]=="caster" or f[1]=="helper") then
        if not db.team[k] then
            if not requests[k] then
                requests[k]={name=from,at=time()}
                oldest(requests,10)
                refresh()
            end
            return
        end
        Hub.receivePresence(k,from,f)
    elseif kind=="DRSYNC" or kind=="DRROW" or kind=="DRHEAD" or kind=="DRLEAD" or kind=="DRLINK"
        or kind=="DRUNLINK" or kind=="DRSTOP" then
        Hub.read(k,from,kind,f)
    elseif trusted(k) and validId(f[1],6) and validName(f[2]) then
        local id,passenger=f[1],f[2]
        local rider=key(passenger)
        local r=find(rider,id)
        if kind=="DRJOB" and member(rider) and not db.team[rider] and not myProblem() and f[3]==spot()
            and not db.team[k].ignoreStation and not Hub.jobs[k] then
            if r and (not r.captain or key(r.captain)~=k or r.arrived or r.portalUntil or r.cancelled) then return end
            Hub.jobs[k]={name=passenger,at=now(),captain=from,id=id,zone=clean(f[3],52)}
            notify("Summon requested by "..from.." • "..passenger)
            if S.Bell then S.Bell.Ring("Cast requested") end
        elseif kind=="DRCAST" and f[3]=="help" and member(rider) then
            waitingHelp={id=id,name=passenger,caster=from,at=now()}
            notify("Help "..from.." summon "..passenger..".")
            if S.Bell then S.Bell.Ring("Portal needs help") end
        elseif kind=="DRCAST" and r and r.casterKey==k and (r.claimUntil or 0)>now() then
            if f[3]=="start" and r.state=="Assigned" then handleCast(r,nil,from)
            elseif r.state=="Casting" and (f[3]=="sent" or f[3]=="failed") then castChanged(r,f[3]=="sent")
            elseif f[3]=="arrival" and not r.arrived then
                r.crewArrived=true
                notify(from.." reports arrival. Verify the ticket for "..r.name..".")
            elseif f[3]=="withdraw" and not r.portalUntil then
                r.casterKey,r.caster,r.claimUntil=nil,nil,nil
                update(r,"In group")
            end
        elseif kind=="DRHELP" and r and r.helpers and (r.state=="Casting" or r.state=="Clickers needed")
            and not r.helpers[k] and count(r.helpers)<2 then
            r.helpers[k]=from
            r.taps=count(r.helpers)
            notifyPhase(r,"h")
        end
        refresh()
    end
end)
local recovery
local function start(raid,unlisted)
    if shift or S.Busy() or (S.OldBusy and S.OldBusy()) or N.ride or N.Searching() or (S.ProviderActive and S.ProviderActive()) then
        return notify("Finish your current ride first.")
    end
    gather()
    local zone=spot()
    if zone=="" then return notify("Wait for the zone name to load.") end
    if raid and not next(roster) then return notify("Join a group first.") end
    local reason=not raid and breakReason()
    if reason then return notify(reason) end
    db.resume,recovery=nil,nil
    shift={zone=zone,start=time(),raid=raid==true,unlisted=unlisted==true,rides=0,asks=0,elapsed=0,copper=0,tips=0,work={},streak=0}
    quotes={}
    publish()
    refresh()
    return true
end
local function acceptJob(job)
    if not job or Hub.jobs[key(job.captain)]~=job or now()-job.at>35 or not trusted(key(job.captain))
        or db.team[key(job.captain)].ignoreStation or crew[key(job.captain)].zone~=job.zone
        or not member(key(job.name)) or job.zone~=spot() or myProblem() then return notify("The job is no longer valid.") end
    local prev=find(key(job.name))
    if prev and (prev.id~=job.id or prev.captain~=job.captain or prev.cancelled or prev.arrived or prev.portalUntil) then
        return notify("This rider already has a ticket.")
    end
    if not shift and not start(true) then return end
    if shift.paused or shift.drain or shift.zone~=job.zone then return notify("Resume the matching station first.") end
    local r=prev or admit({id=job.id,name=job.name,dest=shift.zone,price=0},shift.raid and "Raid" or "Crew")
    if r then
        r.captain=job.captain
        r.assignedUntil=job.at+35
        Hub.jobs[key(job.captain)]=nil
        requestDetail(r)
    end
end
local function split()
    if not shift or shift.raid then return {} end
    local items,points,casts={},0,0
    for k,v in pairs(shift.work) do
        local weight=db.byWork and v.help+v.cast or 1
        points,casts=points+weight,casts+v.cast
        items[#items+1]={key=k,name=v.name,casts=v.cast,clicks=v.help,weight=weight}
    end
    table.sort(items,function(a,b) return a.key<b.key end)
    local pool=(casts>0 and db.splitCaster) and floor(shift.copper*db.feeCut/100) or 0
    local left=shift.copper
    for i,v in ipairs(items) do
        local share=floor((shift.copper-pool)*v.weight/max(1,points))+floor(pool*v.casts/max(1,casts))
        v.amount=i==#items and left or share
        left=left-v.amount
    end
    return items
end
function D.Stop()
    if not shift then return end
    if #q>0 then
        shift.drain=true
        publish()
        notify("Closed to new requests. Finish the remaining bookings.")
    else
        if published then N.Offer(nil) end
        local report={at=time(),start=shift.start,zone=shift.zone,copper=shift.copper,rides=shift.rides,
            tips=shift.tips,elapsed=shift.elapsed,raid=shift.raid,asks=shift.asks,shares=split()}
        push(db.shifts,report,50)
        S.Record("Shift",S.Name(),shift.zone,shift.copper,shift.rides.." completed")
        shift,cast,tr,published,lastOffer=nil,nil,nil,nil,nil
        quotes={}
    end
    refresh()
end

-- Quiet lead capture. A match never sends a chat line or invites anyone.
local function normal(text)
    return " "..clean(text,220):lower():gsub("[^%w\128-\255]+"," "):gsub("%s+"," ").." "
end
local function has(s,words)
    for word in words:gmatch("%S+") do
        if s:find(" "..word.." ",1,true) then return true end
    end
end
local function analyze(line,priv)
    local words=normal(line)
    if clean(line,220):find("://",1,true) or has(words,"wts selling sell offers providing available summonservice boost boosts")
       or has(words,"cancel nvm nevermind already no not don't") then return "Skipped", "Seller, cancellation or unrelated post" end
    local intent=has(words,"summon summons summ sum summs summonme tp invoke invoc invocation 123")
    local invite=has(words,"inv invite")
    local portal=has(words,"portal port portail")
    if not intent and not portal and not (priv and invite) then return "Skipped","No summon request" end
    local place=normal(shift and shift.zone or spot())
    local here=#place>2 and words:find(place,1,true)
    for alias in db.aliases:gmatch("[^,]+") do
        local cleanAlias=normal(alias)
        if #cleanAlias>2 and words:find(cleanAlias,1,true) then here=true break end
    end
    local amount=clean(line,220):lower()
    local g=tonumber(amount:match("(%d+)%s*g%f[%A]"))
    local s=tonumber(amount:match("(%d+)%s*s%f[%A]"))
    local offered=(g or s) and ((g or 0)*10000+(s or 0)*100)
    if intent and not here then
        local chosen
        for k,c in pairs(crew) do
            if stationOpen(k) and words:find(normal(c.zone),1,true) and (not db.skipLow or not offered or c.fare<=offered) then
                if chosen and chosen.zone~=c.zone then return "Review","Multiple stations mentioned" end
                if not chosen or c.fare<chosen.fare then chosen=c end
            end
        end
        if chosen then return "Station",chosen.zone.." • "..gold(chosen.fare),chosen.zone end
    end
    if db.skipLow and offered and offered<fare() then
        return "Skipped","Offer below current fare"
    end
    if portal and not intent then return "Review","Possible portal customer" end
    if not priv and not here then return "Skipped","Different or missing destination" end
    if not priv and not has(words,"wtb need buying lf looking want please pls pay paying cherche") then
        return "Review","Unclear public request"
    end
    if priv and not here and (has(words,"to for at") or #words>24) then return "Review","Confirm destination" end
    return "Match",priv and "Direct request" or "Destination and request match"
end
local function collect(line,from,kind,channel)
    if not shift or shift.paused or shift.drain or not validName(from) or not plain(line) then return end
    local k=key(from)
    if me==k or db.team[k] or db.book[k] and (db.book[k].block or db.book[k].mute) then return end
    local priv=kind=="WHISPER"
    if shift.raid then
        if not member(k) or kind=="CHANNEL" then return end
        local r=find(k)
        local w=normal(line)
        if has(w,"cancel nvm walking nevermind") then
            if r and r.raid and r.tries==0 then finish(r,"Cancelled") end
        elseif not r and #w<=42 and has(w,"123 sum summ summon sums summons") then
            admit({name=from,id=uid(6),dest=shift.zone,price=0},"Raid")
        end
        return
    end
    if find(k) or priv and not db.ask or not priv and (kind~="CHANNEL" or not db.public) then return end
    if not priv then
        if shift.unlisted then return end
        local allowed=false
        for a in db.channels:gmatch("[^,]+") do
            local c=clean(a,36):lower()
            if c~="" and clean(channel,52):lower():find(c,1,true) then allowed=true break end
        end
        if not allowed then return end
    end
    local result,why,zone=analyze(line,priv)
    if result=="Skipped" then return end
    for i=#leads,1,-1 do
        if key(leads[i].name)==k then
            if now()-leads[i].at<12 then return end
            table.remove(leads,i)
        end
    end
    push(leads,{name=from,line=clean(line,155),at=now(),match=result,why=why,source=kind,route=zone},24)
    if result=="Match" and db.notice and now()-(D.lastLead or -99)>6 then
        D.lastLead=now()
        notify("Possible rider • "..from)
        if S.Bell then S.Bell.Ring("New lead") end
    end
    refresh()
end
function D.BellPeer(name)
    if not db or not validName(name) or key(name)==me or S.IsBlocked and S.IsBlocked(name) then return end
    local k=key(name)
    if db.book[k] and (db.book[k].block or db.book[k].mute) then return end
    return true,member(k),db.team[k]
end
function D.BellRaid(name,cancel)
    if shift and shift.raid then collect(cancel and "cancel" or "summon",name,"RAID") end
end
for _,route in ipairs({"WHISPER","CHANNEL","PARTY","PARTY_LEADER","RAID","RAID_LEADER"}) do
    local channel=route
    S.On("CHAT_MSG_"..route,function(line,from,_,channelName)
        collect(plain(line),plain(from),channel,plain(channelName))
    end)
end
local function message(template,r)
    local values={zone=r and r.dest or (shift and shift.zone or spot()),rider=r and r.name or "",
        fare=gold(r and r.price or fare()),driver=S.Name(),due=gold(r and r.price and due(r) or fare()),wait=#q}
    return clean((template:gsub("{(%a+)}",function(k) return tostring(values[k] or "") end)),225)
end
local function whisper(r,t)
    if not r or not validName(r.name) or db.book[key(r.name)] and db.book[key(r.name)].block then return end
    if now()-(r.whispered or -99)<3 then return notify("Please wait before sending another line.") end
    if S.SendChat(message(t,r),"WHISPER",r.name) then r.whispered=now()
    else notify("No whisper sent. Check combat or chat restrictions.") end
end

-- Session recovery stores facts only. There is no replay of chat, spells or invitations.
local function secureTable(t) return type(t)=="table" and t or {} end
local function cleanList(t,limit,required)
    local out={}
    for i=1,min(limit,#t) do
        local v=t[i]
        if type(v)=="table" and required(v) then out[#out+1]=v end
    end
    return out
end
local function restore()
    if shift or not recovery or N.ride or (S.OldBusy and S.OldBusy()) or (S.ProviderActive and S.ProviderActive()) then return end
    if time()<recovery.at or time()-recovery.at>=300 then
        db.resume,recovery=nil,nil
        return notify("That shift has expired.")
    end
    local v=recovery
    recovery=nil
    db.resume=nil
    shift={zone=v.zone,start=v.start,raid=v.raid==true,unlisted=v.unlisted==true,rides=number(v.rides) or 0,
        elapsed=number(v.elapsed) or 0,copper=number(v.copper) or 0,tips=number(v.tips) or 0,
        streak=number(v.streak) or 0,work={},asks=number(v.asks) or 0,paused=true}
    for _,r in ipairs(v.rows) do
        if type(r)=="table" and validName(r.name) and validId(r.id,6) and type(r.price)=="number" and number(r.price) and r.price<=HIGH and type(r.paid)=="number" and number(r.paid)
            and not find(key(r.name)) and #q<40 then
            local row={id=r.id,key=key(r.name),name=r.name,dest=shift.zone,state=r.arrived and "Arrived" or r.accepted and "Booked" or "Request",
                arrived=r.arrived and "Restored" or nil,price=r.price,paid=r.paid,fare=number(r.fare) or r.price,
                at=number(r.at) or time(),tries=number(r.tries) or 0,changed=now(),accepted=r.accepted==true,
                source=clean(r.source,20),raid=shift.raid,remote=r.remote==true,voucher=clean(r.voucher,8),
                captain=validName(r.captain),cancelled=r.cancelled==true,
                voucherTaken=r.voucherTaken==true,position=#q+1,traded=number(r.traded),tradeAt=number(r.tradeAt),
                portalUntil=type(r.pending)=="number" and number(r.pending) and r.pending>time() and now()+min(180,r.pending-time()) or nil}
            q[#q+1]=row
            if row.remote and N.RecoverTicket then N.RecoverTicket(row) end
        end
    end
    notify("Dispatch restored on pause. Check destinations, payments and group members.")
    refresh()
end
S.On("PLAYER_LOGOUT",function()
    if not db or not shift then return end
    local v={zone=shift.zone,start=shift.start,at=time(),raid=shift.raid,unlisted=shift.unlisted,rides=shift.rides,asks=shift.asks,
        elapsed=shift.elapsed,copper=shift.copper,tips=shift.tips,streak=shift.streak,rows={}}
    for _,r in ipairs(q) do
        v.rows[#v.rows+1]={name=r.name,id=r.id,arrived=r.arrived,at=r.at,price=r.price,paid=r.paid,fare=r.fare,
            tries=r.tries,accepted=r.accepted,source=r.source,remote=r.remote,voucher=r.voucher,
            captain=r.captain,cancelled=r.cancelled,
            voucherTaken=r.voucherTaken,traded=r.traded,tradeAt=r.tradeAt,
            pending=r.portalUntil and time()+max(0,floor(r.portalUntil-now())) or nil}
    end
    db.resume=v
end)
S.On("READY",function()
    me=key(S.Name())
    db=secureTable(S.db.driver)
    S.db.driver=db
    for k,v in pairs(defaults) do
        if type(db[k])~=type(v) then db[k]=v end
        if limits[k] then
            db[k]=min(limits[k][2],max(limits[k][1],number(db[k]) or v))
        elseif type(v)=="string" then db[k]=clean(db[k],180) end
    end
    db.verified=number(db.verified) or 0
    db.caster=clean(db.caster,64)
    if not validName(db.alert) then db.alert="" end
    for field,limit in pairs({team=8,book=250,debts=100,credits=32,tickets=20}) do
        local list=secureTable(db[field])
        db[field]=list
        for k,v in pairs(list) do
            if type(v)~="table" or not validName(v.name) or type(v.at)~="number" or not number(v.at)
                or (field=="credits" and k~=v.id) or (field~="credits" and k~=key(v.name)) then
                list[k]=nil
            elseif field=="debts" then
                if not number(v.due) or v.at<time()-2592000 then list[k]=nil else
                    v.due,v.seen,v.mailAt=number(v.due),number(v.seen),number(v.mailAt)
                end
            elseif field=="tickets" or field=="credits" then
                v.expires,v.cover=number(v.expires),number(v.cover)
                if not v.expires or not v.cover or v.cover>HIGH or not validId(v.id,8) or
                    v.expires<time()-86400 or type(v.state)~="string" then list[k]=nil end
            elseif field=="book" then
                v.note=clean(v.note,130)
                v.total=number(v.total) or 0
                v.visits=number(v.visits) or 0
            end
        end
        oldest(list,limit)
    end
    db.log=cleanList(secureTable(db.log),240,function(e)
        e.at,e.fare,e.paid,e.tradeAt,e.traded,e.rating=number(e.at),number(e.fare),number(e.paid),number(e.tradeAt),number(e.traded),number(e.rating)
        return validName(e.name) and validId(e.id,6) and e.at and e.fare and e.paid
          and type(e.kind)=="string" and type(e.dest)=="string"
    end)
    db.shifts=cleanList(secureTable(db.shifts),50,function(v)
        v.at,v.start,v.rides,v.copper=number(v.at),number(v.start),number(v.rides),number(v.copper)
        return v.at and v.start and v.rides and v.copper
            and type(v.zone)=="string" and type(v.shares)=="table"
    end)
    local v=db.resume
    if type(v)=="table" and type(v.zone)=="string" and type(v.start)=="number" and number(v.start) and type(v.at)=="number" and number(v.at)
        and time()>=v.at and time()-v.at<300 and type(v.rows)=="table" then recovery=v end
    db.resume=recovery
    gather()
end)
S.On("SECOND",function(t)
    if not db then return end
    if recovery and time()-recovery.at>=300 then db.resume,recovery=nil,nil refresh() end
    if next(db.team) or next(crew) or next(Hub.pending) or next(Hub.mirrors) then Hub.tick(t) end
    if waitingHelp and t-waitingHelp.at>32 then waitingHelp=nil refresh() end
    if hop and hop.state=="Pending" and time()-hop.at>=45 then hop.state="Timed out" refresh() end
    if next(db.team) and t>=pulseAt then
        pulseAt=t+25
        gather()
        for k,v in pairs(db.team) do if friend(k) then pulse(v.name) end end
    end
    if not shift then
        if floor(t)%4==0 and S.Current()=="drive" then
            gather()
            refresh()
        end
        return
    end
    if shift.dangerUntil and t>shift.dangerUntil then shift.dangerUntil,shift.threat=nil,nil refresh() end
    for price,untilAt in pairs(quotes) do if untilAt<t then quotes[price]=nil end end
    for i=#leads,1,-1 do if t-leads[i].at>240 then table.remove(leads,i) refresh() end end
    if cast then
        local u=member(cast.row.key)
        if u and (summonState(u)=="Pending" or summonState(u)=="Travelling") then castChanged(cast.row,true)
        elseif cast.stopped and t-cast.stopped>=3 or t-cast.at>45 then
            local r=cast.row
            cast=nil
            update(r,"Check summon")
            notify("Confirm whether "..r.name.." received a summon.")
        end
    end
    D.CheckTrade(t)
    for i=#q,1,-1 do
        local r=q[i]
        if not shift.paused or r.accepted or t-r.changed>=40 then monitorRow(r,t) end
    end
    if not shift then return end
    if t>=(shift.poll or 0) then
        shift.poll=t+4
        local old=shift.reason
        gather()
        publish()
        if old~=shift.reason then refresh() end
    end
    if db.adReminder and published and t>=(shift.nextAd or 0) then
        shift.nextAd=t+db.adDelay
        notify("Your service announcement is ready to review.")
    end
    if shift.streak>=5 and not shift.lit then shift.lit=true notify("Five tipped rides this shift!") end
    if shift.copper>=db.target and not shift.met then shift.met=true notify("Shift goal reached.") end
end)

-- Dispatch screens. All actions resolve a live ticket again at the point of use.
local function jump(id) return function() go(id) end end
local function route(ui,label,note,id,glyph,right)
    ui:Row(label,note,jump(id),right,icon(glyph))
end
local function flag(ui,label,k)
    ui:Toggle(label,db[k],function(value)
        db[k]=value==true
        if shift then lastOffer=nil publish() end
        refresh()
    end)
end
local function textField(ui,label,k,n)
    ui:Input(label,db[k],function(value)
        db[k]=clean(value,n):gsub("~"," ")
        if shift then publish() end
        refresh()
    end,n)
end
local function parseMoney(value)
    local s=clean(value,36):lower():gsub(",","."):gsub("%s","")
    if s:match("^%d+$") or s:match("^%d+%.%d%d?%d?%d?$") then
        return floor((tonumber(s) or 0)*10000+0.5)
    end
    local seen={}
    for amount,unit in s:gmatch("(%d+)([gsc])") do
        if seen[unit] or #amount>8 then return end
        seen[unit]=tonumber(amount)
    end
    if next(seen) and s:gsub("%d+[gsc]","")=="" then
        return (seen.g or 0)*10000+(seen.s or 0)*100+(seen.c or 0)
    end
end
local function setNumber(ui,label,k,money)
    local lim=limits[k]
    local function format(n) return money and gold(n) or tostring(n) end
    ui:Input(label,format(db[k]),function(v)
        local n
        if money then n=parseMoney(v) elseif clean(v,9):match("^%d+$") then n=number(v) end
        if not n or n<lim[1] or n>lim[2] then return notify("Enter "..format(lim[1]).." to "..format(lim[2])..".") end
        db[k]=n
        if shift then publish() end
        refresh()
    end,18)
end
local function showPerson(name)
    contact=name
    go("passenger")
end
local function report(ui,shares)
    if #shares==0 then return ui:Text("Crew shares appear after a recorded summon.") end
    ui:Text("Suggested shares only. Confirm any payment in the game.")
    for _,p in ipairs(shares) do
        if type(p)=="table" and validName(p.name) and number(p.casts) and number(p.clicks) then
            ui:Row(p.name,p.casts.." casts • "..p.clicks.." assists",nil,gold(p.amount),icon("crew"))
        end
    end
end
local function stateLine(r)
    local state=r.cancelled and "Cancelled" or r.left and "Left" or r.state
    return state.." • "..r.dest.." • "..(r.paid>0 and gold(due(r)).." due" or S.SourceName(r.source))
end
local function jobRows(ui)
    for _,job in pairs(Hub.jobs) do
        ui:Row("Cast for "..job.name,job.captain.." • "..job.zone,function() acceptJob(job) end,"Review",icon("rune"))
    end
    local help=waitingHelp
    if help then
        ui:Text(help.caster.." needs help with "..help.name..". Click the portal in the game first.")
        ui:Action("I helped open the portal",function()
            if help==waitingHelp and now()-help.at<32 and friend(key(help.caster)) then
                post("HELP",help.caster,help.id,help.name)
                waitingHelp=nil
                refresh()
            end
        end)
    end
end
function D.Count() return #q end
function D.Status()
    if S.ProviderActive() then return "External service" end
    if not shift then return "Off duty" end
    if shift.drain then return "Finishing up" end
    if shift.paused then return "Paused" end
    if shift.reason then return "On hold" end
    if shift.raid then return "Raid duty" end
    if shift.unlisted then return "Private shift" end
    return published and N.Listing() or "Not listed"
end
local function changeFare(v,delta)
    local price=parseMoney(v)
    if not price or price<LOW or price>HIGH then
        notify("Enter a fare from 50s to "..gold(HIGH)..".")
        return
    end
    return min(HIGH,max(LOW,price+(delta or 0)))
end
local function unavailable()
    if N.ride or N.Searching() then return "Finish your ride or search first." end
    if S.ProviderActive() then return "Stop your external service first." end
    if spot()=="" then return "Waiting for your location." end
    return breakReason()
end
local function offerFare(ui,zone,map)
    local blocker=unavailable()
    local original=db.price
    ui:Meter(gold(original),function(v,delta)
        if shift then return end
        local price=changeFare(v,delta)
        if price then db.price=price return true end
    end,function(v)
        if shift then return end
        local price=changeFare(v)
        if not price then return end
        local function check()
            local here,id=spot()
            if shift or zone~=here or map~=id or db.price~=original then
                notify("Offer changed. Check the location and fare.")
                return
            end
            local reason=unavailable()
            if reason then notify(reason) return end
            return true
        end
        if not check() then return end
        local quote=fare(price)
        local terms=(db.guild and " Guild rides are free." or "")..(db.auto and " Auto-accept is on." or "")
        S.Confirm("Offer summons to "..zone.." for "..gold(quote).."? Taxi shares your location and fare, including map coordinates when available."..terms,function()
            if not check() then return end
            if fare(price)~=quote then return notify("Fare changed. Check your offer.") end
            db.price=price
            start(false)
        end)
    end,blocker)
    if fare()~=original then ui:Text("Scheduled fare cap applies. Riders see up to 67s.") end
end
S.Page("drive",function(ui)
    local zone,map=spot()
    local x=shift
    local status=D.Status()
    if not x then
        local n=shards()
        ui:Station(zone~="" and zone or P.L("Locating you"),status)
        offerFare(ui,zone,map)
        if recovery then
            ui:Row("Recover previous shift",recovery.zone.." • "..#recovery.rows.." tickets",restore,"Paused",icon("clock"))
        end
        ui:Row((n and (n.." shards") or "Shards unknown").." • "..assistants().." helpers",
            P.L("Manage casters and helpers"),jump("crew"),P.L("Crew"),icon("crew"))
        flag(ui,P.L("Require two nearby crew members"),"requireCrew")
    else
        ui:Station(x.zone,status,gold(fare()))
        if status=="Live" then
            ui:Text(P.L(#q>0 and "Listing sent. Check the queue for requests." or "Listing sent. Waiting for riders."))
        elseif (published and not x.reason) or x.failed then
            route(ui,P.L("Check connection"),N.Status(),"network","bolt",P.L("Network"))
        end
        if x.reason then ui:Text(P.L(x.reason)) end
        if x.zone~=zone and #q==0 and zone~="" then
            ui:Action("Move station to "..zone,function()
                if shift==x and #q==0 and zone==spot() then x.zone=zone publish() refresh() end
            end)
        end
        local r=q[1]
        if r then
            ui:Row(r.name,stateLine(r),function() requestDetail(r) end,"Next",icon("ticket"))
        end
        ui:Action(P.L("Open queue (%d)"):format(#q),jump("queue"),"primary")
        if x.drain then
            ui:Text("New bookings are closed. End the remaining rides to finish the shift.")
        else
            ui:Pair(x.paused and P.L("Resume") or P.L("Pause"),function()
                if shift~=x then return end
                x.paused=not x.paused
                publish()
                refresh()
            end,#q>0 and P.L("Stop new rides") or P.L("End shift"),function()
                if shift==x then D.Stop() end
            end,"stop")
        end
        if (x.dangerUntil or 0)>now() then ui:Text("PvP warning • An enemy player was seen near this station.") end
        if not x.raid then
            ui:Row(gold(x.copper).." of "..gold(db.target),x.rides.." rides • "..x.streak.." tips • "..gold(x.tips),
                jump("ledger"),"Ledger",icon("coin"))
        end
    end
    ui:Pair(P.L("Preferences"),jump("service"),P.L("Driver tools"),jump("driverTools"))
    jobRows(ui)
end)
S.Page("driverTools",function(ui)
    ui:Title("Driver tools")
    if not shift then
        ui:Pair("Free raid mode",function()
            if start(true) then go("queue") end
        end,"Whispers only",function()
            if start(false,true) then go("queue") end
        end)
    elseif not shift.raid then
        ui:Pair("Leads ("..#leads..")",jump("leads"),"Advertise",jump("dispatchChat"))
    end
    ui:Pair("Crew ("..assistants()..")",jump("crew"),"Preferences",jump("service"))
    ui:Pair("Customer book",jump("customers"),"Earnings",jump("ledger"))
    ui:Pair("Travel credits",jump("credits"),"Scroll hops",jump("scrolls"))
    route(ui,"Stations","See open stops and shared queues","stations","map")
    route(ui,"Find helpers","Post or answer a clicker request","clickers","rune")
    local demand=S.Demand and S.Demand()
    local top=demand and demand[1]
    route(ui,"Customer requests",top and (top.name.." • "..top.n.." waiting • up to "..gold(top.high)) or "Browse open destination requests","bounty","map")
end)
S.Page("queue",function(ui)
    jobRows(ui)
    if not shift then
        ui:Text("No active shift.")
        ui:Action("Open the dispatch desk",jump("drive"))
        return
    end
    ui:Title((shift.raid and "Raid" or "Dispatch").." • "..#q.." waiting")
    if shift.raid then ui:Text("Group members can type 123 or summon in chat. No charge or public listing.") end
    for i,r in ipairs(q) do
        ui:Row(i..". "..r.name,stateLine(r),function() requestDetail(r) end,
            r.price==0 and "Free" or gold(due(r)),icon(r.accepted and "portal" or "ticket"))
    end
    if #q==0 then ui:Text("Your queue is clear.") end
    if shift.raid then
        ui:Title("Add group members")
        for k,v in pairs(roster) do
            if not db.team[k] and not find(k) and v.online and not v.dead then
                ui:Row(v.name,v.near and "Nearby" or "Check distance",function()
                    if shift and shift.raid and member(k) then manual(v.name,"Raid",0) end
                end,"Add",icon("crew"))
            end
        end
    else
        ui:Input("Add a rider by full name","",function(v) manual(v) end,60)
        ui:Pair("Leads ("..#leads..")",jump("leads"),"Crew",jump("crew"))
    end
    ui:Action("Dispatch desk",jump("drive"))
end)
local function selectCaster(r,name)
    if not live(r) or not r.accepted or r.arrived or r.portalUntil or cast or not member(r.key) then return end
    local k=key(name)
    if not trusted(k) or db.team[k].ignoreStation or crew[k].role~="caster" or crew[k].zone~=r.dest
        or r.captain or r.cancelled or r.claimUntil and r.claimUntil>now() then return notify("Caster unavailable.") end
    if post("JOB",name,r.id,r.name,r.dest) then
        r.caster=name
        r.casterKey=k
        r.claimUntil=now()+40
        update(r,"Assigned")
    else notify("Dispatch message could not be queued.") end
end
local function ritualActions(ui,r)
    local u=member(r.key)
    if not u then
        if r.raid then ui:Text("This player is no longer in your group.") return end
        if not r.cancelled and (not r.invitedAt or now()-r.invitedAt>15) then
            ui:Action("Invite "..r.name,function()
                if live(r) and r.accepted and not r.cancelled and shift and not shift.paused and not breakReason() and invite(r.name) then
                    r.invitedAt=now()
                    r.canRetry=nil
                    update(r,"Invited")
                    tell(r,"invited")
                end
            end,"primary")
        else ui:Text("Waiting for the group roster.") end
        return
    end
    if r.hop then ui:Text("Scroll hop • Confirm arrival after the rider uses their scroll.") return end
    if r.scrollWarning then ui:Text("A travel scroll was used. Confirm the arrival and billing manually.") end
    local caster=nextCaster()
    if caster and caster~=me and not r.captain and not r.cancelled and not r.portalUntil and (not r.claimUntil or r.claimUntil<now()) then
        local name=roster[caster].name
        ui:Action("Assign to "..name,function() selectCaster(r,name) end)
    end
    local ok,why=permission(r,u)
    if ok then
        local guid=call(UnitGUID,u)
        ui:Secure("Summon "..r.name,{type="spell",spell=RITUAL,unit=u},function()
            if current~=r or S.Current()~="ticket" or guid and guid~=call(UnitGUID,u) then return false,"Check the intended rider." end
            return permission(r,u)
        end)
    elseif why then ui:Text(why) end
    if r.state=="Check summon" then
        ui:Pair("Portal sent",function() if live(r) and r.state=="Check summon" then castChanged(r,true) end end,
            "No portal",function() if live(r) and r.state=="Check summon" then castChanged(r,false) end end)
    end
    if r.caster then ui:Text("Caster • "..r.caster.." • "..(r.taps or 0).."/2 assists reported") end
    if r.raid or call(IsInGroup) then
        ui:Action("Ask the group to click",function()
            if live(r) and member(r.key) then
                S.SendChat("Please click the portal for "..r.name..".",call(IsInRaid) and "RAID" or "PARTY")
            end
        end)
    end
end
S.Page("ticket",function(ui)
    local r=current
    if not live(r) then
        ui:Text("This booking has closed.")
        ui:Action("Back to queue",jump("queue"))
        return
    end
    ui:Row(r.name,stateLine(r),function() showPerson(r.name) end,gold(due(r)),icon("ticket"))
    if r.delivery then ui:Text(r.delivery) end
    if r.crewArrived and not r.arrived then ui:Text("Your caster reports arrival. Verify before completing.")
    elseif r.riderAccepted and not r.arrived then ui:Text("Rider accepted the summon. Wait for arrival.") end
    if r.cancelled then ui:Text("The passenger cancelled. Review any payment or cast before closing.") end
    if db.book[r.key] and db.book[r.key].note and db.book[r.key].note~="" then ui:Text(db.book[r.key].note) end
    if not r.accepted then
        ui:Pair("Accept",function() approve(r) end,"Decline",function()
            if live(r) and not r.accepted then finish(r,"Declined") end
        end,"primary")
    else
        if not r.arrived then
            ritualActions(ui,r)
            ui:Action("Confirm arrival by hand",function()
                S.Confirm("Have you seen "..r.name.." at "..r.dest.."?",function() confirmArrival(r,"By hand") end)
            end)
        end
        if db.private and r.remote and r.source=="Soulber" and S.Code then
            local word=S.Code(r.id,r.name)
            if type(word)=="string" then ui:Text("Meeting phrase • "..word) end
        end
        if not r.raid and r.price>0 then
            ui:Text("Fare "..gold(r.price).." • Recorded "..gold(r.paid).." • Due "..gold(due(r)))
            if tr and tr.row==r then ui:Text(tr.amount and "Trade offer • "..gold(tr.amount) or "Waiting for a money-only trade.") end
            if due(r)>0 then
                ui:Pair("Open trade",function()
                    if not live(r) then return end
                    local unit=member(r.key)
                    if not unit or call(CheckInteractDistance,unit,2)~=true or S.Busy() or type(InitiateTrade)~="function" then
                        return notify("Trade directly with "..r.name.." when nearby.")
                    end
                    if not pcall(InitiateTrade,unit) then notify("Use the game's trade window.") end
                end,"Remind",function() if live(r) then whisper(r,db.remind) end end)
                local owed=due(r)
                ui:Action("Record "..gold(owed).." manually",function()
                    S.Confirm("Confirm you received "..gold(owed).." from "..r.name..". No money will move.",function()
                        if due(r)==owed and (not tr or tr.row~=r) then payment(r,owed,"Manual")
                        else notify("Review the updated trade first.") end
                    end)
                end)
                if r.paid==0 then
                    ui:Action("Make this a gift",function()
                        S.Confirm("Waive the fare for "..r.name.."?",function()
                            if live(r) and r.paid==0 then
                                r.gift=true
                                r.price=0
                                tell(r,"gift")
                                remember(r.name).gifted=time()
                                if r.arrived then finish(r,"Gift") else refresh() end
                            end
                        end)
                    end)
                end
            end
        end
        if S.Bell and S.Bell.Export then
            S.Bell.Export(ui,r,function() return live(r) and current==r and r.accepted and not r.cancelled end)
        end
        ui:Pair("Greet",function() if live(r) then whisper(r,db.greet) end end,
            "You're next",function() if live(r) then whisper(r,db.nextLine) end end)
    end
    ui:Pair("Move first",function()
        local v,i=find(r.key,r.id)
        if v==r then table.remove(q,i) table.insert(q,1,r) position() end
    end,"Move last",function()
        local v,i=find(r.key,r.id)
        if v==r then table.remove(q,i) q[#q+1]=r position() end
    end)
    ui:Action(r.arrived and "Close and record balance" or "Cancel booking",function()
        S.Confirm("Close "..r.name.."'s ticket? "..(r.arrived and gold(due(r)).." will stay on the ledger." or "No refund is sent."),function()
            if live(r) then finish(r,r.arrived and "Balance due" or "Cancelled") end
        end)
    end,"danger")
end)

S.Page("service",function(ui)
    ui:Title("Offer")
    textField(ui,"Service name","name",28)
    textField(ui,"Listing note","line",56)
    setNumber(ui,"Fare • minimum 50s","price",true)
    ui:Text("A booked fare stays locked. Recent lower prices are honored for 150 seconds.")
    flag(ui,"Guild rides are free","guild")
    flag(ui,"Cap at 67s from 16:20 to 17:20","halfHour")
    flag(ui,"Show the rider meeting code","private")
    ui:Title("Dispatch")
    flag(ui,"Require two nearby crew members","requireCrew")
    flag(ui,"Choose caster by Soul Shards","rotate")
    flag(ui,"Accept valid requests automatically","auto")
    ui:Text("Acceptance reserves a place. Group invites and spells still need a click.")
    flag(ui,"One rider at a time","one")
    setNumber(ui,"Queue capacity • 1 to 40","cap")
    setNumber(ui,"Invite timeout in seconds","inviteDelay")
    setNumber(ui,"Warn below this shard count","low")
    flag(ui,"Booking and lead notifications","notice")
    flag(ui,"Block after closing an unpaid ride","autoBlock")
    flag(ui,"Warn about unbooked scroll use","protection")
    ui:Title("Find customers")
    flag(ui,"Look for requests in whispers","ask")
    flag(ui,"Look for requests in public chat","public")
    flag(ui,"Skip offers below my fare","skipLow")
    textField(ui,"Channel names, separated by commas","channels",120)
    textField(ui,"Destination aliases, separated by commas","aliases",96)
    ui:Pair("Messages",jump("dispatchChat"),"Lead inbox",jump("leads"))
    ui:Title("Earnings")
    setNumber(ui,"Shift goal","target",true)
    flag(ui,"Split by casts and clicks","byWork")
    flag(ui,"Reserve a share for casters","splitCaster")
    setNumber(ui,"Caster share in percent","feeCut")
    ui:Pair("Crew",jump("crew"),"Ledger",jump("ledger"))
end)
S.Page("dispatchChat",function(ui)
    ui:Title("Announcement")
    local ad=message(db.advert)
    ui:Text(ad)
    if published then
        local ids={}
        for channel in db.channels:gmatch("[^,]+") do
            local title=clean(channel,48)
            local id=number(call(GetChannelName,title))
            if id and id>0 and not ids[id] then
                ids[id]=true
                ui:Action("Post to "..title,function()
                    if not published or not shift or breakReason() then return notify("Service unavailable.") end
                    if now()-(shift.adAt or -60)<60 then return notify("Wait a minute between announcements.") end
                    S.Confirm("Post this announcement to "..title.."? "..ad,function()
                        if published and not breakReason() and message(db.advert)==ad and number(call(GetChannelName,title))==id
                            and S.SendChat(ad,"CHANNEL",id) then
                            shift.adAt=now()
                            shift.nextAd=now()+db.adDelay
                        else notify("No announcement sent. Check the listing and channel.") end
                    end)
                end)
            end
        end
        if not next(ids) then ui:Text("Join a channel configured in Preferences to post.") end
    else ui:Text("Open your listing to post a public announcement.") end
    flag(ui,"Remind me to advertise","adReminder")
    setNumber(ui,"Announcement reminder in seconds","adDelay")
    ui:Title("Edit messages")
    ui:Text("Use {zone}, {fare}, {driver}, {wait}, {rider} or {due}. Review messages before sending.")
    for _,v in ipairs({{"advert","Announcement"},{"reply","Reply to a lead"},{"greet","Welcome"},
                      {"nextLine","Ready next"},{"remind","Balance reminder"},{"courtesy","Thank you"}}) do
        textField(ui,v[2],v[1],172)
    end
end)
local lineReview
S.Page("leads",function(ui)
    ui:Title("Lead inbox • "..#leads)
    ui:Text("Only the last four minutes are shown. No automatic replies or invites.")
    for _,r in ipairs(leads) do
        ui:Row(r.name,r.line,function()
            if now()-r.at>240 then return notify("This request expired.") end
            selected=r
            go("lead")
        end,r.match,icon("bell"))
    end
    if #leads==0 then ui:Text("No matching requests yet.") end
    ui:Input("Check a phrase without sending it","",function(v)
        local status,detail=analyze(v,false)
        local direct,why=analyze(v,true)
        lineReview="Public • "..status.." • "..detail.."\nWhisper • "..direct.." • "..why
        refresh()
    end,155)
    if lineReview then ui:Text(lineReview) end
    ui:Pair("Preferences",jump("service"),"Dispatch",jump("drive"))
end)
local function activeLead(r)
    if not r or not shift or now()-r.at>=240 or find(key(r.name)) then return false end
    for _,lead in ipairs(leads) do if r==lead then return true end end
end
S.Page("lead",function(ui)
    local r=selected
    if not activeLead(r) then ui:Text("This lead has expired.") return end
    ui:Title(r.name)
    ui:Text(r.line)
    ui:Text(r.match.." • "..r.why)
    if r.handoff then ui:Text(r.handoff.station.." • "..r.handoff.label) end
    if not r.route and (not r.handoff or r.handoff.state=="busy" or r.handoff.state=="no") then
        ui:Title("Your reply")
        ui:Text(message(db.reply,r))
        ui:Pair("Whisper",function() if activeLead(r) then whisper(r,db.reply) end end,
            "Book",function()
                if not activeLead(r) then return end
                if r.origin and (not trusted(key(r.origin)) or r.dest~=shift.zone or r.quoted~=fare() or stateCode()~="open") then
                    return notify("Station or offer changed. Confirm the current fare with the rider.")
                end
                if manual(r.name,"Chat") and r.origin then post("LINK",r.origin,r.transfer,"taken") end
            end)
    end
    if not r.origin and (not r.handoff or r.handoff.state=="busy" or r.handoff.state=="no") then
        local shown=false
        for _,c in ipairs(Hub.stations()) do
            if stationOpen(key(c.name)) and (not r.route or r.route==c.zone) then
                if not shown then ui:Title("Refer to a station") shown=true end
                ui:Row(c.zone,c.name.." • "..c.waiting.." waiting",function()
                    if activeLead(r) then Hub.forward(r.name,c,r) end
                end,gold(c.fare),icon("pin"))
            end
        end
        if r.route and not shown then ui:Text("No crew currently serves this stop.") end
    end
    local function dismiss()
        if r.origin and trusted(key(r.origin)) then post("LINK",r.origin,r.transfer,"no") end
        for i,v in ipairs(leads) do if v==r then table.remove(leads,i) end end
        S.Back()
    end
    ui:Pair("Dismiss",dismiss,"Mute leads",function()
        if activeLead(r) then remember(r.name).mute=true end
        dismiss()
    end)
    ui:Action("Customer details",function() showPerson(r.name) end)
end)
local inspected
local function stationLink(k)
    if trusted(k) then inspected=k go("crewStation") else notify("Station unavailable.") end
end
S.Page("stations",function(ui)
    ui:Title("My station")
    ui:Row(shift and shift.zone or spot(),S.ShiftLabel(D.Status()).." • "..#q.." on the board",jump("drive"),gold(fare()),icon("pin"))
    ui:Text("Each location publishes its own offer. A referral shares one rider's name after confirmation. The receiving crew reviews it before booking.")
    local last
    for _,c in ipairs(Hub.stations()) do
        local k=key(c.name)
        if last~=c.zone then ui:Title(c.zone) last=c.zone end
        local label=db.team[k].ignoreStation and "Hidden" or (stationOpen(k) and gold(c.fare) or c.status)
        ui:Row(c.name,c.role.." • "..c.nearby.." helpers • "..c.waiting.." waiting",function() stationLink(k) end,label,icon("crew"))
    end
    if not last then ui:Text("Add each other to Crew and stay in the same party or raid to see other stations.") end
    ui:Action("Manage crew",jump("crew"))
    if next(Hub.pending) then
        ui:Title("Recent referrals")
        for _,v in ipairs(rows(Hub.pending)) do ui:Row(v.name,v.station.." • "..v.label,nil,nil,icon("ticket")) end
    end
end)
S.Page("crewStation",function(ui)
    local k=inspected
    if not k or not trusted(k) then return ui:Text("The crew member is no longer connected.") end
    local c=crew[k]
    ui:Row(c.name,c.zone.." • "..c.status,nil,c.fare and c.fare>0 and gold(c.fare) or nil,icon("pin"))
    ui:Text(c.nearby.." helpers • "..c.shards.." shards • "..c.waiting.." waiting")
    if stationOpen(k) then
        ui:Input("Refer a rider by full name","",function(v)
            if validName(v) then Hub.forward(validName(v),c) else notify("Choose a valid rider.") end
        end,60)
    end
    if c.share and c.status~="off" then
        local snap=Hub.mirrors[k]
        local index=snap and snap.start or 1
        ui:Action("Refresh shared queue",function() Hub.shareRequest(k,index) end)
        if snap and snap.total then
            local n=0
            for i=index,min(index+3,snap.total) do
                local entry=snap.entries[i]
                if entry then
                    n=n+1
                    ui:Row(i..". "..entry.name,entry.state.." • "..(entry.caster or entry.zone),nil,gold(entry.fare),icon("ticket"))
                end
            end
            if snap.total==0 then ui:Text("Queue empty.")
            elseif index>snap.total then ui:Action("Return to first four",function() Hub.shareRequest(k,1) end)
            elseif n<min(4,snap.total-index+1) then ui:Text("Partial queue. Refresh if a row is missing.") end
            if index>1 then ui:Action("Previous four",function() Hub.shareRequest(k,max(1,index-4)) end) end
            if index+3<snap.total then ui:Action("Next four",function() Hub.shareRequest(k,index+4) end) end
            ui:Text("Read-only snapshot. Changes and payments stay with the station owner.")
        elseif Hub.pulls[k] then ui:Text("Waiting for this station to reply.") end
    else ui:Text("A shared queue needs the station owner's permission and an active shift.") end
    ui:Action("Crew permissions",function() focused=db.team[k] go("crewMember") end)
end)
S.Page("crew",function(ui)
    ui:Title("Crew • "..assistants().." nearby")
    jobRows(ui)
    ui:Text("Selected group members receive your role, zone, shard count, public fare and queue size. Both players must add each other for assignments.")
    route(ui,"Crew stations","Route leads or inspect shared queues","stations","map")
    route(ui,"Find clickers","Recruit people to open a portal","clickers","portal")
    if not shift and not next(db.team) then ui:Text("You can also use an on-call crew in Preferences.") end
    for k,m in pairs(requests) do
        if member(k) and not db.team[k] and not find(k) then
            ui:Row(m.name,"Added you to their crew",function()
                if member(k) and S.Enlist(m.name) then requests[k]=nil end
            end,"Join",icon("crew"))
        end
    end
    for _,v in ipairs(rows(db.team)) do
        local k=key(v.name)
        local c=crew[k]
        local active=friend(k) and c and c.untilAt>now()
        local line=active and (c.role.." • "..c.shards.." shards • "..c.zone) or member(k) and "In group" or "Not in group"
        ui:Row(v.name,line,function() focused=v go("crewMember") end,db.caster==k and "First" or "Manage",icon("crew"))
    end
    ui:Title("Group members")
    for k,v in pairs(roster) do
        if not db.team[k] and not find(k) then
            ui:Row(v.name,v.class or "Class unknown",function()
                if member(k) then S.Enlist(v.name) end
            end,"Add",icon("crew"))
        end
    end
    ui:Input("Invite helper by full name","",function(v) S.Enlist(clean(v,60)) end,60)
    ui:Pair("I cast first",function() db.caster=me refresh() end,"Any caster",function() db.caster="" refresh() end)
    flag(ui,"Rotate by Soul Shards","rotate")
    ui:Title("Second window")
    ui:Text("Link a trusted character on both clients. Taxi alerts share the queue count. Choose Wuber alerts and team permissions below.")
    ui:Input("Alert character",db.alert,function(v)
        if v=="" then db.alert="" db.monitor=false
        elseif validName(v) and key(v)~=me then db.alert=validName(v)
        else notify("Choose another character by full name.") end
        refresh()
    end,60)
    flag(ui,"Link alerts","monitor")
    if db.monitor and db.alert~="" then
        ui:Action("Ring "..db.alert,function()
            if S.Bell then S.Bell.Ring("Test ring",true) else post("BELL",db.alert,tostring(#q)) end
        end)
    end
    if S.Bell then route(ui,"Bell and Wuber crew",S.Bell.Status(),"bellDesk","bell") end
    if shift then
        ui:Title("Suggested shares")
        report(ui,split())
    end
end)
S.Page("crewMember",function(ui)
    local m=focused
    if not m or db.team[key(m.name)]~=m then ui:Text("This helper is no longer on your team.") return end
    local k=key(m.name)
    ui:Title(m.name)
    if trusted(k) then
        ui:Row(crew[k].zone,crew[k].status.." • "..crew[k].waiting.." waiting",function() stationLink(k) end,"Station",icon("pin"))
    end
    ui:Toggle("Allow referrals and assignments",not m.ignoreStation,function(enabled)
        if db.team[k]==m then m.ignoreStation=not enabled refresh() end
    end)
    ui:Toggle("Share my queue with this player",m.share==true,function(enabled)
        local function set()
            if db.team[k]==m then m.share=enabled pulse(m.name) refresh() end
        end
        if enabled then S.Confirm("Let "..m.name.." view rider names, stops, status, casters and fares while grouped?",set)
        else set() end
    end)
    if member(k) then
        ui:Action("Send crew presence",function() if db.team[k]==m and member(k) then pulse(m.name) end end)
        if roster[k].class=="WARLOCK" then
            ui:Action("Choose as first caster",function() if db.team[k]==m then db.caster=k refresh() end end)
        end
    else ui:Action("Invite to group",function() if db.team[k]==m then invite(m.name) end end) end
    ui:Action("Remove from crew",function()
        S.Confirm("Stop sharing dispatch details with "..m.name.."?",function()
            if db.team[k]~=m then return end
            if member(k) then post("UNLINK",m.name,Hub.epoch) end
            db.team[k],crew[k],requests[k]=nil,nil,nil
            Hub.mirrors[k],Hub.jobs[k],Hub.pulls[k]=nil,nil,nil
            if db.caster==k then db.caster="" end
            if shift then publish() end
            S.Back()
        end)
    end,"danger")
end)
local filter=""
S.Page("customers",function(ui)
    ui:Input("Find a customer",filter,function(v) filter=clean(v,60):lower() refresh() end,60)
    local total=0
    for _,v in ipairs(rows(db.book)) do
        if filter=="" or v.name:lower():find(filter,1,true) then
            total=total+1
            local extra=v.note and v.note~="" and v.note or ((v.visits or 0).." trips • "..stamp(v.at))
            ui:Row(v.name,extra,function() showPerson(v.name) end,v.block and "Blocked" or gold(v.total),icon("ticket"))
        end
    end
    if total==0 then ui:Text("No customers match.") end
    ui:Input("Add a customer by full name","",function(v)
        local name=validName(v)
        if name and key(name)~=me then remember(name) showPerson(name) else notify("Check the name.") end
    end,60)
end)
S.Page("passenger",function(ui)
    local name=contact
    if not name then return ui:Text("Select a customer first.") end
    local k=key(name)
    local c=db.book[k] or {}
    ui:Row(name,(c.visits or 0).." completed rides • "..gold(c.total or 0),nil,c.block and "Blocked" or nil,icon("crew"))
    ui:Input("Private note",c.note or "",function(v) remember(name).note=clean(v,130) refresh() end,130)
    ui:Toggle("Block future bookings",c.block,function(v)
        remember(name).block=v
        refresh()
    end)
    ui:Toggle("Mute chat leads",c.mute,function(v) remember(name).mute=v refresh() end)
    if c.gifted then ui:Text("Gifted • "..stamp(c.gifted)) end
    if db.debts[k] then route(ui,"Outstanding balance",gold(db.debts[k].due),"balances","coin") end
    ui:Action("Send thanks",function() whisper({name=name},db.courtesy) end)
    if find(k) then
        ui:Action("Open booking",function() local r=find(k) if r then requestDetail(r) end end)
    end
    for _,e in ipairs(db.log) do
        if key(e.name)==k then ui:Row(e.dest,e.kind.." • "..stamp(e.at),nil,gold(e.paid)) end
    end
end)
S.Page("balances",function(ui)
    ui:Title("Balances • 30 days")
    ui:Text("The mailbox only reports money seen in headers. Confirm the sender and actual receipt yourself.")
    if not next(db.debts) then ui:Text("No outstanding fares.") end
    for _,e in ipairs(rows(db.debts)) do
        local k=key(e.name)
        ui:Row(e.name,e.seen and ("Mail seen • "..gold(e.seen).." • "..stamp(e.mailAt)) or stamp(e.at),
            function() showPerson(e.name) end,gold(e.due),icon("coin"))
        ui:Pair("Ask by mail",function()
            if db.debts[k]==e then
                whisper(e,"Please mail "..gold(e.due).." to "..S.Name().." with the subject Taxi for your ride.")
            end
        end,"Settle",function()
            S.Confirm("Record receipt of "..gold(e.due).." from "..e.name.." by hand?",function()
                if db.debts[k]~=e then return end
                local c=remember(e.name)
                c.total=(c.total or 0)+e.due
                db.debts[k]=nil
                S.Record("Balance",e.name,"Mail",e.due,"Manually confirmed")
                log({id=uid(6),name=e.name,dest="Mail",kind="Balance",at=time(),fare=e.due,paid=e.due})
                refresh()
            end)
        end)
    end
end)
local period=1
local periods={86400,604800,2592000,math.huge}
local labels={"24 hours","7 days","30 days","All saved"}
local reportShift
S.Page("ledger",function(ui)
    local total,tips,n,paid,rating,votes=0,0,0,0,0,0
    local cutoff=time()-periods[period]
    local places={}
    for _,e in ipairs(db.log) do
        if e.at>=cutoff then
            total=total+e.paid
            tips=tips+(number(e.tip) or 0)
            if e.arrived then
                n=n+1
                if e.paid>0 then paid=paid+1 end
                places[e.dest]=(places[e.dest] or 0)+e.paid
            end
            if number(e.rating) then rating=rating+e.rating votes=votes+1 end
        end
    end
    ui:Hero(gold(total),labels[period].." • "..n.." rides\n"..gold(tips).." in tips")
    ui:Action("Change period • "..labels[period],function() period=period%#periods+1 refresh() end)
    ui:Text("Closed tickets • "..paid.." paid arrivals • "..db.verified.." lifetime rider confirmations")
    if votes>0 then ui:Text(string.format("Rating %.1f / 5 • %d ratings",rating/votes,votes)) end
    ui:Pair("Balances ("..count(db.debts)..")",jump("balances"),"Rainchecks",jump("credits"))
    if shift then
        ui:Title("This shift • "..gold(shift.copper))
        report(ui,split())
    end
    if next(places) then
        ui:Title("Earned by destination")
        for dest,amount in pairs(places) do ui:Row(dest,"Completed rides",nil,gold(amount),icon("pin")) end
    end
    ui:Title("Past shifts")
    for _,e in ipairs(db.shifts) do
        if e.at>=cutoff then
            ui:Row(e.zone,stamp(e.start).." • "..e.rides.." rides",function()
                reportShift=e
                go("shiftReport")
            end,gold(e.copper),icon("clock"))
        end
    end
    ui:Title("Closed tickets")
    for _,e in ipairs(db.log) do
        if e.at>=cutoff then
            ui:Row(e.name,e.kind.." • "..e.dest.." • "..stamp(e.at),function()
                showPerson(e.name)
            end,gold(e.paid),icon("ticket"))
        end
    end
end)
S.Page("shiftReport",function(ui)
    local e=reportShift
    if not e then return end
    ui:Title(e.zone)
    ui:Text(stamp(e.start).." to "..stamp(e.at))
    ui:Text(e.rides.." completed • "..gold(e.copper).." earned • "..gold(e.tips or 0).." tips")
    if not e.raid then report(ui,e.shares) end
end)
S.Page("credits",function(ui)
    ui:Title("Rainchecks")
    ui:Text("A failed prepaid ride can qualify for credit within 30 minutes. The driver offers it and the rider accepts. Valid for seven days.")
    local old=lastRide
    if old and time()-old.at<1800 and old.state~="done" and old.state~="arrived" and not old.asked then
        ui:Action("Ask "..old.name.." for a raincheck",function()
            if lastRide==old and not old.asked and aux(old,"V","ask",old.id) then old.asked=true refresh() end
        end)
    end
    for _,v in ipairs(rows(db.tickets)) do
        if currentCredit(v) then
            ui:Row(v.name,v.state.." • until "..stamp(v.expires),nil,gold(v.cover),icon("ticket"))
            if v.state=="Offered" then
                ui:Pair("Accept",function() settleCredit(v,true) end,"Decline",function() settleCredit(v,false) end)
            else ui:Toggle("Use on my next trip",not v.hold,function(on) v.hold=not on refresh() end) end
        end
    end
    ui:Title("Your customers")
    for _,v in ipairs(rows(db.credits)) do
        ui:Row(v.name,currentCredit(v) and v.state or v.state=="Used" and "Used" or "Closed",nil,gold(v.cover),icon("ticket"))
    end
    for _,e in ipairs(db.log) do
        if eligible(e) then
            ui:Row(e.name,(e.asked and "Requested • " or "")..gold(e.fare).." • "..stamp(e.at),function()
                S.Confirm("Offer "..gold(e.fare).." in travel credit to "..e.name.."?",function() issue(e) end)
            end,"Offer",icon("coin"))
        end
    end
end)
S.Page("scrolls",function(ui)
    ui:Title("Scroll of Liminal Passage")
    ui:Text("A mage can request an invitation from a resting driver. The mage must use their own scroll. Other clients may have this feature disabled.")
    flag(ui,"Accept scroll bookings while resting","scroll")
    setNumber(ui,"Minimum scroll fare • 50s or more","scrollFee",true)
    flag(ui,"Warn about unbooked scroll use","protection")
    if hop then ui:Row(hop.name,hop.state,nil,gold(hop.price),icon("rune")) end
    if class("player")=="MAGE" then
        for _,d in pairs(N.drivers) do
            if d.state=="open" then
                ui:Row(d.name,d.dest,function()
                    local price=db.scrollFee
                    S.Confirm("Request a scroll hop with "..d.name.." for "..gold(price).."?",function()
                        if N.drivers[key(d.name)]==d then D.Hop(d,price) end
                    end)
                end,gold(db.scrollFee),icon("portal"))
            end
        end
    end
end)
