-- Two read-only views anchored inside the map. Neither controls targeting,
-- sends chat, changes nameplate settings nor uses the reputation forecast.
local _,P=...
local C,L,fit,art,label,button=P.ink,P.L,P.Fit,P.art,P.label,P.button
P.RegisterTranslations{
    ["PHASE UNKNOWN"]={"PHASE INCONNUE","FASE DESCONOCIDA","ФАЗА НЕИЗВЕСТНА","PHASE UNBEKANNT","阶段未知","단계 불명"},
    ["ENDING"]={"FIN EN COURS","FINALIZANDO","ЗАВЕРШЕНИЕ","ENDET","即将结束","종료 중"},
    ["Nearby pressure"]={"Pression à proximité","Presión cercana","Давление рядом","Druck in der Nähe","附近压力","주변 압박"},
    ["Low"]={"Faible","Baja","Слабо","Gering","低","낮음"},
    ["No contact"]={"Aucun contact","Sin contacto","Нет контакта","Kein Kontakt","未发现敌人","감지된 적 없음"},
    ["Even"]={"Équilibre","Igualada","Поровну","Gleich","均衡","균형"},
    ["High"]={"Forte","Alta","Сильно","Hoch","高","높음"},
    ["Critical"]={"Critique","Crítica","Критично","Kritisch","危急","위급"},
    ["Partial"]={"Partiel","Parcial","Частично","Teilweise","部分","일부"},
    ["Your position only. Hidden enemies can be missed."]={"Autour de toi. Des ennemis peuvent rester cachés.","Solo a tu alrededor. Puede haber enemigos ocultos.","Только рядом с тобой. Враги могут быть скрыты.","Nur in deiner Nähe. Feinde können verborgen sein.","仅限你身边，可能遗漏隐藏的敌人。","자신의 주변만 표시합니다. 숨은 적이 있을 수 있습니다."},
    ["Allies including you"]={"Alliés avec toi","Aliados contigo","Союзники с тобой","Verbündete mit dir","友方（含你）","자신 포함 아군"},
    ["Enemies in range"]={"Ennemis à portée","Enemigos al alcance","Враги в радиусе","Feinde in Reichweite","范围内敌人","범위 내 적"},
    ["Enemy plates seen"]={"Barres ennemies vues","Placas enemigas vistas","Видимые враги","Sichtbare Plaketten","可见敌方姓名板","보이는 적 이름표"},
    ["Enemies per ally"]={"Ennemis par allié","Enemigos por aliado","Врагов на союзника","Feinde pro Verbündetem","每名友军对应的敌人数","아군 1명당 적 수"},
    ["Score details"]={"Détail du score","Detalles del marcador","Счёт матча","Punktestand","比分详情","점수 상세"},
    ["Goal"]={"Objectif","Meta","Цель","Ziel","目标","목표"},
    ["Stable"]={"Stable","Estable","Стабильно","Stabil","稳定","안정"},
    ["Changing"]={"En évolution","En cambio","Меняется","Im Wandel","变化中","변동 중"},
    ["No projection"]={"Aucune projection","Sin proyección","Нет прогноза","Keine Prognose","暂无预测","예측 없음"},
    ["Estimated finish"]={"Fin estimée","Final estimado","Прогноз финиша","Geschätztes Ende","预计结束","예상 종료"},
    ["Needs confirmed bases and four regular gains per side."]={"Bases confirmées et quatre gains réguliers par camp requis.","Se requieren bases confirmadas y cuatro aumentos regulares por bando.","Нужны известные базы и четыре регулярных прироста с каждой стороны.","Bestätigte Basen und vier regelmäßige Zuwächse pro Seite nötig.","需确认据点归属，双方各有四次规律的得分。","거점 소유권과 양측의 규칙적인 득점 4회가 필요합니다."},
    ["If the pace and bases stay the same."]={"Si le rythme et les bases restent stables.","Si se mantienen el ritmo y las bases.","Если темп и базы не изменятся.","Bei gleichem Tempo und unveränderten Basen.","假设得分速度和据点归属不变。","득점 속도와 거점 소유권이 유지될 경우입니다."},
    ["Assumes no further deposits."]={"Sans nouveau dépôt.","Sin más entregas.","Без новых сдач.","Ohne weitere Abgaben.","假设没有新的上交。","추가 반납은 제외합니다."},
    ["Bases"]={"Bases","Bases","Базы","Basen","据点","거점"},
}

local colors={Low=C.mint,Even=C.gold,High="ff9540",Critical="ff425b"}
local function pulse(b,elapsed)
    b.elapsed=b.elapsed+elapsed
    if b.elapsed<.05 then return end
    b.elapsed=0
    local alpha=.83+.17*math.sin(GetTime()*4)
    for _,t in ipairs(b:GetParent().segments) do t:SetAlpha(alpha) end
end
local function motion(h,on)
    local b=h.details
    if on and P.db.reduce~=true and h:IsVisible() then
        if not b:GetScript("OnUpdate") then b.elapsed=0 b:SetScript("OnUpdate",pulse) end
    elseif b:GetScript("OnUpdate") then
        b:SetScript("OnUpdate",nil)
        for _,t in ipairs(h.segments) do t:SetAlpha(1) end
    end
end
local function meter(h,line,hint,r,split)
    local level,n=P:PressureLevel(r or split)
    local summary=line
    if r or split then
        summary=L("Nearby").."   "..line:gsub(" +"," ")
        if split then summary=L("Partial").."  "..summary end
    end
    fit(h.near,summary,true)
    if (r or split) and h.near.GetUnboundedStringWidth and h.near:GetUnboundedStringWidth()>h.near:GetWidth() then
        local compact=r and L(level).."  "..r.allies.."/"..r.enemies.."  "..(r.mode=="approx" and "~" or "")..r.range..L(" yd")
            or line:gsub(" +"," ")
        fit(h.near,compact,true)
    end
    h.near:SetTextColor(P.rgb(level=="Critical" and C.rose or P:EnemyPlatesOff() and C.gold or C.ice))
    h.details.tip=L("Nearby pressure").."  /  "..L(level).."\n"..hint
    h.details:EnableMouse(P.db.locked)
    if GameTooltip and GameTooltip:IsOwned(h.details) then P:Tip(h.details) end
    for i,t in ipairs(h.segments) do
        local color
        if split then
            if i<=4 and i<=split.allies then color=C.ice
            elseif i>4 and i-4<=split.plates then color=C.rose end
        elseif P:IsPreview() and not P:EnemyPlatesOff() then
            color=i<=3 and "3cbaca" or nil
        elseif i<=n then color=i<=2 and C.mint or i<=4 and C.gold or i<=6 and colors.High or colors.Critical end
        t:SetColorTexture(P.rgb(color or "3c2251"))
    end
    motion(h,level=="Critical")
    return level
end
local function pressurePanel(f,line,hint,r,split,level)
    fit(f.title,"Nearby pressure")
    fit(f.heading,level)
    f.heading:SetTextColor(P.rgb(level=="Critical" and C.rose or colors[level] or C.dim))
    fit(f.left,"Allies including you")
    fit(f.right,split and "Enemy plates seen" or "Enemies in range")
    local own,foes="?","?"
    if r then own,foes=r.allies,r.enemies
    elseif split then
        own=split.allies..(split.partialAlly and "+" or "")
        if split.plates>0 or not split.partialEnemy then foes=split.plates..(split.partialEnemy and "+" or "") end
    end
    fit(f.a,tostring(own))
    fit(f.h,tostring(foes))
    fit(f.main,line,true)
    f.note:SetText(hint)
    fit(f.footer,"Your position only. Hidden enemies can be missed.")
    fit(f.detail,L("Enemies per ally").."     "..L("Even").."  0.8 - 1.2     "..L("Critical").."  2+",true)
end
local function scorePanel(f,s)
    local map=P:CurrentMap()
    fit(f.title,"Score details")
    fit(f.left,"Alliance")
    fit(f.right,"Horde")
    fit(f.a,s and tostring(s.alliance) or "?")
    fit(f.h,s and tostring(s.horde) or "?")
    local status=P:IsPreview() and L("PRACTICE   /   NO CHAT") or P:PhaseLabel()
    if s then status=status.."    /    "..L("Goal").."  "..s.goal end
    fit(f.heading,status,true)
    f.heading:SetTextColor(P.rgb(C.gold))
    local proj,state
    if s then proj,state=P:ScoreProjection() end
    if proj then
        fit(f.main,("~ %d   /   %d     %d:%02d"):format(proj.alliance,proj.horde,math.floor(proj.seconds/60),proj.seconds%60))
        local assumptions=L("If the pace and bases stay the same.")
        if map=="DS" then assumptions=assumptions.." "..L("Assumes no further deposits.") end
        f.note:SetText(assumptions)
        fit(f.detail,L("Estimated finish").."    /    "..L("Stable"),true)
        fit(f.footer,L("Bases").."     "..L("Alliance").."  "..proj.basesA.."     "..L("Horde").."  "..proj.basesH,true)
    else
        local eligible=not P:IsPreview() and P.phase==3 and (map=="AB" or map=="DS")
        fit(f.main,"No projection")
        f.note:SetText(eligible and L("Needs confirmed bases and four regular gains per side.") or "")
        fit(f.detail,eligible and (state or "Unknown") or "")
        fit(f.footer,P.mapNames[map])
    end
end

function P:RefreshReadings()
    local h,f=self.board,self.readings
    local practice=self:IsPreview()
    local score=not practice and self.phase>=3 and self.scores
    local caption=practice and "|cffffe441"..L("PRACTICE   /   NO CHAT").."|r" or self:PhaseLabel()
    if not self.db.locked then caption=L("Lock layout")
    elseif score then
        caption="|cff6ee6ffA  "..score.alliance.."|r   "..caption.."   |cffff79b6H  "..score.horde.."|r"
    end
    fit(h.score,caption,true)
    h.scoreDetails:SetShown(self.db.locked)
    h.more:SetShown(self.db.locked)
    local line,hint,r,split=self:PressureText()
    local level=meter(h,line,hint,r,split)
    if not f:IsShown() then return end
    if not self.db.locked or f.map~=self:CurrentMap() or f.preview~=practice then f:Hide() return end
    if f.view=="pressure" then pressurePanel(f,line,hint,r,split,level)
    else scorePanel(f,score) end
end

function P:InitReadings(h)
    local f=CreateFrame("Frame","PingfistReadings",h)
    self.readings=f
    f:Hide()
    f:EnableMouse(true)
    f:SetFrameLevel(h:GetFrameLevel()+10)
    P.at(f,8,161,340,340)
    art(f,nil,0,0,340,340,"BACKGROUND"):SetColorTexture(.09,.025,.16,1)
    art(f,"DashPane",0,0,340,340,"BORDER")
    art(f,"Portrait",0,0,340,51)
    f.title=label(f,"",28,8,252,34,22,C.gold,"LEFT")
    f.close=button(f,287,9,32,32,"","Close",function() f:Hide() end,false):Glyph("Edge",3,30)
    f.heading=label(f,"",17,50,306,26,18,C.gold)
    for i,fields in ipairs({{"left","a"},{"right","h"}}) do
        local x=16+(i-1)*158
        local color=i==1 and C.ice or C.rose
        art(f,"Plate",x,78,150,63)
        f[fields[1]]=label(f,"",x+6,84,138,19,15,color)
        f[fields[2]]=label(f,"",x+6,101,138,32,28,C.paper)
    end
    f.main=label(f,"",17,147,306,33,23,C.paper)
    f.detail=label(f,"",17,181,306,26,16,C.gold)
    f.note=label(f,"",20,207,300,84,14,C.paper)
    f.note:SetWordWrap(true)
    f.footer=label(f,"",16,293,308,26,15,C.ice)
    table.insert(UISpecialFrames,"PingfistReadings")
    local function toggle(view)
        if not h:IsVisible() or not P.db.locked then return end
        if f:IsShown() and f.view==view then f:Hide() return end
        P:CancelConfirm()
        P:CancelCount()
        P:ClearBoardIntent()
        f.view,f.map,f.preview=view,P:CurrentMap(),P:IsPreview()
        f:Show()
        P:RefreshReadings()
    end
    h.details.rawTip=true
    h.details:RegisterForClicks("LeftButtonUp")
    h.details:SetScript("OnClick",function() toggle("pressure") end)
    h.more=label(h,"+",321,55,10,16,14,C.gold)
    h.scoreDetails=button(h,188,86,158,28,"","Score details",function() toggle("score") end,false)
    label(h.scoreDetails,"+",146,6,12,15,13,C.gold)
    h:HookScript("OnHide",function() f:Hide() motion(h,false) end)
    if P.picker then P.picker:HookScript("OnShow",function() f:Hide() end) end
end
