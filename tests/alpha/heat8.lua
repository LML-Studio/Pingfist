-- The header counts personal killing blows in one battleground. The short
-- combo, chat throttle and session ledger have independent lifetimes.
local ui=...
local me,other="Player-1-AA","Player-2-BB"
local phase,target,enemy,row=2,other,true,nil
local hidden={}
function issecretvalue(v) return rawequal(v,hidden) end
function UnitGUID(unit) return unit=="player" and me or unit=="target" and target end
function UnitIsEnemy(_,unit) return unit=="target" and enemy end
function GetBattlefieldArenaFaction() return 1 end
C_PvP={
    GetActiveMatchState=function() return phase end,
    GetScoreInfoByPlayerGuid=function(guid) if guid==me then return row end end,
}
fire("PLAYER_LOGIN")
P:Preview("AB")
local h=P.board.heat
local function shown(n)
    local tier=n>=10 and 3 or n>=5 and 2 or n>0 and 1 or 0
    assert(h:IsVisible() and h.number:GetText()=="x"..n,"Expected visible count "..n)
    assert(h.tier==tier,"Wrong heat tier at "..n)
end
local function liveCount(n)
    assert(P.matchKills==n,"Expected match count "..n..", got "..tostring(P.matchKills))
    shown(n)
end
local function hit(id)
    target="Player-3-"..string.format("%X",id)
    fire("PARTY_KILL",me,target)
end
local function idle()
    assert(not h:GetScript("OnUpdate"),"Counter still ticking")
end

-- Practice can demonstrate all three tiers without changing player data.
shown(0)
local peak={}
for i=1,10 do
    P:TestKO()
    advance(.2)
    shown(i)
    peak[i]=h.stamp:GetScale()
    assert(h.fire:IsVisible()==(i>=10))
end
assert(peak[10]>peak[5] and peak[5]>peak[4] and peak[4]>1)
local firstWidth=h.fire:GetWidth()
advance(.12)
assert(h.fire:GetWidth()~=firstWidth and h.shield.tc[1]==.25 and h.shield.tc[3]==.75)
advance(4.1)
idle()
assert(h.stamp:GetScale()==1 and h.fire:IsVisible() and not h.halo:IsVisible())
assert(P.matchKills==0 and P:GetSession().kills==0 and #ui.sends==0)

live=true
fire("PLAYER_ENTERING_WORLD")
hit(1)
liveCount(0)
phase=3
fire("PVP_MATCH_ACTIVE")
P:TestKO()
fire("PARTY_KILL",other,target)
fire("PARTY_KILL",me,me)
fire("PARTY_KILL",hidden,target)
fire("PARTY_KILL",me,hidden)
enemy=false
hit(2)
enemy=true
liveCount(0)
for i=1,10 do
    hit(i)
    hit(i) -- duplicate credit for the same victim
    advance(.2)
    liveCount(i)
    if i==4 then
        fire("PLAYER_DEAD")
        fire("PLAYER_ALIVE")
        advance(4.1)
        idle()
        liveCount(4)
    end
    if i==5 then assert(P.chain==1,"The previous combo should have expired") end
end
assert(P:GetSession().kills==10 and h:GetScript("OnUpdate"))
advance(4.1)
idle()
assert(P:SendBoardCall("help",5))
assert(P:SendBoardCall("help",5))
assert(not P:SendBoardCall("help",5))
assert(P:Budget()==0 and #ui.sends==2)
liveCount(10)
P.db.reduce=true
hit(11)
liveCount(11)
idle()
P.db.reduce=false
ui.press(P.board.fold)
hit(12)
idle()
assert(P.matchKills==12)
ui.press(P.dock)
liveCount(12)
assert(P:GetSession().kills==12)

-- The next match can use the same map without a map-code change.
phase=5
fire("PVP_MATCH_COMPLETE",1,300)
hit(13)
assert(P.matchKills==0)
idle()
phase=3
fire("PVP_MATCH_ACTIVE")
liveCount(0)
hit(1)
liveCount(1)
assert(P:GetSession().kills==13)

-- A late join can restore the player's own total, never another row or
-- restricted values. A score refresh is not a second kill or a celebration.
local function enter(score)
    fire("PLAYER_LEAVING_WORLD")
    row=score
    fire("PLAYER_ENTERING_WORLD")
end
wsg=true
enter({guid=other,faction=1,killingBlows=19})
liveCount(0)
enter({guid=me,faction=0,killingBlows=19})
liveCount(0)
enter({guid=me,faction=1,killingBlows=hidden})
liveCount(0)
enter({guid=me,faction=1,killingBlows=6})
liveCount(6)
assert(not P.ko:IsShown() and not P.balloon:IsShown())
hit(20)
liveCount(7)
advance(5.1)
row.killingBlows=7
fire("UPDATE_BATTLEFIELD_SCORE")
liveCount(7)
row.killingBlows=8
fire("UPDATE_BATTLEFIELD_SCORE")
fire("UPDATE_BATTLEFIELD_SCORE")
liveCount(8)
assert(not P.ko:IsShown() and not P.balloon:IsShown())
assert(P:GetSession().kills==14 and #ui.sends==2)
hit(21) -- event follows the eighth point already shown on the scoreboard
liveCount(8)
assert(P:GetSession().kills==15 and P.ko:IsShown())
row.killingBlows=7 -- a delayed older score cannot roll the counter back
fire("UPDATE_BATTLEFIELD_SCORE")
liveCount(8)
live=false
enter(nil)
assert(P.matchKills==0 and not h:IsVisible())
idle()
print("PASS match heat, personal attribution, practice isolation, thresholds, motion, resets and score recovery")
