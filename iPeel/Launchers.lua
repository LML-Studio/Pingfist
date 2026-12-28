-- The second Home page is a directory, never a replacement minimap.
-- Discovery is read-only. Only explicitly supported integrations can run.
local _,P=...
local F=P.Phone
local page,query,selected=1,"",nil
local function readable(value)
    return not (issecretvalue and issecretvalue(value)) and
        (not canaccessvalue or canaccessvalue(value)) and
        (type(value)~="table" or not canaccesstable or canaccesstable(value))
end
local function read(fn,...)
    if not readable(fn) or type(fn)~="function" then return end
    local ok,a,b=pcall(fn,...)
    if ok and readable(a) and readable(b) then return a,b,true end
end
local function get(object,key) return object[key] end
local function field(object,key)
    if not readable(object) or type(object)~="table" then return end
    local ok,value=pcall(get,object,key)
    if ok and readable(value) then return value end
end
local function loaded(owner)
    local loading,done=read(field(C_AddOns,"IsAddOnLoaded") or IsAddOnLoaded,owner)
    return done==true or done==nil and loading==true
end
local function library(name)
    return read(field(LibStub,"GetLibrary"),LibStub,name,true)
end
local function broker(name)
    local ldb=library("LibDataBroker-1.1")
    return read(field(ldb,"GetDataObjectByName"),ldb,name)
end
-- Only the user's original gesture goes to the reviewed broker. No frame
-- clicks, private button scripts, owner preferences or untrusted commands.
local function launch(item,action,button,key)
    if item.owner=="Wuber" then
        local ui=field(Wuber,"UI")
        local show=field(ui,"Show")
        if not show then return false end
        return show(action=="Ride" and "ride" or "drive")
    elseif item.owner=="DBM-Core" then
        return DBM:LoadGUI()
    elseif item.owner=="Details" then
        local meter=read(field(Details,"GetInstance"),Details,1)
        local open=field(Details,"OpenOptionsWindow")
        if not meter or type(open)~="function" then return false end
        return open(Details,meter)
    elseif item.owner=="AtlasLootClassic" then
        if action=="Favorites" then
            return AtlasLoot.Addons:GetAddon("Favourites").GUI:Toggle()
        end
        return AtlasLoot.SlashCommands:Run(action=="Options" and "options" or "")
    elseif item.owner=="Auctionator" then
        local category=field(field(Auctionator,"State"),"OptionsCategory")
        local id=read(field(category,"GetID"),category)
        if type(id)~="number" and type(id)~="string" then return false end
        return Settings.OpenToCategory(id)
    elseif item.owner=="ForeverAuras" then
        return ForeverAurasAPI:OpenConfig()
    elseif item.owner=="RaidRecall" then
        return RaidRecall_Toggle()
    elseif item.owner=="Leatrix_Plus" then
        return LeaPlusGlobalMiniBtnClickFunc(key)
    elseif item.owner=="GatherMate2" or item.owner=="TomTom" then
        -- These exact empty commands open settings. Never invoke GatherMate's
        -- map-icon toggle or a waypoint command.
        local id=item.owner=="TomTom" and "TOMTOM" or "GatherMate2"
        if field(_G,"SLASH_"..id.."1")~=item.command then return false end
        return SlashCmdList[id]("")
    elseif item.broker then
        local entry=broker(item.broker)
        local callback=field(entry,"OnClick")
        if type(callback)~="function" then return false end
        return callback(button,key)
    end
    return false
end
-- The item list is deliberately independent of the browser's sample catalog.
-- If an owner isn't installed, a search can still explain why it is missing.
local catalog={
    {owner="Wuber",name="Wuber",main="Ride",right="Drive",choose=true},
    {owner="DBM-Core",name="DBM",main="Settings",alias="Deadly Boss Mods"},
    {owner="AtlasLootClassic",name="AtlasLoot",main="Browse",right="Favorites",shift="Options"},
    {owner="Questie",name="Questie",main="Journey",right="Menu",shift="Options",broker="Questie"},
    {owner="Auctionator",name="Auctionator",main="Settings"},
    {owner="ForeverAuras",name="ForeverAuras",main="Settings"},
    {owner="GatherMate2",name="GatherMate2",main="Settings",command="/gathermate"},
    {owner="RareScanner",name="RareScanner",main="Explorer",right="Settings",broker="RareScannerLDB",alias="RareScannerMinimapIcon"},
    {owner="TomTom",name="TomTom",main="Settings",command="/tomtom"},
    {owner="RaidRecall",name="Raid Recall",main="Roster"},
    {owner="Leatrix_Plus",name="Leatrix Plus",main="Settings"},
    {owner="Details",name="Details!",main="Settings"}
}
local function slug(text)
    return text:lower():gsub("[^a-z0-9]","")
end
local function texture(owner)
    local value=read(field(C_AddOns,"GetAddOnMetadata") or GetAddOnMetadata,owner,"IconTexture")
    if type(value)=="string" then
        if #value>180 then return end
        if value:match("^%d+$") then value=tonumber(value)
        elseif value:lower():match("^interface[\\/]") and value:match("^[%w _%.\\/%-]+$") and
            not value:find("..",1,true) then return value end
    end
    if type(value)=="number" and value>=1 and value<2147483648 and value==math.floor(value) then return value end
end
local function list()
    local out,seen={}, {ipeel=true,pingfist=true}
    local search=query:lower()
    local function include(item)
        if search=="" or item.name:lower():find(search,1,true) or item.owner:lower():find(search,1,true)
            or item.alias and item.alias:lower():find(search,1,true) then
            out[#out+1]=item
        end
    end
    for _,item in ipairs(catalog) do
        seen[slug(item.owner)]=true
        seen[slug(item.name)]=true
        if item.alias then seen[slug(item.alias)]=true end
        if item.broker then seen[slug(item.broker)]=true end
        if loaded(item.owner) or search~="" then include(item) end
    end
    -- Other owners are visible for discovery only. Never take an action,
    -- icon path, tooltip script or slash text from an unknown broker.
    local dbi=library("LibDBIcon-1.0")
    local names=read(field(dbi,"GetButtonList"),dbi)
    if type(names)=="table" then
        local extra={}
        for i=1,math.min(#names,200) do
            local name=field(names,i)
            if type(name)=="string" and #name<=64 and name:match("^[%w][%w _!%.%-]*$") and
                not name:find("^LeaPlusCustomIcon_") then
                local id=slug(name)
                if not seen[id] and loaded(name) then
                    seen[id]=true
                    extra[#extra+1]=name
                end
            end
        end
        table.sort(extra)
        for _,name in ipairs(extra) do include({owner=name,name=name}) end
    end
    return out
end

local function swipe(dx,dy)
    if dx>55 and dx>math.abs(dy) then
        selected=nil
        F:Home()
    end
end
local function close()
    selected=nil
    F:Refresh()
end
local function safeGesture()
    local lock,_,known=read(InCombatLockdown)
    if not known or lock then return nil,"Open add-ons outside combat." end
    local ctrl,_,ctrlOK=read(IsControlKeyDown)
    local alt,_,altOK=read(IsAltKeyDown)
    local shift,_,shiftOK=read(IsShiftKeyDown)
    if not ctrlOK or not altOK or not shiftOK or ctrl or alt then return nil,"Use an unmodified click." end
    return shift==true
end
local function handoff(item,button,key,choice)
    local shift,reason=safeGesture()
    if reason then return F:Toast(reason) end
    if not loaded(item.owner) then return F:Toast(item.name.." is not loaded.") end
    if not item.main then return F:Toast("Use the original "..item.name.." control.") end
    local action
    if shift and key=="LeftButton" then action=item.shift
    elseif not shift and key=="RightButton" then action=item.right
    elseif not shift and key=="LeftButton" then action=choice or item.main end
    if not action then return F:Toast("This gesture is unavailable.") end
    if item.choose and not choice and key=="LeftButton" then
        selected=item
        return F:Refresh()
    end
    local result,_,ok=read(launch,item,action,button,key)
    if not ok or result==false then return F:Toast(item.name.." could not open that view.") end
    -- Calling an add-on confirms only the handoff, never a completed action.
    F:Toast(item.name.."   /   "..action.." requested")
end
local function icon(item,x,y,size)
    local file=loaded(item.owner) and texture(item.owner)
    F:Box(x,y,size,size,F.card)
    if file then
        F:Image(x+5,y+5,size-10,size-10,file)
    else
        F:Text(x,y,size,size,item.name:sub(1,2):upper(),24,F.accent,"CENTER")
    end
end
local function wuber(self)
    local item=selected
    selected=nil
    self:Title("Wuber",close)
    icon(item,139,84,98)
    self:Text(16,210,344,40,"Open Wuber",27,self.fg,"CENTER")
    self:Text(16,263,344,52,"Choose a tab to continue in Wuber.",17,self.dim,"CENTER")
    for i,label in ipairs({"Ride","Drive"}) do
        local b=self:Button(21+(i-1)*171,332,163,56,label,function(b,key)
            handoff(item,b,key,label)
        end,self.card,self.accent,21)
        self:Swipe(b,swipe)
    end
    self:Text(21,415,334,52,"No ride or driver service starts here.",16,self.dim,"CENTER")
    self:Button(50,535,276,48,"Back to add-ons",close)
end
local function gestureHint(item)
    local hint=item.choose and "Ride or Drive" or item.main or "Original control only"
    if item.right then hint=hint.."   /   Right click "..item.right end
    if item.shift then hint=hint.."   /   Shift click "..item.shift end
    return hint
end
F:Register("launchers",function(self)
    if selected then return wuber(self) end
    self:Title("Add-ons")
    local function search(value)
        query=value:gsub("[%c|]",""):match("^%s*(.-)%s*$")
        page=1
        self:Refresh()
    end
    local input=self:Input(15,13,221,41,query,48,search,"Find an add-on")
    self:Button(242,13,70,41,"Find",function() search(input:GetText()) end)
    self:Button(318,13,44,41,"X",function() search("") end)
    local items=list()
    local pages=math.max(1,math.ceil(#items/12))
    page=math.min(pages,page)
    local rest="Swipe right for Home"
    local detail=self:Text(8,531,360,42,rest,14,self.dim,"CENTER")
    if #items==0 then
        self:Text(16,215,344,64,query=="" and "No supported add-ons loaded." or "No matching add-ons.",20,self.fg,"CENTER")
        self:Text(16,285,344,48,"Try the original minimap button.",16,self.dim,"CENTER")
    end
    for i=1,12 do
        local item=items[(page-1)*12+i]
        if not item then break end
        local x,y=9+((i-1)%3)*120,70+math.floor((i-1)/3)*114
        local available=loaded(item.owner)
        local name=#item.name>14 and item.name:sub(1,12)..".." or item.name
        icon(item,x+28,y,62)
        self:Text(x,y+64,116,24,name,15,self.fg,"CENTER")
        self:Text(x,y+86,116,20,not available and "Not loaded" or item.choose and "Ride / Drive" or
            item.main or "Original only",13,self.dim,"CENTER")
        local b=self:Button(x,y,116,107,"",function(button,key)
            handoff(item,button,key)
        end,false)
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        self:Swipe(b,swipe)
        b:SetScript("OnEnter",function() detail:SetText(available and gestureHint(item) or "Not loaded") end)
        b:SetScript("OnLeave",function() detail:SetText(rest) end)
    end
    if page>1 then self:Button(15,578,94,40,"Previous",function() page=page-1 self:Refresh() end) end
    local home=self:Button(115,578,146,40,"Home   /   "..page.." of "..pages,function() self:Home() end)
    self:Swipe(home,swipe)
    if page<pages then self:Button(267,578,94,40,"Next",function() page=page+1 self:Refresh() end) end
end)
