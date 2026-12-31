-- EQuestFax is a private, fictional report on public Forever standings.
-- No new saved data. Match history stays in the shared dashboard ledger.
local _,P=...
local F=P.Phone
local min,max,floor,ceil=math.min,math.max,math.floor,math.ceil
local ranks={"Hated","Hostile","Unfriendly","Neutral","Friendly","Honored","Revered","Exalted"}
local scenes={WSG=6,AB=3,DS=1,AV=10}
local highlights={WSG="ffca6a",AB="98edb1",DS="69edec",AV="a4cbff"}
local pages={"Progress","Forecast","History"}
local pace={"Wins only","My pace","Losses only"}
local goal,field,tab,scenario,older,picked=1,"AB",1,2,0,nil
local inspected,fromFile=false,false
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

-- Read only the public list and the specific factions identified by the
-- client or our current team. Never unfold a category or change tracking.
local thresholds={-42000,-6000,-3000,0,3000,9000,21000,42000}
local function canonical(row)
    local rank=row.rank
    return rank==8 and row.atCap or row.value and row.value-row.current==thresholds[rank]
        and row.value-row.current+row.total==thresholds[rank+1] and row.current<row.total
end
local function credit(points,rated)
    if rated>0 then return 300+floor(550*points/(7*rated)+.5) end
end
do
    local function readable(v)
        return (not issecretvalue or not issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v))
    end
    local function accessible(t)
        return readable(t) and type(t)=="table" and (not canaccesstable or canaccesstable(t))
    end
    local function integer(v,lo,hi)
        return readable(v) and type(v)=="number" and v>=lo and v<=hi and v==floor(v)
    end
    local function method(key)
        if accessible(C_Reputation) then return C_Reputation[key] end
    end
    local function native(key,legacy)
        local fn=F:Read(method,key)
        if type(fn)=="function" then return fn,false end
        if readable(legacy) and type(legacy)=="function" then return legacy,true end
    end
    local function legacyRow(fn,index)
        local name,description,rank,lo,hi,value,_,_,header,collapsed,rep,_,_,id,bonus=fn(index)
        return {name=name,description=description,reaction=rank,currentReactionThreshold=lo,
            nextReactionThreshold=hi,currentStanding=value,isHeader=header,isCollapsed=collapsed,
            isHeaderWithRep=rep,factionID=id,hasBonusRepGain=bonus}
    end
    local function watched()
        local name,rank,lo,hi,value,id=GetWatchedFactionInfo()
        return {name=name,reaction=rank,currentReactionThreshold=lo,nextReactionThreshold=hi,
            currentStanding=value,factionID=id}
    end
    -- Run inside F:Read so a refused method or table field cannot interrupt
    -- other rows. A plain category is a valid skip. A failed read is a gap.
    local function readRow(fn,legacy,index,expected)
        if not fn then return end
        local t
        if legacy then t=legacyRow(fn,index)
        elseif index then t=fn(index)
        else t=fn() end
        if not accessible(t) then return end
        local header,fold,has=t.isHeader,t.isCollapsed,t.isHeaderWithRep
        if not readable(header) or not readable(fold) or not readable(has) then return end
        if has==nil then has=t.hasRep end
        if not readable(has) then return end
        local collapsed=(header==true or header==1) and (fold==true or fold==1)
        if header and header~=0 and has~=true and has~=1 then return false,collapsed end
        local id,name=t.factionID,t.name
        if not readable(id) then return end
        if id==0 then id=nil end
        if (id~=nil and not integer(id,1,2147483647)) or (expected and id~=expected) then return end
        local hidden,visible,known=t.isHidden,t.isVisible,t.isDiscovered
        if not readable(hidden) or not readable(visible) or not readable(known)
            or hidden or visible==false or known==false then return nil,collapsed,id end
        -- Windows locale classes can treat UTF-8 continuation bytes as
        -- controls. Reject ASCII control bytes and texture escapes only.
        if not readable(name) or type(name)~="string" or #name>512 or name:find("[%z\1-\31\127|]")
            or not name:find("%S") then return nil,collapsed,id end
        local row={id=id,name=name}
        local bonus,desc=t.hasBonusRepGain,t.description
        if readable(bonus) and bonus==true then row.bonus=true end
        if readable(desc) and type(desc)=="string" and #desc<=4096 and not desc:find("|",1,true)
            and desc:find("%S") then row.description=desc:gsub("[%z\1-\31\127]+"," ") end
        local rank,major,friend=t.reaction,t.isMajorFaction,t.isFriendship
        -- A thin watched or guild record cannot overrule an exclusion.
        if not readable(major) or not readable(friend) or major or friend then
            row.excluded=true
        elseif integer(rank,1,8) then
            row.rank=rank
            local lo,hi,v=t.currentReactionThreshold,t.nextReactionThreshold,t.currentStanding
            if rank==8 then
                row.atCap=integer(lo,42000,42000) and integer(hi,42000,43000) and integer(v,lo,hi)
            elseif integer(lo,-42000,42000) and integer(hi,-42000,42000)
                and lo<hi and integer(v,lo,hi) then
                row.current,row.total,row.value=v-lo,hi-lo,v
            end
        end
        return row,collapsed
    end
    -- Camelot checks friendship first, then major factions. A successful
    -- friendship query may return nothing. A refused call is inconclusive.
    local function standard(row)
        local id=row.id
        local incomplete=false
        if not readable(C_GossipInfo) or (C_GossipInfo and not accessible(C_GossipInfo)) then return false end
        local get=C_GossipInfo and C_GossipInfo.GetFriendshipReputation
        if not readable(get) then return false end
        if type(get)=="function" then
            local data=get(id)
            if not readable(data) then return false end
            if data~=nil then
                if not accessible(data) then return false end
                local friend=data.friendshipFactionID
                if not readable(friend) then return false end
                if friend==nil then incomplete=true
                elseif not integer(friend,0,0) then return false end
            end
        end
        local major=method("IsMajorFaction")
        if not readable(major) then return false end
        if type(major)=="function" then
            local result=major(id)
            if not readable(result) then return false end
            if result==nil then incomplete=true
            elseif result~=false then return false end
        end
        -- An incomplete optional response needs the exact ordinary tier
        -- limits and a matching standing. Never override a refusal or a
        -- positive friendship or renown signal with a plausible number.
        return not incomplete or row.agreedTier or canonical(row)
    end
    local function verifyRank(row)
        if row.rank and row.id and not F:Read(standard,row) then
            row.rank,row.current,row.total,row.value=nil,nil,nil,nil
        end
    end
    local function byID(id)
        local fn,legacy=native("GetFactionDataByID",GetFactionInfoByID)
        local row=F:Read(readRow,fn,legacy,id,id)
        if row then return row end
    end
    function F:EQuestFaxReport()
        local report={rows={},fields={},counts={0,0,0,0,0,0,0,0},rated=0,partial=false,collapsed=false}
        local rows,ids,names,blocked,codes=report.rows,{},{},{},{}
        for _,code in ipairs(P.order) do
            local id=self:Read(P.GetReputationID,P,code)
            if integer(id,1,2147483647) then codes[id]=code end
        end
        local function add(row)
            local id,name=row.id,row.name
            if id and blocked[id] then return end
            local old=ids[id] or names[name]
            if old and (not id or not old.id or old.id==id) then
                if not old.id and id then old.id,ids[id]=id,old end
                if old.id==id then
                    old.bonus=old.bonus or row.bonus
                    old.description=old.description or row.description
                end
                -- Both exclusions and conflicts survive later duplicates.
                -- A disputed bar removes only progress, not an agreed rank.
                if old.excluded or row.excluded or old.rank and row.rank and old.rank~=row.rank then
                    old.excluded=true
                    old.rank,old.current,old.total,old.value,old.atCap=nil,nil,nil,nil,nil
                elseif old.progressConflict or old.total and row.total and
                    (old.current~=row.current or old.total~=row.total or old.value~=row.value) then
                    -- A disputed amount can still prove the ordinary tier
                    -- if every reported bar uses its exact thresholds.
                    old.agreedTier=(old.agreedTier or canonical(old)) and (not row.total or canonical(row))
                    old.progressConflict,report.partial=true,true
                    old.current,old.total,old.value=nil,nil,nil
                elseif not old.rank or not old.total and row.total then
                    old.rank,old.current,old.total,old.value=row.rank,row.current,row.total,row.value
                    old.atCap=row.atCap
                elseif old.rank==8 and row.atCap then
                    old.atCap=true
                end
                return
            end
            if id then ids[id]=row end
            names[name]=row
            rows[#rows+1]=row
        end
        local count=native("GetNumFactions",GetNumFactions)
        local fn,legacy=native("GetFactionDataByIndex",GetFactionInfo)
        local n=self:Read(count)
        if not integer(n,0,1024) or not fn then n,report.partial=0,true end
        for i=1,n do
            local row,collapsed,blockedID=self:Read(readRow,fn,legacy,i)
            if collapsed then report.collapsed,report.partial=true,true end
            if blockedID then blocked[blockedID]=true end
            if row then add(row)
            elseif row==nil then report.partial=true end
        end
        for _,key in ipairs({"GetWatchedFactionData","GetGuildFactionData"}) do
            local source=native(key)
            if not source and key=="GetWatchedFactionData" and type(GetWatchedFactionInfo)=="function" then
                source=watched
            end
            local row,_,blockedID=self:Read(readRow,source)
            if blockedID then blocked[blockedID]=true end
            if row and row.id then add(row) end
        end
        for id in pairs(codes) do
            if not ids[id] and not blocked[id] then
                local row=byID(id)
                if row then add(row) end
            end
        end
        -- A hidden duplicate must stay hidden regardless of source order.
        for i=#rows,1,-1 do
            if blocked[rows[i].id] then table.remove(rows,i) report.partial=true end
        end
        if n==0 and #rows>0 then report.partial=true end
        local points=0
        for _,row in ipairs(rows) do
            verifyRank(row)
            row.code=codes[row.id]
            if row.code then report.fields[row.code]=row end
            local rank=row.rank
            if rank then
                report.counts[rank]=report.counts[rank]+1
                report.rated=report.rated+1
                points=points+rank-1
            else report.partial=true end
        end
        report.points,report.score=points,credit(points,report.rated)
        table.sort(rows,function(a,b)
            if a.rank~=b.rank then return (a.rank or 0)>(b.rank or 0) end
            if a.name~=b.name then return a.name<b.name end
            return (a.id or 0)<(b.id or 0)
        end)
        return report
    end
end

-- The tablet and phone share the original ledger. Keep the same 20-game
-- window, including gaps, but never forecast from an unattributed old gain.
function F:FactionSnapshot(code,withRows,report)
    local id=self:Read(P.GetReputationID,P,code)
    local src=(report or self:EQuestFaxReport()).fields[code]
    local s={code=code,played=0,draws=0,rows=withRows and {} or nil,plans={}}
    if src and src.id==id then
        s.name=src.name
        local rank=src.rank
        s.rank=rank
        if rank==8 then
            s.current,s.total,s.remaining=1,1,0
        elseif canonical(src) then
            s.current,s.total,s.remaining=src.current,src.total,42000-src.value
        end
    end
    if s.rank then
        s.standing=ranks[s.rank]
        s.nextRank=ranks[s.rank+1] or ranks[8]
    end
    if s.remaining then
        s.toNext=min(s.remaining,s.total-s.current)
        s.progress=s.current/s.total
    end
    for i=1,3 do s.plans[i]={n=0,sum=0,timed=0,seconds=0} end
    local rows=P:Dashboard():Rows(code)
    local wins,mixed,losses=s.plans[1],s.plans[2],s.plans[3]
    local function include(plan,r)
        plan.n,plan.sum=plan.n+1,plan.sum+r.rep
        if r.seconds then plan.timed,plan.seconds=plan.timed+1,plan.seconds+r.seconds end
    end
    for i=#rows,max(1,#rows-19),-1 do
        local item=rows[i]
        local other=item.rep and item.repID and id and item.repID~=id
        local match=id and item.repID==id
        s.played=s.played+1
        if item.rep and match then
            include(mixed,item)
            include(item.result==1 and wins or losses,item)
            if item.rawResult==2 then s.draws=s.draws+1 end
        end
        if withRows then
            s.rows[s.played]={gain=match and item.rep or nil,other=other,win=item.result==1,
                unattributed=not match and not other and item.rep or nil,
                draw=item.rawResult==2,seconds=item.seconds,ended=item.ended}
        end
    end
    for _,plan in ipairs(s.plans) do
        if plan.n>0 then plan.gain=plan.sum/plan.n end
        plan.next=prediction(s.toNext,plan.sum,plan.n)
        plan.exalted=prediction(s.remaining,plan.sum,plan.n)
    end
    s.w,s.n,s.l=wins.n,mixed.n,losses.n
    s.sumV,s.sum,s.sumD=wins.sum,mixed.sum,losses.sum
    s.gainV,s.gain,s.gainD=wins.gain,mixed.gain,losses.gain
    s.v,s.mixed,s.d=wins.exalted,mixed.exalted,losses.exalted
    s.rate=s.n>0 and s.w/s.n or nil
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
            on and "991939" or false,on and "ffffff" or F.dim,16)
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
local function landscape(s,y)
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
    line(18,74,135,30,s.standing or "No standing",18,c)
    local rep=s.remaining and (s.remaining==0 and "Goal reached" or num(s.current).." / "..num(s.total).." rep") or "No reading"
    line(152,74,205,30,rep,17,"ffffff","RIGHT")
end

local function choose(i)
    field,scenario,older,picked,milestone=P.order[i],2,0,nil,nil
    F:Refresh()
end
local function showPage(i)
    tab,older,picked,milestone=i,0,nil,nil
    F:Refresh()
end
local function openCard(i,file)
    fromFile=file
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
-- A banknote, two seals and a ledger. The score and the filters are
-- session-only. Re-resolve open files after each roster change.
local art=P.media.."EQuestFax\\"
local reportAction,filter,selectedID,selectedName
local first,pageSize=1,7
local inks={"ff8294","ff996e","ffbd67","bacde6","99d4ff","78e0d7","6ee8ae","ffda72"}
local paper={"a61737","a24213","855300","425772","165d92","006662","00603c","805407"}
local function ink(rank)
    return (light and paper or inks)[rank] or F.dim
end
local function chevron(x,y,c)
    local t=F:Image(x,y,17,17,F.path.."Chevron.tga")
    t:SetTexCoord(1,0,0,1)
    t:SetVertexColor(P.rgb(c or F.dim))
end
local function leaf(file,x,y,w,h,layer)
    return F:Image(x,y,w,h,art..file..".tga","ARTWORK",layer)
end
local function summary()
    F:Open("reputation")
end
local function roster(rank)
    first,filter=1,rank
    F:Open("equestList")
end
local function header(back)
    observed()
    theme()
    F:Title("EQuestFax",back,true)
end
local function nav(active)
    -- The primary tabs stay put even when a short list has only one page.
    local function tabButton(x,w,key,label,onClick)
        local on=key==active
        local tint=on and (light and "a51437" or "ff91a5") or F.dim
        F:Button(x,589,w,46,label,onClick,false,tint,17)
        if on then pill(x+10,589,w-20,4,tint) end
    end
    tabButton(4,98,1,"Report",summary)
    tabButton(102,116,2,"Factions",function() roster() end)
    tabButton(218,154,3,"Battlegrounds",function() F:Open("equestPvP") end)
end
local function scoreCard(r,interactive)
    leaf("Note",4,4,368,170,-3)
    leaf("Mark",249,32,88,88,-1)
    text(29,14,207,26,"Azeroth credit score",18,"fff0cc")
    if r.score then
        local score=text(27,37,105,65,r.score,56,"ffffff")
        P.FitPhone(score,tostring(r.score),56,true,P.font)
        text(134,60,84,33,"/ 850",22,"ffdec2")
        -- The scale has eight equal ticks and a continuous pointer.
        for rank=1,8 do pill(24+(rank-1)*25,108,23,8,inks[rank]) end
        local x=24+198*(r.score-300)/550
        pill(x-9,103,18,18,"fff7e4")
        pill(x-5,107,10,10,"501828")
    else
        text(29,47,199,47,"Unrated",31,"ffffff")
        text(29,93,199,32,"No standing",16,"ffdec2")
    end
    text(29,131,182,29,"Fictional  ·  Private",16,"fff5db")
    if interactive then
        text(214,131,116,29,"How it works",16,"ffffff","RIGHT")
        chevron(332,137,"ffffff")
        F:Button(4,4,368,170,"",function() F:Open("equestScore") end,false)
    end
end
local function coverage(r)
    if r.collapsed then return "Open folded groups in Reputation to see more." end
    if #r.rows==0 then return "No factions readable. Check Reputation in WoW." end
    if r.partial then return "Partial report. Only readable standings count." end
    return "Tap a standing to inspect its factions."
end
local function seal(x,gold,n,rated)
    local color=gold and "ffdc84" or "ffafac"
    F:Box(x,184,180,77,gold and "3c3021" or "471e2c")
    leaf(gold and "Laurel" or "Wanted",x+6,197,52,52)
    text(x+63,188,92,39,rated>0 and n or "?",29,color)
    text(x+61,225,116,29,gold and "Exalted" or "Debt collectors",15,"fff6e7")
    if n>0 then
        chevron(x+152,199,color)
        F:Button(x,184,180,77,"",function() roster(gold and 8 or "debt") end,false)
    end
end
function F:DrawFactions(report)
    reportAction=report
    header()
    local r=self:EQuestFaxReport()
    scoreCard(r,true)
    seal(4,true,r.counts[8],r.rated)
    seal(192,false,r.counts[1]+r.counts[2]+r.counts[3],r.rated)
    if #r.rows==0 then
        middle(14,320,348,42,"No files on the desk",24)
        middle(25,370,326,58,coverage(r),17,F.dim)
        self:Button(104,455,168,43,"Refresh",summary,"991939","ffffff",17)
    else
        text(12,266,135,32,"Standings",20)
        local total=P.L("%d rated  ·  %d unrated"):format(r.rated,#r.rows-r.rated)
        text(150,266,213,32,total,15,F.dim,"RIGHT",true)
        local peak=1
        for _,count in ipairs(r.counts) do peak=max(peak,count) end
        for rank=8,1,-1 do
            local y,n=302+(8-rank)*31,r.counts[rank]
            local c=ink(rank)
            text(13,y,123,29,ranks[rank],16,n>0 and F.fg or F.dim)
            if r.rated>0 then bar(141,y+10,157,9,n/peak,c,light and "ccd8e5" or "263650") end
            text(301,y,39,29,r.rated>0 and n or "?",17,n>0 and c or F.dim,"RIGHT")
            if n>0 then
                chevron(346,y+6)
                self:Button(4,y,368,30,"",function() roster(rank) end,false)
            end
        end
        middle(5,552,366,32,coverage(r),15,F.dim)
    end
    nav(1)
end

F:Register("equestScore",function()
    header(summary)
    local r=F:EQuestFaxReport()
    scoreCard(r)
    text(13,190,350,35,"How the score works",23)
    text(13,231,350,57,"Each faction gets one vote. Hated starts at 0 points. Each step adds 1, up to 7 for Exalted.",17,F.dim)
    local sum=r.points
    text(13,300,164,31,"Standing points",16)
    text(181,300,180,31,r.score and sum.." / "..(7*r.rated) or "No reading",19,ink(7),"RIGHT")
    bar(14,340,347,9,r.score and sum/(7*r.rated),ink(7))
    text(13,354,173,29,"300  ·  "..P.L("Hated"),15,ink(1),nil,true)
    text(187,354,174,29,P.L("Exalted").."  ·  850",15,ink(8),"RIGHT",true)
    local formula=r.score and ("300 + 550 x "..sum.." / "..(7*r.rated).." = "..r.score.." "..P.L("(rounded)"))
        or P.L("No rated factions. No score.")
    middle(9,390,358,37,formula,19,nil,true)
    text(13,440,350,61,"All rated factions count equally. Unrated files and progress within a standing add no points.",16,F.dim)
    local privacy=P.L("Just for fun. No effect in WoW. EQuestFax shares nothing, even under goblin subpoena.")
    -- Keep the Latin brand with the privacy text in Chinese locales.
    text(13,504,350,70,privacy:gsub("。","。\n",1),16,F.dim,nil,true)
    F:Button(4,586,368,46,"Back",summary,"991939","ffffff",17)
end)

local function listRows(r)
    if not filter then return r.rows end
    local rows={}
    if filter=="debt" then
        for rank=1,3 do
            for _,row in ipairs(r.rows) do
                if row.rank==rank then rows[#rows+1]=row end
            end
        end
    else
        for _,row in ipairs(r.rows) do
            if row.rank==filter then rows[#rows+1]=row end
        end
    end
    return rows
end
local function selectFile(row)
    selectedID,selectedName=row.id,not row.id and row.name or nil
    F:Open("equestFile")
end
local function turn(delta)
    first=first+delta*pageSize
    F:Refresh()
end
local function swipeList(dx,dy)
    if math.abs(dx)>=45 and math.abs(dx)>math.abs(dy) then turn(dx<0 and 1 or -1) end
end
local function listing(row,y)
    local rank=row.rank
    local c=ink(rank)
    local special=rank==8 or rank and rank<4
    local left=special and 48 or 13
    if special then leaf(rank==8 and "Laurel" or "Wanted",9,y+10,35,35) end
    text(left,y,339-left,32,row.name,17,nil,nil,true)
    local standing=P.L(ranks[rank] or "No standing")
    text(left,y+31,153,24,standing..(row.code and "  ·  "..row.code or ""),14,c,nil,true)
    local value=rank==8 and "Goal reached" or row.total and (num(row.current).." / "..num(row.total)) or "No reading"
    text(202,y+31,137,24,value,14,F.dim,"RIGHT")
    chevron(347,y+19)
    if row.total or rank==8 then bar(13,y+56,329,3,rank==8 and 1 or row.current/row.total,c) end
    F:Swipe(F:Button(4,y,368,61,"",function() selectFile(row) end,false),swipeList)
end
F:Register("equestList",function()
    header(summary)
    local r=F:EQuestFaxReport()
    local rows=listRows(r)
    local count=#rows
    first=max(1,min(first,1+pageSize*floor((count-1)/pageSize)))
    local last=min(first+pageSize-1,count)
    local title=filter=="debt" and "Debt collectors" or ranks[filter] or "Factions"
    text(12,3,241,32,title,21)
    if filter then F:Button(266,7,100,44,"All",function() roster() end,false,F.accent,16) end
    local range=count==0 and "0" or P.L("%s of %s"):format(first.."-"..last,count)
    text(12,34,filter and 248 or 350,27,range..(r.partial and "  ·  "..P.L("Partial report") or ""),15,F.dim,nil,true)
    for i=first,last do listing(rows[i],70+(i-first)*62) end
    if count==0 then
        middle(13,232,350,52,"No files here",23)
        middle(13,298,350,57,coverage(r),17,F.dim)
        F:Button(106,384,164,46,"Refresh",function() F:Refresh() end,"991939","ffffff",17)
    elseif count>pageSize then
        if first>1 then F:Button(4,521,119,50,"Previous",function() turn(-1) end,false,F.accent) end
        middle(123,525,130,42,(1+floor(first/pageSize)).." / "..ceil(count/pageSize),17,F.dim)
        if last<count then F:Button(253,521,119,50,"Next",function() turn(1) end,false,F.accent) end
    else
        local hint=filter=="debt" and "Hated, Hostile and Unfriendly. No real debts."
            or filter==8 and "Top marks. Even the goblins are impressed."
            or "Tap a faction to open its file."
        middle(6,518,364,54,r.partial and coverage(r) or hint,15,F.dim)
    end
    nav(2)
end)

local comments={
    "Your face is on every tavern wall. The bounty is entirely imaginary.",
    "Collections sent a second notice. This one came with an axe.",
    "Your tab is under review. The innkeeper has stopped smiling.",
    "They know your name. The tab still needs a deposit.",
    "You get a nod at the door. The clerk calls that progress.",
    "Your references checked out. Even the one signed in crayon.",
    "They stand when you enter. One more tier and they might clap.",
    "They gave you a standing ovation. Then they named a chair after you."
}
local function toList() F:Open("equestList") end
local function fileView(row,report)
    local rank=row.rank
    local negative=rank and rank<4
    local top=rank==8
    local wanted=rank==1
    local panel=top and 0 or wanted and 1 or negative and 2 or 3
    local title=top and "HALL OF FAME" or wanted and "WANTED" or negative and "DEBT COLLECTIONS" or "FACTION FILE"
    local tint=top and "ffdc84" or wanted and "792715" or negative and "ffb3b3" or "b7e1ff"
    local backing=leaf("Files",4,4,368,236,-2)
    backing:SetTexCoord(0,1,panel*.25+.5/1024,(panel+1)*.25-.5/1024)
    leaf(top and "Laurel" or negative and "Wanted" or "Mark",147,16,82,82)
    middle(23,102,330,25,P.L(title),wanted and 21 or 16,tint,true)
    middle(23,127,330,50,row.name,22,wanted and "3d2118" or "fff8e8",true)
    local note=comments[rank] or "No readable standing. This file stays out of your score."
    middle(23,178,330,46,P.L(note),16,wanted and "532b1a" or "fff0e0",true)
    text(12,255,219,38,ranks[rank] or "No standing",22,ink(rank))
    text(235,255,124,38,top and "Complete" or row.total and rate(row.current/row.total) or "No reading",19,F.dim,"RIGHT")
    if row.total or top then
        bar(13,305,348,12,top and 1 or row.current/row.total,ink(rank))
        if top then
            middle(12,332,352,50,"Exalted! They wave first now.",19,ink(8))
        else
            text(13,329,350,31,num(row.current).." / "..num(row.total).." rep",18)
            text(13,362,350,29,P.L("%s rep left"):format(num(row.total-row.current)).."  ·  "..P.L(ranks[rank+1]),17,F.dim,nil,true)
        end
    else
        text(13,308,348,61,"Standing progress unavailable from Forever.",17,F.dim)
    end
    local preview=rank and not top and canonical(row) and report.score
    if preview then
        -- Change only this vote. Rounding can leave the score unchanged.
        local projected=credit(report.points+1,report.rated)
        local gain=projected-report.score
        local label=P.L("Forecast").."  ·  "..P.L("Azeroth credit score")
        text(13,392,244,29,label,15,F.dim,nil,true)
        text(259,392,99,29,projected..(gain>0 and " (+"..gain..")" or ""),17,good,"RIGHT",true)
    end
    local y=preview and 422 or 407
    text(13,y,210,450-y,"Standing points",17,F.dim)
    text(227,y,131,450-y,rank and (rank-1).." / 7" or "Unrated",18,ink(rank),"RIGHT")
    if rank then
        for i=1,7 do pill(13+(i-1)*50,451,47,7,i<rank and ink(i+1) or track) end
    end
    if row.bonus then text(13,465,348,36,"Bonus reputation gain",17,good) end
    if row.code then
        for i,code in ipairs(P.order) do
            if code==row.code then
                F:Button(4,509,368,54,P.L(P.mapNames[code]).."  ·  PvP",function() openCard(i,true) end,"991939","ffffff",17,true)
            end
        end
    end
end
F:Register("equestFile",function()
    header(toList)
    local r=F:EQuestFaxReport()
    local row
    for _,candidate in ipairs(r.rows) do
        if selectedID and candidate.id==selectedID or not candidate.id and candidate.name==selectedName then
            row=candidate
            break
        end
    end
    if row then fileView(row,r)
    else middle(12,258,352,65,"Faction unavailable",21,F.dim) end
    F:Button(4,586,368,46,"Back",toList,false,F.accent,17)
end)

-- Keep estimates separate from the observed bar. The ring always shows
-- earned reputation, never the number of games we expect to need.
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
local function fieldRow(s,y)
    local plan=s.plans[2]
    local points=goal==1 and s.toNext or s.remaining
    local estimate=goal==1 and plan.next or plan.exalted
    local fraction=goal==1 and s.progress or s.remaining and max(0,1-s.remaining/42000)
    local c=ink(s.rank)
    arc(8,y+9,47,100,light and "cddaea" or "293953")
    if fraction then arc(8,y+9,47,min(fraction==1 and 100 or 99,floor(fraction*100+.5)),c) end
    middle(24,y+29,62,28,s.code,18)
    middle(24,y+56,62,24,rate(fraction),16,c)
    text(111,y+2,230,29,P.mapNames[s.code],20)
    chevron(346,y+9)
    text(111,y+30,252,29,s.name or P.L("Faction unavailable"),16,F.dim,nil,true)
    text(111,y+57,128,29,s.standing or "No standing",16,c)
    local value=estimate and games(estimate) or not points and "No reading" or plan.n==0 and "No data" or "No gain"
    text(241,y+55,122,32,value,estimate and 19 or 15,c,"RIGHT")
    text(111,y+84,148,24,points and P.L("%s rep left"):format(num(points)) or P.L("No reading"),15,F.dim,nil,true)
    text(261,y+84,102,24,P.L("%d measured"):format(plan.n),14,F.dim,"RIGHT",true)
end
F:Register("equestPvP",function()
    header(summary)
    local report=F:EQuestFaxReport()
    segments(4,{"Next standing","Exalted"},goal,function(i) goal=i F:Refresh() end)
    for i,code in ipairs(P.order) do
        local y=49+121*(i-1)
        fieldRow(F:FactionSnapshot(code,false,report),y)
        F:Button(4,y,368,114,"",function() openCard(i) end,false)
    end
    F:Button(4,536,368,44,"Open full PvP report",function()
        if not reportAction then return end
        -- A new tablet carries the last field across. Leave an existing or
        -- minimized report untouched, including a forecast with a custom pace.
        local l=P.lobby
        if not (P.mapCode or P.activeBattlefield or P.invited) and l and not l:IsShown() and not l.mini:IsShown() then
            l.page,l.rep,l.goal="rep",inspected and field or nil,nil
            l.returnApp="reputation"
        end
        reportAction()
    end,"991939","ffffff",17)
    nav(3)
end)

local function hint(s)
    if not s.remaining then
        return s.rank and "Standing progress unavailable from Forever." or "Standing unavailable from Forever"
    end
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
    local label=complete and P.L("EXALTED") or target and (english() and "To " or "")..P.L(target)
        or P.L(s.rank and "No reading" or "No standing")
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
    text(18,520,208,42,row.gain and "+"..num(row.gain).." rep" or row.unattributed and "+"..num(row.unattributed).." rep (?)" or row.other and "Other faction" or "Gain unknown",24)
    text(224,524,132,33,duration(row.seconds),18,nil,"RIGHT")
    middle(5,596,366,26,row.unattributed and "Unverified faction. Excluded from estimates." or "Tap a result.  ? = no matching reading",15,F.dim)
end

F:Register("factionDetail",function()
    observed()
    theme()
    F:Title("Faction details",function() F:Open(fromFile and "equestFile" or "equestPvP") end)
    segments(4,P.order,field,choose)
    local s=F:FactionSnapshot(field,tab~=1)
    landscape(s,54)
    local hero=F:Button(4,54,368,114,"",function() showPage(tab%3+1) end,false)
    F:Swipe(hero,swipe)
    segments(177,pages,tab,showPage)
    if tab==1 then progress(s)
    elseif tab==2 then forecast(s)
    else history(s) end
end)

-- Redraw on a real change only. A burst of reputation awards should not
-- cause per-frame history scans or move the selection under a held key.
local routes={reputation=true,equestScore=true,equestList=true,equestFile=true,equestPvP=true,factionDetail=true}
local function visible()
    return F.active and F.mode=="awake" and routes[F.app]
        and not F.cover:IsShown()
end
F:Init(function()
    local watch=CreateFrame("Frame")
    for _,event in ipairs({"UPDATE_FACTION","FACTION_STANDING_CHANGED","PLAYER_ENTERING_WORLD"}) do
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
    -- Refresh clears focus and disarms stale presses before reusing a row.
    if due and now>=due then F:Refresh() end
end)
