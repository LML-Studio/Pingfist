-- Factions is the phone's field guide. The same ledger powers the tablet.
-- The goal, opened card, inspected bar and scenario are local view state.
local _,P=...
local F=P.Phone
local min,max,floor,ceil=math.min,math.max,math.floor,math.ceil
local ranks={"Hated","Hostile","Unfriendly","Neutral","Friendly","Honored","Revered","Exalted"}
local scenes={WSG=6,AB=3,DS=1,AV=10}
local highlights={WSG="ffca6a",AB="98edb1",DS="69edec",AV="a4cbff"}
local pages={"Progress","Forecast","History"}
local pace={"Wins only","My pace","Losses only"}
local goal,field,tab,scenario,older,picked=1,"AB",1,2,0,nil
local inspected=false
local light,good,poor,neutral,track
local due,revision,known,horde,milestone
local limits={0,3000,9000,21000,42000}
local function theme()
    light=F.db.theme=="Light"
    good=light and "00644c" or "6bf0c5"
    poor=light and "aa3251" or "ff9fb2"
    neutral=light and "87560b" or "ffd580"
    track=light and "a4bbd4" or "506480"
end
local function num(v)
    if not v then return "N/A" end
    if v<1000 then return tostring(v) end
    return num(floor(v/1000))..","..string.format("%03d",v%1000)
end
local function rate(n)
    if n==nil then return "N/A" end
    if n==0 or n==1 then return n==0 and "0%" or "100%" end
    if n<.01 then return "<1%" end
    if n>.99 then return ">99%" end
    return floor(n*100+.5).."%"
end
local function duration(seconds)
    if not seconds then return "N/A" end
    if seconds>=3600 then return floor(seconds/3600).."h "..(floor(seconds/60)%60).."m" end
    return string.format("%d:%02d",floor(seconds/60),seconds%60)
end
local function average(v)
    if not v then return "N/A" end
    return v==floor(v) and num(v) or string.format("%.1f",v)
end
local function games(n)
    if not n then return "N/A" end
    if n==0 then return "Done" end
    return "~"..(n==1 and "1 "..P.L("BG") or P.L("%s BGs"):format(num(n)))
end
local function english()
    return P.uiLocale=="enUS" or P.uiLocale=="enGB"
end
local function measured(n,total)
    local count=P.L("%s of %s"):format(n,total)
    if english() then return count.." measured" end
    return P.L("Measured").."  ·  "..count
end
local function prediction(points,sum,n)
    if points==0 then return 0 end
    if points and sum>0 and n>0 then return ceil(points*n/sum) end
end

-- Gains are faction specific. A missing delta is a gap, while an observed
-- zero contributes to the denominator. Use integer sums until the last step.
function F:FactionSnapshot(code,withRows)
    local d=P:Dashboard()
    local s=d:Rep(code)
    s.code=code
    if s.rank then
        s.standing=ranks[s.rank]
        s.nextRank=ranks[s.rank+1] or ranks[8]
        s.toNext=min(s.remaining,max(0,s.total-s.current))
        s.progress=s.remaining==0 and 1 or min(1,s.current/s.total)
    end
    s.plans={}
    for i,stats in ipairs({{s.sumV,s.w,s.v},{s.sum,s.n,s.mixed},{s.sumD,s.l,s.d}}) do
        s.plans[i]={n=stats[2],gain=stats[2]>0 and stats[1]/stats[2] or nil,
            next=prediction(s.toNext,stats[1],stats[2]),exalted=stats[3],timed=0,seconds=0}
    end
    if not withRows then return s end
    local rows=d:Rows(code)
    local id=P:GetReputationID(code)
    s.rows={}
    -- Ledger:Rep uses the last 20 results for this field. Keep inaccessible
    -- entries in the chart so its count always matches the reported sample.
    for i=#rows,#rows-s.played+1,-1 do
        local item=rows[i]
        if item.rep then id=id or item.repID end
        local other=item.rep and item.repID and item.repID~=id
        if item.rep and item.seconds and not other then
            for _,index in ipairs({2,item.result==1 and 1 or 3}) do
                local plan=s.plans[index]
                plan.timed=plan.timed+1
                plan.seconds=plan.seconds+item.seconds
            end
        end
        s.rows[#s.rows+1]={gain=not other and item.rep or nil,other=other,win=item.result==1,
            draw=item.rawResult==2,seconds=item.seconds,ended=item.ended}
    end
    return s
end

local function text(x,y,w,h,caption,size,color,align,raw)
    return F:Text(x,y,w,h,tostring(caption),size,color,align or "LEFT",raw)
end
local function middle(x,y,w,h,caption,size,color,raw)
    return text(x,y,w,h,caption,size,color,"CENTER",raw)
end
local function segments(y,labels,current,select)
    local width=372/#labels
    for i,caption in ipairs(labels) do
        local on=caption==current or i==current
        F:Button(4+(i-1)*width,y,width-4,39,caption,function() select(i,caption) end,
            on and "175cba" or F.card,on and "ffffff" or F.fg,16)
    end
end
-- Split round caps from the flat center. Stretching a single phone button
-- across a thin chart makes its corners look chipped at reduced scale.
local function pill(x,y,w,h,c)
    local function portion(left,width,u,v)
        local t=F:Image(left,y,width,h,F.path.."Dot.tga")
        t:SetVertexColor(P.rgb(c))
        t:SetTexCoord(u,v,0,1)
    end
    local cap=min(w,h)*.5
    portion(x,cap,0,.5)
    if w>h then portion(x+cap,w-h,.49,.51) end
    portion(x+w-cap,cap,.5,1)
end
local function bar(x,y,w,h,value,tint,background)
    pill(x,y,w,h,background or track)
    if value and value>0 then pill(x,y,max(2,min(w,floor(w*value+.5))),h,tint) end
end
local function landscape(s,y,detail)
    local code=s.code
    local c=highlights[code]
    -- Background art stays behind the gradient and the live labels. Separate
    -- UVs cut the outer corners to the phone's light or midnight surface.
    local view=F:Box(153,y,219,114,"ffffff")
    view:SetTexture(P.media.."Atlas\\"..code..scenes[code]..".tga")
    view:SetTexCoord(.02,.98,0,1)
    local shade=F:Image(4,y,368,114,P.media.."Factions\\Veil.tga")
    local top=light and .5 or 0
    shade:SetTexCoord(0,1,top+.5/128,top+63.5/128)
    local function line(x,v,w,h,caption,n,color,align,raw)
        return text(x,y+v,w,h,caption,n,color or "ffffff",align,raw)
    end
    line(18,7,217,27,P.mapNames[code],20)
    local name=line(18,34,214,23,s.name or P.L("Faction unavailable"),15,"edf6ff",nil,true)
    name:SetShadowColor(0,0,0,.78)
    name:SetShadowOffset(0,-1)
    if detail then
        line(18,74,135,30,s.standing or "No standing",18,c)
        local rep=s.remaining and (s.remaining==0 and "Goal reached" or num(s.current).." / "..num(s.total).." rep") or "No reading"
        line(152,74,205,30,rep,17,"ffffff","RIGHT")
        return
    end
    local plan=s.plans[2]
    local points=goal==1 and s.toNext or s.remaining
    local estimate=goal==1 and plan.next or plan.exalted
    local status=P.L(s.standing or "No standing")
    if points and points>0 then status=status.."   ·   "..P.L("%s rep left"):format(num(points)) end
    local progress=goal==1 and s.progress or s.remaining and max(0,1-s.remaining/42000)
    local value=estimate and games(estimate) or not s.remaining and "View" or plan.n==0 and rate(progress) or "No gain"
    line(18,62,210,29,status,16,"ffffff",nil,true)
    line(229,60,128,31,value,(estimate or progress and plan.n==0) and 21 or 15,c,"RIGHT")
    bar(18,y+96,340,6,progress,c,"42556b")
end

local function choose(i)
    field,scenario,older,picked,milestone=P.order[i],2,0,nil,nil
    F:Refresh()
end
local function showPage(i)
    tab,older,picked,milestone=i,0,nil,nil
    F:Refresh()
end
local function openCard(i)
    inspected=true
    field,tab,scenario,older,picked=P.order[i],1,2,0,nil
    milestone=nil
    F:Open("factionDetail")
end
local function swipe(dx,dy)
    if math.abs(dx)<45 or math.abs(dx)<=math.abs(dy) then return end
    for i,code in ipairs(P.order) do
        if code==field then return choose((i-1+(dx<0 and 1 or -1))%#P.order+1) end
    end
end
local function observed()
    local current=P:Dashboard().revision
    if revision~=current then picked=nil end
    due,revision=nil,current
    known,horde=P.teamKnown,P.horde
end
function F:DrawFactions(report)
    self:Title("Factions")
    observed()
    theme()
    segments(4,{"Next standing","Exalted"},goal,function(i) goal=i F:Refresh() end)
    local gamesKnown,reading=false,false
    for i,code in ipairs(P.order) do
        local y=54+124*(i-1)
        local s=self:FactionSnapshot(code)
        if s.n>0 then gamesKnown=true end
        if s.remaining then reading=true end
        landscape(s,y)
        self:Button(4,y,368,114,"",function() openCard(i) end,false)
    end
    local tip=not reading and "Open a field to check logged games."
        or gamesKnown and "Tap a field for gains and estimates." or "Play a full BG to measure your pace."
    middle(5,546,366,29,tip,15,self.dim)
    self:Button(4,582,368,50,"Open full PvP report",function()
        -- A new tablet carries the last field across. Leave an existing or
        -- minimized report untouched, including a forecast with a custom pace.
        local l=P.lobby
        if not (P.mapCode or P.activeBattlefield or P.invited) and l and not l:IsShown() and not l.mini:IsShown() then
            l.page,l.rep,l.goal="rep",inspected and field or nil,nil
            l.returnApp="reputation"
        end
        report()
    end,"195fbb","ffffff",17)
end

-- The report's antialiased ring quarters are also used on the phone.
local function arc(x,y,r,percent,c)
    for q=0,3 do
        local n=min(25,percent-q*25)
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
local function hint(s)
    if not s.remaining then return "Standing unavailable from Forever" end
    if s.remaining==0 then return "Exalted! They wave first now." end
    if s.n==0 then
        return s.played>0 and "No matching rep readings in this sample." or "Finish a BG with readable reputation."
    end
    if s.sum==0 then return "0 rep measured. Tough crowd." end
    if english() then return s.n.." of "..s.played.." BGs measured   ·   "..average(s.gain).." rep / BG" end
    return measured(s.n,s.played).."   ·   "..P.L("Rep per BG").."  "..average(s.gain)
end
local function progress(s)
    local target=s.remaining and (goal==1 and s.nextRank or "Exalted")
    local fraction=goal==1 and s.progress or s.remaining and max(0,1-s.remaining/42000)
    local needed=goal==1 and s.toNext or s.remaining
    local plan=s.plans[2]
    local count=goal==1 and plan.next or plan.exalted
    if milestone and s.remaining then
        local limit=limits[milestone+1]
        target=ranks[milestone+4]
        needed=max(0,s.remaining-(42000-limit))
        fraction=max(0,1-needed/limit)
        count=prediction(needed,s.sum,s.n)
    end
    local complete=s.remaining==0 and not milestone
    F:Box(4,225,368,160)
    arc(19,240,65,100,track)
    if fraction then arc(19,240,65,min(fraction==1 and 100 or 99,floor(fraction*100+.5)),good) end
    middle(39,275,90,33,rate(fraction),22,good)
    middle(39,305,90,26,not milestone and goal==1 and "This tier" or "Overall",14)
    local label=complete and P.L("EXALTED") or target and (english() and "To " or "")..P.L(target) or P.L("No standing")
    text(168,237,186,26,label,17,good,nil,true)
    text(168,265,188,39,complete and "Complete" or games(count),28)
    text(168,306,186,26,needed and P.L("%s rep left"):format(num(needed)) or P.L("Waiting for data"),16,F.dim,nil,true)
    if s.remaining then
        text(168,337,185,26,milestone and "Reset goal" or "Change goal",15,F.accent)
        F:Button(4,225,368,160,"",function()
            if milestone then milestone=nil else goal=3-goal end
            F:Refresh()
        end,false)
    end
    text(12,397,219,25,"Road to Exalted",18)
    text(226,397,138,25,"Rep left",14,F.dim,"RIGHT")
    -- The scale starts at Neutral. Negative standings retain their full
    -- deficit in each destination rather than showing a positive percentage.
    for i=1,4 do
        local threshold=limits[i+1]
        local y=428+(i-1)*38
        local left=s.remaining and max(0,s.remaining-(42000-threshold))
        local on=left==0
        local fill=left and max(0,1-left/(threshold-limits[i]))
        if left then
            if milestone==i then F:Box(4,y-4,368,35,F.card) end
            F:Button(4,y-4,368,35,"",function()
                if milestone==i then milestone=nil else milestone=i end
                F:Refresh()
            end,false)
        end
        text(13,y,102,26,ranks[4+i],15,on and good or F.fg)
        bar(118,y+10,149,7,fill,on and good or neutral)
        text(275,y,88,26,on and "Done" or num(left),16,on and good or F.fg,"RIGHT")
    end
    middle(5,585,366,24,hint(s),15,F.dim)
    if s.remaining and s.remaining>0 then
        middle(5,610,366,21,"Tap a standing to size up the grind.",14,F.dim)
    end
end

local function forecast(s)
    local plan=s.plans[scenario]
    local c=scenario==1 and good or scenario==2 and neutral or poor
    local active=s.remaining and s.remaining>0
    local target=active and s.nextRank or "Next standing"
    local function summary(x,name,left,count)
        F:Box(x,226,180,117)
        local timed=count and count>0 and plan.timed>0
        middle(x+6,233,168,23,name,16,c)
        middle(x+6,timed and 254 or 264,168,35,games(count),24)
        middle(x+6,timed and 287 or 303,168,25,left and P.L("%s rep left"):format(num(left)) or P.L("No reading"),15,F.dim,true)
        if timed then
            local total=ceil(count*plan.seconds/plan.timed)
            middle(x+6,311,168,21,"~"..duration(total).." in BGs",14,F.dim)
        end
    end
    if s.rank and s.rank>=7 then
        summary(4,"Exalted",s.remaining,plan.exalted)
        F:Box(192,226,180,117)
        middle(198,233,168,23,"Rep per BG",16,c)
        middle(198,264,168,35,average(plan.gain),24)
        middle(198,303,168,25,P.L("%d measured"):format(plan.n),15,F.dim,true)
    else
        summary(4,target,s.toNext,plan.next)
        summary(192,"Exalted",s.remaining,plan.exalted)
    end
    segments(354,pace,scenario,function(i) scenario=i F:Refresh() end)
    local best=max(s.gainV or 0,s.gainD or 0)
    text(14,406,173,26,"Rep per BG",17)
    text(189,406,173,26,"Sample",15,F.dim,"RIGHT")
    for i,row in ipairs(s.plans) do
        local y=440+(i-1)*40
        local ink=i==1 and good or i==2 and neutral or poor
        local fraction=row.gain and best>0 and row.gain/best or nil
        local label=i==1 and "Wins" or i==3 and "Losses" or pace[i]
        text(14,y,75,27,label,15,scenario==i and ink or F.dim)
        bar(90,y+9,148,9,fraction,ink)
        text(240,y,77,27,average(row.gain),16,ink,"RIGHT")
        text(321,y,41,27,row.n,16,nil,"RIGHT")
        F:Button(4,y-5,368,38,"",function() scenario=i F:Refresh() end,false)
    end
    local message=hint(s)
    if active and not plan.gain then
        if scenario==1 then message="Need a win with readable gains."
        elseif scenario==3 then message="Need a loss with rep data. Don't volunteer." end
    elseif active and plan.gain==0 then message="This pace earns no reputation."
    elseif active and plan.timed>0 then
        message=plan.timed.." timed   ·   "..duration(ceil(plan.seconds/plan.timed)).." per BG, queue excluded"
    end
    middle(5,566,366,26,message,16,F.dim)
    middle(5,595,366,25,measured(s.n,s.played).." · "..P.L("Draws count as losses")..".",14,F.dim,true)
end

local function history(s)
    local n=#s.rows
    if n==0 then
        F:Icon("reputation",150,297,76)
        middle(12,393,352,34,"No games logged here yet",21)
        middle(6,436,364,28,"Your last 20 BGs. Even the ugly ones.",16,F.dim)
        return
    end
    older=min(older,floor((n-1)/8)*8)
    local count=min(8,n-older)
    local high=0
    for _,row in ipairs(s.rows) do high=max(high,row.gain or 0) end
    local index=picked and picked>older and picked<=older+count and picked or older+1
    local row=s.rows[index]
    local function pick(i) picked=i F:Refresh() end
    local function page(by)
        older=older+by
        picked=nil
        F:Refresh()
    end
    text(12,226,170,25,"Reputation earned",17)
    text(183,226,181,25,measured(s.n,n),15,F.dim,"RIGHT",true)
    F:Box(4,260,368,149)
    for j=1,count do
        local i=older+count+1-j
        local r=s.rows[i]
        local x=10+(8-count)*22+(j-1)*44
        local ink=r.win and good or poor
        local h=r.gain and high>0 and max(3,84*r.gain/high) or 3
        if i==index then F:Box(x,267,42,135,light and "b7d2ee" or "41597a") end
        if r.gain then
            F:Box(x+11,375-h,20,h,ink)
            middle(x+1,353-h,40,20,num(r.gain),13,ink)
        else
            middle(x,320,42,22,"?",17,F.dim)
        end
        middle(x,377,42,23,P.L(r.win and "W" or "L"),14,ink,true)
        F:Button(x,265,42,140,"",function() pick(i) end,false)
    end
    if older+count<n then F:Button(4,418,88,38,"Older",function() page(8) end) end
    local sep=english() and " to " or "-"
    local range=(n-older-count+1)..sep..(n-older)
    middle(96,421,184,30,P.L("%s of %s"):format(range,n),15,F.dim,true)
    if older>0 then F:Button(284,418,88,38,"Newer",function() page(-8) end) end
    F:Box(4,469,368,117)
    text(18,481,142,25,row.draw and "Draw (loss)" or row.win and "Victory" or "Defeat",18,row.win and good or poor)
    local stamp=row.ended and F:Read(date,"%d %b, %H:%M",row.ended) or "No date"
    text(163,481,194,25,stamp,16,F.dim,"RIGHT")
    text(18,520,208,42,row.gain and "+"..num(row.gain).." rep" or row.other and "Other faction" or "Gain unknown",24)
    text(224,524,132,33,duration(row.seconds),18,nil,"RIGHT")
    middle(5,596,366,26,"Tap a result.  ? = no matching reading",15,F.dim)
end

F:Register("factionDetail",function()
    observed()
    theme()
    F:Title("Faction details",function() F:Open("reputation") end)
    segments(4,P.order,field,choose)
    local s=F:FactionSnapshot(field,tab~=1)
    landscape(s,54,true)
    local hero=F:Button(4,54,368,114,"",function() showPage(tab%3+1) end,false)
    F:Swipe(hero,swipe)
    segments(177,pages,tab,showPage)
    if tab==1 then progress(s)
    elseif tab==2 then forecast(s)
    else history(s) end
end)

-- Redraw on a real change only. A burst of reputation awards should not
-- cause per-frame history scans or move the selection under a held key.
local function visible()
    return F.active and F.mode=="awake" and (F.app=="reputation" or F.app=="factionDetail")
        and not F.cover:IsShown()
end
F:Init(function()
    local watch=CreateFrame("Frame")
    for _,event in ipairs({"UPDATE_FACTION","PLAYER_ENTERING_WORLD"}) do
        pcall(watch.RegisterEvent,watch,event)
    end
    watch:SetScript("OnEvent",function()
        if visible() then due=due or GetTime()+.5 end
    end)
end)
F:Tick(function(_,now)
    if not visible() then due=nil return end
    if P:Dashboard().revision~=revision or P.horde~=horde or P.teamKnown~=known then
        due=due or now+.5
    end
    if due and now>=due and not F.current then F:Refresh() end
end)
