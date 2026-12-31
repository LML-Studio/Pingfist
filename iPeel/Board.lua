-- Each map owns its silhouettes. Only the visible map receives clicks.
local _, P=...
local C,art,label,button,at=P.ink,P.art,P.label,P.button,P.at
local L,fit=P.L,P.Fit
if P.RegisterTranslations then P.RegisterTranslations{
    ["Local"]={"Ici","Local","Здесь","Hier","当地","현지"},
    ["Selected"]={"Choix","Elegido","Выбор","Auswahl","已选","선택"},
    ["Last"]={"Dernier","Último","Прошлая","Zuletzt","上次","이전"},
    ["Default"]={"Défaut","Inicial","Начало","Vorgabe","默认","기본"},
    ["Follow local base"]={"Suivre la base locale","Seguir base local","Местная база","Basis folgen","跟随当前位置","현재 거점 따라가기"},
    ["Pin this base"]={"Fixer la base","Fijar esta base","Закрепить базу","Basis merken","固定该据点","거점 고정"},
    ["Calls for %s"]={"Appels pour %s","Avisos para %s","Сигналы: %s","Rufe für %s","呼叫目标 %s","%s 알림"},
    ["Local base unavailable. Last selection kept."]={"Base locale inconnue. Choix conservé.","Base local desconocida. Se mantiene la selección.","База неизвестна. Выбор сохранён.","Keine Basis erkannt. Auswahl bleibt.","未识别当地据点，保留选择。","거점 미확인. 선택 유지."},
    ["Team alerts"]={"Alertes alliées","Avisos aliados","Команда","Teamalarme","队友警报","아군 경보"},
    ["Send and receive team alerts"]={"Envoyer et recevoir les alertes alliées","Enviar y recibir avisos de equipo","Отправлять и получать сигналы","Teamrufe senden und empfangen","发送和接收队友警报","아군 알림 송수신"},
    ["HUD"]={"Interface","Panel","Панель","Anzeige","界面","화면"},
    ["Hide"]={"Masquer","Ocultar","Скрыть","Ausblenden","隐藏","숨기기"},
    ["Show"]={"Afficher","Mostrar","Показать","Anzeigen","显示","표시"},
    ["Fold"]={"Replier","Plegar","Свернуть","Einklappen","收起","접기"},
    ["Expand"]={"Déplier","Expandir","Раскрыть","Ausklappen","展开","펼치기"},
    ["Enable tactical panel"]={"Activer le panneau tactique","Activar panel táctico","Включить панель","Taktikanzeige aktivieren","启用战术面板","전술 패널 사용"},
    ["Nearby"]={"Proximité","Cerca","Рядом","Nähe","附近","주변"},
    ["Our FC"]={"Notre FC","Nuestro FC","Наш ФК","Unser FT","我方持旗","아군 기수"},
    ["EFC"]={"EFC","EFC","Их ФК","EFC","敌方持旗","적 기수"},
    ["Position"]={"Position","Posición","Позиция","Position","位置","위치"},
    ["Heading"]={"En route","En ruta","Направление","Unterwegs","移动方向","이동 방향"},
    ["Switch between position and destination."]={"Alterner entre position et destination.","Alterna entre ubicación y destino.","Переключить позицию и направление.","Zwischen Standort und Ziel wechseln.","切换当前位置与目的地。","현재 위치와 목적지 간 전환."},
    ["Left · EFC"]={"Gauche · Ennemi","Izq. · Rival","ЛКМ · Их ФК","Links · Gegner","左键 · 敌旗手","왼쪽 · 적 기수"},
    ["Right · Our FC"]={"Droit · Allié","Der. · Aliado","ПКМ · Наш ФК","Rechts · Unser","右键 · 我方旗手","오른쪽 · 아군 기수"},
    ["Top of Tunnel, above the passage."]={"Toit du tunnel, au-dessus du passage.","Parte superior del túnel, sobre el paso.","Над тоннелем, не внутри.","Über dem Tunnel, oberhalb des Durchgangs.","隧道顶部，位于通道上方。","터널 위쪽, 통로의 위."},
    ["Shift = 2"]={"Maj = 2","Mayús = 2","Shift = 2","Umschalt = 2","Shift = 2","Shift = 2"},
    ["1-15 enemies  /  Shift adds 2 allies"]={"1-15 ennemis  /  Maj demande 2 renforts","1-15 enemigos  /  Mayús pide 2 aliados","1-15 врагов  /  Shift просит двух союзников","1-15 Gegner  /  Umschalt ruft 2 Helfer","1-15 名敌人  /  按住 Shift 请求 2 人增援","적 1-15명  /  Shift로 아군 2명 지원 요청"},
    ["Left · Send   /   Right · Edit"]={"Gauche · Envoyer   /   Droit · Modifier","Izq. · Enviar   /   Der. · Editar","ЛКМ · Отправить   /   ПКМ · Изменить","Links · Senden   /   Rechts · Ändern","左键 · 发送   /   右键 · 编辑","왼쪽 · 전송   /   오른쪽 · 편집"},
    ["Call preview"]={"Aperçu de l’appel","Vista del aviso","Текст сообщения","Vorschau","喊话预览","알림 미리 보기"},
    ["%ds ago"]={"il y a %d s","hace %d s","%d с назад","vor %d s","%d秒前","%d초 전"},
} end
local function initial(s) return (s:gsub("^[a-z]",string.upper)) end
local function titleCase(name)
    if P.uiLocale=="enUS" then return (name:gsub("%f[%a][a-z]",string.upper)) end
    return initial(name)
end
P.PlaceTitle=titleCase
local compactRussian={WSG="ПЕСНЯ ВОЙНЫ",AV="АЛЬТЕРАК",DS="ЧЕРНОЕ КОПЬЕ",AB="АРАТИ"}
local function upper(s) return P.uiLocale=="enUS" and s:upper() or s end
local start={WSG=6,AB=5,DS=5,AV=17}
local buttons={
    inc={"INC",0},help={"HELP",1},clear={"CLEAR",2},attack={"ATTACK",3},
    defend={"DEFEND",4},mid={"TAKE MID",5},hold={"HOLD",6},cap={"CAP NOW",7},
    push={"OFFENSE",3},guard={"PROTECT",4},opening={"OPENING",11},
    direction={"Position",0},
}
local function background(key)
    if key=="hold" or key=="help" then return "Hot" end
    if key=="cap" or key=="clear" then return "Alive" end
    if key=="mid" or key=="defend" or key=="guard" then return "Sky" end
    return "Key"
end
local function actionTip(b)
    if b.action=="direction" then return L("Switch between position and destination.") end
    local ok,reason,phase=P:CallAvailability(b.action)
    if not ok then return reason end
    if b.action=="guard" then
        local state=P:FlagState("ffc",phase)
        if state=="base" or state=="ground" then return L(state=="base" and "Flag at base." or "Flag on ground.") end
    end
    if b.action=="inc" then return L("Incoming at %s  /  Choose count"):format(P:NodeName(b.index)) end
    local line,err=P:Describe(b.action,b.index,nil,nil,phase)
    if b.action=="opening" and P.teamKnown then return (line or err).."\n"..L("Left · Send   /   Right · Edit") end
    return line or err
end
local function clock(s) return ("%d:%02d"):format(math.floor(math.ceil(s)/60),math.ceil(s)%60) end
local function display(line,source)
    local h=P.board
    if h.hover then h.notice:Hide() end
    h.message:SetText(line)
    fit(h.source,source)
end
function P:Feedback(line,kind,raw)
    local h=self.board
    h.hover,h.hoverKey=nil,nil
    h.receipt={line=raw and line or L(line),source=kind or (self:IsPreview() and "PRACTICE  /  NO CHAT" or self:CurrentMap())}
    h.receipt.icon=raw and 5 or kind=="CHECK" and 6 or 4
    display(h.receipt.line,h.receipt.source)
    if h.noticeTimer then h.noticeTimer:Cancel() h.noticeTimer=nil end
    if h:IsShown() and (kind=="CHECK" or raw and not self.db.bubble) then
        h.notice:Show()
        h.noticeTimer=C_Timer.NewTimer(3,function() h.noticeTimer=nil h.notice:Hide() end)
    else h.notice:Hide() end
end
function P:PreviewBoardIntent(b,key)
    local h=self.board
    if not self.db.locked or not b or not b:IsVisible() or not b.preview then return end
    local text=b.preview(b,key)
    if not text then return end
    local changed=h.hover~=b or h.hoverKey~=key
    h.hover,h.hoverKey=b,key
    local caption=L("Call preview")
    if b.code=="WSG" and b.right and b.action~="opening" then
        local friendly=key=="RightButton" or not key and IsShiftKeyDown()
        caption=caption.."  /  "..L(friendly and "Right · Our FC" or "Left · EFC")
        if changed and GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(b) then self:Tip(b) end
    end
    display(text,caption)
end
function P:ClearBoardIntent(b)
    local h=self.board
    if not h.hover or (b and h.hover~=b) then return end
    h.hover,h.hoverKey=nil,nil
    if h.receipt then display(h.receipt.line,h.receipt.source) end
end
local function previewOnHover(b,fn)
    b.preview=fn
    b:HookScript("OnEnter",function(s) P:PreviewBoardIntent(s) end)
    b:HookScript("OnLeave",function(s) P:ClearBoardIntent(s) end)
end
local function guidance(keepHover)
    local hovered,key=P.board.hover,P.board.hoverKey
    P:Feedback(P:CurrentMap()=="WSG" and "Left: EFC   /   Right: our flag carrier" or "Select an objective or use its shortcuts.")
    if keepHover and hovered then P:PreviewBoardIntent(hovered,key) end
end
function P:RetirePrompt()
    local h=self.board
    if not h then return end
    if h.promptTimer then h.promptTimer:Cancel() h.promptTimer=nil end
    if h.receipt and h.receipt.confirm then guidance(true) end
end
local function resetBudget()
    local h=P.board
    local n,wait,nextCharge=P:Budget()
    P:ChargeFX(n)
    local seconds=math.ceil(wait*10)/10
    if h.receipt and h.receipt.budget then
        if n>0 then
            guidance(true)
        else
            h.receipt.line=L("Ready in %.1fs"):format(seconds)
            if not h.hover then display(h.receipt.line,h.receipt.source) end
        end
    end
    if P.recover then P.recover:Cancel() P.recover=nil end
    if n==2 or not h:IsShown() then return end
    P.recover=C_Timer.NewTimer(math.max(.01,n==0 and h.receipt and h.receipt.budget and math.min(.1,wait) or nextCharge),function()
        P.recover=nil
        if h:IsShown() then resetBudget() end
    end)
end
function P:FinishBoardCall(action,index,phone,text,where)
    if where~="PREVIEW" and where~="SAY" then
        if self.db.alerts and self.RelayCall then self:RelayCall(action,text,where,index) end
        if phone then phone:Team("You",text,true) end
    end
    if phone then phone:Sound("send") self:PhoneRally(action) end
end
function P:SendBoardCall(action,index,count,extra,owner,phone)
    if phone then
        if phone~=self.Phone then return false end
        local allowed,why=phone:CanCall(action,false,action=="inc" and (count and "count" or "instant"))
        if not allowed then return false,why end
    elseif self.Phone and self.Phone.active or not P.db.hudEnabled or not P.db.locked
        or P.db.collapsed or not P.board:IsVisible() then return end
    P:CancelCount()
    if not phone then P:InterruptKO(true) end
    local h=P.board
    local ok,text,where,notice=P:Call(action,index,count,extra,owner,phone)
    if ok then self:FinishBoardCall(action,index,phone,text,where) end
    if phone then
        return ok,text,where,notice
    end
    if not ok and owner then P:Refresh() end
    P:Feedback(text,ok and (where=="PREVIEW" and "PRACTICE  /  NO CHAT" or L("REQUEST").."  /  "..L(where)) or "CHECK",ok)
    if h.promptTimer then h.promptTimer:Cancel() h.promptTimer=nil end
    if notice=="confirm" then
        local prompt=P:PendingCall()
        h.receipt.confirm=prompt
        h.promptTimer=C_Timer.NewTimer(3,function()
            h.promptTimer=nil
            if P:PendingCall()==prompt then P:CancelConfirm() end
        end)
    elseif notice=="budget" then h.receipt.budget=true
    elseif (action=="efc" or action=="ffc" or action=="guard") then
        local carrier=action=="efc" and "efc" or "ffc"
        h.receipt.carrier,h.receipt.state=carrier,P:FlagState(carrier)
        if ok and action~="guard" then
            h.receipt.report=P:LastSighting(carrier)
            h.selectedReport=h.receipt.report
            P.chosen=index
            P:Refresh()
        end
    end
    if ok then self:SpeakCall(text,where,where=="PREVIEW") end
    P:CallCue(action,ok)
    resetBudget()
    return ok,text,where
end
function P:CancelCount()
    if self.picker then self.picker:Hide() end
end
local function validateCount()
    local b=P.picker
    if not b:IsShown() then return false end
    if not P.db.locked or not b:IsVisible() or b.map~=P:CurrentMap() or b.selected~=P.chosen or b.demo~=P:IsPreview()
        or b.horde~=P.horde or b.teamKnown~=P.teamKnown or b.owner~=P:Control(b.selected) or P:CallPhase()~=3 then
        P:CancelCount()
        return false
    end
    return true
end
local function extra()
    return IsShiftKeyDown() and 2 or P.picker.extra
end
local function countIntent(a)
    local b=P.picker
    return table.concat({a.amount or b.input:GetText(),extra() or 0,b.selected or 0},"/")
end
local function previewAmount()
    local b=P.picker
    if not b:IsVisible() then return end
    local v=b.hover or b.input:GetText()
    local support=IsShiftKeyDown() and 2 or b.suggest or b.extra
    local txt,reason=P:Describe("inc",b.selected,v,support)
    fit(b.out,txt or L(reason or "Choose incoming count"),true)
    for i,control in pairs(b.allies) do control:Paint(i==support and "Hot" or "Plate") end
end
-- Input may finish before a new subzone event arrives. Never retarget a held gesture.
local function tracks(code) return code=="AB" or code=="DS" end
function P:CheckLocalDrift()
    return self.board and self.board:IsShown() and self.mapCode=="DS" and not self.pinSite
        and not self:IsPreview() and self.localSite~=self:LocalBase()
end
local function changedTarget(code)
    if not tracks(code) or P.pinSite or P:IsPreview() or P.localSite==P:LocalBase() then return false end
    P:CancelCount()
    P:CancelConfirm()
    P:ClearFocusAction()
    P:Refresh()
    return true
end
local function commit(amount)
    local b=P.picker
    if not validateCount() or changedTarget(b.map) then return end
    local v=amount or b.input:GetText()
    local e,i,owner=extra(),b.selected,b.owner
    if not P:Describe("inc",i,v,e) then previewAmount() return end
    P:SendBoardCall("inc",i,v,e,owner)
end
local function fullLine(parent,text,x,y,w,h)
    local region=CreateFrame("Frame",nil,parent)
    at(region,x,y,w,h)
    region:EnableMouse(true)
    region.rawTip=true
    region:SetScript("OnEnter",function(s)
        if text.IsTruncated and text:IsTruncated() then s.tip=text:GetText() P:Tip(s) end
    end)
    region:SetScript("OnLeave",function(s) if GameTooltip and GameTooltip:IsOwned(s) then GameTooltip:Hide() end end)
    region:SetScript("OnHide",region:GetScript("OnLeave"))
end
local function picker(board)
    local b=CreateFrame("Frame","iPeelIncoming",board)
    P.picker=b
    b:Hide()
    b:SetFrameLevel(board:GetFrameLevel()+12)
    at(b,0,213,356,226)
    b:EnableMouse(true)
    art(b,"Call",-4,-2,364,231,"BACKGROUND")
    b.name=label(b,"",27,17,259,23,21,C.gold,"LEFT")
    button(b,298,15,30,28,"","Cancel",function() P:CancelCount() end):Glyph("Keys",4,20)
    b.bands={}
    for i=1,4 do
        local a=button(b,21+(i-1)*79,46,78,40,"",nil,function(s) commit(s.amount) end,"Key",21)
        b.bands[i]=a
        a.intent=countIntent
        a.silent,a.tactical=true,true
        a:HookScript("OnEnter",function(s) b.hover=s.amount previewAmount() end)
        a:HookScript("OnLeave",function() b.hover=nil previewAmount() end)
    end
    label(b,"SEND",21,88,61,18,15,C.ice)
    label(b,"Shift = 2",21,105,61,17,13,C.ice)
    b.allies={}
    for i,v in ipairs(P.supportChoices) do
        b.allies[v]=button(b,84+(i-1)*41,90,40,34,v==0 and "-" or tostring(v),"Reinforcements",function()
            if validateCount() then b.extra=v previewAmount() end
        end)
        b.allies[v].tactical=true
        b.allies[v]:HookScript("OnEnter",function() b.suggest=v previewAmount() end)
        b.allies[v]:HookScript("OnLeave",function() b.suggest=nil previewAmount() end)
    end
    label(b,"EXACT",26,129,55,19,15,C.paper)
    b.limit=label(b,"",26,147,55,17,14,C.gold)
    local t=CreateFrame("EditBox",nil,b,"InputBoxTemplate")
    b.input=t
    t:SetAutoFocus(false)
    -- A third digit must produce an error, never silently turn 100 into 10.
    t:SetMaxLetters(3)
    t:SetNumeric(true)
    at(t,93,135,38,28)
    t:SetScript("OnTextChanged",function() b.hover=nil previewAmount() end)
    t:SetScript("OnEscapePressed",function() P:CancelCount() end)
    -- Enter never sends a call while editing the number.
    t:SetScript("OnEnterPressed",function(s) s:ClearFocus() end)
    local exact=button(b,140,131,188,36,"CALL EXACT",nil,function() commit() end,"Hot",17)
    b.exact=exact
    exact.intent=countIntent
    exact.silent,exact.tactical=true,true
    b.out=label(b,"",20,170,316,39,15,C.gold)
    b.out:SetWordWrap(true)
    fullLine(b,b.out,20,170,316,39)
    b:SetScript("OnShow",function(s) s:RegisterEvent("MODIFIER_STATE_CHANGED") end)
    b:SetScript("OnEvent",previewAmount)
    b:SetScript("OnHide",function(s)
        P:CancelConfirm()
        s:UnregisterEvent("MODIFIER_STATE_CHANGED")
        s.map,s.selected,s.demo,s.owner=nil,nil,nil,nil
        s.horde,s.teamKnown=nil,nil
        s.extra,s.hover,s.suggest=nil,nil,nil
        t:ClearFocus()
        t:SetText("")
        s.out:SetText("")
    end)
    table.insert(UISpecialFrames,"iPeelIncoming")
end
local function perform(b,mouse)
    if not P.db.locked or not b:IsVisible() or b.code~=P:CurrentMap() then return end
    if b.action=="opening" then
        if mouse=="RightButton" then
            if P.teamKnown and P:CallAvailability("opening") then
                P:OpenMessages(b.code..(P.horde and "H" or "A"))
            else P:Feedback(P.teamKnown and "Opening has ended." or "Team unknown.","CHECK") end
        else P:SendBoardCall("opening",b.index) end
        return
    end
    if not b.quick and changedTarget(b.code) then return end
    local i,key,control=b.index,b.action,b.control
    if key=="direction" then
        if b.code~="WSG" or P:CallPhase()~=3 then return end
        P:CancelConfirm()
        P.heading=not P.heading
        P:Refresh()
        guidance()
        return
    end
    if (b.quick and tracks(b.code)) or i~=P.chosen then P:Choose(i) else P:CancelCount() end
    if key~="inc" then P:SendBoardCall(key,i) return end
    local ok,owner=P:CheckIncoming(i,control)
    if not ok then P:Refresh() P:Feedback(owner,"CHECK") return end
    P:CancelConfirm()
    P:ClearBoardIntent()
    P:InterruptKO(true)
    if P.readings then P.readings:Hide() end
    local q=P.picker
    q.map,q.selected,q.extra,q.demo=b.code,i,0,P:IsPreview()
    q.owner,q.horde,q.teamKnown=owner,P.horde,P.teamKnown
    local bands,limit=P:CountRules()
    for j,a in ipairs(q.bands) do a.amount=bands[j] fit(a.title,a.amount) end
    fit(q.limit,"1-"..limit)
    q.exact.tip=limit==15 and "1-15 enemies  /  Shift adds 2 allies" or "1-40 enemies  /  Shift adds 2 allies"
    fit(q.name,upper(P:NodeName(i)).."   /   "..L("INC"))
    q.input:SetText("")
    q:Show()
    previewAmount()
end
local function row(parent,count)
    local r={}
    for j=1,count do
        local b=button(parent,0,0,22,22,"",actionTip,perform)
        b.silent,b.tactical=true,true
        b.rawTip=true
        b.intent=function(s) return actionTip(s).."/"..(s.control or "") end
        previewOnHover(b,actionTip)
        b:Glyph("Moves",0,21)
        r[j]=b
    end
    return r
end
local function fill(r,list,index,cx,y,small)
    local n=#list
    for j,b in ipairs(r) do
        local key=list[j]
        b:SetShown(key~=nil)
        if key then
            b.quick,b.right=small,key=="opening"
            local w=small and 26 or math.floor(348/n)
            local h=small and 26 or 42
            local a=buttons[key]
            local control=key=="inc" and P:Control(index) or nil
            if b.control~=control or b.index~=index or b.action~=key then
                if b.press then b.press.cancelled=true end
                if P.board.hover==b and P.ClearFocusAction then P:ClearFocusAction() end
            end
            b.index,b.action,b.code,b.control=index,key,P:CurrentMap(),control
            at(b,math.floor(cx-n*w*.5+(j-1)*w),y,w-1,h)
            at(b.skin,0,0,w-1,h)
            b:Paint(key=="direction" and P.heading and "Sky" or background(key))
            local inline=n<=3 and not small
            local sz=small and 19 or inline and 27 or 20
            b:Glyph("Moves",a[2],sz,inline and (w*.5-40) or nil)
            b.glyph:SetShown(key~="direction")
            b.glyph:ClearAllPoints()
            b.glyph:SetPoint("CENTER",b,"CENTER",inline and -28 or 0,n>=4 and not small and 7 or 0)
            if inline then at(b.title,w*.5-14,2,w*.5+3,h-5)
            else at(b.title,3,19,w-7,20) end
            if key=="opening" then
                local plan=P:Describe("opening")
                b.glyph:ClearAllPoints()
                b.glyph:SetPoint("CENTER",b,"CENTER",-146,0)
                at(b.title,42,2,w-57,h-5)
                fit(b.title,plan or L("OPENING"),true)
                if b.title.GetUnboundedStringWidth and b.title:GetUnboundedStringWidth()>b.title:GetWidth() then
                    fit(b.title,"OPENING")
                end
            elseif key=="direction" then
                at(b.title,3,2,w-7,h-5)
                fit(b.title,P.heading and "Heading" or "Position")
            else fit(b.title,not small and a[1] or "") end
            if GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(b) then P:Tip(b) end
        end
    end
end
local spotTypes={Roof=8,Tunnel=9,Ramp=10,Flag=11,["2F"]=12,ToT=13}
local function carrierPreview(b,key)
    local action=(key=="RightButton" or not key and IsShiftKeyDown()) and "ffc" or "efc"
    local ok,why,phase=P:CallAvailability(action)
    if not ok then return why end
    local state=P:FlagState(action,phase)
    if state=="base" or state=="ground" then return L(state=="base" and "Flag at base." or "Flag on ground.") end
    local text,err=P:Describe(action,b.index,nil,nil,phase)
    if not text then return err end
    return state=="unknown" and ("?  "..text) or text
end
local function takeMid(b)
    return b.code=="DS" and b.index==5 and P:CallPhase()==3 and not P:DarkspearCarrying()
end
local function pointTip(b,key)
    if takeMid(b) then return actionTip(b) end
    if b.code=="WSG" then
        local name=titleCase(P:NodeName(b.index))
        local note=P.nodes.WSG[b.index].short=="ToT" and ("\n"..L("Top of Tunnel, above the passage.")) or ""
        local left=key=="LeftButton" and "> " or ""
        local right=key=="RightButton" and "> " or ""
        return name..note.."\n"..left..L("Left · EFC").."  /  "..carrierPreview(b,"LeftButton")
            .."\n"..right..L("Right · Our FC").."  /  "..carrierPreview(b,"RightButton")
    end
    local owner=P:Control(b.index)
    return initial(P:NodeName(b.index)).."  /  "..L(initial(owner)).."  /  "..L("Select")
end
local function onPoint(b,key)
    if not P.db.locked or not b:IsVisible() or b.code~=P:CurrentMap() then return end
    if takeMid(b) then
        P:Choose(b.index)
        P:SendBoardCall("mid",b.index)
    elseif b.code=="WSG" then P:SendBoardCall(key=="RightButton" and "ffc" or "efc",b.index)
    else P:Choose(b.index) P:Audio("Focus") end
end
local function carrierLine(pane,x,caption,color)
    return {
        x=x,plate=art(pane,"Plate",x,0,169,32),
        guide=label(pane,caption,x+7,0,50,16,13,color,"LEFT"),
        state=label(pane,"",x+60,0,100,16,13,C.gold,"RIGHT"),
        place=label(pane,"",x+7,15,76,15,12,C.paper,"LEFT"),
        age=label(pane,"",x+83,15,78,15,11,C.dim,"RIGHT"),
    }
end
local function refreshCarriers(h,pane,phase)
    local latest,selected
    for key,line in pairs(pane.carriers) do
        local state=P:FlagState(key,phase)
        local prefix=(state=="ground" or state=="base") and "x  " or state=="unknown" and "?  " or ""
        fit(line.state,prefix..L(initial(state)))
        local sighting,age=P:LastSighting(key,phase)
        local two=sighting~=nil
        if line.two~=two then
            line.two=two
            at(line.plate,line.x,0,169,two and 32 or 21)
            at(line.guide,line.x+7,0,50,two and 16 or 21)
            at(line.state,line.x+60,0,100,two and 16 or 21)
        end
        if sighting then
            if not latest or sighting.at>latest.at then latest=sighting end
            if sighting==h.selectedReport then selected=true end
            fit(line.place,titleCase(P:NodeName(sighting.index)))
            fit(line.age,L(sighting.heading and "Heading" or "Position").."  /  "..L("%ds ago"):format(age))
        else
            fit(line.place,"")
            fit(line.age,"")
        end
        local receipt=h.receipt
        if receipt and receipt.carrier==key and (receipt.state~=state or receipt.report and receipt.report~=sighting) then
            guidance(true)
        end
    end
    if h.selectedReport and not selected then
        h.selectedReport=latest
        P.chosen=latest and latest.index or start.WSG
    end
    return latest~=nil
end
local function addMap(code)
    local h=P.board
    local pane=CreateFrame("Frame",nil,h)
    pane:Hide()
    local valley=code=="AV"
    local w,height=valley and 226 or 340,340
    at(pane,(356-w)/2,161,w,height)
    art(pane,code,0,0,w,height,"BACKGROUND")
    pane.points={}
    if code=="WSG" then
        pane.direction=h.row[3]
        pane.carriers={efc=carrierLine(pane,0,"EFC",C.rose),ffc=carrierLine(pane,171,"Our FC",C.ice)}
        for _,xy in ipairs({{.24,.38},{.76,.62}}) do
            P.tile(art(pane,nil,w*xy[1]-10,height*xy[2]-10,20,20),"Moves",9)
        end
    end
    for i,node in ipairs(P.nodes[code]) do
        local x,y=math.floor(w*node.x),math.floor(height*node.y)
        local ws=code=="WSG"
        local bw=ws and ((node.short=="Berserk" or node.short=="Tunnel") and 40 or 37) or valley and 25 or 84
        local bh=ws and 36 or valley and 25 or 53
        local b=button(pane,x-bw/2,y-bh/2,bw,bh,"",pointTip,onPoint,"Plate",ws and 12 or 14)
        b.code,b.index,b.right,b.silent,b.tactical=code,i,ws,true,ws
        if code=="DS" and i==5 then
            b.action,b.tactical,b.rawTip="mid",true,true
            b.intent=pointTip
            previewOnHover(b,pointTip)
        end
        if ws then
            -- Only the tooltip gets a focus marker. Moving it must never
            -- change the tactical signature captured on mouse-down.
            b.intent=pointTip
            b.tip=function(s) return pointTip(s,h.hover==s and h.hoverKey) end
            b.rawTip=true
            previewOnHover(b,carrierPreview)
            b:HookScript("OnMouseDown",function(s,key) P:PreviewBoardIntent(s,key) end)
            b:HookScript("OnMouseUp",function(s)
                if h.hover==s and h.hoverKey then P:PreviewBoardIntent(s) end
            end)
            local sym=spotTypes[node.short]
            if sym then b:Glyph("Keys",sym,19)
            elseif node.short=="GY" then b:Glyph("Sites",14,19)
            else b:Glyph("Moves",i==6 and 3 or 8,19) end
            at(b.glyph,(bw-19)/2,2,19,19)
            at(b.title,0,18,bw,16)
            fit(b.title,node.short)
        elseif valley then
            b:Glyph("Sites",node.icon,22)
            local left=(i==17 and 24 or i==21 and -60 or -20)
            local top=(i==17 or i==21) and 4 or 22
            b.back=art(b,"Plate",left-2,top-1,69,18,"ARTWORK")
            b.name=label(b,node.short,left,top,65,15,12,C.gold)
            b.name:SetShadowColor(0,0,0,1)
            b.name:SetShadowOffset(1,-1)
            if i>17 then
                -- Keep the four commanders recognizable even with a font that lacks symbols.
                local crown=art(b,nil,5,-8,16,10,"OVERLAY")
                crown:SetColorTexture(P.rgb(C.dark))
                for _,r in ipairs({{7,-3,12,3},{7,-6,2,3},{12,-7,2,4},{17,-6,2,3}}) do
                    art(b,nil,r[1],r[2],r[3],r[4],"OVERLAY"):SetColorTexture(P.rgb(C.gold))
                end
            end
            -- Separate time readouts from adjacent targets on the crowded north bridge.
            local leftClock=i==1 or i==5 or i==8 or i==9 or i==13 or i==16 or i==17
            local clockX=i==17 and -52 or leftClock and -42 or 25
            local clockY=i==5 and -3 or i==10 and -1 or 4
            b.clockBack=art(b,"Plate",clockX-2,clockY,38,16,"ARTWORK")
            b.avClock=label(b,"",clockX,clockY,34,16,13,C.gold)
            b.avClock:SetShadowColor(0,0,0,1)
            b.avClock:SetShadowOffset(1,-1)
        else
            b:Glyph("Sites",node.icon,39)
            at(b.glyph,23,0,39,39)
            at(b.skin,0,31,84,21)
            at(b.title,0,31,84,20)
            fit(b.title,(code=="DS" and i==1 and "SHIPWRECK" or code=="DS" and i==2 and "TOWER" or node.name):upper())
            b.quick=row(pane,4)
            b.stopwatch=label(b,"",61,2,33,17,14,C.gold)
            b.stopwatch:SetShadowColor(0,0,0,1)
            b.stopwatch:SetShadowOffset(1,-1)
        end
        pane.points[i]=b
    end
    h.maps[code]=pane
    return pane
end
-- The game reports a subzone, not distance to a flag. Only exact, unambiguous
-- local names are actionable. Artwork coordinates are deliberately never used.
local localSites={}
local function register(index,name)
    if name and name~="" then localSites[name]=index end
end
for i,node in ipairs(P.nodes.AB) do
    register(i,node.name)
    for _,name in ipairs(P.translations[node.name] or {}) do register(i,name) end
end
for i,values in ipairs({
    {"The Stables","Les écuries","Écurie","Establo","Los Establos","Ställe","Der Stall","Стойла"},
    {"The Lumber Mill","La scierie","El aserradero","Das Sägewerk"},
    {"The Blacksmith","Forge","La forge","La herrería","Die Schmiede","Schmiede"},
    {"Gold Mine","The Gold Mine","Mine d'or","Mine d’or","La mine d'or","Mina de oro","Goldmine","Золотой рудник","金矿","금광"},
    {"The Farm","La ferme","La granja","Der Bauernhof","Bauernhof"}
}) do for _,name in ipairs(values) do register(i,name) end end
local function safeName(fn)
    if type(fn)~="function" then return end
    local ok,name=pcall(fn)
    if not ok or issecretvalue and issecretvalue(name) or canaccessvalue and not canaccessvalue(name) then return end
    if type(name)=="string" then return localSites[name] end
end
function P:LocalBase()
    if self:IsPreview() then return end
    if self.mapCode=="DS" then return self:DarkspearBase() end
    if self.mapCode~="AB" then return end
    local a,b=safeName(GetSubZoneText),safeName(GetMinimapZoneText)
    if a and b and a~=b then return end
    return a or b
end
local function resolveTarget(self,code)
    if not tracks(code) then return end
    local site=self:LocalBase()
    local changed=site~=self.localSite
    self.localSite=site
    if self.pinSite then return end
    if changed or (site and self.chosen~=site) then
        self:CancelCount()
        self:CancelConfirm()
        self:ClearFocusAction()
    end
    if site then self.chosen,self.lastSite=site,site end
end
function P:Choose(i)
    if not self.nodes[self:CurrentMap()][i] then return end
    self:CancelCount()
    self:CancelConfirm()
    self.board.selectedReport=nil
    self.chosen=i
    if tracks(self:CurrentMap()) then self.pinSite,self.lastSite=i,i end
    self:Refresh()
    self:Feedback(L("%s selected"):format(self:NodeName(i)))
end
local warsongActions={"push","guard","direction"}
local openingActions={"opening"}
local noActions={}
function P:Refresh()
    local h=self.board
    if not h or not h:IsShown() then return end
    local code,phase=self:CurrentMap(),self:CallPhase()
    local active=phase==3
    local preparing=phase==1 or phase==2
    local practice=self:IsPreview()
    if h.horde~=self.horde or h.teamKnown~=self.teamKnown or h.phase~=phase or h.practice~=practice or code~=self.drawn then
        self:CancelConfirm()
        self:CancelCount()
        self:ClearSightings()
        self:ClearSpeech()
        if self.ClearAlert then self:ClearAlert() end
        h.horde,h.teamKnown,h.phase,h.practice=self.horde,self.teamKnown,phase,practice
        guidance()
    end
    if code~=self.drawn then
        self:CancelCount()
        self.pinSite,self.lastSite,self.localSite=nil,nil,nil
        self.chosen=start[code]
        self.drawn=code
    end
    resolveTarget(self,code)
    local pane=h.maps[code] or addMap(code)
    validateCount()
    local counting=code=="WSG" and refreshCarriers(h,pane,phase)
    for key,f in pairs(h.maps) do f:SetShown(code==key) end
    self:UpdateHeat()
    self.tile(h.portrait,code..(self.horde and "H" or "A"))
    fit(h.map,self.mapNames[code]:upper())
    if h.map.GetUnboundedStringWidth and h.map:GetUnboundedStringWidth()>h.map:GetWidth() then
        fit(h.map,self.locale=="ruRU" and compactRussian[code] or code,true)
    end
    local site=self.nodes[code][self.chosen]
    local title=self:NodeName(self.chosen)
    if P.uiLocale=="enUS" and #title>15 then title=site.short end
    if code=="WSG" and site.name=="Berserker Hut" then title=site.north==self.horde and "Our Berserker" or "Their Berserker" end
    local ab=tracks(code)
    local localTarget=ab and not self.pinSite and self.localSite==self.chosen
    local origin=localTarget and "Local" or (self.pinSite or practice) and "Selected" or self.lastSite and "Last" or "Default"
    h.origin:SetShown(ab)
    if ab then
        fit(h.origin,origin)
        h.origin:SetTextColor(P.rgb(localTarget and C.mint or C.ice))
    end
    at(h.place,35,88,ab and 90 or 148,24)
    self.tile(h.voice,"Edge",localTarget and 15 or 14)
    h.target.index=self.chosen
    h.target:SetShown(self.db.locked)
    if GameTooltip and GameTooltip:IsOwned(h.target) then self:Tip(h.target) end
    fit(h.place,code=="WSG" and titleCase(L(title)) or upper(L(title)))
    if h.place.GetUnboundedStringWidth and h.place:GetUnboundedStringWidth()>h.place:GetWidth() then fit(h.place,site.short) end
    for i,b in ipairs(pane.points) do
        local n=self.nodes[code][i]
        local selected=i==self.chosen
        if GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(b) then self:Tip(b) end
        if code=="WSG" then
            b:Paint(selected and "Key" or n.north==nil and "Plate" or n.north==self.horde and "Sky" or "Hot")
        else
            local state,t=self:Control(i)
            -- Faction colors persist on the selected node. The gold pointer marks focus.
            local owner=self:ObjectiveOwner(i)
            local faction=owner=="Horde" and "Hot" or owner=="Alliance" and "Sky"
            b:Paint(faction or (state=="fight" and "Key" or "Plate"),owner)
            b.owner=owner
            if t then counting=true end
            if b.name then
                local named=i==4 or i==13 or i==17 or i==20 or i==21
                b.name:SetShown(named)
                b.back:SetShown(named)
                b.clockBack:SetShown(t~=nil)
                b.avClock:SetText(t and clock(t) or "")
            end
            if b.quick then
                b.stopwatch:SetText(t and clock(t) or "")
                fill(b.quick,active and self:Actions(i) or noActions,i,math.floor(340*n.x),math.floor(340*n.y)+27,true)
            end
        end
    end
    local actions=preparing and openingActions or not active and noActions or code=="WSG" and warsongActions or self:Actions(self.chosen)
    fill(h.row,actions,self.chosen,178,115,false)
    for _,control in pairs(h.support) do control:SetShown(active) end
    if h.hover then
        if h.hover:IsVisible() then self:PreviewBoardIntent(h.hover,h.hoverKey) else self:ClearBoardIntent() end
    end
    self:RefreshReadings()
    resetBudget()
    if counting and not h.counting then
        h.counting=C_Timer.NewTimer(1,function() h.counting=nil P:Refresh() end)
    end
    h.fold:SetShown(self.db.locked)
    h.lock:SetShown(not self.db.locked)
    h.heat:SetShown(self.db.locked)
    h.grip:EnableMouse(not self.db.locked)
    h.grip:EnableMouseWheel(not self.db.locked)
    if self.RefreshBoardExtras then self:RefreshBoardExtras(h,code,pane) end
end

function P:InitBoard()
    local h=self:Panel("board",356,502,"iPeelBoard")
    self.board=h
    h.maps={}
    -- A single cap with a full-width title, live meter and match multiplier.
    art(h,"Portrait",0,2,356,86,"BACKGROUND")
    h.portrait=art(h,"ABA",5,-4,76,76)
    self:InitReactions(h)
    h.map=label(h,"",83,11,169,21,18,C.gold,"LEFT")
    h.grip=CreateFrame("Frame",nil,h)
    at(h.grip,3,1,299,79)
    self:Grip(h,h.grip)
    h.lock=button(h,309,6,42,42,"","Lock layout",function() P:SetLocked(true) end,"Plate"):Glyph("Edge",1,31)
    h.lock:SetFrameLevel(h:GetFrameLevel()+6)
    h.fold=button(h,-26,210,28,74,"","Collapse to screen edge",function() P:Collapse(true) end,false)
    h.fold.skin:Show()
    h.near=label(h,"",83,32,187,19,15,C.ice,"LEFT")
    h.details=CreateFrame("Button",nil,h)
    at(h.details,79,32,255,47)
    h.details:SetScript("OnEnter",function(f) P:Tip(f) end)
    h.details:SetScript("OnLeave",function(f) if GameTooltip:IsOwned(f) then GameTooltip:Hide() end end)
    h.segments={}
    P.tile(art(h,nil,76,50,261,28,"BORDER"),"Edge",8)
    for i=1,8 do
        local x=84+(i-1)*29+(i>4 and 5 or 0)
        h.segments[i]=art(h,nil,x,56,26,15)
        P.tile(art(h,nil,x,56,26,15,"OVERLAY"),"Edge",9)
    end
    h.support={}
    for j,k in ipairs({"heal","dispel"}) do
        local a=button(h,7+(j-1)*34,55,35,32,"",function(s) return "/say  •  "..actionTip(s) end,
            function() P:SendBoardCall(k) end,j==1 and "Alive" or "Sky"):Glyph("Keys",4+j,23)
        a.silent,a.tactical=true,true
        a.action,a.intent,a.rawTip=k,actionTip,true
        previewOnHover(a,actionTip)
        h.support[k]=a
    end
    -- Name the objective on the same rail as the actions. Clicking the
    -- objective on Arathi or Darkspear alternates manual selection and local tracking.
    art(h,"Plate",4,86,348,29,"BACKGROUND")
    h.target=button(h,8,86,180,29,"",function()
        local line=L("Calls for %s"):format(P:NodeName(P.chosen))
        if tracks(P:CurrentMap()) and not P:IsPreview() then
            return line.."\n"..L(P.pinSite and "Follow local base" or "Pin this base")
        end
        return line
    end,function()
        if not tracks(P:CurrentMap()) or P:IsPreview() or changedTarget(P:CurrentMap()) then return end
        if not P.pinSite then P:Choose(P.chosen) return end
        P:CancelConfirm()
        P:CancelCount()
        P.pinSite=nil
        P:Refresh()
        if not P.localSite then P:Feedback("Local base unavailable. Last selection kept.","CHECK") end
    end,false)
    h.target.rawTip,h.target.tactical=true,true
    h.voice=art(h,nil,13,91,18,18)
    P.tile(h.voice,"Edge",14)
    h.place=label(h,"",35,88,148,24,16,C.gold,"LEFT")
    h.origin=label(h,"",127,88,56,24,13,C.mint,"CENTER")
    h.score=label(h,"",194,88,143,24,13)
    h.row=row(h,5)
    -- No permanent footer. Refusals and confirmation prompts occupy a
    -- short-lived notice. Keep it off the objective, score and support buttons.
    local notice=CreateFrame("Frame",nil,h)
    h.notice=notice
    notice:Hide()
    at(notice,77,17,273,66)
    notice:EnableMouse(true)
    notice:SetScript("OnMouseDown",function(s) s:Hide() end)
    notice:SetFrameLevel(h:GetFrameLevel()+9)
    art(notice,"Call",0,0,273,66,"BACKGROUND")
    h.source=label(notice,"",15,5,244,15,13,C.gold,"LEFT")
    h.message=label(notice,"",15,19,244,42,14,C.paper,"LEFT")
    h.message:SetWordWrap(true)
    h:SetScript("OnShow",function(s)
        s:RegisterEvent("MODIFIER_STATE_CHANGED")
        s:RegisterEvent("ZONE_CHANGED")
        s:RegisterEvent("ZONE_CHANGED_INDOORS")
        s:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    end)
    h:SetScript("OnEvent",function(s,event)
        if event~="MODIFIER_STATE_CHANGED" then
            if tracks(P:CurrentMap()) then P:Refresh() end
        elseif s.hover and s.hover.code=="WSG" then P:PreviewBoardIntent(s.hover,s.hoverKey) end
    end)
    picker(h)
    h:SetScript("OnHide",function()
        h:UnregisterEvent("MODIFIER_STATE_CHANGED")
        h:UnregisterEvent("ZONE_CHANGED")
        h:UnregisterEvent("ZONE_CHANGED_INDOORS")
        h:UnregisterEvent("ZONE_CHANGED_NEW_AREA")
        h.notice:Hide()
        if h.noticeTimer then h.noticeTimer:Cancel() h.noticeTimer=nil end
        if P.ClearAlert then P:ClearAlert() end
        P:ClearBoardIntent()
        P:CancelConfirm()
        P:CancelCount()
        if P.HideBoardExtras then P:HideBoardExtras(h) end
        P:ClearSpeech()
        if h.counting then h.counting:Cancel() h.counting=nil end
        if P.recover then P.recover:Cancel() P.recover=nil end
    end)
    local d=button(UIParent,0,0,44,92,"","Click to expand. Drag up or down.",function(s)
        if not s.dragged then P:Collapse(false) end
    end,false,15)
    d:Hide()
    d.skin:Show()
    d:SetFrameStrata("HIGH")
    d:Glyph("Logo",nil,31)
    d:RegisterForDrag("LeftButton")
    d:HookScript("OnMouseDown",function(s) s.dragged=nil end)
    local function stop(s)
        s:SetScript("OnUpdate",nil)
        s:SetAlpha(1)
    end
    d:SetScript("OnDragStart",function(s)
        if not s:IsVisible() then return end
        local _,startY=GetCursorPosition()
        local scale=UIParent:GetEffectiveScale()
        if scale<=0 then return end
        local H=UIParent:GetHeight()
        local y=s.offset
        s.dragged=true
        s:SetScript("OnUpdate",function()
            if (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) or scale~=UIParent:GetEffectiveScale() or H~=UIParent:GetHeight() then stop(s) return end
            local _,cy=GetCursorPosition()
            P:Dock(y+(cy-startY)/scale)
        end)
    end)
    d:SetScript("OnDragStop",stop)
    d:HookScript("OnHide",stop)
    self.dock=d
    self:Dock()
    self:InitReadings(h)
    if self.InitBoardExtras then self:InitBoardExtras(h) end
end
function P:Dock(y)
    local d,b=self.dock,self.board
    local left=self.db.board.x<0
    local side=left and "LEFT" or "RIGHT"
    local H=UIParent:GetHeight()
    if not d or H<=0 then return end
    if d.side~=side then
        d.side=side
        at(b.fold,left and 354 or -26,210,28,74)
        -- Both states face into the screen. Only the dock side controls travel.
        self.tile(b.fold.skin,"Edge",left and 5 or 4)
        self.tile(d.skin,"Edge",left and 6 or 7)
        at(d.glyph,left and 4 or 9,6,31,31)
        at(d.title,left and 0 or 6,37,38,22)
    end
    local limit=math.max(0,(H-d:GetHeight())/2-2)
    d.offset=self.clamp(y or (self.db.dockY or self.db.board.y)*H,-limit,limit,0)
    if y then self.db.dockY=d.offset/H end
    d:ClearAllPoints()
    d:SetPoint(side,UIParent,side,0,d.offset)
    d.title:SetText(self:CurrentMap())
end
function P:Collapse(on)
    if not self.db.hudEnabled or not self.db.locked then return end
    self:CancelConfirm()
    self.db.collapsed=not not on
    self:CancelCount()
    self:Dock()
    self.board:SetShown(not on)
    self.dock:SetShown(on)
    if not on then
        self:Place(self.board)
        self:Refresh()
        self:Feedback("Panel restored.")
    end
    self:RefreshKO()
    if self.config and self.config:IsShown() then self:RefreshConfig() end
end
function P:Open(resume)
    if not self.db.hudEnabled then
        if not resume then self:Config() end
        return
    end
    if self.guide then self.guide:Hide() end
    self:CancelConfirm()
    self:CancelCount()
    self:Place(self.board)
    self.board:SetFrameStrata(SettingsPanel and SettingsPanel:IsShown() and "DIALOG" or "HIGH")
    if not resume then self.db.collapsed=false end
    self:Dock()
    self.dock:SetShown(self.db.collapsed)
    self.board:SetShown(not self.db.collapsed)
    self:Refresh()
    if self.config and self.config:IsShown() then self:RefreshConfig() end
    if self.board:IsShown() and self.board.source:GetText()==L("CHECK") then self:Feedback("Select a location.") end
end
function P:Close()
    if not self.db.locked then self:SetLocked(true) end
    self:ClearEffects()
    self:CancelCount()
    self.board:Hide()
    self.dock:Hide()
    if self.demo or not self.mapCode then self.drawn=nil end
    self.demo=nil
    self.practiceKills=0
    if self.config and self.config:IsShown() then self:RefreshConfig() end
end
function P:Toggle()
    if self.dock:IsShown() then self:Collapse(false)
    elseif self.board:IsShown() then self:Close()
    else self:Open() end
end
function P:SetLocked(locked)
    if not self.db.hudEnabled and not locked then self:Config() return end
    if not locked and self.ClearAlert then self:ClearAlert() end
    self.db.locked=not not locked
    self:CancelCount()
    self:Open()
    self:EditKO()
    if locked then self:Feedback("Layout saved.",not self.demo and "LAYOUT")
    else self:Feedback("Drag the header and K.O. separately.","LAYOUT") end
    if self.config then self:RefreshConfig() end
    if self.lobby and self.lobby:IsShown() then self.lobby:Raise() end
end
function P:Preview(code)
    if not self.db.hudEnabled then self:Config() self:Print(L("Enable tactical panel")) return end
    if not self.nodes[code] then return end
    self:CancelConfirm()
    self:ClearEffects()
    self.practiceKills=0
    self.demo=code
    self.drawn=nil
    if self.db.locked then self:Open() else self:SetLocked(true) end
end
function P:Reset()
    self.db.opacity=1
    self.db.dockY=nil
    self:SetReportLocked(true)
    for _,key in ipairs({"board","lobby","settings","ko","mixer"}) do
        local d=self.db[key]
        if d then d.x,d.y,d.s=key=="board" and .345 or key=="settings" and -.24 or 0,0,1 end
    end
    self:SetLocked(true)
    self:Reflow()
end
function P:Reflow()
    for _,f in ipairs({self.board,self.ko,self.config,self.lobby}) do self:Place(f) end
    if self.mixer then self:Place(self.mixer) end
    self:Dock()
    if self.guide then self:FitGuide() end
    self:RefreshKO()
end
