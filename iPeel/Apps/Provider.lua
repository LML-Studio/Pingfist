local _, P = ...
local S=P.Mobility
local N,D=S.Net,S.Driver
local API={version=1}
local engine=D.Active
local owner,source,ad,pollAt,reading,changing
local active,finished,subscriptions={},{},{}
local function busy()
    return engine() or N.ride or N.Searching() or (S.OldBusy and S.OldBusy())
end
function S.ProviderActive() return owner~=nil end
function D.Active() return owner~=nil or engine() end

-- Only plain, flat values cross the public boundary. No network or UI tables escape.
local function copy(row)
    local out={}
    for k,v in pairs(row) do
        local t=type(v)
        if t=="string" or t=="boolean" or t=="number" then out[k]=v end
    end
    return out
end
local function number(x,a,b)
    local n=S.Num(x)
    if n and n>=a and n<=b and n==math.floor(n) then return n end
end
local function notify(event,info)
    local handlers=subscriptions[event]
    if not handlers then return end
    local snapshot={}
    for fn in pairs(handlers) do snapshot[#snapshot+1]=fn end
    for _,fn in ipairs(snapshot) do
        if handlers[fn] then S.Guard(fn,copy(info)) end
    end
end
local function announce()
    changing=true
    S.Emit("PROVIDER",owner and owner.name)
    notify("PROVIDER",{active=owner~=nil,name=owner and owner.name})
    changing=nil
    S.Refresh()
end
local allowed={PROVIDER=true,DRIVERS=true,RIDE=true}
function API.On(event,fn)
    if not allowed[event] or type(fn)~="function" then return false end
    local list=subscriptions[event] or {}
    subscriptions[event]=list
    list[fn]=true
    return function() list[fn]=nil end
end
S.On("DRIVERS",function(d,key) notify("DRIVERS",d or {key=key,removed=true}) end)
S.On("RIDE",function(r)
    notify("RIDE",{id=r.id,name=r.name,dest=r.dest,price=r.price,state=r.state,stage=r.stage,position=r.position})
end)
function API.Driving()
    if owner then return "provider",owner.name end
    if engine() then return "engine" end
end
function API.IsOnNetwork()
    local channel=S.Num(S.Read(GetChannelName,"Soulber"))
    return S.ready==true and channel~=nil and channel>0
end
function API.Drivers()
    local out={}
    for _,row in pairs(N.drivers) do
        if S.Now()-row.seen<(row.via=="WHISPER" and 660 or 150) and not (S.IsBlocked and S.IsBlocked(row.name)) then
            local d=copy(row)
            d.addr,d.mapID,d.heard=d.name,d.map,d.seen
            out[#out+1]=d
        end
    end
    table.sort(out,function(a,b)
        if a.price==b.price then return a.key<b.key end
        return a.price<b.price
    end)
    return out
end

-- If the provider cannot supply a usable listing, immediately retire its previous one.
local function withdraw()
    if ad then ad=nil N.Offer(nil) end
end
local function readOffer()
    local b=S.Plain(owner.beacon())
    if b==nil then return nil end
    if type(b)~="table" or b.only~=nil or b.unlisted==true then return nil,"Private listings are unsupported" end
    local state=b.state or b[7] or "open"
    if state=="closed" then return nil end
    local zone,map,x,y=S.Location()
    local dest=S.Clean(b.dest or b[1] or zone,60)
    local price=number(b.price or b[5],0,99999999)
    if not price or dest=="" or dest:find("~") or (state~="open" and state~="busy" and state~="paused") then
        return nil,"Invalid destination, state or fare"
    end
    local id=number(b.mapID or b.map or b[2],1,999999) or map
    if id~=map then x,y=nil,nil end
    local seats=number(b.seats or b[9],0,40)
    if (b.seats~=nil or b[9]~=nil) and not seats then return nil,"Invalid seat count" end
    return {dest=dest,map=id,x=S.Num(b.x or b[3]) or x,y=S.Num(b.y or b[4]) or y,
        price=price,state=state,service=S.Clean(b.service or b[6],26),note=S.Clean(b.note,46),
        team=number(b.team or b[8],1,3),seats=seats,queue=number(b.queue,0,40),
        danger=number(b.danger,0,2),dangerSecs=number(b.dangerSecs,0,3600),
        showPass=b.showPass==true,onCall=b.onCall==true,guildHouse=b.guildHouse==true,
        summoner=S.Clean(b.summoner,36)}
end
function API.Beacon()
    if not owner or not S.ready or reading or busy() then return false,"Service unavailable" end
    if pollAt and S.Now()<pollAt then return false,"Refresh pending" end
    pollAt,reading=S.Now()+5,true
    local ok,b,why=pcall(readOffer)
    reading=nil
    if not ok then withdraw() return false,"Provider callback failed" end
    if not b then withdraw() return not why,why end
    local sent,reason=N.Offer(b)
    if not sent then withdraw() return false,reason end
    ad=b
    return true
end

local function lookup(id,buyer)
    local row=active[S.Key(buyer)]
    if row and row.id==id and owner and not reading then return row end
end
local function retire(r,rateable)
    active[r.key]=nil
    if not rateable then return end
    local n,first,oldest=0,nil,math.huge
    for key,at in pairs(finished) do
        n=n+1
        if at<oldest then oldest,first=at,key end
    end
    if n>=180 then finished[first]=nil end
    finished[r.key.."/"..r.id]=S.Now()
end
function API.Accept(id,buyer,eta,price)
    local r=lookup(id,buyer)
    if not r or r.accepted or busy() or S.Now()-r.at>=40 then return false end
    local cost=number(price==nil and r.ceiling or price,r.source=="Wuber" and 5000 or 0,r.ceiling)
    local seconds=number(eta==nil and 60 or eta,0,3600)
    if not cost or not seconds then return false end
    local ticket=copy(r)
    ticket.price,ticket.eta=cost,seconds
    if not N.Answer(ticket,"accepted",seconds) then return false end
    r.price,r.eta=cost,seconds
    r.accepted,r.progress=true,S.Now()
    return true
end
function API.Decline(id,buyer,reason)
    local r=lookup(id,buyer)
    if not r or not N.Answer(r,r.accepted and "cancelled" or "declined",reason) then return false end
    retire(r)
    return true
end
function API.Queue(id,buyer,position,eta)
    local r=lookup(id,buyer)
    local pos=number(position,1,40)
    if not r or not r.accepted or not pos or pos==r.position or busy() then return false end
    local seconds=number(eta==nil and pos*60 or eta,0,3600)
    if not seconds then return false end
    r.eta=seconds
    if not N.Answer(r,"queued",pos) then return false end
    r.position,r.progress=pos,S.Now()
    return true
end
local stages={invited=true,summoning=true,portal=true,failed=true,arrived=true,paid=true,done=true,gift=true}
function API.Status(id,buyer,stage)
    if stage=="waiting" then stage="portal" end
    local r=lookup(id,buyer)
    if not r or not r.accepted or not stages[stage] or busy() then return false end
    if not N.Answer(r,stage) then return false end
    r.progress=S.Now()
    if stage=="paid" or stage=="done" then retire(r,true) end
    return true
end
local function detach()
    withdraw()
    for _,r in pairs(active) do N.Answer(r,"cancelled","closed") end
    owner,source,pollAt=nil,nil,nil
    active,finished={},{}
    announce()
end
function API.SetDriver(provider)
    if reading or changing then return false end
    if provider==nil then
        if owner and next(active) then return false,"Finish pending rides first" end
        if owner then detach() end
        return true
    end
    if type(S.Plain(provider))~="table" then return false end
    if owner then return source==provider end
    if busy() then return false,"Another role is active" end
    local p={name=S.Clean(provider.name,64)}
    if p.name=="" then return false,"A provider name is required" end
    for _,k in ipairs({"beacon","onRequest","onCancel","onRating","onArrival","onSummonAccepted"}) do
        if type(provider[k])=="function" then p[k]=provider[k] end
    end
    if not p.beacon or not p.onRequest then return false,"Missing provider callbacks" end
    source,owner=provider,p
    if S.ready then N.Connect() API.Beacon() end
    announce()
    return true
end

S.On("REQUEST",function(req)
    if not owner then return end
    local key=S.Key(req.name)
    local count=0
    for _ in pairs(active) do count=count+1 end
    local reason
    if busy() or not ad or ad.state=="paused" or ad.dest~=req.dest then reason="closed"
    elseif active[key] then reason="busy"
    elseif count>=40 or ad.seats==0 then reason="full"
    elseif req.price<ad.price then reason="price" end
    if reason then N.Answer(req,"declined",reason) return end
    local r=copy(req)
    r.key,r.buyerKey,r.buyer=key,key,req.name
    r.price,r.ceiling=ad.price,ad.price
    active[key]=r
    local ok=pcall(owner.onRequest,copy(r))
    if not ok and active[key]==r and not r.accepted then API.Decline(r.id,r.name,"busy") end
end)
S.On("CANCEL",function(name,id)
    local r=active[S.Key(name)]
    if r and r.id==id then
        retire(r)
        if owner.onCancel then S.Guard(owner.onCancel,id,name) end
    end
end)
S.On("RATING",function(name,id,stars)
    local key=S.Key(name).."/"..id
    local r=lookup(id,name)
    if not owner or (not finished[key] and not (r and r.accepted)) then return end
    finished[key]=nil
    if owner.onRating then S.Guard(owner.onRating,id,name,stars) end
end)
local function pass(callback)
    return function(name,id)
        local r=lookup(id,name)
        if r and r.accepted and owner[callback] then S.Guard(owner[callback],id,name) end
    end
end
S.On("ARRIVAL",pass("onArrival"))
S.On("SUMMON_ACCEPTED",pass("onSummonAccepted"))
S.On("SECOND",function(t)
    if not owner then return end
    if busy() then detach() return end
    for key,at in pairs(finished) do if t-at>=900 then finished[key]=nil end end
    for _,r in pairs(active) do
        if t-(r.progress or r.at)>=(r.accepted and 1800 or 40) then
            N.Answer(r,"cancelled","closed")
            retire(r)
            if owner and owner.onCancel then S.Guard(owner.onCancel,r.id,r.name) end
        end
    end
    if not pollAt or t>=pollAt then API.Beacon() end
end)

-- Public methods fail closed on inaccessible or malformed third-party values.
local function expose(fn)
    return function(...)
        local ok,result,detail=pcall(fn,...)
        if ok then return result,detail end
        return false,"Provider call failed"
    end
end
local public={version=API.version}
for key,fn in pairs(API) do if type(fn)=="function" then public[key]=expose(fn) end end
S.API=public
