-- Offline rider, synthetic Wuber 2.9.28 wire data and a simulated peer.
-- No installed addon, WoW profile, channel or real player is accessed.
local wow=dofile("tests/alpha/wow.lua")
local sent,registered={},{}
local zone,map,caster="Ironforge",1455,"Flint Stone"
local clicks,trades,result,loaded=0,0,0,false
local channel={Soulber=4,WuberRideA=7,WuberNet=9}
local secret={}
function issecretvalue(v) return v==secret end
function GetServerTime() return 1800000000+GetTime() end
function UnitName(u) if u=="player" then return "Lily Pond" end end
function GetMoney() return 500000 end
function GetRealZoneText() return zone end
function GetRealmName() return "EU Normal" end
function GetChannelName(name) return channel[name] or 0 end
function IsInGroup() return false end
function IsInRaid() return false end
function IsInGuild() return false end
function C_AddOns.IsAddOnLoaded(name) return loaded and name=="Wuber" end
function InitiateTrade() trades=trades+1 end
function AcceptGroup() clicks=clicks+1 end
C_Map={GetBestMapForUnit=function() return map end}
C_SummonInfo={
    GetSummonConfirmSummoner=function() return caster end,
    ConfirmSummon=function() clicks=clicks+1 end,
}
C_ChatInfo={
    RegisterAddonMessagePrefix=function(prefix) registered[prefix]=true return true end,
    SendAddonMessage=function(prefix,text,route,target)
        sent[#sent+1]={prefix=prefix,text=text,route=route,to=target,at=GetTime()}
        return result
    end,
}
P.db={hudEnabled=true}
P.Phone={active=true,entered=true,app="home",mode="awake",root=CreateFrame("Frame"),cover=CreateFrame("Frame")}
P.Phone.cover:Hide()
function P.L(k) return k end
for _,file in ipairs({"Core","Network","Rider","Journey","Legacy","WorldMapLocales"}) do
    assert(loadfile("iPeel/Apps/"..file..".lua"))("iPeel",P)
end
local S,F=P.Mobility,P.Phone
local N=S.Net
local page,confirm
function S.IsTownMap() return true end
function S.Visible() return F.app=="soulber" end
function S.Current() return page end
function S.Paint() end
function S.Go(key) page=key end
function S.Open(key) page=key end
function S.Confirm(text,callback) confirm=callback end
function S.FlightInfo() end
function S.WeekLink() end
S.Atlas={}
S.Driver={Active=function() return false end,Voucher=function() return "",0 end}
local function wait(n)
    for i=1,n do advance(1) flush() end
    assert(not S.errorCount,"guarded rider fault")
    assert(#wow.sends==0 and trades==0,"no public chat, ordinary whispers or trades")
end
local function count(kind,id)
    local n=0
    for _,m in ipairs(sent) do
        if m.prefix=="WUBER" and m.text:match("^"..kind.."~1~"..(id or "")) then n=n+1 end
    end
    return n
end
local function deliver(name,text,route,id,prefix,channelName)
    fire("CHAT_MSG_ADDON",prefix or "WUBER",text,route or "WHISPER",name,nil,nil,id,channelName)
    assert(not S.errorCount,"unexpected error processing synthetic packet")
end
-- Field positions are significant, including empty fields before the order number.
local function beacon(seq,changes)
    local f={"Stormwind City",1453,625,711,18000,"Broom service","open",3,2,"A",
        "2.9.28","",1,1,"EU Normal",1,"Flint Stone","1:12",1,"",65,"","South gate",
        "", "",seq,1,1,"A","",1,"A6939",1,""}
    for k,v in pairs(changes or {}) do f[k]=v end
    return "D~1~"..table.concat(f,"~")
end
local function withdraw(seq) return "X~1"..string.rep("~",26)..seq end
local function draw(key)
    local labels,taps={},{}
    local function capture(_,label,...)
        labels[#labels+1]=label
        for i=1,select("#",...) do
            local v=select(i,...)
            if type(v)=="string" then labels[#labels+1]=v
            elseif type(v)=="function" then taps[label]=v end
        end
    end
    S.Renderer(key)(setmetatable({},{__index=function() return capture end}))
    local text=table.concat(labels," / ")
    assert(not text:lower():find("wuber",1,true),key.." exposes a transport label")
    return taps,text
end
local function quote(d)
    assert(S.WorldQuote(d) and page=="details")
    local actions,text=draw(page)
    assert(text:find(d.dest,1,true) and text:find(d.name,1,true) and text:find(S.Gold(d.price),1,true))
    confirm=nil
    assert(actions["Request summon for "..S.Gold(d.price)])()
    return assert(confirm)
end
local driver,key="Poppy Seed","poppy seed"
local function reply(kind,id,body)
    deliver(driver,kind.."~1~"..id.."~"..body)
end
-- Older clients kept the entire channel address as the saved lookup key.
local nodeKey="dusk sky-camwoweu4realm7pve"
P.db.mobility={rider={hidden={[nodeKey]="Dusk Sky-CAMWOWEU4Realm7PvE"},notes={[nodeKey]="Quiet zone"}}}
P:StartApps()
assert(S.IsBlocked("Dusk-Sky") and S.db.rider.notes["dusk sky"]=="Quiet zone")
assert(S.Key("Écume-Salée-CAMWOWEU4Realm7PvE")==S.Key("Écume Salée"))
wait(3)
assert(#sent==0)
F.app,page="soulber","stops"
assert(S.DiscoveryOpen(F.app))
assert(registered.SOULBER and registered.WUBER and count("Q")==1)
for _,m in ipairs(sent) do
    assert(m.route=="CHANNEL" and m.text:match("^Q~1~"))
    assert(m.to==(m.prefix=="WUBER" and 7 or 4))
    if m.prefix=="WUBER" then
        local fields={}
        for value in m.text:sub(4):gmatch("~([^~]*)") do fields[#fields+1]=value end
        assert(fields[1]=="" and fields[7] and fields[7]~="" and fields[8] and fields[8]:match("^%w%w%w%w$"),
            "the faction query needs a four-character request id")
    end
end
local notices=0
S.On("DRIVER",function() notices=notices+1 end)
deliver(driver,beacon(510,{[13]=0,[28]=1}),"CHANNEL",7)
local initial=assert(N.ActiveOffers()[key])
assert(initial.price==18000 and initial.dest=="Stormwind City" and initial.name==driver)
assert(initial.seats==2 and initial.queue==1 and initial.state=="open" and initial.summoner==caster)
assert(initial.x==.625 and initial.y==.711 and initial.map==1453 and initial.note=="South gate")
local stops,summary=draw("stops")
assert(stops[initial.dest] and summary:find(driver,1,true))
wait(2)
deliver("Poppy-Seed",beacon(511))
local renewed=assert(N.ActiveOffers()[key])
assert(renewed.seen>initial.seen and notices==1 and N.OfferExpiry(renewed)==GetTime()+660)
deliver("Poppy Seed-CAMWOWEU4Realm7PvE",beacon(511))
assert(select(2,S.DiscoveryStatus())==1,"realm-node suffix split one driver into two")
deliver(driver,beacon(599,{[29]="B",[7]="paused"}))
deliver(driver,beacon(600,{[10]="H"}))
deliver(driver,withdraw("bad"))
assert(N.ActiveOffers()[key]==renewed,"foreign or malformed beacon displaced a valid quote")
deliver(driver,beacon(512,{[5]=22000,[7]="busy",[13]=4}))
assert(N.drivers[key].price==22000 and N.drivers[key].queue==4 and N.drivers[key].state=="busy")
deliver(driver,beacon(513,{[9]=0}))
assert(not N.ActiveOffers()[key] and not N.Request(N.drivers[key]))
deliver(driver,beacon(514,{[7]="paused"}))
assert(not N.ActiveOffers()[key])
deliver(driver,withdraw(515))
deliver(driver,beacon(515))
deliver(driver,beacon(513))
assert(not S.Offers()[key] and count("R")==0)
-- The provider can advertise on both protocols. An independent withdrawal
-- cannot erase the current native listing.
deliver("Daisy",beacon(525,{[11]="Soulber"}),"CHANNEL",4,"SOULBER")
deliver("Daisy",beacon(526))
deliver("Daisy",withdraw(527))
assert(N.ActiveOffers().daisy.source=="Soulber")
deliver("Daisy",withdraw(528),"CHANNEL",4,"SOULBER")
-- Invalid names, wrong worlds, unsupported payloads and blocked senders.
S.db.rider.hidden.ash="Ash"
for _,name in ipairs({"Ash","Lily Pond","Poppy|c","  Two","Wildcard!"}) do deliver(name,beacon(530)) end
for _,text in ipairs({secret,"D~2~Stormwind City~1453~1~1~17000~~open",beacon(531,{[5]=4999}),
        beacon(532,{[5]="5e4"}),beacon(533,{[5]=100000000}),beacon(534,{[10]="H"}),
        beacon(535,{[29]="B"}),beacon(536,{[1]="Street|Tbad"}),beacon(537,{[7]="odd"}),
        beacon(538)..string.rep("x",256)}) do deliver("Oak",text) end
deliver("Moss",beacon(539),"CHANNEL",4)
deliver("Moss",beacon(540),"PARTY")
deliver("Moss",beacon(541),"CHANNEL")
deliver("Moss",beacon(542),"CHANNEL",7,nil,"Soulber")
assert(not next(S.Offers()),"untrusted or unrelated listing reached the phone")
deliver("Clock",beacon(600),"CHANNEL",7,nil,"7. WuberRideA")
assert(N.ActiveOffers().clock,"numbered channel label lost a matching offer")
deliver("Clock",beacon(999999999,{[5]=26000}))
wait(7)
deliver("Clock",withdraw(599))
assert(N.ActiveOffers().clock,"a far-future clock erased the normal order")
deliver("Clock",beacon(599,{[5]=50000}))
assert(N.ActiveOffers().clock.price~=50000)
deliver("Clock",withdraw(601))
assert(not N.ActiveOffers().clock)
wait(16)
-- A numbered offer stays current between faction-channel reminders. A late
-- withdrawal cannot evict a more recent, still valid direct quote.
deliver("Fern",beacon(550),"CHANNEL",7)
deliver("Elm",beacon(555))
deliver("Elm",beacon(556),"CHANNEL",7)
wait(301)
assert(N.ActiveOffers().fern,"lost a faction-channel offer before its next reminder")
deliver("Elm",withdraw(554))
assert(N.ActiveOffers().elm,"older X invalidated an active whisper")
channel.WuberRideA=nil
fire("CHAT_MSG_CHANNEL_NOTICE","YOU_LEFT",nil,nil,"WuberRideA")
wait(149)
assert(N.ActiveOffers().fern and N.ActiveOffers().elm)
wait(2)
assert(not N.ActiveOffers().fern and N.ActiveOffers().elm,"left-channel grace leaked to whisper offers")
channel.WuberRideA=7
wait(209)
assert(not next(N.ActiveOffers()),"expired fare still bookable")
assert(count("Q")==1,"idle scan continued in the background")
sent={}
deliver(driver,beacon(600))
local changed=quote(N.drivers[key])
assert(#sent==0)
deliver(driver,beacon(601,{[5]=21000}))
changed()
assert(not N.ride and #sent==0,"price changed between tap and confirmation")
deliver(driver,beacon(602))
local book=quote(N.drivers[key])
assert(not N.ride and #sent==0)
book()
local ride=assert(N.ride)
local id=ride.id
assert(#id==6 and id:match("^[A-Za-z]+$") and ride.state=="requesting")
assert(not S.SetWuberEnabled(false) and S.WuberEnabled() and N.ride==ride,"lost an active native ticket")
local req=sent[1]
assert(req.prefix=="WUBER" and req.to==driver and req.route=="WHISPER")
assert(req.text:match("^R~1~"..id.."~Stormwind City~18000~0~0~") and count("R",id)==1)
deliver("Moss","A~1~"..id.."~16000~45")
deliver(driver,"A~1~"..id.."~16000~45","CHANNEL",7)
deliver(driver,"A~1~"..id.."~16000~45","WHISPER",nil,"SOULBER")
reply("A","bad123","16000~45")
assert(ride.state=="requesting")
wait(7)
assert(count("R",id)==1)
wait(1)
assert(count("R",id)==2 and sent[#sent].text==req.text)
reply("A",id,"16000~45~~1")
assert(ride.state=="accepted" and ride.price==16000 and ride.eta==45)
reply("P",id,"0~30")
reply("P",id,"41~30")
assert(ride.state=="accepted" and not ride.position)
reply("P",id,"2~90")
local eta=ride.etaAt
assert(ride.state=="queued" and ride.position==2 and eta==GetTime()+90)
wait(60)
reply("P",id,"2~90")
assert(ride.etaAt==eta and count("R",id)==2)
local lastReply=ride.lastReply
wait(2)
reply("S",id,"not-a-stage")
reply("A",id,"not-a-price")
assert(ride.lastReply==lastReply and ride.price==16000 and ride.state=="queued")
reply("S",id,"invited~Flint Stone~Clover")
assert(ride.stage=="invited" and not ride.position and ride.payee==caster and S.RideMember(ride,"Clover"))
reply("P",id,"3~120")
reply("N",id,"closed")
assert(N.ride==ride and ride.state~="queued" and not ride.position,"late response superseded the invitation")
fire("PARTY_INVITE_REQUEST",driver)
reply("S",id,"summoning")
reply("S",id,"failed")
assert(ride.stage=="invited" and ride.state=="accepted")
reply("S",id,"summoning")
reply("S",id,"portal~Flint Stone~Clover")
reply("S",id,"invited~Oak")
reply("N",id,"busy")
assert(N.ride==ride and ride.stage=="portal" and ride.payee==caster)
wait(2)
caster="Moss"
fire("CONFIRM_SUMMON")
assert(not draw("track")["Take summon from Moss"])
fire("CANCEL_SUMMON")
caster="Flint Stone"
fire("CONFIRM_SUMMON")
assert(clicks==0 and not ride.confirmed and count("Y")==0)
assert(draw("track")["Take summon from Flint Stone"])()
assert(clicks==1 and ride.confirmed and count("Y",id)==1)
reply("S",id,"failed")
assert(ride.confirmed and ride.stage=="portal","late interruption undid an accepted summon")
fire("ZONE_CHANGED_NEW_AREA")
assert(not ride.marked and count("L")==0)
zone,map="Stormwind City",1453
fire("ZONE_CHANGED_NEW_AREA")
assert(ride.marked and ride.state=="arrived" and count("L",id)==1)
reply("S",id,"paid")
reply("S",id,"done")
assert(not N.ride and N.lastRide==ride and ride.state=="done" and S.PaidForRide(id)==0)
assert(N.Rate(5) and not N.Rate(4) and count("T",id)==1)
assert(#S.History()==1 and not S.db.network.pending)
zone,map="Ironforge",1455
wait(5)
local function request(seq)
    wait(4)
    deliver(driver,beacon(seq))
    assert(N.Request(N.drivers[key]))
    return N.ride.id
end
local declined=request(610)
reply("N",declined,"full")
assert(not N.ride and N.lastRide.state=="declined" and N.lastRide.reason=="full")
local cancelled=request(611)
reply("A",cancelled,"18000~30")
assert(N.Cancel() and not N.ride and count("C",cancelled)==1)
local pending=request(612)
reply("A",cancelled,"18000~30")
reply("A",cancelled,"18000~30")
reply("S",cancelled,"done")
assert(N.ride.id==pending and N.ride.state=="requesting" and count("C",cancelled)<=2)
reply("A",pending,"18001~30")
assert(not N.ride and count("C",pending)==1 and N.lastRide.state=="declined")
local expired=request(613)
wait(40)
assert(not N.ride and N.lastRide.state=="timeout" and count("R",expired)==2 and count("C",expired)==1)
reply("A",expired,"18000~20")
assert(not N.ride and not S.db.network.pending)
local offline=request(614)
ERR_CHAT_PLAYER_NOT_FOUND_S="No player named '%s' is currently playing."
fire("CHAT_MSG_SYSTEM",ERR_CHAT_PLAYER_NOT_FOUND_S:format(driver))
assert(not N.ride and N.lastRide.id==offline and N.lastRide.state=="failed" and not N.drivers[key])
wait(5)
result=3
local throttled=request(615)
deliver(driver,withdraw(616))
result=0
wait(10)
assert(count("R",throttled)==1 and not N.ride,"withdrawn fare retried after throttle")
local gift=request(617)
reply("A",gift,"18000~10")
reply("S",gift,"gift~g")
reply("A",gift,"18000~10")
assert(N.ride.gift and N.ride.price==0 and not N.ride.marked)
reply("S",gift,"done")
assert(N.ride.driverClosed and not N.ride.marked and S.PaidForRide(gift)==0)
assert(count("Y",gift)==0 and count("L",gift)==0 and N.Cancel())
deliver(driver,withdraw(618))
wait(4)
for _,m in ipairs(sent) do
    assert(m.prefix=="WUBER" and m.route=="WHISPER" and m.to==driver and #m.text<=250)
    assert(m.text:match("^[RCYLT]~1~"),"unexpected response "..m.text)
end
-- Coexistence uses a mock of the published list and live rider methods.
-- Only the owner may submit a ticket. A stale or mismatched row never books.
local pings,requests,cancels,ends=0,0,0,0
local listeners={}
local terminal={declined=true,cancelled=true,done=true}
local ids={"Garden","Petals","Spring"}
local offer={addr=driver,key=key,price=18000,dest="Stormwind City",state="open",seats=2,via="WHISPER",heard=GetTime(),
    faction="A",ruleset="EU-PvE",mapID=1453,x=.625,y=.711,queue=2,avgSummon=65,summoner=caster,
    service="Broom service",danger=1,dangerAt=GetTime()-10,note="South gate",guildHouse=true}
local rows={offer,offer}
WuberAPI={version=3,Drivers=function() return rows end}
Wuber={db={},API=WuberAPI,Ping=function() pings=pings+1 return true end,
    Listen=function(event,fn) listeners[event]=fn end,
    RideActive=function() return Wuber.ride and not terminal[Wuber.ride.state] or false end,
    RequestRide=function(k)
        requests=requests+1
        assert(k==key)
        Wuber.ride={id=ids[requests],addr=driver,price=offer.price,dest=offer.dest,state="requesting"}
        return Wuber.ride
    end,
    CancelRide=function() cancels=cancels+1 Wuber.ride.state="cancelled" return true end,
    EndRide=function(reason)
        assert(reason=="rider")
        ends=ends+1
        Wuber.ride.state="done"
        return true
    end}
sent,loaded={},true
fire("ADDON_LOADED","Wuber")
assert(listeners.DRIVERS and listeners.RIDE,"late owner did not update the open phone")
assert(S.DiscoveryOpen("soulber"))
assert(count("Q")==0 and pings==1 and not N.Find() and pings==1)
deliver("Oak",beacon(700))
assert(not N.drivers.oak and select(2,S.DiscoveryStatus())==1)
local selected=assert(N.ActiveOffers()[key])
assert(selected.bridge and selected.name==driver)
assert(N.Status():find("1 driver",1,true),"status excludes the imported driver")
assert(selected.queue==2 and selected.map==1453 and selected.x==.625 and selected.y==.711)
offer.queue,offer.ahead=0,1
assert(N.ActiveOffers()[key].queue==1,"rider ahead missing when the open queue reads zero")
offer.queue,offer.ahead=2,nil
assert(selected.avgSummon==65 and selected.summoner==caster and selected.guildHouse and selected.service=="Broom service")
local stale={}
for k,v in pairs(selected) do stale[k]=v end
stale.ownerKey="other"
assert(not S.WorldQuote(stale) and requests==0)
assert(S.WorldQuote(selected))
local _,details=draw("details")
assert(details:find("nearby PvP",1,true) and details:find("South gate",1,true))
local beforeDanger=quote(selected)
offer.danger=2
beforeDanger()
assert(requests==0 and not S.OldTrip(),"a stronger PvP warning needs a new review")
offer.danger=1
for _,case in ipairs({{"told",true},{"faction","H"},{"ruleset","EU-PvP"},{"state","paused"},{"price",4999},
    {"heard",GetTime()+1},{"queue",secret},{"service",secret},{"danger",secret}}) do
    local original=offer[case[1]]
    offer[case[1]]=case[2]
    assert(not N.ActiveOffers()[key] and not S.OldRequest(selected) and requests==0,case[1])
    offer[case[1]]=original
end
-- Wuber uses Lua byte lowercase, while Forever can supply a localized
-- strlower for iPeel. Preserve Wuber's original key at the API boundary.
do
    local oldLower,oldRequest=strlower,Wuber.RequestRide
    strlower=function(name) return (name:gsub("É","é"):gsub("[A-Z]",string.lower)) end
    local sample={addr="Écume-Salée-CAMWOWEU4Realm7PvE",key="Écume salée",ruleset="EU-PvE",price=18000,
        dest="Stormwind City",state="open",via="CHANNEL",chanPlace=1,chanAt=GetTime()-151,heard=GetTime()-151}
    rows={sample,sample}
    local view=assert(N.ActiveOffers()["écume salée"])
    local requested
    Wuber.RequestRide=function(k) requested=k return nil,"gone" end
    assert(not S.OldRequest(view) and requested==sample.key)
    sample.chanPlace=nil
    assert(not next(N.ActiveOffers()),"historical channel exceeded 150 seconds")
    sample.whisperAt=GetTime()-200
    assert(N.ActiveOffers()[view.key],"direct lifetime discarded by a channel refresh")
    sample.whisperAt=GetTime()-661
    assert(not next(N.ActiveOffers()))
    strlower,Wuber.RequestRide,rows=oldLower,oldRequest,{offer,offer}
end
offer.heard=GetTime()-661
assert(not S.OldRequest(selected) and requests==0,"stale bridge row booked")
offer.heard,offer.seats=GetTime(),0
assert(not S.OldRequest(selected) and requests==0,"full bridge row booked")
offer.seats,offer.key=2,"different rider"
assert(not N.ActiveOffers()[key] and not S.OldRequest(selected) and requests==0)
offer.key=key
local cancelRide=Wuber.CancelRide
Wuber.CancelRide=nil
assert(not S.OldRequest(selected) and requests==0,"partial owner accepted an unmanageable booking")
Wuber.CancelRide=cancelRide
Wuber.net={cantSend=true}
assert(not S.OldRequest(selected) and requests==0,"unavailable owner created a ticket")
Wuber.net=nil
local savedLock=C_ChatInfo.InChatMessagingLockdown
C_ChatInfo.InChatMessagingLockdown=function() return true end
assert(not S.OldRequest(selected) and requests==0,"owner booking during chat lockdown")
C_ChatInfo.InChatMessagingLockdown=savedLock
local requestRide=Wuber.RequestRide
Wuber.RequestRide=function() return nil,"gone" end
assert(not S.OldRequest(selected) and not N.ride and not S.OldTrip())
Wuber.RequestRide=function() error("mock owner unavailable") end
assert(not S.OldRequest(selected) and not N.ride and not S.OldTrip())
Wuber.RequestRide=requestRide
local reserve=quote(selected)
reserve()
assert(requests==1 and not N.ride and S.OldTrip().id=="Garden")
assert(S.SetWuberEnabled(false) and not N.ActiveOffers()[key] and S.OldTrip().id=="Garden")
assert(not N.Find() and pings==1,"search delegated during a ride")
Wuber.ride.state="declined"
listeners.RIDE(Wuber.ride)
assert(not S.OldTrip() and select(2,draw("track")):find("Driver declined",1,true))
assert(S.SetWuberEnabled(true) and N.ActiveOffers()[key])
quote(selected)()
assert(requests==2 and S.OldTrip().id=="Petals" and not S.OldResult())
Wuber.ride.state="accepted"
local tracking=draw("track")
assert(not S.OldRequest(selected) and requests==2)
assert(not S.OldCancel("Garden",false) and cancels==0)
confirm=nil
assert(tracking["Cancel ride"])()
assert(cancels==0 and S.OldTrip())
assert(confirm)()
assert(cancels==1 and not S.OldTrip())
assert(select(2,draw("track")):find("Ride cancelled",1,true))
assert(S.OldRequest(selected) and requests==3)
-- Arrival while a cancel dialog is open must not turn that click into
-- permission to end the trip or to leave the group through the owner.
confirm=nil
assert(draw("track")["Cancel ride"])()
Wuber.ride.state="arrived"
assert(confirm)()
assert(ends==0 and cancels==1 and S.OldTrip(),"stale Cancel became End")
confirm=nil
assert(draw("track")["End ride"])()
assert(ends==0 and S.OldTrip())
assert(confirm)()
assert(ends==1 and cancels==1 and not S.OldTrip())
assert(select(2,draw("track")):find("Trip complete",1,true))
-- Cold Taxi initially sees one confirmed driver. The owner's delayed
-- contacts must refresh the visible list even after the native 15 s window.
do
    wait(21)
    page="ride"
    local paints,rounds,shows=0,0,0
    local paint=S.Paint
    local clock={loginDone=true,lastOpen=-1000}
    S.Paint=function() paints=paints+1 end
    Wuber.VERSION,Wuber.modules="2.9.28",{["Net.Discovery"]={}}
    Wuber.Mod=function(name) if name=="Net.Discovery" then return {round=clock} end end
    Wuber.UI={IsShown=function() return false end,Show=function() shows=shows+1 end}
    Wuber.CheckChannel=function() return false end
    Wuber.WhisperRound=function(scope,force,opening)
        if scope=="full" and force==false and opening==true then rounds=rounds+1 end
        clock.lastOpen=GetTime()
        return 24
    end
    assert(S.DiscoveryOpen("soulber") and rounds==1 and pings==1)
    local left,number=S.DiscoveryStatus()
    assert(left==29 and number==1)
    wait(21)
    local other={addr="Alder Tree",key="alder tree",price=21500,dest="Darnassus",state="open",
        seats=2,via="WHISPER",heard=GetTime(),whisperAt=GetTime(),faction="A",ruleset="EU-PvE"}
    local hint={addr="Elm Tree",key="elm tree",price=21000,dest="Darnassus",state="open",
        seats=2,via="CHANNEL",heard=GetTime(),told=true}
    rows={offer,other,other,hint}
    local prior=paints
    listeners.DRIVERS(other)
    wait(1)
    left,number=S.DiscoveryStatus()
    assert(paints>prior and left==7 and number==2)
    local late=assert(N.ActiveOffers()[other.key])
    assert(late.price==21500 and late.dest=="Darnassus" and late.bridge and not N.ActiveOffers()[hint.key])
    wait(7)
    assert(select(4,S.DiscoveryStatus())=="partial")
    rows={offer}
    listeners.DRIVERS(nil,other.key)
    wait(1)
    assert(select(2,S.DiscoveryStatus())==1 and not S.OldRequest(late))
    assert(rounds==1 and shows==0 and requests==3 and pings==1)
    S.Paint=paint
end
S.prefs.bridge=false
assert(not N.ActiveOffers()[key] and not S.OldRequest(selected))
wait(20)
for _,m in ipairs(sent) do assert(m.prefix=="SOULBER" and m.text:match("^Q~1~")) end
assert(pings==1 and clicks==1 and trades==0 and #wow.sends==0 and not S.errorCount)
print("PASS Wuber rider, discovery, updates, ownership, booking, late replies, summon, arrival and cancellation")
