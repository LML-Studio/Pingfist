-- Local map index, field notes and opening card. These helpers do not send chat.
local _,P=...
local L,fit,button,label,at,art,C=P.L,P.Fit,P.button,P.label,P.at,P.art,P.ink
P.RegisterTranslations({
    ["Map index"]={"Index de carte","Índice del mapa","Точки карты","Kartenindex","地图索引","지도 목록"},
    ["Objectives"]={"Objectifs","Objetivos","Цели","Ziele","目标","목표"},
    ["Sieges"]={"Sièges","Asedios","Осады","Belagerung","围攻","공성"},
    ["Pickups"]={"Bonus","Mejoras","Бонусы","Boni","增益","강화 효과"},
    ["Opening"]={"Départ","Inicio","Старт","Start","开场","시작"},
    ["Only confirmed timers appear."]={"Minuteries confirmées seulement.","Solo tiempos confirmados.","Только известное время.","Nur bestätigte Zeiten.","仅显示已确认的计时。","확인된 시간만 표시합니다."},
    ["No observed siege"]={"Aucun siège observé","Sin asedios observados","Нет данных об осаде","Keine Belagerung erfasst","未观察到围攻","관측된 공성 없음"},
    ["Select by name. No chat."]={"Choix par nom, sans envoi.","Selecciona sin enviar.","Выбор без отправки.","Auswahl ohne Nachricht.","选择地点，不发消息。","선택만 하며 전송하지 않습니다."},
    ["Took it"]={"Pris","Lo tomé","Взял","Genommen","已拾取","획득"},
    ["Estimate"]={"Estimation","Estimación","Оценка","Schätzung","估计","예상"},
    ["Seen ready"]={"Vu sur place","Disponible","На месте","Verfügbar","已看到","확인됨"},
    ["Speed"]={"Vitesse","Velocidad","Скорость","Tempo","疾速","속도"},
    ["Healing"]={"Soins","Curación","Лечение","Heilung","恢复","회복"},
    ["Rage"]={"Fureur","Furia","Ярость","Wut","狂暴","분노"},
    ["Local observation only"]={"Observation locale","Solo observación local","Личная отметка","Nur eigene Beobachtung","仅本地记录","개인 관찰 기록"},
    ["Enter seconds (1-600)"]={"Durée en secondes (1-600)","Segundos (1-600)","Секунды (1-600)","Sekunden (1-600)","输入秒数 (1-600)","시간 입력 (1-600초)"},
    ["Timer ended? Check again."]={"Délai écoulé ? À revérifier.","Al terminar, compruébalo.","Время вышло? Проверьте.","Nach Ablauf erneut prüfen.","时间到后请再次确认。","시간이 지나면 다시 확인하세요."},
    ["Skip"]={"Passer","Omitir","Пропустить","Überspringen","跳过","건너뛰기"},
    ["Edit plan"]={"Modifier","Editar","Изменить","Bearbeiten","编辑方案","작전 편집"},
    ["Start time unknown"]={"Départ inconnu","Inicio sin confirmar","Время неизвестно","Startzeit unbekannt","开始时间未知","시작 시간 미정"},
    ["Press Opening to send the plan."]={"Utilise Départ pour annoncer le plan.","Pulsa Inicio para enviar el plan.","Нажми Старт для отправки плана.","Mit Start den Plan senden.","点击开场发送计划。","시작 버튼으로 계획을 알리세요."},
    ["HUD size and opacity"]={"Taille et opacité","Tamaño y opacidad","Размер и прозрачность","Größe und Deckkraft","大小和不透明度","크기 및 불투명도"},
    ["Width"]={"Largeur","Ancho","Ширина","Breite","宽度","너비"},
    ["Opacity"]={"Opacité","Opacidad","Непрозрачность","Deckkraft","不透明度","불투명도"},
    ["Next objective"]={"Objectif suivant","Objetivo siguiente","Следующая цель","Nächstes Ziel","下一个目标","다음 목표"},
    ["Previous objective"]={"Objectif précédent","Objetivo anterior","Предыдущая цель","Vorheriges Ziel","上一个目标","이전 목표"},
    ["Preview next action"]={"Aperçu de l’action suivante","Vista de la siguiente acción","Следующее действие","Nächste Aktion ansehen","预览下一项操作","다음 동작 미리 보기"},
    ["Use previewed action"]={"Activer l’action affichée","Usar acción mostrada","Выполнить действие","Vorschau bestätigen","执行预览操作","미리 본 동작 실행"},
    ["Next report tab"]={"Onglet suivant du bilan","Siguiente pestaña del informe","Вкладка отчёта","Nächste Statistikseite","下一页战报","다음 통계 탭"},
    ["Cancel preview"]={"Annuler l’aperçu","Cancelar vista previa","Отмена просмотра","Vorschau abbrechen","取消预览","미리 보기 취소"},
})
local owners={allied={"+","Allied","Plate"},enemy={"-","Enemy","Plate"},fight={"!","Fight","Key"},
    neutral={"o","Neutral","Plate"},unknown={"?","Unknown","Plate"}}
local factionPaint={Alliance="Sky",Horde="Hot"}
local factionText={Alliance="72c6ff",Horde="ff777e"}
local sites={
    -- Short offsets leave space for the existing objective hit boxes.
    AB={{.405,.16},{.395,.71},{.69,.48},{.615,.20},{.58,.71}},
    DS={{.398,.35,9,"Alliance"},{.43,.14,8,"Alliance"},{.68,.62,9,"Horde"},{.57,.86,8,"Horde"}},
    WSG={{.88,.38,8,"Horde"},{.12,.62,8,"Alliance"}},
}
local kinds={[8]="Rage",[9]="Healing",[10]="Speed"}
local function clock(sec)
    if not sec or sec<=0 then return "?" end
    return ("%d:%02d"):format(math.floor(sec/60),sec%60)
end
local function state(index)
    local rec=P.pickups[index]
    if not rec then return "?" end
    if rec.ready then return "OK" end
    local s=math.ceil(rec.untilTime-GetTime())
    if s<=0 then P.pickups[index]=nil return "?" end
    return (rec.estimate and "~" or "")..clock(s),true
end
local function tint(t,hex,alpha)
    local r,g,b=P.rgb(hex)
    t:SetColorTexture(r,g,b,alpha or 1)
end
local function renderBadge(b,row,i)
    local tag=state(i)
    local k=row[3] or P.pickupTypes[i]
    if k then b:Glyph("Moves",k,17) at(b.glyph,(b:GetWidth()-17)/2,0,17,17) end
    if b.glyph then b.glyph:SetShown(k~=nil) end
    fit(b.title,tag,true)
    b:Paint(tag=="OK" and "Alive" or tag=="?" and "Plate" or "Sky")
    if P.BonusFX then P:BonusFX(b,tag=="OK") end
end
local function pickupName(i)
    local row=sites[P:CurrentMap()][i]
    return row[4] and L(row[4]).."  /  "..L(kinds[row[3]]) or P:NodeName(i)
end
local function mark(owner,i)
    local r=owners[owner] or owners.unknown
    local prefix=P.chosen==i and "> " or ""
    if P:CurrentMap()=="WSG" then return prefix end
    return prefix..r[1]
end
local function drawIndex(f,code)
    local list,active={},false
    local siege=f.page=="siege"
    for i in ipairs(P.nodes[code]) do
        local owner,seconds=P:Control(i)
        if not siege or owner=="fight" then
            list[#list+1]={i,owner,seconds}
            active=active or seconds~=nil
        end
    end
    if siege then
        table.sort(list,function(a,b)
            if a[3]==b[3] then return a[1]<b[1] end
            return (a[3] or 9999)<(b[3] or 9999)
        end)
    end
    local cols=#list>10
    local width=cols and 162 or 326
    local h=cols and 24 or 42
    for j,b in ipairs(f.rows) do
        local entry=list[j]
        b:SetShown(entry~=nil)
        if entry then
            local i,owner,t=unpack(entry)
            b.index=i
            local r=owners[owner] or owners.unknown
            local name=P.PlaceTitle(P:NodeName(i))
            local sign=mark(owner,i)
            local s=t and clock(t) or L(r[2])
            b.tip=code=="WSG" and name or name.."  /  "..L(r[2])..(t and "  "..clock(t) or "")
            local faction=P:ObjectiveOwner(i)
            b:Paint(factionPaint[faction] or r[3],faction)
            local tall=not cols
            local y=42+math.floor((j-1)/(cols and 2 or 1))*h
            at(b,14+(cols and (j-1)%2*164 or 0),y,width,h-1)
            at(b.skin,0,0,width,h-1)
            at(b.title,6,0,width-12,h-2)
            if code=="WSG" then
                fit(b.title,sign..name,true)
            else
                fit(b.title,sign.."  "..(tall and name or L(P.nodes[code][i].short))..(tall and "   /   "..s or t and "  "..clock(t) or ""),true)
            end
        end
    end
    fit(f.list.note,#list==0 and "No observed siege" or siege and "Only confirmed timers appear." or "Select by name. No chat.")
    return active
end
local function drawPickups(f,code)
    local view=f.bonus
    local rows=sites[code]
    local selected=f.selected
    for j,b in ipairs(view.sites) do
        b:SetShown(rows[j]~=nil)
        if rows[j] then
            local tag=state(j)
            b:Paint(j==selected and "Key" or "Plate")
            fit(b.title,pickupName(j).."   "..tag,true)
        end
    end
    for k,b in pairs(view.types) do
        b:SetShown(code=="AB")
        b:Paint(P.pickupTypes[selected]==k and "Sky" or "Plate")
    end
    local rec=P.pickups[selected]
    for i,b in ipairs(view.states) do
        b:Paint((rec and rec.mode or 1)==i and "Key" or "Plate")
    end
end
local function clearNote(f)
    f.bonus.seconds:ClearFocus()
    f.bonus.seconds:SetText("")
    fit(f.bonus.hint,"Enter seconds (1-600)")
end
local function note(f,mode)
    local index=f.selected
    local input=f.bonus.seconds
    if mode==1 then P.pickups[index]=nil
    elseif mode==4 then P.pickups[index]={ready=true,mode=4}
    else
        local x=input:GetText()
        local n=x:match("^%d+$") and tonumber(x)
        if not n or n<1 or n>600 then
            fit(f.bonus.hint,"Enter seconds (1-600)")
            input:SetFocus()
            return
        end
        P.pickups[index]={untilTime=GetTime()+n,estimate=mode==3,mode=mode}
    end
    input:ClearFocus()
    fit(f.bonus.hint,"Timer ended? Check again.")
    P:Refresh()
end
local function bonusPanel(f)
    local view=f.bonus
    view.sites,view.states,view.types={},{},{}
    for j=1,5 do
        local b=button(view,14+(j-1)%2*164,44+math.floor((j-1)/2)*32,162,31,"",nil,function()
            f.selected=j
            clearNote(f)
            P:Refresh()
        end,"Plate",15)
        view.sites[j]=b
    end
    for i=8,10 do
        local b=button(view,14+(i-8)*109,148,107,28,kinds[i],nil,function()
            if P.pickupTypes[f.selected]~=i then P.pickups[f.selected]=nil end
            P.pickupTypes[f.selected]=i
            P:Refresh()
        end)
        view.types[i]=b
    end
    label(view,"Local observation only",18,182,320,23,16,C.ice)
    view.hint=label(view,"Enter seconds (1-600)",16,208,241,28,14,nil,"LEFT")
    local t=CreateFrame("EditBox",nil,view,"InputBoxTemplate")
    view.seconds=t
    at(t,266,207,62,28)
    t:SetAutoFocus(false)
    t:SetNumeric(true)
    t:SetMaxLetters(3)
    t:SetScript("OnEnterPressed",function() t:ClearFocus() end)
    t:SetScript("OnEscapePressed",function() f:Hide() end)
    for i,s in ipairs({"Unknown","Took it","Estimate","Seen ready"}) do
        view.states[i]=button(view,14+(i-1)%2*164,244+math.floor((i-1)/2)*36,162,35,s,nil,function() note(f,i) end)
    end
end
local function readyToPlan()
    return P.preparing and not P:IsPreview() and not P.completed
end
local function drawPlan(f,code)
    local intro=f.intro
    local txt,why=P:Describe("opening")
    local s=not P:IsPreview() and P:PreparationSeconds()
    fit(intro.timer,s and clock(s) or L("Start time unknown"))
    fit(intro.side,code.."   /   "..L((P.teamKnown or P:IsPreview()) and (P.horde and "Horde" or "Alliance") or "Unknown"),true)
    local text=txt or why or "?"
    local t=intro.copy
    t:SetText(text)
    if t.IsTruncated then
        for size=18,11,-1 do
            t:SetFont(t.pfFont,size,"")
            if not t:IsTruncated() then break end
        end
    end
    intro.edit:SetShown(P.teamKnown or P:IsPreview())
    intro.use:SetShown(readyToPlan() and txt~=nil)
end
local function panel(f)
    local p=CreateFrame("Frame",nil,f)
    at(p,0,0,354,342)
    p:Hide()
    return p
end
local function buildPanel(h)
    local f=CreateFrame("Frame","iPeelField",h)
    f:Hide()
    f:EnableMouse(true)
    f:SetFrameLevel(h:GetFrameLevel()+18)
    at(f,1,160,354,342)
    table.insert(UISpecialFrames,"iPeelField")
    tint(art(f,nil,6,0,342,342,"BACKGROUND"),"dd9b42")
    tint(art(f,nil,7,1,340,340,"BORDER"),"211134")
    f.list,f.bonus,f.intro=panel(f),panel(f),panel(f)
    f.tabs={}
    for j,row in ipairs({{"names","Map index"},{"bonus","Pickups"},{"plan","Opening"}}) do
        f.tabs[j]=button(f,13+(j-1)*98,6,97,31,row[2],nil,function(b) P:ShowField(b.page) end,"Plate",15)
    end
    f.close=button(f,308,6,32,31,"","Close",function() f:Hide() end,false):Glyph("Edge",3,28)
    f.rows={}
    for j=1,21 do
        local b=button(f.list,0,0,1,1,"",nil,function(s)
            local index=s.index
            f:Hide()
            P:Choose(index)
        end,"Plate",14)
        b.rawTip=true
        f.rows[j]=b
    end
    f.list.note=label(f.list,"",15,308,324,24,14,C.ice)
    bonusPanel(f)
    local intro=f.intro
    intro.side=label(intro,"",17,52,320,24,19,C.ice)
    intro.timer=label(intro,"",18,79,318,34,24,C.gold)
    intro.copy=label(intro,"",24,115,306,123,18,C.paper)
    intro.copy:SetWordWrap(true)
    intro.edit=button(intro,16,250,159,36,"Edit plan",nil,function()
        local id=P:CurrentMap()..(P.horde and "H" or "A")
        P:OpenMessages(id)
        f:Hide()
    end,"Sky",17)
    intro.skip=button(intro,179,250,159,36,"Skip",nil,function() f:Hide() end,"Plate",17)
    intro.use=label(intro,"Press Opening to send the plan.",16,297,322,24,16,C.gold)
    f:SetScript("OnHide",function()
        if not P:IsPreview() then
            local pane=h.maps and h.maps[f.code]
            for _,pin in ipairs(pane and pane.pickups or {}) do pin:Hide() end
            if h.pickTick then h.pickTick:Cancel() h.pickTick=nil end
        end
        f.page=nil
        clearNote(f)
        P:CancelConfirm()
    end)
    return f
end
function P:ShowField(page,index)
    local h=self.board
    if not h or not h:IsVisible() or not self.db.locked then return end
    local code=self:CurrentMap()
    local f=self.field
    if self.readings then self.readings:Hide() end
    self:ClearBoardIntent()
    self:CancelCount()
    self:CancelConfirm()
    if self.ClearFocusAction then self:ClearFocusAction() end
    f.selected=index or f.selected or 1
    if page=="bonus" and not sites[code] then page="siege" end
    f.page=page or "names"
    clearNote(f)
    f:Show()
    self:Refresh()
end
local function showPins(pane,code)
    local data=sites[code]
    if not data then return false end
    -- Manual observations live in the index. Their sample pins remain
    -- available in practice without filling a live map with question marks.
    local display=P.db.locked and P:IsPreview()
    if not display then
        for _,pin in ipairs(pane.pickups or {}) do pin:Hide() end
        return false
    end
    if not pane.pickups then
        pane.pickups={}
        for i,r in ipairs(data) do
            local b=button(pane,math.floor(340*r[1])-14,math.floor(340*r[2])-16,28,32,"",
                function() return L("Pickups").."  /  "..pickupName(i) end,
                function() P:ShowField("bonus",i) end,"Plate",12)
            at(b.title,-4,16,36,16)
            at(b.skin,-2,15,32,16)
            pane.pickups[i]=b
        end
    end
    local active=false
    for i,row in ipairs(data) do
        local b=pane.pickups[i]
        b:Show()
        renderBadge(b,row,i)
        active=active or (P.pickups[i] and P.pickups[i].untilTime)
    end
    return active
end

local function drawMarks(pane,code)
    if code=="WSG" then return end
    for i,b in ipairs(pane.points) do
        local s=P:Control(i)
        if not b.sign then
            local av=code=="AV"
            local w=av and 12 or 18
            local x,y=av and -6 or 5,av and 0 or 8
            b.signBack=art(b,"Plate",x,y,w,16,"OVERLAY")
            b.sign=label(b,"",x,y,w,16,13,C.gold)
            b.cursor=label(b,">",av and -13 or -5,y,11,16,17,C.gold)
            b.cursor:SetShadowColor(0,0,0,1)
            b.cursor:SetShadowOffset(1,-1)
        end
        local state=owners[s] or owners.unknown
        b.sign:SetText(state[1])
        b.sign:SetTextColor(P.rgb(factionText[P:ObjectiveOwner(i)] or C.gold))
        b.cursor:SetShown(i==P.chosen)
    end
end

function P:InitBoardExtras(h)
    self.field=buildPanel(h)
    if self.readings then self.readings:HookScript("OnShow",function() self.field:Hide() self:ClearFocusAction() end) end
    -- The title remains a drag surface when editing the layout.
    h.index=button(h,78,7,188,25,"","Map index",function()
        if P.field:IsShown() then P.field:Hide() else P:ShowField() end
    end,false)
    h.index.arrow=label(h.index,">",174,1,12,21,17,C.gold)
    self.picker:HookScript("OnShow",function() self.field:Hide() end)
end
function P:HideBoardExtras(h)
    if self.field then self.field:Hide() end
    if self.ClearFocusAction then self:ClearFocusAction() end
    if h and h.pickTick then h.pickTick:Cancel() h.pickTick=nil end
end
function P:RefreshBoardExtras(h,code,pane)
    local f=self.field
    local fresh=f.code~=code or f.practice~=self:IsPreview() or f.side~=self.horde or f.teamKnown~=self.teamKnown
    if fresh then
        f:Hide()
        f.code,f.practice,f.side,f.teamKnown,f.selected=code,self:IsPreview(),self.horde,self.teamKnown,1
        self.pickups,self.pickupTypes={},{}
        f.prep=nil
    end
    local prep=readyToPlan()
    if not self.db.locked then f:Hide() end
    if not prep and f.prep and f.page=="plan" then f:Hide() end
    -- Preparation exposes the opening action on the HUD. The index and
    -- its full plan are opt-in and may never obscure the battleground.
    f.prep=prep
    h.index:SetShown(self.db.locked)
    drawMarks(pane,code)
    local active=showPins(pane,code)
    if f:IsShown() then
        local siege=code=="AV"
        f.tabs[1].page="names"
        f.tabs[2].page=siege and "siege" or "bonus"
        f.tabs[3].page="plan"
        fit(f.tabs[2].title,siege and "Sieges" or "Pickups")
        for _,tab in ipairs(f.tabs) do tab:Paint(tab.page==f.page and "Key" or "Plate") end
        f.list:SetShown(f.page=="names" or f.page=="siege")
        f.bonus:SetShown(f.page=="bonus")
        f.intro:SetShown(f.page=="plan")
        if f.list:IsShown() then drawIndex(f,code)
        elseif f.bonus:IsShown() then drawPickups(f,code)
        else drawPlan(f,code) end
    end
    if active and not h.pickTick then
        h.pickTick=C_Timer.NewTimer(1,function()
            h.pickTick=nil
            if h:IsShown() then P:Refresh() end
        end)
    elseif not active and h.pickTick then h.pickTick:Cancel() h.pickTick=nil end
end
function P:ForgetFieldNotes()
    -- A back-to-back match can have the same map code.
    self.drawn=nil
    if not self.field then return end
    self.field.code=nil
    self:HideBoardExtras(self.board)
end
function P:FieldSettings(f)
    f.mix=button(f,21,462,167,35,"Sound & effects",nil,function()
        if P.ShowMixer then f:Hide() P:ShowMixer() end
    end,"Sky")
    local box=CreateFrame("Frame",nil,f)
    box:Hide()
    at(box,14,315,352,146)
    box:EnableMouse(true)
    box:SetFrameLevel(f:GetFrameLevel()+18)
    tint(art(box,nil,0,0,352,146,"BACKGROUND"),"25123a")
    f.tune=button(f,190,462,167,35,"HUD size and opacity",nil,function()
        box:SetShown(not box:IsShown())
    end)
    f.tuneBox=box
    local function show()
        fit(box.width,L("Width").."   "..math.floor(P.db.board.s*356+.5).." px")
        fit(box.opacity,L("Opacity").."   "..math.floor(P.db.opacity*100+.5).."%")
    end
    local function apply()
        P:Place(P.board)
        P:RefreshConfig()
        show()
    end
    for i,key in ipairs({"width","opacity"}) do
        local y=8+(i-1)*45
        box[key]=label(box,"",56,y,239,38,18,C.gold)
        for _,d in ipairs({-1,1}) do
            local b=button(box,d<0 and 9 or 302,y,42,38,d<0 and "-" or "+",nil,function()
                if key=="width" then
                    local px=math.floor(P.db.board.s*356+.5)
                    P.db.board.s=P.clamp(px+2*d,304,480,356)/356
                else
                    P.db.opacity=P.clamp(P.db.opacity+d*.05,.60,1,1)
                end
                apply()
            end,"Sky",23)
            if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp") end
            box[key..(d<0 and "Down" or "Up")]=b
        end
    end
    box.reset=button(box,10,100,162,36,"Reset",nil,function()
        P.db.opacity,P.db.board.s=1,1
        apply()
    end,"Plate")
    button(box,180,100,162,36,"Close",nil,function() box:Hide() end,"Hot")
    box:SetScript("OnShow",show)
    f:HookScript("OnHide",function() box:Hide() end)
end

-- Only opt-in bindings. Never capture ordinary keyboard input or replay a key.
local bindings={NEXT="Next objective",PREV="Previous objective",FOCUS="Preview next action",
    USE="Use previewed action",BACK="Cancel preview",REPORT="Next report tab",INDEX="Map index"}
function P:FieldBindings()
    local phone=self.Phone and self.db and self.db.phone
    local phoneNames=phone and not phone.compact and {
        NEXT="Next phone control",PREV="Previous phone control",FOCUS="Focus a text field or highlight next control",
        USE="Activate selected control",BACK="Back or dock",REPORT="PvP Stats or next report tab",INDEX="Open Map"}
    for id,name in pairs(bindings) do _G["BINDING_NAME_PINGFIST_"..id]=phoneNames and phoneNames[id] or L(name) end
end
local selected
function P:ClearFocusAction()
    if not selected then return end
    local b=selected.b
    if selected.timer then selected.timer:Cancel() end
    selected=nil
    if b:IsVisible() then b:GetScript("OnLeave")(b) end
    self:ClearBoardIntent(b)
end
local function options()
    local a={}
    local function add(b,key)
        if b and b:IsVisible() then a[#a+1]={b=b,key=key or "LeftButton"} end
    end
    if P.picker:IsVisible() then
        for _,i in ipairs({0,1,2,"1-2",3,4}) do add(P.picker.allies[i]) end
        for _,b in ipairs(P.picker.bands or {}) do add(b) end
        add(P.picker.exact)
    else
        if P:CurrentMap()=="WSG" and not readyToPlan() then
            local pt=P.board.maps.WSG.points[P.chosen]
            add(pt) add(pt,"RightButton")
        end
        for _,b in ipairs(P.board.row) do add(b) end
        if P.board.support and not readyToPlan() then
            add(P.board.support.heal) add(P.board.support.dispel)
        end
    end
    return a
end
local function signature(s)
    local b=s.b
    return b.preview and b.preview(b,s.key) or b.intent and b.intent(b) or b.title:GetText()
end
local function focusNext()
    local entries=options()
    if #entries==0 then P:ClearFocusAction() return end
    local pos=selected and selected.n%#entries+1 or 1
    P:ClearFocusAction()
    local s=entries[pos]
    local b=s.b
    b:GetScript("OnEnter")(b)
    P:PreviewBoardIntent(b,s.key)
    s.n,s.index,s.generation,s.action=pos,P.chosen,P.callGeneration,b.action
    s.signature,s.shift,s.stamp=signature(s),IsShiftKeyDown(),GetTime()
    selected=s
    s.timer=C_Timer.NewTimer(8,function() if selected==s then P:ClearFocusAction() end end)
end
local function applyFocus()
    local s=selected
    if not s then return end
    local b=s.b
    local now=options()[s.n]
    local valid=now and now.b==b and now.key==s.key and P.chosen==s.index and
        P.callGeneration==s.generation and b.action==s.action and s.signature==signature(s) and
        s.shift==IsShiftKeyDown() and GetTime()-s.stamp<8
    P:ClearFocusAction()
    if not valid then return end
    -- Same synchronous addon callbacks as the two halves of a mouse click.
    b:GetScript("OnMouseDown")(b,s.key)
    b:GetScript("OnMouseUp")(b,s.key)
    b:GetScript("OnClick")(b,s.key)
end
function Pingfist_FieldKey(id)
    if not P.db or not P.board then return end
    if InCombatLockdown() or (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()) or
        (P.messages and P.messages:IsVisible()) or (P.guide and P.guide:IsVisible()) or
        (P.config and P.config:IsVisible()) or (P.mixer and P.mixer:IsVisible()) then
        P:ClearFocusAction()
        if P.Phone and P.Phone.active then P.Phone:Blur() end
        return
    end
    local l=P.lobby
    if l and l:IsVisible() then
        if id=="REPORT" and l.tabs then
            local nextTab=({board="session",session="best",best="rep",rep="rank",rank="board"})[l.page]
            if nextTab and l.tabs[nextTab]:IsVisible() then l.page=nextTab P:DrawReport(true) end
        end
        return
    end
    if P.Phone and P.Phone.active then return P.Phone:Key(id) end
    if not P.db.locked or not P.board:IsVisible() then return end
    if id=="BACK" then
        P:ClearFocusAction()
        P:CancelCount()
        P:CancelConfirm()
        P.field:Hide()
        if P.readings then P.readings:Hide() end
    elseif id=="INDEX" then
        if P.field:IsVisible() then P.field:Hide() else P:ShowField() end
    elseif P.readings and P.readings:IsVisible() then return
    elseif id=="NEXT" or id=="PREV" then
        P:ClearFocusAction()
        P:CancelConfirm()
        P:Choose((P.chosen-1+(id=="NEXT" and 1 or -1))%#P.nodes[P:CurrentMap()]+1)
    elseif not P.field:IsVisible() then
        if id=="FOCUS" then focusNext()
        elseif id=="USE" then applyFocus() end
    end
end
