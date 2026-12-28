-- The second Home page is a directory, never a replacement minimap.
-- Discovery is read-only. Only explicitly supported integrations can run.
local _,P=...
local F=P.Phone
local page,selected=1,nil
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
-- Never pad a page with missing add-ons.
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
    local function include(item) out[#out+1]=item end
    for _,item in ipairs(catalog) do
        seen[slug(item.owner)]=true
        seen[slug(item.name)]=true
        if item.alias then seen[slug(item.alias)]=true end
        if item.broker then seen[slug(item.broker)]=true end
        if loaded(item.owner) then include(item) end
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

local function navigate(n)
    if n<1 then page=1 F:Home() return end
    if n>(F.addonPages or 1) then return end
    local dir=n>page and 1 or -1
    page=n
    F:Refresh()
    if not P.db.reduce then
        F.slide,F.fade=dir,GetTime()
        F:Animate()
    end
end
local function swipe(dx,dy)
    if math.abs(dx)>50 and math.abs(dx)>math.abs(dy) then navigate(page+(dx>0 and -1 or 1)) end
end
F.launchSwipe=swipe
local function close()
    selected=nil
    F:Open("launchers")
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
        return F:Open("wuber")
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
    if not item then return self:Home() end
    self:Title("Wuber",close)
    icon(item,139,84,98)
    self:Text(16,210,344,40,"Open Wuber",27,self.fg,"CENTER")
    self:Text(16,263,344,52,"Choose a tab to continue in Wuber.",17,self.dim,"CENTER")
    for i,label in ipairs({"Ride","Drive"}) do
        local b=self:Button(21+(i-1)*171,332,163,56,label,function(b,key)
            handoff(item,b,key,label)
        end,self.card,self.accent,21)
        self:Swipe(b,function(dx,dy) if dx>55 and dx>math.abs(dy) then close() end end)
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
F:Register("wuber",wuber)
F:Register("launchers",function(self)
    if self.firstPage then page=1 self.firstPage=nil end
    local items=list()
    local pages=math.max(1,math.ceil(#items/12))
    page=math.min(pages,page)
    self.addonPages=pages
    self:Text(14,34,348,41,"Add-ons",29,"ffffff")
    self:Text(14,78,348,27,#items>0 and (#items.." installed shortcuts") or "No add-on shortcuts found",16,"e0eaff")
    for i=1,12 do
        local item=items[(page-1)*12+i]
        if not item then break end
        local x,y=4+((i-1)%4)*92,146+math.floor((i-1)/4)*135
        local name=#item.name>12 and item.name:sub(1,10)..".." or item.name
        icon(item,x+16,y,59)
        local caption=self:Text(x,y+64,91,40,name,14,"ffffff","CENTER")
        if P.Fit then P.Fit(caption,name,true) end
        local b=self:Button(x,y,91,107,"",function(button,key)
            handoff(item,button,key)
        end,false)
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        self:Swipe(b,swipe)
        b:SetScript("OnEnter",function(s)
            if GameTooltip then
                GameTooltip:SetOwner(s,"ANCHOR_TOP")
                GameTooltip:SetText(item.name.."   /   "..gestureHint(item),1,1,1)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave",function(s)
            if GameTooltip and GameTooltip:IsOwned(s) then GameTooltip:Hide() end
        end)
    end
    self:DesktopDock(page+1,pages+1,swipe,function()
        navigate(page==pages and 0 or page+1)
    end)
end)
F:Init(function(self) self.addonPages=math.max(1,math.ceil(#list()/12)) end)
