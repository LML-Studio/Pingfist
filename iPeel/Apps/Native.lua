-- Two native routes in the existing phone. Screens only borrow iPeel's controls.
local _,P=...
local F,S=P.Phone,P.Mobility
local food={eats=true,foodsettings=true,pantry=true,menu=true,cart=true,delivery=true,feedback=true,conjure=true,
    foodranks=true,foodstock=true,foodhistory=true}
local roots={soulber="ride",doughdash="eats"}
local names={soulber="Taxi",doughdash="DoughDash"}
local page,part,stack,dialog,wanted,editing=nil,1,{}
local scrollOffset,scrollPane=0,nil
local function continuous()
    return F.app=="doughdash" or F.app=="soulber" and
        (page=="stops" or page=="place" or page=="saved" or page=="places" or page=="riderTools" or page=="details")
end
local pendingSearch,openingQuote,returnToMap,resumeMap
local drafts={}
local function owner(id) return food[id] and "doughdash" or "soulber" end
function S.Visible()
    return S.ready and F.active and F.entered~=false and F.mode=="awake" and roots[F.app] and F.root:IsVisible() and not F.cover:IsShown()
end
function S.Current() if S.Visible() then return page end end
-- Consume one explicit open only after the phone accepted the navigation.
-- Layout, redraw, wake and loading-screen callbacks have no search intent.
function F:StopTaxiDiscovery()
    pendingSearch=nil
    S.MealQueryID=nil
    if S.DiscoveryClose and S.ready then S.DiscoveryClose() end
end
function F:StartTaxiDiscovery()
    local requested=pendingSearch
    pendingSearch=nil
    if requested and requested==self.app and S.ready then
        if requested=="doughdash" then
            if S.Current()=="eats" and not dialog and S.FoodDiscovery then S.Guard(S.FoodDiscovery,true) end
        elseif S.DiscoveryOpen then S.Guard(S.DiscoveryOpen,requested) end
    end
end
function F:RouteApps(name)
    self:StopTaxiDiscovery()
    if name=="map" and not resumeMap and self.ResetWorldMap then self:ResetWorldMap() end
    -- Direct compatibility settings must be safe to visit before discovery.
    local preferences=name=="soulber" and (wanted=="legacy" or wanted=="network" or wanted=="mapMenu")
    if (name=="soulber" or name=="map") and not preferences and not openingQuote and not resumeMap then pendingSearch=name end
    if name=="doughdash" and (not wanted or wanted=="eats") then pendingSearch=name end
    returnToMap=openingQuote and name=="soulber"
    if not roots[name] and not roots[self.app] then return end
    if roots[name] and S.ready then
        if name=="soulber" then S.travelOpened=true end
        if wanted~="legacy" and wanted~="mapMenu" then S.Guard(S.Net.Connect) end
    end
    drafts={}
    scrollOffset=0
    self.resumeCast=nil
    page,part,stack,dialog,editing=wanted or roots[name],1,{},nil,nil
    if name=="soulber" and page~="ride" and not returnToMap then stack[1]={key="ride",part=1} end
    wanted=nil
end
function F:SuspendApps()
    self:StopTaxiDiscovery()
    if not roots[self.app] then return end
    drafts={}
    dialog,editing=nil,nil
    self:DisarmApps()
    local fields=self.pool.EditBox
    for i=1,fields and fields.used or 0 do fields[i]:ClearFocus() end
end
function S.Open(id,fromMap)
    id=id or "ride"
    if not F.active then P:Print("Choose phone mode with /ipeel phone.") return end
    if not S.Renderer(id) then return end
    wanted=id
    openingQuote=fromMap and F.app=="map" and id=="details"
    F:Open(owner(id))
    wanted,openingQuote=nil,nil
end
function S.Close() if S.Visible() then F:Open("media") end end
function F:OpenTaxiPins()
    if not S.ready or not S.IsTownMap() or S.Busy() or not self.active or not P.db.hudEnabled then return false end
    resumeMap=true
    local ok=pcall(self.Open,self,"map")
    resumeMap=nil
    return ok and self.app=="map" and self.mode=="awake" and not self.cover:IsShown()
end
function S.OpenTaxiMap()
    if S.Visible() and F.app=="soulber" and S.IsTownMap() and not S.Busy() then F:Open("map") end
end
local function visit(id,reset)
    if not S.Renderer(id) then S.Note("This screen is unavailable.") return end
    if not S.Visible() or owner(id)~=F.app then S.Open(id) return end
    if F.app=="soulber" and (reset or id=="ride") then
        returnToMap=nil
        stack=id=="ride" and {} or {{key="ride",part=1}}
    elseif reset then stack={}
    elseif id~=page then
        if F.app=="soulber" then
            for i=#stack,1,-1 do
                if stack[i].key==id then
                    scrollOffset=stack[i].offset or 0
                    for j=#stack,i,-1 do stack[j]=nil end
                    drafts={}
                    page,part,dialog,editing=id,1,nil,nil
                    F:Refresh()
                    return
                end
            end
        end
        if #stack>=16 then table.remove(stack,2) end
        stack[#stack+1]={key=page,part=part,offset=scrollOffset}
    end
    if id=="eats" then pendingSearch="doughdash" end
    scrollOffset=0
    drafts={}
    page,part,dialog,editing=id,1,nil,nil
    F:Refresh()
end
function S.Go(id) visit(id,false) end
function S.Back()
    if dialog then dialog=nil F:Refresh() return end
    local previous=table.remove(stack)
    if not previous and returnToMap then
        resumeMap=true
        F:Open("map")
        resumeMap=nil
        return
    end
    if not previous then F:Open(F.taxiFromCall and "call" or "media") return end
    drafts={}
    scrollOffset=previous.offset or 0
    page,part,editing=previous.key,previous.part,nil
    F:Refresh()
end
function S.Confirm(text,fn)
    if not S.Visible() or dialog or S.Busy() then S.Note("Confirm outside combat with the app open.") return end
    dialog={text=S.Clean(text,480),accept=fn}
    F:Refresh()
end
function S.Paint()
    if not S.Visible() or dialog or F.dragging or editing then return end
    if F.current and F.selectedAt and S.Now()-F.selectedAt<8 then return end
    local buttons,fields=F.pool.Button,F.pool.EditBox
    for i=1,buttons and buttons.used or 0 do
        local b=buttons[i]
        if b.arm==F.generation then
            if b.gesture==F.gesture and S.Read(IsMouseButtonDown,"LeftButton") then
                S.Refresh()
                return
            end
            b.arm=nil
        end
    end
    for i=1,fields and fields.used or 0 do
        if fields[i].HasFocus and fields[i]:HasFocus() then return end
    end
    F:Refresh()
end
local notices={}
local function canNotify()
    return F.active and F.mode=="awake" and F.root:IsVisible() and not F.cover:IsShown() and not dialog
end
function S.Toast(text)
    if not canNotify() then return end
    if F.toast:IsShown() then
        if (notices[#notices] or F.toast.caption:GetText())~=text then
            if #notices>=4 then table.remove(notices,1) end
            notices[#notices+1]=text
        end
    else F:Toast(text,nil,true) end
    return true
end
F:Tick(function(self,now)
    if #notices==0 then return end
    if self.mode~="awake" or not self.active then notices={}
    elseif canNotify() and not self.toast:IsShown() then self:Toast(table.remove(notices,1),nil,true) end
end)
local aliases={dispatch="drive",travel="ride",trips="history",logbook="history",help="guide",tips="guide",
    netreport="network",kitchen="pantry",orders="foodhistory"}
function P:AppCommand(app,arg)
    if not S.ready then F:Open(app) return end
    local cmd,query=S.Clean(arg):match("^(%S*)%s*(.*)$")
    cmd=cmd:lower()
    if cmd=="close" then S.Close()
    elseif cmd=="status" then S.Note(S.Net.Status())
    elseif app=="doughdash" then
        local id=cmd=="settings" and "foodsettings" or aliases[cmd] or cmd
        S.Open(food[id] and id or "eats")
    elseif cmd=="find" then S.Search(query)
    elseif cmd=="week" then S.OpenWeek()
    elseif cmd=="" then S.Open("ride")
    elseif S.Renderer(aliases[cmd] or cmd) and not food[cmd] then S.Open(aliases[cmd] or cmd)
    else S.Search(arg) end
end
local lastSound=0
S.On("RIDE",function(r)
    if not r then return end
    if not S.Visible() or F.app~="soulber" then
        S.Note("Summon to "..r.dest.."  /  "..r.state.."  /  /ipeel taxi track")
    end
    if S.prefs.sound and S.Now()-lastSound>3 then lastSound=S.Now() F:Sound("recv") end
end)
local palettes={
    {"Taxi yellow","734309","ffcf36","ffe082","292a2f","3d3e44"},
    {"Deep sea","01655d","98ffe5","91e6df","123337","195158"},
    {"Sunset","934112","ffd889","ffbead","382331","5f3642"},
    {"Orchid","6842a8","f6d5ff","ccb6ff","30254a","49356b"},
    {"High contrast","0043ac","ffff77","c7ecff","0a1427","173568"},
}
function S.Palette(ui)
    local n=palettes[S.prefs.palette] and S.prefs.palette or 1
    ui:Row("Taxi colours",palettes[n][1],function()
        S.prefs.palette=n%#palettes+1
    end,"Change","compass")
end
S.Page("more",function(ui)
    ui:Title("Travel")
    ui:Pair(P.L("Travel tools"),function() S.Go("services") end,P.L("Trip log"),function() S.Go("history") end)
    ui:Pair("Quick setup",function() S.Go("guide") end,"Passport",function() S.Go("passport") end)
    ui:Title("Connections")
    ui:Row("Network",S.Net.Status(),function() S.Go("network") end,"View","bolt")
    ui:Row("My alerts","Drivers and watched destinations",function() S.Go("saved") end,"Edit","bell")
    ui:Title("Preferences")
    S.Palette(ui)
    ui:Toggle("Show drivers on the world map",S.prefs.pins~=false,S.SetPins)
    ui:Toggle("Hide names in ride listings",S.prefs.private==true,function(v) S.prefs.private=v end)
    ui:Toggle("Sound for trip updates",S.prefs.sound==true,function(v) S.prefs.sound=v end)
    S.TravelPreferences(ui)
    ui:Title("Compatibility")
    ui:Row("Shared offers (Taxi + food)",P.L(S.WuberEnabled() and "Enabled" or "Disabled"),function() S.Go("legacy") end,"Details","portal")
    ui:Text("iPeel "..S.version.."   /   "..(S.errorCount or 0).." local errors this session.")
    ui:Action("Clear trip history",function()
        S.Confirm("Remove this character's trip log? Food orders and the shift ledger will stay.",function()
            local log=S.History()
            for i=#log,1,-1 do
                if log[i].kind~="Food received" and log[i].kind~="Food delivered" then table.remove(log,i) end
            end
        end)
    end,"danger")
end)

-- Keep protected casts off the movable phone hierarchy. Recheck identity, page
-- and geometry at the actual click, including a user-assigned ritual binding.
_G["BINDING_NAME_CLICK iPeelRitualButton:LeftButton"]="Taxi - Cast the visible summoning ritual"
local gate,ritual,meal,cast
local function samePlace(c)
    if not c or not S.Visible() or dialog or F.dragging or F.generation~=c.generation or page~=c.page then return false end
    local x,y=F.body:GetCenter()
    return x and y and math.abs(x-c.x)<.5 and math.abs(y-c.y)<.5 and F.body:GetEffectiveScale()==c.scale
end
function F:DisarmApps(interrupted)
    if interrupted and cast then
        if self.root and not self.root:IsVisible() then self.resumeCast=true else S.Refresh() end
    end
    cast=nil
    if gate and not S.Busy() and (gate:IsShown() or ritual:IsShown() or meal:IsShown()) then
        gate:Hide()
        for _,b in ipairs({ritual,meal}) do
            b:Hide()
            b:SetAttribute("type",nil)
            b:SetAttribute("spell",nil)
            b:SetAttribute("unit",nil)
        end
    end
end
local function checkCast(b,key)
    if S.Busy() then return end
    b:SetAttribute("type",nil)
    local c=cast
    if editing or key~="LeftButton" or not samePlace(c) or c.button~=b or not b:IsVisible() then return end
    local ok,reason=S.Guard(c.guard)
    if ok~=true then S.Note(reason or "Check your spell and target again.") return end
    local a=c.attrs
    if a.type=="spell" and (type(a.spell)=="string" or type(a.spell)=="number") then
        b:SetAttribute("spell",a.spell)
        b:SetAttribute("unit",a.unit)
        b:SetAttribute("type","spell")
    end
end
local function prepare()
    if gate or not RegisterStateDriver or S.Busy() then return end
    gate=CreateFrame("Frame",nil,UIParent,"SecureHandlerBaseTemplate")
    gate:Hide()
    RegisterStateDriver(gate,"visibility","[combat] hide")
    ritual=CreateFrame("Button","iPeelRitualButton",gate,"SecureActionButtonTemplate")
    meal=CreateFrame("Button",nil,gate,"SecureActionButtonTemplate")
    for _,b in ipairs({ritual,meal}) do
        b:Hide()
        b:RegisterForClicks("AnyDown","AnyUp")
        b:SetScript("PreClick",checkCast)
        b:SetScript("PostClick",function(self) if not S.Busy() then self:SetAttribute("type",nil) end end)
    end
    gate:SetScript("OnUpdate",function()
        if not S.Busy() and not samePlace(cast) then F:DisarmApps() S.Refresh() end
    end)
end
S.On("READY",prepare)
S.On("PLAYER_REGEN_DISABLED",function() dialog=nil cast=nil S.Refresh() end)
S.On("PLAYER_REGEN_ENABLED",function() F:DisarmApps() prepare() S.Refresh() end)
local function arm(r,y,h)
    if S.Busy() or not gate or not F.body.GetFrameStrata or F.dragging then return false end
    local x,cy=F.body:GetCenter()
    if not x or not cy then return false end
    ritual:Hide()
    meal:Hide()
    local b=page=="ticket" and ritual or meal
    cast={generation=F.generation,page=page,x=x,y=cy,scale=F.body:GetEffectiveScale(),button=b,attrs=r.attrs,guard=r.guard}
    gate:SetFrameStrata(F.body:GetFrameStrata())
    gate:SetFrameLevel(F.body:GetFrameLevel()+2)
    gate:SetScale(cast.scale/UIParent:GetEffectiveScale())
    gate:SetSize(376,640)
    gate:ClearAllPoints()
    gate:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x,cy)
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT",gate,"TOPLEFT",12,-y)
    b:SetSize(352,h)
    b:Show()
    gate:Show()
    return true
end

local ui,rows={},{}
local function add(k,h,t,s,fn,edge,icon)
    local r={kind=k,h=h,t=t,s=s,fn=fn,edge=edge,icon=icon}
    rows[#rows+1]=r
    return r
end
function ui:Title(t) add("title",30,t) end
function ui:Text(t)
    for line in (tostring(t or "").."\n"):gmatch("(.-)\n") do
        line=S.Clean(line,2000)
        while #line>0 do
            local text=S.Clean(line,200)
            if #text<#line then text=text:match("^(.*)%s+%S+$") or text end
            add("text",math.ceil(#text/39)*18+13,text)
            line=line:sub(#text+1):gsub("^%s+","")
        end
    end
end
function ui:Row(t,s,fn,edge,icon) return add("row",59,t,s,fn,edge,icon) end
function ui:Action(t,fn,style) add("action",46,t,nil,fn).style=style end
function ui:Pair(t,fn,b,g,style)
    local r=add("pair",46,t,nil,fn)
    r.other,r.second,r.style=b,g,style
end
function ui:Toggle(t,v,fn) add("toggle",46,t,nil,function() fn(not v) end,v and "On" or "Off") end
function ui:Input(t,value,fn,max)
    local r=add("edit",68,t,tostring(value or ""),fn)
    r.max=math.min(512,math.max(1,S.Num(max) or 80))
end
function ui:Secure(t,attrs,guard)
    if S.Busy() or type(guard)~="function" then self:Text("Use the spellbook outside combat.") return end
    local r=add("secure",49,t)
    r.attrs,r.guard=attrs,guard
end
function ui:Banner(t,s,art)
    add("banner",102,t,s,nil,nil,page=="pantry" and "counter" or art)
end
function ui:Hero(t,s,art) self:Banner(t,s,art=="dispatch" and "routes" or art or "routes") end
function ui:Ticket(from,to,sub,price) add("ticket",124,to,sub,nil,price).from=from end
function ui:Stop(t,s,price,fn,tag) add("stop",74,t,s,fn,price).tag=tag end
function ui:TaxiChoices(rider,ride,driver,drive)
    local r=add("choices",520,rider,driver,ride)
    r.drive=drive
end
function ui:Station(zone,status,price) add("station",134,zone,status,nil,price) end
function ui:Meter(value,save,offer,blocker)
    local r=add("meter",blocker and 204 or 154,"Your fare",value,save)
    r.offer,r.blocker=offer,blocker
end
function ui:Merchant(name,location,details,price,fn,free)
    local r=add("merchant",94,name,location,fn,price)
    r.details,r.free=details,free
end
function ui:Product(icon,t,s,n,minus,plus,rank)
    local r=add("product",87,t,s,rank,n,icon)
    r.minus,r.plus=minus,plus
end
function ui:MealSteps(step) add("deliverySteps",57,step) end

local asphalt,yellow="191a1d","ffcf36"
local ink,dim,card,secondary,primary,accent,tint,subtle,good,bad,onPrimary
local function colours()
    onPrimary="ffffff"
    if F.app=="doughdash" then
        if F.db.theme=="Light" then
            ink,dim,card,secondary,primary,accent,tint,subtle,good,bad="3f1525","6a4542","ffebd9","ffd2b7","b31f35","aa263f","882b21","fde4ce","00604b","992033"
        else
            ink,dim,card,secondary,primary,accent,tint,subtle,good,bad="fff6e8","f0cfc4","392030","592933","bc243a","ffca79","ffa88e","2f1d2c","8ff1c7","ff958f"
        end
    else
        local p=palettes[S.prefs.palette] or palettes[1]
        primary,onPrimary=yellow,asphalt
        if F.db.theme=="Light" then
            ink,dim,card,secondary,accent,tint,subtle,good,bad=asphalt,"565148","fff8e8","ece4cf","734309","65431f","f6f0df","006447","a4213e"
        else
            ink,dim,card,secondary,accent,tint,subtle,good,bad="fffaf0","d5d1c8","292a2f","3d3e44",yellow,"ffe082",asphalt,"91edbe","ff9898"
        end
        if S.prefs.palette and S.prefs.palette~=1 then
            if F.db.theme=="Light" then accent,tint=p[2],p[2]
            else card,secondary,accent,tint=p[5],p[6],p[3],p[4] end
        end
    end
end
local function text(x,y,w,h,v,size,colour,align)
    return F:Text(x,y,w,h,tostring(v or ""),size,colour or ink,align,true)
end
local glyph={bag=true,cloche=true,compass=true,tram=true,receipt=true}
local function image(icon,x,y,size,colour)
    if not icon then return end
    if icon=="cab" then icon="soulber" end
    local path=type(icon)=="string" and not icon:find("[/\\]") and S.Icon(icon) or icon
    local pic=F:Image(x,y,size,size,path)
    local mono=type(icon)=="string" and (icon:match("([^/\\]+)%.tga$") or icon)
    if glyph[mono] or F.db.theme=="Light" and mono and mono~="soulber" and mono~="doughdash"
        and mono~="meal" and mono~="bread" and mono~="water" and not mono:find("[/\\]") then
        pic:SetVertexColor(P.rgb(colour or tint))
    end
    return pic
end
local total
local function turn(d)
    local n=math.min(total,math.max(1,part+d))
    if n~=part and not dialog and not editing then drafts={} part=n F:Refresh() end
end
local function swipe(dx,dy)
    if math.max(math.abs(dx),math.abs(dy))<35 then return end
    if math.abs(dx)>math.abs(dy) then turn(dx<0 and 1 or -1) else turn(dy>0 and 1 or -1) end
end
-- Make the phone cancel a dragged press on a fixed tab or confirmation.
local function ignoreSwipe() end
local function callback(fn,editor)
    local gen=F.generation
    return function()
        if not S.Visible() or gen~=F.generation then return end
        if editing and not editor then
            editing:SetFocus()
            S.Note("Press Enter to save your edit or Escape to discard it.")
            return
        end
        editing=nil
        S.Guard(fn)
        if gen==F.generation then S.Refresh() end
    end
end
local function button(x,y,w,h,label,fn,bg,fg,size,editor)
    if not fn then return end
    local b=F:Button(x,y,w,h,label,callback(fn,editor),bg,fg,size or 16,true)
    if scrollPane then
        scrollPane:touch(b,y,h)
        return b
    end
    if continuous() or dialog then return F:Swipe(b,ignoreSwipe) end
    F:Swipe(b,swipe)
    if total>1 and not dialog then
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",function(_,delta) turn(delta>0 and -1 or 1) end)
    end
    return b
end
local function action(x,y,w,h,title,fn,style)
    local main=style=="primary"
    button(x,y,w,h,title,fn,main and primary or secondary,main and onPrimary or style=="danger" and bad or ink)
end
local function checks(x,y,c,n)
    for i=0,n-1 do
        local square=F:Box(x+i*9,y+i%2*9,9,9,c)
        square:SetTexCoord(.25,.75,.25,.75)
    end
end
local function taxiChoice(y,driver,title,detail,fn,compact)
    local bg,fg=driver and asphalt or yellow,driver and yellow or asphalt
    local height=compact and 238 or 282
    F:Box(12,y,352,height,bg)
    checks(46,y+46,fg,6)
    checks(276,y+46,fg,6)
    local path=driver and S.Icon("soulber") or F.path.."map.tga"
    local side=compact and 118 or 142
    F:Image((376-side)/2,y+(compact and 16 or 28),side,side,path)
    text(38,y+height-105,300,42,title,32,fg,"CENTER")
    text(38,y+height-62,300,38,detail,17,driver and "ffefcd" or "483500","CENTER")
    local b=button(12,y,352,height,"",fn,false)
    b.shine:SetTexture(F.path.."App.tga")
end
local function meter(r,y)
    local gen=F.generation
    local function save(v,delta)
        if gen~=F.generation or not S.Visible() then return end
        editing=nil
        if S.Guard(r.fn,v,delta) then drafts[r.t]=nil end
        if gen==F.generation then F:Refresh() end
    end
    text(16,y,124,25,P.L("Your fare"),18,ink)
    text(140,y,220,25,P.L("Type gold or coins"),15,dim,"RIGHT")
    local e=F:Input(102,y+30,172,54,drafts[r.t] or r.s,18,save,"2g 50s")
    e.fill:SetVertexColor(P.rgb(card))
    e:SetTextColor(P.rgb(ink))
    e:SetFont(P.PhoneFont or STANDARD_TEXT_FONT or P.font,18,"")
    e:SetJustifyH("CENTER")
    local changed=e:GetScript("OnTextChanged")
    e:SetScript("OnTextChanged",function(self,user)
        if user then editing=self drafts[r.t]=self:GetText() end
        changed(self,user)
    end)
    e:SetScript("OnEscapePressed",function(self)
        drafts[r.t],editing=nil,nil
        self:ClearFocus()
        F:Refresh()
    end)
    e:SetScript("OnHide",function(self)
        self:SetJustifyH("LEFT")
        self:SetScript("OnHide",nil)
    end)
    if drafts[r.t] then editing=e end
    button(12,y+30,82,54,"- 50s",function() save(e:GetText(),-5000) end,secondary,ink,18,e)
    button(282,y+30,82,54,"+ 50s",function() save(e:GetText(),5000) end,secondary,ink,18,e)
    if r.blocker then
        F:Box(12,y+95,352,53,secondary)
        text(16,y+95,344,53,P.L("Go live"),21,dim,"CENTER")
        text(16,y+152,344,44,P.L(r.blocker),16,ink,"CENTER")
    else
        button(12,y+95,352,53,P.L("Go live"),function()
            local value=e:GetText()
            e:ClearFocus()
            r.offer(value)
        end,primary,onPrimary,21,e)
    end
end
function F:FocusAppField()
    local fields=self.pool.EditBox
    if not S.Visible() or not fields or fields.used==0 then return false end
    local at=0
    for i=1,fields.used do if fields[i]:HasFocus() then at=i break end end
    self:Blur()
    local target=fields[at%fields.used+1]
    if continuous() and self.messageScroll and target.messageY then
        self.messageScroll:move(target.messageY-24,true)
    end
    target:SetFocus()
    return true
end
local function showRow(r,y)
    local k,h=r.kind,r.h-6
    if k=="choices" then
        local map=S.IsTownMap() and not S.Busy()
        taxiChoice(52,false,P.L("Need a ride?"),r.t,r.fn,map)
        taxiChoice(map and 390 or 346,true,P.L("Offer a ride"),r.s,r.drive,map)
        if map then
            F:Box(12,300,352,80,card)
            F:Image(25,311,58,58,P.media.."WorldMap\\Cab.tga")
            text(96,307,235,32,P.L("Map"),22,ink)
            text(96,340,235,26,P.L("See driver locations"),15,dim)
            F:MapGlyph(329,328,22,9,accent)
            button(12,300,352,80,"",S.OpenTaxiMap,false)
        end
    elseif k=="meter" then
        meter(r,y)
    elseif k=="station" then
        F:Box(12,y,352,h,asphalt)
        image("cab",26,y+23,82)
        text(122,y+12,224,25,r.edge and P.L("SUMMON TO") or P.L("YOUR LOCATION"),14,"ffe393")
        text(122,y+39,226,47,r.t,23,"ffffff")
        text(122,y+88,226,27,S.ShiftLabel(r.s)..(r.edge and "  /  "..r.edge or ""),18,r.s=="Live" and "95edb6" or yellow)
    elseif k=="title" then
        text(16,y,344,25,r.t,18,accent)
    elseif k=="text" then
        text(16,y,344,h,r.t,15,dim)
    elseif k=="banner" and F.app=="soulber" then
        F:Box(12,y,352,h,asphalt)
        F:Image(28,y+15,66,66,r.icon=="map" and F.path.."map.tga" or S.Icon("soulber"))
        text(110,y+10,239,32,r.t,24,yellow)
        text(110,y+43,240,40,r.s,16,"fffaf0")
    elseif k=="banner" then
        F:Image(12,y,352,96,S.Icon(r.icon))
        text(26,y+12,179,35,r.t,23,"ffffff")
        text(26,y+47,180,39,r.s,15,"fff4d8")
    elseif k=="ticket" then
        F:Box(12,y,352,h,asphalt)
        F:Box(248,y+8,108,h-16,yellow)
        text(23,y+7,217,25,P.L("From %s"):format(r.from),15,"ffe393")
        text(23,y+31,217,50,r.t,23,"ffffff")
        text(23,y+82,217,29,r.s,14,"f5ede0")
        text(252,y+21,100,22,P.L("FARE"),14,"47321b","CENTER")
        text(252,y+44,100,49,r.edge,22,asphalt,"CENTER")
    elseif k=="edit" then
        text(16,y,344,21,r.t,14,tint)
        local generation=F.generation
        local function submit(v)
            if generation~=F.generation or not S.Visible() then return end
            editing=nil
            drafts[r.t]=nil
            S.Guard(r.fn,v)
            if generation==F.generation then F:Refresh() end
        end
        local e=F:Input(12,y+23,275,39,drafts[r.t] or r.s,r.max,submit,"")
        if scrollPane then
            e.messageY,e.messageH=y+23,39
            local pane,gained=scrollPane,e:GetScript("OnEditFocusGained")
            e:SetScript("OnEditFocusGained",function(self)
                if gained then gained(self) end
                if y<pane.position or y+h>pane.position+pane.height then pane:move(y,true) end
            end)
        end
        if drafts[r.t] then editing=e end
        e:SetScript("OnTabPressed",function() F:FocusAppField() end)
        local changed=e:GetScript("OnTextChanged")
        e:SetScript("OnTextChanged",function(self,user)
            if user then editing=self drafts[r.t]=self:GetText() end
            changed(self,user)
        end)
        e:SetScript("OnEscapePressed",function(self)
            editing=nil
            drafts[r.t]=nil
            self:ClearFocus()
            F:Refresh()
        end)
        if F.app=="soulber" then
            e.fill:SetVertexColor(P.rgb(card))
            e:SetTextColor(P.rgb(ink))
        end
        button(293,y+23,71,39,page=="riderTools" and P.L("Search") or "Apply",function()
            local v=e:GetText()
            e:ClearFocus()
            submit(v)
        end,primary,onPrimary,15,e)
    elseif k=="action" then
        action(12,y,352,h,r.t,r.fn,r.style)
    elseif k=="pair" then
        action(12,y,173,h,r.t,r.fn,r.style)
        action(191,y,173,h,r.other,r.second,r.style=="stop" and "danger" or nil)
    elseif k=="toggle" then
        F:Box(12,y,352,h,card)
        text(23,y,275,h,r.t,15)
        text(302,y,54,h,F.app=="soulber" and P.L(r.edge) or r.edge,15,r.edge=="On" and good or dim,"CENTER")
        button(12,y,352,h,"",r.fn,false)
    elseif k=="secure" then
        -- The independently anchored secure button must never follow a moving pane.
        local enabled=not scrollPane and arm(r,y,h)
        F:Box(12,y,352,h,enabled and primary or secondary)
        text(20,y,336,h,enabled and r.t or "Cast from your spellbook",16,enabled and onPrimary or ink,"CENTER")
    elseif k=="merchant" then
        F:Box(12,y,352,h,card)
        image("meal",19,y+7,42)
        text(67,y+4,178,24,r.t,17)
        text(246,y+4,108,24,r.edge,16,accent,"RIGHT")
        text(67,y+27,r.free and 179 or 287,22,r.s,15,tint)
        if r.free then text(246,y+27,108,22,"No travel fee",14,good,"RIGHT") end
        text(24,y+51,328,32,r.details,14,dim)
        button(12,y,352,h,"",r.fn,false)
    elseif k=="deliverySteps" then
        for i,label in ipairs({"Sent","Accepted","En route","Nearby"}) do
            local x=12+(i-1)*89
            F:Box(x,y+6,85,6,i<=r.t and accent or secondary)
            text(x,y+16,85,23,label,14,i<=r.t and ink or dim,"CENTER")
        end
    elseif k=="product" then
        F:Box(12,y,352,h,card)
        image(r.icon,16,y+13,49)
        text(68,y+4,174,28,r.t,16)
        text(68,y+29,174,27,r.s,14,dim)
        if r.fn then
            text(68,y+55,174,20,"Choose rank  >",14,accent)
            button(12,y,229,h,"",r.fn,false)
        end
        button(244,y+18,36,44,"-",r.minus,secondary,ink,23)
        text(281,y+18,35,44,r.edge,18,ink,"CENTER")
        button(318,y+18,38,44,"+",r.plus,primary,"ffffff",22)
    elseif k=="stop" then
        F:Box(12,y,352,h,card)
        local place=S.Atlas[r.t]
        local mark=place and place.kind=="dungeon" and "portal" or "pin"
        F:Image(22,y+17,34,34,S.Icon(mark)):SetVertexColor(P.rgb(accent))
        text(64,y+3,183,35,r.t,19)
        text(64,y+38,r.tag and 184 or 284,25,r.s,15,dim)
        text(250,y+4,102,r.tag and 31 or 58,r.edge,20,accent,"RIGHT")
        if r.tag then text(252,y+36,100,26,r.tag,14,tint,"RIGHT") end
        button(12,y,352,h,"",r.fn,false)
    else
        F:Box(12,y,352,h,card)
        local x=r.icon and 61 or 24
        if r.icon then image(r.icon,21,y+10,33) end
        local edge=r.edge and tostring(r.edge) or ""
        local w=edge~="" and math.max(54,math.min(127,10+#edge*8)) or 0
        text(x,y+3,350-x-w,23,r.t,16)
        text(x,y+25,350-x,25,r.s,14,dim)
        if w>0 then text(354-w,y+3,w,23,edge,15,accent,"RIGHT") end
        if scrollPane and not r.fn then
            -- A read-only stock or history entry can be brought to the top
            -- by keyboard or mouse, even when there are no other controls.
            local pane=scrollPane
            local b=F:Button(12,y,352,h,"",function() pane:move(y,true) end,false)
            pane:touch(b,y,h)
        else
            button(12,y,352,h,"",r.fn,false)
        end
    end
end
-- The inbox owns the phone's clipped canvas, drag tracking, keyboard reveal
-- and whole-control fallback. Only the content moves. The tab bar, modal
-- dialogs and the short, securely anchored Conjure screen stay on the body.
local function drawList(offset)
    local y=6+(offset or 0)
    for _,r in ipairs(rows) do
        showRow(r,y)
        y=y+r.h
    end
end
local function scrollList(offset)
    local height,content=574-offset,6
    for _,r in ipairs(rows) do content=content+r.h end
    if content<=height then
        scrollOffset=0
        drawList(offset)
        return
    end
    local pane=F:BeginMessages(offset,height)
    local surface,goal,slide,first,last
    local function stop()
        goal=nil
        if surface and surface:GetScript("OnUpdate")==slide then surface:SetScript("OnUpdate",nil) end
    end
    local move,touch=pane.move,pane.touch
    function pane:move(value,gesture)
        if F.generation~=self.generation or not S.Visible() then return end
        if gesture then stop() end
        -- Keep an unsaved fee and its Apply button within reach.
        if editing and editing.messageY then
            local top=editing.messageY
            value=math.max(top+editing.messageH-height,math.min(top-23,value))
        end
        return move(self,value,gesture)
    end
    slide=function(_,elapsed)
        if not goal or F.current or F.dragging or F.messageScroll~=pane or not S.Visible() then stop() return end
        local delta=goal-pane.position
        local step=math.min(1,elapsed*16)
        if math.abs(delta)<=2 or step==1 then pane:move(goal) stop()
        elseif not pane:move(pane.position+(delta<0 and -1 or 1)*math.max(1,math.abs(delta)*step)) then stop() end
    end
    local function wheel(_,delta)
        if delta==0 or F.messageScroll~=pane or not S.Visible() or S.Read(IsMouseButtonDown,"LeftButton") then return end
        F:Blur()
        goal=math.max(0,math.min(pane.max,(goal or pane.position)-delta*72))
        if P.db.reduce then pane:move(goal,true) return end
        surface:SetScript("OnUpdate",slide)
        slide(surface,1/60)
    end
    function pane:touch(b,top,h)
        touch(self,b,top,h)
        if b.fn then first,last=first or b,b end
        local down,drag,tap=b.phoneDown,b.phoneMove,b.fn
        local origin,moved
        b.phoneDown=function()
            stop()
            origin,moved=self.position,false
            down()
        end
        -- A pan is still a pan after a reversal or at the edge of a list.
        -- A keyboard activation calls phoneDown too and starts a fresh tap.
        b.phoneMove=function(button,dx,dy)
            if dx*dx+dy*dy>=64 then moved=true end
            if moved and math.abs(dy)<=8 then self:move(origin,true) else drag(button,dx,dy) end
        end
        if tap then b.fn=function(...) if not moved then return tap(...) end end end
        b.panDistance=8
        b:SetScript("OnMouseWheel",wheel)
    end
    scrollPane=pane
    local ok,problem=pcall(drawList)
    scrollPane,F.messageParent=nil,nil
    if not ok then error(problem) end
    pane:finish(content,scrollOffset,function(_,position) scrollOffset=position end)
    -- Include the introductory text and last order detail in a keyboard pass.
    if first and first~=last and first.messageY+first.messageH<=height then
        first.messageReveal=function() pane:move(0,true) end
    end
    if last and last.messageY>=pane.max then
        last.messageReveal=function() pane:move(pane.max,true) end
    end
    -- Below the clipped controls, catch wheel/drag on text and gaps. Reuse a
    -- pooled button so leaving this app also stops any unfinished easing.
    surface=F:Button(0,offset,376,height,"",nil,false)
    surface.shine:SetAlpha(0)
    pane:touch(surface,0,height)
    surface.messageReveal=nil
end
local travel={{"stops","Rides","pin"},{"drive","Drive","soulber"},{"more","More","more"}}
local groups={track="stops",places="stops",saved="stops",details="stops",place="stops",queue="drive",ledger="drive",
    crew="drive",stations="drive",ticket="drive",driverTools="drive",service="drive",riderTools="stops",driverInfo="stops",network="more",guide="more",
    history="more",passport="more",services="more",foodstock="pantry",conjure="pantry",menu="eats",foodsettings="eats",feedback="foodhistory"}
local function footer()
    local tabs=travel
    if F.app=="doughdash" then
        local n,status,to=S.FoodStatus()
        tabs={{"eats","Menus","cloche"},{to,n>0 and ("Cart ("..n..")") or status,"bag"},{"foodhistory","Orders","receipt"}}
        if S.Extra.Class()=="MAGE" then tabs[4]={"pantry","Kitchen","bread"} end
    end
    local first=F.app=="soulber" and 2 or 1
    local root=stack[first] and stack[first].key or page
    local main=groups[page] or groups[root] or root
    for _,tab in ipairs(tabs) do if tab[1]==page then main=page end end
    local w=math.floor(370/#tabs)
    F:Box(3,576,370,62,subtle)
    for i,tab in ipairs(tabs) do
        local x,id=3+(i-1)*w,tab[1]
        local on=main==id and (id~="eats" or i==1)
        if on then F:Box(x+1,578,w-2,58,secondary) end
        local icon=image(tab[3],x+math.floor((w-26)/2),582,26,on and accent or dim)
        if F.app=="soulber" and id~="drive" then icon:SetVertexColor(P.rgb(on and accent or dim)) end
        local title=F.app=="soulber" and P.L(tab[2]) or tab[2]
        local waiting=id=="drive" and S.Driver.Count()>0
        if waiting then title=P.L("Queue (%d)"):format(S.Driver.Count()) end
        text(x+2,608,w-4,24,title,14,on and accent or dim,"CENTER")
        button(x+1,578,w-2,58,"",function() visit(waiting and "queue" or id,true) end,false)
    end
end
local function render()
    F:Title(names[F.app],S.Back,true)
    editing=nil
    if not S.ready then
        text(26,187,324,130,S.conflict and "Disable the standalone Soulber add-on and reload to use both apps inside iPeel." or
            "These apps could not start. Check for an iPeel update.",18,F.fg,"CENTER")
        return
    end
    colours()
    if F.app=="doughdash" and page~="eats" then S.MealQueryID=nil end
    F:StartTaxiDiscovery()
    if dialog then
        local current=dialog
        F:Box(12,90,352,392,card)
        image(F.app,155,112,66)
        text(27,185,322,190,current.text,17,ink,"CENTER")
        button(36,380,146,50,F.app=="soulber" and P.L("Cancel") or "Cancel",S.Back,secondary,ink)
        button(194,380,146,50,F.app=="soulber" and P.L("Confirm") or "Confirm",function()
            if dialog~=current or S.Busy() then return end
            dialog=nil
            if page=="drive" then drafts={} end
            S.Guard(current.accept)
            if not dialog and S.Visible() then S.Refresh() end
        end,primary,onPrimary)
        return
    end
    if not page or owner(page)~=F.app then page,part,stack=roots[F.app],1,{} end
    local offset=0
    if F.app=="soulber" and F.TaxiProgress and (page=="ride" or page=="stops" or page=="network"
        or page=="relays" or page=="riderTools" or page=="place" or page=="saved") then
        F:TaxiProgress(12,3,352,page=="ride" and 41 or 29,ink)
        if page~="ride" then offset=32 end
    end
    rows={}
    S.Guard(S.Renderer(page),ui)
    if #rows==0 then ui:Text("No entries yet.") end
    if continuous() and F.BeginMessages then
        scrollList(offset)
        footer()
        return
    end
    local starts,used={1},0
    for i,r in ipairs(rows) do
        local need=r.h
        if r.kind=="title" and rows[i+1] then need=need+rows[i+1].h end
        if used+need>520-offset then starts[#starts+1]=i used=0 end
        used=used+r.h
    end
    total=#starts
    part=math.min(part,total)
    local y=6+offset
    for i=starts[part],(starts[part+1] or (#rows+1))-1 do
        showRow(rows[i],y)
        y=y+rows[i].h
    end
    if total>1 then
        if part>1 then button(12,530,114,38,"Previous",function() turn(-1) end,card,tint,15) end
        text(129,530,118,38,part.." / "..total,15,dim,"CENTER")
        if part<total then button(250,530,114,38,"Next",function() turn(1) end,card,tint,15) end
    end
    if page~="ride" then footer() end
end
F:Register("soulber",render)
F:Register("doughdash",render)
