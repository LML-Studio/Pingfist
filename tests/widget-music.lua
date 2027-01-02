-- Exercise the real Home renderer with disposable metadata and no sound.
assert(_VERSION=="Lua 5.1")
local actions={"Previous","Play","Pause","Next"}
local long=("Été 月曜 "):rep(30)
local function session(locale,theme,enabled,missing)
    local env=setmetatable({},{__index=_G})
    env._G=env
    local function load(path,...) return setfenv(assert(loadfile(path)),env)(...) end
    local ui=load("tests/alpha/wow.lua")
    if measure then
        local api=getmetatable(env.UIParent).__index
        function api:GetUnboundedStringWidth() return measure(self) end
        function api:GetStringHeight() return measureHeight(self) end
    end
    local p=env.P
    local s={ui=ui,env=env,starts=0,stops=0,writes=0,level=".38"}
    function env.GetLocale() return locale end
    function env.GetCVar(key) return key=="Sound_MusicVolume" and s.level or "1" end
    function env.SetCVar() s.writes=s.writes+1 end
    function env.PlayMusic(path)
        assert(not s.stream,"overlapping streams")
        s.starts=s.starts+1
        if s.refuse then return false end
        s.stream=path
        if not s.void then return true end
    end
    function env.StopMusic()
        assert(s.stream,"stop without a stream")
        s.stops=s.stops+1
        s.stream=nil
    end
    env.PingfistDB={language=locale,phone={theme=theme,audio=0,startup=false},reduce=true,
        music={enabled=enabled,mixWithWoW=false}}
    for line in io.lines("iPeel/iPeel.toc") do
        local file=line:match("^(%w+%.lua)")
        if file=="LocalMusic.lua" then
            p.localMusic={}
            for i,title in ipairs({"Settings",long}) do
                p.localMusic[i]={kind="OpenWorld",title=title,artist="Test",album="Fixture",
                    file="OpenWorld/"..i..".ogg",duration=20}
            end
        elseif file=="LocalPhotos.lua" then p.localPhotos={}
        elseif file and not (missing and file=="Music.lua") then load("iPeel/"..file,"iPeel",p) end
    end
    env.fire("PLAYER_LOGIN")
    env.fire("PLAYER_ENTERING_WORLD",true,false)
    local f,m=p.Phone,p.music
    f:Home()
    function s:shot(name)
        if dumpPhone then dumpPhone(locale.."-"..theme.."-"..name,ui.frames,f) end
    end
    function s:check()
        assert(self.writes==0 and #ui.sends==0 and #ui.audio==0,"unexpected CVar edit, chat or sound")
    end
    function s:key(button)
        f:Blur()
        for i=1,f.pool.Button.used do
            f:Key("NEXT")
            if f.pool.Button[f.current]==button then
                assert(f.focusRing:IsVisible())
                return f:Key("USE")
            end
        end
        error("unreachable widget action")
    end
    return s,f,m,ui,env,p
end

local function geometry(f,ui,e,p)
    local view=f.homeData.music
    local x,y=view.open.point[4]-6,-view.open.point[5]-4
    local last
    for _,key in ipairs({"open","Previous","Play","Pause","Next"}) do
        local b=view[key]
        local left,top,w,h=b.point[4],-b.point[5],b:GetWidth(),b:GetHeight()
        assert(b:IsVisible() and b:GetParent()==f.body and b.fn and b.swipe)
        assert(x==6 and y==10 and left>=x and top>=y and left+w<=x+364 and top+h<=y+152 and h>=40 and w>=40)
        if key~="open" then
            assert(w==56 and h==56 and b.face:IsVisible() and b.caption:GetText()=="")
            assert(b.face.file==f.path..(key=="Pause" and "Dot" or "sf"..key)..".tga")
            assert(not last or left>=last)
            last=left+w
        end
        for i=1,f.pool.Button.used do
            local other=f.pool.Button[i]
            if other~=b and other:IsVisible() and other:GetParent()==f.body then
                local a,c=other.point[4],-other.point[5]
                assert(left+w<=a or top+h<=c or left>=a+other:GetWidth() or top>=c+other:GetHeight(),
                    "overlap at "..key.." with "..a.."/"..c)
            end
        end
        b:run("OnEnter")
        local label=key=="open" and "SpotiFight" or p.L(key)
        assert(e.GameTooltip:GetText():find(label,1,true)==1)
        b:run("OnLeave")
        assert(not e.GameTooltip:IsShown())
    end
    local bars=0
    for _,v in ipairs(ui.frames) do
        if v.kind=="Texture" and v:IsVisible() and v:GetParent()==view.Pause and v.layer=="ARTWORK" then
            assert(v:GetWidth()==6 and v:GetHeight()==22)
            bars=bars+1
        end
    end
    assert(bars==2)
    return view
end

for _,theme in ipairs({"Lake","Light"}) do
    for _,locale in ipairs({"enUS","enGB","frFR","esES","esMX","deDE","itIT","ptBR","ruRU","koKR","zhCN","zhTW"}) do
        local s,f,m,ui,e,p=session(locale,theme,true)
        local v=geometry(f,ui,e,p)
        local generation=f.generation
        assert(p.uiLocale==locale and m:State().pending and not v.Play:IsEnabled() and v.Pause:IsEnabled())
        assert(v.status:GetText()==p.L("Waiting for WoW") and s.starts==0)
        s:shot("waiting")
        e.fire("LOADING_SCREEN_DISABLED")
        e.advance(1.25)
        assert(m:State().track.id==4 and v.title:GetText()=="Settings" and not v.Play:IsEnabled())
        assert(v.status:GetText():find(p.L("Now playing"),1,true)==1)
        assert(f.generation==generation and s.starts==1)
        s:shot("active")
        ui.press(v.Next)
        assert(m:State().track.id==5 and v.title:GetText():sub(-3)=="..." and v.title:GetUnboundedStringWidth()<=v.width)
        v.open:run("OnEnter")
        assert(e.GameTooltip:GetText():find(long,1,true))
        v.open:run("OnLeave")
        s:shot("long")
        s:key(v.Previous)
        assert(not e.GameTooltip:IsShown(),"dismissed tooltip reopened on track change")
        assert(m:State().track.id==4)
        assert(m:Enqueue(2))
        s:key(v.Pause)
        assert(m:State().mode=="stopped" and m:Prefs().enabled and m:State().silenced)
        assert(v.status:GetText()==p.L("Paused") and v.Play:IsEnabled())
        assert(not v.Next:IsEnabled() and not v.Previous:IsEnabled() and not v.Pause:IsEnabled())
        s:shot("paused")
        local count=s.starts
        ui.press(v.Next)
        e.fire("PLAYER_REGEN_DISABLED")
        e.fire("PLAYER_REGEN_ENABLED")
        assert(count==s.starts and m:Queue()[1]==2)
        s:key(v.Play)
        assert(m:State().mode=="auto" and m:Queue()[1]==2)
        s:key(v.Next)
        assert(v.title:GetText()=="Pull First" and m:State().mode=="manual" and #m:Queue()==0)
        e.advance(20)
        assert(m:State().mode=="auto" and v.title:GetText()=="Settings")
        v.open:run("OnEnter")
        s:key(v.open)
        assert(f.app=="music" and not f.homeData and not e.GameTooltip:IsShown())
        for i=1,f.pool.Image.used do assert(f.pool.Image[i]:GetParent()==f.body) end
        f:Back()
        assert(f.app=="home" and f.homeData.music and f.homeData.music~=v)
        assert(m:SetEnabled(false))
        s:check()
    end
end

do
    local s,f,m,ui,e,p=session("enUS","Lake",false)
    local v=f.homeData.music
    assert(v.status:GetText()=="Music off")
    s:shot("off")
    ui.press(v.Play)
    assert(f.app=="music" and not m:Prefs().enabled and s.starts==0)
    f:Back()
    v=f.homeData.music
    s.void=true
    assert(m:SetEnabled(true))
    assert(v.status:GetText():find("Playback requested",1,true) and v.Play:IsEnabled())
    local song=s.stream
    v.Play:run("OnEnter")
    assert(e.GameTooltip:GetText():find("Retry",1,true))
    s.void=false
    ui.press(v.Play)
    assert(song==s.stream and s.starts==2 and s.stops==1 and not e.GameTooltip:IsShown())
    -- A changed track invalidates even a press on a still-enabled action.
    v.Next:run("OnMouseDown","LeftButton")
    assert(m:Play(2))
    v.Next:run("OnMouseUp","LeftButton")
    v.Next:run("OnClick","LeftButton")
    assert(v.title:GetText()=="Pull First" and s.starts==3)
    s.level="0"
    e.fire("CVAR_UPDATE","Sound_MusicVolume")
    assert(v.status:GetText()=="Music is muted" and not v.Next:IsEnabled())
    s:shot("muted")
    ui.press(v.Play)
    assert(f.app=="music" and s.starts==3 and not s.stream)
    f:Back()
    s.level=".37"
    e.fire("CVAR_UPDATE","Sound_MusicVolume")
    v=f.homeData.music
    s.refuse=true
    ui.press(v.Play)
    assert(not m:State().track and v.status:GetText()=="Track unavailable")
    s.refuse,s.void=false,false
    ui.press(v.Play)
    assert(m:State().track and not v.Play:IsEnabled())
    e.fire("PLAYER_LEAVING_WORLD")
    e.fire("PLAYER_ENTERING_WORLD",false,false)
    e.advance(2)
    local resumed=f.homeData.music
    assert(m:State().track.id==5 and resumed.title:GetText():sub(-3)=="...")
    resumed.open:run("OnEnter")
    assert(e.GameTooltip:GetText():find(m:State().track.title,1,true))
    resumed.open:run("OnLeave")
    f:Dock()
    assert(f.mode=="dock" and geometry(f,ui,e,p).title:GetText()==resumed.title:GetText())
    ui.press(f.homeData.music.Pause)
    assert(f.mode=="dock" and m:State().mode=="stopped" and f.homeData.music.Play:IsEnabled())
    ui.press(f.homeData.music.Play)
    assert(f.mode=="dock" and m:State().track and f.homeData.music.Next:IsEnabled())
    ui.press(f.homeData.music.Next)
    assert(f.mode=="dock" and m:State().track)
    e.fire("PLAYER_REGEN_DISABLED")
    f:Home()
    assert(f.homeData.music.title:GetText()=="Pull First")
    f:Off()
    assert(not f.homeData and m:State().track)
    m:SetEnabled(false)
    s:check()
end

-- The full player exposes pending and void requests without a false clock.
do
    local s,f,m,ui,e=session("enUS","Light",true)
    local function at(kind,x,y)
        local pool=f.pool[kind]
        for i=1,pool.used do
            local item=pool[i]
            if item.point[4]==x and -item.point[5]==y then return item end
        end
    end
    ui.press(f.homeData.music.open)
    assert(at("Text",24,453):GetText()=="Waiting for WoW")
    local wait=at("Button",116,518)
    assert(not wait:IsEnabled() and wait.face.file==f.path.."sfPlay.tga")
    s:shot("waiting-full")
    ui.press(wait)
    assert(s.starts==0 and not at("Text",235,452))
    s.void=true
    e.advance(2)
    assert(at("Text",24,481):GetText()=="Playback requested" and not at("Text",235,452))
    local retry=at("Button",265,456)
    assert(retry.caption:GetText()=="Retry" and at("Button",16,449):GetWidth()<=249)
    s:shot("request")
    local song=s.stream
    s.void=false
    s:key(retry)
    assert(s.stream==song and s.starts==2 and s.stops==1 and at("Text",235,452))
    assert(not at("Button",265,456) and m:State().mode=="auto")
    s:shot("after-retry")
    f:Back()
    assert(m:SetCategory("OpenWorld",false))
    local view=f.homeData.music
    assert(view.status:GetText()=="Open World  /  Off")
    ui.press(view.Pause)
    assert(m:State().mode=="stopped")
    ui.press(view.Play)
    assert(f.app=="home" and m:State().mode=="auto" and not m:State().track)
    e.fire("PLAYER_REGEN_DISABLED")
    assert(m:State().kind=="Boss" and view.title:GetText()=="Pull First")
    s:shot("demo")
    s:check()
end
for _,key in ipairs(actions) do
    local s,f,m,ui,e=session("enUS","Light",true)
    e.advance(2)
    if key=="Play" then m:Stop() end
    local count=s.starts
    local b=f.homeData.music[key]
    assert(b:IsEnabled())
    ui.cursor(300,200)
    b:run("OnMouseDown","LeftButton")
    ui.cursor(196,200)
    b:run("OnMouseUp","LeftButton")
    b:run("OnClick","LeftButton")
    assert(f.app=="launchers" and not f.homeData and s.starts==count,"swipe became a music action")
    s:check()
end
do
    local s,f,m=session("enUS","Lake",false,true)
    assert(not m and not f.DrawMusicWidget and not f.apps.music and f.app=="home")
    s:check()
end
print("PASS Home music widget, 12 locales, two themes, raw titles, controls, loading, gestures and optional player")
