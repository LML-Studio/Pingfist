-- Exercise the portrait through real board gestures. Chat stays in wow.lua.
local ui=...
local press,sends=ui.press,ui.sends
local phase=3
C_PvP={GetActiveMatchState=function() return phase end}
fire("PLAYER_LOGIN")
local h,q,b=P.board,P.picker,P.balloon
local function quiet()
    assert(not b:IsShown() and not b.timeout and not b:GetScript("OnUpdate"),"Stale balloon")
    assert(not h.expression:IsShown() and not h.speaker:GetScript("OnUpdate"),"Stale expression")
end
local function spoken(text)
    assert(b:IsVisible() and b.kind=="call" and not b.mouse and not b.wheel)
    assert(b.line:GetText()==text,b.line:GetText().." / "..text)
end
local function sent(n,route,text)
    assert(#sends==n and sends[n]==route..":"..text,"Wrong number, channel or text")
    spoken(text)
end
local function rest()
    advance(5.3)
    quiet()
end

-- Each team has a different actor on every board. Sample the animated cel,
-- then check that the portrait is idle while the private bubble is readable.
local rows={WSG=0,AB=2,DS=4,AV=6}
local private="PRACTICE  /  NO CHAT"
for i,locale in ipairs(P.languages) do
    P.locale=locale
    horde=i%2==0
    fire("UPDATE_FACTION")
    for _,code in ipairs(P.order) do
        P:Preview(code)
        local button=code=="WSG" and h.maps.WSG.points[2] or h.row[2]
        button:run("OnEnter")
        quiet()
        press(button)
        local text=h.message:GetText()
        assert(text~="" and P:Budget()==1)
        spoken(text)
        assert(h.expression:IsShown() and not h.speaker.mouse and b.tag:GetText()==P.L(private))
        local cel=h.expression.tc
        assert(cel[3]*8==rows[code]+(horde and 1 or 0))
        advance(.18)
        assert(h.expression:IsShown() and h.expression.tc[1]~=cel[1] and h.expression.tc[3]==cel[3])
        h.support.dispel:run("OnEnter")
        assert(h.message:GetText()~=text)
        spoken(text)
        h.support.dispel:run("OnLeave")
        advance(1.4)
        assert(not h.expression:IsShown() and not h.speaker:GetScript("OnUpdate"))
        spoken(text)
        rest()
    end
end
P.locale,horde="enUS",false
fire("UPDATE_FACTION")
P:Preview("AB")
local help=h.row[2]
help:run("OnMouseDown","LeftButton")
assert(P:SetMessage("help","Support {site} now!"))
help:run("OnMouseUp","LeftButton")
help:run("OnClick","LeftButton")
assert(P:Budget()==2)
quiet()
press(h.row[1])
q.input:SetFocus()
q.input:SetText("12")
q.input:run("OnEnterPressed")
assert(q:IsVisible() and not q.input.focused and P:Budget()==2)
quiet()
press(q.allies[2])
press(q.exact)
spoken(P:Describe("inc",5,12,2))
assert(b.tag:GetText()==private)
-- A second call refreshes the timeout. A rejected third cannot overwrite it.
advance(1.5)
press(help)
local latest="Support Farm now!"
spoken(latest)
assert(h.expression:IsShown())
press(h.support.heal)
assert(h.message:GetText():find("Ready in",1,true))
spoken(latest)
advance(1.6)
spoken(latest)
rest()
assert(#sends==0 and P:Budget()==2)

-- Reduced motion and disabled impacts leave readable, still feedback.
for _,setting in ipairs({"reduce","impacts"}) do
    P.db[setting]=setting=="reduce"
    press(help)
    spoken(latest)
    assert(not h.expression:IsShown())
    rest()
    P:TestKO()
    assert(b.kind=="ko" and b:IsVisible() and not h.expression:IsShown())
    rest()
    P.db[setting]=setting=="impacts"
end
P.db.bubble=false
press(help)
assert(P:Budget()==1 and h.message:GetText()==latest and not b:IsShown())
rest()
P.db.bubble=true
press(help)
press(h.fold)
quiet()
press(P.dock)
quiet()
press(help)
P:Config() press(P.config.layout)
assert(not P.db.locked and P.ko:IsVisible())
quiet()
press(h.lock)
rest()
press(help)
P:Close()
quiet()
rest()
assert(#sends==0)

-- No attempt, rejected attempt and over-budget input must all stay silent.
live=true
fire("PLAYER_ENTERING_WORLD")
local send=SendChatMessage
SendChatMessage=nil
press(help)
quiet()
local attempts=0
function SendChatMessage() attempts=attempts+1 return false end
press(help)
quiet()
assert(attempts==1 and P:Budget()==1)
rest()
assert(attempts==1 and #sends==0)
SendChatMessage=send
local long=("好"):rep(85)
assert(P:SetMessage("heal",long))
press(h.support.heal)
sent(1,"SAY",long)
assert(#b.line:GetText()==255 and b.tag:GetText()~=private and b.line:GetHeight()>34)
local expanded=b:GetHeight()
press(help)
sent(2,"INSTANCE_CHAT",latest)
assert(b:GetHeight()<expanded,"Short requests must restore the compact bubble")
press(h.support.dispel)
sent(2,"INSTANCE_CHAT",latest)
rest()

-- Confirmation and its expiry are not speech. A new carrier cancels a held
-- click. A validated report starts speech exactly once in either direction.
wsg=true
fire("PLAYER_ENTERING_WORLD")
local tunnel=h.maps.WSG.points[2]
press(tunnel)
assert(P:PendingCall())
quiet()
advance(3.1)
assert(not P:PendingCall())
quiet()
tunnel:run("OnMouseDown","LeftButton")
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was picked up!")
tunnel:run("OnMouseUp","LeftButton")
tunnel:run("OnClick","LeftButton")
assert(#sends==2)
quiet()
press(tunnel)
sent(3,"INSTANCE_CHAT",P:Describe("efc",2))
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Horde flag was picked up!")
press(tunnel,"RightButton")
sent(4,"INSTANCE_CHAT",P:Describe("ffc",2))
rest()

-- Use the event path for real attribution. The K.O. keeps its mark and
-- streak, but cannot replace a tactical line or create another chat action.
local victim="Player-2-BB"
function UnitGUID(unit) return unit=="player" and "Player-1-AA" or unit=="target" and victim end
function UnitIsEnemy(_,unit) return unit=="target" end
fire("PARTY_KILL","Player-1-AA",victim)
assert(b.kind=="ko" and b:IsVisible() and h.expression:IsShown() and P.chain==1)
local first=h.expression.tc[1]
advance(.27)
assert(h.expression:IsShown() and h.expression.tc[1]~=first)
press(h.support.dispel)
local request=P:Describe("dispel")
sent(5,"SAY",request)
assert(not P.ko:IsShown() and P.chain==1)
advance(.4)
victim="Player-3-CC"
fire("PARTY_KILL","Player-1-AA",victim)
assert(P.ko:IsVisible() and P.chain==2 and P:GetSession().kills==2)
sent(5,"SAY",request)
advance(1.5)
sent(5,"SAY",request)
rest()
assert(#sends==5 and not P.ko:IsShown())

-- Other live boards route a leader's opener separately from active calls.
-- Leaving the battlefield must release speech immediately, even mid-pose.
horde=true
function IsInRaid(category) return category==LE_PARTY_CATEGORY_INSTANCE end
function UnitIsGroupLeader(unit) return unit=="player" end
for _,code in ipairs({"DS","AV"}) do
    function GetInstanceInfo() return P.mapNames[code],"pvp",nil,nil,nil,nil,nil,code=="DS" and 2997 or 30 end
    phase=2
    fire("PLAYER_ENTERING_WORLD")
    assert(P.mapCode==code and h.row[1].action=="opening")
    local n=#sends
    assert(not P.field:IsShown() and h.row[1].right)
    press(h.row[1],"RightButton")
    assert(P.messages:IsShown() and P.messages.id==code.."H" and #sends==n)
    P.messages:Hide()
    press(h.row[1])
    sent(n+1,"RAID_WARNING",P:Describe("opening"))
    phase=3
    fire("PVP_MATCH_ACTIVE")
    local button=code=="DS" and h.maps.DS.points[5] or h.row[5]
    if code=="DS" then
        assert(h.row[1].action=="mid" and not h.row[2]:IsShown() and not h.row[3]:IsShown())
        assert(button.action=="mid" and button.tip(button)==P:Describe("mid",5))
    end
    press(button)
    sent(n+2,"INSTANCE_CHAT",P:Describe(button.action,P.chosen))
    assert(h.expression:IsShown())
    fire("PLAYER_LEAVING_WORLD")
    quiet()
    rest()
    assert(#sends==n+2)
end
-- Each face must address the exact cel row for its portrait. Check against
-- known coordinates rather than just checking that an overlay exists.
live=false
fire("PLAYER_ENTERING_WORLD")
for row,key in ipairs({"WSGA","WSGH","ABA","ABH","DSA","DSH","AVA","AVH"}) do
    P.horde=key:sub(-1)=="H"
    P:Preview(key:sub(1,-2))
    assert(h.portrait.file:find(key..".tga",1,true))
    assert(P:SendBoardCall("heal"))
    local seen={}
    for i=1,25 do
        if h.expression:IsShown() then
            local tc=h.expression.tc
            assert(tc[3]==(row-1)/8 and tc[4]==row/8)
            seen[tc[1]]=true
        end
        advance(.05)
    end
    assert(seen[0] and seen[.25] and seen[.5] and seen[.75])
    assert(not h.expression:IsShown() and not h.speaker:GetScript("OnUpdate"))
    assert(b.kind=="call" and b:IsVisible())
    rest()
    P:TestKO()
    advance(.36)
    assert(h.expression.tc[1]==.75 and h.expression.tc[3]==(row-1)/8)
    rest()
end
print("PASS portrait speech, private previews, four maps, seven locales, chat, K.O. priority and cleanup")
