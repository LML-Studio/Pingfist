-- Simulated visible phone and installed file order. All traffic stays in memory.
local ui=dofile("tests/alpha/wow.lua")
local queries,throttle={},false
local food={}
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
function C_AddOns.IsAddOnLoaded() return false,false end
C_Timer.After=C_Timer.NewTimer
C_ChatInfo={
    RegisterAddonMessagePrefix=function() return true end,
    SendAddonMessage=function(prefix,msg,route)
        if prefix=="SOULBER" or prefix=="WUBER" then
            if msg==(prefix=="SOULBER" and "EXE~1~e1~a~A" or "E~1~e1~a~A") then
                assert(route=="CHANNEL")
                food[#food+1]=prefix
                return throttle and 3 or 0
            end
            assert(msg:match("^Q~1~") and route=="CHANNEL","unexpected discovery side effect")
            queries[#queries+1]=prefix
            return throttle and 3 or 0
        end
        return 0
    end,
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
local function caption(label)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==label then return true end
    end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
wait(4)
assert(S.ready and S.IsTownMap() and #queries==0 and #food==0 and not S.DiscoveryStatus())
P:AppCommand("soulber","legacy")
wait(2)
assert(S.Current()=="legacy" and #queries==0 and #food==0 and not S.DiscoveryStatus())
P:AppCommand("soulber","network")
wait(2)
assert(S.Current()=="network" and #queries==0 and #food==0 and not S.DiscoveryStatus())
for _,app in ipairs({"call","doughdash","home"}) do
    F:Open(app)
    wait(.3)
    assert(#queries==0 and not S.DiscoveryStatus(),app)
end
assert(#food==2 and food[1]=="SOULBER" and food[2]=="WUBER")
local function opened(app)
    queries={}
    F:Open(app)
    local left,count,done=S.DiscoveryStatus()
    assert(left==15 and count==0 and not done,app)
    assert(queries[1]=="SOULBER" and queries[2]=="WUBER" and #queries==2)
    assert(caption(S.WorldL("Searching %ds"):format(15).."   /   "..S.WorldL("Offers %d"):format(0)))
end
opened("soulber")
wait(2)
S.Go("stops")
F:Refresh()
wait(16)
assert(S.Current()=="stops" and #queries==2)
assert(caption(S.WorldL("Search complete").."   /   "..S.WorldL("Offers %d"):format(0)))
-- A long destination list uses the same vertical viewport, not a pager.
S.Go("places")
local pane=assert(F.messageScroll,"missing long list")
assert(pane.max>0 and pane.position==0)
pane:move(pane.max,true)
local endAt=pane.max
S.Go("saved")
S.Back()
assert(S.Current()=="places" and F.messageScroll.position==endAt)
S.Back()
S.Back()
wait(4)
assert(#queries==2 and S.Current()=="ride")
local exits={
    function() F:Dock() end,
    function() F:Off() end,
    function() F:Open("doughdash") end,
    function() F:Home() end,
    function() F:Switch(false) F:Switch(true) end,
    function() F.root:Hide() F.root:Show() F:Refresh() end,
    function() fire("PLAYER_LEAVING_WORLD") fire("PLAYER_ENTERING_WORLD") end,
    function() iPeelEscape:Hide() end,
}
for i,exit in ipairs(exits) do
    queries,throttle={},true
    F:Open("soulber")
    assert(#queries==1 and S.DiscoveryStatus()==15,"throttle "..i)
    exit()
    throttle=false
    assert(not S.DiscoveryStatus(),"immediate stop "..i)
    wait(17)
    assert(#queries==1 and not S.DiscoveryStatus(),"no background retry "..i)
end
opened("map")
wait(5)
F:Refresh()
wait(12)
assert(#queries==2 and S.DiscoveryStatus()==0)
F:Dock()
assert(not S.DiscoveryStatus())
wait(20)
assert(#queries==2)
-- The instance API can change before PLAYER_LEAVING_WORLD. A PvE instance
-- still supports Taxi but must not release the outdoor Map's queued probes.
local outside=IsInInstance
for _,kind in ipairs({"party","raid","scenario"}) do
    queries,throttle={},true
    F:Open("map")
    assert(#queries==1 and S.DiscoveryStatus()==15,"outdoor Map throttle")
    IsInInstance=function() return true,kind end
    throttle=false
    wait(17)
    assert(S.IsTownMap() and #queries==1 and not S.DiscoveryStatus(),"outdoor retry in "..kind)
    assert(not S.DiscoveryRetry() and #queries==1,"manual Map query in "..kind)
    opened("soulber")
    F:Dock()
    IsInInstance=outside
    wait(17)
    assert(#queries==2 and not S.DiscoveryStatus(),"no restart on instance exit")
end
live=true
F:Open("map")
wait(3)
assert(not S.DiscoveryStatus() and #queries==2,"no discovery on a battleground")
print("PASS explicit phone routes, localized countdown and result, dock, hide, switch, power, load and dismissal")
