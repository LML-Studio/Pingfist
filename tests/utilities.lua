-- lua5.1 tests/utilities.lua from repository root. Real phone pool and app
-- callbacks, synthetic public API values. No real screenshots or add-ons.
assert(_VERSION=="Lua 5.1")
local host=setmetatable({},{__index=_G})
host._G=host
setfenv(1,host)
local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),host)()
local frame=getmetatable(UIParent).__index
for _,k in ipairs({"SetMovable","SetTextInsets","SetCursorPosition","SetBlendMode","Enable"}) do
    frame[k]=frame[k] or function() end
end
function frame:IsEnabled() return true end
C_Timer.After=C_Timer.NewTimer
local start,offset=GetTime(),0
function time() return 1735689600+math.floor(GetTime()-start+offset) end
function date(form,at) return os.date("!"..form,at or time()) end
function GetServerTime() return time() end
function IsControlKeyDown() return ctrl end
function IsAltKeyDown() return alt end
function GetCurrentRegion() return 1 end
function GetRealmName() return "Test" end
local function load(name)
    setfenv(assert(loadfile("iPeel/"..name..".lua")),host)("iPeel",P)
end
load("Language")
load("Core")
P.db={phone={startup=false,clock={period=-2,alarms={{at="bad"},{at=1500}}}},sound=true,hudEnabled=true,reduce=true}
load("Phone")
local F=P.Phone
function P:EditKO() end
F:Register("home",function() end)
function F:UpdateHome() end
load("Clock")
load("Home")
P.LocalPhotos={{key="abc",stamp="Monday",ratio=2},{key="xyz",stamp="Tuesday",ratio=.8}}
load("Camera")
load("Launchers")
load("FieldCheck")
F:Start()

local function widget(kind,text)
    local p=F.pool[kind]
    if p then
        for i=1,p.used do
            local b=p[i]
            if (b.caption or b):GetText()==text then return b end
        end
    end
end
local function tap(text)
    local b=widget("Button",text)
    assert(b,"Missing "..text)
    ui.press(b)
end
local function enter(text)
    local e=F.pool.EditBox[1]
    assert(e:IsVisible())
    e:SetText(text)
    e:run("OnEnterPressed")
end
local function alert()
    for _,b in ipairs(ui.frames) do
        if b.kind=="Button" and b.line and b:IsVisible() then return b end
    end
end
local function checkText(text)
    assert(widget("Text",text),"Missing "..text)
end
F:Open("clock")
local cfg=F.db.clock
assert(cfg.period==300 and #cfg.alarms==0)
local staleInput=F.pool.EditBox[1]
local staleHandler=staleInput:GetScript("OnEnterPressed")
F:Home()
staleInput:SetText("23:00")
staleHandler(staleInput)
assert(not cfg.due and cfg.period==300,"hidden timer edit")
F:Open("clock")
staleHandler(staleInput)
assert(not cfg.due,"reused timer edit")
for _,n in ipairs({5,10,15,20}) do
    tap(n.." min")
    assert(cfg.period==60*n)
end
for _,s in ipairs({"00:00","99:60","100:00","xx:11","-1:22"}) do enter(s) assert(not cfg.left) end
enter("99:59")
assert(cfg.period==5999 and cfg.due)
tap("Cancel")
enter("00:03")
advance(1)
tap("Pause")
assert(cfg.left==2 and not cfg.due)
advance(3)
tap("Resume")
F:Off()
local baseline=#ui.audio
advance(2)
assert(alert() and not cfg.left and F.mode=="off")
for _=1,12 do advance(1) end
assert(#ui.audio==baseline+6,"alarm pulse bound")
ui.press(alert())
assert(not alert())
F:Open("clock")
tap("Stopwatch")
tap("Start")
advance(1.25)
tap("Lap")
advance(2.25)
tap("Lap")
checkText("00:02.25")
checkText("00:03.50")
tap("Pause")
advance(10)
tap("Resume")
advance(1)
tap("Pause")
checkText("00:04.50")
tap("Reset")
tap("Alarms")
enter("24:00")
assert(#cfg.alarms==0)
enter("00:01")
enter("00:01")
assert(#cfg.alarms==1)
tap("On")
tap("Off")
F:Dock()
F.db.audio=0
baseline=#ui.audio
advance(91)
assert(alert() and #ui.audio==baseline and F.mode=="dock")
ui.press(alert())
offset=offset-90
advance(1)
offset=offset+90
advance(1)
assert(not alert(),"same day replay")
advance(86400)
assert(alert(),"daily reset")
ui.press(alert())
F:Open("clock")
tap("Remove")
assert(#cfg.alarms==0)
-- Recreate only the clock module and its initializer with the persisted state.
tap("Timer")
enter("00:09")
offset=offset+5
F.initializers,F.ticks={},{}
load("Clock")
F.initializers[1](F)
F:Open("clock")
checkText("00:04")
tap("Pause")
offset=offset+10
F.initializers,F.ticks={},{}
load("Clock")
F.initializers[1](F)
F:Open("clock")
checkText("00:04")
tap("Cancel")

local count,turn,blank,raiseError=0,0,0,false
function FlipCameraYaw(deg) turn=turn+deg end
function GetCameraZoom() return 5 end
function GetUnitSpeed() return 0 end
function IsMouselooking() return false end
function SetUIVisibility(shown)
    if shown then UIParent:Show() else UIParent:Hide() blank=blank+1 end
end
function Screenshot()
    assert(not UIParent:IsShown())
    count=count+1
    if raiseError then error("capture failed") end
end
local function prepare()
    tap("Take photo   /   3s")
    assert(not UIParent:IsShown() and F.captureOverlay:IsVisible() and F.captureNumber:GetText()=="3")
    for i=2,0,-1 do advance(1) assert(F.captureNumber:GetText()==tostring(i)) end
    assert(not UIParent:IsShown(),"UI must stay hidden")
    local before=count
    advance(.24)
    assert(not UIParent:IsShown() and count==before,"clean rendered frame required")
end
F:Open("camera")
tap("Take photo   /   3s")
assert(not UIParent:IsShown())
F:CancelCamera()
advance(4)
assert(count==0 and blank==1 and UIParent:IsShown())
P.invited=true
tap("Take photo   /   3s")
advance(4)
assert(blank==1)
P.invited=nil
tap("Selfie")
prepare()
assert(turn==180)
advance(.02)
assert(count==1)
advance(.02)
assert(turn==180 and not UIParent:IsShown())
fire("SCREENSHOT_SUCCEEDED")
fire("SCREENSHOT_SUCCEEDED")
advance(.86)
assert(turn==180 and not UIParent:IsShown())
advance(.14)
assert(turn==0 and UIParent:IsShown())
tap("Photos")
checkText("Selfie")
tap("Import help")
assert(F.app=="importHelp")
F:Back()
assert(F.app=="photos")
ui.press(F.pool.Button[2])
assert(F.app=="photo" and F.pool.Image[1].file:match("abc.tga"))
F.pool.Button[1].swipe(-80,0)
assert(F.pool.Image[1].file:match("xyz.tga"))
tap("Fill screen")
tap("Fit image")
F:Back()
tap("Open Camera")
raiseError=true
prepare()
advance(.02)
assert(count==2 and turn==0 and UIParent:IsShown())
raiseError=false
prepare()
local function recoveryPanel()
    for _,b in ipairs(ui.frames) do
        if not b.parent and b.kind=="Frame" and b.title and b.detail then return b end
    end
end
function GetBindingKey(cmd) assert(cmd=="TOGGLEUI") return "CTRL-F9" end
combat=true
fire("PLAYER_REGEN_DISABLED")
local help=assert(recoveryPanel())
assert(count==2 and not UIParent:IsShown())
assert(help:IsVisible() and not help.mouse and help.title:GetText():find("CTRL-F9",1,true))
advance(.65)
assert(not UIParent:IsShown() and help:IsVisible() and turn==180,"no protected recovery attempts")
UIParent:Show()
advance(.65)
assert(help.title:GetText()=="Camera turn pending")
combat=false
fire("PLAYER_REGEN_ENABLED")
assert(UIParent:IsShown() and turn==0 and not help:IsVisible())
GetBindingKey=nil
prepare()
combat=true
fire("PLAYER_REGEN_DISABLED")
assert(help:IsVisible() and help.title:GetText():find("Toggle UI",1,true))
combat=false
fire("PLAYER_REGEN_ENABLED")
assert(UIParent:IsShown() and turn==0 and not help:IsVisible())
prepare()
advance(.02)
fire("SCREENSHOT_FAILED")
assert(UIParent:IsShown() and turn==0 and count==3)
prepare()
advance(.02)
advance(3)
assert(UIParent:IsShown() and turn==0 and count==4,"timeout recovery")
prepare()
UIParent:Show()
advance(.02)
assert(count==4 and turn==0,"manual restore cancels capture")
prepare()
fire("PLAYER_LEAVING_WORLD")
assert(UIParent:IsShown() and turn==0 and count==4)
local toggle=SetUIVisibility
function SetUIVisibility(show)
    if show then error("restore denied") end
    toggle(show)
end
prepare()
advance(.02)
advance(1.1)
assert(UIParent:IsShown() and turn==0 and count==5,"restore fallback")
fire("SCREENSHOT_SUCCEEDED")
SetUIVisibility=toggle
for i=1,6 do
    prepare()
    advance(.02)
    fire("SCREENSHOT_SUCCEEDED")
    advance(1.01)
end
tap("Photos")
local confirmed=0
for i=1,F.pool.Text.used do
    if F.pool.Text[i]:GetText()=="Selfie" then confirmed=confirmed+1 end
end
assert(confirmed==6,"capture log limit")
tap("Open Camera")
Screenshot=nil
F:Open("camera")
checkText("Automatic capture unavailable")

local loaded={["DBM-Core"]=true,AtlasLootClassic=true,Wuber=true,Other=true,GatherMate2=true}
C_AddOns.IsAddOnLoaded=function(owner) return loaded[owner],loaded[owner] end
C_AddOns.GetAddOnMetadata=function(owner) return "Interface\\Icons\\"..owner end
local calls={}
local function action(x) calls[#calls+1]=x end
DBM={LoadGUI=function() action("dbm") end}
Wuber={UI={Show=function(page) action(page) return true end}}
AtlasLoot={SlashCommands={Run=function(_,key) action("al"..key) end},Addons={
    GetAddon=function(_,name)
        assert(name=="Favourites")
        return {GUI={Toggle=function() action("favorites") end}}
    end
}}
SLASH_GatherMate21="/gathermate"
SlashCmdList.GatherMate2=function(text) assert(text=="") action("gather") end
LibStub={GetLibrary=function(_,kind)
    if kind=="LibDBIcon-1.0" then return {GetButtonList=function()
        return {"Other","Other","DBM","iPeel","|Tunsafe","LeaPlusCustomIcon_Fake"}
    end} end
    error("No unknown broker calls")
end}
local function tile(name)
    local label=assert(widget("Text",name),"No launcher for "..name)
    local p=F.pool.Button
    for i=1,p.used do
        local b=p[i]
        if b.point[4]==label.point[4] and b.point[5]==label.point[5]+64 then return b end
    end
    error("Missing launcher button")
end
F:Open("launchers")
ui.press(tile("DBM"))
ui.press(tile("AtlasLoot"))
ui.press(tile("AtlasLoot"),"RightButton")
shift=true
ui.press(tile("AtlasLoot"))
shift=nil
ui.press(tile("GatherMate2"))
ui.press(tile("Wuber"))
tap("Ride")
tap("Drive")
tap("Back to add-ons")
assert(table.concat(calls,",")=="dbm,al,favorites,aloptions,gather,ride,drive")
ui.press(tile("Other"))
combat=true
ui.press(tile("DBM"))
combat=false
ctrl=true
ui.press(tile("AtlasLoot"))
ctrl=false
loaded["DBM-Core"]=false
ui.press(tile("DBM"))
assert(#calls==7,"combat, unsupported and late unload")
assert(not widget("Text","Details!") and not widget("Button","Find") and not F.bar:IsShown())
assert(#calls==7)
local meter={}
loaded.Details=true
Details={GetInstance=function(_,n) assert(n==1) return meter end,
    OpenOptionsWindow=function(_,arg) assert(arg==meter) action("details") end}
F:Refresh()
ui.press(tile("Details!"))
assert(calls[8]=="details")
Details.OpenOptionsWindow=nil
ui.press(tile("Details!"))
assert(#calls==8 and F.toast.caption:GetText():find("could not open"))
local names={}
for i=1,25 do
    local name="Owner"..(100+i)
    names[i]=name
    loaded[name]=true
end
LibStub={GetLibrary=function() return {GetButtonList=function() return names end} end}
F:Refresh()
assert(F.addonPages==3)
local function desktop()
    for _,key in ipairs({"Call","Map","Messages","Camera"}) do checkText(key) end
    assert(not F.bar:IsShown() and not widget("Button","X"))
end
desktop()
tile("Wuber").swipe(-99,1)
desktop()
tile("Owner109").swipe(-99,1)
desktop()
tile("Owner125").swipe(99,1)
tile("Owner109").swipe(99,1)
tile("Wuber").swipe(99,1)
assert(F.app=="home" and #ui.sends==0)
print("iPeel utilities passed in Lua 5.1: clock, alarms, capture recovery and launchers")

-- Switch views with both an open and a minimized compact exercise.
local env=setmetatable({},{__index=getmetatable(host).__index})
env._G=env
local fixture=setfenv(assert(loadfile("tests/alpha/wow.lua")),env)()
for line in io.lines("iPeel/iPeel.toc") do
    local module=line:match("^(%w+%.lua)")
    if module then setfenv(assert(loadfile("iPeel/"..module)),env)("iPeel",env.P) end
end
env.PingfistDB={phone={startup=false}}
env.fire("PLAYER_LOGIN")
local app=env.P
local phone,panel,report=app.Phone,app.config,app.lobby
app:Config()
assert(phone.active and not panel.practice:IsVisible() and panel.larger:IsVisible())
assert(not panel.testKO:IsVisible() and not panel.alertTest:IsVisible() and not panel.tune:IsVisible())
for _,button in ipairs(panel.practiceButtons) do assert(not button:IsVisible()) end
local scale=phone.db.scale
fixture.press(panel.larger)
assert(phone.db.scale>scale)
app:ShowGuide(true,true)
assert(not app.guide:IsVisible())
app:DemoReport()
assert(not report.fake)
app:ShowLobby()
assert(report:IsVisible() and not report.lab:IsVisible() and not report.add:IsVisible())
for _,minimize in ipairs({false,true}) do
    phone:Switch(false)
    app:Config()
    assert(panel.testKO:IsVisible() and panel.practice:IsVisible() and panel.tune:IsVisible())
    assert(not panel.larger:IsVisible() and panel.practiceButtons[1]:IsVisible())
    app:ShowLobby()
    assert(report.lab:IsVisible())
    fixture.press(report.lab)
    local sample=report.ticker
    assert(report.fake and sample and report.log:IsVisible())
    if minimize then
        fixture.press(report.add)
        fixture.press(report.picker[1])
        fixture.press(report.action)
        assert(report.mini:IsVisible())
    end
    phone:Switch(true)
    assert(not report.fake and not report.demoData and sample.off)
    assert(not report.mini:IsVisible() and not report:IsVisible())
    app:ShowLobby()
    assert(report:IsVisible() and not report.lab:IsVisible() and not report.log:IsVisible())
end
assert(#fixture.sends==0)
print("iPeel report and settings passed: live-only controls, demo cleanup and compact recovery")
