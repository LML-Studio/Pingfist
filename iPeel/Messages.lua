-- Call text is private to the current character and selected language.
-- Only Calls.lua dispatches. Neither editing nor sampling enters P:Call.
local _, P = ...
local defaults = {
    enUS = P.defaultMessages,
    frFR = {
        WSGA="Tous au milieu dès le départ ! Prenons le contrôle ensemble !",
        ABA="1 aux Écuries, 2 à la Mine, le reste à la Forge !",
        ABH="1 à la Ferme, 2 à la Scierie, le reste à la Forge !",
        DSA="Sécurisons nos bases, puis prenons le milieu ensemble !",
        AVA="Tous sur Galv ! Prenez les tours, puis la hutte de secours.",
        AVH="Tous sur Balinda ! Prenez les fortins, puis le poste de secours.",
        inc="{site} - {count} en approche !",
        reinforce="{site} - {count} en approche, envoyez {support} en renfort !",
        help="{site} - Renforts urgents !", clear="{site} - Voie libre.",
        attack="{site} - À l'attaque !", defend="{site} - En défense !",
        hold="ATTENDEZ ! Ne capturez pas encore !", mid="Prenez le milieu et assurez le prochain drapeau !",
        cap="CAPTUREZ MAINTENANT ! Au prochain drapeau !",
        efc="Porteur ennemi - {position} !", ffc="Aidez notre porteur - {position} !",
        guard="Protégez notre porteur !", push="À l'attaque ! Prenez leur drapeau !",
        intercept="À l'attaque ! Interceptez le porteur ennemi !", offense="Tous à l'attaque !",
        heal="Un soin, s'il vous plaît ?", dispel="Une dissipation, s'il vous plaît ?",
    },
    esES = {
        WSGA="¡Todos al centro al empezar! ¡Tomemos el control juntos!",
        ABA="¡1 a Establos, 2 a Mina y el resto a Herrería!",
        ABH="¡1 a Granja, 2 a Aserradero y el resto a Herrería!",
        DSA="¡Aseguremos nuestras bases y luego tomemos el centro juntos!",
        AVA="¡Todos a por Galv! Tomad las torres y luego el refugio.",
        AVH="¡Todos a por Balinda! Tomad los búnkeres y luego el puesto de socorro.",
        inc="{site} - ¡Se acercan {count}!", reinforce="{site} - ¡Se acercan {count}, enviad a {support} de refuerzo!",
        help="{site} - ¡Refuerzos ya!", clear="{site} - Despejado.",
        attack="{site} - ¡Al ataque!", defend="{site} - ¡A defender!",
        hold="¡Esperad! ¡No capturéis aún!", mid="¡Tomad el centro y asegurad la siguiente bandera!",
        cap="¡CAPTURAD YA! ¡A por la siguiente bandera!",
        efc="¡Portador enemigo en {position}!", ffc="¡Apoyad a nuestro portador en {position}!",
        guard="¡Proteged a nuestro portador!", push="¡Al ataque! ¡Coged su bandera!",
        intercept="¡Al ataque! ¡Interceptad al portador enemigo!", offense="¡Ataquemos juntos!",
        heal="¿Me podéis curar, por favor?", dispel="¿Me podéis disipar, por favor?",
    },
    ruRU = {
        WSGA="В начале все в центр! Возьмём его вместе!",
        ABA="1 на конюшни, 2 на шахту, остальные на кузницу!",
        ABH="1 на ферму, 2 на лесопилку, остальные на кузницу!",
        DSA="Закрепимся на своих базах и вместе возьмём центр!",
        AVA="Все на Гальва! Захватите башни, затем хижину лекаря.",
        AVH="Все на Балинду! Захватите бункеры, затем медпункт.",
        inc="{site} - враги на подходе ({count})!", reinforce="{site} - враги на подходе ({count})! Нужна помощь ({support})!",
        help="{site} - срочно нужна помощь!", clear="{site} - чисто.",
        attack="{site} - в атаку!", defend="{site} - в защиту!",
        hold="Стойте! Пока не сдавайте флаг!", mid="Займите центр, берите следующий флаг!",
        cap="СДАВАЙТЕ ФЛАГ! За следующим!",
        efc="Вражеский флагоносец - {position}!", ffc="Помогите нашему флагоносцу - {position}!",
        guard="Защитите нашего флагоносца!", push="В атаку! Возьмите их флаг!",
        intercept="В атаку! Перехватите вражеского флагоносца!", offense="Вместе в атаку!",
        heal="Полечите меня, пожалуйста!", dispel="Снимите с меня эффект, пожалуйста!",
    },
    deDE = {
        WSGA="Zu Beginn alle in die Mitte! Nehmen wir sie gemeinsam ein!",
        ABA="1 zum Stall, 2 zur Mine, der Rest zur Schmiede!",
        ABH="1 zum Hof, 2 zum Sägewerk, der Rest zur Schmiede!",
        DSA="Erst unsere Basen sichern, dann gemeinsam in die Mitte!",
        AVA="Alle auf Galv! Sichert die Türme, dann die Heilerhütte.",
        AVH="Alle auf Balinda! Sichert die Bunker, dann den Verbandsplatz.",
        inc="{site} - {count} Gegner im Anmarsch!", reinforce="{site} - {count} Gegner im Anmarsch, schickt {support} zur Hilfe!",
        help="{site} - sofort Verstärkung!", clear="{site} - alles frei.",
        attack="{site} - angreifen!", defend="{site} - verteidigen!",
        hold="WARTEN! Noch nicht abgeben!", mid="Holt die Mitte und sichert die nächste Flagge!",
        cap="JETZT ABGEBEN! Holt die nächste Flagge!",
        efc="Feindlicher Flaggenträger - {position}!", ffc="Helft unserem Flaggenträger - {position}!",
        guard="Schützt unseren Flaggenträger!", push="Angriff! Holt ihre Flagge!",
        intercept="Angriff! Fangt den feindlichen Flaggenträger ab!", offense="Gemeinsam angreifen!",
        heal="Kann mich bitte jemand heilen?", dispel="Bitte den Effekt von mir bannen!",
    },
    zhCN = {
        WSGA="开局全员集合，一起控制中场！",
        ABA="1人去兽栏，2人去矿洞，其余人去铁匠铺！",
        ABH="1人去农场，2人去伐木场，其余人去铁匠铺！",
        DSA="先守住我方据点，然后一起拿下中场！",
        AVA="集火加尔范！先占塔，再占霜狼急救站。",
        AVH="集火巴琳达！先占碉堡，再占雷矛救援站。",
        inc="{site}有{count}名敌人来袭！", reinforce="{site}有{count}名敌人来袭，请派{support}人增援！",
        help="{site}急需支援！", clear="{site}安全。", attack="进攻{site}！", defend="防守{site}！",
        hold="等等！先别交旗！", mid="拿下中场，准备抢下一面旗！", cap="现在交旗！抢下一面旗！",
        efc="敌方旗手在{position}！", ffc="支援我方旗手，位置在{position}！",
        guard="保护我方旗手！", push="进攻！抢夺敌方旗帜！",
        intercept="进攻！拦截敌方旗手！", offense="一起进攻！",
        heal="请帮我加血！", dispel="请帮我驱散！",
    },
    koKR = {
        WSGA="시작하자마자 중앙에 모여서 함께 장악합시다!",
        ABA="마구간 1명, 광산 2명, 나머지는 대장간으로!",
        ABH="농장 1명, 제재소 2명, 나머지는 대장간으로!",
        DSA="우리 거점부터 확보하고 함께 중앙으로 갑시다!",
        AVA="모두 갈반가르부터! 탑을 점령하고 구호막사로 갑시다.",
        AVH="모두 발린다부터! 참호를 점령하고 구호소로 갑시다.",
        inc="{site} - 적 {count}명 접근 중!", reinforce="{site} - 적 {count}명 접근 중! {support}명 지원 요청!",
        help="{site} - 긴급 지원 요청!", clear="{site} - 이상 없음.", attack="{site} 공격!", defend="{site} 수비!",
        hold="대기! 아직 깃발 넣지 마세요!", mid="중앙을 장악하고 다음 깃발을 확보하세요!",
        cap="지금 깃발 넣으세요! 다음 깃발로!",
        efc="적 기수 위치 - {position}!", ffc="아군 기수 지원 요청 - {position}!",
        guard="아군 기수를 보호하세요!", push="공격! 적 깃발을 가져오세요!",
        intercept="공격! 적 기수를 차단하세요!", offense="함께 공격합시다!",
        heal="치유 부탁드립니다!", dispel="해제 부탁드립니다!",
    },
}

-- On Warsong and Darkspear both sides initially share the same strategy.
-- Their saved overrides still use different keys.
for _, set in pairs(defaults) do
    set.WSGH, set.DSH = set.WSGH or set.WSGA, set.DSH or set.DSA
end

local function language()
    return defaults[P.locale] and P.locale or "enUS"
end

local fields = {}
for id, line in pairs(P.defaultMessages) do
    local tokens = {}
    for token in line:gmatch("{([a-z]+)}") do tokens[#tokens+1] = token end
    fields[id] = tokens
end

-- Count the longest real substitution, including positions on both sides
-- of Warsong. A template that fits Farm must also fit every longer name.
local widths = {}
local function maxBytes()
    local locale = language()
    if widths[locale] then return widths[locale] end
    local w = {site=0, position=0, count=#"5–10", support=#"1–2"}
    for code, nodes in pairs(P.nodes) do
        for i in ipairs(nodes) do
            if code=="WSG" then
                for _,side in ipairs({true,false}) do
                    w.position=math.max(w.position,#P:CallLocation(code,i,side,true,false),#P:CallLocation(code,i,side,true,true))
                end
            else
                w.site = math.max(w.site, #P:CallLocation(code,i))
            end
        end
    end
    widths[locale] = w
    return w
end

-- Lua 5.1 has no utf8 library. Check pasted and saved text before using it
-- in a preview. Refuse truncated sequences, controls and hidden direction
-- changes. The byte limit bounds the work independently of character count.
local function plain(text)
    if type(text)~="string" or text:find("[|%z\1-\31\127]") then return false end
    local visible, i = false, 1
    while i <= #text do
        local cp, n, minimum = text:byte(i), 0, 0
        if cp >= 194 and cp <= 223 then cp,n,minimum = cp-192,1,128
        elseif cp >= 224 and cp <= 239 then cp,n,minimum = cp-224,2,2048
        elseif cp >= 240 and cp <= 244 then cp,n,minimum = cp-240,3,65536
        elseif cp >= 128 then return false end
        for j=1,n do
            local b = text:byte(i+j)
            if not b or b<128 or b>191 then return false end
            cp = cp*64 + b-128
        end
        if cp<minimum or (cp>=128 and cp<160) or (cp>=0xD800 and cp<=0xDFFF) or cp>0x10FFFF
            or cp==0xAD or cp==0x61C or cp==0x2014 or cp==0xFEFF or (cp>=0x200B and cp<=0x200F) or (cp>=0x2028 and cp<=0x202E)
            or (cp>=0x2060 and cp<=0x206F) then return false end
        local space=cp==32 or cp==160 or cp==0x1680 or cp==0x202F or cp==0x205F or cp==0x3000
            or (cp>=0x2000 and cp<=0x200A)
        if not visible and not space then
            if cp==47 then return false end -- no slash commands
            visible=true
        end
        i = i+n+1
    end
    return visible
end

P.PlainCallText=plain
local tooLong = "Keep it under 256 bytes."
local function check(id, text)
    local required = fields[id]
    if type(text)=="string" and #text>255 then return nil, tooLong end
    if not required or not plain(text) then return nil, "Plain text only." end
    local length, room = #text, maxBytes()
    local rest = text
    for _, field in ipairs(required) do
        local token = "{"..field.."}"
        local removed
        rest, removed = rest:gsub(token, " ")
        if removed~=1 then return nil, "Use each token once." end
        length = length + room[field] - #token
    end
    if rest:find("[{}]") then return nil, "Use each token once." end
    if length>255 then return nil, tooLong, length end
    return length
end

function P:MessageTemplate(id)
    local locale = language()
    local all = self.db and self.db.messages
    local bucket = type(all)=="table" and all[locale]
    local value = type(bucket)=="table" and bucket[id]
    if value and check(id,value) then return value end
    return defaults[locale][id]
end

function P:SetMessage(id, text)
    local length, why = check(id,text)
    if not length then return false, why end
    local db, locale = self.db, language()
    if type(db.messages)~="table" then db.messages={} end
    if type(db.messages[locale])~="table" then db.messages[locale]={} end
    if text==defaults[locale][id] then text=nil end
    db.messages[locale][id] = text
    self.fieldMessageRevision=(self.fieldMessageRevision or 0)+1
    if self.Phone and self.Phone.fieldDeck then self.Phone:SyncFieldDeck(self.mapCode) end
    self:CancelConfirm()
    self:CancelCount()
    return true
end

local C, art, label, button, at, rgb = P.ink, P.art, P.label, P.button, P.at, P.rgb
local function L(key) return P.L and P.L(key) or key end
local languages = {enUS="English", frFR="Français", esES="Español", ruRU="Русский", deDE="Deutsch", zhCN="简体中文", koKR="한국어"}
local groups = {
    {"Objectives", {
        {"inc","Incoming",0}, {"reinforce","Incoming + help",1}, {"help","Help",1},
        {"clear","Clear",2}, {"attack","Attack",3}, {"defend","Defend",4},
    }},
    {"Warsong Gulch", {
        {"efc","Enemy carrier",11}, {"ffc","Our carrier",11}, {"guard","Protect carrier",4},
        {"push","Take flag",3}, {"intercept","Intercept carrier",3}, {"offense","Go offense",3},
    }},
    {"Darkspear Islands", {{"hold","Hold",6}, {"mid","Take mid",5}, {"cap","Capture now",7}}},
    {"Openings", {}},
    {"Support", {{"heal","Heal",5,"Keys"}, {"dispel","Dispel",6,"Keys"}}},
}
for _, code in ipairs({"WSG","AB","DS","AV"}) do
    for _, side in ipairs({"A","H"}) do
        table.insert(groups[4][2], {code..side, side=="A" and "Alliance" or "Horde", nil, code..side, code})
    end
end

local function fit(font, text, size)
    font:SetText(text)
    local path = P.font or STANDARD_TEXT_FONT
    font:SetFont(path,size,"")
    local w = font:GetUnboundedStringWidth()
    if w>font:GetWidth() then font:SetFont(path,math.max(12,math.floor(size*font:GetWidth()/w)),"") end
end

local function rect(f,x,y,w,h,color,layer)
    local t = art(f,nil,x,y,w,h,layer or "BACKGROUND")
    t:SetColorTexture(rgb(color))
    return t
end

local function caption(row)
    return (row[5] and row[5].."   /   " or "")..L(row[2])
end

local function example(id)
    if id=="efc" or id=="ffc" then return P:CallLocation("WSG",id=="efc" and 2 or 9,false,true) end
    if id=="defend" then return P:CallLocation("AV",17) end
    return P:CallLocation("AB",5)
end

-- Drafts stay in the frame while switching rows. Only Save updates the
-- character's active messages. Reset puts the default in the editor first.
local function preview(f,saved)
    local id = f.id
    local text = f.input:GetText()
    local length, why, expanded = check(id,text)
    local dirty = text~=f.original
    local custom = text~=defaults[f.locale][id]
    f.drafts[f.locale][id] = dirty and text or nil
    local row = f.rows[f.selected]
    row.mark:SetText(dirty and "*" or custom and "+" or "")
    local state = saved and "Saved" or dirty and "Unsaved" or custom and "Custom" or "Default"
    fit(f.state,L(state),17)
    f.state:SetTextColor(rgb(dirty and C.gold or C.mint))
    local prefix = #fields[id]>0 and L("MAX").."  " or ""
    fit(f.size,prefix..(length or expanded or #text).." / 255 "..L("bytes"),15)
    f.size:SetTextColor(rgb(length and C.dim or C.rose))
    f.border:SetColorTexture(rgb(not length and C.rose or dirty and C.gold or "795499"))
    f.save:Paint(length and "Key" or "Plate")
    f.save:SetAlpha(length and 1 or .55)
    f.valid = length~=nil
    local sample
    if length then
        sample = P:FormatMessage(text,example(id),"3–5","2")
    else
        sample = L(why)
    end
    f.preview:SetTextColor(rgb(length and C.paper or C.rose))
    f.preview:SetText(sample)
    local size = #sample<=80 and 19 or #sample<=155 and 16 or 13
    f.preview:SetFont(P.font or STANDARD_TEXT_FONT,size,"")
    if f.preview.IsTruncated then
        while size>11 and f.preview:IsTruncated() do
            size=size-1
            f.preview:SetFont(P.font or STANDARD_TEXT_FONT,size,"")
        end
    end
end

local function loadText(f,text,saved)
    f.loading=true
    f.input:ClearFocus()
    f.input:SetText(text)
    if f.input.SetCursorPosition then f.input:SetCursorPosition(0) end
    f.loading=nil
    preview(f,saved)
end

local function showRow(f,group,index)
    local list = groups[group][2]
    local current = list[index]
    local id = current[1]
    f.group,f.selected,f.id = group,index,id
    f.original = P:MessageTemplate(id)
    local drafts = f.drafts[f.locale]
    for i,b in ipairs(f.tabs) do
        b:Paint(i==group and "DashSelected" or "DashTab")
        b.title:SetTextColor(rgb(i==group and C.dark or C.paper))
    end
    for i,b in ipairs(f.rows) do
        local item = list[i]
        b:SetShown(item~=nil)
        if item then
            local key = item[1]
            b.action = key
            b:Paint(i==index and "Key" or "Plate")
            b:Glyph(item[4] or "Moves",item[3],item[5] and 36 or 26,13)
            if key=="reinforce" then
                if not b.incoming then
                    b.incoming=art(b,nil,11,13,18,18,"OVERLAY")
                    P.tile(b.incoming,"Moves",0)
                end
                at(b.glyph,27,10,24,24)
            end
            if b.incoming then b.incoming:SetShown(key=="reinforce") end
            b.mark:SetTextColor(rgb(i==index and C.dark or C.ice))
            b.mark:SetText(drafts[key] and "*" or P:MessageTemplate(key)~=defaults[f.locale][key] and "+" or "")
            fit(b.title,caption(item),17)
        end
    end
    local title = current[5] and L(P.mapNames[current[5]]).."   /   "..L(current[2]) or L(current[2])
    fit(f.title,title,25)
    local route = group==5 and "/say" or L("Team")
    fit(f.previewTitle,L("Preview only").."   /   "..route,17)
    local tokens = fields[id]
    f.hint:SetWidth(#tokens>0 and 180 or 500)
    fit(f.hint,L(#tokens>0 and "Required once" or "Plain text only."),16)
    for i,b in ipairs(f.tokens) do
        b:SetShown(tokens[i]~=nil)
        if tokens[i] then
            b.action = "{"..tokens[i].."}"
            b.title:SetText(b.action)
            b.tip = b.action.."   /   "..P:FormatMessage(b.action,example(id),"3–5","2")
        end
    end
    f.save.action,f.reset.action,f.revert.action = id,id,id
    loadText(f,drafts[id] or f.original)
end

local function save(f)
    if f.locale~=language() then P:RefreshMessages() return end
    if not P:SetMessage(f.id,f.input:GetText()) then preview(f) return end
    f.original = P:MessageTemplate(f.id)
    loadText(f,f.original,true)
end

function P:FitMessages()
    local f = self.messages
    if not f then return end
    f:SetScale(math.max(.1,math.min(1,(UIParent:GetWidth()-12)/f:GetWidth(),(UIParent:GetHeight()-12)/f:GetHeight())))
    f:ClearAllPoints()
    f:SetPoint("CENTER",UIParent,"CENTER",0,0)
end

function P:RefreshMessages()
    local f = self.messages
    if not f then return end
    f.locale = language()
    f.drafts[f.locale] = f.drafts[f.locale] or {}
    fit(f.head,L("MESSAGES"),31)
    fit(f.language,languages[f.locale],19)
    f.close.tip = L("Close")
    f.settings.tip = L("Settings")
    f.reset.tip = L("Load the default, then save to apply.")
    fit(f.reset.title,L("Reset"),17)
    fit(f.revert.title,L("Revert"),17)
    fit(f.save.title,L("Save"),21)
    f.input:SetFont(P.font or STANDARD_TEXT_FONT,17,"")
    for i,b in ipairs(f.tabs) do fit(b.title,L(groups[i][1]),18) end
    showRow(f,f.group or 1,f.selected or 1)
end

local function createEditor()
    local f = CreateFrame("Frame","iPeelMessages",UIParent)
    f:Hide()
    f:SetSize(884,534)
    f:SetFrameStrata("DIALOG")
    f:SetFrameLevel(65)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    table.insert(UISpecialFrames,"iPeelMessages")
    f.rows,f.tabs,f.tokens,f.drafts = {},{},{},{}
    rect(f,0,0,884,534,"ce9240")
    rect(f,2,2,880,530,"221032")
    art(f,"Portrait",1,1,484,70)
    art(f,"Logo",23,2,66,66)
    label(f,"iPeel",99,6,215,18,15,C.ice,"LEFT")
    f.head = label(f,"",97,21,345,36,31,C.gold,"LEFT")
    f.language = label(f,"",472,14,287,38,19,C.paper,"RIGHT")
    f.settings = button(f,780,15,36,36,"",nil,function()
        f:Hide()
        P:Config()
    end,false):Glyph("Edge",2,32)
    f.close = button(f,824,15,36,36,"",nil,function() f:Hide() end,false):Glyph("Edge",3,32)
    if f.SetMovable and f.StartMoving and f.StopMovingOrSizing then
        f:SetMovable(true)
        local grip=at(CreateFrame("Frame",nil,f),6,4,756,58)
        grip:EnableMouse(true)
        grip:RegisterForDrag("LeftButton")
        grip:SetScript("OnDragStart",function() f:StartMoving() end)
        grip:SetScript("OnDragStop",function() f:StopMovingOrSizing() end)
        grip:SetScript("OnHide",function() f:StopMovingOrSizing() end)
    end
    rect(f,2,67,880,48,"11091e")
    rect(f,2,114,880,2,"903b89")
    local x = 15
    for i,w in ipairs({145,217,226,136,130}) do
        local b = button(f,x,69,w+5,45,"",nil,function() showRow(f,i,1) end,"DashTab",18)
        at(b.title,12,0,w-20,43)
        f.tabs[i]=b
        x=x+w
    end
    art(f,"DashPane",15,129,244,390,"BACKGROUND")
    for i=1,8 do
        local b = button(f,21,138+46*(i-1),232,44,"",function(row)
            local line = P:MessageTemplate(row.action)
            local state = line==defaults[f.locale][row.action] and "Default" or "Custom"
            return L(state).."   /   "..line
        end,function() showRow(f,f.group,i) end)
        b.rawTip=true
        at(b.title,56,1,147,41)
        b.title:SetJustifyH("LEFT")
        b.mark = label(b,"",201,0,18,42,19,C.ice)
        f.rows[i]=b
    end
    art(f,"DashPane",270,129,599,390,"BACKGROUND")
    P.tile(art(f,nil,294,151,15,22),"DashGlyphs",12)
    f.title = label(f,"",317,143,382,37,25,C.paper,"LEFT")
    f.state = label(f,"",700,146,143,31,17,C.mint,"RIGHT")
    f.hint = label(f,"",296,186,180,35,16,C.dim,"LEFT")
    for i=1,3 do
        f.tokens[i] = button(f,482+120*(i-1),186,114,35,"",nil,function(b)
            local input=f.input
            input:SetFocus()
            if input:GetText():find(b.action,1,true) then return end
            if input.Insert then input:Insert(b.action)
            else input:SetText(input:GetText()..b.action) end
        end,"Sky",16)
    end
    f.border=rect(f,294,233,550,53,"795499","ARTWORK")
    rect(f,295,234,548,51,"10091e","ARTWORK")
    local input = at(CreateFrame("EditBox",nil,f),305,236,528,47)
    f.input=input
    input:SetAutoFocus(false)
    input:SetMaxLetters(256)
    input:SetJustifyH("LEFT")
    input:SetTextColor(rgb(C.paper))
    input:SetScript("OnTextChanged",function() if not f.loading and f.id then preview(f) end end)
    input:SetScript("OnEscapePressed",function() input:ClearFocus() end)
    input:SetScript("OnEnterPressed",function() save(f) end)
    f.previewTitle = label(f,"",296,296,321,25,17,C.ice,"LEFT")
    f.size = label(f,"",619,296,223,25,15,C.dim,"RIGHT")
    rect(f,294,328,550,102,"120b21","ARTWORK")
    rect(f,294,328,3,102,C.ice,"ARTWORK")
    f.preview = label(f,"",311,332,516,94,18,C.paper,"LEFT")
    f.preview:SetWordWrap(true)
    if f.preview.SetNonSpaceWrap then f.preview:SetNonSpaceWrap(true) end
    f.reset=button(f,292,451,151,45,"",nil,function()
        loadText(f,defaults[f.locale][f.id])
    end)
    f.revert=button(f,447,451,151,45,"",nil,function() loadText(f,f.original) end)
    f.save=button(f,633,450,214,47,"",nil,function() save(f) end,"Key",21)
    f:SetScript("OnHide",function()
        input:ClearFocus()
        if P.guide and P.guide.pending then C_Timer.After(0,function() P:GuideCheck() end) end
    end)
    for _,event in ipairs({"PLAYER_LEAVING_WORLD","PLAYER_REGEN_DISABLED","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do
        f:RegisterEvent(event)
    end
    f:SetScript("OnEvent",function(_,event)
        if not f:IsShown() then return end
        if event=="PLAYER_LEAVING_WORLD" or event=="PLAYER_REGEN_DISABLED" then f:Hide()
        else P:FitMessages() end
    end)
    return f
end

function P:OpenMessages(opening)
    if self.guide then self.guide:Hide() end
    self:CancelCount()
    self:CancelConfirm()
    if not self.messages then self.messages = createEditor() end
    self:FitMessages()
    self:RefreshMessages()
    if opening then
        for i,row in ipairs(groups[4][2]) do
            if row[1]==opening then showRow(self.messages,4,i) break end
        end
    end
    self.messages:Show()
    self.messages:Raise()
    self.config:Hide()
end
