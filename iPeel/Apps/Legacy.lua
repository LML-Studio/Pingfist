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
local function sane(row)
    row=S.Plain(row)
    if type(row)~="table" then return end
    for _,k in ipairs({"told","addr","name","key","heard","seen","mapID","x","y","state","seats",
        "dest","price","via","queue","whisperAt","chanAt","chanPlace","faction","ruleset"}) do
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
    local now=S.Now()
    local seen=timestamp(row.heard or row.seen,now)
    if not seen then return end
    local whisper=timestamp(row.whisperAt,seen)
    local channel=S.Num(row.chanPlace) and timestamp(row.chanAt,seen)
    local x,y=S.Num(row.x),S.Num(row.y)
    if not x or not y or x<0 or x>1 or y<0 or y>1 then x,y=nil,nil end
    local d={name=name,dest=dest,price=price,state=row.state,key=row.key,queue=queue,
        map=S.Num(row.mapID),x=x,y=y,note=S.Clean(row.note,60),seen=seen,source="Wuber",bridge=true,
        seats=seats,via=S.Clean(row.via),whisperUntil=whisper and whisper+660,channelUntil=channel and channel+660}
    if S.Net.OfferExpiry(d)>now then return d end
end
function S.ImportListings(out)
    if not S.Legacy() or S.prefs.bridge==false then return end
    local rows=S.Read(type(WuberAPI)=="table" and WuberAPI.Drivers)
    if type(rows)~="table" then return end
    for i=1,math.min(#rows,500) do
        local d=S.Read(sane,rows[i])
        if d and not out[S.Key(d.name)] and d.key then out[S.Key(d.name)]=d end
    end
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
function S.OldRequest(d,snapshot)
    if S.Busy() or S.OldBusy() or S.Net.ride or S.Net.Searching() or S.Driver.Active() then return false,"Finish your other trip first." end
    if type(d)~="table" or not d.bridge or d.source~="Wuber" then return false,"Choose a current offer." end
    local v=S.Net.ActiveOffers()[S.Key(d.name)]
    if snapshot and not S.SameWorldOffer(v,snapshot) then return false,S.WorldL("Offer changed. Check again.") end
    if not v or not v.bridge or d.key~=v.key or d.price~=v.price or d.dest~=v.dest or d.state~=v.state then
        return false,"This listing changed. Check the current fare."
    end
    local w=S.Legacy()
    if not w or type(w.RideActive)~="function" or type(w.RequestRide)~="function" or type(w.CancelRide)~="function" then
        return false,"Trip controls are unavailable."
    end
    local r,why=call("RequestRide",d.key)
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
function S.OldShow(where)
    local w=S.Legacy()
    if S.Busy() or not w or not w.UI or not w.UI.Show then return S.Note("The original view is unavailable.") end
    if S.Net.ride or S.Driver.Active() then return S.Note("Finish your Taxi session before switching.") end
    local ok,res=pcall(w.UI.Show,where)
    if not ok or res==false then return S.Note("That view is unavailable in this mode.") end
    S.Close()
end
S.Page("legacy",function(ui)
    ui:Title("Wuber compatibility")
    if not S.Legacy() then
        ui:Text("Taxi runs on its own. Choose a compatible channel under Network for riders and drivers using Wuber.")
        ui:Action("Network",function() S.Go("network") end)
        return
    end
    ui:Text("Wuber is running. It handles its own channel and may contact the original directory. Taxi runs a separate channel.")
    ui:Toggle("Include Wuber offers",S.prefs.bridge~=false,function(v) S.prefs.bridge=v end)
    ui:Text("These shortcuts open the separate original add-on. Its own settings and data apply.")
    for _,p in ipairs({{"Ride","Ride"},{"Drive","Drive"},{"Clickers","Clickers"},{"Settings","settings"}}) do
        local screen=p[2]
        ui:Action("Wuber   /   "..p[1],function() S.OldShow(screen) end)
    end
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
    S.Read(w.Listen,"DRIVERS",redraw)
    S.Read(w.Listen,"RIDE",redraw)
end
S.On("READY",listen)
S.On("ADDON_LOADED",function(name) if S.Plain(name)=="Wuber" then listen() end end)
