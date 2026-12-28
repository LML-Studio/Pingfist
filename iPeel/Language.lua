local _,P=...
-- English source strings are stable keys. Do not translate IDs, channels or saved data.
P.languages={"enUS","frFR","esES","ruRU","deDE","zhCN","koKR"}
P.languageNames={"English","French","Spanish","Russian","German","Chinese","Korean"}
local index={}
for i,code in ipairs(P.languages) do index[code]=i-1 end
local strings={}
P.translations=strings
P.locale="enUS"
function P.RegisterTranslations(rows)
    for key,entries in pairs(rows) do strings[key]=entries end
end
function P.L(key)
    local row=strings[key]
    return row and row[index[P.locale]] or key
end
local files={ruRU="Fonts\\FRIZQT___CYR.TTF",zhCN="Fonts\\ARKai_T.ttf",koKR="Fonts\\2002.ttf"}
function P:InitLanguage()
    self.fontFallback=nil
    local client=GetLocale and GetLocale() or "enUS"
    if client=="esMX" then client="esES" end
    if not index[self.db.language] then self.db.language=nil end
    self.locale=self.db.language or (index[client] and client or "enUS")
    self.font=self.media.."BarlowCondensed-Bold.ttf"
    if files[self.locale] then
        local probe=UIParent:CreateFontString(nil,"OVERLAY","GameFontNormal")
        if probe:SetFont(files[self.locale],14,"") then self.font=files[self.locale]
        elseif client==self.locale then self.font=STANDARD_TEXT_FONT
        else
            self.fontFallback=self.locale
            self.locale="enUS"
            self:Print("Language font unavailable. Using English.")
        end
    end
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
