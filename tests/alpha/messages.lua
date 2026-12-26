-- Exercise the real editor, localized defaults, practice and one mock chat sink.
local ui = ...
local press = ui.press
PingfistWelcomeDB = {version=P.version}
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
assert(P.locale=="enUS" and not P.messages)
local function chooseLocale(code)
    P.db.language = code
    P:InitLanguage()
    assert(P.locale==code)
    P:RefreshMessages()
end

P:Config()
press(P.config.editor)
local f = P.messages
assert(f:IsVisible() and not P.config:IsVisible() and f.id=="inc")
assert(f.input:GetText()==P.defaultMessages.inc)
assert(f.preview:GetText()=="Farm - 3–5 incoming!")
local frameCount = #ui.frames
SlashCmdList.PINGFIST(" messages ")
assert(P.messages==f and #ui.frames==frameCount)
for _,resolution in ipairs({{720,480},{1024,600},{1920,1080},{3840,2160}}) do
    UIParent:SetSize(unpack(resolution))
    fire("DISPLAY_SIZE_CHANGED")
    assert(f:GetScale()*f.width<resolution[1] and f:GetScale()*f.height<resolution[2])
end

-- Every dispatched variant has exactly one editor entry in all seven languages.
-- Even an untouched entry must pass the same checks as a player's custom text.
for _,locale in ipairs(P.languages) do
    chooseLocale(locale)
    local seen,count = {},0
    for _,tab in ipairs(f.tabs) do
        press(tab)
        for _,b in ipairs(f.rows) do
            if b:IsVisible() then
                press(b)
                local id,line,sample = f.id,f.input:GetText(),f.preview:GetText()
                assert(not seen[id] and line==P:MessageTemplate(id) and f.valid, locale.." / "..id)
                assert((line==P.defaultMessages[id])==(locale=="enUS"), "Unexpected fallback "..locale.." / "..id)
                assert(#sample>0 and #sample<=255 and not sample:find("[{}|]"))
                assert(P:SetMessage(id,line))
                assert(not P.db.messages[locale][id], "Default must not shadow future localization")
                seen[id],count=true,count+1
            end
        end
    end
    for key in pairs(P.defaultMessages) do assert(seen[key],key) end
    assert(count==25)
end
assert(#ui.sends==0 and P:Budget()==2)
chooseLocale("enUS")
press(f.tabs[1])
press(f.rows[2])
local custom = "{site}! Need {support} vs {count} (100% sure)"
f.input:SetText(custom)
assert(f.valid and f.state:GetText()=="Unsaved")
assert(f.preview:GetText()=="Farm! Need 2 vs 3–5 (100% sure)")
assert(P:Describe("inc",5,"3-5",2)=="Farm - 3–5 incoming, send 2!")
press(f.rows[1])
press(f.rows[2])
assert(f.input:GetText()==custom, "Changing rows lost draft")
press(f.save)
assert(f.state:GetText()=="Saved" and PingfistDB.messages.enUS.reinforce==custom)
assert(P:Describe("inc",5,12,2)=="Farm! Need 2 vs 12 (100% sure)")
assert(P:Describe("inc",5,12)=="Farm - 12 incoming!")
assert(not P:Describe("inc",5,0,2) and not P:Describe("inc",5,2,"3-5"))
press(f.reset)
assert(f.input:GetText()==P.defaultMessages.reinforce and P:MessageTemplate("reinforce")==custom)
press(f.revert)
assert(f.input:GetText()==custom)
press(f.reset)
f.input:run("OnEnterPressed")
assert(not P.db.messages.enUS.reinforce and P:MessageTemplate("reinforce")==P.defaultMessages.reinforce)

-- Missing, repeated and unsupported fields fail closed. Unknown saved data
-- cannot supply a template or change quota, channel or active match state.
press(f.rows[1])
local old = P:MessageTemplate("inc")
for _,line in ipairs({
    "{site}", "{site}{site}{count}", "{{site}} {count}", "{Site}{count}",
    "{site} {count} {target}", "{site} {count} {support}", "{site}{count} }",
    "{site} {count}"..("a"):rep(230), "{site} \n{count}", "{site} |cffff0000{count}|r",
}) do
    f.input:SetText(line)
    press(f.save)
    assert(not f.valid and P:MessageTemplate("inc")==old)
end
f.input:SetText("Watch ")
press(f.tokens[1])
press(f.tokens[2])
assert(f.valid and f.preview:GetText()=="Watch Farm3–5")
press(f.tokens[1])
assert(f.valid, "Inserting the same field twice must not duplicate it")
press(f.revert)
assert(f.rows[2].incoming:IsShown())
press(f.tabs[5])
assert(not f.rows[2].incoming:IsShown())
assert(f.id=="heal" and not f.tokens[1]:IsVisible())
for _,line in ipairs({
    "", "  ", "　", "\t","  /say hey", "|Tfoo:12|t", "|Hitem:3|hitem|h", "x\rx",
    "x\0x", "x\226\128\168x", "x\226\128\174x", "\239\187\191", "\192\175",
    "\245\128\128\128", "\237\160\128", "\226\128", "hello {position}", "{rt1}",
    "\226\128\175", "\226\128\175/say hi", "\225\154\128", "\226\129\159", "\216\156", "\194\173",
    ("x"):rep(256), ("好"):rep(86),
}) do
    f.input:SetText(line)
    f.input:run("OnEnterPressed")
    assert(not f.valid and not P.db.messages.enUS.heal)
end
press(f.revert)
assert(not P:SetMessage("heal",42) and not P:SetMessage("other","Hello"))
assert(P:SetMessage("heal",("好"):rep(85)))
assert(#P:Describe("heal")==255)
P.db.messages.enUS.heal = "|Tbad|t"
assert(P:Describe("heal")==P.defaultMessages.heal)
P.db.messages.enUS = 4
assert(P:Describe("heal")==P.defaultMessages.heal)
P.db.messages = "bad"
assert(P:SetMessage("heal","Patch me up!"))
P:RefreshMessages()
assert(f.input:GetText()=="Patch me up!")
chooseLocale("frFR")
assert(f.input:GetText()~=P.defaultMessages.heal)
assert(P:Describe("inc",5,4):find("Ferme",1,true))
local _,reason=P:Describe("inc",5,0)
assert(reason==P.L("Choose a range or 1–15 enemies."))
f.input:SetText("Un petit soin ?")
press(f.save)
assert(P:Describe("heal")=="Un petit soin ?")
chooseLocale("enUS")
assert(P:Describe("heal")=="Patch me up!")
P:LoadDB()
assert(P:Describe("heal")=="Patch me up!" and P.db.messages.frFR.heal=="Un petit soin ?")
local original=PingfistDB
PingfistDB={}
P:LoadDB()
assert(P:Describe("heal")==P.defaultMessages.heal)
PingfistDB=original
P:LoadDB()

-- Closing and combat release keyboard focus, and never save a draft.
f.input:SetFocus()
f.input:SetText("Draft")
fire("PLAYER_REGEN_DISABLED")
assert(not f:IsVisible() and not f.input.focused and P:Describe("heal")=="Patch me up!")
P:OpenMessages()
assert(f.input:GetText()=="Draft")
press(f.revert)
press(f.settings)
assert(P.config:IsVisible() and not f:IsVisible())
P:OpenMessages()
press(f.close)
assert(not f:IsVisible() and #ui.sends==0 and P:Budget()==2)

-- Both sides can customize even the two originally shared openers.
for _,code in ipairs(P.order) do
    P.demo = code
    for _,side in ipairs({"A","H"}) do
        P.horde = side=="H"
        assert(P:SetMessage(code..side,"Start "..code..side))
        assert(P:Describe("opening")=="Start "..code..side)
    end
end
P.demo="WSG"
P.horde=false
assert(P:SetMessage("efc","Enemy {position}!"))
assert(P:SetMessage("ffc","Ally {position}!"))
assert(P:Describe("efc",2)=="Enemy in their tunnel!")
assert(P:Describe("ffc",9)=="Ally on our ramp!")
assert(P:SetMessage("intercept","Catch the enemy carrier!"))
assert(P:Describe("push")=="Catch the enemy carrier!")
assert(P:SetMessage("dispel","Dispel me!"))
assert(P:SetMessage("reinforce",custom))
P.demo="AB"
local ok,text,route=P:Call("inc",5,"5-10",4)
assert(ok and text=="Farm! Need 4 vs 5–10 (100% sure)" and route=="PREVIEW")
assert(P:Call("dispel") and not P:Call("heal") and #ui.sends==0)

-- Real routing still requires a valid phase and preserves separate quotas.
P.demo=nil
local phase=1
C_PvP={GetActiveMatchState=function() return phase end}
live=true
fire("PLAYER_ENTERING_WORLD")
assert(P.mapCode=="AB" and P:Budget()==2 and not P:Call("heal"))
assert(P:Call("opening") and ui.sends[1]=="INSTANCE_CHAT:Start ABA")
phase=3
assert(not P:Call("opening") and P:Call("heal") and ui.sends[2]=="SAY:Patch me up!")
assert(not P:Call("dispel") and P:Budget()==0)
P:OpenMessages()
press(f.save)
press(f.close)
assert(P:Budget()==0 and #ui.sends==2)
advance(5.1)
assert(P:Call("dispel") and ui.sends[3]=="SAY:Dispel me!")
assert(P:Call("inc",5,12,2) and ui.sends[4]=="INSTANCE_CHAT:Farm! Need 2 vs 12 (100% sure)")
local function held(button,between)
    local before=#ui.sends
    button:run("OnMouseDown","LeftButton")
    between()
    button:run("OnMouseUp","LeftButton")
    button:run("OnClick","LeftButton")
    assert(#ui.sends==before)
end
advance(5.1)
P:Open()
local help=P.board.row[2]
assert(help.action=="help")
held(help,function() P:OpenMessages() press(P.messages.close) end)
held(help,function() Pingfist_Toggle() Pingfist_Toggle() end)
held(help,function() assert(P:SetMessage("help","Support {site}!")) end)
assert(P:Budget()==2)
wsg=true
fire("PLAYER_ENTERING_WORLD")
advance(5.1)
assert(not P:Call("efc",2))
P:OpenMessages()
press(f.close)
assert(not P:Call("efc",2) and #ui.sends==4)
assert(P:Call("efc",2) and ui.sends[5]=="INSTANCE_CHAT:Enemy in their tunnel!")
local push=P.board.row[1]
assert(P:SetMessage("offense","Take middle"))
push:run("OnEnter")
assert(GameTooltip.text=="Take middle",GameTooltip.text)
held(push,function() fire("CHAT_MSG_BG_SYSTEM_ALLIANCE","The Alliance flag was picked up by Enemy!") end)
assert(GameTooltip.text=="Catch the enemy carrier!",GameTooltip.text)
push:run("OnLeave")
P:Config()
held(P.config.tune,function() fire("CHAT_MSG_BG_SYSTEM_ALLIANCE","The Alliance flag was dropped by Enemy!") end)
assert(P.config:IsVisible() and P.config.tuneBox:IsVisible())
press(P.config.tune)
press(P.config.editor)
press(f.tabs[5])
f.input:SetText("Good save!")
held(f.save,function() fire("CHAT_MSG_BG_SYSTEM_ALLIANCE","The Alliance flag was picked up by Enemy!") end)
assert(P:MessageTemplate("heal")=="Good save!")
press(f.close)
P.teamKnown=false
assert(not P:Describe("opening") and not P:Describe("ffc",2))
assert(#ui.sends==5 and P:Budget()==1)
print("Messages: 25 calls x 7 languages, draft/reset, validation, character scope, preview and live routing OK")
