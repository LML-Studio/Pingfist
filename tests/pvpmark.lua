-- Lua 5.1, synthetic phone. No client or art-generation dependency.
local file=assert(io.open("iPeel/Media/Phone/stats.tga","rb"))
local tga=file:read("*a")
file:close()
assert(#tga==18+128*128*4 and tga:sub(1,18)==string.char(0,0,2)..string.rep("\0",9)
    ..string.char(128,0,128,0,32,8),"Expected uncompressed bottom-left BGRA")
for k=19,#tga,4 do
    local b,g,r,a=tga:byte(k,k+3)
    assert(a>=32 or b+g+r>0,"Black fringe in transparent corner")
end

local ui=dofile("tests/alpha/wow.lua")
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:gsub("\\","/"):match("^([%w/]+%.lua)")
    if name then assert(loadfile("iPeel/"..name))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F=P.Phone
local texture="Interface\\AddOns\\iPeel\\Media\\Phone\\stats.tga"
local function image(size)
    local found
    for _,f in ipairs(ui.frames) do
        if f.file==texture and f:IsVisible() and f.width==size then
            assert(not found and f.height==size and f:GetAlpha()==1)
            assert(f.blend=="BLEND" and table.concat(f.tc,",")=="0,1,0,1")
            assert(table.concat(f.tint,",")=="1,1,1")
            found=f
        end
    end
    return found
end
local function homeButton()
    local tile=assert(image(59),"Missing PvP Stats launcher")
    local found
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        local x,y=tile.point[4]-b.point[4],b.point[5]-tile.point[5]
        if b:IsVisible() and b:GetParent()==tile:GetParent() and x>=0 and y>=0
            and x+tile.width<=b.width and y+tile.height<=b.height then
            assert(not found,"Overlapping PvP Stats launchers")
            found=b
        end
    end
    assert(found,"Launcher has no button")
    return found
end

for i,locale in ipairs(P.uiLanguages) do
    P.db.language=locale
    P:InitLanguage()
    assert(P.uiLocale==locale)
    P.db.reduce=i%2==0
    F.db.theme=({"Lake","Dusk","Lagoon","Light"})[(i-1)%4+1]
    F:Home()
    ui.press(homeButton())
    assert(F.app=="stats" and F.bar.title:GetText()==P.L("PvP Stats"),locale)
end
F:Home()
F:RemoveNotes(function() return true end)
F:Notify("cheer","Fan","Nice save!","messages",true,{})
assert(image(50) and image(59))
F:Dock()
assert(image(80) and not image(59),"The dock only needs the cheer image")
F:Home()
F:Key("REPORT")
assert(F.app=="stats" and #ui.sends==0)
print("PASS PvP Stats texture, home tap in "..#P.uiLanguages.." locales, dock, cheer and REPORT key")
