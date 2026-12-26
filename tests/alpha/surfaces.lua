-- Regression cases for the source distribution and first-session controls.
local cases = {}
local function test(name, run)
    cases[#cases+1] = {name = name, run = run}
end

test("Settings do not advertise a working voice when the private cue is missing", function(ui)
    local play, failed = PlaySoundFile, 0
    function PlaySoundFile(path, channel)
        if path == P.media .. "KO.ogg" then
            failed = failed + 1
            return false
        end
        return play(path, channel)
    end
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    ui.press(P.guide.dismiss)
    local cmd = SlashCmdList.PINGFIST
    local played = false
    for _ = 1, 2 do
        local before = #ui.audio
        cmd("ko")
        played = played or #ui.audio > before
        assert(P.ko:IsVisible(), "The visual effect should survive a missing sound")
        advance(5)
    end
    cmd("config")
    assert(P.config:IsVisible() and #ui.sends == 0)
    local voice = P.config.switches.voice
    local label = voice and voice:IsVisible() and voice.title:GetText() or ""
    local enabled = label:gsub("|c%x%x%x%x%x%x%x%x", ""):match("^ON%f[%A]")
    assert(played or not enabled,
        ("[#19] No voice played after two tests, %d missing cue requests, settings show %s"):format(failed, label))
    assert(not played and failed == 2 and label:find("N/A",1,true) and P.db.voice)
    assert(label:find("K.O. sound",1,true) and not P.guide.sub.text:find("yell"))
    P:KillingBlow(false)
    assert(failed == 2 and P.ko:IsVisible(), "Do not retry bad media on every kill")
    -- The authorized local cue and the non-vocal kit share the playback path.
    -- Neither the switch nor the introduction may promise a particular recording.
    PlaySoundFile = play
    P:TestKO()
    assert(ui.audio[#ui.audio] == P.media.."KO.ogg" and P.voiceHandle)
    assert(voice.title:GetText():find("ON",1,true) and P.db.voice)
    ui.press(P.config.switches.sound)
    assert(voice.title:GetText():find("MUTED",1,true) and not P.voiceHandle)
    ui.press(P.config.switches.sound)
    assert(P.db.voice and voice.title:GetText():find("AUTO",1,true))
    ui.press(voice)
    local before = #ui.audio
    P:TestKO()
    assert(not P.db.voice and #ui.audio == before and P.ko:IsVisible())
    ui.press(voice)
    PlaySoundFile = function() error("Missing sound channel") end
    P:TestKO()
    assert(P.db.voice and voice.title:GetText():find("N/A",1,true) and #ui.sends == 0)
    PlaySoundFile = play
end)

local function pressLabel(ui, panel, text)
    for _, button in ipairs(ui.frames) do
        if button.parent == panel and button.title and button.title.text == text then
            return ui.press(button)
        end
    end
    error("Missing control " .. text)
end

test("An interrupted first-run guide resumes when settings close after combat", function(ui)
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    local guide, resumes = P.guide, 0
    assert(guide:IsVisible() and guide.intro:IsVisible())
    guide:HookScript("OnShow", function() resumes = resumes + 1 end)
    combat = true
    fire("PLAYER_REGEN_DISABLED")
    assert(guide.pending and not guide:IsVisible())
    SlashCmdList.PINGFIST("config")
    combat = false
    fire("PLAYER_REGEN_ENABLED")
    assert(P.config:IsVisible() and not guide:IsVisible())
    for _, button in ipairs(ui.frames) do
        if button.parent == P.config and button.tip == "Close" then
            ui.press(button)
            break
        end
    end
    assert(not P.config:IsVisible() and not P.board:IsVisible() and not P.lobby:IsVisible())
    flush()
    for _ = 1, 60 do advance(1) flush() end
    assert(not P:GuideBlocked() and #ui.sends == 0)
    assert(guide:IsVisible() and guide.intro:IsVisible(),
        "[#17] Guide still hidden after 60 quiet seconds, pending=" .. tostring(guide.pending))
    assert(resumes == 1)

    combat = true
    fire("PLAYER_REGEN_DISABLED")
    P:Config()
    P.config:Hide()
    flush()
    assert(not guide:IsVisible(), "Closing settings cannot bypass combat")
    P:Config()
    combat = false
    fire("PLAYER_REGEN_ENABLED")
    pressLabel(ui, P.config, "VIEW STATS")
    flush()
    assert(P.lobby:IsVisible() and resumes == 1, "Stats take priority during handoff")
    P.lobby:Hide()
    P:Config()
    pressLabel(ui, P.config, "TEST K.O.")
    flush()
    assert(P.ko:IsVisible() and resumes == 1, "Let the local test finish")
    P:Config()
    advance(5)
    flush()
    assert(not P.ko:IsVisible() and resumes == 1)
    pressLabel(ui, P.config, "AB")
    flush()
    assert(P.board:IsVisible() and resumes == 1, "Do not cover practice")
    P:Collapse(true)
    flush()
    assert(P.dock:IsVisible() and resumes == 1)
    P:Close()
    fire("PLAYER_LEAVING_WORLD")
    assert(not guide:IsVisible() and resumes == 1, "Do not resume during loading")
    fire("PLAYER_ENTERING_WORLD")
    assert(guide:IsVisible() and resumes == 2)

    local status = "queued"
    function GetBattlefieldStatus(i)
        if i == 1 then return status, "Arathi Basin" end
        return "none"
    end
    fire("UPDATE_BATTLEFIELD_STATUS")
    assert(P.lobby:IsVisible() and guide.pending and not guide:IsVisible())
    P:Config()
    P.config:Hide()
    flush()
    assert(not guide:IsVisible())
    status = "confirm"
    fire("UPDATE_BATTLEFIELD_STATUS")
    assert(not P.lobby:IsVisible() and not guide:IsVisible())
    status = "active"
    fire("UPDATE_BATTLEFIELD_STATUS")
    assert(not guide:IsVisible())
    live = true
    fire("PLAYER_ENTERING_WORLD")
    status = "none"
    fire("UPDATE_BATTLEFIELD_STATUS")
    assert(not guide:IsVisible() and resumes == 2)
    live = false
    fire("PLAYER_ENTERING_WORLD")
    assert(guide:IsVisible() and resumes == 3)
    ui.press(guide.dismiss)
    P:Config()
    P.config:Hide()
    fire("PLAYER_REGEN_ENABLED")
    assert(not guide.pending and not guide:IsVisible() and resumes == 3)
    assert(PingfistWelcomeDB.version == P.version and not PingfistWelcomeDB.remind and #ui.sends == 0)
end)

test("Choosing any practice map locks the layout and keeps calls private", function(ui)
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    ui.press(P.guide.dismiss)
    local cmd = SlashCmdList.PINGFIST
    local actions = {AB = "inc", WSG = "push", DS = "hold", AV = "inc"}
    for _, code in ipairs({"AB", "WSG", "DS", "AV"}) do
        advance(6)
        cmd("unlock")
        assert(not P.db.locked and P.ko:IsVisible())
        local chosen = P.chosen
        ui.press(P.board.row[1])
        ui.press(P.board.maps[P:CurrentMap()].points[1])
        assert(P.chosen == chosen and not P.picker:IsVisible() and P:Budget() == 2, "Edit gestures stay inert")
        cmd("config")
        assert(P.config:IsVisible() and P.config.practice.text:find("LOCK LAYOUT", 1, true))
        pressLabel(ui, P.config, code)
        assert(P.db.locked and not P.config:IsVisible() and not P.ko:IsShown() and P.board:IsVisible())
        assert(P.demo == code and P:IsPreview() and P.board.score.text:find("NO CHAT", 1, true))
        if code == "AB" then assert(P:NodeName(P.chosen) == "Farm") end
        local action = P.board.row[1]
        assert(action.action == actions[code])
        ui.press(action)
        if action.action == "inc" then
            assert(P.picker:IsVisible(), "[#18] INC did not open the " .. code .. " picker")
            pressLabel(ui, P.picker, "3-5")
        end
        assert(P.board.source.text:find("PRACTICE") and P:Budget() == 1 and #ui.sends == 0)
    end
    C_PvP = { GetActiveMatchState=function() return 3 end }
    live = true
    fire("PLAYER_ENTERING_WORLD")
    cmd("unlock")
    ui.press(P.board.row[2])
    assert(not P:IsPreview() and #ui.sends == 0)
    cmd("test DS")
    assert(P.db.locked and P.demo == "DS" and P:IsPreview())
    ui.press(P.board.row[1])
    assert(#ui.sends == 0, "Slash practice must stay private inside a live match")
end)

return cases
