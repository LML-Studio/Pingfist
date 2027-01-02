-- ClamCents | Tel'Abim Mobile. All controls belong to the phone pool.
local _,P=...
local F,B=P.Phone,P.Bank
local L=B.L
local art=P.media.."Bank\\"
local light={panel="dcebf2",well="cce2e7",ink="102d3c",soft="37556a",up="006558",
    down="a12f27",mark="006558",on="ffffff",bar="418680",baseline="94b8c5",gold="85510c"}
local dark={panel="172e43",well="223f53",ink="f2fbff",soft="b3cce0",up="86f8cb",
    down="ffa893",mark="86f8cb",on="083436",bar="57bba8",baseline="426079",gold="ffda78"}
local colors
local pages={"Wallet","Activity","Crew"}
local symbols={["Auction mail"]="Sale",["Mail in"]="Mail",["Mail sent"]="Mail",Trade="Trade",
    ["Mob loot"]="Mob",Loot="Loot",Quest="Quest",["At vendor"]="Vendor",Other="Coin"}
local spans={[0]="Session",[7]="7 days",[30]="30 days"}
local screen,span,page="Wallet",0,1
local selected,side,source,breakdown,help,lastDay,crewPage,quip,archive
local quips={"My offshore office is a rock.","I charge one grain of sand per joke.",
    "Fine. That one was free.","My vault shuts when I sneeze."}
local function show(view)
    quip,archive=nil,nil
    screen,page,side,source,breakdown,help=view,1,nil,nil,nil,nil
    F:Refresh()
end
local function back()
    if help then help=nil F:Refresh()
    elseif archive then archive,page=nil,1 F:Refresh()
    elseif source then source,side,breakdown,page=nil,nil,true,1 F:Refresh()
    elseif side or breakdown then show("Activity")
    elseif screen~="Wallet" then show("Wallet")
    elseif selected then
        selected,span=nil,0
        show("Crew")
    else
        span,crewPage=0,nil
        F:Open("media")
    end
end
local function explain() help=true F:Refresh() end
local function text(x,y,w,h,s,n,color,align,display)
    local f=F:Text(x,y,w,h,s,n,color or colors.ink,align,true)
    if display and P.font then
        local size=P.FitPhone(f,s,n,true,P.font)
        -- Keep coin suffixes beside their digits on scripts that can wrap
        -- between any two glyphs. Explicit axis breaks are intentional.
        if size and not s:find("\n",1,true) then
            local width=F:Read(f.GetUnboundedStringWidth,f)
            if type(width)=="number" and width>w then
                P.FitPhone(f,s,math.max(12,math.floor(size*(w-1)/width)),true,P.font)
            end
        end
    end
end
local function icon(file,x,y,size,color)
    local texture=F:Image(x,y,size,size,art..file..".tga")
    if color then texture:SetVertexColor(P.rgb(color)) end
    return texture
end
local function button(x,y,w,h,s,fn,bg,fg,n)
    return F:Button(x,y,w,h,s or "",fn,bg or false,fg or colors.ink,n or 16,true)
end
local function cash(value,signed,tick)
    if value==nil then return L("No data") end
    local v=math.abs(value)
    local g,s,c=B.units()
    local prefix=value<0 and "-" or signed and value>0 and "+" or ""
    local gold=("%.0f"):format(math.floor(v/10000)):reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ","")
    local silver=math.floor(v/100)%100
    local east=P.uiLocale=="koKR" or (P.uiLocale or ""):match("^zh")
    if tick then
        local pennies=(v>=100 and silver..s or "")..(v%100)..c
        local whole=gold:gsub(" ","")
        local split=#whole>5 or east and #whole>=4
        return (v>=10000 and whole..g..(split and "\n" or "") or "")..pennies
    end
    local coins=prefix..(v>=10000 and gold..g.." " or "")..(v>=100 and silver..s.." " or "")..(v%100)..c
    if east and v>=100000000 then return (coins:gsub(" ","")) end
    return coins
end
local function when(t,mask)
    if not t or not date then return "?" end
    local ok,value=pcall(date,"!"..mask,t)
    if ok and type(value)=="string" then return value end
    return "?"
end
local function stamp(t) return when(t,"%Y-%m-%d  %H:%M") end
local function name(w)
    return (w.name or L("Unknown"))..(w.realm and "  /  "..w.realm or "")
end
local function joke(total,recent)
    local latest=recent and recent[1]
    if latest and latest.kind=="Auction mail" then return "Shell yeah. Auction cleared." end
    if latest and latest.kind=="At vendor" and latest.delta<0 then return "The vendor sends their thanks." end
    if latest and latest.kind=="Mob loot" then return "That mob had pockets." end
    if total.overflow then return "No fees. Just a little sand." end
    if total.minus>total.plus then return "Low tide. The clam has cancelled lunch." end
    if total.plus>total.minus then return "Positive tide. Try not to shell it all out." end
    return total.plus==0 and "New shell. Who dis?" or "Breaking even. Very shell-disciplined."
end
local function banner(title,money,caption,sad)
    F:Image(8,4,360,148,art..(sad and "Sigh" or "Reef")..".tga")
    text(24,16,202,26,title,16,"c5f8e9")
    text(23,42,207,43,cash(money),34,"fff3be","LEFT",true)
    text(24,88,196,44,caption,15,"ffffff")
    icon("Dot",334,11,26,"083c44")
    text(334,11,26,26,"?",18,"ffffff","CENTER")
    button(320,4,48,44,nil,explain)
end
local function tabs()
    for i,key in ipairs(pages) do
        local x=8+(i-1)*122
        local active=screen==key or screen=="Balances" and key=="Wallet"
        local color=active and colors.mark or colors.soft
        if active then F:Box(x,578,116,58,colors.well) end
        icon(key,x+46,582,24,color)
        text(x+3,606,110,24,L(key),15,color,"CENTER")
        button(x,578,116,58,nil,function()
            if key=="Crew" then crewPage=1 end
            show(key)
        end)
    end
end
local function ranges(y)
    local options=selected and {7,30} or {0,7,30}
    local step=366/#options
    for i,v in ipairs(options) do
        local on=not archive and span==v
        button(8+(i-1)*step,y,step-6,42,L(spans[v]),function()
            quip,archive=nil,nil
            span,page,side,source=v,1,nil,nil
            F:Refresh()
        end,on and colors.mark or colors.panel,on and colors.on or colors.soft)
    end
end
local function empty(y,h,title,hint)
    text(18,y,340,h/2,L(title),18,colors.ink,"CENTER")
    text(24,y+h/2,328,h/2,L(hint),15,colors.soft,"CENTER")
end
local function chart(points,total)
    F:Box(8,211,360,134,colors.panel)
    text(20,216,142,26,L(span==0 and "Last 12 readings" or "Daily balance"),15)
    local net=not total.overflow and not total.missing and total.plus-total.minus or nil
    local color=net and net>0 and colors.up or net and net<0 and colors.down or colors.soft
    text(165,216,164,26,L("Net")..(total.uncertainDebit and " (?)  " or "  ")..cash(net,true),16,color,"RIGHT",true)
    icon("Next",335,218,20,colors.mark)
    local low,high,n=nil,nil,0
    for _,point in ipairs(points) do
        local value=point.money
        if value then
            low,high=math.min(low or value,value),math.max(high or value,value)
            n=n+1
        end
    end
    if n==0 then
        empty(246,86,"No reading","Session restarts on login or reload. Gaps mean no reading. Dates use UTC.")
    elseif n==1 then
        local only
        for _,point in ipairs(points) do if point.money then only=point end end
        icon("Coin",24,268,42,colors.gold)
        text(81,254,269,28,L("Seen on").."  "..stamp(only.at).." UTC",15,colors.ink)
        text(81,284,269,46,L("No pearls before login. Tracking starts with your first balance."),14,colors.soft)
    else
        local left,width=121,231
        local step=width/#points
        F:Box(left,314,width,1,colors.baseline)
        F:Box(left,253,width,1,colors.baseline,.5)
        text(15,high==low and 266 or 242,100,32,cash(high,false,true),13,colors.soft,"RIGHT",true)
        if high~=low then text(15,289,100,32,cash(low,false,true),13,colors.soft,"RIGHT",true) end
        for i,point in ipairs(points) do
            local x=left+(i-1)*step
            if point.money then
                local ratio=high==low and .5 or (point.money-low)/(high-low)
                local h=math.floor(5+ratio*56+.5)
                local w=math.min(28,math.floor(step*.72))
                F:Box(x+(step-w)/2,314-h,w,h,i==#points and colors.gold or colors.bar)
            else
                icon("Dot",x+(step-4)/2,311,4,colors.baseline)
            end
        end
        local mask=span==0 and "%H:%M:%S" or "%m-%d"
        text(22,322,88,18,"UTC",12,colors.soft,"RIGHT")
        text(left,321,94,20,when(points[1].at,mask),13,colors.soft)
        text(256,321,96,20,when(points[#points].at,mask),13,colors.soft,"RIGHT")
    end
    button(8,211,360,134,nil,function() show("Balances") end)
end
local function flows(total)
    for i,key in ipairs({"Money in","Money out"}) do
        local x=8+(i-1)*183
        local incoming=i==1
        local color=incoming and colors.up or colors.down
        local value=not total.overflow and not total.missing and (incoming and total.plus or -total.minus) or nil
        F:Box(x,354,177,66,colors.panel)
        icon(incoming and "In" or "Out",x+10,360,22,color)
        text(x+39,358,111,24,L(key)..(not incoming and total.uncertainDebit and " (?)" or ""),15,colors.soft)
        icon("Next",x+150,361,17,colors.soft)
        text(x+12,383,153,29,cash(value,true),22,color,"LEFT",true)
        button(x,354,177,66,nil,function()
            screen,side,source,page,breakdown="Activity",incoming and "+" or "-",nil,1,nil
            F:Refresh()
        end)
    end
end
local function item(y,entry,part)
    local amount=entry.delta
    local color=amount>0 and colors.up or colors.down
    local label=L(entry.kind)..(entry.uncertainDebit and " (?)" or "")
    icon("Dot",13,y+7,36,colors.well)
    icon(symbols[entry.kind] or "Coin",20,y+14,22,color)
    text(58,y+1,132,24,label,16)
    text(196,y+1,part and 136 or 163,40,cash(amount,true),19,color,"RIGHT",true)
    if part then
        F:Box(59,y+32,120,5,colors.baseline)
        F:Box(59,y+32,math.max(2,120*part),5,color)
        icon("Next",339,y+13,20,colors.mark)
        button(8,y,360,48,nil,function()
            source,side,breakdown,page=entry.kind,amount>0 and "+" or "-",nil,1
            F:Refresh()
        end)
    else
        text(58,y+24,132,20,when(entry.at,"%m-%d  %H:%M").." UTC",13,colors.soft)
    end
end
local function wallet(w)
    local total,points=B.Summary(w,span)
    local recent=B.Entries(w,span)
    local stale=selected or B.waiting
    local caption=stale and L("Last seen").."  "..stamp(w.seen).." UTC" or L(quips[quip] or joke(total,recent))
    if w.money==nil then caption=L(selected and "Log in to confirm" or "Waiting for your balance") end
    banner(name(w),w.money,caption,total.minus>total.plus)
    if not stale then
        -- The teller has a short, entirely local routine. No popups or sounds.
        icon("Dot",234,16,27,"083c44")
        for i=0,2 do icon("Dot",240+i*6,28,3,"ffffff") end
        button(225,10,94,124,nil,function()
            quip=(quip or 0)+1
            if not quips[quip] then quip=nil end
            F:Refresh()
        end)
    end
    ranges(160)
    chart(points,total)
    flows(total)
    text(14,424,210,30,L("Recent"),18)
    text(230,424,102,30,L("All"),16,colors.mark,"RIGHT")
    icon("Next",337,430,18,colors.mark)
    button(8,422,360,40,nil,function() show("Activity") end)
    if #recent==0 then empty(466,85,"No activity yet","No fees. Just a little sand.")
    else
        for i=1,math.min(2,#recent) do item(462+(i-1)*52,recent[i]) end
    end
end
local function pager(total,limit,crew)
    local pagesCount=math.max(1,math.ceil(total/limit))
    if crew then page=crewPage or 1 end
    page=math.min(page,pagesCount)
    local function move(n)
        page=math.min(pagesCount,math.max(1,page+n))
        if crew then crewPage=page end
        F:Refresh()
    end
    if pagesCount>1 then
        if page>1 then button(8,525,116,43,L("Previous"),function() move(-1) end,colors.panel,colors.mark) end
        text(124,525,128,43,page.." / "..pagesCount,16,colors.soft,"CENTER")
        if page<pagesCount then button(252,525,116,43,L("Next"),function() move(1) end,colors.panel,colors.mark) end
    end
    return 1+(page-1)*limit,math.min(total,page*limit)
end
local function header(w,key)
    icon("Icon",10,9,54)
    text(76,6,230,30,L(key),21)
    text(76,34,236,26,name(w),15,colors.soft)
    button(321,10,45,44,"?",explain,colors.panel,colors.mark,20)
    ranges(74)
end
local function balances(w)
    header(w,"Balances")
    local _,points=B.Summary(w,archive and 90 or span)
    text(14,124,231,26,L(not archive and span==0 and "Last 12 readings" or "Daily balance").."  /  UTC",15,colors.soft)
    button(252,117,116,40,L("90 days"),function()
        archive,page=not archive,1
        F:Refresh()
    end,archive and colors.mark or colors.panel,archive and colors.on or colors.mark,15)
    local first,last=pager(#points,7)
    for i=first,last do
        local point=points[#points-i+1]
        local y=158+(i-first)*51
        if (i-first)%2==0 then F:Box(8,y,360,48,colors.panel) end
        text(19,y,150,48,when(point.at,not archive and span==0 and "%m-%d  %H:%M:%S" or "%Y-%m-%d"),15,colors.soft)
        text(175,y,180,48,point.money and cash(point.money) or L("No reading"),18,
            point.money and colors.ink or colors.soft,"RIGHT",true)
    end
end
local function activity(w)
    header(w,"Activity")
    if side then
        local key=side=="+" and "Money in" or "Money out"
        text(12,121,233,42,L(key)..(source and "  /  "..L(source) or ""),17,colors.ink)
        button(252,121,116,42,L("All"),function() show("Activity") end,colors.well,colors.mark)
    else
        for i,key in ipairs({"All","Sources"}) do
            local on=(not not breakdown)==(i==2)
            button(8+(i-1)*183,121,177,42,L(key),function()
                breakdown,page=i==2,1
                F:Refresh()
            end,on and colors.well or colors.panel,on and colors.mark or colors.soft)
        end
    end
    local rows={}
    if breakdown then
        local summary=B.Summary(w,span)
        if not summary.overflow then
            for id,delta in pairs(summary.sources) do
                rows[#rows+1]={kind=id:sub(2),delta=delta,uncertainDebit=id=="-Other" and summary.uncertainDebit}
            end
        end
        table.sort(rows,function(a,b)
            if math.abs(a.delta)==math.abs(b.delta) then
                if a.kind==b.kind then return a.delta>b.delta end
                return a.kind<b.kind
            end
            return math.abs(a.delta)>math.abs(b.delta)
        end)
    else rows=B.Entries(w,span,side,source) end
    local first,last=pager(#rows,6)
    local maximum=rows[1] and math.abs(rows[1].delta)
    for i=first,last do item(171+(i-first)*52,rows[i],breakdown and math.abs(rows[i].delta)/maximum) end
    if #rows==0 then
        empty(237,112,"No changes here","No pearls before login. Tracking starts with your first balance.")
    end
    text(10,487,356,30,breakdown and L("Cash flow").."  /  "..L(spans[span]) or L("Latest 160 changes"),14,colors.soft,"CENTER")
end
local function crew()
    local list,sum,known=B.Wallets()
    if known<#list then
        banner(L("Partial total").."  "..known.."/"..#list,sum,L("Log in to confirm"))
    else
        banner(L("Observed wallets").."  /  "..#list,sum,L("The clam is sworn to secrecy."))
    end
    text(14,158,215,32,L("Last seen").."  /  UTC",16,colors.soft)
    text(243,158,118,32,L("Balance"),16,colors.soft,"RIGHT")
    local first,last=pager(#list,4,true)
    for i=first,last do
        local w=list[i]
        local y=195+(i-first)*81
        local active=w==(selected or B.current)
        F:Box(8,y,360,75,active and colors.well or colors.panel)
        text(19,y+6,307,30,name(w),18,active and colors.mark or colors.ink)
        text(19,y+37,145,29,w==B.current and not B.waiting and L("This character") or stamp(w.seen),14,colors.soft)
        text(165,y+36,166,32,cash(w.money),19,colors.ink,"RIGHT",true)
        icon("Next",339,y+26,20,colors.mark)
        button(8,y,360,75,nil,function()
            selected,span=nil,0
            if w~=B.current then selected,span=w,7 end
            show("Wallet")
        end)
    end
    if #list<=4 then text(12,521,352,51,L("Crew adds last-seen wallets. No mail, bank storage or unseen characters. Nothing is shared."),14,colors.soft,"CENTER") end
end
local function guide(w)
    icon("Icon",12,10,67)
    text(92,10,266,35,L("How it works"),23)
    text(92,45,266,28,L("Local only").."  /  "..L("Read-only"),15,colors.mark)
    for i,line in ipairs({
        "No pearls before login. Tracking starts with your first balance.",
        "Session restarts on login or reload. Gaps mean no reading. Dates use UTC.",
        "Flows include transfers. Auction mail needs collected proceeds. Unclear changes stay under Other.",
        "Crew adds last-seen wallets. No mail, bank storage or unseen characters. Nothing is shared.",
    }) do
        local y=89+(i-1)*92
        icon(({"Coin","Activity","Trade","Crew"})[i],14,y+24,28,colors.mark)
        text(56,y,305,84,L(line),16)
    end
    if w then
        F:Box(8,472,360,83,colors.panel)
        text(21,479,332,31,name(w),17)
        text(21,510,332,34,L("First seen").."  "..stamp(w.first).." UTC",15,colors.soft)
    end
    button(8,579,360,53,L("Back"),back,colors.mark,colors.on,18)
end
F:Register("bank",function()
    colors=F.db.theme=="Light" and light or dark
    F:Title("ClamCents",back,true)
    B.Retry()
    B.dirty,lastDay=false,B.Today()
    local w=selected or B.current
    if help then guide(w) return end
    if screen=="Crew" then crew()
    elseif not w then
        banner(L("Wallet"),nil,L("The clam is sworn to secrecy."))
        empty(199,141,"Waiting for your balance","No pearls before login. Tracking starts with your first balance.")
    elseif screen=="Activity" then activity(w)
    elseif screen=="Balances" then balances(w)
    else wallet(w) end
    tabs()
end)
F:Tick(function(self,now)
    if self.app~="bank" then
        if lastDay then
            screen,span,page="Wallet",0,1
            selected,side,source,breakdown,help,lastDay,crewPage,quip,archive=nil,nil,nil,nil,nil,nil,nil,nil,nil
        end
        return
    end
    if not self.active or self.mode~="awake" or not self.root:IsVisible() or self.cover:IsShown() then return end
    if B.pending or not B.dirty and lastDay==B.Today() then return end
    if B.dirty then quip=nil end
    if self.dragging or self.current and self.selectedAt and now-self.selectedAt<8 then return end
    local buttons=self.pool.Button
    for i=1,buttons and buttons.used or 0 do
        if buttons[i].arm==self.generation and self:Read(IsMouseButtonDown,"LeftButton") then return end
    end
    self:Refresh()
end)
