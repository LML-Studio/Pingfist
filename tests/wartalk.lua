-- Exercise the native feed through the same buttons and wheel bound by the shell.
local ui=dofile("tests/alpha/wow.lua")
for line in io.lines("iPeel/iPeel.toc") do
    local module=line:match("^(%w+%.lua)")
    if module then assert(loadfile("iPeel/"..module))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F=P.Phone
local function button(x,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.point and b.point[4]==x and -b.point[5]==y then return b end
    end
    error("missing button at "..x.."/"..y)
end
local function has(text)
    for i=1,F.pool.Text.used do
        if F.pool.Text[i]:GetText()==text then return true end
    end
    return false
end
local function check(short)
    assert(F.app=="wartalk" and has(short.." / 20"),"wrong short "..short)
    assert(F.pool.Image[1].file==P.media.."WarTalk\\"..string.format("%02d",short)..".tga")
end
local function shot(key)
    if dumpPhone then dumpPhone(key,ui.frames,F) end
end
P.db.sound=true
F.db.audio=2
P.db.reduce=false
F:Open("media")
assert(has("Music") and has("War Talk"))
shot("media-folder")
ui.press(button(198,236))
assert(F.app=="music")
F:Back()
assert(F.app=="media")
ui.press(button(64,236))
check(1)
local function stage() return button(0,54) end
assert(stage():GetScript("OnUpdate"))
local played=#ui.audio
ui.press(button(183,0))
assert(F.toast:IsShown())
check(1)
ui.press(button(303,290))
assert(has("Liked"))
ui.press(button(303,369))
assert(has("Saved"))
ui.press(button(6,442))
assert(has("Five stars. Tough sole."))
ui.press(button(6,442))
assert(has("Catch of the day. Size eleven."))
assert(#ui.audio==played+5)
ui.press(stage())
assert(not stage():GetScript("OnUpdate"))
ui.press(stage())
assert(stage():GetScript("OnUpdate"))
local before=#ui.audio
stage():run("OnMouseWheel",-1)
check(2)
stage():run("OnMouseWheel",1)
check(1)
ui.cursor(200,300)
stage():run("OnMouseDown","LeftButton")
ui.cursor(201,430)
stage():run("OnMouseUp","LeftButton")
stage():run("OnClick","LeftButton")
check(2)
assert(#ui.audio==before+3,"swipe must play exactly one cue")
ui.press(button(303,369))
ui.press(button(183,0))
ui.press(button(303,523))
check(1)
ui.press(button(303,369))
check(2)
ui.press(button(303,369))
ui.press(button(303,460))
check(1)
local function loop()
    for n=1,20 do
        check(n)
        for frame=1,175 do
            stage():run("OnUpdate",.05)
            for i=1,F.pool.Image.used do
                local o=F.pool.Image[i]
                if o:IsShown() then
                    for _,v in ipairs(o.tc) do assert(v>=-1e-6 and v<1.000001,"out of bounds UV") end
                    assert(o.point[4]>=0 and o.point[4]+o.width<=376.0001)
                    assert(o.point[5]<=0 and o.height-o.point[5]<=640.0001)
                end
            end
            if frame==59 and (n==1 or n==2 or n==20) then shot("wartalk-"..n) end
        end
        ui.press(button(303,523))
    end
    check(1)
end
local quiet=#ui.audio
loop()
assert(#ui.audio==quiet+20,"playback must be silent")
local high=#ui.frames
loop()
assert(#ui.frames==high,"frame count grew on second pass")
local last=stage()
F:Back()
assert(F.app=="media" and not last:GetScript("OnUpdate"))
P.db.reduce=true
ui.press(button(64,236))
assert(has("Still frame   /   Swipe for more") and not stage():GetScript("OnUpdate"))
stage():run("OnMouseWheel",-1)
check(2)
assert(not stage():GetScript("OnUpdate"))

-- Both floating control panels can change motion while a clip is on screen.
local function still()
    assert(has("Still frame   /   Swipe for more") and not stage():GetScript("OnUpdate"))
end
local function playing()
    assert(has("Tap to pause   /   Swipe for more") and stage():GetScript("OnUpdate"))
end
P:Config()
ui.press(P.config.switches.reduce)
playing()
advance(.11)
ui.press(P.config.switches.reduce)
still()
P:ShowMixer()
ui.press(P.mixer.options.reduce)
playing()
advance(.11)
ui.press(stage())
local function position()
    for i=F.pool.Image.used,1,-1 do
        local bar=F.pool.Image[i]
        if bar.point[4]==14 and bar.point[5]==-626 then return bar:GetWidth() end
    end
    error("missing playback progress")
end
local pausedAt=position()
ui.press(P.mixer.options.reduce)
still()
ui.press(P.mixer.options.reduce)
assert(has("Paused   /   Tap to play") and not stage():GetScript("OnUpdate"))
assert(position()==pausedAt,"motion toggle moved a paused clip")
P.mixer:Hide()
ui.press(stage())
playing()
F:Dock()
assert(F.mode=="dock" and #ui.sends==0 and not last:GetScript("OnUpdate"))

-- A quick settings tap must settle a partially faded screen immediately.
F:Open("settings")
advance(.02)
assert(F.fade and F.body:GetAlpha()<1)
ui.press(button(5,122))
assert(P.db.reduce and not F.fade and not F.slide and F.body:GetAlpha()==1)
F:Boot()
assert(F.cover:IsVisible() and not F.cover:GetScript("OnUpdate"))
assert(not F.cover.track:IsShown() and F.cover.mark:GetAlpha()==1)
advance(.6)
ui.press(F.cover)
assert(F.app=="home" and not F.cover:IsShown() and not F.fade)
print("War Talk passed. Twenty animated clips, cue counts, motion, UVs, filter, gestures, recycling and exit.")
