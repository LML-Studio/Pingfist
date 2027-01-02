-- A successful SetTexture is not a rendered image. Simulate time between
-- assignment and readiness on each region, even when rebinding the same file.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
local set=api.SetTexture
-- Suppress a second OnHide if the parent already hid the screen. The shared
-- mock normally emits this event unconditionally on an explicit Hide.
local hide=api.Hide
function api:Hide()
    if not self:IsVisible() then self.shown=false else hide(self) end
end
local tracked,requests,blocked={},{},{}
local writes,polls,regions=0,0,0
local delay=.12
local secret={}
function issecretvalue(v) return v==secret end
local function identify(file)
    if type(file)~="string" then return end
    local clip,page=file:match("\\KekTok\\K(%d%d)_(%d%d)%.tga$")
    return tonumber(clip or file:match("\\WarTalk\\(%d%d)%.tga$")),tonumber(page)
end
local unsafe=false
function api:SetTexture(file)
    local clip=identify(file)
    if clip then
        if not tracked[self] then regions=regions+1 tracked[self]=true end
        if self:IsVisible() and self:GetAlpha()>0 then unsafe=true end
        writes=writes+1
        requests[file]=(requests[file] or 0)+1
        self.available=GetTime()+delay
        if blocked[file]=="reject" then return false end
    end
    set(self,file)
    return true
end
function api:IsObjectLoaded()
    if not tracked[self] then return true end
    polls=polls+1
    local reason=blocked[self.file]
    if reason=="error" then error("read unavailable") end
    if reason=="secret" then return secret end
    if reason=="nil" then return nil end
    return not reason and GetTime()>=self.available
end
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
local function button(x,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() and b.point[4]==x and -b.point[5]==y then return b end
    end
    error("missing button "..x.."/"..y)
end
local function tap(x,y) ui.press(button(x,y)) end
local function running() return button(0,54):GetScript("OnUpdate") end
local function progress()
    for i=1,F.pool.Image.used do
        local b=F.pool.Image[i]
        if b.point[4]==14 and -b.point[5]==626 and b.sublevel==3 then return b.width end
    end
    error("no progress fill")
end
local films={5,6,7,1,2,3,4}
local function page(n,i) return P.media..string.format("KekTok\\K%02d_%02d.tga",films[n],i) end
local function image(n,cold)
    assert(not unsafe and regions<=2,"rebound a visible image or grew the page pool")
    local seen
    for b in pairs(tracked) do
        if b.file then
            local clip,sheet=identify(b.file)
            assert((sheet and films[n]==clip or not sheet and not films[n] and clip==n-3)
                and b:GetParent()==F.body and b:GetDrawLayer()=="BACKGROUND","stale or raised background")
            if b:IsVisible() and b:GetAlpha()>0 then
                assert(not seen and not blocked[b.file] and GetTime()>=b.available,"unready or competing images")
                assert(b.width==376 and b.height>0 and b.height<=640)
                seen=b
                if sheet then
                    local l,r,t,bottom=unpack(b.tc)
                    assert((r-l)*1024==235 and t>=0 and bottom<=1 and t<bottom)
                end
            end
        end
    end
    if not seen then
        assert(cold,"lost the last ready image")
        local logo
        for i=1,F.pool.Image.used do
            local b=F.pool.Image[i]
            if b:IsVisible() and b.file==F.path.."wartalk.tga" and b.layer=="BACKGROUND" then logo=b end
        end
        assert(logo and logo:GetAlpha()==1,"no cold-load cover")
    end
    return seen
end
local function step(n,count,cold)
    for i=1,count do advance(.05) image(n,cold) end
end
local function settled(n)
    local b=image(n)
    local _,p=identify(b.file)
    local l,r,t,bottom=unpack(b.tc)
    assert(b.height==640 and b.point[5]==0 and (bottom-t)*1024==400)
    return (p-1)*8+(t*1024-56)/512*4+(l*1024-10)/256
end
local function idle()
    local changes,reads=writes,polls
    for i=1,20 do advance(.05) end
    assert(writes==changes and polls==reads,"inactive player requested textures")
end

-- Freeze a sheet for longer than a normal page. Every redraw should reuse the
-- presented texture and its UVs. Even reactions and comments must not bind page 1.
assert(writes==0,"requested films at login")
blocked[page(1,2)]=true
F:Open("wartalk")
assert(not image(1,true) and writes==1)
step(1,3,true)
assert(settled(1)==0 and requests[page(1,2)]==1,"next page not prefetched")
step(1,13)
local held,width=image(1),progress()
assert(settled(1)==7)
step(1,23)
assert(image(1)==held and progress()==width and settled(1)==7)
tap(306,280)
tap(306,352)
idle()
assert(image(1)==held and settled(1)==7)
F:Back()
tap(0,54)
idle()
assert(not running() and image(1)==held and writes==2)
tap(0,54)
for _,state in ipairs({"secret","error","nil"}) do
    blocked[page(1,2)]=state
    step(1,3)
    assert(settled(1)==7 and progress()==width and writes==2)
end
blocked[page(1,2)]=nil
step(1,1)
assert(image(1)~=held and settled(1)==8 and requests[page(1,3)]==1)
local active=image(1)
tap(306,424)
fire("PLAYER_LEAVING_WORLD")
step(1,1)
fire("PLAYER_ENTERING_WORLD")
assert(image(1)==active and settled(1)==8 and writes==3,"redraw rebound a film")

-- A long hitch can jump over the prefetched sheet. Wait for the exact target.
advance(2.5)
assert(image(1)==active and settled(1)==8 and requests[page(1,5)]==1)
blocked[page(1,6)]="reject"
step(1,3)
assert(settled(1)==38)
step(1,70)
assert(not running() and settled(1)==39 and requests[page(1,6)]==1,"no bounded failure recovery")
idle()
blocked[page(1,6)]=nil
tap(0,54)
step(1,7)
assert(running() and settled(1)>=40 and requests[page(1,6)]==2)

-- Hold through page 9 to 1. No wrap to an unready first cell, no spinning
-- behind UIParent, no stale closure allowed to disable a recycled button.
tap(306,562)
step(2,3,true)
step(2,100)
blocked[page(2,1)]=true
step(2,33)
assert(settled(2)==71 and requests[page(2,1)]==2)
UIParent:Hide()
idle()
UIParent:Show()
assert(settled(2)==71)
blocked[page(2,1)]=nil
step(2,1)
assert(settled(2)==0)
local stale,callback=button(0,54),running()
for i=3,8 do tap(306,562) assert(not image(i,true)) end
local fresh=running()
callback(stale,1)
assert(running()==fresh and not image(8,true))
tap(306,352)
step(8,4,true)
image(8)
idle()
F:Back()
assert(running())

-- Move far enough to exercise every actor backdrop, then sample a full loop
-- of each film. The startup and the single prefetch account for two writes.
for n=8,23 do
    if n>8 then step(n,4,true) end
    local count=writes
    step(n,130)
    assert(writes==count and running())
    tap(306,562)
end
for n=1,#films do
    local count=writes
    step(n,4,true)
    local seen={}
    for i=1,126 do
        step(n,1)
        seen[settled(n)]=true
    end
    for frame=0,71 do assert(seen[frame],"missing delayed frame "..n.."/"..frame) end
    assert(writes-count==10,"extra sheet bindings")
    tap(306,562)
end

-- Static posters request their own page only. A stalled read has a deadline.
P.db.reduce=true
F:RefreshMotion()
local count=writes
for n=#films,1,-1 do
    tap(306,508)
    assert(not running() and not image(n,true))
    step(n,4,true)
    local frame=settled(n)
    idle()
    if n==3 then assert(frame==48,"jump poster") else assert(frame>=32 and frame<=39,"middle poster") end
    assert(settled(n)==frame,"poster moved")
end
assert(writes-count==#films,"reduced motion loaded speculative sheets")
blocked[page(2,5)]=true
tap(306,562)
step(2,64,true)
idle()
assert(not image(2,true) and not running())
blocked[page(2,5)]=nil
tap(0,54)
step(2,6,true)
assert(running() and settled(2)>0 and P.db.reduce)
F:Dock()
idle()
for b in pairs(tracked) do assert(not b.file and not b:IsShown()) end

-- Leave while waiting for a poster and the parent is already hidden.
F:Open("wartalk")
assert(not image(2,true))
UIParent:Hide()
F:Off()
UIParent:Show()
idle()
for _,b in ipairs(F.pool.KekTok) do
    assert(not b.file and not b:IsShown() and not b:GetScript("OnUpdate"),"hidden exit leaked the loader")
end

-- No probe. The fallback can allow a short delay but cannot verify completion.
api.IsObjectLoaded=nil
delay=.15
P.db.reduce=false
F:Open("wartalk")
step(2,4,true)
local start=settled(2)
step(2,16)
assert(settled(2)~=start and running())
F:Off()
idle()
for b in pairs(tracked) do assert(not b.file and not b:IsShown()) end
assert(regions==2 and #ui.sends==0)
print("KekTok delayed loads passed. Two reusable regions, 23 clips, loop boundaries, stalled reads, reactions and cleanup.")
