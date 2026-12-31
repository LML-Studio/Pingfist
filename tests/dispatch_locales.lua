-- Exercise the nested Taxi pages with the same phone and dictionary used by
-- EQuestFax and SpotiFight. Fake data deliberately collides with a UI label.
local ui=dofile("tests/alpha/wow.lua")
function C_AddOns.IsAddOnLoaded() return false,false end
function GetRealZoneText() return "Settings" end
function GetZoneText() return "Settings" end
function GetSubZoneText() return "" end
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file=="LocalMusic.lua" then P.localMusic={}
    elseif file=="LocalPhotos.lua" then P.localPhotos={}
    elseif file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F,S=P.Phone,P.Mobility
assert(S.ready and #P.uiLanguages==12)
C_Reputation={
    GetNumFactions=function() return 1 end,
    GetFactionDataByIndex=function()
        return {factionID=51,name="Settings",reaction=8,isHeader=false}
    end,
}
local function visible(label)
    for _,kind in ipairs({"Text","Button"}) do
        local pool=F.pool[kind]
        for i=1,pool.used do
            local item=pool[i]
            if item:IsVisible() and (item.caption or item):GetText()==label then return end
        end
    end
    error(P.uiLocale.." / "..F.app.." missing "..label)
end
local function check(...)
    for i=1,select("#",...) do
        local key=select(i,...)
        assert(P.phoneStrings[key] or P.translations[key],key)
        visible(P.L(key))
    end
end
for _,code in ipairs(P.uiLanguages) do
    P.db.language=code
    P:InitLanguage()
    assert(P.uiLocale==code)
    S.Open("ride")
    check("Need a ride?","Offer a ride","Browse destinations and fares","Set a fare for your location")
    ui.press(F.pool.Button[1])
    assert(S.Current()=="stops")
    check("Where to?","Find drivers","Search & sort","All stops","Post a request","Quick stops","Rides","Drive")
    visible(P.L("From %s"):format("Settings"))
    S.Open("ride")
    ui.press(F.pool.Button[2])
    assert(S.Current()=="drive")
    check("YOUR LOCATION","Your fare","Type gold or coins","Go live")
    visible(P.L("Off duty"))
    assert(S.ShiftLabel("Live")==((code=="enUS" or code=="enGB") and "Live" or P.L("Listing live")))
    for _,key in ipairs({"Sending","Not listed","Send unconfirmed","Retry pending","Waiting for channel","Paused"}) do
        assert(S.ShiftLabel(key)==P.L(key))
    end
    visible("Settings")
    F:Open("reputation")
    check("Azeroth credit score","Fictional  ·  Private","How it works","Debt collectors","Standings")
    visible(P.L("%d rated  ·  %d unrated"):format(1,0))
    F:Open("equestList")
    visible("Settings")
    F:Open("music")
    check("Library","Automatic music","Open World","Dungeon","Boss","Fanfare","Music off")
    local power
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.face.file==F.path.."sfPower.tga" then power=b end
    end
    assert(power):run("OnEnter")
    assert(GameTooltip:GetText():find(P.L("Turn on"),1,true)==1)
    power:run("OnLeave")
    assert(not S.errorCount and #ui.sends==0)
end
print("PASS 12 phone locales across Taxi, EQuestFax and SpotiFight, including raw place and faction names")
