-- Synthetic phone only. The optional offline renderer consumes these same frames.
local ui=dofile("tests/alpha/wow.lua")
local t=1800018000
local coins=12844721
local language=bankLocale or "enUS"
local function era(n) return t-86400*n end
local player="Player-1-AACC"
function GetLocale() return language end
function UnitGUID(unit) if unit=="player" then return player end end
function GetServerTime() return t end
function GetRealmName() return "Highwater" end
function UnitName(unit) if unit=="player" then return "Briny","Banks" end end
function GetMoney() return coins end
function GetInboxNumItems() return attached and 1 or 0 end
function GetInboxHeaderInfo() return nil,nil,nil,nil,attached,0 end
function GetInboxInvoiceInfo() return "seller",nil,nil,580000,nil,1120,29000 end
local take
function TakeInboxMoney() end
local hook=hooksecurefunc
function hooksecurefunc(owner,key,fn)
    if owner=="TakeInboxMoney" then take=key return end
    return hook(owner,key,fn)
end
local api=getmetatable(UIParent).__index
if measure then
    function api:GetUnboundedStringWidth() return measure(self) end
    function api:GetStringHeight() return measureHeight(self) end
end
local old=date
function date(fmt,at) return old(fmt,at or t) end
PingfistDB={reduce=true,language=language}
for line in io.lines("iPeel/iPeel.toc") do
    local filename=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if filename=="LocalMusic.lua" then P.localMusic={}
    elseif filename=="LocalPhotos.lua" then P.localPhotos={}
    elseif filename then assert(loadfile("iPeel/"..filename))("iPeel",P) end
end
local B,F=P.Bank,P.Phone
local prev={first=era(35),seen=era(1),money=coins,days={},log={}}
for i=1,30 do
    if i~=4 and i~=13 and i~=19 then
        local amount=coins-i*83000+(i%6)*92000+math.floor(422500*math.sin(i))
        prev.days[#prev.days+1]={at=era(i),money=amount,sources={}}
    end
end
iPeelBankDB={schema=1,wallets={[player]=prev}}
for i,n in ipairs({"Barnacle","Quahog","Doubloon","Briny Banks","Seashell","Sand Dollar"}) do
    local balance=i>=5 and 0 or math.floor(19324563/i)
    iPeelBankDB.wallets["Player-2-000"..i]={name=n,realm="Surfwatch",seen=era(i),first=era(i),money=balance,
        days={{at=era(i),money=balance,sources={}}}}
end
-- A real legacy zero and an indistinguishable logout or spend should
-- look different. Leave the raw account record unchanged while viewing.
local oldWallet=iPeelBankDB.wallets["Player-2-0006"]
oldWallet.log={{at=oldWallet.seen,kind="Other",delta=-4400}}
oldWallet.days[1].sources["-Other"]=-4400
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
F:Open("bank")
local function find(x,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() and b.point[4]==x and -b.point[5]==y then return b end
    end
end
local function press(x,y)
    local b=find(x,y)
    assert(b,"missing button "..x.."/"..y)
    ui.press(b)
end
local function visible(text)
    for _,v in ipairs(ui.frames) do
        if v.kind=="FontString" and v.text==text and v:IsVisible() then return true end
    end
end
local function shot(id)
    advance(.4)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        local x,y,w,h=b.point[4],-b.point[5],b.width,b.height
        assert(x>=0 and y>=0 and x+w<=376 and y+h<=640 and w>=40 and h>=40,id)
        for j=1,i-1 do
            local a=buttons[j]
            assert(x>=a.point[4]+a.width or x+w<=a.point[4] or y>=-a.point[5]+a.height or y+h<=-a.point[5],id.." overlapping controls")
        end
    end
    if dumpPhone then dumpPhone(id,ui.frames,F) end
end
local function delta(n)
    t=t+45
    coins=coins+n
    fire("PLAYER_MONEY")
    advance(2)
    advance(.25)
end
assert(B.current==iPeelBankDB.wallets[player] and B.current.first==prev.first and visible("ClamCents") and #ui.sends==0)
shot("first")
fire("MERCHANT_SHOW")
delta(-156020)
shot("loss")
fire("MERCHANT_CLOSED")
for _,n in ipairs({230000,-21580,38900,88400,-189100,376435,-26930,15212,-188800}) do delta(n) end
fire("QUEST_TURNED_IN",7,390,22018)
delta(22018)
YOU_LOOT_MONEY="You loot %s."
SILVER_AMOUNT="%d Silver"
COPPER_AMOUNT="%d Copper"
LOOT_SLOT_MONEY=2
function GetLootSlotType() return 2 end
function GetNumLootItems() return 1 end
function GetLootSourceInfo() return "Creature-1-2-3",120 end
fire("LOOT_READY")
fire("LOOT_OPENED",false,false)
fire("CHAT_MSG_MONEY","You loot 53 Silver 9 Copper.")
fire("LOOT_CLOSED")
delta(5309)
assert(visible(B.L("Mob loot")))
shot("loot")
attached=552120
fire("MAIL_SHOW")
take(1)
attached=nil
fire("MAIL_INBOX_UPDATE")
delta(552120)
fire("MAIL_CLOSED")
assert(visible(B.L("Auction mail")))
shot("wallet")
local count=#B.current.log
press(225,10)
shot("teller")
for i=1,4 do press(225,10) end
assert(visible(B.L("Shell yeah. Auction cleared.")) and #B.current.log==count)
press(8,354)
shot("in")
assert(visible(B.L("Money in")))
F:Back()
press(191,121)
shot("sources")
press(8,171)
shot("filtered")
F:Key("BACK")
assert(visible(B.L("Sources")))
F:Key("BACK")
shot("activity")
press(252,525)
shot("activity2")
press(8,525)
F:Back()
press(191,354)
shot("out")
press(252,121)
press(8,578)
press(130,160)
shot("week")
press(252,160)
shot("month")
press(8,211)
shot("daily")
press(252,525)
shot("daily2")
press(252,117)
shot("archive")
assert(visible("1 / 13"))
F:Back()
F:Back()
press(8,160)
press(8,211)
shot("readings")
F:Back()
press(252,578)
shot("crew")
assert(visible(B.L("Partial total").."  6/7") and visible(B.L("Log in to confirm")))
press(252,525)
shot("crew2")
local _,_,copper=B.units()
assert(visible(B.L("No data")) and visible("0"..copper))
press(8,357)
shot("legacy")
assert(visible(B.L("Log in to confirm")) and visible(B.L("No data")))
assert(visible(B.L("Other").." (?)") and visible(B.L("Money out").." (?)"))
assert(oldWallet==iPeelBankDB.wallets["Player-2-0006"] and oldWallet.money==0)
F:Back()
press(8,195)
shot("alt")
assert(not find(130,160))
F:Back()
assert(find(8,525))
press(8,525)
press(8,195)
assert(find(130,160))
press(320,4)
shot("help")
press(8,579)
F.db.theme="Light"
F:Refresh()
shot("light")
press(252,160)
shot("lightmonth")
press(130,578)
shot("lightactivity")
F:Back()
F:Key("NEXT")
assert(F.current and F.focusRing:IsVisible())
shot("focus")
F:Key("USE")
assert(visible(B.L("How it works")))
F:Key("BACK")
F:Key("BACK")
assert(F.app=="media" and #ui.sends==0)
assert(visible("ClamCents"))
press(243,295)
assert(F.app=="bank")
coins=99999999999
fire("PLAYER_MONEY")
advance(2)
advance(.3)
shot("large")
F:Open("media")
advance(.4)
F:Open("bank")
assert(find(130,160))
F:Open("media")
P.Phone.db.theme="Lake"
F:Open("bank")
local saved=coins
coins=nil
fire("PLAYER_MONEY")
advance(.5)
shot("stale")
coins=saved
fire("PLAYER_REGEN_ENABLED")
advance(.5)
assert(not B.waiting)
F:Open("bank")
for _,locale in ipairs(P.uiLanguages) do
    P.uiLocale=locale
    F:Refresh()
    assert(visible(B.L("Money in")) and visible(B.L("Activity")))
end
print("ClamCents phone OK",language,#P.uiLanguages,"locales, 2 themes, touch, keyboard, drilldowns, no sends")
