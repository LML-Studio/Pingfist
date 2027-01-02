-- First-party manifest, isolated timers, no live profile or chat.
local function profile(mode)
    local e=setmetatable({},{__index=_G})
    e._G=e
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),e)()
    e.GetServerTime=function() return 1800000000+math.floor(e.GetTime()) end
    e.UnitRace=function() return "Night Elf","NightElf" end
    e.UnitSex=function() return 2 end
    local dock=mode=="dock" or mode=="missing" or mode=="queued" or mode=="unknown"
    e.PingfistDB={reduce=not dock,phone={startup=dock,docked=dock,audio=dock and 2 or 0}}
    local db={version="compact",tourSeen=true,releaseSeen="1.0.0-apps.3"}
    if dock then db.releaseSeen=nil end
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
    if mode=="missing" then e.fire("LOADING_SCREEN_ENABLED") end
    if mode=="unknown" then e.IsInInstance=function() return nil,"none" end end
    if mode=="queued" then e.ticket=1 end
    e.fire("PLAYER_LOGIN")
    if mode=="alias" then p.slash="/ipeelui" end
    e.fire("PLAYER_ENTERING_WORLD",mode=="login",mode~="login")
    local f=p.Phone
    if mode=="open" then f:Open("clock") end
    if mode=="combat" or mode=="later" then e.combat=true e.fire("PLAYER_REGEN_DISABLED") end
    if mode=="invite" then p.invited=true end
    if mode=="toast" then f:Toast("Test") end
    if mode=="off" then f:Off() end
    e.advance(1.24)
    assert(not p.whatsNew,mode)
    if mode=="zone" then
        e.fire("PLAYER_LEAVING_WORLD")
        e.advance(5)
        assert(not p.whatsNew)
        e.fire("PLAYER_ENTERING_WORLD",false,false)
        e.advance(1.24)
    end
    e.advance(.02)
    if mode=="off" then assert(not p.whatsNew and not f.cancelEdition) return end
    if mode=="skip" then
        assert(not p.whatsNew and not f.cancelEdition)
        p:ShowWhatsNew()
        assert(p.whatsNew:IsShown() and p.whatsNew.suppress)
        ui.press(p.whatsNew.check)
        ui.press(p.whatsNew.close)
        assert(not db.releaseSeen and db.releaseRepeat==version)
        return
    end
    if mode=="combat" or mode=="later" or mode=="invite" then
        assert(not p.whatsNew)
        if mode=="later" then
            for i=1,16 do e.advance(4) end
            assert(not f.cancelWake and f.pendingEdition)
        end
        p.invited=false
        e.combat=false
        e.fire("PLAYER_REGEN_ENABLED")
        e.advance(.51)
    end
    local l=assert(p.whatsNew,mode)
    assert(l:IsVisible() and not l.suppress and not f.cancelEdition and not f.pendingEdition)
    if mode=="interrupted" or mode=="mini" then
        ui.press(l.tabs[3])
        ui.press(l.check)
        if mode=="mini" then ui.press(l.minimize) end
        e.combat=true
        e.fire("PLAYER_REGEN_DISABLED")
        e.advance(2)
        assert(not l:IsShown() and db.releaseSeen~=version)
        e.combat=false
        e.fire("PLAYER_REGEN_ENABLED")
        e.advance(.51)
        if mode=="mini" then
            assert(l.mini:IsVisible() and not l:IsShown())
            ui.press(l.mini)
        end
        assert(l:IsVisible() and not f.cancelEdition and l.suppress and l.page==3)
        ui.press(l.check)
    end
    if mode=="alias" then assert(l.hint:GetText():find("/ipeelui whatsnew",1,true)) end
    if dock then assert(f.mode=="dock" and f.db.docked) end
    if mode=="open" then assert(f.app=="clock") end
    if mode=="queued" then
        assert(#p.queues==1)
        e.fire("UPDATE_BATTLEFIELD_STATUS")
        assert(l:IsShown())
    end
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
    e.fire("PLAYER_LEAVING_WORLD")
    e.fire("PLAYER_ENTERING_WORLD",false,false)
    e.advance(2)
    assert(not l:IsShown())
    assert(#ui.sends==0 and db.version=="compact" and db.tourSeen)
end
for _,mode in ipairs({"upgrade","skip","again","open","dock","combat","zone","later",
    "login","queued","unknown","missing","invite","alias","toast","off","interrupted","mini"}) do profile(mode) end
print("PASS 18 edition paths, login and reload before buzz, missing signal, dock, queue, consent, retry and interruption")
