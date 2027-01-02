-- Follow the installed phone from its case, including pooled controls reused
-- between apps. Synthetic APIs observe messages without contacting a player.
local ui=dofile("tests/alpha/wow.lua")
local function wait(n)
    for _=1,n do advance(.1) flush() end
end
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function GetRealmName() return "Example" end
function GetMoney() return 25342 end
function UnitGUID() return "Player-7-BEEF" end
function UnitName(unit) return unit=="player" and "Scout" or "Ally" end
function UnitFullName(unit) return UnitName(unit),"Example" end
function UnitClass() return "Priest","PRIEST" end
function GetRealZoneText() return "Darnassus" end
function IsInRaid() return false end
function IsInGroup() return false end
function GetNumGroupMembers() return 0 end
function C_AddOns.IsAddOnLoaded() return false,false end
function GetChannelName() return 7 end
C_Timer.After=C_Timer.NewTimer
local queries=0
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return true end,
    SendAddonMessage=function(prefix,body)
        if prefix=="SOULBER" or prefix=="WUBER" then
            assert(body:match("^Q~1~"),"Unexpected Taxi broadcast")
            queries=queries+1
        end
        return 0
    end,
}
local loaded={}
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if name then
        loaded[#loaded+1]=name
        assert(loadfile("iPeel/"..name))("iPeel",P)
    end
end
assert(#loaded==69 and loaded[#loaded]=="Main.lua","Incomplete manifest")
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
wait(40)
local F,S=P.Phone,P.Mobility
assert(F.app=="home" and S.ready and not S.errorCount)
assert(type(iPeelBankDB)=="table" and not F.radio and F.case:IsVisible())
local function at(x,y)
    local found
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        local left,top=b.point[4],-b.point[5]
        if b:GetParent()==F.body and b:IsVisible() and x>=left and x<left+b:GetWidth() and y>=top and y<top+b:GetHeight() then
            assert(not found,"Overlapping buttons on "..F.app)
            found=b
        end
    end
    assert(found,"No touch target on "..F.app.." at "..x..","..y)
    return found
end
local function home()
    assert(F.app=="home" and F.mode=="awake" and F.unreadLayer.layer:IsVisible())
    local t=F.homeData
    assert(t.music.generation==F.generation and not t.pickups and t.music.open==at(120,35))
    assert(#t.rows==1 and t.rows[1].open:GetParent()==F.noticeLayer)
    for i,name in ipairs({"Previous","Play","Pause","Next"}) do
        assert(at(65+(i-1)*82,125)==t.music[name],name)
    end
end
home()
F:Key("NEXT")
assert(F.focusBase:IsVisible() and F.focusRing:IsVisible())
assert(F.focusBase:GetHeight()>F.focusRing:GetHeight() and F.focusBase:GetWidth()>F.focusRing:GetWidth())
F:Blur()
assert(not F.focusBase:IsShown() and not F.focusRing:IsShown())
-- The first greeting may wait for the phone's startup sequence.
F:Team("Lookout","Watching the bridge.")
local row=F.homeData.rows[1]
local unread=F:Unread()
row.open:run("OnMouseDown","LeftButton")
F:Team("Captain","Please return my fishing pole.")
row.open:run("OnMouseUp","LeftButton")
row.open:run("OnClick","LeftButton")
assert(F.app=="home" and F:Unread()==unread+1 and row.stack[1]:IsVisible())
local latest=row.note
local function swipe()
    ui.cursor(40,65)
    row.open:run("OnMouseDown","LeftButton")
    ui.cursor(190,65)
    row.open:run("OnMouseUp","LeftButton")
    row.open:run("OnClick","LeftButton")
end
swipe()
assert(row.note~=latest and F:Unread()==unread+1)
swipe()
assert(row.note==latest and F:Unread()==unread+1)
assert(queries==0)
local names={"wartalk","music","soulber","doughdash","craft","bank","news"}
for _,theme in ipairs({"Lake","Light","Dusk","Lagoon"}) do
    F.db.theme=theme
    F:Refresh()
    home()
    local paper=F.case.file
    ui.press(at(233,530))
    for i,name in ipairs(names) do
        assert(F.app=="media" and F.case.file==paper and not F.unreadLayer.layer:IsVisible(),
            theme.." / "..name.." from "..F.app.." badge "..tostring(F.unreadLayer.layer:IsVisible()))
        local tile=at(80+(i-1)%3*108,230+math.floor((i-1)/3)*115)
        assert(tile==F.pool.Button[i] and not tile.folderDismiss)
        ui.press(tile)
        assert(F.app==name and not S.errorCount,name)
        if i>=5 then
            fire("PLAYER_LEAVING_WORLD")
            fire("PLAYER_ENTERING_WORLD")
            wait(2)
            assert(F.app==name and not S.errorCount)
        end
        ui.press(F.backKey)
        assert(F.app=="media" and F.case.file==paper,name.." Back")
        assert(not S.DiscoveryStatus())
    end
    ui.press(at(96,96))
    home()
end
for alias,app in pairs({clamcents="bank",bonkbay="craft",dailycrit="news"}) do
    SlashCmdList.IPEEL(alias)
    assert(F.app==app)
    F.escape:Hide()
    wait(1)
    assert(F.app=="media" and not F.unreadLayer.layer:IsShown())
    F.escape:Hide()
    wait(1)
    home()
end
wait(170)
ui.press(at(234,641))
assert(F.app=="map" and S.DiscoveryStatus())
local sent=queries
fire("PLAYER_LEAVING_WORLD")
fire("PLAYER_ENTERING_WORLD")
wait(5)
assert(F.app=="map" and queries==sent and not S.DiscoveryStatus())
ui.press(F.backKey)
home()
local transport=F.homeData.music.open
transport:run("OnMouseDown","LeftButton")
fire("PLAYER_LEAVING_WORLD")
fire("PLAYER_ENTERING_WORLD")
transport:run("OnMouseUp","LeftButton")
transport:run("OnClick","LeftButton")
home()
ui.press(F.homeData.music.open)
assert(F.app=="music")
F:Dock()
wait(200)
assert(F.mode=="dock" and F.homeData.music.open==at(120,35) and not F.unreadLayer.layer:IsVisible())
assert(queries==sent and not S.errorCount and #ui.sends==0)
-- Exercise the narrow window before any periodic roster check can run.
local wire=assert(P.Craft.Wire)
wire.active,wire.sharing=true,true
F:Home()
F:Dock()
assert(wire.active and wire.sharing)
F:Off()
F:Home()
assert(not wire.active and not wire.sharing and not wire.market)
wire.active,wire.joining=true,true
F:Switch(false)
assert(not wire.active and not wire.joining and not F.active)
F:Switch(true)
home()
assert(#ui.sends==0 and queries==sent)
print("PASS Full manifest, seven Apps, four wallpapers, stale clicks, stacked previews, widget, timers and travel")
