local ui,code=...
local selected=({esMX="esES",itIT="enUS",enGB="enUS",ptBR="enUS",zhTW="enUS"})[code] or code
fire("PLAYER_LOGIN")
assert(P.uiLocale==code,code.." interface language")
assert(P.locale==selected,code)
local function spec(s)
    local parts={}
    for v in s:gsub("%%%%",""):gmatch("%%[%d.]*([dsf])") do parts[#parts+1]=v end
    return table.concat(parts)
end
for key,values in pairs(P.translations) do
    assert(#values==6,key)
    for _,v in ipairs(values) do
        assert(type(v)=="string" and #v>0 and spec(v)==spec(key),key.." / "..v)
    end
end
P:ShowGuide(true,true)
assert(P.guide:IsShown())
P.guide:Hide()
for _,map in ipairs(P.order) do
    P:Preview(map)
    ui.press(P.board.index)
    local labels={}
    for i in ipairs(P.nodes[map]) do
        local row=P.field.rows[i]
        local name=row.title:GetText():gsub("^> *","")
        assert(row:IsVisible() and not labels[name] and #name>0,code.." / "..map.." / "..name)
        labels[name]=true
    end
    ui.press(P.field.close)
    ui.press(P.board.scoreDetails)
    assert(P.readings:IsVisible())
    ui.press(P.readings.close)
    for i,b in ipairs(P.board.maps[map].points) do
        P:Choose(i)
        for _,state in ipairs({"allied","enemy","fight","neutral","unknown"}) do
            local old=P.Control
            P.Control=function() return state end
            local tip=b.tip(b)
            if map=="DS" and i==5 then
                assert(tip==P:Describe("mid",5))
            elseif map~="WSG" then
                local owner=P.L(state:gsub("^%l",string.upper))
                assert(tip==P:NodeName(i).."  /  "..owner.."  /  "..P.L("Select"),tip)
            end
            P.Control=old
        end
        b:run("OnEnter")
        b:run("OnLeave")
    end
end
SlashCmdList.PINGFIST("stats demo")
for _,id in ipairs({"session","best","rep","rank","board"}) do ui.press(P.lobby.tabs[id]) advance(.6) end
P.lobby:Hide()
SlashCmdList.PINGFIST("messages")
assert(P.messages:IsVisible() and P.messages.locale==selected)
P:Config()
ui.press(P.config.language)
ui.press(P.config.choices[3])
assert(P.db.language=="frFR" and P.locale==selected)
P:InitLanguage()
assert(P.locale=="frFR")
ui.press(P.config.language)
ui.press(P.config.choices[1])
P:InitLanguage()
assert(P.locale==selected and P.uiLocale==code and P.db.language==nil)
if code=="enUS" then
    local new=P.label(UIParent,"",0,0,42,20,17)
    P.Fit(new,"Fits much later")
    assert(new.fs==10)
    P.Fit(new,"OK")
    assert(new.fs==17)
    P.db.language="zhCN"
    local make=UIParent.CreateFontString
    UIParent.CreateFontString=function() return {SetFont=function() return false end} end
    P:InitLanguage()
    assert(P.locale=="enUS")
    UIParent.CreateFontString=make
    P:RefreshConfig()
    assert(P.config.language.title:GetText()=="Chinese  /  English active")
end
assert(#ui.sends==0)
print("PASS language "..code.." -> "..selected..", maps, states, editor and report")
