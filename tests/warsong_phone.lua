-- Case geometry, physical keys and interrupted player aura delivery.
-- Synthetic client only, no imports, real settings, audio or network.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
function api:EnableMouseMotion(v) self.motion=v end
function api:CreateMaskTexture() return CreateFrame("MaskTexture",nil,self) end
function api:AddMaskTexture(m) assert(not self.mask) self.mask=m end
function api:RemoveMaskTexture(m) assert(self.mask==m) self.mask=nil end
local forbidden,hidden={},{}
function issecretvalue(v) return v==hidden end
function canaccesstable(v) return v~=forbidden end
local phase,level,writes,queries=3,.42,0,0
function GetServerTime() return 1800000000+math.floor(GetTime()) end
function GetRealmName() return "Realm PvP" end
function GetCurrentRegion() return 1 end
local channel="1"
function GetCVar(k)
    return k=="Sound_MusicVolume" and tostring(level) or k=="Sound_EnableMusic" and channel or "1"
end
function SetCVar(k,v)
    assert(k=="Sound_MusicVolume")
    writes,level=writes+1,tonumber(v)
end
function GetInstanceInfo() return "Warsong Gulch","pvp",nil,nil,nil,nil,nil,2106 end
C_PvP={GetActiveMatchState=function() return phase end}
C_Spell={GetSpellTexture=function(id) return id==23505 and 136012 or 134062 end}
local bySpell,byInstance={},{}
local function lookup(unit,id)
    assert(unit=="player")
    queries=queries+1
    return bySpell[id]
end
C_UnitAuras={
    GetUnitAuraBySpellID=lookup,
    GetAuraDataByAuraInstanceID=function(unit,id)
        assert(unit=="player" and id~=777)
        return byInstance[id]
    end,
}
C_Secrets={
    ShouldUnitAuraInstanceBeSecret=function(unit,id) return id==777 end,
    ShouldSpellAuraBeSecret=function(id) return id==24379 end,
}
local sent=0
local function send() sent=sent+1 end
C_ChatInfo={SendAddonMessage=send,SendChatMessage=send,SendAddonMessageLogged=send}
PingfistDB={reduce=true,phone={startup=false,partner={race=2,gender=2,guide={state="done",rows={}}}}}
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:match("^(%w+%.lua)")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
local F,M=P.Phone,P.music
F:Home()
assert(F.status==nil and F.statusTime.point[4]+F.statusTime.width<178)
assert(F.volumeUp.sign=="+" and F.volumeDown.sign=="-")
assert(-F.volumeUp.point[5]+F.volumeUp.height<-F.volumeDown.point[5])
assert(not F.ArmQuick and not F.Quick and not F.homeData.pickups)
local function click(b)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
end
local function keys()
    local audio=#ui.audio
    local n=writes
    local up,down=F.volumeUp,F.volumeDown
    up:run("OnEnter")
    assert(GameTooltip:IsOwned(up) and GameTooltip.lines[#GameTooltip.lines]=="42%")
    channel="0"
    ui.press(up)
    assert(M:Volume()==47 and GameTooltip.lines[#GameTooltip.lines]=="47%")
    assert(GameTooltip.lines[#GameTooltip.lines-1]=="WoW music is off" and M:ChannelOff())
    channel="1"
    click(up)
    ui.press(down,"RightButton")
    up:run("OnMouseDown","LeftButton")
    assert(up.press:IsVisible())
    up:run("OnLeave")
    assert(not up.press:IsVisible())
    click(up)
    assert(not GameTooltip:IsShown())
    ui.cursor(40,180)
    up:run("OnMouseDown","LeftButton")
    ui.cursor(65,180)
    click(up)
    down:run("OnMouseDown","LeftButton")
    F:Interrupt()
    click(down)
    down:run("OnMouseDown","LeftButton")
    F:Refresh()
    click(down)
    assert(writes==n+1)
    ui.press(down)
    down:run("OnLeave")
    assert(M:Volume()==42 and writes==n+2 and #ui.audio==audio and sent==0 and #ui.sends==0)
end
keys()
F:Dock()
keys()
F:Home()
local function aura(id,instance,start,duration)
    return {spellId=id,auraInstanceID=instance,duration=duration,expirationTime=start+duration}
end
live,wsg=true,true
local start=GetTime()
bySpell[23505]=aura(23505,73,start-4,60)
fire("PLAYER_ENTERING_WORLD")
assert(P.mapCode=="WSG" and not F.pickupCells)
local slot=P.personalPickups.slots
bySpell[23505]=nil
fire("UNIT_AURA","target",{addedAuras={aura(23505,77,start,60)}})
fire("UNIT_AURA","player",{addedAuras={hidden,forbidden,aura(24379,344,start,10)}})
byInstance[79]=aura(23505,80,start,60)
byInstance[82]={spellId=23493,auraInstanceID=82}
byInstance[83]=aura(20554,83,start,60)
fire("UNIT_AURA","player",{updatedAuraInstanceIDs={777,hidden,79,82,83}})
assert(not slot[1].ends and not slot[2].ends)
advance(1)
byInstance[80]=aura(23505,80,start,60)
fire("UNIT_AURA","player",{updatedAuraInstanceIDs={80}})
assert(slot[1].ends==start+120 and F.pickupCells[1].seconds==119,"Recover the original start on first update")
bySpell[23493]=aura(23493,81,start,10)
local before=queries
for i=1,5 do advance(.25) end
assert(slot[2].ends==start+30 and queries-before==5,"Bounded recovery after a missing event")
assert(F.pickupCells[1].icon.mask and F.pickupCells[2].icon.mask)
local count=#ui.frames
for i=1,3 do
    fire("UNIT_AURA","player",{isFullUpdate=true})
    fire("UNIT_AURA","player")
end
assert(slot[2].ends==start+30 and #ui.frames==count)
bySpell[23493]=nil
F:Dock()
combat=true
keys()
advance(start+20-GetTime())
assert(F.noticeRow.note.text:find("10") and F.noticeRow.note.text:find("Restoration"))
assert(F:Unread()==1 and F.pickupCells[2].seconds==10)
combat=false
local function bounds()
    local r=F.root
    local s=r:GetScale()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local x=w/2+r.point[4]*s-r.width*s/2
    local y=(F.mode=="dock" and 0 or (h-r.height*s)/2)+r.point[5]*s
    assert(x>=0 and x+516*s<=w and y>=0 and y+(r.height+78)*s<=h)
    assert(F.noticeLayer:IsVisible() and F.noticeLayer:GetParent()==r)
    for _,cell in ipairs(F.pickupCells) do
        assert(cell:IsVisible() and cell.motion and not cell.mouse and cell:GetEffectiveScale()==r:GetEffectiveScale())
        assert(-cell.point[5]+cell.height<-F.power.point[5])
    end
    assert(F.homeData.music.open:IsVisible() and F.homeData.count:IsVisible())
end
for _,view in ipairs({{1920,1080},{1280,720},{800,600},{512,480}}) do
    UIParent:SetSize(unpack(view))
    for _,edge in ipairs({-.5,.5}) do
        for _,scale in ipairs({.55,.714,1.1}) do
            F.db.x,F.db.y,F.db.scale=edge,edge,scale
            F.db.dockX,F.db.dockY,F.db.dockScale=edge,edge+.5,scale
            F:Home()
            F:Place()
            bounds()
            F:Dock()
            bounds()
        end
    end
end
ui.press(F.noticeRow.open)
assert(F.app=="messages" and F.thread=="partner" and F:Unread()==0 and not F.noticeLayer:IsVisible())
assert(F.pickupCells[1]:IsVisible() and F.pickupCells[2]:IsVisible())
advance(10)
assert(not F.pickupCells[2]:IsVisible() and not F.pickupCells[2].icon.mask)
assert(F.pickupCells[1].seconds==90 and #F.letters.pickupRows==2)
F:Home()
local later=GetTime()
bySpell[23493]=aura(23493,91,later,10)
before=queries
for i=1,100 do fire("UNIT_AURA","player",hidden) end
assert(queries==before,"No repeated fallback reads in a restricted event burst")
advance(2)
assert(slot[2].ends==later+30 and F.pickupCells[2].seconds==28)
bySpell[23493]=nil
F:Off()
advance(3)
later=GetTime()
bySpell[23493]=aura(23493,93,later,10)
fire("UNIT_AURA","player")
F:Home()
assert(slot[2].ends==later+30 and F.pickupCells[2].seconds==30)
bySpell[23493]=nil
phase=5
fire("PVP_MATCH_COMPLETE",1)
assert(not F.pickupCells[1]:IsVisible() and not F.pickupCells[2]:IsVisible())
assert(#F.letters.pickupRows==0 and #ui.sends==0 and sent==0)
print("PASS physical volume keys, Warsong recovery, native texture masks, notices, edge placement and cleanup")
