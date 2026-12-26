-- Exercise changes that can happen between two deliberate inputs.
local function farm(ui)
    fire("PLAYER_LOGIN")
    local icon = 33
    C_PvP = {GetActiveMatchState = function() return 3 end}
    C_AreaPoiInfo = {
        GetAreaPOIForMap = function() return {1} end,
        GetAreaPOIInfo = function() return {textureIndex = icon} end,
    }
    live = true
    fire("PLAYER_ENTERING_WORLD")
    assert(P.mapCode == "AB" and P.chosen == 5 and P:Control(5) == "allied")
    local picker, exact = P.picker
    for _, frame in ipairs(ui.frames) do
        if frame.parent == picker and frame.title and frame.title.text == "CALL EXACT" then
            exact = frame
        end
    end
    local message = "Farm - 12 incoming, send 2!"
    local function enterCount()
        ui.press(P.board.row[1])
        assert(picker:IsVisible() and picker.input:GetText() == "" and picker.extra == 0)
        ui.press(picker.allies[2])
        picker.input:SetText("12")
        assert(exact:IsVisible() and picker.out.text == message and #ui.sends == 0)
    end
    local function cleared()
        assert(not picker:IsVisible() and picker.out:GetText() == "" and picker.input:GetText() == "",
            "[#13] Old count or preview survived a cancelled selection")
        assert(not picker.extra and not picker.hover and not picker.selected and not picker.owner)
        assert(#ui.sends == 0 and P:Budget() == 2, "A cancelled count cannot request chat or spend a slot")
    end
    enterCount()
    fire("AREA_POIS_UPDATED")
    assert(picker:IsVisible() and picker.out.text == message, "Unchanged Farm should keep its count")
    exact:run("OnMouseDown", "LeftButton")
    icon = 35
    fire("AREA_POIS_UPDATED")
    assert(P:Control(5) == "enemy" and P.board.row[1].action == "attack")
    cleared()
    exact:run("OnMouseUp", "LeftButton")
    exact:run("OnClick", "LeftButton")
    cleared()

    icon = 33
    fire("AREA_POIS_UPDATED")
    assert(P:Control(5) == "allied" and P.board.row[1].action == "inc")
    cleared()
    -- Both contested and allied Farm allow INC. Either change needs fresh input.
    for _, nextIcon in ipairs({32, 33}) do
        enterCount()
        icon = nextIcon
        fire("AREA_POIS_UPDATED")
        assert(P.board.row[1].action == "inc")
        cleared()
    end
    enterCount()
    ui.press(P.board.maps.AB.points[1])
    cleared()
    ui.press(P.board.maps.AB.points[5])
    enterCount()
    picker:Hide()
    cleared()
    enterCount()
    icon = 32 -- The click can beat the POI event.
    ui.press(exact)
    assert(P:Control(5) == "fight")
    cleared()
    icon = 33
    fire("AREA_POIS_UPDATED")
    enterCount()
    ui.press(exact)
    assert(#ui.sends == 1 and ui.sends[1] == "INSTANCE_CHAT:" .. message)
end

local function warsong(ui)
    fire("PLAYER_LOGIN")
    C_PvP = {GetActiveMatchState = function() return 3 end}
    live, wsg = true, true
    for _, side in ipairs({false, true}) do
        for _, right in ipairs({false, true}) do
            horde = side
            fire("PLAYER_ENTERING_WORLD")
            advance(5.1)
            local action = right and "ffc" or "efc"
            local button = right and "RightButton" or "LeftButton"
            local prompt = right and "Our FC seen? Click again." or "EFC seen? Click again."
            local message = right and "Support our FC on our ramp!" or "EFC on our ramp!"
            local owner = side == right and "Alliance" or "Horde"
            local ramp = P.board.maps.WSG.points[side and 3 or 9]
            local sent = #ui.sends
            local function ask()
                assert(P:FlagState(action) == "unknown")
                ui.press(ramp, button)
                assert(#ui.sends == sent and P.board.message.text == prompt, P.board.message.text)
            end
            ask()
            advance(0.4)
            fire("CHAT_MSG_BG_SYSTEM_NEUTRAL", "Status update")
            fire("CHAT_MSG_BG_SYSTEM_HORDE", "Flagship has joined the battle.")
            assert(#ui.sends == sent and P.board.message.text == prompt)
            ui.press(ramp, button)
            sent = sent + 1
            assert(#ui.sends == sent and ui.sends[sent] == "INSTANCE_CHAT:" .. message,
                "[#14] Unrelated text cleared the " .. action .. " confirmation for " .. UnitFactionGroup("player"))

            ask()
            advance(2.8)
            fire("CHAT_MSG_BG_SYSTEM_ALLIANCE", "Status update")
            advance(0.3)
            ask() -- Unrelated text must not extend the original deadline.
            P:Close()
            P:Open()
            ask()
            horde = not side
            fire("UPDATE_FACTION")
            horde = side
            fire("UPDATE_FACTION")
            ask() -- Even a round trip to the same team invalidates the observation.
            fire("CHAT_MSG_BG_SYSTEM_HORDE", "The " .. owner .. " flag was dropped by Stranger!")
            ui.press(ramp, button)
            assert(#ui.sends == sent and P.board.message.text == "Flag on ground.")
            fire("PLAYER_ENTERING_WORLD")
            ask()
            fire("CHAT_MSG_BG_SYSTEM_NEUTRAL", "The " .. owner .. " flag was returned to its base!")
            ui.press(ramp, button)
            assert(#ui.sends == sent and P.board.message.text == "Flag at base.")
        end
    end
end

return {
    {name = "Farm INC preview follows objective ownership changes", run = farm},
    {name = "Unrelated system text preserves Warsong carrier confirmation", run = warsong},
}
