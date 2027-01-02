local _, P = ...
local S=P.Mobility
local X=S.Extra
local int,read,put=X.Whole,X.Ask,X.Put
local floor,min,max=math.floor,math.min,math.max
local M,active,shop,feedback,watch,kitchen,rankKind,rankPage,lastOrder
local Bridge={}
local sellers,incoming,dead,replies,silent={}, {}, {}, {}, {}
local working,misses,nextBeacon,nextAsk,nextBuy,requestLog=false,0,0,0,0,{}
local listing,paused,lastBeacon,requesters=nil,nil,-60,{}
local kinds={"w","f"}
local STACK,MAX_STACKS=20,6
local titles={"Apprentice","Tray Runner","Canteen Scout","Portal Baker","Mana Chef","Feast Captain","Archmage of Brunch"}
local menu = {
    w={kind="Water",items={5350,2288,2136,3772,8077,8078,8079},spells={5504,5505,5506,6127,10138,10139,10140}},
    f={kind="Food",items={5349,1113,1114,1487,8075,8076,22895},spells={587,597,990,6129,10144,10145,28612}}
}
local usable={1,5,15,25,35,45,55}
local byID={}
for k,list in pairs(menu) do
    for r,id in ipairs(list.items) do byID[id]={kind=k,level=usable[r],rank=r} end
end
local function title()
    local rank=0
    for n,goal in ipairs({1,5,15,30,60,120}) do if M.total>=goal then rank=n end end
    return rank
end
local function draw()
    X.Draw("eats","foodsettings","pantry","menu","cart","delivery","feedback","conjure","foodranks","foodstock","foodhistory")
end
local function go(page) return function() S.Go(page) end end
local function image(kind) return S.Icon(kind=="w" and "water" or "bread") end
local function display(name)
    if S.prefs.private then return "Player" end
    return name
end
local function blocked(name) return S.IsBlocked and S.IsBlocked(name) end
local function mode() return M.anywhere and "A" or "L" end
local function route(m)
    if m=="A" then return "Anywhere, no extra fee" end
    if m=="L" then return "Local only" end
    return "Confirm travel with mage"
end
local function stacks(n) return n..(n==1 and " stack" or " stacks") end
local function count(c) return c and c.w.n+c.f.n or 0 end
local stages={a="Preparing",r="On the way",n="Nearby",h="Ready to trade"}
function S.FoodStatus()
    if active then return 0,active.unknown and "Check order" or active.accepted and "Track" or "Waiting","delivery" end
    if next(incoming) then return 0,"New order","delivery" end
    local n=count(shop)
    return n,n>0 and stacks(n) or "Cart","cart"
end
local function amount(id)
    return int(read(C_Item and C_Item.GetItemCount or GetItemCount,id),0,100000)
end
local names={}
local function item(id)
    local v=byID[id]
    if not v then return menu[id].kind.." (check rank)" end
    if not names[id] then
        local name=S.Clean(read(C_Item and (C_Item.GetItemNameByID or C_Item.GetItemInfo) or GetItemInfo,id),64)
        if name~="" then names[id]=name end
    end
    return names[id] or "Conjured "..menu[v.kind].kind
end
local function required(id)
    local row=byID[id]
    local fn=C_Item and C_Item.GetItemInfo or GetItemInfo
    if not row or row.required or type(fn)~="function" then return row and (row.required or row.level) end
    local ok,_,_,_,_,n=pcall(fn,id)
    n=ok and int(S.Plain(n),0,99)
    if n then row.required=max(1,n) end
    return row.required or row.level
end
local function level() return int(read(UnitLevel,"player"),1,99) end
local function known(spell)
    local result=read(C_SpellBook and C_SpellBook.IsSpellKnown,spell)
    if result==nil then result=read(IsPlayerSpell or IsSpellKnown,spell) end
    return result==true
end
local function bit(mask,r) return floor((mask or 0)/2^(r-1))%2==1 end
local function inventory(k)
    local total,best,bits,spells,stock=0,0,0,0,{}
    local uncertain=false
    local list=menu[k]
    for r,id in ipairs(list.items) do
        local n=amount(id)
        if not n then uncertain=true n=0 end
        local can=known(list.spells[r])
        total=total+n
        stock[r]=min(MAX_STACKS,floor(n/STACK))
        if stock[r]>0 then bits=bits+2^(r-1) end
        if can then spells=spells+2^(r-1) end
        if stock[r]>0 or can then best=r end
    end
    return best==0 and list.manual and "r" or tostring(min(999,total)),best,bits,table.concat(stock),spells,uncertain
end
local function myMap()
    local zone,map=S.Location()
    return int(map,1,99999),(S.Clean(zone,48):gsub("~"," "))
end
local function location(map,fallback)
    local info=map and map>0 and C_Map and read(C_Map.GetMapInfo,map)
    local name=type(info)=="table" and S.Clean(info.name,48) or ""
    if name=="" then name=S.Clean(fallback,48) end
    return name~="" and name or "Unknown zone"
end
local function scrollState()
    if (amount(213548) or 0)<1 then return "0" end
    local start,dur=read(C_Container and C_Container.GetItemCooldown or GetItemCooldown,213548)
    if not S.Num(start) or not S.Num(dur) or start+dur>S.Now() then return "0" end
    return read(UnitOnTaxi,"player") and "2" or "1"
end
local function groupUnit(key)
    if not read(IsInGroup) then return end
    local raid=read(IsInRaid)
    for i=1,raid and 40 or 4 do
        local unit=(raid and "raid" or "party")..i
        if S.Key(S.Unit(unit))==key then return unit end
    end
end
-- Local stock is a snapshot. Seven digits per kind give full stacks by rank,
-- capped at the trade limit. A separate mask identifies conjurable ranks.
local function capacity(seller,k,id)
    if not seller then return MAX_STACKS end
    if id==k then
        if seller[k]=="r" then return MAX_STACKS end
        if seller.old and seller[k.."Max"]==0 then return min(MAX_STACKS,floor(tonumber(seller[k])/STACK)) end
        return 0
    end
    local row=byID[id]
    if not row or row.kind~=k then return 0 end
    local r=row.rank
    local limit=seller[k.."Max"]
    if limit and r>limit or not limit and seller[k]=="0" then return 0 end
    if seller[k.."Stock"] then
        if bit(seller[k.."Spells"],r) then return MAX_STACKS end
        return tonumber(seller[k.."Stock"]:sub(r,r)) or 0
    end
    -- Older clients report only an upper rank, never exact quantities per rank.
    return MAX_STACKS
end
local function ranks(seller,kind)
    local lev=level()
    local choices={}
    if seller and seller.old then
        if seller[kind]~="r" and tonumber(seller[kind])<STACK and (seller[kind.."Max"] or 0)==0 then return choices end
        -- A zero rank with advertised stock is a generic, unranked request.
        if seller[kind.."Max"]==0 then return {kind} end
        if seller.bridge and seller.choices then
            for _,id in ipairs(seller.choices[kind]) do
                if lev and required(id)<=lev and capacity(seller,kind,id)>0 then choices[#choices+1]=id end
            end
            if #choices==0 and seller[kind]=="r" and not seller[kind.."Max"] then choices[1]=kind end
            return choices
        end
    end
    for r=7,1,-1 do
        local id=menu[kind].items[r]
        if lev and required(id)<=lev and capacity(seller,kind,id)>0 then choices[#choices+1]=id end
    end
    if seller and seller[kind]=="r" and not seller[kind.."Max"] and not seller[kind.."Stock"] then choices={kind} end
    if #choices==0 and seller and seller[kind]=="r" then choices[1]=kind end
    return choices
end
local function available(seller,k,id)
    local row=byID[id]
    if not row then return "Confirm rank" end
    if not seller then return STACK.." each" end
    local byRank=seller[k.."Stock"]
    if byRank then
        local n=tonumber(byRank:sub(row.rank,row.rank))
        if n>0 then return n.." ready" end
        return bit(seller[k.."Spells"],row.rank) and "To order" or "Sold out"
    end
    return bit(seller[k.."Bits"],row.rank) and "1+ ready" or seller[k.."Max"] and "To order" or "Ask mage"
end
local function claim()
    local code=S.Net.RealmCode and S.Net.RealmCode() or ""
    local guid=read(UnitGUID,"player")
    local server=type(guid)=="string" and guid:match("^Player%-(%d+)%-%x+$")
    return code~="" and int(server,1,9999999) and code..server or ""
end
local function compatible(tag)
    local code=S.Net.RealmCode and S.Net.RealmCode() or ""
    return not tag or tag=="" or code=="" or tag:sub(1,1)==code
end
local function pauseReason()
    if read(UnitIsAFK,"player") then return "Away" end
    if read(IsInInstance) then return "In an instance" end
    if read(UnitIsDeadOrGhost,"player") then return "Waiting to revive" end
    if not myMap() then return "Waiting for a zone" end
end
-- Throttle or a late channel join can outlive a kitchen's stock and route.
function S.KitchenAllowed(f,old)
    if not working or paused or active or not M.enabled or pauseReason() or not f or f[3]~=X.Team()
        or M.fee~=tonumber(f[6]) or myMap()~=tonumber(f[7]) or old and M.fee==0 then return false end
    local w,wr,wb,ws,wc=inventory("w")
    local food,fr,fb,fs,fc=inventory("f")
    return w==f[4] and food==f[5] and wr..fr==f[9] and wb==tonumber(f[10]) and fb==tonumber(f[11])
        and (old or mode()==f[14] and ws==f[15] and fs==f[16] and wc==tonumber(f[17]) and fc==tonumber(f[18]))
end
local function beacon(on)
    local faction=X.Team()
    if not faction then return false end
    local map,zone=myMap()
    local w,wr,wb,ws,wc=inventory("w")
    local f,fr,fb,fs,fc=inventory("f")
    if on and (not map or wr+fr==0 and w~="r" and f~="r") then
        paused=not map and "Waiting for a zone" or "Restock your kitchen"
        on=false
    end
    local flag,fee,area,rank,maxima=on and "1" or "0",tostring(M.fee),tostring(map or 0),tostring(title()),wr..fr
    local tag=claim()
    -- e1 reserves field 12 for the realm claim. Only iPeel advertises a zero
    -- price. Wuber rejects 0c and must never receive a made-up substitute.
    local own=X.Wire("E",nil,false,"e1",flag,faction,w,f,fee,area,rank,maxima,tostring(wb),tostring(fb),tag,
        "d1",mode(),ws,fs,tostring(wc),tostring(fc),zone)
    local old=M.fee>0 and X.Wire("E",nil,true,"e1",flag,faction,w,f,fee,area,rank,maxima,tostring(wb),tostring(fb),tag)
    if on and (own or old) then
        listing={map=map,fee=M.fee,mode=mode(),old=old,own=own,at=S.Now()}
        lastBeacon=S.Now()
    elseif not on then listing=nil end
    nextBeacon=S.Now()+((own or old) and 60 or 12)
    return own or old
end
-- Wuber owns its ticket IDs, cache and channel while it is loaded.
-- A buyer open or a one-time login sample may ask. A list read never does.
local listener,expireAt,checkingUntil,waiting,preloaded
local nextOwner=0
local function stopOwner()
    local old=waiting
    waiting=nil
    if old then S.EndFoodListen(old) end
end
local function provider()
    if not M or not M.enabled or not S.WuberEnabled() then return end
    local w=S.Plain(S.Legacy())
    if type(w)~="table" or type(S.Plain(w.db))~="table" then return end
    local e=S.Plain(w.Eats)
    if type(e)~="table" or (e.IsOn and read(e.IsOn)~=true) then return end
    return e,w
end
local function listen(w)
    if listener==w or type(w.Listen)~="function" then return end
    if pcall(w.Listen,"EATS",function(event)
        event=S.Plain(event)
        if listener~=w then return end
        if event=="off" and waiting and waiting.owner==w then stopOwner() end
        if active and active.bridge and (event=="order" or event=="accepted" or event=="ended" or event=="off"
            or event=="track" or event=="delivered") then
            -- PlaceOrder and delivery can fire before the owner's call has returned.
            local o=active
            if not o.pending then
                o.pending=true
                C_Timer.After(0,function()
                    o.pending=nil
                    if active==o then S.Guard(Bridge.sync,o) end
                end)
            end
        end
        if M.enabled and S.WuberEnabled() and (event=="couriers" or event=="off" or event=="on") then
            X.Draw("eats","menu","cart","foodranks")
        end
    end) then
        listener=w
        read(w.Listen,"NETWORK",function()
            if listener==w and S.WuberEnabled() then X.Draw("eats") end
        end)
    end
end
S.On("ADDON_LOADED",function(name)
    if S.Plain(name)=="Wuber" and M and M.enabled and S.WuberEnabled() then X.Draw("eats","menu","cart") end
end)
function S.MealsBusy()
    return working or (active and active.old) or false
end
function S.MealQueryValid(id)
    local locked=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if not id then return false end
    if id.startup then
        if preloaded~=id or not S.PreloadValid(id.startup) then return false end
    elseif S.MealQueryID~=id or S.Current()~="eats" then return false end
    return M and M.enabled and not working and not active
        and P.db.hudEnabled and S.IsTownMap() and read(IsInInstance)==false
        and not S.Busy() and (not locked or read(locked)==false) and X.Team()==id.team
end
local function stopQuery()
    S.MealQueryID,preloaded,checkingUntil=nil,nil,nil
    stopOwner()
end
S.On("PLAYER_REGEN_DISABLED",stopQuery)
S.On("PLAYER_LEAVING_WORLD",stopQuery)
S.On("PLAYER_LOGOUT",stopQuery)
S.On("SHAREDOFF",stopOwner)
local function askable(e)
    if not e or type(e.AskMages)~="function" or e.CardState and read(e.CardState)~="on"
        or read(e.IsMage)==true or read(e.Delivering)==true then return false end
    local order=read(e.MyOrder)
    return type(order)~="table" or (order.state~="waiting" and order.state~="accepted")
end
local function queryLive(q)
    return waiting==q and not q.ended and S.Now()<q.untilAt and S.WuberEnabled()
        and q.owner==S.Legacy() and S.OwnerCanSend(q.owner) and S.MealQueryValid(q.id)
end
local function listening(q)
    if not queryLive(q) then return false end
    local e,w=provider()
    if not e or e~=q.eats or not askable(e) then return false end
    if not q.why then return true end
    -- External background listening is also subject to the player's
    -- notification choices. Never manufacture a low-health or UI state.
    local db=w.db
    return w.loggedIn==true and w.VERSION=="2.9.28" and read(q.off)==false
        and db.eatsCard~=false and db.eatsOff~=true and not (db.eatsOffers==false and db.eatsMark==false)
        and read(e.IsMage)==false and read(e.Delivering)==false and read(e.CardState)=="on"
        and read(IsInRaid)==false and (not UnitIsDeadOrGhost or read(UnitIsDeadOrGhost,"player")==false)
        and (not q.listening or e.Listening==q.listening)
end
local function checkConnection(now)
    local q=waiting
    if not q then return end
    if not queryLive(q) then stopOwner() return end
    local w=q.owner
    if not q.eats then
        -- The optional owner can finish login after the native query.
        -- Wait for that same instance only, leaving native offers usable.
        local eats=S.Plain(w.Eats)
        if type(S.Plain(w.db))~="table" or type(eats)~="table" or w.loggedIn==false
            or (eats.Listening and w.loggedIn~=true) then return end
        local e=read(provider)
        if not askable(e) then stopOwner() return end
        q.eats=e
        listen(w)
        local mode=read(S.BeginFoodListen,q,listening)
        if not mode or not listening(q) then stopOwner() return end
        if S.WakeWuber then S.WakeWuber(q.id.startup and "startup" or "doughdash",q) end
    end
    if not listening(q) then stopOwner() return end
    if q.accepted or now<q.nextTry then return end
    if q.why then
        local ok,reason=pcall(q.why)
        if not ok or reason~=nil then stopOwner() return end
    end
    -- A channel number alone does not imply a successful join. Wuber
    -- processes the game's acknowledgement and any rejection itself.
    if (q.why or w.OnNetwork) and read(w.OnNetwork)~=true then return end
    q.nextTry=now+2
    local accepted=read(q.eats.AskMages)
    if accepted==true then
        nextOwner,checkingUntil=now+60,now+15
        q.accepted=true
        if not q.listening then stopOwner() end
        X.Draw("eats")
    elseif accepted~=false or not q.listening then
        -- An exception or an unknown return is never a retry signal.
        nextOwner=now+60
        stopOwner()
    end
end
function S.FoodDiscovery(auto,job)
    local now=S.Now()
    if not job and preloaded then
        -- Native navigation clears the visible token. Transfer the
        -- existing sample so delayed attempts stop when this view closes.
        if S.MealQueryValid(preloaded) and S.Current()=="eats" then
            S.MealQueryID=preloaded
            preloaded.startup=nil
        end
        preloaded=nil
    end
    if waiting and not queryLive(waiting) then stopOwner() end
    local w=S.WuberEnabled() and read(S.Legacy)
    local askShared=w and now>=nextOwner
    if waiting or (now<nextAsk and (job or not askShared)) then
        if not auto then S.Note("Next search in "..X.TTL((w and min(nextAsk,nextOwner) or nextAsk)-now)) end
        return
    end
    local id={team=X.Team(),startup=job}
    preloaded=job and id or nil
    S.MealQueryID=id
    if not id.team or not S.MealQueryValid(id) then
        S.MealQueryID,preloaded=nil,nil
        if not auto then S.Note("Search outside instances and combat with chat available.") end
        return
    end
    if job then S.Net.Connect() end
    local sent=now>=nextAsk and X.Public("E","e1","a",id.team)
    if sent then nextAsk,checkingUntil=now+60,now+15 end
    if askShared then
        -- A pending join or a rejected ask must not spin on repeated
        -- openings. Only an accepted ask starts its full minute here.
        nextOwner=now+20
        waiting={id=id,owner=w,untilAt=now+20,nextTry=now}
        checkConnection(now)
        if waiting and not waiting.accepted then checkingUntil=waiting.untilAt end
    end
    if not auto then
        if not sent and not waiting and not (checkingUntil and now<checkingUntil) then
            S.Note("No search confirmed. Check Network.")
        end
        draw()
    end
end
local function ask() S.FoodDiscovery(false) end
local function live(v)
    return v and (not v.old or S.WuberEnabled()) and S.Now()-v.at<150 and not blocked(v.name) and compatible(v.claim)
end
local function stocked(v)
    for _,k in ipairs(kinds) do
        if v[k]=="r" or tonumber(v[k])>=STACK or (v[k.."Max"] or 0)>0 then return true end
    end
    return false
end
local fields={"key","name","map","at","age","fee","rank","water","food","maxWater","maxFood",
    "readyWater","readyFood","faction","ruleset"}
local function courier(w,list,index,now)
    local c=S.Plain(list[index])
    if type(c)~="table" then return end
    for _,field in ipairs(fields) do
        local value=c[field]
        if (issecretvalue and issecretvalue(value)) or (canaccessvalue and not canaccessvalue(value)) then return end
    end
    if not S.Net.BridgeMatch(c.name,c.key,c.faction,c.ruleset) or blocked(c.name)
        or (w.IsHidden and read(w.IsHidden,c.key)~=false) then return end
    local at=S.Num(c.at)
    if c.at==nil and S.Num(c.age) then at=now-S.Num(c.age) end
    if not at or at<0 or at>now or now-at>=150 then return end
    local fee,rank,map=int(c.fee,1,99999999),int(c.rank or 0,0,6),int(c.map or 0,0,99999)
    if not fee or not rank or not map then return end
    local v={name=c.name,key=S.Key(c.name),ownerKey=c.key,fee=fee,rank=rank,map=map,at=at,old=true,bridge=true}
    for _,k in ipairs(kinds) do
        local suffix=k=="w" and "Water" or "Food"
        local n,top,bits=c[suffix:lower()],c["max"..suffix],c["ready"..suffix]
        if n~="r" and not int(n,0,999) or top~=nil and not int(top,0,7)
            or bits~=nil and not int(bits,0,127) then return end
        v[k],v[k.."Max"],v[k.."Bits"]=tostring(n),tonumber(top),tonumber(bits)
    end
    if not stocked(v) then return end
    return v
end
-- Compute choices for the selected menu only, with a fresh copy of the
-- public fields. Wuber knows the rank flags and the client item levels.
local function rankChoices(v)
    local e=provider()
    if not e or type(e.RankChoices)~="function" then return end
    local lv=level()
    local theirs=int(read(e.MyLevel),1,99)
    v.choices={w={},f={}}
    if not lv then return end
    lv=min(lv,theirs or lv)
    for _,k in ipairs(kinds) do
        local offers=read(e.RankChoices,k=="w" and "water" or "food",lv,
            {maxWater=v.wMax,maxFood=v.fMax,readyWater=v.wBits,readyFood=v.fBits})
        if type(offers)=="table" then
            local seen={}
            for i=1,min(#offers,7) do
                local choice=S.Plain(offers[i])
                if type(choice)=="table" then
                    local id=int(S.Plain(choice.id),1,999999)
                    local row=byID[id]
                    if row and row.kind==k and not seen[id] and int(S.Plain(choice.minLevel),1,lv)
                        and row.rank==S.Num(choice.rank) then
                        seen[id]=true
                        table.insert(v.choices[k],id)
                    end
                end
            end
        end
    end
end
local function offers()
    local out,now={},S.Now()
    expireAt=nil
    if not M.enabled then return out end
    local loaded=S.Legacy()
    for key,v in pairs(sellers) do
        if (not v.old or not loaded) and live(v) then out[key]=v end
    end
    local e,w=read(provider)
    if not e then return out end
    listen(w)
    local rows=read(e.OpenCouriers or e.Couriers)
    if type(rows)=="table" then
        for i=1,min(#rows,50) do
            local v=read(courier,w,rows,i,now)
            if v and not out[v.key] then
                out[v.key]=v
                expireAt=min(expireAt or math.huge,v.at+150)
            end
        end
    end
    return out
end
function X.inbox.E(name,key,f,direct,old)
    if not M or not M.enabled or f[1]~="e1" or f[3]~=X.Team() then return end
    if f[2]=="a" then
        if not direct and working and not active and not paused and not pauseReason() and S.Now()-lastBeacon>=15 then beacon(true) end
        return
    end
    local prior=sellers[key]
    if old and prior and not prior.old and live(prior) then return end
    if f[2]=="0" then
        if prior and (old==prior.old or not old) then sellers[key]=nil draw() end
        return
    end
    if f[2]~="1" then return end
    local fee,map,rank=int(f[6],old and 1 or 0,99999999),int(f[7],0,99999),int(f[8],0,6)
    if not (fee and map and rank) then return end
    for i=4,5 do if f[i]~="r" and not int(f[i],0,999) then return end end
    local w,r=(f[9] or ""):match("^([0-7])([0-7])$")
    if (f[9] or "")~="" and not w then return end
    local tag=(f[12] or ""):match("^[A-J]%d+$")
    if not compatible(tag) then return end
    local v={at=S.Now(),name=name,key=key,old=old,fee=fee,map=map,rank=rank,w=f[4],f=f[5],claim=tag,
        wMax=tonumber(w),fMax=tonumber(r),wBits=int(f[10],0,127),fBits=int(f[11],0,127)}
    if not old and f[13]=="d1" then
        if (f[14]~="L" and f[14]~="A") or not w or map==0 then return end
        v.mode,v.zone=f[14],S.Clean(f[19],48)
        for i,k in ipairs(kinds) do
            local stock,spells=f[14+i],int(f[16+i],0,127)
            if not stock or #stock~=7 or stock:find("[^0-6]") or not spells then return end
            v[k.."Stock"],v[k.."Spells"]=stock,spells
        end
    end
    if old and not stocked(v) then sellers[key]=nil else put(sellers,key,v,50) end
    draw()
end

local consent=0
local function send(o,verb,...)
    if o.bridge then return false end
    if verb=="o" or verb=="a" or verb=="w" or verb=="m" then
        local packet={order=o,id=o.id,name=o.name,old=o.old,verb=verb,consent=consent,initial=true,
            position=verb=="w" or verb=="m" and select(2,...)~="",stage=o.stage}
        if verb=="o" or verb=="a" then o.pending=packet end
        local ok=S.Net.PostMeal(packet,...)
        packet.initial=nil
        if not ok and o.pending==packet then o.pending=nil end
        return ok
    end
    if verb=="x" and o.buyer and o.pending then return false end
    return X.Wire("O",o.name,o.old,verb,"e1",o.id,...)
end
local function explain(rows)
    local pieces={}
    for _,r in ipairs(rows) do pieces[#pieces+1]=r.n.."x "..item(r.id) end
    return table.concat(pieces,", ")
end
local function decode(order)
    if type(order)~="string" or #order>50 then return end
    local rows,total,seen={},0,{}
    for entry in (order..","):gmatch("([^,]*),") do
        local raw,num=entry:match("^(%w+)x([1-6])$")
        local id=int(raw,1,999999) or raw
        if not (byID[id] or id=="w" or id=="f") or seen[id] then return end
        seen[id]=true
        total=total+tonumber(num)
        if total>MAX_STACKS then return end
        rows[#rows+1]={id=id,n=tonumber(num)}
    end
    if total>0 then return rows end
end
local function reputation(o,source)
    if o.buyer or o.friendly or o.counted or source~="trade complete" then return end
    local day=floor(S.Time()/86400)
    if M.day~=day then M.day=day M.recent={} end
    if M.recent[o.key] or X.Count(M.recent)>=500 then return end
    local prev=title()
    M.total=M.total+1
    o.counted=true
    M.recent[o.key]=true
    if title()>prev then S.Note("Delivery title unlocked. "..titles[title()+1]) end
end
local function close(o,msg,source)
    if not o or o~=active then return end
    lastOrder={name=o.name,summary=msg,rows=o.rows}
    if source then
        reputation(o,source)
        if o.buyer then
            o.reviewUntil=S.Now()+600
            feedback=o
            shop=nil
        else put(replies,o.key..":"..o.id,{at=S.Now(),order=o},40) end
        local detail="Quoted "..S.Gold(o.fee).." / "..source.." / "..explain(o.rows)
        S.Record(o.buyer and "Food received" or "Food delivered",o.name,location(o.map),o.paid,detail)
    end
    if not o.bridge then put(dead,o.key..":"..o.id,S.Now(),100) end
    active,watch=nil,nil
    if working then nextBeacon=S.Now()+5 end
    S.Note(msg)
    draw()
end
local function dismiss(o,why)
    if incoming[o.key]~=o then return end
    send(o,"d",why)
    put(dead,o.key..":"..o.id,S.Now(),100)
    incoming[o.key]=nil
    draw()
end
local function cancel(o,why)
    if o~=active then return end
    if o.buyer and why=="c" then nextBuy=S.Now()+30 end
    send(o,"x",why)
    close(o,why=="t" and "Delivery timed out." or "Delivery closed.")
end
local function stop()
    if working then beacon(false) end
    working,paused,listing=false,nil,nil
    for _,v in pairs(incoming) do dismiss(v,"b") end
    draw()
end
local function service(v)
    if not v then stop() return end
    if not M.enabled or active or working or X.Class()~="MAGE" then return end
    local why=pauseReason()
    if S.Busy() or why then S.Note("Kitchen unavailable. "..(why or "Leave combat first.")) return end
    local w,wr=inventory("w")
    local f,fr=inventory("f")
    if wr+fr==0 and w~="r" and f~="r" then S.Note("Prepare a full stack or confirm stock in Inventory.") return end
    working,paused,misses=true,nil,0
    if not beacon(true) then S.Note("Waiting for a channel to list your kitchen.") end
    draw()
end
local function start(o)
    o.due=S.Now()+1800
    o.accepted,o.stage,o.lastStage,o.sent,o.next=true,"a","a",0,0
    active=o
    S.Note("Order accepted. Meet "..display(o.name).." for a manual trade.")
    draw()
end
-- Allocate exact ranks before generic requests so the same stack is never counted twice.
local function covers(o,have,preparing)
    local generic={w=0,f=0}
    for id,n in pairs(have) do
        local row=byID[id]
        if row and (not o.level or required(id)<=o.level) then generic[row.kind]=generic[row.kind]+n end
    end
    local complete=true
    for _,r in ipairs(o.rows) do
        local row=byID[r.id]
        if row then
            if o.level and required(r.id)>o.level then return false end
            local n,need=have[r.id] or 0,r.n*STACK
            local canMake=preparing and known(menu[row.kind].spells[row.rank])
            if n<need and not canMake then complete=false end
            generic[row.kind]=generic[row.kind]-min(n,need)
        end
    end
    for _,k in ipairs(kinds) do have[k]=generic[k] end
    for _,r in ipairs(o.rows) do
        if menu[r.id] and generic[r.id]<r.n*STACK and not (preparing and menu[r.id].manual) then complete=false end
    end
    return complete
end
local function prepared(o)
    local counts={}
    for id in pairs(byID) do counts[id]=amount(id) or 0 end
    return covers(o,counts,true)
end
local function quoteValid(o)
    return listing and (o.old and listing.old or not o.old and listing.own)
        and listing.fee==o.fee and listing.mode==o.mode and listing.map==o.origin and S.Now()-listing.at<150
        and mode()==o.mode and M.fee==o.fee and myMap()==o.origin and (o.mode=="A" or o.map==o.origin)
end
local function accept(o)
    if active or not working or incoming[o.key]~=o or o.due<=S.Now() then S.Note("That request has expired.") return end
    if S.Busy() or paused or pauseReason() then S.Note("Check your kitchen status before accepting.") return end
    if blocked(o.name) or not quoteValid(o) then dismiss(o,"d") S.Note("The offer changed. Ask for a new order.") return end
    if not prepared(o) then dismiss(o,"s") S.Note("Not enough stock for this order.") return end
    local ok
    if o.locked then ok=send(o,"a",scrollState(),tostring(o.fee),o.mode,tostring(o.origin))
    else ok=send(o,"a",scrollState()) end
    if not ok then S.Note("Could not send acceptance.") return end
    misses=0
    incoming[o.key]=nil
    for _,other in pairs(incoming) do dismiss(other,"b") end
    beacon(false)
    if o.pending then active=o else start(o) end
    S.Go("delivery")
end
-- Stage-only messages contain no coordinates. Coalesce quick changes separately
-- from the 15-second position timer and the 40-pin budget.
local function publishStage(o)
    local now=S.Now()
    if o.buyer or o.lastStage==o.stage or o.failedStage==o.stage or blocked(o.name) or now<(o.stageDue or 0) then return end
    o.stageDue=now+2
    if send(o,"m",o.stage,"","","","",scrollState()) then
        o.lastStage=o.stage
    else
        o.failedStage=o.stage
        S.Note("Stage update failed. Tap the stage to retry.")
    end
end
local function target(o)
    publishStage(o)
    if not M.track or o.next>S.Now() or o.sent>=40 or blocked(o.name) or S.Now()<(o.stageDue or 0) then return end
    local _,map,x,y=S.Location()
    if not (int(map,1,99999) and x and y) then return end
    local a,b,c=tostring(map),tostring(floor(x*1000+.5)),tostring(floor(y*1000+.5))
    local mark=a..":"..b..":"..c
    if mark==o.last and S.Now()-o.update<30 then return end
    local cap=o.sent==39 and "1" or ""
    local ok
    if o.buyer then ok=send(o,"w",a,b,c,cap,read(IsResting) and "1" or "0")
    else ok=send(o,"m",o.stage,a,b,c,cap,scrollState()) end
    o.next=S.Now()+15
    if ok then o.sent,o.last,o.update,o.lastStage=o.sent+1,mark,S.Now(),o.stage end
end
local reasons={b="Mage busy",n="No answer",f="Queue full",s="Out of stock",d="Declined"}
local function friendly(name)
    if groupUnit(S.Key(name)) or read(UnitIsInMyGuild,name) then return true end
    local count=int(read(GetNumGuildMembers),1,1000)
    if count then
        for i=1,count do
            if S.Key(read(GetGuildRosterInfo,i))==S.Key(name) then return true end
        end
    end
    return S.account.mealAlts and S.account.mealAlts[S.Key(name)]==true
end
local cancelReasons={c="Order cancelled",o="Service closed",t="Request timed out",r="Mage cannot reach you",h="Order handed over"}
local function optional(v,lo,hi)
    return not v or v=="" or int(v,lo,hi)~=nil
end
local function orderRequest(name,key,id,f,old)
    if not working or incoming[key] or dead[key..":"..id] then return end
    local rows,map=decode(f[5]),int(f[4],1,99999)
    if not rows or not map or not optional(f[6],1,99) or not optional(f[7],0,1) then return end
    if active and active.id==id and active.key==key then return end
    local now=S.Now()
    local recent=requesters[key] or {}
    while recent[1] and now-recent[1]>=600 do table.remove(recent,1) end
    if #recent>=4 then return end
    recent[#recent+1],recent.at=now,now
    put(requesters,key,recent,80)
    local o={id=id,rows=rows,map=map,name=name,key=key,old=old,due=now+45,fee=M.fee,level=int(f[6],1,99),
        origin=listing and listing.map,mode=mode(),locked=not old and f[9]~=nil,resting=f[7]=="1"}
    local function decline(reason)
        send(o,"d",reason)
        put(dead,key..":"..id,now,100)
    end
    if active or paused or pauseReason() then return decline("b") end
    if X.Count(incoming)>=3 then return decline("f") end
    if not quoteValid(o) or not old and int(f[8],0,99999999)~=M.fee then return decline("d") end
    if o.locked and (f[9]~=mode() or int(f[10],1,99999)~=o.origin or not o.level) then return decline("d") end
    if not prepared(o) then return decline("s") end
    o.friendly=friendly(name)
    incoming[key]=o
    S.Note("DoughDash order from "..display(name).."  /  "..explain(rows))
    draw()
end
local function receipt(o)
    close(o,"Buyer reported receipt. Payment unverified.","buyer receipt")
end
function X.inbox.O(name,key,f,direct,old)
    if not direct or not M or not M.enabled or f[2]~="e1" then return end
    local op,id=f[1],f[3]
    if not (id and #id==6 and id:match("^%w+$")) then return end
    if op=="o" then return orderRequest(name,key,id,f,old) end
    if op=="x" and not cancelReasons[f[4]] then return end
    if op=="x" and incoming[key] and incoming[key].id==id and old==incoming[key].old then
        put(dead,key..":"..id,S.Now(),100)
        incoming[key]=nil draw() return
    elseif op=="t" then
        local token=key..":"..id
        local rec=replies[token]
        local n=int(f[4],1,5)
        if rec and rec.order.old==old and n and optional(f[5],0,99) and S.Now()-rec.at<=600 then
            replies[token]=nil
            M.stars=M.stars+n
            M.reviews=M.reviews+1
            S.Note(display(name).." rated the delivery "..n.."/5.")
            draw()
        end
        return
    end
    local o=active
    if not o or o.bridge or o.id~=id or o.key~=key or o.old~=old or S.Now()>=o.due then return end
    if o.pending and op~="x" then return end
    if op=="x" then close(o,cancelReasons[f[4]]..".")
    elseif not o.accepted then
        if op=="a" and optional(f[4],0,2) then
            if o.locked and (int(f[5],0,99999999)~=o.fee or f[6]~=o.mode or int(f[7],1,99999)~=o.origin
                    or myMap()~=o.map) then
                send(o,"x","c")
                close(o,"Price or route changed. Review the menu.")
                return
            end
            silent={}
            o.scroll=int(f[4],0,2)
            start(o)
        elseif op=="d" and reasons[f[4]] then close(o,reasons[f[4]]) end
    elseif op=="g" and not o.buyer then
        if watch then o.received=true else receipt(o) end
    elseif (op=="m" and o.buyer and stages[f[4]]) or (op=="w" and not o.buyer) then
        local i=op=="m" and 5 or 4
        if not optional(f[i+3],1,1) or not optional(f[i+4],0,o.buyer and 2 or 1) then return end
        local m,x,y=int(f[i],1,99999),int(f[i+1],0,1000),int(f[i+2],0,1000)
        if m and x and y then
            if o.point and S.Now()-o.point.at<2 then return end
            o.point={map=m,x=x/10,y=y/10,at=S.Now(),cap=f[i+3]=="1"}
        elseif op~="m" or f[i]~="" or f[i+1]~="" or f[i+2]~="" then return end
        if o.buyer then o.stage=f[4] o.scroll=int(f[9],0,2)
        else o.resting=f[8]=="1" end
        draw()
    end
end

-- A server-completed trade proves items only for this partner and exact ranks.
-- Money is a separate observation. Only a matching wallet change becomes a receipt.
local function inspect()
    local o=active
    if not watch or watch.order~=o or watch.closed or not o then return end
    if S.Key(S.Unit("NPC"))~=o.key then watch=nil draw() return end
    local info=o.buyer and GetTradeTargetItemInfo or GetTradePlayerItemInfo
    local link=o.buyer and GetTradeTargetItemLink or GetTradePlayerItemLink
    local have={}
    for i=1,MAX_STACKS do
        local str=read(link,i)
        local id=type(str)=="string" and tonumber(str:match("item:(%d+)"))
        if id and byID[id] then
            local _,_,qty=read(info,i)
            qty=int(qty,1,999) or 0
            have[id]=(have[id] or 0)+qty
        end
    end
    watch.ready=covers(o,have,false)
    watch.have=have
    local mine,theirs=S.Num(read(GetPlayerTradeMoney)),S.Num(read(GetTargetTradeMoney))
    if o.buyer then watch.price,watch.other=mine,theirs else watch.price,watch.other=theirs,mine end
    draw()
end
local function prove()
    local w,o=watch,active
    if not w or not o or w.order~=o or not w.closed or not w.complete or not w.ready then return end
    if S.Now()-w.closed>4 or S.Now()-w.complete>4 then return end
    if w.price and w.other==0 and w.wallet then
        local wallet=S.Num(read(GetMoney))
        local change=o.buyer and -w.price or w.price
        if wallet and wallet-w.wallet==change then o.paid=w.price
        elseif w.price>0 and S.Now()-w.closed<1 then return end
    end
    if o.buyer then send(o,"g") end
    local line="Items confirmed. Check payment separately."
    if o.paid then
        line=(o.buyer and "Paid " or "Received ")..S.Gold(o.paid).."."
        if o.paid~=o.fee then line=line.." Quoted "..S.Gold(o.fee).."." end
    end
    close(o,line,"trade complete")
end
S.On("TRADE_SHOW",function()
    watch=nil
    if active and not active.bridge and active.accepted then
        if S.Key(S.Unit("NPC"))~=active.key then
            S.Note("Check the trade partner. Expected "..display(active.name)..".")
            return
        end
        watch={order=active,wallet=S.Num(read(GetMoney)),at=S.Now()}
        inspect()
    end
end)
for _,event in ipairs({"TRADE_PLAYER_ITEM_CHANGED","TRADE_TARGET_ITEM_CHANGED","TRADE_ACCEPT_UPDATE","TRADE_MONEY_CHANGED","PLAYER_TRADE_MONEY"}) do
    S.On(event,inspect)
end
S.On("TRADE_REQUEST_CANCEL",function() watch=nil draw() end)
S.On("UI_INFO_MESSAGE",function(code,msg)
    if not watch then return end
    local line=S.Plain(msg) or S.Plain(code)
    if type(line)~="string" or line=="" then return end
    if line==ERR_TRADE_CANCELLED then watch=nil draw()
    elseif line==ERR_TRADE_COMPLETE then watch.complete=S.Now() prove() end
end)
S.On("TRADE_CLOSED",function()
    if watch and not watch.closed then watch.closed=S.Now() prove() end
end)
S.On("PLAYER_MONEY",prove)
S.On("READY",function()
    M=X.Sub(X.prefs,"meals")
    M.enabled=M.enabled~=false
    M.track=M.track==true
    M.anywhere=M.anywhere==true
    M.fee=int(M.fee,0,99999999) or 5000
    M.advert=int(M.advert,0,S.Time()+900) or 0
    for _,id in ipairs({"total","reviews","stars"}) do M[id]=int(M[id],0,99999999) or 0 end
    if M.stars<M.reviews or M.stars>M.reviews*5 then M.reviews,M.stars=0,0 end
    X.Sub(M,"recent")
    local alts=X.Sub(S.account,"mealAlts")
    if S.Name()~="" then alts[S.Key(S.Name())]=true end
end)
local function stockChanged()
    if working and not active then
        nextBeacon=min(nextBeacon,max(S.Now()+1,lastBeacon+15))
        if paused=="Restock your kitchen" then paused=nil end
    end
    X.Draw("pantry","conjure","foodstock","eats","delivery")
end
S.On("BAG_UPDATE_DELAYED",stockChanged)
S.On("SPELLS_CHANGED",stockChanged)
S.On("GET_ITEM_INFO_RECEIVED",function(id,success)
    if byID[S.Plain(id)] and S.Plain(success)~=false then draw() end
end)
S.On("PLAYER_LEVEL_UP",draw)
S.On("ZONE_CHANGED_NEW_AREA",function()
    if working and not active then nextBeacon=S.Now()+1 end
    draw()
end)
local function kitchenTick(now)
    local why=pauseReason()
    if why and paused~=why then
        paused=why
        if listing then beacon(false) end
        for _,o in pairs(incoming) do dismiss(o,"b") end
        draw()
    elseif not why and paused and paused~="Restock your kitchen" then
        paused=nil
        nextBeacon=now
        draw()
    end
    if not paused and now>=nextBeacon then
        local prior=listing
        beacon(true)
        if not listing or not prior or listing.map~=prior.map then draw() end
    end
    for _,o in pairs(incoming) do
        if o.due<=now then
            dismiss(o,"n")
            if not S.Busy() then misses=misses+1 end
        elseif not quoteValid(o) or blocked(o.name) then dismiss(o,"d") end
    end
    if misses>=2 then stop() S.Note("Kitchen closed after missed orders.") end
    if next(incoming) then X.Draw("pantry","eats") end
end
S.On("SECOND",function()
    if not M or not M.enabled then
        if waiting then stopQuery() end
        return
    end
    local now=S.Now()
    if preloaded and not S.MealQueryValid(preloaded) then
        if S.MealQueryID==preloaded then S.MealQueryID=nil end
        preloaded=nil
    end
    checkConnection(now)
    if active and active.bridge then
        if now>=active.pollAt then Bridge.sync(active) end
    elseif active then
        if watch and watch.closed then prove() end
        if watch and (now-watch.at>300 or watch.closed and now-watch.closed>4) then watch=nil end
        if active and active.received and not watch then receipt(active) end
    end
    if active and not active.bridge then
        if now>=active.due then
            if not active.accepted then
                put(silent,active.key,now,5)
                send(active,"x","t")
                close(active,"No answer from "..display(active.name)..".")
            else cancel(active,"t") end
        elseif active.accepted then target(active) end
        X.Draw("delivery")
    end
    if working and not active then kitchenTick(now) end
    if feedback and feedback.reviewUntil<=now then feedback=nil draw() end
    if checkingUntil and now>=checkingUntil then checkingUntil=nil X.Draw("eats") end
    if expireAt and now>=expireAt then expireAt=nil X.Draw("eats","menu","cart","foodranks") end
    for k,v in pairs(sellers) do if now-v.at>=150 then sellers[k]=nil draw() end end
end)

-- Keep only an identity and quote for tickets that the other addon owns.
-- Never re-create a ticket from an unrelated latest order or advance it
-- through our own timers, trade events, invites or position transmitter.
local outcomes={declined="Mage declined",busy="Mage busy",stock="Out of stock",noanswer="No answer",
    cancelled="Cancelled locally",mcancel="Mage cancelled",off="Service closed",gone="Mage unavailable",
    reach="Mage cannot reach you",handover="Order handed over",timeout="Order expired",
    delivered="Delivery reported. Check the trade and payment."}
local errors={off="Service closed",combat="Leave combat first",mage="Choose a current mage",
    rows="Check the ranks and stacks",live="Finish your other order first",wait="Please wait before ordering again",
    limit="Order limit reached",zone="Your zone is unavailable",fee="The service fee changed",send="Order could not be sent"}
local function ownerTicket(o)
    local w=S.Plain(S.Legacy())
    local e=w and S.Plain(w.Eats)
    if type(e)~="table" or e~=o.provider or not o.id or not o.at then return end
    local t=read(e.Order,o.id)
    if type(t)~="table" or S.Plain(t.id)~=o.id or S.Plain(t.role)~="buyer"
        or S.Plain(t.mage)~=o.ownerKey or S.Key(t.mageName)~=o.key or S.Num(t.fee)~=o.fee
        or S.Num(t.map)~=o.map or S.Num(t.at)~=o.at or type(S.Plain(t.rows))~="table"
        or #t.rows~=#o.rows then return end
    for i,r in ipairs(o.rows) do
        local line=S.Plain(t.rows[i])
        if type(line)~="table" or S.Plain(line.item)~=r.id or S.Num(line.stacks)~=r.n then return end
    end
    return S.Plain(t.state),e
end
function Bridge.sync(o)
    if active~=o then return end
    o.pollAt=S.Now()+2
    local state,e=read(ownerTicket,o)
    if outcomes[state] then
        if state=="delivered" then
            shop=nil
            if type(e.Rate)=="function" and read(e.Seen,o.id) and not read(e.Rated,o.id) then
                o.reviewUntil=S.Now()+600
                feedback=o
            end
        end
        close(o,outcomes[state])
        return
    end
    local unknown=state~="waiting" and state~="accepted"
    local accepted=state=="accepted"
    local track=accepted and read(e.TrackOf,o.id)
    local peer=type(track)=="table" and S.Plain(track.peer)
    local age=type(peer)=="table" and S.Num(peer.age)
    local stage=age and age>=0 and age<=120 and S.Plain(peer.stage)
    if not stages[stage] then stage="a" end
    if o.unknown~=unknown or o.accepted~=accepted or o.stage~=stage then
        o.unknown,o.accepted,o.stage=unknown,accepted,stage
        draw()
    end
end
local function bridgeAction(o,received)
    if active~=o or S.Busy() or S.Current()~="delivery" then return end
    local state,e=read(ownerTicket,o)
    if state~="accepted" and (received or state~="waiting") then Bridge.sync(o) return end
    local fn=e.CancelOrder
    if received then fn=e.GotIt end
    if read(fn,o.id)~=true then S.Note("Action unconfirmed. Check the current ticket.") end
    Bridge.sync(o)
end
local function ticketHeader(ui,o)
    ui:Banner(display(o.name),S.Gold(o.fee).."  /  "..location(o.map),"kitchen")
    if not o.unknown then
        ui:MealSteps(o.accepted and (({r=3,n=4,h=4})[o.stage] or 2) or 1)
    end
    ui:Title(explain(o.rows))
end
function Bridge.delivery(ui,o)
    ticketHeader(ui,o)
    if o.unknown then
        ui:Text("Order unverified. Check Wuber Eats before trying again.")
        ui:Action("Stop local tracking",function()
            S.Confirm("This will not cancel any order. Have you checked the original ticket?",function()
                if active~=o then return end
                Bridge.sync(o)
                if active==o and o.unknown then close(o,"Local tracking stopped.") end
            end)
        end)
        return
    end
    local label=({a="Accepted",r="On the way",n="Nearby",h="Close by"})[o.stage]
    ui:Text((o.accepted and label or "Waiting for a reply").."  /  "..location(o.map))
    if o.accepted then
        ui:Text("Check the mage, ranks, stacks and amount in the trade window.")
        if type(o.provider.GotIt)=="function" then
            ui:Action("Confirm I received the order",function()
                S.Confirm("Confirm receipt from "..display(o.name).."?",function() bridgeAction(o,true) end)
            end)
        end
    end
    ui:Action("Cancel delivery",function()
        S.Confirm("Cancel the order from "..display(o.name).."?",function() bridgeAction(o,false) end)
    end,"danger")
end
local function orderOwner()
    local e,w=read(provider)
    if w and not S.OwnerCanSend(w) then return nil,"Messages unavailable." end
    if not e or type(e.PlaceOrder)~="function" or type(e.Order)~="function"
        or type(e.MyOrder)~="function" or type(e.CancelOrder)~="function" then return nil,"Order controls unavailable." end
    local t=read(e.MyOrder)
    if type(t)=="table" and (S.Plain(t.state)=="waiting" or S.Plain(t.state)=="accepted") then
        return nil,"Finish your other order first."
    end
    return e
end
function Bridge.place(o,providerAtReview)
    local e,why=orderOwner()
    if not e or e~=providerAtReview then S.Note(why or "Order controls changed.") return end
    local rows={}
    for i,r in ipairs(o.rows) do rows[i]={item=r.id,stacks=r.n} end
    -- The owner fires EATS/order synchronously before returning its ID.
    -- Lock the cart first. A thrown call may already have sent a request.
    o.bridge,o.provider,o.unknown,o.pollAt=true,e,true,S.Now()+2
    active=o
    local ok,id,reason=pcall(e.PlaceOrder,o.ownerKey,rows,o.fee)
    id,reason=S.Plain(id),S.Plain(reason)
    if ok and not id and errors[reason] then
        active=nil
        S.Note(errors[reason])
        draw()
        return
    end
    if ok and type(id)=="string" and #id==6 and id:match("^%w+$") then
        local ticket=read(e.Order,id)
        o.id=id
        o.at=type(ticket)=="table" and S.Num(ticket.at) or nil
    end
    Bridge.sync(o)
    S.Go("delivery")
end

-- A cart belongs to one mage. Selecting a different offer cannot silently
-- transfer an order or keep a rank the new mage does not sell.
local function selectMenu(mage)
    local c={mage=mage}
    for _,k in ipairs(kinds) do
        local ids=ranks(mage,k)
        c[k]={id=ids[1],n=0}
    end
    shop=c
    return c
end
local function stockFits(mage,k,line)
    if not line.id then return false end
    for _,id in ipairs(ranks(mage,k)) do
        if line.id==id then return capacity(mage,k,id)>=line.n end
    end
    return false
end
local function latest(c)
    local v=c.mage
    if not v then return end
    local current=offers()[v.key]
    if not live(current) then return nil,"This kitchen is offline. Choose another mage." end
    if current.ownerKey~=v.ownerKey or current.old~=v.old or current.name~=v.name or current.claim~=v.claim or current.map~=v.map
        or current.fee~=v.fee or current.mode~=v.mode or current.bridge~=v.bridge then
        return nil,"The offer changed. Review the current menu."
    end
    if current.bridge then rankChoices(current) end
    return current
end
local function review(c)
    local mage,reason=latest(c)
    if not mage then return nil,reason or "Choose a mage to get a price." end
    local e
    if mage.bridge then
        e,reason=orderOwner()
        if not e then return nil,reason end
    end
    local map=myMap()
    if not map then return nil,"Your zone is unavailable." end
    if not level() then return nil,"Waiting for your character level." end
    if mage.mode=="L" and mage.map~=map then return nil,"Local only. Meet in "..location(mage.map,mage.zone).." first." end
    if count(c)<1 or count(c)>MAX_STACKS then return nil,"Choose one to six stacks." end
    local rows={}
    for _,k in ipairs(kinds) do
        local line=c[k]
        if line.n>0 then
            if not stockFits(mage,k,line) then return nil,"Change the "..menu[k].kind:lower().." rank or quantity." end
            rows[#rows+1]=line.id.."x"..line.n
        end
    end
    local wallet=S.Num(read(GetMoney))
    if wallet and wallet<mage.fee then return nil,"You need "..S.Gold(mage.fee-wallet).." more." end
    return {map=map,items=table.concat(rows,","),mage=mage,track=M.track,level=level(),provider=e}
end
-- Revalidate the same ticket at submission, including each delayed retry.
-- Terminal receipts and cancellations have their own lifecycle.
function S.MealAllowed(packet)
    local o,verb=packet.order,packet.verb
    if not M.enabled or o.bridge or active~=o and not packet.initial or blocked(o.name)
        or o.id~=packet.id or o.name~=packet.name or o.old~=packet.old or S.Now()>=o.due then return false end
    local locked=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if locked and read(locked)~=false then return false end
    if verb=="o" or verb=="a" then
        if o.pending~=packet or o.accepted or S.Busy() then return false end
        if verb=="a" then
            return working and not paused and not pauseReason() and mode()==o.mode and M.fee==o.fee
                and myMap()==o.origin and prepared(o)
        end
        if not o.buyer or working or not shop then return false end
        local check=review(shop)
        return check and check.mage.key==o.key and check.mage.name==o.name and check.mage.old==o.old
            and check.mage.fee==o.fee and check.mage.map==o.origin and check.mage.mode==o.mode
            and check.items==o.items and check.level==o.level and check.map==o.map and check.track==o.track
            and (read(IsResting) and "1" or "0")==o.rest
    end
    return o.accepted and not o.pending and o.stage==packet.stage and
        (not packet.position or M.track and consent==packet.consent)
end
function S.MealProcessed(packet,submitted)
    local o=packet.order
    if o.pending~=packet then return end
    o.pending=nil
    if active~=o then return end
    if not submitted then
        close(o,o.buyer and "Order not sent. Review the current menu." or "Acceptance not sent. Check your kitchen.")
    elseif not o.buyer then start(o)
    else draw() end
end
local function place(c,quote)
    local locked=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if active or not M.enabled or working or S.Busy() or c~=shop or S.Current()~="cart" or locked and read(locked)~=false then
        S.Note("Check your order and leave combat first.") return
    end
    local checked,why=review(c)
    if not checked or checked.map~=quote.map or checked.items~=quote.items or checked.level~=quote.level
        or checked.track~=quote.track or checked.provider~=quote.provider then
        S.Note(why or "Order details changed. Review your cart.")
        draw()
        return
    end
    local now=S.Now()
    while requestLog[1] and now-requestLog[1]>=600 do table.remove(requestLog,1) end
    local nextOrder=max(nextBuy,#requestLog>=4 and requestLog[1]+600 or 0)
    if now<nextOrder then S.Note("Next order in "..X.TTL(nextOrder-now)) return end
    local mage,items=checked.mage,checked.items
    local id=("%06x"):format((floor(now*1000)+S.Time())%16777216)
    local o={id=id,name=mage.name,key=mage.key,old=mage.old,buyer=true,fee=mage.fee,map=checked.map,origin=mage.map,
        mode=mage.mode,locked=mage.mode~=nil,level=checked.level,rows=decode(items),due=now+45}
    if not o.rows then return end
    if mage.bridge then
        o.id,o.ownerKey=nil,mage.ownerKey
        Bridge.place(o,quote.provider)
        return
    end
    local message={tostring(o.map),items,tostring(o.level),read(IsResting) and "1" or "0"}
    o.items,o.track,o.rest=items,checked.track,message[4]
    if not o.old then message[5]=tostring(o.fee) end
    if o.locked then message[6],message[7]=o.mode,tostring(o.origin) end
    if not send(o,"o",unpack(message)) then S.Note("Order could not be sent.") return end
    requestLog[#requestLog+1],active=now,o
    S.Go("delivery")
end
local function products(ui,c,mage,page)
    for _,k in ipairs(kinds) do
        local line=c[k]
        local ids=ranks(mage,k)
        if line.id and line.n==0 and not stockFits(mage,k,line) then line.id=nil end
        if not line.id then line.id=ids[1] end
        if line.id and (page~="cart" or line.n>0) then
            local row=byID[line.id]
            local info=row and "R"..row.rank.."  /  Lv "..required(line.id).."  /  " or ""
            local fits=stockFits(mage,k,line)
            info=info..(fits and available(mage,k,line.id) or "Change order")
            local function change(delta)
                if shop~=c or active or working then return end
                if delta>0 and count(c)>=MAX_STACKS then S.Note("A trade holds up to six stacks.") return end
                if delta>0 and (not fits or line.n>=capacity(mage,k,line.id)) then S.Note("Choose another rank or mage.") return end
                line.n=max(0,line.n+delta)
                draw()
            end
            local function choose()
                rankKind,rankPage=k,page
                S.Go("foodranks")
            end
            ui:Product(image(k),item(line.id),info,line.n,function() change(-1) end,function() change(1) end,
                (#ids>1 or not fits) and choose or nil)
        end
    end
end
S.Page("foodranks",function(ui)
    local c,k=shop,rankKind
    if not c or not k or active or working then ui:Action("Back to DoughDash",go("eats")) return end
    local v,why=latest(c)
    if why then ui:Text(why) ui:Action("Choose a mage",go("eats")) return end
    local ids=ranks(v,k)
    ui:Title(menu[k].kind.." ranks")
    ui:Text("Each stack contains "..STACK.." items. Only usable ranks are listed.")
    if #ids==0 then ui:Text("No compatible ranks. Remove this line or choose another mage.") end
    for _,id in ipairs(ids) do
        local row=byID[id]
        local desc=row and "Rank "..row.rank.."  /  Level "..required(id).."  /  "..available(v,k,id) or "Check rank before trading"
        ui:Row(item(id),desc,function()
            if shop~=c or active or working then return end
            c[k].id=id
            S.Back()
        end,c[k].id==id and "Selected" or "Choose",image(k))
    end
    ui:Action(rankPage=="cart" and "Back to cart" or "Back to menu",S.Back)
end)
local function routeLabel(v)
    return location(v.map,v.zone).."  /  "..route(v.mode)
end
local function browse(ui,cart)
    if active then ui:Action("Track order",go("delivery"),"primary") return end
    if working then ui:Action("Manage kitchen",go("pantry")) return end
    local c=shop
    if not c then
        ui:Title("Your cart is empty")
        ui:Text("Choose a mage to see their menu and prices.")
        ui:Action("Choose a mage",go("eats"),"primary")
        return
    end
    local v,why=latest(c)
    local m=c.mage
    local map,zone=myMap()
    if cart then
        ui:Title("Your cart  /  "..count(c).." of 6 stacks")
        ui:Text(display(m.name).."  /  "..routeLabel(m))
    else
        local rank=m.old and "Rank "..m.rank or titles[m.rank+1]
        ui:Banner(display(m.name),location(m.map,m.zone).."  /  "..rank,"kitchen")
        ui:Text(route(m.mode).."  /  "..S.Gold(m.fee).." per order")
    end
    if why then
        ui:Text(why)
        ui:Action("Choose a mage",go("eats"))
        return
    end
    if v.old and not cart then
        local function amountLabel(n) return n=="r" and "on request" or n end
        ui:Text("In stock  /  Water "..amountLabel(v.w).."  /  Food "..amountLabel(v.f))
    end
    products(ui,c,v,cart and "cart" or "menu")
    if cart and count(c)==0 then
        ui:Text("Your cart is empty. Add stacks from this mage's menu.")
        ui:Action("Back to menu",go("menu"),"primary")
        return
    elseif not c.w.id and not c.f.id then
        ui:Text(level() and "No usable ranks offered for your level." or "Waiting for your level.")
    else
        ui:Text("20 per stack. One fee for up to 6 stacks.")
    end
    if not cart then
        if count(c)>0 then ui:Action("View cart  /  "..stacks(count(c)),go("cart"),"primary") end
        ui:Action("Other mages",go("eats"))
    else
        local quote,reason=review(c)
        ui:Title("Service fee  /  "..S.Gold(v.fee))
        if v.bridge then
            ui:Text("Deliver to "..location(map,zone)..". Wuber sends zone, level and rest status. After acceptance it shares position and may join or leave a group.")
        else
            ui:Text("Deliver to "..location(map,zone)..". "..(M.track and "Share location after acceptance." or "Live location off. Arrange a meeting point."))
        end
        if not v.mode then ui:Text("Confirm the fee and route with the mage before trading.") end
        if quote then
            local label=(v.mode or v.bridge) and "Order for " or "Request at "
            ui:Action(label..S.Gold(v.fee),function()
                local items=decode(quote.items)
                if not items then S.Note("Check item ranks and quantities.") return end
                local summary=explain(items)..". Order "..stacks(count(c)).." from "..display(v.name).." to "..location(quote.map,zone).." for "..S.Gold(v.fee).."?"
                if v.bridge then
                    local compact={}
                    for i,r in ipairs(items) do
                        local row=byID[r.id]
                        compact[i]=r.n.."x "..(row and menu[row.kind].kind.." R"..row.rank or item(r.id))
                    end
                    summary=display(v.name).." / "..table.concat(compact,", ").." / "..S.Gold(v.fee)..". Wuber shares zone, level, rest and, if accepted, position. May join or leave a group. Order?"
                end
                S.Confirm(summary,function() place(c,quote) end)
            end,"primary")
        else ui:Text(reason) end
        ui:Pair("Menu",go("menu"),"Other mages",go("eats"))
    end
    if cart and count(c)>0 then
        ui:Action("Empty cart",function()
            S.Confirm("Remove all stacks?",function() if not active and shop==c then selectMenu(c.mage) S.Go("menu") end end)
        end,"danger")
    end
end
S.Page("menu",function(ui) browse(ui,false) end)
S.Page("cart",function(ui) browse(ui,true) end)
local function share(ui)
    ui:Toggle("Share position after acceptance",M.track,function(v)
        if not v then consent=consent+1 end
        M.track=v
        draw()
    end)
end
local function orders(ui)
    for _,o in ipairs(X.Batch(incoming,function(a,b) return a.due<b.due end)) do
        local title=display(o.name)..(o.level and "  /  Lv "..o.level or "")
        ui:Row(title,location(o.map).."  /  "..S.Gold(o.fee),nil,X.TTL(o.due-S.Now()),S.Icon("ticket"))
        ui:Text(explain(o.rows))
        if not o.locked then ui:Text("Older client. Confirm the price and route before trading.") end
        ui:Pair("Accept",function() accept(o) end,"Decline",function()
            if incoming[o.key]==o then misses=0 dismiss(o,"d") end
        end,"primary")
    end
end
local function saveFee(v)
    if working or active then S.Note("Close your kitchen to change prices.") return end
    local text=S.Clean(v,16):gsub(",",".")
    local whole,cents=text:match("^(%d+)%.(%d%d?)$")
    if not whole then whole=text:match("^(%d+)$") end
    local silver=int(whole,0,999999)
    if not silver then S.Note("Enter 0 to 999999.99 silver.") return end
    M.fee=silver*100+tonumber(((cents or "").."00"):sub(1,2))
    S.Refresh()
end
local function ad()
    if S.Time()<M.advert then S.Note("Next advert in "..X.TTL(M.advert-S.Time())) return end
    if not working or active or not listing or paused or pauseReason() or listing.map~=myMap() then
        S.Note("Wait for your current kitchen listing before advertising.")
        return
    end
    local w,wr=inventory("w")
    local f,fr=inventory("f")
    local stock={}
    if wr>0 or w=="r" then stock[#stock+1]="water" end
    if fr>0 or f=="r" then stock[#stock+1]="food" end
    if #stock==0 then S.Note("Restock your kitchen first.") return end
    local map,zone=myMap()
    local line="DoughDash in "..location(map,zone)..". Conjured "..table.concat(stock," and ")..". Up to six stacks for "..S.Gold(M.fee)..". "..route(mode())..". Whisper for availability."
    if S.SendChat(line,"SAY") then M.advert=S.Time()+900 else S.Note("Could not send the advert.") end
end
local function kitchenState()
    if active then return "Order in progress" end
    if not working then return "Closed" end
    if paused then return paused end
    if not listing or S.Now()-listing.at>=150 then return "Waiting for network" end
    return "Taking orders"
end
S.Page("pantry",function(ui)
    if X.Class()~="MAGE" then ui:Text("Only mages can open a kitchen.") ui:Action("Inventory",go("foodstock")) return end
    local map,zone=myMap()
    ui:Banner("My kitchen",location(map,zone).."  /  "..kitchenState(),"kitchen")
    if active then ui:Action("Track order",go("delivery"),"primary") end
    orders(ui)
    if not active then
        if working then
            ui:Text(S.Gold(M.fee).." per order  /  "..route(mode()))
            ui:Action("Close kitchen",function() service(false) end,"danger")
        else
            ui:Input("Service fee in silver",("%.2f"):format(M.fee/100),saveFee,10)
            ui:Toggle("Travel anywhere at no extra cost",M.anywhere,function(v)
                if not working and not active then M.anywhere=v S.Refresh() end
            end)
            ui:Text("Up to six stacks for "..S.Gold(M.fee)..". "..(M.anywhere and "Travel included to any zone." or "Orders in your current zone only."))
            if M.fee==0 then ui:Text("Zero-price offers are visible on iPeel only.") end
            if M.enabled then
                local fee,travel=M.fee,mode()
                ui:Action("Open kitchen  /  "..S.Gold(fee),function()
                    S.Confirm("List your kitchen in "..location(map,zone).." for "..S.Gold(fee).." per order? "..route(travel)..".",function()
                        if M.fee~=fee or mode()~=travel or myMap()~=map then
                            S.Note("Listing changed. Check the price, travel and location.")
                            return
                        end
                        service(true)
                    end)
                end,"primary")
            else ui:Action("Review delivery settings",go("eats")) end
        end
    end
    ui:Pair("Inventory",go("foodstock"),"Sales",go("foodhistory"))
    share(ui)
    if working and not active then
        ui:Action("Advertise once in Say",ad)
        ui:Text("One delivery at a time. Your kitchen pauses while away and closes after two missed orders.")
    end
    ui:Title(titles[title()+1])
    local rating=M.reviews>0 and ("  /  %.1f from %d ratings"):format(M.stars/M.reviews,M.reviews) or ""
    ui:Text(M.total.." credited deliveries"..rating)
end)
S.Page("foodstock",function(ui)
    local mage=X.Class()=="MAGE"
    ui:Title("Inventory")
    if mage then ui:Text("Choose a learned recipe to conjure one batch.") end
    for _,k in ipairs(kinds) do
        local list=menu[k]
        local qty,highest,_,_,_,uncertain=inventory(k)
        local total=uncertain and "Count unavailable" or qty=="r" and "Manual" or qty.." in bags"
        ui:Title(list.kind.."  /  "..total)
        if mage and highest==0 then
            ui:Toggle("Offer "..list.kind:lower().." manually",list.manual==true,function(v)
                list.manual=v
                stockChanged()
                draw()
            end)
            if list.manual then ui:Text("Agree on a usable rank before trading. Stock is unverified.") end
        end
        for i=7,1,-1 do
            local id,spell=list.items[i],list.spells[i]
            local n,can=amount(id),mage and known(spell)
            if can or (n and n>0) then
                local function prepare()
                    kitchen={item=id,spell=spell,rank=i}
                    S.Go("conjure")
                end
                local desc="Rank "..i.."  /  Lv "..required(id)..(can and "  /  Conjure" or "")
                ui:Row(item(id),desc,can and prepare or nil,n and n.." in bags" or "?",image(k))
            end
        end
    end
    if mage then ui:Action("My kitchen",go("pantry")) end
    ui:Action("Back to DoughDash",go("eats"))
end)
S.Page("conjure",function(ui)
    local selected=kitchen
    if not selected or X.Class()~="MAGE" then ui:Action("Choose a recipe",go("foodstock")) return end
    local n=amount(selected.item)
    ui:Title("Conjure supplies")
    ui:Row(item(selected.item),"Rank "..selected.rank,nil,n and n.." in bags" or "?",image(byID[selected.item].kind))
    ui:Secure("Conjure one batch",{type="spell",spell=selected.spell},function()
        return S.Current()=="conjure" and kitchen==selected and known(selected.spell) and not S.Busy(), "Check your spellbook and leave combat."
    end)
    ui:Action("Inventory",go("foodstock"))
    if active then ui:Action("Return to delivery",go("delivery")) end
end)
S.Page("foodhistory",function(ui)
    local records,sales,purchases,sold,spent={},0,0,nil,nil
    for _,r in ipairs(S.History()) do
        local sale=r.kind=="Food delivered"
        if sale or r.kind=="Food received" then
            records[#records+1]=r
            if sale then
                sales=sales+1
                if r.copper then sold=(sold or 0)+r.copper end
            else
                purchases=purchases+1
                if r.copper then spent=(spent or 0)+r.copper end
            end
        end
    end
    ui:Title("Orders and sales")
    ui:Text(purchases.." received  /  "..sales.." delivered")
    if #records==0 then ui:Text("Completed orders will appear here.") return end
    if sold or spent then
        ui:Text("Verified gold  /  "..(spent and "Spent "..S.Gold(spent) or "")..(spent and sold and "  /  " or "")..(sold and "Earned "..S.Gold(sold) or ""))
    end
    for _,r in ipairs(records) do
        local stamp=read(date,"%d %b %H:%M",r.at) or ""
        local action=r.kind=="Food delivered" and "To " or "From "
        ui:Row(action..display(r.name),stamp.."  /  "..r.dest,nil,r.copper and S.Gold(r.copper) or "Unverified",S.Icon("ticket"))
        ui:Text(r.detail)
    end
end)
local function track(ui,o)
    local unit=groupUnit(o.key)
    local p=o.point
    if unit and C_Map then
        local map=read(C_Map.GetBestMapForUnit,unit)
        local pos=map and read(C_Map.GetPlayerMapPosition,map,unit)
        if pos then
            local a,b=read(pos.GetXY,pos)
            if S.Num(a) and S.Num(b) and a>0 and b>0 then p={map=map,x=a*100,y=b*100,at=S.Now()} end
        end
    end
    if not p or S.Now()-p.at>180 then
        ui:Text("No live location. Whisper to agree on a meeting point.")
        return
    end
    local age=S.Now()-p.at
    local desc=("%.1f, %.1f  /  %ds ago"):format(p.x,p.y,age)
    ui:Row(location(p.map),desc,nil,(p.cap or age>45) and "Last seen" or "Live",S.Icon("pin"))
    if not C_Map or age>45 then return end
    local _,map,x,y=S.Location()
    if not x or not y or not map then return end
    local function world(id,u,v)
        local point=read(CreateVector2D,u,v)
        if not point then return end
        local region,vec=read(C_Map.GetWorldPosFromMapPos,id,point)
        if not vec then return end
        local a,b=read(vec.GetXY,vec)
        return region,S.Num(a),S.Num(b)
    end
    local a,n1,w1=world(map,x,y)
    local b,n2,w2=world(p.map,p.x/100,p.y/100)
    if not a or a~=b or not n1 or not n2 or not w1 or not w2 then return end
    local n,e=n2-n1,w1-w2
    local d=math.sqrt(n*n+e*e)
    local dir=(math.abs(n)>d*.38 and (n>0 and "N" or "S") or "")..(math.abs(e)>d*.38 and (e>0 and "E" or "W") or "")
    if d<30 then ui:Text("Close by. Verify the trade partner.") else ui:Text(("%d yd %s  /  %s running estimate"):format(d,dir,X.TTL(d/7))) end
end
local function tradeUnit(o)
    if S.Key(S.Unit("target"))==o.key then return "target" end
    return groupUnit(o.key)
end
local function tradeControls(ui,o)
    if watch and watch.order==o then
        ui:Title(watch.closed and "Checking trade" or "Trade with "..display(o.name))
        for _,r in ipairs(o.rows) do
            ui:Text(item(r.id).."  "..((watch.have and watch.have[r.id]) or 0).." of "..r.n*STACK)
        end
        if not watch.ready then ui:Text("Check the item ranks and quantities before accepting.") end
        if watch.price and (watch.price~=o.fee or watch.other~=0) then
            ui:Text("Check payment. Offered "..S.Gold(watch.price)..", quoted "..S.Gold(o.fee)..".")
        end
        return
    end
    local unit=tradeUnit(o)
    if unit and read(CheckInteractDistance,unit,2) then
        ui:Action("Open manual trade",function()
            if active~=o or S.Busy() or blocked(o.name) or tradeUnit(o)~=unit or not read(CheckInteractDistance,unit,2) then return end
            local ok,result=pcall(InitiateTrade,unit)
            if not ok or S.Plain(result)==false then S.Note("Trade from the portrait menu.") end
        end,"primary")
    elseif not o.buyer and not groupUnit(o.key) and not o.invited then
        ui:Action("Invite buyer to group",function()
            if o~=active or o.invited or S.Busy() or blocked(o.name) or groupUnit(o.key) then return end
            local ok,result=pcall(C_PartyInfo and C_PartyInfo.InviteUnit or InviteUnit,o.name)
            if not ok or S.Plain(result)==false then S.Note("Invite the buyer from the group menu.") return end
            o.invited=true
            draw()
        end)
    end
end
S.Page("delivery",function(ui)
    local o=active
    if o and o.bridge then Bridge.delivery(ui,o) return end
    if not o then
        if next(incoming) then ui:Title("Incoming orders") orders(ui) return end
        if lastOrder then
            ui:Title(display(lastOrder.name))
            ui:Text(lastOrder.summary)
            ui:Text(explain(lastOrder.rows))
        else ui:Text("No active delivery.") end
        if feedback then ui:Action("Rate your order",go("feedback"),"primary") end
        if not working and count(shop)>0 then ui:Action("Review cart",go("cart")) end
        ui:Action("Back to DoughDash",go("eats"))
        return
    end
    if o.buyer then ticketHeader(ui,o)
    else
        ui:Title(display(o.name).."  /  "..S.Gold(o.fee))
        ui:Text(explain(o.rows))
    end
    ui:Text("To "..location(o.map).."  /  "..route(o.mode))
    if o.accepted then
        ui:Text(stages[o.stage].."  /  "..X.TTL(o.due-S.Now()).." remaining")
        tradeControls(ui,o)
        track(ui,o)
        ui:Action("Whisper for a meeting point",function()
            if active==o and not blocked(o.name) then S.SendChat("Where shall we meet for the delivery?","WHISPER",o.name) end
        end)
        if o.buyer then
            if o.scroll==1 or o.scroll==2 then ui:Text(o.scroll==1 and "Mage reports a travel scroll ready." or "Mage can use a travel scroll after landing.") end
            ui:Text("Trade by hand. Verify the name, item ranks and fee first.")
            if not watch then
                ui:Action("Confirm I received the order",function()
                    S.Confirm("Confirm receipt from "..display(o.name).."?",function()
                        if active~=o or watch or S.Busy() then return end
                        if send(o,"g") then close(o,"You confirmed receipt. Payment unverified.","manual")
                        else S.Note("Could not notify the mage. Try again.") end
                    end)
                end)
            end
        else
            if o.resting then ui:Text("Buyer reports a rest area.") end
            local function update(stage)
                if active~=o then return end
                o.stage,o.failedStage=stage,nil
                publishStage(o)
                draw()
            end
            ui:Pair("On my way",function() update("r") end,"Nearby",function() update("n") end)
            ui:Action("Ready to trade",function() update("h") end,"primary")
            ui:Action("Prepare items",go("foodstock"))
            ui:Action("Cannot reach buyer",function() S.Confirm("Release this order?",function() cancel(o,"r") end) end)
        end
        share(ui)
    elseif o.pending then ui:Text(o.buyer and "Sending order..." or "Sending acceptance...")
    else ui:Text("Waiting for an answer  /  "..X.TTL(o.due-S.Now())) end
    ui:Action("Cancel delivery",function() S.Confirm("Cancel this delivery?",function() cancel(o,"c") end) end,"danger")
end)
S.Page("feedback",function(ui)
    local o=feedback
    if not o then ui:Text("No delivery to review.") return end
    ui:Title("Rate "..display(o.name))
    for i=5,1,-1 do
        ui:Action(i.." / 5",function()
            if feedback~=o or S.Now()>=o.reviewUntil or blocked(o.name) then return end
            if o.bridge then
                local state,e=read(ownerTicket,o)
                local current,w=read(provider)
                if state=="delivered" and e==current and S.OwnerCanSend(w) and read(e.Seen,o.id) and not read(e.Rated,o.id)
                    and read(e.Rate,o.id,i,nil)==true then feedback=nil S.Back()
                else S.Note("Rating unavailable. Check the original ticket.") end
                return
            end
            if send(o,"t",tostring(i),"0") then feedback=nil S.Back() else S.Note("Rating could not be sent.") end
        end)
    end
end)
local function stockLabel(v)
    local parts={}
    for _,k in ipairs(kinds) do
        local top=v[k.."Max"]
        if top and top>0 then parts[#parts+1]=menu[k].kind.." R"..top
        elseif v[k]=="r" or tonumber(v[k])>=STACK then parts[#parts+1]=menu[k].kind end
    end
    return #parts==0 and "Check availability" or table.concat(parts," + ")
end
local function openMenu(v)
    if active or working or S.Current()~="eats" then return end
    local selected,why=latest({mage=v})
    if not selected then S.Note(why) draw() return end
    if shop and shop.mage.key==selected.key and latest(shop) then
        S.Go("menu")
        return
    end
    local previous=shop
    local function choose()
        if active or working or shop~=previous or S.Current()~="eats" then return end
        local current,reason=latest({mage=selected})
        if not current then S.Note(reason) draw() return end
        selectMenu(current)
        S.Go("menu")
    end
    if count(previous)>0 then
        S.Confirm("Clear the current cart and start a new order with "..display(selected.name).."?",choose)
    else choose() end
end
local function sellersList(ui,map)
    local matches={}
    for _,v in pairs(offers()) do matches[#matches+1]=v end
    table.sort(matches,function(a,b)
        if (a.map==map)~=(b.map==map) then return a.map==map end
        local remoteA,remoteB=a.mode=="L" and a.map~=map,b.mode=="L" and b.map~=map
        if remoteA~=remoteB then return remoteB end
        if a.fee~=b.fee then return a.fee<b.fee end
        return a.name<b.name
    end)
    if #matches==0 then
        ui:Title(checkingUntil and S.MealQueryID and "Checking for kitchens" or "No mages listed")
        ui:Text("Open kitchens appear here. Choose a mage to see available ranks and build your cart.")
        return
    end
    ui:Title("Open kitchens  /  "..#matches)
    for _,v in ipairs(matches) do
        local details=stockLabel(v).."  /  "..(v.mode=="L" and "Local only" or v.mode=="A" and "Any zone" or "Ask about travel")
        ui:Merchant(display(v.name),location(v.map,v.zone),details,S.Gold(v.fee),function() openMenu(v) end,v.mode=="A")
    end
end
local function settings(ui)
    if M.enabled then share(ui) end
    ui:Toggle("Listen for food orders and listings",M.enabled,function(v)
        if not v and active and active.bridge then S.Note("Finish your order first.") return end
        if not v then stopQuery() end
        if not v and (active or working) then
            local order=active
            S.Confirm("Cancel orders and close the kitchen?",function()
                if active~=order then return end
                if active then cancel(active,"o") end
                stop()
                M.enabled=false
                sellers={}
                draw()
            end)
        else
            M.enabled=v
            if not v then sellers={} end
            draw()
        end
    end)
    ui:Toggle("Shared offers (Taxi + food)",S.WuberEnabled(),S.SetWuberEnabled)
end
S.Page("foodsettings",function(ui)
    ui:Title("DoughDash options")
    settings(ui)
    ui:Text("Position sharing here applies to iPeel deliveries. Wuber handles its own orders and group settings.")
    ui:Pair("Inventory",go("foodstock"),"Order history",go("foodhistory"))
    ui:Action("Back to mages",go("eats"),"primary")
end)
S.Page("eats",function(ui)
    local map,zone=myMap()
    local mage=X.Class()=="MAGE"
    ui:Banner("Mage delivery",location(map,zone).."  /  Level "..(level() or "?"),"kitchen")
    if active then
        local status=active.unknown and "Check order" or active.accepted and stages[active.stage] or "Waiting for a reply"
        if active.bridge and active.stage=="h" then status="Close by" end
        ui:Row(display(active.name),status,go("delivery"),"Track",S.Icon("pin"))
    end
    orders(ui)
    if feedback then ui:Action("Rate "..display(feedback.name),go("feedback")) end
    if not working and not active and M.enabled then
        ui:Pair("Find mages",ask,"Options",go("foodsettings"),"primary")
        if X.Count(silent)>=3 then ui:Text("Several mages did not answer. Check your connection.") end
        sellersList(ui,map)
    elseif mage then ui:Row("My kitchen",kitchenState(),go("pantry"),S.Gold(M.fee),S.Icon("meal")) end
    if working or active or not M.enabled then
        if not M.enabled then ui:Text("DoughDash is off. Enable listings in Options.") end
        ui:Pair("Inventory",go("foodstock"),"Options",go("foodsettings"))
    end
end)
