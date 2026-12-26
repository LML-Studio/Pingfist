local ui=...
fire("PLAYER_LOGIN")
UIParent:SetSize(1440,900)
P:Preview("AB")
local b,d= P.board,P.dock
local press=ui.press
assert(P.db.locked and P.db.reportLocked)
for _,x in ipairs({-410,420}) do
    P:SetLocked(false)
    P:Place(b,x,-100,true)
    assert(not b.fold:IsShown() and b.fold.point[4]==(x<0 and 354 or -26))
    press(b.lock)
    -- Expanded tile 5 faces right on the left half, tile 4 faces left on the right.
    assert(b.fold.skin.tc[1]==(x<0 and .25 or 0) and b.fold.skin.tc[3]==.25)
    local beforeX,beforeY=P.db.board.x,P.db.board.y
    P:TestKO()
    assert(P.balloon:GetScript("OnUpdate"))
    press(b.fold)
    assert(not P.balloon:GetScript("OnUpdate"))
    local side=x<0 and "LEFT" or "RIGHT"
    assert(d:IsVisible() and d.point[1]==side and d.point[4]==0 and not b:IsVisible())
    assert(d.skin.tc[1]==(x<0 and .5 or .75) and d.skin.tc[3]==.25)
    for _,delta in ipairs({5000,-5000,211}) do
        ui.cursor(0,0)
        d:run("OnMouseDown","LeftButton")
        d:run("OnDragStart","LeftButton")
        local prev=d.point[5]
        ui.cursor(-x*3,delta)
        advance(.02)
        d:run("OnDragStop")
        d:run("OnMouseUp","LeftButton")
        d:run("OnClick","LeftButton")
        assert(d:IsVisible() and d.point[4]==0 and d.point[1]==side)
        assert(math.abs(d.point[5]-math.max(-402,math.min(402,prev+delta)))<.001)
        assert(not d:GetScript("OnUpdate"))
    end
    local y=P.db.dockY
    press(d)
    assert(P.db.board.x==beforeX and P.db.board.y==beforeY and b:IsVisible())
    press(b.fold)
    UIParent:SetSize(1024,610)
    P:Reflow()
    assert(d.point[4]==0 and math.abs(d.point[5])<=257 and P.db.dockY==y)
    UIParent:SetSize(1440,900)
    press(d)
end
assert(not b.gear and not b.close and not b.lock:IsVisible())
P:Config()
press(P.config.editor)
assert(P.messages:IsVisible())
P:Config()
assert(not P.messages:IsVisible())
press(P.config.visibility)
P.config:Hide()
assert(not b:IsShown() and not d:IsShown())
P:Reset()
assert(not P.db.dockY and P.db.reportLocked and #ui.sends==0)
print("PASS edge side, limits, no click after drag, scale and recovery")
