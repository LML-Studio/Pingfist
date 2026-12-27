-- Use actual registered entry points and local mock sinks.
local ui=...
local press,key=ui.press,Pingfist_FieldKey
fire("PLAYER_LOGIN")
local f=P.field
local function clearZone(pin,x,y,w,h,site)
    local px,py=pin.point[4],-pin.point[5]
    assert(px+pin:GetWidth()+2<=x or px>=x+w+2 or py+pin:GetHeight()+2<=y or py>=y+h+2,
        P:CurrentMap().." / pickup overlaps "..site)
end
for _,side in ipairs({true,false}) do
    P.horde=side
    for _,map in ipairs(P.order) do
        P:Preview(map)
        press(P.board.index)
        assert(f:IsVisible() and f.list:IsVisible() and f.page=="names")
        for i,n in ipairs(P.nodes[map]) do
            local row=f.rows[i]
            local title=P.PlaceTitle(P:NodeName(i))
            assert(row:IsVisible() and row.index==i and row.tip:find(title,1,true))
            if map=="WSG" then
                assert(row.title.text:find(title,1,true),"Ambiguous carrier index")
            end
            press(row)
            assert(P.chosen==i and not f:IsVisible() and P:Budget()==2)
            key("INDEX")
        end
        press(f.tabs[3])
        assert(f.intro:IsVisible() and not f.intro.use:IsVisible())
        press(f.intro.edit)
        assert(P.messages.id==map..(side and "H" or "A"))
        local saved="Opening "..P.messages.id
        P.messages.input:SetText(saved)
        press(P.messages.save)
        P.messages:Hide()
        P:ShowField("plan")
        assert(f.intro.copy:GetText()==saved)
        press(f.intro.skip)
        assert(not f:IsVisible() and #ui.sends==0)
        local pane=P.board.maps[map]
        if map~="AV" then
            local pins=pane.pickups
            assert(#pins==({WSG=2,DS=4,AB=5})[map])
            for i,b in ipairs(pins) do
                for j,pt in ipairs(pane.points) do
                    local x,y=pt.point[4],-pt.point[5]
                    clearZone(b,x,y,pt:GetWidth(),pt:GetHeight(),P:NodeName(j))
                    if pt.quick then
                        -- Reserve the largest legal action row, even on friendly sites.
                        local width=(map=="DS" and j==5) and 78 or 104
                        clearZone(b,x+42-width/2,y+53.5,width,26,"quick actions "..j)
                    end
                end
                press(b)
                assert(f.bonus:IsVisible() and f.selected==i)
                if map=="AB" then press(f.bonus.types[10]) end
                local t=f.bonus.seconds
                for _,bad in ipairs({"","0","-1","601","1.4"}) do
                    t:SetText(bad)
                    press(f.bonus.states[2])
                    assert(not P.pickups[i])
                end
                t:SetText(tostring(i*10))
                press(f.bonus.states[i==1 and 2 or 3])
                assert(b.title:GetText()==(i==1 and "" or "~").."0:"..i.."0",b.title:GetText())
                press(f.close)
            end
            advance(10.1)
            assert(pins[1].title:GetText()=="?" and pins[2].title:GetText()=="~0:10")
            press(pins[1])
            press(f.bonus.states[4])
            assert(pins[1].title:GetText()=="OK")
            press(f.bonus.states[1])
            assert(pins[1].title:GetText()=="?")
            press(P.board.scoreDetails)
            assert(not f:IsVisible() and P.readings:IsVisible())
            key("BACK")
            assert(not P.readings:IsVisible())
            P:Collapse(true)
            assert(not P.board.pickTick)
            P:Collapse(false)
            advance(60)
            assert(not P.board.pickTick)
        end
        assert(#ui.sends==0)
    end
end
local control=P.Control
local function active(_,i)
    if i==6 then return "fight",105 end
    if i==12 then return "fight",35 end
    return "unknown"
end
P.Control=active
P:ShowField("siege")
assert(f.rows[1].index==12 and f.rows[2].index==6 and not f.rows[3]:IsShown())
local r=f.rows[1]
r:run("OnMouseDown","LeftButton")
P.Control=function(_,i) return i==6 and "fight" or "unknown" end
P:Refresh()
r:run("OnMouseUp","LeftButton")
r:run("OnClick","LeftButton")
assert(f:IsVisible() and r.index==6 and r.title.text:find("Fight"))
P.Control=control
P:Refresh()
assert(not r:IsVisible())
key("BACK")
P:Preview("AB")
P:Config()
local b=P.config.tuneBox
press(P.config.tune)
for _=1,66 do press(b.widthUp) press(b.opacityDown) end
assert(P.db.opacity==.6 and P.db.board.s*356==480 and P.board.alpha==.6)
for _=1,100 do press(b.widthDown) end
assert(P.db.board.s*356==304)
press(P.config.language)
assert(not b:IsVisible())
P.config:Hide()
P:Reset()
assert(P.db.opacity==1 and P.db.board.s==1)
P:Preview("AB")
key("NEXT")
assert(P.chosen==1)
key("PREV")
assert(P.chosen==5)
key("FOCUS")
assert(P.board.hover==P.board.row[1])
key("USE")
assert(P.picker:IsVisible())
key("BACK")
assert(not P.picker:IsVisible())
key("FOCUS") key("FOCUS")
combat=true
key("USE")
combat=false
key("USE")
assert(P:Budget()==2)
function GetCurrentKeyBoardFocus() return true end
key("NEXT") assert(P.chosen==5)
GetCurrentKeyBoardFocus=nil
key("FOCUS") key("FOCUS")
P.board.row[1]:run("OnEnter")
key("USE")
assert(P:Budget()==2)
key("FOCUS") key("FOCUS")
advance(9)
key("USE")
assert(P:Budget()==2)
key("FOCUS") key("FOCUS")
key("USE")
assert(P:Budget()==1 and #ui.sends==0)
P:DemoReport()
key("REPORT")
assert(P.lobby.page=="session")
P.lobby:Hide()
local phase=2
C_PvP={GetActiveMatchState=function() return phase end}
live=true
fire("PLAYER_ENTERING_WORLD")
assert(not f:IsShown() and P.board.row[1].action=="opening")
local function noLivePins()
    for _,pin in ipairs(P.board.maps.AB.pickups or {}) do assert(not pin:IsVisible()) end
end
noLivePins()
press(P.board.index)
assert(f.list:IsVisible())
press(f.tabs[2])
assert(f.bonus:IsVisible())
press(f.close)
noLivePins()
P:ShowField("plan")
assert(f:IsVisible() and f.intro:IsVisible() and f.intro.use:IsShown())
assert(f.intro.timer.text=="Start time unknown")
fire("START_TIMER",0,8)
assert(f.intro.timer.text=="0:08")
press(f.intro.skip)
advance(2)
assert(not f:IsShown())
P:ShowField("plan")
phase=3
fire("PVP_MATCH_ACTIVE")
assert(not f:IsShown() and #ui.sends==0)
fire("PLAYER_LEAVING_WORLD")
assert(not P.board.pickTick)
print("PASS #28 #31 #33 #36 eight plans, silent roster, siege changes, independent notes, layout and opt-in keys")
