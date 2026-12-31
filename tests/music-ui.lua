-- Simulated Forever phone with synthetic track metadata only. No audio files,
-- CVars, native controls or character data are read from a game installation.
local ui=dofile("tests/alpha/wow.lua")
local volume,writes=.40,0
local channel,channelWrites="0",0
local nativeStarts,nativeStops=0,0
function PlayMusic(path)
    assert(path:find("Interface\\AddOns\\iPeel\\Media\\Music\\",1,true)==1)
    nativeStarts=nativeStarts+1
    return true
end
function StopMusic() nativeStops=nativeStops+1 end
local play,started,stopped=PlaySoundFile,0,0
local failStop,failPlay=false,false
function PlaySoundFile(file,channel)
    if channel~="Music" then return play(file,channel) end
    if failPlay then return false end
    started=started+1
    return true,10000+started
end
function StopSound(handle)
    if handle>=10000 then
        if failStop then return false end
        stopped=stopped+1
    end
end
function GetCVar(key)
    if key=="Sound_MusicVolume" then return volume and tostring(volume) end
    if key=="Sound_EnableMusic" then return channel end
    return "1"
end
function SetCVar(key,value)
    if key=="Sound_EnableMusic" then
        assert(tonumber(value)==1)
        channel,channelWrites="1",channelWrites+1
        return
    end
    assert(key=="Sound_MusicVolume","unexpected shared setting")
    writes,volume=writes+1,tonumber(value)
end
local long=("Été 月曜"):rep(25)
for line in io.lines("iPeel/iPeel.toc") do
    local module=line:match("^(%w+%.lua)")
    if module=="LocalMusic.lua" then
        P.localMusic={
            {kind="Fanfare",title="Settings",artist="Cinder",album="Another Pull",file="Fanfare/a.ogg",duration=600},
            {kind="Fanfare",title="Play",artist="Delta",album="Another Pull",file="Fanfare/b.ogg",duration=3},
            {kind="Fanfare",title=long,artist=long,album=long,file="Fanfare/c.ogg",duration=4},
        }
    elseif module then assert(loadfile("iPeel/"..module))("iPeel",P) end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(4)
local F,M=P.Phone,P.music
assert(M:ChannelOff() and channelWrites==0 and writes==0)
channel="1"
fire("CVAR_UPDATE","Sound_EnableMusic")
assert(M and #M:Tracks()==6 and #M:Mix("Fanfare")==3)
local function find(x,y)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b:IsVisible() and b.point[4]==x and -b.point[5]==y then return b end
    end
end
local function control(x,y)
    return (assert(find(x,y),"missing visible control at "..x.."/"..y))
end
local function field(x,y)
    for i=1,F.pool.Text.used do
        local f=F.pool.Text[i]
        if f:IsVisible() and f.point[4]==x and -f.point[5]==y then return f:GetText() end
    end
end
local function bounds()
    if F.app~="music" then return end
    local rects={}
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        local x,y=b.point[4],-b.point[5]
        local w,h=b:GetWidth(),b:GetHeight()
        assert(b:IsVisible() and b.fn and b:GetParent()==F.body)
        assert(x>=0 and y>=0 and x+w<=376 and y+h<=640 and w>=39 and h>=39)
        for _,r in ipairs(rects) do
            assert(x>=r[3] or x+w<=r[1] or y>=r[4] or y+h<=r[2],"overlapping controls")
        end
        rects[i]={x,y,x+w,y+h}
    end
    for i=F.pool.Button.used+1,#F.pool.Button do assert(not F.pool.Button[i]:IsVisible()) end
    assert(F.pool.Image[1].layer=="BACKGROUND" and F.pool.Image[1].sublevel<0)
    for i=1,F.pool.Image.used do
        assert(not (F.pool.Image[i].file or ""):find("Chevron",1,true),"Unexpected arrow icon")
    end
end
local function tap(x,y)
    ui.press(control(x,y))
    bounds()
end
local function shot(name)
    if dumpPhone then dumpPhone("music-"..name,ui.frames,F) end
end
F:Open("media")
tap(198,236)
advance(.3)
assert(F.app=="music" and F.bar.title:GetText()=="SpotiFight" and not M:Prefs().enabled)
assert(field(25,459)=="Music off" and started==0)
shot("library-off")
local mixes={{12,177,"Boss","Pull First"},{192,177,"Dungeon","Rested XP"},
             {12,279,"Open World","Rested XP"},{192,279,"Fanfare","Settings"}}
for _,m in ipairs(mixes) do
    assert(field(m[1]+14,m[2]+37)==m[3])
    tap(m[1],m[2])
    assert(field(106,7)==m[3] and field(23,66)==m[4])
    assert(field(23,94):find(m[3],1,true),"Wrong ambient fallback label")
    F:Back()
end
assert(not M:Prefs().mixWithWoW and nativeStarts==0)
tap(192,386)
assert(field(106,7)=="Audio" and field(251,65)=="Off")
tap(12,65)
assert(M:Prefs().mixWithWoW and field(251,65)=="On" and writes==0 and started==0)
F:Back()
tap(12,386)
assert(field(106,7)=="Help" and field(22,59)=="Import music" and started==0)
for _,part in ipairs({"Close WoW","SpotiFight Studio","WAV, MP3, Ogg or MIDI","Chill, Battle, Dungeon or Fanfare",
    "Double-click Import","_forever_","confirm and relaunch WoW"}) do
    assert(field(22,90):find(part,1,true),"missing import instruction "..part)
end
assert(field(20,232)=="Boss" and field(115,232)=="Battle")
assert(field(200,232)=="Open World" and field(295,232)=="Chill")
assert(field(22,281):find("Dungeon uses Open World",1,true))
tap(12,11)
tap(317,7)
assert(field(106,7)=="Help")
tap(12,11)
F:Key("NEXT") F:Key("USE")
assert(field(106,7)=="Tracks" and field(85,394)=="1 / 2")
assert(field(222,196)=="0:05")
tap(12,63)
assert(started==0 and F.toast:IsVisible())
tap(283,63)
assert(#M:Queue()==1 and not M:Prefs().enabled)
tap(94,584)
tap(12,330)
assert(#M:Queue()==1 and started==0)
tap(283,63)
assert(field(12,178)=="Queue is empty")
F:Key("BACK")
assert(field(106,7)=="Tracks")
control(12,63):run("OnMouseWheel",-1)
assert(field(85,394)=="2 / 2" and field(23,66):match("%.%.%.$"))
local title=field(23,66):sub(1,-4)
assert(title==long:sub(1,#title) and not long:sub(#title+1):match("^[\128-\191]"))
control(12,63):run("OnEnter")
assert(GameTooltip:GetText():find(long,1,true)==1)
local hover=control(12,63)
tap(12,394)
assert(not GameTooltip:IsShown() and not hover:GetScript("OnHide"))
local swipe=control(12,63)
swipe:run("OnMouseDown","LeftButton")
ui.cursor(200,380)
swipe:run("OnMouseUp","LeftButton")
swipe:run("OnClick","LeftButton")
assert(field(85,394)=="2 / 2" and started==0)
tap(12,11)
tap(132,68)
assert(field(106,7)=="Artists")
tap(12,63)
assert(field(106,7)=="Cinder" and field(23,66)=="Settings")
local translate=P.L
P.L=function(key) return key=="Settings" and "Options" or translate(key) end
F:Refresh()
assert(field(23,66)=="Settings" and field(190,586)=="Options")
P.L=translate
F:Back() F:Back()
tap(252,68)
assert(field(26,66)=="Another Pull" and field(26,131)=="Another Pull")
assert(field(26,94)=="Cinder" and field(26,159)=="Delta")
tap(12,128)
assert(field(23,66)=="Play" and not find(12,128))
tap(188,584)
assert(not find(285,320) and not find(194,382) and writes==0)
for _,y in ipairs({99,141,183,225}) do tap(12,y) end
for _,key in ipairs({"Boss","Dungeon","OpenWorld","Fanfare"}) do assert(not M:Prefs()[key]) end
assert(started==0 and nativeStarts==0)
for _,y in ipairs({99,141,183,225}) do tap(12,y) end
tap(204,458)
assert(started==1 and M:State().track.kind=="Chill")
advance(3.2)
shot("settings")
tap(12,11)
assert(field(106,7)=="Another Pull" and field(23,66)=="Play")
tap(12,63)
assert(M:State().track.id==5 and started==2 and stopped==1)
tap(20,523)
assert(M:State().track.id==4 and field(235,452)=="0:00 / 10:00")
-- The live player opens over the exact album we were browsing. The two
-- artists share an album name, so the direct link must keep the artist.
tap(16,449)
assert(field(106,7)=="Now playing" and field(26,71)=="Settings")
assert(field(26,187)=="Cinder" and field(26,271)=="Another Pull")
assert(field(26,359)=="Rested XP" and #M:Queue()==0)
assert(field(26,394)=="Automatic  /  The Innkeepers")
tap(12,158)
assert(field(106,7)=="Cinder" and field(23,66)=="Settings" and not find(12,128))
F:Key("BACK")
tap(12,242)
assert(field(106,7)=="Another Pull" and field(23,66)=="Settings" and not find(12,128))
tap(12,11)
tap(265,82)
assert(#M:Queue()==1 and field(26,359)=="Settings" and M:State().track.id==4)
assert(field(26,394)=="Cinder")
shot("now-playing")
tap(12,326)
assert(field(106,7)=="Queue" and field(23,66)=="Settings")
tap(283,63)
F:Back()
assert(field(106,7)=="Now playing")
tap(16,449)
assert(field(106,7)=="Another Pull" and field(23,66)=="Play")
local gen=F.generation
advance(1.1)
assert(F.generation==gen and field(235,452)=="0:01 / 10:00")
tap(188,523)
assert(M:State().track.id==5)
tap(109,523)
assert(not M:State().track and M:State().mode=="stopped")
tap(109,523)
assert(M:State().track.kind=="Chill")
tap(0,584)
tap(192,279)
assert(field(106,7)=="Fanfare" and field(23,66)=="Settings" and not find(12,258))
for _=1,3 do tap(283,63) tap(283,128) end
assert(#M:Queue()==6)
tap(94,584)
advance(3.2)
shot("queue")
tap(303,394)
assert(field(85,394)=="2 / 2")
tap(283,63)
assert(#M:Queue()==5 and M:Queue()[5]==5)
tap(12,330)
assert(#M:Queue()==4 and M:State().track.id==4 and not find(12,394))
tap(12,63)
assert(#M:Queue()==3 and M:State().track.id==5)
tap(194,330)
assert(#M:Queue()==0)
tap(188,584)
tap(266,56)
assert(M:State().mode=="auto")
tap(285,320)
assert(field(98,320)=="40%  /  45%" and writes==0)
shot("volume-draft")
tap(12,382)
assert(not find(194,382) and writes==0)
tap(285,320)
volume=.35
tap(194,382)
assert(not find(194,382) and writes==0 and volume==.35)
tap(285,320)
tap(194,382)
assert(writes==1 and volume==.40 and not find(194,382))
tap(12,320)
tap(16,449)
assert(field(106,7)=="Now playing" and not find(194,382))
tap(12,11)
assert(field(106,7)=="Settings" and not find(194,382) and writes==1)
tap(12,320)
tap(282,584)
advance(3.1)
shot("help")
tap(188,584)
assert(not find(194,382))
tap(12,320)
fire("PLAYER_LEAVING_WORLD")
fire("PLAYER_ENTERING_WORLD")
assert(not find(194,382) and writes==1)
tap(12,320)
F:Interrupt()
tap(194,382)
assert(not find(194,382) and writes==1)
tap(12,320)
tap(261,523)
assert(not find(194,382) and not M:Prefs().enabled)
volume=nil
F:Refresh()
assert(field(19,292)=="Volume unavailable")
volume=.40
tap(204,458)
tap(12,320)
F:Open("media")
assert(F.pool.Image[1].layer=="ARTWORK" and F.pool.Image[1].sublevel==0)
tap(198,236)
assert(field(66,7)=="Library")
tap(188,584)
assert(not find(194,382) and writes==1)
tap(0,584)
local stale=control(109,523)
stale:run("OnMouseDown","LeftButton")
fire("PLAYER_REGEN_DISABLED")
stale:run("OnMouseUp","LeftButton") stale:run("OnClick","LeftButton")
assert(M:State().track.kind=="Battle" and field(24,452)=="Pull First")
shot("battle")
UIParent:Hide()
fire("PLAYER_REGEN_ENABLED")
assert(M:State().track.kind=="Fanfare")
UIParent:Show()
advance(.25)
assert(field(24,452)=="Settings")
F.db.theme,P.db.reduce="Light",true
F:Refresh()
tap(12,68)
shot("tracks-light")
failStop=true
tap(261,523)
assert(M:State().track and field(25,459)=="Cannot stop track")
failStop=false
tap(204,458)
assert(not M:State().track and not M:Prefs().enabled)
failPlay=true
tap(204,458)
assert(not M:State().track and field(24,453)=="Track unavailable")
failPlay=false
tap(109,523)
assert(M:State().track)
F:Back() F:Back()
assert(F.app=="media" and M:State().track and #ui.sends==0)
F:Off()
fire("PLAYER_REGEN_DISABLED")
assert(M:State().track.kind=="Battle" and not F.root:IsVisible())
M:SetEnabled(false)
for i=1,100 do assert(M:Enqueue(1)) end
F:Open("music")
tap(12,68)
tap(283,63)
assert(#M:Queue()==100 and field(25,459)=="Queue full" and not M:State().track)
tap(94,584)
tap(194,330)
assert(#M:Queue()==0 and field(25,459)=="Music off" and writes==1)

-- Muted is a shared setting and survives unrelated queue actions. Battle
-- alone can wait while out of combat without asking to enable another mix.
volume=0
fire("PLAYER_REGEN_ENABLED")
tap(204,458)
assert(field(24,453)=="Music is muted")
M:Enqueue(2)
assert(field(24,453)=="Music is muted" and writes==1)
M:Clear()
volume=.4
fire("CVAR_UPDATE","Sound_MusicVolume")
M:SetCategory("OpenWorld",false)
M:SetCategory("Dungeon",false)
M:SetCategory("Fanfare",false)
assert(field(24,453)=="Automatic music" and field(24,486)=="Boss")
assert(control(109,523).caption:GetText()=="Stop")
tap(109,523)
fire("PLAYER_REGEN_DISABLED")
assert(not M:State().track)
fire("PLAYER_REGEN_ENABLED")
M:SetCategory("Chill",true)
M:Enqueue(2)
tap(188,584)
assert(control(266,56).caption:GetText()=="Automatic")
assert(control(109,523).caption:GetText()=="Play queue")
assert(control(109,523).caption.fs<=16)
tap(266,56)
assert(M:State().track.kind=="Chill" and #M:Queue()==1)
tap(16,449)
assert(field(26,359)=="Pull First")
tap(12,158)
tap(188,523)
assert(field(106,7)=="The Innkeepers" and M:State().track.kind=="Battle")
tap(12,11)
assert(field(26,71)=="Pull First")
tap(109,523)
assert(field(106,7)=="Settings" and not find(16,449))
tap(109,523)
tap(16,449)
tap(261,523)
assert(field(106,7)=="Settings" and not M:Prefs().enabled and not find(16,449))
M:SetCategory("Chill",false)
M:SetCategory("Fanfare",true)
M:SetEnabled(true)
fire("PLAYER_REGEN_DISABLED")
fire("PLAYER_REGEN_ENABLED")
M:Enqueue(2)
tap(16,449)
assert(field(26,364)=="Play queue" and #M:Queue()==1 and not M:UpNext())
tap(12,326)
assert(field(23,66)=="Pull First")
M:SetEnabled(false)
M:Clear()
M:SetCategory("OpenWorld",true)
M:SetCategory("Dungeon",true)
tap(188,584)
tap(270,11)
assert(field(106,7)=="Audio" and field(251,65)=="On")
tap(12,65)
assert(not M:Prefs().mixWithWoW and nativeStarts==0)
tap(204,458)
assert(nativeStarts==1 and M:State().kind=="OpenWorld")
local world=IsInInstance
function IsInInstance() return true,"party" end
fire("ZONE_CHANGED_NEW_AREA")
assert(M:State().kind=="Dungeon" and field(24,481)=="The Innkeepers  /  Dungeon")
assert(nativeStarts==2 and nativeStops==1)
tap(285,320)
tap(12,65)
assert(M:Prefs().mixWithWoW and nativeStops==2 and not find(194,382) and writes==1)
assert(M:State().kind=="Dungeon")
F:Back()
assert(field(106,7)=="Settings")
tap(12,141)
assert(not M:State().track and not M:Prefs().Dungeon and M:Prefs().OpenWorld)
IsInInstance=world
fire("ZONE_CHANGED_NEW_AREA")
assert(M:State().kind=="OpenWorld" and M:State().track)
M:SetEnabled(false)
SMBHUD={modules={Music={Instance={IsPlaying=function() return true end}}}}
tap(204,458)
assert(field(24,453)=="SMBHUD is playing" and not M:State().track)
tap(285,320)
tap(194,382)
assert(writes==1 and not M:State().track)
SMBHUD=nil
M:SetEnabled(false)
-- Only the explicit review writes the shared switch. A separate volume
-- adjustment, navigation or a stale keyboard gesture cannot consent to it.
channel="0"
fire("CVAR_UPDATE","Sound_EnableMusic")
F:Open("music")
assert(field(25,459)=="Music off" and not find(254,460) and channelWrites==0)
tap(204,458)
assert(not M:State().track and field(24,453)=="WoW music is off")
assert(control(254,460).caption:GetText()=="Audio" and channelWrites==0)
shot("channel-off")
tap(254,460)
assert(field(106,7)=="Audio" and not find(254,460))
assert(control(12,192).caption:GetText()=="Enable WoW Music" and field(98,320)=="40%")
tap(285,320)
assert(find(194,382))
tap(12,192)
assert(not find(194,382) and not find(285,320) and not find(12,192))
assert(field(22,133):find("WoW and all addons",1,true) and field(24,284)=="40%")
assert(control(12,359).caption:GetText()=="Cancel" and control(194,359).caption:GetText()=="Apply")
shot("channel-review")
tap(12,359)
assert(not find(194,359) and field(98,320)=="40%" and channelWrites==0 and writes==1)
tap(12,192)
F:Back()
assert(field(66,7)=="Library" and not find(194,359))
tap(254,460)
assert(not find(194,359))
tap(12,192)
F:Interrupt()
tap(194,359)
assert(channelWrites==0 and not find(194,359))
tap(12,192)
volume=.35
tap(194,359)
assert(channelWrites==0 and field(98,320)=="35%" and writes==1)
tap(12,192)
channel="1"
fire("CVAR_UPDATE","Sound_EnableMusic")
assert(not find(194,359) and not find(194,382) and not find(12,192))
channel="0"
fire("CVAR_UPDATE","Sound_EnableMusic")
tap(12,192)
tap(194,359)
assert(channelWrites==1 and not M:ChannelOff() and not find(194,359) and not find(12,192))
assert(M:State().track and M:State().kind=="OpenWorld" and volume==.35 and writes==1)
F:Back()
assert(field(66,7)=="Library" and field(24,452)=="Rested XP")
tap(109,523)
channel="0"
fire("CVAR_UPDATE","Sound_EnableMusic")
tap(254,460)
tap(12,192)
tap(194,359)
assert(channelWrites==2 and writes==1 and M:State().mode=="stopped" and not M:State().track)
print("SpotiFight phone: explicit shared channel review, cancel, stale actions, level and Stop passed")
print("SpotiFight phone: four mixes, import routing, audio modes, ownership and dungeon fallback passed")
print("SpotiFight phone: browsing, queue, player, gestures, volume, error recovery and hidden playback passed")
