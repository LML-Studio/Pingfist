-- Lua 5.1. Run from the repository root. The only roster on this phone is
-- fictional. Even the post office is a spy.
local names={"Alden","Mira","Bram","Hildi","Thalen","Selene","Dex","Tilly",
    "Drog","Kora","Silas","Vera","Hanu","Muna","Zalo","Zina"}
local races={"Human","Dwarf","NightElf","Gnome","Orc","Scourge","Tauren","Troll"}
local me,other="Player-1-AABB","Player-1-CCDD"
local secret,blocked={},{}
local failures,ran={},0
local function check(label,fn)
    ran=ran+1
    local ok,why=pcall(fn)
    if not ok then failures[#failures+1]=label.." | "..tostring(why) end
    print(ok and "PASS" or "FAIL",label,ok and "" or why)
end
local function copy(value)
    if type(value)~="table" then return value end
    local result={}
    for k,v in pairs(value) do result[k]=copy(v) end
    return result
end
local function last(rows) return rows[#rows] end
local function asset(id,n)
    return ("Album\\%s-%02d.blp"):format(names[id]:lower(),n)
end
local function publicOnly(t)
    for k,v in pairs(t) do
        for _,value in ipairs({k,v}) do
            if type(value)=="string" then
                for _,marker in ipairs({"Testfriend","PrivateRoster","DraftCanary","WhisperCanary","Player-"}) do
                    assert(not value:find(marker,1,true),"Personal data escaped the session")
                end
            end
        end
        if type(v)=="table" then publicOnly(v) end
    end
end

-- Each login starts a new manifest, timers and event handlers. Only synthetic
-- saved data crosses a reload. In particular no live high-water mark survives.
local function login(saved,phase,k,d)
    local g=setmetatable({},{__index=_G})
    g._G=g
    g.math=setmetatable({},{__index=math})
    local function load(path,...) return setfenv(assert(loadfile(path)),g)(...) end
    local ui=load("tests/alpha/wow.lua")
    g.ui=ui
    g.PingfistDB=copy(saved or {phone={startup=false,partner={guide={state="done",tips=false}}}})
    g.phase,g.live,g.epoch=phase or 0,phase~=nil,1800000000
    g.card={guid=me,faction=1,killingBlows=k,deaths=d}
    g.roster,g.rosterReads={},0
    function g.GetServerTime() return g.epoch+math.floor(g.GetTime()) end
    function g.issecretvalue(v) return v==secret end
    function g.canaccessvalue(v) return v~=blocked end
    function g.canaccesstable(t) return t~=blocked end
    function g.UnitGUID(unit) return unit=="player" and me or other end
    function g.UnitName(unit) return unit=="player" and "Playerone" or "PrivateRoster" end
    function g.UnitFullName(unit) return g.UnitName(unit),"Training" end
    function g.GetRealmID() return 42 end
    function g.GetCurrentRegion() return 1 end
    function g.GetNormalizedRealmName() return "Training" end
    function g.GetNumGroupMembers() return #g.roster end
    local function slot(unit)
        local i=tonumber(unit:match("^raid(%d+)$"))
        if i then g.rosterReads=g.rosterReads+1 end
        return g.roster[i] or {}
    end
    function g.UnitIsUnit(a,b) return a==b or slot(b).self==true end
    function g.UnitIsFriend(_,unit) return slot(unit).friend end
    function g.UnitRace(unit)
        if unit=="player" then return "Night Elf","NightElf" end
        return "Translated race",slot(unit).race
    end
    function g.UnitSex(unit) return unit=="player" and 2 or slot(unit).sex end
    function g.GetBattlefieldArenaFaction() return 1 end
    g.C_PvP={
        GetActiveMatchState=function() return g.phase end,
        GetActiveMatchDuration=function() return 120 end,
        GetScoreInfoByPlayerGuid=function(id)
            if id==me then return g.card end
            return {guid=id,faction=id==other and 1 or 0}
        end,
        CanDisplayDeaths=function() return not g.hideDeaths end,
    }
    local function send() ui.sends[#ui.sends+1]="unexpected transport" end
    g.C_ChatInfo={SendChatMessage=send,SendAddonMessage=send,SendAddonMessageLogged=send,
        InChatMessagingLockdown=function() return false end}
    g.SendAddonMessage,g.BNSendWhisper,g.InviteUnit=send,send,send
    g.C_PartyInfo={InviteUnit=send}
    for line in io.lines("iPeel/iPeel.toc") do
        local name=line:match("^(%w+%.lua)")
        if name then load("iPeel/"..name,"iPeel",g.P) end
    end
    g.fire("PLAYER_LOGIN")
    g.fire("PLAYER_ENTERING_WORLD")
    g.advance(3)
    local F=g.P.Phone
    assert(F.active and F.heart and F.letters)
    function g.enter()
        g.epoch=g.epoch+700
        g.live,g.phase=true,2
        g.card={guid=me,faction=1,killingBlows=0,deaths=0}
        g.fire("PLAYER_ENTERING_WORLD")
        g.phase=3
        g.fire("PVP_MATCH_ACTIVE")
    end
    function g.hit(i)
        g.fire("PARTY_KILL",me,"Player-2-"..i)
    end
    function g.score(total,deaths)
        g.card.killingBlows,g.card.deaths=total,deaths
        g.fire("UPDATE_BATTLEFIELD_SCORE")
    end
    function g.complete()
        g.phase=5
        g.fire("PVP_MATCH_COMPLETE",1,120)
    end
    function g.exit()
        g.fire("PLAYER_LEAVING_WORLD")
        g.live,g.phase=false,0
        g.fire("PLAYER_ENTERING_WORLD")
    end
    function g.result(total,deaths)
        local before=last(F.db.partner.history)
        g.enter()
        g.score(total,deaths)
        g.advance(1.1)
        g.complete()
        g.exit()
        local row=last(F.db.partner.history)
        assert(row and row~=before and row.k==total,"No new result for "..tostring(total))
        return row
    end
    function g.tap(caption)
        local pool=F.pool.Button
        for i=1,pool.used do
            local b=pool[i]
            if b.caption:GetText()==caption then return ui.press(b) end
        end
        for i=1,F.pool.Text.used do
            local t=F.pool.Text[i]
            if t:GetText()==caption then
                local x,y=t.point[4]+t.width/2,-t.point[5]+t.height/2
                for j=1,pool.used do
                    local b=pool[j]
                    local left,top=b.point[4],-b.point[5]
                    if x>=left and x<left+b.width and y>=top and y<top+b.height then return ui.press(b) end
                end
            end
        end
        error("Missing button "..caption)
    end
    function g.private()
        assert(#ui.sends==0,"A fictional text tried to leave the phone")
        publicOnly(g.P.db)
        publicOnly(g.PingfistWelcomeDB or {})
    end
    g.F=F
    return g
end
local function withPartner(id,inbox)
    return login({phone={startup=false,inbox=inbox,partner={race=math.ceil(id/2),gender=2-id%2,
        guide={state="done",tips=false}}}})
end
local function milestones(g,expected)
    local totals={}
    for _,r in ipairs(g.F.db.partner.milestones) do
        assert(r.photo>=12 and r.photo<=16 and not r.avatar and names[r.id] and r.total%5==0)
        assert(g.F.heart.reward(r):find(tostring(r.total),1,true))
        totals[#totals+1]=r.total
    end
    local got=table.concat(totals,",")
    assert(got==expected,"Expected ["..expected.."], got ["..got.."]")
    assert(g.F:Unread("cheer")==0 and not g.F.collectNotes)
end
local function archivedMilestones(g,expected)
    local rows=g.F.db.inbox.cheers
    local totals={}
    for _,r in ipairs(rows) do
        if r.photo then
            assert(r.photo>=12 and r.photo<=16 and r.id==r.avatar and r.total%5==0)
            assert(g.F.heart.reward(r):find(tostring(r.total),1,true))
            totals[#totals+1]=r.total
        else assert(not r.total) end
    end
    local got=table.concat(totals,",")
    assert(got==expected,"Expected ["..expected.."], got ["..got.."]")
end
local function ordinary(r,first)
    assert(r and r.photo>=first and r.photo<=first+2 and r.d~=0,"Expected ordinary scene "..first.." to "..(first+2))
end
local function flawless(r)
    assert(r and r.k>10 and r.d==0 and r.photo>=17 and r.photo<=21,"Expected a verified flawless picture")
end

check("72 prompts, two authored answers each, no reward in the composer",function()
    local g=login()
    local H,C=g.F.heart,g.F.letters
    assert(#H.lines==72 and #H.themes==8 and #C.voices==2)
    local seen={}
    for i,line in ipairs(H.lines) do
        assert(H.match(line[1]:upper())==i)
        assert(H.message({key=i,mine=true})==line[1])
        for v=1,2 do
            local body=H.message({key=i,voice=v})
            assert(body==line[1+v] and body:find("%S") and not seen[body],i)
            seen[body]=true
        end
        local scene=H.scene(i)
        assert(H.valid(i,scene) and (not scene or scene>=0 and scene<=11))
        for n=12,21 do assert(not H.valid(i,n)) end
    end
    for v=1,2 do
        assert(#C.voices[v].cheers==60)
        for i=1,60 do assert(C.cheer({line=i,voice=v})==C.voices[v].cheers[i]) end
        for n=17,21 do
            local text=H.perfect({photo=n,k=11,voice=v})
            assert(text:find("11",1,true) and not seen[text])
            seen[text]=true
        end
    end
    g.private()
end)

check("16 adult cast IDs, portrait cells, names, paths and retained voices",function()
    local g=login()
    local F=g.F
    F:Open("partnerPicker")
    local cells={}
    for i=1,F.pool.Image.used do
        local t=F.pool.Image[i]
        if t.file==g.P.media.."Album\\romance.blp" then cells[#cells+1]=t.tc end
    end
    assert(#cells==16)
    local expected={}
    for id,name in ipairs(names) do
        local tc=cells[id]
        local u,v=(id-1)%4,math.floor((id-1)/4)
        assert(tc[1]>=u/4 and tc[1]<tc[2] and tc[2]<=(u+1)/4,name)
        assert(tc[3]>=v/4 and tc[3]<tc[4] and tc[4]<=(v+1)/4,name)
        F.letters.choose(id)
        local p=F.db.partner
        assert(p.race==math.ceil(id/2) and p.gender==2-id%2 and F.letters.voice(id)==p.gender)
        F:Home()
        local row=g.result(11,0)
        flawless(row)
        assert(row.id==id and row.voice==p.gender and last(F:Previews()).title==name)
        expected[id]={file=g.P.media..asset(id,row.photo),text=F.heart.perfect(row)}
    end
    F.db.partner.voice=1
    g.private()
    g=login(g.P.db)
    F=g.F
    assert(#F.db.partner.history==16)
    for id,name in ipairs(names) do
        local row=F.db.partner.history[id]
        assert(row.id==id and F.heart.perfect(row)==expected[id].text,name)
        F:Thread("partner",id)
        assert(F.bar.title:GetText()==name)
        local found=false
        for i=1,F.pool.Image.used do
            if F.pool.Image[i].file==expected[id].file then found=true end
        end
        assert(found,"Wrong picture for "..name)
    end
    g.private()
end)

check("personal credit across deaths, duplicate sources, batch and next field",function()
    local g=withPartner(6)
    local F=g.F
    g.enter()
    g.fire("PARTY_KILL",other,"Player-2-1")
    g.fire("PARTY_KILL",me,other)
    g.fire("PARTY_KILL",me,"Creature-2-2")
    g.fire("PARTY_KILL",secret,"Player-2-2")
    assert(g.P.matchKills==0)
    for i=1,4 do g.hit(i) g.hit(i) end
    assert(g.P.matchKills==4 and F.life==4)
    milestones(g,"")
    g.fire("PLAYER_DEAD")
    g.fire("PLAYER_DEAD")
    g.fire("PLAYER_ALIVE")
    g.hit(5)
    g.score(5,1)
    g.advance(1.1)
    assert(g.P.matchKills==5 and F.life==1 and #F.db.inbox.cheers==0)
    milestones(g,"5")
    g.score(9,1)
    g.advance(1.1)
    milestones(g,"5")
    g.fire("PLAYER_DEAD")
    g.score(10,2)
    g.advance(1.1)
    assert(F.life==0)
    g.fire("PLAYER_UNGHOST")
    g.score(20,2)
    g.score(20,2)
    g.advance(1.1)
    g.score(15,2)
    g.advance(1.1)
    assert(#F.db.inbox.cheers==0 and g.P.matchKills==20 and F:Unread()==0 and #F:Previews()==0)
    milestones(g,"5,10,15,20")
    g.score(20,2)
    g.complete()
    g.complete()
    g.exit()
    ordinary(last(F.db.partner.history),9)
    g.enter()
    assert(F.life==0 and g.P.matchKills==0)
    g.score(5,0)
    g.advance(1.1)
    milestones(g,"5,10,15,20,5")
    g.private()
end)

check("no roster sampling, archived fan pictures and no fallback for automatic portraits",function()
    local g=login({phone={startup=false,partner={guide={state="done",tips=false}},
        inbox={cheers={{avatar=3,line=2,voice=2,at=100,id=3,total=5,photo=12}},
            fanArchive={[3]={{avatar=3,line=1,voice=2,at=95}}}}}})
    local F=g.F
    g.roster={{friend=true,race="Human",sex=2,self=true},{friend=false,race="Orc",sex=3},
        {friend=true,race="NightElf",sex=3},{friend=true,race=secret,sex=2},
        {friend=blocked,race="Troll",sex=3},{friend=true,race="Dwarf",sex=2}}
    g.enter()
    for i=1,5 do g.hit(i) end
    local rows=F.db.inbox.cheers
    local fan=rows[1]
    assert(#rows==1 and fan.avatar==3 and fan.voice==2 and fan.line==2)
    assert(#F:Previews()==0 and F:Unread()==0)
    milestones(g,"")
    archivedMilestones(g,"5")
    publicOnly(F:Previews())
    g.roster[6]={friend=true,race="Troll",sex=3}
    g.hit(6)
    assert(last(rows)==fan and g.rosterReads==0)
    F:Thread("cheer",3,fan)
    assert(not F.partnerEdit and not F.teamEdit and F.bar.title:GetText()~="PrivateRoster")
    local photo
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.messagePhoto and b:IsVisible() then photo=b end
    end
    g.ui.press((assert(photo,"Missing fan picture")))
    assert(F.app=="attachment" and F.pool.Image[1].file==g.P.media..asset(3,fan.photo))
    F:Back()
    assert(F.thread=="cheer")
    F:Home()
    g.exit()
    assert(#F.db.partner.history==0,"Early exit produced a result")
    g.enter()
    g.hit(1)
    assert(last(rows)==fan and #rows==1 and g.rosterReads==0)
    g.roster={}
    g.exit()
    g.enter()
    for i=1,5 do g.hit(i) end
    assert(#rows==1 and rows[1]==fan and g.rosterReads==0 and #F:Previews()==0)
    milestones(g,"")
    local restored=login(g.P.db)
    archivedMilestones(restored,"5")
    local archive=restored.F.db.inbox.fanArchive[3]
    assert(#archive==1 and archive[1].line==1 and archive[1].at==95)
    restored.private()
    g.private()
end)

check("all 16 archived fan identities stay distinct from selected quiet partners",function()
    local saved={}
    for id=1,16 do saved[id]={avatar=id,line=id,at=id,voice=2} end
    local g=withPartner(1,{cheers=saved})
    local F=g.F
    local titles={}
    for id=1,16 do
        local partner=id%16+1
        F.letters.choose(partner)
        g.roster={{friend=true,race=races[math.ceil(id/2)],sex=3-id%2}}
        g.enter()
        g.score(4,0)
        g.advance(1.1)
        assert(#F:Previews()==0 and F:Unread()==0 and #F.db.partner.milestones==id-1)
        local fan=F.db.inbox.cheers[id]
        assert(fan.avatar==id and not fan.total and not fan.photo)
        F:Thread("cheer",id,fan)
        local title=F.bar.title:GetText()
        assert(F.thread=="cheer" and title~=names[id] and not titles[title])
        titles[title]=id
        publicOnly(F:Previews())
        F:Home()
        g.score(5,0)
        g.advance(1.1)
        local milestone=last(F.db.partner.milestones)
        assert(#F:Previews()==0 and F:Unread()==0 and #F.db.partner.milestones==id)
        assert(milestone.id==partner and milestone.total==5 and not milestone.avatar)
        assert(milestone.photo>=12 and milestone.photo<=16 and g.rosterReads==0)
        publicOnly(F:Previews())
        F:Thread("partner",partner,milestone)
        assert(F.thread=="partner" and F.bar.title:GetText()==names[partner])
        F:Home()
        g.exit()
    end
    g.math.random=function() return 1 end
    F.letters.choose(6)
    g.roster={{friend=true,race="Dwarf",sex=2},{friend=true,race="Dwarf",sex=2},
        {friend=true,race="Human",sex=2}}
    g.enter()
    for i=1,9 do
        g.hit(i)
        assert(#F:Previews()==0 and #F.db.inbox.cheers==16 and g.rosterReads==0)
        assert(#F.db.partner.milestones==(i>=5 and 17 or 16))
    end
    assert(last(F.db.partner.milestones).id==6)
    g.private()
end)

check("five quiet milestone scenes rotate for the selected partner",function()
    local g=withPartner(8)
    g.roster={{friend=true,race="Gnome",sex=3}}
    g.enter()
    local seen={}
    for i=1,25 do
        g.hit(i)
        local r=last(g.F.db.partner.milestones)
        assert(#g.F.db.inbox.cheers==0 and #g.F:Previews()==0 and #g.F.db.partner.milestones==math.floor(i/5))
        if i%5==0 then
            assert(r.total==i and r.id==8 and r.photo>=12 and r.photo<=16 and not seen[r.photo])
            seen[r.photo]=true
        end
    end
    milestones(g,"5,10,15,20,25")
    g.private()
end)

check("reload into nine is silent, ten is paid once",function()
    local g=withPartner(6)
    g.enter()
    g.score(9,1)
    g.advance(1.1)
    milestones(g,"5")
    g=login(g.P.db,3,9,1)
    assert(g.P.matchKills==9 and #g.F.db.inbox.cheers==0 and g.F:Unread()==0)
    g.score(10,1)
    g.hit(10)
    g.score(10,1)
    g.advance(1.1)
    milestones(g,"5,10")
    assert(#g.F.db.inbox.cheers==0 and #g.F:Previews()==0)
    g.complete()
    g.exit()
    g.private()
end)

check("the fifth hit on the buzzer survives immediate completion",function()
    local g=withPartner(6)
    g.enter()
    for i=1,4 do g.hit(i) end
    g.score(5,0)
    local effects=g.P:KillCoverage().effects
    g.complete()
    g.complete()
    g.advance(2)
    assert(g.P:KillCoverage().effects==effects and g.P.matchKills==0)
    g.exit()
    milestones(g,"5")
    g.private()
end)

check("a late final card crosses two milestones exactly once",function()
    local g=withPartner(6)
    g.enter()
    g.score(4,0)
    g.advance(1.1)
    g.complete()
    g.score(11,0)
    g.score(11,0)
    g.advance(2)
    g.exit()
    flawless(last(g.F.db.partner.history))
    milestones(g,"5,10")
    g.private()
end)

check("ordinary tiers, 10 vs 11, malformed, hidden and amended deaths",function()
    local g=login()
    for _,pair in ipairs({{0,0},{1,3},{4,3},{5,6},{9,6},{10,9}}) do
        ordinary(g.result(pair[1],0),pair[2])
    end
    flawless(g.result(11,0))
    ordinary(g.result(11,nil),9)
    for _,death in ipairs({1,-1,0.5,false,"0",secret,blocked}) do ordinary(g.result(11,death),9) end
    g.hideDeaths=true
    ordinary(g.result(11,0),9)
    g.hideDeaths=false
    g.enter()
    g.score(12,0)
    g.complete()
    g.score(12,1)
    g.exit()
    local r=last(g.F.db.partner.history)
    assert(r and r.k==12)
    ordinary(r,9)
    g.private()
end)

check("no flawless pair made from two incomplete readings",function()
    local g=login()
    g.enter()
    g.score(10,0)
    g.complete()
    g.hideDeaths=true
    g.score(11,0)
    g.exit()
    local r=last(g.F.db.partner.history)
    assert(r and r.k==11)
    ordinary(r,9)
end)

check("a known death vetoes a contradictory zero",function()
    local g=login()
    g.enter()
    g.fire("PLAYER_DEAD")
    g.fire("PLAYER_ALIVE")
    g.score(11,0)
    g.complete()
    g.exit()
    ordinary(last(g.F.db.partner.history),9)
end)

check("a final death remains evidence even when the kill count arrives later",function()
    local g=login()
    g.enter()
    g.card.killingBlows,g.card.deaths=nil,1
    g.complete()
    assert(last(g.P.db.ledger.rows).d==1 and not g.F.db.partner.pending)
    g.score(11,0)
    g.exit()
    ordinary(last(g.F.db.partner.history),9)
end)

check("a complete pair arriving late can still verify flawless",function()
    local g=withPartner(6)
    g.enter()
    g.score(10,0)
    g.complete()
    g.score(11,nil)
    g.score(11,0)
    g.exit()
    flawless(last(g.F.db.partner.history))
    milestones(g,"5,10")
end)

check("suppressed, wrong-player, wrong-side and unavailable scores",function()
    local g=login()
    local F=g.F
    for _,card in ipairs({{guid=other,faction=1,killingBlows=11,deaths=0},
        {guid=me,faction=0,killingBlows=11,deaths=0},{guid=me,faction=1,deaths=0},
        {guid=me,faction=1,killingBlows=secret,deaths=0},blocked}) do
        g.enter()
        g.card=card
        g.fire("UPDATE_BATTLEFIELD_SCORE")
        g.complete()
        g.exit()
        assert(not F.db.partner.pending and #F.db.partner.history==0)
    end
    assert(#F.db.inbox.cheers==0)
    g.enter()
    g.P.demo="AB"
    F:Credit(5)
    g.P.demo=nil
    for _,invalid in ipairs({0,-1,2.5,501,"5"}) do F:Credit(invalid) end
    assert(#F.db.inbox.cheers==0)
    F.db.cheers=false
    F.db.partner.enabled=false
    g.score(11,0)
    g.advance(1.1)
    g.complete()
    g.exit()
    assert(not F.db.partner.pending and #F.db.partner.history==0 and #F.db.inbox.cheers==0)
    F.db.cheers=true
    F.db.partner.enabled=true
    F:Switch(false)
    assert(not F.active)
    g.enter()
    g.score(11,0)
    g.advance(1.1)
    g.complete()
    g.exit()
    assert(not F.db.partner.pending and #F.db.partner.history==0 and #F.db.inbox.cheers==0)
    g.private()
end)

local function pending()
    local g=withPartner(6)
    g.enter()
    g.score(11,0)
    g.advance(1.1)
    g.complete()
    g.complete()
    g.F:Deliver()
    assert(g.F.db.partner.pending and #g.F.db.partner.history==0)
    return g
end

check("an honor update preserves the verified pair only at its original total",function()
    local g=pending()
    g.card.honorGained=25
    g.score(11,nil)
    g.exit()
    flawless(last(g.F.db.partner.history))
    local higher=pending()
    higher.card.honorGained=25
    higher.score(12,nil)
    higher.exit()
    local r=last(higher.F.db.partner.history)
    assert(r and r.k==12)
    ordinary(r,9)
end)

check("pending reload, duplicate delivery, stale ledger and old results screen",function()
    local g=pending()
    g=login(g.P.db,5,11,0)
    assert(#g.F.db.partner.history==0 and g.F.db.partner.pending)
    g.complete()
    g.exit()
    g.F:Deliver()
    g.fire("PLAYER_ENTERING_WORLD")
    local history=g.F.db.partner.history
    assert(#history==1 and not g.F.db.partner.pending)
    flawless(history[1])
    milestones(g,"5,10")
    local again=login(g.P.db,5,11,0)
    again.complete()
    again.exit()
    assert(#again.F.db.partner.history==1 and #again.P.db.ledger.rows==1)
    local stale=pending()
    last(stale.P.db.ledger.rows).ended=1
    stale.exit()
    assert(#stale.F.db.partner.history==0 and not stale.F.db.partner.pending)
    g.private()
    again.private()
    stale.private()
end)

check("the pending result keeps the original partner on a portrait change",function()
    local g=pending()
    g.F.letters.choose(1)
    g.exit()
    local r=last(g.F.db.partner.history)
    flawless(r)
    assert(r.id==6 and r.voice==2,"An earlier result was reassigned")
end)

check("a result reread cannot recreate deleted or cancelled partner mail",function()
    for _,action in ipairs({"clear","mute"}) do
        local g=pending()
        if action=="clear" then
            g.F:Open("confirmClear")
            g.tap("Delete partner texts")
        else
            g.F:Open("partner")
            g.tap("Partner texts")
            g.tap("Partner texts")
        end
        assert(not g.F.db.partner.pending and g.F.db.partner.enabled)
        g.advance(0.6)
        g.complete()
        g.exit()
        assert(#g.F.db.partner.history==0,"Duplicate read undid "..action)
        flawless(g.result(11,0))
        g.private()
    end
end)

check("unknown instance type holds mail until confirmed exit",function()
    local g=pending()
    local inside=g.IsInInstance
    g.IsInInstance=function() return true,nil end
    g.fire("ZONE_CHANGED_NEW_AREA")
    assert(g.F.db.partner.pending and #g.F.db.partner.history==0,"Mail arrived before exit")
    g.IsInInstance=inside
    g.exit()
    flawless(last(g.F.db.partner.history))
end)

check("unknown match phase cannot discard an outstanding reward",function()
    local g=pending()
    g.phase=nil
    g.fire("PLAYER_ENTERING_WORLD")
    assert(g.F.db.partner.pending,"Unknown phase erased mail")
    g.exit()
    flawless(last(g.F.db.partner.history))
end)

check("ordinary and private rotations, 20 results, album pages and deletion",function()
    local g=login()
    local function cycle(from,n,k,d)
        local seen={}
        for i=1,n do
            local r=g.result(k,d)
            if from==17 then flawless(r) else ordinary(r,from) end
            assert(not seen[r.photo],"Repeated scene before exhausting its pool")
            seen[r.photo]=true
        end
    end
    cycle(0,3,0,0)
    cycle(3,3,4,1)
    cycle(6,3,5,0)
    cycle(9,3,11,1)
    cycle(17,5,11,0)
    local second=g.F.db.partner.history[2].ended
    for i=1,4 do g.result(20,0) end
    g.private()
    g=login(g.P.db)
    local F=g.F
    local rows=F.db.partner.history
    assert(#rows==20 and rows[1].ended==second)
    F:Open("album")
    local function page(start,n)
        assert(F.pool.Image.used==n)
        for i=1,n do
            local row=rows[start-i+1]
            local pic=F.pool.Image[i]
            assert(pic.file==g.P.media..asset(row.id,row.photo) and not row.avatar)
            assert(pic.height==pic.width*(row.photo>=17 and 1 or 1.5))
        end
    end
    page(20,12)
    g.ui.press(F.pool.Button[1])
    assert(F.app=="attachment" and F.pool.Image[1].width==F.pool.Image[1].height)
    F.pool.Button[1].swipe(80,0)
    assert(F.pool.Image[1].file==g.P.media..asset(rows[19].id,rows[19].photo))
    F:Back()
    g.tap("Older photos")
    page(8,8)
    g.tap("Latest photos")
    page(20,12)
    F:Open("eraseCheers")
    g.tap("Delete cheers")
    assert(#F.db.inbox.cheers==0 and not next(F.db.inbox.fanArchive) and #rows==20)
    F:Open("confirmClear")
    g.tap("Cancel")
    assert(#F.db.partner.history==20)
    F:Open("confirmClear")
    g.tap("Delete partner texts")
    assert(#F.db.partner.history==0 and not next(F.db.partner.turns) and #g.P.db.ledger.rows>0)
    F:Open("album")
    assert(F.pool.Image.used==0)
    g.private()
end)

check("fictional replies, custom text, real whisper and recycled editor stay separate",function()
    local g=login()
    local F=g.F
    g.C_FriendList={
        IsIgnored=function() return false end,
        GetNumFriends=function() return 1 end,
        GetFriendInfoByIndex=function() return {name="Testfriend",connected=true} end,
    }
    F:NewContactMessage()
    g.tap("Testfriend")
    assert(F.social.person.name=="Testfriend")
    local real=F.social.editing:GetScript("OnEnterPressed")
    F:Thread("partner",6)
    local e=F.partnerEdit
    e:SetText("DraftCanary photo")
    e:run("OnTextChanged",true)
    real(e)
    g.fire("CHAT_MSG_WHISPER","WhisperCanary","Testfriend-Training")
    assert(F:Unread("contacts")==1 and e:GetText()=="DraftCanary photo")
    local preview=last(F:Previews())
    assert(preview.kind=="contacts" and not next(preview.row))
    publicOnly(preview)
    e:run("OnEnterPressed")
    g.advance(1.5)
    assert(last(F:Previews()).row.key==19 and not last(F:Previews()).row.mine)
    assert(#(F.db.partner.turns[6] or {})==0)
    g.tap("+")
    g.tap(F.heart.lines[1][1])
    g.advance(1.5)
    local turns=F.db.partner.turns[6]
    assert(#turns==2 and turns[1].mine and not turns[2].mine and turns[2].key==1)
    local contact=F:MessageContacts()
    assert(#contact==1 and contact[1].text=="WhisperCanary")
    g.private()
    local restored=login(g.P.db)
    assert(#restored.F.db.partner.turns[6]==2 and #restored.F:MessageContacts()==0)
    restored.F:Open("album")
    assert((restored.F.pool.Image or {}).used==0,"Custom photo survived a reload")
    restored.private()
end)

check("malformed saves cannot promote a picture or reassign its sender",function()
    local function fan(id,n,k)
        return {at=101,line=1,voice=2,id=id,avatar=id,photo=n,total=k,sender="PrivateRoster"}
    end
    local function mail(n,k,d,v)
        return {ended=99,code="AB",id=6,line=1,voice=v,photo=n,k=k,d=d,text="DraftCanary"}
    end
    local g=login({phone={
        inbox={cheers={fan(2,12,5),fan(1,17,5),fan(3,13,6),fan(999,14,10)}},
        partner={history={mail(9,10,nil,1),mail(17,11,0,2),mail(17,10,0,1),mail(18,11,nil,2),
            mail(21,11,1,2),mail(22,12,0,2),mail(16,12,0,1),mail(20,11,0,3)},
            turns={[6]={{key=19,photo=17,voice=2,mine=false,ended=95}}}},
    }})
    local p=g.F.db.partner
    assert(#p.history==2 and #(p.turns[6] or {})==0)
    ordinary(p.history[1],9)
    flawless(p.history[2])
    g.private()
    archivedMilestones(g,"5")
end)

check("500-credit stress, bounded history, no idle fan sampling or frame growth",function()
    local recent,older={},{}
    for i=1,20 do
        recent[i]={avatar=1,at=100+i,line=i}
        older[i]={avatar=2,at=i,line=i}
    end
    local g=withPartner(6,{cheers=recent,fanArchive={[2]=older}})
    local F=g.F
    g.enter()
    local reads,updates,signals=0,0,0
    local race,update,signal=g.UnitRace,F.UpdateHome,F.Signal
    function g.UnitRace(...) reads=reads+1 return race(...) end
    function F:UpdateHome(...) updates=updates+1 return update(self,...) end
    function F:Signal(...) signals=signals+1 return signal(self,...) end
    local before=#g.ui.audio
    g.P.matchKills=500
    F:Credit(500)
    print("500 credits | UnitRace",reads,"UpdateHome",updates,"Signal",signals,"audio",#g.ui.audio-before)
    assert(reads==0 and g.rosterReads==0 and updates<=3 and signals==0,"Repeated work inside the credit batch")
    assert(#g.ui.audio==before and #F.db.inbox.cheers==20 and #F.notes==0 and #F:Previews()==0)
    local expected={}
    for k=405,500,5 do expected[#expected+1]=k end
    milestones(g,table.concat(expected,","))
    local function retained(inbox)
        local counts,archived={},0
        for i,r in ipairs(inbox.cheers) do
            assert(r.avatar==1 and r.line==i and r.at==100+i)
            counts[r.avatar]=(counts[r.avatar] or 0)+1
        end
        for id,rows in pairs(inbox.fanArchive) do
            assert(names[id] and #rows+(counts[id] or 0)<=20)
            for i,row in ipairs(rows) do assert(id==2 and row.avatar==id and row.line==i and row.at==i) end
            archived=archived+#rows
        end
        assert(#inbox.cheers==20 and archived==20)
        return archived
    end
    local count=retained(F.db.inbox)
    g.exit()
    F:Open("messages")
    local frames=#g.ui.frames
    for _=1,20 do F:Refresh() end
    assert(#g.ui.frames==frames,"Inbox allocated more frames after warm-up")
    F:Off()
    local idle=reads
    for _=1,30 do g.advance(1) end
    assert(reads==idle,"Hidden phone sampled fan identities at rest")
    g.private()
    assert(retained(login(g.P.db).F.db.inbox)==count)
end)

-- Mock textures accept imaginary files. Check the actual checkout too.
check("portrait atlas and 352 local BLP2 album files",function()
    local missing={}
    local function blp(path,size)
        local f=io.open("iPeel/Media/"..path:gsub("\\","/"),"rb")
        if not f then missing[#missing+1]=path return end
        local header=f:read(20)
        local bytes=f:seek("end")
        f:close()
        local dim=string.char(0,size/256,0,0)
        assert(header:sub(1,4)=="BLP2" and header:sub(13)==dim..dim and bytes==1172+size*size/2,path)
    end
    blp("Album/romance.blp",1024)
    for id=1,#names do
        for n=0,21 do blp(asset(id,n),n<12 and 512 or 256) end
    end
    assert(#missing==0,("%d missing files, first %s"):format(#missing,tostring(missing[1])))
end)

assert(#failures==0,("%d/%d reward checks failed\n%s"):format(#failures,ran,table.concat(failures,"\n")))
print("PASS",ran,"iPeel reward checks in Lua mocks")
