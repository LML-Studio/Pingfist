-- BonkBay reads the player's profession book. It never opens, filters or crafts.
local _,P=...
local C=P.Craft

-- The customer may have no profession window. These are recipe identities,
-- never evidence that a character knows them. Forever 1.60.1 reference:
-- SkillLineAbility 333/2940 with SpellReagents, excluding categories 0 and 2595.
local recipes={}
for _,id in ipairs({
    7418,7420,7421,7426,7428,7443,7454,7457,7745,7748,7766,7771,
    7776,7779,7782,7786,7788,7793,7795,7857,7859,7861,7863,7867,
    13378,13380,13419,13421,13464,13485,13501,13503,13522,13529,13536,13538,
    13607,13612,13617,13620,13622,13626,13628,13631,13635,13637,13640,13642,
    13644,13646,13648,13653,13655,13657,13659,13661,13663,13687,13689,13693,
    13695,13698,13700,13702,13746,13794,13815,13817,13822,13836,13841,13846,
    13858,13868,13882,13887,13890,13898,13905,13915,13917,13931,13933,13935,
    13937,13939,13941,13943,13945,13947,13948,14293,14807,14809,14810,15596,
    17180,17181,20008,20009,20010,20011,20012,20013,20014,20015,20016,20017,
    20020,20023,20024,20025,20026,20028,20029,20030,20031,20032,20033,20034,
    20035,20036,20051,21931,22749,22750,23799,23800,23801,23802,23803,23804,
    25072,25073,25074,25078,25079,25080,25081,25082,25083,25084,25086,25124,
    25125,25126,25127,25128,25129,25130,27837,1213622,1213626,1219577,1219578,1219579,
    1219580,1219581,1219587,1220623,1220624,1230643,1245320,1245321,1248458,1248459,1248460,1248461,
    1248497,1248498,1248500,1248505,1248509,1248510,1248511,1248515,1248528,1248599,1248607,1248636,
    1248640,1248645,1248650,1248661,1248665,1248668,1248703,1248739,1248745,1248748,1248752,1248754,
    1248755,1248757,1248760,1248805,1248974,1249006,1249015,1249019,1249057,1249058,1249059,1249060,
    1249061,1249064,1249069,1249070,1249071,1249107,1249112,1249114,1249128,1249152,1249154,1263056,
    1263082,1294054,1306520,1306521,1306522,1306523,1306524,1306525,1328948,
}) do recipes[id]=true end

-- Finished item ID -> minimum skill to apply, then matching name spell.
-- Applying an existing spike or spurs does not require knowing its plans.
local fittings={
    [6042]={150,7221}, [7967]={215,9939}, [7969]={215,9964}, [12645]={250,16651},
}
local lines={[333]="E",[2940]="E",[164]="B",[2938]="B"}
local function readable(v)
    if issecretvalue and issecretvalue(v) or canaccessvalue and not canaccessvalue(v) then return false end
    return type(v)~="table" or not canaccesstable or canaccesstable(v)
end
local function plain(v)
    if readable(v) then return v end
    return nil
end
local function read(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b,c,d,e,f,g=pcall(fn,...)
    if not ok then return nil end
    return plain(a),plain(b),plain(c),plain(d),plain(e),plain(f),plain(g)
end
local function field(t,k)
    if type(t)=="table" then return plain(rawget(t,k)) end
    return nil
end
local function positive(n,max)
    return type(n)=="number" and n>=1 and n<=(max or 9999999) and n%1==0
end
local function label(v)
    -- Windows locale character classes can treat UTF-8 bytes as controls.
    if type(v)=="string" and #v<=220 and v:find("[^ ]") and not v:find("[|%z\1-\31\127]") then return v end
    return nil
end
local function spell(id)
    local api=C_Spell or {}
    return label(read(api.GetSpellName,id)) or label(field(read(api.GetSpellInfo,id),"name"))
        or label(read(GetSpellInfo,id))
end
local function item(id)
    local api=C_Item or {}
    return label(read(api.GetItemNameByID,id)) or label(read(api.GetItemInfo or GetItemInfo,id))
end
local function profession(info)
    local parent=field(info,"parentProfessionID")
    return lines[positive(parent) and parent or field(info,"professionID")]
end
local function enchanting(id,info)
    if recipes[id] then return true end
    -- Future IDs need an exact recipe and profession match on this client.
    if field(info,"recipeID")~=id or not positive(field(info,"categoryID"))
        or field(info,"categoryID")==2595 or not positive(field(info,"skillLineAbilityID")) then return false end
    return profession(read(C_TradeSkillUI and C_TradeSkillUI.GetProfessionInfoByRecipeID,id))=="E"
end
function C.Resolve(id,kind)
    if not positive(plain(id)) or not plain(kind) then return nil end
    if kind=="B" and fittings[id] then return item(id) or spell(fittings[id][2]) end
    if kind~="E" then return nil end
    if recipes[id] then
        local name=spell(id)
        if name then return name end
    end
    local info=read(C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo,id)
    if field(info,"recipeID")==id and enchanting(id,info) then return label(field(info,"name")) end
    return nil
end

-- Count only items on hand. Do not infer available stock from a craftable
-- count, which may depend on tools, skill, station, bank or a filtered view.
function C.Stock(row)
    local unknown=row.incomplete or #row.mats==0
    local short=false
    for _,mat in ipairs(row.mats) do
        local n=read(C_Item and C_Item.GetItemCount or GetItemCount,mat.id,false)
        if n==0 or positive(n,2147483647) then
            mat.have=n
            if n<mat.need then short=true end
        else
            mat.have=nil
            unknown=true
        end
        if mat.name=="#"..mat.id then mat.name=item(mat.id) or mat.name end
    end
    row.stock=nil
    if short then row.stock=false elseif not unknown then row.stock=true end
    return row.stock
end
local function addMat(row,id,need,name)
    if not positive(id) or not positive(need) then row.incomplete=true return end
    for _,mat in ipairs(row.mats) do
        if mat.id==id then mat.need=mat.need+need return end
    end
    row.mats[#row.mats+1]={id=id,need=need,name=label(name) or item(id) or "#"..id}
end
local function schematic(row,api)
    local schema=read(api.GetRecipeSchematic,row.id,false)
    local slots=field(schema,"reagentSlotSchematics")
    if field(schema,"recipeID")~=row.id or type(slots)~="table" or not positive(#slots,32) then
        row.incomplete=true
        return
    end
    for i=1,#slots do
        local slot=field(slots,i)
        local kind,required=field(slot,"reagentType"),field(slot,"required")
        if kind==1 or required==true then
            local options=field(slot,"reagents")
            if type(options)=="table" and #options==1 then
                addMat(row,field(field(options,1),"itemID"),field(slot,"quantityRequired"))
            else
                -- Alternative reagents cannot safely be reduced to the first item.
                row.incomplete=true
            end
        elseif required~=false then row.incomplete=true end
    end
end

-- No peer ingredient names or quantities. Inspect a customer's own
-- client data on demand, independently of their trade skill rank.
function C.Required(id,kind)
    local row={kind=kind,id=id,mats={}}
    if kind=="B" and fittings[id] then
        addMat(row,id,1,C.Resolve(id,kind))
    elseif kind=="E" and C.Resolve(id,kind) then
        schematic(row,C_TradeSkillUI or {})
    end
    C.Stock(row)
    return row
end

local function ranks(api)
    local result={}
    local function remember(kind,rank)
        if kind and positive(rank,1000) then result[kind]=rank end
    end
    local a,b=read(GetProfessions)
    for _,index in pairs({a,b}) do
        if positive(index) then
            local _,_,rank,_,_,_,line=read(GetProfessionInfo,index)
            remember(lines[line],rank)
        end
    end
    if not GetProfessions or not GetProfessionInfo then
        local count=read(GetNumSkillLines)
        if positive(count,512) then
            local names={[spell(2018) or "Blacksmithing"]="B",[spell(7411) or "Enchanting"]="E"}
            for i=1,count do
                local name,header,_,rank=read(GetSkillLineInfo,i)
                if not header then remember(names[name],rank) end
            end
        end
        if type(api.IsTradeSkillLinked)=="function" then
            local active=read(api.GetBaseProfessionInfo)
            remember(profession(active),field(active,"skillLevel"))
        end
    end
    return result
end
local function clear(fn,nilAllowed)
    if not fn then return true end
    local ok,value=pcall(fn)
    return ok and readable(value) and (value==false or nilAllowed and value==nil)
end
local function localBook(api)
    -- Match the Camelot external-list guards, even for players who also
    -- know this profession. A failed or restricted check cannot grant access.
    for _,key in ipairs({"IsTradeSkillLinked","IsTradeSkillGuild","IsTradeSkillGuildMember","IsNPCCrafting"}) do
        if not clear(api[key],key=="IsTradeSkillGuildMember") or not clear(_G[key],true) then return false end
    end
    return clear(IsCraftLinked,true)
end
local function modern(rows,api)
    if type(api.IsTradeSkillLinked)~="function" then return false end
    if api.IsTradeSkillReady and read(api.IsTradeSkillReady)~=true then return false end
    local active=read(api.GetBaseProfessionInfo)
    if not positive(field(active,"professionID")) then active=read(api.GetChildProfessionInfo) end
    if profession(active)~="E" then return false end
    local ids=read(api.GetAllRecipeIDs)
    local complete=type(ids)=="table" and #ids>0
    if not complete then ids=read(api.GetFilteredRecipeIDs) end
    if type(ids)~="table" then return false end
    local seen={}
    for i=1,math.min(#ids,512) do
        local id=field(ids,i)
        if not positive(id) then complete=false
        elseif not seen[id] then
            seen[id]=true
            local info=read(api.GetRecipeInfo,id)
            local learned=field(info,"learned")
            if field(info,"recipeID")~=id or type(learned)~="boolean"
                or not readable(rawget(info,"disabled")) then complete=false
            elseif learned and field(info,"disabled")~=true then
                local name=label(field(info,"name"))
                if name and enchanting(id,info) then
                    local row={kind="E",id=id,name=name,mats={}}
                    schematic(row,api)
                    rows[#rows+1]=row
                else complete=false end
            end
        end
    end
    return complete and #ids<=512
end
local function linkID(link,kind)
    if type(link)~="string" or #link>1024 then return nil end
    return tonumber(link:match("|H"..kind..":(%d+)[:|]") or "")
end
local difficulties={trivial=true,easy=true,medium=true,optimal=true,difficult=true}
local function legacy(rows,craft)
    local title,rank
    local size,info,recipe,number,reagentInfo,reagentLink
    if craft then
        title,rank=read(GetCraftDisplaySkillLine)
        title=title or read(GetCraftName)
        size,info,recipe=GetNumCrafts,GetCraftInfo,GetCraftRecipeLink
        number,reagentInfo,reagentLink=GetCraftNumReagents,GetCraftReagentInfo,GetCraftReagentItemLink
    else
        title,rank=read(GetTradeSkillLine)
        size,info,recipe=GetNumTradeSkills,GetTradeSkillInfo,GetTradeSkillRecipeLink
        number,reagentInfo,reagentLink=GetTradeSkillNumReagents,GetTradeSkillReagentInfo,GetTradeSkillReagentItemLink
    end
    if title~=(spell(7411) or "Enchanting") or rank and not positive(rank,1000) then return end
    local count=read(size)
    if not positive(count,512) then return end
    local seen={}
    for i=1,count do
        local name,level,craftLevel=read(info,i)
        if craft then level=craftLevel end
        if label(name) and difficulties[level] then
            local link=read(recipe,i)
            local id=linkID(link,"enchant") or linkID(link,"spell")
            if recipes[id] and not seen[id] then
                seen[id]=true
                local row={kind="E",id=id,name=name,mats={}}
                local n=read(number,i)
                if positive(n,32) then
                    for j=1,n do
                        local reagent,_,need=read(reagentInfo,i,j)
                        local material=read(reagentLink,i,j)
                        addMat(row,linkID(material,"item"),need,reagent)
                    end
                else row.incomplete=true end
                rows[#rows+1]=row
            end
        end
    end
end
function C.Scan()
    local rows,api={},C_TradeSkillUI or {}
    if not clear(InCombatLockdown,true) or not localBook(api) then return rows,"empty" end
    local known=ranks(api)
    local complete=true
    if known.E then
        complete=modern(rows,api)
        if #rows==0 and not complete then
            legacy(rows,true)
            if #rows==0 then legacy(rows,false) end
        end
    end
    for id,rule in pairs(fittings) do
        if known.B and known.B>=rule[1] then
            local name=C.Resolve(id,"B")
            if name then
                local row={kind="B",id=id,name=name,mats={}}
                addMat(row,id,1,name)
                rows[#rows+1]=row
            else complete=false end
        end
    end
    if #rows==0 then return rows,"empty" end
    for _,row in ipairs(rows) do
        if C.Stock(row)==nil or row.incomplete then complete=false end
    end
    table.sort(rows,function(a,b)
        if a.kind~=b.kind then return a.kind=="E" end
        if a.name~=b.name then return a.name<b.name end
        return a.id<b.id
    end)
    return rows,complete and "ready" or "partial"
end
