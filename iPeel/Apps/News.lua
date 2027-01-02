-- The Daily Crit. Bundled copy and read-only local match reports.
local _,P=...
local F=P.Phone
local path=P.media.."News\\"
local sheets={
    Light={paper="fff6e2",ink="142039",muted="46526a",red="aa1833",teal="006659",wash="eee2c9",rule="c8bfa8"},
    Dark={paper="101b30",ink="fff4d8",muted="c2cede",red="ff9587",teal="68e8d7",wash="233550",rule="46546b"},
}
-- In the same order for every desk. Keep this vocabulary local to the paper.
local language={
    enUS={"Offline edition","Unread","My page","Read","Unverified","Headlines","Previous","Next","Larger text","With art","No stories in this edition.",
          "News updates with the add-on.","Our editor ate the sports page.","Your local copy. Unverified."},
    frFR={"Édition hors ligne","Non lu","Ma page","Lu","Non vérifié","À la une","Précédent","Suivant","Agrandir","Illustré","Aucun article dans cette édition.",
          "Les infos évoluent avec l’addon.","Notre rédactrice a brouté la page des sports.","Copie locale sans vérification."},
    esES={"Edición sin conexión","Sin leer","Mi página","Leído","Sin verificar","Portada","Anterior","Siguiente","Ampliar","Con arte","Esta edición no tiene artículos.",
          "Las noticias se actualizan con el addon.","La redactora se comió la sección de deportes.","Tu copia local sin verificar."},
    deDE={"Offline-Ausgabe","Ungelesen","Meine Seite","Gelesen","Ungeprüft","Titelseite","Zurück","Weiter","Großdruck","Mit Bild","Diese Ausgabe ist leer.",
          "Neue Meldungen mit dem Addon-Update.","Der Sportteil fiel der Schafredaktion zum Opfer.","Lokale Ausgabe ohne Prüfung."},
    itIT={"Edizione offline","Da leggere","Mia pagina","Letto","Non verificato","Prima pagina","Indietro","Avanti","Ingrandisci","Con figure","Nessun articolo in questa edizione.",
          "Le notizie si aggiornano con l'addon.","La direttrice ha mangiato la pagina sportiva.","Copia locale non verificata."},
    ptBR={"Edição offline","Não lida","Minha página","Lida","Sem revisão","Capa","Anterior","Próxima","Letra maior","Com arte","Esta edição não tem matérias.",
          "As notícias são atualizadas com o addon.","A editora comeu a página de esportes.","Cópia local sem verificação."},
    ruRU={"Офлайн-выпуск","Не прочитано","Мой лист","Прочитано","Без проверки","К заголовкам","Назад","Далее","Крупный текст","С рисунком","В этом выпуске нет статей.",
          "Новости обновляются вместе с аддоном.","Наша овечка съела спортивную колонку.","Местная копия без проверки."},
    zhCN={"离线版","未读","我的版面","已读","未经核实","返回头版","上一篇","下一篇","大字版","插图版","本期暂无文章。",
          "新闻随插件更新。","主编把体育版吃了。","本地稿件，未经核实。"},
    zhTW={"離線版","未讀","我的版面","已讀","未經查證","返回頭版","上一篇","下一篇","大字版","插圖版","本期暫無文章。",
          "新聞隨插件更新。","總編把體育版吃了。","本機稿件，未經查證。"},
    koKR={"오프라인판","읽지 않음","내 지면","읽음","미확인","첫 화면","이전","다음","큰 글씨","삽화 보기","이 호에는 기사가 없습니다.",
          "소식은 애드온과 함께 갱신됩니다.","편집장이 스포츠면을 먹어 버렸습니다.","직접 추가한 미확인 글입니다."},
}
language.enGB,language.esMX=language.enUS,language.esES

-- The compiler has already checked the schema. Ignore incomplete rows if a
-- partial installation supplied an older edition. No user input selects a path.
local art={gate=true,forge=true,harbor=true,fish=true,sheep=true,chest=true,press=true,
    chili=true,haste=true,daggers=true,bounty=true,moose=true,venom=true,orb=true,comet=true,lock=true,tier=true}
local byKind={news={},satire={},["local"]={}}
local function readable(copy)
    return type(copy)=="table" and type(copy.title)=="string" and type(copy.body)=="table"
        and type(copy.body[1])=="string" and type(copy.body[2])=="string"
        and (copy.body[3]==nil or type(copy.body[3])=="string")
end
for i,row in ipairs(type(P.NewsEdition)=="table" and P.NewsEdition or {}) do
    if i>48 then break end
    if readable(row) and byKind[row.kind] and type(row.date)=="string" and
        (row.kind~="news" or row.credit=="Wowhead" or row.credit=="Blizzard") then
        local list=byKind[row.kind]
        list[#list+1]=row
    end
end
local sections={}
for _,kind in ipairs({"news","satire","pvp","local"}) do
    if kind=="pvp" or #byKind[kind]>0 then sections[#sections+1]=kind end
end
local function translated(row)
    local locale=P.uiLocale=="esMX" and "esES" or P.uiLocale
    local copy=type(row.translations)=="table" and row.translations[locale]
    return readable(copy) and copy or row
end

-- These cuttings never enter the ledger. The byline stays visible in both views.
local tales={
    {scene="Wanted",title="Flag thief turns himself in twice",map="Warsong Gulch",body={
        "Pip Quickstitch marched into the watch house carrying the enemy flag. The clerk told him to take it home.",
        "He did. When it reappeared at the other base, Pip came back to report a theft."}},
    {scene="Clue",title="Druid charged with illegal parking",map="Arathi Basin",body={
        "The watch followed hoofprints from the Stables to Nell Oatcake, asleep in Travel Form outside the Mine.",
        "Nell contested the fine. The guard produced a sketch of a passenger waiting for change."}},
    {scene="Alarm",title="Alarm bell reports its own theft",map="Alterac Valley",body={
        "Bram Brasspocket tried to sneak a tower bell past the sentries under his coat.",
        "He made it all the way to the gate. Then a guard asked him to jump."}},
    {scene="Hound",title="Watch hound arrests its handler",map="Darkspear Islands",body={
        "Constable Wick gave his best hound a scrap of cloth from a missing ham.",
        "The trail led to Wick's pocket. He has asked the court to disregard the testimony of a very good boy."}},
    {scene="Witness",title="Wanted rogue wins sheep show",map="Arathi Basin",body={
        "Luli Fizzwick caught a rogue reaching for the prize purse at the Farm. She cast Polymorph.",
        "He won Best in Show, took the purse and left with a blue ribbon. The watch is questioning the judges."}},
}
for _,item in ipairs(tales) do item.kind,item.fiction="pvp",true end

-- Only these fields from the character ledger may reach the news desk. Keep
-- zero distinct from an unreadable stat. The original row is a local identity
-- for read marks and delayed score corrections, never a source of free text.
local verdicts={[0]="Defeat",[1]="Victory",[2]="Draw"}
local function matchReport(row,used)
    if type(row)~="table" then return end
    local code=F:Read(rawget,row,"code")
    local result=F:Read(rawget,row,"result")
    if not P.mapNames[code] or not verdicts[result] then return end
    local function number(key,limit)
        local n=F:Read(rawget,row,key)
        if type(n)=="number" and n>=0 and n<=(limit or 9999999999) and n==math.floor(n) then return n end
    end
    local ended=number("ended",4294967295)
    local stamp=ended and ended>0 and F:Read(date,"%Y-%m-%d",ended)
    local seconds=number("seconds",86400)
    local r={kind="pvp",key=row,map=P.mapNames[code],result=result,
        date=type(stamp)=="string" and stamp or nil,k=number("k"),d=number("d"),
        hk=number("hk"),honor=number("honor"),rep=number("rep",84000)}
    if not F:Read(rawget,row,"rpClipped") then r.rp=number("rp") end
    if seconds and seconds>0 then
        r.duration=string.format("%dm %02ds",math.floor(seconds/60),seconds%60)
    end

    -- Rotate the jokes within this issue, even after five visits to one map.
    -- Only personal killing blows qualify for a wanted notice.
    local scene=r.k==0 and "Clue" or r.k and r.k>=5 and "Wanted"
        or r.d==0 and "Hound" or r.d and r.d>2 and "Alarm"
        or r.hk and r.hk>0 and "Witness" or r.k and "Wanted" or "Seal"
    if used[scene] then
        for _,name in ipairs({"Alarm","Hound","Clue","Witness","Seal"}) do
            if not used[name] then scene=name break end
        end
    end
    used[scene],r.scene=true,scene
    local lead=result==1 and "Your side won in " or result==0 and "Your side lost in " or "It was a draw in "
    lead=lead..r.map..(r.duration and " after "..r.duration or "").."."
    if result==2 then lead=lead.." PvP Stats counts it as a loss." end
    local punch
    if scene=="Wanted" then
        r.title="Wanted for "..r.k..(r.k==1 and " KO" or " KOs")
        punch="You're still at large. The watch asks that you stop taking the wanted posters home to autograph them."
    elseif scene=="Alarm" then
        r.title="Town bell wants hazard pay"
        punch=r.d and r.d>0 and "The clerk logged "..r.d..(r.d==1 and " death" or " deaths")..
            " in your file. Every time you came back, the watch rang the alarm all over again."
            or "The watch rang the alarm when you arrived. The bell has filed a grievance and named you as a witness."
    elseif scene=="Hound" then
        r.title="Watch hound picks you out of a lineup"
        punch=r.d==0 and "No deaths on your record. The spirit healer sent out a search party to find out why."
            or "You were cleared when the hound also identified a ham, a boot and the officer holding the ham."
    elseif scene=="Clue" then
        r.title=r.k==0 and "No killing blows, still a suspect" or "Guards follow your trail in circles"
        punch="The inspector found your footprints at the scene. Yours and his. He has asked himself to stay in town."
    elseif scene=="Witness" then
        r.title="Key witness refuses to bleat"
        punch="The only witness to your alleged crimes has been eating the evidence. The watch is running out of lawn."
    else
        r.title="Case closed, stamp stuck"
        punch="Your file is sealed. So is the clerk's sleeve. The watch says you are free to go if you can find a tailor."
    end
    r.body={lead,punch}
    return r
end

local function issue()
    -- Ledger keeps an ordered, bounded, per-character history across sessions.
    -- Never substitute the current session, a practice board or lifetime totals.
    local saved=P.db and P.db.ledger
    local rows=type(saved)=="table" and F:Read(rawget,saved,"rows")
    local list,used={},{}
    if type(rows)=="table" then
        local last=#rows
        for i=last,math.max(1,last-255),-1 do
            local item=matchReport(F:Read(rawget,rows,i),used)
            if item then list[#list+1]=item end
            if #list==5 then break end
        end
    end
    for _,item in ipairs(tales) do
        if #list==5 then break end
        if not used[item.scene] then list[#list+1]=item end
    end
    return list
end

local section,story,large,reveal
local seen=setmetatable({},{__mode="k"})
local bookmark,scroll,revision={},0
local function index()
    story,scroll=nil,0
    F:Refresh()
end
local function exit()
    section,story,reveal,bookmark,scroll=nil,nil,nil,{},0
    F:Open("media")
end
local function read(row)
    if story then reveal=row.key or row end
    story,scroll=row,0
    seen[row.key or row]=true
    F:Refresh()
end

local function text(x,y,w,h,value,size,color,align)
    return F:Text(x,y,w,h,value,size,color,align,true)
end
local function headline(x,y,w,h,value,size,color)
    local f=text(x,y,w,h,value,size,color)
    local width=F:Read(f.GetUnboundedStringWidth,f)
    if type(width)=="number" and width>w and width<w*1.2 then
        P.FitPhone(f,value,math.floor(size*(w-3)/width),true)
    end
    return f
end
local function rule(y,color,h,x,w)
    local bar=F:Image(x or 12,y,w or 352,h or 1,path.."Paper.tga")
    bar:SetVertexColor(P.rgb(color))
end
local function illo(row,x,y,w,h)
    local file=art[row.art] and row.art or "press"
    local pic=F:Image(x,y,w,h,path..file..".tga")
    -- Only the PvP desk supplies scene names. Keep the original
    -- press cut if the client has not discovered the new textures yet.
    if row.kind=="pvp" then
        local ok,loaded=pcall(pic.SetTexture,pic,P.media.."DailyCrit\\"..row.scene..".tga")
        if not ok or loaded==false then
            pic:SetTexture(path.."press.tga")
        end
    end
    local trim=(1-w/(h*2))/2
    if trim>0 then pic:SetTexCoord(trim,1-trim,0,1)
    elseif trim<0 then
        trim=(1-h*2/w)/2
        pic:SetTexCoord(0,1,trim,1-trim)
    end
end
local function control(x,y,w,h,label,fn,bg,fg,size)
    size=size or 16
    local b=F:Button(x,y,w,h,label,fn,bg,fg,size,true)
    -- A long word can fit vertically on two lines yet exceed the caption
    -- width. Measure compact controls with the actual phone font.
    if label~="" and w<100 then
        local f=b.caption
        local width=F:Read(f.GetUnboundedStringWidth,f)
        if type(width)=="number" and width>w-8 then
            P.FitPhone(f,label,math.max(12,math.floor(size*(w-8)/width)),true)
        end
    end
    return b
end
local function deskName(kind,L)
    if kind=="news" then return "WoW Forever" end
    if kind=="pvp" then return "Crime News" end
    return kind=="satire" and "Tavern Talk" or L[3]
end
local function mast(c,L)
    local heading=L[1]
    if story then heading=deskName(section,L)
    elseif section~="pvp" and type(P.NewsUpdated)=="string" then heading=heading.."   "..P.NewsUpdated end
    F:Title(heading,story and index or exit,true)
    local paper=F:Image(0,0,376,640,path.."Paper.tga","BACKGROUND",-1)
    paper:SetVertexColor(P.rgb(c.paper))
    F:Image(22,8,44,44,path.."Icon.tga")
    F:Image(78,11,274,39,path.."Mast.tga"):SetVertexColor(P.rgb(c.ink))
    rule(59,c.ink,2)
end
local function desk(c,L)
    local x=12
    local widths=#sections==4 and {102,87,85,78} or #sections==3 and {134,112,106}
    for i,kind in ipairs(sections) do
        local w=widths and widths[i] or 352/#sections
        local size=#sections==4 and 15 or 17
        if kind==section then
            text(x,62,w,44,deskName(kind,L),size+1,c.red,"CENTER")
            rule(103,c.red,4,x+5,w-10)
        else
            control(x,62,w,44,deskName(kind,L),function()
                section=kind
                index()
            end,false,c.ink,size)
        end
        x=x+w
    end
end
local function credit(row,L)
    if row.kind=="news" then return row.credit end
    if row.kind=="local" then return L[5] end
    if row.kind=="pvp" then return row.fiction and "Fiction" or verdicts[row.result] end
end
local function byline(row,L,detail)
    local source=credit(row,L)
    if row.kind=="pvp" then return source.."   /   "..row.map end
    if detail then return deskName(section,L)..(source and "   /   "..source or "") end
    return source and (source.."   /   "..row.date) or row.date
end
local function arrow(y,c)
    local icon=F:Icon("Chevron",343,y,19)
    icon:SetTexCoord(1,0,0,1)
    icon:SetVertexColor(P.rgb(c.red))
end

-- Use the phone's clipped moving canvas. A drag that returns to its origin
-- must not turn into a tap. The same generation guard protects recycled rows.
local function paperPane(top,height)
    local pane=F:BeginMessages(top,height)
    local surface,goal,slide
    local function stop()
        goal=nil
        -- The phone also uses OnUpdate for an active finger drag.
        if surface and surface:GetScript("OnUpdate")==slide then surface:SetScript("OnUpdate",nil) end
    end
    local move=pane.move
    function pane:move(value,gesture)
        if gesture then stop() end
        return move(self,value,gesture)
    end
    slide=function(_,dt)
        if F.messageScroll~=pane or F.current or F.dragging or not goal then stop() return end
        local delta=goal-pane.position
        if P.db.reduce or math.abs(delta)<=2 or dt>=.06 then pane:move(goal) stop()
        else pane:move(pane.position+(delta<0 and -1 or 1)*math.max(1,math.abs(delta)*dt*17)) end
    end
    local function wheel(_,delta)
        if F.messageScroll~=pane or delta==0 or F:Read(IsMouseButtonDown,"LeftButton") then return end
        F:Blur()
        goal=math.max(0,math.min(pane.max,(goal or pane.position)-delta*80))
        if P.db.reduce then pane:move(goal,true)
        else surface:SetScript("OnUpdate",slide) end
    end
    local touch=pane.touch
    function pane:touch(b,y,h)
        touch(self,b,y,h)
        local down,drag,tap,moved,origin=b.phoneDown,b.phoneMove,b.fn
        b.panDistance=8
        b.phoneDown=function() stop() moved,origin=false,self.position down() end
        b.phoneMove=function(button,dx,dy)
            if dx*dx+dy*dy>=64 then moved=true end
            if moved and math.abs(dy)<=8 then self:move(origin,true) else drag(button,dx,dy) end
        end
        if tap then b.fn=function() if not moved then tap() end end end
        b:SetScript("OnMouseWheel",wheel)
        return b
    end
    function pane:bind(total,value,onScroll)
        self:finish(total,value,onScroll)
        -- A non-focusable surface below the clipped rows handles gutters and
        -- article text. It belongs to the pool and stops when the app closes.
        surface=control(0,top,376,height,"",nil,false)
        surface.shine:SetAlpha(0)
        self:touch(surface,0,height)
        surface.messageReveal=nil
    end
    return pane
end

local function front(c,L,list)
    desk(c,L)
    local pane=paperPane(111,527)
    local y=5
    local long=#list>3
    local target
    for i,row in ipairs(list) do
        local copy=translated(row)
        local label=byline(row,L)
        local readAlready=seen[row.key or row]
        local status=readAlready and L[4] or L[2]
        local color=readAlready and c.muted or c.red
        local height=i==1 and (long and 270 or 258) or (long and 112 or 104)
        if i==1 then
            local h=height-94
            illo(row,12,y,352,h)
            text(15,y+h+4,239,24,label,17,c.teal)
            text(255,y+h+4,106,24,status,17,color,"RIGHT")
            headline(15,y+h+27,321,62,copy.title,25,c.ink)
            arrow(y+h+48,c)
        else
            rule(y,c.rule)
            illo(row,12,y+11,106,53)
            text(12,y+66,106,26,status,16,color,"CENTER")
            text(130,y+4,232,24,label,16,c.teal)
            headline(130,y+31,209,64,copy.title,19,c.ink)
            arrow(y+49,c)
        end
        local b=control(12,y,352,height,"",function() read(row) end,false)
        pane:touch(b,y,height)
        if i==1 then b.messageReveal=function() pane:move(0,true) end
        elseif i==#list then b.messageReveal=function() pane:move(pane.max,true) end end
        if reveal==(row.key or row) then target=b end
        y=y+height
    end
    rule(y,c.ink,2)
    local note=section=="news" and L[12] or section=="satire" and L[13] or L[14]
    if section=="pvp" then
        note=list[5].fiction and "Your matches replace the fictional stories as you play."
            or "Your five latest battlegrounds, newest first."
    end
    local footer=long and 79 or 56
    text(15,y+4,346,footer-8,note,16,c.muted,"CENTER")
    pane:bind(y+footer,bookmark[section] or 0,function(_,pos) bookmark[section]=pos end)
    if target and (target.messageY<pane.position or target.messageY+target.messageH>pane.position+pane.height) then
        target.messageReveal()
    end
    reveal=nil
end

-- Lay out one paragraph at its reading size before measuring. No article
-- has to fit a single viewport, including private editions and large type.
local function paragraph(y,value,size,color,title)
    local f=(title and headline or text)(16,y,344,1024,value,size,color)
    local h=F:Read(f.GetStringHeight,f)
    if type(h)~="number" or h<=0 then
        h=math.ceil(#value*size*.6/344+1)*size*1.2
    end
    h=math.ceil(h)+5
    P.at(f,16,y,344,h)
    if f.SetJustifyV then f:SetJustifyV("TOP") end
    return y+h
end
local stats={{"k","Killing blows"},{"d","Deaths"},{"hk","Honorable kills"},{"honor","Honor"},
    {"rep","Reputation"},{"rp","Rank points"}}
local function figures(row,y,c)
    local n=0
    rule(y,c.ink,2)
    text(16,y+5,342,30,"YOUR SCORECARD",16,c.teal)
    y=y+37
    local h=large and 45 or 34
    for _,item in ipairs(stats) do
        local v=row[item[1]]
        if v then
            rule(y,c.rule)
            text(16,y,218,h,item[2],large and 22 or 18,c.ink)
            text(235,y,125,h,tostring(v),large and 24 or 20,c.ink,"RIGHT")
            y,n=y+h,n+1
        end
    end
    if n==0 then y=paragraph(y,"No personal figures were recorded.",18,c.muted) end
    return y
end
local function article(c,L,list)
    local row=story
    local copy=translated(row)
    local pane=paperPane(64,501)
    text(14,0,row.date and 234 or 346,36,byline(row,L,true),16,c.teal)
    if row.date then text(249,0,112,36,row.date,16,c.muted,"RIGHT") end
    local y=41
    if not large then
        local h=176
        if row.key then
            local count=0
            for _,item in ipairs(stats) do if row[item[1]] then count=count+1 end end
            h=count>2 and 162 or 150
        end
        illo(row,12,y,352,h)
        y=y+h+12
    end
    y=paragraph(y,copy.title,large and 31 or 26,c.ink,true)+9
    for _,body in ipairs(copy.body) do
        y=paragraph(y,body,large and 24 or 19,c.ink)+10
    end
    if row.key then y=figures(row,y+2,c) end
    pane:bind(y+10,scroll,function(_,pos) scroll=pos end)
    rule(570,c.rule)
    local long=pane.max>0
    control(12,580,long and 86 or 112,46,L[6],index,c.wash,c.ink)
    control(long and 102 or 130,580,long and 88 or 116,46,large and L[10] or L[9],function()
        large=not large
        scroll=0
        F:Refresh()
    end,c.wash,c.ink)
    if long then
        control(194,580,44,46,"Up",function() pane:move(pane.position-240,true) end,c.wash,c.ink)
        control(242,580,50,46,"Down",function() pane:move(pane.position+240,true) end,c.wash,c.ink)
    end
    if #list>1 then
        control(long and 296 or 252,580,long and 68 or 112,46,L[8],function()
            for i,item in ipairs(list) do
                if item==story then read(list[i%#list+1]) return end
            end
            read(list[1])
        end,c.red,c.paper)
    end
end

local function render()
    local c=sheets[F.db.theme] or sheets.Dark
    local L=language[P.uiLocale] or language.enUS
    if not section or section=="pvp" then
        revision=P.ledger and P.ledger.revision
        byKind.pvp=issue()
        if not section then
            if byKind.pvp[1].key then section="pvp"
            elseif sections[1]~="pvp" then section=sections[1]
            elseif #byKind["local"]>0 then section="local" end
        end
        if story then
            -- Preserve the open case across a late correction or a new result.
            for _,item in ipairs(byKind.pvp) do
                if item==story or story.key and item.key==story.key then story=item break end
            end
        end
    end
    mast(c,L)
    if not section then
        illo({art="press"},12,144,352,176)
        text(22,334,332,100,L[11],21,c.ink,"CENTER")
        control(76,450,224,48,"Crime News",function() section="pvp" index() end,c.wash,c.ink)
        return
    end
    if story then article(c,L,byKind[section]) else front(c,L,byKind[section]) end
end
F:Register("news",render)
F:Tick(function()
    if F.app~="news" or section~="pvp" or F.apps.news~=render or F.current then return end
    if F.mode=="awake" and F.root:IsVisible() and not F.cover:IsShown()
        and revision~=(P.ledger and P.ledger.revision) and not F:Read(IsMouseButtonDown,"LeftButton") then
        F:Refresh()
    end
end)
