local _, P = ...
local S=P.Mobility
local N = S.Net
local X = { inbox = {} }
S.Extra = X
local floor, abs, min, max = math.floor, math.abs, math.min, math.max
local function ask(fn,...)
    if type(fn) ~= "function" then return nil end
    local ok,a,b,c,d = pcall(fn,...)
    if not ok then return nil end
    return S.Plain(a),S.Plain(b),S.Plain(c),S.Plain(d)
end
X.Ask = ask
function X.Whole(v,lo,hi)
    if type(v) ~= "number" and (type(v) ~= "string" or #v > 10 or not v:match("^%d+$")) then return end
    local n = S.Num(tonumber(v))
    if n and n >= lo and n <= hi and n == floor(n) then return n end
end
function X.Class()
    local _, class = ask(UnitClass, "player")
    return class
end
function X.Team()
    local v = ask(UnitFactionGroup,"player")
    return v=="Horde" and "H" or v=="Alliance" and "A" or nil
end
function X.TTL(n)
    n = max(0,floor(n))
    return ("%d:%02d"):format(floor(n/60),n%60)
end
function X.Sub(parent, key)
    if type(parent[key]) ~= "table" then parent[key] = {} end
    return parent[key]
end
function X.Count(t)
    local n=0
    for _ in pairs(t) do n=n+1 end
    return n
end
function X.Put(list,key,obj,cap)
    if not list[key] and X.Count(list) >= cap then
        local oldest,when
        for k,v in pairs(list) do
            local stamp = type(v)=="table" and S.Num(v.at) or S.Num(v)
            if not when or (stamp or 0)<when then oldest,when=k,stamp or 0 end
        end
        if oldest then list[oldest]=nil end
    end
    list[key]=obj
end
function X.Batch(list,less)
    local items = {}
    for _,item in pairs(list) do items[#items+1]=item end
    table.sort(items,less or function(a,b) return a.name<b.name end)
    return items
end
function X.Draw(...)
    local page = S.Current()
    for i=1,select("#",...) do
        if page==select(i,...) then S.Refresh() return end
    end
end
function X.Wire(letter,name,legacy,...)
    if legacy then
        return N.WuberPost and N.WuberPost(letter,name,...)
    end
    return N.Post("EX"..letter,name,...)
end
function X.Public(letter,...)
    local own = X.Wire(letter,nil,false,...)
    local old = X.Wire(letter,nil,true,...)
    return own or old
end
local function take(old,k,sender,f,direct)
    if not X.prefs or not X.inbox[k] or type(f)~="table" or not X.Team() then return end
    local key = S.Key(sender)
    if not key or key=="" or key==S.Key(S.Name()) or (S.IsBlocked and S.IsBlocked(sender)) then return end
    X.inbox[k](sender,key,f,direct==true or direct=="WHISPER",old)
end
S.On("WIRE",function(kind,...)
    if type(kind)=="string" and kind:sub(1,2)=="EX" then take(false,kind:sub(3),...) end
end)
S.On("WUBER_AUX",function(...) take(true,...) end)
S.On("READY",function()
    X.prefs = X.Sub(S.db,"services")
end)

-- Travel data is indexed by the taxi service's node ID, not by a translated zone.
local ports, lookup, options = S.Airports, {}, {}
local function normal(name)
    local key = S.Clean(name or "",64):lower():gsub(",.*",""):gsub("[^%a%d ]",""):gsub("%s+$","")
    return key
end
local aliases = {["stormwind city"]="stormwind", ["the crossroads"]="crossroads",
    ["theramore isle"]="theramore", ["feathermoon stronghold"]="feathermoon",
    ["gromgol base camp"]="gromgol", ["nighthaven"]="moonglade", darnassus="ruttheran village"}
local function node(name)
    local id=normal(name)
    return lookup[aliases[id] or id]
end
local taxi, available, observations, flight, here, pick, share, calibrated
local function routeKey(a,b) return tostring(a).."/"..tostring(b) end
local function nearest(world,north,west)
    if not S.Num(north) or not S.Num(west) or not S.Num(world) then return nil end
    local distance, best
    for _,id in ipairs(options) do
        local v=ports[id]
        if v.world==world and next(v.next) then
            local d=(v.north-north)^2+(v.west-west)^2
            if not distance or d<distance then best,distance=id,d end
        end
    end
    return best,distance and math.sqrt(distance)
end
local function closest(zone,map,x,y)
    local point = x and y and ask(CreateVector2D,x,y)
    if map and point and C_Map then
        local world,pos=ask(C_Map.GetWorldPosFromMapPos,map,point)
        if pos then
            local a,b=ask(pos.GetXY,pos)
            local id,d=nearest(world,a,b)
            if id then return id,d end
        end
    end
    return node(zone)
end
local function current()
    local x,y,_,world=ask(UnitPosition,"player")
    local id,d=nearest(world,x,y)
    if id then return id,d end
    local zone,map,u,v=S.Location()
    return closest(zone,map,u,v)
end
local function destination(name)
    local exact=node(name)
    if exact then return exact end
    local p=S.Atlas[name]
    if p then return closest(name,p.map,p.x,p.y) end
end
local function valid(id)
    return id and ports[id] and node(ports[id].label)==id
end

-- Minimise fare, then use flight time to break ties. Negative keys are transfers.
local function routes(origin,onlyKnown)
    if not valid(origin) then return {} end
    local done,candidates={}, {[origin]={fare=0,eta=0}}
    local faction=X.Team()
    local function improves(a,b) return not b or a.fare<b.fare or a.fare==b.fare and a.eta<b.eta end
    while next(candidates) do
        local id,best
        for i,value in pairs(candidates) do
            if improves(value,best) then id,best=i,value end
        end
        done[id]=best
        candidates[id]=nil
        for raw,link in pairs(ports[id].next) do
            local to=abs(raw)
            if not done[to] and valid(to) and (not onlyKnown or available[to]) and (not link[4] or link[4]==faction) then
                local step=link[3]+link[2]/30*(calibrated or 1)
                local item={fare=best.fare+link[1],eta=best.eta+step,step=step,cost=link[1],transfer=raw<0,prev=id}
                if improves(item,candidates[to]) then candidates[to]=item end
            end
        end
    end
    return done
end
local function quote(a,b,path)
    if not valid(a) or not valid(b) or a==b then return end
    path=path or routes(a,false)
    local obs=observations[routeKey(a,b)]
    local plan=path[b]
    if not plan and not obs then return end
    local cost=plan and plan.fare or obs.copper
    local t=obs and obs.duration or plan and floor(3.5+plan.eta)
    local src=obs and obs.duration and (obs.ownTime and "timed" or "reported") or "estimate"
    local desc=cost and S.Gold(cost)..(plan and " list" or " seen") or "Fare unknown"
    if t then desc=desc.."  /  "..X.TTL(t).." "..src end
    return desc,cost,t,obs
end
function S.FlightInfo(dest)
    if not observations then return nil end
    local a,b=current(),destination(dest)
    local line=quote(a,b)
    if line then return ports[a].label.." to "..ports[b].label.."  "..line end
end
function S.OpenFlight(dest)
    local a,b=current(),destination(dest)
    here,pick=nil,valid(b) and b or nil
    S.Go(valid(a) and pick and a~=pick and "route" or "flights")
end
function S.AirQuote(dest)
    if not observations then return end
    local a,b=current(),destination(dest)
    if not b then return end
    local _,cost,secs=quote(a,b)
    return cost,secs,ports[b].label
end
function S.Flying()
    if flight and flight.depart and ports[flight.b] then
        return ports[flight.b].label,S.Now()-flight.depart,flight.expected
    end
end
local function mark(a,b,copper,secs,old)
    if not valid(a) or not valid(b) or a==b or not (copper or secs) then return end
    local id=routeKey(a,b)
    local rec=observations[id] or {}
    if copper and (not old or not rec.ownCost) then rec.copper,rec.ownCost=copper,not old end
    if secs and (not old or not rec.ownTime) then rec.duration,rec.ownTime=secs,not old end
    rec.at=old or S.Time()
    X.Put(observations,id,rec,1200)
end
local function prepare()
    local side=X.Team()
    if not side or not X.prefs then return end
    lookup,options={},{}
    for i,p in pairs(ports) do
        if p.team:find(side,1,true) then
            lookup[normal(p.label)]=i
            options[#options+1]=i
        end
    end
    table.sort(options,function(a,b) return ports[a].label<ports[b].label end)
    available=X.Sub(X.prefs,"known"..side)
    for k,v in pairs(available) do if not valid(k) or v~=true then available[k]=nil end end
    observations=X.Sub(X.Sub(S.account,"air"),side)
    for k,v in pairs(observations) do
        local a,b=tostring(k):match("^(%d+)/(%d+)$")
        if type(v)~="table" or not valid(tonumber(a)) or not valid(tonumber(b)) or not X.Whole(v.at,0,S.Time()+60) or S.Time()-v.at>7776000 then observations[k]=nil
        else
            v.copper=X.Whole(v.copper,0,1000000)
            v.duration=X.Whole(v.duration,5,3600)
        end
    end
    calibrated=max(.8,min(1.3,S.Num(X.prefs.calibration) or 1))
    share = X.prefs.flightShare~=false
end

local hooked
local function onBoard(slot)
    if flight and flight.depart then flight=nil return end
    if not taxi or S.Now()-taxi.at>1200 or not taxi[slot] or not taxi.src then return end
    if taxi.closed and S.Now()-taxi.closed>1 then return end
    local a,b=taxi.src,taxi[slot]
    if a==b then return end
    local _,_,expected=quote(a,b)
    flight={a=a,b=b,expected=expected,at=S.Now()}
end
local function openMap()
    if not available then prepare() end
    if not available then return end
    if not hooked and hooksecurefunc and type(TakeTaxiNode)=="function" then
        hooked=pcall(hooksecurefunc,"TakeTaxiNode",onBoard)
    end
    local count=X.Whole(ask(NumTaxiNodes),1,600)
    if not count then return end
    local named={}
    local mapID=ask(GetTaxiMapID)
    for _,map in ipairs(mapID and {mapID} or {1414,1415}) do
        local rows=C_TaxiMap and ask(C_TaxiMap.GetAllTaxiNodes,map)
        if type(rows)=="table" then
            for ix=1,min(#rows,600) do
                local r=S.Plain(rows[ix])
                if type(r)=="table" then
                    local id=S.Num(S.Plain(r.nodeID))
                    local name=S.Plain(r.name)
                    if type(name)=="string" and valid(id) then named[name]=id end
                end
            end
        end
    end
    taxi={at=S.Now()}
    for i=1,count do
        local name=ask(TaxiNodeName,i)
        local id=named[name] or node(name)
        local status=ask(TaxiNodeGetType,i)
        if id and (status=="CURRENT" or status=="REACHABLE") then
            taxi[i],available[id]=id,true
            if status=="CURRENT" then taxi.src=id end
        end
    end
    for i=1,count do
        if taxi[i] and taxi[i]~=taxi.src then mark(taxi.src,taxi[i],X.Whole(ask(TaxiNodeCost,i),0,1000000)) end
    end
    X.Draw("flights","route")
end
S.On("READY",prepare)
S.On("TAXIMAP_OPENED",openMap)
S.On("TAXIMAP_CLOSED",function() if taxi then taxi.closed=S.Now() end end)
S.On("PLAYER_ENTERING_WORLD",function(_,reload)
    if not available then prepare() end
    if not reload then flight=nil end
end)
S.On("CONFIRM_SUMMON",function() flight=nil end)
S.On("RIDE",function(r) if r and (r.state=="arrived" or r.stage=="portal") then flight=nil end end)
S.On("PLAYER_LOGOUT",function()
    if not X.prefs then return end
    X.prefs.onTaxi=nil
    if flight and flight.depart then
        X.prefs.onTaxi={a=flight.a,b=flight.b,start=S.Time()-floor(S.Now()-flight.depart),side=X.Team()}
    end
end)
S.On("READY",function()
    local record=X.prefs.onTaxi
    X.prefs.onTaxi=nil
    if type(record)~="table" or record.side~=X.Team() or not valid(record.a) or not valid(record.b) then return end
    local start=X.Whole(record.start,0,S.Time())
    if not start or not ask(UnitOnTaxi,"player") then return end
    local _,_,expected=quote(record.a,record.b)
    local elapsed=S.Time()-start
    if elapsed<(expected or 3600)+60 then flight={a=record.a,b=record.b,expected=expected,depart=S.Now()-elapsed} end
end)
local function sample()
    if not flight then return end
    local t=S.Now()
    local active=ask(UnitOnTaxi,"player")
    if not flight.depart then
        if t-flight.at>6 then flight=nil
        elseif active then flight.depart=t end
        return
    end
    local secs=floor(t-flight.depart+.5)
    if secs>3660 then flight=nil return end
    if active==false then
        local a,b=flight.a,flight.b
        local port,d=current()
        if port==b and (not d or d<=300) and secs>=5 and secs<=3600 then
            local expected=flight.expected
            if expected and expected>15 and abs(secs-expected)<expected*.3 then
                calibrated=max(.8,min(1.3,calibrated*(.8+.2*secs/expected)))
                X.prefs.calibration=calibrated
            end
            available[b]=true
            mark(a,b,nil,secs)
            S.Record("Flight",ports[a].label,ports[b].label,0,X.TTL(secs).." in the air")
            if X.prefs.landing then S.Note("Landed in "..ports[b].label.." after "..X.TTL(secs)) end
        end
        flight=nil
    end
    X.Draw("flights","route")
end
S.On("PLAYER_CONTROL_LOST",sample)
S.On("PLAYER_CONTROL_GAINED",sample)
S.On("SECOND",sample)

-- Share learned prices on request. A peer never overwrites a local observation.
local shared,asks,allow={}, {}, {}
local function keyFor(i)
    local v=normal(ports[i].label)
    if v=="feathermoon" then return "feathermoon stronghold" end
    if v=="moonglade" then return "nighthaven" end
    return v
end
local function issue(name,old,...)
    local now=S.Now()
    while allow[1] and now-allow[1]>60 do table.remove(allow,1) end
    local key=S.Key(name)
    if #allow>=4 or (shared[key] and now-shared[key]<60) then return false end
    if X.Wire("F",name,old,X.Team(),...) then
        X.Put(shared,key,now,80)
        allow[#allow+1]=now
        return true
    end
end
function X.inbox.F(name,key,f,direct,old)
    if not direct or not share or not observations or f[1]~=X.Team() then return end
    if f[2]=="?" then
        local from,to=(f[3] or ""):match("^([^:]+):([^:]+)$")
        local a,b=node(from),node(to)
        if not a or not b then return end
        local r=observations[routeKey(a,b)]
        if r and (r.ownCost or r.ownTime) then
            issue(name,old,table.concat({keyFor(a),keyFor(b),r.ownCost and r.copper or "",max(0,floor((S.Time()-r.at)/60)),r.ownTime and r.duration or ""},":"))
        end
        return
    end
    local wanted=asks[key]
    if not wanted or wanted.old~=old or S.Now()-wanted.at>60 then return end
    for i=2,min(#f,9) do
        local a,b,c,age,d=f[i]:match("^([^:]+):([^:]+):(%d*):(%d+):(%d*)$")
        age=X.Whole(age,0,129600)
        if age and node(a)==wanted.a and node(b)==wanted.b then
            mark(wanted.a,wanted.b,X.Whole(c,0,1000000),X.Whole(d,5,3600),S.Time()-age*60)
            asks[key]=nil
            X.Draw("flights","route")
            return
        end
    end
end
local function requestFlight(a,b)
    if not share or not valid(a) or not valid(b) then return end
    for _,v in pairs(N.drivers) do
        if destination(v.dest)==b and issue(v.name,v.source=="Wuber","?",keyFor(a)..":"..keyFor(b)) then
            X.Put(asks,S.Key(v.name),{a=a,b=b,at=S.Now(),old=v.source=="Wuber"},16)
            S.Note("Asked "..v.name.." for a flight quote.")
            return
        end
    end
    S.Note("No eligible driver for this route right now.")
end

local search,showMissed,fromMode="",false,false
local function portPage(ui)
    local found=0
    for _,id in ipairs(options) do
        local p=ports[id]
        if normal(p.label):find(search,1,true) and (not showMissed or not available[id]) then
            found=found+1
            ui:Row(p.label,p.world==1 and "Kalimdor" or "Eastern Kingdoms",function()
                if fromMode then here=id else pick=id end
                S.Go(fromMode and "flights" or "route")
            end,available[id] and "Seen" or "Unknown",S.Icon("pin"))
        end
    end
    if found==0 then ui:Text("No matching flight master.") end
end
S.Page("airports",function(ui)
    ui:Title(fromMode and "Where are you leaving from?" or "Where are you going?")
    ui:Input("Search stops",search,function(v) search=normal(v) S.Refresh() end,30)
    ui:Toggle("Only stops I have not seen",showMissed,function(v) showMissed=v S.Refresh() end)
    portPage(ui)
end)
local function choose(v,missed)
    search,showMissed,fromMode="",missed or false,v=="from"
    S.Go("airports")
end
S.Page("flights",function(ui)
    if not available then ui:Text("Your faction is unavailable. Reopen after login.") return end
    if flight and flight.depart then
        ui:Title("In flight")
        ui:Row(ports[flight.b].label,"Time aloft  "..X.TTL(S.Now()-flight.depart),nil,flight.expected and "ETA "..X.TTL(flight.expected-S.Now()+flight.depart) or nil,S.Icon("flight"))
    end
    local a=here or current()
    ui:Title("Flight planner")
    ui:Row(a and ports[a].label or "Choose a departure",here and "Manual departure" or "Nearest flight master",function() choose("from") end,"Change",S.Icon("flight"))
    if here then ui:Action("Use my current location",function() here=nil S.Refresh() end) end
    if a then ui:Action("Choose a destination",function() choose("to") end,"primary") end
    ui:Title("My routes")
    ui:Row(X.Count(available).." / "..#options.." stops seen","Visit a flight master to update known stops.",function() choose("to",true) end,"Gaps",S.Icon("map"))
    ui:Toggle("Share observed fares on request",share,function(v) share=v X.prefs.flightShare=v S.Refresh() end)
    ui:Toggle("Notify me on landing",X.prefs.landing==true,function(v) X.prefs.landing=v S.Refresh() end)
    if a then
        local path=routes(a,false)
        ui:Title("Departing from "..ports[a].label)
        for _,i in ipairs(options) do
            local line,price=quote(a,i,path)
            if line then
                ui:Row(ports[i].label,line,function() pick=i S.Go("route") end,available[i] and "Seen" or "?",S.Icon("flight"))
            end
        end
    end
end)
S.Page("route",function(ui)
    local a,b=here or current(),pick
    if not valid(a) or not valid(b) then ui:Text("Choose your departure and destination first.") return end
    if a==b then ui:Text("This is already your departure stop.") return end
    local path=routes(a,X.prefs.knownOnly)
    local desc,_,_,obs=quote(a,b,path)
    ui:Title(ports[a].label.." to "..ports[b].label)
    ui:Toggle("Use only stops I have seen",X.prefs.knownOnly==true,function(v) X.prefs.knownOnly=v S.Refresh() end)
    if path[b] then
        ui:Text(desc)
        local legs,i={},b
        while i and path[i].prev do table.insert(legs,1,i) i=path[i].prev end
        for k,id in ipairs(legs) do
            local r=path[id]
            local way=r.transfer and "Boat or zeppelin" or "Flight"
            ui:Row(k..". "..ports[id].label,way.."  /  "..X.TTL(r.step).." est."..(available[id] and "" or "  /  Unconfirmed"),nil,S.Gold(r.cost),S.Icon(r.transfer and "map" or "flight"))
        end
    else ui:Text("No route through these stops. Check what this character has learned.") end
    if obs and obs.copper then ui:Text((obs.ownCost and "Your last observed fare " or "Reported fare ")..S.Gold(obs.copper)) end
    if share then ui:Action("Ask a driver for flight data",function() requestFlight(a,b) end) end
    ui:Action("Look for a summon instead",function() S.PinWish(ports[b].label) end)
end)
