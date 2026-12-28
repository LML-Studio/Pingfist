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
    function F:Register(id,fn) self.apps[id]=fn end
    function F:Init(fn) self.initializer=fn end
    function F:Tick(fn) self.tick=fn end
    function F:Title(title,back) T.title,T.back=title,back end
    function F:Toast(text) T.toast=text end
    function F:Notify() T.notes=(T.notes or 0)+1 end
    function F:Sound() end
    local function control(text)
        return {value=text,SetText=function(s,v) s.value=v end,GetText=function(s) return s.value end,
            SetWordWrap=function() end,SetAlpha=function() end,HasFocus=function() return false end,
            SetScript=function(s,k,v) s[k]=v end,GetScript=function(s,k) return s[k] end}
    end
    local function bounds(x,y,w,h)
        assert(x>=0 and y>=0 and x+w<=376 and y+h<=640)
    end
    function F:Box(...) bounds(...) end
    function F:Image(x,y,w,h,path) bounds(x,y,w,h) return control(path) end
    function F:Text(x,y,w,h,text)
        bounds(x,y,w,h)
        local item=control(text)
        table.insert(T.text,item)
        return item
    end
    function F:Button(x,y,w,h,text,fn)
        bounds(x,y,w,h)
        local item={x=x,y=y,text=text,fn=fn}
        table.insert(T.buttons,item)
        return item
    end
    function F:Swipe(_,fn) T.swipe=fn end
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
draft:click("Any battleground")
assert(draft.S.field==1 and draft.S.fieldDraft==2)
draft:click("Save profile")
assert(draft.S.field==2 and not draft.S.fieldDraft)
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
step(100,ally)
assert(not next(ally.S.peers))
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
assert(blocked:has("Battle.net unavailable"))
blocked:click("WoW")
assert(blocked:has("WoW friends unavailable"))
print("PASS iPeel Match and Contacts, paired clients, consent, privacy, source checks, identity, expiry, chat and party safety")
