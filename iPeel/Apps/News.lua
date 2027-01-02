-- The Daily Crit. All stories and images ship with iPeel. Session state only.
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
for _,kind in ipairs({"news","satire","local"}) do
    if #byKind[kind]>0 then sections[#sections+1]=kind end
end
local function translated(row)
    local locale=P.uiLocale=="esMX" and "esES" or P.uiLocale
    local copy=type(row.translations)=="table" and row.translations[locale]
    return readable(copy) and copy or row
end

local section,page,story,large=sections[1],1,nil,false
local seen,bookmark={},{}
local function index()
    story=nil
    F:Refresh()
end
local function exit()
    section,page,story=sections[1],1,nil
    bookmark={}
    F:Open("media")
end
local function read(n)
    story,page=n,math.ceil(n/3)
    seen[byKind[section][n]]=true
    F:Refresh()
end
local function text(x,y,w,h,value,size,color,align)
    return F:Text(x,y,w,h,value,size,color,align,true)
end
local function headline(x,y,w,h,value,size,color)
    local f=text(x,y,w,h,value,size,color)
    -- Keep a short final word on the same line when a modest adjustment
    -- suffices. Longer titles retain the room for a second line.
    local width=F:Read(f.GetUnboundedStringWidth,f)
    if type(width)=="number" and width>w and width<w*1.25 then
        P.FitPhone(f,value,math.floor(size*(w-4)/width),true)
    end
end
local function rule(y,color,h,x,w)
    local bar=F:Image(x or 12,y,w or 352,h or 1,path.."Paper.tga")
    bar:SetVertexColor(P.rgb(color))
end
local function illo(row,x,y,w,h)
    local file=art[row.art] and row.art or "press"
    local pic=F:Image(x,y,w,h,path..file..".tga")
    -- Preserve the aspect ratio of the two-to-one artwork in smaller cuts.
    local trim=(1-w/(h*2))/2
    if trim>0 then pic:SetTexCoord(trim,1-trim,0,1)
    elseif trim<0 then
        trim=(1-h*2/w)/2
        pic:SetTexCoord(0,1,trim,1-trim)
    end
end
local function control(x,y,w,h,label,fn,bg,fg,size)
    return F:Button(x,y,w,h,label,fn,bg,fg,size or 16,true)
end
local function mast(c,L)
    local heading=L[1]
    if story then heading=heading.."   "..story.."/"..#byKind[section]
    elseif type(P.NewsUpdated)=="string" then heading=heading.."   "..P.NewsUpdated end
    F:Title(heading,story and index or exit,true)
    local paper=F:Image(0,0,376,636,path.."Paper.tga","BACKGROUND",-1)
    paper:SetVertexColor(P.rgb(c.paper))
    F:Image(22,8,44,44,path.."Icon.tga")
    F:Image(78,11,274,39,path.."Mast.tga"):SetVertexColor(P.rgb(c.ink))
    rule(59,c.ink,2)
end
local function deskName(kind,L)
    if kind=="news" then return "WoW Forever" end
    return kind=="satire" and "Troll News" or L[3]
end
local function desk(c,L)
    if not section then return end
    local w=math.floor(352/#sections)
    for i,kind in ipairs(sections) do
        local x=12+(i-1)*w
        if kind==section then
            text(x,62,w,44,deskName(kind,L),19,c.red,"CENTER")
            rule(103,c.red,4,x+5,w-10)
        else
            control(x,62,w,44,deskName(kind,L),function()
                bookmark[section]=page
                section,page=kind,bookmark[kind] or 1
                index()
            end,false,c.ink,17)
        end
    end
end
local function credit(row,L)
    if row.kind=="news" then return row.credit end
    if row.kind=="local" then return L[5] end
end
local function arrow(x,y,c)
    local icon=F:Icon("Chevron",x,y,19)
    icon:SetTexCoord(1,0,0,1)
    icon:SetVertexColor(P.rgb(c.red))
end
local function front(c,L,list)
    desk(c,L)
    local pages=math.ceil(#list/3)
    local function flip(d)
        local nextPage=math.min(pages,math.max(1,page+d))
        if page~=nextPage then page=nextPage index() end
    end
    for i=1,3 do
        local n=(page-1)*3+i
        local row=list[n]
        if not row then break end
        local copy=translated(row)
        local y=i==1 and 116 or 376+(i-2)*98
        local source=credit(row,L)
        local label=source and (source.."   /   "..row.date) or row.date
        local status=seen[row] and L[4] or L[2]
        local color=seen[row] and c.muted or c.red
        local solo=i==1 and n==#list
        if i==1 then
            illo(row,12,y,352,164)
            text(15,284,224,24,label,17,c.teal)
            text(241,284,119,24,status,17,color,"RIGHT")
            headline(15,307,321,62,copy.title,26,c.ink)
            arrow(343,328,c)
            if solo then
                rule(378,c.rule)
                local excerpt=text(16,399,344,152,copy.body[1],20,c.ink)
                if excerpt.SetJustifyV then excerpt:SetJustifyV("TOP") end
            end
        else
            rule(y-2,c.rule)
            -- Full-width cuts keep the angler's bait and the moose's antlers.
            illo(row,12,y+9,106,53)
            text(12,y+64,106,24,status,17,color,"CENTER")
            text(130,y+6,225,23,label,17,c.teal)
            text(130,y+29,208,58,copy.title,19,c.ink)
            arrow(343,y+46,c)
        end
        local b=control(12,y,352,solo and 453 or i==1 and 255 or 94,"",function() read(n) end,false)
        F:Swipe(b,function(dx,dy)
            if math.abs(dx)>24 and math.abs(dx)>math.abs(dy) then flip(dx<0 and 1 or -1) end
        end)
        if pages>1 then
            b:EnableMouseWheel(true)
            b:SetScript("OnMouseWheel",function(_,d) flip(d<0 and 1 or -1) end)
        end
    end
    rule(574,c.ink,2)
    if pages>1 then
        if page>1 then control(12,582,121,46,L[7],function() flip(-1) end,c.wash,c.ink) end
        text(134,582,108,46,page.." / "..pages,17,c.ink,"CENTER")
        if page<pages then control(243,582,121,46,L[8],function() flip(1) end,c.wash,c.ink) end
    else
        local note=section=="news" and L[12] or section=="satire" and L[13] or L[14]
        text(15,580,346,47,note,16,c.muted,"CENTER")
    end
end
local function article(c,L,list)
    local row=list[story]
    local copy=translated(row)
    local label=deskName(section,L)
    local source=credit(row,L)
    text(14,63,232,42,source and (label.."   /   "..source) or label,16,c.teal)
    text(249,63,112,42,row.date,16,c.muted,"RIGHT")
    local y=105
    if not large then
        illo(row,12,y,352,176)
        y=y+180
    end
    headline(15,y,346,large and 82 or 66,copy.title,large and 30 or 26,c.ink)
    y=y+(large and 90 or 70)
    local body=copy.body[1].."\n\n"..copy.body[2]
    if copy.body[3] then body=body.."\n\n"..copy.body[3] end
    local content=text(16,y,344,564-y,body,large and 24 or 18,c.ink)
    if content.SetJustifyV then content:SetJustifyV("TOP") end
    rule(570,c.rule)
    control(12,580,112,46,L[6],index,c.wash,c.ink)
    control(130,580,116,46,large and L[10] or L[9],function()
        large=not large
        F:Refresh()
    end,c.wash,c.ink)
    if #list>1 then
        control(252,580,112,46,L[8],function()
            read(story%#list+1)
        end,c.red,c.paper)
    end
end

F:Register("news",function()
    local c=sheets[F.db.theme] or sheets.Dark
    local L=language[P.uiLocale] or language.enUS
    mast(c,L)
    if not section then
        illo({art="press"},12,144,352,176)
        text(22,334,332,100,L[11],21,c.ink,"CENTER")
        return
    end
    local list=byKind[section]
    if story then article(c,L,list) else front(c,L,list) end
end)
