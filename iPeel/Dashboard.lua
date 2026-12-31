-- Five pages share a report, map filter and queue selection. Queue
-- ticks only refresh ticket labels. No report control performs a game action.
local _, P = ...
local at, art, rgb = P.at, P.art, P.rgb
local gold, paper, mint, pink, dim, ink = "ffdc75","f7faff","55eed1","ff8c9e","b9cde4","0a1931"
local blue="83ccff"
local icons="Tablet\\Icons"
local surface,tab,focus,aurora="Tablet\\Tile","Tablet\\Tab","Tablet\\Focus","Tablet\\Aurora"
-- Keep the shared placement, translation and input contracts. The tablet
-- uses the native phone body face instead of the compact board type.
local function label(p,text,x,y,w,h,size,c,align)
    return P.label(p,text,x,y,w,h,size,c or paper,align,true)
end
local function button(p,x,y,w,h,txt,tip,fn,bg,size)
    -- Keep the phone's exact touch cue and mute switch in device mode.
    -- Compact mode still respects its individual key mix and muted IDs.
    local b=P.button(p,x,y,w,h,txt,tip,function(control,key)
        if P.Phone and P.Phone.active then P.Phone:Sound("tap") else P:Audio("Tap") end
        fn(control,key)
    end,bg,size)
    b.silent=true
    local title=b.title
    if P.uiLocale=="enUS" and STANDARD_TEXT_FONT and title:SetFont(STANDARD_TEXT_FONT,title.pfSize,"") then
        title.pfFont,title.pfLast=STANDARD_TEXT_FONT,nil
        P.Fit(title,txt)
    end
    function b:Tone(c)
        self.frameColor=c
        self.skin:SetVertexColor(rgb(c))
        self.skin:SetAlpha(self.highlighted and .81 or 1)
    end
    b:HookScript("OnEnter",function(s)
        if s.frameColor then s:Tone(s.frameColor) end
        s.title:SetShadowOffset(0,0)
    end)
    b:HookScript("OnLeave",function(s) if s.frameColor then s:Tone(s.frameColor) end end)
    if bg==focus then b:Tone("ffffff") title:SetTextColor(rgb(ink)) end
    return b
end
local fmt, floor, min, max = string.format, math.floor, math.min, math.max
local L=P.L
local function phrase(key,...) return fmt(L(key),...) end
local maps, order = P.mapNames, P.order
local ranks = {"Hated","Hostile","Unfriendly","Neutral","Friendly","Honored","Revered","Exalted"}
local results = {[0]="Loss","Win","Draw"}
local colors = {[0]=pink,mint,dim}
local fields = {{"k","K.O."},{"d","Deaths"},{"honor","Honor"},{"rep","Rep"},{"rp","RP"}}
-- Forever 1.60.1.71619, Blizzard_Statistics. Keys are stable statistic IDs,
-- never translated titles or positions within the (filtered) category.
-- Take a fresh snapshot on open. Native counters never enter the local ledger.
do
    local ids={
        WSG={52,105,1497,56,1115,395,586},
        AB={55,51,1496,59,1114,64348,64349},
        DS={64179,64176,64181,64182,64180,64350,64351,64352},
        AV={53,49,1495,57,1113,394,393},
    }
    local function readable(x)
        if issecretvalue and issecretvalue(x) then return false end
        return not canaccessvalue or canaccessvalue(x)
    end
    local function integer(x)
        if not readable(x) then return end
        if type(x)=="string" and x:match("^%d+$") then x=tonumber(x) end
        if type(x)=="number" and x>=0 and x<1e12 and x==floor(x) then return x end
    end
    local function scan(category,values)
        local n=integer(GetCategoryNumAchievements(category))
        if not n or n>1024 then return end
        for index=1,n do
            local ok,quantity,skip,id=pcall(GetStatistic,category,index)
            if ok and readable(skip) and not skip then
                id=integer(id)
                if id then values[id]=integer(quantity) end
            end
        end
    end
    local function outcomes(games,wins)
        if not games or not wins or wins>games then return {n=games} end
        return {n=games,w=wins,l=games-wins,t=0,wr=games>0 and wins/games or nil}
    end
    function P:ReadCharacterStats()
        if type(GetStatistic)~="function" or type(GetCategoryNumAchievements)~="function" then return end
        local values={}
        for _,category in ipairs({153,137,124,136}) do pcall(scan,category,values) end
        local snapshot={coverage=0}
        local games,wins=0,0
        local totals={k=0,d=0,hk=0}
        for code,list in pairs(ids) do
            local a=outcomes(values[list[1]],values[list[2]])
            a.k,a.d,a.hk=values[list[3]],values[list[4]],values[list[5]]
            a.objectives={values[list[6]],values[list[7]],values[list[8]]}
            if a.w then
                snapshot.coverage=snapshot.coverage+1
                games,wins=games+a.n,wins+a.w
            end
            for _,field in ipairs({"k","d","hk"}) do
                if totals[field] and a[field] then totals[field]=totals[field]+a[field]
                else totals[field]=nil end
            end
            snapshot[code]=a
        end
        local all=outcomes(values[839],values[840])
        if snapshot.coverage==4 then all=outcomes(games,wins) end
        all.k,all.d,all.hk=totals.k,totals.d,totals.hk
        snapshot.all=all
        if snapshot.coverage>0 or all.n then return snapshot end
        for code in pairs(ids) do
            local a=snapshot[code]
            if a.n or a.k or a.d or a.hk or next(a.objectives) then return snapshot end
        end
    end
end

local function number(n)
    if n==nil then return L("N/A") end
    return (tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function duration(n)
    if n==nil then return L("N/A") end
    if n>=3600 then return phrase("%dh %02dm",floor(n/3600),floor(n/60)%60) end
    return n<60 and phrase("%ds",n) or phrase("%d min",floor(n/60))
end
local function clock(n)
    if not n then return L("N/A") end
    return (n>=3600 and fmt("%d:",floor(n/3600)) or "")..fmt("%02d:%02d",floor(n/60)%60,n%60)
end
local function pct(s)
    return s.n>0 and fmt("%.1f%%",100*s.w/s.n) or "N/A"
end
local function ratio(s)
    local k,d=s.k,s.d
    if s.rated~=nil then k,d=s.pairedK,s.pairedD end
    if d and k then
        if d>0 then return fmt("%.2f",k/d) end
        if k>0 then return L("Deathless") end
    end
    return L("N/A")
end
local function wl(s)
    return phrase("%d W  /  %d L",s.w,s.l)..(s.t>0 and "  /  "..phrase("%d D",s.t) or "")
end
local function group(parent,x,y,w,h)
    return at(CreateFrame("Frame",nil,parent),x,y,w,h)
end
local function color(t,c,a)
    local r,g,b=rgb(c)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function solid(p,x,y,w,h,c,a,layer)
    return color(art(p,nil,x,y,w,h,layer or "BACKGROUND"),c,a)
end
local function glyph(p,id,x,y,w,h,tint,layer)
    local t=art(p,nil,x,y,w,h or w,layer)
    P.tile(t,icons,id)
    if tint then t:SetVertexColor(rgb(tint)) end
    return t
end
local scene={WSG=6,AB=3,DS=1,AV=10}
local function landscape(parent,code,x,y,w,h)
    return art(parent,"Atlas\\"..code..scene[code],x,y,w,h,"BORDER")
end
local function hero(f,code)
    P.tile(f,code..(P.horde and "H" or "A"))
end
local function portrait(t,code,top,bottom)
    local i=({WSG=0,AB=1,DS=2,AV=3})[code]
    local u=(i%2)*.25+((i<2)==P.horde and .5 or 0)
    local v=floor(i/2)*.5
    P.tile(t,"DashHeroes")
    t:SetTexCoord(u+.001,u+.249,v+top*.5+.001,v+bottom*.5-.001)
end
local function pane(p,x,y,w,h)
    local f=group(p,x,y,w,h)
    art(f,surface,0,0,w,h,"BACKGROUND")
    return f
end
local function heading(p,x,y,w,text)
    solid(p,x,y+6,4,20,gold)
    return label(p,text,x+14,y,w-14,32,21,paper,"LEFT")
end
local function value(f,text,c)
    if f.baseSize and f.pfSize~=f.baseSize then
        f.pfSize=f.baseSize
        f:SetFont(f.pfFont,f.pfSize,"")
    end
    P.Fit(f,text)
    if c then f:SetTextColor(rgb(c)) end
end
local function sized(p,x,y,w,h,size,c,align)
    local f=label(p,"",x,y,w,h,size,c,align)
    f.baseSize=size
    return f
end
local function stat(p,x,y,w,h,title,c,size)
    label(p,title,x,y+h-18,w,18,14,dim)
    return sized(p,x,y,w,h-17,size or 34,c or paper)
end
local function choice(p,x,y,w,h,txt,tip,fn,size)
    local b=button(p,x,y,w,h,txt,tip,fn,tab,size or 16)
    local line=art(b,tab,2,2,w-4,h-4,"BORDER")
    function b:Select(yes,row)
        self:Tone(yes and (row and blue or gold) or row and "203b59" or "355471")
        self.title:SetTextColor(rgb(yes and not row and ink or paper))
        line:SetShown(not yes or row)
        line:SetVertexColor(rgb(row and (yes and "224872" or "1b3250") or "243f60"))
    end
    b:Select(false)
    return b
end
-- Only the active page animates. Stop after the entrance and one glint,
-- including on reduced motion, minimize or a rapid change of tabs.
local function motion(fn)
    local work=P.lobby.animating
    if work then work[#work+1]=fn end
    fn(1,1)
end
local function strip(p,x,y,w,h)
    solid(p,x,y,w,h,"385473")
    local t=solid(p,x,y,w,h,mint,1,"ARTWORK")
    local glint=solid(p,x,y,1,h,"fff9cd",.55,"OVERLAY")
    glint:Hide()
    return function(rep)
        local k=max(0,min(1,rep.fraction or (rep.remaining and 1-rep.remaining/42000 or 0)))
        t:SetShown(k>0)
        glint:Hide()
        if k>0 then
            motion(function(part,sweep)
                local progress=k*part
                t:SetWidth(max(1,w*progress))
                t:SetTexCoord(0,progress,0,1)
                local span=min(w*k*.24,33)
                local show=sweep>0 and sweep<1 and span>6
                glint:SetShown(show)
                if show then
                    at(glint,x+(w*k-span)*sweep,y,span,h)
                    glint:SetAlpha(.8*math.sin(math.pi*sweep))
                end
            end)
        end
    end
end
local function progress(p,x,y,w,h)
    local name=sized(p,x,y,w-159,22,18,paper,"LEFT")
    local amount=label(p,"",x+w-159,y,159,22,15,dim,"RIGHT")
    local fill=strip(p,x,y+30,w,h)
    return function(rep,code)
        value(name,rep.name or maps[code])
        value(amount,rep.remaining and number(42000-rep.remaining).." / 42,000" or "Rep unavailable")
        fill(rep)
    end
end
local function recordButton(p,x,y,w,fn)
    local b=button(p,x,y,w,41,"PROJECTION","Plan the climb to Exalted",fn,focus,15)
    at(b.title,4,0,w-30,38)
    value(b.title,"PROJECTION")
    glyph(b,6,w-34,10,20,20,ink)
    return b
end

-- Dashboard state is independent of the tactical map and of the selected wait.
local function filters(p,x,y)
    local list={}
    for i=0,4 do
        local code=order[i]
        list[i]=choice(p,x+i*75,y,70,33,code or "All BGs",maps[code] or "All battlegrounds",function()
            local l=P.lobby
            l.filter,l.pick,l.scroll,l.goal=code,nil,0,nil
            l.rep=code or l.selected
            P:DrawReport()
        end)
    end
    p.filters=list
    return function(selected) for i=0,4 do list[i]:Select(selected==order[i]) end end
end
local function radar(p,x,y)
    local size=76
    local arcs={}
    for layer,c in ipairs({pink,"415d7e",mint}) do
        local parts={}
        for q=0,3 do
            -- Overlap internal edges so independent pixel rounding cannot expose
            -- the panel at nine o'clock. Keep the outer diameter unchanged.
            local seam=1
            local t=art(p,"DashSlices",x+((q<2) and size-seam or 0),y+((q==1 or q==2) and size-seam or 0),size+seam,size+seam)
            if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
            if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
            t:SetVertexColor(rgb(c))
            parts[q]=t
        end
        arcs[layer]=parts
    end
    local center=sized(p,x+23,y+49,106,41,28,paper)
    label(p,"WIN RATE",x+24,y+88,104,18,13,mint)
    local function segment(i,n)
        for q=0,3 do
            local v=max(0,min(25,n-q*25))
            local t=arcs[i][q]
            t:SetShown(v>0)
            if v>0 then
                local slot=q*26+v
                local u,r=slot%12*80/1024,floor(slot/12)*80/1024
                local inset=.5/1024
                t:SetTexCoord(u+inset,u+80/1024-inset,r+inset,r+80/1024-inset)
            end
        end
    end
    return function(s)
        value(center,pct(s))
        segment(1,s.n>0 and 100 or 0)
        segment(2,s.n>0 and floor((s.w+s.t)*100/s.n+.5) or 100)
        motion(function(part)
            segment(3,s.n>0 and floor(s.w*100*part/s.n+.5) or 0)
        end)
    end
end
local function comparison(p)
    heading(p,18,15,152,"WIN RATE")
    local function switch(localOnly)
        local l=P.lobby
        if not l.fake then
            l.useLocal=localOnly
            if not localOnly then l.native=P:ReadCharacterStats() end
            P:DrawReport(true)
        end
    end
    p.character=choice(p,177,16,101,32,"Forever","Character totals",function() switch(false) end)
    p.localLog=choice(p,283,16,102,32,"iPeel","Tracked here",function() switch(true) end)
    local all=choice(p,397,16,92,32,"All BGs","Clear map filter",function()
        local l=P.lobby
        l.filter,l.pick,l.scroll,l.goal,l.rep=nil,nil,0,nil,l.selected
        P:DrawReport()
    end)
    p.all=all
    local draw=radar(p,19,54)
    local subtitle=label(p,"",188,64,303,22,15,dim,"LEFT")
    local wins=stat(p,177,91,86,62,"WINS",mint,38)
    local losses=stat(p,271,91,86,62,"LOSSES",pink,38)
    local games=stat(p,366,91,94,62,"MATCHES",paper,38)
    local foot=sized(p,188,158,304,23,16,dim,"LEFT")
    label(p,"Draws count as losses",188,181,300,20,14,dim,"LEFT")
    p.rows={}
    for i,key in ipairs(order) do
        local code=key
        local b=choice(p,21,215+(i-1)*49,467,45,"",phrase("Filter by %s",L(maps[code])),function()
            local l=P.lobby
            l.filter,l.rep,l.pick,l.scroll,l.goal=code,code,nil,0,nil
            P:DrawReport()
        end)
        p.rows[code]=b
        b.face=art(b,nil,1,0,44,44)
        label(b,maps[code],55,3,176,22,16,paper,"LEFT")
        b.tally=sized(b,232,3,148,22,15,dim,"RIGHT")
        b.rate=sized(b,383,1,82,42,24,paper)
        solid(b,56,30,322,7,"587292",1,"ARTWORK")
        b.win=solid(b,56,30,1,7,mint,1,"ARTWORK")
        b.loss=solid(b,56,30,1,7,pink,1,"ARTWORK")
    end
    return function(l,native)
        local function stats(code)
            if native then return l.native and l.native[code or "all"] or {} end
            return l.data:Stats(code)
        end
        p.character:SetShown(not l.fake)
        p.localLog:SetShown(not l.fake)
        p.character:Select(native)
        p.localLog:Select(not native)
        local s=stats(l.filter)
        all:Select(not l.filter)
        value(subtitle,(native and L("Character totals") or L("Tracked here")).."   /   "..(l.filter or L("ALL BGs")))
        draw(s.w and s or {n=0})
        value(wins,number(s.w)) value(losses,number(s.l)) value(games,number(s.n))
        local line=phrase("%s KO    %s deaths    %s K/D",number(s.k),number(s.d),ratio(s))
        if not native and s.n==0 then
            line=P.uiLocale=="enUS" and "No results yet. Ink budget intact." or "No results recorded yet"
        end
        if native and not s.w then line="Incomplete counters" end
        value(foot,line)
        for code,b in pairs(p.rows) do
            local a=stats(code)
            hero(b.face,code)
            b:Select(l.filter==code,true)
            value(b.tally,a.w and wl(a) or a.n and phrase("%s matches",number(a.n)) or "N/A")
            value(b.rate,a.w and pct(a) or "N/A")
            local w,d=a.w or 0,a.l or 0
            b.win:SetShown(w>0) b.loss:SetShown(d>0)
            if w>0 then motion(function(part) b.win:SetWidth(max(1,322*w*part/a.n-(d>0 and 2 or 0))) end) end
            if d>0 then
                local width=max(1,322*d/a.n)
                at(b.loss,378-width,30,width,7)
            end
            b.tip=native and L(maps[code]).." / "..(a.n and phrase("%s matches",number(a.n)) or L("N/A"))
                or phrase("%s   /   %d matches   /   %d scorecards",L(maps[code]),a.n,a.rated or 0)
        end
    end
end
local function reputationStrip(p)
    glyph(p,2,28,19,44,44,gold)
    local tier=label(p,"",85,14,108,20,14,dim,"LEFT")
    label(p,"EXALTED",85,32,98,36,22,gold,"LEFT")
    local track=progress(p,194,16,388,15)
    local gap=stat(p,593,16,128,54,"POINTS LEFT")
    local left=stat(p,735,16,132,54,"EST. MATCHES",gold)
    p.detail=recordButton(p,883,21,150,function()
        local l=P.lobby
        l.page,l.rep,l.goal="rep",l.filter or l.selected or "AB",nil
        P:DrawReport(true)
    end)
    return function(l)
        local code=l.filter or l.selected
        local r=code and l.data:Rep(code) or {name="Select a battleground"}
        value(tier,code and L((ranks[r.rank] or "N/A"):upper()).."  /  "..code or "GOAL")
        track(r,code)
        value(gap,number(r.remaining)) value(left,number(r.mixed))
    end
end
-- A missing observation breaks the path. The plotted time slots still have
-- working hit areas, so a result can be inspected even without a scorecard.
local function recent(p)
    art(p,aurora,15,12,501,85)
    glyph(p,1,29,29,49,49,blue)
    local scope=label(p,"",92,24,218,19,14,paper,"LEFT")
    local summary=sized(p,92,43,215,32,21,paper,"LEFT")
    local kills=stat(p,307,24,52,55,"KO",paper,30)
    local deaths=stat(p,361,24,56,55,"DEATHS",paper,30)
    local kd=stat(p,420,24,86,55,"K/D",paper,30)
    heading(p,18,108,274,"iPeel · RECENT FORM")
    local info=label(p,"",299,110,210,28,15,dim,"RIGHT")
    p.metrics={}
    for i,field in ipairs(fields) do
        local index=i
        p.metrics[i]=choice(p,21+(i-1)*98,150,93,32,field[2],phrase("Plot %s",L(field[1]=="rp" and "Rank points" or field[2])),function()
            P.lobby.metric=index
            P:DrawReport(true)
        end)
    end
    local axes={}
    for i=1,3 do
        local y=204+(i-1)*53
        axes[i]=sized(p,5,y-11,43,21,14,dim,"RIGHT")
        for j=0,37 do solid(p,55+j*12,y,6,1,"c0dffc",.29) end
    end
    local empty=label(p,"",40,205,450,52,19,dim)
    solid(p,50,355,458,34,"091c33",.76,"BORDER")
    solid(p,49,355,3,34,gold,1,"BORDER")
    local pickLabel=label(p,"",63,356,193,32,17,gold,"LEFT")
    local pickValue=label(p,"",260,356,236,32,17,paper,"RIGHT")
    local mean=label(p,"",50,394,207,22,16,dim,"LEFT")
    local trend=label(p,"",258,394,251,22,16,dim,"RIGHT")
    local points,lines={},{}
    p.points=points
    local function describe(i)
        local r=points[i] and points[i].row
        if not r then pickLabel:SetText("") pickValue:SetText("") return end
        local field=fields[P.lobby.metric]
        value(pickLabel,r.code.."   /   "..L(results[r.result]))
        value(pickValue,number(r[field[1]]).." "..L(field[2]).."    "..duration(r.seconds))
    end
    for i=1,12 do
        local index=i
        local b=button(p,0,195,35,157,"",nil,function()
            P.lobby.pick=index
            for j,item in ipairs(points) do
                item.halo:SetShown(j==index and item.known)
                item.cursor:SetShown(j==index)
            end
            describe(index)
        end,false)
        b.cursor=solid(b,17,0,1,128,gold,.55)
        b.dot=glyph(b,8,9,0,18)
        b.halo=glyph(b,11,6,0,24,24,blue,"OVERLAY")
        b.outcome=label(b,"",0,127,35,24,16,mint)
        b:HookScript("OnEnter",function() describe(index) b.halo:SetShown(b.known) end)
        b:HookScript("OnLeave",function()
            b.halo:SetShown(b.known and index==P.lobby.pick)
            if P.lobby.pick then describe(P.lobby.pick) end
        end)
        points[i]=b
        if i>1 then
            local area={}
            for j=1,16 do
                area[j]=art(p,"DashSlices",0,0,1,1)
                area[j]:SetVertexColor(.27,.92,1)
            end
            local path
            if p.CreateLine then
                path=p:CreateLine(nil,"OVERLAY")
                path:SetColorTexture(rgb(blue))
                path:SetThickness(3.5)
            end
            lines[i]=function(a,b,alpha)
                if alpha then
                    if path then path:SetAlpha(alpha) end
                    for _,t in ipairs(area) do t:SetAlpha(alpha) end
                    return
                end
                local show=a and b and a.known and b.known or false
                if path then
                    path:SetShown(show)
                    if show then
                        path:SetStartPoint("TOPLEFT",p,a.x,-a.y)
                        path:SetEndPoint("TOPLEFT",p,b.x,-b.y)
                    end
                end
                for j,t in ipairs(area) do
                    if show then
                        local w=(b.x-a.x)/16
                        local y=a.y+(b.y-a.y)*(j-.5)/16
                        local height=310-y
                        t:SetShown(height>0)
                        if height>0 then
                            local origin=floor(a.x+(j-1)*w+.5)
                            at(t,origin,y,floor(a.x+j*w+.5)-origin,height)
                            t:SetTexCoord(.01,.023,(896-height)/1024,896/1024)
                        end
                    else t:Hide() end
                end
            end
        end
    end
    return function(l)
        local s=l.data:Stats(l.filter,true)
        value(scope,L("SESSION").."   /   "..(l.filter or L("ALL BGs")))
        local games=P.locale=="ruRU" and phrase("%s matches",number(s.n)) or number(s.n).." "..L(s.n==1 and "MATCH" or "MATCHES")
        value(summary,games.."   "..wl(s))
        value(kills,number(s.k)) value(deaths,number(s.d)) value(kd,ratio(s))
        local field=fields[l.metric]
        local key=field[1]
        for i,b in ipairs(p.metrics) do b:Select(l.metric==i) end
        local rows=l.data:Rows(l.filter)
        local n=min(12,#rows)
        local sum,high,count,previous,prior=0,1,0,0,0
        for j=max(1,#rows-23),#rows do
            local v=rows[j][key]
            if v then
                if j>#rows-12 then
                    count,sum,high=count+1,sum+v,max(high,v)
                else previous,prior=previous+v,prior+1 end
            end
        end
        value(info,n==0 and "Last 12 matches" or phrase("Last %d   /   %d measured",n,count))
        local step=high<20 and 4 or 40
        local peak=math.ceil(high/step)*step
        for i,v in ipairs({peak,peak/2,0}) do value(axes[i],count>0 and number(v) or "") end
        value(empty,n==0 and "Finish a battleground to start tracking." or count==0 and "No readings for this metric yet." or "")
        l.pick=n>0 and min(l.pick or n,n) or nil
        for i,b in ipairs(points) do
            local r=i<=n and rows[#rows-n+i]
            b.row=r
            b:SetShown(not not r)
            if r then
                local v=r[key]
                b.known=v~=nil
                b.x,b.y=79+(i-1)*404/max(n-1,1),310-(v or 0)*106/peak
                at(b,b.x-17.5,190,35,160)
                at(b.dot,8.5,b.y-199,18,18)
                at(b.halo,5.5,b.y-202,24,24)
                P.tile(b.dot,icons,8)
                b.dot:SetVertexColor(rgb(colors[r.result]))
                b.dot:SetShown(b.known)
                b.halo:SetShown(b.known and l.pick==i)
                b.cursor:SetShown(l.pick==i)
                value(b.outcome,({[0]="L","W","D"})[r.result],colors[r.result])
            end
            if i>1 then lines[i](points[i-1],r and b or nil) end
        end
        if count>0 then
            motion(function(part)
                for i=1,n do
                    local progress=max(0,min(1,part*n-i+1))
                    points[i].dot:SetAlpha(progress)
                    points[i].halo:SetAlpha(progress)
                    if i>1 then lines[i](points[i-1],points[i],progress) end
                end
            end)
        end
        describe(l.pick)
        value(mean,count>0 and phrase("Average  %.1f %s",sum/count,L(field[2])) or "")
        if count==12 and prior==12 then
            local delta=(sum-previous)/12
            value(trend,phrase("%+.1f  vs previous 12",delta),delta==0 and dim or (delta>0)~=(key=="d") and mint or pink)
        else trend:SetText("") end
    end
end

local objectiveKeys={
    WSG={"Flags captured","Flags returned"},
    AB={"Bases assaulted","Bases defended"},
    DS={"Bases assaulted","Bases defended","Flags captured"},
    AV={"Towers captured","Towers defended"},
}
P.objectiveLabels=objectiveKeys
local function objectives(p)
    art(p,aurora,15,12,501,85)
    glyph(p,3,25,26,52,52,gold)
    label(p,"PvP RANK",85,22,180,22,18,paper,"LEFT")
    p.rankValue=sized(p,85,44,268,31,21,paper,"LEFT")
    p.openRank=choice(p,359,34,134,36,"Next rank","PvP RANK",function()
        P.lobby.page="rank"
        P:DrawReport(true)
    end)
    heading(p,18,102,291,"OBJECTIVES")
    p.coverage=sized(p,307,105,200,28,15,dim,"RIGHT")
    p.rows={}
    for i,code in ipairs(order) do
        local r=group(p,20,145+(i-1)*62,490,58)
        solid(r,0,0,490,58,"254768",.58)
        local id=code
        local photo=landscape(r,id,0,0,76,58)
        photo:SetTexCoord(.15,.85,0,1)
        photo:SetAlpha(.32)
        r.mark=solid(r,0,0,4,58,gold,1,"ARTWORK")
        label(r,code,6,1,64,55,19,gold)
        r.filter=button(r,0,0,490,58,"",phrase("Filter by %s",L(maps[code])),function()
            local l=P.lobby
            local filter
            if l.filter~=id then filter=id end
            l.filter,l.rep,l.pick,l.scroll,l.goal=filter,filter or l.selected,nil,0,nil
            P:DrawReport()
        end,false)
        local width=410/#objectiveKeys[code]
        for j,key in ipairs(objectiveKeys[code]) do
            r[j]=stat(r,70+(j-1)*width,3,width-4,49,key,paper,24)
        end
        p.rows[code]=r
    end
    p.note=sized(p,22,394,485,22,15,dim,"LEFT")
    return function(l)
        local rank=l.rank
        value(p.rankValue,rank and number(rank.level).."   /   "..(rank.maxed and L("Max rank") or phrase("%s pts left",number(rank.remaining))) or "Rank unavailable")
        value(p.coverage,phrase("%d/4 maps",l.native and l.native.coverage or 0))
        for _,code in ipairs(order) do
            local r=p.rows[code]
            r.mark:SetShown(code==l.filter)
            local a=l.native and l.native[code]
            for i,f in ipairs(r) do value(f,number(a and a.objectives[i])) end
        end
        local s=l.native and l.native[l.filter or "all"]
        value(p.note,s and L("HONORABLE KILLS").."   "..number(s.hk).."   /   "..L("Forever").."   ·   "..(l.filter or L("ALL BGs")) or "No character data. Try iPeel.")
    end
end

local function overview(p)
    local left=pane(p,21,199,510,428)
    local right=pane(p,543,199,530,428)
    local nativePane=pane(p,543,199,530,428)
    local foot=pane(p,21,639,1052,89)
    p.left,p.right,p.foot,p.native=left,right,foot,nativePane
    local a,b,c,d=comparison(left),recent(right),reputationStrip(foot),objectives(nativePane)
    return function(l)
        local native=not l.fake and (l.useLocal==false or l.useLocal==nil and l.native~=nil)
        right:SetShown(not native)
        nativePane:SetShown(native)
        a(l,native)
        if native then d(l) else b(l) end
        c(l)
    end
end

-- A sort changes the viewport, never live history, tie order or the ledger.
-- Sorting a second time reverses, a third restores the incoming chronology.
local fieldKeys={[3]="k",[4]="d",[6]="hk",[7]="honor",[8]="rep",[9]="seconds",[10]="rp"}
local function orderRows(list,key,ascending)
    local order={}
    local peak=0
    for i,r in ipairs(list) do
        order[r]=i
        peak=max(peak,r[key or "honor"] or 0)
    end
    if key then
        table.sort(list,function(a,b)
            -- The display walks this list backwards.
            if a[key]==b[key] then return order[a]<order[b] end
            if not a[key] then return true end
            if not b[key] then return false end
            if ascending then return a[key]>b[key] end
            return a[key]<b[key]
        end)
    end
    return peak
end

local function session(p)
    local f=pane(p,21,199,1052,530)
    local title=heading(f,18,12,292,"CURRENT SESSION")
    local function setHistory(history)
        local l=P.lobby
        l.history,l.scroll,l.change=history,0,nil
        P:DrawReport()
    end
    p.now=choice(f,331,12,145,33,"SESSION","CURRENT SESSION",function() setHistory(false) end)
    p.history=choice(f,483,12,157,33,"History","Tracked here",function() setHistory(true) end)
    local filter=filters(f,657,12)
    p.filters=f.filters
    local top,extra={},{}
    local labels={"MATCHES","WINS","LOSSES","WIN RATE","KO","DEATHS","K/D"}
    for i,title in ipairs(labels) do
        local x=20+(i-1)*146
        art(f,tab,x,56,140,83):SetVertexColor(rgb("203f60"))
        top[i]=stat(f,x+7,67,126,60,title,({[2]=mint,[3]=pink,[7]=gold})[i])
    end
    for i,title in ipairs({"HONORABLE KILLS","HONOR","HONOR / BG HOUR","REPUTATION","TIME IN BG","WIN STREAK"}) do
        extra[i]=stat(f,21+(i-1)*169,146,165,50,title,paper,24)
    end
    solid(f,20,205,1012,1,"405a73")
    p.coverage=sized(f,21,210,1010,26,15,dim,"LEFT")
    local tableArea=group(f,20,242,1012,223)
    local widths={203,95,68,81,96,70,105,96,111,87}
    local titles={"BATTLEGROUND","RESULT","KO","DEATHS","K/D","HK","HONOR","REP","DURATION","RP"}
    solid(tableArea,0,0,1012,31,"243f60")
    local rows={}
    p.rows=rows
    p.sortButtons={}
    local left=0
    local function sort(index)
        local l=P.lobby
        if l.sortColumn~=index then l.sortColumn,l.lowFirst=index,false
        elseif not l.lowFirst then l.lowFirst=true
        else l.sortColumn,l.lowFirst=nil,nil end
        l.scroll=0
        P:DrawReport()
    end
    for col,w in ipairs(widths) do
        local index=col
        if fieldKeys[col] then
            local b=button(tableArea,left,0,w,31,"","Sort highest, lowest, then newest",function() sort(index) end,false)
            p.sortButtons[col]=b
            b.x,b.w=left+8,w-16
            b.cue=solid(b,8,28,w-16,2,blue,.5)
        end
        left=left+w
    end
    for i=0,6 do
        local row=group(tableArea,0,i*32,1012,32)
        rows[i]=row
        if i>0 then
            if i%2==0 then solid(row,0,0,1012,32,"9bd3ff",.06) end
            row.face=art(row,nil,9,2,29,29)
            row.mark=solid(row,0,29,1,2,blue,.85)
        end
        local x=0
        for col,w in ipairs(widths) do
            local margin=col==1 and i~=0 and 45 or 9
            row[col]=sized(row,x+margin,0,w-margin-10,31,i==0 and 15 or 17,i==0 and gold or paper,col==1 and "LEFT" or "RIGHT")
            if i==0 then value(row[col],titles[col]) end
            x=x+w
        end
    end
    local empty=label(tableArea,"",50,70,912,58,20,dim)
    local caption=sized(f,20,477,540,35,16,dim,"LEFT")
    local function scroll(delta)
        P.lobby.scroll=max(0,P.lobby.scroll+delta)
        P:DrawReport()
    end
    tableArea:EnableMouseWheel(true)
    tableArea:SetScript("OnMouseWheel",function(_,delta) scroll(-delta) end)
    p.next=choice(f,685,478,83,34,"Older","Older matches",function() scroll(6) end)
    p.back=choice(f,571,478,93,34,"Newer","Newer matches",function() scroll(-6) end)
    p.reset=choice(f,856,478,175,34,"New session","Start a new session. Keep records and reputation.",function()
        local l=P.lobby
        if not l.resetUntil or l.resetUntil<GetTime() then
            l.resetUntil=GetTime()+4
            value(p.reset.title,"Reset all BGs?")
            C_Timer.After(4,function()
                if l.resetUntil and l.resetUntil<=GetTime() then l.resetUntil=nil value(p.reset.title,"New session") end
            end)
            return
        end
        l.resetUntil,l.filter,l.scroll,l.change=nil,nil,0,L("New session. Records and reputation kept.")
        l.sortColumn,l.lowFirst=nil,nil
        l.data:ResetSession()
        P:DrawReport()
    end)
    return function(l)
        l.resetUntil=nil
        value(p.reset.title,"New session")
        filter(l.filter)
        p.history:Select(l.history)
        p.now:Select(not l.history)
        p.reset:SetShown(not l.history)
        value(title,l.history and "TRACKED HISTORY" or "CURRENT SESSION")
        local a=l.data:Stats(l.filter,not l.history)
        for i,v in ipairs({number(a.n),number(a.w),number(a.l),pct(a),number(a.k),number(a.d),ratio(a)}) do value(top[i],v) end
        for i,v in ipairs({number(a.hk),number(a.honor),number(a.hour),number(a.rep),duration(a.seconds),number(a.streak)}) do value(extra[i],v) end
        -- Give incomplete samples space without repeating every complete count.
        local gaps={}
        local function measured(label,n)
            if (n or 0)<a.n then gaps[#gaps+1]=label.." "..(n or 0) end
        end
        measured("K/D",a.rated)
        measured("HK",a.hkN)
        measured("Honor",a.honorN)
        measured("Rep",a.repN)
        measured("Time",a.timeN)
        measured("Honor/h",a.paired)
        local detail=a.n==0 and "No results"
            or #gaps==0 and (a.n==1 and "One match measured" or phrase("All %d matches measured",a.n))
            or phrase("Partial samples out of %d    ",a.n)..table.concat(gaps,"   /   ")
        local coverageText=phrase("Newest first   /   Draws in losses  %d   /   %s",a.draws or 0,detail)
        local col=l.sortColumn
        local list=l.data:Rows(l.filter,not l.history)
        local peak=orderRows(list,fieldKeys[col],l.lowFirst)
        for j,b in pairs(p.sortButtons) do
            color(b.cue,col==j and gold or blue,col==j and 1 or .4)
            value(rows[0][j],titles[j],col==j and gold or blue)
        end
        local measure=p.sortButtons[col or 7]
        if col then
            local first=L(titles[col]).." "..(l.lowFirst and "low first" or "high first")
            local tail=coverageText:match("/.*$")
            coverageText=first.."   "..(tail or coverageText)
        end
        value(p.coverage,coverageText)
        value(p.next.title,col and "Next" or "Older")
        value(p.back.title,col and "Prev" or "Newer")
        p.next.tip=col and "Next matches" or "Older matches"
        p.back.tip=col and "Previous matches" or "Newer matches"
        l.scroll=min(l.scroll,max(0,#list-6))
        value(empty,#list==0 and "No completed matches in this selection." or "")
        for i,row in ipairs(rows) do
            local r=list[#list-l.scroll-i+1]
            row:SetShown(not not r)
            if r then
                hero(row.face,r.code)
                local points=r[fieldKeys[col] or "honor"]
                row.mark:SetShown(points and points>0 or false)
                if points and points>0 then
                    local length=max(2,measure.w*points/peak)
                    at(row.mark,measure.x+measure.w-length,29,length,2)
                    color(row.mark,col and gold or blue,.76)
                end
                for j,v in ipairs({maps[r.code],results[r.result],number(r.k),number(r.d),ratio(r),number(r.hk),
                        number(r.honor),r.rep and "+"..number(r.rep) or "N/A",duration(r.seconds),number(r.rp)}) do
                    value(row[j],v,j==2 and colors[r.result] or paper)
                end
            end
        end
        p.next:SetShown(l.scroll+6<#list)
        p.back:SetShown(l.scroll>0)
        value(caption,(#list>0 and phrase("%d-%d of %d",l.scroll+1,min(l.scroll+6,#list),#list).."    /    " or "")..(l.history and L("Up to 64 per map. Totals cover all tracked games.") or l.change or L("KO counts personal killing blows. HK includes assists.")))
    end
end
local function records(p)
    local f=pane(p,21,199,1052,530)
    heading(f,18,14,405,"PERSONAL RECORDS")
    label(f,"SINCE TRACKING BEGAN",722,15,308,31,16,dim,"RIGHT")
    local cards={}
    for i,code in ipairs(order) do
        local b=group(f,20+(i-1)*256,58,244,420)
        local id=code
        b.open=button(b,0,0,244,420,"",L("History").."   /   "..L(maps[code]),function()
            local l=P.lobby
            l.page,l.history,l.filter,l.rep,l.goal,l.scroll,l.pick="session",true,id,id,nil,0,nil
            l.sortColumn,l.lowFirst=nil,nil
            P:DrawReport(true)
        end,false)
        cards[code]=b
        solid(b,0,0,244,420,"416181")
        solid(b,1,1,242,418,"102139")
        solid(b,1,1,242,112,({"164461","675132","21676d","363a77"})[i])
        local t=landscape(b,code,1,1,242,112)
        t:SetAlpha(.76)
        b.face=art(b,nil,2,1,148,112)
        glyph(b,2,188,12,41,41,gold)
        solid(b,151,62,85,25,"091b30",.93,"ARTWORK")
        b.matches=sized(b,154,62,79,25,15,paper)
        solid(b,0,113,244,3,gold)
        solid(b,1,116,242,35,"091b30")
        label(b,maps[code]:upper(),1,116,242,35,20)
        label(b,"BEST K/D",2,157,240,20,15,dim)
        b.kd=sized(b,10,176,224,49,44,gold)
        b.pair=label(b,"",3,223,238,21,16,dim)
        for j,title in ipairs({"Most KO","Deathless","Overall K/D","Win streak","Honor in one BG"}) do
            local y=249+(j-1)*33
            solid(b,13,y,218,1,"29405d")
            label(b,title,13,y,124,32,16,dim,"LEFT")
            b[j]=sized(b,138,y,93,32,18,paper,"RIGHT")
        end
    end
    p.cards=cards
    label(f,"Best K/D requires a death. Deathless games have a separate record. Overall K/D uses all readable scorecards. Streaks and honor start with detailed tracking.",21,482,1011,37,16,dim,"LEFT")
    return function(l)
        for code,b in pairs(cards) do
            portrait(b.face,code,0,.757)
            local s=l.data:Stats(code)
            value(b.matches,phrase("%s BGs",number(s.n)))
            value(b.kd,s.bestKD and fmt("%.2f",s.bestKD) or "N/A")
            value(b.pair,s.bestK and phrase(s.bestD==1 and "%s KO  /  %s death" or "%s KO  /  %s deaths",number(s.bestK),number(s.bestD)) or s.bestKD and "Legacy ratio" or "No finite ratio yet")
            for j,v in ipairs({number(s.max),s.clean and s.clean>0 and number(s.clean).." "..L("KO") or "N/A",ratio(s),number(s.best),number(s.bestHonor)}) do value(b[j],v) end
        end
    end
end
local function reputation(p)
    local sidebar=pane(p,21,199,378,530)
    local f=pane(p,412,199,661,530)
    heading(sidebar,18,14,230,"REPUTATIONS")
    local team=label(sidebar,"",244,14,114,33,17,gold,"RIGHT")
    p.maps={}
    for i,id in ipairs(order) do
        local code=id
        local b=choice(sidebar,18,63+(i-1)*112,342,101,"",maps[code],function()
            P.lobby.rep,P.lobby.goal=code,nil
            P:DrawReport()
        end)
        p.maps[code]=b
        b.face=art(b,nil,3,7,91,91)
        label(b,maps[code]:upper(),99,11,235,26,21,paper,"LEFT")
        b.rankText=label(b,"",99,41,233,21,16,dim,"LEFT")
        b.gauge=strip(b,100,71,222,10)
    end
    heading(f,19,14,460,"ROAD TO EXALTED")
    local map=label(f,"",509,14,129,31,19,gold,"RIGHT")
    local bar=progress(f,24,65,613,23)
    local part=label(f,"",23,126,400,24,17,dim,"LEFT")
    local left=label(f,"",424,126,213,24,17,paper,"RIGHT")
    local forecast=group(f,0,160,657,271)
    local complete=group(f,0,160,657,271)
    glyph(complete,2,281,21,95,95,gold)
    label(complete,"EXALTED!",20,120,620,70,53,gold)
    label(complete,P.uiLocale=="enUS" and "Goal reached. Now tell them about your alt."
        or "Goal reached. No matches left.",20,191,620,32,20,paper)
    local outcomes={}
    for i,title in ipairs({"WINS ONLY","OBSERVED PACE","LOSSES ONLY"}) do
        local box=group(forecast,19+(i-1)*209,2,204,121)
        art(box,tab,0,0,204,121):SetVertexColor(rgb("203f60"))
        label(box,title,8,11,188,19,16,dim)
        outcomes[i]={sized(box,13,30,178,53,39,({mint,gold,pink})[i]),label(box,"",8,84,188,24,16,dim)}
    end
    solid(forecast,22,144,616,126,"354f73")
    solid(forecast,23,145,614,124,"101f36")
    local target=label(forecast,"",40,153,310,30,18,paper,"LEFT")
    local estimate=sized(forecast,351,151,267,36,23,gold,"RIGHT")
    local mix=label(forecast,"",376,190,242,37,18,dim,"RIGHT")
    local track=group(forecast,75,196,260,40)
    p.slider=track
    solid(track,0,18,260,6,"3d536f")
    local fill=solid(track,0,18,1,6,gold)
    local cursor=glyph(track,8,-17,4,34,34,gold)
    local function predict(l,percent)
        l.goal=max(0,min(100,floor(percent+.5)))
        local n,w,d=l.data:Forecast(l.rep,l.goal)
        value(target,phrase("If I win  %d%%  of games",l.goal))
        value(estimate,n and phrase(n==1 and "%s match" or "%s matches",number(n)) or "Need measured gains")
        local s=l.data:Rep(l.rep)
        value(mix,n and phrase("%d W   /   %d L",w,d) or not s.remaining and "No readable standing" or
            s.n==0 and "No measured gain" or not s.gainV and l.goal>0 and "Need a win" or
            not s.gainD and l.goal<100 and "Need a loss" or "Try a different win rate")
        fill:SetWidth(max(1,2.6*l.goal))
        fill:SetShown(l.goal>0)
        at(cursor,l.goal*2.6-17,4,34,34)
    end
    local function drag()
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
            track:SetScript("OnUpdate",nil)
            return
        end
        local x=GetCursorPosition()
        local origin=track:GetLeft()
        if not origin then return end
        local v=min(100,max(0,floor((x/track:GetEffectiveScale()-origin)/2.6+.5)))
        if v~=P.lobby.goal then predict(P.lobby,v) end
    end
    track:EnableMouse(true)
    track:EnableMouseWheel(true)
    track:SetScript("OnMouseDown",function(t,key)
        if key=="LeftButton" then drag() t:SetScript("OnUpdate",drag) end
    end)
    local function stop() track:SetScript("OnUpdate",nil) end
    track:SetScript("OnMouseUp",stop)
    track:SetScript("OnHide",stop)
    track:SetScript("OnMouseWheel",function(_,d) predict(P.lobby,P.lobby.goal+d) end)
    p.less=choice(forecast,37,200,30,32,"-","Lower win rate",function() predict(P.lobby,P.lobby.goal-1) end,23)
    p.more=choice(forecast,344,200,30,32,"+","Raise win rate",function() predict(P.lobby,P.lobby.goal+1) end,23)
    label(forecast,"0%",75,234,55,22,15,dim,"LEFT")
    label(forecast,"100%",285,234,50,22,15,dim,"RIGHT")
    local sample=sized(f,23,448,615,27,17,paper,"LEFT")
    p.sample=sample
    label(f,"Last 20 on this map. Draws count as losses.",23,477,615,20,16,dim,"LEFT")
    label(f,"Quests, late rewards and bonuses can change the outcome.",23,498,615,20,16,dim,"LEFT")
    return function(l)
        local code=l.rep or l.selected or "AB"
        l.rep=code
        value(team,P.horde and "HORDE" or P.teamKnown and "ALLIANCE" or "UNKNOWN")
        for id,b in pairs(p.maps) do
            local s=l.data:Rep(id)
            hero(b.face,id)
            b:Select(code==id,true)
            b.tip=L(s.name or maps[id])
            value(b.rankText,s.remaining and L(ranks[s.rank]).."   /   "..phrase("%s pts left",number(s.remaining)) or "Reputation unavailable")
            b.gauge(s)
        end
        local s=l.data:Rep(code)
        local done=s.remaining==0
        map:SetText(code)
        bar(s,code)
        value(part,done and "Goal reached" or s.remaining and L(ranks[s.rank]).."   /   "..phrase("%s of %s",number(s.current),number(s.total)) or "No readable standing")
        value(left,s.remaining and phrase("%s points left",number(s.remaining)) or "N/A")
        complete:SetShown(done) forecast:SetShown(not done)
        for i,scenario in ipairs({{"v","gainV"},{"mixed","gain"},{"d","gainD"}}) do
            local avg=s[scenario[2]]
            value(outcomes[i][1],number(s[scenario[1]]))
            value(outcomes[i][2],avg and phrase("%.1f pts / BG",avg) or "No measured gain")
        end
        value(sample,done and "Goal reached" or not s.remaining and "No readable standing" or
            s.n==0 and "Finish a full match with readable reputation." or
            phrase("%d measured   /   %s    ·    Estimates in matches",s.n,wl(s)))
        local base=l.native and l.native[code]
        if not done then predict(l,l.goal or (s.rate or base and base.wr or .5)*100) end
    end
end

-- The demo is opt-in. Its sample, simulated invitations and editable results
-- never touch the real tickets, game API, saved record or chat.
local demoFactions={
    {"Silverwing Sentinels","The League of Arathor","Theramore Expeditionary Force","Stormpike Guard"},
    {"Warsong Outriders","The Defilers","Darkspear Raiders","Frostwolf Clan"}
}
local function standing(d,id,n)
    n=min(n,42000)
    local limits={0,3000,9000,21000,42000,42001}
    local j=1
    while j<5 and n>=limits[j+1] do j=j+1 end
    d:SetRep(order[id],{name=demoFactions[P.horde and 2 or 1][id],rank=j+3,
        current=n-limits[j],total=limits[j+1]-limits[j],remaining=42000-n})
end
local function seed()
    local d=P:NewDashboard()
    local seedValue=P.horde and 64076 or 62099
    local function rand(n)
        seedValue=(seedValue*16807)%2147483647
        return floor(n*seedValue/2147483647)
    end
    for i=0,147 do
        local j=(i*3+floor(i/9))%4+1
        local w=rand(100)<({66,54,58,48})[j] and 1 or 0
        local k,dead=rand(13)+w*3,rand(6)+1-w
        local hk,honor,minutes=k+rand(31)+1,rand(400)+98,({12,15,13,22})[j]+rand(11)
        d:Add({code=order[j],result=w,k=k,d=dead,hk=hk,honor=honor,seconds=minutes*60,
            rep=(w==1 and ({295,363,254,460})[j] or ({98,163,117,210})[j])+rand(64)})
    end
    d:ResetSession()
    for _,r in ipairs({{2,1,8,2,28,375,16,370},{1,0,4,4,16,117,14,105},{4,1,14,3,42,501,24,545},
        {3,0,6,5,18,150,13,142},{1,1,9,1,31,319,11,330},{2,1,11,2,35,381,18,395}}) do
        d:Add({code=order[r[1]],result=r[2],k=r[3]+(P.horde and 1 or 0),d=r[4],hk=r[5],honor=r[6],seconds=r[7]*60,rep=r[8],
            rp=({[1]=r[2]==1 and 100 or 25,[2]=150,[3]=25})[r[1]],rpBonus=r[1]==2})
    end
    for id,n in ipairs(P.horde and {31480,19020,23500,41200} or {37560,28640,17400,40050}) do standing(d,id,n) end
    return d
end
local function log(p)
    local f=pane(p,21,199,1052,530)
    heading(f,25,21,610,"ADD A PRACTICE RESULT")
    label(f,"DEMO ONLY",777,24,246,30,19,gold,"RIGHT")
    label(f,"Test the effect on records, session totals and forecasts. Close the demo to discard the example.",28,67,983,33,19,dim,"LEFT")
    local map,result
    p.map=choice(f,30,138,305,59,"","Next map",function(b) map=map%4+1 value(b.title,maps[order[map]]) end,22)
    p.result=choice(f,362,138,305,59,"","Next outcome",function(b) result=(result+1)%3 value(b.title,results[result],colors[result]) end,22)
    label(f,"BATTLEGROUND   /   CLICK TO CYCLE",30,106,305,27,15,dim,"LEFT")
    label(f,"RESULT   /   CLICK TO CYCLE",362,106,305,27,15,dim,"LEFT")
    local cols={{"KILLING BLOWS",15,999},{"DEATHS",2,999},{"HONORABLE KILLS",28,9999},{"HONOR",390,99999},{"REP GAIN",340,42000},{"MINUTES",16,1440}}
    p.fields={}
    local function clear()
        for _,box in ipairs(p.fields) do box:ClearFocus() end
    end
    p:SetScript("OnHide",clear)
    for i,c in ipairs(cols) do
        local x=30+((i-1)%3)*332
        local y=i<=3 and 255 or 357
        label(f,L(c[1]).."   /   "..L("MAX").." "..c[3],x,y-32,290,24,15,dim,"LEFT")
        solid(f,x,y,305,51,"405571")
        solid(f,x+1,y+1,303,49,"0c1b2f")
        local box=at(CreateFrame("EditBox",nil,f),x+13,y+2,277,47)
        box:SetFont(P.font,24,"")
        box:SetAutoFocus(false) box:SetNumeric(true) box:SetMaxLetters(#tostring(c[3]))
        box:SetScript("OnEscapePressed",clear)
        box:SetScript("OnEnterPressed",clear)
        box:SetScript("OnTabPressed",function()
            local nextBox=p.fields[i%6+1]
            nextBox:SetFocus() nextBox:HighlightText()
        end)
        p.fields[i]=box
    end
    p.error=label(f,"",30,430,506,53,18,pink,"LEFT")
    p.cancel=choice(f,562,445,160,42,"Cancel","Discard result",function() P.lobby.page="session" P:DrawReport(true) end)
    p.add=button(f,744,444,253,46,"ADD TO SESSION","Sample only",function()
        local l=P.lobby
        if not l.demoData or l.data~=l.demoData or l.page~="log" then return end
        local a={}
        for i,box in ipairs(p.fields) do
            local n=tonumber(box:GetText())
            if not n or n~=floor(n) or n<(i==6 and 1 or 0) or n>cols[i][3] then
                local field=cols[i][1]
                value(p.error,phrase("Check %s and try again.",L(field)==field and field:lower() or L(field)))
                return
            end
            a[i]=n
        end
        local code=order[map]
        local prev=l.data:Stats(code)
        local left=l.data:Rep(code).remaining
        local gain=min(a[5],left)
        l.data:Add({code=code,result=result,k=a[1],d=a[2],hk=a[3],honor=a[4],rep=gain,seconds=a[6]*60})
        standing(l.data,map,42000-left+gain)
        l.history=false
        l.change=L(maps[code]).."    "..L(results[result==2 and 0 or result]).."    "..phrase("+%d pts",gain)
        local medals={}
        if a[1]>(prev.max or 0) then medals[#medals+1]=L("KO") end
        if a[2]>0 and a[1]/a[2]>(prev.bestKD or -1) then medals[#medals+1]=L("K/D") end
        if a[2]==0 and a[1]>(prev.clean or 0) then medals[#medals+1]=L("deathless") end
        if #medals>0 then l.change=l.change.."   /   "..L("Record").." "..table.concat(medals,", ") end
        l.page,l.filter,l.scroll,l.goal,l.pick,l.rep="session",nil,0,nil,nil,code
        P:DrawReport(true)
    end,focus,19)
    return function(l)
        if l.keepDraft then l.keepDraft=nil return end
        for i,id in ipairs(order) do if id==(l.filter or l.selected or "AB") then map=i end end
        result=1
        p.error:SetText("")
        value(p.map.title,maps[order[map]])
        value(p.result.title,"Win",mint)
        for i,c in ipairs(cols) do p.fields[i]:SetText(tostring(c[2])) end
    end
end
-- The rank bar uses the character's current threshold. Reputation with an
-- individual battleground faction stays on its own page, in different units.
-- Each field can be inspected on its own. The banner uses only matching
-- session observations. Table scenarios keep their distinct history source.
local function sessionPreview(s)
    if s.matches then
        return "~"..number(s.matches).." BGs   /   "..number(s.wins).." W   "..number(s.losses).." L"..
            (s.playTime and "   /   ~"..duration(s.playTime).." in play" or "")
    end
    local status={empty="No matching session games",pending="Waiting for progress",unknown="Rank unavailable",
        flat="No gain at this pace",missing="Missing rank gains",max="Max rank",capped="Cap reached"}
    return L(status[s.state] or "N/A")
end
local function ranking(p)
    local banner=pane(p,21,199,1052,158)
    art(banner,aurora,14,12,198,132)
    label(banner,"PvP RANK",22,22,167,26,21,paper)
    p.rankNumber=sized(banner,24,42,158,85,62,gold)
    label(banner,"Next rank",230,16,219,28,20,paper,"LEFT")
    p.target=sized(banner,439,14,309,32,21,gold,"RIGHT")
    local fill=strip(banner,231,57,515,18)
    p.progress=sized(banner,231,86,260,29,18,paper,"LEFT")
    p.season=sized(banner,492,86,255,29,17,dim,"RIGHT")
    p.limit=stat(banner,774,23,252,65,"Weekly cap",mint,28)
    p.left=sized(banner,770,91,258,24,16,paper)
    p.notice=sized(banner,231,119,797,24,16,dim,"LEFT")
    local f=pane(p,21,368,1052,360)
    heading(f,18,11,545,"MATCHES TO NEXT RANK")
    p.rate=sized(f,554,13,472,29,16,dim,"RIGHT")
    for i,col in ipairs({{20,207,"BATTLEGROUND"},{237,96,"WIN RATE"},{341,128,"WINS ONLY"},{474,140,"AT THIS RATE"},{621,136,"LOSSES ONLY"},{770,258,"SOURCE"}}) do
        label(f,col[3],col[1],52,col[2],24,15,dim,i==1 and "LEFT" or "CENTER")
    end
    p.rows={}
    for i,code in ipairs(order) do
        local r=group(f,19,81+(i-1)*55,1013,51)
        solid(r,0,0,1013,51,i%2==0 and "1a304f" or "1e3a5c")
        r.face=art(r,nil,1,0,51,51)
        label(r,maps[code],54,4,151,43,17,paper,"LEFT")
        local id=code
        r.mark=solid(r,0,0,4,51,gold,1,"ARTWORK")
        r.inspect=button(r,0,0,1013,51,"","Show session pace for "..L(maps[id]),function()
            local l=P.lobby
            if l.rankField==id then l.rankField=nil else l.rankField=id end
            P:DrawReport()
        end,false)
        r.inspect:HookScript("OnEnter",function() r.mark:Show() end)
        r.inspect:HookScript("OnLeave",function() r.mark:SetShown(P.lobby.rankField==id) end)
        r.rate=sized(r,216,1,96,25,19,paper)
        r.gauge=solid(r,228,46,72,3,pink)
        r.share=solid(r,228,46,72,3,mint,1,"ARTWORK")
        r.rateSource=sized(r,216,23,96,21,14,dim)
        r.win=sized(r,322,4,128,43,21,mint)
        r.mix=sized(r,455,4,140,43,25,gold)
        r.loss=sized(r,602,4,136,43,21,pink)
        r.source=sized(r,750,3,255,23,16,paper)
        r.detail=sized(r,750,25,255,21,14,dim)
        p.rows[code]=r
    end
    label(f,"~  "..L("Provisional points per win / loss"),21,306,390,20,15,dim,"LEFT")
    label(f,"100 / 25   ·   150 / 35",414,305,201,21,16,gold)
    label(f,"No default for Alterac Valley",625,306,401,20,15,dim,"RIGHT")
    label(f,"Measured rates use complete matches. Quests and bonuses can change the result.",21,328,1006,20,15,dim,"LEFT")
    local function span(plan)
        if not plan.low then return "N/A" end
        local prefix=plan.status=="provisional" and "~" or ""
        if plan.low==plan.high then return prefix..number(plan.low) end
        return prefix..number(plan.low).."-"..number(plan.high)
    end
    local function mean(v) return v and fmt("%.1f",v) or L("N/A") end
    return function(l)
        local rank=l.rank
        value(p.rankNumber,number(rank and rank.level))
        local status=not rank and "Rank unavailable" or rank.maxed and "Max rank" or rank.capped and "Cap reached"
        value(p.target,status or phrase("%s pts left",number(rank.remaining)))
        fill({fraction=rank and (rank.maxed and 1 or rank.threshold>0 and rank.current/rank.threshold or 0) or 0})
        value(p.progress,rank and not rank.maxed and number(rank.current).." / "..number(rank.threshold) or "")
        value(p.season,L("Season total").."   "..number(rank and rank.total))
        value(p.limit,number(rank and rank.cap))
        value(p.left,rank and rank.weekLeft and phrase("%s pts left",number(rank.weekLeft)) or "")
        value(p.notice,status or "Rank points are separate from honor and reputation.",dim)
        value(p.rate,"Rates use 50% when unknown. Tap a row for session pace.")
        for _,code in ipairs(order) do
            local r=p.rows[code]
            hero(r.face,code)
            local native=l.native and l.native[code]
            local s=native and native.wr and native or l.data:Stats(code)
            local percent=s.wr and floor(s.wr*100+.5) or 50
            local function plan(rate,context) return P:RankPlan(rank,code,rate,l.data,context) end
            local mixed=plan(percent)
            r.mark:SetShown(l.rankField==code)
            if l.rankField==code then
                local pace=l.data:SessionPlan(rank,code,{[code]=mixed.bonus})
                local detail=code.."   /   "..L("SESSION").."   /   "..sessionPreview(pace)
                value(p.notice,detail.."   /   "..phrase("%d measured",pace.n),gold)
            end
            local wins,losses=plan(100,mixed),plan(0,mixed)
            local provisional=wins.status=="provisional" or losses.status=="provisional" or mixed.status=="provisional"
            color(r.gauge,s.wr and pink or "52687f")
            r.share:SetShown(s.wr~=nil and s.wr>0)
            if s.wr and s.wr>0 then r.share:SetWidth(max(1,s.wr*72)) end
            value(r.rate,(s.wr and "" or "~")..percent.."%",s.wr and paper or dim)
            value(r.rateSource,native and native.wr and "Forever" or s.wr and (l.fake and "DEMO" or "iPeel") or L("N/A"))
            value(r.win,span(wins))
            value(r.mix,span(mixed))
            value(r.loss,span(losses))
            local source=({measured="Measured",provisional="Provisional",unknown="Rank unavailable",
                capped="Cap reached",max="Max rank",unavailable="Need measured gains"})[mixed.status]
            value(r.source,provisional and "Provisional" or source,not provisional and mixed.status=="measured" and mint or paper)
            local detail=phrase("%d measured",mixed.n or 0)
            if (mixed.n or 0)>0 then detail=detail.."   ·   "..mean(mixed.gainV).." / "..mean(mixed.gainD)
            elseif mixed.status=="provisional" and mixed.bonus~=nil then
                detail=mixed.bonus and "Call to Arms" or "Standard week"
            end
            value(r.detail,detail)
        end
    end
end

local pages={rank=ranking,board=overview,session=session,best=records,rep=reputation,log=log}
local function openPage(l,key)
    if not l.views[key] then
        local paneRoot=group(l.screen,0,0,1094,790)
        paneRoot.paint=pages[key](paneRoot)
        l.views[key]=paneRoot
    end
    for k,v in pairs(l.views) do v:SetShown(k==key) end
    for k,b in pairs(l.tabs) do
        local active=k==key or key=="log" and k=="session"
        P.tile(b.skin,active and focus or tab)
        b:Tone(active and "ffffff" or "203851")
        b.title:SetTextColor(rgb(active and ink or dim))
        b.glyph:SetVertexColor(rgb(active and ink or dim))
    end
    return l.views[key]
end
local function displayTickets(l)
    return l.fake or P.queues
end
local function resetView(l)
    l.filter,l.pick,l.goal,l.rep,l.selected,l.slot,l.change,l.resetUntil=nil,nil,nil,nil,nil,nil,nil,nil
    l.page,l.metric,l.scroll="board",1,0
    l.sortColumn,l.lowFirst,l.rankField=nil,nil,nil
    l.history,l.useLocal,l.native,l.rank=false,nil,nil,nil
    l.picker:Hide()
end
local function leaveDemo(l)
    l.demoData,l.fake=nil,nil
    if l.ticker then l.ticker:Cancel() l.ticker=nil end
    resetView(l)
    l.data=P:Dashboard()
end
-- A compact report can still be open or minimized when the player changes
-- views. Discard only its disposable exercise before the first phone paint.
function P:SyncReportMode()
    local l=self.lobby
    local phone=not not (self.Phone and self.Phone.active)
    if not l or l.phoneMode==phone then return end
    l.phoneMode=phone
    l.signature=nil
    if phone and l.fake then
        leaveDemo(l)
        l.drawn,l.returnMini,l.keepDraft=nil,nil,nil
        l.mini:Hide()
        l:Hide()
    end
    l.lab:SetShown(not phone and not l.fake)
    l.log:SetShown(not phone and l.fake~=nil)
    if phone then l.add:Hide() l.picker:Hide() end
    at(l.note,63,748,562,37)
    l.phone:SetShown(phone)
    l.home.tip=phone and "Return to phone" or "Minimize report"
    l.home.index=phone and "phone" or "compact"
end
local function selectQueue(l)
    local list=displayTickets(l)
    local q=list[1]
    for _,t in ipairs(list) do
        if t.slot==l.slot and t.name==l.queueName then q=t break end
    end
    local before=l.selected
    l.selected=q and q.code or (not q and "AB" or nil)
    l.slot,l.queueName=q and q.slot,q and q.name
    l.rep=l.rep or l.selected
    return before~=l.selected
end
local function addTicket(l,id)
    if not l.fake then return end
    for _,q in ipairs(l.fake) do if q.slot==id then return end end
    table.insert(l.fake,{code=order[id],name=maps[order[id]],slot=id,seconds=0,start=GetTime(),average=({252,202,nil,491})[id]})
end
local function compact(l)
    l.mini:Show()
    l:Hide()
    P:RefreshLobby()
end
local function removeDemo(l,index,invite)
    if not l.fake or not index then return end
    table.remove(l.fake,index)
    if #l.fake==0 then l:Hide() return end
    P:RefreshLobby()
    if invite then compact(l) end
end
-- Resize along the report diagonal. Cursor deltas stay in UIParent units
-- even as the report changes scale. The top left stays pinned throughout.
local function resizeGrip(l)
    local g=group(l.screen,1045,748,38,38)
    g.tip="Drag to resize the report"
    if g.CreateLine then
        for i=0,2 do
            local stroke=g:CreateLine(nil,"OVERLAY")
            stroke:SetColorTexture(rgb(i==0 and paper or gold))
            stroke:SetThickness(3)
            stroke:SetStartPoint("TOPLEFT",g,3+i*9,-32)
            stroke:SetEndPoint("TOPLEFT",g,32,-3-i*9)
        end
    else
        label(g,"///",0,0,38,38,26,gold)
    end
    local function leave()
        g:SetAlpha(.78)
        if GameTooltip and GameTooltip:IsOwned(g) then GameTooltip:Hide() end
    end
    local function stop()
        g:SetScript("OnUpdate",nil)
        leave()
    end
    g:SetScript("OnEnter",function()
        g:SetAlpha(1)
        if not g:GetScript("OnUpdate") then P:Tip(g) end
    end)
    g:SetScript("OnLeave",leave)
    g:SetScript("OnMouseDown",function(_,key)
        if P.db.reportLocked or key~="LeftButton" then return end
        local cx,cy=l:GetCenter()
        if not cx or not cy then return end
        local w,h=l:GetWidth(),l:GetHeight()
        local W,H=UIParent:GetWidth(),UIParent:GetHeight()
        local unit,initial=UIParent:GetEffectiveScale(),l:GetScale()
        local left,top=(cx-w/2)*initial,(cy+h/2)*initial
        local limit=min(1.35,(W-3-left)/w,(top-3)/h,(W-8)/w,(H-8)/h)
        if unit<=0 or limit<=0 then return end
        local x,y=GetCursorPosition()
        local previous=initial
        leave()
        g:SetAlpha(1)
        g:SetScript("OnUpdate",function()
            if P.db.reportLocked or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton"))
                or W~=UIParent:GetWidth() or H~=UIParent:GetHeight() or unit~=UIParent:GetEffectiveScale() then stop() return end
            local u,v=GetCursorPosition()
            local delta=((u-x)*w-(v-y)*h)/(unit*(w*w+h*h))
            local scale=min(limit,max(.5,initial+delta))
            if math.abs(scale-previous)<.00001 then return end
            previous=scale
            P.db.lobby.s=max(.5,scale)
            P:Place(l,left+(w*scale-W)/2,top-(h*scale+H)/2,true)
        end)
    end)
    g:SetScript("OnMouseUp",stop)
    g:SetScript("OnHide",stop)
    leave()
    return g
end
function P:SetReportLocked(locked)
    local l=self.lobby
    self.db.reportLocked=not not locked
    if locked then
        l.handle:GetScript("OnDragStop")(l.handle)
        l.resize:GetScript("OnMouseUp")(l.resize)
    end
    l.handle:EnableMouse(not locked)
    l.handle:EnableMouseWheel(not locked)
    l.resize:EnableMouse(not locked)
    l.resize:SetShown(not locked)
    self.tile(l.lock.glyph,icons,locked and 13 or 14)
    l.lock.tip=locked and "Unlock report to move or resize" or "Lock report position and size"
end
local function mast(l)
    local screen=l.screen
    l.handle=group(screen,25,19,423,105)
    P:Grip(l,l.handle)
    l.hero=art(screen,"Phone\\Peel256",37,30,84,84)
    l.hero:SetVertexColor(rgb(gold))
    label(screen,"TEL'ABIM  /  MOBILE",134,24,311,22,14,gold,"LEFT")
    label(screen,L("PvP REPORT")=="PvP REPORT" and "PvP Report" or L("PvP REPORT"),131,45,318,46,36,paper,"LEFT")
    l.tag=label(screen,"",134,92,310,23,15,dim,"LEFT")
    l.lock=choice(screen,983,76,38,36,"",nil,function() P:SetReportLocked(not P.db.reportLocked) end):Glyph(icons,13,22)
    l.minimize=choice(screen,983,31,38,36,"","Minimize report",function() compact(l) end):Glyph(icons,4,22)
    l.close=choice(screen,1027,31,38,36,"","Close report. Your queues stay active.",function() l:Hide() end):Glyph(icons,5,22)
    l.add=choice(screen,1027,76,38,36,"+ BG","Add a demo queue",function() l.picker:SetShown(not l.picker:IsShown()) end,15)
    l.count=label(screen,"",1027,76,38,36,15,mint)
    l.tickets={}
    for j=1,4 do
        local id=j
        local b=button(screen,0,0,1,1,"",function(t) return t.info end,function(t)
            local q=displayTickets(l)[id]
            if q and q.name==t.index then
                l.slot,l.queueName=q.slot,q.name
                l.picker:Hide()
                P:RefreshLobby()
            end
        end,false)
        b.border=art(b,tab,0,0,1,1,"BACKGROUND")
        b.base=art(b,tab,1,1,1,1,"BORDER")
        b.single=art(b,aurora,0,0,1,1,"BORDER")
        b[1]=sized(b,0,0,1,1,18,paper,"LEFT")
        b[2]=sized(b,0,0,1,1,20,mint)
        b.avg=sized(b,0,0,1,1,20,paper)
        b.waitTitle=label(b,"WAIT",0,0,1,1,14)
        b.avgTitle=label(b,"AVG",0,0,1,1,14)
        b.state=label(b,"",0,0,1,1,16,ink,"LEFT")
        b:HookScript("OnEnter",function() b.base:SetAlpha(.72) end)
        b:HookScript("OnLeave",function() b.base:SetAlpha(1) end)
        b.remove=button(b,222,5,32,36,"","Remove this demo queue",function(t)
            if l.fake and l.fake[id] and l.fake[id].name==t.index then removeDemo(l,id) end
        end,false):Glyph(icons,5,18)
        l.tickets[j]=b
    end
    local picker=group(screen,449,123,535,64)
    l.picker=picker
    picker:SetFrameLevel(60)
    picker:EnableMouse(true)
    solid(picker,0,0,535,64,"0e1c34")
    for i=1,5 do
        local id=i
        picker[i]=choice(picker,6+(i-1)*105,8,99,47,order[id] or "All four",maps[order[id]] or "All four demo queues",function()
            if id==5 then for n=1,4 do addTicket(l,n) end else addTicket(l,id) end
            picker:Hide() P:RefreshLobby()
        end)
    end
    picker:Hide()
    l.tabs={}
    for i,item in ipairs({{"board","OVERVIEW","Overview"},{"session","SESSION","Session"},{"best","RECORDS","Records"},
        {"rep","REPUTATIONS","Reputations"},{"rank","PvP RANK","PvP Rank"}}) do
        local key=item[1]
        local title=P.uiLocale=="enUS" and item[3] or item[2]
        local b=button(screen,24+211*(i-1),133,201,48,title,nil,function()
            l.page=key
            P:DrawReport(true)
        end,tab,18)
        at(b.title,46,0,149,47)
        value(b.title,title)
        b:Glyph(icons,key=="rank" and 12 or i-1,26,15)
        l.tabs[key]=b
    end
    glyph(screen,15,34,756,21,21,blue)
    l.note=sized(screen,63,748,562,37,15,dim,"LEFT")
    local function returnToPhone()
        if P.Phone and P.Phone.active and not l.fake and not (P.invited or P.mapCode or P.activeBattlefield) then
            local target=l.returnApp=="reputation" and "reputation" or "stats"
            l:Hide()
            P.Phone:Open(target)
        end
    end
    l.phone=choice(screen,643,747,183,38,"Return to phone","Return to phone",returnToPhone)
    l.phone:Hide()
    -- Reuse the guarded return path. In compact view Home parks the report
    -- without discarding its ticket clocks or a draft practice result.
    l.home=button(l,641,849,44,44,"","Minimize report",function()
        if P.Phone and P.Phone.active then returnToPhone() else compact(l) end
    end,"Tablet\\Home")
    at(l.home.skin,3,3,38,38)
    l.home:HookScript("OnEnter",function(b) b.skin:SetVertexColor(.63,1,1) end)
    l.lab=choice(screen,642,747,183,38,"Explore demo","Try the full report without altering your stats",function()
        P:DemoReport()
    end)
    l.log=choice(screen,662,747,155,38,"+ Demo result","Add a practice result",function()
        if l.fake and l.page~="log" then l.page="log" P:DrawReport(true) end
    end)
    l.action=button(screen,838,747,203,38,"",nil,function()
        if l.fake then
            for i,q in ipairs(l.fake) do if q.slot==l.slot then removeDemo(l,i,true) break end end
        else compact(l) end
    end,focus,16)
    at(l.action.title,9,0,160,36)
    glyph(l.action,6,167,8,22,22,ink)
    l.resize=resizeGrip(l)
    P:SetReportLocked(P.db.reportLocked)
    l.mini=button(UIParent,0,0,217,48,"","Restore PvP report",function() P:ShowLobby() end,tab,16)
    l.mini:Tone("152d47")
    l.mini:SetFrameStrata("HIGH")
    l.mini:ClearAllPoints()
    l.mini:SetPoint("TOP",UIParent,"TOP",0,-42)
    l.mini:Glyph(icons,0,22,14)
    at(l.mini.title,39,0,167,44)
    l.mini:Hide()
end
local function tickets(l)
    local list=displayTickets(l)
    local many=#list>1
    local demo=l.fake~=nil
    if demo then
        for _,q in ipairs(list) do q.seconds=floor(GetTime()-q.start) end
    end
    local selected
    local shape=table.concat({l.slot or 0,#list,demo and 1 or 0,P.horde and 1 or 0,P.teamKnown and 1 or 0,l:IsShown() and 1 or 0},"/")
    for j=1,min(#list,4) do shape=shape.."/"..list[j].name end
    local static=l.signature==shape
    l.signature=shape
    for j,b in ipairs(l.tickets) do
        local q=list[j]
        local one=not many
        local on=q and q.slot==l.slot
        if on then selected=q end
        b:SetShown(q~=nil or j==1)
        if static and l:IsShown() and q then
            local wait=q.suspended and L("PAUSED") or clock(q.seconds)
            local avg=clock(q.average)
            if b[2]:GetText()~=wait then value(b[2],wait) end
            if b.avg:GetText()~=avg then value(b.avg,avg) end
            if not many then value(b.state,q.suspended and "PAUSED" or demo and "DEMO QUEUE" or "IN QUEUE") end
            b.info=phrase("%s   /   Waited %s   /   Average %s",L(q.name),wait,avg)
        elseif b:IsShown() and l:IsShown() then
            local x=one and 459 or 455+(j-1)%2*260
            local y=one and 27 or 22+floor((j-1)/2)*52
            local w,h=one and 506 or 254,one and 90 or 47
            local key=paper
            local clockColor=mint
            local a=one and 277 or (demo and 114 or 137)
            local width=one and 94 or 56
            local wide=one and 30 or 21
            -- Keep the API name for ticket identity even when its label is translated.
            local summary
            if not q then
                -- No countdown placeholders out of queue. Cache this snapshot
                -- between ticket ticks. A new scorecard bumps the revision.
                if l.summaryRev~=l.data.revision or l.summaryOwner~=l.data then
                    l.summary,l.summaryOwner,l.summaryRev=l.data:Stats(),l.data,l.data.revision
                end
                summary=l.summary
            end
            local name=q and q.name or "Match history"
            local title=L(name)
            b.info=q and phrase("%s   /   Waited %s   /   Average %s",title,q.suspended and L("PAUSED") or clock(q.seconds),clock(q.average)) or title
            if summary then
                b.info=L("Tracked here").."   /   "..number(summary.n).." "..L("MATCHES")
                title=title.."  ·  "..number(summary.n)
            end
            b.index,b.remove.index=name,name
            at(b,x,y,w,h)
            at(b.border,0,0,w,h) at(b.base,1,1,w-2,h-2)
            b.base:SetShown(many) b.border:SetShown(many)
            b.base:SetVertexColor(rgb(on and "244c6e" or "1a3050"))
            b.border:SetVertexColor(rgb(on and blue or "385371"))
            b.single:SetShown(one)
            if one then at(b.single,0,0,w,h) end
            b.remove:SetShown(demo and many)
            b.remove.glyph:SetVertexColor(rgb(key))
            if one then
                at(b[1],25,34,a-38,39)
                at(b.state,25,12,233,24)
                b.state.baseSize=16
                value(b.state,q and (q.suspended and "PAUSED" or demo and "DEMO QUEUE" or "IN QUEUE") or "NO ACTIVE QUEUE",gold)
            elseif #title>14 and title:find(" ") then
                local first,second=title:match("^(.+) ([^ ]+)$")
                at(b[1],9,2,a-13,21)
                at(b.state,9,22,a-13,21)
                b.state.baseSize=18
                value(b.state,second or "",key)
                title=first or title
            else at(b[1],9,2,a-13,h-4) end
            b.state:SetShown(one or title~=L(name))
            b[1].baseSize=one and 24 or 16
            value(b[1],title,key)
            for i,item in ipairs({b[2],b.avg}) do
                local caption=i==1 and b.waitTitle or b.avgTitle
                local left=a+(i-1)*width
                local reading=q and (i==1 and (q.suspended and "PAUSED" or clock(q.seconds)) or clock(q.average)) or number(i==1 and summary.w or summary.l)
                at(caption,left,one and 13 or 3,width,one and 21 or 15)
                at(item,left,one and 31 or 16,width,one and 40 or 30)
                item.baseSize=wide
                value(caption,summary and (i==1 and "WINS" or "LOSSES") or
                    i==1 and (one and "WAITED" or "WAIT") or (one and "AVERAGE" or "AVG"),key)
                value(item,reading,i==1 and clockColor or summary and pink or key)
            end
        end
    end
    local code=l.selected or "AB"
    if l.mini:IsShown() then
        value(l.mini.title,(demo and L("DEMO").."   " or "")..(selected and (#list.."   "..(selected.code or L("BG")).."   "..(selected.suspended and L("PAUSED") or clock(selected.seconds))) or L("PvP REPORT")))
    end
    if not l:IsShown() or static then return end
    l.close.tip=demo and "Close demo. Discard example matches." or "Close report. Your queues stay active."
    value(l.tag,L(P.horde and "HORDE" or P.teamKnown and "ALLIANCE" or "UNKNOWN").."   /   "..(demo and L("DEMO") or "iPeel"))
    l.count:SetText(#list.."/4")
    l.count:SetShown(not demo or #list==4)
    l.add:SetShown(demo and #list<4)
    for i=1,4 do
        local present=false
        for _,q in ipairs(list) do if q.code==order[i] then present=true end end
        l.picker[i]:Select(present)
        value(l.picker[i].title,present and phrase("%s  (in)",order[i]) or order[i])
    end
    l.lab:SetShown(not demo and not l.phoneMode)
    l.log:SetShown(demo)
    l.phone:SetShown(not demo and l.phoneMode)
    l.action.index=demo and ("invite/"..code) or "minimize"
    value(l.action.title,demo and (L("MOCK INVITE").."   /   "..code) or "MINIMIZE")
    l.action.tip=demo and "Simulate an invitation. Other demo queues stay active." or "Keep the selected queue clock"
    value(l.note,demo and "DEMO    /    N/A = unavailable. Close, then use VIEW STATS for real results." or
        "This character   /   N/A = unavailable. Average wait is not a countdown.")
end
function P:DrawReport(animate)
    local l=self.lobby
    l.picker:Hide()
    if not l:IsShown() then return end
    l.resetUntil=nil
    local view=openPage(l,l.page)
    l.animating=animate and not self.db.reduce and {} or nil
    view.paint(l)
    local work=l.animating
    l.animating=nil
    l.drawn,l.paintedKnown,l.paintedSide=l.page,self.teamKnown,self.horde
    if l.activeView then
        l.activeView:SetAlpha(1)
        l.activeView:SetScript("OnUpdate",nil)
    end
    l.activeView=view
    if work then
        local elapsed=0
        local endAt=#work>0 and 1.1 or .25
        local function step(v,dt)
            elapsed=elapsed+dt
            v:SetAlpha(1-.6*(1-min(1,elapsed/.25))^3)
            local part=1-(1-min(1,elapsed/.55))^3
            local sweep=min(1,max(0,(elapsed-.55)/.55))
            for _,fn in ipairs(work) do fn(part,sweep) end
            if elapsed>=endAt then v:SetScript("OnUpdate",nil) end
        end
        view:SetScript("OnUpdate",step)
        step(view,0)
    end
end
function P:RefreshLobby()
    local l=self.lobby
    self:SyncReportMode()
    if not l:IsShown() and not l.mini:IsShown() then return end
    local changed=selectQueue(l)
    tickets(l)
    if l:IsShown() and (not l.drawn or l.paintedKnown~=self.teamKnown or l.paintedSide~=self.horde or changed and l.page=="board" and not l.filter) then
        l.paintedSide=self.horde
        self:DrawReport(not l.drawn)
    end
end
function P:RestoreReport()
    local l=self.lobby
    self:SyncReportMode()
    local minimized=l.mini:IsShown()
    l.signature=nil
    l.mini:Hide()
    l.returnMini=nil
    l.data=l.demoData or self:Dashboard()
    if l.fake then
        l.rank={demo=true,level=5,current=825,threshold=1500,remaining=675,total=6075,
            cap=8400,weekLeft=2325,maxLevel=14,bonus={AB=true,WSG=false,DS=false}}
    else
        l.native,l.rank=self:ReadCharacterStats(),self:ReadRank()
        if not minimized and l.page=="session" and not l.history and l.data:Stats(l.filter,true).n==0 then
            l.page="board"
        end
    end
    l.drawn=nil
    -- Minimize keeps the unfinished demo scorecard, including its map and outcome.
    l.keepDraft=l.page=="log" and l.fake~=nil
    l:Raise()
end
function P:DemoReport()
    if self.Phone and self.Phone.active then return end
    if self.invited or self.mapCode or self.activeBattlefield then
        self:Print(L("Leave the battleground or invitation before starting the demo."))
        return
    end
    local l=self.lobby
    if l.fake then self:ShowLobby() return end
    resetView(l)
    l.demoData,l.fake=seed(),{}
    addTicket(l,4)
    l.ticker=C_Timer.NewTicker(1,function() if l.fake then P:RefreshLobby() end end)
    self:ShowLobby()
end
function P:ReportQueueState(queued,active,settingChanged)
    local l=self.lobby
    if l.fake and (active or self.invited or queued and not self.wasQueued or not queued and self.wasQueued or settingChanged) then
        if self.invited and l.mini:IsShown() and self.db.queue then l.returnMini=true end
        leaveDemo(l)
        l.mini:Hide()
        l.drawn=nil
        if active or not self.db.queue then l:Hide() end
    end
    if (active or self.invited or not queued and self.wasQueued or settingChanged and not self.db.queue) then
        if l.mini:IsShown() then
            l.mini:Hide()
            if self.invited then l.returnMini=true end
        end
        if active or not self.db.queue or not queued and not self.invited then
            l.returnMini=nil
            if not l:IsShown() then l.returnApp=nil end
        end
    elseif l.returnMini and queued then
        l.returnMini=nil
        l.mini:Show()
    end
    if active and l:IsShown() then l:Hide() end
end
function P:InitLobby()
    local l=self:Panel("lobby",1256,928,"iPeelLobby")
    self.lobby=l
    table.insert(UISpecialFrames,"iPeelLobby")
    l:SetFrameStrata("DIALOG") l:SetFrameLevel(25)
    -- Place and resize the entire silhouette. Only the display and the
    -- fingerprint receive clicks. Loose wire and earbuds pass input through.
    l:SetClampedToScreen(true)
    l.lead=art(l,"Tablet\\Lead",0,274,512,654,"BACKGROUND")
    l.shell=art(l,"Tablet\\Shell",86,32,1154,872,"BORDER")
    l.buds=art(l,"Tablet\\Buds",820,0,290,71)
    l.screen=group(l,116,60,1094,790)
    l.screen:EnableMouse(true)
    l.views={}
    mast(l)
    resetView(l)
    l:SetScript("OnHide",function()
        l.handle:GetScript("OnDragStop")(l.handle)
        l.resize:GetScript("OnMouseUp")(l.resize)
        if l.activeView then l.activeView:SetScript("OnUpdate",nil) l.activeView:SetAlpha(1) end
        l.picker:Hide()
        l.resetUntil=nil
        if not l.mini:IsShown() then
            l.returnApp=nil
            if l.fake then leaveDemo(l) end
        end
    end)
    l:RegisterEvent("UPDATE_FACTION")
    pcall(l.RegisterEvent,l,"CRITERIA_UPDATE")
    pcall(l.RegisterEvent,l,"MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
    l:SetScript("OnEvent",function(_,event)
        if not l:IsShown() or l.fake then return end
        if event=="CRITERIA_UPDATE" then
            if l.queuedRead then return end
            l.queuedRead=true
            C_Timer.After(.25,function()
                l.queuedRead=nil
                if l:IsShown() and not l.fake then
                    l.native=self:ReadCharacterStats()
                    if l.page=="board" or l.page=="rank" then self:DrawReport() end
                end
            end)
        else
            l.rank=self:ReadRank()
            if l.page=="board" or l.page=="rank" or l.page=="rep" then self:DrawReport() end
        end
    end)
end
