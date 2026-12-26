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
    assert(not P:Call("help", 5) and #ui.sends == 0, "Regular calls must wait for the start")
    phase = 3
    fire("PVP_MATCH_ACTIVE")
    assert(not P.preparing and P.board.row[2].action == "help")
    ui.press(P.board.row[2])
    assert(#ui.sends == 1, "An intentional call should work after the start")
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
    fire("PVP_MATCH_STATE_CHANGED")
    fire("UPDATE_BATTLEFIELD_SCORE")
    for _ = 1, 10 do advance(1) end
    assert(P.completed and P:GetStats("AB").wins == 1)
    local label = P.board.score.text
    assert(not label:find("1990", 1, true) and (not P.scores or P.scores.alliance == 2000),
        "[#15] Final widgets are 2000 / 1998, HUD shows " .. label)
end)

test("The remaining queue reappears when its companion invitation ends", function()
    fire("PLAYER_LOGIN")
    local warsong = "queued"
    function GetBattlefieldStatus(i)
        if i == 1 then return "queued", "Arathi Basin" end
        if i == 2 then return warsong, "Warsong Gulch" end
        return "none"
    end
    fire("UPDATE_BATTLEFIELD_STATUS")
    assert(P.db.queue and #P.queues == 2 and P.lobby:IsShown())
    warsong = "confirm"
    fire("UPDATE_BATTLEFIELD_STATUS")
    assert(P.invited and not P.lobby:IsShown())
    warsong = "none"
    fire("UPDATE_BATTLEFIELD_STATUS")
    for _ = 1, 10 do advance(1) end
    assert(not P.invited and #P.queues == 1 and P.queues[1].code == "AB")
    assert(P.lobby:IsShown(), "[#16] Arathi still queued, report hidden, dismissed=" .. tostring(P.dismissed))
    P.lobby:Hide()
    fire("UPDATE_BATTLEFIELD_STATUS")
    advance(1)
    assert(not P.lobby:IsShown(), "Respect a manual dismissal")
end)

return cases
