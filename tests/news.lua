-- Exercise the real phone pool, frame guards, copy and TGA paths with no saved player data.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
if measure and measureHeight then
    function api:GetUnboundedStringWidth() return measure(self) end
    function api:GetStringHeight() return measureHeight(self) end
    function api:SetJustifyV(v) self.valign=v end
end
function api:SetClipsChildren(v) self.clips=v end
local stamp=date
function date(fmt,t) if fmt=="%H:%M" and not t then return "12:34" end return stamp(fmt,t) end
function GetLocale() return "enUS" end
PingfistDB={phone={theme="Light"},reduce=true}
local function load(name) assert(loadfile("iPeel/"..name))("iPeel",P) end
local installed=false
local foundNative=false
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:gsub("\\","/"):match("^([%w_/]+%.lua)%s*$")
    if name=="LocalMusic.lua" then P.localMusic={}
    elseif name=="LocalPhotos.lua" then P.localPhotos={}
    elseif name then
        if name=="Apps/Native.lua" then foundNative=true end
        if name=="Apps/NewsEdition.lua" then assert(foundNative) end
        if name=="Apps/News.lua" then installed=true assert(P.NewsEdition) end
        if name=="Main.lua" then assert(installed) end
        load(name)
    end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
local F=P.Phone
local function find(kind,test)
    local pool=F.pool[kind]
    for i=1,pool and pool.used or 0 do
        local obj=pool[i]
        if obj:IsVisible() and test(obj) then return obj end
    end
end
local function has(value)
    return find("Text",function(t) return t.text==value end)
end
local function control(label)
    return (assert(find("Button",function(b) return b.caption.text==label end),"Missing control "..label))
end
local function cards(expected)
    local p,items=F.pool.Button,{}
    for i=1,p.used do
        local b=p[i]
        if b.fn and b.messageReveal then
            local last=items[#items]
            assert(not last or last.messageY+last.messageH<=b.messageY)
            items[#items+1]=b
        end
    end
    assert(#items==expected and F.messageScroll)
    return items
end
local function surface()
    return assert(find("Button",function(b) return not b.fn and b.phoneMove end))
end
local function drag(b,dy,back)
    ui.cursor(180,310)
    b:run("OnMouseDown","LeftButton")
    ui.cursor(180,310+dy)
    b:run("OnUpdate",.016)
    if back then ui.cursor(180,310) end
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
end
local function followFinger()
    local b,pane=surface(),F.messageScroll
    pane:move(0,true)
    ui.cursor(180,310)
    b:run("OnMouseDown","LeftButton")
    local last=0
    for _,step in ipairs({10,20,30}) do
        ui.cursor(180,310+step)
        b:run("OnUpdate",.016)
        assert(pane.position>last and b:GetScript("OnUpdate"),"Drag stopped following the cursor")
        last=pane.position
    end
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    assert(pane.position==last and not b:GetScript("OnUpdate"))
end
local function checkLabel(value)
    if value:find("^Fiction   /   ") then return end
    for _,word in ipairs({"Satire","Fiction","Sátira","Ficción","Fiktion","Satira","Finzione","Ficção",
        "Сатира","Вымысел","讽刺","虚构","諷刺","虛構","풍자","창작","허구"}) do
        assert(not value:find(word,1,true),"Unwanted label "..word)
    end
    assert(not value:find("https?://"))
end
local function shot(name)
    if dumpPhone then dumpPhone(name,ui.frames,F) end
    if F.app~="news" then return end
    assert(find("Image",function(t) return t.file and t.file:find("News\\Mast.tga",1,true) end))
    assert(not F.bar.title.text:find("%d%s*/%s*%d"))
    for _,kind in ipairs({"Button","Image","Text"}) do
        local pool=F.pool[kind]
        for i=1,pool.used do
            local v=pool[i]
            local limit=v:GetParent()==F.body and 640 or v:GetParent():GetHeight()
            assert(v.point[4]>=0 and v.point[4]+v.width<=376 and -v.point[5]>=0 and -v.point[5]+v.height<=limit)
            if kind=="Button" then assert(v.height>=44 and v.width>=44 and (v.fn or v==surface())) end
            if kind=="Button" then checkLabel(v.caption.text) end
            if kind=="Text" then checkLabel(v.text) assert(not v.text:match("^%d+%s*/%s*%d+$")) end
        end
    end
end
local rows={news={},satire={}}
for _,row in ipairs(P.NewsEdition) do
    assert(not row.source)
    if rows[row.kind] then table.insert(rows[row.kind],row) end
end
assert(#rows.news==10 and #rows.satire==6 and P.NewsUpdated=="2027-01-02")
local ordered={384329,384328,384327,384325,384296,384321,384318,384317,384316,384297}
local cuts={"chili","haste","daggers","bounty","moose","venom","orb","comet","lock","tier"}
for i,row in ipairs(rows.news) do
    assert(row.id=="wowhead-"..ordered[i] and row.credit=="Wowhead" and row.art==cuts[i])
    assert(row.date==(i<=5 and "2026-12-22" or "2026-12-21"))
end
for i,row in ipairs(rows.satire) do
    assert(row.art==({"gate","forge","harbor","sheep","fish","chest"})[i] and not row.credit)
end
local function checkStory(row)
    local locale=P.uiLocale=="esMX" and "esES" or P.uiLocale
    local copy=row.translations[locale] or row
    assert(has(copy.title) and has(row.date),row.id.." "..locale)
    local ill=find("Image",function(o) return o.file==P.media.."News\\"..row.art..".tga" end)
    assert(ill and ill.width==352 and ill.height==176)
    assert(ill.tc[1]==0 and ill.tc[2]==1 and ill.tc[3]==0 and ill.tc[4]==1)
    assert(has(row.credit and "WoW Forever   /   Wowhead" or "Tavern Talk"))
    for _,line in ipairs(copy.body) do assert(has(line)) end
end
local function useLanguage(lang)
    P.db.language=lang
    P:InitLanguage()
    assert(P.uiLocale==lang)
end
local function setTheme(theme)
    F.db.theme=theme
    F:Refresh()
end
local function news()
    F:Open("news")
    assert(F.app=="news" and has("WoW Forever"))
end
local function stories(kind)
    for i,row in ipairs(rows[kind]) do
        local b=cards(#rows[kind])[i]
        b.messageReveal()
        local pos=F.messageScroll.position
        local ill=assert(find("Image",function(o) return o.file==P.media.."News\\"..row.art..".tga" end))
        assert(ill.width==(i==1 and 352 or 106) and ill.height==(i==1 and 176 or 53))
        if row.art=="fish" then assert(ill.tc[1]<=.08 and ill.tc[2]>=.94) end
        ui.press(b)
        checkStory(row)
        shot(kind..i)
        ui.press(F.pool.Button[3])
        assert(not find("Image",function(t) return t.file==P.media.."News\\"..row.art..".tga" end))
        shot(kind.."-large"..i)
        ui.press(F.pool.Button[3])
        F:Key("BACK")
        assert(F.messageScroll.position==pos)
    end
end
-- With the integrated folder, enter through the actual icon hit area.
F:Open("media")
local icon=find("Image",function(t) return t.file==P.media.."News\\Icon.tga" end)
do
    assert(icon and has("Daily Crit"))
    shot("Apps")
    local x,y=icon.point[4]+icon.width/2,-icon.point[5]+icon.height/2
    ui.press(assert(find("Button",function(b)
        return not b.folderDismiss and b.point[4]<=x and b.point[4]+b.width>x and -b.point[5]<=y and -b.point[5]+b.height>y
    end)))
    assert(F.app=="news")
    F:Back()
    SlashCmdList.PINGFIST("dailycrit")
    assert(F.app=="news")
    F:Back()
    SlashCmdList.PINGFIST("news")
    assert(F.app=="news")
    F:Back()
end
for _,lang in ipairs(P.uiLanguages) do
    if not captureLocale or lang==captureLocale then
        useLanguage(lang)
        -- A new UI session starts with every story unread.
        load("Apps/News.lua")
        news()
        assert(F.bar.title.text:find(P.NewsUpdated,1,true))
        assert(control("Tavern Talk").point[4]<control("Crime News").point[4])
        setTheme("Lake")
        shot("Front-dark")
        setTheme("Light")
        shot("Front")
        stories("news")
        local pos=F.messageScroll.position
        assert(pos>0)
        ui.press(control("Tavern Talk"))
        assert(has("Tavern Talk") and not has("Wowhead") and F.messageScroll.max>0)
        shot("Troll")
        stories("satire")
        ui.press(control("Crime News"))
        assert(has("Crime News") and has("Fiction   /   Warsong Gulch"))
        cards(5)
        shot("Fiction")
        ui.press(control("WoW Forever"))
        assert(F.messageScroll.position==pos)
        F:Back()
        assert(F.app=="media")
    end
end

useLanguage("enUS")
load("Apps/News.lua")
news()
assert(has("Unread") and not has("Read"))
local stale=cards(10)[1]
stale:run("OnMouseDown","LeftButton")
F:Refresh()
stale:run("OnMouseUp","LeftButton")
stale:run("OnClick","LeftButton")
local start=cards(10)[1]
local pane=F.messageScroll
start:run("OnMouseWheel",-1)
assert(pane.position==80 and pane.max>500)
drag(start,110)
assert(pane==F.messageScroll and pane.position>80)
drag(surface(),-60)
assert(pane==F.messageScroll and pane.position>0)
pane:move(0,true)
drag(start,120,true)
assert(pane==F.messageScroll,"A drag back to the origin must not open the article")
P.db.reduce=false
surface():run("OnMouseWheel",-2)
advance(.016)
assert(pane.position>0 and pane.position<160)
advance(.1)
assert(pane.position==160)
followFinger()
P.db.reduce=true
pane:move(0,true)
F:Key("PREV")
assert(F.focusRing:IsShown() and F.pool.Button[F.current]==cards(10)[10] and pane.position==pane.max)
F:Key("USE")
checkStory(rows.news[10])
ui.press(control("Next"))
checkStory(rows.news[1])
F:Dock()
assert(F.mode=="dock")
F:Open("news")
checkStory(rows.news[1])
ui.press(control("Headlines"))
assert(has("Read") and has("Unread") and F.messageScroll.position==0)
ui.press(cards(10)[1])
for i=2,6 do ui.press(control("Next")) end
F:Back()
local sixth=cards(10)[6]
assert(sixth.messageY+sixth.messageH<=F.messageScroll.position+F.messageScroll.height)
F:Back()
news()
assert(has("Read") and F.messageScroll.position==0)

-- The private desk shares the continuous reader and never executes its copy.
local bundled=P.NewsEdition
local function fixture(edition)
    P.NewsEdition=edition
    load("Apps/News.lua")
    F:Open("news")
end
fixture(nil)
assert(has("No stories in this edition."))
shot("Empty")
ui.press(control("Crime News"))
cards(5)
F:Back()
assert(F.app=="media")
local more={false,{},rows.news[1],rows.satire[1]}
for i=1,9 do
    more[#more+1]={kind="local",title="Copy "..i,art="press",date="2026-12-14",
        body={string.rep("Small type. ",8),string.rep("Long story. ",8),'"]; error("inert") --'}}
end
fixture(more)
assert(control("Crime News").point[4]<control("My page").point[4])
ui.press(control("My page"))
shot("Local")
local last=cards(9)[9]
last.messageReveal()
local pos=F.messageScroll.position
ui.press(last)
assert(has("My page   /   Unverified") and has('"]; error("inert") --'))
assert(F.messageScroll.max>0)
P.db.reduce=false
surface():run("OnMouseWheel",-1)
ui.press(control("Down"))
advance(.15)
assert(F.messageScroll.position==math.min(F.messageScroll.max,240))
P.db.reduce=true
ui.press(control("Up"))
assert(F.messageScroll.position==0)
followFinger()
drag(surface(),80)
assert(F.messageScroll.position>0)
shot("Local-story")
F:Back()
assert(F.messageScroll.position==pos)
F:Back()
fixture({more[5]})
ui.press(cards(1)[1])
assert(has("Copy 1") and not find("Button",function(b) return b.caption.text=="Next" end))
F:Back()
F:Back()
local maximum={}
for i=1,48 do
    maximum[i]={kind="local",title="Issue "..i,date="2026-12-28",body={"First.","Second."},art="press"}
end
fixture(maximum)
local tail=cards(48)[48]
tail.messageReveal()
ui.press(tail)
assert(has("Issue 48"))
ui.press(control("Next"))
assert(has("Issue 1"))
F:Back()
F:Back()

-- Real outcomes come only from this character. Missing counters stay absent.
P.NewsEdition=bundled
local d=P:Dashboard()
local practice=P:NewDashboard()
practice:Add({code="AV",result=1,k=100})
load("Apps/News.lua")
F:Open("news")
assert(has("WoW Forever"))
ui.press(control("Crime News"))
for i=1,5 do
    local b=cards(5)[i]
    b.messageReveal()
    ui.press(b)
    assert(find("Text",function(t) return t.text:find("Fiction   /   ",1,true) end))
    assert(not has("YOUR SCORECARD"))
    F:Back()
end
F:Back()
local row=d:Add({code="WSG",result=0,k=0,hk=45,d=0,honor=0,rp=0})
row.name,row.guid="PrivateFixture","HiddenGUID"
F:Open("news")
assert(has("Crime News") and has("Defeat   /   Warsong Gulch"))
ui.press(cards(5)[1])
assert(has("No killing blows, still a suspect") and has("0") and has("45"))
assert(not has("Reputation") and has("Rank points"))
assert(d:Amend(row,{code="WSG",result=1,k=34,d=2,rep=15,seconds=842,rpClipped=true},true))
advance(.3)
assert(has("Victory   /   Warsong Gulch") and has("34") and has("2") and has("15") and not has("Rank points"))
assert(has("Wanted for 34 KOs"))
assert(not find("Text",function(t) return t.text:find("PrivateFixture") or t.text:find("HiddenGUID") end))
ui.press(control("Larger text"))
local article=F.messageScroll
surface():run("OnMouseWheel",-1)
assert(article.position>0)
F:Dock()
F:Open("news")
assert(F.messageScroll.position==article.position)
ui.press(control("With art"))
d:Add({code="AB",result=2})
advance(.3)
assert(has("Victory   /   Warsong Gulch"),"An open report must stay on the same match")
F:Back()
ui.press(cards(5)[1])
assert(has("Draw   /   Arathi Basin") and has("No personal figures were recorded."))
F:Back()
F:Back()
-- Five cases stay distinct even on a repeated map with no completion dates.
for i=1,5 do d:Add({code="DS",result=1,k=2,d=0}) end
F:Open("news")
local art={}
for i=1,5 do
    local b=cards(5)[i]
    b.messageReveal()
    ui.press(b)
    local illustration=assert(find("Image",function(t) return t.file and t.file:find("DailyCrit\\",1,true) end))
    assert(not art[illustration.file])
    art[illustration.file]=true
    assert(has("Victory   /   Darkspear Islands") and not has("Fiction   /   Darkspear Islands"))
    F:Back()
end
F:Back()
-- Both an unavailable texture and a client without native child clipping
-- leave the section usable. A malformed newest row is never a headline.
api.SetClipsChildren=nil
local texture=api.SetTexture
function api:SetTexture(file)
    if file and file:find("DailyCrit\\",1,true) then return false end
    return texture(self,file)
end
local history=P.db.ledger.rows
history[#history+1]={code="PrivateFixture",result=1}
history[#history+1]={code="WSG",result=15}
F:Open("news")
local bottom=cards(5)[5]
assert(not bottom:IsVisible())
bottom.messageReveal()
ui.press(bottom)
assert(has("Victory   /   Darkspear Islands"))
assert(find("Image",function(t) return t.file==P.media.."News\\press.tga" end))
assert(not find("Text",function(t) return t.text:find("PrivateFixture") end))
F:Back()
F:Back()
assert(F.app=="media" and #ui.sends==0)
print("Daily Crit OK",#bundled,"bundled stories, five case files, scrolling, keyboard, private edition,",captureLocale or "all locales")
