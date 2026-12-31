-- Synthetic Forever readings. The phone mock checks controls, not rendered glyphs.
local ui=dofile("tests/alpha/wow.lua")
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F=P.Phone
P.horde,P.teamKnown=false,true

local writes,reads,lookups,private=0,0,0,0
local function forbidden() writes=writes+1 error("read-only report") end
local function trap() private=private+1 error("inaccessible data") end
local secret,blocked,restricted={},{},{}
for _,token in ipairs({secret,blocked,restricted}) do
    setmetatable(token,{__index=trap,__tostring=trap})
end
function issecretvalue(v) return rawequal(v,secret) end
function canaccessvalue(v) return not rawequal(v,blocked) end
function canaccesstable(v) return not rawequal(v,restricted) end
local function faction(id,name,rank,lo,hi,n)
    return {factionID=id,name=name,reaction=rank,isHeader=false,currentReactionThreshold=lo,
        nextReactionThreshold=hi,currentStanding=n}
end
local rows,byID={},{}
local modern={
    GetNumFactions=function() return #rows end,
    GetFactionDataByIndex=function(i)
        reads=reads+1
        if rows[i]==false then error("index unreadable") end
        return rows[i]
    end,
    GetFactionDataByID=function(id) lookups=lookups+1 return byID[id] end
}
for _,key in ipairs({"ExpandFactionHeader","CollapseFactionHeader","ExpandAllFactionHeaders",
    "CollapseAllFactionHeaders","SetFactionActive","SetFactionInactive","SetSelectedFaction",
    "SetWatchedFactionByID","SetWatchedFactionByIndex","ToggleFactionAtWar",
    "SetLegacyReputationsShown","SetReputationSortType"}) do
    modern[key],_G[key]=forbidden,forbidden
end
C_ChatInfo={SendAddonMessage=forbidden,SendChatMessage=forbidden}
local function report() return F:EQuestFaxReport() end
local empty=report()
assert(#empty.rows==0 and empty.rated==0 and empty.score==nil)

-- Missing rows and hidden names cannot stand in for an actual faction.
C_Reputation=modern
local count=modern.GetNumFactions
for _,bad in ipairs({secret,blocked,-1,3.5,100000,"5"}) do
    modern.GetNumFactions=function() return bad end
    assert(report().partial and reads==0,"invalid roster size must not trigger a scan")
end
modern.GetNumFactions=count
rows={false,secret,blocked,restricted,{name=secret,reaction=8},{name=blocked,reaction=1},
    {name="Hidden",isHidden=true,reaction=8},{name="Undiscovered",isDiscovered=false,reaction=8},
    {name="Invisible",isVisible=false,reaction=8},{isHeader=true,name="Group",reaction=8,isCollapsed=true},
    {name="|Tbad:60|t",reaction=8},{name=" ",reaction=6},{name="Obscured",isHeader=secret},
    faction(51,"Unrated",secret),faction(52,"No gain shown",5,3000,9000,blocked),
    faction(53,"Invalid bar",5,3000,9000,12000),faction(54,"Invalid rank",8.5)}
local guarded=report()
assert(guarded.partial and guarded.collapsed and #guarded.rows==4 and guarded.rated==2)
assert(guarded.score==614 and guarded.counts[5]==2 and private==0)
for _,row in ipairs(guarded.rows) do
    assert(not row.current and not row.total and (row.rank==5 or row.rank==nil))
end
rows={faction(51,"Unrated",0/0)}
assert(report().score==nil)
rows={faction(58,"東",5,3000,9000,3900)}
rows[1].description="東"
local named=report().rows[1]
assert(named.name=="東" and named.description=="東","CJK bytes must survive control checks")
rows={faction(52,"Bottom",1,-42000,-6000,-42000)}
assert(report().score==300)
rows={faction(53,"Top",8,42000,43000,42000)}
assert(report().score==850)
for _,bonus in ipairs({false,secret,blocked,1,"true",true}) do
    rows[1].hasBonusRepGain=bonus
    assert((report().rows[1].bonus==true)==(bonus==true),"unverified bonus")
end
rows[2]=faction(53,"Top",7,21000,42000,41500)
local disputed=report()
assert(#disputed.rows==1 and disputed.partial and not disputed.score and not disputed.rows[1].rank)
rows[2].isHidden=true
assert(#report().rows==0)
rows[1],rows[2]=rows[2],rows[1]
assert(#report().rows==0)
rows={}
modern.GetWatchedFactionData=function() return faction(61,"Watched",8) end
modern.GetGuildFactionData=function() return faction(62,"Guild",1) end
local extra=report()
assert(#extra.rows==2 and extra.score==575)
modern.GetWatchedFactionData,modern.GetGuildFactionData=nil,nil

-- An explicitly nonstandard or restricted row takes priority, regardless
-- of which source returned the apparently ordinary copy first.
for _,flag in ipairs({"isMajorFaction","isFriendship"}) do
    for _,marker in ipairs({true,secret,blocked}) do
        local a,b=faction(68,"No standard tier",8),faction(68,"No standard tier",8)
        a[flag]=marker
        for order=1,2 do
            rows={a}
            modern.GetWatchedFactionData=function() return b end
            modern.GetGuildFactionData=function() return faction(68,"No standard tier",8) end
            local excluded=report()
            assert(#excluded.rows==1 and not excluded.rows[1].rank and excluded.partial)
            assert(excluded.rated==0 and not excluded.score and excluded.counts[8]==0)
            a,b=b,a
        end
    end
end
modern.GetWatchedFactionData,modern.GetGuildFactionData=nil,nil

-- Camelot identifies renown and friendship through separate capability checks.
-- Their numeric reaction fields are not ordinary reputation tiers.
modern.IsMajorFaction=function(id) return id==71 end
C_GossipInfo={GetFriendshipReputation=function(id)
    if id==73 then return end
    if id==74 then error("friendship unavailable") end
    if id==75 then return restricted end
    return {friendshipFactionID=id==72 and id or 0}
end}
rows={faction(71,"Renown",8),faction(72,"Friendship",1),faction(73,"Ordinary",5),
    faction(74,"Unknown",8),faction(75,"Restricted",1)}
local special=report()
assert(#special.rows==5 and special.rated==1 and special.score==614)
assert(special.counts[1]==0 and special.counts[8]==0 and special.rows[1].id==73)
-- Incomplete optional type queries require a full ordinary tier. An explicit
-- nonstandard type, a denied query or a restricted value still takes priority.
modern.IsMajorFaction=function(id)
    if id==85 then return true end
    if id==86 then return secret end
end
C_GossipInfo.GetFriendshipReputation=function(id)
    if id==84 then return {friendshipFactionID=84} end
    if id==87 then error("unreadable") end
    return {}
end
rows={faction(81,"Known tier",6,9000,21000,17300),faction(82,"At cap",8,42000,43000,42000),
    faction(83,"Other scale",5,50,500,75),faction(84,"Friend",8,42000,43000,42000),
    faction(85,"Renown",4,0,3000,2300),faction(86,"Secret",4,0,3000,100),
    faction(87,"Denied",7,21000,42000,27001),faction(88,"No thresholds",7)}
local incomplete=report()
assert(incomplete.rated==2 and incomplete.counts[6]==1 and incomplete.counts[8]==1)
assert(incomplete.rows[1].id==82 and incomplete.rows[2].id==81 and incomplete.partial)
assert(#incomplete.rows==8 and private==0)
modern.IsMajorFaction,C_GossipInfo=nil,nil
rows={}

-- By-ID fallback must prove both team and identity, even for a plausible name.
byID[509]=faction(510,"Wrong side",8,42000,43000,42000)
assert(#report().rows==0)
byID[509]=faction(509,"Arathor Scouts",6,9000,21000,16500)
assert(report().rows[1].code=="AB")
P.teamKnown=false
assert(#report().rows==0)
P.teamKnown=true

-- Preserve unattributed history without applying it to this faction's forecast.
local ledger=P:Dashboard()
ledger:Add({code="AB",result=1,rep=9000})
ledger:Add({code="AB",result=1,repID=510,rep=500})
local history=F:FactionSnapshot("AB",true)
assert(history.rows[2].unattributed==9000 and history.rows[1].other and history.n==0)
assert(not history.plans[2].next and not history.plans[2].exalted)
ledger:Add({code="AB",result=1,repID=509,rep=250})
assert(F:FactionSnapshot("AB").plans[2].next==18)
byID[509].nextReactionThreshold=20000
assert(not F:FactionSnapshot("AB").plans[2].next,"unexpected threshold")
byID[509].nextReactionThreshold=21000

-- Two credible but different bars must never pick 18 or 6 games by order.
-- The third copy cannot undo a conflict. The rank and history still agree.
for _,variant in ipairs({{9000,21000,19500},{9000,22000,16500},{8000,20000,15500}}) do
    local a=byID[509]
    local b=faction(509,a.name,6,variant[1],variant[2],variant[3])
    for order=1,2 do
        rows={a}
        modern.GetWatchedFactionData=function() return b end
        modern.GetGuildFactionData=function() return byID[509] end
        local disputed=report()
        local row=disputed.fields.AB
        assert(disputed.partial and disputed.rated==1 and disputed.score==693 and row.rank==6)
        assert(not row.value and not row.total and not row.current)
        local snap=F:FactionSnapshot("AB",true,disputed)
        assert(snap.rank==6 and not snap.remaining and not snap.toNext and snap.rows[1].gain==250)
        for _,plan in ipairs(snap.plans) do assert(not plan.next and not plan.exalted) end
        C_GossipInfo={GetFriendshipReputation=function() return {} end}
        modern.IsMajorFaction=function() return nil end
        local ambiguous=report()
        local ordinary=variant[1]==9000 and variant[2]==21000
        assert(ambiguous.rated==(ordinary and 1 or 0) and not ambiguous.fields.AB.current)
        modern.IsMajorFaction,C_GossipInfo=nil,nil
        a,b=b,a
    end
end
modern.GetWatchedFactionData,modern.GetGuildFactionData=nil,nil
rows={}

-- The PvP view and the report must agree when an indexed standing is the
-- only reading, and when that entry blocks a seemingly valid by-ID fallback.
rows[1],byID[509]=byID[509],nil
local indexed=F:FactionSnapshot("AB",true)
assert(indexed.name=="Arathor Scouts" and indexed.plans[2].next==18)
byID[509]=faction(509,"Arathor Scouts",6,9000,21000,16500)
rows[1].isHidden=true
local hidden=F:FactionSnapshot("AB",true)
assert(#report().rows==0 and not hidden.name and not hidden.rank and not hidden.plans[2].next)
assert(hidden.played==3 and hidden.rows[1].gain==250,"existing history was lost")
rows={}

-- Older clients return multiple values. A reputation-bearing header counts once.
C_Reputation=nil
function GetNumFactions() return 3 end
function GetFactionInfo(i)
    if i==1 then return "Archive","",4,0,3000,0,false,false,true,true,false end
    return "Dockworkers","",3,-3000,0,-1300,false,false,true,false,true,false,false,77,true
end
local old=report()
assert(old.collapsed and old.partial and #old.rows==1 and old.rows[1].id==77)
assert(old.rows[1].bonus)
assert(old.rows[1].current==1700 and old.rows[1].total==3000 and old.score==457)
GetNumFactions,GetFactionInfo=nil,nil

-- One faction per tier, plus a readable name with no standing. Duplicates
-- from both roster and by-ID lookups must not bias counts or the score.
C_Reputation=modern
rows={
    faction(41,"Tidewatch",1,-42000,-6000,-31500),
    faction(42,"Redstone Cartel",2,-6000,-3000,-4000),
    faction(43,"Siltwater Syndicate",3,-3000,0,-1300),
    faction(nil,"The Quill Guild",4,0,3000,0),
    faction(45,"Northwind Traders",5,3000,9000,5400),
    byID[509],faction(47,"Keepers of the Vale",7,21000,42000,37000),
    faction(48,"Silverleaf Society",8,42000,43000,42000),faction(49,"Lost Expedition"),
    byID[509],{name="Other factions",isHeader=true}
}
rows[7].isHeader,rows[7].isHeaderWithRep=true,true
local all=report()
assert(#all.rows==9 and all.rated==8 and all.score==575)
for rank=1,8 do assert(all.counts[rank]==1 and all.rows[9-rank].rank==rank) end
assert(all.rows[3].code=="AB" and all.rows[3].current==7500 and all.rows[3].total==12000)
assert(all.rows[5].current==0 and all.rows[5].total==3000 and all.rows[9].rank==nil)

local function screen(app,name)
    assert(F.app==app,F.app.." instead of "..app)
    for _,kind in ipairs({"Button","Text","Image","Box"}) do
        local p=F.pool[kind]
        for i=1,p and p.used or 0 do
            local item=p[i]
            local x,y,w,h=item.point[4],-item.point[5],item.width,item.height
            assert(x>=0 and y>=0 and w>0 and h>0 and x+w<=376 and y+h<=640,app.." "..kind)
            if kind=="Button" then
                for j=1,i-1 do
                    local b=p[j]
                    local l,t=b.point[4],-b.point[5]
                    assert(x+w<=l or l+b.width<=x or y+h<=t or t+b.height<=y,app.." hit overlap")
                end
            end
        end
    end
    if dumpPhone and name then dumpPhone("equestfax-"..name,ui.frames,F) end
end
local function shows(text)
    local p=F.pool.Text
    for i=1,p.used do if p[i]:GetText():find(text,1,true) then return true end end
end
local function at(x,y)
    local p=F.pool.Button
    for i=1,p.used do
        local b=p[i]
        local l,t=b.point[4],-b.point[5]
        if x>=l and x<l+b.width and y>=t and y<t+b.height then return b end
    end
    error(F.app.." missing control at "..x..", "..y)
end
local function hit(x,y) ui.press(at(x,y)) end
F:Open("reputation")
screen("reputation","report")
assert(F.bar.title:GetText()=="EQuestFax" and shows("575"))
assert(shows("8 rated") and shows("1 unrated"))
hit(60,80)
screen("equestScore","score")
assert(shows("300 + 550 x 28 / 56 = 575") and shows("shares nothing"))
F:Key("BACK")
for rank=8,1,-1 do
    hit(60,315+(8-rank)*31)
    screen("equestList")
    assert(shows(rows[rank].name) and not shows("Lost Expedition"))
    F:Back()
end
hit(70,220)
screen("equestList","exalted")
assert(shows("Silverleaf Society") and not shows("Tidewatch"))
hit(57,90)
screen("equestFile","medal")
assert(not shows("Bonus reputation gain") and shows("HALL OF FAME"))
assert(not shows("Forecast"),"no next tier after Exalted")
rows[8].hasBonusRepGain=true
fire("FACTION_STANDING_CHANGED",48,42000)
advance(1)
assert(shows("Bonus reputation gain"))
rows[8].hasBonusRepGain=secret
fire("UPDATE_FACTION")
advance(1)
assert(not shows("Bonus reputation gain"))
F:Back()
F:Back()
hit(276,220)
screen("equestList","collectors")
assert(shows("Tidewatch") and shows("Redstone Cartel") and shows("Siltwater Syndicate"))
assert(not shows("The Quill Guild") and not shows("Silverleaf Society"))
hit(57,90)
screen("equestFile","wanted")
assert(shows("Tidewatch") and shows("WANTED") and shows("10,500 / 36,000 rep"))
assert(shows("Forecast") and shows("585 (+10)") and report().score==575)
F:Back()
F:Back()

-- Reach the roster via the normal hardware key path, then page in both directions.
for i=1,F.pool.Button.used do
    F:Key("NEXT")
    if F.pool.Button[F.current]==at(185,610) then break end
end
F:Key("USE")
screen("equestList","list")
assert(shows("Silverleaf Society") and not shows("Lost Expedition"))
hit(300,545)
screen("equestList","last")
assert(shows("Tidewatch") and shows("Lost Expedition") and not shows("Silverleaf Society"))
hit(57,150)
screen("equestFile","unrated")
assert(shows("Lost Expedition") and shows("Unrated") and shows("No reading"))
assert(not shows("Forecast"))
F:Back()
hit(60,545)
hit(57,215)
assert(shows("Arathor Scouts") and shows("4,500 rep left"))
assert(shows("585 (+10)") and shows("Revered"))
modern.GetWatchedFactionData=function() return faction(509,"Arathor Scouts",6,9000,21000,19500) end
F:Refresh()
assert(shows("Honored") and not shows("Forecast") and not shows("4,500 rep left"))
hit(57,530)
assert(shows("Honored") and shows("Standing progress unavailable") and not shows("No standing"))
F:Back()
modern.GetWatchedFactionData=nil
F:Refresh()
hit(57,530)
screen("factionDetail","field")
hit(320,195)
hit(137,315)
assert(shows("+9,000 rep (?)") and shows("Excluded from estimates"))
F:Back()
screen("equestFile")
F:Back()
hit(57,90)
screen("equestFile","detail")
assert(shows("Silverleaf Society"))
F:Key("NEXT")
assert(F.current)
rows[8].isHidden=true
fire("UPDATE_FACTION")
advance(.55)
assert(not F.current and not shows("Silverleaf Society"),"lost access must invalidate an open file")
rows[8].isHidden=nil
F:Open("reputation")
hit(185,610)
F:Key("NEXT")
assert(F.current and F.pool.Button[F.current]==at(57,90))
rows[8].isHidden=true
local readStart=reads
for i=1,30 do fire("UPDATE_FACTION") end
advance(.55)
assert(reads==readStart+#rows and not F.current and not shows("Silverleaf Society"))
F:Key("USE")
screen("equestList")
F:Key("NEXT")
F:Key("USE")
screen("equestFile")
assert(shows("Keepers of the Vale"))
rows[8].isHidden=nil
F:Back()
local stale=at(57,90)
stale:run("OnMouseDown","LeftButton")
local n=reads
for i=1,30 do fire("UPDATE_FACTION") end
advance(1)
assert(reads==n+#rows,"one indexed scan per award burst")
stale:run("OnMouseUp","LeftButton")
stale:run("OnClick","LeftButton")
screen("equestList")
n=reads+lookups
advance(2)
assert(reads+lookups==n,"idle reputation scan")
F:Home()
fire("UPDATE_FACTION")
advance(1)
assert(reads+lookups==n,"background reputation scan")

-- Localized standings come from iPeel. Native faction names keep their own script.
F.db.theme="Light"
P.db.reduce=true
rows[8].name="银叶商会"
for _,locale in ipairs(P.uiLanguages) do
    P.db.language=locale
    P:InitLanguage()
    F:Open("reputation")
    screen("reputation",locale=="frFR" and "light")
    assert(shows(P.L("Revered")),locale)
    assert(shows(P.L("%d rated  ·  %d unrated"):format(8,1)),locale)
    hit(60,80)
    screen("equestScore")
    assert(shows(P.L("(rounded)")),locale)
    F:Back()
    hit(185,610)
    screen("equestList",locale=="zhTW" and "localized")
    assert(shows(P.L("Partial report")),locale)
    assert(shows("银叶商会"),locale)
    hit(57,90)
    screen("equestFile")
    assert(shows("银叶商会"),locale)
end
-- A native name can be identical to a translation key.
P.db.language="frFR"
P:InitLanguage()
rows[8].name="Settings"
F:Open("reputation")
hit(70,220)
hit(57,90)
assert(shows("Settings") and not shows(P.L("Settings")))
P.db.language="enUS"
P:InitLanguage()
rows,byID={},{}
F:Open("reputation")
screen("reputation","empty")
assert(not shows("575") and not shows("300"),"no invented score")
hit(307,610)
screen("equestPvP","pvp")
rows={faction(509,"Only in the index",6,9000,21000,16500)}
local start=reads
F:Refresh()
assert(reads==start+1 and shows("Only in the index") and shows("~18 BGs"))
F:Key("NEXT")
rows[1].isHidden=true
fire("FACTION_STANDING_CHANGED",509,0)
advance(.55)
assert(not F.current and not shows("Only in the index") and not shows("~18 BGs"))
assert(writes==0 and private==0 and #ui.sends==0)
print("PASS EQuestFax discovery, private readings, score, standings, navigation, updates and locale geometry")
