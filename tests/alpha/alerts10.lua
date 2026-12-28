-- Fresh simulated client, memory-only chat and logged addon traffic.
local ui=...
local out,audio,sends={},ui.audio,ui.sends
local phase,locked,inGroup,raid=3,false,true,true
local prefix,fail,restricted
local secret=setmetatable({},{
    __tostring=function() error("secret text") end,
    __index=function() error("secret field") end,
})
function issecretvalue(v) return rawequal(v,secret) end
function canaccessvalue(v) return not rawequal(v,restricted) or restricted==nil end
function GetServerTime() return 1820000000+math.floor(GetTime()) end
function IsInGroup(category) return inGroup and category==LE_PARTY_CATEGORY_INSTANCE end
function IsInRaid(category) return raid end
function GetNumGroupMembers() return raid and 7 or 3 end
function GetNormalizedRealmName() return "Home" end
local roster={
    player={"Rowan","Home"},raid1={"Rowan","Home"},raid2={"June","Home"},
    raid3={"June","Blue Sky"},raid4={"Jet","Home"},raid5={"Ace","Home"},
    raid6={"Other",secret},raid7={secret,"Home"},party1={"Mia",""},party2={"June","Blue Sky"},
}
function UnitFullName(unit)
    if roster[unit] then return unpack(roster[unit]) end
end
local ignored
C_FriendList={IsIgnored=function(token) return ignored==token end}
C_PvP={GetActiveMatchState=function() return phase end}
C_ChatInfo={
    RegisterAddonMessagePrefix=function(s) assert(not prefix and #s<=16) prefix=s return 0 end,
    InChatMessagingLockdown=function() return locked end,
    SendAddonMessageLogged=function(tag,text,channel,target)
        assert(tag==prefix and channel=="INSTANCE_CHAT" and target==nil and #text+#tag+1<=255)
        out[#out+1]=text
        if fail=="error" then error("rejected") end
        return fail or 0
    end,
}
local function emit(packet,sender,channel,tag)
    fire("CHAT_MSG_ADDON_LOGGED",tag or prefix,packet,channel or "INSTANCE_CHAT",sender or "June-Home")
end
local function packet(id,action,line,code,at,part)
    return table.concat({code or "AB",action or "attack",at or GetServerTime(),id,part or 0,line or "Attack Mine!"},":")
end
fire("PLAYER_LOGIN")
local f=P.alert
assert(f.ready and f.mouse==false and not f:IsShown() and P.db.alerts)
P:InitAlerts()
P:Preview("AB")
assert(P:SendBoardCall("attack",4))
emit(packet(10))
assert(not f:IsShown() and #out==0 and #sends==0)
advance(6)
local budget=P:Budget()
assert(P:TestAlert())
assert(f:IsVisible() and f.tag:GetText()=="ALERT TEST" and P:Budget()==budget and #out==0 and #sends==0)
assert(f.point[1]=="TOP" and f.point[2]==P.board and f.point[3]=="BOTTOM")
advance(.6)
assert(not f:GetScript("OnUpdate"))
advance(f.life-.8)
advance(.1)
assert(f.alpha<1 and f.alpha>0)
advance(6)
assert(not f:IsShown() and not f.timeout and not f.fade and not f:GetScript("OnUpdate"))

live=true
fire("PLAYER_ENTERING_WORLD")
assert(P:SetMessage("attack","Take {site} now!"))
local ok,text=P:SendBoardCall("attack",4)
assert(ok and text=="Take Mine now!" and sends[1]=="INSTANCE_CHAT:"..text and #out==1)
local msg=out[1]
emit(msg,"Rowan")
emit(msg,"Rowan-Home")
emit(msg,"June-Far")
emit(msg,"Other-Home")
emit(msg,"Stranger")
emit(msg,"June","RAID")
emit(msg,"June","WHISPER")
emit(msg,"June","INSTANCE_CHAT","WrongPrefix")
fire("CHAT_MSG_ADDON",prefix,msg,"INSTANCE_CHAT","June-Home")
ignored="raid2"
emit(msg)
ignored=nil
assert(not f:IsShown())
local played=#audio
emit(msg)
assert(f:IsVisible() and f.tag:GetText()=="TEAM CALL   /   June" and f.line:GetText()==text)
assert(#sends==1 and #out==1 and #audio==played and P:Budget()==1)
assert(f:GetScript("OnUpdate") and f.flash:IsShown())
advance(.6)
assert(not f.flash:IsShown())
local start=f.start
emit(msg,"June")
assert(f.start==start and #audio==played)
assert(P:SendBoardCall("heal") and sends[2]:match("^SAY:"))
assert(not P:SendBoardCall("help",5) and #out==1)
P:ClearAlert()
advance(6)
assert(P:SendBoardCall("dispel") and sends[3]:match("^SAY:") and #out==1)
advance(6)

-- Neither payloads nor their sender labels may contain UI markup, macro
-- input, hidden direction changes, malformed UTF-8 or secret values.
played=#audio
emit(msg)
for _,s in ipairs({"", " ", " /leave", "abc\nx", "|Ticon|t", "{rt8}", "bad\0packet",
    "\226\128\174", "\226\128\148", "x\255", "\237\160\128", ("x"):rep(220)}) do
    emit(packet(20,"attack",s))
end
emit(secret)
emit(packet(20),secret)
emit(packet(20),"June",secret)
emit(packet(20),"June","INSTANCE_CHAT",secret)
emit(packet(20,"opening"))
emit(packet(20,"heal"))
emit(packet(20,"attack",nil,"AV"))
emit(packet(20,"efc"))
emit(packet(20,nil,nil,nil,GetServerTime()+99))
restricted="June-Home"
emit(packet(20))
restricted=nil
locked=true
emit(packet(20))
assert(P:SendBoardCall("clear",5) and #out==1)
locked=false
P.db.alerts=false
emit(packet(20))
assert(P:SendBoardCall("attack",4) and #out==1)
P.db.alerts=true
inGroup=false
emit(packet(20))
inGroup=true
phase=2
emit(packet(20))
phase=3
assert(not f:IsShown() and #sends==5)
advance(6)

-- A receiving instance produces no ordinary chat or addon response.
-- One teammate can supply two calls per five seconds. Five alerts is
-- the rolling team ceiling, and the horn has its own single shared gate.
played=#audio
P.db.reduce=true
emit(packet(21))
assert(f:IsVisible() and not f.flash:IsShown() and not f:GetScript("OnUpdate"))
assert(audio[#audio]==P.media.."Warhorn.ogg" and #audio==played+1)
emit(packet(22,"help","Help!"))
emit(packet(23,"attack","Third"))
assert(f.line:GetText()=="Help!")
emit(packet(24,"attack","Across realms"),"June-BlueSky")
assert(f.line:GetText()=="Across realms")
emit(packet(25,"clear","Clear!"),"Jet")
emit(packet(26,"attack","Latest"),"Jet")
emit(packet(27,"help","Over budget"),"Ace")
assert(f.line:GetText()=="Latest" and #audio==played+1 and #out==1 and #sends==5)
advance(6)
assert(not f:IsVisible() and #audio==played+1)

-- Real custom text across the packet boundary. An incomplete transfer
-- never displays or consumes a sound slot. No timer retries it.
local custom=string.rep("é",104).."传令{site}立即出发!"
assert(P:SetMessage("attack",custom))
local sent,line=P:SendBoardCall("attack",4)
assert(sent and #line>210 and #out==3)
local first,second=out[2],out[3]
assert(P.PlainCallText(first) and P.PlainCallText(second))
emit(second)
emit(first)
emit(second,"Jet")
assert(not f:IsShown())
emit(second)
assert(f:IsShown() and f.line:GetText()==line and #sends==6 and #out==3)
assert(f.line.font=="Fonts\\ARKai_T.ttf")
P:Collapse(true)
emit(packet(30))
assert(not f:IsShown() and not f.timeout and not f:GetScript("OnUpdate"))
P:Collapse(false)
emit(first)
emit(second)
assert(not f:IsShown())
advance(6)
for _,rc in ipairs({11,"error",secret}) do
    fail=rc
    local n=#out
    assert(P:SendBoardCall("attack",4) and #out==n+1)
    advance(6)
    assert(#out==n+1)
end
fail=nil
phase=2
function UnitIsGroupLeader() return true end
local allowed,opening,where=P:SendBoardCall("opening")
assert(allowed and where=="RAID_WARNING" and #out==7)
emit(out[7])
assert(f:IsVisible() and f.line:GetText()==opening)
phase=3
fire("PVP_MATCH_ACTIVE")
assert(not f:IsShown())
emit(out[7])
assert(not f:IsShown())
advance(6)
raid=false
emit(packet(31),"Jet")
assert(not f:IsShown())
emit(packet(32),"Mia")
assert(f:IsVisible() and f.tag:GetText():find("Mia"))
assert(f.line.font==P.font)
P:ClearAlert()
advance(6)
emit(packet(33,"attack",string.rep("a",210),nil,nil,1),"Mia")
advance(2.1)
emit(packet(33,"attack","no longer current",nil,GetServerTime()-2,2),"Mia")
assert(not f:IsShown())
emit(packet(34,"attack","Атакуем шахту!"),"Mia")
assert(f:IsVisible() and f.line.font=="Fonts\\FRIZQT___CYR.TTF")
emit(packet(35,"help","도와주세요!"),"Mia")
assert(f:IsVisible() and f.line.font=="Fonts\\2002.ttf")
fire("PLAYER_LEAVING_WORLD")
assert(not f:IsShown() and not f.timeout)
emit(packet(33),"Mia")
assert(not f:IsShown())
assert(#sends==10 and #out==7)

-- Warsong needs a confirmed sighting, including when using the real
-- left and right mouse gestures. Preview and copy changes cost no chat.
advance(7)
wsg=true
fire("PLAYER_ENTERING_WORLD")
local tunnel=P.board.maps.WSG.points[2]
ui.press(tunnel)
assert(P:PendingCall() and #out==7 and #sends==10)
ui.press(tunnel)
assert(#out==8 and #sends==11 and out[8]:match("^WSG:efc:"))
emit(out[8],"Mia")
assert(f:IsShown() and f.line:GetText()==P:Describe("efc",2))
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Horde flag was picked up!")
ui.press(tunnel,"RightButton")
assert(#out==9 and #sends==12 and out[9]:match("^WSG:ffc:"))
emit(out[9],"Mia")
assert(f.line:GetText()==P:Describe("ffc",2))

-- Forever's address helper preserves a surname independently of the realm.
-- The same first name on a different server must never validate a packet.
P:ClearAlert()
advance(6)
LE_REALM_RELATION_SAME=1
local address={player="Rowan Elm",party1="Mia Rose",party2="Mia Thorn"}
NameUtil={GetUnmodifiedUnitFullName=function(unit) return address[unit] end}
function UnitRealmRelationship(unit) return unit=="party2" and 3 or 1 end
local sighting=packet(42,"efc","Enemy in tunnel","WSG")
for _,name in ipairs({"Mia","Mia Thorn","Mia Thorn-Home","Mia Rose-Far","Rowan Elm","Mia-Rose"}) do
    emit(sighting,name)
    assert(not f:IsShown(),name)
end
address.party1=secret
emit(sighting,"Mia Rose-Home")
assert(not f:IsShown())
address.party1="Mia Rose"
address.player=secret
emit(sighting,"Mia Rose-Home")
assert(not f:IsShown())
address.player="Rowan Elm"
ignored="party1"
emit(sighting,"Mia Rose-Home")
assert(not f:IsShown())
ignored=nil
emit(sighting,"Mia Rose-Home")
assert(f:IsShown() and f.tag:GetText():find("Mia Rose") and f.line:GetText()=="Enemy in tunnel")
NameUtil,UnitRealmRelationship,LE_REALM_RELATION_SAME=nil,nil,nil
phase=5
fire("PVP_MATCH_COMPLETE")
assert(not f:IsShown())
emit(out[8],"June-BlueSky")
assert(not f:IsShown() and #out==9 and #sends==12)

-- The private test remains available without an addon-message API.
C_ChatInfo=nil
P:Preview("AB")
SlashCmdList.PINGFIST("alert")
assert(f:IsVisible() and f.tag:GetText()=="ALERT TEST" and #out==9 and #sends==12)
P:Place(P.board,0,-800)
assert(P:TestAlert() and f.point[1]=="BOTTOM" and f.point[3]=="TOP")
P:SetLocked(false)
assert(not f:IsShown() and not f.timeout and not f.fade and not P:TestAlert())
print("PASS instance ally alerts, sender identity, shared audio, private test, blocked calls and lifecycle")
