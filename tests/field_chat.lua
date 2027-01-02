-- Actual phone buttons, synthetic fields and memory-only chat APIs.
-- Run from the repository root with Lua 5.1. Never load in the client.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
function api:StartMoving() self.moving=true end
function api:StopMovingOrSizing() self.moving=false end
-- Keep the secure APIs absent for all legacy routing scenarios.
local drafts=0
ChatFrameUtil={OpenChat=function() drafts=drafts+1 end}
combat=false
function InCombatLockdown() return combat end
SLASH_INSTANCE_CHAT1,SLASH_INSTANCE_CHAT2="/i","/bg"
SLASH_RAID_WARNING1="/rw"
local instance,home=LE_PARTY_CATEGORY_INSTANCE,LE_PARTY_CATEGORY_HOME
local groups,leader,assistant,locked,response={[instance]="raid"},nil,false,false,nil
local calls={}
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function IsInGroup(cat) return groups[cat]~=nil end
function IsInRaid(cat) return groups[cat]=="raid" end
function GetNumGroupMembers(cat) return IsInGroup(cat or instance) and 4 or 0 end
function UnitIsGroupLeader(unit,cat)
    return unit=="player" and IsInGroup(cat) and cat==leader
end
function UnitIsGroupAssistant(unit) return unit=="player" and assistant end
C_PvP={GetActiveMatchState=function() return live and 3 or 0 end}
C_ChatInfo={
    InChatMessagingLockdown=function() return locked end,
    SendChatMessage=function(text,channel)
        calls[#calls+1]={text=text,channel=channel}
        if response=="throw" then error("Synthetic client refusal") end
        return response
    end,
}
function C_AddOns.IsAddOnLoaded() return false,false end
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:gsub("\\","/"):match("^([%w/]+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
fire("PLAYER_LOGIN")
assert(P.Mobility.ready and P.Phone.apps.soulber and P.Phone.apps.doughdash,"Nested apps were not loaded")
live=true
fire("PLAYER_ENTERING_WORLD")
advance(6)
assert(#calls==0 and #ui.sends==0 and drafts==0,"Unexpected send at initialization")
local F=P.Phone
local function hint(b,text,left,right)
    local sent=#calls
    local available=P:Budget()
    GameTooltip.lines={}
    b:run("OnEnter")
    assert(GameTooltip:IsShown() and GameTooltip:IsOwned(b),"Missing hint")
    assert(GameTooltip:GetText()==text,GameTooltip:GetText().." / "..tostring(text))
    for i,term in ipairs({left,right}) do
        local line=GameTooltip.lines[i] or ""
        assert(line:find(term,1,true),line.." missing "..term)
    end
    if not right then assert(#GameTooltip.lines==1,"Unexpected second route") end
    b:run("OnLeave")
    assert(not GameTooltip:IsShown() and #calls==sent and P:Budget()==available,"Hover spent a call")
end
local expectedIcons={
    heal="Spell_Holy_FlashHeal",mana="INV_Potion_76",dispel="Spell_Holy_Purify",
    magic="Spell_Holy_DispelMagic",curse="Spell_Nature_RemoveCurse",poison="Spell_Nature_NullifyPoison_02",
    disease="Spell_Nature_NullifyDisease",purge="Spell_Nature_Purge",defend="Ability_Warrior_DefensiveStance",
    guard="Spell_Holy_PowerWordShield",offense="Ability_Warrior_Charge",
}
local function labelled(b,minimum,seen)
    local label=b.caption
    local text=label:GetText()
    assert(text~="" and label.fs>=minimum,text.." / "..tostring(label.fs))
    assert(label.align=="CENTER" and -label.point[5]+label.height<=b.height)
    local art
    for _,f in ipairs(ui.frames) do
        if f.kind=="Texture" and f:IsVisible() and f.layer=="ARTWORK" and f.point
            and (f.parent==b or f.parent==F.body and b.parent==F.body) then
            local x,y=f.point[4],-f.point[5]
            if f.parent~=b then x,y=x-b.point[4],y+b.point[5] end
            if x>=0 and y>=0 and x+f.width<=b.width and y+f.height<=b.height then
                assert(not art and f.file and f.file:find("Interface\\Icons\\",1,true)==1,text)
                assert(f.width==f.height and math.abs(x+f.width/2-b.width/2)<.1,text)
                assert(y+f.height<=-label.point[5],text.." overlaps icon")
                art=f.file
            end
        end
    end
    assert(art,text)
    if seen then
        assert(not seen[art] and not seen[text],"Ambiguous key "..text)
        seen[art],seen[text]=true,true
    end
    local expected=expectedIcons[b.quickId]
    if expected then assert(art=="Interface\\Icons\\"..expected,art) end
end
local sendBoardCall=P.SendBoardCall
local accepted
function P:SendBoardCall(...)
    local ok,text,channel,notice=sendBoardCall(self,...)
    accepted=ok
    return ok,text,channel,notice
end
local function control(label)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        local caption=b.caption:GetText()
        if b:IsVisible() and (caption==label or caption:sub(-#label-1)=="\n"..label) then return b end
    end
    -- Map pins and speed-dial locations can use text above a transparent target.
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==label then
            local x,y=t.point[4]+t:GetWidth()/2,-t.point[5]+t:GetHeight()/2
            for j=1,buttons.used do
                local b=buttons[j]
                local l,top=b.point[4],-b.point[5]
                if b:IsVisible() and x>l and x<l+b:GetWidth() and y>top and y<top+b:GetHeight() then return b end
            end
        end
    end
    error("Missing "..label.." in "..F.app)
end

local failures,trials={},0
local function trial(name,app,expected,change)
    F:Home()
    advance(6)
    local n=#calls
    accepted=nil
    assert(P:Budget()==2)
    F:Open(app)
    ui.press(control(app=="call" and "INC #" or "Blacksmith"))
    ui.press(control(app=="call" and "Blacksmith" or "INC #"))
    local b=control("2-3")
    b:run("OnMouseDown","LeftButton")
    assert(#calls==n and #ui.sends==0,"Sent before release")
    if change then change() end
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    local spent=2-P:Budget()
    b:run("OnClick","LeftButton") -- no second press
    advance(6) -- a refusal must not trigger a delayed retry
    local event=calls[n+1]
    local count=expected and 1 or 0
    -- The native API can succeed without returning a value. A client refusal
    -- still costs a charge, but must not be reported as a successful request.
    local success=expected~=nil and response==nil
    if (accepted==true)~=success or #calls-n~=count or spent~=count or #ui.sends~=0 or
        expected and (not event or event.channel~=expected or event.text~="Blacksmith - 2-3 incoming!") then
        failures[#failures+1]=("%s via %s expected %s, saw %s, API %d, global %d, charges %d, accepted %s"):format(
            name,app,expected or "silence",event and event.channel or "silence",#calls-n,#ui.sends,spent,tostring(accepted))
    end
    trials=trials+1
end
for _,app in ipairs({"call","map"}) do
    groups,leader,assistant,locked,response={[instance]="raid"},nil,false,false,nil
    trial("instance member",app,"INSTANCE_CHAT")
    leader=instance
    trial("instance leader",app,"RAID_WARNING")
    leader,assistant=nil,true
    trial("instance assistant",app,"RAID_WARNING")
    groups[home]="raid"
    trial("ambiguous assistant",app,"INSTANCE_CHAT")
    leader,assistant=home,false
    trial("home leader in an instance",app,"INSTANCE_CHAT")
    groups[instance],leader=nil,nil
    trial("only raid",app,"RAID")
    groups[home]="party"
    trial("only party",app,"PARTY")
    groups[home]=nil
    trial("no group",app,nil)
    groups[instance]="raid"
    trial("promotion during press",app,nil,function() leader=instance end)
    trial("demotion during press",app,nil,function() leader=nil end)
    trial("category changed during press",app,nil,function() groups={[home]="party"} end)
    groups={[instance]="raid"}
    locked=true
    trial("chat locked",app,nil)
    locked=nil
    trial("unknown chat restriction",app,nil)
    locked=false
    response=false
    trial("explicit refusal",app,"INSTANCE_CHAT")
    leader,response=instance,"throw"
    trial("warning refused without fallback",app,"RAID_WARNING")
end
assert(#failures==0,table.concat(failures,"\n"))
print("PASS "..trials.." Incoming scenarios via Call and Map with one chat API and no retries")

-- The short path ends at the second button, including in layout mode.
ChatFrameUtil={
    ChooseBoxForSend=function() return {GetText=function() return "" end,HasFocus=function() return false end} end,
    OpenChat=function() drafts=drafts+1 end
}
groups,leader,assistant,locked,response={[instance]="raid"},nil,false,false,nil
for _,layoutLocked in ipairs({true,false}) do
    P.db.locked=layoutLocked
    for _,app in ipairs({"call","map"}) do
        F:Home()
        advance(6)
        local n=#calls
        F:Open(app)
        ui.press(control(app=="call" and "INC" or "Farm"))
        local b=control(app=="call" and "Farm" or "INC")
        b:run("OnMouseDown","LeftButton")
        assert(#calls==n,"Incoming sent before the final release")
        b:run("OnMouseUp","LeftButton")
        b:run("OnClick","LeftButton")
        assert(#calls==n+1 and calls[n+1].text=="Incoming Farm" and calls[n+1].channel=="INSTANCE_CHAT",
            "Expected a single Incoming Farm via "..app..", layout locked="..tostring(layoutLocked))
        b:run("OnClick","LeftButton")
        advance(6)
        assert(#calls==n+1 and #ui.sends==0 and drafts==0,"Unexpected duplicate, fallback or draft")
    end
end
print("PASS Immediate Incoming Farm from Call and Map, both locked and unlocked")

-- Reproduce the observed Darkspear instance with no ownership data.
function GetInstanceInfo() return P.mapNames.DS,"pvp",nil,nil,nil,nil,nil,2997 end
fire("PLAYER_LEAVING_WORLD")
fire("PLAYER_ENTERING_WORLD")
advance(6)
assert(P.mapCode=="DS")
locked,combat,P.db.locked=true,true,false
fire("PLAYER_REGEN_DISABLED")
local start=#calls
for i,site in ipairs(P.nodes.DS) do
    assert(P:Control(i)=="unknown")
    F:Open("call")
    ui.press(control("INC"))
    ui.press(control(site.name))
    assert(#calls==start+i and calls[#calls].channel=="INSTANCE_CHAT")
    assert(calls[#calls].text=="Incoming "..site.name)
end
assert(P:Budget()==2 and drafts==0)
combat,locked=false,false
fire("PLAYER_REGEN_ENABLED")
F:Home()
print("PASS All five Darkspear locations without owner data")

-- Enable secure fixtures only now. Run the addon's navigation snippets in
-- an isolated environment. Never run macro text or model server delivery.
local create=CreateFrame
local initial=#calls
function api:SetHeight(h) self.height=h end
function api:GetFrameStrata() return self.strata or "HIGH" end
function SecureHandlerSetFrameRef(frame,key,ref)
    assert(not combat)
    frame.refs=frame.refs or {}
    frame.refs[key]=ref
end
function api:GetFrameRef(key) return self.refs and self.refs[key] end
function api:GetAttribute(name) return self.attrs and self.attrs[name] end
local navigating=false
function api:SetAttribute(name,value)
    assert(not combat or navigating,"Insecure attribute write in combat")
    self.attrs=self.attrs or {}
    self.attrs[name]=value
end
function CreateFrame(kind,name,parent,template)
    local frame=create(kind,name,parent)
    if template and template:find("Secure",1,true) then
        assert(not combat,"Protected frame built in combat")
        frame.template=template
        frame.SetFrameRef=SecureHandlerSetFrameRef
        function frame:RegisterForClicks(...) self.releases={...} end
    end
    return frame
end
-- Restricted snippets see handles, not raw frames, globals or chat APIs.
local handles={}
local function handle(frame)
    if not frame then return end
    if handles[frame] then return handles[frame] end
    local h={}
    handles[frame]=h
    function h:GetFrameRef(key) return handle(frame:GetFrameRef(key)) end
    function h:GetParent() return handle(frame:GetParent()) end
    function h:Show() frame:Show() end
    function h:Hide() frame:Hide() end
    function h:IsShown() return frame:IsShown() end
    function h:IsVisible() return frame:IsVisible() end
    function h:ClearAllPoints() frame:ClearAllPoints() end
    function h:SetPoint(point,parent,...)
        assert(parent=="$parent")
        frame:SetPoint(point,frame:GetParent(),...)
    end
    function h:SetScale(scale) frame:SetScale(scale) end
    function h:SetHeight(height) frame:SetHeight(height) end
    function h:GetAttribute(key)
        if not key:match("^_") then return frame:GetAttribute(key) end
    end
    function h:SetAttribute(key,value)
        assert(not key:match("^_"),"Restricted attribute")
        frame:SetAttribute(key,value)
    end
    return h
end
local function navigate(b)
    assert(b and b:IsVisible() and b.template:find("SecureHandlerClickTemplate",1,true),"Missing navigation key")
    assert(b.releases[1]=="LeftButtonUp")
    b:run("OnMouseDown","LeftButton")
    b:run("OnMouseUp","LeftButton")
    local snippet=assert(b:GetAttribute("_onclick"),"Missing secure action")
    local run=assert(loadstring(snippet,"@field-navigation"))
    setfenv(run,{self=handle(b),button="LeftButton",down=false,tonumber=tonumber,tostring=tostring})
    navigating=true
    run()
    navigating=false
    b:run("PostClick","LeftButton",false)
end
local function macro(b,expected)
    assert(b and b:IsVisible() and b:IsEnabled() and b.template:find("SecureActionButtonTemplate",1,true))
    assert(not b:GetScript("OnClick") and not b:GetScript("PreClick"),"Intercepted secure release")
    assert(b.releases and table.concat(b.releases,",")=="LeftButtonUp,RightButtonUp"
        and b:GetAttribute("useOnKeyDown")==false,"Both releases must be registered")
    for j,slash in ipairs({"/bg","/rw"}) do
        assert(b:GetAttribute("type"..j)=="macro")
        local line=b:GetAttribute("macrotext"..j)
        assert(line==slash.." "..expected,"Wrong macro for "..expected..", got "..tostring(line))
    end
    hint(b,expected,"Left click   /bg","Right click   /rw")
end
local function checkDeck(map)
    local parent=CreateFrame("Frame",nil,F.root)
    local deck=assert(F:BuildFieldDeck(map,parent))
    assert(deck:GetParent()==parent and deck.map==map and not deck:IsShown())
    assert(deck:GetWidth()==376 and deck:GetHeight()==640)
    local pages,tabs=deck.pages,deck.tabs
    local first=map=="WSG" and "efc" or "inc"
    local sites=P.nodes[map]
    -- Real pins must remain clickable even on the dense Alterac chart.
    for i,key in ipairs(pages.map.keys) do
        local l,t=key.point[4],-key.point[5]
        local r,b=l+key:GetWidth(),t+key:GetHeight()
        assert(l>=0 and r<=376 and t>=36 and b<=535,"Clipped map key "..map..i)
        for j=1,i-1 do
            local other=pages.map.keys[j]
            local x,y=other.point[4],-other.point[5]
            assert(r<=x or b<=y or l>=x+other:GetWidth() or t>=y+other:GetHeight(),
                "Overlapping map keys "..map..i.." and "..j)
        end
    end
    local function page(which)
        for name,p in pairs(pages) do
            assert(p:IsVisible()==(name==which),map.." page visibility "..name.." expected "..which)
        end
        assert(pages[which]:IsVisible())
    end
    local function siteKeys(which)
        page(which)
        for i,site in ipairs(sites) do
            local text=map=="WSG" and "EFC "..P:CallLocation(map,i,nil) or "Incoming "..site.name
            macro(pages[which].keys[i],text)
        end
    end
    deck:Show()
    combat=true
    for id,tab in pairs(tabs) do
        labelled(tab,12)
        assert(tab.point[4]+tab.width<=376 and -tab.point[5]+tab.height<=-pages[first].point[5],id)
        tab:run("OnEnter")
        assert(GameTooltip:IsOwned(tab) and GameTooltip:GetText()~="")
        tab:run("OnLeave")
    end
    siteKeys(first)
    navigate(tabs.map)
    siteKeys("map")
    navigate(tabs.support)
    page("support")
    assert(#pages.support.keys==12)
    local seen={}
    for _,b in ipairs(pages.support.keys) do
        assert(b.quickId and b.point[4]+b.width<=376 and -b.point[5]+b.height<=535)
        labelled(b,18,seen)
        macro(b,assert(P:QuickCallText(b.quickId)))
    end
    for _,id in ipairs({"guard","mid","help","clear","attack","defend"}) do
        if tabs[id] then
            navigate(tabs[id])
            page(id)
            local p=pages[id]
            for i,b in ipairs(p.keys) do
                local text=p.orders and P:QuickCallText(p.orders[i]) or P:FormatMessage(P:MessageTemplate(id),P:CallLocation(map,i))
                macro(b,text)
            end
        end
    end
    navigate(tabs[first])
    siteKeys(first)
    if first=="inc" then
        for i,site in ipairs(sites) do
            local number=pages.inc.numbers[i]
            number:run("OnEnter")
            assert(GameTooltip:IsOwned(number) and GameTooltip.lines[#GameTooltip.lines]=="Choose a count")
            number:run("OnLeave")
            navigate(pages.inc.numbers[i])
            page("count")
            local groups={"1","2-3","4-5","6-8","9-12","13-15"}
            if map=="AV" then groups[7],groups[8],groups[9]="16-20","21-30","31-40" end
            assert(#pages.count.keys==#groups)
            for n,label in ipairs(groups) do
                local key=pages.count.keys[n]
                assert(key.caption:GetText()==label)
                macro(key,site.name.." - "..label.." incoming!")
            end
            navigate(tabs.inc)
            page("inc")
        end
    end
    navigate(tabs.map)
    combat=false
    local saved={}
    for _,p in pairs(pages) do
        for _,b in pairs(p.keys or {}) do
            saved[b]={b:GetAttribute("macrotext1"),b:GetAttribute("macrotext2")}
        end
    end
    deck:Hide()
    for b,lines in pairs(saved) do
        assert(not b:IsVisible(),"Exposed key on hidden deck")
        assert(lines[1]==b:GetAttribute("macrotext1") and lines[2]==b:GetAttribute("macrotext2"),
            "Closing the deck rewrote a macro")
    end
    deck:Reset()
    assert(not deck:IsShown(),"Reset reopened a closed phone")
    deck:Show()
    siteKeys(first)
    deck:Hide()
    assert(#calls==initial and #ui.sends==0 and drafts==0,"Unexpected send or draft during navigation")
end
for _,map in ipairs({"AB","AV","DS","WSG"}) do checkDeck(map) end
print("PASS Hidden phone decks, static site and map macros, secure navigation, counts and reset on all four fields")

-- Attach through real zone events. Block insecure mutations on the protected
-- phone case, while allowing the unprotected app content to keep refreshing.
local violations={}
for _,method in ipairs({"SetPoint","ClearAllPoints","SetSize","SetHeight","SetScale","SetParent",
    "SetFrameStrata","SetFrameLevel","Show","Hide","Raise","EnableMouseWheel"}) do
    local original=api[method]
    api[method]=function(self,...)
        if combat and not navigating and (self==F.root or self.template) then
            violations[#violations+1]=method
        end
        return original(self,...)
    end
end
fire("PLAYER_LEAVING_WORLD")
fire("PLAYER_ENTERING_WORLD")
advance(6)
local nav,deck=assert(F.fieldNav),assert(F.fieldDeck)
assert(not P.instantBar and not P.SyncInstantCalls,"Standalone battleground row returned")
assert(deck.map=="DS" and deck:GetParent()==nav and nav:GetParent()==F.root)
local function desktop()
    advance(.4)
    assert(F.mode=="awake" and F.app=="home" and F.root:GetHeight()==820)
    assert(nav.launch:IsVisible() and not nav.shield:IsVisible() and not deck:IsVisible())
    -- An ordinary pooled button must not overlap the secure Call target.
    local x=nav.launch.point[4]-F.body.point[4]+nav.launch:GetWidth()/2
    local y=F.body.point[5]-nav.launch.point[5]+nav.launch:GetHeight()/2
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() then
            local l,t=b.point[4],-b.point[5]
            assert(x<l or x>=l+b:GetWidth() or y<t or y>=t+b:GetHeight(),"Call launcher covered")
        end
    end
end
for _,inCombat in ipairs({false,true}) do
    P.db.locked=inCombat
    combat=inCombat
    if combat then fire("PLAYER_REGEN_DISABLED") end
    F:Home()
    desktop()
    for _,exit in ipairs({nav.back,nav.home,nav.power}) do
        navigate(nav.launch)
        assert(F.app=="call" and deck:IsVisible() and nav.shield:IsVisible())
        assert(deck.pages.inc:IsVisible() and not deck.pages.map:IsVisible() and not deck.pages.count:IsVisible(),
            "Reopening Calls must return to the incoming page")
        macro(deck.pages.inc.keys[3],"Incoming Camp")
        navigate(deck.tabs.map)
        macro(deck.pages.map.keys[3],"Incoming Camp")
        if exit==nav.back then
            navigate(deck.tabs.inc)
            navigate(deck.pages.inc.numbers[3])
            macro(deck.pages.count.keys[2],"Camp - 2-3 incoming!")
        end
        navigate(exit)
        assert(not deck:IsVisible() and not deck.pages.map.keys[3]:IsVisible())
        if exit==nav.power then
            assert(F.mode=="dock" and F.root:GetHeight()==400 and not nav.launch:IsVisible())
            navigate(nav.power)
        end
        desktop()
    end
    ui.press(control("Apps"))
    assert(F.app=="media" and nav.shield:IsVisible() and nav.shield.mouse)
    assert(nav.shield:GetFrameLevel()>nav.launch:GetFrameLevel())
    for _,app in ipairs({{"Taxi","soulber","ride"},{"DoughDash","doughdash","eats"}}) do
        ui.press(control(app[1]))
        assert(F.app==app[2] and P.Mobility.Current()==app[3] and not deck:IsVisible(),app[1])
        assert(nav.shield:IsVisible() and F.body:GetFrameLevel()>nav.shield:GetFrameLevel())
        ui.press(F.backKey)
        assert(F.app=="media" and not deck:IsVisible())
    end
    ui.press(F.grip)
    desktop()
    assert(#violations==0,table.concat(violations,", "))
    assert(not P.Mobility.errorCount and #calls==initial and #ui.sends==0 and drafts==0)
end
combat=false
fire("PLAYER_REGEN_ENABLED")
assert(P:SetMessage("inc","{count} spotted at {site}"))
navigate(nav.launch)
navigate(deck.pages.inc.numbers[3])
macro(deck.pages.count.keys[2],"2-3 spotted at Camp")
navigate(nav.home)
assert(P:SetMessage("inc",P.defaultMessages.inc))
print("PASS All TOC modules, physical Call, Back, Home, power, Taxi and DoughDash in and out of combat")

-- The old field can expire before protected changes are allowed again.
combat=true
fire("PLAYER_REGEN_DISABLED")
navigate(nav.launch)
fire("PLAYER_LEAVING_WORLD")
live=false
fire("PLAYER_ENTERING_WORLD")
assert(nav.closed:IsVisible() and nav.closed.mouse and nav.shield:IsVisible())
assert(nav.closed:GetFrameLevel()>deck.pages.inc.keys[1]:GetFrameLevel())
navigate(nav.back)
assert(F.app=="home" and not deck:IsVisible() and nav.shield:IsVisible())
combat=false
fire("PLAYER_REGEN_ENABLED")
assert(not F.fieldDeck and not nav:IsVisible() and not nav.shield:IsVisible())
assert(#violations==0 and #calls==initial and #ui.sends==0 and drafts==0)
print("PASS Field exit masks stale keys in combat and detaches navigation when combat ends")

-- Follow real launcher targets once back in town, including the Light case
-- which uses Lake on Home. Folder dismissal must never count as a Call.
for _,theme in ipairs({"Lake","Light","Dusk","Lagoon"}) do
    F.db.theme=theme
    F:Home()
    local wallpaper=assert(F.case.file)
    ui.press(control("Apps"))
    assert(F.app=="media" and F.case.file==wallpaper and not F.bar:IsShown(),theme)
    assert(control("Taxi") and control("DoughDash") and control("KekTok") and control("SpotiFight"))
    F:Key("PREV")
    assert(F.current==8 and F.pool.Button[F.current]==control("Guard Radio"),"Wallpaper entered the keyboard order")
    F:Key("USE")
    assert(F.app=="radio" and F.bar.title:GetText()=="Guard Radio")
    ui.press(F.backKey)
    assert(F.app=="media" and F.case.file==wallpaper)
    local areas=0
    for i=1,F.pool.Button.used do
        if F.pool.Button[i].folderDismiss then areas=areas+1 end
    end
    assert(areas==4)
    assert(F.pool.Button[9].folderDismiss and F.pool.Button.used==12)
    ui.press(F.pool.Button[9])
    assert(F.app=="home" and F.case.file==wallpaper)
    ui.press(control("Call"))
    assert(F.app=="call" and not F.fieldDeck)
    ui.press(control("Call a taxi"))
    assert(F.app=="soulber" and P.Mobility.Current()=="ride" and F.taxiFromCall)
    ui.press(F.backKey)
    assert(F.app=="call" and control("Call a taxi"))
    ui.press(F.backKey)
    assert(F.app=="home" and not F.taxiFromCall)
end
ui.press(control("EQuestFax"))
assert(F.app=="reputation")
for _,cmd in ipairs({"factions","equestfax"}) do
    F:Home()
    SlashCmdList.IPEEL(cmd)
    assert(F.app=="reputation")
end
for _,cmd in ipairs({"soulber","taxi"}) do
    F:Home()
    SlashCmdList.IPEEL(cmd)
    assert(P.Mobility.Current()=="ride")
    F:Home()
    SlashCmdList["IPEEL_"..cmd:upper()]("")
    assert(P.Mobility.Current()=="ride")
    ui.press(F.backKey)
    assert(F.app=="media")
end
assert(#violations==0 and #calls==initial and #ui.sends==0 and drafts==0)
print("PASS Four Home wallpapers, silent Call to Taxi and back, EQuestFax and compatibility commands")

-- Only an out-of-field location offers a taxi. A click held across a zone
-- boundary must neither hail a cab nor send the first macro of the new field.
local inInstance=IsInInstance
for _,kind in ipairs({"pvp","arena","party","raid","scenario"}) do
    IsInInstance=function() return true,kind end
    F:Open("call")
    assert(pcall(control,"Call a taxi")==(kind~="pvp" and kind~="arena"),kind)
end
IsInInstance=inInstance
C_Commentator={IsSpectating=function() return true end}
F:Open("call")
assert(not pcall(control,"Call a taxi"))
C_Commentator=nil
F:Open("call")
local held=control("Call a taxi")
held:run("OnMouseDown","LeftButton")
fire("PLAYER_LEAVING_WORLD")
combat=true
fire("PLAYER_REGEN_DISABLED")
live=true
fire("PLAYER_ENTERING_WORLD")
held:run("OnMouseUp","LeftButton")
held:run("OnClick","LeftButton")
assert(F.app~="soulber" and not F.fieldDeck)
F:Home()
ui.press(control("Call"))
assert(F.app=="call" and F.pool.Button.used==0)
assert(not pcall(control,"Call a taxi") and not pcall(control,"INC"))
combat=false
fire("PLAYER_REGEN_ENABLED")
assert(F.fieldDeck and F.fieldDeck:IsVisible() and F.fieldMap=="DS")
macro(F.fieldDeck.pages.inc.keys[3],"Incoming Camp")
assert(#calls==initial and #ui.sends==0 and drafts==0)
print("PASS No held hail or stale send across combat entry. The protected Call deck attaches automatically")

fire("PLAYER_LEAVING_WORLD")
live=false
fire("PLAYER_ENTERING_WORLD")
advance(6)
groups,leader,assistant,locked,response={},nil,false,false,nil
F:Open("call")
local function icon(name)
    local found,seen={},{}
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.quickId then
            assert(not found[b.quickId] and P:QuickCallText(b.quickId))
            -- The fixture estimates width in bytes. Accented strings need
            -- the separate real-font check, not an ASCII size threshold.
            labelled(b,P.uiLocale=="enUS" and 15 or 11,seen)
            found[b.quickId]=b
            assert(-b.point[5]+b.height<=580 and b.point[4]+b.width<=376)
        end
    end
    local n=0
    for _ in pairs(found) do n=n+1 end
    assert(n==24)
    assert(found[name],name)
    return found[name]
end
assert(control("Call a taxi") and not P:QuickChannel())
hint(icon("mana"),"I am low on mana.","Join a group to send calls.")
local function preview(id)
    for i=1,F.pool.Button.used do
        F:Key("NEXT")
        if F.current and F.pool.Button[F.current].quickId==id then
            local lines=F.pool.Text
            for k=1,lines.used do
                if lines[k]:IsVisible() and lines[k]:GetText()==P:QuickCallText(id) then return end
            end
            error("missing keyboard preview")
        end
    end
    error("missing key")
end
preview("mana")
F:Blur()
assert(#calls==initial)
ui.press(icon("mana"))
assert(#calls==initial)
local baseline=#calls
local function grouped(channel,label,target)
    groups=channel
    fire("GROUP_ROSTER_UPDATE")
    advance(6)
    local total=#calls
    local key=icon(label)
    hint(key,P:QuickCallText(label),"Left click   "..({PARTY="Party",RAID="Raid",INSTANCE_CHAT="Instance"})[target])
    key:run("OnMouseDown","LeftButton")
    assert(#calls==total)
    key:run("OnMouseUp","LeftButton")
    key:run("OnClick","LeftButton")
    key:run("OnClick","LeftButton")
    assert(#calls==total+1 and calls[#calls].channel==target,label)
end
grouped({[home]="party"},"heal","PARTY")
preview("magic")
F:Blur()
assert(#calls==initial+1)
assert(calls[#calls].text==P:MessageTemplate("heal"))
leader,assistant=home,true
grouped({[home]="raid"},"dispel","RAID")
assert(calls[#calls].text==P:MessageTemplate("dispel"))
grouped({[instance]="party",[home]="raid"},"backup","INSTANCE_CHAT")
assert(calls[#calls].text=="I need backup!")
ui.press(icon("retreat"))
assert(calls[#calls].text=="Fall back and regroup!" and #calls==baseline+4)
ui.press(icon("heal"))
assert(#calls==baseline+4,"live group calls must share the two-call budget")
advance(6)
local heldQuick=icon("dispel")
heldQuick:run("OnMouseDown","LeftButton")
groups={[home]="raid"}
heldQuick:run("OnMouseUp","LeftButton")
heldQuick:run("OnClick","LeftButton")
fire("GROUP_ROSTER_UPDATE")
locked=true
hint(icon("heal"),P:QuickCallText("heal"),"Chat is unavailable.")
ui.press(icon("heal"))
locked=false
ui.press(icon("heal"),"RightButton")
assert(#calls==baseline+4 and #ui.sends==0 and drafts==0,"stale or forbidden quick call")
response=false
ui.press(icon("dispel"))
assert(#calls==baseline+5 and calls[#calls].channel=="RAID" and drafts==0)
groups={}
fire("GROUP_ROSTER_UPDATE")
assert(not P:QuickChannel() and not P:SendQuickCall("dispel","RAID",P:MessageTemplate("dispel")))
assert(#calls==baseline+5)
response=nil
local fast={"mana","heal","dispel","magic","poison","curse","disease","purge","enrage","bleed",
    "inc","backup","clear","retreat","regroup","attack","defend","hold","cap","guard","mid","push","offense","intercept"}
for _,id in ipairs(fast) do
    grouped({[home]="party"},id,"PARTY")
    assert(calls[#calls].text==P:QuickCallText(id) and P.PlainCallText(calls[#calls].text))
end
assert(calls[baseline+6].text=="I am low on mana.")
print("PASS group quick calls, visible channel, real budget, no warning, duplicate, retry or solo fallback")

-- Match the aliases on the actual secure key, even if the client changes
-- its preferred command or the message template changes after construction.
SLASH_INSTANCE_CHAT1,SLASH_INSTANCE_CHAT2,SLASH_RAID_WARNING1="/i",nil,"/ar"
P.db.language="frFR"
P:InitLanguage()
F:Refresh()
local last=#calls
-- The fixture also logs root changes on unprotected combat entry. Only
-- changes during this hover exercise are relevant to the protected keys.
local beforeHover=#violations
assert(icon("heal").caption:GetText()=="Soin" and icon("guard").caption:GetText()=="Protéger")
hint(icon("mana"),"Il me reste peu de mana.","Clic gauche   Groupe")
preview("dispel")
F:Blur()
local french=F:BuildFieldDeck("AB",F.root)
french:Reset("support")
french:Show()
local heal=french.pages.support.keys[1]
local original=P:QuickCallText("heal")
assert(heal.caption:GetText()=="Soin" and french.tabs.map.caption:GetText()=="Carte")
SLASH_INSTANCE_CHAT2,SLASH_RAID_WARNING1="/bg","/rw"
assert(P:SetMessage("heal","Un soin ici, merci !"))
combat=true
hint(heal,original,"Clic gauche   /i","Clic droit   /ar")
combat=false
french:UpdateMessages()
hint(heal,"Un soin ici, merci !","Clic gauche   /bg","Clic droit   /rw")
french:Hide()
for _,code in ipairs(P.uiLanguages) do
    P.db.language=code
    P:InitLanguage()
    F:Refresh()
    local n,labels=0,{}
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.quickId then
            local text=b.caption:GetText()
            assert(text~="" and not labels[text],code.." / "..text)
            labels[text]=true
            n=n+1
            hint(b,P:QuickCallText(b.quickId),P.L("Party"))
        end
    end
    assert(n==24,code)
end
assert(#calls==last and #ui.sends==0,"Unexpected hover traffic")
assert(#violations==beforeHover,table.concat(violations,", ",beforeHover+1))
print("PASS labelled native buttons, 12 locales, exact tooltips, protected alias and wording snapshots")
