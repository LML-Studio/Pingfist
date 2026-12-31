local _, P = ...
local S=P.Mobility
local X=S.Extra
local int,read,put=X.Whole,X.Ask,X.Put
local floor,min,max=math.floor,math.min,math.max
local M,active,shop,feedback,watch,kitchen,rankKind,rankPage,lastOrder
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
    X.Draw("eats","pantry","menu","cart","delivery","feedback","conjure","foodranks","foodstock","foodhistory")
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
    if active then return 0,active.accepted and "Track" or "Waiting","delivery" end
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
    return names[id] or "Conjured "..menu[v.kind].kind:lower().." "..v.rank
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
    if id==k then return seller[k]=="r" and MAX_STACKS or 0 end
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
    for r=7,1,-1 do
        local id=menu[kind].items[r]
        if lev and required(id)<=lev and capacity(seller,kind,id)>0 then choices[#choices+1]=id end
    end
    if seller and seller[kind]=="r" and not seller[kind.."Stock"] then choices={kind} end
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
    return bit(seller[k.."Bits"],row.rank) and "1+ ready" or "Ask mage"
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
local function ask()
    if not M.enabled or working or active then return end
    if not X.Team() then S.Note("Your faction is unavailable.") return end
    if S.Now()<nextAsk then S.Note("Next search in "..X.TTL(nextAsk-S.Now())) return end
    if X.Public("E","e1","a",X.Team()) then
        nextAsk=S.Now()+60
        draw()
    else S.Note("Search could not be sent. Check Network.") end
end
local function live(v)
    return v and S.Now()-v.at<150 and not blocked(v.name) and compatible(v.claim)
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
    put(sellers,key,v,50)
    draw()
end

local function send(o,verb,...)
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
    put(dead,o.key..":"..o.id,S.Now(),100)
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
    start(o)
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
    if not o or o.id~=id or o.key~=key or o.old~=old or S.Now()>=o.due then return end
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
    if active and active.accepted then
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
    if not M or not M.enabled then return end
    local now=S.Now()
    if active then
        if watch and watch.closed then prove() end
        if watch and (now-watch.at>300 or watch.closed and now-watch.closed>4) then watch=nil end
        if active and active.received and not watch then receipt(active) end
    end
    if active then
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
    if nextAsk>0 and now>=nextAsk then nextAsk=0 X.Draw("eats") end
    for k,v in pairs(sellers) do if now-v.at>=150 then sellers[k]=nil draw() end end
end)

-- A buyer can plan quantities before anyone lists a kitchen. Keep the requested
-- rank when changing mages, even when that rank must be replaced or removed.
local function selectMenu(mage)
    local c={mage=mage}
    for _,k in ipairs(kinds) do
        local ids=ranks(mage,k)
        local line=shop and shop[k]
        c[k]={id=line and line.n>0 and line.id or ids[1],n=line and line.n or 0}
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
    local current=sellers[v.key]
    if not live(current) then return nil,"This kitchen is offline. Choose another mage." end
    if not live(v) or current.old~=v.old or current.name~=v.name or current.claim~=v.claim or current.map~=v.map
        or current.fee~=v.fee or current.mode~=v.mode then
        return nil,"The offer changed. Review the current menu."
    end
    return current
end
local function review(c)
    local mage,reason=latest(c)
    if not mage then return nil,reason or "Choose a mage to get a price." end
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
    return {map=map,items=table.concat(rows,","),mage=mage,track=M.track,level=level()}
end
local function place(c,quote)
    if active or not M.enabled or working or S.Busy() or c~=shop then S.Note("Check your order and leave combat first.") return end
    local checked,why=review(c)
    if not checked or checked.map~=quote.map or checked.items~=quote.items or checked.level~=quote.level or checked.track~=quote.track then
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
    local message={tostring(o.map),items,tostring(o.level),read(IsResting) and "1" or "0"}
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
        if line.id then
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
        else
            ui:Row(menu[k].kind,level() and "No usable ranks offered" or "Waiting for your level",nil,nil,image(k))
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
    local c=shop or selectMenu(nil)
    local v,why=latest(c)
    local m=c.mage
    local map,zone=myMap()
    if cart then
        ui:Title("Your cart  /  "..count(c).." of 6 stacks")
        if m then ui:Text(display(m.name).."  /  "..routeLabel(m)) end
    elseif m then
        ui:Banner(display(m.name),location(m.map,m.zone).."  /  "..titles[m.rank+1],"kitchen")
        ui:Text(route(m.mode).."  /  "..S.Gold(m.fee).." per order")
    else ui:Title("Plan your order") end
    if why then
        ui:Text(why)
        ui:Pair("Choose mage",go("eats"),"Keep items",function() selectMenu(nil) S.Refresh() end)
        return
    end
    products(ui,c,v,cart and "cart" or "menu")
    ui:Text("20 items per stack. One service fee covers up to six stacks.")
    if not v then
        ui:Action("Choose a mage",go("eats"),"primary")
    elseif not cart then
        ui:Action("View cart  /  "..stacks(count(c)),go("cart"),"primary")
        ui:Action("Other mages",go("eats"))
    else
        local quote,reason=review(c)
        ui:Title("Service fee  /  "..S.Gold(v.fee))
        ui:Text("Deliver to "..location(map,zone)..". "..(M.track and "Share location after acceptance." or "Live location off. Arrange a meeting point."))
        if not v.mode then ui:Text("Older client. Confirm the fee and route in a whisper before trading.") end
        if quote then
            local label=v.mode and "Order for " or "Request at "
            ui:Action(label..S.Gold(v.fee),function()
                local items=decode(quote.items)
                if not items then S.Note("Check item ranks and quantities.") return end
                local summary=explain(items)..". Order "..stacks(count(c)).." from "..display(v.name).." to "..location(quote.map,zone).." for "..S.Gold(v.fee).."?"
                S.Confirm(summary,function() place(c,quote) end)
            end,"primary")
        else ui:Text(reason) end
        ui:Pair("Menu",go("menu"),"Other mages",go("eats"))
    end
    if cart and count(c)>0 then
        ui:Action("Empty cart",function()
            S.Confirm("Remove all stacks?",function() if not active and shop==c then shop=nil S.Refresh() end end)
        end,"danger")
    end
end
S.Page("menu",function(ui) browse(ui,false) end)
S.Page("cart",function(ui) browse(ui,true) end)
local function share(ui)
    ui:Toggle("Share position after acceptance",M.track,function(v)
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
    ui:Title(display(o.name).."  /  "..S.Gold(o.fee))
    ui:Text(explain(o.rows))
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
            if send(o,"t",tostring(i),"0") then feedback=nil S.Back() else S.Note("Rating could not be sent.") end
        end)
    end
end)
local function stockLabel(v)
    local parts={}
    for _,k in ipairs(kinds) do
        local top=v[k.."Max"]
        if top and top>0 then parts[#parts+1]=menu[k].kind.." R"..top
        elseif v[k]=="r" or not top and v[k]~="0" then parts[#parts+1]=menu[k].kind end
    end
    return #parts==0 and "Check availability" or table.concat(parts," + ")
end
local function sellersList(ui,map)
    local matches={}
    for _,v in pairs(sellers) do
        if live(v) then matches[#matches+1]=v end
    end
    table.sort(matches,function(a,b)
        local remoteA,remoteB=a.mode=="L" and a.map~=map,b.mode=="L" and b.map~=map
        if remoteA~=remoteB then return remoteB end
        if a.fee~=b.fee then return a.fee<b.fee end
        return a.name<b.name
    end)
    if #matches==0 then
        ui:Title("Plan a delivery")
        ui:Text("No kitchens listed yet. Pick your stacks now and choose a mage later.")
        local c=shop
        if not c or c.mage then c=selectMenu(nil) end
        products(ui,c,nil,"eats")
        if count(shop)>0 then ui:Action("View cart  /  "..stacks(count(shop)),go("cart"),"primary") end
    else
        ui:Title("Open kitchens  /  "..#matches)
        for _,v in ipairs(matches) do
            local details=stockLabel(v).."  /  "..(v.mode=="L" and "Local only" or v.mode=="A" and "Any zone" or "Ask about travel")
            ui:Merchant(display(v.name),location(v.map,v.zone),details,S.Gold(v.fee),function()
                if not live(v) or active or working then S.Note("Choose a current listing.") return end
                selectMenu(v)
                S.Go("menu")
            end,v.mode=="A")
        end
    end
end
local function settings(ui)
    if M.enabled then share(ui) end
    ui:Toggle("Listen for food orders and listings",M.enabled,function(v)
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
end
S.Page("eats",function(ui)
    local map,zone=myMap()
    local mage=X.Class()=="MAGE"
    ui:Banner("DoughDash",location(map,zone).."  /  Level "..(level() or "?"),"kitchen")
    if active then
        ui:Row(display(active.name),active.accepted and stages[active.stage] or "Waiting for a reply",go("delivery"),"Track",S.Icon("pin"))
    end
    orders(ui)
    if feedback then ui:Action("Rate "..display(feedback.name),go("feedback")) end
    if not working and not active and M.enabled then
        ui:Pair(nextAsk>S.Now() and "Searching" or "Find mages",ask,mage and "My kitchen" or "Inventory",go(mage and "pantry" or "foodstock"),"primary")
        if X.Count(silent)>=3 then ui:Text("Several mages did not answer. Check your connection.") end
        sellersList(ui,map)
    elseif mage then ui:Row("My kitchen",kitchenState(),go("pantry"),S.Gold(M.fee),S.Icon("meal")) end
    if mage or working or active or not M.enabled then ui:Pair("Inventory",go("foodstock"),"Order history",go("foodhistory")) end
    settings(ui)
end)
