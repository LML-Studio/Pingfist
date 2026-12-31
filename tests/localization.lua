-- Synthetic, isolated clients. The fixture checks geometry and state, not native rendering.
local aliases={esMX="esES",enGB="enUS",itIT="enUS",ptBR="enUS",zhTW="enUS"}
local codes={"enUS","enGB","frFR","deDE","esES","esMX","itIT","ptBR","ruRU","koKR","zhCN","zhTW"}
local script={ruRU="FRIZQT___CYR.TTF",zhCN="ARKai_T.ttf",zhTW="bLEI00D.ttf",koKR="2002.ttf"}
local function boot(code,choice,broken)
    local e=setmetatable({},{__index=_G})
    e._G=e
    local function load(path) return setfenv(assert(loadfile(path)),e) end
    local ui=load("tests/alpha/wow.lua")()
    e.GetLocale=function() return code end
    e.STANDARD_TEXT_FONT="client.ttf"
    if broken then
        local api=getmetatable(e.UIParent).__index
        local normal=api.SetFont
        function api:SetFont(path,...)
            if path:find(broken,1,true) then error("missing optional font") end
            return normal(self,path,...)
        end
    end
    local loaded
    for line in io.lines("iPeel/iPeel.toc") do
        local name=line:match("^(%w+%.lua)")
        if name then
            if name=="PhoneLocales.lua" then loaded=true end
            if name=="Core.lua" then assert(loaded,"Load PhoneLocales before Core") end
            load("iPeel/"..name)("iPeel",e.P)
        end
    end
    e.PingfistDB={language=choice,messages={enUS={help="{site} - Play"},frFR={help="{site} - Settings"}}}
    e.fire("PLAYER_LOGIN")
    e.fire("PLAYER_ENTERING_WORLD")
    e.advance(4)
    return e.P,ui,e
end
local function spec(s)
    local parts={}
    for token in s:gsub("%%%%",""):gmatch("%%[%d.]*[dsf]") do parts[#parts+1]=token end
    return table.concat(parts," ")
end
local function verify(key,values,n)
    assert(#values==n,key)
    for i=1,n do
        local v=values[i]
        assert(type(v)=="string" and #v>0 and spec(key)==spec(v),key.." / "..tostring(v))
        assert(not v:find(string.char(226,128,148),1,true),key)
    end
end
local function tables(P)
    local compact,phone=0,0
    for k,v in pairs(P.translations) do
        verify(k,v,6)
        verify(k,assert(P.extraStrings[k],k),3)
        compact=compact+1
    end
    for k,v in pairs(P.extraStrings) do assert(P.translations[k],k) end
    for k,v in pairs(P.phoneStrings) do
        assert(not P.translations[k],"Shadowed compact key "..k)
        verify(k,v,9)
        phone=phone+1
    end
    for _,region in pairs(P.regional) do
        for k,v in pairs(region) do verify(k,{v},1) end
    end
    assert(compact>=713 and phone>=787)
    print(("PASS %d compact and %d phone keys, regional overrides, format strings"):format(compact,phone))
end
local function distinct(a,b)
    local x,y=a.point[4],-a.point[5]
    local u,v=b.point[4],-b.point[5]
    return x+a.width<=u or u+b.width<=x or y+a.height<=v or v+b.height<=y
end
local function menu(buttons,n,w,h)
    for i=1,n do
        local b=buttons[i]
        local x,y=b.point[4],-b.point[5]
        assert(x>=0 and y>=0 and x+b.width<=w and y+b.height<=h)
        assert((b.caption or b.title).align=="CENTER")
        for j=1,i-1 do assert(distinct(b,buttons[j]),"overlapping language choices") end
    end
end
local function check(code)
    local P,ui,e=boot(code)
    local F=P.Phone
    assert(P.uiLocale==code and P.locale==(aliases[code] or code) and not P.db.language,code)
    assert(#P.uiLanguages==12 and #P.uiLanguageNames==12 and #P.languages==7)
    if script[code] then assert(P.PhoneFont:find(script[code],1,true)) end
    if code=="enUS" then tables(P) end
    if code=="enGB" then assert(P.L("Honor/h")=="Honour/h") end
    if code=="esMX" then assert(P.L("Settings")=="Configuración" and P.L("Clock")=="Reloj") end
    if code=="esES" then assert(P.L("Settings")=="Ajustes") end
    for _,key in ipairs({"Settings","Choose a language","Music help","WoW music volume","Play queue",
        "Clock","Import photos","Hide my profile","Delete team calls","Shield: custom field"}) do
        if key=="Shield: custom field" then assert(P.L(key)==key)
        elseif code~="enUS" and code~="enGB" then assert(P.L(key)~=key,code.." / "..key) end
    end
    assert(P.L("SpotiFight")=="SpotiFight" and P.L("KekTok")=="KekTok")
    assert(P.L("%d this life"):format(12):find("12",1,true))
    assert(P:CallLocation("AB",5)==P.CallL("Farm"))
    assert(P:NodeName(5)==P.L("Farm"))
    if P.locale=="enUS" then assert(P:Describe("help",5)=="Farm - Play") end
    local f=F:Text(5,5,150,30,"Settings",17,nil,"CENTER",true)
    assert(f:GetText()=="Settings" and f.align=="CENTER")
    assert(F:Button(5,50,33,42,"s",nil,nil,nil,18).caption:GetText()=="s")
    local restricted,old={},e.issecretvalue
    e.issecretvalue=function(v) return v==restricted end
    P.FitPhone(f,restricted,17,true)
    assert(f:GetText()=="")
    e.issecretvalue=old
    P.FitPhone(f,"Settings",17)
    assert(f:GetText()==P.L("Settings") and f.align=="CENTER")
    P.FitPhone(f,string.rep("W",80),20,true)
    assert(f.fs<20)
    P.FitPhone(f,"X",20,true)
    assert(f.fs==20 and f.wrap)
    f.GetStringHeight=function(self) return self.fs>14 and 42 or 26 end
    f.IsTruncated=function(self) return self.fs>13 end
    f.GetUnboundedStringWidth=function() return 225 end
    f:SetSize(150,38)
    local size,cut=P.FitPhone(f,"Two short lines",18,true)
    assert(size==13 and not cut and f.align=="CENTER")
    f.GetStringHeight,f.IsTruncated,f.GetUnboundedStringWidth=nil,nil,nil
    local input=F:Input(4,54,260,36,"Settings",100,nil,"Search")
    assert(input:GetText()=="Settings" and input.hint:GetText()==P.L("Search"))
    for _,app in ipairs({"settings","music","clock","contacts","media","stats","photos","reputation","match","partner"}) do
        F:Open(app)
        assert(F.app==app,app)
        if app=="music" then
            assert(F.bar.title:GetText()=="SpotiFight")
            local visible={}
            for i=1,F.pool.Text.used do visible[F.pool.Text[i]:GetText()]=true end
            for _,key in ipairs({"Library","Queue","Settings","Music help"}) do assert(visible[P.L(key)],key) end
            local help
            for i=1,F.pool.Button.used do
                local b=F.pool.Button[i]
                if b.point[4]==317 and b.point[5]==-7 then help=b end
            end
            assert(help,"SpotiFight import help")
            ui.press(help)
            local source="Close WoW. In SpotiFight Studio, drop WAV, MP3, Ogg or MIDI files into Chill, Battle, Dungeon or Fanfare. Double-click Import in that folder. Choose _forever_, confirm and relaunch WoW."
            local translated=P.L(source)
            assert((translated==source)==(code=="enUS" or code=="enGB"),code)
            local shown=false
            for i=1,F.pool.Text.used do
                if F.pool.Text[i]:GetText()==translated then shown=true end
            end
            assert(shown,code.." / import instructions")
            for _,term in ipairs({"WoW","SpotiFight Studio","WAV","MP3","Ogg","MIDI","Chill","Battle","Dungeon","Fanfare","Import","_forever_"}) do
                assert(translated:find(term,1,true),code.." / "..term)
            end
        end
        if app=="clock" then assert(F.bar.title:GetText()==P.L("Clock")) end
    end
    e.SlashCmdList.PINGFIST("language")
    assert(F.app=="language" and F.bar.title:GetText()==P.L("Language"))
    local buttons=F.pool.Button
    assert(buttons.used==13)
    menu(buttons,13,376,640)
    local picker
    for i,locale in ipairs(P.uiLanguages) do
        if locale==code then picker=i+1 end
        assert(buttons[i+1].caption:GetText():find(locale,1,true))
    end
    ui.press(buttons[3])
    assert(P.db.language=="frFR" and P.uiLocale==code)
    ui.press(buttons[picker])
    assert(P.db.language==code)
    e.GetLocale=function() return "unknown" end
    P:InitLanguage()
    assert(P.uiLocale==code)
    ui.press(buttons[1])
    assert(P.db.language==nil)
    P:InitLanguage()
    assert(P.uiLocale=="enUS")
    P:Config()
    ui.press(P.config.language)
    local choices=P.config.choices
    assert(#choices==13)
    local parent=choices[1]:GetParent()
    menu(choices,#choices,parent:GetWidth(),parent:GetHeight())
    ui.press(choices[picker])
    assert(P.db.language==code and P.uiLocale=="enUS")
    assert(P.db.messages.enUS.help=="{site} - Play" and P.db.messages.frFR.help=="{site} - Settings")
    assert(#ui.sends==0)
end
for _,code in ipairs(codes) do check(code) end
for code,file in pairs(script) do
    local P=boot("enUS",code,file)
    assert(P.uiLocale=="enUS" and P.fontFallback==code and P.db.language==code)
    P=boot(code,nil,file)
    assert(P.uiLocale==code and P.PhoneFont=="client.ttf")
end
print("PASS 12 automatic and manual languages, both pickers, raw text, chat isolation and font fallback")
