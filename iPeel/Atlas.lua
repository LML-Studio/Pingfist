-- BEGIN storyboard sites (tools/atlas-art.cjs)
local sites={
    WSG={
        {276,50,17,"N Roof",13,12},
        {126,143,18,"N Tunnel",14,6},
        {342,100,20,"N Ramp",4,5},
        {51,96,15,"N GY",3,12},
        {317,189,21,"N Hut",3,6},
        {200,235,14,"Midfield",2,10},
        {83,281,21,"S Hut",6,9},
        {349,374,15,"S GY",9,15},
        {58,370,20,"S Ramp",7,8},
        {126,327,18,"S Tunnel",6,17},
        {276,420,17,"S Roof",15,16},
        {103,50,14,"N Flag",13,2},
        {191,50,16,"N 2F",1,12},
        {245,143,19,"N Tunnel top",2,3},
        {103,420,14,"S Flag",10,16},
        {191,420,16,"S 2F",15,11},
        {245,327,19,"S Tunnel top",9,10},
    },
    AB={
        {82,96,22,"Stables",2,4},
        {78,345,23,"Lumber Mill",1,5},
        {193,226,24,"Blacksmith",1,5},
        {320,117,26,"Mine",1,5},
        {308,349,25,"Farm",2,4},
    },
    DS={
        {85,114,27,"Shipwreck Cove",2,3},
        {307,114,30,"Abandoned Tower",1,4},
        {78,356,28,"Camp",1,4},
        {322,356,29,"Ruins",3,2},
        {200,235,14,"Midfield",1,4},
    },
    AV={
        {57,83,15,"Aid Station",20,3},
        {153,32,30,"N Bunker",20,3},
        {161,83,30,"S Bunker",1,2},
        {331,32,26,"Irondeep",5,6},
        {271,76,15,"SP GY",3,6},
        {241,126,30,"Icewing",5,7},
        {333,161,15,"SH GY",6,8},
        {226,181,30,"SH Bunker",7,18},
        {66,192,15,"Snowfall",18,10},
        {189,233,30,"Iceblood",9,11},
        {306,247,15,"IB GY",10,12},
        {223,285,30,"Tower Pt",11,14},
        {64,306,26,"Coldtooth",12,14},
        {305,329,15,"FW GY",12,15},
        {247,373,30,"E Tower",14,16},
        {133,363,30,"W Tower",15,21},
        {221,444,21,"Relief Hut",21,15},
        {129,147,31,"Balinda",7,9},
        {78,249,31,"Galvangar",9,10},
        {58,32,31,"Vanndar",1,2},
        {138,406,31,"Drek",16,17},
    },
}
-- END storyboard sites

-- x, y, glyph, short label and two illustrated connections. The chart is
-- schematic. It never supplies coordinates or character positions.
local _,P=...
local F=P.Phone
F.fieldSites=sites
local art=P.media.."Atlas\\"
local first={AB=3,WSG=6,DS=5,AV=9}
local searchHints={
    WSG="Try 'Roof'. We have two.",
    AB="Try 'Mill'. Mind the cliff.",
    DS="Try 'Cove'. Bring dry socks.",
    AV="Try 'GY'. Plenty of parking.",
}
local W,H,X,Y=398,513,-11,56
local function clamp(value,lo,hi)
    return math.max(lo,math.min(hi,value))
end
local function view(r,page)
    P:CancelConfirm()
    r.view=page
    r.first,r.query=1,""
    F:Refresh()
end
local function walk(r,index)
    r.scene=index
    view(r,"walk")
end
local function center(r)
    local spot=sites[r.map][r.scene]
    r.x=spot[1]*r.scale/400-.5
    r.y=spot[2]*r.scale/470-.5
    view(r)
end
local function report(r,index)
    if r.phase~=3 then
        F:Toast("Gates closed. Use Call for the opening.")
    else
        F:PickSite(r,index)
    end
end
local function explore(r)
    local i=r.scene
    F:Title("Explore",function() center(r) end)
    F:Button(9,10,358,50,F:SiteLabel(r.map,i).."    v",function() view(r,"choose") end)
    F:Image(0,71,376,284,art..r.map..i..".tga")
    local name=F:SiteBadge(r,i)
    F:Text(9,360,358,38,"Illustrated view  /  "..name,16,F.dim,"CENTER")
    F:Text(13,406,350,30,"Explore nearby",18)
    for j=1,2 do
        local destination=sites[r.map][i][4+j]
        local x=10+(j-1)*181
        F:Box(x,443,175,78,F.card)
        F:MapGlyph(x+10,470,23,sites[r.map][destination][3],F.accent)
        F:Text(x+40,448,129,68,F:SiteLabel(r.map,destination),15)
        F:Button(x,443,175,78,"",function() walk(r,destination) end,false)
    end
    F:Button(10,554,102,59,"Map",function() center(r) end)
    F:RouteButton(r,120,554,246,59,r.map=="WSG" and "Report EFC here" or "Call here",
        function() report(r,i) end,"115fc3","ffffff",18,r.map=="WSG" and r.phase==3 and "efc")
end
local function places(r)
    local choose=r.view=="choose"
    local function back() view(r,choose and "walk" or nil) end
    F:Title(choose and "Explore places" or "Places",back)
    local function search(value)
        r.query,r.first=value,1
        F:Refresh()
    end
    local input=F:Input(10,9,284,47,r.query,42,search,"Find a place")
    F:Button(301,9,65,47,"Find",function() search(input:GetText()) end)
    local matches={}
    for i,s in ipairs(sites[r.map]) do
        -- Keep the English shortcuts searchable even on a localized chart.
        local badge=F:SiteBadge(r,i)
        local terms=table.concat({F:SiteLabel(r.map,i),F:SiteLabel(r.map,i,true),
            s[4],P.L(s[4]),badge,P.L(badge)}," "):lower()
        local match=true
        for part in r.query:lower():gmatch("%S+") do
            if not terms:find(part,1,true) then match=false break end
        end
        if match then matches[#matches+1]=i end
    end
    local function page(n)
        if n>=1 and n<=#matches then
            r.first=n
            F:Refresh()
        end
    end
    local function scroll(_,dy)
        if math.abs(dy)>16 then page(r.first+(dy>0 and 8 or -8)) end
    end
    local function wheel(_,delta)
        if delta~=0 then page(r.first+(delta<0 and 8 or -8)) end
    end
    if #matches==0 then
        F:Text(12,168,352,64,"No matching places.\n"..searchHints[r.map],18,F.dim,"CENTER")
    end
    for n=r.first,math.min(#matches,r.first+7) do
        local i=matches[n]
        local y=68+(n-r.first)*61
        local name,color=F:SiteBadge(r,i)
        F:Box(10,y,356,55,F.card)
        F:Box(18,y+10,35,35,color)
        F:MapGlyph(25,y+16,22,sites[r.map][i][3])
        F:Text(64,y+3,205,49,F:SiteLabel(r.map,i),16)
        F:Text(272,y+5,83,45,name,13,F.dim,"RIGHT")
        local b=F:RouteButton(r,10,y,356,55,"",function()
            if choose then walk(r,i) else report(r,i) end
        end,false,nil,nil,not choose and r.map=="WSG" and r.phase==3 and "efc")
        F:Swipe(b,scroll)
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",wheel)
    end
    F:Button(10,567,96,51,choose and "Explore" or "Map",back)
    F:Button(122,567,54,51,"<",function() page(r.first-8) end)
    local range=r.first.."-"..math.min(#matches,r.first+7)
    F:Text(182,567,116,51,#matches>0 and P.L("%s of %s"):format(range,#matches) or "0",15,F.dim,"CENTER",true)
    F:Button(312,567,54,51,">",function() page(r.first+8) end)
end
local function pins(r)
    F:Title(P.mapNames[r.map])
    local instruction=r.map=="WSG" and "Tap a pin to report the enemy carrier." or "Tap a pin to choose a call."
    if r.phase~=3 then instruction="Gates closed. Explore before the stampede." end
    local image=F:Image(X,Y,W,H,art..r.map..(r.simple and "Simple" or "")..".tga")
    local wide=r.map=="AB" or r.map=="DS"
    local chart=sites[r.map]
    local buttons={}
    -- The same texture and pin frames are moved in place while dragging.
    -- Hide cropped pins completely so no hit region extends into controls.
    local function position(x,y)
        local z=r.scale
        r.x,r.y=clamp(x,0,z-1),clamp(y,0,z-1)
        image:SetTexCoord(r.x/z,(r.x+1)/z,r.y/z,(r.y+1)/z)
        for i,b in ipairs(buttons) do
            local s=chart[i]
            local px=(z*s[1]/400-r.x)*W
            local py=(z*s[2]/470-r.y)*H
            local w,h=b:GetWidth(),b:GetHeight()
            local left,top=px-w*.5,py-h*.5
            if z==1 then
                left,top=clamp(left,1,W-w-1),clamp(top,1,H-h-1)
            end
            local inside=left>=0 and left+w<=W and top>=0 and top+h<=H
            b:SetShown(inside)
            if inside then P.at(b,X+left,Y+top) end
        end
    end
    local function zoom(factor,cx,cy)
        local z=clamp(r.scale*factor,1,3)
        if z==r.scale then return end
        cx,cy=cx or .5,cy or .5
        r.x=(r.x+cx)*z/r.scale-cx
        r.y=(r.y+cy)*z/r.scale-cy
        r.scale=z
        F:Refresh()
    end
    local function wheel(_,delta)
        if delta==0 then return end
        local cx,cy
        if F.body.GetLeft and F.body.GetTop and GetCursorPosition then
            local x,y=GetCursorPosition()
            local k=F.body:GetEffectiveScale()
            local l,t=F.body:GetLeft(),F.body:GetTop()
            if l and t and k>0 then
                cx=clamp((x/k-l-X)/W,0,1)
                cy=clamp((t-y/k-Y)/H,0,1)
            end
        end
        zoom(delta>0 and 1.25 or .8,cx,cy)
    end
    local function pan(b)
        b.panDistance=6
        local down,fn=b.phoneDown,b.fn
        local x,y,dragged
        b.phoneDown=function(self,key)
            x,y,dragged=r.x,r.y,false
            if down then down(self,key) end
        end
        local function move(_,dx,dy)
            if not x or not dragged and dx*dx+dy*dy<b.panDistance*b.panDistance then return end
            dragged=true
            position(x-dx/W,y+dy/H)
        end
        b.phoneMove=move
        F:Swipe(b,function(dx,dy) move(b,dx,dy) end)
        if fn then
            b.fn=function(...)
                if not dragged then return fn(...) end
            end
        end
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",wheel)
    end
    local port=F:Button(X,Y,W,H,"",nil,false)
    pan(port)
    for i,s in ipairs(chart) do
        local name,color,tag=F:SiteBadge(r,i)
        local long=r.scale>=2.15
        local label=long and F:SiteLabel(r.map,i) or P.L(s[4])
        local width=wide and 127 or long and 142 or r.map=="AV" and 80 or 74
        local height=wide and 51 or long and 49 or 33
        local size=wide and 15 or long and 14 or 12
        local icon="|T"..art.."Glyphs.tga:20:20:0:0:512:256:"
        local u,v=(s[3]%8)*64,math.floor(s[3]/8)*64
        local badge=icon..u..":"..(u+64)..":"..v..":"..(v+64).."|t"
        if wide and tag~="?" then label=badge.."  "..tag.."\n"..label end
        local b=F:RouteButton(r,0,0,width,height,label,function() report(r,i) end,color,"ffffff",size,
            r.map=="WSG" and r.phase==3 and "efc")
        if wide then
            b.face:SetTexture(F.path.."Pill.tga")
            b.shine:SetTexture(F.path.."Pill.tga")
        end
        buttons[i]=b
        b:SetFrameLevel(port:GetFrameLevel()+1)
        pan(b)
        b:SetScript("OnEnter",function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_TOP")
            GameTooltip:SetText(F:SiteLabel(r.map,i).."  /  "..P.L(name),1,1,1)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function(self)
            if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
    end
    position(r.x,r.y)
    for i,entry in ipairs({{"Alliance","2965bb"},{"Horde","b52e3a"},{"Contested","7745a1"}}) do
        local left=6+(i-1)*123
        F:Box(left,584,118,25,entry[2])
        F:Text(left,584,118,25,entry[1],14,"ffffff","CENTER")
    end
    F:Text(6,617,365,29,instruction,15,F.dim,"CENTER")
    local function toggle() r.tools=not r.tools F:Refresh() end
    if not r.tools then
        F:Button(3,3,114,43,"Places",function() view(r,"places") end,F.card,F.accent,16)
        F:Button(123,3,124,43,"Explore",function() walk(r,r.scene or first[r.map]) end,F.card,F.accent,16)
        F:Button(253,3,120,43,"Layers",toggle,F.card,F.accent,16)
    else
        F:Button(3,3,98,43,r.simple and "Detail" or "Simple",function()
            r.simple=not r.simple
            F:Refresh()
        end,F.card,F.fg,15)
        F:Button(109,3,49,43,"-",function() zoom(1/1.5) end,F.card,F.fg,22)
        F:Button(163,3,72,43,math.floor(r.scale*100+.5).."%",function()
            r.scale,r.x,r.y=1,0,0
            F:Refresh()
        end,F.card,F.fg,15)
        F:Button(240,3,49,43,"+",function() zoom(1.5) end,F.card,F.fg,22)
        F:Button(294,3,79,43,"Done",toggle,false,F.accent,16)
    end
end
function F:DrawAtlas(r)
    if not r.scale then r.scale,r.x,r.y=1,0,0 end
    if r.view=="walk" then explore(r)
    elseif r.view then places(r)
    else pins(r) end
end
F:Register("map",function(self)
    local S=P.Mobility
    if self.DrawWorldMap and S and S.IsTownMap() then
        P:CancelConfirm()
        P.heading=false
        return self:DrawWorldMap()
    end
    if self.StopTaxiDiscovery then self:StopTaxiDiscovery() end
    self:DialView()
end)
