-- Phone analytics. A result always has one source. The native statistics
-- catalogue is read on entry or invalidation, never on every tap or tick.
local _,P=...
local F=P.Phone
local fmt,floor,min,max=string.format,math.floor,math.min,math.max
local page,source,field="Results",nil,nil
local tabs={"Results","Rank","Trends","Maps"}
local sources={"iPeel","Forever","Session"}
local short={"All","WSG","AB","DS","AV"}
local measures={{"K.O.","k"},{"Deaths","d"},{"Honor","honor"},{"Rep","rep"},{"RP","rp"}}
local metric,offset,picked,lossRate=1,0,nil,false
local compare,detail=false,false
local native,sampled,dirty,due,revision
local win,loss,gold,muted
-- The dark glass strip stays dark in both themes. Use high-contrast chart
-- ink for that strip and the theme palette for everything on phone paper.
local bright,cloud,navy,lemon,sea,rose="ffffff","d2e7ff","0a1931","ffdc75","65f9d3","ff9fb0"
local media=P.media.."Stats\\"
local drawer,preferred,owner,retries
-- Short advice belongs to this screen only. No chat or language defaults change.
local historyNotes={
    enUS={"Saved across logins","Finish a BG to save match details.","BG totals unavailable","Lifetime HKs","Map details"},
    frFR={"Historique conservé","Termine un BG pour enregistrer ses détails.","Bilan des BG indisponible","VH à vie","Détail par carte"},
    esES={"Historial guardado","Termina un campo para guardar los detalles.","Totales de campos no disponibles","MH totales","Por mapa"},
    ruRU={"История сохранена","Заверши бой для записи подробностей.","Нет сводки по полям боя","Всего поч. побед","По картам"},
    deDE={"Verlauf bleibt erhalten","Schließe ein BG ab, um Details zu speichern.","Keine BG-Gesamtwerte","Ehrenhafte Siege (gesamt)","Kartendetails"},
    zhCN={"跨登录保存","完成战场后将保存对局详情。","暂无战场汇总","生涯荣誉击杀","地图详情"},
    koKR={"다음 접속에도 유지","전장을 완료하면 세부 정보가 저장됩니다.","전장 합계 없음","누적 명예 승수","지도별 정보"},
    itIT={"Storico salvato","Completa un campo per salvare i dettagli.","Totali dei campi non disponibili","Uccisioni onorevoli totali","Per mappa"},
    ptBR={"Histórico salvo","Conclua um campo para salvar os detalhes.","Totais de campos indisponíveis","Abates honrosos totais","Por mapa"},
    zhTW={"跨登入保留","完成戰場後將儲存對戰詳情。","暫無戰場總計","累計榮譽擊殺","地圖詳情"},
}
local function historyNote(index)
    local locale=P.uiLocale=="esMX" and "esES" or P.uiLocale
    return (historyNotes[locale] or historyNotes.enUS)[index]
end

-- The lifetime total includes kills outside these four maps. Never use
-- it as a killing-blow count, replace a missing BG field, or save a copy.
function P:LifetimeKillsLabel() return historyNote(4) end
local function kills(fn)
    local v=F:Read(fn)
    if type(v)=="number" and v>=0 and v<1e12 and v==floor(v) then return v end
end
function P:ReadLifetimeKills() return kills(GetPVPLifetimeStats) end
local excludedLabels={
    frFR="hors période de bonus",esES="fuera del bonus",esMX="fuera del bonus",
    deDE="anderer Bonus",ruRU="с другим бонусом",koKR="보너스 불일치",
    zhCN="场奖励不匹配",zhTW="場獎勵不符",itIT="con bonus diverso",ptBR="com bônus diferente",
}
local function excluded()
    return excludedLabels[P.uiLocale] or "excluded by bonus"
end
local scenes={WSG=6,AB=3,DS=1,AV=10}
local function glyph(name,x,y,w)
    return F:Image(x,y,w,w,media..name..".tga")
end
-- Give the backing a deterministic floor even when another app has already
-- borrowed the same pooled textures in a different creation order.
local function glass(y,h)
    return F:Image(4,y,368,h,P.media.."Tablet\\Aurora.tga","BACKGROUND",-7)
end
local function scene(y,h)
    return F:Image(4,y,368,h,media.."Arena.tga","BACKGROUND",-7)
end
local function band(x,y,w,h,color,alpha,shape,depth)
    local t=F:Image(x,y,w,h,F.path..(shape or "Row")..".tga","BACKGROUND",depth or -3)
    t:SetVertexColor(P.rgb(color))
    t:SetAlpha(alpha or 1)
    return t
end
local function arrow(x,y,color)
    local a=F:Icon("Chevron",x,y,16)
    a:SetVertexColor(P.rgb(color or F.accent))
    a:SetTexCoord(1,0,0,1)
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
    if not v then return P.L("N/A") end
    if v>=1000000000 then return fmt("%.1fB",v/1000000000) end
    if v>=1000000 then return fmt("%.1fM",v/1000000) end
    if v>=10000 then return fmt("%.1fk",v/1000) end
    return tostring(v)
end
local function percent(rate)
    if not rate then return P.L("N/A") end
    if rate==0 or rate==1 then return rate==0 and "0%" or "100%" end
    if rate<.001 then return "<0.1%" end
    if rate>.999 then return ">99.9%" end
    return fmt("%.1f%%",100*rate)
end
local function shortTime(n)
    if not n then return P.L("N/A") end
    if n>=3600 then return fmt("%dh %02dm",floor(n/3600),floor(n/60)%60) end
    return fmt("%dm %02ds",floor(n/60),n%60)
end
local function kd(s)
    local k,d=s.k,s.d
    if s.rated then k,d=s.pairedK,s.pairedD end
    if not k or not d or k+d==0 then return P.L("N/A") end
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
    band(x,y,w,h,bg,1,"Row",-3)
    if rate and rate>0 then band(x,y,min(w,max(2,w*rate)),h,fg,1,"Row",-2) end
end
local function pill(x,y,w,h,name,fn,on)
    return F:Button(x,y,w,h,name,fn,on and lemon or F.card,on and navy or F.fg,15)
end
local function namedButton(x,y,w,h,label,fn,color,size,left,top,right,captionHeight,align)
    local b=F:Button(x,y,w,h,"",fn,false)
    local f=P.at(b.caption,left,top,w-left-right,captionHeight)
    f:SetJustifyH(align or "CENTER")
    f:SetTextColor(P.rgb(color))
    P.FitPhone(f,label,size)
    return b
end
local function reset()
    picked,offset=nil,0
    F:Refresh()
end
local function panel(y,h)
    return band(4,y,368,h,F.card,1,h>100 and "Card" or "Row",-6)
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
        -- A new catalogue read can be richer or sparser than the phone's.
        -- Only transfer an explicit preference, including Session to iPeel.
        if not preferred then l.useLocal=nil end
        l.returnApp="stats"
    end
    -- Returning immediately can precede the next hidden phone tick.
    sampled,due=false,nil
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
local function arc(x,y,r,pct,c,z)
    for q=0,3 do
        local n=min(25,pct-q*25)
        if n>0 then
            local slot=q*26+n
            local u,v=slot%12*80/1024,floor(slot/12)*80/1024
            local t=F:Image(x+(q<2 and r-1 or 0),y+((q==1 or q==2) and r-1 or 0),
                r+1,r+1,P.media.."DashSlices.tga","ARTWORK",z or 0)
            t:SetTexCoord(u+.5/1024,u+79.5/1024,v+.5/1024,v+79.5/1024)
            t:SetVertexColor(P.rgb(c))
        end
    end
end
local function sourceNote(key)
    if key=="Session" then return P.L("This session since login or reset") end
    if key=="iPeel" then return P.L("This character's log. Nice try, alts.") end
    return P.L("Character").."  ·  "..(native and native.coverage or 0).."/4  "..P.L("Maps")
end

local function action(y,label,icon,fn)
    band(4,y,368,49,"ffcf69")
    glyph(icon,17,y+8,33)
    arrow(340,y+16,navy)
    namedButton(4,y,368,49,label,fn,navy,18,49,1,39,47)
end

-- If only one map is readable, name it instead of presenting a partial
-- count as the all-map result. Opening Maps exposes the rest of the snapshot.
local function character()
    local s=native and native[field or "all"] or {}
    if field or not native or s.n then return s end
    if native.coverage==1 then
        for _,key in ipairs(P.order) do
            if native[key].w then return native[key],P.L(P.mapNames[key]) end
        end
    end
    if native.known then return native.known,P.L("%d/4 maps"):format(native.coverage) end
    if s.k or s.hk or s.d then return s end
    for _,key in ipairs(P.order) do
        local a=native[key]
        if a.n or a.k or a.hk or a.d or next(a.objectives) then return a,P.L(P.mapNames[key]) end
    end
    return s
end

local function secondSource(d)
    local toNative=source=="iPeel"
    local key=toNative and "Forever" or "iPeel"
    local other,scope
    if toNative then other,scope=character() else other=d:Stats(field) end
    local hint=toNative and P.L("Character totals") or historyNote(1)
    local summary
    if other.n and (toNative or other.n>0) then
        summary=P.L("%s played"):format(num(other.n))
        if other.w then summary=summary.."   /   "..outcomes(other.w,other.l) end
    elseif toNative then
        summary=native and historyNote(5) or historyNote(3)
    else
        summary=historyNote(2)
    end
    glyph(toNative and "History" or "Source",15,406,35)
    text(61,399,276,22,key.."   /   "..(scope or hint),15,F.accent,"LEFT",true)
    text(61,420,276,25,summary,16,F.fg,"LEFT",true)
    arrow(340,414)
    F:Button(4,396,368,54,"",function()
        preferred=key
        if toNative and not native then dirty=true end
        reset()
    end,false)
end

local function results(d,rank)
    local s,scope
    if source=="Forever" then s,scope=character() else s=stats(d,field) end
    scene(56,178)
    local lifetime=not field and P:ReadLifetimeKills()
    local yesterday=not field and kills(GetPVPYesterdayStats)
    local empty=source~="Forever" and s.n==0
    local feature=empty and source=="iPeel" and lifetime
    local rate=s.wr
    if rate and lossRate then rate=1-rate end
    local principal=lossRate and rose or sea
    if rate then
        band(13,82,124,124,"08142c",.91,"Dot")
        arc(12,81,63,100,lossRate and sea or rose)
        arc(12,81,63,floor(rate*100+.5),principal,1)
        text(30,114,90,35,percent(rate),24,bright)
        text(33,149,84,24,lossRate and "Loss rate" or "Win rate",14,principal)
        local function flip() lossRate=not lossRate F:Refresh() end
        F:Swipe(F:Button(7,63,133,165,"",flip,false),flip)
    else
        glyph(feature and "Honor" or "Results",24,96,92)
    end
    -- Leave the sunset and flags visible on the right side of the header.
    band(140,71,144,105,"081831",.62,"Card")
    local caption=feature and P:LifetimeKillsLabel() or scope or (field and P.mapNames[field] or "All battlegrounds")
    local headline=feature and num(lifetime) or empty and P.L("History") or s.n and P.L("%s played"):format(num(s.n)) or P.L("Unavailable")
    text(148,77,129,25,caption,16,cloud,"LEFT",feature or scope~=nil)
    text(148,102,129,39,headline,26,bright,"LEFT",true)
    if feature then
        text(148,142,129,29,"Forever",16,sea,"LEFT")
    elseif s.w and s.n>0 then
        text(148,142,63,29,P.L("%s W"):format(num(s.w)),20,sea,"LEFT",true)
        text(215,142,63,29,P.L("%s L"):format(num(s.l)),20,rose,"LEFT",true)
    else
        text(148,142,129,29,s.n==0 and "No finished games" or "No outcome data",15,cloud,"LEFT")
    end
    local rows=rate and source~="Forever" and d:Rows(field,source=="Session")
    if rows and #rows>0 then
        local first=max(1,#rows-7)
        local step=min(48,222/(#rows-first+1))
        for i=first,#rows do
            local slot=i
            local x=140+(i-first)*step
            local won=rows[i].result==1
            band(x+2,187,step-4,31,won and sea or rose,1,"App")
            text(x+1,187,step-2,31,P.L(won and "W" or "L"),15,navy,nil,true)
            F:Button(x,181,step,43,"",function()
                page,picked,offset="Trends",slot,0
                F:Refresh()
            end,false)
        end
    else
        band(140,184,219,38,navy,.9)
        local msg=rate and "Tap to flip the chart" or source=="Session" and "This session since login or reset" or historyNote(1)
        if feature then msg="No finished games"
        elseif not s.w then msg=native and historyNote(5) or historyNote(3)
        elseif source=="Forever" and not rate then msg="Forever provides totals only." end
        text(145,184,209,38,msg,15,cloud)
        if not s.w and native then
            F:Button(140,181,219,43,"",function() page="Maps" reset() end,false)
        end
    end
    if source=="Forever" and not (s.k or s.hk or s.d) or empty then
        local objective=s.objectives and next(s.objectives)
        local map=field
        if objective and not map then
            for _,id in ipairs(P.order) do if native[id]==s then map=id end end
        end
        if objective and map then
            local labels=P.objectiveLabels[map]
            local w=360/#labels
            for i,name in ipairs(labels) do
                metricCell(8+(i-1)*w,245,w,name,num(s.objectives[i]),gold)
            end
        else
            text(10,242,356,28,source=="iPeel" and "iPeel   /   "..historyNote(1) or sourceNote(source),16,F.accent,"CENTER",true)
            text(10,272,356,28,source=="Forever" and "Forever provides totals only." or historyNote(2),16,F.fg)
        end
    else
        local list={{"K.O.",num(s.k),s.kN},{"Deaths",num(s.d),s.dN},{"K/D",kd(s),s.rated},{"HKs",num(s.hk)}}
        if source~="Forever" then
            if detail then
                list={{"HKs",num(s.hk),s.hkN},{"Rep",num(s.rep),s.repN},
                    {"Duration",shortTime(s.seconds),s.timeN},{"Honor/h",num(s.hour),s.paired}}
            else list[4]={"Honor",num(s.honor),s.honorN} end
            local function toggle() detail=not detail F:Refresh() end
            F:Swipe(F:Button(4,238,368,73,"",toggle,false),toggle)
            band(170,306,16,4,detail and muted or F.accent)
            band(191,306,16,4,detail and F.accent or muted)
        end
        for i,m in ipairs(list) do
            local x=9+(i-1)*91
            if i>1 then band(x-3,248,1,36,muted,.7) end
            metricCell(x,240,86,m[1],m[2],i==3 and gold)
            if m[3] and m[3]>0 and m[3]<s.n then
                text(x,286,86,17,num(m[3]).."/"..num(s.n),13,F.accent)
            end
        end
    end
    panel(316,77)
    glyph("Rank",15,326,42)
    text(68,320,280,26,destination(rank),18,gold,"LEFT",true)
    local left=rank and not rank.maxed and P.L("%s RP left"):format(num(rank.remaining)) or P.L("PvP rank")
    text(68,346,155,23,left,16,nil,"LEFT",true)
    text(224,346,110,23,"View rank",15,F.accent,"RIGHT")
    arrow(340,350)
    bar(18,375,340,7,progress(rank),muted,gold)
    F:Button(4,316,368,77,"",function() page,compare="Rank",false reset() end,false)
    secondSource(d)
    local recent=rows and #rows>0
    local note=recent and P.L("Draws count as losses") or P.L("Draws count as losses. N/A means unavailable.")
    if recent and (P.uiLocale=="enUS" or P.uiLocale=="enGB") then
        note="Last "..min(8,#rows).." · Tap W/L for details. Draws count as losses."
    end
    local statsLine=lifetime and not feature and P:LifetimeKillsLabel().."  "..num(lifetime)
    if yesterday then
        local prefix=statsLine and statsLine.."    /    " or P.L("HKs").."   /   "
        statsLine=prefix..P.L("Yesterday").."  "..num(yesterday)
    end
    if statsLine then
        glyph("Honor",12,448,21)
        text(38,447,326,23,statsLine,15,gold,"LEFT",true)
    end
    if empty then note=source=="Session" and P.L("This session since login or reset") or P.L("Forever provides totals only.") end
    text(6,statsLine and 469 or 453,364,statsLine and 21 or 32,note,14,F.dim,"CENTER",true)
    action(493,"Open full PvP report","Report",showFull)
end

-- A comparison is always labeled separately from the personal projection.
-- Never replace the session's W/L split with these hypothetical scenarios.
local function scenarios(d,rank)
    local function span(plan)
        if not plan.low then return P.L("N/A") end
        return (plan.status=="provisional" and "~" or "")..num(plan.low)..
            (plan.low~=plan.high and "-"..num(plan.high) or "")
    end
    panel(205,218)
    text(18,211,340,25,"Estimated BGs by win rate",16,F.accent,"LEFT")
    for i,title in ipairs({"Field","100%","50%","0%"}) do
        text(12+(i-1)*89,239,86,22,title,15,F.dim)
    end
    for i,code in ipairs(P.order) do
        local id=code
        local plan=P:RankPlan(rank,code,50,d)
        local y=262+(i-1)*39
        if field==code then F:Box(10,y,356,39,muted,.45) end
        landscape(code,16,y+4,33,31)
        text(50,y,48,39,code,16,F.accent)
        text(101,y,86,39,span(P:RankPlan(rank,code,100,d,plan)),16,win)
        text(190,y,86,39,span(plan),16,F.fg)
        text(279,y,86,39,span(P:RankPlan(rank,code,0,d,plan)),16,loss)
        F:Button(10,y,356,39,"",function() field,compare=id,false reset() end,false)
    end
    tip(434,"Recent iPeel log  ·  ~ includes assumed gains.",
        "Alterac Valley needs measured rank points.")
    local function back() compare=false F:Refresh() end
    F:Title("PvP Stats",back)
    action(493,"Back to session pace","Session",back)
end

local function rankView(d,rank)
    local p=forecast(d,rank)
    scene(56,138)
    glyph("Rank",294,74,59)
    text(18,65,268,22,rank and rankTitle(rank.level) or P.L("PvP Rank"),15,cloud,"LEFT",true)
    text(18,89,267,38,destination(rank),21,lemon,"LEFT",true)
    bar(18,136,340,10,progress(rank),"597698",lemon)
    local left=rank and not rank.maxed and P.L("%s RP left"):format(num(rank.remaining)) or ""
    local totals=rank and not rank.maxed and num(rank.current).." / "..num(rank.threshold).." "..P.L("RP") or (rank and "Complete" or "Data unavailable")
    text(18,153,188,27,totals,16,bright,"LEFT")
    text(207,153,150,27,left,16,cloud,"RIGHT",true)

    local canCompare=p.matches or p.state=="empty" or p.state=="missing" or p.state=="flat"
    if compare and canCompare then scenarios(d,rank) return end
    compare=false
    local english=P.uiLocale=="enUS" or P.uiLocale=="enGB"
    local heading=english and "Session pace" or P.L("My pace")
    glyph("Session",15,209,26)
    text(49,208,309,27,heading.."  ·  "..(field or P.L("All BGs")),17,F.accent,"LEFT",true)
    text(17,239,342,34,projection(p),p.matches and 23 or 18,nil,"LEFT",p.matches~=nil)
    local sample=p.n==1 and P.L("1 measured game") or P.L("%d measured"):format(p.n)
    if p.filtered>0 then sample=sample.."  ·  "..num(p.filtered).." "..excluded()
    elseif p.playTime then sample=sample.."  ·  ~"..shortTime(p.playTime)..(english and " in play" or "") end
    bar(18,280,340,7,p.rate,p.rate and loss or muted,win)
    local record=P.L("No eligible session results")
    if p.rate then record=outcomes(p.won,p.lost).."  ·  "..P.L("Win rate").." "..percent(p.rate) end
    text(18,292,340,24,record,16,F.fg,"LEFT",true)
    text(18,317,340,22,sample,14,F.dim,"LEFT",true)
    panel(346,87)
    for i,a in ipairs({{"All wins",p.gainV,p.allWins,win},{"All losses",p.gainD,p.allLosses,loss}}) do
        local x=18+(i-1)*174
        local games=a[3] and "~"..P.L("%s BGs"):format(num(a[3])) or "N/A"
        local gain=a[2] and fmt("%.1f %s / %s",a[2],P.L("RP"),P.L("BG")) or P.L("No sample")
        text(x,348,163,21,a[1],15,a[4])
        text(x,369,163,29,games,22)
        text(x,399,163,20,gain,14,F.dim,nil,true)
        local peak=max(p.gainV or 0,p.gainD or 0)
        bar(x+10,422,143,4,peak>0 and a[2] and a[2]/peak,muted,a[4])
    end
    local week=P.L("Weekly limit unavailable")
    if rank and rank.weekLeft then week=P.L("Weekly cap").."  ·  "..P.L("%s RP left"):format(num(rank.weekLeft)) end
    if rank and rank.maxed then week=P.L("Max rank") end
    text(8,438,360,27,week.."  /  "..P.L("Total").." "..num(rank and rank.total).." "..P.L("RP"),14,nil,nil,true)
    if canCompare then
        text(7,466,362,22,"Pace uses matching bonus periods only.",14,F.dim)
        action(493,"Compare rank scenarios","Trends",function() compare=true F:Refresh() end)
    else
        tip(481,"Estimates use matching bonus periods only.",
            "RP measures rank, separate from honor and rep.")
    end
end

-- Use whole-number ticks and at most four intervals. A measured zero gets
-- a 0..1 scale. A page without any readings has no invented numeric range.
local function trendAxis(peak)
    if not peak then return end
    local step=1
    while peak>step*4 do
        if peak<=step*8 then step=step*2 break end
        if peak<=step*20 then step=step*5 break end
        step=step*10
    end
    return step,max(1,math.ceil(peak/step))
end

-- The phone reuses textures across apps. Paint the data above the backing
-- and grid regardless of allocation order. Crop to keep a flat baseline.
local function column(x,y,w,h,color,layer)
    local t=F:Image(x,y,w,h,F.path.."Row.tga","ARTWORK",layer)
    t:SetTexCoord(.18,.82,.25,.75)
    t:SetVertexColor(P.rgb(color))
end

local function trends(d)
    local rows=d:Rows(field,source=="Session")
    if #rows==0 then
        scene(56,178)
        F:Icon("stats",156,116,64)
        text(6,254,364,38,"No matches in this view",21)
        tip(303,"iPeel needs match logs. Boasts don't count.",
            "Forever provides totals only.")
        action(380,"View Forever totals","History",function()
            preferred,page="Forever","Results"
            dirty=true
            reset()
        end)
        return
    end

    offset=min(offset,floor((#rows-1)/8)*8)
    local last=#rows-offset
    local first=max(1,last-7)
    picked=picked and min(last,max(first,picked)) or last
    local count=last-first+1
    local label,key=measures[metric][1],measures[metric][2]
    local peak,won=nil,0
    for i=first,last do
        local v=rows[i][key]
        if v then peak=max(peak or 0,v) end
        if rows[i].result==1 then won=won+1 end
    end
    glass(56,296)
    band(189,63,173,34,navy,.88,"Card",-5)
    band(45,270,318,52,navy,.53,"Card",-5)
    glyph("Trends",17,65,31)
    text(55,62,138,37,label,23,bright,"LEFT")
    text(196,64,78,32,P.L("%s W"):format(won),19,sea,"RIGHT",true)
    text(278,64,75,32,P.L("%s L"):format(count-won),19,rose,"RIGHT",true)

    local left,width,base,height=52,304,267,134
    local slot=width/count
    local step,n=trendAxis(peak)
    if step then
        for i=0,n do
            local y=base-floor(height*i/n+.5)
            text(7,y-11,39,22,num(i*step),14,cloud,"RIGHT",true)
            band(left,y,width,i==0 and 2 or 1,cloud,i==0 and .75 or .28,"Row",-3)
        end
    else
        text(14,146,348,46,"No readings for this metric yet.",17,cloud)
    end

    for i=first,last do
        local index=i
        local row=rows[i]
        local value=row[key]
        local x=left+(i-first)*slot
        local center=x+slot/2
        local size=min(46,floor(slot*.58))
        local color=row.result==1 and sea or rose
        if picked==i then
            band(x+2,102,slot-4,219,cloud,.14,"Row",-4)
            column(center-15,317,30,4,lemon,3)
        end
        local h=0
        if value and value>0 then
            h=max(1,floor(height*value/(n*step)+.5))
            column(center-size/2,base-h,size,h,color,1)
            if h>8 then column(center-size/2,base-h,size,2,bright,2) end
        elseif value==0 then
            column(center-size/2,base-1,size,3,color,2)
        end
        text(x,base-h-26,slot,24,value and num(value) or "?",count>5 and 15 or 18,bright,nil,true)
        text(x,271,slot,24,P.L(row.result==1 and "W" or "L"),17,color,nil,true)
        text(x,294,slot,21,row.code,14,cloud,nil,true)
        F:Button(x,102,slot,220,"",function() picked=index F:Refresh() end,false)
    end
    text(13,324,350,25,"Tap a bar for details. A ? means no reading.",14,cloud)

    local row=rows[picked]
    local when=row.ended and F:Read(date,"%b %d   %H:%M",row.ended)
    panel(362,130)
    text(16,366,197,28,P.mapNames[row.code],18,nil,"LEFT")
    text(214,366,145,28,when or "No date",14,F.dim,"RIGHT",when~=nil)
    text(16,394,130,23,row.result==1 and "Win" or row.rawResult==2 and "Loss (draw)" or "Loss",
        15,row.result==1 and win or loss,"LEFT")
    text(147,394,95,23,shortTime(row.seconds),15,F.dim)
    text(243,394,116,23,num(row.hk).." "..P.L("HKs"),15,F.dim,"RIGHT",true)

    -- The scorecard doubles as the metric selector. Keep the chosen game
    -- when switching measures so a missing reading stays attached to it.
    for i,item in ipairs(measures) do
        local choice=i
        local x=8+(i-1)*72
        local active=metric==choice
        if active then band(x+1,421,70,63,lemon,1,"App") end
        local value=row[item[2]]
        text(x+2,423,68,32,value and tostring(value) or "N/A",22,active and navy or F.fg)
        namedButton(x,420,72,66,item[1],function() metric=choice F:Refresh() end,
            active and navy or F.accent,15,2,34,2,26)
    end
    local function stepPage(delta)
        offset=offset+delta
        picked=nil
        F:Refresh()
    end
    if first>1 then pill(4,501,94,41,"Older",function() stepPage(8) end) end
    text(98,501,180,41,P.L("%s of %s"):format(first.."-"..last,#rows),16,F.dim,nil,true)
    if offset>0 then pill(278,501,94,41,"Newer",function() stepPage(-8) end) end
end

local function maps(d)
    for i,code in ipairs(P.order) do
        local id=code
        local s=stats(d,code)
        local y=56+(i-1)*79
        local selected=code==field
        if selected then
            band(4,y,368,75,F.card)
            band(4,y+11,4,52,gold,1,"Pill",0)
        end
        landscape(code,13,y+6,68,62)
        text(93,y+2,175,26,P.mapNames[code],17,selected and gold or F.fg,"LEFT")
        text(269,y+2,92,26,percent(s.wr),19,win,"RIGHT")
        local played=P.L("%s played"):format(num(s.n))
        local record=P.L("%s W"):format(num(s.w)).." · "..P.L("%s L"):format(num(s.l))
        text(93,y+29,186,22,played.." · "..record,14,F.dim,"LEFT",true)
        text(279,y+29,82,22,num(s.k).." "..P.L("K.O."),14,F.dim,"RIGHT",true)
        bar(93,y+57,266,6,s.wr,s.wr and loss or muted,win)
        F:Button(4,y,368,75,"",function() field=field~=id and id or nil reset() end,false)
    end
    local s=stats(d,field)
    panel(378,131)
    glyph("Trophy",15,384,26)
    local context=P.L(source=="Forever" and "Character objectives" or "Performance")
    text(50,384,305,26,(field or P.L("All BGs")).."   /   "..context,16,F.accent,"LEFT",true)
    if source=="Forever" and field then
        for i,key in ipairs(P.objectiveLabels[field]) do
            local y=414+(i-1)*29
            text(18,y,227,26,key,16,nil,"LEFT")
            text(251,y,105,26,num(s.objectives and s.objectives[i]),18,win,"RIGHT")
        end
    elseif source=="Forever" then
        metricCell(16,429,103,"Honorable",num(s.hk))
        metricCell(130,429,103,"Deaths",num(s.d))
        metricCell(244,429,103,"K/D",kd(s))
    else
        for i,m in ipairs({{"Best K.O.",num(s.max)},{"Win streak",num(s.best)},{"Honor/h",num(s.hour)}}) do
            metricCell(16+(i-1)*114,418,105,m[1],m[2])
        end
        local played=P.L("%s played"):format(shortTime(s.seconds))
        text(14,476,348,22,played.."   ·   "..num(s.hk).." "..P.L("HKs"),15,F.dim,nil,true)
    end
    text(7,515,362,28,source=="Forever" and "Tap a field for its objectives." or "Tap a field to filter all pages.",15,F.dim)
end

local function visible()
    return F.active and F.mode=="awake" and F.app=="stats" and not F.cover:IsShown()
end
local function sample()
    native=P:ReadCharacterStats()
    sampled,dirty,due=true,false,nil
    -- A cold log-in can expose the catalogue before its counters arrive.
    -- Two visible-only retries, then rely on invalidation or a manual read.
    if retries>0 and (not native or not native.all.w) then
        due=GetTime()+(retries==2 and 1 or 3)
        retries=retries-1
    end
end
F:Init(function()
    local watcher=CreateFrame("Frame")
    for _,event in ipairs({"PLAYER_ENTERING_WORLD","CRITERIA_UPDATE","MAJOR_FACTION_RENOWN_LEVEL_CHANGED"}) do
        pcall(watcher.RegisterEvent,watcher,event)
    end
    watcher:SetScript("OnEvent",function()
        dirty=true
        if visible() then due=min(due or math.huge,GetTime()+.6) end
    end)
end)
F:Tick(function(_,now)
    if not visible() then
        sampled,due,drawer=false,nil,nil
        return
    end
    if revision~=P:Dashboard().revision then
        dirty=true
        due=min(due or math.huge,now+.6)
    end
    if due and now>=due and not F.current then dirty=true F:Refresh() end
end)
local function dismiss()
    drawer=nil
    F:Refresh()
end

local function tabsBar()
    F:Image(4,554,368,79,media.."Ribbon.tga","BACKGROUND",-7)
    for i,name in ipairs(tabs) do
        local key=name
        local x=8+(i-1)*90
        local active=name==page
        if active then
            band(x+2,559,86,68,"375580",.96,"App")
            band(x+25,624,40,3,lemon,1,"Row",0)
        end
        glyph(name,x+28,563,34):SetAlpha(active and 1 or .8)
        namedButton(x,556,90,74,name,function()
            drawer,compare,page=nil,false,key
            reset()
        end,active and lemon or cloud,16,2,41,2,25)
    end
end

local function selector(key,x,w,icon,label)
    local active=drawer==key
    band(x,4,w,43,active and "205b94" or F.card,1,"Row")
    glyph(icon,x+10,12,26)
    local a=F:Icon("Chevron",x+w-27,18,15)
    a:SetVertexColor(P.rgb(active and bright or F.accent))
    -- Rotate using texture coordinates so recycled thumbnails keep their orientation.
    if active then a:SetTexCoord(0,0,1,0,0,1,1,1)
    else a:SetTexCoord(1,0,0,0,1,1,0,1) end
    namedButton(x,4,w,43,label,function()
        if active then dismiss() else drawer=key F:Refresh() end
    end,active and bright or F.fg,17,44,1,30,41,"LEFT")
end

local originGlyph={Session="Session",iPeel="Source",Forever="History"}
local function filters()
    if page=="Rank" then
        selector("field",4,368,"Filter",field or "All")
    else
        selector("field",4,179,"Filter",field or "All")
        selector("source",191,181,originGlyph[source],source)
    end
end

-- A picker replaces the body, never the navigation. No hidden hit areas or
-- overlay layers can intercept a selection, a swipe or a keyboard action.
local function choices()
    local isField=drawer=="field"
    local options=isField and short or page=="Trends" and {"iPeel","Session"} or sources
    local current=isField and (field or "All") or source
    scene(56,106)
    glyph(isField and "Maps" or "Settings",15,86,43)
    text(67,69,200,43,isField and "Select a battleground" or "Character",21,bright,"LEFT")
    text(67,112,200,36,isField and "Field" or "iPeel   /   "..historyNote(1),16,cloud,"LEFT")
    for i,key in ipairs(options) do
        local value=key
        local h=isField and 61 or 84
        local y=176+(i-1)*(h+4)
        local active=value==current
        local c=active and lemon or F.card
        band(4,y,368,h,c)
        if isField and value~="All" then landscape(value,15,y+7,52,h-14)
        else glyph(isField and "Maps" or originGlyph[value],19,y+h/2-21,42) end
        namedButton(4,y,368,h,key,function()
            if isField then
                field=value~="All" and value or nil
                compare=false
            else
                preferred=value
                if preferred=="Forever" then sample() end
            end
            drawer=nil
            reset()
        end,active and navy or F.fg,18,74,4,30,isField and 25 or 30,"LEFT")
        local note=isField and (P.mapNames[value] or "All battlegrounds") or sourceNote(value)
        text(78,y+(isField and 30 or 35),261,isField and 27 or 43,note,15,
            active and navy or F.dim,"LEFT",not isField)
        if active then band(345,y+h/2-6,12,12,navy,1,"Dot",1)
        else arrow(343,y+h/2-8) end
    end
    if not isField and page=="Trends" then text(10,443,356,37,"Forever provides totals only.",15,F.dim) end
    F:Button(5,504,366,41,"Back",dismiss,false,F.accent,17)
end

F:Register("stats",function()
    F:Title("PvP Stats",drawer and dismiss or nil)
    tone()
    local d=P:Dashboard()
    if owner~=d then
        owner,page,preferred,field,drawer=d,"Results",nil,nil,nil
        sampled,offset,metric,picked,lossRate,detail,compare=false,0,1,nil,false,false,false
    end
    if not sampled then retries=2 end
    if not sampled or dirty then sample() end
    revision=d.revision
    -- A login starts with the strongest verified character history. The
    -- optional Session lens never displaces it automatically. Trends needs
    -- rows, so visiting it temporarily leaves a totals-only source.
    source=preferred
    if not source then
        local a=native and native[field or "all"]
        local logged=d:Stats(field)
        source=a and (logged.n==0 or a.w and a.n>=logged.n) and "Forever" or "iPeel"
    end
    if page=="Trends" and source=="Forever" then source="iPeel" end
    filters()
    if drawer then choices()
    elseif page=="Rank" then rankView(d,P:ReadRank())
    elseif page=="Maps" then maps(d)
    elseif page=="Trends" then trends(d)
    else results(d,P:ReadRank()) end
    tabsBar()
end)
