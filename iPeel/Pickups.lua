-- Home and the fictional inbox share one estimate per buff. Effects.lua
-- alone admits fresh, readable self auras. Neither a map pin nor an active
-- buff on someone else says when a world object will become available.
local _,P=...
local F=P.Phone
local C=F.letters
local clocks,ignore={},{}
local spans={120,30}
local spells={{23505,24378,1286304},{23493,24379,1286344}}
local copy={
    enUS={
        "Berserking","Restoration",
        "Deal 30% more damage and take 10% more for 1 minute.",
        "Recover health and mana over 10 seconds.",
        "Your last pickup starts a ~%d s estimate. Check the spot at zero.",
        "In Arathi the next buff is random.",
        "Psst! Check %s in ~10s.","Is %s back yet, love?",
        "%s spot in ~10s. Random buff!","Check your %s spot. New buff?",
    },
    frFR={
        "Berserker","Restauration",
        "Pendant 1 min, tu infliges 30 % de dégâts en plus et tu en subis 10 % de plus.",
        "Tu récupères de la vie et du mana en 10 s.",
        "Ton dernier bonus lance une estimation de ~%d s. À zéro, vérifie sur place.",
        "En Arathi, le prochain bonus est aléatoire.",
        "Psst ! %s dans ~10 s ?","%s est peut-être de retour !",
        "Zone %s dans ~10 s. Surprise !","Un autre bonus à la place de %s ?",
    },
    esES={
        "Rabia","Restauración",
        "Durante 1 min infliges un 30 % más de daño y recibes un 10 % más.",
        "Recuperas salud y maná durante 10 s.",
        "Desde tu última recogida, calcula unos %d s. Al llegar a cero, compruébalo.",
        "En Arathi la próxima mejora es aleatoria.",
        "¡Psst! ¿%s en unos 10 s?","¡Puede que ya haya %s!",
        "Zona de %s en ~10 s. ¡Sorpresa!","¿Otra mejora en la zona de %s?",
    },
    ruRU={
        "Берсерк","Восстановление",
        "На 1 мин. наносимый урон растёт на 30 %, а получаемый на 10 %.",
        "Восполняет здоровье и ману за 10 сек.",
        "От твоего последнего бонуса пройдёт примерно %d сек. На нуле проверь место.",
        "В Арати следующий бонус случаен.",
        "Псс! %s через ~10 сек.?","Вдруг %s уже там? Проверь!",
        "%s, ещё ~10 сек. Что выпадет?","На месте «%s» новый бонус?",
    },
    deDE={
        "Berserker","Wiederherstellung",
        "Du verursachst 1 Min. lang 30 % mehr Schaden und erleidest 10 % mehr.",
        "Stellt über 10 Sek. Gesundheit und Mana wieder her.",
        "Ab deinem letzten Fund etwa %d Sek. Bei null vor Ort nachsehen.",
        "In Arathi ist der nächste Bonus zufällig.",
        "Psst! %s in etwa 10 Sek.?","%s könnte wieder da sein!",
        "Bei %s in ~10 Sek. Zufallsbonus!","Neuer Bonus am Ort von %s?",
    },
    zhCN={
        "狂暴","恢复",
        "造成的伤害提高30%，受到的伤害提高10%，持续1分钟。",
        "在10秒内恢复生命值和法力值。",
        "从你上次拾取开始估算，约%d秒。归零后请到现场确认。",
        "阿拉希盆地的下一种增益是随机的。",
        "嘘！%s可能还有约10秒。","%s可能又有了，去看看？",
        "上次捡%s的地方还有约10秒，增益随机！","上次捡%s的地方有新增益了吗？",
    },
    koKR={
        "광폭화","회복",
        "1분 동안 주는 피해가 30%, 받는 피해가 10% 증가합니다.",
        "10초에 걸쳐 생명력과 마나를 회복합니다.",
        "마지막으로 획득한 시점부터 약 %d초입니다. 0이 되면 직접 확인하세요.",
        "아라시에서는 다음 강화 효과가 무작위입니다.",
        "있지, %s까지 약 10초래!","%s 다시 나왔을지도 몰라!",
        "%s 자리까지 약 10초! 이번엔 뭘까?","%s 자리에 새 효과가 있을까?",
    },
    itIT={
        "Berserker","Ripristino",
        "Per 1 min infliggi il 30% di danni in più e ne subisci il 10% in più.",
        "Recuperi salute e mana in 10 s.",
        "Circa %d s dalla tua ultima raccolta. A zero controlla sul posto.",
        "Ad Arathi il prossimo beneficio è casuale.",
        "Psst! %s tra circa 10 s?","Forse c'è di nuovo %s!",
        "Dove c'era %s, ~10 s. Sorpresa!","Un altro bonus al posto di %s?",
    },
    ptBR={
        "Berserk","Restauração",
        "Por 1 min você causa 30% a mais de dano e recebe 10% a mais.",
        "Recupera vida e mana ao longo de 10 s.",
        "Cerca de %d s desde sua última coleta. Quando zerar, confira o local.",
        "Em Arathi, o próximo bônus é aleatório.",
        "Psiu! %s em uns 10 s?","Talvez %s já tenha voltado!",
        "Local de %s em ~10 s. Surpresa!","Novo bônus no lugar de %s?",
    },
    zhTW={
        "狂暴","恢復",
        "造成的傷害提高30%，受到的傷害提高10%，持續1分鐘。",
        "在10秒內恢復生命力和法力。",
        "從你上次拾取開始估算，約%d秒。歸零後請到現場確認。",
        "阿拉希盆地的下一種增益是隨機的。",
        "噓！%s可能還有約10秒。","%s可能又有了，去看看？",
        "上次撿%s的地方還有約10秒，增益隨機！","上次撿%s的地方有新增益了嗎？",
    },
}
copy.esMX,copy.enGB=copy.esES,copy.enUS
local function words() return copy[P.uiLocale] or copy.enUS end
local function number(n)
    if issecretvalue and issecretvalue(n) or canaccessvalue and not canaccessvalue(n) then return end
    return type(n)=="number" and n>=0 and n<1e12
end

local function field()
    local code=P.mapCode
    local f=P.personalPickups
    if (code=="WSG" or code=="DS" or code=="AB") and f and f.code==code
        and P.phase==3 and not P.completed and not P.preparing and not P:IsPreview() then
        return f
    end
end
local function span(k)
    -- Arathi bases roll a fresh type, including Speed, on the same interval.
    return P.mapCode=="AB" and 90 or spans[k]
end
local function deadline(f,k,now)
    local slot=f and f.slots[k]
    if not slot or not number(slot.start) or not number(slot.ends) or not number(f.since)
        or slot.start>now or slot.start<f.since or slot.start==ignore[k] then return end
    if slot.ends==slot.start+span(k) then return slot.ends end
end

-- Client spell art stays in the client. If spell data isn't public or
-- available yet, show the matching glyph from iPeel's compact pickup bar.
local function icon(k,x,y,size)
    local t=F:Image(x,y,size,size,P.media.."Moves.tga")
    for _,id in ipairs(spells[k]) do
        local file=F:Read(C_Spell and C_Spell.GetSpellTexture or GetSpellTexture,id)
        if number(file) and file>0 and file%1==0 then
            local ok,loaded=pcall(t.SetTexture,t,file)
            if ok and loaded~=false then
                t:SetTexCoord(.055,.945,.055,.945)
                return t
            end
        end
    end
    P.tile(t,"Moves",k+7)
    return t
end
local function hideTip(b)
    if GameTooltip and F:Read(GameTooltip.IsOwned,GameTooltip,b) then GameTooltip:Hide() end
    b:SetScript("OnHide",nil)
end
local function explain(k)
    local w=words()
    return w[k+2].."\n"..w[5]:format(span(k))..(P.mapCode=="AB" and " "..w[6] or "")
end
local function swipe(dx,dy) F:PageSwipe(dx,dy) end
local function cell(k,x,y,width,h)
    local w=words()
    local color=k==1 and "ffc87a" or "7bffde"
    F:Box(x,y,width,h,k==1 and "3b283b" or "123649")
    local size=h-14
    local tile=icon(k,x+8,y+7,size)
    local left,room=x+size+16,width-size-24
    local name=F:Text(left,y+2,room,19,w[k],15,color,nil,true)
    name:SetWordWrap(false)
    local value=F:Text(left,y+20,room,h-21,"",19,F.fg,nil,true)
    local button=F:Button(x,y,width,h,"",function() F:Toast(explain(k),nil,true) end,false)
    F:Swipe(button,swipe)
    button:SetScript("OnEnter",function(b)
        if not GameTooltip then return end
        b:SetScript("OnHide",hideTip)
        GameTooltip:SetOwner(b,"ANCHOR_TOP")
        GameTooltip:SetText(w[k],P.rgb(color))
        GameTooltip:AddLine(explain(k),1,1,1,true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",hideTip)
    return {button=button,icon=tile,name=name,value=value}
end
function F:DrawPickups(x,y,w,h)
    if not self.homeData or self.mode~="awake" then return end
    local width=(w-8)/2
    self.homeData.pickups={[2]=cell(2,x,y,width,h),[1]=cell(1,x+width+8,y,width,h)}
    self:UpdatePickups()
end
function F:UpdatePickups()
    local cells=self.homeData and self.homeData.pickups
    if not cells then return end
    local f,now=field(),GetTime()
    for k,c in ipairs(cells) do
        local finish=deadline(f,k,now)
        local t=finish and math.ceil(finish-now) or 0
        if t<0 then t=0 end
        if t~=c.seconds then
            c.seconds=t
            if t>0 then
                P.FitPhone(c.value,("~%d:%02d"):format(math.floor(t/60),t%60),19,true,P.font)
            else
                P.FitPhone(c.value,P.L("Off"),15,true)
            end
            c.value:SetTextColor(P.rgb(t>0 and self.fg or self.dim))
        end
    end
end

-- Use one beat of the existing two-beat startup cue. A fade on the exact
-- returned handle finishes inside its silent gap, even on a slow frame.
local function buzz()
    if type(StopSound)~="function" then return end
    local handle=F:Read(F.Sound,F,"buzz")
    if number(handle) and handle>0 then F:Read(StopSound,handle,155) end
end
local deferred
local function refreshThread()
    deferred=nil
    if F.app~="messages" or F.thread and F.thread~="partner" then return end
    -- Preserve the user's cursor and draft. Navigation draws fresh rows.
    if F.partnerEdit and F.partnerEdit:HasFocus() then deferred=F.generation
    else F:Refresh() end
end
function F:ResetPickups(code)
    local f=P.personalPickups
    for k=1,2 do
        -- A second entry can use the same map without a leaving-world event.
        ignore[k]=code and f and code==f.code and number(f.slots[k].start) and f.slots[k].start or nil
        clocks[k]=nil
    end
    if #C.pickupRows>0 then C.clearPickups() refreshThread() end
end
local function post(k,early)
    -- Starting in compact mode can register the phone after world entry.
    if not F.active or F.entered==false or not (F.entered or P.entered) or F.mode=="off" or not P.db.hudEnabled
        or P:LiveMap()~=P.mapCode or P:MatchPhase()~=3 then return end
    local w=words()
    local i=P.mapCode=="AB" and 9 or 7
    return C.pickup(k,w[early and i or i+1]:format(w[k]))
end
local function retire(k)
    F:RemoveNotes(function(n) return type(n.row)=="table" and n.row.pickup==k end)
end
-- The existing phone ticker runs while docked and in other apps. Skip missed
-- windows instead of announcing stale advice after a long hitch or power-up.
local function check(k,clock,now)
    local left=clock.finish-now
    if left<=0 then
        if not clock.done then
            clock.warned,clock.done=true,true
            retire(k)
            if left>=-1.25 then return post(k,false),true end
        end
        if left < -10 and not clock.expired then
            clock.expired=true
            retire(k)
        end
    elseif left<=10 and not clock.warned then
        clock.warned=true
        if left>=8.75 then return post(k,true),false end
    end
end
F:Tick(function(self,now)
    if deferred then
        if deferred==self.generation then refreshThread() else deferred=nil end
    end
    local f=field()
    if not f then
        if (clocks[1] or clocks[2]) and (P.completed or P.preparing or P.phase==4 or P.phase==5) then
            self:ResetPickups()
        elseif #C.pickupRows>0 then
            -- An unknown phase can outlive an entire countdown. Withdraw
            -- previews without resetting the observation or replaying it.
            if C.clearPickups() then refreshThread() end
        end
        return
    end
    local changed,vibrate
    for k=1,2 do
        local finish=deadline(f,k,now)
        if finish then
            local clock=clocks[k]
            if not clock or clock.finish~=finish then
                if clock and C.clearPickups(k) then changed=true end
                clock={finish=finish}
                clocks[k]=clock
            end
            local card,due=check(k,clock,now)
            if card then
                changed=true
                if due then vibrate=true end
            end
        elseif clocks[k] and #C.pickupRows>0 and C.clearPickups(k) then
            changed=true
        end
    end
    if changed then refreshThread() end
    if vibrate then buzz() end
end)
