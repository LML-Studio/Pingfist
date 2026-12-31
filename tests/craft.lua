-- BonkBay in two isolated phone clients. Only synthetic books and identities.
-- The optional capture hook reads the actual Lua frames, without writing player data.
local sealed={}
local spellNames={
    [7418]="Enchant Bracer - Minor Health",[7420]="Enchant Chest - Minor Health",
    [7428]="Enchant Bracer - Minor Deflection",[7443]="Enchant Chest - Minor Mana",
    [7457]="Enchant Bracer - Minor Stamina",[7779]="Enchant Bracer - Minor Agility",
}
local items={[6042]="Iron Shield Spike",[7967]="Mithril Shield Spike",[7969]="Mithril Spurs",
    [12645]="Thorium Shield Spike",[10940]="Strange Dust",[10938]="Lesser Magic Essence"}
local function client(name,peer,artisan)
    local e=setmetatable({},{__index=_G})
    e._G=e
    e.combat=false
    local function load(file) return setfenv(assert(loadfile(file)),e) end
    local ui=load("tests/alpha/wow.lua")()
    local c={name=name,e=e,ui=ui,sent={},count=3}
    local api=getmetatable(e.UIParent).__index
    if measureCraft then
        function api:GetUnboundedStringWidth() return measureCraft(self) end
        function api:GetStringHeight() return measureCraftHeight(self) end
    end
    function e.GetLocale() return "enUS" end
    function e.date(pattern,t)
        if pattern=="%H:%M" and not t then return "12:34" end
        return os.date(pattern,t)
    end
    function e.GetRealmID() return 123 end
    function e.GetCurrentRegion() return 1 end
    function e.GetNormalizedRealmName() return "Demo" end
    function e.GetRealmName() return "Demo" end
    function e.GetServerTime() return 1800000000+math.floor(e.GetTime()) end
    function e.UnitFullName(u)
        if u=="player" then return name,"Demo" end
        if u=="party1" then return peer,"Demo" end
    end
    function e.IsInGroup(category) return category~=2 and not c.solo end
    function e.IsInRaid() return false end
    function e.GetNumGroupMembers() return c.solo and 0 or 2 end
    function e.UnitIsConnected() return true end
    function e.issecretvalue(v) return v==sealed end
    function e.C_AddOns.IsAddOnLoaded() return false,false end
    c.channel=artisan and 7 or 3
    function e.GetChannelName(label)
        if label=="iPeelBonkBay" and c.joined then return c.channel,label end
        return 0
    end
    function e.JoinTemporaryChannel(label)
        if label~="iPeelBonkBay" then return false end
        c.joined=true
        return true
    end
    function e.LeaveChannelByName(label)
        if label=="iPeelBonkBay" then c.joined=false end
    end
    e.C_FriendList={IsIgnored=function() return false end}
    e.C_ChatInfo={
        RegisterAddonMessagePrefix=function() return 0 end,
        InChatMessagingLockdown=function() return false end,
        SendAddonMessage=function(prefix,msg,route,to)
            if prefix=="iPeelBonk1" then
                assert(route=="PARTY" and not to or route=="WHISPER" and to==peer or
                    route=="CHANNEL" and c.joined and to==c.channel)
                c.sent[#c.sent+1]={prefix,msg,route,name.."-Demo"}
            end
            return 0
        end,
    }
    function e.GetProfessions() if artisan and not c.closed then return 1,2 end end
    function e.GetProfessionInfo(i) return "",0,300,300,0,0,i==1 and 333 or 164 end
    function e.GetItemInfo(id) return items[id] end
    function e.GetSpellInfo(id) return spellNames[id] end
    function e.GetItemCount(id) return id==10940 and c.count or 1 end
    local function no() return false end
    e.C_TradeSkillUI={
        IsTradeSkillLinked=no,IsTradeSkillGuild=no,IsTradeSkillGuildMember=no,IsNPCCrafting=no,
        GetBaseProfessionInfo=function() return {professionID=333} end,
        GetAllRecipeIDs=function() return {7418,7420,7428,7443,7457,7779} end,
        GetRecipeInfo=function(id) return {recipeID=id,name=spellNames[id],learned=true} end,
        GetRecipeSchematic=function(id)
            return {recipeID=id,reagentSlotSchematics={
                {required=true,reagentType=1,quantityRequired=2,reagents={{itemID=10940}}},
                {required=true,reagentType=1,quantityRequired=1,reagents={{itemID=10938}}},
            }}
        end,
    }
    e.PingfistDB={reduce=true,phone={startup=false},craft={rates={E7418={on=true,own=-1,supplied="bad"}}}}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
        if file=="LocalMusic.lua" then e.P.localMusic={}
        elseif file=="LocalPhotos.lua" then e.P.localPhotos={}
        elseif file then
            load("iPeel/"..file)("iPeel",e.P)
        end
    end
    e.fire("PLAYER_LOGIN")
    e.fire("PLAYER_ENTERING_WORLD")
    e.advance(4)
    e.flush()
    local P,F,C=e.P,e.P.Phone,e.P.Craft
    c.F,c.C,c.W,c.db=F,C,C.Wire,P.db.craft
    assert(F.apps.craft and not c.W.active and #c.sent==0)
    function c:locale(code,theme)
        P.db.language=code
        P:InitLanguage()
        F.db.theme=theme
        F:Open("craft")
    end
    function c:wait(t)
        for _=1,math.ceil((t or .25)/.25) do e.advance(.25) e.flush() end
    end
    function c:deliver(to)
        assert(#self.sent>0,"no packet")
        local msg=table.remove(self.sent,1)
        if msg[3]=="CHANNEL" then
            assert(to.joined)
            to.e.fire("CHAT_MSG_ADDON",msg[1],msg[2],msg[3],msg[4],"",0,to.channel,"iPeelBonkBay")
        else to.e.fire("CHAT_MSG_ADDON",unpack(msg)) end
        to:wait()
    end
    function c:shot(key)
        assert(F.app=="craft" and F.bar.title.text=="BonkBay",key)
        local hits={}
        for _,k in ipairs({"Button","Text","Image","Box","EditBox"}) do
            local pool=F.pool[k]
            for i=1,pool and pool.used or 0 do
                local obj=pool[i]
                if obj:IsVisible() then
                    local x,y,w,h=obj.point[4],-obj.point[5],obj.width,obj.height
                    assert(x>=0 and y>=0 and x+w<=376 and y+h<=640,"bounds "..key.." "..k.." "..y)
                    if k=="Button" or k=="EditBox" then
                        assert(h>=44 and w>=44,key)
                        for _,b in ipairs(hits) do
                            assert(x+w<=b[1] or y+h<=b[2] or x>=b[3] or y>=b[4],"overlap "..key)
                        end
                        hits[#hits+1]={x,y,x+w,y+h}
                    end
                end
            end
        end
        if captureCraft then captureCraft(key,ui.frames,F,P.uiLocale,F.db.theme) end
    end
    function c:at(x,y)
        for i=1,F.pool.Button.used do
            local b=F.pool.Button[i]
            if b:IsVisible() and b.point[4]==x and -b.point[5]==y then return b end
        end
        error("Missing control "..x.." "..y)
    end
    function c:tap(x,y) ui.press(self:at(x,y)) end
    function c:key(x,y)
        local target=self:at(x,y)
        for _=1,F.pool.Button.used do
            F:Key("NEXT")
            if F.pool.Button[F.current]==target then
                assert(F.focusRing:IsShown())
                F:Key("USE")
                return
            end
        end
        error("missing keyboard target")
    end
    function c:input(v,i)
        local f=F.pool.EditBox[i or 1]
        assert(f:IsVisible())
        f:SetFocus()
        f:SetText(v)
        f:run("OnTextChanged",true)
        return f
    end
    function c:has(txt)
        for i=1,F.pool.Text.used do
            local obj=F.pool.Text[i]
            if obj:IsVisible() and obj.text==txt then return true end
        end
    end
    return c
end
local seller=client("Copper Cog","Moss Bell",true)
local buyer=client("Moss Bell","Copper Cog",false)
local F=seller.F
local function pair(language,theme)
    local a,b=seller,buyer
    local skew=a.e.GetTime()-b.e.GetTime()
    if skew>0 then b:wait(skew) elseif skew<0 then a:wait(-skew) end
    a.solo,b.solo=false,false
    a:locale(language,theme)
    b:locale(language,theme)
    a:shot("home")
    a:tap(188,450)
    a:shot("market")
    F:Back()
    assert(not a.joined and not a.W.active)
    a:at(12,326).probeHover=true
    a:shot("hover")
    a:at(12,326).probeHover=nil
    a:at(12,326):run("OnMouseDown","LeftButton")
    a:shot("press")
    F:Interrupt()
    a:at(12,326):run("OnClick","LeftButton")
    assert(a:at(12,326))
    F:Key("NEXT")
    F:Key("NEXT")
    F:Key("USE")
    assert(#a.sent==0 and #a.C.Listings()==0)
    a:shot("shop")
    assert(not a:at(12,566):IsEnabled())
    local armed=a:at(12,210)
    armed:run("OnMouseDown","LeftButton")
    a:input("健康")
    armed:run("OnMouseUp","LeftButton")
    armed:run("OnClick","LeftButton")
    assert(F.pool.EditBox[1]:GetText()=="健康" and a:has(a.C.L("noMatch")))
    a:input("")
    F:Key("FOCUS")
    assert(F.pool.EditBox[1]:HasFocus())
    local e=a:input("dust%")
    assert(e:HasFocus() and a:has(a.C.L("noMatch")))
    a:shot("miss")
    a:input("miNor health")
    assert(a:has(spellNames[7418]) and not a:has(spellNames[7428]))
    a:tap(316,102)
    a:tap(260,510)
    a:tap(12,510)
    a:tap(228,158)
    a:shot("smith")
    assert(a:has(items[7969]) and not a:has(spellNames[7418]))
    a:tap(12,4)
    a:input("spurs")
    a:tap(12,210)
    a:tap(12,136)
    a:input("210",2)
    a:tap(12,502)
    assert(a.db.rates.B7969.on and a.db.rates.B7969.own==0)
    a:tap(80,158)
    a:input("deflection")
    a:tap(12,210)
    a:tap(12,136)
    a:input("9999999999")
    a:tap(12,502)
    assert(F.toast.caption.text==a.C.L("invalid") and not a.db.rates.E7428)
    F.toast:Hide()
    a:input("500"):run("OnTabPressed")
    assert(F.pool.EditBox[2]:HasFocus())
    a:input("1650",2)
    a:shot("edit")
    a.count=1
    a.e.fire("BAG_UPDATE_DELAYED")
    a:wait(.5)
    assert(a:has(a.C.L("short")) and F.pool.EditBox[2]:HasFocus() and F.pool.EditBox[2]:GetText()=="1650")
    a.count=3
    a.e.fire("BAG_UPDATE_DELAYED")
    a:tap(188,136)
    a:shot("materials")
    assert(a:has("3 / 2"))
    F:Back()
    a:tap(12,502)
    assert(#a.C.Listings()==2 and a.C.Listings()[1].supplied==1650)
    a:tap(12,210)
    a:input("111"):run("OnEscapePressed")
    assert(not F.pool.EditBox[1]:HasFocus() and F.pool.EditBox[1]:GetText()=="500")
    a:input("111")
    a:tap(12,566)
    assert(a.C.Listings()[1].own==500)
    a:tap(316,102)
    a:tap(12,158)
    a:tap(12,4)
    assert(a.C.Listings()[1].stock==nil and a.C.Listings()[1].supplied==nil)
    a:tap(12,4)
    assert(a.C.Listings()[1].supplied==1650)
    a.count=1
    a.e.fire("BAG_UPDATE_DELAYED")
    assert(a.C.Listings()[1].stock==false and a.C.Listings()[1].supplied==nil)
    a.count=3
    a.e.fire("BAG_UPDATE_DELAYED")
    assert(a.C.Listings()[1].supplied==1650)
    assert(a:at(12,566):IsEnabled())
    a:tap(12,566)
    assert(not a.W.active)
    a:shot("consent")
    assert(a:has(spellNames[7428]) and a:has(items[7969]))
    F:Back()
    assert(not a.W.active)
    a:tap(12,566)
    a:tap(12,498)
    assert(a.W.sharing and #a.sent==0,F.toast.caption.text)
    a:wait(3.5)
    a:shot("open")
    assert(a:has(a.C.L("lockedScan")) and a.db.supply and a.W.sharing)
    F.toast:Hide()
    b:key(12,200)
    b:shot("customer")
    assert(not b.W.active and #b.sent==0)
    b:key(192,4)
    b:shot("waiting")
    b:deliver(a)
    a:deliver(b)
    assert(#b.W.Offers()==2 and #a.ui.sends==0 and #b.ui.sends==0)
    b:shot("offers")
    b:input("CoG")
    assert(b:has(items[7969]) and b:has(spellNames[7428]) and #b.sent==0)
    b:input("deflection")
    b:key(12,210)
    b:key(214,180)
    assert(b:has("3 / 2") and b:has(items[10940]))
    b:shot("buyer-materials")
    b.F:Key("BACK")
    b:key(12,310)
    b:shot("quote")
    assert(#b.sent==0)
    b:key(12,502)
    assert(b.W.Orders()[1].price==1650 and b.W.Orders()[1].provided)
    b:deliver(a)
    assert(a.W.Orders()[1].state=="pending" and #a.sent==0)
    a:wait(3.5)
    a:tap(212,566)
    a:shot("requests")
    a:tap(12,68)
    a:shot("incoming")
    a.count=0
    a:tap(192,502)
    assert(#a.sent==0 and a.W.Orders()[1].state=="pending" and F.toast.caption.text==a.C.L("stale"))
    F.toast:Hide()
    a.count=3
    a:key(192,502)
    a:deliver(b)
    assert(b.W.Orders()[1].state=="accepted")
    a:wait(3.5)
    b:wait(3.5)
    b:tap(12,68)
    b:shot("accepted")
    b.F:Back()
    b.F:Back()
    b:input("spurs")
    b:tap(12,210)
    b:shot("spurs")
    b:tap(214,180)
    assert(b:has("1 / 1"))
    b.F:Back()
    b:tap(12,502)
    b:deliver(a)
    F:Back()
    a:tap(12,68)
    assert(a.W.Orders()[1].price==0)
    a:tap(12,502)
    a:deliver(b)
    assert(b.W.Orders()[1].state=="declined")
    assert(not F.toast:IsShown())
    a:shot("declined")
    F:Back()
    F:Back()
    a:tap(12,566)
    assert(not a.W.sharing)
    a:tap(232,4)
    assert(not a:has(a.C.L("lockedScan")))
    F:Back()
    F:Back()
    assert(F.app=="media")
    a.W.Stop()
    b.W.Stop()
    b.F:Open("media")
    a:wait(17)
    b:wait(17)
    a.db.supply=false
    a.db.rates={}
    a.F.toast:Hide()
    b.F.toast:Hide()
end
for _,code in ipairs(seller.e.P.uiLanguages) do
    for _,theme in ipairs({"Lake","Light"}) do pair(code,theme) end
end
seller.e.SlashCmdList.IPEEL("apps")
assert(F.app=="media" and seller:has("BonkBay"))
seller:tap(135,295)
assert(F.app=="craft" and not seller.W.active)
F:Back()
assert(F.app=="media")
for _,cmd in ipairs({"bonkbay","craft"}) do
    seller.e.SlashCmdList.IPEEL(cmd)
    assert(F.app=="craft")
    F:Back()
end
-- A separate shield application and customer-side expiry. Keep this outside
-- the per-language loop so the twenty-four paired journeys stay identical.
seller:locale("enUS","Light")
buyer:locale("enUS","Light")
local delta=seller.e.GetTime()-buyer.e.GetTime()
if delta>0 then buyer:wait(delta) elseif delta<0 then seller:wait(-delta) end
seller:tap(12,326)
seller:tap(228,158)
seller:tap(12,210)
seller:tap(12,136)
seller:tap(12,502)
seller:tap(12,566)
seller:tap(12,498)
buyer:tap(12,200)
buyer:tap(192,4)
buyer:deliver(seller)
seller:deliver(buyer)
buyer:tap(12,210)
buyer:shot("spike")
buyer:tap(12,502)
buyer:deliver(seller)
buyer:tap(12,68)
buyer:wait(91)
assert(buyer:has(buyer.C.L("expired")))
buyer:shot("expired")
seller.W.Stop()
buyer.W.Stop()
F:Open("media")
seller.db.rates={}
seller.closed=true
seller:locale("enUS","Lake")
seller:tap(12,326)
seller:shot("unavailable")
assert(#seller.C.Listings()==0)
seller.closed=false
seller:tap(232,4)
seller:tap(12,210)
seller:tap(12,136)
seller:tap(12,502)
assert(#seller.C.Listings()==1)
seller:tap(12,4)
assert(seller.C.Listings()[1].supplied==nil)
seller.e.fire("SKILL_LINES_CHANGED")
seller:wait()
assert(#seller.C.Listings()==0)
seller:tap(232,4)
assert(#seller.C.Listings()==1)
seller:tap(12,210)
F:Home()
F:Open("craft")
assert(seller:at(12,200) and #seller.sent==0)
seller.solo=true
seller:tap(12,200)
seller:tap(192,4)
assert(not seller.W.active and #seller.sent==0)
-- Independent, ungrouped phones can meet via one explicitly joined market.
seller.F.toast:Hide()
seller.F:Back()
buyer.solo=true
local function marketPair(code,theme)
    seller.F:Open("media")
    buyer.F:Open("media")
    seller:locale(code,theme)
    buyer:locale(code,theme)
    local skew=buyer.e.GetTime()-seller.e.GetTime()
    if skew>0 then seller:wait(skew) elseif skew<0 then buyer:wait(-skew) end
    assert(not seller.joined and not buyer.joined and seller.solo and buyer.solo)
    seller:tap(188,450)
    seller:tap(12,496)
    assert(seller.joined and seller.W.market and not seller.W.sharing)
    seller:shot("market-home")
    seller:tap(12,326)
    seller:tap(12,566)
    seller:shot("market-review")
    seller:tap(12,498)
    assert(seller.W.sharing and #seller.sent==0)
    buyer:tap(12,200)
    buyer:tap(12,4)
    buyer:tap(12,496)
    buyer:shot("market-find")
    assert(buyer.joined and buyer.W.market and #buyer.sent==0)
    buyer:tap(192,4)
    buyer:deliver(seller)
    seller:deliver(buyer)
    assert(#buyer.W.Offers()==0)
    seller:wait(.75)
    seller:deliver(buyer)
    assert(#buyer.W.Offers()==1)
    buyer:shot("market-offer")
    buyer:tap(12,210)
    buyer:tap(12,502)
    buyer:deliver(seller)
    seller:tap(212,566)
    seller:tap(12,68)
    seller:tap(192,502)
    seller:deliver(buyer)
    assert(buyer.W.Orders()[1].state=="accepted")
    -- Off followed by an immediate wake must clear both channel and stall.
    -- Replaying a fresh query into the frame cannot restart either one.
    seller.F:Dock()
    assert(seller.W.sharing and seller.W.market)
    seller.F:Off()
    seller.F:Home()
    assert(not seller.W.active and not seller.W.sharing and not seller.W.market and not seller.joined)
    buyer:wait(16)
    seller:wait(16)
    assert(buyer.W.Find())
    local q=table.remove(buyer.sent,1)
    seller.e.fire("CHAT_MSG_ADDON",q[1],q[2],"CHANNEL",q[4],"",0,seller.channel,"iPeelBonkBay")
    seller:wait(1.5)
    assert(#seller.sent==0 and not seller.W.active)
    buyer.F:Back()
    buyer.F:Back()
    buyer:tap(188,450)
    buyer:tap(12,496)
    assert(not buyer.joined and not buyer.W.active and #buyer.W.Orders()==0)
    assert(not seller.joined and #buyer.ui.sends==0 and #seller.ui.sends==0)
    buyer:wait(17)
end
for _,code in ipairs(seller.e.P.uiLanguages) do
    for _,theme in ipairs({"Lake","Light"}) do marketPair(code,theme) end
end
-- A pre-existing channel is left untouched and the user sees a reminder.
seller:locale("enUS","Light")
seller.joined=true
seller:tap(188,450)
seller:tap(12,496)
seller:tap(188,450)
seller:tap(12,496)
assert(seller.joined and not seller.W.active and seller:has(seller.C.L("checkExit")))
seller:shot("check-exit")
seller:wait(12)
seller.joined=false
seller:tap(188,450)
seller:tap(12,496)
seller:tap(12,326)
seller:tap(12,566)
seller:tap(12,498)
assert(seller.W.sharing and seller.W.market and seller.joined)
seller.F:Switch(false)
assert(not seller.W.active and not seller.joined and not seller.F.active)
seller.F:Switch(true)
assert(not seller.W.active and not seller.joined and seller.F.active)
for id,row in pairs(seller.C.labels) do
    assert(#row==10,id)
    for i=1,10 do assert(#row[i]>0 and not row[i]:find("[|%z\1-\31\127]"),id) end
end
print("PASS BonkBay | 2 isolated phones, group and ungrouped market, 12 languages, 2 themes, geometry, choice, search, terms, stock, agreement, refusal, invalidation")
