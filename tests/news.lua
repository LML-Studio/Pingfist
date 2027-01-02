-- Exercise the real phone pool, frame guards, copy and TGA paths with no saved player data.
local ui=dofile("tests/alpha/wow.lua")
local api=getmetatable(UIParent).__index
if measure and measureHeight then
    function api:GetUnboundedStringWidth() return measure(self) end
    function api:GetStringHeight() return measureHeight(self) end
    function api:SetJustifyV(v) self.valign=v end
end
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
local function button(x,y)
    return find("Button",function(b) return b.point[4]==x and b.point[5]==-y end)
end
local function tap(x,y)
    local b=assert(button(x,y),"Button missing at "..x..","..y)
    ui.press(b)
end
local function checkLabel(value)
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
    for _,kind in ipairs({"Button","Image","Text"}) do
        local pool=F.pool[kind]
        for i=1,pool.used do
            local v=pool[i]
            assert(v.point[4]>=0 and v.point[4]+v.width<=376 and -v.point[5]>=0 and -v.point[5]+v.height<=640)
            if kind=="Button" then assert(v.height>=44 and v.width>=44 and v.fn) end
            if kind=="Button" then checkLabel(v.caption.text) end
            if kind=="Text" then checkLabel(v.text) end
        end
    end
end
local rows={news={},satire={}}
for _,row in ipairs(P.NewsEdition) do
    assert(not row.source)
    if rows[row.kind] then table.insert(rows[row.kind],row) end
end
assert(#rows.news==10 and #rows.satire==3 and P.NewsUpdated=="2027-01-01")
local ordered={384329,384328,384327,384325,384296,384321,384318,384317,384316,384297}
local cuts={"chili","haste","daggers","bounty","moose","venom","orb","comet","lock","tier"}
for i,row in ipairs(rows.news) do
    assert(row.id=="wowhead-"..ordered[i] and row.credit=="Wowhead" and row.art==cuts[i])
    assert(row.date==(i<=5 and "2026-12-22" or "2026-12-21"))
end
for i,row in ipairs(rows.satire) do
    assert(row.art==({"sheep","fish","chest"})[i] and not row.credit)
end
local function checkStory(row)
    local locale=P.uiLocale=="esMX" and "esES" or P.uiLocale
    local copy=row.translations[locale] or row
    assert(has(copy.title) and has(row.date) and has(table.concat(copy.body,"\n\n")),row.id.." "..locale)
    local ill=find("Image",function(o) return o.file==P.media.."News\\"..row.art..".tga" end)
    assert(ill and ill.width==352 and ill.height==176)
    assert(ill.tc[1]==0 and ill.tc[2]==1 and ill.tc[3]==0 and ill.tc[4]==1)
    assert(has(row.credit and "WoW Forever   /   Wowhead" or "Troll News"))
    assert(F.bar.title.text:find("/"..#rows[row.kind],1,true))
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
local function sectionTab()
    return assert(find("Button",function(b) return b.point[5]==-62 and b.point[4]>12 and b.point[4]<240 end))
end
local function stories(kind)
    local function status(slot)
        local y=({284,440,538})[slot]
        return assert(find("Text",function(t)
            return t.point[5]==-y and t.point[4]==(slot==1 and 241 or 12)
        end)).text
    end
    local unread=status(1)
    local read
    for i,row in ipairs(rows[kind]) do
        local slot=(i-1)%3+1
        local page=math.ceil(i/3)
        if i>1 and slot==1 then
            if page==2 then button(12,116):run("OnMouseWheel",-1) else tap(243,582) end
            if page==3 then
                local front=button(12,116)
                ui.cursor(280,300)
                front:run("OnMouseDown","LeftButton")
                ui.cursor(200,300)
                front:run("OnMouseUp","LeftButton")
                front:run("OnClick","LeftButton")
                assert(has("4 / 4") and status(1)==unread)
                tap(12,582)
                ui.press(sectionTab())
                assert(has("Troll News"))
                tap(12,62)
            end
            setTheme(page%2==0 and "Lake" or "Light")
            shot("Page"..page)
        end
        if kind=="news" then
            assert(has(page.." / 4"))
            if page==4 then
                assert(not button(243,582) and not button(12,376) and button(12,116).height==453)
                button(12,116):run("OnMouseWheel",-1)
                assert(has("4 / 4"))
            end
        else
            assert(not find("Text",function(t) return t.text:find("Wowhead",1,true) end))
        end
        assert(status(slot)==unread)
        local pic=assert(find("Image",function(t) return t.file==P.media.."News\\"..row.art..".tga" end))
        assert(pic.width==(slot==1 and 352 or 106) and pic.height==(slot==1 and 164 or 53))
        if i>1 and rows[kind][i].art=="fish" then
            local fish=assert(find("Image",function(t) return t.file==P.media.."News\\fish.tga" end))
            assert(fish.tc[1]<=.08 and fish.tc[2]>=.94,"Keep both the fish and its bait visible")
        end
        tap(12,({116,376,474})[slot])
        checkStory(row)
        shot(kind..i)
        tap(130,580)
        assert(not find("Image",function(t) return t.file==P.media.."News\\"..row.art..".tga" end))
        shot(kind.."-large"..(i==1 and "" or i))
        tap(130,580)
        F:Key("BACK")
        read=read or status(slot)
        assert(read~=unread and status(slot)==read)
        if i==1 then shot(kind.."-seen") end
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
end
for _,lang in ipairs(P.uiLanguages) do
    if not captureLocale or lang==captureLocale then
        useLanguage(lang)
        -- A new UI session starts with every story unread.
        load("Apps/News.lua")
        news()
        assert(F.bar.title.text:find(P.NewsUpdated,1,true))
        assert(sectionTab().caption.text=="Troll News")
        setTheme("Lake")
        shot("Front-dark")
        setTheme("Light")
        shot("Front")
        stories("news")
        ui.press(sectionTab())
        assert(has("Troll News") and button(12,62).caption.text=="WoW Forever")
        setTheme("Lake")
        shot("Satire")
        stories("satire")
        setTheme("Light")
        shot("Satire-light")
        ui.press(button(12,62))
        assert(has("4 / 4"))
        button(12,116):run("OnMouseWheel",1)
        assert(has("3 / 4"))
        F:Back()
        assert(F.app=="media")
    end
end
useLanguage("enUS")
load("Apps/News.lua")
news()
assert(has("Unread") and not has("Read"))
local stale=button(12,116)
stale:run("OnMouseDown","LeftButton")
F:Refresh()
stale:run("OnMouseUp","LeftButton")
stale:run("OnClick","LeftButton")
assert(button(12,116) and not button(130,580))
F:Key("NEXT")
assert(F.focusRing:IsShown())
for i=1,F.pool.Button.used do
    if F.pool.Button[F.current]==button(12,116) then break end
    F:Key("NEXT")
end
F:Key("USE")
checkStory(rows.news[1])
tap(252,580)
checkStory(rows.news[2])
F:Dock()
assert(F.mode=="dock")
F:Open("news")
checkStory(rows.news[2])
tap(12,580)
assert(button(12,116) and has("Read") and has("Unread"))
tap(12,474)
for i=4,10 do tap(252,580) checkStory(rows.news[i]) end
tap(252,580)
checkStory(rows.news[1])
tap(12,580)
assert(has("1 / 4") and not has("Unread"))
F:Back()
news()
assert(has("Read") and not has("Unread"))
F:Back()
assert(F.app=="media")

-- Synthetic partial install and local desk. Reinstall just this module in memory.
useLanguage(captureLocale or "enUS")
local bundled=P.NewsEdition
local function fixture(edition)
    P.NewsEdition=edition
    load("Apps/News.lua")
    F:Open("news")
end
fixture(nil)
assert(has("No stories in this edition.") or P.uiLocale~="enUS")
if P.uiLocale=="frFR" then assert(has("Aucun article dans cette édition.")) end
shot("Empty")
F:Back()
assert(F.app=="media")
local more={false,{},rows.news[1],rows.satire[1]}
for i=1,9 do
    more[#more+1]={kind="local",title="Copy "..i,art="press",date="2026-12-14",
        body={"A local story.","The second paragraph.",'"]; error("inert") --'}}
end
fixture(more)
tap(246,62)
assert(has("Copy 1"))
shot("Local")
tap(243,582)
assert(has("Copy 4"))
local first=button(12,116)
first:run("OnMouseWheel",-1)
assert(has("Copy 7") and not button(243,582))
first=button(12,116)
first:run("OnMouseDown","LeftButton")
ui.cursor(265,300)
first:run("OnMouseUp","LeftButton")
first:run("OnClick","LeftButton")
assert(has("Copy 4") and button(12,116))
tap(12,116)
assert(has("My page   /   Unverified") or P.uiLocale~="enUS")
if P.uiLocale=="frFR" then assert(has("Ma page   /   Non vérifié")) end
assert(has('A local story.\n\nThe second paragraph.\n\n"]; error("inert") --'))
shot("Local-story")
tap(252,580)
tap(252,580)
tap(252,580)
F:Back()
assert(has("Copy 7"))
tap(12,582)
assert(has("Copy 4"))
F:Back()
-- Both publication limits, including the wrap into a different index page.
fixture({more[5]})
tap(12,116)
assert(has("Copy 1") and not button(252,580))
F:Back()
F:Back()
local maximum={}
for i=1,48 do
    maximum[i]={kind="local",title="Issue "..i,date="2026-12-28",body={"First.","Second."},art="press"}
end
fixture(maximum)
for i=1,15 do tap(243,582) end
assert(has("16 / 16") and not button(243,582))
tap(12,474)
assert(has("Issue 48"))
tap(252,580)
assert(has("Issue 1"))
F:Back()
assert(has("1 / 16") and not button(12,582))
F:Back()
assert(F.app=="media" and #ui.sends==0)
P.NewsEdition=bundled
print("Daily Crit OK",#bundled,"articles",captureLocale or "all locales",installed and "manifest" or "direct")
