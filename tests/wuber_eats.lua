-- Forever phone integration. Fresh Lua 5.1 globals for each phone, synthetic
-- channel events and a data-only Wuber Eats double. Never load the other addon.
local baker,other="Poppy Seed","Maple Bun"
local old="E~1~e1~1~A~40~20~12345~1455~3~76~64~32~A6939"
local native="EXE~1~e1~1~A~40~20~1100~1453~2~76~64~32~A6939~d1~A~0000002~0000010~0~0~Stormwind City"
local function courier(name)
    return {name=name,key=name:lower(),map=1455,sameZone=false,age=0,
        water=40,food=20,fee=12345,rank=3,maxWater=7,maxFood=6,readyWater=64,readyFood=32}
end
local function phone(loaded,entry)
    local env=setmetatable({},{__index=_G})
    env._G=env
    local function chunk(file) return setfenv(assert(loadfile(file)),env) end
    local ui=chunk("tests/alpha/wow.lua")()
    local t={env=env,sent={},asks=0,reads=0,events={},rows={},unsafe=0,secret={}}
    function env.issecretvalue(value) return value==t.secret end
    local channel={Soulber=4,WuberRideA=7}
    local zones={[1453]="Stormwind City",[1455]="Ironforge",[1457]="Darnassus"}
    function env.GetServerTime() return 1800000000+math.floor(env.GetTime()) end
    function env.UnitName(unit) if unit=="player" then return "Scout" end end
    function env.UnitFullName(u) return env.UnitName(u),"EU Normal" end
    function env.UnitClass() return "Priest","PRIEST" end
    function env.UnitLevel() return 60 end
    function env.GetMoney() return 500000 end
    function env.GetRealmName() return "EU Normal" end
    function env.GetLocale() return "enUS" end
    function env.GetRealZoneText() return zones[1457] end
    function env.GetChannelName(name) return channel[name] or 0 end
    function env.IsInRaid() return false end
    function env.IsInGroup() return false end
    function env.GetNumGroupMembers() return 0 end
    function env.C_AddOns.IsAddOnLoaded(name) return loaded and name=="Wuber" end
    env.C_Map={GetBestMapForUnit=function() return 1457 end,
        GetMapInfo=function(id) if zones[id] then return {name=zones[id]} end end}
    env.C_Timer.After=env.C_Timer.NewTimer
    env.C_ChatInfo={
        RegisterAddonMessagePrefix=function() return true end,
        InChatMessagingLockdown=function() return t.locked==true end,
        SendAddonMessage=function(prefix,text,route,target)
            t.sent[#t.sent+1]={prefix=prefix,text=text,route=route,target=target,at=env.GetTime()}
            return t.throttle and 3 or 0
        end,
    }
    local function unsafe() t.unsafe=t.unsafe+1 end
    env.InitiateTrade,env.InviteUnit,env.C_PartyInfo=unsafe,unsafe,{InviteUnit=unsafe}
    if loaded then
        env.Wuber={db={},Listen=function(event,fn) t.events[event]=fn end,
            IsHidden=function(key) return key==t.hidden end,
            Eats={IsOn=function() return not t.off end,
            CardState=function() return t.cardHidden and "hidden" or "on" end,AskMages=function()
                t.asks=t.asks+1
                return true
            end,Couriers=function()
                t.reads=t.reads+1
                return t.rows
            end,Order=unsafe}}
    end
    local P=env.P
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
        if file=="LocalMusic.lua" then P.localMusic={}
        elseif file=="LocalPhotos.lua" then P.localPhotos={}
        elseif file then chunk("iPeel/"..file)("iPeel",P) end
    end
    local S,F=P.Mobility,P.Phone
    t.S,t.F,t.ui=S,F,ui
    function t:check()
        assert(not S.errorCount,"guarded DoughDash fault")
        assert(#ui.sends==0 and self.unsafe==0,"unexpected chat, order, invitation or trade")
    end
    function t:wait(seconds)
        for i=1,seconds*4 do env.advance(.25) env.flush() end
        self:check()
    end
    function t:open()
        F:Open("doughdash")
        assert(S.Current()=="eats" and S.Visible() and not S.DiscoveryStatus())
        self:check()
    end
    function t:queries(own,legacy,asks)
        local n,w=0,0
        for _,m in ipairs(self.sent) do
            assert(m.route=="CHANNEL","unexpected private traffic")
            if m.prefix=="SOULBER" and m.text=="EXE~1~e1~a~A" and m.target==4 then n=n+1
            elseif m.prefix=="WUBER" and m.text=="E~1~e1~a~A" and m.target==7 then w=w+1
            else error("unexpected discovery packet "..m.prefix.." "..m.text) end
        end
        assert(n==own and w==legacy and self.asks==asks,
            ("EXE / E / AskMages expected %d / %d / %d, got %d / %d / %d"):format(own,legacy,asks,n,w,self.asks))
        self:check()
    end
    function t:deliver(name,msg,id)
        local home=msg:match("^EXE~")
        local lane=home and "Soulber" or "WuberRideA"
        env.fire("CHAT_MSG_ADDON",home and "SOULBER" or "WUBER",msg,"CHANNEL",name,nil,nil,id or channel[lane],lane)
        self:check()
    end
    function t:button(label)
        for i=1,F.pool.Button.used do
            local b=F.pool.Button[i]
            if b:IsVisible() and b.caption and b.caption:GetText()==label then return b end
        end
    end
    function t:caption(label)
        for i=1,F.pool.Text.used do
            local line=F.pool.Text[i]
            if line:IsVisible() and line:GetText()==label then return true end
        end
    end
    function t:confirm()
        local button=assert(self:button("Confirm"),"order needs a visible confirmation")
        ui.press(button)
        self:check()
    end
    env.fire("PLAYER_LOGIN")
    if entry then
        entry(t)
    else env.fire("PLAYER_ENTERING_WORLD") end
    t:wait(4)
    assert(S.ready and not S.Visible() and t.reads==0)
    t:queries(0,0,0)
    return t
end

-- Capture the exact strings and callbacks supplied by the application's page.
-- Keep the real native route and confirmation dialog in control of transitions.
local function draw(t,page)
    assert(t.S.Current()==page,page)
    local view={rows={},products={},actions={}}
    local function text(_,value)
        if page=="eats" then
            assert(not tostring(value):lower():find("wuber",1,true),"source badge leaked into offers")
        end
    end
    local ui=setmetatable({},{__index=function() return text end})
    function ui:Row(label,detail,fn)
        view.actions[label]=fn
        view[label]=detail
    end
    function ui:Merchant(name,place,detail,price,tap,free)
        for _,v in ipairs({name,place,detail,price}) do text(self,v) end
        local key=t.S.Key(name)
        assert(not view.rows[key],"duplicate vendor "..key)
        local r={place=place,detail=detail,price=price,tap=tap,free=free}
        view.rows[key]=r
        view.rows[#view.rows+1]=r
    end
    function ui:Product(_,name,detail,n,minus,plus)
        text(self,detail)
        view.products[#view.products+1]={name=name,detail=detail,n=n,plus=plus}
    end
    function ui:Action(label,fn)
        text(self,label)
        view.actions[label]=fn
    end
    function ui:Toggle(label,_,fn) view.actions[label]=fn end
    function ui:Pair(a,fa,b,fb) self:Action(a,fa) self:Action(b,fb) end
    t.S.Renderer(page)(ui)
    return view
end
local function listings(t,expected)
    local rows=draw(t,"eats").rows
    assert(#rows==expected,("expected %d kitchens, got %d"):format(expected,#rows))
    return rows
end
local function terms(row)
    assert(row and row.price=="1g 23s 45c" and row.place=="Ironforge")
    assert(row.detail:find("Water R7",1,true) and row.detail:find("Food R6",1,true))
    assert(not row.free,"legacy advert cannot promise free travel")
end

-- Wuber 2.9.28 distinguishes a listed channel, the game's answer, a buyer
-- listening to it and the outbox accepting E. Only the last one spends
-- the shared minute. No Wuber source is loaded or executed.
local function dormant(t)
    local w=t.env.Wuber
    local e=w.Eats
    local d={joins=0,checks=0,tries=0,at=-1000,wire={}}
    t.env.UnitIsDeadOrGhost=function() return d.dead==true end
    w.VERSION,w.loggedIn="2.9.28",true
    w.CHANNEL_SLOTS_ON,w.CHANNEL_CYCLE_ON=true,true
    w.UI=w.UI or {IsShown=function() return false end}
    w.UI.Show=function() t.unsafe=t.unsafe+1 end
    e.IsMage=function() return d.mage==true end
    e.Delivering=function() return d.delivering==true end
    e.MyOrder=function() return d.order end
    d.original=function() return d.low==true end
    e.Listening=d.original
    local function used() return w.UI.IsShown() or e.Listening() end
    local function why()
        if d.reason then return d.reason end
        if t.env.GetTime()-d.at<60 then return "minute" end
    end
    local mods={["UI.Eats.Offer"]={Listening=d.original},["Net.ChannelSlots"]={inUse=used},
        ["Eats.Mage"]={askWhy=why},["Net.Channels"]={off=function() return d.paused==true end}}
    local other=w.Mod
    w.modules=w.modules or {}
    for k in pairs(mods) do w.modules[k]={} end
    w.Mod=function(k) return mods[k] or other and other(k) end
    w.OnNetwork=function() return d.answered==true end
    w.CheckChannel=function(join)
        assert(join)
        d.checks=d.checks+1
        if used() and not d.paused then
            d.joins=d.joins+1
            d.listed=true
        end
        return w.OnNetwork()
    end
    e.AskMages=function()
        d.tries=d.tries+1
        if d.broken then error("outbox unavailable") end
        if why() or not used() or not w.OnNetwork() or d.throttled then return false end
        t.asks=t.asks+1
        d.at=t.env.GetTime()
        d.wire[#d.wire+1]=d.at
        return true
    end
    return d
end

if ...=="fixtures" then return phone,draw,courier,native,dormant end

-- A well-fed rider with no open Wuber UI has no channel role. The buyer
-- page must make one request after the join answer, including on /reload
-- where the channel can already be up but reject E for lack of a role.
for _,connected in ipairs({false,true}) do
    local t=phone(true)
    local d=dormant(t)
    local w=t.env.Wuber
    d.answered=connected
    t:open()
    if not connected then
        assert(d.joins==1,"no active kitchen listener for a dormant rider")
        t:wait(3)
        assert(d.tries==0 and d.listed,"a number alone is not a join answer")
        d.answered=true
        t.events.NETWORK(true)
        t:wait(1)
    end
    t:queries(1,0,1)
    assert(d.tries==1 and not w.UI.IsShown())
    t.rows={courier(baker)}
    t.events.EATS("couriers")
    t:wait(1)
    terms(listings(t,1)[1])
    t.F:Refresh()
    draw(t,"eats").actions["Find mages"]()
    t:wait(21)
    assert(w.Eats.Listening==d.original)
    t:queries(1,0,1)
end

-- Neither a blocked setting nor an unrecognised implementation may be
-- overridden to wake the other add-on. Keep the native catalog active.
for _,cause in ipairs({"choice","version","testbuild","replacement","mage","delivering","order","card","off",
    "raid","dead","blocked","paused","recent","exception","locked","unknown"}) do
    local t=phone(true)
    local d=dormant(t)
    local w=t.env.Wuber
    if cause=="choice" then w.db.eatsOffers,w.db.eatsMark=false,false
    elseif cause=="version" then w.VERSION="2.9.29"
    elseif cause=="testbuild" then w.IsTestBuild=function() return true end
    elseif cause=="replacement" then w.Eats.Listening=function() return false end
    elseif cause=="mage" then d.mage=true
    elseif cause=="delivering" then d.delivering=true
    elseif cause=="order" then d.order={state="waiting"}
    elseif cause=="card" then t.cardHidden=true
    elseif cause=="off" then t.off=true
    elseif cause=="raid" then t.env.IsInRaid=function() return true end
    elseif cause=="dead" then d.dead=true
    elseif cause=="blocked" then w.net={cantSend=true}
    elseif cause=="paused" then d.paused=true
    elseif cause=="recent" then d.at=t.env.GetTime()
    elseif cause=="exception" then w.Eats.Listening=function() error("unknown") end
    elseif cause=="locked" then t.locked=true
    elseif cause=="unknown" then w.modules["Eats.Mage"]=nil end
    local before=w.Eats.Listening
    t:open()
    t:wait(2)
    assert(d.tries==0 and d.joins==0 and w.Eats.Listening==before,cause)
    t:queries(cause=="locked" and 0 or 1,0,0)
end
-- A delayed acceptance has its own minute. Reopening after just the
-- native minute elapsed must neither double-send nor lose the later ask.
do
    local t=phone(true)
    local d=dormant(t)
    t:open()
    t:wait(5)
    d.answered=true
    t:wait(55)
    draw(t,"eats").actions["Find mages"]()
    t:queries(2,0,1)
    t:wait(6)
    draw(t,"eats").actions["Find mages"]()
    t:queries(2,0,2)
    assert(d.wire[2]-d.wire[1]>=60)
end

-- Consent, session and owner identity are live checks during the wait.
for _,cause in ipairs({"choice","shared","meal","home","menu","combat","logout","leave","off","order","pause",
    "replace","replaceOwner","replaceEats","lock","timeout","external","exception","throttle","recent","low"}) do
    local t=phone(true)
    local d=dormant(t)
    local w=t.env.Wuber
    local e=w.Eats
    t:open()
    assert(e.Listening~=d.original and e.Listening() and d.joins==1)
    local old,expected=e.Listening,d.original
    if cause=="choice" then w.db.eatsOffers,w.db.eatsMark=false,false
    elseif cause=="shared" then assert(t.S.SetWuberEnabled(false) and e.Listening==d.original)
    elseif cause=="meal" then t.S.db.services.meals.enabled=false
    elseif cause=="home" then t.F:Home()
    elseif cause=="menu" then t.S.Go("foodsettings")
    elseif cause=="combat" then t.env.fire("PLAYER_REGEN_DISABLED")
    elseif cause=="logout" then t.env.fire("PLAYER_LOGOUT")
    elseif cause=="leave" then t.env.fire("PLAYER_LEAVING_WORLD")
    elseif cause=="off" then t.off=true t.events.EATS("off")
    elseif cause=="order" then d.order={state="accepted"}
    elseif cause=="pause" then d.paused=true
    elseif cause=="replace" then expected=function() return false end e.Listening=expected
    elseif cause=="replaceOwner" then t.env.Wuber={db={}}
    elseif cause=="replaceEats" then w.Eats={}
    elseif cause=="lock" then t.locked=true
    elseif cause=="timeout" then t:wait(21)
    elseif cause=="external" then d.answered=true assert(e.AskMages())
    elseif cause=="exception" then d.broken=true
    elseif cause=="throttle" then d.throttled=true
    elseif cause=="recent" then d.at=t.env.GetTime()
    elseif cause=="low" then d.low=true t.F:Home() assert(old()) end
    d.answered=true
    t:wait(2)
    if cause=="throttle" then
        assert(d.tries==1 and t.asks==0)
        d.throttled=false
        t:wait(2)
        assert(d.tries==2 and t.asks==1)
        t:wait(17)
    elseif cause=="exception" then assert(d.tries==1)
    elseif cause~="external" then assert(d.tries==0,cause) end
    assert(e.Listening==expected and old()==d.original(),cause)
    t:queries(1,0,(cause=="throttle" or cause=="external") and 1 or 0)
end
-- A listener already active in Wuber must not be wrapped.
do
    local t=phone(true)
    local d=dormant(t)
    d.low,d.answered=true,true
    t:open()
    t:queries(1,0,1)
    assert(t.env.Wuber.Eats.Listening==d.original)
end

-- Outside the flagged login sample, only an accepted buyer open may search.
for _,loaded in ipairs({false,true}) do
    local t=phone(loaded)
    local w,a=loaded and 0 or 1,loaded and 1 or 0
    t.S.Open("foodhistory")
    t.F:Refresh()
    t.F:Dock()
    t:wait(2)
    t:queries(0,0,0)
    t:open()
    t:queries(1,w,a)
    t.F:Refresh()
    t.env.fire("BAG_UPDATE_DELAYED")
    t.S.Go("foodhistory")
    t.S.Back()
    t:wait(59)
    t.F:Home()
    t:open()
    t:queries(1,w,a)
    t:wait(1)
    t.F:Refresh()
    t:queries(1,w,a)
    t.F:Home()
    t:open()
    t:queries(2,2*w,2*a)
    t.F:Dock()
    t:wait(65)
    t:queries(2,2*w,2*a)
end

-- One throttled submit must not release a delayed second packet once
-- the menu is gone. The control case remains on screen for the retry.
for _,destination in ipairs({"history","dock","combat","stay"}) do
    local t=phone(false)
    t.throttle=true
    t:open()
    assert(#t.sent==1,"expected a throttled search")
    if destination=="history" then t.S.Go("foodhistory")
    elseif destination=="dock" then t.F:Dock()
    elseif destination=="combat" then t.env.fire("PLAYER_REGEN_DISABLED") t.env.fire("PLAYER_REGEN_ENABLED") end
    t.throttle=false
    t:wait(20)
    if destination=="stay" then
        assert(#t.sent==3 and t.sent[1].text==t.sent[2].text,"no foreground retry")
    else assert(#t.sent==1,"background kitchen query after "..destination) end
end

for _,loaded in ipairs({false,true}) do
    local t=phone(loaded)
    t.locked=true
    t:open()
    t.locked=false
    t.F:Refresh()
    t:wait(5)
    t:queries(0,0,0)
end

-- Each opt-out is independent. Native search still runs when only the
-- compatible feed is suppressed. No opt-out may be changed by navigation.
for _,loaded in ipairs({false,true}) do
    for _,flag in ipairs({"bridge","compat","enabled"}) do
        local t=phone(loaded)
        local prefs=({bridge=t.S.prefs,compat=t.S.db.network,enabled=t.S.db.services.meals})[flag]
        prefs[flag]=false
        t.rows={courier(baker)}
        t:open()
        t:deliver(baker,old)
        t:deliver(other,native)
        t:wait(1)
        local own=flag=="enabled" and 0 or 1
        t:queries(own,0,0)
        local rows=listings(t,own)
        assert((own==0 or rows[other:lower()]) and prefs[flag]==false and t.reads==0,flag)
    end
end

-- The settings shortcut must be usable without first pinging either owner.
do
    local t=phone(true)
    local pings=0
    t.env.Wuber.API={Drivers=function() return {} end}
    t.env.Wuber.Ping=function() pings=pings+1 return true end
    t.env.P:AppCommand("soulber","legacy")
    t:wait(1)
    assert(t.S.Current()=="legacy" and t.S.WuberEnabled() and pings==0)
    t:queries(0,0,0)
    assert(t.S.SetWuberEnabled(false))
    t:open()
    t:queries(1,0,0)
    local toggle
    draw(t,"eats").actions.Options()
    assert(t.S.Current()=="foodsettings")
    t.S.Renderer("foodsettings")(setmetatable({Toggle=function(_,name,on,action)
        if name=="Shared offers (Taxi + food)" then assert(not on) toggle=action end
    end},{__index=function() return function() end end}))
    assert(toggle and toggle(true) and t.S.db.network.compat and t.S.prefs.bridge)
    t.S.Back()
    t:wait(60)
    draw(t,"eats").actions["Find mages"]()
    t:queries(2,0,1)
    assert(pings==0)
end

-- A broken or partial optional owner cannot disable the native catalog.
for _,fault in ipairs({"api","list","ask","partial","unknown"}) do
    local t=phone(true)
    local e=t.env.Wuber.Eats
    local function unavailable() error("provider unavailable") end
    if fault=="api" then t.env.Wuber.Eats=nil
    elseif fault=="list" then e.Couriers=unavailable
    elseif fault=="ask" then e.AskMages=unavailable
    elseif fault=="partial" then t.env.Wuber.db=nil
    else
        local stale,empty,future=courier("Stale"),courier("Empty"),courier("Future")
        stale.at,stale.age=nil,nil
        empty.water,empty.food,empty.maxWater,empty.maxFood=0,0,0,0
        future.at=t.env.GetTime()+10
        t.rows={stale,empty,future}
    end
    t:open()
    t:deliver(other,native)
    assert(listings(t,1)[other:lower()])
    t:queries(1,0,(fault=="list" or fault=="unknown") and 1 or 0)
end

-- A hidden Wuber card cannot be asked. A disabled provider must not even
-- be read. Both cases still have the native iPeel connection.
for _,flag in ipairs({"cardHidden","off"}) do
    local t=phone(true)
    t[flag]=true
    t:open()
    t:queries(1,0,0)
    if flag=="off" then assert(t.reads==0) end
end

-- Wuber absent. Use real CHAT_MSG_ADDON ingress, including the Forever
-- fields for the local channel number and name. Never call an inbox directly.
do
    local t=phone(false)
    t:open()
    t:deliver(baker,old,99)
    t:deliver("Enemy Mage",(old:gsub("~A~","~H~")))
    t:deliver("Foreign Mage",(old:gsub("A6939","B6939")))
    t:deliver("Free Mage",(old:gsub("12345","0")))
    t:deliver("Empty Mage","E~1~e1~1~A~5~0~12345~1455~3~00~0~0~A6939")
    t.S.db.rider.hidden["hidden mage"]="Hidden Mage"
    t:deliver("Hidden Mage",old)
    listings(t,0)
    t:deliver(baker,old)
    t:deliver("Poppy-Seed",old)
    t:deliver(other,native)
    local rows=listings(t,2)
    terms(rows[baker:lower()])
    assert(rows[1]==rows[other:lower()] and rows[1].price=="11s" and rows[1].place=="Stormwind City")
    t:deliver(baker,native)
    t:deliver(baker,old)
    t:deliver(baker,(old:gsub("e1~1","e1~0")))
    assert(listings(t,2)[baker:lower()].price=="11s","legacy update displaced the phone quote")
    t:deliver(other,(native:gsub("e1~1","e1~0")))
    t:deliver(baker,(native:gsub("e1~1","e1~0")))
    listings(t,0)
    t:deliver(other,old)
    t:deliver(other,(old:gsub("e1~1","e1~0")))
    listings(t,0)
    t:queries(1,1,0)
end

-- Wuber active. Its public snapshots contain age and counts, not the
-- original faction or a second channel to register.
do
    local t=phone(true)
    local a,b=courier(baker),courier(other)
    local masked,foreign,wrong=courier("Masked Mage"),courier("Far Mage"),courier("Odd Mage")
    masked.fee,foreign.ruleset,wrong.key=t.secret,"B","wrong"
    t.hidden="silent mage"
    t.rows={masked,foreign,wrong,courier("Silent Mage"),a,b,courier(baker)}
    t:open()
    assert(t.reads>0,"open did not consult Couriers")
    t:deliver(other,native)
    local rows=listings(t,2)
    terms(rows[baker:lower()])
    assert(rows[other:lower()].price=="11s" and rows[other:lower()].free)
    t.S.db.rider.hidden[baker:lower()]=baker
    assert(listings(t,1)[other:lower()])
    t.S.db.rider.hidden[baker:lower()]=nil
    t.rows={a}
    assert(t.events.EATS,"missing kitchen updates")("couriers")
    t:wait(1)
    terms(listings(t,2)[baker:lower()])
    a.fee=2500
    t.events.EATS("couriers")
    t:wait(1)
    assert(t:caption("25s"),"kitchen price change did not refresh the visible phone")
    assert(listings(t,2)[baker:lower()].price=="25s")
    local expired=courier("Cold Mage")
    expired.age=151
    t.rows={expired}
    t.events.EATS("couriers")
    t:wait(1)
    assert(not t:caption("25s"),"withdrawn kitchen remained on screen")
    assert(listings(t,1)[other:lower()],"withdrawn or expired courier stayed visible")
    t:queries(1,0,1)
end

-- A provider may return the same cached row to every redraw. Its original
-- clock, not the latest read, must bound visibility even without an event.
do
    local t=phone(true)
    local row=courier(baker)
    row.at=t.env.GetTime()
    t.rows={row}
    t.env.Wuber.Eats.OpenCouriers=t.env.Wuber.Eats.Couriers
    t:open()
    assert(t:caption(baker))
    t:wait(149)
    terms(listings(t,1)[1])
    t:wait(2)
    assert(not t:caption(baker),"cached merchant did not expire on screen")
    listings(t,0)
    t:queries(1,0,1)
end

-- No speculative menu before choosing a seller. Long lists scroll without
-- a numbered pager. Back restores the previous viewport, even after repaint.
do
    local t=phone(true)
    t:open()
    assert(#draw(t,"eats").products==0)
    t.S.Go("cart")
    assert(#draw(t,"cart").products==0)
    t.S.Back()
    for i=1,18 do t.rows[i]=courier("Seller "..string.char(64+i)) end
    t.events.EATS("couriers")
    t:wait(1)
    local pane=assert(t.F.messageScroll)
    assert(pane.max>pane.height and pane.position==0)
    pane:move(pane.max,true)
    local endAt=pane.max
    t.F:Refresh()
    assert(t.F.messageScroll.position==endAt)
    listings(t,18)[18].tap()
    t.S.Back()
    assert(t.F.messageScroll.position==endAt)
    t:queries(1,0,1)
end
-- Crossing the drag threshold and returning to the same pixel is not a
-- search, even at a scroll limit. A new click or keyboard press still works.
for _,key in ipairs({false,true}) do
    local t=phone(true)
    t:open()
    for i=1,18 do t.rows[i]=courier("Seller "..string.char(64+i)) end
    t.events.EATS("couriers")
    t:wait(61)
    local b=assert(t:button("Find mages"))
    local ui=t.ui
    t:queries(1,0,1)
    ui.cursor(180,310)
    b:run("OnMouseDown","LeftButton")
    ui.cursor(180,190)
    b:run("OnUpdate",.016)
    ui.cursor(180,310)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    t:queries(1,0,1)
    if key then
        local pool=t.F.pool.Button
        for i=1,pool.used do
            t.F:Key("NEXT")
            if pool[t.F.current]==b then break end
        end
        assert(pool[t.F.current]==b)
        t.F:Key("USE")
    else ui.press(b) end
    t:wait(1)
    t:queries(2,0,2)
end
-- A channel that takes several seconds to join can still accept the ask.
-- The phone cannot impersonate an open window or retry after the user left.
for _,scenario in ipairs({"late","leave","offline","disabled"}) do
    local t=phone(true)
    local w=t.env.Wuber
    local checks,shown,online=0,false,false
    w.OnNetwork=function() return online end
    w.CheckChannel=function(force) assert(force) checks=checks+1 return false end
    w.UI={IsShown=function() return shown end,Toggle=function(open) assert(open) shown=true end}
    t:open()
    t:queries(1,0,0)
    assert(checks==1 and not shown)
    assert(not draw(t,"eats").actions["Shared network asleep"])
    t:wait(3)
    if scenario=="leave" then t.F:Dock()
    elseif scenario=="disabled" then assert(t.S.SetWuberEnabled(false))
    elseif scenario=="offline" then
        t:wait(20)
        w.UI.Show=function() end
        w.Eats.OpenOrder=function(kind)
            assert(kind==nil and not shown)
            shown=true
            return true
        end
        assert(not draw(t,"eats").actions["Shared network asleep"] and not shown)
    end
    online=true
    t:wait(2)
    t:queries(1,0,scenario=="late" and 1 or 0)
    assert(checks==1 and not shown)
end
-- A seller may offer generic stacks with an explicit zero rank.
for _,quantity in ipairs({"r",20}) do
    local t=phone(true)
    local c=courier(baker)
    c.water,c.maxWater,c.food,c.maxFood=quantity,0,0,0
    t.rows={c}
    t:open()
    listings(t,1)[1].tap()
    local menu=draw(t,"menu")
    assert(#menu.products==1 and menu.products[1].name=="Water (check rank)")
    menu.products[1].plus()
    menu.products[1].plus()
    assert(t.S.FoodStatus()==(quantity=="r" and 2 or 1))
end
-- The provider double mirrors the public buyer API. Its events occur
-- synchronously, before the call that created the order returns.
local function bridge(scenario)
    local t=phone(true)
    local row=courier(baker)
    t.rows={courier(other),row}
    local w=t.env.Wuber
    local e=w.Eats
    local id="abcY78"
    e.OpenOrder=function() error("must never redirect to the first available mage") end
    e.OpenCouriers=e.Couriers
    e.MyLevel=function() return 60 end
    e.RankChoices=function(kind,lv,options)
        assert(lv==60)
        if kind=="water" then
            if options.maxWater==6 then return {{id=8078,rank=6,minLevel=45}} end
            return {{id=8079,rank=7,minLevel=55,best=true,ready=true},{id=8078,rank=6,minLevel=45}}
        end
        return {{id=8076,rank=6,minLevel=45,ready=true}}
    end
    function e.Order(key) assert(key==id) return t.ticket end
    function e.MyOrder() return t.ticket end
    function e.PlaceOrder(key,rows,limit)
        assert(not t.placed and key==row.key and #rows==1 and rows[1].item==8079 and rows[1].stacks==2 and limit==12345)
        t.placed=true
        if scenario=="send" or scenario=="fee" then return nil,scenario end
        t.ticket={id=id,role="buyer",mage=key,mageName=baker,rows=rows,fee=limit,at=t.env.GetTime(),map=1457,state="waiting"}
        t.events.EATS("order")
        if scenario=="throws" then error("ambiguous delivery") end
        return id
    end
    function e.CancelOrder(key)
        assert(key==id and not t.cancelled)
        t.cancelled=true
        t.ticket.state="cancelled"
        t.events.EATS("ended")
        return true
    end
    function e.TrackOf(key) assert(key==id) return {peer={age=0.5,stage="r"}} end
    function e.Seen(key) assert(key==id) return t.seen end
    function e.GotIt(key)
        assert(key==id and t.ticket.state=="accepted")
        t.seen="buyer"
        t.ticket.state="delivered"
        t.events.EATS("delivered")
        return true
    end
    function e.Rate(key,stars,tag)
        assert(key==id and stars==5 and not tag and t.seen and not t.rated)
        t.rated=true
        return true
    end
    t:open()
    listings(t,2)[baker:lower()].tap()
    local menu=draw(t,"menu")
    assert(#menu.products==2 and menu.products[1].detail:find("Lv 55",1,true))
    menu.products[1].plus()
    menu.products[1].plus()
    draw(t,"menu").actions["View cart  /  2 stacks"]()
    assert(draw(t,"cart").actions["Order for 1g 23s 45c"])()
    assert(not t.placed,"order before confirmation")
    if scenario=="changed" then row.fee=2500
    elseif scenario=="rank" then row.maxWater=6
    elseif scenario=="withdrawn" then t.rows={}
    elseif scenario=="off" then t.off=true
    elseif scenario=="locked" then w.net={cantSend=true}
    elseif scenario=="otherOrder" then t.ticket={state="accepted"} end
    t:confirm()
    t:wait(1)
    t:queries(1,0,1)
    if not t.placed then
        assert(({changed=true,rank=true,withdrawn=true,off=true,locked=true,otherOrder=true})[scenario] and t.S.Current()=="cart",scenario)
        return
    end
    if scenario=="send" or scenario=="fee" then assert(t.S.Current()=="cart") return end
    assert(t.S.Current()=="delivery" and not t.S.SetWuberEnabled(false))
    if scenario=="throws" or scenario=="swapped" or scenario=="lost" then
        if scenario=="swapped" then t.ticket.mage=other:lower()
        elseif scenario=="lost" then w.Eats=nil end
        t:wait(3)
        local actions=draw(t,"delivery").actions
        assert(not actions["Cancel delivery"],scenario)
        actions["Stop local tracking"]()
        t:confirm()
        assert(not t.cancelled)
    elseif scenario=="timeout" then
        t:wait(46)
        assert(select(2,t.S.FoodStatus())=="Waiting","native deadline advanced a provider order")
        t.ticket.state="noanswer"
        t.events.EATS("ended")
        t:wait(1)
    else
        t.ticket.state="accepted"
        t.events.EATS("accepted")
        t:wait(1)
        assert(select(2,t.S.FoodStatus())=="Track" and t:caption("On the way / Darnassus"))
        if scenario=="cancel" then
            draw(t,"delivery").actions["Cancel delivery"]()
            assert(not t.cancelled)
            t:confirm()
            assert(t.cancelled)
        else
            draw(t,"delivery").actions["Confirm I received the order"]()
            assert(not t.seen)
            t:confirm()
            draw(t,"delivery").actions["Rate your order"]()
            local rate=draw(t,"feedback").actions["5 / 5"]
            assert(t.S.SetWuberEnabled(false))
            rate()
            assert(not t.rated)
            assert(t.S.SetWuberEnabled(true))
            rate()
            assert(t.rated)
        end
    end
    assert(select(3,t.S.FoodStatus())=="cart")
    t:queries(1,0,1)
end
for _,scenario in ipairs({"changed","rank","withdrawn","off","locked","otherOrder","send","fee","throws","swapped","lost","timeout","cancel","received"}) do bridge(scenario) end

-- Keep a real confirmation open across a change of price and a timeout.
-- A matching positive control proves that the same input can place an order.
for _,scenario in ipairs({"changed","expired","current"}) do
    local t=phone(false)
    t:open()
    t:deliver(baker,old)
    local row=listings(t,1)[1]
    terms(row)
    row.tap()
    local menu=draw(t,"menu")
    assert(t:caption("In stock / Water 40 / Food 20"))
    assert(#menu.products==2 and menu.products[1].detail:find("1+ ready",1,true))
    menu.products[1].plus()
    t.S.Go("cart")
    assert(draw(t,"cart").actions["Request at 1g 23s 45c"],"missing quote")()
    if scenario=="changed" then t:deliver(baker,(old:gsub("12345","2500")))
    elseif scenario=="expired" then t:wait(151) end
    t:queries(1,1,0)
    t:confirm()
    t:wait(1)
    if scenario=="current" then
        local m=t.sent[3]
        assert(#t.sent==3 and m.route=="WHISPER" and m.target==baker and m.prefix=="WUBER")
        assert(m.text:match("^O~1~o~e1~%x%x%x%x%x%x~1457~8079x1~60~0$") and t.S.Current()=="delivery")
    else
        t:queries(1,1,0)
        assert(t.S.Current()=="cart" and not t:button("Confirm"),"stale order was not rejected")
    end
end
-- Deferred whispers must still match the original order and permission.
for _,legacy in ipairs({false,true}) do
    local offer=legacy and old or native
    for _,scenario in ipairs({"cancel","fee","withdraw","stock","map","retry","position","revoke","close"}) do
        local t=phone(false)
        local pin=scenario=="position" or scenario=="revoke" or scenario=="close"
        t.S.db.services.meals.track=pin
        t:open()
        t:deliver(baker,offer)
        listings(t,1)[1].tap()
        draw(t,"menu").products[1].plus()
        t.S.Go("cart")
        assert(draw(t,"cart").actions[legacy and "Request at 1g 23s 45c" or "Order for 11s"])()
        t.throttle=not pin
        t:confirm()
        assert(#t.sent==3)
        local m=t.sent[3]
        local id=assert(m.text:match("O~1~o~e1~(%x+)"))
        if pin then
            function t.env.C_Map.GetPlayerMapPosition() return {GetXY=function() return .4,.5 end} end
            t.env.fire("CHAT_MSG_ADDON",m.prefix,(legacy and "O" or "EXO").."~1~a~e1~"..id.."~0"..
                (legacy and "" or "~1100~A~1453"),"WHISPER",baker)
            t.throttle=true
            t:wait(1)
            assert(t.sent[4] and t.sent[4].text:find("~400~500",1,true))
            m=t.sent[4]
        end
        if scenario=="cancel" or scenario=="close" then
            draw(t,"delivery").actions["Cancel delivery"]()
            t:confirm()
        elseif scenario=="fee" then t:deliver(baker,(offer:gsub(legacy and "12345" or "1100","2500")))
        elseif scenario=="withdraw" then t:deliver(baker,(offer:gsub("e1~1","e1~0")))
        elseif scenario=="stock" then
            t:deliver(baker,(legacy and offer:gsub("~76~64","~06~0") or offer:gsub("0000002","0000000")))
        elseif scenario=="map" then function t.env.C_Map.GetBestMapForUnit() return 1453 end
        elseif scenario=="revoke" then
            local toggle=assert(draw(t,"delivery").actions["Share position after acceptance"])
            toggle(false)
            toggle(true)
        end
        t.throttle=false
        t:wait(6)
        local seen=0
        for _,sent in ipairs(t.sent) do if sent.text==m.text then seen=seen+1 end end
        assert(seen==((scenario=="retry" or scenario=="position") and 2 or 1),m.prefix.." "..scenario.." retried "..seen)
        if not pin and scenario~="retry" then assert(select(3,t.S.FoodStatus())=="cart",scenario) end
    end
end
do
    local t=phone(false)
    function t.env.UnitClass() return "Mage","MAGE" end
    function t.env.GetItemCount(id) return id==8079 and 40 or 0 end
    t.S.Open("pantry")
    draw(t,"pantry").actions["Open kitchen  /  50s"]()
    t.throttle=true
    t:confirm()
    assert(#t.sent==1 and t.sent[1].text:find("~e1~1~",1,true))
    draw(t,"pantry").actions["Close kitchen"]()
    t.throttle=false
    t:wait(8)
    assert(#t.sent==3)
    for i=2,3 do assert(t.sent[i].text:find("~e1~0~",1,true)) end
end
-- Two isolated phones. Route actual packet bytes between their event buses,
-- once on the native lane with Wuber loaded on the buyer, once on the
-- compatible lane alone. Both ends are iPeel, never the third-party addon.
for _,legacy in ipairs({false,true}) do
    local buyer,mage=phone(not legacy),phone(false)
    local prefix=legacy and "WUBER" or "SOULBER"
    local function relay(from,to,pattern)
        local delivered=0
        for _,msg in ipairs(from.sent) do
            if msg.prefix==prefix and msg.text:match(pattern) then
                local sender=from.env.UnitName("player")
                if msg.route=="CHANNEL" then
                    to:deliver(sender,msg.text,msg.target)
                else
                    assert(msg.route=="WHISPER" and msg.target==to.env.UnitName("player"))
                    to.env.fire("CHAT_MSG_ADDON",msg.prefix,msg.text,msg.route,sender)
                    to:check()
                end
                delivered=delivered+1
            end
        end
        assert(delivered==1,"expected one "..prefix.." packet for "..pattern)
    end
    function mage.env.UnitName(unit) if unit=="player" then return baker end end
    function mage.env.UnitClass() return "Mage","MAGE" end
    function mage.env.GetItemCount(id) return id==8079 and 40 or 0 end
    mage.S.Open("pantry")
    draw(mage,"pantry").actions["Open kitchen  /  50s"]()
    assert(#mage.sent==0)
    mage:confirm()
    assert(#mage.sent==2 and not mage.S.SetWuberEnabled(false))
    mage.sent={}
    mage:wait(16)
    if not legacy then buyer.rows={courier(baker)} end
    buyer:open()
    relay(buyer,mage,"E~1~e1~a~A$")
    relay(mage,buyer,"E~1~e1~1~A~40~0~5000~1457~")
    local row=listings(buyer,1)[1]
    assert(row.price=="50s" and row.place=="Darnassus")
    row.tap()
    local menu=draw(buyer,"menu")
    menu.products[1].plus()
    buyer.S.Go("cart")
    draw(buyer,"cart").actions[legacy and "Request at 50s" or "Order for 50s"]()
    buyer:confirm()
    relay(buyer,mage,"O~1~o~e1~")
    mage:wait(2)
    draw(mage,"pantry").actions.Accept()
    relay(mage,buyer,"O~1~a~e1~")
    assert(select(2,buyer.S.FoodStatus())=="Track" and select(2,mage.S.FoodStatus())=="Track")
    mage:wait(2)
    draw(mage,"delivery").actions["On my way"]()
    relay(mage,buyer,"O~1~m~e1~%w+~r~~~~~0$")
    draw(buyer,"delivery").actions["Cancel delivery"]()
    buyer:confirm()
    relay(buyer,mage,"O~1~x~e1~%w+~c$")
    assert(select(3,buyer.S.FoodStatus())=="cart" and select(3,mage.S.FoodStatus())=="cart")
    buyer:check()
    mage:check()
end
print("PASS DoughDash search, opt-outs, scrolling, targeted checkout, revalidation and two-phone order lifecycles")
