-- SpotiFight borrows the phone's controls. Music.lua owns all playback.
local _,P=...
local F,M=P.Phone,P.music
local function L(key) return P.L(key=="Help" and "Music help" or key) end
local ink,card,raised,white,dim="101917","202C29","405A51","F8FFFA","C3D5CE"
local mint,sun="4DF790","FFDF58"
local mixes={
    {key="Chill",caption="Out of combat",color=mint,bars={10,21,32,20,12}},
    {key="Battle",caption="In combat",color="84D8FF",bars={23,39,18,33,23}},
    {key="Fanfare",caption="After combat",color=sun,bars={12,19,28,36,29}},
}
local catalog,tab,stack,draft,meter,dirty,expanded
local keys={}

-- Keep the equalizer and progress accents above the pooled card surfaces.
local function accent(x,y,w,h,color)
    local image=F:Image(x,y,w,h,F.path.."App.tga","ARTWORK",1)
    image:SetVertexColor(P.rgb(color))
    return image
end

-- Keep imported names out of translation lookup. Trim only at UTF-8 boundaries
-- after measuring in the chosen font, with full metadata available on hover.
local function fit(f,s,w,size)
    local font=P.PhoneTextFont(s,P.font)
    f:SetWordWrap(false)
    if not f:SetFont(font,size,"") then font=P.PhoneFont or P.font f:SetFont(font,size,"") end
    f:SetText(s)
    if not f.GetUnboundedStringWidth then return end
    local width=f:GetUnboundedStringWidth()
    if not width or width<=w then return end
    local n=math.max(15,math.floor(size*w/width))
    f:SetFont(font,n,"")
    if f:GetUnboundedStringWidth()<=w then return end
    local lo,hi=0,#s
    local function prefix(i)
        while i>0 and (s:byte(i+1) or 0)>=128 and s:byte(i+1)<192 do i=i-1 end
        f:SetText(s:sub(1,i).."...")
    end
    while lo<hi do
        local mid=math.ceil((lo+hi)/2)
        prefix(mid)
        if f:GetUnboundedStringWidth()<=w then lo=mid else hi=mid-1 end
    end
    prefix(lo)
end
local function metadata(x,y,w,h,s,size,color)
    local f=F:Text(x,y,w,h,"",size,color or white,nil,true)
    fit(f,s,w,size)
end
local function text(x,y,w,h,s,size,color,align)
    local f=F:Text(x,y,w,h,"",size,color or white,align,true)
    P.FitPhone(f,s,size,true,P.font)
    return f
end
local function copy(y,h,s,color)
    text(22,y,332,h,L(s),18,color or dim)
end
local function button(x,y,w,h,label,fn,bg,color,size,identity)
    local b=F:Button(x,y,w,h,"",function()
        if dirty then F:Refresh() else fn() end
    end,bg,color or white,nil,true)
    if label then P.FitPhone(b.caption,L(label),size or 19,true,P.font) end
    -- Preserve only an unchanged keyboard action across a playback refresh.
    -- Queue rows may move even when the next entry is the very same song.
    if identity~=false then
        keys[F.pool.Button.used]=x.."/"..y.."/"..(label or "").."/"..(identity or "")
    end
    return b
end
local function hideTip(self)
    if GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    -- Retire the temporary handler before the shell lends the button again.
    self:SetScript("OnHide",nil)
end
local function tip(b,s)
    b:SetScript("OnEnter",function(self)
        if not GameTooltip then return end
        self:SetScript("OnHide",hideTip)
        GameTooltip:SetOwner(self,"ANCHOR_TOP")
        GameTooltip:SetText(s,1,1,1,1,true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave",hideTip)
end
local function chevron(x,y,nextPage)
    local glyph=F:Icon("Chevron",x,y,20)
    glyph:SetVertexColor(P.rgb(dim))
    if nextPage then glyph:SetTexCoord(1,0,0,1) end
end
local function duration(seconds,total)
    if total then seconds=math.floor(seconds+.5) end
    return string.format("%d:%02d",math.floor(seconds/60),math.floor(seconds)%60)
end
local function indexTracks()
    local tracks=M:Tracks()
    local c={Tracks=tracks,Artists={},Albums={}}
    for _,mix in ipairs(mixes) do
        local rows={}
        for _,id in ipairs(M:Mix(mix.key)) do rows[#rows+1]=tracks[id] end
        c[mix.key]=rows
    end
    local artists,albums={},{}
    c.byArtist,c.byAlbum=artists,albums
    local function group(index,list,id,title,artist,t)
        if not index[id] then
            local row={title=title,artist=artist,tracks={}}
            index[id],list[#list+1]=row,row
        end
        table.insert(index[id].tracks,t)
    end
    for _,t in ipairs(tracks) do
        group(artists,c.Artists,t.artist,t.artist,nil,t)
        group(albums,c.Albums,t.artist.."\0"..t.album,t.album,t.artist,t)
    end
    local function byTitle(a,b)
        local x,y=a.title:lower(),b.title:lower()
        if x==y then return (a.artist or "")<(b.artist or "") end
        return x<y
    end
    table.sort(c.Artists,byTitle)
    table.sort(c.Albums,byTitle)
    catalog=c
end

-- Library remembers its place under Queue, Settings and Help. A second tap
-- on Library jumps to its root. Only the outermost Back returns to Media.
function F:EnterMusic()
    tab,stack,draft,meter,expanded="Library",{},nil,nil,nil
end
local function navigate(name)
    if not expanded and tab=="Library" and name=="Library" then stack={} end
    tab,draft,expanded=name,nil,nil
    F:Refresh()
end
local function browse(title,rows)
    stack[#stack+1]={title=title,rows=rows,page=1}
    F:Refresh()
end
local function back()
    if expanded then
        if expanded.child then expanded.child=nil else expanded=nil end
        F:Refresh()
    elseif tab~="Library" then navigate("Library")
    elseif #stack>0 then table.remove(stack) F:Refresh()
    else F:Open("media") end
end
local function header(name,root)
    if root then
        F:Icon("music",12,9,45)
        text(66,7,238,48,name,32)
    else
        button(12,11,82,40,"Back",back,card,mint)
        metadata(106,7,255,48,name,28)
    end
end
local function library()
    header(L("Library"),true)
    for i,key in ipairs({"Tracks","Artists","Albums"}) do
        local x=12+(i-1)*120
        F:Box(x,68,112,76,card)
        text(x+4,71,104,36,tostring(#catalog[key]),27,mint,"CENTER")
        text(x+4,106,104,29,L(key),20,white,"CENTER")
        button(x,68,112,76,nil,function() browse(L(key),catalog[key]) end,false)
    end
    text(17,155,342,36,L("Automatic music"),25)
    for i,mix in ipairs(mixes) do
        local y=201+(i-1)*80
        local tracks=catalog[mix.key]
        F:Box(12,y,352,70,card)
        for j,h in ipairs(mix.bars) do
            accent(17+j*8,y+35-h/2,5,h,mix.color)
        end
        text(78,y+6,185,30,L(mix.key),23,mix.color)
        text(78,y+36,201,25,L(mix.caption),18,dim)
        text(268,y+13,51,44,tostring(#tracks),22,white,"RIGHT")
        chevron(331,y+25,true)
        button(12,y,352,70,nil,function() browse(L(mix.key),tracks) end,false)
    end
    local dot=F:Icon("Dot",321,11,40)
    dot:SetVertexColor(P.rgb(mint))
    text(321,10,40,40,"?",27,ink,"CENTER")
    tip(button(317,7,48,48,nil,function() navigate("Help") end,false),L("Import music"))
end

local function play(track,index)
    if not M:Prefs().enabled then F:Toast(L("Turn on music to play a track."),nil,true)
    elseif index then M:PlayQueue(index)
    else M:Play(track.id) end
end
local function list(view,state)
    local queue=view.queue
    local rows=queue and M:Queue() or view.rows
    header(view.title)
    if #rows==0 then
        text(12,178,352,40,L(queue and "Queue is empty" or "No tracks"),25,white,"CENTER")
        if queue then text(12,218,352,43,L("Tap Add beside any track."),18,dim,"CENTER") end
        return
    end
    local count=queue and 4 or 5
    local pages=math.ceil(#rows/count)
    local page=math.min(view.page,pages)
    view.page=page
    local function move(d)
        local target=math.max(1,math.min(pages,page+d))
        if target~=page then view.page=target F:Refresh() end
    end
    local function scroll(b)
        b:EnableMouseWheel(true)
        b:SetScript("OnMouseWheel",function(_,d) if d~=0 then move(d<0 and 1 or -1) end end)
        F:Swipe(b,function(dx,dy)
            if math.abs(dy)>math.max(18,math.abs(dx)) then move(dy>0 and 1 or -1) end
        end)
    end
    local first=(page-1)*count+1
    for i=first,math.min(#rows,first+count-1) do
        local y=63+65*(i-first)
        local t=queue and catalog.Tracks[rows[i]] or rows[i]
        if t.tracks then
            F:Box(12,y,352,60,card)
            metadata(26,y+3,235,t.artist and 29 or 54,t.title,21)
            if t.artist then metadata(26,y+31,235,24,t.artist,17,dim) end
            text(268,y+8,51,44,tostring(#t.tracks),21,mint,"RIGHT")
            chevron(331,y+20,true)
            local b=button(12,y,352,60,nil,function() browse(t.title,t.tracks) end,false)
            tip(b,t.title..(t.artist and "\n"..t.artist or ""))
            scroll(b)
        else
            local current=state.track==t
            F:Box(12,y,265,60,current and "244B38" or card)
            metadata(23,y+3,198,29,t.title,21,current and mint or white)
            metadata(23,y+31,241,24,t.artist.."  /  "..L(t.kind),17,dim)
            text(222,y+3,45,29,duration(t.duration,true),16,dim,"RIGHT")
            local stable=not queue and t.id
            local b=button(12,y,265,60,nil,function() play(t,queue and i) end,false,nil,nil,stable)
            tip(b,t.title.."\n"..t.artist.."\n"..t.album.."\n"..L(t.kind))
            scroll(b)
            scroll(button(283,y,81,60,queue and "Remove" or "Add",function()
                if queue then M:Remove(i)
                elseif M:Enqueue(t.id) then F:Toast(L("Added to queue"),nil,true) end
            end,card,queue and white or mint,nil,stable))
        end
    end
    if pages>1 then
        local function arrow(x,d)
            F:Box(x,394,61,40,card)
            chevron(x+20,404,d>0)
            button(x,394,61,40,nil,function() move(d) end,false)
        end
        if page>1 then arrow(12,-1) end
        text(85,394,206,40,page.." / "..pages,18,dim,"CENTER")
        if page<pages then arrow(303,1) end
    end
    if queue then
        button(12,330,170,45,"Play queue",function() play(nil,1) end,card,mint,nil,false)
        button(194,330,170,45,"Clear queue",function() M:Clear() end,card,dim,nil,false)
    end
end

local function queuePage()
    return {title=L("Queue"),page=1,queue=true}
end
-- Keep the source tab and its exact library page under the expanded player.
-- Artist and album selections stay pinned while the live song changes.
local function nowPlaying(t)
    header(L("Now playing"))
    F:Box(12,65,352,83,"244B38")
    metadata(26,71,233,40,t.title,28)
    text(26,111,233,28,L(t.kind).."  /  "..duration(t.duration,true),18,mint)
    local add=button(265,82,87,49,"Add",function()
        if M:Enqueue(t.id) then F:Toast(L("Added to queue"),nil,true) end
    end,raised,mint,18,t.id)
    tip(add,t.title.."\n"..L("Add"))
    local function link(y,key,group)
        F:Box(12,y,352,74,card)
        text(26,y+6,284,24,L(key),17,dim)
        metadata(26,y+29,289,38,group.title,23)
        chevron(329,y+27,true)
        local b=button(12,y,352,74,nil,function()
            expanded.child={title=group.title,rows=group.tracks,page=1}
            F:Refresh()
        end,false,nil,nil,t.id)
        tip(b,group.title)
    end
    link(158,"Artist",catalog.byArtist[t.artist])
    link(242,"Album",catalog.byAlbum[t.artist.."\0"..t.album])
    local nextTrack,automatic=M:UpNext()
    F:Box(12,326,352,106,card)
    text(26,333,151,26,L("Up next"),18,mint)
    text(180,333,135,26,L("Queue").."  "..#M:Queue(),17,dim,"RIGHT")
    if nextTrack then
        metadata(26,359,289,35,nextTrack.title,23)
        local byline=automatic and L("Automatic").."  /  "..nextTrack.artist or nextTrack.artist
        metadata(26,394,289,29,byline,17,dim)
    else
        -- An automatic fanfare can end with Chill disabled and a nonempty
        -- manual queue. Keep that queue reachable without promising autoplay.
        local idle=#M:Queue()==0 and L("Queue is empty") or L("Play queue")
        text(26,364,289,52,idle,20,dim)
    end
    chevron(329,369,true)
    local b=button(12,326,352,106,nil,function()
        expanded.child=queuePage()
        F:Refresh()
    end,false)
    tip(b,L("Queue")..(nextTrack and "\n"..nextTrack.title or ""))
end

local function help()
    header(L("Help"))
    text(22,59,332,31,L("Import music"),23,mint)
    copy(90,136,"Close WoW. In SpotiFight Studio, drop WAV, MP3, Ogg or MIDI files into Chill, Battle or Fanfare. Double-click Import in that folder. Choose _forever_, confirm and relaunch WoW.")
    text(22,228,332,31,L("Play"),23,mint)
    copy(259,42,"Tap a track to play it. Add puts it in the queue.")
    copy(301,34,"Stop suspends automatic playback.")
    text(22,338,332,31,L("Automatic music"),23,mint)
    copy(369,66,"Fanfare plays once after combat. Chill follows if enabled.")
end

-- A draft never owns the shared Music channel. Re-read the actual volume at
-- confirmation so an old gesture cannot overwrite a change by another owner.
local function validDraft(value)
    return draft and draft.base==value and draft.gesture==F.gesture
end
local function volume(enabled)
    local value=M:Volume()
    if not enabled or not validDraft(value) then draft=nil end
    text(19,250,339,32,L("WoW music volume"),23)
    if not value then
        text(19,292,339,45,L("Volume unavailable"),19,sun)
        return
    end
    text(19,282,339,29,L("Shared with WoW and other addons."),18,sun)
    if not enabled then
        text(19,320,339,48,value.."%   /   "..L("Music off"),21,dim)
        return
    end
    local target=draft and draft.target or value
    local function adjust(delta)
        local n=math.max(0,math.min(100,target+delta))
        draft=n~=value and {base=value,target=n,gesture=F.gesture} or nil
        F:Refresh()
    end
    button(12,320,79,48,"-",function() adjust(-5) end,card,white,24)
    text(98,320,180,48,draft and (value.."% > "..target.."%") or value.."%",25,draft and sun or white,"CENTER")
    button(285,320,79,48,"+",function() adjust(5) end,card,white,24)
    if draft then
        button(12,382,170,48,"Cancel",function() draft=nil F:Refresh() end,card)
        button(194,382,170,48,"Apply",function()
            if not validDraft(M:Volume()) then
                draft=nil
                F:Refresh()
                F:Toast(L("Volume changed. Check it again."),nil,true)
                return
            end
            draft=nil
            M:SetVolume(target,true)
        end,mint,ink)
    end
end
local function settings(prefs,state)
    header(L("Settings"))
    text(18,57,243,37,L("Automatic music"),23)
    if prefs.enabled and state.mode~="auto" then
        button(266,56,98,39,"Automatic",function() M:Auto() end,raised,mint,17)
    end
    for i,mix in ipairs(mixes) do
        local y=99+(i-1)*48
        local on=prefs[mix.key]
        F:Box(12,y,352,43,card)
        text(23,y,90,43,L(mix.key),20,mix.color)
        text(116,y,164,43,L(mix.caption),17,dim)
        text(283,y,67,43,L(on and "On" or "Off"),19,on and mint or white,"RIGHT")
        button(12,y,352,43,nil,function() M:SetCategory(mix.key,not on) end,false)
    end
    volume(prefs.enabled)
end

-- Time updates stay local to the meter. Browsing, focus and pending clicks
-- are unaffected. The phone's existing clock sleeps this view when hidden.
local function progress(state)
    local track=state.track
    local seconds=math.max(0,math.min(track.duration,state.elapsed))
    meter.fill:SetWidth(math.max(1,324*seconds/track.duration))
    local time=duration(seconds).." / "..duration(track.duration,true)
    if meter.time:GetText()~=time then P.FitPhone(meter.time,time,17,true,P.font) end
end
-- A short loop may finish before the player can reach Stop from the
-- keyboard. Re-select the same action only. Never restore a mouse press.
local function repaint()
    local key,at=keys[F.current],F.selectedAt
    F:Refresh()
    if not key or not at or GetTime()-at>=8 or F:Read(InCombatLockdown) then return end
    for index,value in pairs(keys) do
        if key==value then
            F.current=index-1
            F:Key("NEXT")
            F.selectedAt=at
            return
        end
    end
end
F:Tick(function(self)
    if not self.active or self.app~="music" or self.mode~="awake"
        or not self.body:IsVisible() or self.cover:IsShown() then return end
    if dirty then repaint() return end
    if not meter or meter.generation~=self.generation then return end
    local state=M:State()
    if state.track==meter.track then progress(state) end
end)
local function player(prefs,state)
    local t=state.track
    F:Box(10,448,356,131,"203D31")
    if not prefs.enabled then
        local retry=t or state.error=="Cannot stop track"
        text(25,459,174,45,L(retry and "Cannot stop track" or state.error or "Music off"),25,state.error and sun or white)
        button(204,458,148,47,retry and "Stop" or "Turn on",function()
            if retry then M:Stop() else M:SetEnabled(true) end
        end,mint,ink,21)
        copy(510,60,"Once enabled, music continues when the phone closes.")
        return
    end
    local waiting=false
    if t then
        metadata(24,452,207,29,t.title,21)
        meter={generation=F.generation,track=t,time=text(235,452,96,29,"",17,white,"RIGHT")}
        if state.error then text(24,481,296,24,L(state.error),17,sun)
        else metadata(24,481,296,24,t.artist.."  /  "..L(t.kind),17,dim) end
        F:Box(26,510,324,4,"587868")
        meter.fill=accent(26,510,1,4,mint)
        progress(state)
        local close=expanded and not expanded.child
        chevron(335,468,not close)
        local b=button(16,449,344,69,nil,function()
            draft=nil
            if close then expanded=nil else expanded={} end
            F:Refresh()
        end,false)
        tip(b,L(close and "Back" or "Now playing").."\n"..t.title.."\n"..t.artist.."\n"..t.album)
    else
        local active={}
        for _,mix in ipairs(mixes) do
            if prefs[mix.key] then active[#active+1]=L(mix.key) end
        end
        local issue=state.error or M:IsMuted() and "Music is muted"
        waiting=not issue and state.mode=="auto" and #active>0
            and not prefs[state.combat and "Battle" or "Chill"]
        local hint
        if issue=="Music is muted" then
            hint=M:Volume()==0 and L("Settings").."  /  "..L("WoW music volume")
                or "WoW  /  "..L("Settings").."  /  "..L("Game sounds")
        elseif state.mode=="stopped" then hint=L("Stop suspends automatic playback.")
        elseif #active==0 then hint=L("Enable one or more mixes to follow combat.")
        else hint=table.concat(active,"  /  ") end
        text(24,453,326,33,L(issue or waiting and "Automatic music" or "Choose a track"),22,issue and sun or white)
        text(24,486,326,30,hint,17,dim)
    end
    button(20,523,83,45,"Previous",function() M:Previous() end,raised)
    local action=t and "Stop" or #M:Queue()>0 and "Play queue" or waiting and "Stop" or "Play"
    button(109,523,73,45,action,function()
        if action=="Stop" then M:Stop()
        elseif #M:Queue()>0 then M:PlayQueue()
        else M:Auto() end
    end,mint,ink,action=="Play queue" and 16 or 19)
    button(188,523,67,45,"Next",function() M:Next() end,raised)
    button(261,523,95,45,"Turn off",function() M:SetEnabled(false) end,raised)
end

local queue
F:Register("music",function(self)
    if not tab then self:EnterMusic() end
    if not catalog then indexTracks() end
    self:Title("SpotiFight",back,true)
    local base=self:Image(0,0,376,640,self.path.."App.tga","BACKGROUND",-2)
    base:SetVertexColor(P.rgb(ink))
    base:SetTexCoord(.2,.8,.2,.8)
    local state,prefs=M:State(),M:Prefs()
    meter,dirty,keys=nil,nil,{}
    if not prefs.enabled or not state.track then expanded=nil end
    if expanded and expanded.child then list(expanded.child,state)
    elseif expanded then nowPlaying(state.track)
    elseif tab=="Settings" then settings(prefs,state)
    elseif tab=="Help" then help()
    elseif tab=="Queue" then list(queue,state)
    elseif #stack>0 then list(stack[#stack],state)
    else library() end
    player(prefs,state)
    for i,key in ipairs({"Library","Queue","Settings","Help"}) do
        local x=(i-1)*94
        local selected=not expanded and key==tab or expanded and expanded.child and expanded.child.queue and key=="Queue"
        local label=L(key)
        if key=="Queue" and #M:Queue()>0 then label=label.." "..#M:Queue() end
        text(x+2,586,90,45,label,19,selected and mint or white,"CENTER")
        if selected then accent(x+26,632,42,3,mint) end
        button(x,584,94,54,nil,function()
            if key=="Queue" then queue=queuePage() end
            navigate(key)
        end,false)
    end
end)
M.onChange=function()
    if F.active and F.app=="music" and F.mode=="awake" then
        if F.body:IsVisible() and not F.cover:IsShown() then repaint()
        else dirty=true end
    end
end
local loading=CreateFrame("Frame")
loading:RegisterEvent("PLAYER_LEAVING_WORLD")
loading:SetScript("OnEvent",function()
    if not draft then return end
    draft=nil
    M.onChange()
end)
