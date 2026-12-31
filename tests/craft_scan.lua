-- Native scanner with synthetic profession windows, bag counts and API guards.
local P={Craft={}}
assert(loadfile("iPeel/Apps/CraftScan.lua"))("iPeel",P)
local C=P.Craft
local checks=0
local function check(v,message)
    assert(v,message)
    checks=checks+1
end
local function scan(n,status)
    local rows,actual=C.Scan()
    check(#rows==n and actual==status,"expected "..n.." "..status..", got "..#rows.." "..actual)
    return rows
end
scan(0,"empty")
local forbidden,secret={},{}
function canaccesstable(v) return v~=forbidden end
function issecretvalue(v) return v==secret end
function canaccessvalue(v) return v~="restricted" end
function InCombatLockdown() return false end
local spells={
    [7411]="Enchantement",[2018]="Forge",[7418]="A bracer",[7420]="B chest",
    [133]="Fireball",[20034]="Crusader",[13262]="Disenchant",[7221]="Iron spike",
}
local items={[6042]="Iron spike",[7967]="Mithril spike",[7969]="Mithril spurs",[12645]="Thorium spike",
    [10940]="Dust",[10938]="Essence",[12000]="An unrelated item"}
local counts={[6042]=1,[7967]=2,[7969]=0,[12645]=1,[10940]=3,[10938]=0}
C_Spell={GetSpellName=function(id) return spells[id] end}
local banked=false
C_Item={
    GetItemNameByID=function(id) return items[id] end,
    GetItemCount=function(id,bank,_,reagents,account)
        if bank or reagents or account then banked=true end
        return counts[id]
    end,
}
-- A customer with no professions can recognize only local, typed identities.
check(C.Resolve(20034,"E")=="Crusader" and C.Resolve(7969,"B")=="Mithril spurs")
for _,id in ipairs({133,13262,7411,12000,secret,forbidden,0,-1,7418.5,"7418",0/0,math.huge,2147483647}) do
    check(not C.Resolve(id,"E") and not C.Resolve(id,"B"),"unexpected service")
end
check(not C.Resolve(6042,"E") and not C.Resolve(7418,"B") and not C.Resolve(7418,secret))
items[6042]=nil
check(C.Resolve(6042,"B")=="Iron spike","uncached fitting")
spells[20034]="|Hspell:133|h[A]|h"
check(not C.Resolve(20034,"E"),"link in name")
spells[20034]="invalid\nlabel"
check(not C.Resolve(20034,"E"),"control in name")
for _,invalid in ipairs({"bad\0id","bad\31id","bad\127id","   "}) do
    spells[20034]=invalid
    check(not C.Resolve(20034,"E"),"invalid label")
end
for _,name in ipairs({"附魔武器 - 十字军","附魔武器 - 十字軍","무기 마법부여 - 성전사"}) do
    spells[20034]=name
    check(C.Resolve(20034,"E")==name,"UTF-8 spell identity")
end

local enchanter,smith=40,250
function GetProfessions() return enchanter and 2,smith and 7 end
function GetProfessionInfo(i)
    if i==2 then return "Enchantement",1,enchanter,300,3,0,333 end
    if i==7 then return "Forge",2,smith,300,4,0,2938 end
end
local function recipe(id,name,learned) return {name=name,learned=learned,recipeID=id} end
local records={
    [7418]=recipe(7418,"A bracer",true),[7420]=recipe(7420,"B chest",true),
    [7426]=recipe(7426,"Unlearned",false),[7443]=recipe(7443,"Disabled",true),
}
records[7443].disabled=true
local function mat(id,n) return {quantityRequired=n,reagentType=1,required=true,reagents={{itemID=id}}} end
local ids={7426,7420,7418,7443,7418}
local slots={
    [7418]={mat(10940,1),mat(10940,2),{required=false,reagentType=2}},
    [7420]={mat(10938,1),mat(10940,4)},
}
local function no() return false end
local function all() return ids end
local api={
    IsTradeSkillLinked=no,IsTradeSkillGuild=no,IsTradeSkillGuildMember=no,IsNPCCrafting=no,
    IsTradeSkillReady=function() return true end,
    GetBaseProfessionInfo=function() return {professionID=333,skillLevel=40} end,
    GetAllRecipeIDs=all,GetFilteredRecipeIDs=function() return {7418} end,
    GetRecipeInfo=function(id) return records[id] end,
    GetRecipeSchematic=function(id,recraft)
        if recraft~=false then error("not the base recipe") end
        return {recipeID=id,reagentSlotSchematics=slots[id]}
    end,
}
C_TradeSkillUI=api
local rows=scan(6,"ready")
check(rows[1].name=="A bracer" and rows[2].name=="B chest")
check(rows[1].stock and rows[1].mats[1].need==3 and #rows[1].mats==1)
check(rows[2].stock==false and rows[2].mats[1].have==0 and not banked)
check(rows[3].kind=="B" and rows[3].id==6042 and rows[3].mats[1].need==1)
check(rows[5].id==7969 and rows[5].stock==false)
counts[10940]=2
check(C.Stock(rows[1])==false and rows[1].mats[1].have==2 and rows[1].stock==false)
counts[10940]=secret
check(C.Stock(rows[1])==nil and rows[1].mats[1].have==nil and rows[1].stock==nil)
counts[10940]=4
check(C.Stock(rows[1])==true and rows[1].stock==true)
counts[10938]=1
check(C.Stock(rows[2])==true)
slots[7418][1].reagents[2]={itemID=10938}
check(scan(6,"partial")[1].stock==nil,"alternatives cannot certify stock")
slots[7418][1].reagents[2]=nil
slots[7418][2]=forbidden
check(scan(6,"partial")[1].stock==nil)
slots[7418][2]=mat(10940,2)
api.GetAllRecipeIDs=nil
check(scan(5,"partial")[1].id==7418,"filtered fallback")
api.GetAllRecipeIDs=all
api.IsTradeSkillLinked=nil
check(scan(4,"partial")[1].kind=="B","missing modern ownership guard")
api.IsTradeSkillLinked=no
api.IsTradeSkillGuildMember=function() return nil end
scan(6,"ready")
api.IsTradeSkillGuildMember=no
records[7418].disabled=secret
check(scan(5,"partial")[1].id==7420,"unreadable recipe availability")
records[7418].disabled=false
for _,fn in ipairs({"IsTradeSkillLinked","IsTradeSkillGuild","IsTradeSkillGuildMember","IsNPCCrafting"}) do
    for _,flag in ipairs({true,secret,"restricted",forbidden}) do
        api[fn]=function() return flag end
        scan(0,"empty")
    end
    api[fn]=function() error("unavailable") end
    scan(0,"empty")
    api[fn]=no
end
InCombatLockdown=function() return true end
scan(0,"empty")
InCombatLockdown=no
smith=nil
api.IsTradeSkillReady=no
scan(0,"empty")
api.IsTradeSkillReady=nil
api.GetBaseProfessionInfo=function() return {professionID=164,skillLevel=300} end
api.GetChildProfessionInfo=function() return {professionID=2940} end
scan(0,"empty")
api.GetBaseProfessionInfo=nil
scan(2,"ready")
api.GetBaseProfessionInfo=function() return {professionID=2940,parentProfessionID=333} end
ids={7418,secret,forbidden,0/0,7426,133}
records[133]=recipe(133,"Fireball",true)
check(scan(1,"partial")[1].id==7418)
local fresh=1999001
records[fresh]=recipe(fresh,"A new recipe",true)
records[fresh].categoryID=2497
records[fresh].skillLineAbilityID=987
api.GetProfessionInfoByRecipeID=function() return {professionID=164} end
check(not C.Resolve(fresh,"E"))
api.GetProfessionInfoByRecipeID=function() return {professionID=2940} end
check(C.Resolve(fresh,"E")=="A new recipe" and not C.Resolve(133,"E"))
records[fresh].recipeID=7418
check(not C.Resolve(fresh,"E"),"unrelated recipe response")
ids={7418,7420,7426}
records[7418].learned=secret
records[7420]=forbidden
scan(0,"empty")
records[7418].learned=true
records[7420]=recipe(7420,"B chest",true)
ids={}
for i=1,520 do ids[i]=7418 end
ids[513]=7420
check(scan(1,"partial")[1].id==7418)
enchanter=nil
for _,rank in ipairs({149,150,214,215,249,250}) do
    smith=rank
    local n=rank==149 and 0 or rank<215 and 1 or rank<250 and 3 or 4
    scan(n,n==0 and "empty" or "ready")
end

-- Legacy books expose only visible rows, so never claim a complete scan.
C_TradeSkillUI,C_Item,C_Spell,GetProfessions,GetProfessionInfo=nil,nil,nil,nil,nil
GetSpellInfo=function(id) return spells[id] end
GetItemCount=function(id) return counts[id] end
function GetNumSkillLines() return 2 end
function GetSkillLineInfo(i)
    if i==1 then return "Forge",true,false,300 end
    return "Enchantement",false,false,210
end
function IsTradeSkillLinked() return nil end
function GetTradeSkillLine() return "Enchantement",210 end
function GetNumTradeSkills() return 4 end
function GetTradeSkillInfo(i) return "B chest",i==1 and "header" or "trivial" end
function GetTradeSkillRecipeLink(i)
    local spellID=i==3 and 133 or 7420
    return "|cffeeeeee|Henchant:"..spellID.."|h[Test]|h|r"
end
function GetTradeSkillNumReagents() return 1 end
function GetTradeSkillReagentInfo() return "Dust",1,2,99 end
function GetTradeSkillReagentItemLink() return "|Hitem:10940:0|h[Dust]|h" end
local trade=scan(1,"partial")[1]
check(trade.stock and trade.mats[1].name=="Dust" and trade.mats[1].have==4)
IsTradeSkillLinked=function() return 1 end
scan(0,"empty")
IsTradeSkillLinked=nil
GetTradeSkillLine=function() return "Forge",250 end
scan(0,"empty")
function GetCraftDisplaySkillLine() return "Enchantement",210 end
function GetNumCrafts() return 3 end
function GetCraftInfo(i) return "A bracer","",i==1 and "header" or i==3 and "unavailable" or "medium" end
function GetCraftRecipeLink(i) return i==3 and "|Hspell:7420|h[Test]|h" or "|Hspell:7418|h[Test]|h" end
GetCraftNumReagents,GetCraftReagentInfo=GetTradeSkillNumReagents,GetTradeSkillReagentInfo
check(scan(1,"partial")[1].stock==nil,"never borrow another window's link")
GetCraftReagentItemLink=GetTradeSkillReagentItemLink
local craft=scan(1,"partial")[1]
check(craft.id==7418 and craft.stock and craft.mats[1].need==2)
print("BonkBay scanner: "..checks.." checks passed")
