-- Offline only. Lua 5.1 from the repository root. Two isolated clients with
-- synthetic names, synthetic rosters and an in-memory add-on message bus.
local now=700
local hidden={}
local function client(name,other,db)
    local F={db=db or {},active=true,mode="awake",apps={},app="match",fg="fff",card="aaa",dim="eee"}
    local P={Phone=F,db={hudEnabled=true},media="test/",defaultMessages={}}
    local T={F=F,P=P,name=name,other=other,sent={},whispers={},invites={},buttons={},events={},
        group={},instance={},leader=true,capacity=3,region=1,realm=50,online=true,guild=true}
    local env=setmetatable({}, {__index=_G})
    T.env=env
    env.LE_PARTY_CATEGORY_HOME=1
    env.LE_PARTY_CATEGORY_INSTANCE=2
    env.MAX_PARTY_MEMBERS=T.capacity
    env.WOW_PROJECT_ID=3
    env.BNET_CLIENT_WOW="WoW"
    function env.GetTime() return now end
    function env.GetServerTime() return 1800000000+math.floor(now) end
    function env.issecretvalue(v) return v==hidden end
    function env.canaccessvalue(v) return v~=hidden end
    function env.GetRealmID() return T.realm end
    function env.GetCurrentRegion() return T.region end
    function env.GetNormalizedRealmName() return "TestPvP" end
    function env.UnitFactionGroup() return "Alliance" end
    function env.UnitFullName(token)
        if token=="player" then return name,"TestPvP" end
        local roster=#T.instance>0 and T.instance or T.group
        return roster[tonumber(token:match("(%d+)$"))],"TestPvP"
    end
    function env.UnitLevel() return 60 end
    function env.UnitClass() return "Priest","PRIEST" end
    function env.UnitIsConnected() return T.online end
    function env.InCombatLockdown() return T.combat or false end
    function env.UnitIsGroupLeader() return T.leader end
    function env.IsInGroup(cat) return env.GetNumGroupMembers(cat)>0 end
    function env.GetNumGroupMembers(cat)
        local roster=cat==2 and T.instance or T.group
        return #roster==0 and 0 or #roster+1
    end
    function env.IsInGuild() return T.guild end
    function env.IsInRaid() return false end
    function env.GetNumGuildMembers() return 3 end
    function env.GetGuildRosterInfo(i)
        return ({other,"Guild One",name})[i],nil,nil,60,"Priest",nil,nil,nil,T.online,nil,nil,nil,nil,false
    end
    function env.BNGetNumFriends() return 3 end
    env.C_BattleNet={
        GetFriendNumGameAccounts=function() return 1 end,
        GetFriendGameAccountInfo=function(i)
            return {clientProgram="WoW",wowProjectID=3,characterName=({"Battle One","Away Two","Offline Three"})[i],
                realmID=50,isOnline=i~=3,isAppearOffline=false,factionName="Alliance",
                isInCurrentRegion=i~=2,regionID=i==2 and 3 or 1}
        end,
    }
    env.C_FriendList={
        IsIgnored=function(who) return who==T.ignored end,
        IsLegacyFriendSystemEnabled=function() return true end,
        GetNumFriends=function() return 2 end,
        GetFriendInfoByIndex=function(i)
            return {name=i==1 and "Friend One" or "Friend Two",connected=T.online,level=60}
        end,
    }
    env.C_PartyInfo={
        CanInvite=function() return T.leader end,
        InviteUnit=function(who) table.insert(T.invites,who) end,
    }
    env.C_ChatInfo={
        InChatMessagingLockdown=function() return T.lockdown or false end,
        RegisterAddonMessagePrefix=function() return 0 end,
        SendAddonMessageLogged=function(prefix,payload,channel,who)
            assert(#payload<=240)
            if T.refuse then return 4 end
            table.insert(T.sent,{prefix,payload,channel,name.."-TestPvP",who})
            return 0
        end,
        SendChatMessage=function(text,channel,_,who)
            assert(channel=="WHISPER")
            table.insert(T.whispers,{text,who})
        end,
    }
    function env.CreateFrame()
        return {RegisterEvent=function(_,event) T.events[event]=true end,
            SetScript=function(_,slot,fn) assert(slot=="OnEvent") T.event=fn end}
    end
    function P.at() end
    function P.rgb() return 1,1,1 end
    function F:Register(id,fn) self.apps[id]=fn end
    function F:Init(fn) self.initializer=fn end
    function F:Tick(fn) self.tick=fn end
    function F:Title(title,back) T.title,T.back=title,back end
    function F:Toast(text) T.toast=text end
    function F:Notify() T.notes=(T.notes or 0)+1 end
    function F:Sound() end
    local function control(text)
        return {value=text,SetText=function(s,v) s.value=v end,GetText=function(s) return s.value end,
            SetWordWrap=function() end,SetAlpha=function(s,v) s.alpha=v end,HasFocus=function() return false end,
            SetTextColor=function() end,SetVertexColor=function() end,
            SetScript=function(s,k,v) s[k]=v end,GetScript=function(s,k) return s[k] end}
    end
    local function bounds(x,y,w,h)
        assert(x>=0 and y>=0 and x+w<=376 and y+h<=640)
    end
    function F:Box(...) bounds(...) return control() end
    function F:Image(x,y,w,h,path)
        bounds(x,y,w,h)
        local image=control(path)
        if y==120 and h==254 then T.cardArt=image end
        return image
    end
    function F:Text(x,y,w,h,text)
        bounds(x,y,w,h)
        local item=control(text)
        table.insert(T.text,item)
        return item
    end
    function F:Button(x,y,w,h,text,fn)
        bounds(x,y,w,h)
        local item=control(text)
        item.x,item.y,item.text,item.fn=x,y,text,fn
        table.insert(T.buttons,item)
        return item
    end
    function F:Swipe(b,fn) b.swipe=fn T.swipe=fn end
    function F:Input(x,y,w,h,text,_,fn)
        bounds(x,y,w,h)
        local box=control(text)
        box.enter=fn
        T.input=box
        return box
    end
    function F:Open(id) self.app=id self:Refresh() end
    function F:Refresh()
        self.generation=(self.generation or 0)+1
        T.buttons,T.text,T.input,T.swipe={},{},nil,nil
        self.apps[self.app](self)
    end
    function T:button(label)
        for _,b in ipairs(self.buttons) do if b.text==label then return b end end
    end
    function T:has(text)
        for _,v in ipairs(self.text) do if v.value==text then return true end end
        return false
    end
    function T:click(label)
        local b=assert(self:button(label),"Missing "..label.." in "..self.title)
        b.fn(b,"LeftButton")
    end
    function T:deliver(receiver)
        for _,packet in ipairs(self.sent) do
            if not packet[5] or packet[5]==receiver.name then receiver.event(nil,"CHAT_MSG_ADDON_LOGGED",unpack(packet)) end
        end
        self.sent={}
    end
    function T:tick() F:tick(now) end
    for _,file in ipairs({"Messages","Social","Contacts"}) do
        setfenv(assert(loadfile("iPeel/"..file..".lua")),env)("iPeel",P)
    end
    F:initializer()
    T.S=F.social
    F:Refresh()
    return T
end
local function step(n,...)
    now=now+n
    for _,t in ipairs({...}) do t:tick() end
end
local a=client("First Hero","Next Player")
local b=client("Next Player","First Hero")
assert(not a.S.visible and not b.S.visible and #a.sent==0)
a:click("My profile")
a.input:SetText("Flags and support")
a:click("Save profile")
assert(not a.S.visible and a.S.bio=="Flags and support")
a:click("Discover")
a:click("Turn on Match")
assert(#a.sent==1 and a.sent[1][3]=="GUILD")
local hello=a.sent[1]
a:deliver(b)
assert(not next(b.S.peers))
b:click("Turn on Match")
b.event(nil,"CHAT_MSG_ADDON_LOGGED",hello[1],hello[2],"GUILD",hidden)
b.event(nil,"CHAT_MSG_ADDON_LOGGED",hello[1],hello[2],"GUILD","First Hero-Other")
b.event(nil,"CHAT_MSG_ADDON_LOGGED",hello[1],hello[2],"GUILD","Outside Player")
b.event(nil,"CHAT_MSG_ADDON_LOGGED",hello[1],hello[2].."|H","GUILD",hello[4])
b.event(nil,"CHAT_MSG_ADDON_LOGGED",hello[1],hello[2]:gsub(":1:50:",":3:50:"),"GUILD",hello[4])
assert(not next(b.S.peers))
b.event(nil,"CHAT_MSG_ADDON_LOGGED",unpack(hello))
b:deliver(a)
step(1,a,b)
assert(a.swipe and b.swipe)
a.swipe(10,0)
a.swipe(80,100)
assert(not next(a.S.pass))
a.swipe(-80,2)
assert(a.S.pass[b.name])
a:click("Review skipped players")
a:click("Priests")
assert(a.swipe)
a.swipe(90,5)
assert(#a.invites==0 and #a.whispers==0 and not next(a.S.matches))
local stale=a.sent[2]
a:deliver(b)
assert(not next(b.S.matches))
b:click("Like")
b:deliver(a)
step(1,a,b)
assert(a.S.matches[b.name] and b.S.matches[a.name] and a.notes==1 and b.notes==1)
assert(b:has("Bio · Flags and support") and #b.S.threads["match:"..a.name].lines==0)
assert(#a.F.db.social.remembered==0 and a.title=="You matched!")
b.event(nil,"CHAT_MSG_ADDON_LOGGED",unpack(stale))
assert(b.notes==1)
a:click("Save name")
assert(#a.F.db.social.remembered==1 and a.F.db.social.remembered[1].name==b.name)
a:click("Star")
for _,label in ipairs({"Hey, up for a group?","Want to duo?","Join our five-player group?","One more game?"}) do
    a:click(label)
    step(1,a)
end
a.input.enter("Ready soon?")
assert(#a.whispers==5 and a.whispers[5][2]==b.name and #a.invites==0)
a.input:SetText("Keep my draft")
a.input:OnTextChanged(true)
a.event(nil,"CHAT_MSG_WHISPER","Yes",b.name)
assert(a.input:GetText()=="Keep my draft")
a.event(nil,"CHAT_MSG_WHISPER",hidden,b.name)
a.event(nil,"CHAT_MSG_WHISPER","hello|H",b.name)
assert(#a.S.threads["match:"..b.name].lines==6)
a:click("Check status")
assert(a.input:GetText()=="Keep my draft")
local send=a:button("Send").fn
step(1,a)
a.lockdown=true send() a.lockdown=false
a.input.enter("/invite Unrelated")
assert(#a.whispers==5)
local invite=a:button("Invite").fn
a.online=false invite() a.online=true
a.leader=false invite() a.leader=true
a.combat=true invite() a.combat=false
a.realm=51 invite() a.realm=50
a.group={"Party A","Party B","Party C"} invite()
assert(#a.invites==0)
a.group={"Party A","Party B"}
invite()
assert(#a.invites==1 and a.S.pending[b.name])
a.F:Open("contacts")
assert(a.S.source=="all" and a:has("Friend One") and a:has("Guild One"))
a:click("Battle.net")
assert(a:has("Check region") and a:has("Offline") and a:has("Seats held"))
a:click("WoW")
assert(not a:button("Invite"))
a:click("Match")
a:click("Release hold")
assert(not next(a.S.pending))
a:click("WoW")
step(1,a)
a:click("Invite")
assert(#a.invites==2 and a.S.pending["Friend One"])
a.group[3]="Friend One"
a.event(nil,"GROUP_ROSTER_UPDATE")
assert(not next(a.S.pending))
a.group[3]=nil
a:click("Guild")
step(1,a)
a:click("Invite")
assert(#a.invites==3)
step(36,a,b)
assert(not next(a.S.pending))
a.F:Open("match")
a:click("My profile")
a.input:SetText("!!!")
a:click("Hide my profile")
a:deliver(b)
assert(not a.S.visible and not next(a.S.matches) and not next(b.S.matches))
assert(not next(a.S.threads) and a.S.saved[b.name])
a:click("Turn on Match")
b.event(nil,"CHAT_MSG_ADDON_LOGGED",unpack(stale))
assert(not next(b.S.matches))
local later=client(a.name,b.name,a.F.db)
assert(not later.S.visible and not next(later.S.threads) and later.S.saved[b.name])
later.F:Open("contacts")
later:click("Match")
assert(later:has("Re-match") and not later:button("Invite"))
later:click("")
later:click("Forget match")
later.F:Refresh()
later:click("Forget match")
assert(#later.F.db.social.remembered==1)
later:click("Forget match")
assert(#later.F.db.social.remembered==0)
local draft=client("Scout Amber","Scout Blue")
draft:click("Edit my profile")
draft.input:SetText("Flags and support")
draft:click("Any battleground")
assert(draft.S.field==1 and draft.S.fieldDraft==2)
draft:click("Save profile")
assert(draft.S.field==2 and not draft.S.fieldDraft)
draft:click("Save and turn on Match")
draft:click("My profile")
draft.input:SetText("Unsent edit")
draft:click("Warsong Gulch")
assert(draft:button("Arathi Basin") and draft.input:GetText()=="Unsent edit")
draft:click("Hide my profile")
assert(not draft.S.fieldDraft and not draft.S.bioDraft and not draft.S.editor)
draft:click("My profile")
assert(draft:button("Warsong Gulch") and draft.input:GetText()=="Flags and support")
print("PASS hiding discards edits and restores the saved profile")
local extra=client("Scout One","Scout Two")
extra.guild=false
extra.instance={"Scout Two"}
extra:click("Turn on Match")
assert(#extra.sent==1 and extra.sent[1][3]=="INSTANCE_CHAT")
local ally=client("Scout Two","Scout One")
ally.guild=false
ally.instance={"Scout One"}
ally:click("Turn on Match")
extra:deliver(ally)
assert(ally.S.peers[extra.name])
local peer=ally.S.peers[extra.name]
ally.S.matches[extra.name]=true
ally.S.threads["match:"..extra.name]={person={name=extra.name,source="match",session=peer.session},seq=1,lines={{body="Ready?"}}}
ally.F.apps.messages=function(f) ally.previews=#f:MessageContacts() end
ally.F:Open("messages")
assert(ally.previews==1)
step(100,ally)
assert(not next(ally.S.peers) and ally.previews==0)
ally.F.mode="off"
step(1,ally)
assert(not ally.S.visible)
local future={social={version=2,untouched=true}}
local blocked=client("Check Owner","Check Guest",future)
blocked.env.C_ChatInfo=nil
blocked:click("Turn on Match")
assert(not blocked.S.visible and future.social.untouched)
blocked.env.C_FriendList=nil
blocked.env.C_BattleNet=nil
blocked.F:Open("contacts")
assert(blocked:has("Guild One"))
blocked:click("Battle.net")
assert(blocked:has("Battle.net unavailable"))
blocked:click("WoW")
assert(blocked:has("WoW friends unavailable"))

-- The Camelot address helper accepts a surname in the second name slot.
-- A local player address remains distinct from an explicit foreign suffix.
local home=client("First Hero","Next Player")
local e=home.env
e.UnitFullName=function() return "First","Hero" end
assert(not home.S.context())
e.NameUtil={GetUnmodifiedUnitFullName=function(unit)
    if unit=="player" then return "First Hero" end
    return "Next Player"
end}
assert(home.S.context().name=="First Hero" and home.S.Diagnostic()==0)
e.GetNormalizedRealmName=function() return "" end
e.GetRealmName=function() return "Test PvP" end
e.GetRealmID=function() return 0 end
e.GetNativeRealmID=function() return 50 end
assert(home.S.context().realm=="Test PvP" and home.S.context().id==50)
e.GetNativeRealmID=nil
e.UnitGUID=function() return "Player-50-ACDC" end
assert(home.S.context().id==50)
e.LE_REALM_RELATION_SAME=1
e.UnitRealmRelationship=function() return 3 end
assert(not home.S.unitName("party1","Test PvP"))
e.UnitRealmRelationship=function() return 1 end
assert(home.S.unitName("party1","Test PvP")=="Next Player")
home.F:Refresh()
home:click("Turn on Match")
assert(home.S.visible and #home.sent==1)
home.event(nil,"CHAT_MSG_ADDON_LOGGED",hello[1],hello[2],"GUILD","Next Player-Foreign")
assert(not next(home.S.peers))
home.S.Hide()
e.NameUtil.GetUnmodifiedUnitFullName=function() return "Hero " end
e.UnitNameUnmodified=function() return "Hero","" end
assert(home.S.context().name=="Hero")
e.UnitNameUnmodified=function() return "Hero",hidden end
assert(home.S.Diagnostic()==1)
e.NameUtil=nil
e.RegionalUniqueNamesEnabled=function() return true end
e.Constants={CharacterNameSeparatorConsts={CHARACTERNAME_SURNAME_SEPARATOR=" "}}
e.UnitNameUnmodified=function() return "First","Hero" end
assert(home.S.context().name=="First Hero")
e.UnitNameUnmodified=function() return "First",hidden end
assert(home.S.Diagnostic()==1)
e.UnitNameUnmodified=function() return "First","Hero" end
e.UnitGUID=function() return hidden end
assert(home.S.Diagnostic()==2)
e.GetRealmID=function() return 50 end
home.region=hidden
assert(home.S.Diagnostic()==3)
home.region=1
e.UnitFactionGroup=function() error("unavailable") end
assert(home.S.Diagnostic()==4)
e.UnitFactionGroup=function() return "Alliance" end
home.S.ready=false
assert(home.S.Diagnostic()==5)
home.S.ready=true
home.lockdown=true
assert(home.S.Diagnostic()==6)
home.lockdown=false
e.UnitLevel=function() return hidden end
assert(home.S.Diagnostic()==7)
e.UnitLevel=function() return 60 end
e.GetServerTime=function() return nil end
assert(home.S.Diagnostic()==8)

-- Missing Match identity never empties unrelated lists. Restricted
-- contacts can be viewed but have no working invite or whisper control.
local unavailable=client("First Hero","Next Player")
local unavailableEnv=unavailable.env
unavailableEnv.UnitFactionGroup=function() return hidden end
local requests={wow=0,guild=0}
unavailableEnv.C_GuildInfo={GuildRoster=function() requests.guild=requests.guild+1 end}
unavailableEnv.C_FriendList.ShowFriends=function() requests.wow=requests.wow+1 end
unavailable.F:Refresh()
assert(unavailable:button("Check again") and not unavailable:button("Turn on Match"))
unavailable:click("Browse Contacts")
assert(requests.guild==1 and requests.wow==1)
assert(unavailable:has("Guild One") and unavailable:has("Friend One"))
for _,pair in ipairs({{"Battle.net","Battle One"},{"WoW","Friend Two"},{"Guild","Next Player"}}) do
    unavailable:click(pair[1])
    assert(unavailable:has(pair[2]) and not unavailable:button("Invite") and not unavailable:button(""))
end
assert(requests.guild==1 and requests.wow==1)
unavailable.event(nil,"GUILD_ROSTER_UPDATE")
step(1,unavailable)
assert(requests.guild==1 and requests.wow==1)
unavailableEnv.UnitFactionGroup=function() return "Alliance" end
unavailable.event(nil,"PLAYER_REGEN_ENABLED")
step(1,unavailable)
assert(unavailable:button("Invite"))

-- Independently available guild club, no account names, no unsafe fields.
local club=client("First Hero","Next Player")
club.env.BNGetNumFriends=nil
club.env.GetNumGuildMembers=function() return 0 end
club.env.C_FriendList.IsLegacyFriendSystemEnabled=function() return false end
club.env.Enum={ClubMemberPresence={Online=1,Away=3,Busy=4,Offline=5}}
club.env.C_Club={
    GetGuildClubId=function() return 1 end,
    GetClubMembers=function() return {1,2,3,4,5} end,
    GetMemberInfo=function(_,i)
        return {name=({"First Hero","Guild One",hidden,"Other Player-Elsewhere","|Hsecret"})[i],isSelf=i==1,presence=1}
    end,
}
club.F:Open("contacts")
assert(club:has("Guild One") and not club:has("Other Player") and not club:has("First Hero"))
assert(club:button("Invite") and not club:has("Friend One"))
club.env.C_Club.GetClubMembers=function() return hidden end
club.F:Refresh()
assert(not club:button("Invite"))

-- Direct conversations only exist after opening a chat. Whispers keep
-- their draft on arrival and are never placed in saved variables.
local chat=client("First Hero","Next Player")
chat.F.apps.messages=function() chat.title="Messages" end
chat.F:Open("contacts")
chat:click("WoW")
chat.event(nil,"CHAT_MSG_WHISPER","Private before opening","Friend One")
assert(#chat.F:MessageContacts()==0)
chat:click("")
chat.input:SetText("Draft")
chat.input:OnTextChanged(true)
for n=1,21 do chat.event(nil,"CHAT_MSG_WHISPER","Reply "..n,"Friend One-TestPvP") end
local thread=chat.S.threads["wow:Friend One"]
assert(#thread.lines==20 and thread.lines[1].body=="Reply 2" and thread.draft=="Draft")
for _=1,3 do chat.swipe(0,-200) end
assert(thread.older==3)
for _=1,3 do chat.swipe(0,200) end
assert(thread.older==0)
local staleSubmit=chat.input.enter
chat.input.IsVisible=function() return false end
staleSubmit("Hidden")
chat.F:Refresh()
staleSubmit("Reused")
local closedSubmit=chat.input.enter
chat.F:Open("messages")
closedSubmit("Dismissed")
assert(#chat.whispers==0 and thread.draft=="Draft")
chat.F:NewContactMessage()
assert(chat.F.app=="contacts" and not chat.S.person and chat.S.source=="all" and chat:has("Friend One"))
chat.F:Open("messages")
local preview=chat.F:MessageContacts()[1]
assert(preview.name=="Friend One" and preview.text=="Reply 21" and preview.at>0)
chat.ignored="Friend One"
assert(#chat.F:MessageContacts()==0)
preview.open()
assert(chat.F.app=="messages")
chat.ignored=nil
preview.open()
assert(chat.F.app=="contacts" and chat.input:GetText()=="Draft" and chat:button("Back to messages"))
chat.F.generation=chat.F.generation+1
chat.event(nil,"PLAYER_ENTERING_WORLD")
assert(chat.input:GetText()=="Draft" and chat.S.rendered==chat.F.generation)
chat.back()
assert(chat.F.app=="messages")
chat.env.C_FriendList.IsOnIgnoredList=function() return true end
chat.event(nil,"IGNORELIST_UPDATE")
assert(not next(chat.S.threads))
preview.open()
assert(chat.F.app=="messages" and not next(chat.F.db.social.remembered))

local cap=client("First Hero","Next Player")
cap.env.C_FriendList.GetNumFriends=function() return 1 end
local friend
cap.env.C_FriendList.GetFriendInfoByIndex=function() return {name=friend,connected=true} end
cap.F:Open("contacts")
cap:click("WoW")
for i=1,21 do
    friend="Contact "..string.char(64+i)
    cap.F:Refresh()
    cap:click("")
    step(1,cap)
    cap.input.enter("Message "..i)
    cap.back()
end
assert(cap.S.total(cap.S.threads)==20 and #cap.F:MessageContacts()==20)
assert(not cap.S.threads["wow:Contact A"] and cap.F:MessageContacts()[1].text=="Message 21")
assert(not next(cap.F.db.social.remembered))
print("PASS Forever surnames, identity codes, partial contacts, club fallback, live chat and 20 by 20 session bounds")
print("PASS iPeel Match and Contacts, paired clients, consent, privacy, source checks, identity, expiry, chat and party safety")
do
    local u=client("Astra","Lyra")
    local v=client("Lyra","Astra")
    u.env.UnitRace=function() return "Gnome","Gnome" end
    v.env.UnitRace=function() return "Human","Human" end
    u.env.UnitSex=function() return 3 end
    v.env.UnitSex=function() return 2 end
    u.S.bio="Tea after the flag?"
    u:click("Turn on Match")
    v:click("Turn on Match")
    u:deliver(v)
    v:deliver(u)
    step(1,u,v)
    local p=v.S.peers.Astra
    assert(p.look==7 and p.bio==u.S.bio and u.S.peers.Lyra.look==0)
    local function button(y,x)
        for _,b in ipairs(v.buttons) do if b.y==y and b.x==x then return b end end
        error("No button "..y)
    end
    button(120,188).swipe(-62,1)
    assert(p.pic==2)
    local driver=button(120,17)
    assert(driver.OnUpdate)
    for i=1,4 do driver:OnUpdate(1/60) end
    assert(v.cardArt.alpha>.66 and v.cardArt.alpha<1)
    driver:OnUpdate(.2)
    assert(not driver.OnUpdate and v.cardArt.alpha==1)
    button(120,17).swipe(-62,1)
    assert(p.pic==3)
    button(120,17).fn()
    assert(p.pic==2)
    local msg
    for _,row in ipairs(v.text) do if row.value==p.bio then msg=row end end
    button(377,17).phoneMove(nil,80,3)
    assert(msg.alpha==0 and v:has("Like"))
    button(377,17).swipe(1,4)
    assert(msg.alpha==1 and not v:has("Like"))
    button(377,17).fn()
    assert(v.S.detail==p)
    v:click("Back to profile")
    p.bio=""
    button(377,17).fn()
    assert(v.S.detail==p and v:has("No bio yet."))
    v.back()
    assert(not v.S.detail and not p.mine and not v.S.pass.Astra and #v.invites==0 and #v.whispers==0 and #v.sent==0)
    local seen={}
    for j,role in ipairs({"DRUID","HUNTER","MAGE","PALADIN","PRIEST","ROGUE","SHAMAN","WARLOCK","WARRIOR"}) do
        for i=-1,15 do for k=1,150 do
            local person={name="Astra",session=tostring(k),class=role,look=i>=0 and i or nil}
            local trio=v.S.Album(person)
            local again=v.S.Album(person)
            assert(#trio==3 and trio[1][2]~=trio[2][2])
            for n,t in ipairs(trio) do
                assert(t[1]==((n==3 or i<0) and 15+j or i) and t[2]>=0 and t[2]<20)
                assert(t[1]==again[n][1] and t[2]==again[n][2])
                seen[t[1]*20+t[2]]=true
            end
            if i<0 then assert(trio[3][2]~=trio[1][2] and trio[3][2]~=trio[2][2]) end
        end end
    end
    for i=0,499 do assert(seen[i]) end
    print("PASS 500 Match scenes, stable trios, both appearance tags, detail and browse without a like")
end
do
    local x,y=client("First Hero","Next Player"),client("Next Player","First Hero")
    for _,t in ipairs({x,y}) do
        t.guild=false
        t.env.C_FriendList.GetFriendInfoByIndex=function() return {name=t.other,connected=t.online,level=60} end
        t:click("Turn on Match")
        assert(#t.sent==0)
    end
    x.S.Share(y.name)
    assert(#x.sent==1)
    x:deliver(y)
    step(1,x,y)
    assert(y.S.peers[x.name] and #y.sent==0 and #y.whispers==0)
    y:click("Like")
    assert(#y.sent==2 and #y.invites==0)
    y:deliver(x)
    step(1,x,y)
    x:click("Like")
    x:deliver(y)
    assert(x.S.matches[y.name] and y.S.matches[x.name] and #y.invites==0 and #x.whispers==0)
    step(1,x,y)
    local stale=x:button("Invite").fn
    for _,value in ipairs({false,hidden}) do
        x.online=value
        x.event(nil,"FRIENDLIST_UPDATE")
        step(1,x)
        stale()
        x:click("Hey, up for a group?")
        x.S.Share(y.name)
        assert(not x:button("Invite") and #x.whispers==0 and #x.invites==0 and #x.sent==0 and not next(x.S.pending))
        x:click("Keep matching")
        x:click("Matches")
        assert(not x:has("Online") and x:has("Check status") and not x:button("Invite"))
        x:click("")
        x:click("Check status")
        assert(x.toast=="Could not confirm this contact is online." and #x.sent==0)
    end
    x.online=true
    x.event(nil,"FRIENDLIST_UPDATE")
    step(1,x)
    assert(x:button("Invite"))
    step(x.S.peers[y.name].untilTime-now-45,x,y)
    x.F:Refresh()
    assert(x:has("Refresh soon. Save name, region and realm.") and x:button("Invite"))
    step(.125,x,y)
    x.F:Refresh()
    assert(x:has("Expires in 45s. Share profile to refresh.") and not x:button("Invite"))
    x:click("Check status")
    assert(x.toast=="Use Share profile to request a refresh." and #x.sent==0)
    step(3,x,y)
    assert(not x:button("Invite") and not y:button("Invite"))
    x:click("Share profile")
    assert(#x.sent==1 and x.sent[1][2]:match("^Q:"))
    x:deliver(y)
    step(1,y)
    assert(#y.sent==0 and y:button("Share profile") and y:button("Invite"))
    assert(y:has("Expires in 94s. Share profile to reply."))
    y:click("Share profile")
    assert(#y.sent==1 and y.sent[1][2]:match("^P:"))
    y:deliver(x)
    step(1,x)
    assert(x:button("Invite") and #x.invites==0 and #x.whispers==0 and #x.sent==0)
    assert(x:has("Refresh in 49s. Save name, region and realm."))
    step(96,x,y)
    assert(not x.S.matches[y.name] and not x.S.threads["match:"..y.name])
    assert(not y.S.matches[x.name] and not y.S.threads["match:"..x.name])
    print("PASS directed offers require live presence and manual renewal without a return send")
end
do
    local a,b=client("Zoo","Gnome"),client("Gnome","Zoo")
    a.env.UnitRace=function() return "Gnome","Gnome" end
    a.env.UnitSex=function() return 3 end
    a:click("Edit my profile")
    local marker="[iP09] "
    local rune=string.char(226,153,165)
    for _,size in ipairs({138,144}) do
        a.input:SetText(string.rep(rune,size/3))
        a:click("Save profile")
        assert(a.S.bio=="" and a.toast=="Use plain text up to 137 bytes" and #a.sent==0)
    end
    local text=marker..string.rep(rune,43).."g"
    assert(#text==137)
    a.input:SetText(text)
    b:click("Turn on Match")
    a:click("Save and turn on Match")
    a:deliver(b)
    local p=b.S.peers.Zoo
    assert(p.look==7 and p.bio==text and b.S.Album(p)[1][1]==7)
    local c=client("No Tag","Other")
    c:click("My profile")
    c.input:SetText(marker.."Hello")
    c:click("Save and turn on Match")
    assert(not c.S.visible and #c.sent==0)
    print("PASS appearance metadata reserves seven bytes and cannot swallow a typed tag")
end
do
    local t=client("Hero","Astra")
    local function peer(name,role,expires)
        return {name=name,session="1234",untilTime=now+expires,route="GUILD",class=role,level=60,field=1,bio=string.rep("A",137)}
    end
    local function clickAt(x,y)
        for _,b in ipairs(t.buttons) do if b.x==x and b.y==y then return b.fn() end end
        error("No button "..x.."/"..y)
    end
    assert(not t:button("Sharing  ·  Manage"))
    t:click("Turn on Match")
    local z=peer("Zoe","PRIEST",13)
    t.env.GetGuildRosterInfo=function(i)
        return ({"Astra","Zoe","Hero"})[i],nil,nil,60,"Priest",nil,nil,nil,true,nil,nil,nil,nil,false
    end
    t.S.peers.Zoe=z
    t.F:Refresh()
    clickAt(188,120)
    assert(z.pic==2)
    local like=t:button("Like").fn
    t.S.peers.Astra=peer("Astra","MAGE",80)
    t.F:Refresh()
    assert(t.S.card==z and z.pic==2)
    clickAt(17,377)
    t.F:Refresh()
    assert(t.S.detail==z and t:has(z.bio))
    clickAt(250,128)
    assert(z.pic==3 and not t.S.detail and not z.mine)
    clickAt(17,377)
    step(14,t)
    assert(t.S.card==t.S.peers.Astra and not t.S.detail)
    like()
    assert(not t.S.peers.Astra.mine)
    t:click("Priests")
    assert(t:has("No priests here"))
    t:click("All classes")
    assert(t:has("Astra"))
    t:click("Sharing  ·  Manage")
    t:click("Hide my profile")
    assert(not t.S.visible and not t:button("Sharing  ·  Manage"))
    print("PASS selected player stays pinned, album jumps and expiry cannot transfer intent")
end
do
    local t=client("Hero","Astra")
    local online=true
    local reads=0
    t.env.GetGuildRosterInfo=function(i)
        reads=reads+1
        return ({"Astra","Lyra","Hero"})[i],nil,nil,60,"Priest",nil,nil,nil,i~=1 or online,nil,nil,nil,nil,false
    end
    t:click("Turn on Match")
    for _,name in ipairs({"Astra","Lyra"}) do
        t.S.peers[name]={name=name,session="1234",untilTime=now+90,route="GUILD",class="PRIEST",level=60,field=1,bio=""}
    end
    t.F:Refresh()
    assert(t:has("Astra") and t:has("2 available"))
    online=false
    reads=0
    t.event(nil,"GUILD_ROSTER_UPDATE")
    step(1,t)
    assert(not t:has("Astra") and t:has("Lyra") and t:has("1 available") and reads==3)
    t:click("Pass")
    assert(t.S.pass.Lyra)
    t.S.matches.Astra,t.S.matches.Lyra=true,true
    reads=0
    t:click("Matches")
    assert(t:has("Online") and t:has("Check status") and reads==3)
    print("PASS offline peers do not obstruct discovery or claim presence, one guild scan per redraw")
end
