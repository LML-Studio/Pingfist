-- Discovery is opt-in for this login. Only a second, explicit Remember
-- action may put a mutual contact's character name in per-character saves.
local _,P=...
local F=P.Phone
local L=P.L or function(text) return text end
local S={peers={},saved={},pending={},threads={},stars={},tab="discover",source="all",
    bio="",field=1,pass={},matches={},blocked={},faces={},portrait=0}
F.social=S
S.refreshWindow=45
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
    S.detail,S.card=nil,nil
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
        -- Saved and mutual names grant no presence. A direct card must still
        -- match a readable, online friend, guild member or current group.
        return S.Online("wow",name,c,snapshot) or S.Online("bnet",name,c,snapshot)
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
    if #bio>137 or not style and bio:match("^%[iP%d%d%] ") then return end
    if style then bio=string.format("[iP%02d] ",style)..bio end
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
    local peer=S.Live(name)
    local answer=S.matches[name] and peer and peer.requested
    if not transmit("WHISPER",answer and "P" or "Q",data,name) then return F:Toast("Profile unavailable") end
    if peer and S.matches[name] then
        peer.requested=nil
        F:Refresh()
    end
    F:Toast(answer and "Profile refreshed for this contact" or "Profile offered to this contact")
end
local function withdraw(name)
    if S.detail and S.detail.name==name then S.detail=nil end
    if S.card and S.card.name==name then S.card=nil end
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
    S.fieldDraft,S.bioDraft,S.editor=nil,nil,nil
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
    -- A fresh offer may arrive between expiry and the next cleanup tick.
    -- Retire the old consent and its private thread even if the sender never relogged.
    local now=GetTime()
    if old and (old.session~=sid or now>=old.untilTime) then withdraw(name) old=nil end
    local p=old or {name=name,session=sid}
    if p.stale then S.dirty=true p.stale=nil end
    if op=="Q" and S.matches[name] then p.requested=true S.dirty=true end
    local marker=tonumber(bio:match("^%[iP(%d%d)%] ") or "")
    if marker and marker<=15 then bio=bio:sub(8) else marker=nil end
    if p.class~=class or p.look~=marker then p.pic=1 S.dirty=true end
    p.look=marker
    if not old or p.level~=level or p.bio~=bio or p.grouped~=(grouped=="1") or p.field~=field then S.dirty=true end
    p.class,p.level,p.field,p.grouped,p.bio=class,level,field,grouped=="1",bio
    -- A paired like includes a direct card. It must not replace an
    -- authoritative guild presence check with just the packet timestamp.
    if not old or channel~="WHISPER" or p.route~="GUILD" then p.route=channel end
    p.when,p.untilTime=tonumber(when),now+95
    S.peers[name]=p
    -- A directed offer only creates a card. Only Like or Share can answer it.
end
local function choose(p,like)
    if not S.open() or F.app~="match" or S.tab~="discover" or S.person or S.card~=p or S.detail or S.Live(p.name)~=p
        or S.pass[p.name] or p.mine then return F:Toast("Check this profile again") end
    if like then
        local data=profile()
        if not data or not transmit("WHISPER","P",data,p.name)
            or not transmit("WHISPER","L",p.session,p.name) then return F:Toast("Like unavailable") end
        p.mine=true
        match(p)
        if not p.theirs then F:Toast("Liked. Waiting for mutual interest.") end
    else S.pass[p.name]=true end
    S.sponsor=((S.sponsor or 1)+1)%8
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
local function center(y,h,t,size,col,raw)
    return F:Text(17,y,342,h,t,size or 16,col or F.fg,"CENTER",raw)
end
function S.Wrap(x,y,w,h,text,size,col,align,raw)
    return F:Text(x,y,w,h,text,size,col,align,raw)
end
local function myClass()
    local _,class=read(UnitClass,"player")
    local level=read(UnitLevel,"player")
    return L(classes[class] or "Class unavailable")..(number(level,255) and "  ·  "..L("Level %d"):format(level) or "")
end
local function cupid(x,y,size)
    F:Image(x,y,size,size,P.media.."Phone\\match.tga")
end
S.cupid=cupid
-- Match has its own look. The phone theme resumes when leaving the Match screens.
local skin=P.media.."MatchUI\\"
local apricot,pearl="ffdc93","fff3ec"
local offers={
    {8,"Potion of Commitment","Lasts until the first wipe."},
    {9,"Blink & Sons Moving Co.","We lose sight of your boxes."},
    {10,"Portal Insurance","Wrong city? That's on us."},
    {11,"The Tipsy Healer","Two drinks. One tank. No threat."},
    {8,"Minor Healing Potion","For major red flags."},
    {9,"Hearth & Home","Skip the graveyard commute."},
    {10,"Spirit Healer Express","Come as you were."},
    {11,"Intellect on Tap","Great ideas sold separately."}
}
local function mark(index,x,y,size,color)
    local icon=F:Image(x,y,size,size,skin.."Marks.tga")
    local u,v=(index%4)/4,math.floor(index/4)/4
    if icon.SetTexCoord then icon:SetTexCoord(u+.002,u+.248,v+.002,v+.248) end
    if color then icon:SetVertexColor(P.rgb(color)) end
    return icon
end
-- Local jokes only. No links, focus, hit regions, click handlers or external traffic.
local function ticket(y,index)
    local offer=offers[1+index%#offers]
    F:Image(17,y,342,48,skin.."Voucher.tga")
    mark(offer[1],21,y+6,36)
    F:Text(68,y+4,242,21,offer[2],15,"551730")
    F:Text(68,y+24,242,18,offer[3],14,"61233b")
    F:Text(317,y+4,40,40,"AD",13,"611729","CENTER")
end
local function pill(icon,x,y,w,h,title,fn,active,size)
    F:Box(x,y,w,h,active and pink or F.card)
    local key=F:Button(x,y,w,h,title,fn,false,"ffffff",size or 17)
    if key.caption then
        local d=h<40 and 18 or 22
        local inset=h<40 and 6 or 12
        local glyph=mark(icon,x+inset,y+(h-d)/2,d,active and "ffffff" or "ffb3ca")
        if icon==12 and glyph.SetTexCoord then glyph:SetTexCoord(.248,.002,.752,.998) end
        P.at(key.caption,inset+d+1,0,w-inset-d-6,h)
        if P.FitPhone then P.FitPhone(key.caption,title,size or 17) end
    end
    return key
end
function S.MatchSkin()
    F.fg,F.dim,F.card="fffaf8","efcddb","512443"
    local back=F:Box(0,0,376,638,"ffffff")
    if back.SetTexture then back:SetTexture(skin.."Bloom.tga") end
end
local tabs={2,4,3}
function S.MatchTab(i,x,w,label,fn,selected)
    return pill(tabs[i],x,6,w,36,label,fn,selected,15)
end
local function framePhoto(scene,x,y,w,h,outline)
    F:Box(x-2,y-2,w+4,h+4,outline or "fda6c3")
    local photo=picture(scene,x,y,w,h)
    -- F:Image releases the borrower's mask when a pooled texture is reused.
    if F.body and F.body.CreateMaskTexture and photo.AddMaskTexture and photo.RemoveMaskTexture then
        pcall(function()
            local m=photo.letterShape or F.body:CreateMaskTexture()
            photo.letterShape=m
            if m:SetTexture(P.media.."Phone\\Card.tga")==false then return end
            m:ClearAllPoints()
            m:SetAllPoints(photo)
            photo:AddMaskTexture(m)
            photo.letterMask=m
        end)
    end
    return photo
end
function S.MatchFace(person,x,y,d)
    -- Keep the first story as the avatar only for that mutual session.
    -- A remembered name alone cannot restore anyone's old artwork.
    local name=person.name
    local peer=person.source=="match" and S.matches[name] and S.peers[name]
    if peer and peer.session==person.session and peer.untilTime>GetTime() and lens[peer.class] then
        return framePhoto(album(peer)[1],x,y,d,d)
    end
    return S.Face(name,x,y,d)
end
function S.MatchCrest(x,y,d)
    mark(7,x,y,d)
end
local function intro()
    local deck=own()
    if deck then
        framePhoto(deck[3],29,107,100,112)
        framePhoto(deck[2],247,107,100,112)
        framePhoto(deck[1],120,82,136,151,apricot)
    else
        S.Face("1",45,92,135)
        S.Face("2",196,92,135)
    end
    mark(7,161,202,54)
    center(258,35,"Find your PvP match",26,pearl)
    center(294,24,"Like each other to chat. You choose who to invite.",14,F.dim)
    F:Box(17,329,342,128,"32152e")
    mark(6,29,337,22,"ffb7cc")
    F:Text(59,335,286,25,"Hidden until you turn on Match",16,apricot)
    S.Wrap(30,361,316,91,"While on, your guild and group get your name, class, level, race, appearance, goal, group status and bio in logged messages every 40s. Sample art stays local.",15,F.fg,"LEFT")
    pill(1,17,467,342,46,"Turn on Match",enable,true,19)
    pill(3,17,522,342,40,"Edit my profile",function() S.tab="profile" F:Refresh() end)
    ticket(579,0)
end
local function edit()
    local deck=own()
    if deck then
        for i,item in ipairs(deck) do framePhoto(item,24+(i-1)*112,87,104,97) end
    else S.Face("self",139,84,98) end
    center(194,29,myClass(),22,pearl,true)
    center(225,24,S.visible and "A short bio. Bonus points for snacks." or "Sample art. A new set appears at opt-in.",15,F.dim)
    local editBox,generation=nil,F.generation
    local function save(turnOn)
        if not S.ActiveInput(editBox,generation) or F.app~="match" or S.tab~="profile" then return end
        local value=read(editBox.GetText,editBox)
        if not plain(value,137) or value~="" and not value:find("[%w\128-\255]") then
            return F:Toast("Use plain text up to 137 bytes")
        end
        if not look() and value:match("^%[iP%d%d%] ") then
            return F:Toast("Start your bio without a portrait tag")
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
    S.Wrap(20,364,336,73,"While on, your guild and group get your name, class, level, appearance, race, goal, group status and bio every 40s. Logged messages. Art stays local.",15,F.dim,"CENTER")
    pill(13,18,445,340,44,"Save profile",function() save(false) end,true,18)
    local visible=S.visible
    pill(6,18,501,340,44,visible and "Hide my profile" or "Save and turn on Match",function()
        if visible then S.Hide() F:Refresh() else save(true) end
    end)
    S.Wrap(20,553,336,70,"Hiding clears session matches, drafts and likes. Remembered names stay in Contacts. Remote cards can take 95 seconds to expire.",14,F.dim,"CENTER")
end
local lastPhoto
local function discover()
    if not S.visible then return intro() end
    -- Share a roster snapshot only for this paint. Actions always recheck the selected player.
    local candidate,n,snapshot,other=nil,0,{},false
    for name,p in pairs(S.peers) do
        if not p.mine and not S.pass[name] and S.Live(name,snapshot) then
            if not S.priest or p.class=="PRIEST" then
                n=n+1
                -- Peer objects are replaced on session change. Keep the exact
                -- card while eligible, even if an earlier name joins mid-read.
                if not candidate or p==S.card or candidate~=S.card and name<candidate.name then candidate=p end
            else other=true end
        end
    end
    S.card=candidate
    for i,label in ipairs({"All classes","Priests"}) do
        local priest=i==2
        local selected=(not not S.priest)==priest
        F:Button(14+(i-1)*107,80,100,35,label,function() S.priest=priest F:Refresh() end,
            selected and pink or F.card,selected and "ffffff" or F.fg,15)
    end
    F:Text(231,80,131,35,L("%d available"):format(n),15,F.dim,"RIGHT",true)
    local p=candidate
    if not p then
        S.detail=nil
        mark(7,157,154,62)
        center(226,37,other and "No priests here" or "All caught up",27,pearl)
        center(268,23,other and "The Light is out to lunch." or "Even the queue is in a queue.",16,apricot)
        S.Wrap(24,303,328,78,other and "Tap All classes to meet the other players who are ready to queue."
            or "Looking for players with Match on in your guild and group. You can share a profile from Contacts, too.",16,F.dim,"CENTER")
        if next(S.pass) then
            F:Button(22,395,332,42,"Review skipped players",function() S.pass={} S.priest=false F:Refresh() end)
        end
        pill(4,22,448,332,44,"View matches",function() S.tab="matches" F:Refresh() end,true)
        pill(3,22,504,332,42,"Open Contacts",function() F:Open("contacts") end)
        ticket(579,S.sponsor or 1)
        return
    end
    local kind=p.look and ("  ·  "..L(raceName[math.floor(p.look/2)+1])) or ""
    local resume=L("Level %d"):format(p.level)..kind.."  ·  "..L(classes[p.class])..(p.grouped and "  ·  "..L("Party") or "")
    if S.detail==p then
        local function closeAlbum() S.detail=nil F:Refresh() end
        F:Title("Match",closeAlbum)
        local deck=album(p)
        for i,item in ipairs(deck) do
            local index,x=i,18+(i-1)*116
            framePhoto(item,x,128,108,116,i==(p.pic or 1) and apricot or "c35f8a")
            F:Button(x,128,108,116,"",function()
                if S.detail==p and S.Live(p.name)==p then p.pic=index closeAlbum() end
            end,false)
        end
        center(257,31,p.name,23,pearl,true)
        center(290,25,resume,15,apricot,true)
        center(316,25,L(fields[p.field]).."  ·  "..L(S.PartyHint(p)),14,"ffbdd6",true)
        F:Box(17,354,342,141,"32152e")
        S.Wrap(28,359,320,131,p.bio~="" and p.bio or "No bio yet.",17,F.fg,"CENTER",p.bio~="")
        pill(12,17,510,342,46,"Back to profile",closeAlbum,true,18)
        ticket(579,S.sponsor or 1)
        return
    end
    S.detail=nil
    local deck=album(p)
    local which=p.pic or 1
    local art=framePhoto(deck[which],17,120,342,254,"752542")
    F:Image(17,120,342,388,skin.."Veil.tga")
    local fade=lastPhoto==p and not P.db.reduce
    lastPhoto=nil
    local function browse(step)
        if S.Live(p.name)~=p or S.person or F.app~="match" or S.tab~="discover" or S.detail then return end
        p.pic=(which-1+step)%3+1
        lastPhoto=p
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
    if fade then
        local generation,elapsed=F.generation,0
        art:SetAlpha(.66)
        left:SetScript("OnUpdate",function(button,dt)
            if F.generation~=generation or F.app~="match" then button:SetScript("OnUpdate",nil) return end
            elapsed=P.db.reduce and 1 or math.min(1,elapsed+dt/.18)
            art:SetAlpha(1-.34*(1-elapsed)^3)
            if elapsed>=1 then button:SetScript("OnUpdate",nil) end
        end)
    end
    F:Swipe(left,swipe)
    F:Swipe(right,swipe)
    local flag=F:Button(26,332,121,29,L("Photo").."   "..which.." / 3",function() browse(1) end,"341328","ffffff",14,true)
    F:Swipe(flag,swipe)
    F:Text(30,376,241,30,p.name,23,pearl,nil,true)
    mark(13,270,383,17,"88ffcb")
    F:Text(287,377,58,29,"Online",14,"88ffcb","RIGHT")
    F:Text(30,405,318,22,resume,15,apricot,nil,true)
    F:Text(30,429,291,22,fields[p.field],15,"ffacce")
    mark(12,325,430,20,"ffacce")
    local bioLine=S.Wrap(30,453,315,45,p.bio~="" and p.bio or "No bio yet.",15,"ffffff","LEFT",p.bio~="")
    local hit=F:Button(17,377,342,131,"",function()
        if S.Live(p.name)==p then S.detail=p F:Refresh() end
    end,false)
    local hint=F:Text(29,458,318,34,"",21,"ffffff","CENTER")
    hit.phoneMove=function(_,dx,dy)
        local selected=math.abs(dx)>math.max(60,math.abs(dy)*1.35)
        bioLine:SetAlpha(selected and 0 or 1)
        hint:SetText(selected and L(dx>0 and "Like" or "Pass") or "")
        if not P.db.reduce then art:SetAlpha(selected and .5 or 1) end
    end
    F:Swipe(hit,function(dx,dy)
        art:SetAlpha(1)
        bioLine:SetAlpha(1)
        hint:SetText("")
        if math.abs(dx)>math.max(60,math.abs(dy)*1.35) then choose(p,dx>0) end
    end)
    pill(0,17,514,154,38,"Pass",function() choose(p,false) end,false,17)
    pill(1,181,514,178,38,"Like",function() choose(p,true) end,true,19)
    center(553,25,"Swipe art for photos. Bio left to pass, right to like.",14,F.dim)
    ticket(581,S.sponsor or 1)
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
        if S.expiryHint and S.expiryHint.gen==F.generation then S.expiryHint.update(now)
        else S.expiryHint=nil end
        if now>=S.next then
            S.next=now+40
            if active() then announce() end
        end
        for name,p in pairs(S.peers) do
            if now>=p.untilTime then withdraw(name)
            elseif p.untilTime-now<S.refreshWindow and not p.stale then
                p.stale=true
                if S.matches[name] then S.dirty=true end
            end
        end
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
