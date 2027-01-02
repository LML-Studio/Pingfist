local _, P = ...
local S=P.Mobility
local N=S.Net
local book,chosen,destination,search,query,priceLimit,sort,starred,openOnly,busyAt
local category,driverQuery,pickup
local orders={"Suggested","Lowest price","Shortest line","Recent","Favourites"}
local memo,watchSeen,muted,aliases={}, {}, {}, {}
local key,clean,coin,now=S.Key,S.Clean,S.Gold,S.Now
local floor,abs,min,max=math.floor,math.abs,math.min,math.max
local function go(id) return function() S.Go(id) end end
local function nav(ui,t,s,id,icon,right) ui:Row(t,s,go(id),right or "Open",S.Icon(icon)) end
local function stamp(t) return date("%d %b   %H:%M",t) end
local function age(t)
    if not t then return "Live" end
    local v=max(0,floor(now()-t))
    return v<60 and (v.."s") or (floor(v/60).."m")
end
local function nick(name)
    if not S.prefs.private then return name end
    local k=key(name)
    if not aliases[k] then
        aliases[k]="Warlock "..(#aliases+1)
        aliases[#aliases+1]=k
    end
    return aliases[k]
end
S.Nick=nick
local function retain(t,k,v)
    local n=0
    for _ in pairs(t) do n=n+1 end
    if n>=160 and not t[k] and v then S.Note("This list is full. Remove an entry to make room.") return end
    t[k]=v or nil
end
function S.IsBlocked(name,knownKey) return book and book.hidden[knownKey or key(name)]~=nil or false end
local function fav(name) return book.fav[key(name)]~=nil end
local function flipFav(name)
    retain(book.fav,key(name),not fav(name) and name)
    S.Refresh()
end
local function watch(dest)
    retain(book.watch,dest,not book.watch[dest] and true)
    S.Refresh()
end
local function normalize(s) return (s:lower():gsub("[^%w\128-\255]","")) end
local aliasesToPlace={org="Orgrimmar",og="Orgrimmar",uc="Undercity",sw="Stormwind",ifg="Ironforge",["if"]="Ironforge",
    tb="Thunder Bluff",xr="Crossroads",bb="Booty Bay",brm="Blackrock Mountain",lhc="Light's Hope Chapel",
    sfk="Shadowfang Keep",wc="Wailing Caverns",sm="Scarlet Monastery",dm="Dire Maul",zg="Zul'Gurub",zf="Zul'Farrak",
    brd="Blackrock Depths",rfc="Ragefire Chasm",rfk="Razorfen Kraul",bfd="Blackfathom Deeps",scholo="Scholomance",
    strat="Stratholme",mc="Molten Core",darn="Darnassus",ratchet="Ratchet"}
local function similar(a,b)
    if #a<5 or #a>40 or abs(#a-#b)>1 then return false end
    local i,j,errors=1,1,0
    while i<=#a and j<=#b do
        if a:byte(i)==b:byte(j) then i,j=i+1,j+1
        elseif errors>0 then return false
        else
            errors=errors+1
            if #a==#b and a:byte(i+1)==b:byte(j) and a:byte(i)==b:byte(j+1) then i,j=i+2,j+2
            elseif #a>#b then i=i+1 elseif #b>#a then j=j+1 else i,j=i+1,j+1 end
        end
    end
    return errors+max(#a-i+1,#b-j+1)<=1
end
local function match(q,text)
    if q=="" then return true end
    local a,b=normalize(q),normalize(text)
    local full=aliasesToPlace[a]
    return b:find(a,1,true)~=nil or full and normalize(full)==b or similar(a,b)
end
local function collect()
    return N.Listings(true)
end
local function availability(d)
    if d.seats==0 then return 3,"Full" end
    if d.state=="open" then return 1,"Open" end
    if d.state=="busy" then return 2,"Busy" end
    return 3,"Paused"
end
local function before(a,b)
    local left,right=availability(a),availability(b)
    if left~=right then return left<right end
    if sort=="Suggested" and book.watch[a.dest]~=book.watch[b.dest] then return book.watch[a.dest]==true end
    if (sort=="Suggested" or sort=="Favourites") and next(book.fav) then
        local saved=fav(a.name)
        if saved~=fav(b.name) then return saved end
    end
    if sort=="Recent" and (a.seen or 0)~=(b.seen or 0) then return (a.seen or 0)>(b.seen or 0) end
    if (sort=="Suggested" or sort=="Shortest line") and (a.queue or 0)~=(b.queue or 0) then
        return (a.queue or 0)<(b.queue or 0)
    end
    if a.price~=b.price then return a.price<b.price end
    return a.name<b.name
end
local function filtered()
    return starred or priceLimit or openOnly
end
local function clearFilters()
    starred,openOnly,priceLimit=false,false,nil
end
-- Names on the wire must match exactly for a multi-driver request.
-- A busy or full listing cannot lower the advertised open fare.
local function stations(q,only)
    local byName,ordered={},{}
    for _,d in pairs(collect()) do
        if (not only or d.dest==only) and (not starred or fav(d.name))
            and (not priceLimit or d.price<=priceLimit) and (not openOnly or availability(d)==1)
            and (not q or match(q,d.dest) or not S.prefs.private and match(q,d.name)) then
            local stop=byName[d.dest]
            if not stop then
                stop={name=d.dest,offers={},open=0}
                byName[d.dest]=stop
                ordered[#ordered+1]=stop
            end
            local rank=availability(d)
            if rank==1 then stop.open=stop.open+1 end
            if not stop.rank or rank<stop.rank then stop.rank,stop.low=rank,d.price
            elseif rank==stop.rank then stop.low=min(d.price,stop.low) end
            stop.offers[#stop.offers+1]=d
        end
    end
    for _,stop in ipairs(ordered) do table.sort(stop.offers,before) end
    table.sort(ordered,function(a,b) return before(a.offers[1],b.offers[1]) end)
    return byName,ordered
end
local function selectRow(d,fromMap)
    chosen={name=d.name,dest=d.dest,price=d.price,source=d.source,key=d.key,bridge=d.bridge,snapshot=fromMap}
    if fromMap then S.Open("details",true) else S.Go("details") end
end
function S.SameWorldOffer(d,snapshot)
    return d and N.ActiveOffer(d) and d.key==snapshot.key and d.name==snapshot.name and d.source==snapshot.source
        and d.bridge==snapshot.bridge and d.ownerKey==snapshot.ownerKey
        and d.dest==snapshot.dest and d.price==snapshot.price
        and d.state==snapshot.state and d.map==snapshot.map and d.x==snapshot.x and d.y==snapshot.y
end
-- Use an immutable snapshot from the press. Never substitute a different
-- driver, destination or fare, even when several pins shared a marker.
function S.WorldQuote(snapshot)
    if S.Busy() or not S.IsTownMap() then return false end
    local d=collect()[key(snapshot.name)]
    if not S.SameWorldOffer(d,snapshot) then return false end
    selectRow(d,snapshot)
    return true
end
local function routeTo(dest,needle)
    destination,driverQuery=dest,needle
    S.Go("place")
end
S.ShowStop=routeTo
local function destinationPoint(v)
    if v.map and v.x and v.y then return v.map,v.x,v.y end
    local a=S.Atlas and S.Atlas[v.dest]
    if a then return a.map,a.x,a.y end
end
function S.Offers() return collect() end
function S.Spot(v) return destinationPoint(v) end
function S.SelectPlace(name)
    S.Open("stops")
    routeTo(name)
end
local function pin(v)
    local id,x,y=destinationPoint(v)
    if not id or not x or not y or S.Busy() then return S.Note("No map point available right now.") end
    local ok=false
    if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
        and S.Read(C_Map.CanSetUserWaypointOnMap,id)==true then
        local p=S.Read(UiMapPoint.CreateFromCoordinates,id,x,y)
        if p then
            local sent,result=pcall(C_Map.SetUserWaypoint,p)
            ok=sent and result~=false
        end
    end
    S.ShowMap(id,x,y)
    S.Note((ok and "Waypoint requested" or v.dest).."   /   "..("%.1f, %.1f"):format(x*100,y*100))
end
local function mapLine(ui,d)
    local id,x,y=destinationPoint(d)
    if not id or not x or not y then return end
    local info=S.Read(C_Map and C_Map.GetMapInfo,id)
    local zone=info and clean(info.name) or d.dest
    ui:Row(zone,("%.1f, %.1f   /   %s"):format(x*100,y*100,d.x and "Reported position" or "Area centre"),
        function() pin(d) end,"Map","map")
end
local function origin()
    local zone=S.Location()
    return zone~="" and zone or "Your location"
end
local function fare(d)
    return (d.gift or d.price==0) and "Free" or coin(d.price)
end
local function status(d)
    local _,label=availability(d)
    if (d.queue or 0)>0 then return label.."  /  "..d.queue.." ahead" end
    return label
end
local function danger(d)
    return (d.danger or 0)>0 and now()-(d.dangerAt or 0)<180 and d.danger or 0
end
local function summary(stop)
    if #stop.offers==1 then return status(stop.offers[1]).."  /  "..nick(stop.offers[1].name) end
    local count=#stop.offers.." drivers"
    if stop.open>0 then return count.."  /  "..stop.open.." open" end
    return count.."  /  "..(stop.rank==2 and "Busy" or "Unavailable")
end
local function lowFare(stop)
    if stop.rank==3 then return "N/A" end
    if #stop.offers==1 then return fare(stop.offers[1]) end
    return "From "..coin(stop.low)
end
local function drawStop(ui,stop,quick)
    local name=stop.name
    ui:Stop(name,summary(stop),lowFare(stop),function()
        if quick and #stop.offers==1 then selectRow(stop.offers[1])
        else routeTo(name,quick and not match(search,name) and search or nil) end
    end,book.watch[name] and "Watching" or nil)
end
local function drawOffer(ui,d)
    local report=danger(d)
    local line=report==2 and "High PvP risk" or report==1 and "PvP activity" or age(d.seen)
    ui:Row(nick(d.name),status(d).."  /  "..line,function() selectRow(d) end,
        fare(d),fav(d.name) and "star" or "cab")
end
local function currentRide() return N.ride or S.OldTrip() end
local function warn(result,reason)
    if not result then S.Note(clean(reason)~="" and clean(reason) or "That action is no longer available.") end
    return result
end
local function refreshList()
    if S.Busy() then return S.Note("Try again outside combat.") end
    if busyAt and now()-busyAt<15 then return S.Note("Please wait before searching again.") end
    local sent,reason=N.Find()
    if sent then busyAt=now() end
    S.Note(sent and "Checking for offers through in-game messages." or reason or "Check the channel under Network.")
    S.Refresh()
end
local function groupedWith(who)
    if not S.Read(IsInGroup) then return true end
    local raid=S.Read(IsInRaid)
    for i=1,raid and 40 or 4 do
        if key(S.Unit((raid and "raid" or "party")..i))==key(who) then return true end
    end
    return false
end
local function canRequest(d)
    if not d or S.IsBlocked(d.name) then return false,"This offer is no longer available." end
    if not S.ready or S.Busy() then return false,"Try outside combat." end
    if currentRide() or N.Searching() or S.Driver.Active() or S.OldBusy() then return false,"Finish your current ride, search or shift first." end
    if d.seats==0 then return false,"No seats available." end
    if d.state~="open" and d.state~="busy" then return false,"This service is paused." end
    if key(d.name)==key(S.Name()) then return false,"You cannot request your own service." end
    if not groupedWith(d.name) then return false,"You are in a different group." end
    local funds=S.Num(S.Read(GetMoney))
    if funds and funds<d.price then return false,"You have less gold than the quoted fare." end
    local zone,map,x,y=S.Location()
    if (zone~="" and zone==d.dest) or (map and d.map==map and x and d.x and d.y and abs(x-d.x)+abs(y-d.y)<.008) then
        return false,"You are already at the advertised destination."
    end
    return true
end
local function bookRide(offer)
    local name,dest,cost,src,bridge=offer.name,offer.dest,offer.price,offer.source,offer.bridge
    local snapshot=chosen and chosen.snapshot
    local risk=danger(offer)
    local terms=cost==0 and " for free?" or " for "..coin(cost).."? Pay only in the game trade window."
    if bridge then
        terms=" for "..coin(cost).."? Wuber may use credit, end a bounty and join or leave a group. Pay in the trade window."
    end
    S.Confirm("Request a summon to "..dest.." from "..nick(name)..terms,function()
        local d=collect()[key(name)]
        if snapshot and (not S.IsTownMap() or not S.SameWorldOffer(d,snapshot)) then
            return S.Note(S.WorldL("Offer changed. Check again."))
        end
        if not d or d.price~=cost or d.dest~=dest or d.source~=src or d.bridge~=bridge or d.key~=offer.key or danger(d)>risk then
            return S.Note("Offer changed. Review it before booking.")
        end
        if not warn(canRequest(d)) then return end
        local fn=d.bridge and S.OldRequest or N.Request
        if warn(fn(d,snapshot)) then S.Go("track") end
    end)
end
local function bookMany(where,candidates,maxPrice)
    local risk=0
    for _,c in ipairs(candidates) do risk=max(risk,c.risk) end
    local caution=risk==2 and " High PvP danger reported." or risk==1 and " PvP activity reported." or ""
    S.Confirm("Try up to "..#candidates.." drivers for "..where..", cheapest first? Limit "..coin(maxPrice)..". One request at a time."..caution,function()
        if S.Read(IsInGroup) then return S.Note("Use a single offer while grouped.") end
        local live=collect()
        local checked={}
        for _,c in ipairs(candidates) do
            local d=live[key(c.name)]
            if d and d.dest==where and not d.bridge and d.source==c.source and d.price==c.price and d.price<=maxPrice
                and d.state=="open" and danger(d)<=c.risk and canRequest(d) then checked[#checked+1]=d end
        end
        if #checked<1 then return S.Note("These offers are no longer available.") end
        if warn(N.Book(checked,maxPrice)) then S.Go("track") end
    end)
end
local function whisper(name,text)
    if not S.IsBlocked(name) then warn(S.SendChat(text,"WHISPER",name),"Whisper unavailable.") end
end
local function searchFor(q)
    search=clean(q,60)
    S.Go("stops")
end
function S.Search(q)
    search=clean(q,60)
    S.Open("stops")
end
local function activeCard(ui,r)
    ui:Stop(r.dest,nick(r.name).."  /  "..(r.state or "Active"),fare(r),go("track"),P.L("Track"))
end
local function browse(q,kind)
    query,category=q or "",kind
    S.Go("places")
end
local function namedStop(q)
    local needle=normalize(q)
    if aliasesToPlace[needle] then return aliasesToPlace[needle] end
    for name in pairs(S.Atlas) do
        if normalize(name)==needle then return name end
    end
end
local function requestRide()
    if search~="" then S.PinWish(namedStop(search) or search)
    else S.Go("bounty") end
end
local function resetSearch()
    if search=="" then clearFilters() end
    searchFor("")
end
local function lastStop()
    for _,trip in ipairs(S.History()) do
        if trip.kind=="Ride" and trip.dest~="" then return trip.dest end
    end
end
local function quickPlaces(ui)
    local recent=lastStop()
    ui:Title(P.L("Quick stops"))
    if recent then
        ui:Stop(recent,P.L("Last destination"),P.L("Plan again"),function() routeTo(recent) end)
    end
    ui:Pair(P.L("Cities & towns"),function() browse("","town") end,P.L("Dungeons"),function() browse("","dungeon") end)
end
S.Page("ride",function(ui)
    local r=currentRide()
    local active=r or N.Searching()
    local line=r and P.L("Track  /  %s"):format(r.dest) or active and P.L("Follow your search") or P.L("Browse destinations and fares")
    local jobs=S.Driver.Count()
    local drive=jobs>0 and (jobs==1 and P.L("1 rider waiting") or P.L("%d riders waiting"):format(jobs)) or
        S.Driver.Active() and S.ShiftLabel(S.Driver.Status()) or P.L("Set a fare for your location")
    ui:TaxiChoices(line,go(active and "track" or "stops"),drive,go("drive"))
end)
S.Page("stops",function(ui)
    local r=currentRide()
    local _,stops=stations(search)
    local limited=filtered() or search~=""
    local clearLabel=search~="" and P.L("Clear search") or P.L("Clear filters")
    if r then
        activeCard(ui,r)
    elseif N.Searching() then
        nav(ui,P.L("Finding your next driver"),P.L("Follow or stop the search"),"track","ticket",P.L("Track"))
    else
        ui:Banner(P.L("Where to?"),P.L("From %s"):format(origin()),"map")
    end
    ui:Pair(P.L("Find drivers"),refreshList,P.L("Search & sort"),go("riderTools"),"primary")
    if S.IsTownMap() and not S.Busy() then
        ui:Row(P.L("Map"),P.L("See driver locations"),S.OpenTaxiMap,P.L("Open"),"map")
    end
    if limited then
        local detail=search~="" and search or "Price, favourites or availability"
        ui:Row(clearLabel,detail,resetSearch,P.L("Clear"),"close")
    end
    if #stops>0 then
        ui:Title(#stops..(#stops==1 and " destination" or " destinations").."   /   "..sort)
        for _,stop in ipairs(stops) do drawStop(ui,stop,true) end
    else
        if limited then
            ui:Title(P.L("No matching offers"))
            if search~="" then
                local target=namedStop(search)
                if S.Atlas[target] then
                    ui:Stop(target,"No matching offer  /  Map & alerts","Plan",function() routeTo(target) end)
                else ui:Action(P.L("Search the atlas"),function() browse(search) end) end
            end
        else
            nav(ui,P.L("No rides listed yet"),N.Status(),"network","bolt",P.L("Network"))
        end
    end
    ui:Pair(P.L("All stops"),function() browse() end,P.L("Post a request"),requestRide)
    if #stops==0 and not limited then quickPlaces(ui) end
    S.WeekLink(ui)
end)
S.Page("riderTools",function(ui)
    ui:Title(P.L("Find a ride"))
    ui:Input(S.prefs.private and P.L("Destination") or P.L("Destination or driver"),search,searchFor,52)
    ui:Pair(P.L("Sort & filter"),go("filters"),P.L("Saved"),go("saved"))
    ui:Pair(P.L("All stops"),function() browse() end,P.L("Flight planner"),go("flights"))
    quickPlaces(ui)
end)
S.Page("filters",function(ui)
    ui:Title(P.L("Fares"))
    ui:Toggle(P.L("Open now"),openOnly,function(v) openOnly=v end)
    ui:Toggle(P.L("Favourites only"),starred,function(v) starred=v end)
    ui:Input("Maximum gold   /   blank for all",priceLimit and priceLimit/10000 or "",function(v)
        if v=="" then priceLimit=nil return end
        local n=S.Num((v:gsub(",",".")))
        if not n or n<0 or n>9999 then return S.Note("Enter a price from 0 to 9999 gold.") end
        priceLimit=floor(n*10000+.5)
    end,12)
    ui:Title(sort=="Suggested" and "Prioritise saved stops, queue, fare" or "Sort by   /   Open first")
    for _,name in ipairs(orders) do
        ui:Toggle(name,name==sort,function() sort=name S.prefs.sort=name end)
    end
    ui:Pair("Show stops",go("stops"),P.L("Clear filters"),clearFilters,"primary")
end)
local function reviewOffer(ui)
    if not chosen then return ui:Text("Choose a driver first.") end
    local d=collect()[key(chosen.name)]
    if chosen.snapshot and not S.SameWorldOffer(d,chosen.snapshot) then
        ui:Text(S.WorldL("Offer changed. Check again."))
        ui:Action(P.L("Back"),S.Back)
        return
    end
    if not d or d.dest~=chosen.dest or d.price~=chosen.price or d.source~=chosen.source or d.bridge~=chosen.bridge or d.key~=chosen.key then
        ui:Text("That offer has changed or ended. Review the new price before requesting.")
        ui:Pair("Check this stop",function() routeTo(chosen.dest) end,"Rides",go("stops"),"primary")
        return
    end
    return d,nick(d.name)
end
S.Page("details",function(ui)
    local d,label=reviewOffer(ui)
    if not d then return end
    ui:Ticket(origin(),d.dest,"Summon quote  /  "..S.SourceName(d.source),fare(d))
    ui:Row(label,status(d)..((d.queue or 0)>0 and "" or "  /  No queue reported"),nil,age(d.seen),"cab")
    if danger(d)>0 then
        ui:Text(d.danger==2 and "High PvP danger reported by this crew." or "This crew reports nearby PvP activity.")
    end
    if d.note and d.note~="" and not S.prefs.private then ui:Text(d.note) end
    local ticket,credit=S.Driver.Voucher(d.name)
    if ticket~="" and not d.bridge then ui:Text("Available credit up to "..coin(credit)..". The driver confirms the final fare.") end
    if d.guildHouse then ui:Text("Guild discount available. Confirm the final price with the driver.") end
    local ok,why=canRequest(d)
    if ok then ui:Action(d.price==0 and P.L("Request free summon") or P.L("Request summon for %s"):format(fare(d)),function() bookRide(d) end,"primary")
    else ui:Text(why) end
    ui:Pair(P.L("Compare routes"),function() routeTo(d.dest) end,P.L("Driver info"),go("driverInfo"))
    mapLine(ui,d)
    local fly=S.FlightInfo(d.dest)
    if fly then ui:Text("Flight comparison   /   "..fly) end
    ui:Text("Confirm the summon in WoW. Pay only in the trade window.")
end)
S.Page("driverInfo",function(ui)
    local d,label=reviewOffer(ui)
    if not d then return end
    ui:Row(label,d.dest.."  /  "..status(d),nil,fare(d),"cab")
    ui:Pair("Review offer",go("details"),
        fav(d.name) and "Unsave driver" or "Save driver",function() flipFav(d.name) end,"primary")
    if d.service and d.service~="" and not S.prefs.private then ui:Text("Service   /   "..d.service) end
    if d.avgSummon then ui:Text("Crew average   /   "..d.avgSummon.." seconds per summon") end
    ui:Action("Whisper about availability",function()
        whisper(d.name,"Are you still offering summons to "..d.dest.." for "..coin(d.price).."?")
    end)
    local _,class=S.Read(UnitClass,"player")
    if class=="MAGE" and not d.bridge then
        ui:Action("Ask for a scroll hop",function()
            S.Confirm("Ask "..label.." for a scroll hop for "..coin(d.price).."?",function() S.Driver.Hop(d,d.price) end)
        end)
    end
    local k=key(d.name)
    if not S.prefs.private then ui:Input("Private note",book.notes[k],function(v) retain(book.notes,k,v~="" and v) end,96) end
    ui:Action("Hide this driver",function()
        S.Confirm("Hide "..label.." from your offers?",function()
            retain(book.hidden,k,d.name)
            S.Go("stops")
        end)
    end,"danger")
end)
S.Page("places",function(ui)
    local spots,available={},stations()
    for name,p in pairs(S.Atlas) do
        if (not category or p.kind==category or category=="town" and p.kind=="city") and match(query,name) then
            spots[#spots+1]=name
        end
    end
    if not category then
        for name in pairs(available) do
            if not S.Atlas[name] and match(query,name) then spots[#spots+1]=name end
        end
    end
    table.sort(spots,function(a,b)
        local left,right=available[a],available[b]
        if left and right then return before(left.offers[1],right.offers[1]) end
        if left or right then return left~=nil end
        if book.watch[a]~=book.watch[b] then return book.watch[a]==true end
        return a<b
    end)
    local title=category=="town" and "Cities & towns" or category=="dungeon" and "Dungeons" or "All stops"
    ui:Input("Stop name or abbreviation",query,function(v) browse(clean(v,50),category) end,50)
    ui:Pair("World map",function() S.ShowMap() end,"Saved",go("saved"))
    ui:Pair(category=="town" and "All stops" or "Cities & towns",function() browse(query,category~="town" and "town") end,
        category=="dungeon" and "All stops" or "Dungeons",function() browse(query,category~="dungeon" and "dungeon") end)
    if filtered() then ui:Action("Clear fare filters",clearFilters) end
    ui:Title(title.."   /   "..#spots)
    for _,name in ipairs(spots) do
        if available[name] then drawStop(ui,available[name])
        else
            local kind=S.Atlas[name].kind
            local label=kind:sub(1,1):upper()..kind:sub(2)
            ui:Stop(name,label.."  /  Map & alerts","Plan",function() routeTo(name) end,book.watch[name] and "Watching" or nil)
        end
    end
    if #spots==0 then ui:Action("Show all stops",function() browse() end) end
end)
local function shortlist(offers)
    local open,cheap={},{}
    if #offers<2 or S.Read(IsInGroup) then return cheap end
    for _,d in ipairs(offers) do
        if availability(d)==1 and not d.bridge then open[#open+1]=d end
    end
    table.sort(open,function(a,b)
        if a.price~=b.price then return a.price<b.price end
        return before(a,b)
    end)
    for _,d in ipairs(open) do
        if canRequest(d) then
            cheap[#cheap+1]={name=d.name,source=d.source,price=d.price,risk=danger(d)}
            if #cheap==3 then break end
        end
    end
    return cheap
end
S.Page("place",function(ui)
    local name=destination
    if not name then return ui:Action("Choose a stop",function() browse() end) end
    local stop=stations(driverQuery,name)[name]
    local limited=driverQuery or filtered()
    local empty=limited and "No matching offers" or "No current offers"
    ui:Ticket(origin(),name,stop and summary(stop) or empty,stop and lowFare(stop) or "N/A")
    ui:Pair(book.watch[name] and "Stop watching" or "Watch for offers",function() watch(name) end,
        "Post a request",function() S.PinWish(name) end)
    if limited then
        ui:Action("Clear driver and fare filters",function() driverQuery=nil clearFilters() end)
    end
    if stop then
        local cheap=shortlist(stop.offers)
        if #cheap>1 then
            local high=cheap[#cheap].price
            ui:Action("Try "..#cheap.." drivers   /   up to "..coin(high),function() bookMany(name,cheap,high) end,"primary")
        end
        for _,d in ipairs(stop.offers) do drawOffer(ui,d) end
    else
        ui:Action("Find drivers",refreshList,"primary")
    end
    local fly=S.FlightInfo(name)
    if fly then ui:Text(fly) end
    ui:Pair("Flight planner",function() S.OpenFlight(name) end,"All stops",function() browse() end)
    mapLine(ui,{dest=name})
end)
S.Page("saved",function(ui)
    ui:Pair("All stops",function() browse() end,"Find drivers",refreshList)
    ui:Title("Destination alerts")
    local watched={}
    for name in pairs(book.watch) do watched[#watched+1]=name end
    table.sort(watched)
    if #watched==0 then ui:Text("Pick a stop in All stops and choose Watch for offers.") end
    for _,name in ipairs(watched) do
        ui:Pair(name,function() routeTo(name) end,"Stop watching",function() watch(name) end)
    end
    ui:Title("Saved drivers")
    local all=collect()
    if not next(book.fav) then ui:Text("Open a driver's offer and choose Save driver.") end
    for k,n in pairs(book.fav) do
        local d=all[k]
        ui:Row(nick(n),d and d.dest.."   /   "..coin(d.price) or "No current offer",function()
            if d then selectRow(d) else warn(N.Ask(n),"Could not send a query.") end
        end,d and "View" or "Check","star")
        if not S.prefs.private and book.notes[k] then ui:Text(book.notes[k]) end
        ui:Action("Remove "..nick(n),function() flipFav(n) end)
    end
    if next(book.hidden) then ui:Title("Hidden drivers") end
    for k,n in pairs(book.hidden) do
        ui:Action("Show "..nick(n),function() book.hidden[k]=nil end)
    end
end)
local function current(id,name)
    local r=currentRide()
    return r and r.id==id and key(name)==key(r.name) and r
end
local function endTrip(r)
    local complete=r.state=="arrived" or r.state=="paying"
    S.Confirm(complete and "End the trip? This does not confirm a payment." or "Cancel this request and stop looking?",function()
        local active=current(r.id,r.name)
        if not active then return S.Note("Trip already ended.") end
        if active.source~=r.source or active.bridge~=r.bridge or (active.state=="arrived" or active.state=="paying")~=complete then
            S.Refresh()
            return S.Note("Trip changed. Review the updated ticket.")
        end
        if active.bridge then warn(S.OldCancel(r.id,complete))
        elseif complete then warn(N.Finish())
        elseif active.state~="arrived" then warn(N.Cancel()) end
        S.Refresh()
    end)
end
local function askEnd(r)
    S.Confirm("Mark this trip complete? No money will be sent.",function()
        if current(r.id,r.name) then warn(N.Finish()) end
    end)
end
function S.PaidForRide(id)
    local r=N.ride and N.ride.id==id and N.ride or N.lastRide
    return r and r.id==id and r.localPaid or 0
end
function S.RideMember(r,who)
    local k=key(who)
    if not r or k=="" or S.IsBlocked(who) then return false end
    if k==key(r.name) or k==key(r.summoner) or k==key(r.payee) then return true end
    for _,name in ipairs(r.collectors or {}) do if key(name)==k then return true end end
    return false
end
function S.OpenFareTrade(r,partner,quoted)
    local due,tip,paid=S.Outstanding(r)
    local function valid()
        if N.ride~=r or S.Busy() or r.state=="requesting" or r.gift or r.driverClosed
           or not S.RideMember(r,partner) or key(S.Unit("target"))~=key(partner)
           or key(r.payee or r.name)~=key(partner) then return false end
        local balance,extra,received=S.Outstanding(r)
        return balance>0 and balance==(quoted or due) and balance==due and extra==tip and received==paid
    end
    if not valid() then return S.Note("Payment details changed. Review the fare and target.") end
    local function open()
        if not valid() then return S.Note("Payment details changed. Check the remaining fare and target.") end
        if not InitiateTrade or not pcall(InitiateTrade,"target") then S.Note("Use the game's trade option.") end
    end
    if key(partner)~=key(r.name) then
        S.Confirm("The driver named "..partner.." to receive "..coin(due)..", including "..coin(tip).." in tips. Verify the name first. Open the trade window?",open)
    else open() end
end
local trade
local function recipient(r,partner)
    return r and r.state~="requesting" and not r.gift and r.price>0
        and key(r.payee or r.name)==key(partner) and S.RideMember(r,partner)
end
local function beginTrade()
    local r=N.ride
    local partner=S.Unit("NPC")
    if not recipient(r,partner) or r.driverClosed or S.Outstanding(r)<=0 then trade=nil return end
    trade={ride=r,partner=partner,before=S.Num(S.Read(GetMoney)),at=now()}
end
local function observeTrade()
    if not trade or trade.closed then return end
    if key(S.Unit("NPC"))~=key(trade.partner) or not recipient(trade.ride,trade.partner) then trade=nil return end
    for _,fn in ipairs({"GetTradePlayerItemInfo","GetTradeTargetItemInfo"}) do
        local inspect=_G[fn]
        if type(inspect)~="function" then trade.amount=nil return end
        for i=1,(MAX_TRADABLE_ITEMS or 6) do
            local ok,item=pcall(inspect,i)
            if not ok or (issecretvalue and issecretvalue(item)) or item~=nil then trade.amount=nil return end
        end
    end
    trade.amount=S.Num(S.Read(GetPlayerTradeMoney))
    trade.theirs=S.Num(S.Read(GetTargetTradeMoney))
end
local function settle()
    local t=trade
    if not t or not t.complete or not t.before or not t.amount or not t.closed or t.theirs~=0 or t.amount<=0 then return end
    if now()-t.closed>5 or (t.ride~=N.ride and t.ride~=N.lastRide) or not recipient(t.ride,t.partner) then trade=nil return end
    local balance=S.Num(S.Read(GetMoney))
    if not balance or t.before-balance~=t.amount then return end
    trade=nil
    N.SaveReceipt(t.ride,t.amount)
    S.Record("Paid",t.partner,t.ride.dest,t.amount,"Trade confirmed")
    S.Note("Trade recorded   /   "..coin(t.amount))
end
S.On("TRADE_SHOW",beginTrade)
S.On("TRADE_MONEY_CHANGED",observeTrade)
S.On("PLAYER_TRADE_MONEY",observeTrade)
S.On("TRADE_UPDATE",observeTrade)
S.On("TRADE_ACCEPT_UPDATE",observeTrade)
S.On("TRADE_PLAYER_ITEM_CHANGED",observeTrade)
S.On("TRADE_TARGET_ITEM_CHANGED",observeTrade)
S.On("TRADE_REQUEST_CANCEL",function() trade=nil end)
S.On("TRADE_CLOSED",function() if trade then trade.closed=now() settle() end end)
S.On("UI_INFO_MESSAGE",function(_,msg)
    if trade and ERR_TRADE_COMPLETE and S.Plain(msg)==ERR_TRADE_COMPLETE then trade.complete=true settle() end
end)
S.On("PLAYER_MONEY",settle)
local function thanks(name) whisper(name,"Thanks for the summon!") end
function S.TripTicket(ui,r)
    local from=pickup and pickup.trip==r and pickup.zone or "Pickup"
    ui:Ticket(from,r.dest,"Driver  /  "..nick(r.name),fare(r))
end
local function lastTicket(ui,last)
    S.TripTicket(ui,last)
    ui:Row(last.state=="done" and "Trip complete" or "Request ended",last.reason or last.state,nil,
        last.rating and last.rating.." / 5" or nil,"ticket")
    if (last.localPaid or 0)>0 then
        ui:Row("Recorded payment","Confirmed in the trade window",nil,coin(last.localPaid),"coin")
    end
    if last.state=="done" then
        if not last.rating and now()-last.changed<=900 then
            ui:Pair("Say thanks",function() thanks(last.name) end,"Rate trip",go("rate"))
        else ui:Action("Say thanks",function() thanks(last.name) end) end
    end
    ui:Pair("Same destination",function() routeTo(last.dest) end,"Rides",go("stops"),"primary")
    S.Aftercare(ui,last)
end
S.Page("track",function(ui)
    local r=currentRide()
    if not r then
        local last=N.lastRide
        local linked=S.OldResult()
        if N.Searching() then
            ui:Banner("Finding a driver",last and last.dest or "Trying the next offer","routes")
            if last then ui:Row(nick(last.name),last.reason or last.state,nil,"Ended","clock") end
            ui:Action("Stop searching",function()
                if not N.ride and N.Searching() and N.lastRide==last then N.Cancel() end
                S.Refresh()
            end,"danger")
        elseif linked then
            S.TripTicket(ui,linked)
            local labels={done="Trip complete",declined="Driver declined",cancelled="Ride cancelled",
                timeout="No reply",failed="Request failed"}
            ui:Row(labels[linked.state],nick(linked.name),nil,nil,"ticket")
            ui:Action("Find a ride",go("stops"),"primary")
        elseif last then lastTicket(ui,last)
        else
            ui:Text("No trip in progress.")
            ui:Action("Find a ride",go("stops"),"primary")
        end
        return
    end
    S.TripTicket(ui,r)
    S.TripStatus(ui,r)
    if r.message then ui:Text(r.message) end
    if r.bridge then
        ui:Text("Automatic group settings apply. Verify the summon and pay only in the trade window.")
    elseif r.state=="requesting" then
        if (r.remaining or 0)>0 then
            ui:Text(r.remaining..(r.remaining==1 and " more driver" or " more drivers").." to try if needed.")
        end
        ui:Text("Check the character name before accepting a group invite.")
    else
        local partner=r.payee or r.name
        local due,_,paid=S.Outstanding(r)
        if r.state~="arrived" then
            ui:Pair("Portal watch",go("portal"),"Review fare",go("payment"))
            ui:Text("Check the summoner and destination before accepting. Pay only in the trade window.")
            ui:Action("I have arrived",function()
                S.Confirm("Confirm you arrived at "..r.dest.."?",function()
                    if current(r.id,r.name) then warn(N.MarkArrived()) end
                end)
            end,r.confirmed and "primary" or nil)
        else
            ui:Row("Review fare",coin(paid).." recorded in trades",go("payment"),coin(due).." left","coin")
        end
        if key(partner)~=key(r.name) then ui:Text("Payment contact  /  "..nick(partner)) end
        if key(S.Unit("target"))==key(partner) and due>0 and not r.driverClosed then
            ui:Action("Open trade with "..nick(partner),function() S.OpenFareTrade(r,partner,due) end)
        end
        if r.state=="arrived" then
            ui:Action("Finish ride",function() askEnd(r) end,"primary")
            ui:Action("Ask about payment",function()
                if current(r.id,r.name) then whisper(r.name,"Can you confirm the fare and payment contact for "..r.dest.."?") end
            end)
            return
        end
    end
    ui:Action("Whisper for an update",function()
        if current(r.id,r.name) then whisper(r.name,"How long until my summon to "..r.dest.."?") end
    end)
    ui:Action((r.state=="arrived" or r.state=="paying") and "End ride" or "Cancel ride",function() endTrip(r) end,"danger")
end)
S.Page("rate",function(ui)
    local r=N.lastRide
    if not r or r.state~="done" then return ui:Text("Complete a ride before rating.") end
    ui:Title("Rate "..nick(r.name))
    for i=5,1,-1 do
        local n=i
        ui:Action(n.." / 5",function()
            if N.lastRide==r and warn(N.Rate(n),"This ride can no longer be rated.") then S.Back() end
        end)
    end
end)
S.On("RIDE",function(r)
    if not r or not r.name then return end
    if r.state=="requesting" and (not pickup or pickup.trip~=r) then
        pickup={trip=r,zone=origin()}
    end
    if r.state=="done" and not memo[r.id] then
        memo[r.id]=now()
        S.Record("Ride",r.name,r.dest,r.price,"Quoted fare")
    end
    if S.Current()=="ride" or S.Current()=="stops" or S.Current()=="track" then S.Refresh() end
end)
S.On("PLAYER_ENTERING_WORLD",function()
    if N.ride then S.Refresh() end
end)
S.On("PLAYER_TARGET_CHANGED",function()
    if N.ride and (S.Current()=="track" or S.Current()=="payment") then S.Refresh() end
end)
S.On("READY",function()
    book=type(S.db.rider)=="table" and S.db.rider or {}
    S.db.rider=book
    for _,k in ipairs({"fav","hidden","notes","watch"}) do
        if type(book[k])~="table" then book[k]={} end
        local nodeKeys={}
        for id,value in pairs(book[k]) do
            if type(id)~="string" or (k=="watch" and value~=true) or (k~="watch" and type(value)~="string") then book[k][id]=nil end
            if k~="watch" and type(id)=="string" and id:find("-camwow",1,true) and key(id)~=id then
                nodeKeys[#nodeKeys+1]=id
            end
        end
        -- Keep a driver's saved preferences when Forever drops a node
        -- suffix between sessions. Never merge or overwrite distinct notes.
        for _,old in ipairs(nodeKeys) do
            local canonical=key(old)
            if not book[k][canonical] then
                book[k][canonical],book[k][old]=book[k][old],nil
            end
        end
    end
    search,query,sort="","",orders[1]
    for _,order in ipairs(orders) do if order==S.prefs.sort then sort=order end end
end)
S.On("SECOND",function(t)
    if trade and (t-trade.at>300 or trade.closed and t-trade.closed>5) then trade=nil end
    if math.floor(t)%4~=0 then return end
    for id,when in pairs(memo) do if t-when>7200 then memo[id]=nil end end
    if next(book.watch) or next(book.fav) then
        local found={}
        for k,d in pairs(collect()) do
            if availability(d)==1 and (book.watch[d.dest] or fav(d.name)) then
                local token=k.."/"..d.dest
                found[token]=true
                if not watchSeen[token] and (not muted[token] or t-muted[token]>300) then
                    muted[token]=t
                    S.Note(nick(d.name).." is open in "..d.dest.."   /   "..coin(d.price))
                end
            end
        end
        watchSeen=found
        for id,when in pairs(muted) do if t-when>600 then muted[id]=nil end end
    end
    local page=S.Current()
    if S.Visible() and (page=="stops" or page=="track" or page=="place" or page=="details" or page=="places" or page=="saved") then S.Refresh() end
end)
local kindFilter="All"
S.Page("history",function(ui)
    local rides,paid,shown=0,0,0
    local list=S.History()
    for _,r in ipairs(list) do
        if r.kind=="Ride" then rides=rides+1 end
        if r.kind=="Paid" then paid=paid+(r.copper or 0) end
    end
    ui:Banner("Travel log",rides..(rides==1 and " ride" or " rides").."  /  "..coin(paid).." traded","routes")
    local current=currentRide()
    if current then activeCard(ui,current)
    elseif N.lastRide then nav(ui,N.lastRide.dest,"Latest request  /  "..N.lastRide.state,"track","ticket","Ticket") end
    S.WeekLink(ui)
    ui:Pair("Trip recap",go("recap"),"Passport",go("passport"))
    ui:Pair("Saved",go("saved"),"Travel credits",go("credits"))
    ui:Pair("Activity   /   "..kindFilter,function()
        kindFilter=({All="Ride",Ride="Paid",Paid="Drive",Drive="Flight",Flight="All"})[kindFilter] S.Go("history")
    end,"Shift ledger",go("ledger"))
    for _,r in ipairs(list) do
        if r.kind~="Food received" and r.kind~="Food delivered" and (kindFilter=="All" or kindFilter==r.kind) then
            shown=shown+1
            local detail=stamp(r.at).."   "..(r.kind=="Flight" and r.name or nick(r.name))
            if r.kind=="Ride" then
                ui:Stop(r.dest,detail,r.copper and coin(r.copper) or "",function() routeTo(r.dest) end,"Quoted")
            else
                ui:Row(r.kind.."   /   "..r.dest,detail..(S.prefs.private and "" or "   "..r.detail),
                    nil,r.copper and coin(r.copper),r.kind=="Paid" and "receipt" or "ticket")
            end
        end
    end
    if shown==0 then
        ui:Text(kindFilter=="All" and "Your recorded trips will appear here." or "No entries in this category.")
    end
end)
S.Page("recap",function(ui)
    local week=S.Time()-604800
    local known,total,weekN,route,top,best=0,0,0,{},nil,0
    for _,r in ipairs(S.History()) do
        if r.kind=="Ride" then
            total=total+1
            if r.at>=week then weekN=weekN+1 end
            if not route[r.dest] then route[r.dest]=0 known=known+1 end
            route[r.dest]=route[r.dest]+1
            if route[r.dest]>best then top,best=r.dest,route[r.dest] end
        end
    end
    ui:Hero("Last 7 days",weekN..(weekN==1 and " ride this week" or " rides this week"))
    ui:Title("Retained history   /   latest 300 entries")
    ui:Row("Completed rides",known.." destinations",nil,tostring(total),"rune")
    if top then ui:Row(top,"Your most visited stop",function() routeTo(top) end,tostring(best),"star") end
    for _,a in ipairs({{1,"First crossing"},{5,"Regular"},{25,"Rift rider"},{100,"Portal legend"}}) do
        ui:Row(a[2],min(total,a[1]).." / "..a[1],nil,total>=a[1] and "Earned" or "Locked","shield")
    end
end)
S.Page("services",function(ui)
    ui:Banner("Travel tools","Plan a route or find a crew","routes")
    ui:Pair("All stops",function() browse() end,"World map",function() S.ShowMap() end)
    nav(ui,"Flight planner","Compare connections, time and fares","flights","flight")
    nav(ui,"Ride requests","Post a budget or find passengers","bounty","coin")
    nav(ui,"Group finder","Search announcements and groups","signals","search")
    nav(ui,"Portal watch","Follow your summoning ritual","portal","portal")
    nav(ui,"Helping hands","Find two helpers for a ritual","clickers","crew")
    nav(ui,"Stowaways","Pass the time between stops","stow","rune")
end)
