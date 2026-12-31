-- Synthetic peers only. Loads the phone's actual identity and chat guards.
local now=125
local sealed={}
local buyer,seller,other="Short Fuse","Forja Deux","Ami Trois"
local tag="iPeelBonk1"
local function client(name,peer,raid)
    local F={active=true,mode="awake"}
    local C={}
    local P={Phone=F,Craft=C,db={hudEnabled=true},media="test/",defaultMessages={}}
    local t={P=P,name=name,env=setmetatable({},{__index=_G}),raid=raid,
        roster=raid and {name,peer,other} or {peer,other},sent={},events={},changes={},
        rows={{kind="E",id=101,own=0,supplied=555,stock=true},
            {kind="B",id=7969,own=999999999,stock=false},{kind="E",id=102,own=12,supplied=0,stock=true},
            {kind="E",id=103,own=10}}}
    local e=t.env
    e.LE_PARTY_CATEGORY_HOME,e.LE_PARTY_CATEGORY_INSTANCE=1,2
    function e.GetTime() return now end
    function e.GetServerTime() return 1800000000+math.floor(now) end
    function e.GetRealmID() return t.realm or 12 end
    function e.GetCurrentRegion() return 1 end
    function e.GetNormalizedRealmName() return "Test" end
    function e.issecretvalue(v) return v==sealed end
    function e.canaccessvalue(v) return v~=sealed end
    function e.UnitFactionGroup(unit) return unit==t.hostile and "Horde" or "Alliance" end
    function e.UnitIsConnected(unit) return unit~=t.disconnected end
    function e.UnitNameUnmodified(token)
        if token==t.hidden then return sealed end
        local full=token=="player" and name or t.roster[tonumber(token:match("(%d+)$"))]
        return full:match("^(%S+) (.*)$")
    end
    e.NameUtil={GetUnmodifiedUnitFullName=function(unit)
        local a,b=e.UnitNameUnmodified(unit)
        if a==sealed then return sealed end
        return a.." "..b
    end}
    function e.InCombatLockdown() return t.combat or false end
    function e.IsInGroup(cat)
        if cat==2 then return t.instance or false end
        return #t.roster>0
    end
    function e.GetNumGroupMembers() return #t.roster+(t.raid and 0 or 1) end
    function e.IsInRaid() return t.raid or false end
    e.C_FriendList={IsIgnored=function(who) return t.ignored==who end}
    e.C_ChatInfo={
        InChatMessagingLockdown=function() return t.lockdown or false end,
        RegisterAddonMessagePrefix=function(prefix)
            assert(prefix==tag)
            return t.registration or 0
        end,
        IsAddonMessagePrefixRegistered=function() return t.registered end,
        SendAddonMessage=function(prefix,body,route,target)
            assert(prefix==tag and #body<=240 and not body:find("[|%c ]"))
            assert(route=="WHISPER" and target or route==(t.raid and "RAID" or "PARTY") and not target
                or route=="CHANNEL" and t.channel and target==t.channel)
            if t.failure then return t.failure end
            t.sent[#t.sent+1]={prefix,body,route,name.."-Test",target}
            return 0
        end,
        SendChatMessage=function() error("No public chat") end,
    }
    function e.CreateFrame(kind)
        assert(kind=="Frame")
        return {RegisterEvent=function(_,ev) t.events[ev]=true return not t.noEvents end,
            SetScript=function(_,slot,fn) assert(slot=="OnEvent") t.event=fn end}
    end
    function F:Register() end
    function F:Init() end
    function F:Tick(fn) self.tick=fn end
    function C.Changed(event) t.changes[#t.changes+1]=event or "refresh" end
    function C.Listings() return t.rows end
    function C.Resolve(id,kind)
        if t.cold==id then return nil end
        if kind=="E" and id==999 then return "|Hspoof|h" end
        if kind=="E" and id==998 then return sealed end
        if kind=="E" and id<=500 or kind=="B" and id==7969 then return "Local "..kind..id end
    end
    for _,file in ipairs({"Messages","Social","Apps/CraftWire"}) do
        setfenv(assert(loadfile("iPeel/"..file..".lua")),e)("iPeel",P)
    end
    t.W=C.Wire
    function t:tick(seconds)
        now=now+(seconds or 0)
        F:tick(now)
    end
    function t:packet(body,from,route)
        self.event(nil,"CHAT_MSG_ADDON",tag,body,route or "WHISPER",from)
    end
    function t:deliver(to)
        local msg=table.remove(self.sent,1)
        assert(msg and (not msg[5] or msg[5]==to.name))
        assert(to.events.CHAT_MSG_ADDON)
        to.event(nil,"CHAT_MSG_ADDON",unpack(msg))
        return msg
    end
    return t
end
local function refuses(expected,success,reason)
    assert(success==false and expected==reason,tostring(reason))
end
local function pair(raid)
    local a,b=client(buyer,seller,raid),client(seller,buyer,raid)
    assert(not a.W.sharing and not a.W.active and not a.event and #a.sent==0)
    assert(#a.W.Offers()==0 and #a.W.Orders()==0 and #b.sent==0)
    assert(b.W.Share(true) and #b.sent==0 and b.W.ShareLeft()==600)
    assert(a.W.Find() and a.W.FindLeft()==15)
    assert(a.sent[1][3]==(raid and "RAID" or "PARTY"))
    refuses("cooldown",a.W.Find())
    return a,b
end
local function discover(raid)
    local a,b=pair(raid)
    local q=a:deliver(b)
    b:tick(.2)
    local ad=b:deliver(a)
    assert(ad[5]==buyer and #a.W.Offers()==4 and #b.W.Orders()==0)
    return a,b,q,ad
end

-- Query, consent, stale rates, forged responses, duplicates and denial.
local a,b,q,ad=discover()
local rows=a.W.Offers()
assert(rows[1].name=="Local E101" and rows[1].peer==seller and rows[1].own==0 and rows[1].stock==true)
assert(rows[2].stock==false and rows[2].own==999999999 and rows[4].stock==nil)
refuses("stale",a.W.Request(rows[2],true))
refuses("stale",a.W.Request(rows[4],true))
refuses("stale",a.W.Request({peer=seller,kind="B",id=7969,own=0},false))
assert(a.W.Request(rows[1],true))
refuses("busy",a.W.Request(rows[3],false))
local request=a.sent[1][2]
b:packet(request,other)
b:packet(request:gsub("555$","554"),buyer)
b:packet(request:gsub("555$","0555"),buyer)
b:packet(request,buyer,"PARTY")
b:packet(request,buyer.."-Foreign")
assert(#b.W.Orders()==0)
a:deliver(b)
local incoming=b.W.Orders()[1]
assert(incoming.incoming and incoming.price==555 and incoming.provided and incoming.peer==buyer)
assert(b.changes[#b.changes]=="incoming" and #b.sent==0)
refuses("stale",b.W.Answer({incoming=true},true))
b.rows[1].supplied=556
refuses("stale",b.W.Answer(incoming,true))
b.rows[1].supplied=555
b.rows[1].stock=false
refuses("stale",b.W.Answer(incoming,true))
b.rows[1].stock=true
b.failure=3
refuses("failed",b.W.Answer(incoming,true))
assert(incoming.state=="pending")
b.failure=nil
b:tick(1)
assert(b.W.Answer(incoming,true))
refuses("stale",b.W.Answer(incoming,false))
local reply=b.sent[1][2]
a:packet(reply,other)
a:packet(reply:gsub("555$","0"),seller)
a:packet(reply,seller,"PARTY")
assert(a.W.Orders()[1].state=="pending")
b:deliver(a)
assert(a.W.Orders()[1].state=="accepted" and a.changes[#a.changes]=="answer")
a:packet(reply:gsub("^A","D"),seller)
assert(a.W.Orders()[1].state=="accepted")
b:tick(3)
b:packet(request,buyer)
assert(#b.W.Orders()==1)
assert(a.W.Request(rows[3],true))
a:deliver(b)
assert(b.W.Orders()[1].price==0)
assert(b.W.Answer(b.W.Orders()[1],false))
b:deliver(a)
assert(a.W.Orders()[1].state=="declined")
b:packet(q[2],buyer,"PARTY")
b:tick(1)
assert(#b.sent==0)
a:tick(91)
assert(not a.W.searching and #a.W.Offers()==0)
refuses("stale",a.W.Request(rows[1],false))
a:tick(270)
assert(not a.W.active and #a.W.Orders()==0)
b:tick(240)
assert(not b.W.active and b.W.ShareLeft()==0)

-- Only an outstanding search admits offers. The event alone names the seller.
a,b=pair()
a:deliver(b)
b:tick(.2)
local valid=b.sent[1][2]
local header=assert(valid:match("^O:%d+:%d+:"))
local data="E101,0,555,y;"
for _,from in ipairs({buyer,"Not A Member",seller.."-Different","|Hseller|h","Forja",sealed}) do
    a:packet(valid,from)
end
a:packet(valid,seller,"RAID")
a:packet(valid,seller,"GUILD")
a:packet(valid,seller,sealed)
a:packet(sealed,seller)
a:packet(valid:gsub("^O:%d+:","O:0000000000000000:"),seller)
a:packet(valid:gsub(":%d+:E",":1111111111111111:E"),seller)
a.ignored=seller a:packet(valid,seller) a.ignored=nil
a.P.Phone.social.blocked[seller]=true a:packet(valid,seller) a.P.Phone.social.blocked[seller]=nil
a.disconnected="party1" a:packet(valid,seller) a.disconnected=nil
a.hostile="party1" a:packet(valid,seller) a.hostile=nil
assert(#a.W.Offers()==0 and #a.sent==0)
a:tick(1)
for _,bad in ipairs({"",";","E101,0,555,y","E101,0,555,y;;",data..data,data.."X;","E0,1,1,u;",
    "E01,1,2,u;","E101,00,1,u;","E101,2,-1,u;","E101,1,--,u;","E101,9999999999,0,y;",
    "E101,1,1,t;","E101,1,1,n;","E101,1,1,u;","E101,1,-,y;","B2147483648,0,1,y;",
    "B101,1,1,y;","E998,1,1,y;","E999,1,1,y;",
    "E101,0,1,|Hitem:1|h;",data..string.rep("E",240),data.."\0",data.."\n"}) do
    a:packet(header..bad,seller)
    assert(#a.W.Offers()==0,bad)
end
a:tick(1)
b:deliver(a)
a:packet(valid,seller)
assert(#a.W.Offers()==4)
assert(a.W.Request(a.W.Offers()[1],false))
a:deliver(b)
b.W.Share(false)
assert(not b.W.sharing and b.W.Orders()[1].state=="expired")
refuses("stale",b.W.Answer(b.W.Orders()[1],true))
a:tick(91)
assert(a.W.Orders()[1].state=="expired")
a.W.Stop()
assert(not a.W.active and #a.W.Orders()==0)

-- Route changes, hidden identities and power off revoke both permissions.
a,b=discover(true)
assert(a.W.Request(a.W.Offers()[2],false))
a:deliver(b)
b.roster[2]="New Tank"
b.event(nil,"GROUP_ROSTER_UPDATE")
assert(not b.W.active and #b.W.Orders()==0)
a.P.Phone.mode="off"
a:tick(2)
assert(not a.W.active and #a.W.Offers()==0)
a,b=discover()
a.hidden="party2"
assert(#a.W.Offers()==0 and not a.W.active)
b.event(nil,"PLAYER_REGEN_DISABLED")
assert(not b.W.sharing)
a,b=discover()
local saved=a.W.Offers()[1]
a.ignored=seller
a.event(nil,"IGNORELIST_UPDATE")
assert(#a.W.Offers()==0)
refuses("failed",a.W.Request(saved,false))
assert(#a.sent==0)
a.ignored=nil
a:tick(3)
assert(a.W.Request(saved,false))
b.rows[1].own=123
a:deliver(b)
assert(#b.W.Orders()==0 and #b.sent==0)
b.event(nil,"PLAYER_LEAVING_WORLD")
assert(not b.W.active)
a,b=pair()
a:deliver(b)
b.instance=true
b:tick(.2)
assert(#b.sent==0 and not b.W.active)
a.realm=44
a:tick(2)
assert(not a.W.active)

-- No fallback to guild, instance or public chat on errors.
a=client(buyer,seller)
a.instance=true refuses("group",a.W.Find()) a.instance=false
a.combat=true refuses("offline",a.W.Share(true)) a.combat=false
a.lockdown=true refuses("offline",a.W.Find()) a.lockdown=false
a.registration=2 refuses("offline",a.W.Find())
a.registration=1 refuses("offline",a.W.Find())
a.registered=true a.noEvents=true refuses("offline",a.W.Find()) a.noEvents=false
a.failure=8 refuses("failed",a.W.Find())
assert(not a.W.searching and #a.sent==0)
a.W.Stop() refuses("cooldown",a.W.Find())
a:tick(15)
a.roster={} refuses("group",a.W.Find())
a.roster={seller,seller} refuses("group",a.W.Find())
a.roster={seller} a.rows={}
refuses("empty",a.W.Share(true))
a.rows={{kind="E",id=111,own=-1}}
refuses("stale",a.W.Share(true))
for i=1,161 do a.rows[i]={kind="E",id=i,own=0} end
refuses("limit",a.W.Share(true))
assert(#a.sent==0)

-- A cold client cache recovers locally, without accepting names or sending.
a,b=pair()
a.cold=101
a:deliver(b)
b:tick(.25)
local cached=b:deliver(a)
assert(#a.W.Offers()==3 and a.W.partial)
a.cold=nil
a:tick(2)
assert(#a.W.Offers()==4 and not a.W.partial and #a.sent==0)
a:packet(cached[2],seller)
assert(#a.W.Offers()==4)
a:tick(92)
assert(#a.W.Offers()==0 and not a.W.partial)

-- Unrelated routes and unknown senders do not spend the intake budget.
-- An exact expected decision has separate capacity even during page bursts.
a,b=discover()
assert(a.W.Request(a.W.Offers()[1],true))
a:deliver(b)
assert(b.W.Answer(b.W.Orders()[1],true))
for i=1,30 do
    a:packet("Q:1","Not A Member","PARTY")
    a:packet("Q:1",seller,"GUILD")
    a:packet("O:1",seller)
end
b:deliver(a)
assert(a.W.Orders()[1].state=="accepted")

-- A wide catalog streams under a ceiling, and edits affect unsent pages.
a,b=pair()
b.rows={}
for i=1,200 do b.rows[i]={id=i,kind="E",own=999999999,supplied=999999999,stock=true} end
a:deliver(b)
b:tick(.2)
assert(#b.sent==1)
table.remove(b.rows,150)
b:tick(.2)
assert(#b.sent==1)
local pages=0
for i=1,70 do
    if #b.sent>0 then
        assert(#b.sent==1)
        b:deliver(a)
        pages=pages+1
    end
    b:tick(.6)
end
assert(pages>1 and pages<30 and #a.W.Offers()==160)
for _,r in ipairs(a.W.Offers()) do assert(r.id~=150) end
local stale=a.W.Offers()[1]
assert(a.W.Find())
refuses("stale",a.W.Request(stale,false))
a:deliver(b)
b:tick(.6)
assert(#b.sent==1)
b.W.Stop()
b:tick(8)
assert(#b.sent==1)
print("BonkBay wire OK: synthetic party, raid, consent, spoof rejection, expiry, transport failures and "..pages.." bounded pages")

-- Two ungrouped characters. Channel numbers differ on each end.
local market="iPeelBonkBay"
local function solo(name,peer,index)
    local t=client(name,peer)
    t.roster,t.joins,t.leaves={},0,0
    function t.env.GetChannelName(channel)
        assert(channel==market)
        return t.channel or 0,t.channel and (t.alias or market)
    end
    function t.env.JoinTemporaryChannel(channel)
        assert(channel==market)
        t.joins=t.joins+1
        if t.refuse then return false end
        if not t.delay then t.channel=index end
        return true
    end
    function t.env.LeaveChannelByName(channel)
        assert(channel==market)
        t.leaves,t.channel=t.leaves+1,nil
    end
    function t:channelPacket(body,from,id,label)
        t.event(nil,"CHAT_MSG_ADDON",tag,body,"CHANNEL",from,"",index,id,label)
    end
    refuses("group",t.W.Find())
    assert(not t.W.active and t.joins==0)
    return t
end
a,b=solo(buyer,seller,7),solo(seller,buyer,3)
assert(a.W.Join() and a.W.market and a.W.active and #a.sent==0)
b.delay=true
refuses("joining",b.W.Join())
refuses("joining",b.W.Share(true))
b.channel=3
b:tick(.2)
assert(b.W.market and not b.W.joining and b.joins==1 and b.W.MarketLeft()==600)
assert(b.W.Share(true) and #b.sent==0 and a.W.Find())
q=table.remove(a.sent,1)
assert(q[3]=="CHANNEL" and q[5]==7)
b:channelPacket(q[2],buyer,7,market)
b:channelPacket(q[2],buyer.."-Unknown",3,market)
b:channelPacket(q[2],buyer,3,"Trade")
b:channelPacket(q[2],buyer,0,"")
b:channelPacket(q[2],buyer,sealed,market)
b:packet(q[2],buyer)
b:tick(.2)
assert(#b.sent==0)
b:channelPacket(q[2],buyer.."-Test",3,"")
b:tick(.2)
local intro=table.remove(b.sent,1)
assert(intro[3]=="CHANNEL" and intro[5]==3 and intro[2]:match("^I:"))
b:tick(.6)
ad=table.remove(b.sent,1)
assert(ad[3]=="WHISPER" and ad[5]==buyer)
a:packet(intro[2],seller)
a:channelPacket(intro[2],seller,7,"General")
a:channelPacket(intro[2],seller,8,market)
a:channelPacket(intro[2],seller,0,nil)
a:channelPacket(intro[2],seller.."-Other",7,market)
a:packet(ad[2],seller)
assert(#a.W.Offers()==0)
a:channelPacket(intro[2],seller,0,market:lower())
a:packet(ad[2],other)
-- Valid timestamp, different offer pin.
a:packet(ad[2]:gsub(":(%d+)(%d):E",function(head,last) return ":"..head..((tonumber(last)+1)%10)..":E" end),seller)
a:channelPacket(ad[2],seller,7,market)
assert(#a.W.Offers()==0)
a:packet(ad[2],seller.."-Test")
assert(#a.W.Offers()==4 and a.W.Request(a.W.Offers()[1],true))
b:packet(a.sent[1][2],other)
assert(#b.W.Orders()==0)
a:deliver(b)
assert(b.W.Answer(b.W.Orders()[1],true))
a:packet(b.sent[1][2],other)
assert(a.W.Orders()[1].state=="pending")
b:deliver(a)
assert(a.W.Orders()[1].state=="accepted")
a.W.Stop() a.W.Stop()
assert(not a.W.market and a.leaves==1 and #a.W.Orders()==0 and not a.W.checkExit)
b:tick(600)
assert(not b.W.market and not b.W.active and b.leaves==1)
a=solo(buyer,seller,4)
a.channel=4
assert(a.W.Join() and a.joins==0)
a.event(nil,"PLAYER_REGEN_DISABLED")
assert(a.leaves==0 and a.channel==4 and not a.W.active and a.W.checkExit)
a.channel=nil
assert(a.W.Join())
a.event(nil,"PLAYER_LEAVING_WORLD")
assert(a.leaves==1 and not a.W.active)
a=solo(buyer,seller,4)
assert(a.W.Join())
a.channel=9
refuses("unavailable",a.W.Find())
assert(a.leaves==0 and not a.W.active and #a.sent==0 and a.W.checkExit)
a=solo(buyer,seller,4)
assert(a.W.Join() and a.W.Find() and a.events.CHAT_MSG_CHANNEL_NOTICE)
local function denied(label)
    a.event(nil,"CHAT_MSG_CHANNEL_NOTICE","NOT_ALLOWED_IN_CHANNEL","","","4. "..label,"","","",4,label)
end
denied("Unrelated")
assert(a.W.market)
denied(market)
assert(a.leaves==1 and not a.W.active and a.changes[#a.changes]=="unavailable")
a=solo(buyer,seller,4)
assert(a.W.Join())
a.failure=7
refuses("failed",a.W.Find())
assert(not a.W.searching and #a.sent==0)
a.lockdown=true
a:tick(2)
assert(not a.W.market and a.leaves==1)
a=solo(buyer,seller,4)
a.delay=true
refuses("joining",a.W.Join())
a:tick(8)
assert(not a.W.active and not a.W.joining and a.joins==1 and a.changes[#a.changes]=="unavailable")
assert(a.W.checkExit)
a.channel=4 -- server completed the join after cancellation
a:tick(2)
assert(a.W.checkExit and not a.W.active and #a.sent==0)
a=solo(buyer,seller,4)
assert(a.W.Join())
a.env.LeaveChannelByName=function() error("exit denied") end
a.W.Stop()
assert(a.W.checkExit and a.channel==4 and not a.W.active)
a=solo(buyer,seller,4)
a.refuse=true
refuses("unavailable",a.W.Join())
assert(not a.W.active and a.leaves==0)
for _,api in ipairs({"GetChannelName","JoinTemporaryChannel","LeaveChannelByName"}) do
    a=solo(buyer,seller,4)
    a.env[api]=nil
    refuses("unavailable",a.W.Join())
    assert(a.joins==0)
end
-- A direct shutdown, demo state or disabled HUD stops even within the
-- roster-check interval. A deliberately docked stall stays available.
for _,cause in ipairs({"active","hud","off","demo"}) do
    a=solo(buyer,seller,4)
    assert(a.W.Join() and a.W.Share(true))
    a.P.Phone.mode="dock"
    a:tick(.2)
    assert(a.W.sharing)
    if cause=="active" then a.P.Phone.active=false
    elseif cause=="hud" then a.P.db.hudEnabled=false
    elseif cause=="off" then a.P.Phone.mode="off"
    else a.P.demo=true end
    a:tick(.2)
    assert(not a.W.active and not a.W.sharing and a.leaves==1 and #a.sent==0)
end
-- Six valid 160-service streams overflow the global limit. Display only
-- admitted pages, signal partial results, clear the signal on a new query.
a=solo(buyer,seller,4)
assert(a.W.Join() and a.W.Find())
local qid=a.sent[1][2]:match("^Q:(%d+)$")
for n,from in ipairs({"Axe One","Axe Two","Axe Three","Axe Four","Axe Five","Axe Six"}) do
    a:tick(1.1)
    local sid=a.env.GetServerTime()..string.format("%06d",n)
    a:channelPacket("I:"..qid..":"..sid,from,4,market)
    for page=0,15 do
        local body="O:"..qid..":"..sid..":"
        for i=1,10 do body=body.."E"..(10*page+i)..",12,-,u;" end
        assert(#body<=240)
        a:packet(body,from)
    end
    assert(#a.W.Offers()==math.min(800,n*160) and a.W.truncated==(n==6))
end
a:tick(10)
assert(a.W.Find() and not a.W.truncated and #a.W.Offers()==0)
a,b=pair()
refuses("busy",a.W.Join())
print("BonkBay market OK: explicit temporary membership, exact-channel introductions, private offers, decisions and cleanup")
