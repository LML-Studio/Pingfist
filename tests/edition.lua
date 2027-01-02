-- First-party manifest, isolated timers, no live profile or chat.
local function profile(mode)
    local e=setmetatable({},{__index=_G})
    e._G=e
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),e)()
    e.GetServerTime=function() return 1800000000+math.floor(e.GetTime()) end
    e.UnitRace=function() return "Night Elf","NightElf" end
    e.UnitSex=function() return 2 end
    e.PingfistDB={reduce=true,phone={startup=false,docked=mode=="dock",audio=0}}
    local db={version="compact",tourSeen=true,releaseSeen="1.0.0-apps.2"}
    e.PingfistWelcomeDB=db
    local version
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
        if file then setfenv(assert(loadfile("iPeel/"..file)),e)("iPeel",e.P) end
        version=version or line:match("^## Version:%s*(%S+)")
    end
    local p=e.P
    assert(version==p.version and version~=db.releaseSeen)
    if mode=="skip" then db.releaseSeen=version end
    if mode=="again" then db.releaseRepeat=version end
    e.fire("PLAYER_LOGIN")
    e.fire("PLAYER_ENTERING_WORLD",false,true)
    local f=p.Phone
    if mode=="open" or mode=="later" then f:Open("clock") end
    if mode=="combat" then e.combat=true e.fire("PLAYER_REGEN_DISABLED") end
    e.advance(6.25)
    assert(not p.whatsNew)
    if mode=="zone" then
        e.fire("PLAYER_LEAVING_WORLD")
        e.advance(5)
        assert(not p.whatsNew)
        e.fire("PLAYER_ENTERING_WORLD",false,false)
    end
    e.advance(4.26)
    if mode=="skip" then
        assert(not p.whatsNew and not f.cancelWake)
        p:ShowWhatsNew()
        assert(p.whatsNew:IsShown() and p.whatsNew.suppress)
        ui.press(p.whatsNew.check)
        ui.press(p.whatsNew.close)
        assert(not db.releaseSeen and db.releaseRepeat==version)
        return
    end
    if mode=="open" or mode=="combat" or mode=="later" then
        assert(not p.whatsNew)
        if mode=="later" then
            for i=1,16 do e.advance(4) end
            assert(not f.cancelWake and f.pendingEdition)
        end
        e.combat=false
        e.fire("PLAYER_REGEN_ENABLED")
        f:Home()
        e.advance(4.01)
    end
    local l=assert(p.whatsNew,mode)
    assert(l:IsShown() and not l.suppress and not f.cancelWake)
    for i=1,4 do
        ui.press(l.tabs[i])
        assert(l.page==i and l.hero.shade:IsShown()==(i==3))
    end
    if mode~="again" then ui.press(l.check) end
    ui.press(l.minimize)
    assert(l.mini:IsShown() and db.releaseSeen~=version)
    ui.press(l.mini)
    ui.press(l.done)
    assert((db.releaseSeen==version)==(mode~="again"))
    assert((db.releaseRepeat==version)==(mode=="again"))
    assert(#ui.sends==0 and db.version=="compact" and db.tourSeen)
end
for _,mode in ipairs({"upgrade","skip","again","open","dock","combat","zone","later"}) do profile(mode) end
print("PASS per-version suppression, previous edition, reload, interruption, retry, idle and return to Home")
