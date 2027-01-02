-- Synthetic history only. Exercise the actual Trends page and its pooled layers.
local ui=dofile("tests/alpha/wow.lua")
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F=P.Phone
local d=P:Dashboard()
local function capture(name)
    if dumpPhone then dumpPhone(name,ui.frames,F) end
end
local function tap(label)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        if b:IsVisible() and b.caption:GetText()==label then ui.press(b) return end
    end
    error("Missing control: "..label)
end
local function has(value)
    local t=F.pool.Text
    for i=1,t.used do
        if t[i]:IsVisible() and t[i]:GetText()==value then return true end
    end
end
local function choose(current,target)
    tap(current)
    tap(target)
end
local function pick(x)
    local buttons=F.pool.Button
    for i=1,buttons.used do
        local b=buttons[i]
        local l,y=b.point[4],-b.point[5]
        if b:IsVisible() and l<=x and x<l+b.width and y<=210 and 210<y+b.height then
            ui.press(b)
            return
        end
    end
    error("No match under point")
end
local function plot(maxLabel,heights,zeros,missing)
    local t=F.pool.Text
    local bounds,unknown={},0
    for i=1,t.used do
        local label=t[i]
        if label.point[4]==7 and label.width==39 then
            bounds[#bounds+1]=label:GetText()
        end
        if label:GetText()=="?" then unknown=unknown+1 end
    end
    if maxLabel then assert(bounds[1]=="0" and bounds[#bounds]==maxLabel,table.concat(bounds,","))
    else assert(#bounds==0 and has("No readings for this metric yet.")) end
    local images=F.pool.Image
    local bars,marks,left={},0,-1
    local backing,contrast=false,false
    for i=1,images.used do
        local v=images[i]
        local x,y=v.point[4],-v.point[5]
        if v.file:find("Aurora.tga",1,true) then
            assert(v.layer=="BACKGROUND" and v.sublevel==-7)
            backing=true
        elseif v.layer=="BACKGROUND" and x<=196 and x+v.width>=353 and y<=64
            and y+v.height>=96 and v.sublevel>-7 and v:GetAlpha()>=.8 then
            contrast=true
        elseif v.file==F.path.."Row.tga" and v.layer=="ARTWORK" then
            assert(v:IsVisible() and v:GetAlpha()==1)
            if v.sublevel==1 then
                assert(x>left and x>=52 and x+v.width<=356 and y+v.height==267 and v.height>0)
                left=x
                bars[#bars+1]=v.height
            elseif v.sublevel==2 and y==266 and v.height==3 then marks=marks+1 end
        end
    end
    assert(backing and #bars==#heights and marks==zeros and unknown==missing)
    assert(contrast,"The W/L labels need dark backing in both themes")
    for i,h in ipairs(heights) do assert(bars[i]==h,"Unexpected plotted height at "..i) end
end

-- Victories are independent of the number of personal killing blows.
for i,k in ipairs({3,9,13,6}) do
    d:Add({code=({"WSG","AB","DS","WSG"})[i],result=i==1 and 0 or 1,k=k,d=i%3,
        hk=12+i,honor=250*i,rep=0,seconds=685+i*60,ended=1800000000+i*1200},true)
end
F:Open("stats")
advance(.5)
tap("Trends")
tap("K.O.")
assert(has("3 W") and has("1 L") and has("1-4 of 4"))
for _,scale in ipairs({.55,.714,1.1}) do
    F.db.scale=scale
    F:Place()
    F:Refresh()
    assert(math.abs(F.root:GetScale()-scale)<.001)
    plot("15",{27,80,116,54},0,0)
end
F.db.scale=.714
F:Place()
pick(242)
assert(has(P.mapNames.DS) and has("Win"))
capture("trends-four")
pick(90)
assert(has(P.mapNames.WSG) and has("Loss"))
tap("Honor")
plot("1000",{34,67,101,134},0,0)
tap("Rep")
assert(has(P.mapNames.WSG) and has("Loss"))
plot("1",{},4,0)
capture("trends-zero")
tap("RP")
plot(nil,{},0,4)
capture("trends-missing")
tap("K.O.")
choose("All","AB")
plot("10",{121},0,0)
choose("AB","All")
choose("iPeel","Session")
assert(has("No matches in this view"))

-- The session is a distinct source. An invalid value stays unknown.
for i,k in ipairs({0,-1,5,13}) do
    d:Add({code=({"AV","AB","DS","WSG"})[i],result=i==2 and 2 or 1,k=k,
        hk=20+i,honor=600+i*75,d=i,seconds=696+i*25,ended=1800000000+(i+4)*1200})
end
F:Refresh()
plot("15",{45,116},1,1)
pick(166)
assert(has("Loss (draw)") and has("N/A"))
capture("trends-zero-missing")
F.db.theme="Light"
F:Refresh()
capture("trends-light")
plot("15",{45,116},1,1)
choose("All","AB")
plot(nil,{},0,1)
choose("AB","AV")
plot("1",{},1,0)
choose("AV","All")
tap("Deaths")
plot("4",{34,67,101,134},0,0)
tap("K.O.")
choose("Session","iPeel")
plot("15",{27,80,116,54,45,116},1,1)
capture("trends-eight")
local row=d:Add({code="AV",result=1})
F:Refresh()
assert(has("2-9 of 9"))
tap("Older")
assert(has("1-1 of 9"))
plot("3",{134},0,0)
tap("Newer")
assert(has("2-9 of 9"))
assert(d:Amend(row,{code="AV",result=1,k=40}))
advance(1)
advance(1)
plot("40",{30,44,20,17,44,134},1,1)
assert(d:Stats().n==9 and d:Stats(nil,true).n==5 and #ui.sends==0)
print("PASS Trends, four matches, axis, metrics, zero vs missing, scales, source, map, paging, draw, late KO")
