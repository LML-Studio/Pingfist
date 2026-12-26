-- The only destination is the in-memory chat spy in wow.lua.
local ui=...
local press=ui.press
local phase,icon=3,33
C_PvP={GetActiveMatchState=function() return phase end}
C_AreaPoiInfo={
    GetAreaPOIForMap=function() return {1} end,
    GetAreaPOIInfo=function() return {textureIndex=icon} end,
}
fire("PLAYER_LOGIN")
local h,q=P.board,P.picker
local function hold(b,fn,key)
    key=key or "LeftButton"
    b:run("OnMouseDown",key)
    fn()
    b:run("OnMouseUp",key)
    b:run("OnClick",key)
end
local function noCount()
    assert(not q:IsVisible() and q.input:GetText()=="" and q.out:GetText()=="" and not q.extra)
end
local function checkWait(n)
    assert(P:Budget()==n and h.stock:GetText()=="x"..n,h.stock:GetText())
    assert(not h.message:GetText():find("Ready in",1,true),h.message:GetText())
end

-- Simultaneous and staggered charges. A timer must not erase newer receipts.
P:Preview("AB")
local help=h.row[2]
press(help)
press(help)
press(help)
assert(h.message:GetText()=="Ready in 5.0s")
advance(5.3)
checkWait(2)
press(help)
advance(3)
press(help)
press(help)
advance(1)
assert(h.message:GetText()=="Ready in 1.0s" and h.stock:GetText()=="1.0s")
advance(1)
checkWait(1)
press(help)
press(help)
P:Feedback("A newer receipt")
advance(3)
checkWait(1)
assert(h.message:GetText()=="A newer receipt")
P:Close()
advance(2.1)
P:Open()
checkWait(2)
press(help)
press(help)
press(help)
P:Close()
advance(5.3)
P:Open()
checkWait(2)

-- The picker and parser share exactly one set of brackets and support choices.
for _,map in ipairs({"AB","DS","AV"}) do
    P:Preview(map)
    local point=map=="DS" and 3 or P.chosen
    P:Choose(point)
    local limit=map=="AV" and 40 or 15
    local third=map=="AB" and "5-10" or "6-9"
    local wrong=map=="AB" and "6-9" or "5-10"
    for _,value in ipairs({0,limit+1,100,"-1",1.5,wrong,"10++","1 - 2"}) do
        assert(not P:Call("inc",point,value) and P:Budget()==2)
    end
    for _,value in ipairs({-1,5,10,"3-5","1+"}) do
        assert(not P:Call("inc",point,1,value) and P:Budget()==2)
    end
    for _,value in ipairs({1,limit,"1-2","3-5",third,"10+"}) do
        assert(P:Describe("inc",point,value))
    end
    press(h.row[1])
    assert(q.bands[3].amount==third and q.limit:GetText()=="1-"..limit)
    press(q.allies["1-2"])
    q.input:SetText(tostring(limit+1))
    press(q.exact)
    assert(q:IsVisible() and P:Budget()==2)
    q.input:SetText(tostring(limit))
    assert(q.out:GetText():find("send 1–2!",1,true))
    q.allies[4]:run("OnEnter")
    assert(q.out:GetText():find("send 4!",1,true) and q.extra=="1-2")
    q.allies[4]:run("OnLeave")
    assert(q.out:GetText():find("send 1–2!",1,true))
    hold(q.exact,function() shift=true fire("MODIFIER_STATE_CHANGED") end)
    assert(q:IsVisible() and P:Budget()==2 and q.out:GetText():find("send 2!",1,true))
    press(q.exact)
    shift=false
    noCount()
    assert(h.message:GetText():find(limit.." incoming, send 2!",1,true))
    press(h.row[1])
    press(q.allies["1-2"])
    q.bands[3]:run("OnEnter")
    local expected=q.out:GetText()
    assert(expected:find("send 1–2!",1,true))
    press(q.bands[3])
    assert(P:Budget()==0 and h.message:GetText()==expected)
    noCount()
    advance(5.1)
end
assert(#ui.sends==0)

-- A live action supersedes an unfinished count, including gestures in flight.
for _,side in ipairs({false,true}) do
    live,wsg,horde,phase,icon=true,false,side,2,side and 35 or 33
    fire("PLAYER_ENTERING_WORLD")
    local quick=h.maps.AB.points[5].quick[1]
    assert(not quick:IsVisible() and h.row[1].action=="opening")
    quick:run("OnClick","LeftButton")
    noCount()
    phase=3
    fire("PVP_MATCH_ACTIVE")
    assert(quick:IsVisible() and quick.action=="inc")
    local n=#ui.sends
    phase=2
    press(quick)
    noCount()
    assert(P:Budget()==2 and #ui.sends==n)
    phase=3
    fire("PVP_MATCH_STATE_CHANGED")
    P:Refresh()
    for _,action in ipairs({"heal","dispel"}) do
        press(quick)
        q.input:SetText("12")
        local b=h.support[action]
        b:run("OnEnter")
        assert(h.message:GetText()==P:Describe(action))
        hold(q.exact,function() press(b) end)
        noCount()
        n=n+1
        assert(#ui.sends==n and ui.sends[n]=="SAY:"..P:Describe(action))
        b:run("OnLeave")
        assert(h.message:GetText()==P:Describe(action))
    end
    advance(5.1)
    hold(quick,function()
        icon=32
        fire("AREA_POIS_UPDATED")
        icon=side and 35 or 33
        fire("AREA_POIS_UPDATED")
    end)
    noCount()
    hold(quick,function() icon=32 fire("AREA_POIS_UPDATED") end)
    noCount()
    press(quick)
    q.input:SetText("12")
    hold(q.exact,function()
        icon=side and 35 or 33
        fire("AREA_POIS_UPDATED")
        press(quick)
        q.input:SetText("12")
    end)
    assert(#ui.sends==n and P:Budget()==2 and q:IsVisible())
    phase=4
    press(q.exact)
    noCount()
    fire("PVP_MATCH_STATE_CHANGED")
    assert(not quick:IsVisible() and not h.row[1]:IsVisible())
    quick:run("OnClick","LeftButton")
    noCount()
    assert(#ui.sends==n and P:Budget()==2)
end

local function flag(text)
    fire("CHAT_MSG_BG_SYSTEM_NEUTRAL",text)
end
-- A report is not a claim of possession. Each flag owns a separate age.
for _,side in ipairs({false,true}) do
    wsg,horde,phase=true,side,3
    fire("PLAYER_ENTERING_WORLD")
    advance(5.1)
    local pane=h.maps.WSG
    local tunnel,top=pane.points[side and 2 or 10],pane.points[side and 14 or 17]
    local our,their=side and "Horde" or "Alliance",side and "Alliance" or "Horde"
    local n=#ui.sends
    P.scores={alliance=1,horde=2,goal=3}
    P:Refresh()
    assert(h.score:GetText():find("LIVE") and h.score:GetText():find("A  1"))
    for _,key in ipairs({"LeftButton","RightButton"}) do
        press(tunnel,key)
        assert(h.message:GetText():find("Click again.",1,true))
        advance(3)
        assert(not h.message:GetText():find("Click again.",1,true) and not P:PendingCall())
    end
    press(tunnel)
    press(pane.direction)
    press(tunnel)
    assert(P.heading and #ui.sends==n and P:PendingCall())
    flag("The "..our.." flag was picked up!")
    flag("The "..their.." flag was picked up!")
    assert(not P:PendingCall() and not h.message:GetText():find("Click again.",1,true))
    assert(P:SetMessage("efc","Catch {position}!"))
    top:run("OnEnter")
    assert(h.message:GetText()=="Catch heading to our ToT!")
    assert(GameTooltip:GetText():find("Top of Tunnel",1,true))
    shift=true
    fire("MODIFIER_STATE_CHANGED")
    assert(h.message:GetText()=="Support our FC heading to our ToT!")
    shift=false
    press(top)
    assert(ui.sends[n+1]=="INSTANCE_CHAT:Catch heading to our ToT!")
    top:run("OnLeave")
    advance(2)
    press(pane.direction)
    press(tunnel,"RightButton")
    assert(ui.sends[n+2]=="INSTANCE_CHAT:Support our FC in our tunnel!")
    local efc,ffc=pane.carriers.efc,pane.carriers.ffc
    assert(efc.place:GetText()=="Our ToT" and efc.age:GetText():find("Heading  /  2s ago",1,true))
    assert(ffc.place:GetText()=="Our Tunnel" and ffc.age:GetText():find("Position  /  0s ago",1,true))
    flag("The "..their.." flag was dropped!")
    assert(ffc.place:GetText()=="" and ffc.state:GetText():find("Ground"))
    assert(efc.place:GetText()=="Our ToT" and h.place:GetText():find("ToT"))
    assert(not h.message:GetText():find("tunnel",1,true))
    advance(5.1)
    press(tunnel,"RightButton")
    assert(#ui.sends==n+2 and h.message:GetText()=="Flag on ground.")
    flag("The "..our.." flag was picked up!")
    assert(efc.place:GetText()=="" and not P:LastSighting("efc"))
    hold(top,function() flag("The "..our.." flag was returned!") end)
    assert(#ui.sends==n+2)
    flag("The "..their.." flag was picked up!")
    press(tunnel,"RightButton")
    advance(30)
    assert(not P:LastSighting("ffc") and ffc.place:GetText()=="" and not h.message:GetText():find("tunnel",1,true))
    flag("The "..our.." flag was picked up!")
    press(top)
    press(tunnel,"RightButton")
    flag("Someone captured the "..their.." flag!")
    assert(efc.place:GetText()=="" and ffc.place:GetText()=="")
    assert(efc.state:GetText():find("Base") and ffc.state:GetText():find("Base"))
    advance(5.1)
end
local n=#ui.sends
for _,locale in ipairs(P.languages) do
    P.locale=locale
    P:Preview("WSG")
    for _,action in ipairs({"efc","ffc"}) do
        for i in ipairs(P.nodes.WSG) do
            P.heading=false
            local position=P:Describe(action,i)
            P.heading=true
            local destination=P:Describe(action,i)
            assert(position and destination and destination~=position and #destination<=255)
            assert(destination:find(P:NodeName(i),1,true))
        end
    end
    P:Preview("AV")
    local message=P:Describe("inc",2,"6-9","1-2")
    assert(message:find("6–9",1,true) and message:find("1–2",1,true))
end
assert(#ui.sends==n and P:Budget()==2)
print("PASS #24, #25, #26, #29, #32 tactical UI, both teams, seven locales, phase and expiry guards")
