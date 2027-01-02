-- Simulated Forever phone. No live channel, player records or protected controls.
local ui=dofile("tests/alpha/wow.lua")
local zone,sub,map="Stormwind City","",1453
local fallback,shards,channel,sent="",12,4,{}
local results,accepted={},{}
local point={GetXY=function() return .627,.370 end}
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function UnitName(u) if u=="player" then return "Coal" end end
function UnitFullName(u) return UnitName(u),"Test" end
function UnitClass() return "Warlock","WARLOCK" end
function GetItemCount(id) if id==6265 then return shards end return 0 end
function GetLocale() return "enUS" end
function GetMoney() return 1234567 end
function GetRealmName() return "Test PvP" end
function IsPlayerSpell() return true end
function GetRealZoneText() return zone end
function GetSubZoneText() return sub end
function GetZoneText() return fallback end
function IsInGroup() return false end
function IsInRaid() return false end
function GetNumGroupMembers() return 0 end
function UnitIsDeadOrGhost() return false end
function UnitOnTaxi() return false end
function IsInGuild() return false end
function GetChannelName() return channel end
function C_AddOns.IsAddOnLoaded() return false,false end
C_Timer.After=C_Timer.NewTimer
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return true end,
    SendAddonMessage=function(prefix,text,route,to)
        sent[#sent+1]={prefix,text,route,to}
        local code=results[prefix] or 0
        if code=="silent" then return nil end
        if code==0 then accepted[#accepted+1]=sent[#sent] end
        return code
    end
}
C_Map={
    GetBestMapForUnit=function() return map end,
    GetPlayerMapPosition=function() return point end,
    GetMapInfo=function(id) return {name=id==1413 and "The Barrens" or "Stormwind City"} end
}
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file=="LocalMusic.lua" then P.localMusic={}
    elseif file=="LocalPhotos.lua" then P.localPhotos={}
    elseif file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
local S,F=P.Mobility,P.Phone
local function wait(t)
    for i=1,math.ceil((t or .3)*10) do advance(.1) flush() end
    assert(not S.errorCount,"app error")
end
local function pool(name)
    local group=F.pool[name] or {}
    local i=0
    return function()
        i=i+1
        if i<=(group.used or 0) and group[i]:IsVisible() then return group[i] end
    end
end
local function text(label)
    for t in pool("Text") do if t.text==label then return t end end
end
local function find(label)
    for b in pool("Button") do if b.caption.text==label then return b end end
    local t=text(label)
    if not t then return end
    local x,y=t.point[4]+t.width/2,-t.point[5]+t.height/2
    for b in pool("Button") do
        local l,top=b.point[4],-b.point[5]
        if x>=l and x<l+b.width and y>=top and y<top+b.height then return b end
    end
end
local function tap(label)
    local b=find(label)
    assert(b,"missing button "..label.." on "..tostring(S.Current()))
    ui.press(b)
    wait()
end
local function edit(value,index)
    local e=F.pool.EditBox[index or 1]
    assert(e:IsVisible())
    e:SetFocus()
    e:SetText(value)
    e:run("OnTextChanged",true)
    return e
end
local function listings(messages)
    local n=0
    for _,m in ipairs(messages) do if m[2]:sub(1,4)=="D~1~" then n=n+1 end end
    return n
end
local function onlyDiscovery()
    for _,m in ipairs(sent) do
        assert((m[1]=="SOULBER" or m[1]=="WUBER") and m[2]:sub(1,4)=="Q~1~" and m[3]=="CHANNEL",
            "opening Taxi must not book, advertise, whisper or post to chat")
    end
    return true
end
local function back() F:Back() wait() end
local function open(id) S.Open(id) wait() assert(S.Current()==id) end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
wait(4)
assert(S.ready)
-- Only translate authored labels. The origin happens to be a translation key.
for _,locale in ipairs(P.uiLanguages) do
    P.db.language=locale
    P:InitLanguage()
    zone="More"
    open("ride")
    tap(P.L("Need a ride?"))
    assert(text(P.L("From %s"):format("More")) and find(P.L("Find drivers")))
    back()
    tap(P.L("Offer a ride"))
    assert(text("More") and text(P.L("Your fare")) and text(P.L("Go live")))
end
zone="Stormwind City"
P.db.language="enUS"
P:InitLanguage()
for _,theme in ipairs({"Lake","Light"}) do
    F.db.theme=theme
    open("ride")
    assert(F.bar.title.text=="Taxi" and F.pool.Button.used==3 and onlyDiscovery())
    assert(find("Need a ride?").height>=230 and find("Offer a ride").height>=230)
    assert(find("Map").height==80)
    tap("Map")
    assert(F.app=="map" and onlyDiscovery())
    open("ride")
    tap("Need a ride?")
    assert(S.Current()=="stops" and text("No rides listed yet") and text("Map"))
    assert(not text("Shared network asleep"))
    tap("Map")
    assert(F.app=="map" and onlyDiscovery())
    open("ride")
    tap("Need a ride?")
    tap("Search & sort")
    assert(S.Current()=="riderTools")
    edit("ratchet")
    tap("Search")
    assert(S.Current()=="stops" and text("No matching offers"))
    tap("Clear search")
    back()
    assert(S.Current()=="ride")
    tap("Offer a ride")
    assert(text("Stormwind City") and not find("Go live"))
    tap("Driver tools")
    assert(find("Whispers only") and find("Free raid mode"))
    back()
    tap("More")
    assert(find("Travel tools") and find("Trip log"))
    back()
    assert(S.Current()=="ride")
end
local choice=find("Offer a ride")
choice:run("OnMouseDown","LeftButton")
ui.cursor(245,300)
choice:run("OnMouseUp","LeftButton")
choice:run("OnClick","LeftButton")
assert(S.Current()=="ride" and onlyDiscovery())
F:Key("NEXT")
F:Key("USE")
wait()
assert(S.Current()=="stops")
back()
assert(onlyDiscovery() and #ui.sends==0)
tap("Offer a ride")
tap("Require two nearby crew members")
assert(find("Go live"))
local warlock,flight,legacy,provider=UnitClass,UnitOnTaxi,S.OldBusy,S.ProviderActive
function UnitClass() return "Priest","PRIEST" end
F:Refresh()
assert(not find("Go live") and text("A Warlock must cast."))
UnitClass=warlock
function UnitOnTaxi() return true end
F:Refresh()
assert(not find("Go live") and text("In flight"))
UnitOnTaxi=flight
function S.OldBusy() return true end
F:Refresh()
assert(not find("Go live") and text("Finish your Wuber activity before driving."))
S.OldBusy=legacy
function S.ProviderActive() return true end
F:Refresh()
assert(not find("Go live") and text("Stop your external service first."))
S.ProviderActive=provider
shards=nil
F:Refresh()
assert(not find("Go live") and text("Soul Shard count unavailable. Check your bags."))
assert(onlyDiscovery())
shards=0
fire("BAG_UPDATE_DELAYED")
wait()
assert(not find("Go live") and text("Out of Soul Shards."))
shards=12
zone,sub,map="The Barrens","Ratchet",1413
fire("ZONE_CHANGED")
wait()
assert(text("Ratchet"))
sub=""
fire("ZONE_CHANGED")
wait()
assert(text("Ratchet"),"GetXY without a named subzone")
point={x=.627,y=.370}
fire("ZONE_CHANGED")
wait()
assert(text("Ratchet"),"coordinates stored in fields")
point={x=.460,y=.360}
fire("ZONE_CHANGED")
wait()
assert(text("Wailing Caverns"),"known dungeon point")
function canaccesstable(t) return t~=point end
fire("ZONE_CHANGED")
wait()
assert(text("The Barrens"),"no precision inferred from restricted coordinates")
canaccesstable=nil
point=nil
zone="Les Tarides"
fire("ZONE_CHANGED")
wait()
assert(text("Les Tarides"))
zone,sub="",""
fire("ZONE_CHANGED")
wait()
assert(text("The Barrens"))
map=nil
fire("ZONE_CHANGED_NEW_AREA")
wait()
assert(not find("Go live"))
fallback="Westfall"
fire("ZONE_CHANGED_NEW_AREA")
wait()
assert(text("Westfall"))
local db=S.db.driver
tap("+ 50s")
assert(db.price==25000)
tap("- 50s")
assert(db.price==20000)
for _,v in ipairs({"49s","0","bad","-2g","10000g","2g 2g"}) do
    edit(v)
    tap("Go live")
    assert(not find("Confirm") and db.price==20000 and not S.Driver.Active(),v)
end
edit("2g 50s")
tap("Go live")
assert(text("Offer summons to Westfall for 2g 50s? Taxi shares your location and fare, including map coordinates when available."))
tap("Cancel")
edit("7g 50s"):run("OnEnterPressed")
wait()
assert(db.price==75000)
edit("3,5")
tap("Go live")
assert(find("Confirm") and not S.Driver.Active() and db.price==75000)
zone,map="Ironforge",1455
tap("Confirm")
assert(not S.Driver.Active() and db.price==75000 and text("Ironforge"))
edit("3.5")
tap("Go live")
tap("Cancel")
assert(not S.Driver.Active() and db.price==75000)
tap("Go live")
tap("Confirm")
assert(db.price==35000 and S.Driver.Status()=="Live")
local listed=false
for _,v in ipairs(sent) do
    if v[1]=="SOULBER" and v[2]:match("^D~1~Ironforge~") and v[2]:find("~35000~",1,true) then listed=true end
end
assert(listed)
tap("Pause")
assert(S.Driver.Status()=="Paused")
tap("Resume")
wait(6)
assert(S.Driver.Status()=="Live")
tap("End shift")
assert(not S.Driver.Active() and F.pool.EditBox[1].text=="3g 50s")
channel=0
wait(6)
tap("Go live")
tap("Confirm")
assert(S.Driver.Status()=="Waiting for channel")
local before=listings(sent)
wait(19)
assert(S.Driver.Status()=="Waiting for channel" and listings(sent)==before)
channel=4
wait(6)
assert(S.Driver.Status()=="Live" and listings(sent)>before)
tap("End shift")
-- The transport can queue an advertisement before a channel accepts it.
-- Refusal and throttle must never produce a Live status, even after retry.
for _,code in ipairs({7,3,"silent"}) do
    wait(8)
    sent,accepted,results={},{},{SOULBER=code,WUBER=code}
    tap("Go live")
    tap("Confirm")
    for i=1,22 do
        assert(S.Driver.Status()~="Live" and not S.Net.Status():find("Live",1,true))
        for t in pool("Text") do assert(not t.text:match("^Live")) end
        wait(1)
    end
    assert(listings(sent)>0 and listings(accepted)==0)
    tap("End shift")
    local attempts=listings(sent)
    results={}
    wait(20)
    assert(listings(sent)==attempts and not S.Driver.Active())
end
-- Only one route succeeds. Change price inside the five-second send window.
sent,accepted,results={},{},{SOULBER=7}
tap("Go live")
tap("Confirm")
assert(S.Driver.Status()=="Live" and listings(accepted)==1)
assert(accepted[1][1]=="WUBER")
tap("Preferences")
edit("4g",3):run("OnEnterPressed")
wait()
assert(S.Driver.Status()~="Live","the previous quote cannot confirm the new fare")
back()
wait(6)
assert(S.Driver.Status()=="Live" and listings(accepted)>=2)
assert(accepted[#accepted][2]:find("~40000~",1,true))
tap("End shift")
results={}
wait(6)
-- Distinct wire markers, one sender. A real Wuber producer has its own sequence.
local function incoming(name,prefix,seq,fare,tag,route)
    local fields={}
    for i=1,31 do fields[i]="" end
    fields[26]=tostring(seq)
    if fare then
        fields[1],fields[5],fields[7],fields[9],fields[11]="Stormwind City",fare,"open",2,tag or "Soulber"
    end
    fire("CHAT_MSG_ADDON",prefix,(fare and "D" or "X").."~1~"..table.concat(fields,"~"),route or "WHISPER",name,nil,nil,
        route=="CHANNEL" and channel or nil)
end
local rows=S.Net.drivers
-- A compatible renewal can change only the route and last-seen time.
incoming("Jasper","SOULBER",101,20000,nil,"CHANNEL")
incoming("Quartz","SOULBER",101,20000,nil,"CHANNEL")
local firstSeen=rows.jasper.seen
for seq=102,103 do
    advance(60)
    incoming("Jasper","WUBER",seq,20000,nil,"CHANNEL")
end
advance(35)
flush()
assert(not rows.quartz,"an unrenewed channel quote must expire")
assert(rows.jasper and rows.jasper.seen==firstSeen+120 and rows.jasper.source=="Wuber"
    and rows.jasper.via=="CHANNEL","a renewed quote must remain bookable at +155s on the current route")
incoming("Jasper","SOULBER",102,10000,nil,"CHANNEL")
assert(rows.jasper.source=="Wuber" and rows.jasper.price==20000 and rows.jasper.seen==firstSeen+120)
incoming("Jasper","SOULBER",104,nil,nil,"CHANNEL")
incoming("Jasper","WUBER",103,20000,nil,"CHANNEL")
assert(not rows.jasper,"a delayed renewal must not resurrect a withdrawn quote")
local failures={}
local function expect(test,label)
    if not test then failures[#failures+1]=label end
end
for _,cause in ipairs({"zone","shard"}) do
    sent,accepted,results={},{},{SOULBER=3,WUBER=3}
    tap("Go live")
    tap("Confirm")
    assert(listings(sent)>0 and listings(accepted)==0)
    wait(1)
    if cause=="zone" then
        zone="Westfall"
        fire("ZONE_CHANGED_NEW_AREA")
    else
        shards=0
        fire("BAG_UPDATE_DELAYED")
    end
    results={}
    wait(2.5)
    expect(listings(accepted)==0 and S.Driver.Status()~="Live","ineligible retry "..cause)
    tap("End shift")
    zone,shards="Ironforge",12
    wait(8)
end
sent,accepted={},{}
tap("Go live")
tap("Confirm")
assert(listings(accepted)==2)
fire("CHAT_MSG_CHANNEL_NOTICE","BANNED",nil,nil,"Soulber")
wait()
expect(S.Driver.Status()=="Live","lost one working channel")
fire("CHAT_MSG_CHANNEL_NOTICE","BANNED",nil,nil,"WuberRideA")
wait(7)
expect(S.Driver.Status()~="Live" and not S.Net.Status():find("Live",1,true),"banned channels with stale IDs")
tap("End shift")
wait(6)
open("stops")
incoming("Amber","SOULBER",101,20000)
incoming("Amber","WUBER",102,20000)
incoming("Amber","WUBER",104,40000)
expect(rows.amber and rows.amber.price==40000,"new compatible quote")
incoming("Amber","SOULBER",103,20000)
expect(rows.amber and rows.amber.price==40000,"delayed primary quote")
incoming("Amber","WUBER",105)
incoming("Amber","SOULBER",106)
for _,otherFirst in ipairs({true,false}) do
    local name=otherFirst and "Opal" or "Onyx"
    incoming(name,"SOULBER",201,20000)
    incoming(name,otherFirst and "WUBER" or "SOULBER",otherFirst and 204 or 203)
    incoming(name,otherFirst and "SOULBER" or "WUBER",otherFirst and 203 or 204)
    incoming(name,"WUBER",202,20000)
    expect(not rows[name:lower()],"late quote after withdrawal "..name)
    rows[name:lower()]=nil
end
incoming("Ruby","SOULBER",300)
incoming("Ruby","WUBER",10,15000,"Wuber")
expect(rows.ruby and rows.ruby.price==15000,"independent producer")
incoming("Ruby","WUBER",11)
for _,mode in ipairs({"withdraw","raise"}) do
    local name=mode=="withdraw" and "Jade" or "Pearl"
    incoming(name,"SOULBER",400,20000)
    sent,accepted,results={},{},{SOULBER=3}
    assert(S.Net.Request(rows[name:lower()]))
    assert(#sent==1 and sent[1][2]:match("^R~1~"))
    incoming(name,"SOULBER",401,mode=="raise" and 40000 or nil)
    results={}
    wait(3)
    for _,packet in ipairs(accepted) do
        expect(not packet[2]:match("^R~1~"),"stale request after "..mode)
    end
    if S.Net.ride then S.Net.Cancel() end
    wait(5)
    rows[name:lower()]=nil
end
assert(#failures==0,table.concat(failures,", "))
local function offer(name,fare,seats)
    local key=S.Key(name)
    S.Net.drivers[key]={name=name,key=key,dest="Stormwind City",source="Soulber",price=fare,
        seats=seats,queue=0,state="open",seen=GetTime()}
end
offer("Mira",20000,2)
offer("Basil",5000,0)
F:Refresh()
assert(text("From 2g"),"a full driver must not lower the advertised open fare")
S.Net.drivers.basil=nil
F:Refresh()
tap("Stormwind City")
tap("Driver info")
assert(find("Save driver") and find("Whisper about availability"))
back()
tap("Request summon for 2g")
tap("Cancel")
assert(not S.Net.ride)
tap("Request summon for 2g")
offer("Mira",30000,2)
tap("Confirm")
assert(not S.Net.ride and not find("Request summon for 2g"))
back()
tap("Stormwind City")
tap("Request summon for 3g")
S.Net.drivers.mira.seen=GetTime()-151
tap("Confirm")
assert(not S.Net.ride)
offer("Mira",30000,2)
F:Refresh()
tap("Request summon for 3g")
S.Net.drivers.mira.source="Wuber"
tap("Confirm")
assert(not S.Net.ride)
offer("Mira",30000,2)
F:Refresh()
tap("Request summon for 3g")
F:Dock()
wait()
assert(not S.Net.ride and not S.Visible())
open("stops")
tap("Stormwind City")
tap("Request summon for 3g")
combat=true
fire("PLAYER_REGEN_DISABLED")
wait()
assert(not find("Confirm") and not S.Net.ride)
combat=false
fire("PLAYER_REGEN_ENABLED")
wait()
sent={}
tap("Request summon for 3g")
tap("Confirm")
assert(S.Current()=="track" and S.Net.ride and S.Net.ride.price==30000)
assert(#sent==1 and sent[1][1]=="SOULBER" and sent[1][2]:sub(1,4)=="R~1~" and sent[1][4]=="Mira")
open("ride")
assert(F.pool.Button.used==3)
tap("Need a ride?")
assert(S.Current()=="track")
open("eats")
assert(F.app=="doughdash" and F.bar.title.text=="DoughDash")
assert(not S.errorCount)
print("PASS Taxi, direct map access, routing, location fallbacks, fare edits, shift consent, availability and stale quotes")
