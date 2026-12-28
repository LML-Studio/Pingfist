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
local function text(x,y,w,h,str,size,color,align)
    local f=F:Text(x,y,w,h,str,size,color,align or "CENTER")
    f:SetWordWrap(false)
    if f.GetUnboundedStringWidth then
        local width=f:GetUnboundedStringWidth()
        if width>w then f:SetFont(STANDARD_TEXT_FONT or P.font,max(12,floor(size*w/width)),"") end
    end
    return f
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
    return F:Button(x,y,w,h,name,fn,on and "1963bf" or F.card,on and "ffffff" or F.fg,15)
end
local function segment(y,labels,current,select)
    local gap=4
    local w=(368-(#labels-1)*gap)/#labels
    if y==101 then F:Box(4,y,368,39,F.card,.7) end
    for i,name in ipairs(labels) do
        local x=4+(i-1)*(w+gap)
        local function press() select(name,i) end
        if labels==tabs then
            F:Button(x,y,w,39,name,press,false,name==current and F.accent or F.dim,17)
            if name==current then F:Box(x+7,y+37,w-14,3,F.accent) end
        elseif y==101 then
            F:Button(x,y,w,39,name,press,name==current and "1963bf",name==current and "ffffff" or F.fg,15)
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
    F:Dock()
    P:ShowLobby()
end
local function stats(d,code)
    if source=="Forever" then return native and native[code or "all"] or {} end
    return d:Stats(code,source=="Session")
end
local function rankTitle(level)
    local title="Rank "..level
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
    if not rank then return "Rank unavailable" end
    if rank.maxed then return "Max rank  ·  "..rank.level end
    return "Next  ·  "..rankTitle(rank.level+1)
end
local function progress(rank)
    if not rank then return end
    if rank.maxed then return 1 end
    if rank.threshold>0 then return rank.current/rank.threshold end
end
local function split(s)
    return "~"..num(s.matches)..(s.matches==1 and " BG" or " BGs").."   /   "..num(s.wins).." W  ·  "..num(s.losses).." L"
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
    flat="No rank points gained at this pace",
    max="Maximum rank reached",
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
    panel(150,155)
    local rate=s.wr
    if rate and lossRate then rate=1-rate end
    local principal=lossRate and loss or win
    arc(18,165,62,100,rate and (lossRate and win or loss) or muted)
    if rate then arc(18,165,62,floor(rate*100+.5),principal) end
    text(36,200,88,34,percent(rate),23,rate and principal or F.dim)
    text(34,233,92,21,lossRate and "Loss rate" or "Win rate",14)
    text(163,162,192,22,field and P.mapNames[field] or "All battlegrounds",16,F.dim,"LEFT")
    text(163,187,192,39,s.n and num(s.n).." played" or "Unavailable",27,nil,"LEFT")
    text(163,232,90,24,num(s.w).." W",19,win,"LEFT")
    text(259,232,95,24,num(s.l).." L",19,loss,"LEFT")
    text(163,269,195,22,rate and "Tap to flip the chart" or s.n==0 and "No finished games" or "No outcome data",14,F.dim,"LEFT")
    if rate then
        F:Button(4,150,368,155,"",function() lossRate=not lossRate F:Refresh() end,false)
    end
    panel(316,68)
    local list={{"K.O.",num(s.k)},{"Deaths",num(s.d)},{"K/D",kd(s)},{"HKs",num(s.hk)}}
    if source~="Forever" then
        if detail then
            list={{"HKs",num(s.hk)},{"Rep",num(s.rep)},{"Duration",shortTime(s.seconds)},{"Honor/h",num(s.hour)}}
        else list[4]={"Honor",num(s.honor)} end
        F:Button(4,316,368,68,"",function() detail=not detail F:Refresh() end,false)
        F:Box(173,377,13,3,detail and muted or F.accent)
        F:Box(190,377,13,3,detail and F.accent or muted)
    end
    for i,m in ipairs(list) do metricCell(10+(i-1)*90,324,86,m[1],m[2]) end
    panel(395,114)
    text(18,404,341,26,destination(rank),19,gold,"LEFT")
    text(18,434,340,24,rank and not rank.maxed and num(rank.remaining).." RP left" or "PvP rank",16,nil,"LEFT")
    text(196,434,159,24,"View rank  >",15,F.accent,"RIGHT")
    bar(18,464,340,8,progress(rank),muted,gold)
    local sPlan=forecast(d,rank)
    text(18,477,340,25,(sPlan.matches and "Session   " or "")..projection(sPlan),15,F.fg,"LEFT")
    F:Button(4,395,368,114,"",function() page,compare="Rank",false reset() end,false)
    local a=source=="Session" and "This session since login or reset" or
        source=="iPeel" and "All results logged by this character" or
        "Forever counters  ·  "..(native and native.coverage or 0).."/4 complete fields"
    tip(522,a,"Draws count as losses. N/A means unavailable.")
    F:Button(4,579,368,46,"Open full PvP report",showFull,"165bb5","ffffff")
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
    panel(105,136)
    text(18,114,338,22,rank and rankTitle(rank.level) or "PvP Rank",15,F.dim,"LEFT")
    text(18,140,338,34,destination(rank),21,gold,"LEFT")
    bar(18,181,340,10,progress(rank),muted,gold)
    local left=rank and not rank.maxed and num(rank.remaining).." RP left" or ""
    local totals=rank and not rank.maxed and num(rank.current).." / "..num(rank.threshold).." RP" or (rank and "Complete" or "Data unavailable")
    text(18,199,188,27,totals,16,nil,"LEFT")
    text(207,199,150,27,left,16,F.dim,"RIGHT")

    local canCompare=p.matches or p.state=="empty" or p.state=="missing" or p.state=="flat"
    if compare and canCompare then scenarios(d,rank) return end
    panel(252,144)
    text(18,261,339,22,"Session pace  ·  "..(field or "All BGs"),16,F.accent,"LEFT")
    text(18,289,340,32,projection(p),p.matches and 23 or 18,nil,"LEFT")
    local sample=p.n==1 and "1 measured game" or num(p.n).." measured games"
    if p.filtered>0 then sample=sample.."  ·  "..num(p.filtered).." excluded by bonus"
    elseif p.playTime then sample=sample.."  ·  ~"..shortTime(p.playTime).." in play" end
    text(18,328,340,23,p.rate and "Played   "..num(p.won).." W  ·  "..num(p.lost).." L  ·  "..percent(p.rate).." wins"
        or "No eligible session results",16,F.fg,"LEFT")
    text(18,358,340,24,sample,14,F.dim,"LEFT")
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
    end
    local week="Weekly limit unavailable"
    if rank and rank.weekLeft then week=num(rank.weekLeft).." RP left this week" end
    if rank and rank.maxed then week="Max rank" end
    text(8,530,360,22,week.."  ·  "..num(rank and rank.total).." RP total",15)
    if canCompare then
        text(7,551,362,22,"Pace uses matching bonus periods only.",14,F.dim)
        F:Button(4,581,368,44,"Compare rank scenarios",function() compare=true F:Refresh() end,"165bb5","ffffff")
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
        tip(374,"Trends need individual results logged by iPeel.",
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
    panel(201,177)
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
        local color=won and win or loss
        local height=v and v>0 and max(3,floor(80*v/peak)) or 0
        if picked==i then F:Box(x,207,44,164,muted,.52) end
        if height>0 then F:Box(x+10,325-height,24,height,color)
        else F:Box(x+9,323,26,2,v and color or F.dim) end
        text(x+1,300-height,42,22,v and num(v) or "?",14)
        text(x+1,335,42,22,won and "W" or "L",15,color)
        if picked==i then F:Box(x+6,361,32,4,F.accent) end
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
    text(98,547,180,41,first.."-"..last.." of "..#rows,16)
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
        text(20,y+3,232,25,P.mapNames[code],17,field==code and F.accent or F.fg,"LEFT")
        text(252,y+3,104,25,percent(s.wr),17,win,"RIGHT")
        text(20,y+26,238,23,num(s.n).." played  ·  "..num(s.w).." W  ·  "..num(s.l).." L",15,F.dim,"LEFT")
        text(258,y+26,98,23,num(s.k).." K.O.",15,F.dim,"RIGHT")
        bar(20,y+53,336,6,s.wr,s.wr and loss or muted,win)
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
        text(14,562,348,22,shortTime(s.seconds).." played   ·   "..num(s.hk).." honorable kills",15,F.dim)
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
