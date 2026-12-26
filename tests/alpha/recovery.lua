-- Each case has a fresh mock client. No public chat or live client access.
return {
    {name="No start inferred from entry or elapsed time, ending stays closed",run=function(ui)
        fire("PLAYER_LOGIN")
        local phase
        C_PvP={GetActiveMatchState=function() return phase end}
        live=true
        fire("PLAYER_ENTERING_WORLD")
        assert(P:MatchPhase()==0 and not P:Call("help",5))
        fire("START_TIMER",0,3)
        advance(4)
        assert(P:MatchPhase()==0 and not P:Call("help",5))
        fire("PVP_MATCH_ACTIVE")
        assert(P:CallAvailability("help"))
        phase=4
        assert(not P:Call("help",5))
        phase=nil
        assert(not P:Call("help",5) and P:Budget()==2 and #ui.sends==0)
    end},
    {name="A different action discards a held Farm count and an inactive shortcut",run=function(ui)
        local phase=3
        C_PvP={GetActiveMatchState=function() return phase end}
        fire("PLAYER_LOGIN")
        live=true
        fire("PLAYER_ENTERING_WORLD")
        local b=P.board.maps.AB.points[5].quick[1]
        assert(b.action=="inc")
        ui.press(b)
        local q=P.picker
        q.input:SetText("12")
        q.exact:run("OnMouseDown","LeftButton")
        ui.press(P.board.support.heal)
        q.exact:run("OnMouseUp","LeftButton")
        q.exact:run("OnClick","LeftButton")
        assert(not q:IsVisible() and q.input:GetText()=="" and #ui.sends==1)
        phase=4
        fire("PVP_MATCH_STATE_CHANGED")
        b:run("OnClick","LeftButton")
        assert(not q:IsVisible() and P:Budget()==1 and #ui.sends==1)
    end},
    {name="A carrier confirmation expires on its own and the return clears the report",run=function(ui)
        C_PvP={GetActiveMatchState=function() return 3 end}
        fire("PLAYER_LOGIN")
        live,wsg,horde=true,true,false
        fire("PLAYER_ENTERING_WORLD")
        local tunnel=P.board.maps.WSG.points[2]
        ui.press(tunnel)
        assert(P:PendingCall())
        advance(3.1)
        assert(not P:PendingCall() and not P.board.message:GetText():find("Click again.",1,true))
        fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was picked up!")
        ui.press(tunnel)
        assert(#ui.sends==1 and P:LastSighting("efc"))
        fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was returned!")
        assert(not P:LastSighting("efc") and not P:PendingCall())
    end},
    {name="First recovered charge removes the refusal without a delayed retry",run=function(ui)
        fire("PLAYER_LOGIN")
        P:Preview("AB")
        local b=P.board.row[2]
        ui.press(b)
        advance(2)
        ui.press(b)
        ui.press(b)
        assert(P:Budget()==0 and P.board.message:GetText():find("Ready in",1,true))
        advance(3.2)
        assert(P:Budget()==1 and not P.board.message:GetText():find("Ready in",1,true))
        advance(2)
        assert(P:Budget()==2 and #ui.sends==0)
    end},
    {name="A tactical interruption preserves the live chain without counting the test",run=function(ui)
        local victim="Player-2-BB"
        function UnitGUID(unit) return unit=="player" and "Player-1-AA" or unit=="target" and victim end
        function UnitIsEnemy(_,unit) return unit=="target" end
        C_PvP={GetActiveMatchState=function() return 3 end}
        fire("PLAYER_LOGIN")
        live=true
        fire("PLAYER_ENTERING_WORLD")
        fire("PARTY_KILL","Player-1-AA",victim)
        assert(P.chain==1 and P.ko:IsShown())
        assert(P:SendBoardCall("help",5))
        assert(not P.ko:IsShown())
        advance(1)
        P:TestKO()
        victim="Player-3-CC"
        fire("PARTY_KILL","Player-1-AA",victim)
        assert(P.chain==2 and P:GetSession().kills==2 and #ui.sends==1)
    end}
}
