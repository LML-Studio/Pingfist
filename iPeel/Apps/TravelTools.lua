local _, P = ...
local S=P.Mobility
local read, num, ttl = S.Read, S.Num, S.Extra.TTL

-- Baganator owns the position and visibility of every item widget.
local tagged = {[6265]="portal"}
for _,id in ipairs({5350,2288,2136,3772,8077,8078,8079,5349,1113,1114,1487,8075,8076,22895}) do
    tagged[id]="meal"
end
local installed
local marks=setmetatable({},{__mode="k"})
local function markItem(icon,item)
    item=S.Plain(item)
    if not P.Phone.active or not S.travelOpened or S.prefs.bagHints==false or type(item)~="table" then return false end
    local key=tagged[num(item.itemID)]
    if not key then return false end
    if marks[icon] then icon:SetTexture(S.Icon(key)) end
    return true
end
local function makeMark(host)
    local mark=read(host.CreateTexture,host,nil,"OVERLAY")
    if not mark then return end
    mark:SetTexture(S.Icon("soulber"))
    mark:SetSize(13,13)
    marks[mark]=true
    return mark
end
local function bags()
    if installed then return end
    local b=S.Plain(Baganator)
    local api=type(b)=="table" and b.API
    if type(api)=="table" and type(api.RegisterCornerWidget)=="function" then
        local ok,result=pcall(api.RegisterCornerWidget,"Soulber","soulber_supplies",markItem,makeMark,
            {corner="top_right",priority=95},true)
        installed=ok and result~=false
    end
end
S.On("ADDON_LOADED",function(name) if name=="Baganator" then bags() end end)

-- Both panels live under UIParent. Neither one handles the flight map's mouse events.
local card,clock,session,boot,muted,movie
local function hide(f) if f and f:IsShown() then f:Hide() end end
local function caption(f,x,y,w,large)
    local t=f:CreateFontString(nil,"OVERLAY",large and "GameFontNormal" or "GameFontHighlightSmall")
    t:SetWidth(w)
    t:SetJustifyH("LEFT")
    t:SetWordWrap(false)
    t:SetPoint("TOPLEFT",x,y)
    return t
end
local function panel(h,dismiss)
    local f=CreateFrame("Button",nil,UIParent)
    f:Hide()
    f:SetSize(250,h)
    f:SetFrameStrata("HIGH")
    local back=f:CreateTexture(nil,"BACKGROUND")
    back:SetAllPoints()
    back:SetTexture(S.Icon("tile"))
    back:SetVertexColor(.075,.058,.15,.98)
    f.title=caption(f,16,-13,196,true)
    f.title:SetTextColor(.47,.98,.79)
    f.body=caption(f,16,-34,220)
    local exit=CreateFrame("Button",nil,f)
    exit:SetSize(22,22)
    exit:SetPoint("TOPRIGHT",-7,-7)
    exit:SetNormalTexture(S.Icon("close"))
    exit:SetScript("OnClick",function() f:Hide() dismiss() end)
    return f
end
local function showProgress()
    local label,elapsed,expected=read(S.Flying)
    if not label then muted=nil hide(clock) return end
    if muted or movie or S.Busy() or S.prefs.flightClock==false then hide(clock) return end
    if not clock then
        clock=panel(58,function() muted=true end)
        clock:SetPoint("TOP",UIParent,"TOP",0,-68)
        clock:SetScript("OnClick",function() if not S.Busy() then S.Open("flights") end end)
        clock.bar=clock:CreateTexture(nil,"ARTWORK")
        clock.bar:SetPoint("BOTTOMLEFT",15,5)
        clock.bar:SetColorTexture(.45,.95,.76)
    end
    clock.title:SetText("Flying to "..label)
    local remaining=expected and expected-elapsed
    local estimate=remaining and (remaining>0 and "  /  ETA "..ttl(remaining) or "  /  Due now") or ""
    clock.body:SetText("Time aloft  "..ttl(elapsed)..estimate)
    if expected and expected>0 then
        clock.bar:SetSize(math.max(1,220*math.min(1,elapsed/expected)),2)
        clock.bar:Show()
    else clock.bar:Hide() end
    clock:Show()
end
local function stopKey(name)
    local label=S.Clean(name):lower():gsub(",.*",""):gsub("[^%w]","")
    if label=="stormwindcity" then return "stormwind" end
    if label=="thecrossroads" then return "crossroads" end
    return label
end
local function readFares()
    local prices={}
    local n=math.min(600,num(read(NumTaxiNodes)) or 0)
    for slot=1,n do
        local key=stopKey(read(TaxiNodeName,slot))
        if key~="" then
            local state=read(TaxiNodeGetType,slot)
            if state=="REACHABLE" then prices[key]=num(read(TaxiNodeCost,slot))
            elseif state then prices[key]=false end
        end
    end
    return prices
end
local function pick()
    local book=S.db.rider or {}
    if not session.fares then session.fares=readFares() end
    local best
    for _,d in pairs(S.Offers()) do
        if d.state=="open" and d.dest and d.price and not d.onCall then
            local q=session.quotes[d.dest]
            if not q then
                local cost,secs,stop=read(S.AirQuote,d.dest)
                local live=session.fares[stopKey(stop)]
                q={cost=live~=false and (live or cost),secs=secs,stop=stop,estimate=live==nil}
                session.quotes[d.dest]=q
            end
            local delay=(d.avgSummon or 30)*(1+math.max(0,d.queue or 0))
            if q.secs and q.cost and q.secs-delay>=60 then
                local key=S.Key(d.name)
                local saved=book.fav and book.fav[key] and 2 or book.watch and book.watch[d.dest] and 1 or 0
                local gain=q.secs-delay
                if not best or saved>best.rank or (saved==best.rank and (gain>best.gain or
                    gain==best.gain and (d.price<best.d.price or d.price==best.d.price and key<best.key))) then
                    best={d=d,key=key,q=q,gain=gain,rank=saved,delay=delay}
                end
            end
        end
    end
    return best
end
local function compare()
    local choice=card and card.choice
    if not session or not choice or S.Busy() or session.closed then return end
    local d=S.Offers()[choice.key]
    if not d or d.state~="open" or d.dest~=choice.d.dest or d.price~=choice.d.price then
        S.Note("The offer changed. Check the latest prices.")
        session.refresh=true
        card:Hide()
        return
    end
    session.closed=true
    card:Hide()
    S.SelectPlace(d.dest)
end
local function explain(self)
    local p,t=self.choice,GameTooltip
    if not p or not t then return end
    t:SetOwner(self,"ANCHOR_BOTTOM")
    t:SetText("Soulber  /  "..p.d.dest,.47,.98,.79)
    t:AddDoubleLine("Flight stop",p.q.stop or p.d.dest,1,1,1,.8,.75,1)
    t:AddDoubleLine(p.q.estimate and "Estimated fare" or "Flight master fare",S.Gold(p.q.cost),1,1,1,1,.82,.5)
    t:AddDoubleLine("Summon price",S.Gold(p.d.price),1,1,1,1,.82,.5)
    t:AddLine(p.d.avgSummon and ("Crew average  "..ttl(p.d.avgSummon)) or "Typical summon  0:30",.83,.83,.91)
    if p.d.queue and p.d.queue>0 then t:AddLine("Waiting riders  "..p.d.queue,.83,.83,.91) end
    t:AddLine("Estimates exclude travel to and from the flight masters.",.83,.83,.91)
    t:AddLine("Click to compare before booking.",.47,.98,.79)
    t:Show()
end
local function leave(self)
    if GameTooltip and read(GameTooltip.IsOwned,GameTooltip,self) then GameTooltip:Hide() end
end
local function bounds(frame)
    if not frame or not read(frame.IsVisible,frame) then return end
    local scale=num(read(frame.GetEffectiveScale,frame))
    local ui=num(read(UIParent.GetEffectiveScale,UIParent))
    local left,right,top=num(read(frame.GetLeft,frame)),num(read(frame.GetRight,frame)),num(read(frame.GetTop,frame))
    if not left or not right or not top or not scale or not ui or ui<=0 then return end
    return left*scale/ui,right*scale/ui,top*scale/ui
end
local function showOffer(t)
    if not session or session.closed or S.prefs.flightCompare==false or S.Busy() or movie or t-boot<5
        or S.Net.ride or S.OldBusy() or S.Driver.Active() or S.Visible() or read(UnitOnTaxi,"player")
        or read(UnitIsDeadOrGhost,"player") then hide(card) return end
    local a,b,top=bounds(TaxiFrame)
    if not a then a,b,top=bounds(FlightMapFrame) end
    if not a then hide(card) return end
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local x=b+264<=w and b+8 or a>=264 and a-258
    if not x or h<155 then hide(card) return end
    if session.refresh or t-session.last>=5 then
        session.refresh,session.last=false,t
        session.choice=pick()
    end
    local p=session.choice
    if not p then hide(card) return end
    if not card then
        card=panel(141,function() if session then session.closed=true end end)
        card.from=caption(card,16,-54,220)
        card.price=caption(card,16,-72,220)
        card.flies=caption(card,16,-90,220)
        card.go=caption(card,16,-113,220,true)
        card.go:SetTextColor(.80,.73,1)
        card.go:SetText("Compare summons  >")
        card:SetScript("OnClick",function() S.Guard(compare) end)
        card:SetScript("OnEnter",function(b) S.Guard(explain,b) end)
        card:SetScript("OnLeave",leave)
        card:SetScript("OnHide",leave)
    end
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x,math.max(148,math.min(h-6,top)))
    local refreshTip=card.choice~=p and GameTooltip and read(GameTooltip.IsOwned,GameTooltip,card)
    card.choice=p
    if refreshTip then S.Guard(explain,card) end
    card.title:SetText("Save about "..ttl(p.gain))
    card.body:SetText(p.d.dest.."  /  "..S.Nick(p.d.name))
    card.from:SetText(p.rank==2 and "Favourite driver" or p.rank==1 and "Watched destination" or "Open for summons")
    card.price:SetText("Summon  "..S.Gold(p.d.price).."  /  ~"..ttl(p.delay))
    card.flies:SetText((p.q.estimate and "List  " or "Fly  ")..S.Gold(p.q.cost).."  /  ~"..ttl(p.q.secs).."  /  "..(p.q.stop or p.d.dest))
    card:Show()
end
local function reset()
    session=nil
    hide(card)
end
S.On("READY",function() boot=S.Now() bags() end)
S.On("TAXIMAP_OPENED",function() hide(card) session={quotes={},refresh=true,last=0} end)
S.On("TAXIMAP_CLOSED",reset)
S.On("PLAYER_ENTERING_WORLD",reset)
S.On("PLAYER_REGEN_DISABLED",function() hide(card) hide(clock) end)
S.On("CINEMATIC_START",function() movie=true hide(card) hide(clock) end)
S.On("CINEMATIC_STOP",function() movie=nil end)
S.On("DRIVERS",function() if session then session.refresh=true end end)
S.On("SECOND",function(t)
    if not P.Phone.active or not S.travelOpened then hide(card) hide(clock) return end
    if session then showOffer(t) end
    if clock or S.prefs.flightClock~=false then showProgress() end
end)
function S.TravelPreferences(ui)
    ui:Title("Travel tools")
    ui:Toggle("Compare flights with summons",S.prefs.flightCompare~=false,function(v)
        S.prefs.flightCompare=v
        if not v then hide(card) end
    end)
    if S.prefs.flightCompare~=false then
        ui:Text("Offers appear beside the flight map when they could save a minute or more. Favourites and watched destinations come first.")
    end
    ui:Toggle("Show an in-flight timer",S.prefs.flightClock~=false,function(v)
        S.prefs.flightClock=v
        if not v then hide(clock) end
    end)
    if installed then
        ui:Toggle("Mark supplies in Baganator",S.prefs.bagHints~=false,function(v)
            S.prefs.bagHints=v
            if not v then for icon in pairs(marks) do icon:Hide() end end
        end)
        ui:Text("Bag marks update when Baganator redraws items. Move them in its icon settings.")
    end
end
