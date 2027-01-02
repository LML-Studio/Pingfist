-- The phone and compact board share the native call engine. No button
-- schedules a send. Every release validates its own press and field.
local _,P=...
local F=P.Phone
local info={
    numbered={"INC #","Choose details",0,"c6531f"},
    inc={"INC","Warn of incoming enemies",0,"ed711a"},
    help={"Help","Ask for backup",1,"d82670"},
    clear={"Clear","Report an area clear",2,"10835b"},
    attack={"Attack","Call for an attack",3,"ce3644"},
    defend={"Defend","Hold an objective",4,"1665d5"},
    guard={"Protect","Support our flag carrier",4,"1665d5"},
    efc={"Enemy carrier","Report their position",5,"ce3644"},
    hold={"Hold the flag","Wait before capturing",6,"7343cb"},
    mid={"Take mid","Secure the next flag",7,"7343cb"},
    cap={"Cap now","Capture the flag now",8,"10835b"},
    opening={"Opening","Announce the starting plan",14,"1665d5"},
}
local badges={
    Alliance={"Alliance","1666c8","A"},Horde={"Horde","c62e43","H"},
    neutral={"Neutral","435b6d","N"},fight={"Contested","8343ac","!"},
    unknown={"Unknown","525568","?"},
}
local actions={"inc","numbered","help","clear","attack","defend","hold","cap","mid"}
local warsong={"guard","efc"}
local pairsWSG={12,15,13,16,1,11,14,17,2,10,3,9,4,8,5,7}
local atMid={hold=true,cap=true,mid=true}
local route

local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,v=pcall(fn,...)
    if ok and not (issecretvalue and issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v)) then return v end
end
local function activeField()
    if not P:IsPreview() and P.nodes[P.mapCode] and P:LiveMap()==P.mapCode then return P.mapCode end
end
function F:CanCall(key,relay,incoming)
    if not self.active or not self.root or not self.root:IsVisible() or self.cover and self.cover:IsShown()
        or not P.db.hudEnabled or (relay or self.app=="messages") and not P.db.locked
        or not (self.mode=="awake" or self.mode=="dock" and relay) then
        return false,"Wake and lock iPeel to make calls."
    end
    if not activeField() then return false,"Join a supported battleground." end
    if incoming=="instant" then return P:CallAvailability("inc") end
    if not P.teamKnown or read(UnitFactionGroup,"player")~=(P.horde and "Horde" or "Alliance") then
        return false,"Waiting for team data."
    end
    local api=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if incoming and key=="inc" then
        if not P:IncomingMode() then return false,"Chat is unavailable." end
    elseif api and read(api)~=false then return false,"Chat is unavailable." end
    return P:CallAvailability(key)
end

-- A site uses its chart side in Warsong. An unobserved objective on
-- another field is displayed explicitly as unknown.
local function owner(map,i)
    if map=="WSG" then
        local north=P.nodes.WSG[i].north
        return north==nil and "neutral" or north and "Horde" or "Alliance"
    end
    return P:ObjectiveOwner(i)
end
function F:SiteLabel(map,i,english)
    local site=P.nodes[map][i]
    if site.north==nil then return english and site.name or P.L(site.name) end
    local name=site.name=="ToT" and "top of tunnel" or site.name=="second level" and "second floor" or site.name
    if english or P.uiLocale=="enUS" or P.uiLocale=="enGB" then
        return (site.north and "North " or "South ")..name
    end
    return P.L(site.north and "north %s" or "south %s"):format(P.L(name))
end
function F:SiteBadge(r,i)
    return unpack(badges[r.owners[i]] or badges.unknown)
end
function F:MapGlyph(x,y,size,id,tint)
    local icon=self:Image(x,y,size,size,P.media.."Atlas\\Glyphs.tga")
    local u,v=id%8/8,math.floor(id/8)/4
    icon:SetTexCoord(u,u+1/8,v,v+1/4)
    icon:SetVertexColor(P.rgb(tint or "ffffff"))
    return icon
end

-- Live calls are part of the phone. Each visible key owns its click and
-- artwork. The renderer's recycled buttons never sit over these actions.
-- Call uses only client icons. The separate Map app keeps its own chart art.
local quick={
    {"heal","Heal","Spell_Holy_FlashHeal"},
    {"mana","Mana","INV_Potion_76"},
    {"dispel","Dispel","Spell_Holy_Purify"},
    {"backup","Backup","INV_Misc_Horn_01"},
    {"magic","Magic","Spell_Holy_DispelMagic"},
    {"curse","Curse","Spell_Nature_RemoveCurse"},
    {"poison","Poison","Spell_Nature_NullifyPoison_02"},
    {"disease","Disease","Spell_Nature_NullifyDisease"},
    {"bleed","Bleed","Ability_Gouge"},
    {"purge","Purge","Spell_Nature_Purge"},
    {"enrage","Enrage","Ability_Druid_Enrage"},
    {"retreat","Retreat","Ability_Rogue_Sprint"},
    {"inc","INC","INV_Misc_Spyglass_01"},
    {"clear","Clear","Spell_Nature_Tranquility"},
    {"attack","Attack","Ability_DualWield"},
    {"defend","Defend","Ability_Warrior_DefensiveStance"},
    {"hold","Hold flag","Spell_Nature_TimeStop"},
    {"cap","Cap now","INV_BannerPVP_03"},
    {"mid","Take mid","Ability_Marksmanship"},
    {"regroup","Regroup","Ability_Warrior_RallyingCry"},
    {"guard","Protect","Spell_Holy_PowerWordShield"},
    {"push","Get flag","INV_BannerPVP_02"},
    {"intercept","Intercept","Ability_Warrior_SavageBlow"},
    {"offense","Charge","Ability_Warrior_Charge"},
}
local shortcuts={}
for _,item in ipairs(quick) do shortcuts[item[1]]=item end
local keyLabel=P.CallKeyLabel or P.L
local tabLabels={inc="INC",map="Map",help="Help",clear="Clear",attack="Attack",defend="Defend",
    mid="Mid",support="Team",efc="EFC",guard="Protect"}
local extraIcons={map="INV_Misc_Map_01",help=shortcuts.backup[3],support=shortcuts.heal[3],
    efc="Spell_Misc_WarsongFocus",opening="INV_Scroll_03",numbered=shortcuts.inc[3]}
local landmarks={
    AB={"Ability_Mount_RidingHorse","INV_Axe_01","Trade_BlackSmithing","Trade_Mining","INV_Misc_Food_Wheat_01"},
    DS={"INV_Misc_Anchor","Achievement_BG_DefendXTowers_AV","Spell_Fire_Fire","INV_Misc_StoneTablet_01",shortcuts.mid[3]},
}
local function symbol(id)
    return extraIcons[id] or shortcuts[id][3]
end
local function iconArt(pic,id)
    if pic:SetTexture("Interface\\Icons\\"..id)==false then
        pic:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    pic:SetTexCoord(.055,.945,.055,.945)
end
local function keyCaption(b,text,y,h,size)
    local inset=b:GetWidth()>=80 and 7 or 2
    local f=P.at(b.caption,inset,y,b:GetWidth()-inset*2,h)
    f:SetTextColor(P.rgb("ffffff"))
    P.FitPhone(f,keyLabel(text),size,true,P.font)
end
local function dismiss(b)
    if GameTooltip and F:Read(GameTooltip.IsOwned,GameTooltip,b) then GameTooltip:Hide() end
end
local function callTip(b,text,left,right)
    if not GameTooltip then return end
    GameTooltip:SetOwner(b,"ANCHOR_TOP")
    GameTooltip:SetText(text or P.L("Chat is unavailable."),1,1,1,true)
    if left then GameTooltip:AddLine(left,.57,.86,1,true) end
    if right then GameTooltip:AddLine(right,1,.79,.49,true) end
    GameTooltip:Show()
end
local channels={INSTANCE_CHAT="Instance",PARTY="Party",RAID="Raid",RAID_WARNING="Raid warning"}
local function routeText(channel)
    if not channels[channel] then return P.L("No instance channel.") end
    return P.L("Left click").."   "..P.L(channels[channel])
end
-- Read the actual prepared macro. A count key changes with the selected site,
-- and a secure page can retain old wording until the end of combat.
local function macroHint(b)
    local function command(n)
        local line=read(b.GetAttribute,b,"macrotext"..n)
        if type(line)=="string" then return line:match("^(%S+) (.+)$") end
    end
    local bg,text=command(1)
    local rw,warning=command(2)
    local left=bg and P.L("Left click").."   "..bg.."   "..P.L("Battleground") or P.L("Check the message.")
    local right=rw and P.L("Right click").."   "..rw.."   "..P.L("Raid warning").."\n"..P.L("Raid permission required.")
    callTip(b,text or warning,left,right)
end
local function quickHint(key,action,channel,shown,field)
    key.quickId=action
    key:SetScript("OnEnter",function(b)
        local destination=field and P:CallDestination("text") or P:QuickChannel()
        local where=routeText(channel)
        if not channel then where=P.L("Join a group to send calls.")
        elseif destination~=channel or shown~=P:QuickCallText(action) then where=P.L("Field changed. Choose again.")
        elseif not P:IncomingMode() then where=P.L("Chat is unavailable.") end
        callTip(b,shown,where)
    end)
    key:SetScript("OnLeave",dismiss)
end
local function fieldLabel(parent,x,y,w,h,text,size,tint,align)
    local label=P.at(parent:CreateFontString(nil,"OVERLAY","GameFontNormal"),x,y,w,h)
    label:SetJustifyH(align or "CENTER")
    label:SetJustifyV("MIDDLE")
    label:SetTextColor(P.rgb(tint or "f8faff"))
    P.FitPhone(label,text,size,true)
    return label
end
local function fieldKey(parent,x,y,w,h,caption,color,size,nav,glyph)
    local template=nav and "SecureHandlerClickTemplate" or "SecureActionButtonTemplate"
    local b=P.at(CreateFrame("Button",nil,parent,template),x,y,w,h)
    local tile=F.path..(w<h*1.55 and "App" or w<h*3 and "Card" or "Row")..".tga"
    local bg=b:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture(tile)
    bg:SetVertexColor(P.rgb(color))
    local hover=b:CreateTexture(nil,"HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetTexture(tile)
    hover:SetAlpha(.16)
    local left=4
    if glyph then
        local s=math.min(40,h-12)
        local icon=P.at(b:CreateTexture(nil,"ARTWORK"),12,(h-s)/2,s,s)
        iconArt(icon,glyph)
        left=s+24
    end
    b.caption=fieldLabel(b,left,2,w-left-4,h-4,caption,size,nil,glyph and "LEFT")
    if nav then
        b:RegisterForClicks("LeftButtonUp")
    else
        b:SetScript("OnEnter",macroHint)
        b:SetScript("OnLeave",dismiss)
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        b:SetAttribute("useOnKeyDown",false)
        b:SetAttribute("type1","macro")
        b:SetAttribute("type2","macro")
    end
    return b
end
local function fieldAction(b,text)
    b:SetAttribute("macrotext1",P.FieldChatLine("INSTANCE_CHAT",text))
    b:SetAttribute("macrotext2",P.FieldChatLine("RAID_WARNING",text))
    return b
end
local switchFieldPage=[[
    local deck=self:GetFrameRef("deck")
    for i=1,deck:GetAttribute("total") do
        deck:GetFrameRef("page"..i):Hide()
    end
    self:GetFrameRef("page"):Show()
]]
-- The count selector chooses only from precomputed, single-line commands.
-- Selecting a site, opening a page and putting the phone away never send.
local chooseFieldSite=[[
    local count=self:GetFrameRef("count")
    local site=self:GetAttribute("site")
    for i=1,count:GetAttribute("sites") do
        local title=count:GetFrameRef("site"..i)
        if i==site then title:Show() else title:Hide() end
    end
    for n=1,count:GetAttribute("limit") do
        local key=count:GetFrameRef("key"..n)
        key:SetAttribute("macrotext1",key:GetAttribute("bg"..site))
        key:SetAttribute("macrotext2",key:GetAttribute("rw"..site))
    end
    self:GetFrameRef("inc"):Hide()
    count:Show()
]]
local function fieldCounts(deck,map,nodes)
    local count=deck.pages.count
    local groups=P:SpeedDialCounts(map)
    local columns=map=="AV" and 3 or 2
    local width=372/columns
    count:SetAttribute("limit",#groups)
    count:SetAttribute("sites",#nodes)
    for i in ipairs(nodes) do
        local title=P.at(CreateFrame("Frame",nil,count,"SecureHandlerBaseTemplate"),0,0,376,40)
        fieldLabel(title,5,0,366,40,P.L("INC").."  /  "..F:SiteLabel(map,i),20,"ffd895")
        title:Hide()
        SecureHandlerSetFrameRef(count,"site"..i,title)
    end
    for n,label in ipairs(groups) do
        local x,y=(n-1)%columns,math.floor((n-1)/columns)
        local key=fieldKey(count,5+x*width,46+y*162,width-6,154,label,
            ({"29476b","344f82","5e4b95"})[y+1],columns==3 and 29 or 34)
        count.keys[n]=key
        SecureHandlerSetFrameRef(count,"key"..n,key)
    end
end
function F:BuildFieldDeck(map,parent)
    local nodes,chart=P.nodes[map],self.fieldSites[map]
    local warsong=map=="WSG"
    local order=warsong and {"efc","map","guard","support"} or {"inc","map","help","clear","attack",map=="DS" and "mid" or "defend","support","count"}
    local tabs=warsong and 4 or 7
    local deck=CreateFrame("Frame",nil,parent,"SecureHandlerBaseTemplate")
    deck:Hide()
    deck:SetSize(376,640)
    local backdrop=deck:CreateTexture(nil,"BACKGROUND")
    backdrop:SetAllPoints()
    backdrop:SetColorTexture(.058,.098,.18,1)
    deck.map,deck.pages,deck.tabs=map,{},{}
    deck:SetAttribute("total",#order)
    for pos,id in ipairs(order) do
        local page=P.at(CreateFrame("Frame",nil,deck,"SecureHandlerBaseTemplate"),0,59,376,535)
        page.keys,page.numbers={},{}
        deck.pages[id]=page
        SecureHandlerSetFrameRef(deck,"page"..pos,page)
        if id~="count" then
            local width=372/tabs
            local tab=fieldKey(deck,4+(pos-1)*width,1,width-4,52,"","334464",15,true)
            local icon=P.at(tab:CreateTexture(nil,"ARTWORK"),(width-32)/2,3,28,28)
            iconArt(icon,symbol(id))
            keyCaption(tab,tabLabels[id],31,19,warsong and 16 or 14)
            local name=P.L(id=="support" and "Team calls" or id=="map" and "Map" or info[id][1])
            local action=id=="map" and order[1] or id
            tab:SetScript("OnEnter",function(b)
                callTip(b,name,id=="support" and P.L("Choose details") or P.L(info[action][2]))
            end)
            tab:SetScript("OnLeave",dismiss)
            deck.tabs[id]=tab
            SecureHandlerSetFrameRef(tab,"deck",deck)
            SecureHandlerSetFrameRef(tab,"page",page)
            tab:SetAttribute("_onclick",switchFieldPage)
            local selected=page:CreateTexture(nil,"ARTWORK")
            P.at(selected,9+(pos-1)*width,-7,width-14,3)
            selected:SetColorTexture(P.rgb("a4ddff"))
            fieldLabel(page,5,0,366,36,id=="support" and name or P.L(info[action][2]),18,"b6deff")
        end
    end
    if not warsong then fieldCounts(deck,map,nodes) end
    local atlas=deck.pages.map
    local art=P.at(atlas:CreateTexture(nil,"BACKGROUND"),5,39,366,488)
    art:SetTexture(P.media.."Atlas\\"..map..".tga")
    local dense=map=="AV" or warsong
    local pinW,pinH=dense and 72 or 122,dense and 31 or 50
    for i,node in ipairs(nodes) do
        local spot=chart[i]
        local text=warsong and "EFC "..P:CallLocation(map,i,nil) or "Incoming "..node.name
        local x=5+366*spot[1]/400-pinW/2
        local y=39+488*spot[2]/470-pinH/2
        local pin=fieldKey(atlas,x,y,pinW,pinH,P.L(spot[4]),"193856",dense and 13 or 16)
        atlas.keys[i]=fieldAction(pin,text)
    end
    local cols=map=="AV" and 3 or warsong and 2 or 1
    local step=map=="AV" and 70 or warsong and 54 or 98
    local cell=372/cols
    for _,id in ipairs(order) do
        local page=deck.pages[id]
        if id=="support" then
            for n=1,12 do
                local item=quick[n]
                local b=fieldKey(page,6+(n-1)%3*123,40+math.floor((n-1)/3)*122,117,115,"",n<=4 and "164955" or "263e61",16)
                b.quickId=item[1]
                iconArt(P.at(b:CreateTexture(nil,"ARTWORK"),22,8,73,73),item[3])
                keyCaption(b,item[2],82,29,21)
                page.keys[n]=b
            end
        elseif id=="guard" or id=="mid" then
            page.orders=id=="guard" and {"guard","push","intercept","offense"} or {"mid","hold","cap"}
            for i,key in ipairs(page.orders) do
                local b=fieldKey(page,6,39+(i-1)*110,364,102,"","324975",18)
                iconArt(P.at(b:CreateTexture(nil,"ARTWORK"),22,9,60,60),symbol(key))
                local title=fieldLabel(b,3,70,98,25,"",17)
                P.FitPhone(title,keyLabel(shortcuts[key][2]),17,true,P.font)
                P.at(b.caption,106,5,248,92)
                page.keys[i]=b
            end
        elseif id~="map" and id~="count" then
            for i,node in ipairs(nodes) do
                local x=5+(i-1)%cols*cell
                local y=39+math.floor((i-1)/cols)*step
                local extra=id=="inc" and (dense and 38 or 78) or 0
                local w=cell-6-extra
                local caption=dense and P.L(chart[i][4]) or self:SiteLabel(map,i)
                local b=fieldKey(page,x,y,w,step-7,caption,i%2==0 and "29476b" or "314f77",
                    dense and (warsong and 17 or 14) or 22,false,not dense and landmarks[map][i])
                if map=="AV" then P.FitPhone(b.caption,caption,14,true,P.font) end
                local text
                if id=="inc" then
                    text="Incoming "..node.name
                    local pick=fieldKey(page,x+w+4,y,extra-4,step-7,"#","5e4b95",21,true)
                    pick:SetScript("OnEnter",function(button) callTip(button,caption,P.L("Choose a count")) end)
                    pick:SetScript("OnLeave",dismiss)
                    SecureHandlerSetFrameRef(pick,"count",deck.pages.count)
                    SecureHandlerSetFrameRef(pick,"inc",page)
                    pick:SetAttribute("site",i)
                    pick:SetAttribute("_onclick",chooseFieldSite)
                    page.numbers[i]=pick
                elseif id=="efc" then
                    text="EFC "..P:CallLocation(map,i,nil)
                end
                page.keys[i]=text and fieldAction(b,text) or b
            end
        end
    end
    local function alias(channel)
        local line=P.FieldChatLine(channel,"OK")
        return line and line:match("^%S+") or "?"
    end
    local routes=P.L("Left click").."  "..alias("INSTANCE_CHAT").."     "..P.L("Right click").."  "..alias("RAID_WARNING")
    local footer=fieldLabel(deck,4,595,368,39,routes,16,"c6d7ef")
    local opener=fieldKey(deck,225,595,145,39,P.L("Opening"),"354c7b",16)
    opener:Hide()
    function deck:UpdateOpening()
        local line=P.preparing and P.mapCode==map and P:Describe("opening")
        if line and P.FieldChatLine("INSTANCE_CHAT",line) then
            fieldAction(opener,line)
            footer:SetSize(215,39)
            opener:Show()
        else
            footer:SetSize(368,39)
            opener:Hide()
        end
        P.FitPhone(footer,routes,16,true)
    end
    function deck:UpdateMessages()
        -- No player text is executed. The channel is fixed and every
        -- expansion must fit one plain, validated chat line.
        local function expand(id,i,n)
            local location=i and P:CallLocation(map,i)
            local text=P:FormatMessage(P:MessageTemplate(id),location,n)
            if P.FieldChatLine("INSTANCE_CHAT",text) and P.FieldChatLine("RAID_WARNING",text) then return text end
            return P:FormatMessage(P.defaultMessages[id],i and nodes[i].name,n)
        end
        for id,page in pairs(self.pages) do
            if id=="support" then
                for n,b in ipairs(page.keys) do fieldAction(b,P:QuickCallText(quick[n][1])) end
            elseif page.orders then
                for i,key in ipairs(page.orders) do
                    local text=expand(key)
                    fieldAction(page.keys[i],text)
                    P.FitPhone(page.keys[i].caption,text,18,true)
                end
            elseif id=="count" then
                local groups=P:SpeedDialCounts(map)
                for n,key in ipairs(page.keys) do
                    for i in ipairs(nodes) do
                        local text=expand("inc",i,groups[n])
                        key:SetAttribute("bg"..i,P.FieldChatLine("INSTANCE_CHAT",text))
                        key:SetAttribute("rw"..i,P.FieldChatLine("RAID_WARNING",text))
                    end
                end
            elseif id~="inc" and id~="efc" and id~="map" then
                for i,b in ipairs(page.keys) do fieldAction(b,expand(id,i)) end
            end
        end
        self.messageRevision=P.fieldMessageRevision
    end
    function deck:Reset(initial)
        if not self.tabs[initial] then initial=order[1] end
        for id,page in pairs(self.pages) do
            if id==initial then page:Show() else page:Hide() end
        end
    end
    deck:UpdateMessages()
    deck:Reset()
    return deck
end

local function state()
    local map=activeField()
    return map,map and P:CallPhase() or 0
end
local function changed(r,instant)
    local map,phase=state()
    if r.map~=map or r.phase~=phase or r.horde~=P.horde or r.known~=P.teamKnown
        or r.locale~=P.locale or r.app~=F.app then return true end
    if map=="WSG" and (P:FlagState("efc",phase)~=r.efc or P:FlagState("ffc",phase)~=r.ffc) then return true end
    if map and not instant then
        for i=1,#P.nodes[map] do if r.owners[i]~=owner(map,i) then return true end end
    end
    return false
end
function F:ResetRoutes()
    if route then P:CancelConfirm() end
    route=nil
end
function F:RoutesChanged(force)
    if not self.active or self.mode~="awake" or (self.app~="call" and self.app~="map") then return end
    if force or not route or changed(route) then
        self:ResetRoutes()
        self:Refresh()
    end
end
-- A recycled button may represent another site. The shell checks the
-- gesture generation too, including presses lost when the screen hides.
function F:RouteButton(r,x,y,w,h,label,fn,bg,fg,size,sendKey)
    local page,armed,destination,blocked,mode=r.page
    local b=self:Button(x,y,w,h,label,function(_,mouse)
        if mouse and mouse~="LeftButton" then return end
        local down=armed
        armed=nil
        if not down or route~=r or page~=r.page or self.mode~="awake" or not self.active then return end
        P:RescanObjectives()
        if down~=(P.callGeneration or 0) or changed(r,sendKey=="instant") then
            self:RoutesChanged(true)
            self:Toast("Field changed. Choose again.")
            return
        end
        if sendKey and sendKey~="instant" then
            local allowed,why=self:CanCall(sendKey,false,sendKey=="inc")
            if not allowed or not destination or destination~=P:CallDestination(sendKey)
                or sendKey=="inc" and mode~=P:IncomingMode() then
                self:Toast(blocked or why or "Field changed. Choose again.")
                return
            end
        end
        fn()
    end,bg,fg,size)
    b.phoneDown=function()
        armed=P.callGeneration or 0
        if sendKey and sendKey~="instant" then
            local allowed,why=self:CanCall(sendKey,false,sendKey=="inc")
            mode=sendKey=="inc" and P:IncomingMode()
            destination=allowed and P:CallDestination(sendKey) or nil
            blocked=why
            if allowed and not destination then blocked=P.L("No instance channel.") end
        end
    end
    b.phoneMove=function(_,dx,dy)
        if dx*dx+dy*dy>100 then armed=nil end
    end
    self:Swipe(b,function() armed=nil end)
    return b
end
local function redraw()
    P:CancelConfirm()
    F:Refresh()
end
local function feedback(ok,text,channel)
    if F.TraceEvent then F:TraceEvent(ok and "sends" or "declined") end
    if ok then
        F:Home()
        F:Toast(channel=="RAID_WARNING" and "Raid warning requested." or "Team call requested.")
    else
        F:Toast(text or "Call unavailable.")
    end
end
local function dispatch(key,index,count)
    local ownerKey=index and route.map~="WSG" and P:Control(index) or nil
    feedback(P:SendBoardCall(key,index,count,nil,ownerKey,F))
end
local function eligible(key,index)
    if key=="numbered" then key="inc" end
    for _,allowed in ipairs(P:Actions(index)) do
        if allowed==key then return true end
    end
end
local function available(r,key)
    if key=="guard" or key=="efc" then return true end
    if r.source then return eligible(key,r.source) end
    for i=1,#P.nodes[r.map] do if eligible(key,i) then return true end end
end
function F:PickSite(r,i)
    if r.map=="WSG" then dispatch("efc",i) return end
    r.source=i
    redraw()
end
local function goBack()
    local r=route
    if not r then return F:Home() end
    if r.index then r.index=nil
    elseif r.action then r.action=nil
    elseif r.source then r.source=nil
    else return F:Home() end
    redraw()
end
local function top(r,title,tip)
    F:Title(P.mapNames[r.map],r.app=="map" and function() F:Home() end or goBack)
    F:Text(14,14,348,32,r.phase==3 and "SPEED DIAL" or "PREPARATION",14,F.accent)
    F:Text(14,58,270,35,title,23)
    F:Button(292,57,74,36,"Cancel",function()
        if r.source then r.index,r.action,r.source=nil,nil,nil redraw()
        else F:Home() end
    end,false,F.accent,15)
    F:Text(14,94,348,26,tip,15,F.dim)
end
local function choice(r,key)
    if key=="guard" or key=="opening" then return dispatch(key) end
    if atMid[key] then return dispatch(key,5) end
    if r.source and key~="numbered" then return dispatch(key,r.source) end
    r.action=key
    redraw()
end
-- Illustrated local switchboard operators. No portrait represents a caller.
local operator={AB=7,WSG=4,DS=9,AV=2}
local function line(r,tip)
    F:Title(P.mapNames[r.map],goBack)
    local panel=F:Box(0,0,376,636,"ffffff")
    panel:SetTexture(F.path.."Violet.tga")
    F:Box(98,6,180,27,"31204d",.89)
    F:Text(12,5,352,28,r.phase==3 and "TEL'ABIM   /   LIVE" or "TEL'ABIM   /   PREP",14,"ffffff","CENTER")
    local idx=operator[r.map] or 0
    local x,y=(idx%4)*.25,math.floor(idx/4)*.25
    local ring=F:Box(117,40,142,142,"fff5e8",.65)
    ring:SetTexture(F.path.."DialFace.tga")
    local t=F:Image(121,44,134,134,P.media.."Album\\romance.blp")
    t:SetTexCoord(x+.008,x+.242,y+.008,y+.242)
    if F.body.CreateMaskTexture and t.AddMaskTexture and t.RemoveMaskTexture then
        pcall(function()
            local m=t.letterShape or F.body:CreateMaskTexture()
            t.letterShape=m
            if m:SetTexture(P.media.."Letters\\Avatar.tga")==false then return end
            m:ClearAllPoints()
            m:SetAllPoints(t)
            t:AddMaskTexture(m)
            t.letterMask=m
        end)
    end
    F:Text(8,187,360,34,"Team calls",26,"ffffff","CENTER")
    F:Text(8,223,360,38,tip,15,"fcf3ff","CENTER")
    F:Box(14,12,74,76,"194659")
    iconArt(F:Image(28,18,46,46,nil),symbol("support"))
    local aid=F:RouteButton(r,14,12,74,76,"",function() r.aid=true F:Refresh() end,false)
    keyCaption(aid,"Team",52,21,16)
    aid:SetScript("OnEnter",function(b) callTip(b,P.L("Team calls"),P.L("Choose details")) end)
    aid:SetScript("OnLeave",dismiss)
    aid.quickId="support"
    local cancel=F:Button(300,13,63,58,"Cancel",function() F:Home() end,false,"ffffff",14)
    local endCap=F:Box(300,13,63,58,"d4244b")
    endCap:SetTexture(F.path.."DialFace.tga")
    cancel.shine:SetTexture(F.path.."DialFace.tga")
end
-- Unprotected fallback and the separate Map app route through P:Call.
-- These buttons have a single destination and never use a right-click macro.
local function routeHint(b,action,index,count)
    local snapshot=route
    b:SetScript("OnEnter",function()
        if not snapshot or route~=snapshot then return end
        if action=="numbered" then return callTip(b,F:SiteLabel(route.map,index),P.L("Choose a count")) end
        if action=="inc" and not count then
            return callTip(b,"Incoming "..P.nodes[route.map][index].name,routeText("INSTANCE_CHAT"))
        end
        local text,why=P:Describe(action,index,count)
        callTip(b,text or why,text and routeText(P:CallDestination(action)))
    end)
    b:SetScript("OnLeave",dismiss)
end
local function menu(r)
    local list={}
    if r.phase==1 or r.phase==2 then
        list[1]="opening"
    else
        for _,key in ipairs(r.map=="WSG" and warsong or actions) do
            if available(r,key) then list[#list+1]=key end
        end
    end
    local tip="Choose an order, then a location."
    if r.source then tip=P.L(F:SiteBadge(r,r.source)).."  /  "..P.L("Available calls")
    elseif list[1]=="opening" then tip="Preparation  /  Tap to announce the plan."
    elseif r.map=="WSG" then tip="Protect your carrier or report the enemy."
    elseif r.map=="DS" then
        tip=({allied="Your team holds the flag.",enemy="The enemy has the flag.",neutral="The flag is at midfield."})[P:Control(5)]
            or "Flag possession unknown."
    end
    local phone=r.app=="call" and not r.source
    if phone then line(r,tip) else top(r,r.source and F:SiteLabel(r.map,r.source) or "Team calls",tip) end
    if #list==0 then
        F:Text(20,phone and 315 or 180,336,54,"Waiting for objective data.",18,phone and "ffffff" or F.dim,"CENTER")
        return
    end
    -- A phone keypad for actions. Only a final, explicit choice can send.
    local small=#list>2
    local cols=small and 3 or #list
    local step=small and 121 or 169
    for i,key in ipairs(list) do
        local row=info[key]
        local idx=i-1
        local col=idx%cols
        local n=math.min(cols,#list-math.floor(idx/cols)*cols)
        local cx=188+(col-(n-1)*.5)*step
        local y=(phone and 270 or small and 147 or 161)+math.floor(idx/cols)*(phone and 106 or 142)
        local diameter=phone and (small and 63 or 78) or small and 78 or 92
        local direct=atMid[key] or key=="opening" or key=="guard" or r.source and key~="numbered"
        if phone then
            local halo=F:Box(cx-diameter/2-2,y-2,diameter+4,diameter+4,"ffffff",.52)
            halo:SetTexture(F.path.."DialFace.tga")
        end
        local circle=F:Box(cx-diameter/2,y,diameter,diameter,row[4],phone and .86 or 1)
        circle:SetTexture(F.path.."DialFace.tga")
        if phone then
            iconArt(F:Image(cx-20,y+diameter/2-20,40,40,nil),symbol(key))
        else
            F:MapGlyph(cx-20,y+diameter/2-20,40,row[3],"ffffff")
        end
        F:Text(cx-step/2,y+diameter+4,step,31,row[1],small and 16 or 18,phone and "ffffff" or F.fg,"CENTER")
        local b=F:RouteButton(r,cx-step/2+3,y,step-6,diameter+39,"",function() choice(r,key) end,false,nil,nil,direct and (key=="inc" and "instant" or key))
        b.shine:ClearAllPoints()
        P.at(b.shine,(step-6-diameter)/2,0,diameter,diameter)
        b.shine:SetTexture(F.path.."DialFace.tga")
        if direct then
            routeHint(b,key,atMid[key] and 5 or r.source)
        else
            b:SetScript("OnEnter",function() callTip(b,P.L(row[2]),P.L("Choose details")) end)
            b:SetScript("OnLeave",dismiss)
        end
    end
    if list[1]=="opening" then
        local line=P:Describe("opening")
        local t=F:Text(22,phone and 389 or 313,332,phone and 200 or 235,line or "Waiting for team data.",17,phone and "ffffff" or F.fg)
        t:SetWordWrap(true)
    elseif #list==2 and list[1]=="inc" and list[2]=="numbered" then
        F:Box(14,phone and 410 or 365,348,111,F.card)
        F:Text(29,phone and 423 or 378,318,34,"Incoming is available",18,F.accent)
        F:Text(29,phone and 461 or 416,318,46,"More calls appear when the game reports who holds a base.",16,F.dim)
    elseif r.map=="WSG" then
        local status={base="At base",ground="Dropped",held="Carried",unknown="Unknown"}
        F:Text(16,402,344,32,P.L("Your carrier").."  /  "..P.L(status[r.ffc]),17,phone and "ffffff" or F.fg,nil,true)
        F:Text(16,438,344,32,P.L("Enemy carrier").."  /  "..P.L(status[r.efc]),17,phone and "ffffff" or F.fg,nil,true)
        F:Text(16,482,344,38,"Tap a location to send the call.",14,phone and "efe9ff" or F.dim)
    end
end
local function locations(r)
    local numbered=r.action=="numbered"
    local inc=numbered or r.action=="inc"
    local terminal=not numbered and (inc and "instant" or r.action)
    top(r,inc and "Incoming" or info[r.action][1],numbered and "Select the location, then the count." or "Tap a location to send the call.")
    local function selectSite(i)
        if numbered then r.index=i redraw() else dispatch(r.action,i) end
    end
    if r.map=="WSG" then
        local mid=F:RouteButton(r,10,127,356,44,"Midfield",function() selectSite(6) end,F.card,F.accent,18,r.action)
        routeHint(mid,r.action,6)
        for n,i in ipairs(pairsWSG) do
            local x=10+((n-1)%2)*181
            local y=175+math.floor((n-1)/2)*52
            local _,color=F:SiteBadge(r,i)
            local b=F:RouteButton(r,x,y,175,47,F:SiteLabel(r.map,i),function() selectSite(i) end,color,"ffffff",15,r.action)
            routeHint(b,r.action,i)
        end
        return
    end
    local n=0
    for i,node in ipairs(P.nodes[r.map]) do
        if eligible(r.action,i) then
            local name,color,tag=F:SiteBadge(r,i)
            local b
            if r.map=="AV" then
                local x,y=10+n%3*120,125+math.floor(n/3)*66
                F:Box(x,y,115,60,F.card)
                F:Box(x+4,y+12,5,36,color)
                local text=F:Text(x+12,y+2,99,56,node.name,14,F.fg,"CENTER")
                text:SetWordWrap(true)
                b=F:RouteButton(r,x,y,115,60,"",function() selectSite(i) end,false,nil,nil,terminal)
            else
                local y=127+n*89
                F:Box(10,y,356,81,F.card)
                F:Box(22,y+23,35,35,color)
                F:Text(22,y+23,35,35,tag,17,"ffffff","CENTER")
                F:Text(68,y+13,260,29,node.name,20)
                F:Text(68,y+42,260,23,name,15,F.dim)
                iconArt(F:Image(317,y+23,35,35,nil),landmarks[r.map][i])
                b=F:RouteButton(r,10,y,356,81,"",function() selectSite(i) end,false,nil,nil,terminal)
            end
            routeHint(b,r.action,i)
            n=n+1
        end
    end
end
local function counts(r)
    local index=r.index or r.source
    top(r,F:SiteLabel(r.map,index),"Incoming  /  Tap an enemy count to send.")
    local columns=r.map=="AV" and 3 or 2
    local w,h=360/columns,143
    for i,label in ipairs(P:SpeedDialCounts(r.map)) do
        local x=(376-w*columns)/2+((i-1)%columns)*w
        local y=126+math.floor((i-1)/columns)*h
        local d=math.min(w,h)-6
        local key=F:RouteButton(r,x+(w-d)/2,y,d,d,label,function()
            dispatch("inc",index,label)
        end,F.card,F.fg,columns==3 and 23 or 30,"inc")
        key.face:SetTexture(F.path.."DialFace.tga")
        key.shine:SetTexture(F.path.."DialFace.tga")
        routeHint(key,"inc",index,label)
    end
end
local function canHail()
    if P.demo or F.entered==false or not F.apps or not F.apps.soulber or not P.Mobility or not P.Mobility.ready then return false end
    if read(C_Commentator and C_Commentator.IsSpectating) then return false end
    local inside,kind=F:Read(IsInInstance)
    return inside==false or inside==true and (kind=="party" or kind=="raid" or kind=="scenario")
end
local function quickPad(r,field)
    local channel=field and "INSTANCE_CHAT" or P:QuickChannel()
    local label=channels[channel]
    F:Text(14,89,202,36,"Team calls",22,F.fg)
    if label then
        F:Box(222,92,142,30,F.card)
        F:Text(226,92,134,30,label,16,F.accent,"CENTER")
    end
    local columns,step=field and 3 or 4,field and 112 or 75
    local width=360/columns
    for n=1,(field and 12 or #quick) do
        local action,legend,icon=unpack(quick[n])
        local x,y=11+(n-1)%columns*width,129+math.floor((n-1)/columns)*step
        local shown=P:QuickCallText(action)
        local tint=n<=4 and "164955" or n<=12 and "263957" or n<=20 and "313c61" or "49375a"
        local w,h=width-6,step-6
        F:Box(x,y,w,h,channel and tint or F.card)
        local d=field and 68 or 40
        local pic=F:Image(x+(w-d)/2,y+(field and 6 or 4),d,d,nil)
        iconArt(pic,icon)
        pic:SetAlpha(channel and 1 or .60)
        local permitted
        local key=F:RouteButton(r,x,y,w,h,"",function()
            if not permitted or not field and not canHail() then
                F:Toast(channel and "Chat is unavailable." or "Join a group to send calls.")
                return
            end
            permitted=nil
            local ok,why=P:SendQuickCall(action,channel,shown)
            if ok then F:Sound("send") end
            F:Toast(ok and shown or why,nil,true)
        end,false)
        keyCaption(key,legend,field and 74 or 45,field and 28 or 20,field and 20 or 17)
        if not channel then key.caption:SetTextColor(P.rgb(F.dim)) end
        quickHint(key,action,channel,shown,field)
        local down=key.phoneDown
        key.phoneDown=function(b,mouse)
            permitted=channel and (field and F:CanCall("inc",false,true)
                or not field and canHail() and P:QuickChannel()==channel) and P:IncomingMode()
            down(b,mouse)
        end
    end
    local hint=channel and "Tap a call to send it to your group." or "Join a group to send calls."
    local footer=F:Text(16,580,344,48,hint,16,F.dim,"CENTER")
    F.quickPreview=function(id)
        P.FitPhone(footer,id and P:QuickCallText(id) or P.L(hint),16,true)
    end
end
local function taxiLobby(r)
    F:Title("Call")
    F:Box(12,7,352,76,"ffcc36")
    F:Image(22,15,60,60,"Interface\\AddOns\\iPeel\\Apps\\Art\\soulber.tga")
    F:Text(94,12,254,36,"Call a taxi",23,"151b25","LEFT")
    F:Text(94,46,254,30,"Find a summon or offer one.",15,"483500","LEFT")
    F:RouteButton(r,12,7,352,76,"",function()
        if canHail() then F:Open("soulber") else F:RoutesChanged(true) end
    end,false)
    quickPad(r,false)
end
function F:DialView()
    if route and changed(route) then self:ResetRoutes() end
    if not route then
        P:CancelConfirm()
        P.heading=false
        local map,phase=state()
        route={map=map,phase=phase,app=self.app,horde=P.horde,known=P.teamKnown,locale=P.locale,owners={}}
        if map then
            P:RescanObjectives()
            for i=1,#P.nodes[map] do route.owners[i]=owner(map,i) end
            route.efc,route.ffc=P:FlagState("efc",phase),P:FlagState("ffc",phase)
        end
    end
    local r=route
    r.page={}
    r.budget=nil
    local map=r.app=="map" and not r.source
    if r.app=="call" and not r.map and canHail() then return taxiLobby(r) end
    -- Entry during lockdown can delay the first protected deck. The next
    -- PLAYER_REGEN_ENABLED attaches it to the open Call screen automatically.
    if r.app=="call" and r.map and not self.fieldDeck and UIParent.SetAttribute
        and SecureHandlerSetFrameRef and self.BuildFieldDeck and InCombatLockdown() then
        self:Title(P.mapNames[r.map])
        self:Icon("Radio",137,122,102)
        self:Text(15,258,346,70,"Calls will refresh after combat.",19,self.fg,"CENTER")
        return
    end
    if not r.map or r.phase==0 or r.phase>=4 then
        self:Title(map and "Map" or "Team calls")
        if map then self:MapGlyph(151,118,74,13,F.accent)
        else self:Icon("Radio",137,92,102) end
        self:Text(12,212,352,48,not map and "No signal" or r.map and P.mapNames[r.map] or "No active battleground",23,F.fg,"CENTER")
        self:Text(15,269,346,47,not r.map and (map and "Maps open inside a battleground." or "Join a battleground to make team calls. Our towers refuse to leave the field.")
            or r.phase>=4 and "Match closed." or "Waiting for the match phase.",16,F.dim,"CENTER")
        if not r.map then
            for i,code in ipairs(P.order) do self:Text(14,330+i*39,348,31,P.mapNames[code],18,F.fg,"CENTER") end
        end
        return
    end
    if map then return self:DrawAtlas(r) end
    if r.aid then
        self:Title("Team calls",function() r.aid=nil self:Refresh() end)
        self:Icon("Radio",145,5,86)
        return quickPad(r,true)
    end
    if r.action and (r.index or r.source) then counts(r)
    elseif r.action then locations(r)
    else menu(r) end
    r.n=nil
    if r.action~="inc" then
        r.budget=self:Text(16,596,344,27,"",15,r.app=="call" and not r.action and "ece6ff" or self.dim,"CENTER")
    end
end
F:Register("call",function(self) self:DialView() end)
F:Tick(function(self)
    local r=route
    if not self.active or self.mode~="awake" or not r or not r.budget then return end
    local n,wait=P:Budget()
    local seconds=math.ceil(wait)
    if r.n~=n or r.seconds~=seconds or r.liveText~=r.budget then
        r.n,r.seconds,r.liveText=n,seconds,r.budget
        local caption=n==0 and P.L("Next call in %ss"):format(seconds) or P.L("%s of 2 calls available"):format(n)
        P.FitPhone(r.budget,caption,15,true)
    end
end)
