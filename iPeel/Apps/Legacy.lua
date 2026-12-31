-- Read the running addon's public list only on clients where the player
-- already enabled it. Never impersonate it or install/change its provider.
local _, P = ...
local S=P.Mobility
local function call(key,...)
    local w=S.Legacy()
    if not w or not w.db then return nil end
    return S.Read(w[key],...)
end
local function sane(row)
    row=S.Plain(row)
    if type(row)~="table" then return end
    for _,k in ipairs({"told","addr","name","key","heard","seen","mapID","x","y","state","seats"}) do
        local v=row[k]
        if (issecretvalue and issecretvalue(v)) or (canaccessvalue and not canaccessvalue(v)) then return end
    end
    if row.told or type(row.key)~="string" or row.key=="" then return end
    local name,dest,price=S.Clean(row.addr or row.name),S.Clean(row.dest,80),S.Num(row.price)
    if name=="" or dest=="" or not price or price<0 or price>99999999 or S.IsBlocked(name) then return end
    return {name=name,dest=dest,price=price,state=S.Clean(row.state),key=S.Plain(row.key),
        queue=S.Num(row.queue),map=S.Num(row.mapID),x=S.Num(row.x),y=S.Num(row.y),
        note=S.Clean(row.note),seen=S.Num(row.heard) or S.Num(row.seen),source="Wuber",bridge=true,
        seats=S.Num(row.seats),via=S.Clean(row.via)}
end
function S.ImportListings(out)
    if not S.Legacy() or S.prefs.bridge==false then return end
    local rows=S.Read(WuberAPI and WuberAPI.Drivers)
    if type(rows)~="table" then return end
    for i=1,math.min(#rows,500) do
        local d=S.Read(sane,rows[i])
        if d and not out[S.Key(d.name)] and d.key then out[S.Key(d.name)]=d end
    end
end
function S.OldTrip()
    local w=S.Legacy()
    if not w or not call("RideActive") or type(w.ride)~="table" then return end
    local r=w.ride
    return {id=r.id,name=S.Clean(r.addr or r.driver),price=S.Num(r.price),dest=S.Clean(r.dest),state=r.state,
        position=S.Num(r.position),stage=S.Clean(r.stage),at=S.Num(r.at),source="Wuber",bridge=true}
end
function S.OldBusy()
    return S.Legacy() and (S.OldTrip() or call("DriverBeacon")) or false
end
function S.OldRequest(d,snapshot)
    if S.Busy() or S.OldBusy() or S.Net.ride or S.Driver.Active() then return false,"Finish your other trip first." end
    local offers={}
    S.ImportListings(offers)
    local v=offers[S.Key(d.name)]
    if snapshot and not S.SameWorldOffer(v,snapshot) then return false,S.WorldL("Offer changed. Check again.") end
    if not v or d.key~=v.key or d.price~=v.price or d.dest~=v.dest or v.state=="paused" then
        return false,"This listing changed. Check the current fare."
    end
    local r,why=call("RequestRide",d.key)
    return type(r)=="table",why
end
function S.OldCancel(id)
    local r=S.OldTrip()
    if r and r.id==id and not S.Busy() then
        if r.state=="arrived" or r.state=="paying" then return call("EndRide","rider") end
        return call("CancelRide")
    end
end
function S.OldShow(where)
    local w=S.Legacy()
    if S.Busy() or not w or not w.UI or not w.UI.Show then return S.Note("The original view is unavailable.") end
    if S.Net.ride or S.Driver.Active() then return S.Note("Finish your Taxi session before switching.") end
    local ok,res=pcall(w.UI.Show,where)
    if not ok or res==false then return S.Note("That Wuber view is unavailable in this mode.") end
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
S.On("READY",function()
    local w=S.Legacy()
    if not w or type(w.Listen)~="function" then return end
    local function redraw()
        local page=S.Current()
        if page=="ride" or page=="stops" or page=="details" or page=="driverInfo" or page=="track" then S.Refresh() end
    end
    S.Read(w.Listen,"DRIVERS",redraw)
    S.Read(w.Listen,"RIDE",redraw)
end)
