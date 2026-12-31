local _, P = ...
local S=P.Mobility
local X, N = S.Extra,S.Net
local int, read, put, min, max, floor = X.Whole, X.Ask, X.Put, math.min, math.max, math.floor
local data, offers, need, people, requests, desire = nil, {}, {}, {}, {}, ""
local myAd, wishPrice, askAgain= nil,5000,0
local ended={done=true,cancelled=true,declined=true,expired=true,failed=true,arrived=true}
local function riding()
    return N.ride and not ended[N.ride.state]
end
local places={}
local function compact(s)
    return S.Clean(s,44):lower():gsub("[^%w]","")
end
for name,point in pairs(S.Atlas) do
    if point.kind~="zone" then places[compact(name)]=name end
end
local shortcuts={sw="Stormwind",iforge="Ironforge",uc="Undercity",org="Orgrimmar",tb="Thunder Bluff",
    brm="Blackrock Mountain",dm="Dire Maul",zg="Zul'Gurub",aq="Ahn'Qiraj",rfc="Ragefire Chasm",bb="Booty Bay"}
local function resolve(name)
    local q=compact(name)
    return places[q] or shortcuts[q]
end
local function validPlace(name)
    local faction=X.Team()
    if not faction or not name then return end
    local fixed={Stormwind="A",Ironforge="A",Darnassus="A",Orgrimmar="H",Undercity="H",["Thunder Bluff"]="H"}
    if fixed[name] then return fixed[name]==faction end
    local found=false
    for _,route in pairs(S.Airports) do
        if compact(route.label)==compact(name) then
            found=true
            if route.team:find(faction,1,true) then return true end
        end
    end
    return not found
end
local function currentPlace()
    local area,map,x,y=S.Location()
    local best,d,top
    for name,p in pairs(S.Atlas) do
        if map==p.map then
            if p.kind=="city" then return name,tostring(map) end
            if p.kind=="zone" then top=name
            elseif x and y then
                local dist=(p.x-x)^2+(p.y-y)^2
                if dist<.0025 and (not d or dist<d) then best,d=name,dist end
            end
        end
    end
    return best or top or S.Clean(area,32),tostring(map or 0)
end
local function advertised(place)
    for _,v in pairs(N.drivers) do
        if v.state=="open" and resolve(v.dest)==place then return v end
    end
end

-- Wishes expire by wall time, even after reloading. They never reserve or move gold.
local function wishTick()
    local t=S.Time()
    if not X.Team() or t<data.wishAfter then return end
    if data.withdraw then
        if X.Public("W",data.withdraw,"0",X.Team(),"1") then data.withdraw=nil data.wishAfter=t+60
        else data.wishAfter=t+10 end
        return
    end
    local b=data.wish
    if not b or b.untilAt<=t or b.n>=6 or t<b.next then return end
    if X.Public("W",b.place,tostring(b.price),X.Team(),tostring(math.ceil((b.untilAt-t)/60))) then
        b.n,b.next,data.wishAfter=b.n+1,t+300,t+60
    else b.next=t+10 end
end
local function withdraw(message)
    if not data.wish then return end
    if data.wish.n>0 and data.wish.untilAt>S.Time() then data.withdraw=data.wish.place end
    data.wish=nil
    wishTick()
    if message then S.Note(message) end
    X.Draw("bounty")
end
local function pin(name,price)
    if not validPlace(name) or not int(price,1,99999999) then S.Note("Choose a destination and a positive budget.") return end
    if riding() or advertised(name) then S.Note("A ride or an available driver already covers this request.") return end
    data.wish={price=price,place=name,untilAt=S.Time()+1800,n=0,next=S.Time()}
    wishTick()
    X.Draw("bounty")
end
function S.PinWish(name)
    desire=S.Clean(name,32)
    S.Go("bounty")
end
function X.inbox.W(name,key,f)
    if not data or data.showDemand==false or f[3]~=X.Team() then return end
    local place,price,life=resolve(f[1]),int(f[2],0,99999999),int(f[4],1,30)
    if not place or not price then return end
    if price==0 then
        if requests[key] and requests[key].place==place then requests[key]=nil X.Draw("bounty") end
        return
    end
    if not life or not validPlace(place) then return end
    local rec=requests[key]
    if rec and S.Now()-rec.at<((rec.place==place and rec.price==price) and 60 or 30) then return end
    put(requests,key,{at=S.Now(),name=name,place=place,price=price,due=S.Now()+life*60},200)
    X.Draw("bounty")
end
function S.Demand()
    local totals={}
    for _,r in pairs(requests) do
        if r.due>S.Now() then
            local t=totals[r.place] or {name=r.place,prices={},n=0}
            t.n=t.n+1
            t.prices[t.n]=r.price
            totals[r.place]=t
        end
    end
    for _,t in pairs(totals) do
        table.sort(t.prices)
        local ceiling=t.prices[math.ceil(t.n/2)]*3
        t.high=t.prices[1]
        for _,p in ipairs(t.prices) do if p<=ceiling then t.high=p end end
        t.low=t.prices[1]
    end
    return X.Batch(totals,function(a,b) return a.n>b.n or a.n==b.n and a.name<b.name end)
end
local selected
S.Page("bounty",function(ui)
    ui:Title("Destination requests")
    if data.wish then
        local b=data.wish
        ui:Row(b.place,(b.n>0 and "Published" or "Waiting for channel").."  /  "..X.TTL(b.untilAt-S.Time()),nil,S.Gold(b.price),S.Icon("pin"))
        ui:Action("Withdraw request",function() if data.wish==b then withdraw() end end,"danger")
    else
        ui:Text("Name your budget for a missing stop. The request lasts 30 minutes. You still agree the fare with your driver.")
        ui:Input("City, town or dungeon",desire,function(v) desire=S.Clean(v,32) S.Refresh() end,32)
        ui:Input("Budget in silver",tostring(wishPrice/100),function(v)
            local n=S.Num(v)
            if n and int(floor(n*100+.5),1,99999999) then wishPrice=floor(n*100+.5) S.Refresh()
            else S.Note("Enter a positive budget.") end
        end,10)
        local target,price=resolve(desire),wishPrice
        if target and validPlace(target) then
            local found=advertised(target)
            if found then ui:Text(found.name.." is serving "..target.." for "..S.Gold(found.price)..".")
            else ui:Action("Request "..target.." for "..S.Gold(price),function()
                S.Confirm("Publish a 30 minute request for "..target.."?",function() if not data.wish then pin(target,price) end end)
            end,"primary") end
        else
            local choices={}
            for _,label in pairs(places) do
                if validPlace(label) and (desire=="" or compact(label):find(compact(desire),1,true)) then choices[#choices+1]=label end
            end
            table.sort(choices)
            if #choices==0 then ui:Text("No matching destination.") end
            for i=1,min(#choices,6) do
                local v=choices[i]
                ui:Row(v,S.Atlas[v].kind,function() desire=v S.Refresh() end,"Select",S.Icon("pin"))
            end
        end
    end
    ui:Toggle("See rider demand",data.showDemand~=false,function(v) data.showDemand=v if not v then requests={} end S.Refresh() end)
    if data.showDemand==false then return end
    local wanted=S.Demand()
    if #wanted==0 then ui:Text("No live requests heard yet.") end
    for _,t in ipairs(wanted) do
        local range=S.Gold(t.low)..(t.high~=t.low and " to "..S.Gold(t.high) or "")
        ui:Row(t.name,range,function() selected=t.name S.Go("riderDemand") end,t.n.." waiting",S.Icon("coin"))
    end
end)
S.Page("riderDemand",function(ui)
    ui:Title(selected or "Demand")
    for _,r in ipairs(X.Batch(requests)) do
        if r.place==selected and r.due>S.Now() then
            ui:Row(r.name,"Ask if they still need a summon",function()
                if requests[S.Key(r.name)]==r and r.due>S.Now() then
                    S.SendChat("Do you still need a summon to "..r.place.."?","WHISPER",r.name)
                end
            end,S.Gold(r.price),S.Icon("ticket"))
        end
    end
    ui:Action("Open driver console",function() S.Go("drive") end)
end)
S.On("RIDE",function(v)
    if data and v and (v.state=="accepted" or v.state=="queued" or v.state=="summoning") then withdraw() end
end)

-- The two helper boards are independent of the paid ride directory.
local function grouped()
    if not read(IsInGroup) then return false end
    local raid=read(IsInRaid)
    for i=1,raid and 40 or 4 do
        local _,class=read(UnitClass,(raid and "raid" or "party")..i)
        if class=="WARLOCK" then return true end
    end
    return false
end
local function missing()
    return S.ClickerNeeds and S.ClickerNeeds() or 0
end
local function publish()
    if not myAd or not X.Team() then return end
    local name,map=currentPlace()
    local now=S.Now()
    if name=="" or myAd.due<=now or now<myAd.next or myAd.posts>=6 then return end
    local ok
    if myAd.hiring then
        if missing()<1 then return end
        ok=X.Public("H","A",name,map,tostring(missing()),X.Team(),tostring(math.ceil((myAd.due-now)/60)),data.split)
    else ok=X.Public("H","V",name,map,X.Team()) end
    if ok then myAd.posts=myAd.posts+1 myAd.next=now+300 askAgain=now+60
    else myAd.next=now+15 end
end
local function endAd()
    if myAd and myAd.posts>0 and X.Team() then X.Public("H",myAd.hiring and "E" or "W",X.Team()) end
    myAd,offers=nil,{}
    X.Draw("clickers")
end
local function post(hiring)
    if myAd or not X.Team() then return end
    if hiring and missing()<1 then S.Note("Start a shift with room for helpers.") return end
    if not hiring and grouped() then S.Note("You already have a Warlock in your group.") return end
    myAd={hiring=hiring,due=S.Now()+1800,posts=0,next=max(askAgain,S.Now())}
    publish()
    S.Refresh()
end
local offered={}
function X.inbox.H(name,key,f,direct,old)
    if not data or data.board==false then return end
    local op,team,now=f[1],X.Team(),S.Now()
    if op=="O" then
        if direct and f[2]==team and myAd and myAd.hiring and not offers[key] then
            put(offers,key,{name=name,at=now,due=myAd.due},10)
            S.Note(name.." offered to help with summons.")
        end
    elseif direct then return
    elseif op=="V" or op=="A" then
        local a=op=="A"
        local side=a and f[5] or f[4]
        local list=a and need or people
        local prev=list[key]
        if side~=team or (prev and now-prev.at<60 and (old or not prev.old)) then return end
        local place=S.Clean(f[2],32)
        local map=int(f[3],0,99999)
        if not map or place=="" then return end
        local n,life=int(f[4],1,2),int(f[6],1,30)
        if a and not (n and life) then return end
        local split=f[7]=="e" and "Equal split" or nil
        local pct=int((f[7] or ""):match("^c(%d+)$"),0,100)
        if pct then split=(100-pct).."% for helpers" end
        put(list,key,{name=name,at=now,due=now+(a and min(360,life*60) or 360),place=place,map=map,count=n,split=split,old=old},20)
    elseif f[2]==team then
        if op=="W" then people[key]=nil elseif op=="E" then need[key]=nil end
    end
    X.Draw("clickers")
end
local function volunteer(r)
    local k=S.Key(r.name)
    if need[k]~=r or r.due<=S.Now() then S.Note("This post has expired.") return end
    if offered[k] and S.Now()-offered[k]<60 then S.Note("Already offered recently.") return end
    if X.Wire("H",r.name,r.old,"O",X.Team()) then
        put(offered,k,S.Now(),20)
        S.Note("Offer sent to "..r.name)
        S.Refresh()
    else S.Note("Could not send the offer.") end
end
local function invite(list,v)
    local k=S.Key(v.name)
    if list[k]~=v or v.due<=S.Now() or missing()<1 then S.Note("Check your crew and refresh the board.") return end
    S.Confirm("Invite "..v.name.." to your crew?",function()
        if list[k]==v and v.due>S.Now() and missing()>0 and S.Enlist(v.name) then list[k]=nil S.Refresh() end
    end)
end
S.Page("clickers",function(ui)
    ui:Title("Ritual helpers")
    ui:Toggle("Show helper boards",data.board~=false,function(v)
        data.board=v
        if not v then endAd() need={} people={} end
        S.Refresh()
    end)
    if data.board==false then return end
    if myAd then
        ui:Row(myAd.hiring and "Looking for helpers" or "Available to help",myAd.posts>0 and "Listing active" or "Waiting to post",nil,X.TTL(myAd.due-S.Now()),S.Icon("clock"))
        ui:Action("Remove my listing",endAd,"danger")
    else
        if missing()>0 then
            ui:Input("Suggested caster share in % or equal",data.split=="e" and "equal" or data.split:sub(2),function(v)
                local n=int(v,0,100)
                if n then data.split="c"..n elseif v:lower()=="equal" then data.split="e" else S.Note("Use 0 to 100 or equal.") end
                S.Refresh()
            end,5)
            ui:Action("Find "..missing().." helpers for 30 minutes",function() post(true) end,"primary")
        elseif not grouped() then ui:Action("Offer my help for 30 minutes",function() post(false) end,"primary") end
    end
    for _,v in ipairs(X.Batch(offers)) do
        ui:Row(v.name,"Offered to help your crew",function() invite(offers,v) end,"Invite",S.Icon("crew"))
    end
    ui:Title("Crews hiring")
    if not next(need) then ui:Text("No requests heard.") end
    for _,v in ipairs(X.Batch(need)) do
        local sent=offered[S.Key(v.name)]
        ui:Row(v.name.."  /  "..v.count.." needed",v.place..(v.split and "  /  "..v.split or ""),function() volunteer(v) end,sent and S.Now()-sent<60 and "Offered" or "Offer",S.Icon("crew"))
    end
    ui:Title("Available helpers")
    local _,map=S.Location()
    for _,v in ipairs(X.Batch(people,function(a,b)
        if (a.map==map)~=(b.map==map) then return a.map==map end
        return a.name<b.name
    end)) do
        ui:Row(v.name,v.place,missing()>0 and function() invite(people,v) end or nil,missing()>0 and "Invite" or nil,S.Icon("pin"))
    end
    if not next(people) then ui:Text("Nobody has listed themselves yet.") end
    ui:Action("My crew",function() S.Go("crew") end)
end)

-- A meeting code is a friendly visual check, never authority to accept a summon.
local colors={"Apricot","Faded","Pearl","Midnight","Rose","Neon","Mist","Frost","Mint","Deep","Sunset","Amber","Indigo","Lucky","Burnt","Jade"}
local things={"Orbit","Arch","Locket","Hearth","Nimbus","Ticket","Moon","Crystal","Compass","Cloak","Candle","Tower","Ring","Harbor","Road","Rocket"}
function S.Code(id,buyer)
    if not id or not buyer then return "Code unavailable" end
    local seed=tostring(id).."-"..S.Key(buyer):gsub("%-[^ ]+$","")
    local a,b=1,3
    for i=1,#seed do a=(a*17+seed:byte(i))%4093 b=(b*7+a)%4093 end
    return colors[a%16+1].." "..things[b%16+1]
end
local phases={q="In line",t="Summoner ready",c="Casting",h="Helpers clicking",w="Waiting for helpers",s="Summon sent",f="Ritual interrupted"}
local sent,ritual={},nil
local function pulse(row)
    if row.n>=15 or not row.detail then return end
    local p=row.detail
    if X.Wire("G",row.name,row.old,row.id,unpack(p)) then
        row.n,row.at,row.detail,row.last=row.n+1,S.Now(),nil,table.concat(p,"/")
    else row.at=S.Now() end
end
function S.Ritual(r,phase,tapped,needCount,caster,danger)
    if not r or not r.id or not r.name or not phases[phase] then return end
    local key=S.Key(r.name)..":"..r.id
    local row=sent[key]
    if not row then
        row={at=-100,n=0,name=r.name,id=tostring(r.id),old=r.source=="Wuber"}
        put(sent,key,row,40)
    end
    local packet={phase,tostring(int(tapped,0,9) or 0),tostring(int(needCount,0,9) or 2),S.Clean(caster,24):gsub("~",""),tostring(int(danger,0,2) or 0)}
    if table.concat(packet,"/")==row.last then row.detail=nil return end
    row.detail=packet
    if S.Now()-row.at>=1.5 or phase=="s" or phase=="f" then pulse(row) end
end
function X.inbox.G(name,key,f,direct,old)
    local r=N.ride
    if not direct or not riding() or not r or S.Key(r.name)~=key or tostring(r.id)~=f[1] or old~=(r.source=="Wuber") then return end
    if r.state~="queued" and r.state~="accepted" and r.state~="summoning" then return end
    local t,n,l=int(f[3],0,9),int(f[4],0,9),int(f[6] or "0",0,2)
    if not phases[f[2]] or not t or not n or not l then return end
    local heard=ritual and ritual.id==r.id and ritual.n or 0
    if heard>=40 then return end
    ritual={id=r.id,phase=f[2],t=t,need=n,at=S.Now(),danger=l,caster=S.Clean(f[5],24),n=heard+1,key=key}
    X.Draw("portal")
end
S.Page("portal",function(ui)
    local r=N.ride
    ui:Title("Portal watch")
    if not riding() then
        ui:Text("Accept a ride to follow its ritual. No summon can be accepted here.")
        ui:Action("Find a crew to help",function() S.Go("clickers") end)
        return
    end
    ui:Row(r.name,r.dest,nil,S.Gold(r.price),S.Icon("portal"))
    if r.source~="Wuber" then ui:Text("Meeting code  /  "..S.Code(r.id,S.Name())) end
    if ritual and ritual.id==r.id and S.Key(r.name)==ritual.key then
        local age=S.Now()-ritual.at
        ui:Title(phases[ritual.phase])
        ui:Row(ritual.caster~="" and ritual.caster or r.name,ritual.t.." of "..ritual.need.." helper clicks",nil,age>60 and "Last report" or X.TTL(age),S.Icon("rune"))
        if ritual.danger>0 then ui:Text(ritual.danger==2 and "High PvP danger reported." or "PvP activity reported.") end
    else ui:Text("Ride status  /  "..r.state..". Waiting for the first ritual update.") end
    ui:Text("Check the name and destination in the game's own summon prompt.")
    ui:Action("Ask for an update",function()
        if N.ride==r and riding() then S.SendChat("Is the ritual ready for "..r.dest.."?","WHISPER",r.name) end
    end)
end)
S.On("READY",function()
    data=X.Sub(X.prefs,"bulletin")
    data.wishAfter=int(data.wishAfter,0,S.Time()+60) or 0
    if data.withdraw then data.withdraw=resolve(data.withdraw) end
    if type(data.split)~="string" or not int(data.split:match("^c(%d+)$"),0,100) then data.split="e" end
    local b=data.wish
    if type(b)~="table" or not int(b.untilAt,S.Time()+1,S.Time()+1800) or not int(b.n,0,6) or not int(b.price,1,99999999)
        or not int(b.next,0,S.Time()+300) or not resolve(b.place) then data.wish=nil
    else b.untilAt,b.n,b.price,b.next,b.place=tonumber(b.untilAt),tonumber(b.n),tonumber(b.price),tonumber(b.next),resolve(b.place) end
end)
S.On("SECOND",function(now)
    if not data then return end
    local b=data.wish
    if b then
        if b.untilAt<=S.Time() then withdraw("Destination request expired.")
        elseif riding() then withdraw()
        else
            local found=advertised(b.place)
            if found then withdraw(found.name.." now serves "..b.place..".") end
        end
    end
    if data.wish or data.withdraw then wishTick() end
    if myAd then
        if now>=myAd.due or myAd.hiring and missing()<1 or not myAd.hiring and grouped() then endAd()
        elseif now>=myAd.next then publish() end
    end
    for _,list in ipairs({requests,people,need,offers}) do
        for key,v in pairs(list) do if v.due<=now then list[key]=nil X.Draw("riderDemand","bounty","clickers") end end
    end
    for k,r in pairs(sent) do
        if now-r.at>120 then sent[k]=nil elseif r.detail and now-r.at>=1.5 then pulse(r) end
    end
    if myAd then X.Draw("clickers") end
    if b and floor(now)%10==0 then X.Draw("bounty") end
    if ritual and (not riding() or N.ride.id~=ritual.id) then ritual=nil end
    if ritual then X.Draw("portal") end
end)

-- Pocket travellers. A private schedule, shared by both factions through paired capital stops.
local travelers={
    {"Pipwick","Saves every ticket stub.","bolt"},
    {"Puddle","Rides in an empty flask.","box"},
    {"Clink","Spends the trip counting coins.","coin"},
    {"Tassel","Sleeps in a knapsack.","ticket"},
    {"Skipjack","Always boards at the last second.","flight"},
    {"Bramble","Packs a picnic for two.","crew"},
    {"Tock","Arrives five minutes early.","clock"},
    {"Moonlit","Appears for two short stops each day.","star"}
}
local cities={A={"Darnassus","Stormwind","Ironforge"},H={"Undercity","Orgrimmar","Thunder Bluff"}}
local wild={"Tanaris","Desolace","Eastern Plaguelands","Winterspring","Silithus","Searing Gorge","Badlands","Felwood","Swamp of Sorrows","Stranglethorn Vale"}
local hubs={"Ratchet","Booty Bay","Gadgetzan","Everlook","Cenarion Hold","Light's Hope Chapel","Nighthaven"}
local doors={"Zul'Farrak","Uldaman","Maraudon","Dire Maul","Onyxia's Lair","Stratholme","Ahn'Qiraj","Blackrock Mountain","Zul'Gurub"}
local wards,album,game
local function calendar()
    local now=int(read(GetServerTime),1,9999999999) or S.Time()
    return floor(now/86400),now%86400
end
local function timetable(day)
    local city=cities[X.Team()]
    local list,seed={},(day*6847+1283)%65536
    if not city then return list end
    local function choose(n)
        seed=(seed*25173+13849)%65536
        return floor(seed*n/65536)+1
    end
    local function stop(place,creature,start,span)
        local tag=day.."/"..(#list+1)
        list[#list+1]={id=tag,place=place,type=creature,start=start*3600,limit=(start+span)*3600,
            name=travelers[creature][1],game=choose(2),seed=choose(500)}
    end
    local pool={}
    for i,p in ipairs(wild) do pool[i]=p end
    local base=choose(3)
    stop(city[base],1,0,24)
    for i=1,3 do stop(table.remove(pool,choose(#pool)),i+1,0,24) end
    for b=0,5 do
        local slot=1+(base+b)%3
        stop(city[slot],4+choose(3),b*4,4)
        if b%2==0 then stop(city[1+slot%3],4+choose(3),b*4,4)
        else stop(doors[choose(#doors)],4+choose(3),b*4,4) end
    end
    local hour=choose(12)-1
    stop(hubs[choose(#hubs)],8,hour,1)
    stop(hubs[choose(#hubs)],8,hour+12,1)
    return list
end
local function atStop(p)
    local day,now=calendar()
    if not p or tonumber(p.id:match("^%d+"))~=day or now<p.start or now>=p.limit then return false,"Outside visiting hours" end
    if S.Busy() or read(UnitOnTaxi,"player") or read(UnitIsDeadOrGhost,"player") or read(IsInInstance) then
        return false,"Visit outside combat, instances and flights"
    end
    local place=S.Atlas[p.place]
    if not place then return false,"Unknown location" end
    local z,id,x,y=S.Location()
    if id~=place.map then return false,"Travel to "..p.place end
    if place.kind=="city" or place.kind=="zone" then return true,"Here" end
    if compact(read(GetSubZoneText))==compact(p.place) then return true,"Here" end
    if not x or not y then return false,"Coordinates unavailable" end
    local frac=((x-place.x)^2+((y-place.y)*.67)^2)^.5
    if frac<.055 then return true,"Here" end
    return false,("%.1f, %.1f  /  %s"):format(place.x*100,place.y*100,frac<.11 and "Close" or frac<.3 and "Near" or "Far")
end
local symbols={"Horn","Eye","Spark","Claw"}
local function picked(p)
    local day=calendar()
    return wards.day==day and wards.marks[p.id]==true
end
local function claim(g)
    local p=g.stop
    local day=calendar()
    if game~=g or picked(p) or not atStop(p) or day~=g.day then game=nil S.Refresh() return end
    if wards.day~=day then wards.day,wards.marks=day,{} end
    wards.marks[p.id]=true
    local rec=X.Sub(album,p.name)
    rec.times=(int(rec.times,0,999999) or 0)+1
    rec.first=rec.first or S.Time()
    if g.miss==0 then rec.clean=true end
    rec.last,rec.where,rec.who=S.Time(),p.place,S.Name()
    S.Note(p.name.." joined your passenger list!")
    game=nil
    S.Back()
end
local function play(stop)
    if not atStop(stop) or picked(stop) or wards.off then return end
    local moves={}
    for i=1,(wards.easy and 3 or 5) do moves[i]=symbols[1+(stop.seed*i+floor(stop.seed/(i+1)))%4] end
    game={stop=stop,moves=moves,day=calendar(),index=1,preview=true,at=S.Now(),miss=0}
    S.Go("pickup")
end
local function correct(g,v)
    if game~=g or g.preview or g.index>#g.moves then return end
    local win
    if g.stop.game==1 then
        local t=floor(S.Now()-g.at)
        local at=1+(t+g.stop.seed)%6
        win=at==4 or (wards.easy or g.miss>=3) and (at==3 or at==5)
        if t==g.last then return end
        g.last=t
    else win=g.moves[g.index]==v end
    if win then
        g.index=g.index+1
        if g.index>#g.moves then claim(g) return end
    else
        g.index,g.miss=1,g.miss+1
        g.preview=g.stop.game==2
    end
    S.Refresh()
end
S.Page("pickup",function(ui)
    local g=game
    if not g or wards.off or g.day~=calendar() or not atStop(g.stop) then ui:Text("Visit this stop while the traveller is here.") return end
    ui:Title(g.stop.name.."  /  "..(g.index-1).." of "..#g.moves)
    if g.stop.game==1 then
        ui:Text((wards.easy or g.miss>=3) and "Lift on levels 3, 4 or 5." or "Press Lift when the cabin reaches level 4.")
        g.preview=false
        local count=1+(floor(S.Now()-g.at)+g.stop.seed)%6
        ui:Row("Level "..count,string.rep("[] ",count),nil,"Goal 4",S.Icon("bolt"))
        ui:Action("Lift",function() correct(g) end,"primary")
    elseif g.preview then
        ui:Text("Memorise this order. Repeat it from left to right.")
        ui:Text(table.concat(g.moves," / "))
        ui:Action("Hide the sequence",function() g.preview=false S.Refresh() end,"primary")
    else
        ui:Text((wards.easy or g.miss>=3) and "Hint  /  "..g.moves[g.index] or "Which symbol comes next?")
        for _,v in ipairs(symbols) do ui:Action(v,function() correct(g,v) end) end
    end
    if g.miss>0 then ui:Text("Restarts  /  "..g.miss) end
    ui:Action("Leave",function() game=nil S.Back() end)
end)
S.Page("passengers",function(ui)
    ui:Title("Account passenger list")
    for _,v in ipairs(travelers) do
        local rec=album[v[1]]
        if type(rec)=="table" then
            ui:Row(v[1],S.Clean(rec.where,32).."  /  "..S.Clean(rec.who,48),nil,(rec.clean and "Star " or "").."x"..(int(rec.times,1,999999) or 1),S.Icon(v[3]))
        else ui:Row("Unknown passenger",v[2],nil,"?",S.Icon("rune")) end
    end
end)
local function clock(s) return ("%02d:00"):format(floor(s/3600)) end
local function stopLine(ui,p,future)
    if picked(p) then ui:Row(p.name,p.place,nil,"Collected",S.Icon("star")) return end
    local here,how=atStop(p)
    local status=future and clock(p.start) or here and "Play" or "Route"
    local sub=future and p.place or here and p.place.."  /  Here" or how
    ui:Row(p.name.."  /  "..clock(p.limit).." UTC",sub,function()
        if atStop(p) then play(p)
        else
            local path=S.FlightInfo(p.place)
            S.Note(path or p.place.."  /  "..how)
        end
    end,status,S.Icon(travelers[p.type][3]))
end
S.Page("stow",function(ui)
    ui:Title("Pocket travellers")
    ui:Row("Passenger list","Collected across all characters",function() S.Go("passengers") end,X.Count(album).." / 8",S.Icon("star"))
    ui:Toggle("Look for travellers",not wards.off,function(v) wards.off=not v game=nil S.Refresh() end)
    if wards.off then return end
    ui:Toggle("Easy games",wards.easy==true,function(v) wards.easy=v game=nil S.Refresh() end)
    local day,sec=calendar()
    local stops=timetable(day)
    if #stops==0 then ui:Text("Your faction is unknown.") return end
    ui:Title("Open now  /  ends at UTC")
    for _,p in ipairs(stops) do if sec>=p.start and sec<p.limit then stopLine(ui,p) end end
    ui:Title("Upcoming stops  /  times in UTC")
    table.sort(stops,function(a,b) return a.start<b.start or a.start==b.start and a.id<b.id end)
    for _,p in ipairs(stops) do if sec<p.start then stopLine(ui,p,true) end end
end)
S.On("READY",function()
    wards=X.Sub(X.prefs,"travellers")
    X.Sub(wards,"marks")
    album=X.Sub(S.account,"passengers")
end)
S.On("SECOND",function()
    if S.Current()=="pickup" and game then X.Draw("pickup")
    elseif S.Current()=="stow" then X.Draw("stow") end
end)
