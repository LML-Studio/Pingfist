-- Synthetic per-character data and a separate mock Forever catalogue.
-- Drive the real phone via mouse handlers, including recycled controls.
local ui=dofile("tests/alpha/wow.lua")
for line in io.lines("iPeel/iPeel.toc") do
    local file=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if file then assert(loadfile("iPeel/"..file))("iPeel",P) end
end
local counters={{52,20},{105,12},{55,5},{51,2},{64179,12},{64176,6},{53,4},{49,0},
    {1497,20},{1496,4},{64181,0},{1495,11},{64352,31}}
function GetCategoryNumAchievements(cat) return cat==153 and #counters or 0 end
function GetStatistic(_,i) return counters[i][2],false,counters[i][1] end
function GetPVPLifetimeStats() return 2814 end
function GetPVPYesterdayStats() return 79 end
C_MajorFactions={
    GetMajorFactionProgressionInfo=function()
        return {renownLevel=1,renownReputationEarned=335,renownLevelThreshold=900,
            currentWeekProgressiveMaxLevel=2,maxLevel=14}
    end,
    GetTotalReputationForRenownLevel=function(_,level) return level==1 and 750 or 1650 end,
}
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD",true,false)
advance(4)
local F,d=P.Phone,P:Dashboard()
for i,code in ipairs({"WSG","AB","DS","AV"}) do
    assert(d:Add({code=code,result=i==2 and 2 or 1,k=({0,6,nil,13})[i],d=i,
        hk=16+i,honor=180*i,seconds=680+i,rep=0,rp=93,ended=1800000000+i*1200},i<4))
end
local tabs={"Results","Rank","Trends","Maps"}
local screens,actions=0,0
local function failure(reason)
    return P.uiLocale.."/"..F.db.theme.." "..reason
end
local function has(key)
    local pool=F.pool.Text
    for i=1,pool.used do
        if pool[i]:IsVisible() and pool[i]:GetText()==P.L(key) then return true end
    end
end
local function contains(s)
    local pool=F.pool.Text
    for i=1,pool.used do
        if pool[i]:IsVisible() and pool[i]:GetText():find(s,1,true) then return true end
    end
end
local function button(key)
    local pool=F.pool.Button
    for i=1,pool.used do
        local b=pool[i]
        if b:IsVisible() and b.caption:GetText()==P.L(key) then return b end
    end
end
local function rect(o)
    return o.point[4],-o.point[5],o.width,o.height
end
local function inside(o,w,h)
    local x,y,a,b=rect(o)
    assert(x>=0 and y>=0 and a>0 and b>0 and x+a<=w+.01 and y+b<=h+.01,
        failure("outside bounds "..o.kind.." "..(o.text or o.file or "")))
end
local function check(active)
    screens=screens+1
    assert(F.app=="stats" and F.mode=="awake" and F.bar.title:GetText()==P.L("PvP Stats"))
    local controls=F.pool.Button
    for _,name in ipairs({"Text","Button","Image","Box"}) do
        local pool=F.pool[name]
        for i=1,#pool do
            local v=pool[i]
            if i<=pool.used then
                assert(v:IsVisible() and v:GetParent()==F.body)
                inside(v,376,640)
            else assert(not v:IsVisible(),failure("stale "..name)) end
        end
    end
    for i=1,controls.used do
        local b=controls[i]
        local x,y,w,h=rect(b)
        assert(b:IsEnabled() and b.fn and w>=27 and h>=35)
        inside(b.caption,w,h)
        for j=1,i-1 do
            local u,v,a,c=rect(controls[j])
            assert(x+w<=u+.01 or u+a<=x+.01 or y+h<=v+.01 or v+c<=y+.01,
                failure("overlapping taps "..i.."/"..j))
        end
    end
    -- Each tab has its own icon. The active one also has an underline,
    -- so it can be recognized without comparing text colors.
    for _,key in ipairs(tabs) do
        local b=assert(button(key),failure(key))
        local x,y,w,h=rect(b)
        local icon,line=false,false
        for i=1,F.pool.Image.used do
            local t=F.pool.Image[i]
            local l,a,r,s=rect(t)
            if l>=x and a>=y and l+r<=x+w and a+s<=y+h then
                if t.file==P.media.."Stats\\"..key..".tga" then icon=true end
                if s<=4 and r>20 then line=true end
            end
        end
        assert(icon and line==(active==key),failure("tab state "..key))
    end
end
local function at(x,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        local l,t,w,h=rect(b)
        if x>=l and y>=t and x<l+w and y<t+h then return b end
    end
    error(failure("missing hit at "..x..","..y))
end
local function tap(key,y)
    local b=y and at(key,y) or button(key)
    assert(b,failure("missing control "..key))
    ui.press(b)
    actions=actions+1
end
local function swipe(x,y)
    local b=at(x,y)
    ui.cursor(300,220)
    b:run("OnMouseDown","LeftButton")
    ui.cursor(345,220)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    actions=actions+1
end
local function shot(name,locale,theme)
    if dumpPhone and P.uiLocale==locale and F.db.theme==theme then
        dumpPhone("controls-"..name,ui.frames,F)
    end
end
for _,locale in ipairs(P.uiLanguages) do
    P.db.language=locale
    P:InitLanguage()
    assert(P.uiLocale==locale)
    for _,theme in ipairs({"Lake","Light"}) do
        F.db.theme=theme
        P.db.reduce=theme=="Light"
        F:Open("stats")
        advance(.6)
        check("Results")
        assert(button("Forever") and has(P.L("%s played"):format(41)))
        shot("fr-native","frFR","Lake")
        tap("Forever")
        check("Results")
        assert(button("Session") and not button("Open full PvP report"))
        shot("ru-sources","ruRU","Light")
        F:Back()
        assert(button("Open full PvP report"))
        tap("Forever")
        tap("iPeel")
        check("Results")
        assert(has(P.L("%s played"):format(4)) and has(P.L("%s W"):format(3)))
        shot("de-results","deDE","Light")
        swipe(50,130)
        assert(has("Loss rate") and has("25.0%"))
        tap(50,130)
        assert(has("Win rate") and has("75.0%"))
        swipe(120,260)
        assert(has("Duration") and has("Honor/h"))
        tap(120,260)
        assert(has("Deaths"))
        tap("All")
        check("Results")
        assert(has("Select a battleground") and not has("Deaths"))
        shot("es-fields","esMX","Lake")
        tap("Back")
        assert(has("Deaths") and not button("Back"))
        tap(205,200)
        check("Trends")
        assert(has("Loss (draw)") and has(P.mapNames.AB))
        for _,key in ipairs({"Deaths","Honor","Rep","RP","K.O."}) do
            tap(key)
            check("Trends")
            assert(has(key) and has("Loss (draw)"))
        end
        tap(240,210)
        assert(has("?") and has(P.mapNames.DS) and has("N/A"))
        shot("fr-trends","frFR","Light")
        tap("iPeel")
        check("Trends")
        assert(not button("Forever") and button("Session") and has("Forever provides totals only."))
        tap("Session")
        assert(has(P.mapNames.AV) and has(P.L("%s of %s"):format("1-1",1)))
        tap("All")
        tap("DS")
        check("Trends")
        assert(has("No matches in this view") and button("View Forever totals"))
        tap("View Forever totals")
        assert(button("DS") and button("Forever") and has(P.L("%s played"):format(12)))
        tap("Trends")
        assert(button("iPeel") and has("No readings for this metric yet."))
        tap("Maps")
        check("Maps")
        assert(button("Forever") and has("Flags captured") and has("31"))
        shot("ko-maps","koKR","Light")
        for i,code in ipairs(P.order) do
            tap(52,91+79*(i-1))
            check("Maps")
            assert(button(code))
            for _,key in ipairs(P.objectiveLabels[code]) do assert(has(key),failure(key)) end
        end
        tap(52,328)
        assert(button("All"))
        tap("Forever")
        tap("Rank")
        check("Rank")
        assert(not button("Forever") and not button("Back") and button("Compare rank scenarios"))
        assert(contains(P.L("1 measured game")) and has("335 / 900 "..P.L("RP")))
        assert(contains("93.0 "..P.L("RP")) and contains("1085 "..P.L("RP")))
        shot("pt-rank","ptBR","Lake")
        tap("Compare rank scenarios")
        check("Rank")
        assert(has("Estimated BGs by win rate"))
        shot("zh-scenarios","zhTW","Lake")
        F:Back()
        assert(button("Compare rank scenarios"))
        tap("Compare rank scenarios")
        tap(37,322)
        assert(button("AB") and has("Finish a full match for session pace"))
        tap("AB")
        tap("All")
        tap("Results")
        check("Results")
        assert(button("Forever") and button("Open full PvP report"))
        -- A stale release after a redraw cannot activate a reused target.
        local old=button("Trends")
        old:run("OnMouseDown","LeftButton")
        F:Refresh()
        old:run("OnMouseUp","LeftButton")
        old:run("OnClick","LeftButton")
        check("Results")
        F:Back()
        assert(F.app=="home")
    end
end
-- A single map is never a four-field total. Its title and the missing
-- values in compound labels must use the current display language too.
counters={{52,20},{105,12}}
P.db.language="frFR"
P:InitLanguage()
F:Open("stats")
fire("CRITERIA_UPDATE")
advance(1)
check("Results")
assert(has("Goulet des Chanteguerres") and not contains("Warsong Gulch"))
tap(160,418)
assert(contains("Forever   /   Goulet des Chanteguerres"))
tap(160,418)
tap("Maps")
check("Maps")
assert(has(P.L("N/A").." "..P.L("K.O.")) and not contains("N/A"))
assert(d:Stats().n==4 and d:Stats(nil,true).n==1 and #ui.sends==0)
print("PASS PvP Stats controls, "..#P.uiLanguages.." locales x 2 themes, "..screens..
    " layout checks, "..actions.." taps and swipes, source isolation, no sends")
