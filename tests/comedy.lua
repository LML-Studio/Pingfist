-- Exercise the phone's actual labels, not just a list of strings in source.
-- Scores, map transitions and local identity are synthetic.
local ui=dofile("tests/alpha/wow.lua")
PingfistDB={phone={startup=false},reduce=true}
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:match("^(%w+%.lua)")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
local F=P.Phone
local function visible(part)
    for _,f in ipairs(ui.frames) do
        if f.kind=="FontString" and f:IsVisible() and tostring(f:GetText()):find(part,1,true) then return f end
    end
end
local function expect(part) return assert(visible(part),"Missing "..part) end
local function tap(label)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        if b:IsVisible() and b.caption:GetText()==label then return ui.press(b) end
    end
    error("Missing button "..label)
end
local function hover(b,part)
    assert(b:IsVisible())
    b:run("OnEnter")
    assert(GameTooltip:IsOwned(b) and GameTooltip:GetText():find(part,1,true),part)
    b:run("OnLeave")
end

P:Config()
expect("Tel'Abim Mobile   /   Phone size")
expect("Unlock to drag the status bar")
hover(P.config.smaller,"gnome pockets")
hover(P.config.larger,"Tauren thumbs")
hover(P.config.phoneSettings,"Wallpaper")
hover(P.config.switches.queue,"compact mode only")
P.config:Hide()

F:Open("clock")
expect("Running timers keep going with iPeel off.")
expect("logged in on this character")
tap("Start")
expect("Ends at")
assert(not visible("needs mana"))
tap("Pause")
expect("PAUSED")
expect("Even time needs mana.")
tap("Cancel")
tap("Stopwatch")
expect("Tap Start to time a corpse run.")
tap("Start")
expect("Tap Lap to record a split.")
advance(1)
tap("Pause")
expect("Resume to record a lap.")
tap("Resume")
tap("Lap")
assert(not visible("record a split"))
tap("Alarms")
expect("Let the peons sleep.")
local function enter(text)
    local input=F.pool.EditBox[1]
    assert(input:IsVisible())
    input:SetText(text)
    input:run("OnEnterPressed")
end
enter("13:24")
expect("13:24")
assert(not visible("peons"))
tap("Remove")
expect("Let the peons sleep.")

-- A missing value must never trigger a joke about a measured zero.
F:Open("stats")
tap("iPeel")
expect("This character's log.")
tap("Trends")
expect("No matches in this view")
expect("Boasts don't count.")
expect("Forever provides totals only.")
tap("Rank")
expect("Waiting for Forever rank data")
assert(not visible("on strike"))
local level=14
C_MajorFactions={GetMajorFactionProgressionInfo=function()
    return {renownLevel=level,maxLevel=14,renownReputationEarned=0,renownLevelThreshold=900}
end}
F:Refresh()
expect("You outrank the ladder.")
level=1
P.teamKnown,P.horde=true,false
local standing=5
C_Reputation={GetFactionDataByID=function(id)
    return {name="Test faction",factionID=id,reaction=standing,currentStanding=standing==8 and 42000 or 4000,
        currentReactionThreshold=standing==8 and 42000 or 3000,nextReactionThreshold=standing==8 and 43000 or 9000}
end}
F:Open("factionDetail")
tap("WSG")
tap("History")
expect("No games logged")
expect("Your last 20 BGs")
tap("Progress")
expect("Finish a BG with readable reputation.")
assert(not visible("Tough crowd"))
F:Dock()
P:ShowLobby()
expect("Ink budget intact.")
P.lobby:Hide()
P:Dashboard():Add({code="WSG",result=1})
F:Open("factionDetail")
expect("No matching rep readings")
assert(not visible("Tough crowd"))
P:Dashboard():Add({code="WSG",result=1,rp=0,rep=0,repID=890})
F:Open("stats")
tap("Rank")
expect("0 RP at this pace.")
F:Open("factionDetail")
expect("0 rep measured. Tough crowd.")
tap("Forecast")
tap("Losses only")
expect("Need a loss with rep data. Don't volunteer.")
tap("Progress")
standing=8
F:Refresh()
expect("Exalted! They wave first now.")
F:Dock()
P:ShowLobby()
ui.press(P.lobby.tabs.rep)
ui.press(P.lobby.views.rep.maps.WSG)
expect("Goal reached. Now tell them about your alt.")
P.lobby:Hide()

-- Every suggestion is a working search on that very map. Searching must
-- never call a location, including the direct carrier route in Warsong.
local phase=2
C_PvP={GetActiveMatchState=function() return phase end}
local maps={WSG=489,AB=529,DS=2997,AV=30}
function GetInstanceInfo() return P.mapNames[P.mapCode],"pvp",nil,nil,nil,nil,nil,maps[P.mapCode] end
live=true
for _,code in ipairs(P.order) do
    P.mapCode,phase=code,2
    F:Open("map")
    expect("Gates closed. Explore")
    phase=3
    F:Open("map")
    expect(code=="WSG" and "report the enemy carrier" or "choose a call")
    tap("Places")
    enter("zzz")
    local hint=expect("No matching places.")
    enter(assert(hint:GetText():match("Try '([^']+)'")))
    assert(not visible("No matching places."))
    expect("1-")
end
assert(#ui.sends==0)
print("PASS iPeel settings, clock prompts, rank and rep boundaries, tablet and four map search hints")
