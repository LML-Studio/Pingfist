-- Native totals and Pingfist's own results must never be added together.
local ui=...
local press=ui.press
local secret={}
function issecretvalue(v) return rawequal(v,secret) end
local data={
    [153]={{64179,12},{64176,6},{49,0},{52,"20"},{51,2},{55,5},{105,12},{53,4},
        {395,16},{586,10},{64352,33},{64348,3},{64349,7},{394,20},{393,8},{64350,5},{64351,2}},
    [137]={{1497,20},{1496,4},{64181,5},{1495,11}},
    [124]={{56,8},{57,1},{59,1},{64182,0}},
    [136]={{1115,200},{1113,5},{1114,10},{64180,59}}
}
local calls=0
function GetCategoryNumAchievements(id) return #data[id] end
function GetStatistic(cat,index)
    calls=calls+1
    local t=data[cat][index]
    return t[2],t[3],t[1]
end
local snap=P:ReadCharacterStats()
assert(snap.coverage==4 and snap.WSG.n==20 and snap.WSG.w==12 and snap.WSG.l==8)
assert(snap.all.n==41 and snap.all.w==20 and snap.all.l==21 and snap.all.k==40 and snap.all.d==10 and snap.all.hk==274)
assert(snap.AV.wr==0 and snap.AB.objectives[2]==7 and snap.DS.objectives[3]==33 and snap.WSG.objectives[2]==10)
canaccessvalue=function(x) return x~="20" and x~=false end
data[153][2][3]=false
assert(not P:ReadCharacterStats().WSG.n and not P:ReadCharacterStats().DS.w)
data[153][2][3],canaccessvalue=nil,nil
local t=data[153]
t[1][2],t[7][2],t[3][3]=secret,"--",true
t[5][2]=9
local partial=P:ReadCharacterStats()
assert(partial.coverage==0 and partial.WSG.n==20 and not partial.WSG.l and not partial.AB.w and not partial.DS.n)
assert(not partial.all.n and partial.AV.n==4 and not partial.AV.w)
t[1][2],t[7][2],t[3][3],t[5][2]=12,12,nil,2
local rank={renownLevel=0,renownReputationEarned=0,renownLevelThreshold=750,currentWeekProgressiveMaxLevel=1,maxLevel=14}
C_MajorFactions={GetMajorFactionProgressionInfo=function() return rank end,GetTotalReputationForRenownLevel=function() return 750 end}
local cmd
PingfistWelcomeDB={version=P.version}
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD",true,false)
cmd=SlashCmdList.PINGFIST
local l=P.lobby
local store=P:Dashboard()
store:Add({code="WSG",result=2,k=9})
store:ResetSession()
cmd("stats")
local b=l.views.board
assert(b.native:IsVisible() and not b.right:IsVisible())
assert(b.left.rows.WSG.tally.text=="12 W  /  8 L" and b.left.rows.WSG.rate.text=="60.0%")
assert(b.native.rows.DS[3].text=="33" and b.native.rows.WSG[1].text=="16")
local prev=calls
advance(3)
assert(calls==prev,"queue ticks must not rescan the statistics catalog")
t[7][2]=13
fire("CRITERIA_UPDATE")
assert(l.native.WSG.w==13 and b.left.rows.WSG.rate.text=="65.0%")
press(b.left.localLog)
assert(b.right:IsVisible() and b.left.rows.WSG.tally.text=="0 W  /  1 L")
press(b.left.character)
assert(l.native.WSG.w==13 and #store:Rows()==1)
press(b.native.openRank)
local r=l.views.rank
assert(r:IsVisible() and r.rankNumber.text=="0" and r.rows.WSG.win.text=="~5-8" and r.rows.AV.win.text=="N/A")
assert(r.rows.WSG.rate.text=="65%" and r.rows.AV.rate.text=="0%")
store:Add({code="AB",result=1,rp=100},true)
t[5][2]=5
fire("CRITERIA_UPDATE")
assert(r.rows.AB.source.text=="Provisional" and r.rows.AB.win.text=="8" and r.rows.AB.loss.text=="~22-30")
rank.renownLevel,rank.renownLevelThreshold=1,900
fire("MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
assert(r.target.text=="Cap reached" and r.rows.WSG.mix.text=="N/A")
press(l.tabs.session)
local s=l.views.session
assert(not s.rows[1]:IsVisible())
press(s.history)
assert(s.rows[2][2].text=="Loss" and s.rows[2][3].text=="9" and s.rows[1][10].text=="100" and not s.reset:IsVisible())
press(s.now)
assert(s.reset:IsVisible() and not s.rows[1]:IsVisible())
press(l.close)
cmd("stats")
assert(l.page=="board" and b.native:IsVisible())
press(l.tabs.rep)
P.horde,P.teamKnown=false,false
C_Reputation={GetFactionDataByID=function(id) return {name="Fixture",factionID=id,reaction=6,
    currentStanding=10500,currentReactionThreshold=9000,nextReactionThreshold=21000} end}
fire("UPDATE_FACTION")
P.teamKnown=true
P:RefreshLobby()
assert(l.views.rep.maps.AB.rankText.text:match("31,500"))
press(l.close)
prev=calls
fire("CRITERIA_UPDATE")
cmd("stats demo")
press(l.tabs.rank)
assert(r.rankNumber.text=="5")
fire("CRITERIA_UPDATE")
assert(calls==prev and #store:Rows()==2 and #ui.sends==0)
press(l.close)
GetStatistic=function() error("blocked") end
cmd("stats")
assert(b.right:IsVisible() and not b.native:IsVisible())
print("PASS character history, source isolation, rank, session, faction readiness and unavailable values")
