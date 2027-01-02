-- #53. Full manifest, fictional scores, fresh Lua globals for each character.
-- Run from the repository root in Lua 5.1. No client or SavedVariables access.
local failures={}
local function check(name,scenario)
    local g=setmetatable({},{__index=_G})
    g._G=g
    local function load(path,...) return setfenv(assert(loadfile(path)),g)(...) end
    local ui=load("tests/alpha/wow.lua")
    local me="Player-1-AABB"
    local card={guid=me,faction=1}
    local epoch,phase,start=1800000000,0,0
    function g.GetServerTime() return epoch+math.floor(g.GetTime()) end
    function g.UnitGUID() return me end
    function g.UnitRace() return "Night Elf","NightElf" end
    function g.UnitSex() return 2 end
    function g.GetBattlefieldArenaFaction() return 1 end
    g.C_PvP={
        GetActiveMatchState=function() return phase end,
        GetActiveMatchDuration=function() return phase==3 and g.GetServerTime()-start or 0 end,
        GetScoreInfoByPlayerGuid=function(id)
            if id==me then return card end
            return {guid=id,faction=0}
        end,
    }
    g.standing=9000
    g.C_Reputation={GetFactionDataByID=function(id)
        if id==509 then return {factionID=id,name="SyntheticFaction",reaction=6,currentStanding=g.standing,
            currentReactionThreshold=9000,nextReactionThreshold=21000} end
    end}
    g.PingfistDB={phone={startup=false,fieldCheck={state="armed"},partner={guide={state="done",tips=false}}}}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:match("^(%w+%.lua)")
        if file then load("iPeel/"..file,"iPeel",g.P) end
    end
    g.fire("PLAYER_LOGIN")
    g.fire("PLAYER_ENTERING_WORLD")
    g.advance(3)
    local F=g.P.Phone
    function g.enter()
        epoch=epoch+700
        card.killingBlows,card.deaths=nil,nil
        g.live,phase=true,2
        g.fire("PLAYER_ENTERING_WORLD")
        phase,start=3,g.GetServerTime()
        g.fire("PVP_MATCH_ACTIVE")
        g.advance(5)
    end
    function g.death()
        g.fire("PLAYER_DEAD")
        g.fire("PLAYER_ALIVE")
    end
    function g.score(k,d)
        card.killingBlows,card.deaths=k,d
        g.fire("UPDATE_BATTLEFIELD_SCORE")
    end
    function g.checkRadio(total,source)
        assert(#F.db.inbox.cheers==0 and F:Unread("cheer")==0 and #F.db.partner.milestones==0)
        local unread=F:Unread()
        F:Open("radio")
        assert(F.app=="radio" and F:Unread()==unread and #ui.sends==0)
        local labels={}
        for i=1,F.pool.Text.used do
            local t=F.pool.Text[i]
            if t:IsVisible() then labels[t:GetText()]=true end
        end
        assert(labels["1 of "..total.."   /   This session"],"Wrong number of scanner reports")
        assert(labels["Killing blow  /  "..source] and labels["Arathi Basin"])
    end
    function g.zone()
        g.fire("PLAYER_LEAVING_WORLD")
        g.advance(3)
        g.fire("PLAYER_ENTERING_WORLD")
    end
    function g.finish(k,d,late)
        card.killingBlows,card.deaths=k,d
        phase=5
        g.fire("PVP_MATCH_COMPLETE",1,g.GetServerTime()-start)
        if late then
            g.score(late,d)
            g.score(late,d)
        end
        g.advance(2)
        g.fire("PLAYER_LEAVING_WORLD")
        g.live,phase=false,0
        g.fire("PLAYER_ENTERING_WORLD")
        assert(#g.P.db.ledger.rows==1,"Expected one completed result")
        assert(#ui.sends==0,"Unexpected chat")
        return F.db.partner.history
    end
    g.enter()
    local t=F.db.fieldCheck
    assert(t.state=="recording" and t.code=="AB")
    local ok,err=pcall(scenario,g,t)
    if not ok then failures[#failures+1]=name.." | "..tostring(err) end
    print(ok and "PASS" or "FAIL",name,ok and "" or err)
end

check("Unknown final credit stays unknown in the receipt and terminal sample",function(g,t)
    local history=g.finish(nil,0)
    assert(t.state=="done" and t.k==nil and #history==0)
    local last=t.samples[#t.samples]
    assert(last.phase==5 and last.ko==nil,"A missing final card became a measured zero")
end)

check("An explicit zero is a valid result",function(g,t)
    local history=g.finish(0,0)
    assert(t.state=="done" and t.k==0 and t.samples[#t.samples].ko==0)
    assert(#history==1 and history[1].k==0 and history[1].photo<3)
end)

check("A new preparation on the same map cannot take over a partial recording",function(g,t)
    g.death()
    g.score(4,1)
    g.advance(2)
    assert(t.deaths==1 and t.samples[#t.samples].ko==4)
    g.fire("PLAYER_LEAVING_WORLD")
    g.enter()
    local history=g.finish(11,0)
    assert(#history==1 and history[1].d==0,"Death evidence crossed into a new match")
    assert(t.state=="left" and not t.finished and t.k==nil and t.samples[#t.samples].ko==4,
        "First receipt inherited a later match's score")
end)

check("A witnessed death vetoes a flawless picture across same-match zoning",function(g)
    g.death()
    g.zone()
    g.score(11,0)
    local history=g.finish(11,0)
    assert(#history==1 and history[1].k==11)
    assert(history[1].photo>=9 and history[1].photo<=11,
        "A contradictory zero after a loading screen granted a flawless picture")
end)

check("A lagging scorecard across same-match zoning cannot repeat a radio report",function(g)
    g.score(0,0)
    for i=1,5 do g.fire("PARTY_KILL",g.UnitGUID("player"),"Player-2-"..i) end
    assert(g.P.matchKills==5 and g.P.Phone:Unread()==0)
    g.checkRadio(5,"Direct")
    g.zone()
    g.score(5,0)
    g.advance(1.1)
    g.finish(5,0)
    g.checkRadio(5,"Direct")
end)

check("A known match start keeps the standing baseline through a loading screen",function(g)
    g.standing=9040
    g.zone()
    g.standing=9100
    g.finish(0,0)
    local s=g.P.Phone:FactionSnapshot("AB",true)
    assert(g.P.db.ledger.rows[1].rep==100 and s.n==1 and s.rows[1].gain==100,
        "A same-match world entry lost the original standing")
end)

check("One amended card, one private reaction, no identity in the local check",function(g,t)
    local F=g.P.Phone
    F:Team("SyntheticSender","SyntheticBody",false)
    g.score(4,1)
    g.advance(1.1)
    local history=g.finish(4,1,5)
    assert(#history==1 and history[1].k==5 and history[1].photo>=6 and history[1].photo<=8)
    g.checkRadio(5,"Final score")
    assert(g.P.db.ledger.rows[1].k==5 and F:Unread("partner6")==1)
    assert(t.received==1 and t.k==5 and t.d==1)
    local function inspect(tab)
        for k,v in pairs(tab) do
            assert(not tostring(k):find("Synthetic",1,true))
            if type(v)=="table" then inspect(v)
            elseif type(v)=="string" then
                assert(v=="AB" or v=="done" or v==g.P.version or v:match("^[AHNC?]+$"),"Private string")
            end
        end
    end
    inspect(t)
end)

assert(#failures==0,table.concat(failures,"\n"))
