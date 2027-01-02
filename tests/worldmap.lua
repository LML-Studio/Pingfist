-- Synthetic display, API and network. Never load a private sound/photo index.
local ui=dofile("tests/alpha/wow.lua")
local here,position=1457,{x=.5,y=.5}
local wire={}
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function UnitName(unit) if unit=="player" then return "Scout" end end
function UnitFullName(u) return UnitName(u),"Test" end
function UnitClass() return "Priest","PRIEST" end
function GetRealmName() return "Test" end
function GetLocale() return "enUS" end
function GetRealZoneText() return "Darnassus" end
function GetChannelName() return 7 end
function IsInRaid() return false end
function IsInGroup() return false end
function GetNumGroupMembers() return 0 end
function GetMoney() return 5000000 end
function C_AddOns.IsAddOnLoaded() return false,false end
C_Timer.After=C_Timer.NewTimer
C_Map={
    GetBestMapForUnit=function() return here end,
    GetPlayerMapPosition=function() return position end
}
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return true end,
    SendAddonMessage=function(prefix,msg,route)
        if prefix=="SOULBER" or prefix=="WUBER" then
            wire[#wire+1]=msg
            assert(msg:match("^Q~1~") and route=="CHANNEL","Map never books, whispers or advertises")
        end
        return 0
    end
}
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file=="LocalMusic.lua" then P.localMusic={}
    elseif file=="LocalPhotos.lua" then P.localPhotos={}
    elseif file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
local S,F=P.Mobility,P.Phone
local function wait(t)
    for i=1,math.ceil(t*10) do advance(.1) flush() end
    assert(not S.errorCount and #ui.sends==0)
end
local function pool(kind)
    local index=0
    local p=F.pool[kind]
    return function()
        repeat index=index+1 until index>p.used or p[index]:IsVisible()
        if index<=p.used then return p[index] end
    end
end
local function find(label)
    for b in pool("Button") do if b.caption.text==label then return b end end
end
local function text(label)
    for t in pool("Text") do if t.text==label then return t end end
end
local function at(x,y)
    for b in pool("Button") do
        local l,t=b.point[4],-b.point[5]
        if x>=l and x<l+b.width and y>=t and y<t+b.height and b.fn then return b end
    end
end
local function tap(label)
    local b=assert(find(label),label)
    ui.press(b)
end
local function texture()
    for t in pool("Image") do
        if t.file and t.file:find("WorldMap\\") and not t.file:find("Cab.tga") then return t end
    end
end
local function bounds()
    local frames={}
    for b in pool("Button") do
        if b.fn then
            local x,y,w,h=b.point[4],-b.point[5],b.width,b.height
            assert(x>=0 and y>=0 and x+w<=376 and y+h<=640,"control bounds")
            for _,r in ipairs(frames) do
                assert(x>=r[3] or x+w<=r[1] or y>=r[4] or y+h<=r[2],"control overlap")
            end
            frames[#frames+1]={x,y,x+w,y+h}
        end
    end
    local pic=texture()
    if pic then
        local a=pic.tc
        assert(a[1]>=0 and a[1]<a[2] and a[2]<=1.000001)
        assert(a[3]>=0 and a[3]<a[4] and a[4]<=1.000001)
        assert(math.abs((a[2]-a[1])-(a[4]-a[3]))<.0001,"square crop")
    end
end
local function markers()
    local out={}
    for b in pool("Button") do
        if b.width==58 and b.height==54 then out[#out+1]=b end
    end
    return out
end
local function shot(name)
    bounds()
    if dumpPhone then dumpPhone(name,ui.frames,F) end
end
local function offer(name,dest,id,x,y,price)
    local k=S.Key(name)
    local row={name=name,dest=dest,key=k,source="Soulber",via="CHANNEL",state="open",seen=GetTime(),
        price=price or 25000,seats=2,map=id,x=x,y=y,queue=0}
    S.Net.drivers[k]=row
    S.Emit("DRIVERS",row,k)
    return row
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
wait(4)
P.db.reduce=true
assert(S.ready and #wire==0)
F:Key("INDEX")
assert(F.app=="map" and S.DiscoveryStatus()==15 and #wire==2)
for _,theme in ipairs({"Light","Dusk","Lagoon","Lake"}) do
    F.db.theme=theme
    for _,locale in ipairs(P.uiLanguages) do
        P.db.language=locale
        P:InitLanguage()
        F:Refresh()
        assert(find(S.WorldL("Azeroth")) and find(S.WorldL("Kalimdor")) and find(S.WorldL("Eastern Kingdoms")))
        assert(find(S.WorldL("My location")) and find(S.WorldL("All offers")))
        local expected=theme=="Dusk" and "Night.tga" or "Day.tga"
        assert(texture().file==P.media.."WorldMap\\"..expected,theme)
        assert(#markers()==0,"no placeholder drivers")
        if locale=="enUS" then assert(text("Darnassus") and text("Teldrassil")) end
        shot("atlas-"..theme.."-"..locale)
    end
end
P.db.language="enUS"
P:InitLanguage()
F:Refresh()
tap("Kalimdor")
assert(find("190%"))
shot("west")
tap("Eastern Kingdoms")
assert(texture().tc[1]>.45)
shot("east")
tap("My location")
assert(find("400%") and text("Darnassus"))
shot("teldrassil")
local function drag(b,dx,dy)
    ui.cursor(200,400)
    b:run("OnMouseDown","LeftButton")
    ui.cursor(200+dx,400+dy)
    b:run("OnUpdate",.03)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    bounds()
end
local function port()
    for b in pool("Button") do if b.width==376 and b.height==376 then return b end end
end
drag(port(),-1400,1400)
assert(texture().tc[2]==1 and texture().tc[4]==1)
drag(port(),1400,-1400)
assert(texture().tc[1]==0 and texture().tc[3]==0)
for i=1,10 do port():run("OnMouseWheel",1) bounds() end
assert(find("600%"))
for i=1,10 do port():run("OnMouseWheel",-1) bounds() end
assert(find("100%") and #wire==2)
local function playerDots()
    local count=0
    for image in pool("Image") do
        if image.file==S.Icon("dot") and image.sublevel>=5 then count=count+1 end
    end
    return count
end
F:Key("NEXT")
local focus=F.current
assert(focus and playerDots()==2)
function canaccesstable(row) return row~=position end
wait(1.5)
assert(F.current==focus and playerDots()==0,"hide inaccessible location while preserving keyboard focus")
tap("My location")
assert(find("100%") and F.toast.caption:GetText()=="Location unavailable")
canaccesstable=nil
F.toast:Hide()
tap("All offers")
assert(text("No active offers"))
F:Back()
local west=offer("Clover","Darnassus",1457,.4,.6)
local east=offer("Azure","Stormwind City",1453,.4,.2)
local second=offer("Olivine","Ironforge",1455,.44,.57,32000)
offer("Cinder","Unmapped stop",1438,.2,.3)
offer("Amber","Ratchet",1413,.627,.37)
offer("Garnet","Booty Bay")
offer("Hidden","Auberdine").state="paused"
offer("Full","Auberdine").seats=0
offer("Scout","Orgrimmar")
offer("Old","The Crossroads").seen=GetTime()-151
wait(1.3)
local _,n=S.DiscoveryStatus()
assert(n==6,"only fresh, eligible listings")
assert(#markers()==4,"nearby groups, unknown names in list only")
assert(text("Orgrimmar"),"capital label next to the Ratchet pin")
local function counts(s)
    for t in pool("Text") do if t.text:find(s,1,true) then return true end end
end
assert(counts("Mapped 5/6"))
for _,theme in ipairs({"Light","Dusk","Lagoon","Lake"}) do
    F.db.theme=theme
    F:Refresh()
    shot("drivers-"..theme)
end
tap("My location")
assert(playerDots()==2 and #markers()>0,"cab must not conceal the player's position")
tap("400%")
local one=assert(at(30,22+52))
one:run("OnEnter")
assert(GameTooltip:IsOwned(one) and GameTooltip:GetText()=="Darnassus")
one:run("OnLeave")
assert(not GameTooltip:IsShown())
local cluster=assert(find("2"))
drag(cluster,120,-37)
assert(F.app=="map" and not F.back)
offer("Celadon","Ironforge",1455,.44,.57,32000)
tap("Eastern Kingdoms")
cluster=assert(find("2"))
ui.cursor(200,400)
cluster:run("OnMouseDown","LeftButton")
ui.cursor(380,400)
cluster:run("OnUpdate",.03)
assert(cluster.caption:GetText()=="","badge is outside the crop")
ui.cursor(210,400)
cluster:run("OnUpdate",.03)
assert(cluster.caption:GetText()=="2","badge restored within the same gesture")
cluster:run("OnMouseUp","LeftButton")
S.Net.drivers.celadon=nil
tap("190%")
tap("2")
assert(counts("At this pin 2/6"))
assert(text("Stormwind City") and text("Ironforge") and not text("Unmapped stop"))
shot("compare")
S.prefs.private=true
F:Refresh()
for t in pool("Text") do assert(not t.text:find("Olivine") and not t.text:find("Azure")) end
S.prefs.private=false
F:Refresh()
local chosen=text("Ironforge")
ui.press(assert(at(60,8-chosen.point[5])))
assert(F.app=="soulber" and S.Current()=="details" and text("Ironforge") and text("3g 20s"))
assert(not S.Net.ride and not S.DiscoveryStatus() and #wire==2)
shot("quote")
-- Same price and destination, moved driver. The old confirmation cannot
-- submit the newly advertised point, even if the seller name is unchanged.
tap("Request summon for 3g 20s")
second.x=.81
tap("Confirm")
wait(.3)
assert(not S.Net.ride and not find("Confirm") and #wire==2)
second.x=.44
F.toast:Hide()
F:Back()
assert(F.app=="map" and text("Ironforge"))
F:Back()
assert(texture() and not S.DiscoveryStatus() and #wire==2)
tap("2")
S.Net.drivers.azure,S.Net.drivers.olivine=nil,nil
S.Emit("DRIVERS")
wait(1.3)
assert(text("No offers left at this pin") and find("All offers"))
tap("All offers")
assert(text("Unmapped stop") and not text("No active offers"))
F:Back()
S.Net.drivers.azure,S.Net.drivers.olivine=east,second
S.Emit("DRIVERS")
wait(1.3)
tap("All offers")
assert(find("Next") and text("1 / 2"))
tap("Next")
assert(text("Unmapped stop") and text("No map point"))
F:Back()
local pin=at(30,74)
pin:run("OnMouseDown","LeftButton")
west.price=67000
pin:run("OnMouseUp","LeftButton")
pin:run("OnClick","LeftButton")
assert(F.app=="map" and F.toast.caption:GetText()=="Offer changed. Check again.")
F.toast:Hide()
combat=true
ui.press(at(30,74))
assert(F.app=="map" and not S.Net.ride)
combat=false
F.toast:Hide()
pin=at(30,74)
pin:run("OnMouseDown","LeftButton")
live=true
pin:run("OnMouseUp","LeftButton")
pin:run("OnClick","LeftButton")
assert(F.app=="map" and not S.Net.ride)
F:Refresh()
assert(not texture() and not S.DiscoveryStatus())
live=false
F:Open("map")
local seenWire=#wire
for i=1,25 do F:Key("NEXT") if F.pool.Button[F.current]==at(30,74) then break end end
F:Key("USE")
assert(F.app=="soulber" and text("Darnassus") and text("6g 70s") and #wire==seenWire)
F:Back()
assert(F.app=="map")
-- A renewal keeps a pin up without a redraw. At the advertised TTL the
-- marker disappears on the next visible second, independently of pruning.
local g=F.generation
west.seen=GetTime()-149.7
S.Emit("DRIVERS",west,west.key)
west.seen=GetTime()
wait(1.2)
assert(F.generation==g and at(30,74),"renewal must preserve the active marker")
west.seen=GetTime()-148.85
S.Emit("DRIVERS",west,west.key)
wait(1.05)
assert(at(30,74),"premature expiry")
wait(1.2)
assert(not at(30,74) and #markers()==3,"expired pin")
offer("Clover","Darnassus",1457,.4,.6)
wait(1.2)
assert(at(30,74) and #markers()==4,"new pin")
-- OnMouseUp can arrive without OnClick when releasing just off a pin.
-- An unavailable mouse state API must neither repaint during a hold
-- nor freeze stale or withdrawn markers afterwards.
local mouseState=IsMouseButtonDown
IsMouseButtonDown=nil
pin=at(30,74)
pin:run("OnMouseDown","LeftButton")
S.Net.drivers.clover=nil
S.Emit("DRIVERS",nil,"clover")
wait(1.2)
assert(at(30,74)==pin and pin.arm,"no repaint mid-gesture")
pin:run("OnMouseUp","LeftButton")
wait(1.2)
assert(not at(30,74) and #markers()==3,"withdrawn pin")
IsMouseButtonDown=function() error("unavailable") end
west=offer("Clover","Darnassus",1457,.4,.6)
west.seen=GetTime()-147.5
wait(1.2)
pin=assert(at(30,74))
pin:run("OnMouseDown","LeftButton")
pin:run("OnMouseUp","LeftButton")
wait(2.5)
assert(not at(30,74) and #markers()==3,"expired pin without click")
IsMouseButtonDown=mouseState
F:Home()
wait(18)
assert(not S.DiscoveryStatus() and #wire==seenWire and not S.Net.ride)
-- Late Blizzard load. The native overlay consumes the same validated quotes
-- as the atlas, without initiating a search or replacing the map's scripts.
local map=CreateFrame("Frame","WorldMapFrame",UIParent)
function F.root:GetFrameStrata() return self.strata end
map:Hide()
map.ScrollContainer=CreateFrame("Frame",nil,map)
map.ScrollContainer:SetSize(900,600)
local canvas=CreateFrame("Frame",nil,map.ScrollContainer)
canvas:SetSize(900,600)
local mapID,shown=1455,0
function map:GetCanvas() return canvas end
function map:GetMapID() return mapID end
function map:OnMapChanged() end
map:SetScript("OnShow",function() shown=shown+1 end)
local function nativePins()
    local pins={}
    for _,b in ipairs(ui.frames) do
        if b.kind=="Button" and b.icon and b.icon.file==P.media.."WorldMap\\Cab.tga" and b:IsVisible() then
            pins[#pins+1]=b
        end
    end
    table.sort(pins,function(a,b) return a.point[4]<b.point[4] end)
    return pins
end
local function refresh()
    S.Emit("DRIVERS")
    wait(.3)
    return nativePins()
end
local function quiet()
    assert(not S.Net.ride and not S.DiscoveryStatus() and #wire==seenWire and #ui.sends==0 and not S.errorCount)
end
S.Net.drivers={}
local a=offer("Apricot","Ironforge",1455,.25,.6,12000)
local b=offer("Blueberry","Ironforge",1455,.75,.3,15000)
offer("Cherry","Ironforge",1455,.50,.50).seats=0
offer("Plum","Ironforge",1455,.50,.50).state="paused"
offer("Drift","Ironforge",1453,.45,.52)
offer("Berry","Unrecognized",1455,.50,.34)
offer("Lemon","Ironforge",1455,.1,.34).seen=GetTime()-151
fire("ADDON_LOADED","Blizzard_WorldMap")
map:Show()
wait(.3)
local pins=nativePins()
assert(shown==1 and #pins==2 and pins[1].point[4]==225 and pins[2].point[4]==675)
assert(not pins[1].bg:IsShown() and pins[1].total==1)
P.db.language="frFR"
P:InitLanguage()
a.queue=2
pins=refresh()
S.prefs.private=true
GameTooltip.lines={}
pins[1]:run("OnEnter")
assert(GameTooltip:IsOwned(pins[1]) and not table.concat(GameTooltip.lines):find("Apricot"))
assert(table.concat(GameTooltip.lines):find("2 en attente") and table.concat(GameTooltip.lines):find("Clic droit"))
pins[1]:run("OnLeave")
assert(not GameTooltip:IsShown())
S.prefs.private=false
P.db.language="enUS"
P:InitLanguage()
local last=F.app
pins[1]:run("OnMouseDown","LeftButton")
a.price=18000
pins[1]:run("OnClick","LeftButton")
assert(F.app==last,"expired quote did not open")
pins=refresh()
ui.press(pins[1])
assert(S.Current()=="details" and text("Ironforge") and text("1g 80s") and map:IsVisible())
assert(F.root.strata=="FULLSCREEN_DIALOG")
quiet()
tap("Request summon for 1g 80s")
a.x=.35
tap("Confirm")
wait(.3)
quiet()
F:Back()
assert(F.app=="map")
F:Home()
local c=offer("Coral","Ironforge",1455,.36,.6,10000)
pins=refresh()
assert(#pins==2 and pins[1].total==2 and pins[1].bg:IsShown())
ui.press(pins[1])
assert(F.app=="map" and text("1g") and text("1g 80s") and not text("1g 50s"))
quiet()
F:Home()
last=F.app
pins[2]:run("OnMouseDown","LeftButton")
combat=true
S.Emit("PLAYER_REGEN_DISABLED")
ui.press(pins[2])
assert(F.app==last)
combat=false
pins[2]:run("OnClick","LeftButton")
assert(F.app==last)
S.Emit("PLAYER_REGEN_ENABLED")
ui.press(pins[2],"RightButton")
assert(S.Current()=="mapMenu" and F.root.strata=="FULLSCREEN_DIALOG")
quiet()
map:Hide()
assert(F.root.strata=="HIGH" and #nativePins()==0)
F:Home()
map:Show()
wait(.3)
pins=nativePins()
pins[2]:run("OnMouseDown","LeftButton")
canvas:SetSize(1800,1200)
pins[2]:run("OnClick","LeftButton")
assert(F.app==last,"stale geometry")
canvas:SetSize(900,600)
pins[2]:run("OnMouseDown","LeftButton")
mapID=1453
pins[2]:run("OnClick","LeftButton")
assert(F.app==last)
map:OnMapChanged()
wait(.3)
assert(#nativePins()==0)
mapID=1415
function C_Map.GetMapRectOnMap(from,to)
    if from==1455 and to==1415 then return .1,.5,.1,.6 end
end
map:OnMapChanged()
wait(.3)
pins=nativePins()
assert(#pins==2 and math.abs(pins[2].point[4]-360)<.01,"city projected to continent")
C_Map.GetMapRectOnMap=nil
function CreateVector2D(x,y) return {x=x,y=y} end
function C_Map.GetWorldPosFromMapPos(id,p) return 0,p end
function C_Map.GetMapPosFromWorldPos(region,p,id) return id,{x=p.x*.6,y=p.y} end
pins=refresh()
assert(#pins==2 and math.abs(pins[2].point[4]-405)<.01,"world vector")
function C_Map.GetMapPosFromWorldPos(region,p,id) return 1453,p end
assert(#refresh()==0,"wrong target map")
C_Map.GetMapPosFromWorldPos=nil
mapID=1455
assert(#refresh()==2)
S.SetPins(false)
assert(#nativePins()==0)
S.SetPins(true)
assert(#nativePins()==2)
function canvas:IsProtected() return true end
assert(#refresh()==0)
canvas.IsProtected=nil
function canvas:IsForbidden() return true end
assert(#refresh()==0)
canvas.IsForbidden=nil
local approx=offer("Iris","Forgefer")
pins=refresh()
local located=false
for _,p in ipairs(pins) do
    for _,g in ipairs(p.group) do
        if g.place=="Forgefer" then
            located=true
            assert(g.approx and g.list[1].spotMap==1455 and not g.list[1].map)
            assert(not approx.map and not approx.x and not approx.y,"approximation must not rewrite the quote")
        end
    end
end
assert(located,"localized destination projected to the same city")
S.Net.drivers.iris=nil
map.GetCanvas=nil
map.ScrollContainer.Child=canvas
mapID=1455
assert(#refresh()==2,"scroll child fallback")
P.db.hudEnabled=false
assert(#refresh()==0)
P.db.hudEnabled=true
live=true
assert(#refresh()==0,"no native pins in a field")
live=false
assert(#refresh()==2)
map:Hide()
assert(#nativePins()==0)
-- A Wuber owner is a read-only double. Duplicate owner rows merge, and
-- there is no owner method call until the player confirms a valid quote.
S.Net.drivers={}
local owner={addr="Hazel",key="hazel",price=23500,dest="Ironforge",state="open",seats=2,
    via="WHISPER",heard=GetTime(),mapID=1455,x=.25,y=.42,faction="A"}
local requests=0
local function blocked() requests=requests+1 end
local listeners={}
Wuber={db={},API={Drivers=function() return {owner,owner} end},Ping=blocked,RequestRide=blocked,
    Listen=function(k,fn) listeners[k]=fn end}
function C_AddOns.IsAddOnLoaded(name) return name=="Wuber",name=="Wuber" end
fire("ADDON_LOADED","Wuber")
map:Show()
pins=refresh()
assert(#pins==1 and pins[1].total==1 and shown==3)
pins[1]:run("OnMouseDown","LeftButton")
owner.key="Hazel"
pins[1]:run("OnClick","LeftButton")
assert(F.app==last and requests==0)
owner.key="hazel"
pins=refresh()
ui.press(pins[1])
assert(S.Current()=="details" and text("2g 35s") and requests==0)
quiet()
F:Back()
assert(F.app=="map" and #markers()==1,"bridge available on both maps")
F:Home()
offer("Hazel","Ironforge",1455,.81,.45,13000)
pins=refresh()
assert(#pins==1 and pins[1].total==1 and pins[1].point[4]>720,"native ownership wins once")
S.Net.drivers.hazel=nil
owner.via="CHANNEL"
owner.heard=GetTime()-149.5
pins=refresh()
assert(#pins==1)
wait(1.5)
assert(#nativePins()==0,"owner expires without a notification")
owner.heard=GetTime()
listeners.DRIVERS()
wait(.3)
assert(#nativePins()==1)
S.SetWuberEnabled(false)
wait(1.3)
assert(#nativePins()==0 and requests==0)
map:Hide()
quiet()
print("PASS phone and Blizzard maps, 12 locales, two themes, native and Wuber pins, clustering, quote guards, pan, zoom, keyboard, PvP")
