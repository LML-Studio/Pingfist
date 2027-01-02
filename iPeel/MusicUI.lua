-- SpotiFight borrows the phone's controls. Music.lua owns all playback.
local _,P=...
local F,M=P.Phone,P.music
if not F or not M then return end
-- Keep the imported folder names literal, even in a translated client.
for key,row in pairs({
    ["Playback requested"]={"Lecture demandée","Reproducción solicitada","Запрос отправлен","Wiedergabe angefordert","已请求播放","재생 요청됨","Riproduzione richiesta","Reprodução solicitada","已要求播放"},
    ["Play starts a new track in the current mix."]={"Lire démarre un nouveau titre du mix actuel.","Reproducir inicia otra canción de la mezcla actual.","Кнопка «Слушать» запустит новый трек текущей подборки.","Abspielen startet einen neuen Titel aus dem aktuellen Mix.","播放会从当前歌单开始一首新曲目。","재생을 누르면 현재 목록에서 새 곡을 시작합니다.","Avvia fa partire un nuovo brano del mix attuale.","Tocar inicia outra faixa da seleção atual.","播放會從目前的歌單開始一首新曲目。"},
    ["Retry"]={"Réessayer","Reintentar","Повторить","Erneut versuchen","重试","다시 시도","Riprova","Tentar novamente","重試"},
    ["WoW music may still play."]={"La musique de WoW peut rester audible.","La música de WoW puede seguir sonando.","Музыка WoW может продолжать играть.","WoW-Musik kann weiterlaufen.","游戏音乐可能仍在播放。","WoW 음악이 계속 재생될 수 있습니다.","La musica di WoW potrebbe continuare.","A música do WoW pode continuar tocando.","遊戲音樂可能仍在播放。"},
    ["Try again to restore WoW music settings."]={"Réessaie pour rétablir la musique de WoW.","Vuelve a intentar restaurar la música de WoW.","Попробуйте снова вернуть настройки музыки WoW.","Versuche erneut, die WoW-Musik wiederherzustellen.","重试以恢复游戏音乐设置。","WoW 음악 설정을 다시 복원해 보세요.","Riprova a ripristinare la musica di WoW.","Tente restaurar a música do WoW novamente.","重試以還原遊戲音樂設定。"},
    ["Boss"]={"Boss","Jefe","Босс","Boss","首领","우두머리","Boss","Chefe","首領"},
    ["Dungeon"]={"Donjon","Mazmorra","Подземелье","Dungeon","地下城","던전","Spedizione","Masmorra","地城"},
    ["Open World"]={"Monde ouvert","Mundo abierto","Открытый мир","Offene Welt","野外","야외","Mondo aperto","Mundo aberto","野外"},
    ["In an instance"]={"En instance","En instancia","В инстансе","In Instanzen","副本中","인스턴스 안","In istanza","Em instâncias","副本內"},
    ["Mix with WoW"]={"Mixer avec WoW","Mezclar con WoW","Смешивать с WoW","Mit WoW mischen","混合魔兽音乐","WoW와 함께 재생","Combina con WoW","Misturar com WoW","與魔獸音樂混音"},
    ["WoW music is off"]={"Musique WoW coupée","Música de WoW apagada","Музыка WoW выкл.","WoW-Musik ist aus","WoW 音乐已关闭","WoW 음악 꺼짐","Musica WoW spenta","Música do WoW desligada","WoW 音樂已關閉"},
    ["Playback stopped"]={"Lecture arrêtée","Reproducción detenida","Воспроизведение остановлено","Wiedergabe gestoppt","播放已停止","재생 중지됨","Riproduzione interrotta","Reprodução interrompida","播放已停止"},
    ["Turn off SpotiFight to restore WoW music settings."]={"Désactive SpotiFight pour rétablir les réglages de musique de WoW.","Desactiva SpotiFight para restaurar los ajustes de música de WoW.","Отключите SpotiFight, чтобы вернуть настройки музыки WoW.","Schalte SpotiFight aus, um die Musikeinstellungen von WoW wiederherzustellen.","关闭 SpotiFight 可恢复游戏音乐设置。","SpotiFight를 끄면 WoW 음악 설정이 복원됩니다.","Disattiva SpotiFight per ripristinare le impostazioni musicali di WoW.","Desative o SpotiFight para restaurar os ajustes de música do WoW.","關閉 SpotiFight 可還原遊戲音樂設定。"},
    ["Enable WoW Music"]={"Activer la musique de WoW","Activar la música de WoW","Включить музыку WoW","WoW-Musik aktivieren","开启 WoW 音乐","WoW 음악 켜기","Attiva la musica di WoW","Ativar música do WoW","開啟 WoW 音樂"},
    ["This turns on music for WoW and all addons. Your volume stays the same."]={"La musique sera activée pour WoW et tous les addons. Le volume restera inchangé.","Se activará la música de WoW y de todos los addons. El volumen no cambiará.","Музыка включится для WoW и всех аддонов. Громкость не изменится.","Aktiviert die Musik für WoW und alle Addons. Die Lautstärke bleibt gleich.","这会为游戏和所有插件开启音乐，音量保持不变。","WoW와 모든 애드온의 음악을 켭니다. 음량은 바뀌지 않습니다.","La musica si attiverà per WoW e tutti gli addon. Il volume non cambierà.","A música será ativada para o WoW e todos os addons. O volume não mudará.","這會為遊戲和所有插件開啟音樂，音量保持不變。"},
    ["SMBHUD is playing"]={"SMBHUD joue déjà","SMBHUD está sonando","Уже играет SMBHUD","SMBHUD spielt bereits","SMBHUD 正在播放","SMBHUD 재생 중","SMBHUD in riproduzione","SMBHUD está tocando","SMBHUD 正在播放"},
    ["Stop the SMBHUD player first."]={"Coupe d’abord le lecteur SMBHUD.","Detén primero el reproductor de SMBHUD.","Сначала остановите плеер SMBHUD.","Stoppe zuerst den SMBHUD-Player.","请先停止 SMBHUD 播放。","먼저 SMBHUD 플레이어를 중지하세요.","Ferma prima il lettore SMBHUD.","Pare o reprodutor do SMBHUD primeiro.","請先停止 SMBHUD 播放。"},
    ["Dungeon uses Open World until you import tracks."]={"Donjon reprend Monde ouvert en attendant tes imports.","Mazmorra usa Mundo abierto hasta que importes pistas.","До импорта в подземельях играет музыка открытого мира.","Ohne eigene Titel nutzt Dungeon die offene Welt.","未导入地下城曲目前使用野外歌单。","곡을 가져오기 전에는 던전에서 야외 곡을 재생합니다.","Senza brani importati, Spedizione usa Mondo aperto.","Masmorra usa Mundo aberto até você importar faixas.","未匯入地城曲目前使用野外歌單。"},
    ["Fanfare plays once, then the zone mix resumes."]={"Après une fanfare, le mix de la zone reprend.","Tras una fanfarria vuelve la mezcla de la zona.","После фанфар снова играет музыка зоны.","Nach der Fanfare läuft wieder der Gebiets-Mix.","号角只播放一次，随后恢复区域歌单。","팡파르가 한 번 울린 후 지역 곡으로 돌아갑니다.","Dopo una fanfara, riprende il mix di zona.","Depois da fanfarra, o mix da área volta a tocar.","號角只播放一次，隨後恢復區域歌單。"},
    ["SpotiFight replaces the game music."]={"SpotiFight remplace la musique du jeu.","SpotiFight sustituye a la música del juego.","SpotiFight заменяет музыку игры.","SpotiFight ersetzt die Spielmusik.","SpotiFight 会替代游戏音乐。","SpotiFight가 게임 음악을 대체합니다.","SpotiFight sostituisce la musica di gioco.","SpotiFight substitui a música do jogo.","SpotiFight 會取代遊戲音樂。"},
    ["SpotiFight plays alongside the game music."]={"SpotiFight joue en même temps que la musique du jeu.","SpotiFight suena junto a la música del juego.","SpotiFight звучит вместе с музыкой игры.","SpotiFight läuft neben der Spielmusik.","SpotiFight 与游戏音乐同时播放。","SpotiFight가 게임 음악과 함께 재생됩니다.","SpotiFight si affianca alla musica di gioco.","SpotiFight toca junto com a música do jogo.","SpotiFight 會與遊戲音樂同時播放。"},
    ["Switching restarts the current track."]={"Changer de mode relance le titre en cours.","Al cambiar se reinicia la pista actual.","Смена режима перезапускает трек.","Ein Wechsel startet den Titel neu.","切换会重新播放当前曲目。","전환하면 현재 곡이 다시 시작됩니다.","Cambiando modalità, il brano riparte.","Ao mudar, a faixa atual recomeça.","切換會重新播放目前曲目。"},
}) do
    if not P.phoneStrings[key] then P.phoneStrings[key]=row end
end
local aliases={Help="Music help",OpenWorld="Open World",Chill="Open World",Battle="Boss"}
local function L(key) return P.L(aliases[key] or key) end
-- The case is the canvas. Use the same surface and type colours as the
-- status strip, app bar and home grip, including when the case is light.
local ink,card,raised,fg,dim,mint,sun,selectedCard,rail,divider,colors
local night={Boss="FF998D",Dungeon="CBB0FF",OpenWorld="42F084",Fanfare="FFDA78"}
local day={Boss="A33225",Dungeon="6034A3",OpenWorld="006137",Fanfare="805000"}
local function theme()
    local light=F.db.theme=="Light"
    fg,dim,card=F.fg,F.dim,F.card
    colors=light and day or night
    mint,sun=colors.OpenWorld,colors.Fanfare
    ink=light and "FFFFFF" or "10192B"
    selectedCard=light and "B9EBD2" or "174339"
    raised=light and "C9DFF4" or "263A54"
    rail=light and "93AECB" or "617B95"
    divider=light and "C0D2E7" or "2A3C54"
end
local mixes={
    {key="Boss",folder="Battle",caption="In combat",bars={9,22,14,27,9,21,15,10,16}},
    {key="Dungeon",folder="Dungeon",caption="In an instance",bars={6,11,19,12,7,15,23,19,9}},
    {key="OpenWorld",folder="Chill",caption="Out of combat",bars={6,12,20,25,18,10,6,12,7}},
    {key="Fanfare",folder="Fanfare",caption="After combat",bars={5,8,12,17,23,28,19,13,7}},
}
local catalog,tab,stack,draft,meter,dirty,expanded,audioParent,fromHome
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
    if not F:Read(f.SetFont,f,font,size,"") then
        font=P.PhoneFont or STANDARD_TEXT_FONT or P.font
        if not F:Read(f.SetFont,f,font,size,"") then
            font=STANDARD_TEXT_FONT
            F:Read(f.SetFont,f,font,size,"")
        end
    end
    f:SetText(s)
    if not f.GetUnboundedStringWidth then return end
    local width=f:GetUnboundedStringWidth()
    if not width or width<=w then return end
    local n=math.max(15,math.floor(size*w/width))
    F:Read(f.SetFont,f,font,n,"")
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
    local f=F:Text(x,y,w,h,"",size,color or fg,nil,true)
    fit(f,s,w,size)
end
local function text(x,y,w,h,s,size,color,align)
    local f=F:Text(x,y,w,h,"",size,color or fg,align,true)
    P.FitPhone(f,s,size,true,P.font)
    return f
end
local function copy(y,h,s,color)
    text(22,y,332,h,L(s),18,color or dim)
end
local function button(x,y,w,h,label,fn,bg,color,size,identity)
    local b=F:Button(x,y,w,h,"",function()
        if dirty then F:Refresh() else fn() end
    end,bg,color or fg,nil,true)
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
-- on Library jumps to its root. Only the outermost Back returns to Apps.
function F:EnterMusic()
    tab,stack,draft,meter,expanded,audioParent="Library",{},nil,nil,nil,nil
    fromHome=false
end
local function navigate(name)
    if name=="Audio" then audioParent=tab end
    if not expanded and tab=="Library" and name=="Library" then stack={} end
    tab,draft,expanded=name,nil,nil
    F:Refresh()
end
local function browse(title,rows,kind)
    stack[#stack+1]={title=title,rows=rows,page=1,kind=kind}
    F:Refresh()
end
local function back()
    if expanded then
        if expanded.child then expanded.child=nil else expanded=nil end
        F:Refresh()
    elseif tab=="Audio" then navigate(audioParent or "Settings")
    elseif tab~="Library" then navigate("Library")
    elseif #stack>0 then table.remove(stack) F:Refresh()
    else F:Open(fromHome and "home" or "media") end
end
local function header(name,root,reserve)
    if root then
        F:Icon("music",12,9,45)
        text(66,7,238,48,name,32)
    else
        button(12,11,82,40,"Back",back,card,mint)
        metadata(106,7,reserve and 157 or 255,48,name,28)
    end
end
local function library(prefs,state,channelOff)
    header(L("Library"),true)
    for i,key in ipairs({"Tracks","Artists","Albums"}) do
        local x=12+(i-1)*120
        F:Box(x,68,112,48,card)
        local f=text(x+5,68,102,48,L(key).."  "..#catalog[key],19,fg,"CENTER")
        -- Long words need their own line before the count in some locales.
        if f.GetUnboundedStringWidth and f:GetUnboundedStringWidth()>102 then
            P.at(f,x+3,70,106,22)
            P.FitPhone(f,L(key),18,true,P.font)
            text(x+3,92,106,22,tostring(#catalog[key]),17,mint,"CENTER")
        end
        button(x,68,112,48,nil,function() browse(L(key),catalog[key]) end,false)
    end
    -- Enabling the app and starting a track are independent choices.
    local enabled=prefs.enabled
    text(15,126,204,44,L("Automatic music"),25)
    text(223,126,73,44,L(enabled and "On" or "Off"),19,enabled and mint or dim,"RIGHT")
    local track=F:Image(305,134,56,28,F.path.."Pill.tga")
    track:SetVertexColor(P.rgb(enabled and mint or rail))
    local thumb=F:Image(enabled and 336 or 308,137,22,22,F.path.."Dot.tga","ARTWORK",1)
    thumb:SetVertexColor(P.rgb(enabled and ink or "FFFFFF"))
    local toggle=button(12,126,352,44,nil,function() M:SetEnabled(not enabled) end,false,nil,nil,enabled and "off" or "on")
    tip(toggle,L("Automatic music").."  /  "..L(enabled and "Turn off" or "Turn on")
        ..(enabled and "\n"..L("Turn off SpotiFight to restore WoW music settings.") or ""))
    for i,mix in ipairs(mixes) do
        local x,y=12+(i-1)%2*180,177+math.floor((i-1)/2)*102
        local tracks=catalog[mix.key]
        local active=state.mode=="auto" and state.track and state.kind==mix.key
        F:Box(x,y,172,94,active and selectedCard or card)
        for j,h in ipairs(mix.bars) do
            accent(x+9+j*6,y+22-h/2,4,h,colors[mix.key])
        end
        text(x+78,y+8,80,28,tostring(#tracks),18,dim,"RIGHT")
        text(x+14,y+37,144,28,L(mix.key),24,active and mint or fg)
        text(x+14,y+65,144,23,L(mix.caption),17,dim)
        local b=button(x,y,172,94,nil,function() browse(L(mix.key),tracks,mix.key) end,false)
        tip(b,L(mix.key).."  /  "..L("Tracks").."  "..#tracks.."\n"..L("Automatic music").."  /  "..L(prefs[mix.key] and "On" or "Off"))
    end
    button(12,386,channelOff and 352 or 172,46,"Import music",function() navigate("Help") end,card,mint,19)
    if not channelOff then button(192,386,172,46,"Audio",function() navigate("Audio") end,card,fg,19) end
    local dot=F:Icon("Dot",321,11,40)
    dot:SetVertexColor(P.rgb(card))
    text(321,10,40,40,"?",27,fg,"CENTER")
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
        text(12,178,352,40,L(queue and "Queue is empty" or "No tracks"),25,fg,"CENTER")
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
        F:Box(18,y+61,340,1,divider)
        if t.tracks then
            metadata(26,y+3,235,t.artist and 29 or 54,t.title,21)
            if t.artist then metadata(26,y+31,235,24,t.artist,17,dim) end
            text(268,y+8,78,44,tostring(#t.tracks),21,mint,"RIGHT")
            local b=button(12,y,352,60,nil,function() browse(t.title,t.tracks) end,false)
            tip(b,t.title..(t.artist and "\n"..t.artist or ""))
            scroll(b)
        else
            local current=state.track==t
            if current then accent(12,y+8,4,44,mint) end
            metadata(23,y+3,198,29,t.title,22,current and mint or fg)
            metadata(23,y+31,241,24,t.artist.."  /  "..L(view.kind or t.kind),17,dim)
            text(222,y+3,45,29,duration(t.duration,true),16,dim,"RIGHT")
            local stable=not queue and t.id
            local b=button(12,y,265,60,nil,function() play(t,queue and i) end,false,nil,nil,stable)
            tip(b,t.title.."\n"..t.artist.."\n"..t.album.."\n"..L(view.kind or t.kind))
            scroll(b)
            scroll(button(283,y,81,60,queue and "Remove" or "Add",function()
                if queue then M:Remove(i)
                elseif M:Enqueue(t.id) then F:Toast(L("Added to queue"),nil,true) end
            end,false,queue and dim or mint,18,stable))
        end
    end
    if pages>1 then
        local function pageKey(x,d)
            button(x,394,d>0 and 61 or 93,40,d>0 and "Next" or "Previous",function() move(d) end,card,fg,17)
        end
        if page>1 then pageKey(12,-1) end
        text(85,394,206,40,page.." / "..pages,18,dim,"CENTER")
        if page<pages then pageKey(303,1) end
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
local function nowPlaying(t,kind,unconfirmed)
    header(L(unconfirmed and "Playback requested" or "Now playing"))
    F:Box(12,65,352,83,selectedCard)
    metadata(26,71,233,40,t.title,28)
    text(26,111,233,28,L(kind).."  /  "..duration(t.duration,true),18,mint)
    local add=button(265,82,87,49,"Add",function()
        if M:Enqueue(t.id) then F:Toast(L("Added to queue"),nil,true) end
    end,mint,ink,18,t.id)
    tip(add,t.title.."\n"..L("Add"))
    local function link(y,key,group)
        F:Box(12,y,352,74,card)
        text(26,y+6,284,24,L(key),17,dim)
        metadata(26,y+29,320,38,group.title,23)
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
        -- An automatic fanfare can end with the ambient mix disabled and a nonempty
        -- manual queue. Keep that queue reachable without promising autoplay.
        local idle=#M:Queue()==0 and L("Queue is empty") or L("Play queue")
        text(26,364,289,52,idle,20,dim)
    end
    local b=button(12,326,352,106,nil,function()
        expanded.child=queuePage()
        F:Refresh()
    end,false)
    tip(b,L("Queue")..(nextTrack and "\n"..nextTrack.title or ""))
end

local function help()
    header(L("Help"))
    text(22,59,332,31,L("Import music"),23,mint)
    copy(90,136,"Close WoW. In SpotiFight Studio, drop WAV, MP3, Ogg or MIDI files into Chill, Battle, Dungeon or Fanfare. Double-click Import in that folder. Choose _forever_, confirm and relaunch WoW.")
    for i,mix in ipairs({mixes[1],mixes[3]}) do
        local x=12+(i-1)*180
        F:Box(x,232,172,44,card)
        text(x+8,232,92,44,L(mix.key),17,fg)
        text(x+103,232,61,44,mix.folder,17,colors[mix.key],"RIGHT")
    end
    copy(281,49,"Dungeon uses Open World until you import tracks.")
    text(22,333,332,28,L("Play"),22,mint)
    copy(361,42,"Tap a track to play it. Add puts it in the queue.")
    copy(403,36,"Stop keeps music silent until you press Play.")
end

-- A draft never owns the shared Music channel. Re-read the actual volume at
-- confirmation so an old gesture cannot overwrite a change by another owner.
local function validDraft(value,channel)
    return draft and draft.channel==channel and draft.base==value and draft.gesture==F.gesture
end
local function volume(enabled)
    local value=M:Volume()
    if not enabled or not validDraft(value) then draft=nil end
    text(19,270,339,26,L("WoW music volume"),22)
    if not value then
        text(19,292,339,45,L("Volume unavailable"),19,sun)
        return
    end
    text(19,296,339,23,L("Shared with WoW and other addons."),17,dim)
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
    button(12,320,79,48,"-",function() adjust(-5) end,card,fg,24)
    text(98,320,180,48,draft and (value.."%  /  "..target.."%") or value.."%",25,draft and sun or fg,"CENTER")
    F:Box(18,372,340,4,rail)
    if target>0 then accent(18,372,340*target/100,4,draft and sun or mint) end
    button(285,320,79,48,"+",function() adjust(5) end,card,fg,24)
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
    header(L("Settings"),false,true)
    button(270,11,94,40,"Audio",function() navigate("Audio") end,card,fg,18)
    text(18,57,243,37,L("Automatic music"),23)
    if prefs.enabled and state.mode~="auto" then
        button(266,56,98,39,"Automatic",function() M:Auto() end,raised,mint,17)
    end
    for i,mix in ipairs(mixes) do
        local y=99+(i-1)*42
        local on=prefs[mix.key]
        text(19,y,104,40,L(mix.key),20,fg)
        text(126,y,145,40,L(mix.caption),17,dim)
        F:Box(277,y+3,82,34,on and selectedCard or card)
        text(280,y,76,40,L(on and "On" or "Off"),18,on and mint or dim,"CENTER")
        button(12,y,352,40,nil,function() M:SetCategory(mix.key,not on) end,false)
    end
    volume(prefs.enabled)
end
local function reviewChannel(value)
    text(22,80,332,51,L("Enable WoW Music"),26,mint)
    copy(133,98,"This turns on music for WoW and all addons. Your volume stays the same.",fg)
    F:Box(12,246,352,84,card)
    text(24,252,328,32,L("WoW music volume"),21,dim)
    text(24,284,328,40,value and value.."%" or L("Volume unavailable"),24,value and fg or sun)
    button(12,359,170,52,"Cancel",function() draft=nil F:Refresh() end,card,fg,19,false)
    button(194,359,170,52,"Apply",function()
        local valid=validDraft(M:Volume(),true) and M:Prefs().enabled and M:ChannelOff()
        draft=nil
        if valid then M:EnableChannel(true) else F:Refresh() end
    end,mint,ink,19,false)
end
local function audio(prefs,channelOff)
    header(L("Audio"))
    if channelOff and validDraft(M:Volume(),true) then return reviewChannel(draft.base) end
    local mix=prefs.mixWithWoW
    F:Box(12,65,352,60,card)
    text(23,65,225,60,L("Mix with WoW"),22)
    text(251,65,96,60,L(mix and "On" or "Off"),20,mix and mint or dim,"RIGHT")
    button(12,65,352,60,nil,function()
        draft=nil
        M:SetMixWithWoW(not mix)
    end,false)
    copy(131,47,mix and "SpotiFight plays alongside the game music." or "SpotiFight replaces the game music.")
    if channelOff then
        button(12,192,352,56,"Enable WoW Music",function()
            draft={channel=true,base=M:Volume(),gesture=F.gesture}
            F:Refresh()
        end,mint,ink,21,false)
    else
        copy(178,39,"Switching restarts the current track.",sun)
        copy(217,44,"Fanfare plays once, then the zone mix resumes.")
    end
    volume(prefs.enabled)
end

-- Home owns this small slice of the shared pool. Never redraw the phone
-- on a track change or lend a widget callback to the next screen.
local function liveWidget(view)
    return view and F.active and F.app=="home" and (F.mode=="awake" or F.mode=="dock")
        and F.homeData and F.homeData.music==view and F.generation==view.generation
        and F.body:IsVisible() and not F.cover:IsShown()
end
local function openPlayer()
    F:Open("music")
    if F.app=="music" then fromHome=true end
end
local function swipe(dx,dy)
    if F.PageSwipe then F:PageSwipe(dx,dy) end
end
local function control(b,enabled,tint)
    -- A press on a previous song cannot affect its replacement.
    b.arm=nil
    b:SetEnabled(enabled)
    b:SetAlpha(1)
    -- The shell resets button opacity on mouse-up, including stale presses.
    -- Tint the pooled face so a disabled action stays visibly disabled.
    b.face:SetVertexColor(P.rgb(enabled and (tint or F.fg) or tint=="36E27B" and "34765d" or "8394aa"))
    if not enabled and GameTooltip and GameTooltip:IsOwned(b) then hideTip(b) end
    if not enabled and F.current and F.pool.Button[F.current]==b then F:Blur() end
end
local function widgetTip(b,hint)
    tip(b,hint)
    if GameTooltip and GameTooltip:IsShown() and GameTooltip:IsOwned(b) then b:GetScript("OnEnter")(b) end
end
local function updateWidget(view)
    if not liveWidget(view) then view.dirty=true return end
    view.dirty=nil
    local state=M:State()
    local track,issue=state.track,state.error
    local muted=state.enabled and M:IsMuted()
    local prefs=M:Prefs()
    local mix=prefs[state.kind]
    local follows=prefs.OpenWorld or prefs.Dungeon or prefs.Boss or prefs.Fanfare
    local status,color
    if issue then status,color=L(issue),night.Fanfare
    elseif not state.enabled then status=L("Music off")
    elseif muted then status,color=L("Music is muted"),night.Fanfare
    elseif state.pending then status=L("Waiting for WoW")
    elseif state.mode=="stopped" then status=L("Paused")
    elseif track then
        status=L(state.unconfirmed and "Playback requested" or "Now playing").."  /  "..L(state.kind)
        color=night[state.kind]
    elseif not mix then status=L(state.kind).."  /  "..L("Off")
    else status=L("Choose a track") end
    fit(view.title,track and track.title or "SpotiFight",view.width,24)
    fit(view.status,status,view.width,17)
    view.status:SetTextColor(P.rgb(color or F.dim))
    local hint="SpotiFight\n"..status
    if track then hint=hint.."\n"..track.title.."\n"..track.artist end
    widgetTip(view.open,hint)

    local available=state.enabled and not state.pending and not muted and issue~="Cannot stop track"
    local skip=available and state.mode~="stopped" and (track~=nil or mix)
    control(view.Previous,skip)
    control(view.Next,skip or available and state.mode~="stopped" and #M:Queue()>0)
    control(view.Pause,state.enabled and state.mode~="stopped" and not muted
        and (track~=nil or state.pending or not issue and not mix and follows),"36E27B")
    -- Turning on automatic playback remains an explicit choice in the player.
    -- A muted or disabled player never writes a shared setting from Home.
    view.openOnPlay=not state.enabled or muted or not track and not mix and (state.mode~="stopped" or not follows)
    view.retry=state.unconfirmed
    control(view.Play,not state.pending and (view.openOnPlay or available and (not track or state.unconfirmed)),"FFFFFF")
    widgetTip(view.Play,L("Play")..(not state.enabled and "\n"..L("Turn on music to play a track.")
        or view.openOnPlay and "\n"..status or view.retry and "\n"..L("Retry") or ""))
end
local function widgetAction(view,name)
    if not liveWidget(view) or view.dirty or not view[name]:IsEnabled() then return end
    if name=="open" then openPlayer()
    elseif name=="Previous" then M:Previous()
    elseif name=="Next" then M:Next()
    elseif name=="Pause" then M:Stop()
    elseif view.openOnPlay then openPlayer()
    elseif view.retry then M:RetryTrack()
    else M:Auto() end
end
function F:DrawMusicWidget(x,y,w,h)
    if self.app~="home" or self.mode=="off" or not self.homeData or not self.apps.music
        or w<352 or h<148 then return false end
    local view={generation=self.generation,width=w-124}
    self.homeData.music=view
    self:Box(x,y,w,h,"0b1b32",.80)
    self:Icon("music",x+16,y+12,54)
    view.title=self:Text(x+82,y+10,view.width,30,"",24,self.fg,nil,true)
    view.status=self:Text(x+82,y+41,view.width,23,"",17,self.dim,nil,true)
    local arrow=self:Icon("Chevron",x+w-34,y+29,20)
    arrow:SetTexCoord(1,0,0,1)
    arrow:SetVertexColor(P.rgb(self.dim))
    local function target(name,left,top,width,height)
        local b=self:Button(left,top,width,height,"",function() widgetAction(view,name) end,false)
        view[name]=self:Swipe(b,swipe)
        return b
    end
    target("open",x+6,y+4,w-12,70)
    accent(x+18,y+76,w-36,1,"96c3e4"):SetAlpha(.32)
    for i,name in ipairs({"Previous","Play","Pause","Next"}) do
        local b=target(name,x+w/2-28+(i-2.5)*82,y+h-65,56,56)
        b.face:Show()
        b.shine:SetTexture(self.path.."Dot.tga")
        b.shine:SetAlpha(.2)
        if name=="Pause" then
            b.face:SetTexture(self.path.."Dot.tga")
            b.face:SetVertexColor(P.rgb("36E27B"))
            -- Parent the bars to the press surface. The shared Image pool
            -- restores their parent and layer when a different app draws.
            for _,left in ipairs({19,31}) do
                local bar=accent(0,0,6,22,"10192B")
                bar:SetParent(b)
                P.at(bar,left,17,6,22)
            end
            tip(b,L("Pause").."\n"..L("Play starts a new track in the current mix."))
        else
            b.face:SetTexture(self.path.."sf"..name..".tga")
            b.face:SetVertexColor(P.rgb(name=="Play" and "FFFFFF" or self.fg))
            tip(b,L(name))
        end
    end
    updateWidget(view)
    return true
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
    local view=self.homeData and self.homeData.music
    if view and view.dirty and liveWidget(view) then updateWidget(view) end
    if not self.active or self.app~="music" or self.mode~="awake"
        or not self.body:IsVisible() or self.cover:IsShown() then return end
    if dirty then repaint() return end
    if not meter or meter.generation~=self.generation then return end
    local state=M:State()
    if state.track==meter.track then progress(state) end
end)
-- Square targets keep all five silhouettes undistorted. The shell still owns
-- presses, keyboard focus, release guards and every texture's next use.
local function transport(x,glyph,label,fn,disabled,y)
    local primary=glyph=="Play" or glyph=="Stop"
    local b=button(x,y or 518,60,60,nil,function() if not disabled then fn() end end,
        primary and "FFFFFF" or fg,nil,nil,not disabled and glyph..label)
    b.face:SetTexture(F.path.."sf"..glyph..".tga")
    b.shine:SetTexture(F.path.."Dot.tga")
    b.shine:SetAlpha(.19)
    if disabled then b:Disable() b:SetAlpha(.45) end
    local hint=label=="Turn on" and "Once enabled, music continues when the phone closes."
        or label=="Retry" and "Try again to restore WoW music settings."
        or glyph=="Power" and "Turn off SpotiFight to restore WoW music settings."
        or glyph=="Stop" and "Stop keeps music silent until you press Play."
    tip(b,L(label)..(hint and "\n"..L(hint) or ""))
end
local function player(prefs,state,channelOff)
    local t=state.track
    F:Box(10,444,356,138,raised)
    if not prefs.enabled then
        local retry=state.retryRelease or t or state.error=="Cannot stop track"
        local glyph=retry and state.error=="Cannot stop track" and "Stop" or "Power"
        text(25,459,246,45,L(state.error or "Music off"),25,state.error and sun or fg)
        transport(284,glyph,retry and "Retry" or "Turn on",function()
            M:SetEnabled(not retry)
        end,false,451)
        copy(514,60,retry and "Try again to restore WoW music settings."
            or "Once enabled, music continues when the phone closes.")
        return
    end
    local waiting=false
    if channelOff then
        local jump=tab~="Audio"
        local value=M:Volume()
        local issue=state.error and state.error~="Music is muted" and state.error
        local hint=issue and L(issue) or value and L("WoW music volume").."  "..value.."%" or L("Volume unavailable")
        text(24,453,jump and 222 or 326,33,L("WoW music is off"),22,sun)
        text(24,486,jump and 222 or 326,30,hint,17,dim)
        if jump then button(254,460,99,48,"Audio",function() navigate("Audio") end,mint,ink) end
    elseif state.pending then
        text(24,453,326,33,L("Waiting for WoW"),22,fg)
        text(24,486,326,30,L("Automatic music").."  /  "..L(state.kind),17,dim)
    elseif t then
        local retry=state.unconfirmed and state.error~="Cannot stop track" and state.mode~="stopped"
        metadata(24,452,retry and 230 or 207,29,t.title,22)
        if retry then
            -- A duration timer cannot verify that a void request was heard.
            -- Give the player a direct retry beside the title, without a
            -- running counter or a forced Stop followed by Play.
            text(24,481,230,24,L(state.error or "Playback requested"),17,state.error and sun or dim)
            button(265,456,88,50,"Retry",function() M:RetryTrack() end,mint,ink,18,false)
        else
            meter={generation=F.generation,track=t,time=text(235,452,115,29,"",17,fg,"RIGHT")}
            if state.error then text(24,481,326,24,L(state.error),17,sun)
            else metadata(24,481,326,24,t.artist.."  /  "..L(state.kind),18,dim) end
            F:Box(26,510,324,4,rail)
            meter.fill=accent(26,510,1,4,mint)
            progress(state)
        end
        local close=expanded and not expanded.child
        local b=button(16,449,retry and 244 or 344,69,nil,function()
            draft=nil
            if close then expanded=nil else expanded={} end
            F:Refresh()
        end,false)
        tip(b,L(close and "Back" or state.unconfirmed and "Playback requested" or "Now playing")
            .."\n"..t.title.."\n"..t.artist.."\n"..t.album)
    else
        local active={}
        for _,mix in ipairs(mixes) do
            if prefs[mix.key] then active[#active+1]=L(mix.key) end
        end
        local issue=state.error or M:IsMuted() and "Music is muted"
        waiting=not issue and state.mode=="auto" and #active>0
            and not prefs[state.kind]
        local hint
        if issue=="Music is muted" then
            hint=M:Volume()==0 and L("Settings").."  /  "..L("WoW music volume")
                or "WoW  /  "..L("Settings").."  /  "..L("Game sounds")
        elseif issue=="SMBHUD is playing" then hint=L("Stop the SMBHUD player first.")
        elseif state.mode=="stopped" and not state.silenced then hint=L("WoW music may still play.")
        elseif issue=="Playback unavailable" and not prefs.mixWithWoW then hint=L("Audio").."  /  "..L("Mix with WoW")
        elseif issue=="Track unavailable" then hint=L("Help").."  /  "..L("Import music")
        elseif state.mode=="stopped" then hint=L("Stop keeps music silent until you press Play.")
        elseif #active==0 then hint=L("Enable one or more mixes to follow combat.")
        else hint=table.concat(active,"  /  ") end
        local title=issue or waiting and "Automatic music" or state.mode=="stopped" and "Playback stopped" or "Choose a track"
        text(24,453,326,33,L(title),22,issue and sun or fg)
        text(24,486,326,30,hint,17,dim)
    end
    local stopped=state.mode=="stopped" or state.pending or channelOff
    transport(32,"Previous","Previous",function() M:Previous() end,stopped)
    if t or waiting then
        transport(116,"Stop","Stop",function() M:Stop() end)
    else
        transport(116,"Play","Play",function() M:Auto() end,state.pending or channelOff)
    end
    transport(200,"Next","Next",function() M:Next() end,stopped)
    transport(284,"Power","Turn off",function() M:SetEnabled(false) end)
end

local queue
F:Register("music",function(self)
    if not tab then self:EnterMusic() end
    if not catalog then indexTracks() end
    self:Title("SpotiFight",back,true)
    theme()
    local state,prefs=M:State(),M:Prefs()
    local channelOff=prefs.enabled and M:ChannelOff()
    meter,dirty,keys=nil,nil,{}
    if not prefs.enabled or not state.track then expanded=nil end
    if expanded and expanded.child then list(expanded.child,state)
    elseif expanded then nowPlaying(state.track,state.kind,state.unconfirmed)
    elseif tab=="Settings" then settings(prefs,state)
    elseif tab=="Audio" then audio(prefs,channelOff)
    elseif tab=="Help" then help()
    elseif tab=="Queue" then list(queue,state)
    elseif #stack>0 then list(stack[#stack],state)
    else library(prefs,state,channelOff) end
    player(prefs,state,channelOff)
    for i,key in ipairs({"Library","Queue","Settings","Help"}) do
        local x=(i-1)*94
        local selected=not expanded and (key==tab or tab=="Audio" and key=="Settings")
            or expanded and expanded.child and expanded.child.queue and key=="Queue"
        local label=L(key)
        if key=="Queue" and #M:Queue()>0 then label=label.." "..#M:Queue() end
        -- Keep long tab names on a single baseline without shrinking the hit target.
        text(x+2,597,90,23,label,19,selected and mint or fg,"CENTER")
        if selected then accent(x+26,632,42,3,mint) end
        button(x,584,94,54,nil,function()
            if key=="Queue" then queue=queuePage() end
            navigate(key)
        end,false)
    end
end)
M.onChange=function()
    if F.homeData and F.homeData.music then updateWidget(F.homeData.music)
    elseif F.active and F.app=="music" and F.mode=="awake" then
        if F.body:IsVisible() and not F.cover:IsShown() then repaint()
        else dirty=true end
    end
end
local loading=CreateFrame("Frame")
loading:RegisterEvent("PLAYER_LEAVING_WORLD")
loading:RegisterEvent("PLAYER_ENTERING_WORLD")
loading:SetScript("OnEvent",function(_,event)
    if event=="PLAYER_ENTERING_WORLD" then
        -- Device invalidates gestures on departure even if Home survives.
        local view=F.homeData and F.homeData.music
        if view then view.generation=F.generation updateWidget(view) end
        return
    end
    if not draft then return end
    draft=nil
    M.onChange()
end)
