-- KekTok in the full phone shell. Advance the simulated client clock so only
-- visible frames receive OnUpdate. Calling a hidden button directly can mask a freeze.
local ui=dofile("tests/alpha/wow.lua")
-- This suite checks the immediate-load path. flicker.lua supplies delayed loads.
local api=getmetatable(UIParent).__index
function api:IsObjectLoaded() return true end
function api:StartMoving() self.moving=true end
function api:StopMovingOrSizing() self.moving=false end
function GetServerTime() return 1800000000+math.floor(GetTime()) end
for line in io.lines("iPeel/iPeel.toc") do
    local module=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if module then assert(loadfile("iPeel/"..module))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F=P.Phone
-- Other apps can request non-default layers too. Check each allocation against
-- the layer its caller requested, including the default for reused images.
local image=F.Image
function F:Image(x,y,w,h,file,layer,sub)
    local region=image(self,x,y,w,h,file,layer,sub)
    local actual,level=region:GetDrawLayer()
    assert(actual==(layer or "ARTWORK") and level==(sub or 0),self.app.." inherited a layer")
    return region
end
local function find(x,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() and b.point and b.point[4]==x and -b.point[5]==y then return b end
    end
end
local function button(x,y)
    local b=find(x,y)
    -- assert returns every argument. Keep its error text out of press(b,key).
    assert(b,"missing visible button at "..x.."/"..y)
    return b
end
local function has(text)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==text then return true end
    end
    return false
end
local function shot(key)
    if dumpPhone then dumpPhone(key,ui.frames,F) end
end
local function stage() return button(0,54) end
local function tap(x,y) ui.press(button(x,y)) end
local function launch(label)
    assert(F.app=="media")
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() and t:GetText()==label then
            local x,y=t.point[4]+t.width/2,-t.point[5]+t.height/2
            for j=1,F.pool.Button.used do
                local b=F.pool.Button[j]
                local left,top=b.point[4],-b.point[5]
                if b:IsVisible() and not b.folderDismiss and x>=left and x<left+b.width and
                    y>=top and y<top+b.height then return ui.press(b) end
            end
        end
    end
    error("missing app tile "..label)
end
local function spin(n)
    for i=1,n do advance(.05) end
end
local function base()
    local active
    for i=1,F.pool.KekTok.used do
        local b=F.pool.KekTok[i]
        if b.file and b:IsVisible() and b:GetAlpha()>0 then
            assert(not active and b:GetParent()==F.body,"overlapping or misparented clip")
            active=b
        end
    end
    assert(active,"hidden clip")
    return active
end

-- A visible widget can still be covered by a texture. Compare draw order
-- without assuming ties survive a texture swap, Hide/Show or pool reuse.
local layers={BACKGROUND=0,BORDER=1,ARTWORK=2,OVERLAY=3,HIGHLIGHT=4}
local function order(o)
    local layer,sub=o:GetDrawLayer()
    assert(layers[layer] and sub>=-8 and sub<=7,"invalid region layer")
    return o:GetParent():GetFrameLevel()*80+layers[layer]*16+sub
end
local controls={[0]=280,[1]=352,[2]=424,[3]=508,[4]=562,[5]=205,[6]=205}
local function overlays(sheet)
    local floor=order(base())
    local ceiling,veil,backing,seen,caption=floor,nil,nil,{},false
    for i=1,F.pool.Image.used do
        local o=F.pool.Image[i]
        if o:IsVisible() and o:GetAlpha()>0 then
            local z=order(o)
            if o.file:match("Veil%.tga$") then
                assert(z>ceiling,"KekTok veil can be covered by "..base().file)
                veil=z
            elseif not veil then
                assert(z>floor,"moving actor can disappear under "..base().file)
                ceiling=math.max(ceiling,z)
            elseif o.file:match("Sheet%.tga$") then
                assert(sheet and z>veil,"comment sheet can be covered")
                veil=z
                seen.sheet=true
            else
                assert(z>veil,"KekTok overlay can be covered: "..o.file)
                if o.file:match("Marks%.tga$") and o.point[4]>=306 then
                    local id=o.tc[1]*4+o.tc[3]*16
                    if id==8 then backing=z end
                    local y=controls[id]
                    if y then
                        local b=button(306,y)
                        local cx,cy=o.point[4]+o.width/2,-o.point[5]+o.height/2
                        assert(cx<=306+b.width and cy>=y and cy<=y+b.height,"icon outside its control")
                        assert(b.fn and b:IsEnabled(),"inactive action at "..y)
                        if id>=3 then assert(backing and z>backing,"icon under its backing at "..y) end
                        seen[y]=true
                    end
                end
            end
        end
    end
    assert(veil and (not sheet or seen.sheet),"missing veil or comment sheet")
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:IsVisible() then
            assert(order(t)>veil and t:GetAlpha()>0,"obscured caption: "..t:GetText())
            if t.point[4]==16 and t.point[5]==-503 and t:GetText()~="" then caption=true end
        end
    end
    if sheet then return end
    assert(caption,"missing caption")
    for _,y in pairs(controls) do assert(seen[y],"missing action icon at "..y) end
end
local function released()
    assert(F.pool.KekTok.used==0,"KekTok screen survived exit")
    for _,obj in ipairs(F.pool.KekTok) do
        assert(not obj:IsShown() and not obj.file and not obj:GetScript("OnUpdate"),"clip stayed active")
    end
end
local films={5,6,7,1,2,3,4}
local authors={"CaptainVolley","GearFever","NightGrind","FlipWhisk","TorqueTink","VialViolet","BarrelDash",
    "AirMail","WhelpDesk","GraveMistake","PortalPaws","Oakward","FlightFee","FuseIssues","BearEssentials",
    "EscortService","HammerTime","RollModel","CapClub","RaidBrunch","SnowRefund","InboxFull","PeelDealer"}
local function creator(x,y,slot)
    for i=1,F.pool.Image.used do
        local o=F.pool.Image[i]
        if o:IsVisible() and o.file==P.media.."KekTok\\Creators.tga" and o.point[4]==x and -o.point[5]==y then
            assert(o.tc[1]==slot/4 and o.tc[2]==(slot+1)/4 and o.tc[3]==0 and o.tc[4]==1)
            assert(o.width==o.height and o.sublevel==4)
            return
        end
    end
    error("wrong creator portrait "..slot)
end
local function check(short)
    assert(F.app=="wartalk" and has(short.." / 23"),"wrong short "..short)
    assert(has("@"..authors[short]),"author and source order diverged")
    if short<=3 then creator(317,207,short-1) end
    if short==4 then assert(has("Perfect landing. Wrong plate.") and has("#TavernTok") and has("1842")) end
    if short==23 then assert(has("#TelAbim") and has("129")) end
    overlays()
    if films[short] then
        assert(base().file:find(P.media..string.format("KekTok\\K%02d_",films[short]),1,true)==1)
    else
        assert(base().file==P.media..string.format("WarTalk\\%02d.tga",short-3))
    end
end
local function playing()
    assert(has("Tap to pause  /  Double-tap to like  /  Swipe") and stage():GetScript("OnUpdate"),"missing playback")
end
local function still()
    assert(has("Still frame   /   Tap to play") and not stage():GetScript("OnUpdate"),"missing poster")
end
local function paused()
    assert(has("Paused   /   Tap to play") and not stage():GetScript("OnUpdate"),"missing pause")
end

-- Decode visible UVs independently of the reader. Each page has two rows
-- of four padded cells. Film geometry is checked after the entry slide.
local function frame(short)
    local b=base()
    local page=tonumber(b.file:match("_(%d%d)%.tga$"))
    assert(page and page>=1 and page<=9 and b.file==P.media..string.format("KekTok\\K%02d_%02d.tga",films[short],page))
    local l,r,t,bottom=unpack(b.tc)
    local col,row=(l*1024-10)/256,(t*1024-56)/512
    assert(col%1==0 and col>=0 and col<4 and row%1==0 and row>=0 and row<2,"overlapping film cells")
    assert((r-l)*1024==235 and (bottom-t)*1024==400,"cropped or stretched film")
    assert(b.width==376 and b.height==640 and b.point[4]==0 and b.point[5]==0)
    return (page-1)*8+row*4+col
end
local function moving(short)
    playing()
    local a=frame(short)
    spin(4)
    assert(frame(short)~=a,"film stopped while marked playing")
end
-- A pcall in any chat adapter might swallow an error. Count attempts too.
local attempts=0
local function privateAction()
    attempts=attempts+1
    error("a local media gesture tried to contact another player")
end
C_ChatInfo={SendChatMessage=privateAction,SendAddonMessage=privateAction,SendAddonMessageLogged=privateAction}
C_PartyInfo={InviteUnit=privateAction}
SendAddonMessage=privateAction
InviteUnit=privateAction
P.db.sound=true
F.db.audio=2
assert(P.db.reduce==false)
F:Open("media")
assert(has("SpotiFight") and has("KekTok"))
shot("media-folder")
launch("SpotiFight")
assert(F.app=="music")
F:Back()
assert(F.app=="media")
launch("KekTok")
check(1)
assert(F.bar.title:GetText()=="KekTok" and has("For You") and has("Following") and has("Saved"))
assert(has("@CaptainVolley") and has("Who swapped my football for a cannonball?"))
assert(has("#DeckLeague") and has("3841"))
assert(frame(1)==0)
moving(1)
shot("kektok-first")

-- Switching modes during a loading screen used to leave the phone in a
-- permanent "left world" state. A fresh route must animate in the new zone.
fire("PLAYER_LEAVING_WORLD")
F:Switch(false)
fire("PLAYER_ENTERING_WORLD")
F:Switch(true)
F:Open("wartalk")
moving(1)
for _,interrupt in ipairs({
    function() tap(48,0) end,
    function() fire("PLAYER_REGEN_DISABLED") end
}) do
    spin(8)
    ui.press(stage())
    paused()
    interrupt()
    spin(2)
    ui.press(stage())
    assert(not has("Liked"),"two interrupted taps became a Like")
    moving(1)
end
fire("PLAYER_REGEN_ENABLED")
spin(8)

-- The old feed lost its sole update callback after a loading screen. Test
-- both event orders, including a tick between leaving and re-entering.
for _,tick in ipairs({true,false}) do
    local old=button(306,280)
    old:run("OnMouseDown","LeftButton")
    fire("PLAYER_LEAVING_WORLD")
    if tick then spin(2) end
    fire("PLAYER_ENTERING_WORLD")
    old:run("OnMouseUp","LeftButton")
    old:run("OnClick","LeftButton")
    assert(not has("Liked"),"stale Like crossed a loading screen")
    spin(6)
    moving(1)
end
ui.press(stage())
paused()
fire("PLAYER_LEAVING_WORLD")
fire("PLAYER_ENTERING_WORLD")
spin(2)
ui.press(stage())
assert(not has("Liked"),"separate taps across zones became a double-tap")
moving(1)
spin(6)

-- Empty filters, independent per-post likes and playback interactions.
local played=#ui.audio
tap(244,0)
assert(F.toast:IsShown())
tap(139,0)
check(1)
tap(306,280)
assert(has("Liked"))
tap(306,280)
assert(not has("Liked"))
assert(#ui.audio==played+4)
local start=frame(1)
ui.press(stage())
paused()
fire("PLAYER_LEAVING_WORLD")
spin(2)
fire("PLAYER_ENTERING_WORLD")
paused()
spin(8)
assert(frame(1)==start)
ui.press(stage())
moving(1)
assert(not has("Liked"),"two separated taps became a like")
spin(5)
ui.press(stage())
paused()
spin(3)
ui.press(stage())
assert(has("Liked"))
local burst=F.pool.Image[F.pool.Image.used]
assert(burst.width==54 and burst:GetAlpha()>0)
moving(1)
spin(7)
assert(not burst:IsShown(),"like animation did not retire")
ui.press(stage())
paused()
spin(8)
ui.press(stage())
spin(2)
ui.press(stage())
paused()
assert(has("Liked"),"double-tapping an already liked post must not unlike it")
spin(8)
ui.press(stage())
moving(1)

-- The overlay owns input. Both ways of dismissing it return to the same
-- playhead, and a deliberate pause survives opening comments.
local function comments(x,y,back)
    local pos=frame(1)
    local old=stage()
    old:run("OnMouseDown","LeftButton")
    tap(x,y)
    old:run("OnMouseUp","LeftButton")
    old:run("OnClick","LeftButton")
    assert(has("3 comments") and has("That went straight through the net.") and has("Is the plank in play?"))
    assert(has("@GearFever") and has("@NightGrind") and has("@FlipWhisk"))
    creator(18,295,1)
    creator(18,391,2)
    overlays(true)
    assert(not find(0,54) and not old:GetScript("OnUpdate"),"stage active under comments")
    local audio=#ui.audio
    for _,b in ipairs({button(0,0),button(310,232)}) do
        if b.wheel then b:run("OnMouseWheel",-1) end
        assert(has("3 comments") and #ui.audio==audio,"wheel advanced underneath comments")
    end
    if back then
        fire("PLAYER_LEAVING_WORLD")
        spin(1)
        fire("PLAYER_ENTERING_WORLD")
        assert(has("3 comments") and not find(0,54),"comments lost across zones")
    end
    spin(9)
    if back then F:Back() else tap(310,232) end
    check(1)
    assert(frame(1)==pos,"comment overlay lost playback position")
end
comments(306,352,false)
moving(1)
ui.press(stage())
paused()
comments(6,442,true)
paused()
local pausedBeforeDrag=frame(1)
tap(306,352)
local grip=button(0,228)
ui.cursor(180,340)
grip:run("OnMouseDown","LeftButton")
ui.cursor(182,250)
grip:run("OnMouseUp","LeftButton")
grip:run("OnClick","LeftButton")
paused()
assert(frame(1)==pausedBeforeDrag,"swiping comments away changed the frame")
ui.press(stage())
moving(1)

-- Wheel, vertical drag, release and click must advance once per gesture.
local before=#ui.audio
stage():run("OnMouseWheel",-1)
check(2)
assert(has("Chat rolled need on my heart.") and has("#HeartOfGold") and has("8724"))
assert(not has("Liked"))
stage():run("OnMouseWheel",1)
check(1)
assert(has("Liked"))
local source=stage()
ui.cursor(200,300)
source:run("OnMouseDown","LeftButton")
ui.cursor(201,430)
source:run("OnMouseUp","LeftButton")
source:run("OnClick","LeftButton")
check(2)
playing()
assert(#ui.audio==before+3,"swipe must play exactly one cue")
-- A release from the previous clip must not activate a recycled target.
local stale=button(306,280)
stale:run("OnMouseDown","LeftButton")
stage():run("OnMouseWheel",-1)
stale:run("OnMouseUp","LeftButton")
stale:run("OnClick","LeftButton")
check(3)
assert(has("Four wheels. One rail. No hearthstone.") and has("#MidnightGrind") and has("6935"))
assert(not has("Liked"))
tap(306,508)
check(2)
tap(306,205)
tap(306,424)
assert(not has("Save"))
tap(306,508)
tap(306,424)
tap(244,0)
tap(306,562)
check(2)
tap(306,562)
check(1)
tap(306,424)
check(2)
tap(306,424)
assert(has("Save"))
tap(139,0)
tap(306,562)
check(2)
tap(306,205)
tap(48,0)
tap(306,508)
check(1)

-- Only count movement from visible actors, never from the progress bar,
-- a moving transition, a changing caption or the click target itself.
local function scene()
    local pose={}
    for i=1,F.pool.Image.used do
        local o=F.pool.Image[i]
        if o:IsVisible() and o:GetAlpha()>0 and o.file and
            (o.file:match("Cast%.tga$") or o.file:match("Props%.tga$")) and
            o.point[4]<300 and -o.point[5]<439 then
            pose[#pose+1]=string.format("%.1f/%.1f/%.1f/%.2f",o.point[4],o.point[5],o.width,o:GetAlpha())
        end
    end
    return table.concat(pose,"|")
end
local function bounds()
    for i=0,F.pool.Image.used do
        local o=i==0 and base() or F.pool.Image[i]
        if o:IsVisible() then
            for _,v in ipairs(o.tc) do assert(v>=-1e-6 and v<1.000001,"out of bounds UV") end
            assert(o.point[4]>=0 and o.point[4]+o.width<=376.0001)
            assert(o.point[5]<=0 and o.height-o.point[5]<=640.0001)
        end
    end
end
local function loop()
    for n=1,#authors do
        check(n)
        playing()
        local seen,count,previous,wrap={},0,nil,nil
        local left,right=false,false
        for step=1,175 do
            advance(.05)
            bounds()
            overlays()
            if step>5 then
                if authors[n]=="PortalPaws" then
                    -- Ignore the avatar, portal glows and tiny transition sprites.
                    for i=1,F.pool.Image.used do
                        local o=F.pool.Image[i]
                        if o.file:match("Cast%.tga$") and o:IsVisible() and o:GetAlpha()>.5 and o.width>=80 then
                            local x=o.point[4]+o.width/2
                            left=left or x<145
                            right=right or x>210
                        end
                    end
                end
                local pos=films[n] and frame(n) or scene()
                if not seen[pos] then seen[pos]=true count=count+1 end
                if films[n] and previous and previous~=pos then
                    assert((previous+1)%72==pos,"film skipped or reversed a frame")
                    if pos==0 then wrap=step end
                end
                previous=pos
            end
            if step==59 and (films[n] or n==#authors) then shot("wartalk-"..n) end
        end
        if authors[n]=="PortalPaws" then
            assert(left and right,"PortalPaws never crossed between portals")
            -- Reuse the scenery, actors and action icons across applications.
            F:Home()
            released()
            F:Open("wartalk")
            check(n)
            playing()
        end
        if films[n] then
            assert(count==72,"short "..n.." did not play all 72 frames")
            assert(wrap and math.abs(wrap*.05-6)<.11,"film did not loop at six seconds")
        else assert(count>20,"no sustained actor motion in short "..n) end
        tap(306,562)
    end
    check(1)
end
local quiet=#ui.audio
loop()
assert(#ui.audio==quiet+#authors,"playback must be silent")
local high=#ui.frames
loop()
assert(#ui.frames==high,"frame count grew on second pass")
spin(8)
ui.press(stage())
paused()
F:Back()
assert(F.app=="media")
released()
launch("KekTok")
moving(1)
local last=stage()
F:Dock()
assert(F.mode=="dock" and not last:GetScript("OnUpdate"))
SlashCmdList.IPEEL("kektok")
check(1)
moving(1)
last=stage()
F:Off()
assert(F.mode=="off" and not last:IsVisible() and not last:GetScript("OnUpdate"))
SlashCmdList.IPEEL("wartalk")
check(1)
moving(1)

-- Parent visibility can change without the phone being closed. Exercise
-- keyboard focus through the shared binding, including its combat guard.
local beforeHide=frame(1)
UIParent:Hide()
spin(7)
UIParent:Show()
assert(frame(1)==beforeHide)
moving(1)
for i=1,F.pool.Button.used do
    Pingfist_FieldKey("NEXT")
    if F.pool.Button[F.current]==stage() then break end
end
assert(F.pool.Button[F.current]==stage(),"playback is unreachable from the keyboard")
Pingfist_FieldKey("USE")
paused()
combat=true
Pingfist_FieldKey("NEXT")
assert(not F.current)
combat=false
Pingfist_FieldKey("BACK")
assert(F.app=="media")

-- Explicit playback overrides reduced motion for one post only. Neither
-- advancing nor reopening the app can switch off the global preference.
P.db.reduce=true
launch("KekTok")
still()
local poster=frame(1)
spin(10)
assert(frame(1)==poster)
ui.press(stage())
moving(1)
assert(P.db.reduce)
stage():run("OnMouseWheel",-1)
check(2)
still()
ui.press(stage())
moving(2)
F:Back()
launch("KekTok")
check(2)
still()
assert(P.db.reduce)

-- Both floating control panels can change motion while a clip is on screen.
P:Config()
ui.press(P.config.switches.reduce)
moving(2)
ui.press(P.config.switches.reduce)
still()
P:ShowMixer()
ui.press(P.mixer.options.reduce)
moving(2)
spin(8)
ui.press(stage())
paused()
local pausedAt=frame(2)
ui.press(P.mixer.options.reduce)
still()
ui.press(P.mixer.options.reduce)
paused()
assert(frame(2)==pausedAt,"motion toggle moved a paused clip")
P.mixer:Hide()
spin(8)
ui.press(stage())
moving(2)
last=stage()
F:Dock()
assert(F.mode=="dock" and #ui.sends==0 and attempts==0 and not last:GetScript("OnUpdate"))

-- A quick settings tap must settle a partially faded screen immediately.
F:Open("settings")
advance(.02)
assert(F.fade and F.body:GetAlpha()<1)
ui.press(button(5,122))
assert(P.db.reduce and not F.fade and not F.slide and F.body:GetAlpha()==1)
F:Boot()
assert(F.cover:IsVisible() and not F.cover:GetScript("OnUpdate"))
assert(not F.cover.track:IsShown() and F.cover.mark:GetAlpha()==1)
advance(.6)
ui.press(F.cover)
assert(F.app=="home" and not F.cover:IsShown() and not F.fade)
print("KekTok passed. Seven 72-frame films, sixteen animated scenes, portraits, layers, reactions, overlays, motion, lifecycle and privacy.")
