-- Launch the shipped manifest with an ordinary new profile. Fixtures here
-- are private to this process and never enter the game package.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
function api:StartMoving() self.moving=true end
function api:StopMovingOrSizing() self.moving=false end
local phase=0
local now=1800000000
function GetServerTime() return now end
function UnitRace() return "Night Elf","NightElf" end
function UnitSex() return 2 end
function UnitName(unit) return unit=="player" and "Scout" or "Ally" end
function UnitGUID(unit) return unit=="player" and "Player-1-AFAC" or "Player-1-BBBB" end
function UnitIsFriend() return true end
function UnitIsUnit(a,b) return a==b end
function GetNumGroupMembers() return 2 end
function Screenshot() error("no real capture") end
function SetUIVisibility() end
function FlipCameraYaw() end
function GetCameraZoom() return 8 end
function IsMouselooking() return false end
function GetUnitSpeed() return 0 end
function UnitClass() return "Priest","PRIEST" end
function UnitLevel() return 60 end
function GetRealmID() return 7 end
function UnitFullName() return "Scout","Test" end
function GetCurrentRegion() return 1 end
function GetRealmName() return "Test PvP" end
function GetNormalizedRealmName() return "Test" end
function GetBattlefieldArenaFaction() return 1 end
local k=0
C_PvP={GetActiveMatchState=function() return phase end,GetScoreInfoByPlayerGuid=function()
    return {guid=UnitGUID("player"),faction=1,killingBlows=k,deaths=0}
end}
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
local function capture(name) if dumpPhone then dumpPhone(name,ui.frames,P.Phone) end end
fire("PLAYER_LOGIN")
assert(P.Mobility.ready and P.Phone.apps.craft and P.Phone.apps.bank and P.Phone.apps.news,"Missing nested phone applications")
fire("PLAYER_ENTERING_WORLD")
local F=P.Phone
assert(F.active and F.root:IsVisible() and F.cover:IsVisible() and not P.board:IsShown())
assert(F.db.scale==.714 and F.db.dockScale==.714 and not F.woke and not F.buzzAt)
advance(3)
assert(not F.buzzAt and not F.ripple)
assert(F.app=="home" and not F.cover:IsVisible() and not P.guide:IsShown())
advance(.4)
capture("home")
local function helpCheck()
    local old,value=DEFAULT_CHAT_FRAME
    DEFAULT_CHAT_FRAME={AddMessage=function(_,msg) value=msg end}
    SlashCmdList.PINGFIST("help")
    DEFAULT_CHAT_FRAME=old
    assert(value and value:find("phone | compact",1,true))
end
helpCheck()
F:Thread("team")
Pingfist_FieldKey("FOCUS")
assert(F.teamEdit:HasFocus() and #ui.sends==0,"keyboard must select the composer without a send")
F.teamEdit:ClearFocus()
F:Home()
assert(F.homeData and F.homeData.count:GetText()=="0")
for _,key in ipairs({"map","call","clock","match","contacts","photos","camera","music","settings","stats","reputation","launchers","messages","partner"}) do
    F:Open(key)
    advance(.4)
    assert(F.app==key,key)
    capture(key)
    if key=="call" or key=="map" then
        assert(not F.radio and F.case:IsVisible() and not F:CanCall("inc"))
        ui.press(F.volumeUp)
        assert(#ui.sends==0)
    end
end
F:Home()
local preview=F.homeData.rows[1]
assert(preview.open:GetWidth()+preview.close:GetWidth()==preview.panel:GetWidth())
ui.press(F.dragger)
assert(not F.toast:IsShown() and F.homeData.hour:IsVisible())
assert(P.db.locked)
ui.press(F.layoutKey)
assert(not P.db.locked)
F.dragger:run("OnMouseWheel",1)
local expanded=F.db.scale
assert(expanded>.714 and F.db.dockScale==.714)
F:Dock()
assert(F.root:GetHeight()==400 and not F.grip:IsShown())
F.root:run("OnMouseWheel",-1)
assert(F.db.dockScale<.714 and F.db.scale==expanded)
local old=F.db.x
F.dragger:run("OnDragStart")
assert(F.dragging)
F.dragger:run("OnDragStop")
assert(not F.dragging and F.db.dockX~=old and F.db.x==old)
ui.press(F.layoutKey)
assert(P.db.locked and F.mode=="dock")
local scale=F.db.dockScale
F.root:run("OnMouseWheel",1)
assert(F.db.dockScale==scale)
F:Home()
assert(F.root:GetHeight()==820 and F.db.scale==expanded)
F:ResetLayout()
F:Open("settings")
F.pool.Button[1]:run("OnMouseWheel",-1)
assert(F.settingStart==2)
F:Home()
local b=F.pool.Button[1]
b:run("OnMouseDown","LeftButton")
F:Open("settings")
b:run("OnMouseUp","LeftButton")
b:run("OnClick","LeftButton")
assert(F.db.theme=="Lake")
F:Dock()
assert(F.mode=="dock")
ui.press(F.power)
assert(F.mode=="awake")
F.power:run("OnMouseDown","LeftButton")
advance(3.1)
assert(F.mode=="off" and not F.root:IsVisible())
ui.press(iPeel_MinimapButton)
assert(F.mode=="awake")
F.db.peel=true
F:Boot()
advance(3)
assert(F.cover:IsShown())
ui.press(F.cover)
assert(not F.cover:IsShown() and F.app=="home")
assert(#ui.sends==0)
local function score(n)
    k=n
    fire("UPDATE_BATTLEFIELD_SCORE")
    advance(1.1)
end
local function enter()
    live=true phase=2 k=0
    fire("PLAYER_ENTERING_WORLD")
    phase=3
    fire("PVP_MATCH_ACTIVE")
end
local function finish()
    phase=5
    fire("PVP_MATCH_COMPLETE",1,400)
    if F.active then assert(not P.board:IsVisible()) end
    fire("PLAYER_LEAVING_WORLD")
    live=false phase=0
    fire("PLAYER_ENTERING_WORLD")
    now=now+700
end
assert(F:TraceLabel()=="Off")
F:Open("fieldcheck")
ui.press(F.pool.Button[1])
assert(F:TraceLabel()=="Armed")
F:Home()
enter()
assert(F:TraceLabel()=="Live")
score(5)
assert(P.matchKills==5 and F.life==5,"five personal hits")
F:Home()
F:Open("map") capture("basin")
F:Open("call") capture("dial")
assert(not F.radio and F.case:IsVisible())
F:Home()
score(10)
advance(.4)
capture("heat")
assert(F.life==10 and F.homeData.energy==10)
assert(#F.notes==0 and #F.db.inbox.cheers==0 and #F.db.partner.milestones==0)
F:Open("radio")
local sawTotal=false
for i=1,F.pool.Text.used do
    if F.pool.Text[i]:GetText()=="1 of 10   /   This session" then sawTotal=true end
end
assert(F.app=="radio" and sawTotal and #ui.sends==0)
F:Home()
fire("PLAYER_DEAD")
assert(F.life==0 and P.matchKills==10)
finish()
local check=F.db.fieldCheck
assert(F:TraceLabel()=="Saved" and check.k==10 and check.deaths==1 and not check.incomplete)
assert(#check.samples>=1 and #check.samples<=180 and check.samples[#check.samples].ko==10)
local function safe(t)
    for _,v in pairs(t) do
        if type(v)=="table" then safe(v)
        elseif type(v)=="string" then assert(v=="AB" or v=="done" or v==P.version or v:match("^[AHNC?]+$"),v) end
    end
end
safe(check)
local rows=F.db.partner.history
assert(#rows==1 and rows[1].id==6 and rows[1].k==10 and rows[1].photo>=9,"verified exit")
F:Deliver()
assert(#rows==1)
enter() live=false fire("PLAYER_ENTERING_WORLD")
assert(#rows==1,"no reaction for an early exit")
for i=2,21 do
    enter()
    score(i<=5 and 0 or i<=9 and 4 or i<=15 and 9 or 11)
    finish()
end
assert(check==F.db.fieldCheck and check.k==10 and F:TraceLabel()=="Saved")
assert(#rows==20 and rows[1].k==0 and rows[20].k==11)
assert(rows[1].photo~=rows[2].photo and rows[2].photo~=rows[3].photo and rows[3].photo~=rows[1].photo)
F:Thread("partner")
capture("history")
local selectedPhoto
for _,b in ipairs(F.pool.Button) do if b.messagePhoto and b:IsVisible() then selectedPhoto=b break end end
ui.press((assert(selectedPhoto,"No visible attachment")))
assert(F.app=="attachment")
capture("gallery")
F:Back()
assert(F.app=="messages")
F:Switch(false)
helpCheck()
assert(not F.active and not F.root:IsShown())
SlashCmdList.IPEEL("phone")
assert(F.active and F.root:IsVisible() and F.mode=="awake" and not P.board:IsVisible())
assert(#ui.sends==0)
F:Open("album")
capture("album")
ui.press(F.pool.Button[2])
assert(F.app=="attachment")
local oldImage=F.pool.Image[1].file
F.pool.Button[1].swipe(-88,0)
assert(F.pool.Image[1].file~=oldImage)
F.pool.Button[1].swipe(0,-89)
assert(F.app=="album")
F.thread="partner"
F:Open("settings")
F:Team("Captain","Go!")
ui.press(F.toast)
assert(F.app=="messages" and F.thread=="team")
F:Home()
local x=F.homeData.rows[1].close
x:run("OnMouseDown","LeftButton")
F:Team("Captain","Wait!")
x:run("OnMouseUp","LeftButton")
x:run("OnClick","LeftButton")
assert(F.notes[#F.notes].text=="Wait!")
for i=1,F.pool.Button.used do
    F:Key("NEXT")
    if F.pool.Button[F.current]==x then break end
end
assert(F.pool.Button[F.current]==x)
F:Team("Captain","North")
F:Key("USE")
assert(F.notes[#F.notes].text=="North" and F.app=="home")
P.db.auto=false
F:Thread("team")
assert(not F.sendKey:IsEnabled())
local e=F.teamEdit
e:SetText("Draft for previous team")
e:run("OnTextChanged",true)
e:run("OnEscapePressed")
local previous=F.generation
F:Team("Captain","South")
assert(F.generation>previous and F.teamEdit:GetText()=="Draft for previous team")
local submit=e:GetScript("OnEnterPressed")
enter()
assert(F.teamEdit:GetText()=="" and not F.draft)
e:SetText("Stale")
submit(e)
assert(#ui.sends==0)
F:Open("settings")
F:Key("NEXT")
advance(9)
F:Key("USE")
assert(F.db.theme=="Lake" and not F.current)
F:Key("NEXT")
fire("PLAYER_REGEN_DISABLED")
F:Key("USE")
assert(not F.current)
F:Key("NEXT")
UIParent:Hide()
F:Key("USE")
UIParent:Show()
assert(F.db.theme=="Lake" and not F.current)
F.db.partner.enabled=false
F:Home()
score(5)
phase=5
fire("PVP_MATCH_COMPLETE",1,400)
assert(F.final==5 and F.homeData.count:GetText()=="5")
finish()
assert(#rows==20 and not F.db.partner.pending)
P:SetLocked(false)
assert(not P.ko:IsShown())
enter()
score(3)
F:Switch(false)
assert(not F.active)
finish()
enter()
F:Switch(true)
assert(F.life==0 and not P.ko:IsShown())
P:SetLocked(true)
assert(not P.ko:IsShown())
P:SetLauncherVisible(false)
local old=iPeel_MinimapButton
SMBMinimapiconsPopup=CreateFrame("Frame",nil,UIParent)
old:SetParent(SMBMinimapiconsPopup)
old:Show()
flush()
assert(not old:IsShown())
F:Thread("team")
assert(F.sendKey:IsEnabled())
SettingsPanel=CreateFrame("Frame",nil,UIParent)
F:Home()
assert(F.root.strata=="DIALOG")
SettingsPanel:Hide()
F:Key("REPORT")
assert(F.app=="stats" and F.root.strata=="HIGH")
assert(BINDING_NAME_PINGFIST_NEXT=="Next phone control")
local function pick(label)
    local pool=F.pool.Button
    for i=1,pool.used do
        if pool[i].caption:GetText()==label then return ui.press(pool[i]) end
    end
    for i=1,F.pool.Text.used do
        local text=F.pool.Text[i]
        if text:GetText()==label then
            local x,y=text.point[4]+text:GetWidth()/2,-text.point[5]+text:GetHeight()/2
            for k=1,pool.used do
                local key=pool[k]
                local left,top=key.point[4],-key.point[5]
                if x>left and x<left+key:GetWidth() and y>top and y<top+key:GetHeight() then return ui.press(key) end
            end
        end
    end
    error(label)
end
F:Open("call")
pick("INC #") pick("Blacksmith") pick("2-3")
assert(#ui.sends==1 and ui.sends[1]:find("Blacksmith",1,true))
advance(.5)
F:Thread("team")
advance(.3)
capture("sent")
F.teamEdit:SetFocus()
F.teamEdit:SetText("Waiting")
F.teamEdit:run("OnTextChanged",true)
F:Team("Captain","Go west")
assert(F.teamPending and F.teamEdit:HasFocus())
F.teamEdit:run("OnEscapePressed")
advance(.6)
assert(not F.teamPending and F.teamEdit:GetText()=="Waiting" and #ui.sends==1)
local realGroup=IsInGroup
IsInGroup=function() return false end
advance(.6)
assert(not F.sendKey:IsEnabled())
IsInGroup=realGroup
advance(.6)
assert(F.sendKey:IsEnabled())
ui.press(F.sendKey)
assert(#ui.sends==2 and not F.sendKey:IsEnabled())
advance(6)
assert(F.sendKey:IsEnabled() and #ui.sends==2)
for _,reduce in ipairs({false,true}) do
    P.db.reduce=reduce
    for _,n in ipairs({1,3,5,10,0}) do
        F:Home()
        F.life=n
        F:UpdateHome()
        F:Dock()
        advance(1)
        local t=F.homeData
        local expected=math.max(1,math.min(1,n/5)*324)
        assert(t.rail:GetWidth()==expected and t.rail:IsShown()==(n>0))
        assert(t.aura.alpha==t.energy*.05)
        assert(not F.root:GetScript("OnUpdate"))
    end
end
-- Same map re-entry must seal the first receipt, even without a nil map.
F.db.fieldCheck={state="armed"}
F:TraceField("AB")
F:Open("fieldcheck")
F:TraceEvent("sends")
for i=1,600 do advance(.23) end
local function hasText(v)
    for i=1,F.pool.Text.used do if F.pool.Text[i]:GetText()==v then return true end end
end
assert(hasText("Calls   1 out    0 in    0 blocked"))
local traced=F.db.fieldCheck
assert(traced.elapsed>=136 and traced.elapsed<=138,"lost fractional sampling time")
F:TraceResult({code="AB",k=12})
F:TraceField("AB")
F:TraceResult({code="AB",k=1})
advance(1.2)
assert(hasText("Saved"))
assert(traced.k==12 and F:TraceLabel()=="Saved","first recording replaced")
print("PASS #67 docked meter, reduced motion, typing, instance channel and rolling budget")
print("PASS #63, #64 and #65 draft, alert identity, final score, keyboard context, compact state and launcher preference")
print("PASS manifest, boot, unlock, dock, power, stale releases, every app, off-field guards, K.O., death, partner exit, album, 20 results and compact recovery")
