local _,P=...
-- Chat templates and map aliases retain their original order and language buckets.
P.languages={"enUS","frFR","esES","ruRU","deDE","zhCN","koKR"}
P.languageNames={"English","French","Spanish","Russian","German","Chinese","Korean"}
P.uiLanguages={"enUS","frFR","esES","ruRU","deDE","zhCN","koKR","itIT","ptBR","zhTW","enGB","esMX"}
P.uiLanguageNames={"English","French","Spanish","Russian","German","Chinese","Korean",
    "Italian","Portuguese (Brazil)","Traditional Chinese","English (UK)","Spanish (Mexico)"}
local index={}
for i,code in ipairs(P.uiLanguages) do index[code]=i-1 end
local strings={}
P.translations=strings
P.locale,P.uiLocale="enUS","enUS"
local callLocale="enUS"
local compatible={itIT="enUS",ptBR="enUS",zhTW="enUS",enGB="enUS",esMX="esES"}
local function readable(v)
    return (not issecretvalue or not issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v))
end
function P.RegisterTranslations(rows)
    for key,entries in pairs(rows) do strings[key]=entries end
end
function P.CallL(key)
    local row=strings[key]
    return row and row[index[P.locale]] or key
end
-- Lookup only authored labels. Keep player text, routing keys and metadata raw.
function P.L(key)
    if not readable(key) or type(key)~="string" then return key end
    local locale=P.locale==callLocale and P.uiLocale or P.locale
    if locale=="enUS" then return key=="Music help" and "Help" or key end
    local overrides=P.regional and P.regional[locale]
    if overrides and overrides[key] then return overrides[key] end
    if locale=="enGB" then return key=="Music help" and "Help" or key end
    if key==" s" then key="s" end -- Compact duration controls include a leading space.
    local col=index[locale=="esMX" and "esES" or locale]
    local row=P.phoneStrings and P.phoneStrings[key]
    if row then return row[col] or key end
    if col and col>6 then
        row=P.extraStrings and P.extraStrings[key]
        return row and row[col-6] or key
    end
    row=strings[key]
    return row and row[col] or key
end
local files={ruRU="Fonts\\FRIZQT___CYR.TTF",zhCN="Fonts\\ARKai_T.ttf",
    zhTW="Fonts\\bLEI00D.ttf",koKR="Fonts\\2002.ttf"}
local function setFont(f,path,size)
    if not path then return false end
    local ok,result=pcall(f.SetFont,f,path,size,"")
    return ok and readable(result) and result
end
local probe
function P:InitLanguage()
    self.fontFallback=nil
    local client=GetLocale and GetLocale() or "enUS"
    local ui=index[self.db.language] and self.db.language or (index[client] and client or "enUS")
    self.font=self.media.."BarlowCondensed-Bold.ttf"
    if files[ui] then
        if not probe and UIParent and UIParent.CreateFontString then
            probe=UIParent:CreateFontString(nil,"OVERLAY","GameFontNormal")
        end
        if probe and setFont(probe,files[ui],14) then self.font=files[ui]
        elseif client==ui and STANDARD_TEXT_FONT then self.font=STANDARD_TEXT_FONT
        else
            self.fontFallback=ui
            ui="enUS"
        end
    end
    self.uiLocale=ui
    callLocale=compatible[ui] or ui
    self.locale=callLocale
    self.PhoneFont=files[ui] and self.font or STANDARD_TEXT_FONT or self.font
    if self.fontFallback then self:Print("Language font unavailable. Using English.") end
end

local function measure(f,method)
    if not method then return end
    local ok,v=pcall(method,f)
    if ok and readable(v) and type(v)=="number" and v>0 then return v end
end

function P.PhoneTextFont(text,font)
    if readable(text) and type(text)=="string" then
        if text:find("[\234-\237][\128-\191][\128-\191]") then font=files.koKR
        elseif text:find("[\228-\233][\128-\191][\128-\191]") then
            font=P.uiLocale=="zhTW" and files.zhTW or files.zhCN
        elseif text:find("[\208-\211][\128-\191]") then font=files.ruRU end
    end
    return font or P.PhoneFont or STANDARD_TEXT_FONT or P.font
end

-- Pooled phone rows can change scripts, dimensions, wrapping and size on each draw.
-- Use the client's bounds. Never clip a UTF-8 byte sequence or edit the underlying value.
function P.FitPhone(f,value,size,raw,font)
    local text=readable(value) and value or ""
    -- On-screen typing keys share letters with compact stats and time units.
    if not raw and type(text)=="string" and #text>1 then text=P.L(text) end
    local fallback=P.PhoneFont or STANDARD_TEXT_FONT or P.font
    font=P.PhoneTextFont(text,font)
    size=size or 16
    local width,height=measure(f,f.GetWidth),measure(f,f.GetHeight)
    local min=math.min(size,files[P.uiLocale] and 12 or 11)
    local n=size
    if f.SetNonSpaceWrap then f:SetNonSpaceWrap(true) end
    if not setFont(f,font,size) then
        font=fallback
        if not setFont(f,font,size) then font=STANDARD_TEXT_FONT setFont(f,font,size) end
    end
    f:SetWordWrap(true)
    f:SetText(text)
    if text=="" or not width or not height then return n end
    while true do
        local tall=measure(f,f.GetStringHeight)
        local wide=measure(f,f.GetUnboundedStringWidth)
        local lines=math.max(1,math.floor(height/(n*1.12)))
        local overflow=tall and tall>height+.25 or wide and wide>width+.25 and
            (lines==1 or not tall and wide>lines*width)
        if f.IsTruncated then
            local ok,cut=pcall(f.IsTruncated,f)
            overflow=overflow or ok and readable(cut) and cut
        end
        if not overflow or n<=min then return n,not not overflow end
        local nextSize=n-1
        if wide and lines==1 and height<2*min*1.12 then
            nextSize=math.min(nextSize,math.floor(n*width/wide))
        end
        n=math.max(min,nextSize)
        if not setFont(f,font,n) then return n,true end
    end
end

-- Settings and the compact panel share one per-character choice. Changing
-- language never reloads the client, edits chat templates or clears a draft.
function P.RegisterLanguagePage(F)
    F:Register("language",function(self)
        self:Title("Language",function() self:Open("settings") end)
        self:Text(8,6,360,40,"Choose a language",17,self.dim,"CENTER")
        local function choice(i,x,y,w)
            local code=P.uiLanguages[i]
            local selected=P.db.language==code
            local name=P.L(P.uiLanguageNames[i] or "Automatic")
            if code then name=name.."  ("..code..")" end
            self:Button(x,y,w,54,name,function()
                P.db.language=code
                if P.config and P.config:IsShown() then P:RefreshConfig() end
                self:Refresh()
            end,selected and "105bab" or self.card,selected and "ffffff" or self.fg,16,true)
        end
        choice(0,8,52,360)
        for i=1,#P.uiLanguages do
            choice(i,8+((i-1)%2)*184,114+math.floor((i-1)/2)*62,176)
        end
        self:Box(8,496,360,132,self.card)
        self:Text(18,500,340,38,P.L("Current language").."  /  "..P.uiLocale,16,self.fg,"CENTER",true)
        self:Text(18,539,340,36,P.L("Chat templates").."  /  "..P.locale,15,self.dim,"CENTER",true)
        local pending=P.db.language or (GetLocale and GetLocale())
        local note=P.fontFallback and P.fontFallback==pending and "Language font unavailable. Using English."
            or "Run /reload to apply."
        self:Text(18,575,340,48,note,14,self.dim,"CENTER")
    end)
end

-- Work with each font's actual advance. Reset the base size on shorter values.
function P.Fit(f,value,raw)
    local s=value or ""
    if not raw then s=P.L(s) end
    if f.pfLast==s and f.pfLastSize==f.pfSize and f.pfWidth==f:GetWidth() and f:GetText()==s then return end
    f.pfLast=s
    f.pfLastSize=f.pfSize
    local width=f:GetWidth()
    f.pfWidth=width
    local size=f.pfSize
    if size and f.pfSmall then f:SetFont(f.pfFont,size,"") f.pfSmall=nil end
    f:SetText(s)
    if s=="" or not size or not width or width<1 or not f.GetUnboundedStringWidth then return end
    local w=f:GetUnboundedStringWidth()
    if not w or w<=width then return end
    local min=math.min(10,size)
    local n=math.max(min,math.floor(size*width/w))
    while n>=min do
        f:SetFont(f.pfFont,n,"")
        f.pfSmall=true
        if f:GetUnboundedStringWidth()<=width then break end
        n=n-1
    end
end

P.RegisterTranslations{
    ["SCREEN EDGE"]={"BORDS","BORDES","У КРАЯ","AM RAND","屏幕边缘","화면 가장자리"},
    ["Slide the tab along the edge."]={"Glisse l’onglet le long du bord.","Desliza la pestaña por el borde.","Двигай вкладку вдоль края.","Zieh den Reiter am Rand entlang.","沿边缘拖动标签。","탭을 화면 가장자리를 따라 옮기세요."},
    ["YOUR WORDS"]={"TES MOTS","TU ESTILO","СВОЙ ТЕКСТ","DEIN TEXT","自定义消息","내 메시지"},
    ["Write your own calls in Settings."]={"Adapte tes appels dans les options.","Edita tus avisos en Ajustes.","Измени сигналы в настройках.","Passe deine Meldungen an.","在设置中编辑喊话。","설정에서 알림을 수정하세요."},
    ["Unlock the report to move or resize."]={"Déverrouille et ajuste le bilan.","Desbloquea y ajusta el informe.","Сними замок и настрой отчёт.","Bericht entsperren und anpassen.","解锁后可移动战报或调整大小。","잠금을 풀고 위치와 크기를 조절하세요."},
    ["Click to expand. Drag up or down."]={"Clique pour ouvrir. Glisse verticalement.","Clic para abrir. Arrastra en vertical.","Щёлкни для открытия. Тяни по вертикали.","Klicken zum Öffnen. Vertikal ziehen.","点击展开，上下拖动。","클릭해서 펼치고 위아래로 드래그하세요."},
    ["Change language after /reload"]={"Changer de langue après /reload","Cambiar idioma tras /reload","Смена языка после /reload","Sprache ändern mit /reload","/reload 后切换语言","/reload 후 언어 변경"},
    ["Language after /reload"]={"Langue après /reload","Idioma tras /reload","Язык после /reload","Sprache nach /reload","语言（/reload 后生效）","/reload 후 언어"},
}
