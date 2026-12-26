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
        ui.press(picker.allies[2])
        picker.input:SetText("12")
        assert(exact:IsVisible() and picker.out.text == message and #ui.sends == 0)
    end
    enterCount()
    icon = 35
    fire("AREA_POIS_UPDATED")
    assert(P:Control(5) == "enemy" and P.board.row[1].action == "attack")
    local enemyPreview = picker:IsVisible() and picker.out.text or "closed"
    if exact:IsVisible() then ui.press(exact) end
    assert(#ui.sends == 0, "An enemy-controlled Farm cannot accept an incoming call")

    icon = 33
    fire("AREA_POIS_UPDATED")
    assert(P:Control(5) == "allied" and P.board.row[1].action == "inc")
    -- A dismissed picker may be reopened. An open picker must reflect the change.
    if not picker:IsVisible() then enterCount() end
    local alliedPreview = picker.out.text
    assert(#ui.sends == 0, "Ownership changes must never send a call")
    ui.press(exact)
    assert(#ui.sends == 1 and ui.sends[1] == "INSTANCE_CHAT:" .. message)
    assert(enemyPreview ~= message and alliedPreview == message,
        ("[#13] Enemy preview [%s], allied preview [%s], sent [%s]"):format(enemyPreview, alliedPreview, ui.sends[1]))
end

local function warsong(ui)
    fire("PLAYER_LOGIN")
    C_PvP = {GetActiveMatchState = function() return 3 end}
    live, wsg = true, true
    fire("PLAYER_ENTERING_WORLD")
    assert(P.mapCode == "WSG" and P:FlagState("efc") == "unknown")
    local ramp = P.board.maps.WSG.points[9]
    ui.press(ramp)
    assert(#ui.sends == 0 and P.board.message.text == "EFC seen? Click again.")
    advance(0.4)
    fire("CHAT_MSG_BG_SYSTEM_NEUTRAL", "Status update")
    assert(P:FlagState("efc") == "unknown" and #ui.sends == 0)
    ui.press(ramp)
    assert(#ui.sends == 1 and ui.sends[1] == "INSTANCE_CHAT:EFC on our ramp!",
        ("[#14] After two clicks, HUD [%s], mock chat [%s]"):format(P.board.message.text, ui.sends[1] or "empty"))
end

return {
    {name = "Farm INC preview follows objective ownership changes", run = farm},
    {name = "Unrelated system text preserves Warsong carrier confirmation", run = warsong},
}
