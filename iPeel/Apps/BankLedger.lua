-- ClamCents. GetMoney is the sole writer of value. Receipts can only
-- explain an observed change. Nothing below initiates a game action.
local _,P=...
local B={dirty=false}
P.Bank=B
local floor,abs=math.floor,math.abs
local MAX=9007199254740991
local historyLimit,dayLimit=160,90
local function public(v)
    if issecretvalue and issecretvalue(v) or canaccessvalue and not canaccessvalue(v) then return nil end
    if type(v)=="table" and canaccesstable and not canaccesstable(v) then return nil end
    return v
end
local function read(fn,...)
    if type(fn)=="function" then
        local ok,a,b=pcall(fn,...)
        if ok then return public(a),public(b) end
    end
end
local function valid(v,limit)
    return type(public(v))=="number" and v>=0 and v<=(limit or MAX) and v==floor(v)
end
local function amount(v)
    return type(public(v))=="number" and valid(abs(v)) and v~=0
end
local function stamp(t) return valid(t,4102444799) and t>0 end
local function epoch()
    local t=read(GetServerTime)
    if not stamp(t) then t=read(time) end
    if stamp(t) then return t end
end
local function now() return read(GetTime) or 0 end
local function day(t) return floor(t/86400) end
function B.Today() return day(epoch() or B.current and B.current.seen or 0) end

-- Daily summaries survive rotation of the itemized log. A missing day has
-- no entry. Login can change a closing balance without creating any flow.
local labels={"Auction mail","Mail in","Mail sent","Trade","Mob loot","Loot","Quest","At vendor","Other"}
local accepted={}
for _,k in ipairs(labels) do accepted[k]=true end
local function totals() return {plus=0,minus=0,sources={}} end
local function add(summary,kind,delta)
    local side=delta>0 and "plus" or "minus"
    local id=(delta>0 and "+" or "-")..kind
    local sum=summary[side]+abs(delta)
    if not valid(sum) then summary.overflow=true return end
    summary[side]=sum
    summary.sources[id]=(summary.sources[id] or 0)+delta
end
local function plain(v)
    return type(public(v))=="table" and getmetatable(v)==nil
end
local function label(v)
    return type(public(v))=="string" and #v>0 and #v<=150 and not v:find("[|%c]") and v
end
local function key(v)
    return label(v) and v:match("^Player%-%d+%-%x+$")
end
-- Build views without rewriting other characters' saved tables. Only the
-- owner of a confirmed reading publishes its view to the account save.
local function recover(wallet)
    if not plain(wallet) then return end
    local seen=stamp(wallet.seen) and wallet.seen or nil
    local money=seen and valid(wallet.money) and wallet.money or nil
    local historyEnd=seen
    local first=stamp(wallet.first) and wallet.first or nil
    local days,log={},{}
    if plain(wallet.days) then
        for i=1,dayLimit do
            local old=wallet.days[i]
            if plain(old) and stamp(old.at) and valid(old.money) and (not seen or old.at<=seen) then
                local summary=totals()
                summary.at,summary.money=old.at,old.money
                summary.zeroConfirmed=old.zeroConfirmed==true or nil
                summary.uncertainZero=old.uncertainZero==true or nil
                summary.uncertainDebit=old.uncertainDebit==true or nil
                summary.overflow=old.overflow==true
                if plain(old.sources) then
                    for _,k in ipairs(labels) do
                        for _,s in ipairs({"+","-"}) do
                            local delta=old.sources[s..k]
                            if amount(delta) and (delta>0)==(s=="+") then add(summary,k,delta) end
                        end
                    end
                end
                if not days[#days] or day(summary.at)<day(days[#days].at) then days[#days+1]=summary end
            end
        end
    end
    if (not seen or not money) and days[1] then
        seen,money=days[1].at,days[1].money
    end
    -- Falling back to an older balance must not shorten the log. A
    -- partial record may still have receipts even if it has no balance.
    local latestReceipt
    local closing={}
    for _,d in ipairs(days) do
        if d.money==0 and not d.zeroConfirmed then closing[d.at]=d end
    end
    if plain(wallet.log) then
        for i=1,historyLimit do
            local entry=wallet.log[i]
            if plain(entry) and stamp(entry.at) and (not historyEnd or entry.at<=historyEnd) and amount(entry.delta) then
                local kind=label(entry.kind)
                latestReceipt=math.max(latestReceipt or 0,entry.at)
                local row={at=entry.at,delta=entry.delta,kind=accepted[kind] and kind or "Other",
                    uncertainDebit=entry.uncertainDebit==true or nil}
                log[#log+1]=row
                -- Legacy logout could post a full Other debit at the last
                -- observation. A real spend can look identical. Keep both
                -- histories intact and require a new in-world balance.
                local d=closing[entry.at]
                if d then
                    closing[entry.at]=nil
                    if kind=="Other" and entry.delta<0 and (d.sources["-Other"] or 0)<=entry.delta then
                        d.uncertainZero,d.uncertainDebit,row.uncertainDebit=true,true,true
                    end
                end
            end
        end
    end
    seen=seen or latestReceipt or first
    if not seen then return end
    if money==0 and days[1] and days[1].at==seen and days[1].uncertainZero then money=nil end
    first=first and first<=seen and first or seen
    return {name=label(wallet.name),realm=label(wallet.realm),first=first,seen=seen,
        money=money,days=days,log=log}
end
local wallets,account,session,started,entered,owner,closed
local function open()
    if iPeelBankDB==nil then iPeelBankDB={schema=1,wallets={}} end
    local db=iPeelBankDB
    -- Leave unknown versions untouched.
    if not plain(db) or db.schema~=1 or not plain(db.wallets) then return end
    wallets={}
    for id,w in pairs(db.wallets) do
        if key(id) then wallets[id]=recover(w) end
    end
    account=db
    B.current,B.waiting,started,entered,owner,closed=nil,nil,nil,nil,nil,nil
    session=totals()
    session.samples={}
    session.count=0
end
function B.Wallets()
    local list,total,known={},0,0
    for _,w in pairs(wallets or {}) do
        list[#list+1]=w
        if w.money then total,known=total+w.money,known+1 end
    end
    table.sort(list,function(a,b)
        if a==b then return false end
        if a==B.current or b==B.current then return a==B.current end
        if a.money==b.money then
            if a.name==b.name then return (a.realm or "")<(b.realm or "") end
            return (a.name or "")<(b.name or "")
        end
        return (a.money or -1)>(b.money or -1)
    end)
    return list,valid(total) and known>0 and total or nil,known
end
local function snapshot(w,t,money)
    w.seen,w.money=t,money
    local d=w.days[1]
    if not d or day(d.at)~=day(t) then
        d=totals()
        table.insert(w.days,1,d)
        w.days[dayLimit+1]=nil
    end
    d.at,d.money=t,money
    d.zeroConfirmed,d.uncertainZero=money==0 or nil,nil
    session.samples[#session.samples+1]={at=t,money=money}
    if #session.samples>12 then table.remove(session.samples,1) end
    B.dirty=true
    return d
end
function B.Summary(w,span)
    if span==0 then
        session.missing=not started
        return session,session.samples
    end
    local total,points=totals(),{}
    local today=B.Today()
    local byDay={}
    for _,d in ipairs(w.days) do byDay[day(d.at)]=d end
    for n=today-span+1,today do
        local d=byDay[n]
        points[#points+1]=d and not d.uncertainZero and d or {at=n*86400}
        if d then
            total.observed=true
            if d.uncertainDebit then total.uncertainDebit=true end
            if d.overflow then total.overflow=true end
            for id,delta in pairs(d.sources) do add(total,id:sub(2),delta) end
        end
    end
    total.missing=not total.observed
    return total,points
end
function B.Entries(w,span,side,source)
    local entries={}
    local today=B.Today()
    for i,entry in ipairs(w.log) do
        local age=today-day(entry.at)
        local inRange=span==0 and i<=session.count or span>0 and age>=0 and age<span
        if inRange and (not side or (side=="+")==(entry.delta>0)) and (not source or entry.kind==source) then
            entries[#entries+1]=entry
        end
    end
    return entries
end

-- One short matching window, independent of the phone. Repeated balance
-- notifications are idempotent. Never create an unobserved residual.
local changes,proofs={},{}
local recent,cursor={},0
local window,latest,timer,vendor
local grace=1.5
local function record(change,kind,delta)
    add(session,kind,delta)
    add(change.summary,kind,delta)
    session.count=session.count+1
    local log=B.current.log
    table.insert(log,1,{at=change.at,kind=kind,delta=delta})
    log[historyLimit+1]=nil
    B.dirty=true
end
local function settle()
    if timer and timer.Cancel then timer:Cancel() end
    timer,window,latest,B.pending=nil,nil,nil,nil
    for _,c in ipairs(changes) do
        local match,ambiguous
        for _,p in ipairs(proofs) do
            if not p.used and c.delta==p.delta and abs(c.clock-p.clock)<=grace then
                if match and p.kind~=match.kind then ambiguous=true end
                match=p
            end
        end
        if match and not ambiguous then
            c.kind,match.used=match.kind,true
        end
    end
    local unmatched,sum,count=nil,0,0
    for _,c in ipairs(changes) do
        if not c.kind then unmatched,count=c,count+1 end
    end
    -- A coalesced reading can represent several receipts of the same sign.
    -- Mixed signs can hide a payment, so retain only their measured net.
    if count==1 then
        for _,p in ipairs(proofs) do
            if not p.used then
                if (p.delta>0)~=(unmatched.delta>0) or abs(p.clock-unmatched.clock)>grace then sum=0 break end
                sum=sum+p.delta
            end
        end
    end
    for _,c in ipairs(changes) do
        if c==unmatched and sum==c.delta then
            for _,p in ipairs(proofs) do
                if not p.used then record(c,p.kind,p.delta) end
            end
        else record(c,c.kind or c.context or "Other",c.delta) end
    end
    changes,proofs={},{}
end
-- Allow a receipt near the end of a batch its own matching interval.
-- Each event keeps its timestamp. A burst is bounded in size and latency.
local function drain()
    timer=nil
    if not window then return end
    local left=math.min(window+4,latest+grace)-now()
    if left>0 then timer=C_Timer.NewTimer(left,drain) else settle() end
end
local function wake()
    local t=now()
    if window and (t-latest>grace or t-window>=4 or #changes+#proofs>=64) then settle() end
    latest=t
    if not window then
        window=t
        if C_Timer and C_Timer.NewTimer then
            timer=C_Timer.NewTimer(grace,drain)
        elseif C_Timer and C_Timer.After then
            local token={}
            timer=token
            C_Timer.After(grace,function() if timer==token then settle() end end)
        end
    end
end
local function proof(kind,delta,receipt)
    if not started or not B.current or not amount(delta) then return end
    if receipt then
        local t=now()
        for _,old in ipairs(recent) do
            if old.id==receipt and t-old.at<10 then return end
        end
        cursor=cursor%96+1
        recent[cursor]={id=receipt,at=t}
    end
    wake()
    proofs[#proofs+1]={kind=kind,delta=delta,clock=latest}
end
-- Never sample a departing character. Some clients can return zero while
-- the GUID still resolves. Even a PLAYER_MONEY zero must survive a second
-- in-world read on the same character, outside the dispatching frame.
local observe
local check,zero
local confirmDelay=.75
local function schedule(tries)
    if check or not C_Timer then return end
    local after=C_Timer.NewTimer or C_Timer.After
    if type(after)~="function" then return end
    local token={}
    check=token
    after(confirmDelay+.05,function()
        if check~=token then return end
        check=nil
        observe(tries)
    end)
end
local function unavailable(tries)
    zero=nil
    B.waiting,B.dirty=true,true
    if tries and tries>0 then schedule(tries-1) end
end
observe=function(tries)
    if not entered or closed or account~=iPeelBankDB then return end
    if type(IsPlayerInWorld)=="function" and read(IsPlayerInWorld)~=true then
        return unavailable(tries)
    end
    local id=read(UnitGUID,"player")
    if not key(id) or owner and owner~=id then return unavailable(tries) end
    owner=id
    B.current=wallets[id]
    local value=read(GetMoney)
    local t=epoch()
    if not valid(value) or not t then return unavailable(tries) end
    local w=B.current
    if value==0 and (not started or w.money~=0) then
        if not zero then
            zero={clock=now(),at=t,context=vendor and "At vendor" or nil}
            check=nil
            schedule(0)
        end
        if now()-zero.clock<confirmDelay then
            B.waiting,B.dirty=true,true
            return
        end
    end
    local context=vendor and "At vendor" or nil
    if value==0 and zero then t,context=zero.at,zero.context end
    check,zero=nil,nil
    if B.waiting then B.waiting=nil B.dirty=true end
    if not started then
        w=w or {first=t,log={},days={}}
        wallets[id],B.current,account.wallets[id]=w,w,w
        local n=read(NameUtil and NameUtil.FormatUnitNameForDisplay,"player")
        if not label(n) then
            local first,last=read(UnitName,"player")
            n=label(first)
            if n and label(last) and not n:find(" ",1,true) then n=n.." "..last end
        end
        w.name=label(n) or w.name
        w.realm=label(read(GetRealmName)) or w.realm
        started=t
        snapshot(w,t,value)
    elseif value~=w.money then
        wake()
        local delta=value-w.money
        B.pending=true
        changes[#changes+1]={at=t,clock=latest,summary=snapshot(w,t,value),delta=delta,context=context}
        if not timer then settle() end
    elseif day(w.seen)~=day(t) then
        snapshot(w,t,value)
    end
end
function B.Retry()
    if not B.current or B.waiting or day(B.current.seen)~=B.Today() then observe() end
end

-- Inbox headers are sampled only while the mailbox is open. Never inspect
-- body text, subjects or names. Only a seller invoice whose proceeds equal
-- its attachment qualifies. A post-hook alone is merely an attempt.
local inbox,attempts,outgoing,mailed
local function seller(i,money)
    local fn=GetInboxInvoiceInfo or C_Mail and C_Mail.GetInboxInvoiceInfo
    if type(fn)~="function" then return end
    local ok,kind,_,_,bid,_,deposit,cut=pcall(fn,i)
    if ok and plain(kind) then
        kind,bid,deposit,cut=kind.invoiceType,kind.bid,kind.deposit,kind.consignment
    end
    return ok and public(kind)=="seller" and valid(bid) and bid>0 and valid(deposit) and valid(cut)
        and bid+deposit-cut==money
end
local function scan()
    local n=read(GetInboxNumItems or C_Mail and C_Mail.GetInboxNumItems)
    local fn=GetInboxHeaderInfo or C_Mail and C_Mail.GetInboxHeaderInfo
    if not valid(n,200) or type(fn)~="function" then return end
    local box={counts={},byKind={}}
    for i=1,n do
        local ok,icon,_,_,_,money,cod=pcall(fn,i)
        if ok and plain(icon) then money,cod=icon.money,public(icon.CODAmount) or public(icon.codAmount) end
        if not ok or not valid(money) or not valid(cod) then return end
        if money>0 and cod==0 then
            local kind=seller(i,money) and "Auction mail" or "Mail in"
            local id=kind..money
            box[i]={kind=kind,money=money,id=id}
            box.counts[money]=(box.counts[money] or 0)+1
            box.byKind[id]=(box.byKind[id] or 0)+1
        end
    end
    return box
end
local function take(index)
    if not inbox or not valid(index,200) then return end
    local entry=inbox[index]
    if entry and not entry.at and #attempts<200 then
        entry.at=now()
        attempts[#attempts+1]=entry
    end
end
local function updateInbox()
    local previous=inbox
    inbox=scan()
    if not inbox or not previous then attempts={} return end
    local pending={}
    for _,entry in ipairs(attempts) do
        local m=entry.money
        if now()-entry.at<=4 then
            if (inbox.counts[m] or 0)<(previous.counts[m] or 0)
                and (inbox.byKind[entry.id] or 0)<(previous.byKind[entry.id] or 0) then
                previous.counts[m]=previous.counts[m]-1
                previous.byKind[entry.id]=previous.byKind[entry.id]-1
                proof(entry.kind,m)
            elseif inbox.byKind[entry.id] then pending[#pending+1]=entry end
        end
    end
    attempts=pending
end
local function quote()
    local m,fee=read(GetSendMailMoney),read(GetSendMailPrice)
    outgoing=valid(m) and valid(fee) and m+fee or nil
end
local function sent()
    if outgoing then mailed={at=now(),amount=outgoing} end
end
local function attach(name,fn)
    if type(hooksecurefunc)~="function" then return end
    if type(_G[name])=="function" then pcall(hooksecurefunc,name,fn) end
    if C_Mail and type(C_Mail[name])=="function" then pcall(hooksecurefunc,C_Mail,name,fn) end
end

-- Read just the local player's formatted loot amount, never guild shares,
-- texture dimensions, source counts or unrelated currency notifications.
local function pattern(s)
    return (s:gsub("([%.%-%+%*%?%^%$%(%)%[%]%%])","%%%1"))
end
local function parse(text)
    local msg=public(text)
    if type(msg)~="string" or #msg>640 then return end
    msg=msg:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
    local value
    for _,id in ipairs({"YOU_LOOT_MONEY","LOOT_MONEY_SPLIT","YOU_LOOT_MONEY_GUILD","LOOT_MONEY_SPLIT_GUILD"}) do
        local fmt=public(_G[id])
        if type(fmt)=="string" then
            local mask=fmt:gsub("%%1%$s","\001"):gsub("%%2%$s","\002")
            mask=mask:gsub("%%s","\001",1):gsub("%%s","\002")
            if mask:find("\001",1,true) then
                mask=pattern(mask):gsub("\001","(.-)"):gsub("\002",".-")
                value=msg:match("^"..mask.."$")
                if value then break end
            end
        end
    end
    if not value then return end
    value=value:gsub("|T([^:|]+)[^|]-|t",function(path)
        local clean=path:lower():gsub("/","\\"):gsub("%.blp$",""):gsub("%.tga$","")
        local unit=clean:match("^interface\\moneyframe\\ui%-(%a+)icon$")
        return unit and "{"..unit.."}" or "?"
    end)
    local sum=0
    for i,unit in ipairs({"GOLD","SILVER","COPPER"}) do
        local masks={"%d{"..unit:lower().."}",public(_G[unit.."_AMOUNT"]),public(_G[unit.."_AMOUNT_SYMBOL"])}
        for j=1,3 do
            local fmt=masks[j]
            if type(fmt)=="string" and #fmt>0 then
                if not fmt:find("%%") then fmt="%d"..fmt end
                local mask=pattern((fmt:gsub("%%1%$d","\001"):gsub("%%d","\001"))):gsub("\001","(%%d+)")
                local m=value:match(mask)
                if m and valid(tonumber(m)) then
                    sum=sum+tonumber(m)*100^(3-i)
                    value=value:gsub(mask,"",1)
                    break
                end
            end
        end
    end
    if valid(sum) and sum>0 and value:gsub("[%s,%.]+","")=="" then return sum end
end
local loot
local function creatures(ok,...)
    local count=select("#",...)
    if not ok or count<2 or count%2~=0 then return false end
    for i=1,count,2 do
        local guid=public(select(i,...))
        if type(guid)~="string" or not (guid:match("^Creature%-") or guid:match("^Vehicle%-")) then return false end
    end
    return true
end
local function inspect(fromItem)
    if public(fromItem)~=false then return false end
    local count=read(GetNumLootItems)
    local slot=Enum and Enum.LootSlotType and Enum.LootSlotType.Money or LOOT_SLOT_MONEY
    if not valid(count,256) or not valid(slot) or type(GetLootSourceInfo)~="function" then return false end
    local found
    for i=1,count do
        local kind=read(GetLootSlotType,i)
        if not valid(kind) then return false end
        if kind==slot then
            if not creatures(pcall(GetLootSourceInfo,i)) then return false end
            found=true
        end
    end
    return found
end
local trade
local function finishTrade()
    if trade and trade.complete and trade.closed then
        if now()-trade.closed<=4 then proof("Trade",trade.delta) end
        trade=nil
    end
end
local mailbox
local hooked
local function onEvent(_,event,a,b,c,...)
    if event=="PLAYER_LOGIN" then
        if wallets and not closed then return end
        wallets=nil
        open()
        if not wallets then return end
        recent,cursor={},0
        if not hooked then
            hooked=true
            attach("TakeInboxMoney",take)
            attach("AutoLootMailItem",take)
            attach("SendMail",sent)
        end
    elseif not wallets or closed then return
    elseif event=="PLAYER_LEAVING_WORLD" or event=="PLAYER_LOGOUT" then
        entered,closed,check,zero=false,event=="PLAYER_LOGOUT",nil,nil
        vendor,trade,loot,mailbox,inbox,attempts,outgoing,mailed=nil,nil,nil,nil,nil,nil,nil,nil
        -- Only commit changes already observed, including an unsettled
        -- receipt. GetMoney may now describe the character selection screen.
        settle()
    elseif event=="PLAYER_ENTERING_WORLD" then
        entered=true
        vendor,trade,loot,mailbox,inbox,attempts,outgoing,mailed=nil,nil,nil,nil,nil,nil,nil,nil
        observe(3)
    elseif not entered then return
    elseif event=="PLAYER_MONEY" then observe(2)
    elseif event=="PLAYER_REGEN_ENABLED" then B.Retry()
    elseif event=="QUEST_TURNED_IN" and valid(a) and a>0 then proof("Quest",c,"q"..a)
    elseif event=="MERCHANT_SHOW" then vendor=true
    elseif event=="MERCHANT_CLOSED" then vendor=nil
    elseif event=="MAIL_SHOW" then
        mailbox,inbox,attempts=true,scan(),{}
        quote()
    elseif event=="MAIL_INBOX_UPDATE" and mailbox then updateInbox()
    elseif event=="MAIL_CLOSED" then
        mailbox,inbox,attempts,outgoing,mailed=nil,nil,nil,nil,nil
    elseif event=="MAIL_FAILED" then
        attempts,mailed={},nil
        -- A failed operation may already have changed the inbox snapshot.
        -- Keep the wallet delta but discard any unsettled mail attribution.
        for i=#proofs,1,-1 do
            local kind=proofs[i].kind
            if kind=="Mail in" or kind=="Auction mail" or kind=="Mail sent" then table.remove(proofs,i) end
        end
        if mailbox then inbox=scan() end
    elseif mailbox and (event=="MAIL_SEND_INFO_UPDATE" or event=="SEND_MAIL_MONEY_CHANGED") then quote()
    elseif event=="MAIL_SEND_SUCCESS" and mailed then
        if now()-mailed.at<=4 then proof("Mail sent",-mailed.amount) end
        mailed=nil
    elseif event=="TRADE_SHOW" then trade={}
    elseif event=="TRADE_REQUEST_CANCEL" then trade=nil
    elseif event=="TRADE_MONEY_CHANGED" and trade then trade.delta=nil
    elseif event=="TRADE_ACCEPT_UPDATE" and trade then
        trade.delta=nil
        if public(a)==1 and public(b)==1 then
            local ours,theirs=read(GetPlayerTradeMoney),read(GetTargetTradeMoney)
            if valid(ours) and valid(theirs) then trade.delta=theirs-ours end
        end
    elseif event=="TRADE_CLOSED" and trade then
        trade.closed=trade.closed or now()
        finishTrade()
    elseif event=="UI_INFO_MESSAGE" and trade then
        local msg=public(b) or public(a)
        if msg and msg==ERR_TRADE_COMPLETE then trade.complete=true finishTrade()
        elseif msg and msg==ERR_TRADE_CANCELLED then trade=nil end
    elseif event=="LOOT_READY" then loot={mob=inspect(false),at=now()}
    elseif event=="LOOT_OPENED" then
        local found=inspect(b)
        if not loot or loot.closed or now()-loot.at>3 then loot={at=now()} end
        if found~=nil then loot.mob=found end
    elseif event=="LOOT_CLOSED" and loot then loot.closed=now()
    elseif event=="CHAT_MSG_MONEY" then
        local mob=loot and loot.mob and now()-loot.at<10 and (not loot.closed or now()-loot.closed<1.5)
        local line=select(8,...)
        proof(mob and "Mob loot" or "Loot",parse(a),valid(line) and line>0 and "l"..line or nil)
        loot=nil
    end
end
local frame=CreateFrame("Frame")
frame:SetScript("OnEvent",onEvent)
for _,event in ipairs({
    "PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT","PLAYER_MONEY","PLAYER_REGEN_ENABLED",
    "QUEST_TURNED_IN","MERCHANT_SHOW","MERCHANT_CLOSED","MAIL_SHOW","MAIL_CLOSED","MAIL_FAILED",
    "MAIL_INBOX_UPDATE","MAIL_SEND_SUCCESS","SEND_MAIL_MONEY_CHANGED","MAIL_SEND_INFO_UPDATE",
    "TRADE_SHOW","TRADE_REQUEST_CANCEL","TRADE_MONEY_CHANGED","TRADE_ACCEPT_UPDATE","TRADE_CLOSED",
    "UI_INFO_MESSAGE","LOOT_READY","LOOT_OPENED","LOOT_CLOSED","CHAT_MSG_MONEY",
}) do pcall(frame.RegisterEvent,frame,event) end
