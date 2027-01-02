-- The phone owns only these cropped atlas views. Native maps, flight nodes
-- and battleground commands continue to use their own coordinate systems.
local _,P=...
local S,F=P.Mobility,P.Phone
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local L=S.WorldL
local art=P.media.."WorldMap\\"

function S.IsTownMap()
    if P.demo or P.mapCode or F.entered==false then return false end
    local spectator=C_Commentator and C_Commentator.IsSpectating
    if spectator and S.Read(spectator)~=false then return false end
    local inside,kind=S.Read(IsInInstance)
    return inside==false and (kind==nil or kind=="none")
        or inside==true and (kind=="party" or kind=="raid" or kind=="scenario")
end

-- Only update the counter itself. A countdown must never clear a focus,
-- typed fare, button press or pending confirmation.
local progress
local function updateProgress()
    local t=progress
    if not t or t.generation~=F.generation or not t.label:IsVisible() then return end
    local remaining,n,done,reason,wait=S.DiscoveryStatus()
    local line
    if not remaining or reason=="ready" then line=L("Search off")
    elseif reason=="busy" then line=L("Search stopped")
    elseif reason=="unavailable" then line=L("Search unavailable")
    elseif reason=="cooldown" then line=L("Retry in %ds"):format(wait)
    elseif not done then line=L("Searching %ds"):format(remaining)
    elseif reason=="partial" then line=L("Limited search")
    else line=L("Search complete") end
    if t.scope then
        line=line.."   /   "..L(t.scope):format(t.count,t.total)
    elseif remaining or t.total then line=line.."   /   "..L("Offers %d"):format(t.total or n) end
    if line~=t.line then
        t.line=line
        P.FitPhone(t.label,line,16,true)
    end
end
function F:TaxiProgress(x,y,w,h,ink,total,scope,count)
    local label=self:Text(x,y,w,h,"",16,ink,"CENTER",true)
    progress={generation=self.generation,label=label,total=total,scope=scope,count=count}
    updateProgress()
end
S.On("SECOND",updateProgress)

local size,top,extent=376,52,1024
local yellow,ink="ffcf36","171e30"
local view,lastDraw,dirty
local function clamp(x,a,b) return max(a,min(b,x)) end
local function visible()
    return F.active and F.app=="map" and F.mode=="awake" and F.root:IsVisible()
        and not F.cover:IsShown() and S.IsTownMap()
end
function F:ResetWorldMap()
    view={zoom=1,x=0,y=0}
    lastDraw=nil
end
local function player()
    if S.Read(IsInInstance)~=false then return end
    local _,id,x,y=S.Location(true)
    if id and x and y then return S.WorldPoint({map=id,x=x,y=y}) end
end
local function hidePlayer()
    if not lastDraw then return end
    for _,dot in ipairs(lastDraw.dots or {}) do
        dot.hidden=true
        dot.frame:Hide()
    end
    lastDraw.u,lastDraw.v=nil,nil
end
local function placeName(point)
    local word=L(point.name)
    if word~=point.name or S.Read(GetLocale)~=P.uiLocale then return word end
    if C_Map and point.areaID then
        local localName=S.Clean(S.Read(C_Map.GetAreaInfo,point.areaID),96)
        if localName~="" and localName~=UNKNOWN and localName~=UNKNOWNOBJECT then return localName end
    end
    return word
end
local function before(a,b)
    if a.dest~=b.dest then return a.dest<b.dest end
    if a.state~=b.state then return a.state=="open" end
    if a.price~=b.price then return a.price<b.price end
    return a.name<b.name
end
-- Shared read-only snapshots. Keep the sender's quote separate from the
-- display point, especially for city aliases without live coordinates.
local function offers()
    local list,expires={},math.huge
    if S.ready then
        for _,d in pairs(S.Net.ActiveOffers()) do
            expires=min(expires,S.Net.OfferExpiry(d))
            local u,v,area,id,x,y=S.WorldPoint(d)
            list[#list+1]={name=d.name,dest=d.dest,price=d.price,key=d.key,source=d.source,
                bridge=d.bridge,ownerKey=d.ownerKey,map=d.map,x=d.x,y=d.y,state=d.state,
                u=u,v=v,area=area,spotMap=id or d.map,spotX=x or d.x,spotY=y or d.y,queue=d.queue}
        end
    end
    table.sort(list,before)
    return list,expires
end
S.MapOffers=offers
local function matches(a,b)
    return a and b and a.name==b.name and a.key==b.key and a.price==b.price and a.dest==b.dest
        and a.source==b.source and a.bridge==b.bridge and a.ownerKey==b.ownerKey
        and a.map==b.map and a.x==b.x and a.y==b.y and a.state==b.state
end
local function changed(a,b)
    if #a~=#b then return true end
    for i,d in ipairs(a) do if not matches(d,b[i]) then return true end end
end
local function review(d)
    if not visible() then return end
    if S.Busy() then F:Toast(L("After combat"),nil,true) return end
    if not S.WorldQuote(d) then
        F:Refresh()
        F:Toast(L("Offer changed. Check again."),nil,true)
    elseif view.native then S.FrontOnMap() end
end
local function closeList()
    view.list,view.page=nil,nil
    F:Refresh()
end
local function selectOffers(items)
    if not visible() then return end
    if items and #items==1 then return review(items[1]) end
    view.list,view.page=items or true,1
    F:Refresh()
end
-- A Blizzard pin opens only the offers pressed by the player. A moved,
-- replaced or withdrawn offer cannot turn a release into a different ride.
function S.OpenMapOffers(items)
    if not F.active or not P.db.hudEnabled or S.Busy() or not S.IsTownMap()
        or not S.ready or not S.prefs or S.prefs.pins==false or #items==0 then return end
    local current=S.Net.ActiveOffers()
    for _,d in ipairs(items) do
        if not S.SameWorldOffer(current[d.key],d) then
            S.Note(L("Offer changed. Check again."))
            return
        end
    end
    F:ResetWorldMap()
    view.native=true
    if #items>1 then view.list,view.page=items,1 end
    if not F:OpenTaxiPins() then return end
    if #items==1 then review(items[1]) end
    return true
end
local function pointType(d)
    return L(not d.u and "No map point" or d.area and "Approximate area" or "Reported spot")
end
local function showList(all)
    F:Title(L("Choose an offer"),closeList,true)
    local rows=all
    if view.list~=true then
        local fresh={}
        for _,d in ipairs(all) do fresh[d.name]=d end
        rows={}
        for _,d in ipairs(view.list) do
            if matches(d,fresh[d.name]) then rows[#rows+1]=d end
        end
    end
    local total=max(1,math.ceil(#rows/5))
    local page=min(view.page,total)
    view.page=page
    local function turn(delta)
        view.page=clamp(page+delta,1,total)
        F:Refresh()
    end
    F:TaxiProgress(8,3,360,37,F.fg,#all,view.list~=true and "At this pin %d/%d" or nil,#rows)
    if #rows==0 then
        local group=view.list~=true
        F:Text(14,202,348,80,L(group and "No offers left at this pin" or "No active offers"),21,F.dim,"CENTER",true)
        if group then
            F:Button(70,288,236,48,L("All offers"),function() selectOffers() end,F.card,F.accent,17,true)
        end
    end
    for i=1,5 do
        local d=rows[(page-1)*5+i]
        if not d then break end
        local y=46+(i-1)*94
        F:Box(8,y,360,88,F.card)
        F:Text(20,y+5,204,29,d.dest,19,F.fg,nil,true)
        F:Text(225,y+5,130,29,S.Gold(d.price),18,F.accent,"RIGHT",true)
        F:Text(20,y+33,333,25,S.Nick(d.name).."   /   "..L(d.state=="open" and "Available" or "Busy"),15,F.fg,nil,true)
        F:Text(20,y+58,179,25,pointType(d),14,F.dim,nil,true)
        F:Text(200,y+58,156,25,L("Review quote").."  >",14,F.accent,"RIGHT",true)
        local b=F:Button(8,y,360,88,"",function() review(d) end,false)
        F:Swipe(b,function(_,dy) if abs(dy)>=28 then turn(dy>0 and 1 or -1) end end)
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",function(_,dy) if dy~=0 then turn(dy>0 and -1 or 1) end end)
    end
    if total>1 then
        if page>1 then F:Button(8,523,123,44,"Previous",function() turn(-1) end) end
        F:Text(133,523,110,44,page.." / "..total,16,F.dim,"CENTER",true)
        if page<total then F:Button(245,523,123,44,"Next",function() turn(1) end) end
    end
    F:Button(8,579,173,51,"Map",closeList)
    F:Button(187,579,181,51,"Taxi",function() F:Open("soulber") end,yellow,ink,19,true)
end

local function zoomAt(factor,x,y)
    if not visible() then return end
    local z=view.zoom
    local nextZoom=clamp(z*factor,1,6)
    if nextZoom==z then return end
    view.zoom=nextZoom
    view.x=view.x+(x or .5)*(1/z-1/nextZoom)
    view.y=view.y+(y or .5)*(1/z-1/nextZoom)
    F:Refresh()
end
local function wheel(_,dy)
    if dy==0 then return end
    local x,y=S.Read(GetCursorPosition)
    local k=S.Num(S.Read(F.body.GetEffectiveScale,F.body))
    local l,t=S.Num(S.Read(F.body.GetLeft,F.body)),S.Num(S.Read(F.body.GetTop,F.body))
    local u,v
    if S.Num(x) and S.Num(y) and l and t and k and k>0 then
        u,v=clamp((x/k-l)/size,0,1),clamp((t-y/k-top)/size,0,1)
    end
    zoomAt(dy>0 and 1.35 or 1/1.35,u,v)
end
local function focus(u,v,z)
    if not u then hidePlayer() F:Toast(L("Location unavailable"),nil,true) return end
    view.zoom=z
    view.x,view.y=u/extent-.5/z,v/extent-.5/z
    F:Refresh()
end

-- Never recycle a button during a drag. Move the existing crop and layers
-- together and re-evaluate text density and clusters once on release.
local function gestures(button,move)
    local startX,startY,moved
    local action=button.fn
    button.panDistance=6
    button.phoneDown=function()
        if GameTooltip and GameTooltip:IsOwned(button) then GameTooltip:Hide() end
        startX,startY,moved=view.x,view.y,false
    end
    local function update(_,dx,dy)
        if not startX or not moved and dx*dx+dy*dy<36 then return end
        moved=true
        move(startX-dx/(size*view.zoom),startY+dy/(size*view.zoom),button)
    end
    button.phoneMove=update
    F:Swipe(button,function(dx,dy)
        update(button,dx,dy)
        F:Refresh()
    end)
    if action then
        button.fn=function()
            if moved then F:Refresh() else action() end
        end
    end
    button:EnableMouseWheel(true)
    button:SetScript("OnMouseWheel",wheel)
end

local function chip(x,y,w,h,color,alpha,layer)
    local f=F:Image(x,y,w,h,F.path..(w>h*2 and "Row" or "App")..".tga","ARTWORK",layer)
    f:SetVertexColor(P.rgb(color))
    f:SetAlpha(alpha)
    return f
end
local function chart(all)
    local z=view.zoom
    local scale=size*z/extent
    -- Match the street atlas in the storyboard. Lake and Lagoon keep the
    -- light street sheet even when the phone case itself uses dark ink.
    local light=F.db.theme~="Dusk"
    local labelColor,land=light and "2c445c" or "f4faff",light and "ffffff" or "102237"
    local ocean=F:Image(0,top,size,size,art..(light and "Day" or "Night")..".tga","ARTWORK",-2)
    local layers,occupied={},{}
    local function crop(x,y)
        view.x,view.y=clamp(x,0,1-1/z),clamp(y,0,1-1/z)
        ocean:SetTexCoord(view.x,view.x+1/z,view.y,view.y+1/z)
    end
    crop(view.x,view.y)
    local originX,originY=view.x,view.y
    local function xy(u,v)
        return floor((u-extent*originX)*scale+.5),floor((v-extent*originY)*scale+.5)
    end
    local function layer(frame,x,y,w,h,count)
        layers[#layers+1]={frame=frame,x=x,y=y,w=w,h=h,count=count}
    end
    local function move(x,y,held)
        crop(x,y)
        local dx,dy=floor((originX-view.x)*size*z+.5),floor((originY-view.y)*size*z+.5)
        for _,f in ipairs(layers) do
            local u,v=f.x+dx,f.y+dy
            local inside=not f.hidden and u>=0 and v>=0 and u+f.w<=size and v+f.h<=size
            if f.frame==held and not inside then
                if not f.clipped then
                    f.frame.caption:SetText("")
                    f.clipped=true
                end
            else
                if f.clipped then
                    f.frame.caption:SetText(f.count)
                    f.clipped=nil
                end
                f.frame:SetShown(inside)
                if inside then P.at(f.frame,u,top+v) end
            end
        end
    end
    local function free(x,y,w,h)
        if x<1 or y<1 or x+w>size-1 or y+h>size-1 then return false end
        for _,r in ipairs(occupied) do
            if x<r[3] and x+w>r[1] and y<r[4] and y+h>r[2] then return false end
        end
        return true
    end
    local function reserve(x,y,w,h)
        occupied[#occupied+1]={x-2,y-2,x+w+2,y+h+2}
    end
    local port=F:Button(0,top,size,size,"",nil,false)
    port.shine:SetAlpha(0)
    gestures(port,move)
    -- Compare projected hit rectangles, including the live count badge.
    -- Deterministic anchor order keeps clusters stable across renewals.
    local groups={}
    for _,d in ipairs(all) do
        if d.u then
            local x,y=xy(d.u,d.v)
            if x>=0 and y>=0 and x<=size and y<=size then
                local left,up=clamp(x-25,1,size-59),clamp(y-51,1,size-55)
                local group
                for _,g in ipairs(groups) do
                    if abs(g.x-left)<60 and abs(g.y-up)<56 then group=g break end
                end
                if not group then
                    group={x=left,y=up}
                    groups[#groups+1]=group
                end
                group[#group+1]=d
            end
        end
    end
    local u,v=player()
    lastDraw.u,lastDraw.v=u,v
    local px,py
    if u then px,py=xy(u,v) end
    for _,group in ipairs(groups) do
        local x,y=group.x,group.y
        reserve(x,y,58,54)
        local icon=F:Image(x,top+y+2,52,52,art.."Cab.tga","ARTWORK",3)
        layer(icon,x,y+2,52,52)
        local n=#group
        local count=n>1 and (n>99 and "99+" or tostring(n)) or ""
        local width=n>99 and 34 or 26
        local badge=px and abs(x+58-width/2-px)<width/2+8 and abs(y+11-py)<19 and 0 or 58-width
        if n>1 then
            layer(chip(x+badge,top+y,width,22,yellow,1,4),x+badge,y,width,22)
        end
        local b=F:Button(x,top+y,58,54,count,function() selectOffers(group) end,false,ink,15,true)
        b:SetFrameLevel(port:GetFrameLevel()+1)
        P.at(b.caption,badge,0,width,22)
        layer(b,x,y,58,54,count)
        gestures(b,move)
        b:SetScript("OnEnter",function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(n>1 and L("Offers %d"):format(n) or group[1].dest,1,.85,.32)
            for i=1,min(4,n) do
                local d=group[i]
                if n>1 then GameTooltip:AddLine(d.dest,.82,.9,1) end
                GameTooltip:AddLine(S.Nick(d.name).."   /   "..S.Gold(d.price),1,1,1)
                GameTooltip:AddLine(pointType(d),.78,.87,.94)
            end
            GameTooltip:AddLine(n==1 and L("Review quote") or L("Choose an offer"),.48,1,.76)
            GameTooltip:Show()
        end)
        local function hideTip(self)
            if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end
        b:SetScript("OnLeave",hideTip)
        b:SetScript("OnHide",function(self)
            hideTip(self)
            self:SetScript("OnHide",nil)
        end)
    end
    -- Keep the player visible even when their current stop has a cab.
    if px and px>=8 and px<=size-8 and py>=8 and py<=size-8 then
        lastDraw.dots={}
        local radius=free(px-8,py-8,16,16) and 8 or 6
        reserve(px-radius,py-radius,radius*2,radius*2)
        for i,color in ipairs({"ffffff","1268da"}) do
            local r=i==1 and radius or radius-2
            local dot=F:Image(px-r,top+py-r,2*r,2*r,S.Icon("dot"),"ARTWORK",4+i)
            dot:SetVertexColor(P.rgb(color))
            layer(dot,px-r,py-r,2*r,2*r)
            lastDraw.dots[i]=layers[#layers]
        end
    end
    local labels=0
    for _,p in ipairs(S.WorldPlaces) do
        local x,y=xy(p.x,p.y)
        local rank=p.rank
        local show=rank==1 and z<1.25 or rank==2 or p.name=="Teldrassil"
            or rank==3 and z>=1.3 or rank==4 and z>=2
        if show and x>=0 and y>=0 and x<=size and y<=size then
            local text=placeName(p)
            local font=rank==1 and 17 or rank==2 and 15 or 14
            local h=font+6
            local label=F:Text(0,top,168,h,text,font,labelColor,"CENTER",true)
            local w=clamp(math.ceil(S.Num(S.Read(label.GetUnboundedStringWidth,label)) or 148)+10,28,172)
            local left,up
            local cx=clamp(x-w/2,1,size-w-1)
            local dotFree=free(x-4,y-4,8,8)
            local sides={{x+10,y-h/2},{x-10-w,y-h/2},{cx,y-h-11},{cx,y+11}}
            if p.name=="Darnassus" then table.insert(sides,1,{cx,y+12}) end
            if p.name=="Teldrassil" then table.insert(sides,1,{cx,y-h-11}) end
            if not dotFree then
                sides[#sides+1]={x+36,y-h/2}
                sides[#sides+1]={x-36-w,y-h/2}
                sides[#sides+1]={x+36,y-h-11}
                if rank==2 then sides[#sides+1]={cx,y-h-32} end
            end
            if rank==1 then sides={{cx,size-h-7}} end
            for _,point in ipairs(sides) do
                local a,b=floor(point[1]),floor(point[2])
                if free(a,b,w,h) and (rank<=2 or dotFree or p.name=="Teldrassil") then left,up=a,b break end
            end
            if left then
                labels=labels+1
                reserve(left,up,w,h)
                P.at(label,left,top+up,w,h)
                layer(label,left,up,w,h)
                local bg,fg=land,labelColor
                if rank==1 then
                    bg,fg=labelColor,land
                    label:SetTextColor(P.rgb(fg))
                end
                layer(chip(left,top+up,w,h,bg,rank==1 and .96 or .88,1),left,up,w,h)
                if rank>1 and dotFree then
                    reserve(x-4,y-4,8,8)
                    local dot=F:Image(x-4,top+y-4,8,8,S.Icon("dot"),"ARTWORK",2)
                    dot:SetVertexColor(P.rgb(light and "276eb1" or "9ed6ff"))
                    layer(dot,x-4,y-4,8,8)
                end
            else label:Hide() end
            if labels>=18 then break end
        end
    end
end

function F:DrawWorldMap()
    if not view then self:ResetWorldMap() end
    if view.native then S.FrontOnMap() end
    self:StartTaxiDiscovery()
    local all,expires=offers()
    lastDraw={generation=self.generation,rows=all,expires=expires}
    dirty=false
    if view.list then return showList(all) end
    self:Title("Map")
    local function tab(x,w,name,u,v,z)
        local active=view.zoom==z and (z==1 or abs(clamp(view.x,0,1-1/z)-clamp(u/extent-.5/z,0,1-1/z))<.001)
        self:Button(x,3,w,44,L(name),function() focus(u,v,z) end,
            active and self.accent or self.card,active and (self.db.theme=="Light" and "ffffff" or ink) or self.fg,16,true)
    end
    tab(4,91,"Azeroth",512,512,1)
    tab(99,103,"Kalimdor",248,286,1.9)
    tab(206,166,"Eastern Kingdoms",771,494,1.9)
    chart(all)
    self:Button(5,437,50,46,"-",function() zoomAt(1/1.5) end,nil,nil,23)
    self:Button(59,437,77,46,floor(view.zoom*100+.5).."%",function() focus(512,512,1) end,nil,self.accent,17,true)
    self:Button(140,437,50,46,"+",function() zoomAt(1.5) end,nil,nil,23)
    self:Button(196,437,175,46,L("My location"),function()
        local x,y=player()
        focus(x,y,4)
    end,nil,self.accent,16,true)
    self:Text(6,487,364,32,L("Drag to pan. Scroll to zoom."),15,self.dim,"CENTER",true)
    self:Box(6,524,364,108,self.card)
    self:Image(16,534,40,40,S.Icon("soulber"))
    if S.ready then
        local mapped=0
        for _,row in ipairs(all) do if row.u then mapped=mapped+1 end end
        self:TaxiProgress(58,534,303,40,self.fg,#all,mapped<#all and "Mapped %d/%d" or nil,mapped)
        self:Button(16,579,168,44,L("All offers"),function() selectOffers() end,yellow,ink,17,true)
        self:Button(190,579,170,44,"Taxi",function() self:Open("soulber") end,false,self.accent,18,true)
    else
        self:Text(63,544,287,68,L("Taxi unavailable"),17,self.dim,"CENTER",true)
    end
end
local function stale() dirty=true end
S.On("DRIVERS",stale)
S.On("LEGACYDRIVERS",stale)
S.On("SECOND",function()
    local drawn=lastDraw
    if not drawn or drawn.generation~=F.generation or not visible() then return end
    if F.dragging then return end
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        if b.arm==F.generation then
            -- Releasing outside the button can omit OnClick. Phone stops
            -- its drag script on mouse up even without a mouse state API.
            local held=S.Read(IsMouseButtonDown,"LeftButton")
            if held==true or held==nil and b.phoneMove and b:GetScript("OnUpdate") then return end
            if held==false or b.phoneMove then b.arm=nil end
        end
    end
    if not view.list then
        local x,y=player()
        if (not x)~=(not drawn.u) or x and max(abs(x-drawn.u),abs(y-drawn.v))*view.zoom>=5 then
            if not F.current then F:Refresh() return end
            -- Never restart keyboard navigation when location becomes
            -- unreadable or changes. Remove the old point immediately.
            if drawn.u then hidePlayer() end
        end
    end
    if not dirty and S.Now()<drawn.expires and not S.Legacy() then return end
    dirty=false
    local all,expires=offers()
    drawn.expires=expires
    if changed(drawn.rows,all) then F:Refresh() end
end)
