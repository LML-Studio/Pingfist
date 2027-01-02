-- Isolated Lua 5.1 transport exercise with synthetic addon packets only.
local ui=dofile("tests/alpha/wow.lua")
local sent,joined,channel,code,installed,group,guild={},0,7,0,false,false,false
local hidden=false
function UnitName(u) if u=="player" then return "Test Rider" end end
function GetMoney() return 500000 end
function GetRealZoneText() return "Ironforge" end
function GetRealmName() return "Test PvE" end
function GetChannelName() return channel end
function JoinTemporaryChannel() joined=joined+1 end
function IsInGuild() return guild end
function IsInGroup() return group end
function IsInRaid() return false end
function C_AddOns.IsAddOnLoaded(name) return name=="Wuber" and installed end
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return true end,
    SendAddonMessage=function(prefix,msg,route,target)
        sent[#sent+1]={prefix=prefix,msg=msg,route=route,target=target,at=GetTime()}
        return code
    end,
}
P.db={hudEnabled=true}
P.Phone={active=true,entered=true,app="home",mode="awake",root=CreateFrame("Frame"),cover=CreateFrame("Frame")}
P.Phone.cover:Hide()
function P.L(k) return k end
for _,file in ipairs({"Core","Network","Rider","Legacy","WorldMapLocales"}) do
    assert(loadfile("iPeel/Apps/"..file..".lua"))("iPeel",P)
end
local S,F=P.Mobility,P.Phone
local N=S.Net
function S.IsTownMap() return not hidden and not live end
function S.Visible() return F.app=="soulber" and F.root:IsVisible() and F.mode=="awake" end
function S.Current() return S.Visible() and "ride" end
function S.Paint() end
S.Driver={Active=function() return false end,CanAdvertise=function() return true end}
local function wait(n)
    for i=1,n do advance(1) flush() end
    assert(not S.errorCount,"guarded app failure")
    assert(#ui.sends==0,"no chat in discovery")
end
local function incoming(who,fare,seq,state,seats,prefix,route,share)
    local f={}
    for i=1,31 do f[i]="" end
    f[26]=seq
    if fare then
        f[1],f[5],f[7],f[9],f[11],f[16]="Stormwind City",fare,state or "open",seats or 2,"Soulber",share and 1 or 0
    end
    fire("CHAT_MSG_ADDON",prefix or "SOULBER",(fare and "D" or "X").."~1~"..table.concat(f,"~"),
        route or "WHISPER",who,nil,nil,route=="CHANNEL" and channel or nil)
end
local function queries()
    local n=0
    for _,m in ipairs(sent) do if m.msg:match("^Q~1~") then n=n+1 end end
    return n
end
local function status(seconds,count,done,reason)
    local left,n,finished,why=S.DiscoveryStatus()
    assert(left==seconds and n==count and done==finished and reason==why,
        ("got %s s, %d offers, done=%s, reason=%s"):format(tostring(left),n,tostring(finished),tostring(why)))
end
P:StartApps()
wait(30)
assert(#sent==0 and joined==0 and not S.DiscoveryOpen("map") and not N.Find())
status(nil,0,false)
F.app="map"
assert(S.DiscoveryOpen("map"))
status(15,0,false)
assert(queries()==2 and sent[1].route=="CHANNEL" and sent[2].route=="CHANNEL")
assert(not S.DiscoveryRetry())
wait(4)
status(11,0,false)
-- Compatible quotes are deduplicated by sender. Neither a referral, an
-- inaccessible row, a hidden sender, a full car nor a withdrawal adds a pin.
incoming("Mica",6000,100)
incoming("Mica",7000,101,"open",2,"WUBER")
incoming("Jade",6000,101,"open",0)
incoming("Test Rider",10000,100)
S.db.rider.hidden.pearl="Pearl"
incoming("Pearl",10000,100)
fire("CHAT_MSG_ADDON","SOULBER","K~1~Coral:0","WHISPER","Friend")
status(11,1,false)
incoming("Opal",15000,200,"busy",3)
assert(N.OfferExpiry(N.drivers.opal)==GetTime()+660 and N.OfferExpiry({})==nil)
status(11,2,false)
incoming("Mica",nil,102,nil,nil,"WUBER")
status(11,1,false)
-- Never treat UTF-8 continuation bytes as wire delimiters or ASCII controls.
local unicode="Дарнас 暴风城 다르나서스"
fire("CHAT_MSG_ADDON","SOULBER","D~1~"..unicode.."~1457~20~30~13000~~open~1~2","WHISPER","Écume")
assert(N.drivers[S.Key("Écume")].dest==unicode)
for _,byte in ipairs({0,1,9,10,13,31,127,124}) do
    fire("CHAT_MSG_ADDON","SOULBER","D~1~A"..string.char(byte).."B~1457~20~30~13000~~open~1~2","WHISPER","Bad")
    assert(not N.drivers.bad)
end
incoming("Écume",nil,150)
status(11,1,false)
wait(11)
status(0,1,true)
wait(578)
assert(queries()==2,"no 570-second whisper renewal or recurring scan")
status(0,1,true)
wait(90)
status(0,0,true)
S.DiscoveryClose()
status(nil,0,false)
-- Group/guild settings govern both prefixes. Automatic opening must not
-- ask a remembered contact, Helper lead or directory in private.
local cfg=S.db.network
group,guild=true,true
cfg.group,cfg.guild,cfg.follow,cfg.helper=false,true,true,true
cfg.contacts.friend={name="Friend",at=time(),source="Soulber"}
F.app="soulber"
sent={}
assert(S.DiscoveryOpen("soulber"))
wait(2)
assert(queries()==4)
for i,m in ipairs(sent) do
    assert(m.route==(i%2==1 and "CHANNEL" or "GUILD"))
    local tail=m.prefix=="WUBER" and m.route=="CHANNEL" and "~Soulber~%a%a%a%a$" or "~Soulber$"
    assert(m.msg:match(tail),"only a faction-channel ask carries a private reply token")
end
S.DiscoveryClose()
F.app="map"
assert(not S.DiscoveryOpen("map"))
status(0,0,true,"cooldown")
assert(select(5,S.DiscoveryStatus())==13)
wait(20)
status(0,0,true,"ready")
assert(queries()==4,"cooldown does not schedule another scan")
cfg.group,cfg.guild=true,false
sent={}
assert(S.DiscoveryOpen("map"))
wait(3)
assert(queries()==4 and sent[2].route=="PARTY" and sent[4].route=="PARTY")
group,guild=false,false
-- Manual search supports trusted one-hop reports while visible. It never
-- promotes a suggested name to a price or follows it after cancellation.
wait(13)
F.app="soulber"
sent={}
incoming("Relay",15000,500,"open",3,"SOULBER","CHANNEL",true)
assert(N.OfferExpiry(N.drivers.relay)==GetTime()+150)
assert(N.Find())
wait(2)
local token=assert(sent[1].msg:match("~Soulber~(%a+)~A~"))
local remembered=false
for _,m in ipairs(sent) do if m.target=="Friend" then remembered=true end end
assert(remembered)
fire("CHAT_MSG_ADDON","SOULBER","RX~1~"..token.."~A~~~S0Mallow","WHISPER","Relay")
wait(6)
local probed=false
for _,m in ipairs(sent) do if m.target=="Mallow" then probed=true end end
assert(probed and not N.drivers.mallow,"one-hop probe never invents a listing")
fire("CHAT_MSG_ADDON","SOULBER","K~1~Maple:0","WHISPER","Relay")
S.DiscoveryClose()
local before=#sent
wait(60)
assert(#sent==before)
-- A new explicit check cannot release directory responses throttled on a
-- previous screen. The previous search and this targeted check are distinct.
sent={}
assert(N.Find())
wait(3)
cfg.share,code=true,3
fire("CHAT_MSG_ADDON","SOULBER",sent[1].msg,"WHISPER","Birch")
assert(sent[#sent].target=="Birch" and sent[#sent].msg:match("^RX~1~"))
S.DiscoveryClose()
code=0
before=#sent
assert(N.Ask("Juniper"))
wait(5)
assert(#sent>before)
for i=before+1,#sent do assert(sent[i].target=="Juniper","stale directory response") end
cfg.share=false
S.DiscoveryClose()
wait(15)
-- Every late send rechecks the originating screen. Exercise fallback
-- cancellation even without the phone's explicit close handler.
for _,stop in ipairs({"dock","switch","suspend","root","cover","combat","field","overlay","lock","dismiss","load"}) do
    F.app,F.mode,F.active,F.entered="soulber","awake",true,true
    F.root:Show()
    F.cover:Hide()
    hidden,live,combat=false,false,false
    C_ChatInfo.InChatMessagingLockdown=nil
    sent,code={},3
    assert(S.DiscoveryOpen("soulber"),stop)
    assert(queries()==1,"first packet throttled")
    if stop=="dock" then F.mode="dock"
    elseif stop=="switch" then F.app="doughdash"
    elseif stop=="suspend" then F.active=false
    elseif stop=="root" then F.root:Hide()
    elseif stop=="cover" then F.cover:Show()
    elseif stop=="combat" then combat=true fire("PLAYER_REGEN_DISABLED")
    elseif stop=="field" then live=true
    elseif stop=="overlay" then hidden=true
    elseif stop=="lock" then C_ChatInfo.InChatMessagingLockdown=function() return true end
    elseif stop=="dismiss" then S.DiscoveryClose()
    elseif stop=="load" then fire("PLAYER_LEAVING_WORLD") end
    code=0
    wait(21)
    assert(#sent==1,stop.." leaked discovery")
end
-- A late channel cannot release an expired request. Hidden or idle network
-- state does not retry route discovery.
sent,channel={},0
assert(S.DiscoveryOpen("soulber"))
wait(15)
status(0,0,true,"unavailable")
local attempts=joined
wait(90)
assert(joined==attempts)
channel=7
wait(5)
assert(#sent==0)
-- Existing tickets continue to receive replies, preserve receipts, retry
-- while requesting and complete independently of the visibility gate.
assert(S.DiscoveryOpen("soulber"))
incoming("Riderfriend",15000,300)
assert(N.Request(N.drivers.riderfriend))
local trip=N.ride
S.DiscoveryClose()
F.mode="dock"
wait(9)
local retried=0
for _,m in ipairs(sent) do if m.msg:match("^R~1~"..trip.id) then retried=retried+1 end end
assert(retried==2)
fire("CHAT_MSG_ADDON","SOULBER","A~1~"..trip.id.."~15000~50","WHISPER",trip.name)
assert(trip.state=="accepted")
N.SaveReceipt(trip,15000)
assert(cfg.pending.localPaid==15000 and N.Finish() and N.lastRide.localPaid==15000)
wait(8)
-- A map selection also freezes the reviewed place and status. A movement
-- while the client throttles R must not be substituted for the pin.
local function spot(x,state)
    local body="D~1~Stormwind~1453~"..x.."~560~25000~~"..state.."~1~2"
    fire("CHAT_MSG_ADDON","SOULBER",body,"WHISPER","Selene")
    return N.drivers.selene
end
for _,change in ipairs({"state","position","map","field"}) do
    sent,code={},3
    local snapshot=spot(455,"open")
    assert(N.Request(snapshot,snapshot))
    assert(#sent==1 and sent[1].msg:match("^R~1~") and not cfg.pending.mapQuote)
    if change=="state" then spot(455,"busy")
    elseif change=="position" then spot(960,"open")
    elseif change=="field" then live=true
    else incoming("Selene",25000,601) end
    code=0
    wait(4)
    assert(not N.ride and #sent==1,"stale retry after "..change)
    assert(not N.Request(N.drivers.selene,snapshot) and #sent==1,"stale selection at confirmation")
    live=false
end
local reviewed=spot(455,"open")
assert(N.Request(reviewed,reviewed))
local accepted=N.ride
fire("CHAT_MSG_ADDON","SOULBER","A~1~"..accepted.id.."~25000~50","WHISPER","Selene")
assert(accepted.state=="accepted" and not cfg.pending.mapQuote)
live=true
wait(10)
assert(N.ride==accepted and N.Finish(),"a field change must not lose a confirmed trip")
live=false
wait(6)
incoming("Selene",nil,602)
sent={}
assert(N.Offer({dest="Ironforge",price=12000,state="open"}))
wait(75)
assert(N.Listing()=="Live" and #sent>=4 and queries()==0,"public shift must keep advertising")
assert(N.Offer(nil))
wait(6)
sent={}
assert(N.Offer({dest=unicode,price=12000,state="open"}))
assert(sent[1].msg:find("D~1~"..unicode.."~",1,true)==1)
assert(N.Offer(nil))
wait(6)
-- An enabled, running Wuber owns its own route. The bridge contributes
-- recent rows without delegating uncancellable searches.
F.app,F.mode="map","awake"
local pings=0
installed=true
Wuber={db={},Ping=function() pings=pings+1 end}
WuberAPI={Drivers=function() return {
    {addr="Rose",dest="Ratchet",price=12000,state="open",key="rose",heard=GetTime()},
    {addr="Rose",dest="Ratchet",price=12000,state="open",key="rose",heard=GetTime()},
    {addr="Old",dest="Ratchet",price=12000,state="open",key="old",heard=GetTime()-151},
    {addr="Mystery",dest="Ratchet",price=12000,state="open",key="mystery"},
    {addr="Full",dest="Ratchet",price=12000,state="open",key="full",heard=GetTime(),seats=0},
} end}
sent={}
assert(S.DiscoveryOpen("map"))
assert(queries()==1 and pings==0)
status(15,2,false)
wait(15)
assert(S.DiscoveryRetry() and pings==0 and not S.DiscoveryRetry() and pings==0)
wait(15)
S.prefs.bridge=false
assert(S.DiscoveryRetry() and pings==0)
status(15,1,false)
S.DiscoveryClose()
wait(18)
F.app="map"
live=true
assert(not S.DiscoveryOpen("map") and not N.Find())
live=false
combat=true
assert(not S.DiscoveryOpen("map"))
status(0,1,true,"busy")
combat=false
wait(20)
status(0,1,true,"busy")
assert(not S.errorCount)
print("PASS Taxi discovery, bounded channel and relay queries, privacy, cancellation, real offer counts, Wuber, tickets and listings")
