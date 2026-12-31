-- BonkBay. Only prices and recipe choices survive this login. Working lists,
-- rosters, message state and book snapshots stay outside SavedVariables.
local _,P=...
local F,C=P.Phone,P.Craft
local W,L=C.Wire,C.L
local art=P.media.."Craft\\"
local db,book,status={},{},"empty"
local view,filter,query,part="home","all","",1
local chosen,draft,provided,previous,origin,notice
local dirty,inventory,lastDraw,paintList,clock,bagDue,paintStock
local reviewing,reviewedMarket=1
local marketFrom
local maxPrice=999999999
local function safe(v)
    return (not issecretvalue or not issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v))
end
local function amount(n)
    return type(n)=="number" and n>=0 and n<=maxPrice and n%1==0
end
local function key(row) return row.kind..row.id end
local function rates(row)
    local r=db.rates and db.rates[key(row)]
    if type(r)=="table" and amount(r.own) and amount(r.supplied) then return r end
    return {own=0,supplied=0}
end
local function scan()
    local ok,rows,result=pcall(C.Scan)
    if not ok or type(rows)~="table" then rows,result={},"empty" end
    book,status=rows,result
    inventory=true
end
local function stock(check)
    if not inventory and not check then return end
    local all=inventory
    inventory=nil
    for _,row in ipairs(book) do
        if all or row.kind==check.kind and row.id==check.id then
            local ok,v=pcall(C.Stock,row)
            row.stock=nil
            if ok and type(v)=="boolean" then row.stock=v end
        end
    end
end
function C.Listings(check)
    -- A supplied-material decision must not depend on BAG_UPDATE_DELAYED.
    stock(check)
    local out={}
    for _,row in ipairs(book) do
        local r=rates(row)
        if r.on==true then
            local offer={id=row.id,kind=row.kind,own=r.own,name=row.name}
            if db.supply==true and r.quoted==true then
                offer.stock=row.stock
                if row.stock then offer.supplied=r.supplied end
            end
            out[#out+1]=offer
        end
    end
    return out
end
local function visible()
    return F.active and F.app=="craft" and F.mode=="awake" and F.root:IsVisible() and not F.cover:IsShown()
end
function C.Changed(reason)
    dirty=true
    if reason=="market" and view=="market" and W.market then view=marketFrom or "home" end
    if reason=="unavailable" and view=="share" then view="shop" end
    if W.checkExit and not W.active then notice="checkExit"
    elseif reason=="incoming" or reason=="answer" or reason=="unavailable" then notice=reason end
end
local function home()
    view,filter,query,part="home","all","",1
    chosen,draft,previous,origin,provided=nil,nil,nil,nil,false
end
local function go(nextView)
    if nextView=="home" then home() else view=nextView end
    F:Refresh()
end
local function back()
    if view=="home" then F:Open("media")
    elseif view=="market" then
        if W.joining then W.Stop() end
        go(marketFrom or "home")
    elseif view=="order" then go("requests")
    elseif view=="requests" then part=previous or 1 go(origin or "home")
    elseif view=="materials" then go(chosen.peer and "quote" or "edit")
    elseif view=="edit" or view=="share" then draft=nil go("shop")
    elseif view=="quote" then go("find")
    else go("home") end
end
local orderToast
local function seenOrders()
    if notice=="incoming" or notice=="answer" then notice=nil end
    if orderToast and F.toast.ends==orderToast and F.toast:IsShown() and not F.toast.fn then
        local caption=F.toast.caption:GetText()
        if safe(caption) and (caption==L("incoming") or caption==L("answer")) then F.toast:Hide() end
    end
    orderToast=nil
end
local function showOrders()
    origin,previous,part=view,part,1
    go("requests")
end
local function browse(shop)
    filter,query,part="all","",1
    if shop and not W.sharing then scan() end
    go(shop and "shop" or "find")
end
local function tell(id) F:Toast(L(id),nil,true) end
local function result(ok,why)
    if ok then return true end
    tell(why or "failed")
end
local function close()
    W.Share(false)
    F:Refresh()
end
local function stop()
    W.Stop()
    go("home")
end

-- A quiet frame can repaint after a response without reusing a held
-- button for another quote or stealing a draft from a focused field.
local function held()
    if F.dragging or F.current then return true end
    local buttons=F.pool.Button
    for i=1,buttons and buttons.used or 0 do
        local b=buttons[i]
        if b.arm==F.generation and b.gesture==F.gesture then
            if not IsMouseButtonDown or F:Read(IsMouseButtonDown,"LeftButton") then return true end
            b.arm=nil
        end
    end
end
F:Tick(function(_,now)
    if not visible() then return end
    if notice and not F.toast:IsShown() then
        local reason=notice
        notice=nil
        if reason=="checkExit" then
            if W.checkExit and view~="home" then tell(reason) end
        elseif reason=="unavailable" then tell(reason)
        elseif view~="requests" and #W.Orders()>0 then
            tell(reason)
            orderToast=F.toast.ends
        end
    end
    if clock then clock() end
    if bagDue and now>=bagDue then dirty,bagDue=true,nil end
    if not dirty or held() then return end
    if paintList then paintList() dirty=nil
    elseif paintStock then paintStock() dirty=nil
    else F:Refresh() end
end)
F:Init(function()
    if type(P.db.craft)~="table" then P.db.craft={} end
    db=P.db.craft
    if type(db.rates)~="table" then db.rates={} end
    local events=CreateFrame("Frame")
    for _,event in ipairs({"BAG_UPDATE_DELAYED","SKILL_LINES_CHANGED","NEW_RECIPE_LEARNED","PLAYER_LOGOUT"}) do
        pcall(events.RegisterEvent,events,event)
    end
    events:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_LOGOUT" then W.Stop() return end
        if #book==0 and not (view=="materials" and event=="BAG_UPDATE_DELAYED") then return end
        if event=="BAG_UPDATE_DELAYED" then
            inventory=true
            bagDue=GetTime()+.3
        elseif event=="SKILL_LINES_CHANGED" then
            -- A cached recipe cannot prove ownership after a profession change.
            if W.sharing then W.Share(false) end
            book,status={},"empty"
            if view=="edit" or view=="materials" and not chosen.peer or view=="share" then
                view="shop"
                if visible() then F:Refresh() end
            end
            dirty=true
        elseif event=="NEW_RECIPE_LEARNED" then status,dirty="partial",true end
    end)
end)

-- Surface tints come from a violet forge and a warm gold work light.
local light={ink="211835",dim="584568",card="ebe5fa",well="ddd5f1",accent="6229a8",
    metal="873b0b",good="006249",warn="981733",soft="fbecda"}
local dark={ink="fffaff",dim="d4c6e8",card="302442",well="45335e",accent="dfbbff",
    metal="ffcb87",good="85f2cd",warn="ffacb6",soft="423040"}
local gold,onGold,purple="ffbd60","301732","6330ad"
local t
local function text(x,y,w,h,s,n,c,a)
    return F:Text(x,y,w,h,s,n or 16,c or t.ink,a,true)
end
local function center(y,h,s,n,c)
    return text(16,y,344,h,s,n,c,"CENTER")
end
local function image(name,x,y,n)
    return F:Image(x,y,n,n,art..name..".tga")
end
local function action(x,y,w,h,label,fn,style,n)
    local gen=F.generation
    local bg=style=="main" and gold or style=="on" and purple or t.well
    if style=="flat" then bg=false end
    local ink=style=="main" and onGold or style=="on" and "ffffff" or style=="danger" and t.warn or t.ink
    local b=F:Button(x,y,w,h,label,function()
        if visible() and gen==F.generation then fn() end
    end,bg,ink,n or 17,true)
    if style=="flat" then
        -- The row carries its own art. Tint only while held. Clear feedback
        -- before this pooled button can be borrowed by a different app.
        b.phoneDown=function(s) s.shine:SetAlpha(.36) end
        local up=b:GetScript("OnMouseUp")
        b:SetScript("OnMouseUp",function(s,key)
            s.shine:SetAlpha(.12)
            up(s,key)
        end)
    end
    F:Swipe(b,function() end)
    return b
end
local function full(y,label,fn,style)
    return action(12,y,352,52,label,fn,style or "main",18)
end
local function kind(row) return row.kind=="E" and "Enchant" or "Smith" end
local function fee(n) return n==0 and L("tip") or n.." "..L("copper") end
local function source(fromSupply)
    return L(fromSupply and "supply" or "clientMats")
end
local function stockText(row)
    if row.stock==nil then return L("unknown") end
    return L(row.stock and "stock" or "short")
end
local function countOrders()
    local orders=W.Orders()
    local pending=0
    for _,r in ipairs(orders) do if r.incoming and r.state=="pending" then pending=pending+1 end end
    return L("requests").."  "..(pending>0 and ("("..pending..")") or #orders)
end
local function stallClock(b)
    local marketClock=clock
    local before
    clock=function()
        if marketClock then marketClock() end
        local left=W.ShareLeft()
        if left~=before then
            before=left
            P.FitPhone(b.caption,L("close")..("  %d:%02d"):format(math.floor(left/60),left%60),16,true)
        end
    end
    clock()
end
local function marketRoute()
    marketFrom=view
    go("market")
end
local function market()
    image("Stall",124,4,128)
    center(138,48,L("market"),25,t.accent)
    center(188,54,L("public"),17)
    F:Box(12,252,352,128,t.card)
    center(258,32,"iPeelBonkBay",19,t.metal)
    center(290,84,L("channel"),16)
    center(386,90,L("renew"),16,t.dim)
    if W.joining then
        center(496,52,L("joining"),18,t.accent)
    elseif W.market then
        full(496,L("leave"),stop,"danger")
    elseif W.active then
        center(486,70,L("marketBusy"),16,t.warn)
    else
        full(496,L("join"),function()
            local ok,why=W.Join()
            if ok then go(marketFrom or "home")
            elseif why=="joining" then F:Refresh()
            else tell(why=="busy" and "marketBusy" or why) end
        end)
    end
    full(564,L(W.market and "back" or "cancel"),back,"quiet")
end
local function doors()
    F:Image(12,8,352,176,art.."Backdrop.tga","ARTWORK",-1)
    image("Clink",190,8,174)
    text(30,28,163,30,L("clink"),16,"ffce79")
    text(30,58,166,102,L("motto"),26,"fffaf0")
    local function door(y,icon,a,b,fn,card,accent)
        F:Box(12,y,352,114,card)
        image(icon,22,y+15,84)
        text(114,y+8,216,44,L(a),22,accent)
        text(114,y+51,216,55,L(b),16,t.ink)
        text(332,y,26,114,">",26,accent,"CENTER")
        action(12,y,352,114,"",fn,"flat")
    end
    door(200,"Find","find","findSub",function() browse(false) end,t.card,t.accent)
    door(326,"Stall","shop","shopSub",function() browse(true) end,t.soft,t.metal)
    if W.market then
        local statusLabel=text(14,450,168,46,L("market"),16,t.good,"CENTER")
        local before
        clock=function()
            local left=W.MarketLeft()
            if before~=left then
                before=left
                P.FitPhone(statusLabel,L("market")..("  %d:%02d"):format(math.floor(left/60),left%60),16,true)
            end
        end
        clock()
        action(188,450,176,46,L("leave"),marketRoute,"danger",16)
    else
        text(14,446,166,54,L("scope"),15,t.dim,"CENTER")
        action(188,450,176,46,L(W.joining and "joining" or "join"),marketRoute,"main",16)
    end
    full(506,countOrders(),showOrders,"on")
    if W.sharing then stallClock(full(572,L("close"),close,"danger"))
    elseif W.market and #W.Orders()==0 then center(572,52,L("marketLive"),15,t.dim)
    elseif W.active or #W.Orders()>0 then full(572,L("stop"),stop,"danger")
    elseif W.checkExit then center(572,52,L("checkExit"),15,t.warn)
    else center(572,52,L("private"),15,t.dim) end
end
local function fold(s)
    if type(strlower)=="function" then
        local ok,value=pcall(strlower,s)
        if ok and safe(value) and type(value)=="string" then return value end
    end
    return s:lower()
end
local function entry(x,y,w,value,limit,hint,change,submit)
    local gen=F.generation
    local e=F:Input(x,y,w,48,value,limit,submit,"")
    e.fill:SetVertexColor(P.rgb(t.card))
    e:SetTextColor(P.rgb(t.ink))
    e.hint:SetTextColor(P.rgb(t.dim))
    P.FitPhone(e.hint,hint,15,true)
    e:SetScript("OnTextChanged",function(s,user)
        if gen~=F.generation or not user or not visible() then return end
        local v=s:GetText()
        if not safe(v) or type(v)~="string" or v:find("[|%z\1-\31\127]") then
            s:SetText("")
            v=""
        end
        s.hint:SetShown(v=="")
        change(v)
    end)
    e:SetCursorPosition(#value)
    return e
end
local function pages(n,perPage)
    local max=math.max(1,math.ceil(n/perPage))
    part=math.min(max,math.max(1,part))
    return (part-1)*perPage,max
end
local function turn(delta)
    part=part+delta
    if paintList then paintList() else F:Refresh() end
end
local function pageButtons(y)
    local a=action(12,y,104,44,L("prev"),function() turn(-1) end)
    local middle=text(118,y,140,44,"",16,t.dim,"CENTER")
    local b=action(260,y,104,44,L("next"),function() turn(1) end)
    return function(n,max)
        a:SetShown(part>1)
        b:SetShown(part<max)
        P.FitPhone(middle,n>0 and (part.." / "..max.."   ("..n..")") or "",16,true)
    end
end
local function wheel(b)
    b:EnableMouseWheel(true)
    b:SetScript("OnMouseWheel",function(_,d) if visible() then turn(d>0 and -1 or 1) end end)
    F:Swipe(b,function(x,y)
        if math.max(math.abs(x),math.abs(y))>=36 then
            local d=math.abs(y)>math.abs(x) and y or -x
            turn(d>0 and 1 or -1)
        end
    end)
end
local function pick(row,shop)
    chosen,provided=row,false
    if shop then
        local stillKnown=false
        for _,entry in ipairs(book) do if entry==row then stillKnown=true break end end
        if not stillKnown then tell("stale") F:Refresh() return end
        local r=rates(row)
        draft={on=r.on==true,own=tostring(r.own),supplied=tostring(r.supplied)}
        go("edit")
    else go("quote") end
end
local function ask(channel)
    if channel~=W.market or W.joining then tell("stale") F:Refresh() return end
    if result(W.Find()) then part=1 F:Refresh() end
end
local function review()
    local rows=C.Listings()
    if #rows==0 then tell("empty")
    elseif #rows>160 then tell("limit")
    else reviewing,reviewedMarket=1,W.market go("share") end
end

-- The same four row slots are repainted while typing. No ClearFocus, no
-- cursor reset, no traffic from a keystroke and no sorting under a held tap.
local function catalog(shop)
    local live,channel=W.sharing,W.market
    local note
    if shop then
        local option=L(db.supply==true and "sellerMats" or "clientMats")
        if live then
            F:Box(12,4,212,48,t.card)
            text(16,4,204,48,option,16,t.dim,"CENTER")
            F:Box(232,4,132,48,t.card)
            text(236,4,124,48,L("lockedScan"),15,t.dim,"CENTER")
        else
            action(12,4,212,48,option.."  >",function()
                if W.sharing then tell("locked") return end
                db.supply=db.supply~=true
                F:Refresh()
            end,"on",16)
            action(232,4,132,48,L("scan"),function()
                if W.sharing then tell("locked") return end
                scan()
                part=1
                F:Refresh()
            end)
        end
        note=center(54,44,L(status),15,t.dim)
    else
        local scope=channel and "market" or W.joining and "joining" or "join"
        action(12,4,172,48,L(scope).."  >",marketRoute,channel and "on" or "quiet",16)
        local label=L(channel and "askMarket" or "ask")
        local b=action(192,4,172,48,label,function() ask(channel) end,"main")
        local before
        clock=function()
            local left=W.FindLeft()
            if left~=before then
                before=left
                P.FitPhone(b.caption,label..(left>0 and ("  "..left.."s") or ""),16,true)
            end
        end
        clock()
        note=center(56,42,L(W.searching and "quotes" or "once"),15,t.dim)
    end
    local search=entry(12,102,296,query,48,L(shop and "search" or "searchPeer"),function(value)
        query,part=value,1
        paintList()
    end,function() paintList() end)
    action(316,102,48,48,"X",function()
        query,part="",1
        search:SetText("")
        search.hint:Show()
        paintList()
        search:SetFocus()
    end)
    local function tab(tag,x,w)
        action(x,158,w,44,(filter==tag and "> " or "")..L(tag),function()
            filter,part=tag,1
            F:Refresh()
        end,filter==tag and "on" or nil,16)
    end
    tab("all",12,60)
    tab("E",80,140)
    tab("B",228,136)
    local slots={}
    for i=1,4 do
        local y=210+(i-1)*75
        local slot={
            F:Box(12,y,352,69,t.card),
            image("Enchant",18,y+11,46),
            text(70,y+1,280,41,"",17),
            text(70,y+41,156,25,"",15,t.dim),
            text(227,y+41,125,25,"",15,t.metal,"RIGHT"),
        }
        local b=action(12,y,352,69,"",function() pick(slot.row,shop) end,"flat")
        wheel(b)
        slot[6]=b
        slots[i]=slot
    end
    local nap=image("Nap",130,216,116)
    local sleep=center(332,50,L("nap"),19,t.accent)
    local empty=center(386,114,"",17,t.ink)
    local updatePages=pageButtons(510)
    local primary
    if shop then
        if W.sharing then stallClock(action(12,566,192,58,L("close"),close,"danger"))
        else primary=action(12,566,192,58,L("review"),review,"main") end
    else
        action(12,566,192,58,L("shop"),function() browse(true) end)
    end
    local orders=action(212,566,152,58,countOrders(),showOrders,"on")
    paintList=function()
        if channel~=W.market or shop and live~=W.sharing then F:Refresh() return end
        local rows=shop and book or W.Offers()
        local matches={}
        local needle=fold(query):match("^%s*(.-)%s*$")
        for _,r in ipairs(rows) do
            if (filter=="all" or filter==r.kind) and
                (needle=="" or fold(r.name):find(needle,1,true) or r.peer and fold(r.peer):find(needle,1,true)) then
                matches[#matches+1]=r
            end
        end
        local base,max=pages(#matches,4)
        if F.current then F:Blur() end
        if shop then
            stock()
            if primary then
                local n=#C.Listings()
                primary.face:SetVertexColor(P.rgb(n>0 and gold or t.well))
                primary.caption:SetTextColor(P.rgb(n>0 and onGold or t.dim))
                primary:SetEnabled(n>0)
                P.FitPhone(primary.caption,L("review").."  ("..n..")",17,true)
            end
        end
        local noteId=shop and (W.sharing and "active" or status) or W.searching and "quotes" or "once"
        if not shop and W.partial then noteId="cold" end
        if not shop and W.truncated then noteId="truncated" end
        if shop and not W.sharing and filter=="B" and #matches>0 then noteId="apply" end
        P.FitPhone(note,L(noteId),15,true)
        P.FitPhone(orders.caption,countOrders(),16,true)
        for i,slot in ipairs(slots) do
            local row=matches[base+i]
            slot.row=row
            slot[6].arm=nil
            for _,node in ipairs(slot) do node:SetShown(row~=nil) end
            if row then
                local state=shop and rates(row) or row
                local meta=shop and (L(state.on==true and "enabled" or "disabled").." / "..stockText(row)) or row.peer
                local price=fee(state.own)
                if not shop and row.supplied then price=price.." +" end
                slot[2]:SetTexture(art..kind(row)..".tga")
                P.FitPhone(slot[3],row.name,17,true)
                P.FitPhone(slot[4],meta,15,true)
                slot[4]:SetTextColor(P.rgb(shop and state.on==true and t.good or t.dim))
                P.FitPhone(slot[5],price,16,true)
            end
        end
        updatePages(#matches,max)
        nap:SetShown(#matches==0)
        sleep:SetShown(#matches==0)
        empty:SetShown(#matches==0)
        local why=#rows>0 and "noMatch" or shop and "openBook" or W.searching and "waiting" or "start"
        if not shop and channel and #rows==0 then why=W.searching and "marketWait" or "public" end
        if not shop and W.partial and #rows==0 then why="coldHelp" end
        P.FitPhone(empty,L(why),17,true)
    end
    paintList()
end

local function heading(row,subtitle)
    F:Box(12,6,352,118,t.card)
    image(kind(row),20,24,82)
    text(110,12,240,35,subtitle,16,t.accent)
    text(110,46,240,71,row.name,21)
end
local function share()
    local rows=C.Listings()
    local count,channel=#rows,W.market
    image("Stall",14,4,80)
    text(104,6,252,38,L("share").."  ("..count..")",21,t.accent)
    text(104,44,252,40,L(channel and "market" or "scope"),16,t.dim)
    center(86,68,L(channel and "marketShare" or "disclose"),16)
    for i=1,2 do
        local r=rows[(reviewing-1)*2+i]
        if r then
            local y=162+(i-1)*90
            F:Box(12,y,352,84,t.card)
            text(24,y+2,330,36,r.name,16)
            text(24,y+38,324,22,source(false).."  /  "..fee(r.own),15,t.metal)
            if r.supplied then
                text(24,y+60,324,22,source(true).."  /  "..fee(r.supplied),15,t.good)
            end
        end
    end
    if reviewing>1 then
        action(12,346,112,44,L("prev"),function() reviewing=reviewing-1 F:Refresh() end)
    end
    if count>2 then text(128,346,120,44,reviewing.." / "..math.ceil(count/2),16,t.dim,"CENTER") end
    if reviewing*2<count then
        action(252,346,112,44,L("next"),function() reviewing=reviewing+1 F:Refresh() end)
    end
    center(394,44,L(db.supply==true and "stockRule" or "clientRule"),15,t.dim)
    center(438,56,L(channel and "marketLive" or "background"),15,t.dim)
    full(498,L("publish"),function()
        local current=C.Listings()
        if channel~=W.market or W.joining or count~=#current or count==0 or count>160 then tell("stale") go("shop") return end
        for i,r in ipairs(current) do
            if key(r)~=key(rows[i]) or r.own~=rows[i].own or r.supplied~=rows[i].supplied then
                tell("stale")
                go("shop")
                return
            end
        end
        if result(W.Share(true)) then go("shop") tell("open") end
    end)
    full(562,L("cancel"),back,"quiet")
end
local function number(s)
    if type(s)=="string" and #s>=1 and #s<=9 and s:match("^%d+$") then return tonumber(s) end
end
local function save()
    if W.sharing then tell("locked") return end
    local own,supplied=number(draft.own),number(draft.supplied)
    if not own or not supplied then tell("invalid") return end
    local quoted=db.supply==true or rates(chosen).quoted==true
    db.rates[key(chosen)]={on=draft.on,own=own,supplied=supplied,quoted=quoted}
    draft=nil
    go("shop")
end
local matPage
local function edit()
    local row=chosen
    stock()
    heading(row,L(row.kind))
    action(12,136,168,52,L(draft.on and "enabled" or "disabled"),function()
        if W.sharing then tell("locked") return end
        draft.on=not draft.on
        F:Refresh()
    end,draft.on and "on" or "quiet")
    action(188,136,176,52,L("materials").."  >",function() matPage=1 go("materials") end)
    local description=center(194,46,"",16,t.dim)
    local live=W.sharing
    paintStock=function()
        if live~=W.sharing then F:Refresh() return end
        stock()
        local detail=row.kind=="B" and ("  /  "..L("apply")) or ""
        P.FitPhone(description,stockText(row)..detail,16,true)
        description:SetTextColor(P.rgb(row.stock and t.good or t.dim))
    end
    paintStock()
    center(242,52,L("pricing"),17,t.accent)
    local inputs={}
    local function price(field,y,keyName,editable)
        text(16,y,166,54,L(keyName),16)
        if editable and not W.sharing then
            local e=entry(188,y+3,176,draft[field],12,L("copper"),function(v) draft[field]=v end)
            e:SetScript("OnTabPressed",function(s)
                if visible() then
                    local other=s==inputs[1] and inputs[2] or inputs[1]
                    if other then other:SetFocus() other:HighlightText() end
                end
            end)
            e:SetScript("OnEscapePressed",function(s)
                draft[field]=tostring(rates(row)[field])
                s:SetText(draft[field])
                s.hint:Hide()
                s:ClearFocus()
            end)
            inputs[#inputs+1]=e
        else text(188,y+3,172,48,editable and fee(tonumber(draft[field])) or L("disabled"),16,t.dim,"RIGHT") end
    end
    price("own",296,"clientMats",true)
    price("supplied",360,"supply",db.supply==true)
    local hint=W.sharing and "locked" or db.supply==true and "stockRule" or "tap"
    center(428,66,L(hint),15,t.dim)
    if W.sharing then full(502,L("close"),close,"danger")
    else full(502,L("save"),save) end
    full(566,L(W.sharing and "back" or "cancel"),back,"quiet")
end
local function materials()
    stock()
    heading(chosen,L("materials"))
    local localCopy=chosen.peer and C.Required(chosen.id,chosen.kind) or chosen
    local mats=localCopy.mats or {}
    center(132,54,L(localCopy.incomplete and "partial" or "counts"),16,localCopy.incomplete and t.warn or t.accent)
    if #mats==0 then center(230,100,L("noList"),17,t.dim) end
    for i=1,5 do
        local m=mats[i+(matPage-1)*5]
        if m then
            local y=192+(i-1)*60
            F:Box(12,y,352,54,t.card)
            text(24,y,230,54,m.name or "?",16)
            local total=(m.have or "?").." / "..(m.need or "?")
            text(256,y,96,54,total,16,t.metal,"RIGHT")
        end
    end
    if matPage>1 then action(12,500,168,48,L("prev"),function() matPage=matPage-1 F:Refresh() end) end
    if matPage*5<#mats then action(196,500,168,48,L("next"),function() matPage=matPage+1 F:Refresh() end) end
    full(566,L("back"),back,"quiet")
end
local function quote()
    local row=chosen
    local present=false
    for _,r in ipairs(W.Offers()) do if r==row then present=true break end end
    heading(row,row.kind=="B" and L("apply") or L(row.kind))
    center(128,52,row.peer,20,t.accent)
    text(16,178,190,52,L("choose"),16,t.dim)
    action(214,180,150,46,L("materials").."  >",function() matPage=1 go("materials") end,"quiet",16)
    local function rate(y,supply,cost)
        local selected=provided==supply
        action(12,y,352,60,(selected and "> " or "")..source(supply).."  /  "..fee(cost),function()
            provided=supply
            F:Refresh()
        end,selected and "on" or "quiet",17)
    end
    rate(238,false,row.own)
    if row.supplied then rate(310,true,row.supplied)
    else center(310,60,row.stock==false and L("short") or L("clientRule"),16,t.dim) end
    local joke=row.kind=="B" and (row.id==7969 and "boots" or "spike") or (row.id%2==0 and "magic" or "glow")
    center(374,44,L(joke),16,t.accent)
    center(418,80,L("manual"),16,t.dim)
    if not present then center(502,52,L("stale"),16,t.warn)
    else full(502,L("request").."  /  "..fee(provided and row.supplied or row.own),function()
        if result(W.Request(row,provided)) then
            view="find"
            showOrders()
        end
    end) end
    full(566,L("cancel"),back,"quiet")
end
local function requestList()
    seenOrders()
    local orders=W.Orders()
    local base,max=pages(#orders,4)
    center(2,54,L("requests"),22,t.accent)
    if #orders==0 then
        image("Nap",102,90,172)
        center(272,62,L("nap"),22,t.accent)
        center(344,88,L("noOrders"),17,t.dim)
    end
    for i=1,4 do
        local row=orders[base+i]
        if row then
            local y=68+(i-1)*106
            F:Box(12,y,352,98,t.card)
            text(24,y+4,324,28,L(row.incoming and "from" or "to").."  "..row.peer,16,t.accent)
            text(24,y+30,326,40,row.name,17)
            text(24,y+68,166,26,L(row.state),15,row.state=="accepted" and t.good or t.ink)
            text(194,y+68,156,26,fee(row.price).."  >",15,t.metal,"RIGHT")
            wheel(action(12,y,352,98,"",function() chosen=row go("order") end,"flat"))
        end
    end
    pageButtons(504)(#orders,max)
    full(566,L("back"),back,"quiet")
end
local function order()
    local row=chosen
    local state="expired"
    for _,r in ipairs(W.Orders()) do if row==r then state=r.state break end end
    heading(row,L(state))
    center(126,48,L(row.incoming and "from" or "to").."  "..row.peer,19,t.accent)
    center(176,52,source(row.provided).."  /  "..fee(row.price),17,t.metal)
    local yes=state=="accepted"
    image(yes and "Deal" or state=="expired" and "Nap" or "Clink",118,226,140)
    center(368,50,L(yes and "deal" or state=="declined" and "later" or state),19,t.accent)
    center(420,78,L(not row.incoming and state=="pending" and "pendingHelp" or "manual"),16,t.dim)
    if row.incoming and state=="pending" then
        local function reply(accept)
            if result(W.Answer(row,accept)) then F:Refresh() end
        end
        action(12,502,172,52,L("decline"),function() reply(false) end,"danger")
        action(192,502,172,52,L("accept"),function() reply(true) end,"main")
    end
    full(566,L("back"),back,"quiet")
end
local screens={home=doors,shop=function() catalog(true) end,find=function() catalog(false) end,
    market=market,edit=edit,materials=materials,share=share,quote=quote,requests=requestList,order=order}
F:Register("craft",function()
    -- A draw by another app breaks the sequence and drops any old draft.
    if lastDraw and lastDraw+1~=F.generation then home() end
    lastDraw,paintList,clock,dirty,paintStock=F.generation,nil,nil,nil,nil
    t=F.db.theme=="Light" and light or dark
    if view=="share" and reviewedMarket~=W.market then view="shop" end
    F:Title("BonkBay",back,true)
    screens[view]()
end)
