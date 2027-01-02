-- Login/offline integration with real iPeel modules and in-memory channels.
-- No other add-on is loaded. The owner double cannot show a window or book.
local phone,draw,courier,native,dormant=assert(loadfile("tests/wuber_eats.lua"))("fixtures")
local function boot(owner,reload)
    return phone(owner,function(t)
        local e,S=t.env,t.S
        t.rounds,t.checks,t.invalidated=0,0,0
        t.start=e.GetTime()
        S.On("LEGACYDRIVERS",function() t.invalidated=t.invalidated+1 end)
        if owner then
            local w=e.Wuber
            local round={loginDone=true,lastOpen=-1000}
            t.ownerClock=round
            w.modules,w.VERSION={["Net.Discovery"]={}},"2.9.28"
            w.Mod=function() return {round=round} end
            w.UI={IsShown=function() return false end,Show=function() t.unsafe=t.unsafe+1 end}
            w.CheckChannel=function(join) assert(join) t.checks=t.checks+1 return false end
            w.OnNetwork=function() return not t.offline end
            w.API={Drivers=function() return t.drivers or {} end}
            w.WhisperRound=function(scope,force,opening)
                assert(scope=="full" and not force and opening)
                t.rounds=t.rounds+1
                round.lastOpen=e.GetTime()
                return 12
            end
            w.Ping=w.UI.Show
        end
        e.fire("PLAYER_ENTERING_WORLD",not reload,reload)
    end)
end
-- No Wuber window, low-health notification or external click. Taxi's
-- earlier check does not have a food listener and cannot claim its slot.
for _,scenario in ipairs({"login","reload","late","db","adopt","cancel","throttle","expiry","pref","taxi"}) do
    local t=boot(true,scenario~="login")
    local d=dormant(t)
    local w=t.env.Wuber
    if scenario=="late" then w.loggedIn=nil
    elseif scenario=="db" then w.db=nil
    elseif scenario=="reload" then d.answered=true
    elseif scenario=="pref" then t.S.db.network.preload=false end
    t:wait(2)
    assert(d.tries==0 and d.joins==0 and w.Eats.Listening==d.original)
    t:wait(2)
    if scenario=="pref" then
        assert(d.joins==0 and t.asks==0 and w.Eats.Listening==d.original)
        t:open()
    elseif scenario=="late" or scenario=="db" then
        assert(d.joins==0)
        w.loggedIn,w.db=true,{}
        t:wait(2)
    elseif scenario=="adopt" or scenario=="cancel" then
        t:open()
        if scenario=="cancel" then t.F:Dock() end
    elseif scenario=="taxi" then
        t.F:Open("soulber")
        assert(t.rounds==1)
    end
    if scenario=="reload" then assert(t.asks==1)
    else assert(d.joins==1 and d.tries==0,scenario) end
    if scenario=="expiry" then t:wait(21) end
    d.answered=true
    d.throttled=scenario=="throttle"
    t:wait(2)
    if d.throttled then
        assert(d.tries==1 and t.asks==0)
        d.throttled=false
        t:wait(2)
    end
    if scenario=="cancel" or scenario=="expiry" then
        assert(t.asks==0 and w.Eats.Listening==d.original)
    else
        assert(t.asks==1 and d.at>=t.start+7,scenario)
        t.rows={courier("Toast Maker")}
        t.events.EATS("couriers")
        t:open()
        assert(draw(t,"eats").rows["toast maker"])
        t:wait(22)
        assert(t.asks==1 and w.Eats.Listening==d.original)
    end
    assert(t.rounds==(scenario=="taxi" and 1 or 0))
    for _,msg in ipairs(t.sent) do assert(msg.prefix=="SOULBER" and msg.route=="CHANNEL") end
end
local function counts(t,q,w,a,b)
    local home,other,ownFood,oldFood=0,0,0,0
    for _,packet in ipairs(t.sent) do
        local own=packet.prefix=="SOULBER"
        assert(own or packet.prefix=="WUBER")
        assert(packet.route=="CHANNEL" and packet.target==(own and 4 or 7))
        if packet.text:match("^Q~1~") then
            assert(packet.at>=t.start+5)
            if own then home=home+1 else other=other+1 end
        else
            assert(packet.at>=t.start+7 and packet.text==(own and "EXE~1~e1~a~A" or "E~1~e1~a~A"))
            if own then ownFood=ownFood+1 else oldFood=oldFood+1 end
        end
    end
    assert(q==home and w==other and a==ownFood and b==oldFood,
        ("got %d/%d/%d/%d, expected %d/%d/%d/%d"):format(home,other,ownFood,oldFood,q,w,a,b))
    t:check()
end
for _,owner in ipairs({false,true}) do
    for _,reload in ipairs({false,true}) do
        local t=boot(owner,reload)
        local S,F=t.S,t.F
        local old=owner and 0 or 1
        if reload then F:Dock() end
        t:wait(2)
        counts(t,1,old,0,0)
        t:wait(3)
        counts(t,1,old,1,old)
        assert(not S.DiscoveryStatus() and not S.Visible() and t.rounds==0)
        assert(t.asks==(owner and 1 or 0))
        t.env.fire("CHAT_MSG_ADDON","SOULBER","D~1~Stormwind~1453~350~700~15000~Sample~open~3~4~A~Soulber~~0~1~EU Normal~1",
            "CHANNEL","Mock Rider",nil,nil,4,"Soulber")
        t:deliver("Poppy Seed",native)
        if owner then
            t.drivers={{addr="June",key="june",price=12500,state="open",dest="Ironforge",heard=t.env.GetTime()}}
            t.rows={courier("Maple Bun")}
            t.events.DRIVERS()
            assert(t.invalidated==1)
        end
        F:Open("soulber")
        local left,n,done=S.DiscoveryStatus()
        assert(not done and left==(owner and 17 or 11) and n==(owner and 2 or 1))
        assert(S.Net.ActiveOffers()[S.Key("Mock Rider")].price==15000)
        assert(t.rounds==(owner and 1 or 0))
        t:open()
        local view=draw(t,"eats")
        assert(#view.rows==(owner and 2 or 1) and view.rows[S.Key("Poppy Seed")])
        assert(not view.actions["Shared network asleep"])
        counts(t,1,old,1,old)
        F:Home()
        t:wait(70)
        t.env.fire("PLAYER_LEAVING_WORLD")
        t.env.fire("PLAYER_ENTERING_WORLD",false,false)
        t:wait(8)
        counts(t,1,old,1,old)
        F:Open("soulber")
        t:open()
        counts(t,2,2*old,2,2*old)
        assert(t.asks==(owner and 2 or 0))
    end
end
-- Opening during the owner's first ten seconds must not spend the short
-- manual query or lose the expanded search once the owner becomes ready.
for _,case in ipairs({"stay","leave","optout","locked","replacement","expired"}) do
    local t=boot(true,true)
    t.ownerClock.loginDone=false
    t:wait(2)
    t.F:Open("soulber")
    t:wait(3)
    assert(t.rounds==0)
    if case=="leave" then t.F:Dock()
    elseif case=="locked" then t.locked=true
    elseif case=="optout" then
        assert(t.S.SetWuberEnabled(false) and t.S.SetWuberEnabled(true))
    elseif case=="replacement" then
        local owner={}
        for k,v in pairs(t.env.Wuber) do owner[k]=v end
        t.env.Wuber=owner
    elseif case=="expired" then t:wait(16) end
    t.ownerClock.loginDone=true
    t:wait(4)
    counts(t,1,0,1,0)
    assert(t.rounds==(case=="stay" and 1 or 0),case)
end
for _,cause in ipairs({"prefs","lock","combat","instance","off","disabled","depart","cover","demo","unavailable"}) do
    local t=boot(true,true)
    if cause=="prefs" then t.env.P:AppCommand("soulber","legacy")
    elseif cause=="lock" then t.locked=true
    elseif cause=="combat" then t.env.fire("PLAYER_REGEN_DISABLED")
    elseif cause=="instance" then t.env.IsInInstance=function() return true,"party" end
    elseif cause=="off" then t.F:Off()
    elseif cause=="disabled" then t.S.db.network.preload=false
    elseif cause=="depart" then t.env.fire("PLAYER_LEAVING_WORLD")
    elseif cause=="cover" then t.F.cover:Show()
    elseif cause=="demo" then t.env.P.demo=true
    elseif cause=="unavailable" then t.env.UnitFactionGroup=function() end end
    t:wait(10)
    counts(t,0,0,0,0)
    assert(t.asks==0 and t.checks==0 and t.rounds==0,cause)
end
do
    local t=boot(true,true)
    t.S.prefs.bridge=false
    t.offline=true
    t:wait(10)
    counts(t,1,0,1,0)
    t.events.DRIVERS()
    assert(t.invalidated==0 and t.asks==0 and t.checks==0)
end
do
    local t=boot(false,false)
    t.S.db.services.meals.enabled=false
    t.env.IsInGroup=function() return true end
    t.env.IsInGuild=function() return true end
    t.S.db.network.guild=true
    t:wait(8)
    counts(t,1,1,0,0)
end
for _,case in ipairs({"leave","arrive","adopt","late","optout"}) do
    local t=boot(true,true)
    t.offline=true
    t:wait(4)
    assert(t.checks==1 and t.asks==0)
    if case=="leave" or case=="adopt" then
        t:open()
        if case=="leave" then t.F:Home() end
    elseif case=="late" then t:wait(21)
    elseif case=="optout" then assert(t.S.SetWuberEnabled(false) and t.S.SetWuberEnabled(true)) end
    t.offline=false
    t:wait(2)
    counts(t,1,0,1,0)
    assert(t.asks==((case=="adopt" or case=="arrive") and 1 or 0),case)
end
do
    local t=boot(false,true)
    t.throttle=true
    t:wait(1)
    counts(t,1,0,0,0)
    t.env.fire("PLAYER_REGEN_DISABLED")
    t.env.fire("PLAYER_REGEN_ENABLED")
    t.throttle=false
    t:wait(25)
    counts(t,1,0,0,0)
end
-- A late second lane cannot rejoin on stale work after chat was locked
-- or the player left the world, even if both service requests are queued.
for _,reason in ipairs({"locked","world","joined"}) do
    local t=boot(false,false)
    local e,lanes,joins=t.env,{},{}
    e.GetChannelName=function(name) return lanes[name] or 0 end
    e.JoinTemporaryChannel=function(name)
        joins[#joins+1]=name
        lanes[name]=name=="Soulber" and 4 or 7
        return true
    end
    t:wait(3)
    assert(#joins==1 and joins[1]=="Soulber")
    counts(t,1,0,1,0)
    if reason=="locked" then t.locked=true
    elseif reason=="world" then e.fire("PLAYER_LEAVING_WORLD") end
    t:wait(5)
    local shared=reason=="joined" and 1 or 0
    assert(#joins==1+shared,reason)
    counts(t,1,shared,1,shared)
end
print("PASS login and reload discovery, two channel owners, warm caches, foreground refresh, cancellation and consent")
