-- Offline #53. Exercise Match through the full phone, using one fictional
-- friend, an in-memory logged transport, and no native game API.
local ui=dofile("tests/alpha/wow.lua")
local sent,whispers,invites={},{},{}
local name,sid="Test Ally","1700000000100000"
local online=true
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function UnitRace() return "Gnome","Gnome" end
function UnitSex() return 2 end
function UnitName(unit) return unit=="player" and "Test Scout" or name end
function UnitFullName(unit) return UnitName(unit),"Sandbox" end
function UnitClass() return "Priest","PRIEST" end
function UnitLevel() return 60 end
function GetRealmID() return 50 end
function GetNormalizedRealmName() return "Sandbox" end
function GetCurrentRegion() return 1 end
function IsInGuild() return false end
function IsInGroup() return false end
function IsInRaid() return false end
function GetNumGroupMembers() return 0 end
MAX_PARTY_MEMBERS=4
C_FriendList={
    IsIgnored=function() return false end,
    GetNumFriends=function() return 1 end,
    GetFriendInfoByIndex=function() return {name=name,level=60,connected=online} end,
}
C_ChatInfo={
    InChatMessagingLockdown=function() return false end,
    RegisterAddonMessagePrefix=function() return 0 end,
    SendAddonMessageLogged=function(prefix,data,route,target)
        assert(prefix=="iPeelPvP1" and route=="WHISPER" and target==name)
        sent[#sent+1]=data:sub(1,1)
        return 0
    end,
    SendChatMessage=function(text,route,_,target)
        assert(route=="WHISPER" and target==name)
        whispers[#whispers+1]=text
    end
}
C_PartyInfo={CanInvite=function() return true end,InviteUnit=function(who) invites[#invites+1]=who end}
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:match("^(%w+%.lua)")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
local F,S=P.Phone,P.Phone.social
local function find(label,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() and b.caption:GetText()==label and (not y or -b.point[5]==y) then return b end
    end
end
local function press(label,y)
    local b=assert(find(label,y),label)
    ui.press(b)
end
local function offer(op)
    local data=op=="L" and S.id or "PRIEST:60:1:0:Flag runner"
    local msg=table.concat({op,GetServerTime(),1,50,"Alliance",sid,data},":")
    fire("CHAT_MSG_ADDON_LOGGED","iPeelPvP1",msg,"WHISPER",name.."-Sandbox")
end
local function selectKey(label)
    local b=assert(find(label),label)
    for i=1,F.pool.Button.used do
        Pingfist_FieldKey("NEXT")
        if F.pool.Button[F.current]==b then return end
    end
    error("Could not select "..label)
end
F:Open("match")
offer("Q")
assert(not S.visible and not S.peers[name] and #sent==0)
press("Turn on Match")
offer("Q")
advance(1)
assert(S.peers[name] and #sent==0 and #invites==0 and #whispers==0)

local failures={}
local function check(ok,what)
    print(ok and "PASS" or "FAIL",what)
    if not ok then failures[#failures+1]=what end
end

-- Browsing and keyboard focus must not imply a Like.
press("",120)
press("",377)
press("Back to profile")
selectKey("Like")
combat=true
fire("PLAYER_REGEN_DISABLED")
combat=false
fire("PLAYER_REGEN_ENABLED")
Pingfist_FieldKey("USE")
selectKey("Like")
advance(8.1)
Pingfist_FieldKey("USE")
check(#sent==0 and not S.peers[name].mine and not S.matches[name],"album, combat and expired keyboard selection stay private")
selectKey("Like")
Pingfist_FieldKey("USE")
assert(table.concat(sent)=="PL" and not S.matches[name])
offer("L")
advance(1)
assert(S.matches[name] and #invites==0 and #whispers==0)
press("Want to duo?")
advance(1)
local box=S.editing
function GetCurrentKeyBoardFocus() if box:HasFocus() then return box end end
Pingfist_FieldKey("FOCUS")
assert(box:HasFocus())
box:SetText("Ready?")
box:run("OnTextChanged",true)
Pingfist_FieldKey("NEXT")
assert(not F.current)
box:run("OnEnterPressed")
check(#whispers==2 and whispers[1]=="Want to duo?" and whispers[2]=="Ready?" and #invites==0,
    "mutual Like, phrase and Enter never invite")

-- Preserve an actual row, including the offset inside its bubble.
local function rowY(text)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:GetText()==text then return t.messageY-F.messageScroll.position end
    end
    error("Expected "..text)
end
local function reply(n) fire("CHAT_MSG_WHISPER","Line "..n,name) end
for i=3,10 do reply(i) end
local pane=F.messageScroll
assert(pane.position==pane.max and pane.max>0)
pane:move(0,true)
pane:move(rowY("Line 3")-14,true)
local before=rowY("Line 3")
reply(11)
check(rowY("Line 3")==before,"incoming whisper keeps the visible line and offset")
for i=12,20 do reply(i) end
pane:move(0,true)
pane:move(rowY("Line 6")-14,true)
before=rowY("Line 6")
reply(21)
check(rowY("Line 6")==before,"rolling 20-line cap keeps the surviving visible line")
pane:move(pane.max,true)
reply(22)
assert(pane.position==pane.max)

-- Eligibility can change while the highlighted button is still on screen.
selectKey("Invite")
online=false
Pingfist_FieldKey("USE")
online=true
selectKey("Invite")
C_PartyInfo.CanInvite=function() return nil end
Pingfist_FieldKey("USE")
assert(#invites==0 and not next(S.pending))
C_PartyInfo.CanInvite=function() return true end
selectKey("Invite")
Pingfist_FieldKey("USE")
assert(#invites==1 and invites[1]==name and S.pending[name])
press("Release hold")
check(#invites==1 and not next(S.pending),"only the explicit eligible Invite reserves a place")

-- Simulate a packet just after expiry, before the cleanup callback.
local clock=GetTime
local offset=S.peers[name].untilTime-clock()+.01
GetTime=function() return clock()+offset end
assert(not S.Live(name))
offer("Q")
local card=assert(S.Live(name))
check(not S.matches[name] and not card.mine and not card.theirs and not S.threads["match:"..name]
    and table.concat(sent)=="PL","an expired direct card cannot renew old consent or its conversation")

-- Right-button down/up can reach scripts independently of OnClick.
S.Hide()
F:Open("match")
press("Turn on Match")
offer("Q")
advance(1)
local hit=assert(find("",377))
local n=#sent
ui.cursor(100,100)
hit:run("OnMouseDown","RightButton")
ui.cursor(200,100)
hit:run("OnMouseUp","RightButton")
check(#sent==n and not S.peers[name].mine,"secondary mouse drag across the bio cannot share or Like")
F:Off()
F:Home()
advance(1)
check(not S.visible and not next(S.peers),"power off stops discovery even when reopened before the ticker")
assert(#failures==0,table.concat(failures," / "))
print("PASS #53 Match and invitation boundaries on a simulated phone")
