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
    ["Shield"]={"Bouclier","Escudo","Щит","Schild","护盾","방패"},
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
    ["Soft uses quieter studio effects, including the K.O."]={"Le mode doux utilise les effets du studio, même pour le K.O.","Suave usa efectos de estudio más bajos, incluido el K.O.","Тихий режим использует звуки студии, включая K.O.","Leise nutzt gedämpfte Studiotöne, auch für K.O.","轻柔模式使用较轻的工作室音效，包括 K.O.。","작게 설정하면 K.O.도 작은 스튜디오 효과음을 사용합니다."},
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
-- hidden play. Only regions owned by Pingfist can receive these accents.
local accents={}
local function resetAccent(f)
    f:SetScript("OnUpdate",nil)
    if f.face then f.face:SetSize(f.w,f.h) end
end
local function finishAccent(f)
    resetAccent(f)
    f:Hide()
end
local function accentStep(f,dt)
    f.age=f.age+dt
    local u=f.age/.48
    if u>=1 or P.db.reduce or not P.db[f.setting] then finishAccent(f) return end
    if f.face then
        local k=1+(.06+.02*f.tier)*math.sin(u*math.pi*f.tier)*(1-u)
        f.face:SetSize(f.w*k,f.h*k)
    end
    f:SetAlpha(1-u*u)
    for i,ray in ipairs(f.rays) do
        local x=(i%2==0 and -1 or 1)*(.55+.24*u)*f:GetWidth()
        local y=(i<3 and 1 or -1)*(.30+.34*u)*f:GetHeight()
        ray:ClearAllPoints()
        ray:SetPoint("CENTER",f,"CENTER",x,y)
        ray:SetSize((1-u)*9+2,3)
    end
end
local function accent(parent,target,setting,color,face,tier)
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
    f.setting,f.face,f.tier,f.age=setting,face,tier,0
    for _,ray in ipairs(f.rays) do ray:SetColorTexture(P.rgb(color)) end
    f:Show()
    accentStep(f,0)
    f:SetScript("OnUpdate",accentStep)
end
function P:ChargeFX(n)
    if self.lastCharges and n>self.lastCharges then
        accent(self.board,self.board.stock,"glints",C.mint)
    end
    self.lastCharges=n
end
function P:CallFX(action,ok)
    local color=not ok and C.rose or action=="heal" and C.mint or action=="dispel" and C.ice or C.gold
    accent(self.board,self.board.stock,"impacts",color)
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
        s:SetScript("OnUpdate",nil)
        if s.timeout then s.timeout:Cancel() s.timeout=nil end
    end)
    b.ink=art(b,"Hot",0,0,254,63)
    b.tag=label(b,"",14,5,226,19,14,C.gold)
    b.line=label(b,"",14,21,226,34,17)
    b.line:SetWordWrap(true)
    b.line:SetShadowColor(.08,.03,.14,.85)
    b.line:SetShadowOffset(1,-1)
    self:EditKO()
end
function P:EditKO()
    local f=self.ko
    local edit=not self.db.locked
    stop(f)
    stop(self.balloon)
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
    if free>=b:GetWidth()*.75+8 then
        b:SetScale(math.min(1,(free-8)/b:GetWidth()))
        b:SetPoint(left and "TOPRIGHT" or "TOPLEFT",h,left and "TOPLEFT" or "TOPRIGHT",left and -5 or 5,0)
    elseif H-box[4]>b:GetHeight()+6 or box[2]>b:GetHeight()+6 then
        b:SetScale(1)
        local above=H-box[4]>box[2]
        b:SetPoint(above and "BOTTOMLEFT" or "TOPLEFT",h,above and "TOPLEFT" or "BOTTOMLEFT",0,above and 4 or -4)
    else return false end
    b:SetClampedToScreen(true)
    return true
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
    stop(b)
    if self.db.bubble and (test or not self.demo or not self.mapCode) and placeBubble(b,h) then
        self.tile(b.ink,bubbleSkins[tier])
        fit(b.tag,(test and L("TEST").."   /   " or "")..(tier==1 and L("KILLING BLOW") or L("COMBO").."  x"..self.chain))
        fit(b.line,nextLine(tier,code))
        animate(b,2.15)
        accent(h,h.portrait,"impacts",tones[tier],h.portrait,tier)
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
function P:InterruptKO()
    if not self.ko then return end
    if self.db.locked then stop(self.ko) end
    stop(self.balloon)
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
local softHint="Soft uses quieter studio effects, including the K.O."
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
            fit(b.title,(db.muted[id] and L("OFF").."  " or "")..L(cueNames[id] or id))
        end
    end
    fit(f.notice,notice or (db.sound and listenHint or "Enable Game sounds first"))
end
local function initMixer()
    local f=P:Panel("mixer",456,470,"PingfistMixer")
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(42)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    table.insert(UISpecialFrames,"PingfistMixer")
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
    option("sound","Game sounds","Pingfist SFX only",260,12,136)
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
            local b=button(f,19+(j-1)*w,y+31,w-2,35,"",listenHint,function(_,key)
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
