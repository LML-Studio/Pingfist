-- Discovery is opt-in for this login. Only a second, explicit Remember
-- action may put a mutual contact's character name in per-character saves.
local _,P=...
local F=P.Phone
local S={peers={},saved={},pending={},threads={},stars={},tab="discover",source="all",
    bio="",field=1,pass={},matches={},blocked={},faces={},portrait=0}
F.social=S
local prefix="iPeelPvP1"
local routes={"GUILD","PARTY","RAID","INSTANCE_CHAT"}
local classes={DRUID="Druid",HUNTER="Hunter",MAGE="Mage",PALADIN="Paladin",PRIEST="Priest",
    ROGUE="Rogue",SHAMAN="Shaman",WARLOCK="Warlock",WARRIOR="Warrior"}
local fields={"Any battleground","Warsong Gulch","Arathi Basin","Darkspear Islands","Alterac Valley"}
local pink="d3095c"
S.pink=pink
local function safe(v)
    return (not issecretvalue or not issecretvalue(v)) and (not canaccessvalue or canaccessvalue(v))
end
local function read(fn,...)
    if type(fn)~="function" then return nil end
    local ok,a,b=pcall(fn,...)
    if ok and safe(a) and safe(b) then return a,b end
    return nil
end
local function number(n,limit)
    return safe(n) and type(n)=="number" and n>=1 and n<=limit and n%1==0
end
local function plain(t,max)
    return safe(t) and type(t)=="string" and #t<=max and (t=="" or P.PlainCallText(t))
end
local function validName(name)
    return plain(name,96) and name:match("^[%a\128-\255][%a\128-\255 ']*$")
        and not name:find("%s$") and not name:find("  ")
end
local function norm(realm) return realm:lower():gsub("%s+","") end
-- Never discard a foreign realm suffix or a surname. Fail closed if the
-- player's region, realm, faction or identity is unavailable.
local function localName(full,realm)
    if not plain(full,160) then return end
    local name,world=full:match("^([^%-]+)%-(.+)$")
    if world and (not realm or norm(world)~=norm(realm)) then return end
    name=name or full
    if validName(name) then return name end
end
-- Forever's Camelot/NameUtil joins *first name + surname*. Treating the
-- second result as a realm breaks surnamed players, even out of combat.
-- Use the client's address helper, with a strict fallback for older APIs.
local function addresses()
    return NameUtil and type(NameUtil.GetUnmodifiedUnitFullName)=="function"
        or type(UnitNameUnmodified)=="function" and read(RegionalUniqueNamesEnabled)==true
end
S.addresses=addresses
local function unitName(unit,realm)
    if unit~="player" and LE_REALM_RELATION_SAME and type(UnitRealmRelationship)=="function"
        and read(UnitRealmRelationship,unit)~=LE_REALM_RELATION_SAME then return end
    if NameUtil and type(NameUtil.GetUnmodifiedUnitFullName)=="function" then
        local full=read(NameUtil.GetUnmodifiedUnitFullName,unit)
        -- The Camelot helper concatenates an empty but non-nil surname.
        -- Only accept the short form after checking both unmodified parts.
        if type(full)=="string" and full:sub(-1)==" " then
            local first,last=read(UnitNameUnmodified,unit)
            if last=="" and validName(first) and full==first.." " then return first end
        end
        return localName(full,realm)
    end
    if type(UnitNameUnmodified)=="function" and read(RegionalUniqueNamesEnabled)==true then
        local first,last=read(UnitNameUnmodified,unit)
        if not validName(first) then return end
        if not last or last=="" then return first end
        local k=Constants and Constants.CharacterNameSeparatorConsts
        local sep=k and k.CHARACTERNAME_SURNAME_SEPARATOR
        if sep==" " and validName(last) then return localName(first..sep..last,realm) end
        return
    end
    local full,world=read(UnitFullName,unit)
    if world and (not plain(world,64) or world~="" and (not realm or norm(world)~=norm(realm))) then return end
    return localName(full,realm)
end
S.unitName=unitName
local function address()
    local realm=read(GetNormalizedRealmName)
    if not plain(realm,64) or realm=="" then realm=read(GetRealmName) end
    if not plain(realm,64) or realm=="" then realm=nil end
    return {realm=realm,name=unitName("player",realm)}
end
S.address=address
local function context()
    local c=address()
    if not c.name then return nil,"character name",c end
    local id=read(GetRealmID)
    if not number(id,2147483647) then id=read(GetNativeRealmID) end
    if not number(id,2147483647) then
        local guid=read(UnitGUID,"player")
        id=type(guid)=="string" and tonumber(guid:match("^Player%-(%d+)%-%x+$") or "")
    end
    if not number(id,2147483647) then return nil,"realm ID",c end
    local region=read(GetCurrentRegion)
    if not number(region,100) then return nil,"region",c end
    local team=read(UnitFactionGroup,"player")
    if team~="Alliance" and team~="Horde" then return nil,"faction",c end
    c.id,c.region,c.team=id,region,team
    return c
end
local function same(a,b)
    return a and b and a.id==b.id and a.region==b.region and a.name==b.name and a.team==b.team
end
local function allowed(name)
    local api=C_FriendList
    if not validName(name) or not api or not (api.IsOnIgnoredList or api.IsIgnored) then return false end
    return (not api.IsOnIgnoredList or read(api.IsOnIgnoredList,name)==false)
        and (not api.IsIgnored or read(api.IsIgnored,name)==false)
end
local function chat()
    local r=C_SocialRestrictions
    return C_ChatInfo and read(C_ChatInfo.InChatMessagingLockdown)==false
        and (not r or ((not r.CanSendChat or read(r.CanSendChat)==true)
        and (not r.CanReceiveChat or read(r.CanReceiveChat)==true)))
end
local function open()
    return F.active and F.mode~="off" and not P.demo and P.db and P.db.hudEnabled~=false
end
local function total(t)
    local n=0
    for _ in pairs(t) do n=n+1 end
    return n
end
S.safe,S.read,S.number,S.plain,S.localName,S.context=safe,read,number,plain,localName,context
S.allowed,S.chat,S.open,S.same,S.total=allowed,chat,open,same,total
-- Edit boxes are pooled. A delayed Enter must never send from an old screen.
function S.ActiveInput(box,generation)
    return F.generation==generation and open() and F.mode=="awake"
        and (F.app=="contacts" or F.app=="match") and box
        and (not box.IsVisible or read(box.IsVisible,box)==true)
end
function S.Art(name)
    local i=S.faces[name]
    if not i then
        i=S.portrait%10+1
        S.portrait=i
        if total(S.faces)>=240 then S.faces={} end
        S.faces[name]=i
    end
    return i
end
function S.Face(name,x,y,d)
    return F:Image(x,y,d,d,P.media.."Social\\Face"..S.Art(name)..".tga")
end
local function load()
    local old=F.db.social
    if type(old)=="table" and old.version~=nil and old.version~=1 then return end
    local saved={version=1,remembered={}}
    if type(old)=="table" and type(old.remembered)=="table" then
        for i=1,40 do
            local r=old.remembered[i]
            if type(r)=="table" and validName(r.name) and number(r.realm,2147483647) and number(r.region,100) then
                local clean={name=r.name,realm=r.realm,region=r.region}
                table.insert(saved.remembered,clean)
            end
        end
    end
    F.db.social=saved
    S.book=saved.remembered
end
function S.Scope(c)
    if same(c,S.scope) then return end
    if F.RemoveNotes then F:RemoveNotes(function(n) return n.kind=="contacts" or n.kind=="match" end) end
    S.detail=nil
    S.scope,S.saved,S.stars,S.peers,S.pass,S.matches,S.threads,S.blocked,S.pending=c,{},{},{},{},{},{},{},{}
    S.fieldDraft,S.bioDraft,S.fromMessages,S.openThread=nil,nil,nil,nil
    S.visible,S.person,S.draft,S.bio,S.tab=nil,nil,nil,"","discover"
    if c and S.book then
        for _,r in ipairs(S.book) do
            if r.realm==c.id and r.region==c.region and r.name~=c.name then S.saved[r.name]=r end
        end
    end
end
function S.Remember(name)
    if not S.book or #S.book>=40 then return F:Toast("Address book full or unavailable") end
    if S.saved[name] or not S.Live(name) or not S.matches[name] then return F:Toast("Check this match first") end
    local r={name=name,region=S.scope.region,realm=S.scope.id}
    S.saved[name]=r
    table.insert(S.book,r)
    F:Toast("Name saved on this character")
end
local function groupRoute()
    if not LE_PARTY_CATEGORY_INSTANCE or not LE_PARTY_CATEGORY_HOME then return end
    local inst=read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE)
    if inst==true then return "INSTANCE_CHAT",LE_PARTY_CATEGORY_INSTANCE end
    if inst==false and read(IsInGroup,LE_PARTY_CATEGORY_HOME)==true then
        local raid=read(IsInRaid,LE_PARTY_CATEGORY_HOME)
        if type(raid)=="boolean" then return raid and "RAID" or "PARTY",LE_PARTY_CATEGORY_HOME end
    end
end
local function inRoster(channel,name,c,snapshot)
    if channel=="GUILD" then return read(IsInGuild)==true and S.Online("guild",name,c,snapshot) end
    if channel=="WHISPER" then
        return S.saved[name] or S.matches[name] or S.Online("wow",name,c,snapshot) or S.Online("bnet",name,c,snapshot)
            or S.Online("guild",name,c,snapshot) or inRoster("GROUP",name,c)
    end
    local kind,cat=groupRoute()
    if not kind or (channel~="GROUP" and channel~=kind) then return end
    local raid,n=read(IsInRaid,cat),read(GetNumGroupMembers,cat)
    if type(raid)~="boolean" or not number(n,40) then return end
    for i=1,raid and n or n-1 do
        local unit=(raid and "raid" or "party")..i
        local who=unitName(unit,c.realm)
        if who==name and read(UnitIsConnected,unit)==true then return true end
    end
end
local function stamp()
    local t=read(GetServerTime)
    if number(t,9999999999) then return t end
end
local function active()
    return S.visible and open() and same(context(),S.scope) and chat()
end
function S.Live(name,snapshot)
    local p=S.peers[name]
    if active() and p and p.untilTime>GetTime() and not S.blocked[name] and allowed(name)
        and inRoster(p.route,name,S.scope,snapshot) then return p end
end
-- A rotating local session ID links likes to the exact two opt-ins. The game
-- supplies the sender and route. Packets never supply an action target.
local function transmit(route,op,data,who)
    local t=stamp()
    if not t or not active() or (who and not allowed(who)) then return false end
    local c=S.scope
    local msg=table.concat({op,t,c.region,c.id,c.team,S.id,data or ""},":")
    if #msg>240 then return false end
    local result=read(C_ChatInfo.SendAddonMessageLogged,prefix,msg,route,who)
    return result==true or result==0
end
-- Local art only. No image, GUID, file path or preference is sent. The
-- optional short tag fits inside the beta 2 public bio budget.
local breeds={Human=0,Dwarf=2,NightElf=4,Gnome=6,Orc=8,Scourge=10,Undead=10,Tauren=12,Troll=14}
local raceName={"Human","Dwarf","Night Elf","Gnome","Orc","Undead","Tauren","Troll"}
local lens={DRUID=16,HUNTER=17,MAGE=18,PALADIN=19,PRIEST=20,ROGUE=21,SHAMAN=22,WARLOCK=23,WARRIOR=24}
local function look()
    local _,race=read(UnitRace,"player")
    local sex=read(UnitSex,"player")
    if breeds[race] and (sex==2 or sex==3) then return breeds[race]+sex-2 end
end
local function album(person)
    local class=lens[person.class]
    if not class then return end
    -- Stable for this opt-in. Pull a fresh set after a new session.
    local seed=91
    local key=(person.name or "").."/"..(person.session or "").."/"..person.class
    for i=1,#key do seed=(seed*131+key:byte(i))%2147483647 end
    local function pick(n) seed=seed*48271%2147483647 return seed%n end
    local a,b=pick(20),pick(19)
    if b>=a then b=b+1 end
    if person.look and person.look>=0 and person.look<=15 then
        return {{person.look,a},{person.look,b},{class,pick(20)}}
    end
    local c=pick(18)
    for _,k in ipairs({math.min(a,b),math.max(a,b)}) do if c>=k then c=c+1 end end
    return {{class,a},{class,b},{class,c}}
end
S.Album=album
local function picture(scene,x,y,w,h)
    local sheet,id=scene[1],scene[2]
    local art=F:Image(x,y,w,h,P.media.."Match\\"..string.format("%02d.blp",sheet))
    local left,top=(id%4)/4,math.floor(id/4)/5
    local ratio=w/h
    local u=.25*math.min(1,ratio)*.95
    local v=.20*math.min(1,1/ratio)*.95
    -- Favor the top of a wide crop so the face survives the phone story view.
    if art.SetTexCoord then art:SetTexCoord(left+.125-u/2,left+.125+u/2,top+.005+(.19-v)*.1,top+.005+(.19-v)*.1+v) end
    return art
end
local function own()
    local _,class=read(UnitClass,"player")
    return album({class=class,name=S.scope and S.scope.name,session=S.id or "preview",look=look()})
end
local function profile()
    local _,class=read(UnitClass,"player")
    local level=read(UnitLevel,"player")
    if not classes[class] or not number(level,255) or not LE_PARTY_CATEGORY_HOME then return end
    local grouped=read(IsInGroup,LE_PARTY_CATEGORY_HOME)
    if type(grouped)~="boolean" then return end
    local bio,style=S.bio,look()
    if style and #bio<=137 then bio=string.format("[iP%02d] ",style)..bio end
    return table.concat({class,level,S.field,grouped and 1 or 0,bio},":")
end
-- One-field probe. 0 ready, 1 character, 2 realm, 3 region, 4 faction,
-- 5 logged transport, 6 restricted chat, 7 class/level/group, 8 clock,
-- 9 unreadable. Never include names, rosters, profile text or identifiers.
local identityCode={["character name"]=1,["realm ID"]=2,region=3,faction=4}
local function diagnostic()
    local c,missing=context()
    if not c then return identityCode[missing] or 9 end
    if not S.ready then return 5 end
    if not chat() then return 6 end
    if not profile() then return 7 end
    if not stamp() then return 8 end
    return 0
end
function S.Diagnostic()
    local ok,n=pcall(diagnostic)
    return ok and n or 9
end
local function announce(hide)
    local data=not hide and profile()
    if not hide and not data then return end
    local kind=groupRoute()
    local sent=0
    for _,route in ipairs(routes) do
        if (route=="GUILD" and read(IsInGuild)==true) or route==kind then
            if transmit(route,hide and "X" or "P",data) then sent=sent+1 end
        end
    end
    return sent
end
function S.Share(name)
    local data=profile()
    if not active() or not data or not allowed(name) or S.blocked[name] or not inRoster("WHISPER",name,S.scope) then
        return F:Toast("Turn on Match and check this contact")
    end
    if (S.direct or 0)>GetTime() then return F:Toast("Wait a few seconds") end
    S.direct=GetTime()+5
    F:Toast(transmit("WHISPER","Q",data,name) and "Profile offered to this contact" or "Profile unavailable")
end
local function withdraw(name)
    if S.detail and S.detail.name==name then S.detail=nil end
    if S.threads["match:"..name] then S.inboxDirty=true S.DropThread("match:"..name) end
    local peer=S.peers[name]
    if peer and peer.notice then F:DismissNote(peer.notice) end
    S.peers[name],S.matches[name],S.stars["match:"..name]=nil,nil,nil
    if S.person and S.person.source=="match" and S.person.name==name then
        S.person,S.paint,S.editing=nil,nil,nil
    end
    S.dirty=true
end
function S.Forget(name)
    if S.Live(name) then transmit("WHISPER","X","",name) end
    if S.book then
        for i=#S.book,1,-1 do
            local r=S.book[i]
            if r.name==name and r.realm==S.scope.id and r.region==S.scope.region then table.remove(S.book,i) end
        end
    end
    S.saved[name],S.blocked[name]=nil,true
    withdraw(name)
    S.person=nil
end
function S.Hide()
    if active() then
        announce(true)
        local left=6
        for name,p in pairs(S.peers) do
            if left>0 and (p.mine or p.route=="WHISPER") then
                transmit("WHISPER","X","",name)
                left=left-1
            end
        end
    end
    for name in pairs(S.peers) do withdraw(name) end
    S.visible,S.pass,S.matches,S.tab,S.person,S.id=false,{},{},"discover",nil,nil
end
local function match(p)
    if p.mine and p.theirs and not S.matches[p.name] then
        S.matches[p.name]=true
        if F.mode=="awake" and F.app=="match" and S.tab=="discover" and not S.person then
            S.person={name=p.name,source="match",mutual=true,session=p.session,online=true,grouped=p.grouped}
        end
        p.notice=F:Notify("match","You matched!","Open Match to choose your next step.","match")
        S.dirty=true
    end
end
local function receive(tag,msg,channel,sender)
    if not S.visible or not safe(tag) or tag~=prefix or not plain(msg,240) or not safe(channel)
        or not safe(sender) or not active() then return end
    local c,t=S.scope,stamp()
    local name=localName(sender,c.realm)
    if not t or not name or name==c.name or S.blocked[name] or not allowed(name) then return end
    local op,when,region,id,team,sid,data=msg:match("^([PQLX]):(%d+):(%d+):(%d+):(%a+):(%d+):(.*)$")
    if not op or #sid<10 or #sid>20 or math.abs(t-tonumber(when))>15 or tonumber(region)~=c.region
        or tonumber(id)~=c.id or team~=c.team then return end
    local old=S.peers[name]
    if op=="X" then
        if old and old.session==sid and (channel=="WHISPER" or channel==old.route) then
            S.closed[name]=sid
            withdraw(name)
        end
        return
    end
    if op=="L" then
        if channel=="WHISPER" and old and old.session==sid and data==S.id and not old.theirs and S.Live(name) then
            old.theirs=true
            match(old)
        end
        return
    end
    if (op=="Q" and channel~="WHISPER") or (channel~="WHISPER" and channel~="PARTY"
        and channel~="GUILD" and channel~="RAID" and channel~="INSTANCE_CHAT") then return end
    local class,level,field,grouped,bio=data:match("^(%u+):(%d+):(%d):([01]):(.*)$")
    level,field=tonumber(level),tonumber(field)
    if not classes[class] or not number(level,255) or not fields[field] or not plain(bio,144)
        or (bio~="" and not bio:find("[%w\128-\255]")) or S.closed[name]==sid
        or (old and (tonumber(when)<old.when or old.session==sid and old.when==tonumber(when) and op=="P"))
        or (not old and total(S.peers)>=100) or not inRoster(channel,name,c) then return end
    if old and old.session~=sid then withdraw(name) old=nil end
    local p=old or {name=name,session=sid}
    local marker=tonumber(bio:match("^%[iP(%d%d)%] ") or "")
    if marker and marker<=15 then bio=bio:sub(8) else marker=nil end
    if p.class~=class or p.look~=marker then p.pic=1 S.dirty=true end
    p.look=marker
    if not old or p.level~=level or p.bio~=bio or p.grouped~=(grouped=="1") or p.field~=field then S.dirty=true end
    p.class,p.level,p.field,p.grouped,p.bio=class,level,field,grouped=="1",bio
    -- A paired like includes a direct card. It must not replace an
    -- authoritative guild presence check with just the packet timestamp.
    if not old or channel~="WHISPER" or p.route~="GUILD" then p.route=channel end
    p.when,p.untilTime=tonumber(when),GetTime()+95
    S.peers[name]=p
    -- A directed offer only creates a card. Only Like or Share can answer it.
end
local function choose(p,like)
    if not S.open() or F.app~="match" or S.tab~="discover" or S.person or S.Live(p.name)~=p
        or S.pass[p.name] or p.mine then return F:Toast("Check this profile again") end
    if like then
        local data=profile()
        if not data or not transmit("WHISPER","P",data,p.name)
            or not transmit("WHISPER","L",p.session,p.name) then return F:Toast("Like unavailable") end
        p.mine=true
        match(p)
        if not p.theirs then F:Toast("Liked. Waiting for mutual interest.") end
    else S.pass[p.name]=true end
    F:Refresh()
end
local function enable()
    if not open() or not S.scope or not same(context(),S.scope) then return F:Toast("Check your character again") end
    if not S.ready then return F:Toast("Logged profile sharing unavailable") end
    if not chat() then return F:Toast("Chat restricted here") end
    if not profile() then return F:Toast("Check class, level and group") end
    if not stamp() then return F:Toast("Server time unavailable") end
    S.visible,S.tab,S.closed=true,"discover",{}
    S.id=stamp()..string.format("%06d",math.floor(GetTime()*1000)%1000000)
    S.next=GetTime()+40
    local sent=announce()
    if sent==0 then F:Toast("Use Share in Contacts or join a group") end
    F:Refresh()
end
local function center(y,h,t,size,col)
    return F:Text(17,y,342,h,t,size or 16,col or F.fg,"CENTER")
end
function S.Wrap(x,y,w,h,text,size,col,align)
    local f=F:Text(x,y,w,h,"",size,col,align)
    f:SetWordWrap(true)
    if f.SetNonSpaceWrap then f:SetNonSpaceWrap(true) end
    f:SetText(text)
    return f
end
local function myClass()
    local _,class=read(UnitClass,"player")
    local level=read(UnitLevel,"player")
    return (classes[class] or "Class unavailable")..(number(level,255) and "  ·  Level "..level or "")
end
local function cupid(x,y,size)
    F:Image(x,y,size,size,P.media.."Phone\\match.tga")
end
S.cupid=cupid
local function intro()
    local deck=own()
    if deck then
        picture(deck[3],17,83,94,174)
        picture(deck[1],116,77,144,186)
        picture(deck[2],265,83,94,174)
    else
        S.Face("1",39,87,142)
        S.Face("2",196,87,142)
    end
    cupid(162,221,52)
    center(278,36,"Find your PvP match",26)
    center(318,24,"One teammate. Three little stories.",16,F.dim)
    F:Box(16,352,344,123,F.card)
    F:Text(31,360,316,27,"My profile is hidden",18)
    S.Wrap(31,391,315,74,"While on, your guild and group get your name, class, level, race and appearance, goal, group status and bio in logged add-on messages.",15,F.fg,"LEFT")
    F:Button(18,486,340,48,"Turn on Match",enable,pink,"ffffff",19)
    F:Button(18,542,340,44,"Edit my profile",function() S.tab="profile" F:Refresh() end)
    center(593,24,"Illustrated locally. No player photos sent.",15,F.dim)
end
local function edit()
    local deck=own()
    if deck then
        for i,item in ipairs(deck) do picture(item,27+(i-1)*109,82,102,98) end
    else S.Face("self",139,81,98) end
    center(190,30,myClass(),22)
    center(227,22,"What would you like to play?",16,F.dim)
    local editBox,generation=nil,F.generation
    local function save(turnOn)
        if not S.ActiveInput(editBox,generation) or F.app~="match" or S.tab~="profile" then return end
        local value=read(editBox.GetText,editBox)
        if not plain(value,144) or value~="" and not value:find("[%w\128-\255]") then
            return F:Toast("Use plain text up to 144 bytes")
        end
        S.bio,S.field=value,S.fieldDraft or S.field
        S.fieldDraft=nil
        if turnOn then return enable() end
        if S.visible and active() and (S.edited or 0)<=GetTime() then
            S.edited=GetTime()+10
            announce()
        end
        F:Toast("Saved for this session")
    end
    editBox=F:Input(18,259,340,45,S.bioDraft or S.bio,84,function() save(false) end,"Short PvP message")
    S.editor=editBox
    F:Button(18,316,340,42,fields[S.fieldDraft or S.field],function()
        S.fieldDraft=(S.fieldDraft or S.field)%#fields+1
        S.bioDraft=read(editBox.GetText,editBox)
        F:Refresh()
    end)
    if S.bioDraft then editBox:SetText(S.bioDraft) S.bioDraft=nil end
    S.Wrap(20,370,336,60,"Sample album. Race and appearance go to your guild and group with the profile every 40s. Anyone there with the prefix can read it.",15,F.dim,"CENTER")
    F:Button(18,445,340,44,"Save profile",function() save(false) end,pink,"ffffff",18)
    local visible=S.visible
    F:Button(18,501,340,44,visible and "Hide my profile" or "Save and turn on Match",function()
        if visible then S.Hide() F:Refresh() else save(true) end
    end)
    S.Wrap(20,553,336,63,"Hiding clears session matches, drafts and likes. Remembered names stay in Contacts. Remote cards can take 95 seconds to expire.",14,F.dim,"CENTER")
end
local function discover()
    if not S.visible then return intro() end
    -- Share a roster snapshot only for this paint. Actions always recheck the selected player.
    local candidate,n,snapshot=nil,0,{}
    for name,p in pairs(S.peers) do
        if not p.mine and not S.pass[name] and (not S.priest or p.class=="PRIEST") and S.Live(name,snapshot) then
            n=n+1
            if not candidate or name<candidate.name then candidate=p end
        end
    end
    for i,label in ipairs({"All classes","Priests"}) do
        local priest=i==2
        local selected=(not not S.priest)==priest
        F:Button(14+(i-1)*107,80,100,35,label,function() S.priest=priest F:Refresh() end,
            selected and pink or F.card,selected and "ffffff" or F.fg,15)
    end
    F:Text(231,80,131,35,n.." available",15,F.dim,"RIGHT")
    local p=candidate
    if not p then
        S.detail=nil
        cupid(137,160,102)
        center(284,34,"All caught up",26)
        S.Wrap(24,328,328,68,"Looking for players with Match on in your guild and group. You can also share your profile from Contacts.",16,F.dim,"CENTER")
        if next(S.pass) then
            F:Button(22,420,332,43,"Review skipped players",function() S.pass={} S.priest=false F:Refresh() end)
        end
        F:Button(22,474,332,44,"View matches",function() S.tab="matches" F:Refresh() end,pink,"ffffff")
        F:Button(22,532,332,42,"Open Contacts",function() F:Open("contacts") end)
        return
    end
    if S.detail==p then
        local function closeAlbum() S.detail=nil F:Refresh() end
        F:Title("Match",closeAlbum)
        local deck=album(p)
        for i,item in ipairs(deck) do picture(item,14+(i-1)*117,125,113,116) end
        center(260,31,p.name,22)
        center(295,25,classes[p.class].."   ·   Level "..p.level.."   ·   "..fields[p.field],15,F.dim)
        S.Wrap(21,329,334,167,p.bio~="" and p.bio or "No bio yet.",18,F.fg,"CENTER")
        F:Button(17,520,342,52,"Back to profile",closeAlbum,pink,"ffffff",18)
        return
    end
    S.detail=nil
    local deck=album(p)
    local which=p.pic or 1
    local art=picture(deck[which],17,120,342,254)
    local function browse(step)
        if S.Live(p.name)~=p or S.person or F.app~="match" or S.tab~="discover" then return end
        p.pic=(which-1+step)%3+1
        F:Refresh()
    end
    local function swipe(dx,dy)
        if math.abs(dx)>math.max(36,math.abs(dy)*1.25) then browse(dx<0 and 1 or -1) end
    end
    for i=1,3 do
        local b=F:Image(27+(i-1)*108,128,105,5,P.media.."Phone\\Row.tga")
        b:SetAlpha(i==which and 1 or .45)
    end
    local left=F:Button(17,120,171,254,"",function() browse(-1) end,false)
    local right=F:Button(188,120,171,254,"",function() browse(1) end,false)
    F:Swipe(left,swipe)
    F:Swipe(right,swipe)
    local flag=F:Button(26,335,121,29,(deck[which][1]>=16 and "Class" or "Story").."   "..which.." / 3",function() browse(1) end,"231731","ffffff",14)
    F:Swipe(flag,swipe)
    F:Box(17,367,342,141,"34182f")
    F:Text(30,377,251,29,p.name,21,"ffffff")
    F:Text(274,377,71,29,"Online",14,"88ffcb","RIGHT")
    local kind=p.look and ("  ·  "..raceName[math.floor(p.look/2)+1]) or ""
    F:Text(30,405,318,22,"Lv "..p.level..kind.."  ·  "..classes[p.class]..(p.grouped and "  ·  Party" or ""),15,"ffda94")
    F:Text(30,430,312,22,fields[p.field],15,"ffacce")
    local bioLine=S.Wrap(30,454,315,46,p.bio~="" and p.bio or "No bio yet.",15,"ffffff","LEFT")
    local hit=F:Button(17,377,342,131,"",function()
        if S.Live(p.name)==p then S.detail=p F:Refresh() end
    end,false)
    local hint=F:Text(29,458,318,34,"",21,"ffffff","CENTER")
    hit.phoneMove=function(_,dx,dy)
        local selected=math.abs(dx)>math.max(60,math.abs(dy)*1.35)
        bioLine:SetAlpha(selected and 0 or 1)
        hint:SetText(selected and (dx>0 and "Like" or "Pass") or "")
        if not P.db.reduce then art:SetAlpha(selected and .5 or 1) end
    end
    F:Swipe(hit,function(dx,dy)
        art:SetAlpha(1)
        bioLine:SetAlpha(1)
        hint:SetText("")
        if math.abs(dx)>math.max(60,math.abs(dy)*1.35) then choose(p,dx>0) end
    end)
    F:Button(17,519,154,51,"Pass",function() choose(p,false) end)
    F:Button(181,519,178,51,"Like",function() choose(p,true) end,pink,"ffffff",19)
    center(576,22,"Swipe art for photos. Tap bio for details.",15,F.dim)
    center(599,22,"Swipe bio left to pass, right to like.",14,F.dim)
end
S.edit,S.discover=edit,discover
F:Init(function()
    load()
    S.Scope(context())
    local frame=CreateFrame("Frame")
    local api=C_ChatInfo
    if api and type(api.SendAddonMessageLogged)=="function" then
        local result=read(api.RegisterAddonMessagePrefix,prefix)
        if result==true or result==0 or result==1 and read(api.IsAddonMessagePrefixRegistered,prefix)==true then
            local ok,registered=pcall(frame.RegisterEvent,frame,"CHAT_MSG_ADDON_LOGGED")
            S.ready=ok and registered~=false
        end
    end
    for _,event in ipairs({"GROUP_ROSTER_UPDATE","CHAT_MSG_WHISPER","GUILD_ROSTER_UPDATE",
        "FRIENDLIST_UPDATE","BN_FRIEND_INFO_CHANGED","IGNORELIST_UPDATE","BN_FRIEND_ACCOUNT_ONLINE",
        "BN_FRIEND_ACCOUNT_OFFLINE","PLAYER_ENTERING_WORLD","PLAYER_REGEN_ENABLED","PLAYER_GUILD_UPDATE",
        "CLUB_MEMBER_UPDATED","LEGACY_FRIEND_SYSTEM_STATUS_UPDATED"}) do
        pcall(frame.RegisterEvent,frame,event)
    end
    frame:SetScript("OnEvent",function(_,event,...)
        if event=="CHAT_MSG_ADDON_LOGGED" then receive(...)
        elseif S.OnEvent then S.OnEvent(event,...) end
    end)
end)
F:Tick(function(self,now)
    if S.visible and (not F.active or F.mode=="off" or P.demo or not P.db.hudEnabled) then S.Hide() end
    if (S.check or 0)>now then return end
    S.check=now+.8
    if S.visible then
        if now>=S.next then
            S.next=now+40
            if active() then announce() end
        end
        for name,p in pairs(S.peers) do if now>=p.untilTime then withdraw(name) end end
    end
    if next(S.pending) then S.Reconcile(now) end
    if S.inboxDirty then
        S.inboxDirty=nil
        if F.active and F.mode=="awake" and F.app=="messages" and not F.thread then F:Refresh() end
    end
    if S.dirty and F.mode=="awake" and F.active and (F.app=="match" or F.app=="contacts") then
        local typing=S.editing and (S.editing==true or read(S.editing.HasFocus,S.editing))
        if not typing and (not IsMouseButtonDown or not IsMouseButtonDown("LeftButton")) then
            S.dirty=nil
            F:Refresh()
        end
    end
end)
