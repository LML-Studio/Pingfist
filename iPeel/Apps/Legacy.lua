-- Read the running addon's public list only on clients where the player
-- already enabled it. Never impersonate it or install/change its provider.
local _, P = ...
local S=P.Mobility
local function call(key,...)
    local w=S.Legacy()
    if not w or not w.db then return nil end
    return S.Read(w[key],...)
end
local function timestamp(n,now)
    n=S.Num(n)
    if n and n>=0 and n<=now then return n end
end
-- WuberAPI v3 reads the list. Discovery and rider controls belong to Wuber.
-- Never use a partial owner to start a second search on its channel.
function S.LegacyReader()
    if not S.WuberEnabled() then return end
    local w=S.Plain(S.Legacy())
    if type(w)~="table" or type(S.Plain(w.db))~="table" then return end
    local api=S.Plain(w.API) or S.Plain(WuberAPI)
    local reader=type(api)=="table" and S.Plain(api.Drivers)
    if type(reader)=="function" then return reader,S.Plain(w.Ping),w end
end
-- 2.9.28 has no public subscription for another buyer screen. Its channel
-- planner consults Eats.Listening for background food demand. A short
-- subscription can extend that predicate, never UI.IsShown, a network
-- check, an order API or a saved setting. Wuber still decides whether it
-- can join, stay, send and accept replies. Leave other versions untouched.
local function module(w,name)
    local modules=S.Plain(w.modules)
    if type(modules)~="table" or not S.Plain(modules[name]) then return end
    local api=S.Read(S.Plain(w.Mod),name)
    if type(api)=="table" then return api end
end
function S.EndFoodListen(q)
    if q.ended then return end
    q.ended=true
    if q.listening and S.Plain(q.eats.Listening)==q.listening then
        q.eats.Listening=q.original
    end
end
function S.BeginFoodListen(q,valid)
    local w,e=q.owner,q.eats
    if w.IsTestBuild and S.Read(w.IsTestBuild)~=false then return end
    if not e.Listening then return "normal" end
    if S.Plain(w.VERSION)~="2.9.28" or S.Plain(w.loggedIn)~=true
        or type(S.Plain(w.OnNetwork))~="function" then return end
    local slots=module(w,"Net.ChannelSlots")
    local channels=module(w,"Net.Channels")
    local mage=module(w,"Eats.Mage")
    local offer=module(w,"UI.Eats.Offer")
    if not slots or not channels or not mage or not offer or type(e.IsOn)~="function"
        or type(e.MyOrder)~="function" or type(w.CheckChannel)~="function" then return end
    q.why,q.off=S.Plain(mage.askWhy),S.Plain(channels.off)
    if type(q.why)~="function" or S.Read(q.off)~=false then return end
    local ok,reason=pcall(q.why)
    if not ok or reason~=nil or not valid(q) then return end
    local used=S.Read(slots.inUse)
    if used==true then return "normal" end
    local original=S.Plain(e.Listening)
    if used~=false or w.CHANNEL_SLOTS_ON~=true or w.CHANNEL_CYCLE_ON~=true
        or type(original)~="function" or S.Plain(offer.Listening)~=original
        or S.Read(original)~=false or not valid(q) or e.Listening~=original then return end
    q.original=original
    q.listening=function(...)
        local own=original(...)
        if own~=false or q.ended then return own end
        return S.Read(valid,q)==true
    end
    -- Arm cleanup before installing. Even a failed or cancelled query
    -- cannot keep a stale subscription alive or undo another addon's edit.
    C_Timer.After(math.max(0,q.untilAt-S.Now()),function() S.EndFoodListen(q) end)
    e.Listening=q.listening
    return "listening"
end
-- The 2.9.28 opening round has a separate budget. Its 120 s guard lives
-- in the window tick, outside WhisperRound itself. Read the same clock
-- only on that known build, and only from an already registered module.
-- Other builds retain Ping. A visible window runs its own opening round.
function S.LegacyOpening(w,now)
    local ui=S.Plain(w.UI)
    if type(ui)~="table" then return end
    local shown=S.Read(S.Plain(ui.IsShown))
    if shown==true then return nil,true end
    local round,modules=S.Plain(w.WhisperRound),S.Plain(w.modules)
    if shown~=false or S.Plain(w.VERSION)~="2.9.28" or type(round)~="function"
        or type(modules)~="table" or not S.Plain(modules["Net.Discovery"]) then return end
    local discovery=S.Read(S.Plain(w.Mod),"Net.Discovery")
    local state=type(discovery)=="table" and S.Plain(discovery.round)
    if type(state)~="table" then return end
    if S.Plain(state.loginDone)==false then return nil,true,"starting" end
    if S.Plain(state.loginDone)~=true then return end
    local opened=S.Num(state.lastOpen)
    if opened then
        if now-opened>120 then return round end
        return nil,true
    end
end
local function sane(row)
    row=S.Plain(row)
    if type(row)~="table" then return end
    for _,k in ipairs({"told","addr","name","key","heard","seen","mapID","x","y","state","seats",
        "dest","price","via","queue","whisperAt","chanAt","chanPlace","faction","ruleset",
        "note","service","summoner","danger","dangerAt","guildHouse","avgSummon","ahead"}) do
        local v=row[k]
        if (issecretvalue and issecretvalue(v)) or (canaccessvalue and not canaccessvalue(v)) then return end
    end
    if row.told or type(row.key)~="string" or row.key=="" then return end
    local name,dest,price=row.addr or row.name,row.dest,S.Num(row.price)
    if not S.Net.BridgeMatch(name,row.key,row.faction,row.ruleset) or S.IsBlocked(name) then return end
    if not price or price%1~=0 or price<5000 or price>99999999 or S.Clean(dest,60)~=dest or dest=="" then return end
    if row.state~="open" and row.state~="busy" then return end
    local seats,queue=S.Num(row.seats),S.Num(row.queue)
    if row.seats~=nil and (not seats or seats<0 or seats>40 or seats%1~=0) then return end
    if not queue or queue<0 or queue>40 or queue%1~=0 then queue=0 end
    local ahead=S.Num(row.ahead)
    if row.state=="open" and (ahead==1 or ahead==2) then queue=math.max(queue,ahead) end
    local now=S.Now()
    local seen=timestamp(row.heard or row.seen,now)
    if not seen then return end
    local whisper=timestamp(row.whisperAt,seen)
    local channel=S.Num(row.chanPlace) and timestamp(row.chanAt,seen)
    local x,y=S.Num(row.x),S.Num(row.y)
    if not x or not y or x<0 or x>1 or y<0 or y>1 then x,y=nil,nil end
    -- Retain the owner's exact lookup key for RequestRide. iPeel deduplicates
    -- by its own canonical name, including the client's localized lowercase.
    local danger,avg=S.Num(row.danger),S.Num(row.avgSummon)
    local d={name=name,dest=dest,price=price,state=row.state,key=S.Key(name),ownerKey=row.key,queue=queue,
        map=S.Num(row.mapID),x=x,y=y,note=S.Clean(row.note,60),seen=seen,source="Wuber",bridge=true,
        service=S.Clean(row.service,40),summoner=S.Clean(row.summoner,64),guildHouse=row.guildHouse==true,
        danger=(danger==1 or danger==2) and danger or 0,dangerAt=timestamp(row.dangerAt,seen),
        avgSummon=avg and avg%1==0 and avg>=20 and avg<=900 and avg or nil,
        seats=seats,via=S.Clean(row.via),whisperUntil=whisper and whisper+660,channelUntil=channel and channel+660}
    if S.Net.OfferExpiry(d)>now then return d end
end
function S.ImportListings(out)
    local reader=S.Read(S.LegacyReader)
    local rows=S.Read(reader)
    if type(rows)~="table" then return end
    for i=1,math.min(#rows,500) do
        local d=S.Read(sane,rows[i])
        if d and not out[S.Key(d.name)] and d.key then out[S.Key(d.name)]=d end
    end
    return #rows<=500
end
local function trip(r)
    r=S.Plain(r)
    if type(r)~="table" then return end
    local id,name,price=S.Clean(r.id),S.Clean(S.Plain(r.addr) or r.driver),S.Num(r.price)
    if not id:match("^%a%a%a%a%a%a$") or name=="" or not price or price<0 or price>99999999 then return end
    local state=S.Clean(r.state)
    local position=(state=="requesting" or state=="accepted") and S.Num(r.position) or nil
    return {id=id,name=name,price=price,dest=S.Clean(r.dest),state=position and "queued" or state,
        position=position,stage=S.Clean(r.stage),at=S.Num(r.at),source="Wuber",bridge=true,
        confirmed=S.Plain(r.summonAccepted)==true,etaAt=S.Num(r.etaAt)}
end
function S.OldTrip()
    local w=S.Legacy()
    if w and call("RideActive") then return S.Read(trip,w.ride) end
end
function S.OldBusy()
    return S.Legacy() and (call("RideActive") or call("DriverBeacon")) or false
end
local booked
local terminal={declined=true,cancelled=true,failed=true,done=true,timeout=true}
function S.OldResult()
    local w=S.Legacy()
    if not booked or not w then return end
    local r=S.Read(trip,w.ride)
    if r and terminal[r.state] and booked.id==r.id and booked.key==S.Key(r.name) then return r end
end
S.On("RIDE",function() booked=nil end)
function S.OwnerCanSend(w)
    local net=w and S.Plain(w.net)
    local locked=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    return not (type(net)=="table" and S.Plain(net.cantSend))
        and (not locked or S.Read(locked)==false)
end
function S.OldRequest(d,snapshot)
    if not S.WuberEnabled() then return false,"Choose a current offer." end
    if S.Busy() or S.OldBusy() or S.Net.ride or S.Net.Searching() or S.Driver.Active() then return false,"Finish your other trip first." end
    if type(d)~="table" or not d.bridge or d.source~="Wuber" then return false,"Choose a current offer." end
    local v=S.Net.ActiveOffers()[S.Key(d.name)]
    if snapshot and not S.SameWorldOffer(v,snapshot) then return false,S.WorldL("Offer changed. Check again.") end
    if not v or not v.bridge or d.key~=v.key or d.ownerKey~=v.ownerKey or d.price~=v.price or d.dest~=v.dest or d.state~=v.state then
        return false,"This listing changed. Check the current fare."
    end
    local w=S.Legacy()
    if not w or type(w.RideActive)~="function" or type(w.RequestRide)~="function" or type(w.CancelRide)~="function" then
        return false,"Trip controls are unavailable."
    end
    if not S.OwnerCanSend(w) then return false,"Messages unavailable. Check the original ride controls." end
    local r,why=call("RequestRide",v.ownerKey)
    local view=S.Read(trip,r)
    if not view or S.Key(view.name)~=d.key then return false,S.Clean(why)~="" and S.Clean(why) or "Could not request this ride." end
    booked={id=view.id,key=d.key}
    return true
end
function S.OldCancel(id,complete)
    local r=S.OldTrip()
    if r and r.id==id and not S.Busy() then
        if (r.state=="arrived" or r.state=="paying")~=complete then return false,"Review the updated ticket." end
        if complete then return call("EndRide","rider") end
        return call("CancelRide")
    end
end
S.Page("legacy",function(ui)
    ui:Title("Wuber compatibility")
    ui:Toggle("Shared offers (Taxi + food)",S.WuberEnabled(),S.SetWuberEnabled)
    if not S.Legacy() then
        ui:Text("Taxi runs on its own. Choose a compatible channel under Network for riders and drivers using Wuber.")
        ui:Action("Network",function() S.Go("network") end)
        return
    end
    ui:Text("Opening Taxi can ask Wuber to check up to 40 contacts. Find uses its regular search. Wuber controls these requests even after Taxi closes.")
    ui:Text("Taxi and DoughDash check for offers at login when enabled. Manage startup checks in Network.")
    ui:Action("Network",function() S.Go("network") end)
end)
local listening
local function listen()
    local w=S.Legacy()
    if not w or listening==w or type(w.Listen)~="function" then return end
    listening=w
    local function redraw()
        local page=S.Current()
        if page=="ride" or page=="stops" or page=="details" or page=="driverInfo" or page=="track"
            or page=="places" or page=="place" or page=="saved" then S.Refresh() end
    end
    S.Read(w.Listen,"DRIVERS",function()
        if listening==w and S.WuberEnabled() then
            -- Map refresh only. Do not report a fictitious driver removal
            -- through the public iPeel provider's keyed DRIVERS event.
            S.Emit("LEGACYDRIVERS")
            redraw()
        end
    end)
    S.Read(w.Listen,"RIDE",redraw)
end
S.On("READY",listen)
S.On("ADDON_LOADED",function(name) if S.Plain(name)=="Wuber" then listen() end end)
