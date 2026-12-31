-- Lua 5.1. Two local fixtures, no game, camera, screenshot files or audio devices.
-- utilities.lua covers the clock, combat recovery, timeout and six-entry cap.
assert(_VERSION=="Lua 5.1")
local function boot(photos,theme)
    local env=setmetatable({},{__index=_G})
    env._G=env
    local ui=setfenv(assert(loadfile("tests/alpha/wow.lua")),env)()
    env.C_Timer.After=env.C_Timer.NewTimer
    local p=env.P
    local function load(name)
        setfenv(assert(loadfile("iPeel/"..name..".lua")),env)("iPeel",p)
    end
    load("Language")
    load("Core")
    p.db={phone={startup=false,theme=theme},sound=true,hudEnabled=true,reduce=true}
    load("Phone")
    p.LocalPhotos=photos
    load("Camera")
    local phone=p.Phone
    phone:Register("home",function() end)
    phone:Start()
    return env,ui,phone
end
local function find(f,kind,label)
    local pool=f.pool[kind]
    for i=1,pool and pool.used or 0 do
        local obj=pool[i]
        if obj:IsVisible() and (obj.caption or obj):GetText()==label then return obj end
    end
end
local function button(f,label)
    local b=find(f,"Button",label)
    assert(b,f.app.." is missing "..label)
    return b
end
local function bounds(f)
    for i=1,f.pool.Button.used do
        local b=f.pool.Button[i]
        local x,y=b.point[4],-b.point[5]
        assert(x>=0 and y>=0 and x+b.width<=376 and y+b.height<=640,
            f.app.." control outside the body: "..b.caption:GetText())
    end
end
local function luminance(color)
    local function channel(v) return v<=.04045 and v/12.92 or ((v+.055)/1.055)^2.4 end
    return .2126*channel(color[1])+.7152*channel(color[2])+.0722*channel(color[3])
end
do
    -- Open Photos first. Its text color must not depend on having visited Camera.
    local _,ui,f=boot({},"Light")
    f:Open("photos")
    bounds(f)
    local b=button(f,"Open Camera")
    local a,c=luminance(b.caption.color),luminance(b.face.tint)
    assert((math.max(a,c)+.05)/(math.min(a,c)+.05)>=4.5,"Light theme Camera link lacks contrast")
    ui.press(b)
    assert(find(f,"Text","Automatic capture unavailable") and not find(f,"Button","Take photo"))
    ui.press(button(f,"Photos"))
    ui.press(button(f,"Import help"))
    assert(f.app=="importHelp")
    f:Back()
    assert(f.app=="photos" and #ui.sends==0)
end

local newest=string.rep("a",32)
local imports={{key=newest,stamp="13:02:01",ratio=2},{key=string.rep("b",32),stamp="08:05:11",ratio=.6}}
local env,ui,F=boot(imports,"Dusk")
local advance,fire,hud=env.advance,env.fire,env.UIParent
local yaw,calls,hides=0,0,0
function env.FlipCameraYaw(delta) yaw=yaw+delta end
function env.GetCameraZoom() return 6 end
function env.GetUnitSpeed() return 0 end
function env.IsMouselooking() return false end
function env.SetUIVisibility(show)
    if not show then hides=hides+1 end
    hud:SetShown(show)
end
function env.Screenshot()
    assert(not hud:IsShown() and not F.captureOverlay:IsVisible(),"dirty frame")
    calls=calls+1
end
local function tap(label) ui.press(button(F,label)) end
local function key(label)
    local b=button(F,label)
    for i=1,F.pool.Button.used do
        F:Key("NEXT")
        if F.pool.Button[F.current]==b then
            assert(F.focusRing:IsVisible())
            F:Key("USE")
            return
        end
    end
    error("Cannot reach "..label.." with bindings")
end
local function drag(b,dx,dy)
    ui.cursor(300,400)
    b:run("OnMouseDown","LeftButton")
    ui.cursor(300+dx,400+dy)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
end
local function preview()
    local file=env.P.media.."Local\\"..newest..".tga"
    for _,obj in ipairs(ui.frames) do
        if obj:IsVisible() and obj.file==file then return obj end
    end
    error("Missing thumbnail of newest import")
end
local function sounds()
    local result={}
    for _,name in ipairs(ui.audio) do
        if name:find("camerashutter",1,true) then result[#result+1]=name end
    end
    return result
end
local function clean()
    assert(hud:IsShown() and yaw==0 and not (F.captureOverlay and F.captureOverlay:IsVisible()))
end
local function request(angle)
    local n=calls
    key("Take photo")
    assert(not hud:IsShown() and F.captureOverlay:IsVisible() and yaw==angle)
    advance(3.01)
    advance(.25)
    assert(not F.captureOverlay:IsVisible() and calls==n)
    advance(.02)
    assert(calls==n+1 and not hud:IsShown())
end

F:Open("camera")
bounds(F)
preview()
assert(find(F,"Text","Imported"),"thumbnail must be identified as an import")
local shutter=button(F,"Take photo")
assert(shutter.width>=72 and shutter.height>=72)
drag(shutter,0,38)
assert(hides==0,"a drag must not fire the shutter")
shutter:run("OnMouseDown","LeftButton")
F:Refresh()
shutter:run("OnMouseUp","LeftButton")
shutter:run("OnClick","LeftButton")
assert(hides==0,"stale shutter release after refresh")

key("Selfie")
function env.GetBindingKey(action) assert(action=="TOGGLEUI") return "CTRL-F9" end
tap("Take photo")
assert(yaw==180 and F.captureNumber:GetText()=="3")
assert(F.captureOverlay.cancelText:GetText():find("CTRL-F9",1,true))
fire("SCREENSHOT_SUCCEEDED") -- unrelated event before the request
local cancel
for _,obj in ipairs(ui.frames) do
    if obj.kind=="Button" and obj.parent==F.captureOverlay and obj:IsVisible() then cancel=obj end
end
assert(cancel,"No accessible cancel target during the count")
ui.press(cancel)
advance(9)
clean()
assert(calls==0 and #sounds()==0)
function env.GetBindingKey() return "|Tunsafe" end
tap("Take photo")
assert(F.captureOverlay.cancelText:GetText()=="Cancel")
hud:Show()
advance(.05)
clean()
assert(calls==0 and #sounds()==0,"manual visibility must cancel before a request")
env.GetBindingKey=nil
tap("Flip")
request(0)
fire("SCREENSHOT_FAILED")
fire("SCREENSHOT_SUCCEEDED")
clean()
assert(#sounds()==0,"failed requests must stay silent")
local attempts=calls
tap("Take photo")
advance(1)
F:Dock()
advance(4)
clean()
assert(calls==attempts and F.mode=="dock","docking must cancel the countdown")
F:Open("camera")
tap("Take photo")
advance(3.01)
advance(.25)
assert(not F.captureOverlay:IsVisible())
env.P.invited=true
advance(.02)
env.P.invited=nil
clean()
assert(calls==attempts and #sounds()==0,"queue pop on the clean frame must cancel the request")
tap("Photos")
assert(not find(F,"Text","Selfie") and not find(F,"Text","Scenery"),"unconfirmed shot in the log")

tap("Open Camera")
drag(button(F,"Scenery"),-80,1)
F.db.audio=1
request(180)
advance(1.1)
clean()
assert(#sounds()==0,"only the client can confirm a save")
local numHidden=hides
local again=find(F,"Button","Take photo")
if again then ui.press(again) end
assert(hides==numHidden and calls==attempts+1,"double request while awaiting confirmation")
F:Open("photos")
fire("SCREENSHOT_SUCCEEDED")
fire("SCREENSHOT_SUCCEEDED")
assert(#sounds()==1 and sounds()[1]==env.P.media.."camerashutterSoft.ogg")
assert(find(F,"Text","Selfie") and #imports==2 and imports[1].key==newest)
preview()
tap("Open Camera")
preview()
F.db.audio=0
key("Scenery")
local silence=#ui.audio
request(0)
fire("SCREENSHOT_SUCCEEDED")
advance(1.05)
clean()
assert(#ui.audio==silence,"off means silent even on success")
key("Photos")
assert(find(F,"Text","Scenery") and #imports==2)

-- Exercise the gallery and its real hit targets, then reuse every camera button.
for i=1,F.pool.Button.used do
    local b=F.pool.Button[i]
    if b.caption:GetText()=="" and b.swipe then ui.press(b) break end
end
assert(F.app=="photo")
bounds(F)
F:Back()
tap("Open Camera")
local count=F.pool.Button.used
F:Register("probe",function(self)
    for i=1,count do self:Button(4,i*40,100,36,"Plain",function() end) end
end)
F:Open("probe")
for i=1,count do
    local b=F.pool.Button[i]
    assert(not b.swipe and not b.phoneDown and not b:GetScript("OnEnter") and not b:GetScript("OnLeave"))
    assert(b.face:IsVisible() and b.face.file==F.path.."Card.tga")
end
for _,obj in ipairs(ui.frames) do
    if obj:IsVisible() and type(obj.file)=="string" then
        assert(not obj.file:find("Optics.tga",1,true) and not obj.file:find("Local\\",1,true),"camera texture leaked")
    end
end
env.FlipCameraYaw=nil
F:Open("camera")
local selfie=find(F,"Button","Selfie")
if selfie and selfie:IsEnabled() then ui.press(selfie) end
request(0)
fire("SCREENSHOT_SUCCEEDED")
advance(1.05)
clean()
assert(#ui.sends==0)
print("PASS camera controls, private imports, clean capture, delayed confirmation, audio and pool reuse")
