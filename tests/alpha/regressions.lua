-- Each scenario starts with a fresh, simulated client and describes the desired
-- outcome. No real chat calls are made, even when the preparation guard fails.
local cases = {}
local function test(name, run)
    cases[#cases+1] = {name = name, run = run}
end

test("A readable preparation phase outlasts an expired countdown", function(ui)
    fire("PLAYER_LOGIN")
    local phase = 2
    C_PvP = {GetActiveMatchState = function() return phase end}
    live = true
    fire("PLAYER_ENTERING_WORLD")
    assert(P.mapCode == "AB" and P.preparing and P.board.row[1].action == "opening")
    fire("START_TIMER", 0, 2)
    advance(2.1)
    local help = P.board.row[2]
    if help:IsVisible() and help.action == "help" then ui.press(help) end
    assert(P.preparing and P.board.row[1].action == "opening" and #ui.sends == 0,
        ("[#12] phase 2, HUD %s, mock chat %s"):format(P.board.score.text, ui.sends[1] or "empty"))
    assert(P.board.score.text:find("PREPARATION", 1, true) and not help:IsVisible())
    assert(not P:Call("help", 5) and #ui.sends == 0 and P:Budget() == 2, "Regular calls must wait for the start")
    ui.press(P.board.row[1])
    assert(#ui.sends == 1 and ui.sends[1]:find("1 Stables", 1, true), "A manual opening still works")
    fire("START_TIMER", 0, 30)
    phase = 3
    fire("PVP_MATCH_ACTIVE")
    assert(not P.preparing and P.board.row[1].action == "inc" and P.board.row[2].action == "help")
    assert(P.board.score.text:find("LIVE", 1, true) and not P:Call("opening") and P:Budget() == 1)
    ui.press(P.board.row[2])
    assert(#ui.sends == 2 and ui.sends[2]:find("HELP Farm", 1, true), "An intentional call should work after the start")

    advance(6)
    -- A click can beat the event that refreshes the board.
    phase = 1
    assert(not P.preparing and not P:Call("help", 5) and P:Budget() == 2 and #ui.sends == 2)
    fire("START_TIMER", 0, 1)
    advance(1.1)
    assert(P.preparing and P.board.row[1].action == "opening" and not P:Call("heal"))
    phase = 3
    assert(not P:Call("opening") and #ui.sends == 2)
    fire("PVP_MATCH_STATE_CHANGED")
    assert(not P.preparing and P.board.row[1].action == "inc")

    C_PvP = nil
    fire("START_TIMER", 0, 2)
    advance(1)
    assert(P.preparing and not P:Call("help", 5) and #ui.sends == 2)
    advance(1)
    assert(not P.preparing and P:MatchPhase()==0 and #ui.sends==2)
    assert(not P:Call("help",5) and #ui.sends==2 and P:Budget()==2)
    fire("PVP_MATCH_ACTIVE")
    assert(P:MatchPhase()==3 and #ui.sends==2)
    ui.press(P.board.row[2])
    assert(#ui.sends == 3, "An expired clock needs a real start signal, then a fresh click")
end)

test("Match completion does not display a stale losing score for a win", function()
    fire("PLAYER_LOGIN")
    local phase, alliance = 3, 1990
    C_PvP = {GetActiveMatchState = function() return phase end}
    function GetBattlefieldArenaFaction() return 1 end
    C_UIWidgetManager = {
        GetIconAndTextWidgetVisualizationInfo = function(id)
            local score = id == 1893 and alliance or 1998
            return {shownState = 1, text = score .. "/2000"}
        end
    }
    live = true
    fire("PLAYER_ENTERING_WORLD")
    assert(P.mapCode == "AB" and P.scores.alliance == 1990 and P.scores.horde == 1998)
    alliance, phase = 2000, 5
    fire("PVP_MATCH_COMPLETE", 1, 590)
    local label = P.board.score.text
    assert(P.completed and P.scores and P.scores.alliance == 2000 and P.scores.horde == 1998
        and label:find("MATCH OVER", 1, true) and label:find("2000", 1, true) and label:find("1998", 1, true),
        "[#15] Final widgets are 2000 / 1998, HUD shows " .. label)
    alliance = 0
    fire("PVP_MATCH_STATE_CHANGED")
    fire("UPDATE_BATTLEFIELD_SCORE")
    fire("PVP_MATCH_COMPLETE", 1, 590)
    for _ = 1, 10 do advance(1) end
    assert(P.board.score.text == label and P:GetStats("AB").wins == 1 and P:GetSession().wins == 1)

    -- The completion callback can also beat both the phase and the widget.
    live = false
    fire("PLAYER_ENTERING_WORLD")
    live, phase, alliance = true, 3, 1990
    fire("PLAYER_ENTERING_WORLD")
    assert(P.scores.alliance == 1990 and not P.completed)
    fire("PVP_MATCH_COMPLETE", 1, 610)
    assert(P.completed and not P.scores and not P.board.score.text:find("1990", 1, true))
    phase = 5
    fire("PVP_MATCH_STATE_CHANGED")
    fire("UPDATE_BATTLEFIELD_SCORE")
    assert(not P.scores and P.board.score.text:find("MATCH OVER", 1, true))
    alliance = 2000
    fire("UPDATE_UI_WIDGET", {widgetID = 1893})
    fire("PVP_MATCH_COMPLETE", 1, 610)
    fire("UPDATE_BATTLEFIELD_SCORE")
    assert(P.board.score.text == label and P:GetStats("AB").wins == 2 and P:GetSession().wins == 2)
end)

test("The remaining queue reappears when its companion invitation ends", function(ui)
    fire("PLAYER_LOGIN")
    local arathi, warsong = "queued", "queued"
    function GetBattlefieldStatus(i)
        if i == 1 then return arathi, "Arathi Basin" end
        if i == 2 then return warsong, "Warsong Gulch" end
        return "none"
    end
    local function update(a, w)
        arathi, warsong = a, w
        fire("UPDATE_BATTLEFIELD_STATUS")
    end
    update("queued", "queued")
    assert(P.db.queue and #P.queues == 2 and P.lobby:IsShown())
    update("queued", "confirm")
    assert(P.invited and not P.lobby:IsShown())
    update("queued", "none")
    for _ = 1, 10 do advance(1) end
    assert(not P.invited and #P.queues == 1 and P.queues[1].code == "AB")
    assert(P.lobby:IsShown(), "[#16] Arathi still queued, report hidden after decline")

    -- A timeout can be observed on the queue clock without a separate event.
    update("queued", "confirm")
    advance(10)
    assert(not P.lobby:IsShown())
    warsong = "none"
    advance(1)
    assert(P.lobby:IsShown() and P.lobby.tickets[1][1].text == "Arathi Basin")
    P.lobby:Hide()
    update("queued", "confirm")
    update("queued", "none")
    advance(1)
    assert(not P.lobby:IsShown(), "Respect a manual dismissal")

    P:ShowLobby()
    update("queued", "confirm")
    update("queued", "none")
    assert(P.lobby:IsShown(), "Manual reopening restores invitation recovery")
    update("queued", "confirm")
    P:Config()
    ui.press(P.config.switches.queue)
    update("queued", "none")
    assert(not P.db.queue and not P.lobby:IsShown(), "Disabling stats cancels a pending return")
    ui.press(P.config.switches.queue)
    P.config:Hide()
    assert(P.lobby:IsShown())
    update("queued", "confirm")
    update("queued", "active")
    assert(not P.lobby:IsShown(), "Accepting an invite takes priority before zoning")
    live, wsg = true, true
    fire("PLAYER_ENTERING_WORLD")
    update("queued", "none")
    assert(P.mapCode == "WSG" and not P.lobby:IsShown())
    live = false
    update("none", "none")
    assert(not P.lobby:IsShown())

    update("queued", "confirm")
    update("queued", "none")
    assert(not P.lobby:IsShown(), "Do not restore a report that was never visible")
    update("none", "none")
    update("queued", "queued")
    assert(P.lobby:IsShown())
    update("confirm", "confirm")
    update("queued", "confirm")
    assert(not P.lobby:IsShown(), "Wait until every invitation has cleared")
    update("queued", "none")
    assert(P.lobby:IsShown())
    update("confirm", "none")
    update("none", "none")
    assert(not P.lobby:IsShown() and #ui.sends == 0)
end)

return cases
