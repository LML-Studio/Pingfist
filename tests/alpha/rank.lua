-- These are mock API responses. No access to the player's saved data.
local secret = setmetatable({}, {__tostring=function() error("secret") end})
local blocked = {}
function issecretvalue(v) return rawequal(v,secret) end
function canaccesstable(v) return not rawequal(v,blocked) end
local function denied() error("restricted") end
local rank = {renownLevel=0, renownReputationEarned=0, renownLevelThreshold=750,
    currentWeekProgressiveMaxLevel=2, maxLevel=14}
local cumulative={[1]=750,[2]=1650,[14]=24750}
local major={
    GetMajorFactionProgressionInfo=function(id) assert(id==2800) return rank end,
    GetTotalReputationForRenownLevel=function(id,level) assert(id==2800) return cumulative[level] end,
}
C_MajorFactions=nil
assert(not P:ReadRank())
C_MajorFactions={GetMajorFactionProgressionInfo=denied}
assert(not P:ReadRank())
C_MajorFactions={GetMajorFactionProgressionInfo=function() return blocked end}
assert(not P:ReadRank())
C_MajorFactions=major
function GetCurrentArenaSeason() return 2 end
local r=P:ReadRank()
assert(r.level==0 and r.current==0 and r.total==0 and r.threshold==750 and r.remaining==750)
assert(r.maxLevel==14 and r.cap==1650 and r.weekLeft==1650 and r.season==2 and not r.capped and not r.maxed)
rank.renownLevel,rank.renownReputationEarned,rank.renownLevelThreshold=1,150,900
local nextRank=P:ReadRank()
assert(nextRank.total==900 and nextRank.remaining==750 and nextRank.weekLeft==750)
rank.renownReputationEarned=secret
assert(not P:ReadRank())
rank.renownReputationEarned=1000
assert(not P:ReadRank())
rank.renownReputationEarned=150
cumulative[1]=secret
local partial=P:ReadRank()
assert(partial and partial.remaining==750 and not partial.total and not partial.weekLeft)
cumulative[1]=750
rank.currentWeekProgressiveMaxLevel=0
local uncapped=P:ReadRank()
assert(not uncapped.capped and not uncapped.cap and not uncapped.weekLeft)
major.IsWeeklyRenownCapped=function() return true end
assert(P:ReadRank().capped)
major.IsWeeklyRenownCapped=nil
rank.currentWeekProgressiveMaxLevel,rank.renownLevel,rank.renownReputationEarned=2,2,0
local capped=P:ReadRank()
assert(capped.capped and not capped.maxed and capped.weekLeft==0)
assert(P:RankPlan(capped,"AB",50).status=="capped")
rank.renownLevel,rank.currentWeekProgressiveMaxLevel,rank.renownLevelThreshold=14,14,0
assert(P:RankPlan(P:ReadRank(),"WSG",100).status=="max")
assert(P:RankPlan(nil,"AB",0).status=="unknown")
assert(P:RankPlan(r,"AB",101).status=="unknown")
assert(P:RankPlan(r,"XX",50).status=="unknown")

GetNumBattlegroundTypes=nil
C_PvP=nil
local plan=P:RankPlan(r,"WSG",100)
assert(plan.status=="provisional" and plan.low==5 and plan.high==8 and plan.n==0)
assert(P:RankPlan(r,"AV",100).status=="unavailable")
local function bg(id,flag)
    return {battlegroundID=id,isHoliday=flag,isRandom=false,isTrainingGround=false}
end
local list={bg(1,false),bg(2,true),bg(3,false),bg(1157,false),bg(2,false)}
list[5].isRandom=true
function GetNumBattlegroundTypes() return #list end
C_PvP={GetBattlegroundInfo=function(i) return list[i] end}
assert(P:BonusMap("AB")==false and P:BonusMap("WSG")==true and P:BonusMap("DS")==false)
assert(P:RankPlan(r,"WSG",100).high==5 and P:RankPlan(r,"AB",100).low==8)
list[5].isRandom=false
assert(P:BonusMap("WSG")==nil)
list[5]=nil
list[2].mapID=529
assert(P:BonusMap("AB")==nil and P:BonusMap("WSG")==nil)
list[2].mapID=489
list[2].battlegroundID=nil
assert(P:BonusMap("WSG")==true)
list[2].isHoliday=secret
assert(P:BonusMap("WSG")==nil)
GetNumBattlegroundTypes=denied
assert(P:BonusMap("AB")==nil)
C_PvP.GetBattlegroundInfo=denied
local calls=0
GetNumBattlegroundTypes=function() calls=calls+1 return #list end
local demo={demo=true,remaining=750,bonus={AB=true}}
local rows={w=1,l=1,n=2,gainV=200,gainD=50,sumV=200,sumD=50}
local ledger={RankSample=function(_,code,bonus)
    assert(code=="AV" or code=="AB" and bonus==true)
    return rows
end}
plan=P:RankPlan(demo,"AB",50,ledger)
assert(plan.bonus and plan.status=="measured" and plan.low==6 and plan.high==6 and plan.n==2)
assert(P:RankPlan(demo,"AV",50,ledger).low==6)
rows={w=1,l=0,n=1,gainV=200,sumV=200,sumD=0}
assert(P:RankPlan(demo,"AB",50,ledger).status=="provisional")
assert(P:RankPlan(demo,"AV",50,ledger).status=="unavailable")
assert(P:RankPlan(demo,"AV",100,ledger).low==4)
rows={w=0,l=1,n=1,gainD=0,sumD=0,sumV=0}
assert(P:RankPlan(demo,"AB",0,ledger).status=="unavailable")
demo.remaining=17
rows={w=7,l=0,n=7,gainV=17/7,sumV=17}
assert(P:RankPlan(demo,"AB",100,ledger).low==7)

-- Use the real rolling sample. A local draw is a loss for win-rate math.
local log=P:NewDashboard()
log:Add({code="AB",result=2,rp=35,rpBonus=true})
log:Add({code="AB",result=1,rp=150,rpBonus=true})
log:Add({code="AB",result=0,rp=25,rpBonus=false})
log:Add({code="AB",result=1,rp=100})
demo.remaining=740
plan=P:RankPlan(demo,"AB",50,log)
assert(plan.status=="measured" and plan.n==2 and plan.gainD==35 and plan.low==8 and plan.high==8)
demo.bonus.AB=false
assert(P:RankPlan(demo,"AB",0,log).high==30)
demo.bonus=nil
assert(P:RankPlan(demo,"AB",100,log).low==8)
assert(calls==0)
