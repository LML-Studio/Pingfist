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
end)

test("An interrupted first-run guide resumes when settings close after combat", function(ui)
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    local guide = P.guide
    assert(guide:IsVisible() and guide.intro:IsVisible())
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
end)

test("Choosing AB practice in layout edit mode allows a private Farm count", function(ui)
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
    ui.press(P.guide.dismiss)
    local cmd = SlashCmdList.PINGFIST
    cmd("unlock")
    cmd("config")
    assert(not P.db.locked and P.config:IsVisible())
    for _, button in ipairs(ui.frames) do
        if button.parent == P.config and button.title and button.title.text == "AB" then
            ui.press(button)
            break
        end
    end
    assert(not P.config:IsVisible() and P.board:IsVisible() and P:IsPreview())
    assert(P:CurrentMap() == "AB" and P:NodeName(P.chosen) == "Farm")
    local inc = P.board.row[1]
    assert(inc.action == "inc")
    ui.press(inc)
    assert(#ui.sends == 0, "Practice must never request chat")
    assert(P.picker:IsVisible(), "[#18] Farm INC did not open the picker, HUD shows " .. P.board.score.text)
end)

return cases
