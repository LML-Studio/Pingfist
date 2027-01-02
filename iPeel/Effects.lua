-- Personal reactions and sounds. Live attribution belongs to Signals.lua.
local _, P=...
local C,art,label,button,at,L,fit=P.ink,P.art,P.label,P.button,P.at,P.L,P.Fit
P.RegisterTranslations{
    ["Sound & effects"]={"Sons et effets","Sonido y efectos","Звук и эффекты","Ton und Effekte","声音与特效","소리 및 효과"},
    ["Interface cues"]={"Interface","Interfaz","Интерфейс","Oberfläche","界面","인터페이스"},
    ["Tactical calls"]={"Appels tactiques","Avisos tácticos","Сигналы","Taktische Rufe","战术喊话","전술 알림"},
    ["Tap A"]={"Clic A","Clic A","Щелчок A","Klick A","点击 A","클릭 A"},
    ["Tap B"]={"Clic B","Clic B","Щелчок B","Klick B","点击 B","클릭 B"},
    ["Tap C"]={"Clic C","Clic C","Щелчок C","Klick C","点击 C","클릭 C"},
    ["Aim"]={"Cible","Objetivo","Цель","Ziel","目标","대상"},
    ["Call"]={"Appel","Aviso","Сигнал","Ruf","喊话","알림"},
    ["Warhorn"]={"Cor","Cuerno","Горн","Horn","战号","나팔"},
    ["Charge"]={"Charge","Carga","Натиск","Sturm","冲锋","돌격"},
    ["Defense. Shares a 5s cooldown with Charge."]={"Défense. Délai de 5 s partagé avec Charge.","Defensa. Comparte 5 s con Carga.","Защита. Общая пауза 5 с с натиском.","Abwehr. 5 Sek. gemeinsam mit Sturm.","防守。与冲锋共用5秒冷却。","수비. 돌격과 재사용 대기시간 5초 공유."},
    ["Offense. Shares a 5s cooldown with Warhorn."]={"Attaque. Délai de 5 s partagé avec le cor.","Ataque. Comparte 5 s con Cuerno.","Атака. Общая пауза 5 с с горном.","Angriff. 5 Sek. gemeinsam mit Horn.","进攻。与战号共用5秒冷却。","공격. 나팔과 재사용 대기시간 5초 공유."},
    ["Blocked"]={"Refus","Bloqueo","Отказ","Blockiert","受阻","차단"},
    ["Mend"]={"Soin","Sanar","Лечение","Heilung","治疗","치유"},
    ["Cleanse"]={"Dissipation","Disipar","Снятие","Bannung","驱散","해제"},
    ["Double"]={"Double","Doble","Двойной","Doppel","双杀","더블"},
    ["Streak"]={"Série","Racha","Серия","Serie","连杀","연속"},
    ["Calls first"]={"Priorité aux appels","Avisos primero","Сначала сигналы","Rufe zuerst","喊话优先","알림 우선"},
    ["Busy"]={"Son en cours","Sonando","Звук активен","Ton aktiv","正在播放","재생 중"},
    ["Soft"]={"Doux","Suave","Тихо","Leise","轻柔","작게"},
    ["Full"]={"Normal","Normal","Обычно","Normal","正常","보통"},
    ["Streak sounds"]={"Sons de série","Sonido de racha","Звуки серии","Serientöne","连杀音效","연속 처치음"},
    ["Impacts"]={"Impacts","Impactos","Удары","Treffer","冲击效果","타격 효과"},
    ["Glints"]={"Reflets","Destellos","Блики","Glanz","闪光","반짝임"},
    ["Click to listen. Right-click to mute or restore a cue."]={"Clique pour écouter. Clic droit pour couper ou rétablir un son.","Clic para oír. Clic derecho para silenciar o activar un sonido.","Клик для пробы. Правый клик выключает и включает звук.","Klick zum Anhören. Rechtsklick schaltet den Ton aus oder ein.","点击试听。右键单独静音或恢复此音效。","클릭해서 듣기. 우클릭으로 음소거하거나 복원하세요."},
    ["Soft plays quieter cues without changing game volume."]={"Le mode doux réduit les sons sans toucher au volume du jeu.","Suave reduce los avisos sin cambiar el volumen del juego.","Тише без изменения громкости игры.","Leiser, ohne die Spiellautstärke zu ändern.","降低提示音音量，不改变游戏音量。","게임 음량은 그대로 두고 효과음만 줄입니다."},
    ["Use Double and Streak after the first K.O."]={"Jouer Double et Série après le premier K.O.","Usa Doble y Racha tras el primer K.O.","После первого K.O. включать звуки двойного удара и серии.","Nach dem ersten K.O. Doppel und Serie abspielen.","首次 K.O. 后播放双杀和连杀音效。","첫 K.O. 후 더블 및 연속 효과음을 사용합니다."},
    ["QUEUE UP THE REPLAY!"]={"ENVOIE LE RALENTI !","¡QUE PONGAN LA REPETICIÓN!","ПОВТОР В СТУДИЮ!","GLEICH NOCH MAL!","快放回放！","다시 보기 갑시다!"},
    ["DID I JUST CRIT IN CURSIVE?"]={"UN CRIT EN ITALIQUE ?","¿UN CRÍTICO EN CURSIVA?","КРИТ КУРСИВОМ?","EIN KRIT IN KURSIV?","刚才打出了斜体暴击？","방금 필기체 치명타였어?"},
    ["I DO MY OWN STUNTS."]={"JE FAIS MES CASCADES !","¡SIN DOBLE DE ACCIÓN!","ВСЕ ТРЮКИ САМ!","ICH MACHE MEINE STUNTS SELBST.","特技都是我亲自上的。","대역은 필요 없어!"},
    ["OH GOOD, A COMBO!"]={"CHOUETTE, UN COMBO !","¡GENIAL, UN COMBO!","О, КОМБО!","OH, EINE KOMBO!","好耶，连击！","좋아, 연속기다!"},
    ["I NEED A BIGGER CAPE."]={"IL ME FAUT UNE PLUS GRANDE CAPE.","NECESITO UNA CAPA MÁS GRANDE.","НУЖЕН ПЛАЩ ПОБОЛЬШЕ.","ICH BRAUCHE EINEN GRÖSSEREN UMHANG.","我得换件大点的披风。","더 큰 망토가 필요해."},
    ["IS THIS THING ON FIRE?!"]={"ÇA PREND FEU OU QUOI ?","¿ESTO ESTÁ ARDIENDO?","ТУТ ЧТО, ПОЖАР?!","BRENNT DAS DING?!","这玩意儿着火了？！","이거 불붙은 거야?!"},
    ["GULCH EXPRESS, ALL ABOARD!"]={"EXPRESS DU GOULET, EN VOITURE !","¡TODOS AL EXPRESO DEL GULCH!","ЭКСПРЕСС УЩЕЛЬЯ, САДИМСЯ!","SCHLUCHT-EXPRESS, EINSTEIGEN!","峡谷快车，上车啦！","협곡 특급, 출발합니다!"},
    ["FRESH OFF THE ANVIL!"]={"TOUT CHAUD DE LA FORGE !","¡RECIÉN FORJADO!","ПРЯМО С НАКОВАЛЬНИ!","FRISCH VOM AMBOSS!","刚从铁砧上下来！","방금 벼려 냈어!"},
    ["SURF'S UP, CHAMP!"]={"À L’EAU, CHAMPION !","¡A SURFEAR, CAMPEÓN!","ЛОВИ ВОЛНУ, ЧЕМПИОН!","REIT DIE WELLE, CHAMP!","浪来了，冠军！","파도가 온다, 챔피언!"},
    ["SNOW DAY? SHOWTIME!"]={"DE LA NEIGE ? EN PISTE !","¿NIEVE? ¡A ESCENA!","СНЕГ? ВРЕМЯ ШОУ!","SCHNEE? SHOWTIME!","下雪了？好戏开场！","눈이 와? 쇼타임!"},
}
local lines={
    {"FAST TRAVEL, ON THE HOUSE!","THAT ONE HAD STYLE!","QUEUE UP THE REPLAY!",
        "DID I JUST CRIT IN CURSIVE?","SIGNED, SEALED, RESPAWNED.","I DO MY OWN STUNTS."},
    {"TWO FOR ONE. KEEP THE CHANGE!","TWICE AS NICE!","OH GOOD, A COMBO!"},
    {"SOMEBODY CLIP THAT!","I NEED A BIGGER CAPE.","IS THIS THING ON FIRE?!","I'M JUST WARMING UP!"}
}
local localLines={AB="FRESH OFF THE ANVIL!",WSG="GULCH EXPRESS, ALL ABOARD!",
    DS="SURF'S UP, CHAMP!",AV="SNOW DAY? SHOWTIME!"}
local turns={0,0,0}
local function nextLine(tier,code)
    local choices=lines[tier]
    turns[tier]=turns[tier]%(#choices+(tier==1 and 1 or 0))+1
    return choices[turns[tier]] or localLines[code]
end

-- A single reusable accent per visible surface. No ticker during idle or
-- hidden play. Only regions owned by iPeel can receive these accents.
local accents={}
local function resetAccent(f)
    f:SetScript("OnUpdate",nil)
end
local function finishAccent(f)
    resetAccent(f)
    f:Hide()
end
local function accentStep(f,dt)
    f.age=f.age+dt
    local u=f.age/.48
    if u>=1 or P.db.reduce or not P.db[f.setting] then finishAccent(f) return end
    f:SetAlpha(1-u*u)
    for i,ray in ipairs(f.rays) do
        local x=(i%2==0 and -1 or 1)*(.55+.24*u)*f:GetWidth()
        local y=(i<3 and 1 or -1)*(.30+.34*u)*f:GetHeight()
        ray:ClearAllPoints()
        ray:SetPoint("CENTER",f,"CENTER",x,y)
        ray:SetSize((1-u)*9+2,3)
    end
end
local function accent(parent,target,setting,color)
    if P.db.reduce or not P.db[setting] or not parent:IsVisible() then return end
    local f=accents[target]
    if not f then
        f=CreateFrame("Frame",nil,parent)
        f:EnableMouse(false)
        f:SetPoint("CENTER",target,"CENTER")
        f:Hide()
        f:SetScript("OnHide",function(s)
            resetAccent(s)
            if s:IsShown() then s:Hide() end
        end)
        f.rays={}
        for i=1,4 do
            local ray=art(f,nil,0,0,1,1,"OVERLAY")
            ray:SetRotation(math.rad((i==1 or i==4) and 42 or -42))
            f.rays[i]=ray
        end
        accents[target]=f
    end
    if f:IsShown() then finishAccent(f) end
    f.w,f.h=target:GetWidth(),target:GetHeight()
    f:SetSize(f.w,f.h)
    f.setting,f.age=setting,0
    for _,ray in ipairs(f.rays) do ray:SetColorTexture(P.rgb(color)) end
    f:Show()
    accentStep(f,0)
    f:SetScript("OnUpdate",accentStep)
end
function P:ChargeFX(n)
    if self.lastCharges and n>self.lastCharges then
        accent(self.board,self.board.voice,"glints",C.mint)
    end
    self.lastCharges=n
end
function P:CallFX(action,ok)
    local color=not ok and C.rose or action=="heal" and C.mint or action=="dispel" and C.ice or C.gold
    accent(self.board,self.board.voice,"impacts",color)
end
function P:BonusFX(b,ready)
    if ready==true and b.pfReady~=true then accent(b,b,"glints",C.gold)
    elseif not ready and accents[b] then finishAccent(accents[b]) end
    b.pfReady=ready==true
end

-- Use screen coordinates for collision checks across independently scaled
-- panels. Move the ink, never the player's saved drag target.
local function bounds(f)
    if f and f:IsVisible() then
        local x,y=f:GetCenter()
        if not x or not y then return end
        local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
        local dx,dy=f:GetWidth()*s*.5,f:GetHeight()*s*.5
        return {x*s-dx,y*s-dy,x*s+dx,y*s+dy}
    end
end
local obstacles={"board","dock","balloon","config","mixer","lobby","messages","guide","readings","field"}
local function fitMark(f)
    f.factor=1
    f.mark:ClearAllPoints()
    f.mark:SetPoint("CENTER",f,"CENTER",0,0)
    local W,H=UIParent:GetWidth(),UIParent:GetHeight()
    local x,y=f:GetCenter()
    local scale=f:GetScale()
    if not x or not y or W<=0 or H<=0 then return end
    x,y=x*scale,y*scale
    local avoid={}
    for _,name in ipairs(obstacles) do
        local box=bounds(P[name])
        if box then avoid[#avoid+1]=box end
    end
    local peak=(P.db.reduce and .80 or P.db.impacts and 1.24 or 1.12)*scale
    for _,k in ipairs({1,.78,.56,.40}) do
        local w,h=peak*204*k+5,peak*122*k+5
        local best,bx,by
        local function try(cx,cy)
            cx,cy=math.max(w,math.min(W-w,cx)),math.max(h,math.min(H-h,cy))
            local cost=(x-cx)^2+(y-cy)^2
            if best and cost>=best then return end
            for _,r in ipairs(avoid) do
                if cx+w>r[1] and cx-w<r[3] and cy+h>r[2] and cy-h<r[4] then return end
            end
            best,bx,by=cost,cx,cy
        end
        if 2*w<=W and 2*h<=H then
            try(x,y)
            if best~=0 then
                for _,r in ipairs(avoid) do
                    try(r[1]-w-1,y) try(r[3]+w+1,y)
                    try(x,r[2]-h-1) try(x,r[4]+h+1)
                end
                if not best then
                    try(w,h) try(w,H-h) try(W-w,h) try(W-w,H-h)
                end
            end
            if best then
                f.factor=k
                f.mark:ClearAllPoints()
                f.mark:SetPoint("CENTER",f,"CENTER",(bx-x)/scale,(by-y)/scale)
                return
            end
        end
    end
    f.factor=.40
end
local function paint(f,k)
    f.mark:SetSize(384*k,202*k)
    if f.echo:IsShown() then
        local u=f.age/.30
        local shadow=k+.23*math.min(1,u)*f.factor
        f.echo:SetSize(384*shadow,202*shadow)
        f.echo:SetAlpha(math.max(0,.55*(1-u)))
        if u>=1 then f.echo:Hide() end
    end
end
local function stop(f)
    f:SetScript("OnUpdate",nil)
    if f.timeout then f.timeout:Cancel() f.timeout=nil end
    f:Hide()
    f:SetAlpha(1)
    if f.mark then
        f.factor=1
        f.echo:Hide()
        f.mark:ClearAllPoints()
        f.mark:SetPoint("CENTER",f,"CENTER",0,0)
        paint(f,1)
    end
end
local function step(f,dt)
    f.age=f.age+dt
    local t=f.age
    if t>=f.life then stop(f) return end
    if f.mark and t<.76 then
        local k=t<.14 and (.48+.64*math.sin(t/.14*1.57))
              or t<.29 and (1.12-.18*((t-.14)/.15))
              or t<.42 and (.94+.06*((t-.29)/.13))
              or (1-.32*((t-.42)/.34))
        paint(f,k*f.factor)
    elseif f.mark and t-dt<.76 then paint(f,.68*f.factor) end
    f:SetAlpha(math.min(1,t/.065,(f.life-t)/.34))
end
local function animate(f,life)
    f.age,f.life=0,life
    f:SetAlpha(1)
    f:Show()
    if P.db.reduce then
        if f.mark then paint(f,.80*f.factor) end
        f.timeout=C_Timer.NewTimer(life,function()
            f.timeout=nil
            stop(f)
        end)
    else
        step(f,0)
        f:SetScript("OnUpdate",step)
    end
end
-- The original portrait is the open, resting pose. Each actor has four
-- hand-aligned jaw cels. The negative pose reveals the original drawing.
local actors={WSGA=0,WSGH=1,ABA=2,ABH=3,DSA=4,DSH=5,AVA=6,AVH=7}
local speak={0,1,3,2,0,1,-1,2,1,0,2,3,1,0,1,2}
local shout={0,0,1,2,3,3,3,-1,3,3,2,1,0,1,2}
local function calm(s)
    s:SetScript("OnUpdate",nil)
    s.cel:Hide()
    s.index=nil
end
local function pose(s,dt)
    s.age=s.age+dt
    local index=math.floor(s.age/s.beat)+1
    local frame=s.sequence[index]
    if not frame or P.db.reduce or not P.db.impacts then calm(s) return end
    if s.index==index then return end
    s.index=index
    if frame<0 then s.cel:Hide() return end
    s.cel:SetTexCoord(frame/4,(frame+1)/4,s.row/8,(s.row+1)/8)
    s.cel:Show()
end
local function react(h,war)
    local s=h.speaker
    calm(s)
    if not P.db.impacts or P.db.reduce or not h:IsVisible() or not P.db.locked then return end
    s.row=actors[P:CurrentMap()..(P.horde and "H" or "A")]
    if not s.row then return end
    s.sequence,s.beat,s.age=war and shout or speak,war and .081 or .068,0
    pose(s,0)
    s:SetScript("OnUpdate",pose)
end

-- The count is a match total. Flame movement, unlike the emblem, is temporary.
local function cel(t,i)
    local x,y=(i%4)/4,math.floor(i/4)/4
    t:SetTexCoord(x,x+.25,y,y+.25)
end
local function restHeat(f)
    f:SetScript("OnUpdate",nil)
    f.stamp:SetScale(1)
    f.shield:SetVertexColor(1,1,1)
    f.fire:SetShown(f.tier==3)
    f.fire:SetSize(42,28)
    cel(f.fire,7)
    f.halo:Hide()
    P.tile(f.shield,"Edge",10+f.tier)
end
local function burn(f,dt)
    f.age=f.age+dt
    local tier,t=f.tier,f.age
    if P.db.reduce or not P.db.impacts or t>=f.life then restHeat(f) return end
    local u=math.min(1,t/.52)
    local pop=math.sin(math.pi*u)*(1-u)
    f.stamp:SetScale(1+pop*(tier==1 and .17 or tier==2 and .29 or .38))
    if t<.45 then
        f.halo:SetSize(48+t*63,53+t*62)
        f.halo:SetAlpha(.63*(1-t/.45))
    else f.halo:Hide() end
    if tier==3 then
        local frame=math.floor(t*14)
        f.shield:SetVertexColor(1,.85+.15*math.cos(17*t),1)
        cel(f.fire,math.floor(frame/3)%2==0 and 7 or 3)
        local wave=(.5+.5*math.sin(t*18))*(1-t/f.life)
        f.fire:SetSize(42+wave*3,28+wave*16)
    end
end
function P:UpdateHeat(hit)
    local f=self.board.heat
    local preview=self:IsPreview()
    local n=(preview and self.practiceKills or not preview and self.matchKills) or 0
    if f.total~=n or f.practice~=preview then
        f.total,f.practice=n,preview
        f.tier=n>=10 and 3 or n>=5 and 2 or n>0 and 1 or 0
        restHeat(f)
        f.number.pfSize=f.tier==0 and 25 or f.tier==1 and 28 or f.tier==2 and 31 or 33
        f.number:SetFont(f.number.pfFont,f.number.pfSize,"")
        fit(f.number,"x"..n,true)
        f.number:SetTextColor(P.rgb(f.tier==0 and C.dim or f.tier==1 and C.ice or f.tier==2 and C.gold or C.paper))
        fit(f.name,"K.O.",true)
    end
    if not hit or n==0 or not self.db.locked or not f:IsVisible() or self.db.reduce or not self.db.impacts then return end
    f.age,f.life=0,f.tier==3 and 2.65 or f.tier==2 and .87 or .52
    cel(f.halo,f.tier==3 and 10 or f.tier)
    f.halo:Show()
    burn(f,0)
    f:SetScript("OnUpdate",burn)
end
function P:InitReactions(h)
    local s=CreateFrame("Frame",nil,h)
    at(s,5,-4,76,76)
    s:EnableMouse(false)
    s.cel=art(s,"Speech",0,0,76,76)
    s.cel:Hide()
    s:SetScript("OnHide",calm)
    h.speaker,h.expression=s,s.cel
    local f=CreateFrame("Frame",nil,h)
    h.heat=f
    f.tier=0
    at(f,266,0,84,57)
    f:EnableMouse(false)
    f.halo=art(f,"Heat",0,0,48,53)
    f.halo:ClearAllPoints()
    f.halo:SetPoint("CENTER",f,"CENTER")
    f.halo:Hide()
    f.fire=art(f,"Heat",0,0,42,28)
    f.fire:ClearAllPoints()
    f.fire:SetPoint("BOTTOM",f,"TOP",0,-22)
    f.stamp=CreateFrame("Frame",nil,f)
    f.stamp:SetSize(84,57)
    f.stamp:SetPoint("CENTER",f,"CENTER")
    f.stamp:EnableMouse(false)
    f.shield=art(f.stamp,"Edge",0,0,84,57)
    f.number=label(f.stamp,"x0",14,16,55,33,25,C.paper)
    f.number:SetShadowColor(.06,.02,.12,1)
    f.number:SetShadowOffset(1,-1)
    f.name=label(f.stamp,"K.O.",19,7,47,14,12,C.paper)
    f:SetScript("OnHide",restHeat)
    self:UpdateHeat()
end
function P:ClearSpeech()
    if self.balloon then stop(self.balloon) end
    if self.board then calm(self.board.speaker) end
end

function P:InitKO()
    local db=self.db
    for _,key in ipairs({"impacts","glints"}) do
        if type(db[key])~="boolean" then db[key]=true end
    end
    local d=type(db.mixer)=="table" and db.mixer or {}
    d.x,d.y,d.s=P.clamp(d.x,-.5,.5,0),P.clamp(d.y,-.5,.5,0),P.clamp(d.s,.75,1.35,1)
    db.mixer=d
    local f=self:Panel("ko",384,208)
    self.ko=f
    f:SetFrameStrata("DIALOG")
    f.mark=art(f,"KO0",0,0,384,202)
    f.mark:SetRotation(math.rad(6))
    f.echo=art(f,"KO0",0,0,384,202,"BACKGROUND")
    f.echo:ClearAllPoints()
    f.echo:SetPoint("CENTER",f.mark,"CENTER")
    f.echo:SetRotation(math.rad(6))
    f.echo:SetVertexColor(.28,.08,.42)
    f.help=label(f,"DRAG   /   SCROLL TO RESIZE",45,181,294,23,15,C.dark)
    f.hint=art(f,"Key",62,180,260,26)
    self:Grip(f,f)
    local b=CreateFrame("Frame",nil,UIParent)
    b:Hide()
    b:SetSize(254,63)
    b:EnableMouse(false)
    b:SetFrameStrata("HIGH")
    b:SetFrameLevel(self.board:GetFrameLevel()+9)
    self.balloon=b
    b:SetScript("OnHide",function(s)
        s.kind=nil
        s:SetScript("OnUpdate",nil)
        if s.timeout then s.timeout:Cancel() s.timeout=nil end
    end)
    b.ink=art(b,"Hot",0,0,254,63)
    b.tag=label(b,"",14,5,226,19,14,C.gold)
    b.line=label(b,"",14,21,226,34,17)
    b.line:SetWordWrap(true)
    if b.line.SetNonSpaceWrap then b.line:SetNonSpaceWrap(true) end
    b.line:SetShadowColor(.08,.03,.14,.85)
    b.line:SetShadowOffset(1,-1)
    self:EditKO()
end
function P:EditKO()
    local f=self.ko
    if self.Phone and self.Phone.active then
        stop(f)
        f:EnableMouse(false)
        f:EnableMouseWheel(false)
        f:Hide()
        return
    end
    local edit=not self.db.locked
    stop(f)
    self:ClearSpeech()
    restHeat(self.board.heat)
    f:EnableMouse(edit)
    f:EnableMouseWheel(edit)
    f.help:SetShown(edit)
    f.hint:SetShown(edit)
    self:Place(f)
    if edit then
        self.tile(f.mark,"KO0")
        f:Show()
    end
end
local bubbleSkins={"Hot","Sky","Alive"}
local tones={C.gold,C.ice,C.rose}
local streakCues={"KO","Double","Surge"}
-- Tests can be requested mid-match. They neither extend nor break the
-- player's live timing record. Both are discarded at a map transition.
local liveStreak,testStreak={},{}
local function placeBubble(b,h)
    local box=bounds(h)
    if not box then return false end
    local W,H=UIParent:GetWidth(),UIParent:GetHeight()
    local left=box[1]>W-box[3]
    local free=left and box[1] or W-box[3]
    b:ClearAllPoints()
    local scale=math.min(1,(free-8)/b:GetWidth(),(H-8)/b:GetHeight())
    local vertical=math.max(H-box[4],box[2])>=b:GetHeight()+6
    if scale>=.75 or not vertical and scale>=.55 then
        b:SetScale(scale)
        b:SetPoint(left and "TOPRIGHT" or "TOPLEFT",h,left and "TOPLEFT" or "TOPRIGHT",left and -5 or 5,0)
    elseif vertical then
        b:SetScale(1)
        local above=H-box[4]>box[2]
        b:SetPoint(above and "BOTTOMLEFT" or "TOPLEFT",h,above and "TOPLEFT" or "BOTTOMLEFT",0,above and 4 or -4)
    else return false end
    b:SetClampedToScreen(true)
    return true
end
local function bubbleText(b,line,call)
    local font=call and 16 or 17
    local label=b.line
    label:SetFont(label.pfFont,font,"")
    label:SetText(line)
    local w=label.GetUnboundedStringWidth and label:GetUnboundedStringWidth() or #line*9
    local wide=call and w>220 and 345 or 254
    local box=bounds(P.board)
    if box then
        local room=math.max(box[1],UIParent:GetWidth()-box[3])
        wide=math.min(wide,math.max(210,math.floor((room-8)/.8)))
    end
    local area=wide-34
    local height=34
    if call or w>area then
        -- Measure the actual wrapped font, including unbroken CJK or custom
        -- strings. Never truncate the chat payload to fit a decorative label.
        label:SetSize(area,0)
        local measured=label.GetStringHeight and label:GetStringHeight()
        height=math.max(34,math.ceil(measured or math.ceil(w/(area*.88))*19)+5)
    end
    local pad=math.max(7,math.ceil(height*.11))
    local size=height+25+2*pad
    b:SetSize(wide,size)
    b.ink:SetSize(wide,size)
    at(b.tag,16,pad,wide-32,19)
    at(label,17,pad+18,area,height)
end
function P:SpeakCall(text,route,practice)
    local b,h=self.balloon,self.board
    if not self.db.locked or not h:IsVisible() or type(text)~="string" or text=="" then return end
    react(h,false)
    if not self.db.bubble then return end
    stop(b)
    bubbleText(b,text,true)
    if not placeBubble(b,h) then return end
    self.tile(b.ink,route=="SAY" and "Alive" or "Sky")
    fit(b.tag,practice and "PRACTICE  /  NO CHAT" or L("REQUEST").."  /  "..L(route))
    b.kind="call"
    animate(b,math.min(5,2.45+#text/63))
end

function P:RefreshKO()
    local f,b=self.ko,self.balloon
    if not f or not self.db.locked then return end
    if b:IsShown() and not placeBubble(b,self.board) then stop(b) end
    if f:IsShown() then
        local k=f.mark:GetWidth()/(384*f.factor)
        fitMark(f)
        paint(f,k*f.factor)
    end
end
function P:KillingBlow(test)
    if not self.ko or not self.db.locked then return end
    local now=GetTime()
    test=test==true
    local code=test and self:CurrentMap() or self.mapCode or self:CurrentMap()
    local record=test and testStreak or liveStreak
    local elapsed=now-(record.at or -10)
    local same=code==record.map and self.demo==record.demo
    self.chain=same and elapsed>=0 and elapsed<4 and record.chain+1 or 1
    record.at,record.map,record.demo,record.chain=now,code,self.demo,self.chain
    self.lastHit,self.lastTest=now,test
    local tier=math.min(3,self.chain)
    local f,b,h=self.ko,self.balloon,self.board
    stop(f)
    if test or not self.demo or not self.mapCode then
        if test and self:IsPreview() and h:IsVisible() then
            self.practiceKills=(self.practiceKills or 0)+1
            self:UpdateHeat(true)
        end
        react(h,true)
        accent(h,h.portrait,"impacts",tones[tier])
        if self.db.bubble and h:IsVisible() and not (b:IsShown() and b.kind=="call") then
            stop(b)
            bubbleText(b,L(nextLine(tier,code)),false)
            if placeBubble(b,h) then
                self.tile(b.ink,bubbleSkins[tier])
                local n=test and self:IsPreview() and self.practiceKills or not test and self.matchKills
                local total=n and n>0 and (n.." "..L(n==1 and "KILLING BLOW" or "KILLING BLOWS")) or L("KILLING BLOW")
                local chain=tier>1 and ("   /   "..L("COMBO").." x"..self.chain) or ""
                fit(b.tag,(test and L("TEST").."   /   " or "")..total..chain,true)
                if b.tag.GetUnboundedStringWidth and b.tag:GetUnboundedStringWidth()>b.tag:GetWidth() then
                    fit(b.tag,(test and L("TEST").."  /  " or "")..(n or "").." K.O."..chain,true)
                end
                b.kind="ko"
                animate(b,2.15)
            end
        end
    end
    if self.db.duration>0 then
        local file="KO"..(tier-1)
        self.tile(f.mark,file)
        fitMark(f)
        if not self.db.reduce and self.db.impacts then
            self.tile(f.echo,file)
            f.echo:Show()
        end
        animate(f,self.db.duration)
    end
    self:Audio(self.db.streakSounds and streakCues[tier] or "KO",test)
end
function P:TestKO()
    if not self.db.locked then self:Print("Lock the layout to play the test. The mark stays visible during editing.") return end
    self:KillingBlow(true)
end
-- Tactical input preempts presentation, but is not a map or mode change.
function P:InterruptKO(keepSpeech)
    if not self.ko then return end
    if self.db.locked then stop(self.ko) end
    if not (keepSpeech and self.balloon.kind=="call") then self:ClearSpeech() end
    if not keepSpeech then restHeat(self.board.heat) end
    local face=accents[self.board.portrait]
    if face then finishAccent(face) end
    self:StopAudio("ko")
end
function P:ClearEffects()
    self:InterruptKO()
    for _,f in pairs(accents) do finishAccent(f) end
    self:StopAudio()
    liveStreak.at,testStreak.at=nil,nil
    self.lastHit,self.lastTest,self.chain,self.lastKOAudio,self.lastCharges=nil,nil,0,nil,nil
end

local groupNames={keys="Interface cues",calls="Tactical calls",ko="K.O. sound"}
local cueNames={TapA="Tap A",TapB="Tap B",TapC="Tap C",Focus="Aim",KO="K.O.",Surge="Streak"}
local levels={"OFF","Soft","Full"}
local listenHint="Click to listen. Right-click to mute or restore a cue."
local softHint="Soft plays quieter cues without changing game volume."
local function paintMixer(f,notice)
    local db=P.db
    for key,b in pairs(f.options) do
        b:Paint(db[key] and "Sky" or "Plate")
        fit(b.title,L(db[key] and "ON" or "OFF").."   "..L(b.caption))
    end
    for group,buttons in pairs(f.levels) do
        local level=group=="ko" and not db.voice and 0 or db.mix[group]
        for n,b in pairs(buttons) do b:Paint(n==level and "Key" or "Plate") end
        for _,id in ipairs(P.cues[group]) do
            local b=f.sounds[id]
            b:Paint(db.sound and level>0 and not db.muted[id] and "Sky" or "Plate")
            if b.off then
                b.off:SetShown(db.muted[id]==true)
                at(b.title,3,0,b:GetWidth()-6,db.muted[id] and 22 or 34)
            end
            fit(b.title,(db.muted[id] and not b.off and L("OFF").."  " or "")..L(cueNames[id] or id))
        end
    end
    fit(f.notice,notice or (db.sound and listenHint or "Enable Game sounds first"))
end
local function initMixer()
    local f=P:Panel("mixer",456,470,"iPeelMixer")
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(42)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    table.insert(UISpecialFrames,"iPeelMixer")
    f.options,f.sounds,f.levels={},{},{}
    art(f,nil,5,12,446,452,"BACKGROUND"):SetColorTexture(.072,.027,.128,.98)
    art(f,"Portrait",-2,0,460,62)
    art(f,"Logo",18,7,44,44)
    label(f,"Sound & effects",71,9,187,38,24,C.gold,"LEFT")
    local grip=CreateFrame("Frame",nil,f)
    at(grip,8,2,246,50)
    P:Grip(f,grip,true)
    button(f,401,11,36,36,"","Close",function() f:Hide() end,false):Glyph("Edge",3,32).silent=true
    local function option(key,caption,tip,x,y,w)
        local b=button(f,x,y,w,34,"",tip,function()
            P.db[key]=not P.db[key]
            if key=="reduce" and P.Phone and P.Phone.RefreshMotion then P.Phone:RefreshMotion() end
            if key=="sound" or key=="streakSounds" then
                P:StopAudio(key=="streakSounds" and "ko" or nil)
                if key=="sound" then P.koPlayable=nil end
            else
                P:InterruptKO()
                for _,accentFrame in pairs(accents) do finishAccent(accentFrame) end
            end
            paintMixer(f)
        end)
        b.silent,b.caption=true,caption
        f.options[key]=b
    end
    option("sound","Game sounds","iPeel SFX only",260,12,136)
    for i,group in ipairs({"keys","calls","ko"}) do
        local y=62+(i-1)*76
        local controls={}
        f.levels[group]=controls
        label(f,groupNames[group],24,y,173,31,18,C.gold,"LEFT")
        for k,title in ipairs(levels) do
            local level=k-1
            local b=button(f,201+level*78,y,76,30,title,level==1 and softHint or title,function()
                P:StopAudio(group)
                if group=="ko" then
                    P.db.voice=level>0
                    P.koPlayable=nil
                end
                if group~="ko" or level>0 then P.db.mix[group]=level end
                paintMixer(f)
            end)
            b.silent=true
            controls[level]=b
        end
        local list=P.cues[group]
        local w=418/#list
        for j,id in ipairs(list) do
            local cueHint=id=="Warhorn" and "Defense. Shares a 5s cooldown with Charge."
                or id=="Charge" and "Offense. Shares a 5s cooldown with Warhorn."
            local tip=cueHint and (L(cueHint).."\n"..L(listenHint)) or listenHint
            local b=button(f,19+(j-1)*w,y+31,w-2,35,"",tip,function(_,key)
                if key=="RightButton" then
                    P.db.muted[id]=not P.db.muted[id] or nil
                    P:StopAudio(group)
                    paintMixer(f)
                else
                    local ok,reason=P:Audio(id,true,true)
                    local name=L(cueNames[id] or id)
                    fit(f.notice,(ok and L("TEST") or L(reason)).."   /   "..name)
                end
            end)
            b.silent,b.right=true,true
            if group=="calls" then
                b.off=label(b,"OFF",3,18,w-8,14,11,C.rose)
            end
            f.sounds[id]=b
        end
    end
    f.notice=label(f,"",18,285,420,23,15,C.ice)
    option("streakSounds","Streak sounds","Use Double and Streak after the first K.O.",19,312,207)
    option("bubble","Comic bubble","Personal portrait reactions",229,312,207)
    option("impacts","Impacts","Impacts",19,348,207)
    option("glints","Glints","Glints",229,348,207)
    option("reduce","Less motion","Static K.O.",19,384,207)
    button(f,229,384,207,34,"TEST K.O.","Play one local cue",function()
        if not P.db.locked then P:SetLocked(true) end
        f:Hide()
        P:TestKO()
    end,"Hot").silent=true
    button(f,19,423,418,32,"Settings","Settings",function() P:Config() end,"Key",16).silent=true
    f:SetScript("OnHide",function()
        P:StopPreviews()
        if P.guide and P.guide.pending then C_Timer.After(0,function() P:GuideCheck() end) end
    end)
    if P.guide then table.insert(P.guide.blockers,f) end
    return f
end
function P:ShowMixer()
    self:CancelConfirm()
    self:CancelCount()
    if self.guide then self.guide:Hide() end
    if self.messages then self.messages:Hide() end
    self.config:Hide()
    self.mixer=self.mixer or initMixer()
    paintMixer(self.mixer)
    self:Place(self.mixer)
    self.mixer:Show()
    self.mixer:Raise()
end

-- Personal PvP pickups. Countdown lengths are player estimates, never
-- assertions that a particular object is ready. Only listen inside a match.
do
    P.RegisterTranslations{
        ["Berserking"]={"Berserker","Rabia","Берсерк","Berserker","狂暴","광폭화"},
        ["Regen"]={"Régén.","Regen.","Восст.","Regeneration","恢复","회복"},
    }
    -- Forever SpellName, SpellMisc and SpellEffect. Include PvP rune variants,
    -- exclude the similarly named racial and potion. No locale-dependent match.
    local ids={[23505]=1,[24378]=1,[1286304]=1,[23493]=2,[24379]=2,[1286344]=2}
    local spans={120,30}
    function P:PickupEstimate(k)
        -- Return estimates carried forward from the field guide. These are
        -- independent of the active aura duration. Arathi rolls a new type.
        return self.mapCode=="AB" and 90 or spans[k]
    end
    local function public(v)
        if issecretvalue and issecretvalue(v) then return nil end
        if canaccessvalue and not canaccessvalue(v) then return nil end
        if type(v)=="table" and canaccesstable and not canaccesstable(v) then return nil end
        return v
    end
    local function call(fn,...)
        if type(fn)~="function" then return nil end
        local ok,v=pcall(fn,...)
        if ok then return public(v) end
    end
    local function allowed(id)
        local check=C_Secrets and C_Secrets.ShouldSpellAuraBeSecret
        return not check or call(check,id)==false
    end
    local function cancel(f)
        if f.clock then f.clock:Cancel() f.clock=nil end
    end
    local function render(f)
        cancel(f)
        local h=P.board
        if not f.code or P.phase~=3 or P:IsPreview() or not h:IsVisible() then f:Hide() return end
        local n,now,nextTick=0,GetTime(),1
        for _,slot in ipairs(f.slots) do
            local remaining=(slot.ends or now)-now
            slot:SetShown(remaining>0)
            if remaining>0 then
                local seconds=math.ceil(remaining)
                nextTick=math.min(nextTick,remaining-seconds+1)
                fit(slot.value,("~%d:%02d"):format(math.floor(seconds/60),seconds%60),true)
                at(slot,n*174,0)
                n=n+1
            end
        end
        if n==0 then f:Hide() return end
        -- Prefer the space above the portrait. Use the opposite edge or side
        -- at high UI scales, so the chips cannot cover a tactical target.
        local box=bounds(h)
        if not box then f:Hide() return end
        local s=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
        f:SetSize(n*174-4,32)
        f:ClearAllPoints()
        if UIParent:GetHeight()-box[4]>=43*s then
            f:SetPoint("BOTTOM",h,"TOP",0,10)
        elseif box[2]>=39*s then
            f:SetPoint("TOP",h,"BOTTOM",0,-6)
        else
            local left=box[1]>UIParent:GetWidth()-box[3]
            f:SetSize(170,34*n)
            local j=0
            for _,slot in ipairs(f.slots) do
                if slot:IsShown() then at(slot,0,j*34) j=j+1 end
            end
            f:SetPoint(left and "BOTTOMRIGHT" or "BOTTOMLEFT",h,left and "BOTTOMLEFT" or "BOTTOMRIGHT",left and -5 or 5,4)
        end
        f:Show()
        f.clock=C_Timer.NewTimer(math.max(.03,nextTick),function() f.clock=nil render(f) end)
    end
    local function observe(f,aura,added)
        aura=public(aura)
        if type(aura)~="table" then return end
        local spell=public(aura.spellId)
        local k=ids[spell]
        if not k or not allowed(spell) or P:MatchPhase()~=3 or P:LiveMap()~=f.code then return end
        local slot=f.slots[k]
        local now=GetTime()
        local duration,expiry=public(aura.duration),public(aura.expirationTime)
        local instance=public(aura.auraInstanceID)
        local start
        -- One hidden field cannot override a contradictory public timestamp.
        if duration~=nil and not (type(duration)=="number" and duration>0 and duration<=180) then return end
        if expiry~=nil and not (type(expiry)=="number" and expiry>now and expiry<=now+(duration or 180)+1) then return end
        if duration and expiry then
            start=math.min(now,expiry-duration)
            if start<f.since-1 then return end
        elseif added and type(instance)=="number" and instance>0 and instance<1e12 and instance%1==0
            and instance~=slot.instance then
            start=now
        end
        if not start or slot.start and start<=slot.start+.5 then return end
        slot.instance,slot.start,slot.ends=instance,start,start+P:PickupEstimate(k)
        return true
    end
    local function readSpell(f,id)
        local api=C_UnitAuras
        if not api or not allowed(id) then return end
        local aura
        if type(api.GetPlayerAuraBySpellID)=="function" then aura=call(api.GetPlayerAuraBySpellID,id)
        else aura=call(api.GetUnitAuraBySpellID,"player",id) end
        if type(aura)=="table" and public(aura.spellId)==id then return observe(f,aura) end
    end
    local function scan(f,info,refresh)
        -- A late scan may recover the original start from readable timestamps.
        -- Never restart an estimate from the moment of a full update.
        local changed
        if refresh or not info or public(info.isFullUpdate)==true then
            f.nextRecovery=GetTime()+2
            for id in pairs(ids) do changed=readSpell(f,id) or changed end
        else
            local added=public(info.addedAuras)
            if type(added)=="table" then
                for j=1,math.min(80,#added) do changed=observe(f,added[j],true) or changed end
            end
            local updated=public(info.updatedAuraInstanceIDs)
            local get=C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID
            local restricted=C_Secrets and C_Secrets.ShouldUnitAuraInstanceBeSecret
            if get and type(updated)=="table" then
                for j=1,math.min(80,#updated) do
                    local key=public(updated[j])
                    -- The addition may have been unavailable. A later public
                    -- update needs a matching identity and its original time.
                    if type(key)=="number" and key>0 and key<1e12 and key%1==0
                        and (not restricted or call(restricted,"player",key)==false) then
                        local aura=call(get,"player",key)
                        if type(aura)=="table" and public(aura.auraInstanceID)==key then
                            changed=observe(f,aura) or changed
                        end
                    end
                end
            end
        end
        return changed
    end
    local function clear(f)
        cancel(f)
        f:Hide()
        for _,slot in ipairs(f.slots) do slot.start,slot.ends,slot.instance=nil,nil,nil end
        f.code=nil
        f:UnregisterEvent("UNIT_AURA")
        f:UnregisterEvent("PLAYER_REGEN_ENABLED")
        f:UnregisterEvent("PLAYER_LEAVING_WORLD")
    end
    local function event(f,name,unit,info)
        if name=="PLAYER_LEAVING_WORLD" then clear(f) return end
        if not f.code or f.code~=P.mapCode or P.phase~=3 or P.completed or P.preparing or P:IsPreview() then return end
        if name=="UNIT_AURA" then
            if public(unit)~="player" then return end
            info=public(info)
            if type(info)~="table" then
                if GetTime()<(f.nextRecovery or 0) then return end
                info=nil
            end
        end
        local ok,changed=pcall(scan,f,info,name=="PLAYER_REGEN_ENABLED")
        if ok and changed then
            render(f)
            if P.Phone and P.Phone.UpdatePickups then P.Phone:UpdatePickups() end
        end
    end
    -- Recover an entirely missed gain in Warsong using the existing phone
    -- ticker. Six known spells, no roster scan or per-frame aura queries.
    function P:RecoverWarsongPickups(now)
        local f=self.personalPickups
        if not f or f.code~="WSG" or not C_UnitAuras or now<(f.nextRecovery or 0) then return end
        f.nextRecovery=now+2
        if self:LiveMap()=="WSG" and self:MatchPhase()==3 then event(f,"RECOVER") end
    end
    local function init(h)
        local f=CreateFrame("Frame",nil,h)
        f:Hide()
        f:EnableMouse(false)
        f:SetClampedToScreen(true)
        f.slots={}
        for k,name in ipairs({"Berserking","Regen"}) do
            local b=CreateFrame("Frame",nil,f)
            b:SetSize(170,32)
            b:EnableMouse(false)
            art(b,k==1 and "Hot" or "Alive",0,0,170,32,"BACKGROUND")
            P.tile(art(b,nil,8,4,24,24),"Moves",k+7)
            b.name=label(b,name,33,2,76,27,15,C.paper,"LEFT")
            b.value=label(b,"",110,2,49,27,17,C.gold,"RIGHT")
            f.slots[k]=b
        end
        h:HookScript("OnShow",function() render(f) end)
        h:HookScript("OnHide",function() cancel(f) f:Hide() end)
        f:SetScript("OnEvent",event)
        P.personalPickups=f
        return f
    end
    obstacles[#obstacles+1]="personalPickups"
    function P:SyncPersonalPickups()
        local f=self.personalPickups
        local code=self.mapCode
        if self.completed or self.preparing or self.phase==4 or self.phase==5 then code=nil end
        if f and f.code~=code then clear(f) end
        if not code then return end
        -- Keep the original deadlines through a brief unknown phase. A new
        -- listener and fresh observations both require confirmed live play.
        if self.phase~=3 then
            if f then cancel(f) f:Hide() end
            return
        end
        if f and f.code==code then
            if not f.clock and self.board:IsVisible() and not self:IsPreview() then
                local now=GetTime()
                for _,slot in ipairs(f.slots) do
                    if slot.ends and slot.ends>now then render(f) break end
                end
            end
            return
        end
        f=f or init(self.board)
        f.code,f.since=code,GetTime()
        f:RegisterEvent("PLAYER_LEAVING_WORLD")
        f:RegisterEvent("PLAYER_REGEN_ENABLED")
        if f.RegisterUnitEvent then f:RegisterUnitEvent("UNIT_AURA","player")
        else f:RegisterEvent("UNIT_AURA") end
        if code=="WSG" then event(f,"RECOVER") end
    end
end
