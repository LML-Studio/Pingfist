local _, P = ...
local S=P.Mobility
local read,num,plain=S.Read,S.Num,S.Plain
local min,max,abs,floor=math.min,math.max,math.abs,math.floor
local world={pins={},dots={},used=0}
local taxi={pins={},dots={},used=0}
local dirty=true
local openAPI,focus,menu,scheduled
local hooked={}
local function on() return S.prefs and S.prefs.pins~=false end
local function worldEnabled()
    return on() and S.ready and P.db and P.db.hudEnabled and P.Phone.active and S.IsTownMap()
end
local function available(f)
    f=plain(f)
    if type(f)~="table" and type(f)~="userdata" then return end
    if f.IsForbidden and read(f.IsForbidden,f)~=false then return end
    return f
end
local function controller()
    local styles=Enum and Enum.InputDeviceInterfaceType
    return styles and styles.Gamepad~=nil and C_InputInterfaceStyle
        and read(C_InputInterfaceStyle.GetCurrentStyle)==styles.Gamepad
end
local function visible(f)
    return available(f) and read(f.IsVisible or f.IsShown,f)==true
end
local function activeMap()
    if visible(WorldMapFrame) then return WorldMapFrame end
end
local function canvas(map)
    local sc=map and available(map.ScrollContainer)
    if map and plain(map.ScrollContainer) and not sc then return end
    local host=map and read(map.GetCanvas,map)
    if not host and sc then host=plain(sc.Child) or read(sc.GetScrollChild,sc) end
    if not available(host) or host.IsProtected and read(host.IsProtected,host)~=false then return end
    return host,sc
end
-- Only the phone moves above a full-screen native map. Leave the game's
-- map open, and give the phone its normal strata back as soon as it closes.
local lifted
function S.FrontOnMap()
    local root=P.Phone.root
    if S.Busy() or not activeMap() or not visible(root) then return end
    local previous=read(root.GetFrameStrata,root)
    if previous=="FULLSCREEN_DIALOG" then return end
    lifted=previous or "HIGH"
    root:SetFrameStrata("FULLSCREEN_DIALOG")
    root:Raise()
end
local function lowerPhone()
    if not lifted or S.Busy() then return end
    local root=P.Phone.root
    if available(root) and read(root.GetFrameStrata,root)=="FULLSCREEN_DIALOG" then root:SetFrameStrata(lifted) end
    lifted=nil
end
local function activeTaxi()
    if visible(TaxiFrame) then return TaxiFrame end
    if visible(FlightMapFrame) then return FlightMapFrame end
end
local function number(f,fn)
    if f then return num(read(f[fn],f)) end
end
local function xy(v)
    if type(v)~="table" and type(v)~="userdata" then return end
    local a,b=read(v.GetXY,v)
    if not a and type(v)=="table" then a,b=v.x,v.y end
    return num(a),num(b)
end
local function unit(n) return type(n)=="number" and n>=0 and n<=1 end
local function api()
    local a=OpenMapAPI
    return type(a)=="table" and a.major==1 and a or nil
end
local function stitched()
    local a=api()
    return a and read(a.IsStitched)==true and a or nil
end
local function worldPoint(id,x,y)
    if not (C_Map and id and unit(x) and unit(y)) then return end
    local vec=read(CreateVector2D,x,y)
    if not vec then return end
    local region,p=read(C_Map.GetWorldPosFromMapPos,id,vec)
    return num(region),p
end
local function makeProjector(id,width,height,layer)
    local region=worldPoint(id,.5,.5)
    local boxes={}
    return function(from,x,y)
        if not num(from) or not unit(x) or not unit(y) then return end
        local u,v
        if layer then
            local wx,wy=read(layer.WorldFromMap,from,x,y)
            if num(wx) and num(wy) then u,v=read(layer.MapFromWorld,id,wx,wy) end
        elseif from==id then u,v=x,y
        elseif C_Map then
            local r,pt=worldPoint(from,x,y)
            if r and (not region or r==region) and pt then
                local a,b=read(C_Map.GetMapPosFromWorldPos,r,pt,id)
                if num(a)==id then u,v=xy(b)
                elseif not num(a) then u,v=xy(a) end
            end
            -- Some city/continent pairs have no world-vector conversion.
            -- Only accept a complete child rectangle inside the shown map.
            if not u and C_Map.GetMapRectOnMap then
                if boxes[from]==nil then
                    local l,r,t,b=read(C_Map.GetMapRectOnMap,from,id)
                    boxes[from]=unit(l) and unit(r) and unit(t) and unit(b) and l<r and t<b
                        and (r-l<1 or b-t<1) and {l,r-l,t,b-t} or false
                end
                local q=boxes[from]
                if q then u,v=q[1]+q[2]*x,q[3]+q[4]*y end
            end
        end
        u,v=num(u),num(v)
        if u and v and (layer or (unit(u) and unit(v))) then return u*width,v*height end
    end
end
local function cheapest(a,b)
    if (a.state=="open")~=(b.state=="open") then return a.state=="open" end
    if a.price~=b.price then return a.price<b.price end
    return a.name<b.name
end
local function groups(rows)
    local sets={}
    for _,r in pairs(rows or S.Offers()) do
        if r.dest and r.dest~="" and r.name and num(r.price) and r.state~="closed" then
            local g=sets[r.dest] or {place=r.dest,list={}}
            g.list[#g.list+1]=r
            sets[r.dest]=g
        end
    end
    local out={}
    for _,g in pairs(sets) do
        table.sort(g.list,cheapest)
        for _,d in ipairs(g.list) do
            local m,x,y=S.Spot(d)
            if num(m) and unit(x) and unit(y) then
                g.map,g.x,g.y=m,x,y
                g.approx=not (d.x and d.y)
                break
            end
        end
        out[#out+1]=g
    end
    table.sort(out,function(a,b) return a.place<b.place end)
    return out,sets
end
local function tipOff(b)
    if available(GameTooltip) and read(GameTooltip.IsOwned,GameTooltip,b) then GameTooltip:Hide() end
end
local function tip(b)
    local t=GameTooltip
    if not available(t) or not b.group or S.Busy() then return end
    if not b.taxi and not worldEnabled() then return end
    t:SetOwner(b,"ANCHOR_RIGHT")
    local shown=0
    t:SetText("Taxi",1,.8,.22)
    for _,g in ipairs(b.group) do
        t:AddLine(g.place..(g.approx and "  /  "..S.WorldL("Approximate area") or ""),.88,.81,1)
        for _,d in ipairs(g.list) do
            if shown>=6 then break end
            local label=S.Nick(d.name).."  /  "..S.WorldL(d.state=="open" and "Available" or "Busy")
            if num(d.queue) and d.queue>0 then label=label.."  /  "..S.WorldL("%d waiting"):format(d.queue) end
            if t.AddDoubleLine then t:AddDoubleLine(label,S.Gold(d.price),1,1,1,1,.8,.45)
            else t:AddLine(label.."  /  "..S.Gold(d.price),1,1,1) end
            shown=shown+1
        end
        if shown>=6 then break end
    end
    if b.total>shown then t:AddLine(S.WorldL("And %d more"):format(b.total-shown),.8,.8,.9) end
    if b.taxi then t:AddLine(b.taxi,.8,.8,.9) end
    local hint
    if b.taxi then hint=#b.group==1 and "Click to compare. Right-click for routes." or "Click to choose a destination."
    else hint=S.WorldL(b.total==1 and "Review quote" or "Choose an offer") end
    t:AddLine(hint,.55,1,.85)
    if not b.taxi then t:AddLine(S.WorldL("Right-click for routes"),.72,.85,1) end
    t:Show()
end
local function clicked(b,button)
    local token=b.token
    b.token=nil
    if not on() or not b.group or not token or token~=b.signature or not visible(b) or S.Busy() or controller() then return end
    if not b.taxi then
        local map=activeMap()
        if not worldEnabled() or not map or canvas(map)~=world.canvas or number(map,"GetMapID")~=world.map
            or number(world.canvas,"GetWidth")~=world.width or number(world.canvas,"GetHeight")~=world.height then return end
        if button~="RightButton" then
            local snapshots={}
            for _,g in ipairs(b.group) do snapshots[#snapshots+1]=g.list[1] end
            if S.OpenMapOffers(snapshots) then tipOff(b) end
            return
        end
    end
    local _,latest=groups()
    local places,seen={},{}
    for _,g in ipairs(b.group) do
        if latest[g.place] and not seen[g.place] then places[#places+1]=g.place seen[g.place]=true end
    end
    if #places==0 then S.Note("These offers are no longer available.") return end
    if #places==1 and button~="RightButton" then S.SelectPlace(places[1]) return end
    menu=places
    S.Open("mapMenu")
    if not b.taxi and S.Current()=="mapMenu" then S.FrontOnMap() end
end
local function button(parent,flight)
    local b=CreateFrame("Button",nil,parent)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    local bg=b:CreateTexture(nil,"BACKGROUND")
    bg:SetTexture(S.Icon(flight and "button" or "dot"))
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetTexture(flight and S.Icon("portal") or P.media.."WorldMap\\Cab.tga")
    local label=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    label:SetTextColor(.99,.92,.7)
    label:SetShadowColor(0,0,0,1)
    label:SetShadowOffset(1,-1)
    if flight then
        bg:SetAllPoints(b)
        b:SetSize(76,20)
        icon:SetPoint("LEFT",b,"LEFT",3,0)
        icon:SetSize(14,14)
        label:SetPoint("CENTER",b,"CENTER",8,0)
    else
        b:SetSize(36,36)
        icon:SetSize(36,36)
        icon:SetPoint("CENTER")
        bg:SetDrawLayer("ARTWORK",1)
        bg:SetSize(22,22)
        bg:SetPoint("CENTER",b,"TOPRIGHT",-4,-5)
        label:SetPoint("CENTER",bg,"CENTER",0,0)
    end
    b.icon,b.label,b.bg=icon,label,bg
    b:SetScript("OnEnter",function(self) S.Guard(tip,self) end)
    b:SetScript("OnLeave",function(self) self.token=nil tipOff(self) end)
    if controller() then
        b:EnableMouse(false)
    else
        b:SetScript("OnMouseDown",function(self) self.token=not S.Busy() and self.signature or nil end)
        b:SetScript("OnClick",function(self,key) S.Guard(clicked,self,key) end)
    end
    b:SetScript("OnHide",function(self) self.token=nil tipOff(self) end)
    return b
end
local function clear(l,from)
    for n=from or 1,l.used do
        local b=l.pins[n]
        b:Hide()
        b.group,b.signature,b.token=nil,nil,nil
    end
    l.used=(from or 1)-1
    if not from then
        for _,v in ipairs(l.dots) do v:Hide() end
        if l.holder then l.holder:Hide() end
    end
end
local function layer(l,parent,level)
    if l.parent~=parent then
        clear(l)
        l.parent=parent
        if not l.holder then
            l.holder=CreateFrame("Frame",nil,parent)
            l.holder:EnableMouse(false)
        else
            l.holder:SetParent(parent)
            l.holder:ClearAllPoints()
        end
        l.holder:SetAllPoints(parent)
    end
    l.level=min(9000,max(1,floor(level)))
    l.holder:SetFrameLevel(l.level)
    l.holder:Show()
    local scale=number(parent,"GetEffectiveScale") or 1
    l.ratio=(number(UIParent,"GetEffectiveScale") or 1)/max(.001,scale)
end
local function paint(l,n,bundle,x,y,flight)
    local b=l.pins[n] or button(l.holder,flight)
    l.pins[n]=b
    local count,first,parts=0,nil,{}
    for _,g in ipairs(bundle) do
        count=count+#g.list
        parts[#parts+1]=g.place
        if not flight then
            local d=g.list[1]
            parts[#parts+1]=table.concat({d.name,d.key,d.ownerKey or "",d.source,d.state,d.price,
                d.map or "",d.x or "",d.y or "",d.spotMap,d.spotX,d.spotY},"\t")
        end
        if not first or cheapest(g.list[1],first) then first=g.list[1] end
    end
    local sig=table.concat(parts,"\n")
    if b.signature~=sig then b.token=nil tipOff(b) end
    b.signature,b.group,b.total,b.taxi=sig,bundle,count,flight
    b:ClearAllPoints()
    b:SetFrameLevel(l.level+1)
    b:SetScale(l.ratio)
    b:SetPoint("CENTER",l.holder,"TOPLEFT",x/l.ratio,-y/l.ratio)
    b.bg:SetVertexColor(.12,.095,.23,1)
    if flight then
        if first.state=="open" then b.icon:SetVertexColor(.46,.98,.78)
        else b.icon:SetVertexColor(.98,.71,.38) end
        local price=first.price
        b.label:SetText(price>=10000 and ("%.1fg"):format(price/10000) or S.Gold(price))
        b.label:SetWidth(56)
    else
        b.bg:SetShown(count>1)
        b.icon:SetAlpha(first.state=="open" and 1 or .78)
        b.label:SetText(count>1 and (count>99 and "99+" or count) or "")
    end
    b:Show()
    if available(GameTooltip) and read(GameTooltip.IsOwned,GameTooltip,b) then S.Guard(tip,b) end
end
local function rect(frame)
    if not visible(frame) then return end
    local x,y,w,h=number(frame,"GetLeft"),number(frame,"GetTop"),number(frame,"GetWidth"),number(frame,"GetHeight")
    local s=number(frame,"GetEffectiveScale")
    if not x or not y or not w or not h or not s or w<1 or h<1 or s<=0 then return end
    return {x=x*s,y=y*s,w=w*s,h=h*s,s=s}
end
local function bounds(canvas,area,w,h)
    local c,v=rect(canvas),rect(area)
    if not c or not v then return 0,0,w,h end
    local x,y=(v.x-c.x)/c.s,(c.y-v.y)/c.s
    return x,y,x+v.w/c.s,y+v.h/c.s
end
local function routeEnd(index)
    local trip=S.Net.ride or (S.OldTrip and S.OldTrip())
    if trip then
        local chosen=index[trip.dest]
        if chosen then
            for _,d in ipairs(chosen.list) do
                if S.Key(trip.name)==S.Key(d.name) then return S.Spot(d) end
            end
        end
        return S.Spot(trip)
    end
    if focus then return focus.map,focus.x,focus.y end
end
local function trace(index,project,left,top,right,bottom)
    local used=0
    local goal,x,y=routeEnd(index)
    if goal and x and y then
        local _,map,u,v=S.Location()
        local a,b=project(map,u,v)
        local c,d=project(goal,x,y)
        local same=map==goal
        if not same and a and c then
            local w1=worldPoint(map,u,v)
            local w2=worldPoint(goal,x,y)
            same=w1 and w1==w2
        end
        if same and a and c then
            local len=math.sqrt((c-a)^2+(d-b)^2)
            local steps=min(120,floor(len/(12*world.ratio)))
            for i=1,steps-1 do
                local px,py=a+(c-a)*i/steps,b+(d-b)*i/steps
                if px>left and px<right and py>top and py<bottom then
                    used=used+1
                    local t=world.dots[used]
                    if not t then
                        t=world.holder:CreateTexture(nil,"ARTWORK")
                        t:SetTexture(S.Icon("dot"))
                        t:SetVertexColor(.82,.71,1,.86)
                        world.dots[used]=t
                    end
                    t:SetSize(5*world.ratio,5*world.ratio)
                    t:ClearAllPoints()
                    t:SetPoint("CENTER",world.holder,"TOPLEFT",px,-py)
                    t:Show()
                end
            end
        end
    end
    for i=used+1,#world.dots do world.dots[i]:Hide() end
end
local function showWorld(map,list,index)
    local host,sc=canvas(map)
    local id=number(map,"GetMapID")
    local w,h=number(host,"GetWidth"),number(host,"GetHeight")
    if not host or not id or not w or not h or w<1 or h<1 then clear(world) return end
    local a=stitched()
    local art=a and num(read(a.ArtTopLevel)) or 0
    layer(world,host,max((number(host,"GetFrameLevel") or 1)+45,art+3))
    local project=makeProjector(id,w,h,a)
    local left,top,right,bottom=bounds(host,sc,w,h)
    world.canvas,world.map,world.width,world.height=host,id,w,h
    world.private,world.sharing=S.prefs.private,S.WuberEnabled()
    world.left,world.top,world.right,world.bottom=left,top,right,bottom
    local bundles={}
    local radius=44*world.ratio
    -- Group by actual position, not by destination. Two separate corners
    -- of the same city may have different drivers and different fares.
    for _,d in ipairs(list) do
        local x,y
        if d.u then x,y=project(d.spotMap,d.spotX,d.spotY) end
        if x and x>=left and x<=right and y>=top and y<=bottom then
            y=max(top+18*world.ratio,y-14*world.ratio)
            local g={place=d.dest,approx=d.area,list={d}}
            local chosen
            for _,p in ipairs(bundles) do
                if abs(p.x-x)<radius and abs(p.y-y)<radius then chosen=p break end
            end
            if chosen then chosen[#chosen+1]=g
            elseif #bundles<100 then bundles[#bundles+1]={x=x,y=y,g} end
        end
    end
    for i,p in ipairs(bundles) do paint(world,i,p,p.x,p.y) end
    clear(world,#bundles+1)
    trace(index,project,left,top,right,bottom)
end

-- Attach price chips beside flight nodes. The actual node always keeps its mouse target.
local townKeys={darnassus="ruttheranvillage",feathermoonstronghold="feathermoon",
    nighthaven="moonglade",theramoreisle="theramore",thecrossroads="crossroads"}
local offsets={{0,-30},{0,30},{59,0},{-59,0},{46,-30},{-46,-30},{46,30},{-46,30}}
local function town(s)
    local key=S.Clean(s,96):lower():gsub(",.*",""):gsub("[^%w]","")
    return townKeys[key] or key
end
local function showTaxi(map,list)
    local area=map and (map==TaxiFrame and TaxiRouteMap or map.ScrollContainer)
    local r=rect(area)
    if not r then area=map and map.InsetBg r=rect(area) end
    if not r then area=map r=rect(area) end
    local m=rect(map)
    local count=min(400,num(read(NumTaxiNodes)) or 0)
    if not m or not r or count<1 then clear(taxi) return end
    layer(taxi,map,(number(map,"GetFrameLevel") or 1)+45)
    local ratio=taxi.ratio
    local match,blocks,anchors={},{},{}
    for _,g in ipairs(list) do
        local key=town(g.place)
        if key~="" then
            local set=match[key] or {}
            match[key]=set
            set[#set+1]=g
        end
    end
    local function block(x,y,w,h)
        blocks[#blocks+1]={x=x,y=y,w=w,h=h}
    end
    for i=1,count do
        local native=rect(_G["TaxiButton"..i])
        local x,y
        if native then
            x,y=(native.x+native.w/2-m.x)/m.s,(m.y-native.y+native.h/2)/m.s
        else
            local u,v=read(TaxiNodePosition,i)
            if unit(u) and unit(v) and (u~=0 or v~=0) then
                x,y=(r.x+u*r.w-m.x)/m.s,(m.y-r.y+v*r.h)/m.s
            end
        end
        if x and y then
            block(x,y,max(14*ratio,native and native.w/m.s/2 or 0),max(14*ratio,native and native.h/m.s/2 or 0))
            local label=town(read(TaxiNodeName,i))
            if match[label] then
                anchors[#anchors+1]={x=x,y=y,rows=match[label],slot=i}
                match[label]=nil
            end
        end
    end
    local w,h=40*ratio,12*ratio
    local function free(x,y)
        if x-w<0 or y-h<0 or x+w>m.w/m.s or y+h>m.h/m.s then return false end
        for _,box in ipairs(blocks) do
            if abs(box.x-x)<box.w+w and abs(box.y-y)<box.h+h then return false end
        end
        return true
    end
    local n=0
    for _,p in ipairs(anchors) do
        for _,move in ipairs(offsets) do
            local x,y=p.x+move[1]*ratio,p.y+move[2]*ratio
            if free(x,y) then
                local fare=read(TaxiNodeGetType,p.slot)=="REACHABLE" and num(read(TaxiNodeCost,p.slot))
                local tip=fare and "Flight fare  /  "..S.Gold(fare) or "Check this stop with the flight master."
                n=n+1
                paint(taxi,n,p.rows,x,y,tip)
                block(x,y,w,h)
                break
            end
        end
        if n>=48 then break end
    end
    clear(taxi,n+1)
end
local idle=0
local function redraw()
    scheduled=false
    if S.Busy() then dirty=true return end
    idle=0
    dirty=false
    local a,b=activeMap(),activeTaxi()
    if not on() or not (a or b) then clear(world) clear(taxi) return end
    if a and worldEnabled() then
        local rows,expiry=S.MapOffers()
        world.expires=expiry
        local _,index=groups(rows)
        showWorld(a,rows,index)
    else clear(world) end
    if b then showTaxi(b,groups()) else clear(taxi) end
end
local function update()
    dirty=true
    if scheduled or S.Busy() or not (activeMap() or activeTaxi()) then return end
    scheduled=true
    if C_Timer and C_Timer.After then C_Timer.After(.15,function() S.Guard(redraw) end)
    else S.Guard(redraw) end
end
function S.SetPins(value)
    if not S.prefs then return false end
    S.prefs.pins=not not value
    if not value then focus=nil end
    S.Guard(redraw)
    S.Refresh()
    return true
end
function S.ShowMap(id,x,y)
    if S.Busy() then S.Note("Open the map after combat.") return false end
    if controller() or not C_Map or type(C_Map.OpenWorldMap)~="function" then
        S.Note("Open the world map manually.")
        return false
    end
    id=num(id)
    if id and (id<1 or id%1~=0) then return false end
    local ok,result
    if id then ok,result=pcall(C_Map.OpenWorldMap,id) else ok,result=pcall(C_Map.OpenWorldMap) end
    if not ok or plain(result)==false then S.Note("The map could not open.") return false end
    if id and unit(x) and unit(y) then
        focus={map=id,x=x,y=y}
        local target=focus
        local function center()
            if S.Busy() or not activeMap() or focus~=target then return end
            local om=stitched()
            if not om or not om.ShowWorld then return end
            local a,b=read(om.WorldFromMap,id,x,y)
            local _,__,zoom=read(om.GetView)
            if num(a) and num(b) then read(om.ShowWorld,a,b,max(4,num(zoom) or 1)) end
        end
        if api() and C_Timer and C_Timer.After then C_Timer.After(.08,function() S.Guard(center) end) else center() end
    end
    update()
    return activeMap()~=nil
end
S.Page("mapMenu",function(ui)
    local _,latest=groups()
    ui:Title("Summon stops")
    local found=false
    for _,name in ipairs(menu or {}) do
        local g=latest[name]
        if g then
            found=true
            ui:Row(name,#g.list.." listed  /  "..g.list[1].state,function() S.SelectPlace(name) end,S.Gold(g.list[1].price),S.Icon("pin"))
            local line=S.FlightInfo(name)
            if line then ui:Text(line) end
            if g.map then
                ui:Action("Trace a direct line to "..name,function()
                    if S.ShowMap(g.map,g.x,g.y) then S.Close() end
                end)
            end
        end
    end
    if not found then ui:Text("These offers have expired.") end
    if focus then ui:Action("Clear my route",function() focus=nil update() S.Refresh() end) end
    ui:Action("All destinations",function() S.Go("places") end)
    ui:Toggle("Show map pins",on(),S.SetPins)
end)
local function dungeon(info)
    if not on() or type(info)~="table" or type(info.instances)~="table" then return end
    local list=groups()
    local best,distance
    for _,item in ipairs(info.instances) do
        local label=type(item)=="table" and S.Clean(item.name,88):lower()
        if label and label~="" then
            for name,point in pairs(S.Atlas) do
                if point.kind=="dungeon" and label:find(name:lower(),1,true) then
                    for _,g in ipairs(list) do
                        if g.map==point.map and g.list[1].state=="open" then
                            local d=(g.x-point.x)^2+((g.y-point.y)*.67)^2
                            if not distance or d<distance then best,distance=g,d end
                        end
                    end
                end
            end
        end
    end
    if best then
        local r=best.list[1]
        return "Taxi",{S.Nick(r.name).."  /  "..best.place.."  /  "..S.Gold(r.price)}
    end
end
local function attach()
    local a=api()
    if a and openAPI~=a then
        openAPI=a
        read(a.RegisterMenuToggle,"Soulber",{
            id="summons",label="Taxi summons",icon=S.Icon("soulber"),get=on,set=S.SetPins,
            onRightClick=function() if not S.Busy() then S.Open("ride") end end,rightClickTip="Open Taxi"
        })
        read(a.RegisterDungeonSection,"Soulber",function(info) return S.Guard(dungeon,info) end)
        read(a.RegisterCallback,world,"OpenMap_ViewChanged",update)
        read(a.RegisterCallback,world,"OpenMap_StitchedChanged",update)
    end
    for _,key in ipairs({"WorldMapFrame","TaxiFrame","FlightMapFrame"}) do
        local f=available(_G[key])
        if f and not hooked[f] and f.HookScript then
            hooked[f]=true
            read(f.HookScript,f,"OnShow",update)
            read(f.HookScript,f,"OnSizeChanged",update)
            read(f.HookScript,f,"OnHide",function()
                if not S.Busy() then S.Guard(clear,f==WorldMapFrame and world or taxi) end
                if f==WorldMapFrame then lowerPhone() end
                dirty=true
            end)
            if f==WorldMapFrame and type(f.OnMapChanged)=="function" and type(hooksecurefunc)=="function" then
                read(hooksecurefunc,f,"OnMapChanged",update)
            end
        end
    end
    update()
end
S.On("READY",attach)
S.On("ADDON_LOADED",function(name)
    if name=="OpenMap" or name=="Blizzard_WorldMap" or name=="Blizzard_FlightMap" then attach() end
end)
S.On("PLAYER_REGEN_DISABLED",function()
    -- Invalidate gestures only. Do not touch map frames in combat.
    dirty=true
    for i=1,world.used do world.pins[i].token=nil end
    for i=1,taxi.used do taxi.pins[i].token=nil end
end)
S.On("PLAYER_REGEN_ENABLED",function()
    if not activeMap() then lowerPhone() end
    if dirty then redraw() end
end)
for _,event in ipairs({"DRIVERS","LEGACYDRIVERS","RIDE","TAXIMAP_OPENED","TAXIMAP_CLOSED"}) do S.On(event,update) end
S.On("SECOND",function()
    if scheduled or not on() or S.Busy() then return end
    local map=activeMap()
    if not map and not activeTaxi() then return end
    if map and not worldEnabled() then clear(world) map=nil end
    if not map and not activeTaxi() then return end
    idle=idle+1
    if dirty or idle>=5 or (map and (world.private~=S.prefs.private or world.sharing~=S.WuberEnabled()
        or S.Now()>=(world.expires or 0) or focus or S.Net.ride
        or (S.OldTrip and S.OldTrip()))) then redraw() return end
    if not map then return end
    local host,sc=canvas(map)
    local w,h=number(host,"GetWidth"),number(host,"GetHeight")
    if not host or host~=world.canvas or number(map,"GetMapID")~=world.map or w~=world.width or h~=world.height then
        redraw()
        return
    end
    local l,t,r,b=bounds(host,sc,w,h)
    if l~=world.left or t~=world.top or r~=world.right or b~=world.bottom then redraw() end
end)
