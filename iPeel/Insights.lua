-- Phone analytics. A result always has one source. The native statistics
-- catalogue is read on entry or invalidation, never on every tap or tick.
local _,P=...
local F=P.Phone
local fmt,floor,min,max=string.format,math.floor,math.min,math.max
local page,source,field="Results",nil,nil
local tabs={"Results","Rank","Trends","Maps"}
local sources={"Session","iPeel","Forever"}
local short={"All","WSG","AB","DS","AV"}
local measures={{"K.O.","k"},{"Deaths","d"},{"Honor","honor"},{"Rep","rep"},{"RP","rp"}}
local metric,offset,picked,lossRate=1,0,nil,false
local compare,detail=false,false
local native,sampled,dirty,due,revision
local win,loss,gold,muted
-- The dark glass strip stays dark in both themes. Use high-contrast chart
-- ink for that strip and the theme palette for everything on phone paper.
local bright,cloud,navy,lemon,sea,rose="ffffff","d2e7ff","0a1931","ffdc75","65f9d3","ff9fb0"
local plate=P.media.."Tablet\\Aurora.tga"
local scenes={WSG=6,AB=3,DS=1,AV=10}
local function emblem(id,x,y,w,c)
    local t=F:Image(x,y,w,w,P.media.."Tablet\\Icons.tga")
    local u,v=(id%4)*.25,floor(id/4)*.25
    t:SetTexCoord(u,u+.25,v,v+.25)
    t:SetVertexColor(P.rgb(c))
end
local function glass(y,h)
    F:Box(4,y,368,h,bright):SetTexture(plate)
end
local function landscape(code,x,y,w,h)
    local t=F:Image(x,y,w,h,P.media.."Atlas\\"..code..scenes[code]..".tga")
    t:SetTexCoord(.24,.76,.06,.94)
end
local function tone()
    if F.db.theme=="Light" then
        win,loss,gold,muted="007059","ac174c","904700","9baec8"
    else
        win,loss,gold,muted="63f2cb","ff92ad","ffd471","506580"
    end
end
local function num(v)
    if not v then return "N/A" end
    if v>=1000000000 then return fmt("%.1fB",v/1000000000) end
    if v>=1000000 then return fmt("%.1fM",v/1000000) end
    if v>=10000 then return fmt("%.1fk",v/1000) end
    return tostring(v)
end
local function percent(rate)
    if not rate then return "N/A" end
    if rate==0 or rate==1 then return rate==0 and "0%" or "100%" end
    if rate<.001 then return "<0.1%" end
    if rate>.999 then return ">99.9%" end
    return fmt("%.1f%%",100*rate)
end
local function shortTime(n)
    if not n then return "N/A" end
    if n>=3600 then return fmt("%dh %02dm",floor(n/3600),floor(n/60)%60) end
    return fmt("%dm %02ds",floor(n/60),n%60)
end
local function kd(s)
    local k,d=s.k,s.d
    if s.rated then k,d=s.pairedK,s.pairedD end
    if not k or not d or k+d==0 then return "N/A" end
    if d==0 then return "Clean" end
    return fmt("%.2f",k/d)
end
local function text(x,y,w,h,str,size,color,align,raw)
    return F:Text(x,y,w,h,str,size,color,align or "CENTER",raw)
end
local function tip(y,first,second)
    text(5,y,366,22,first,15,F.dim)
    text(5,y+22,366,22,second,14,F.dim)
end
local function bar(x,y,w,h,rate,bg,fg)
    F:Box(x,y,w,h,bg)
    if rate and rate>0 then F:Box(x,y,min(w,max(2,w*rate)),h,fg) end
end
local function pill(x,y,w,h,name,fn,on)
    return F:Button(x,y,w,h,name,fn,on and lemon or F.card,on and navy or F.fg,15)
end
local function segment(y,labels,current,select)
    local gap=4
    local w=(368-(#labels-1)*gap)/#labels
    if y==101 then F:Box(4,y,368,39,F.card,.7) end
    for i,name in ipairs(labels) do
        local x=4+(i-1)*(w+gap)
        local function press() select(name,i) end
        if labels==tabs then
            F:Button(x,y,w,39,name,press,false,name==current and gold or F.dim,17)
            if name==current then F:Box(x+7,y+37,w-14,3,gold) end
        elseif y==101 then
            F:Button(x,y,w,39,name,press,name==current and "1865ac",name==current and bright or F.fg,15)
        else
            pill(x,y,w,39,name,press,name==current)
        end
    end
end
local function reset()
    picked,offset=nil,0
    F:Refresh()
end
local function panel(y,h)
    F:Box(4,y,368,h)
end
local function metricCell(x,y,w,title,value,color)
    text(x,y,w,28,value,22,color)
    text(x,y+28,w,20,title,14,F.dim)
end
local function showFull()
    if P.mapCode or P.activeBattlefield or P.invited then
        F:Toast("Full reports open after leaving the battleground.")
        return
    end
    -- A fresh report opens on the same field. A minimized report keeps
    -- its drill-down and queue, so the player never loses a working view.
    local l=P.lobby
    if l and not l.mini:IsShown() and not l:IsShown() then
        l.page,l.filter,l.rep,l.scroll="board",field,field,0
        l.goal,l.pick,l.useLocal=nil,nil,source~="Forever"
        l.returnApp="stats"
    end
    F:Dock()
    P:ShowLobby()
end
local function stats(d,code)
    if source=="Forever" then return native and native[code or "all"] or {} end
    return d:Stats(code,source=="Session")
end
local function rankTitle(level)
    local title=P.L("Rank %s"):format(level)
    if level<1 then return title end
    local faction=F:Read(UnitFactionGroup,"player")
    if faction~="Alliance" and faction~="Horde" then return title end
    local base=Enum and Enum.PvPRanks and Enum.PvPRanks.Rank_1 or 5
    local key="PVP_RANK_"..(base+level-1).."_"..(faction=="Alliance" and 1 or 0)
    local name=F:Read(GetText,key,F:Read(UnitSex,"player") or 2) or F:Read(rawget,_G,key)
    if type(name)=="string" and name~="" and name~=key then return title.."  ·  "..name end
    return title
end
local function destination(rank)
    if not rank then return P.L("Rank unavailable") end
    if rank.maxed then return P.L("Max rank").."  ·  "..rank.level end
    return P.L("Next").."  ·  "..rankTitle(rank.level+1)
end
local function progress(rank)
    if not rank then return end
    if rank.maxed then return 1 end
    if rank.threshold>0 then return rank.current/rank.threshold end
end
local function outcomes(w,l)
    return P.L("%s W"):format(num(w)).."  ·  "..P.L("%s L"):format(num(l))
end
local function split(s)
    local games=s.matches==1 and "1 "..P.L("BG") or P.L("%s BGs"):format(num(s.matches))
    return "~"..games.."   /   "..outcomes(s.wins,s.losses)
end
local function forecast(d,rank)
    local contexts={}
    for _,code in ipairs(P.order) do
        if not field or code==field then contexts[code]=P:BonusMap(code) end
    end
    return d:SessionPlan(rank,field,contexts)
end
local messages={
    capped="Weekly limit blocks this rank",
    empty="Finish a full match for session pace",
    pending="Waiting for rank progress",
    missing="Missing rank gains for this mix",
    flat="0 RP at this pace. The bar's on strike.",
    max="Max rank. You outrank the ladder.",
    unknown="Waiting for Forever rank data",
}
local function projection(s)
    if s.matches then return split(s) end
    if s.state=="empty" and s.filtered>0 then return "No matches with this bonus status" end
    return messages[s.state]
end

-- The same anti-aliased quadrant atlas as the full report. Overlap the
-- interior edges by one unit and sample half a texel inside each frame.
local function arc(x,y,r,pct,c)
    for q=0,3 do
        local n=min(25,pct-q*25)
        if n>0 then
            local slot=q*26+n
            local u,v=slot%12*80/1024,floor(slot/12)*80/1024
            local t=F:Image(x+(q<2 and r-1 or 0),y+((q==1 or q==2) and r-1 or 0),
                r+1,r+1,P.media.."DashSlices.tga")
            t:SetTexCoord(u+.5/1024,u+79.5/1024,v+.5/1024,v+79.5/1024)
            t:SetVertexColor(P.rgb(c))
        end
    end
end
local function results(d,rank)
    local s=stats(d,field)
    glass(150,155)
    local rate=s.wr
    if rate and lossRate then rate=1-rate end
    local principal=lossRate and rose or sea
    arc(15,160,68,100,rate and (lossRate and sea or rose) or "55729b")
    if rate then arc(15,160,68,floor(rate*100+.5),principal) end
    text(38,200,90,34,percent(rate),22,bright)
    text(38,233,90,21,lossRate and "Loss rate" or "Win rate",14,rate and principal or cloud)
    text(161,162,199,22,field and P.mapNames[field] or "All battlegrounds",16,cloud,"LEFT")
    text(161,184,199,39,s.n and P.L("%s played"):format(num(s.n)) or P.L("Unavailable"),27,bright,"LEFT",true)
    text(161,226,95,24,P.L("%s W"):format(num(s.w)),20,sea,"LEFT",true)
    text(259,226,98,24,P.L("%s L"):format(num(s.l)),20,rose,"LEFT",true)
    -- Recent form drills down to the exact scorecard. Only a personal
    -- source can supply individual matches. Forever totals have no history.
    local rows=rate and source~="Forever" and d:Rows(field,source=="Session")
    if rows and #rows>0 then
        local first=max(1,#rows-7)
        for i=first,#rows do
            local slot=i
            local row,x=rows[i],160+(i-first)*25
            local won=row.result==1
            F:Box(x,261,22,27,won and sea or rose)
            text(x,261,22,27,P.L(won and "W" or "L"),14,navy,nil,true)
            F:Button(x-1,255,25,40,"",function()
                page,picked,offset="Trends",slot,0
                F:Refresh()
            end,false)
        end
    else
        text(161,264,200,24,rate and "Tap to flip the chart" or s.n==0 and "No finished games" or "No outcome data",14,cloud,"LEFT")
    end
    if rate then
        local function flip() lossRate=not lossRate F:Refresh() end
        F:Swipe(F:Button(4,150,150,155,"",flip,false),flip)
    end
    panel(316,68)
    local list={{"K.O.",num(s.k)},{"Deaths",num(s.d)},{"K/D",kd(s)},{"HKs",num(s.hk)}}
    if source~="Forever" then
        if detail then
            list={{"HKs",num(s.hk)},{"Rep",num(s.rep)},{"Duration",shortTime(s.seconds)},{"Honor/h",num(s.hour)}}
        else list[4]={"Honor",num(s.honor)} end
        local function toggle() detail=not detail F:Refresh() end
        F:Swipe(F:Button(4,316,368,68,"",toggle,false),toggle)
        F:Box(173,377,13,3,detail and muted or F.accent)
        F:Box(190,377,13,3,detail and F.accent or muted)
    end
    for i,m in ipairs(list) do
        local x=10+(i-1)*90
        if i>1 then F:Box(x-3,332,1,31,muted,.7) end
        metricCell(x,324,86,m[1],m[2],i==3 and gold)
    end
    panel(395,114)
    emblem(12,17,405,23,gold)
    text(46,404,312,26,destination(rank),19,gold,"LEFT",true)
    local left=rank and not rank.maxed and P.L("%s RP left"):format(num(rank.remaining)) or P.L("PvP rank")
    text(18,434,169,24,left,16,nil,"LEFT",true)
    text(191,434,145,24,"View rank",15,F.accent,"RIGHT")
    emblem(6,340,438,17,F.accent)
    bar(18,464,340,8,progress(rank),muted,gold)
    local sPlan=forecast(d,rank)
    text(18,477,340,25,(sPlan.matches and P.L("Session").."   " or "")..projection(sPlan),15,F.fg,"LEFT",sPlan.matches~=nil)
    F:Button(4,395,368,114,"",function() page,compare="Rank",false reset() end,false)
    local a=source=="Session" and "This session since login or reset" or
        source=="iPeel" and "This character's log. Nice try, alts." or
        "Forever counters  ·  "..(native and native.coverage or 0).."/4 complete fields"
    tip(517,a,rows and #rows>0 and ("Last "..min(8,#rows).." · Tap W/L for details. Draws count as losses.")
        or "Draws count as losses. N/A means unavailable.")
    F:Box(4,576,368,49,lemon)
    emblem(0,23,587,26,navy)
    emblem(6,330,590,22,navy)
    F:Button(4,576,368,49,"Open full PvP report",showFull,false,navy,18)
end

-- A comparison is always labeled separately from the personal projection.
-- Never replace the session's W/L split with these hypothetical scenarios.
local function scenarios(d,rank)
    local function span(plan)
        if not plan.low then return "N/A" end
        return (plan.status=="provisional" and "~" or "")..num(plan.low)..
            (plan.low~=plan.high and "-"..num(plan.high) or "")
    end
    panel(252,237)
    text(18,258,340,25,"Estimated BGs by win rate",16,F.accent,"LEFT")
    for i,title in ipairs({"Field","100%","50%","0%"}) do
        text(12+(i-1)*89,287,86,22,title,15,F.dim)
    end
    for i,code in ipairs(P.order) do
        local id=code
        local plan=P:RankPlan(rank,code,50,d)
        local y=309+(i-1)*42
        if field==code then F:Box(10,y,356,41,muted,.45) end
        text(12,y,86,41,code,16,F.accent)
        text(101,y,86,41,span(P:RankPlan(rank,code,100,d,plan)),16,win)
        text(190,y,86,41,span(plan),16,F.fg)
        text(279,y,86,41,span(P:RankPlan(rank,code,0,d,plan)),16,loss)
        F:Button(10,y,356,41,"",function() field,compare=id,false reset() end,false)
    end
    tip(510,"Recent iPeel log  ·  ~ includes assumed gains.",
        "Alterac Valley needs measured rank points.")
    F:Button(4,572,368,47,"Back to session pace",function() compare=false F:Refresh() end)
end

local function rankView(d,rank)
    local p=forecast(d,rank)
    glass(105,136)
    emblem(12,321,118,39,lemon)
    text(18,114,338,22,rank and rankTitle(rank.level) or P.L("PvP Rank"),15,cloud,"LEFT",true)
    text(18,140,300,34,destination(rank),21,lemon,"LEFT",true)
    bar(18,181,340,10,progress(rank),"597698",lemon)
    local left=rank and not rank.maxed and P.L("%s RP left"):format(num(rank.remaining)) or ""
    local totals=rank and not rank.maxed and num(rank.current).." / "..num(rank.threshold).." RP" or (rank and "Complete" or "Data unavailable")
    text(18,199,188,27,totals,16,bright,"LEFT")
    text(207,199,150,27,left,16,cloud,"RIGHT",true)

    local canCompare=p.matches or p.state=="empty" or p.state=="missing" or p.state=="flat"
    if compare and canCompare then scenarios(d,rank) return end
    panel(252,144)
    text(18,261,339,22,"Session pace  ·  "..(field or "All BGs"),16,F.accent,"LEFT")
    text(18,289,340,32,projection(p),p.matches and 23 or 18,nil,"LEFT",p.matches~=nil)
    local sample=p.n==1 and "1 measured game" or num(p.n).." measured games"
    if p.filtered>0 then sample=sample.."  ·  "..num(p.filtered).." excluded by bonus"
    elseif p.playTime then sample=sample.."  ·  ~"..shortTime(p.playTime).." in play" end
    bar(18,326,340,7,p.rate,p.rate and loss or muted,win)
    local record=P.L("No eligible session results")
    if p.rate then
        local tally=outcomes(p.won,p.lost).."  ·  "
        if P.uiLocale=="enUS" or P.uiLocale=="enGB" then record="Played   "..tally..percent(p.rate).." wins"
        else record=tally..P.L("Win rate").." "..percent(p.rate) end
    end
    text(18,338,340,23,record,16,F.fg,"LEFT",true)
    text(18,363,340,24,sample,14,F.dim,"LEFT")
    local function per(n)
        if n then return fmt("%.1f RP",n) end
        return "N/A"
    end
    local function need(n)
        if not n then return "N/A" end
        return "~"..num(n)..(n==1 and " BG" or " BGs")
    end
    panel(407,113)
    for i,a in ipairs({{"All wins",p.gainV,p.allWins,win},{"All losses",p.gainD,p.allLosses,loss}}) do
        local x=18+(i-1)*174
        text(x,416,163,22,a[1],15,a[4])
        text(x,439,163,37,need(a[3]),22)
        text(x,478,163,22,a[2] and per(a[2]).." per game" or "No sample",14,F.dim)
        local peak=max(p.gainV or 0,p.gainD or 0)
        bar(x+10,506,143,4,peak>0 and a[2] and a[2]/peak,muted,a[4])
    end
    local week="Weekly limit unavailable"
    if rank and rank.weekLeft then week=num(rank.weekLeft).." RP left this week" end
    if rank and rank.maxed then week="Max rank" end
    text(8,530,360,22,week.."  ·  "..num(rank and rank.total).." RP total",15)
    if canCompare then
        text(7,551,362,22,"Pace uses matching bonus periods only.",14,F.dim)
        F:Button(4,581,368,44,"Compare rank scenarios",function() compare=true F:Refresh() end,lemon,navy)
    else
        tip(563,"Estimates use matching bonus periods only.",
            "RP measures rank, separate from honor and rep.")
    end
end

local function trends(d)
    local rows=d:Rows(field,source=="Session")
    segment(150,{"K.O.","Deaths","Honor","Rep","RP"},measures[metric][1],function(_,i)
        metric=i F:Refresh()
    end)
    if #rows==0 then
        F:Icon("stats",156,244,64)
        text(6,325,364,35,"No matches in this view",20)
        tip(374,"iPeel needs match logs. Boasts don't count.",
            "Forever provides totals only.")
        F:Button(24,453,328,45,"View Forever totals",function()
            source,page="Forever","Results"
            reset()
        end)
        return
    end
    local key=measures[metric][2]
    offset=min(offset,floor((#rows-1)/8)*8)
    local last=#rows-offset
    local first=max(1,last-7)
    picked=picked and min(last,max(first,picked)) or last
    glass(201,177)
    for j=0,2 do F:Box(17,245+40*j,342,1,cloud,.37) end
    local peak=0
    for i=first,last do peak=max(peak,rows[i][key] or 0) end
    local function selectBar(i)
        picked=i
        F:Refresh()
    end
    for i=first,last do
        local j=i
        local x=12+(i-first)*44
        local v=rows[i][key]
        local won=rows[i].result==1
        local color=won and sea or rose
        local height=v and v>0 and max(3,floor(80*v/peak)) or 0
        if picked==i then F:Box(x,207,44,164,cloud,.16) end
        if height>0 then F:Box(x+10,325-height,24,height,color)
        else F:Box(x+9,323,26,2,v and color or cloud) end
        text(x+1,300-height,42,22,v and num(v) or "?",14,bright)
        F:Box(x+5,333,34,26,navy,.85)
        text(x+1,335,42,22,P.L(won and "W" or "L"),15,color,nil,true)
        if picked==i then F:Box(x+6,361,32,4,lemon) end
        F:Button(x,207,44,164,"",function() selectBar(j) end,false)
    end
    local row=rows[picked]
    local when=row.ended and F:Read(date,"%b %d   %H:%M",row.ended)
    panel(389,147)
    text(14,394,197,26,P.mapNames[row.code],17,nil,"LEFT")
    text(211,394,148,26,when or "No date",14,F.dim,"RIGHT")
    text(14,423,345,22,(row.result==1 and "Win" or row.rawResult==2 and "Loss (draw)" or "Loss")..
        "  ·  "..shortTime(row.seconds).."  ·  "..num(row.hk).." honorable kills",15,F.dim,"LEFT")
    for i,item in ipairs(measures) do
        metricCell(11+(i-1)*71,459,68,item[1],num(row[item[2]]),i==metric and F.accent)
    end
    local function step(delta)
        offset=offset+delta
        picked=nil
        F:Refresh()
    end
    if first>1 then pill(4,547,94,41,"Older",function() step(8) end) end
    text(98,547,180,41,P.L("%s of %s"):format(first.."-"..last,#rows),16,nil,nil,true)
    if offset>0 then pill(278,547,94,41,"Newer",function() step(-8) end) end
    text(5,599,366,23,"Tap a bar for details. A ? means no reading.",14,F.dim)
end

local function maps(d)
    for i,code in ipairs(P.order) do
        local id=code
        local s=stats(d,code)
        local y=151+(i-1)*77
        panel(y,69)
        if field==code then F:Box(7,y+9,4,51,F.accent) end
        landscape(code,15,y+7,50,55)
        text(74,y+3,176,25,P.mapNames[code],17,field==code and F.accent or F.fg,"LEFT")
        text(252,y+3,104,25,percent(s.wr),17,win,"RIGHT")
        local played=P.L("%s played"):format(num(s.n))
        text(74,y+26,197,23,played.."  ·  "..outcomes(s.w,s.l),15,F.dim,"LEFT",true)
        text(271,y+26,85,23,num(s.k).." K.O.",15,F.dim,"RIGHT")
        bar(74,y+53,282,6,s.wr,s.wr and loss or muted,win)
        F:Button(4,y,368,69,"",function() field=field~=id and id or nil reset() end,false)
    end
    local s=stats(d,field)
    panel(467,127)
    text(18,475,340,24,(field or "All BGs").."   /   "..(source=="Forever" and "Character objectives" or "Performance"),
        16,F.accent,"LEFT")
    if source=="Forever" and field then
        local labels=P.objectiveLabels[field]
        for i,key in ipairs(labels) do
            local y=500+(i-1)*27
            text(18,y,227,25,key,16,nil,"LEFT")
            text(251,y,105,25,num(s.objectives and s.objectives[i]),17,win,"RIGHT")
        end
    elseif source=="Forever" then
        metricCell(16,514,103,"Honorable",num(s.hk))
        metricCell(130,514,103,"Deaths",num(s.d))
        metricCell(244,514,103,"K/D",kd(s))
    else
        for i,m in ipairs({{"Best K.O.",num(s.max)},{"Win streak",num(s.best)},{"Honor/h",num(s.hour)}}) do
            metricCell(16+(i-1)*114,503,105,m[1],m[2])
        end
        local played=P.L("%s played"):format(shortTime(s.seconds))
        local label=(P.uiLocale=="enUS" or P.uiLocale=="enGB") and "honorable kills" or P.L("HKs")
        text(14,562,348,22,played.."   ·   "..num(s.hk).." "..label,15,F.dim,nil,true)
    end
    text(7,606,362,22,source=="Forever" and "Tap a field for its objectives." or "Tap a field to filter all pages.",15,F.dim)
end

local function visible()
    return F.active and F.mode=="awake" and F.app=="stats" and not F.cover:IsShown()
end
local function sample()
    native=P:ReadCharacterStats()
    sampled,dirty,due=true,false,nil
end
F:Init(function()
    local watcher=CreateFrame("Frame")
    for _,event in ipairs({"PLAYER_ENTERING_WORLD","CRITERIA_UPDATE","MAJOR_FACTION_RENOWN_LEVEL_CHANGED"}) do
        pcall(watcher.RegisterEvent,watcher,event)
    end
    watcher:SetScript("OnEvent",function()
        dirty=true
        if visible() then due=due or GetTime()+.6 end
    end)
end)
F:Tick(function(_,now)
    if not visible() then
        sampled,due=false,nil
        return
    end
    if revision~=P:Dashboard().revision then
        dirty=true
        due=due or now+.6
    end
    if due and now>=due and not F.current then F:Refresh() end
end)
F:Register("stats",function()
    F:Title("PvP Stats")
    tone()
    local d=P:Dashboard()
    if not sampled or dirty then sample() end
    revision=d.revision
    if not source then
        source=d:Stats(nil,true).n>0 and "Session" or native and native.all.n and native.all.n>0 and "Forever" or "iPeel"
    end
    segment(5,tabs,page,function(name)
        page,compare=name,false
        if page=="Trends" and source=="Forever" then source="iPeel" end
        reset()
    end)
    segment(53,short,field or "All",function(name)
        field,compare=name~="All" and name or nil,false
        reset()
    end)
    if page=="Rank" then
        rankView(d,P:ReadRank())
        return
    end
    segment(101,page=="Trends" and {"Session","iPeel"} or sources,source,function(name)
        if name=="Forever" then sample() end
        source=name
        reset()
    end)
    if page=="Maps" then maps(d)
    elseif page=="Trends" then trends(d)
    else results(d,P:ReadRank()) end
end)
