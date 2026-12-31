-- #53, simulated town visit. Never load a character file or open WoW.
-- The second login reuses synthetic settings in a fresh Lua environment.
local function login(data)
    local env=setmetatable({PingfistDB=data},{__index=_G})
    env._G=env
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),env)()
    for line in io.lines("iPeel/iPeel.toc") do
        local module=line:match("^([%w_]+%.lua)")
        if module then
            setfenv(assert(loadfile("iPeel/"..module)),env)("iPeel",env.P)
        end
    end
    env.fire("PLAYER_LOGIN")
    env.fire("PLAYER_ENTERING_WORLD")
    env.advance(4)
    return env,ui,env.P.Phone
end

local errors={}
local function check(ok,description)
    if not ok then errors[#errors+1]=description end
end

local first,ui,F=login({phone={scale=.84,dockScale=.63,audio=0,startup=false}})
assert(F.mode=="awake" and F.db.scale==.714 and F.db.dockScale==.63)
assert(F.db.pocketSize and #ui.sends==0)
F.db.scale=.84 -- A deliberate customization after migration.
F:Dock()
local env,view,phone=login(first.PingfistDB)
assert(phone.mode=="dock" and phone.db.scale==.84 and phone.db.dockScale==.63)
assert(phone.db.audio==0 and #view.audio==0,"silent preference lost on relog")
view.press(phone.power)
assert(phone.mode=="awake" and phone.app=="home")

-- UI event delivery is independent of the registration for OnClick.
-- A wrong mouse button need not generate a click to start a stale hold.
local power=phone.power
local function cancelCase(key,label,interrupt)
    phone:Home()
    power:run("OnMouseDown",key)
    env.advance(1.4)
    interrupt()
    env.advance(1.7)
    check(phone.mode=="awake" and phone.root:IsVisible() and not phone.powerStart
        and not phone.hold:IsVisible(),"power hold survived "..label)
    power:run("OnMouseUp",key)
end
cancelCase("RightButton","unsupported secondary press",function() end)
cancelCase("LeftButton","pointer leaving",function() power:run("OnLeave") end)
cancelCase("LeftButton","combat",function()
    env.combat=true
    env.fire("PLAYER_REGEN_DISABLED")
    env.combat=false
    env.fire("PLAYER_REGEN_ENABLED")
end)
cancelCase("LeftButton","zoning",function()
    env.fire("PLAYER_LEAVING_WORLD")
    env.fire("PLAYER_ENTERING_WORLD")
end)
cancelCase("LeftButton","navigation",function() env.SlashCmdList.IPEEL("settings") end)
cancelCase("LeftButton","a replaced screen",function() phone:Refresh() end)

-- A real uninterrupted hold still works and its release must not wake the phone.
phone:Home()
power:run("OnMouseDown","LeftButton")
env.advance(2.95)
assert(phone.mode=="awake" and phone.hold:IsVisible())
env.advance(.1)
assert(phone.mode=="off" and not phone.root:IsVisible())
power:run("OnMouseUp","LeftButton")
power:run("OnClick","LeftButton")
assert(phone.mode=="off")
env.Pingfist_Toggle()
assert(phone.mode=="awake" and not phone.db.off)

-- The ordinary launcher still supports a documented secondary click.
local launcher=assert(env.iPeel_MinimapButton)
assert(launcher:IsVisible())
view.press(launcher,"RightButton")
assert(env.P.config:IsVisible())
env.P.config:Hide()
env.suite=true
env.fire("ADDON_LOADED","SMBHUD")
assert(not launcher:IsVisible() and env.P:LauncherVisible())
local saved=env.P.db.minimap.minimapPos
env.SlashCmdList.IPEEL("camera")
assert(phone.app=="camera" and not launcher:IsVisible())
env.suite=false
env.fire("PLAYER_ENTERING_WORLD")
assert(launcher:IsVisible() and env.P.db.minimap.minimapPos==saved)
assert(#view.sends==0 and #ui.sends==0,"a town control sent chat")
assert(#errors==0,table.concat(errors," | "))
print("PASS #53 town, two simulated logins, independent sizes, muted dock, power holds and launcher recovery")
