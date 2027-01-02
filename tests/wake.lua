-- Rebuild the shell for each settings migration. No game client, disk or chat writes.
local function launch(options,quiet,reduce,fighting)
    local env=setmetatable({},{__index=_G})
    env._G=env
    setfenv(1,env)
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),env)()
    combat=fighting or false
    for _,file in ipairs({"Language","Locales","Core","Phone"}) do
        setfenv(assert(loadfile("iPeel/"..file..".lua")),env)("iPeel",P)
    end
    PingfistDB={phone=options,sound=not quiet,reduce=not not reduce}
    function P:InitAudio() end
    P:LoadDB()
    local f=P.Phone
    f:Register("home",function() end)
    function f:UpdateHome() end
    f:Start()
    assert(not f.woke and not f.buzzAt and not f.ripple)
    env.fire("PLAYER_ENTERING_WORLD")
    env.advance(6.24)
    assert(not f.woke and not f.buzzAt)
    env.advance(.01)
    setfenv(1,getfenv(0))
    return f,ui.audio,env.advance
end
local function buzzes(a)
    local n=0
    for _,name in ipairs(a) do if type(name)=="string" and name:find("Buzz") then n=n+1 end end
    return n
end
local f,a,advance=launch({scale=.84,dockScale=.84,docked=true,audio=1})
assert(f.mode=="dock" and f.db.dockScale==.714 and f.db.scale==.714)
assert(f.buzzAt and buzzes(a)==1 and a[#a]:find("BuzzSoft.ogg",1,true))
local x=f.rest[2]
advance(.07)
assert(f.root.point[4]~=x and f.ripple[1].alpha>0)
f:Interrupt()
assert(not f.buzzAt and f.root.point[4]==x and not f.ripple:IsVisible())
f:WakeBuzz()
assert(buzzes(a)==1)
f,a,advance=launch({scale=.91,dockScale=.61,audio=0})
assert(f.db.scale==.91 and f.db.dockScale==.61 and buzzes(a)==0)
advance(.55)
assert(not f.buzzAt and f.root.point[4]==f.rest[2])
f,a,advance=launch({scale=.84,dockScale=.84,pocketSize=1},false,true)
assert(not f.ripple and buzzes(a)==1 and f.db.scale==.84 and f.db.dockScale==.84)
f:ResetLayout()
assert(f.db.scale==.714 and f.db.dockScale==.714)
f,a,advance=launch({audio=2},true)
assert(buzzes(a)==0)
f:Off()
assert(not f.buzzAt)
f,a,advance=launch({audio=2},false,false,true)
assert(not f.ripple and buzzes(a)==0)
f,a,advance=launch({off=true})
assert(not f.woke and not f.root:IsVisible() and buzzes(a)==0)
print("PASS wake pulses, interrupt, mute, soft, reduced motion, combat, off and independent sizes")
