-- Four independent, on-demand sources. Never read a BattleTag or a Real ID.
-- A character row is only an address, not permission to act on a stale list.
local _,P=...
local F=P.Phone
local S=F.social
local read,safe,plain,number=S.read,S.safe,S.plain,S.number
local pink,blue="bf2055","1c63ba"
local presets={"Hey, up for a group?","Want to duo?","Join our five-player group?","One more game?"}
local labels={wow="WoW",guild="Guild",bnet="Battle.net",match="Match",discover="Discover",
    matches="Matches",profile="My profile"}
local function unlocked()
    if type(InCombatLockdown)~="function" then return false end
    local ok,v=pcall(InCombatLockdown)
    return ok and safe(v) and (v==nil or v==false)
end
local function key(person) return person.source..":"..person.name end
local function count(n,limit)
    return number(n,limit) and n or 0
end
local function guildRow(i)
    local name,_,_,level,class,_,_,_,online,_,_,_,_,mobile=GetGuildRosterInfo(i)
    if safe(name) and safe(level) and safe(class) and safe(online) and safe(mobile) then
        return {name=name,level=level,class=class,online=online==true and not mobile}
    end
end
local function wowRow(i)
    local info=read(C_FriendList.GetFriendInfoByIndex,i)
    if type(info)=="table" and safe(info.connected) then
        return {name=info.name,level=info.level,class=info.className,online=info.connected==true}
    end
end
local function bnetRow(i,j,c)
    local g=read(C_BattleNet.GetFriendGameAccountInfo,i,j)
    if type(g)~="table" or not BNET_CLIENT_WOW or not WOW_PROJECT_ID
        or not safe(g.clientProgram) or g.clientProgram~=BNET_CLIENT_WOW
        or not safe(g.wowProjectID) or g.wowProjectID~=WOW_PROJECT_ID
        or not safe(g.isOnline) or not safe(g.isAppearOffline) then return end
    local reason
    if not safe(g.regionID) or not safe(g.isInCurrentRegion) or g.isInCurrentRegion~=true or g.regionID~=c.region then
        reason="Check region"
    elseif not safe(g.realmID) or g.realmID~=c.id then reason="Other realm"
    elseif not safe(g.factionName) or g.factionName~=c.team then reason="Check faction" end
    return {name=g.characterName,level=g.characterLevel,class=g.className,
        online=g.isOnline==true and g.isAppearOffline==false,reason=reason}
end
local function rows(source,c,find)
    local list,seen={},{}
    if not c then return list,"Identity unavailable" end
    local function add(r)
        if not r then return end
        local name=S.localName(r.name,c.realm)
        if not name or name==c.name or find and name~=find then return end
        if seen[name] then
            if not r.reason and r.online then
                seen[name].online,seen[name].reason=true,nil
            end
            return
        end
        r.source,r.name=source,name
        if not plain(r.class,48) then r.class=nil end
        if not number(r.level,255) then r.level=nil end
        seen[name]=r
        list[#list+1]=r
    end
    if source=="guild" then
        if read(IsInGuild)~=true then return list,"No active guild" end
        local n=read(GetNumGuildMembers)
        if not n or not GetGuildRosterInfo then return list,"Guild roster unavailable" end
        for i=1,count(n,2000) do
            add(read(guildRow,i))
            if find and seen[find] then break end
        end
    elseif source=="wow" then
        local api=C_FriendList
        if not api or api.IsLegacyFriendSystemEnabled and read(api.IsLegacyFriendSystemEnabled)~=true
            or not api.GetFriendInfoByIndex then return list,"WoW friends unavailable" end
        local n=read(api.GetNumFriends)
        if not n then return list,"Friends list unavailable" end
        for i=1,count(n,1000) do
            add(read(wowRow,i))
            if find and seen[find] then break end
        end
    elseif source=="bnet" then
        local n=read(BNGetNumFriends)
        if not C_BattleNet or not n or not C_BattleNet.GetFriendNumGameAccounts
            or not C_BattleNet.GetFriendGameAccountInfo then return list,"Battle.net unavailable" end
        for i=1,count(n,1000) do
            for j=1,count(read(C_BattleNet.GetFriendNumGameAccounts,i),20) do
                add(read(bnetRow,i,j,c))
            end
            if find and seen[find] and not seen[find].reason then break end
        end
    elseif source=="match" then
        for name in pairs(S.matches) do
            local p=S.peers[name]
            if p then
                add({name=name,online=p.untilTime>GetTime(),session=p.session,
                    class=p.class:sub(1,1)..p.class:sub(2):lower(),level=p.level,grouped=p.grouped})
            end
        end
        for name in pairs(S.saved) do
            if not seen[name] then add({name=name,online=false,reason="Re-match"}) end
        end
    end
    return list
end
function S.Online(source,name,c)
    local r=rows(source,c,name)[1]
    return r and r.online and not r.reason
end
local function eligibility(person,c)
    if not c or not S.same(c,S.scope) or not S.open() then return "Unavailable" end
    if not S.allowed(person.name) then return "Restricted" end
    if person.reason then return person.reason end
    if not person.online then return "Offline" end
    if person.source=="match" then
        local peer=S.Live(person.name)
        if not peer or not S.matches[person.name] or peer.session~=person.session then return "Re-match" end
        if peer.untilTime-GetTime()<45 then return "Check status" end
    end
end
local function current(person)
    local c=S.context()
    if not S.same(c,S.scope) then return nil,"Identity changed" end
    local r=rows(person.source,c,person.name)[1]
    if not r or r.session~=person.session then return nil,"Contact changed" end
    local reason=eligibility(r,c)
    if reason then return nil,reason end
    return r
end

-- MAX_PARTY_MEMBERS counts companions, not the local player. Use the actual
-- home roster only. Instance unit tokens cannot verify a simultaneous party.
local function group()
    local cat=LE_PARTY_CATEGORY_HOME
    if not cat or not LE_PARTY_CATEGORY_INSTANCE or not number(MAX_PARTY_MEMBERS,40)
        or read(IsInGroup,LE_PARTY_CATEGORY_INSTANCE)~=false then return nil,"Check group" end
    if read(IsInRaid,cat)~=false then return nil,"Check raid" end
    local n,inGroup=read(GetNumGroupMembers,cat),read(IsInGroup,cat)
    if inGroup==false and n==0 then n=1
    elseif inGroup~=true or not number(n,MAX_PARTY_MEMBERS+1) then return nil,"Check roster" end
    local g={size=n,capacity=MAX_PARTY_MEMBERS+1,members={}}
    for i=1,n-1 do
        local who,realm=read(UnitFullName,"party"..i)
        if not who or not S.scope or not plain(who,96) or (realm and not plain(realm,64)) then return nil,"Check roster" end
        if not realm or realm=="" or realm==S.scope.realm then g.members[who]=true end
    end
    return g
end
local function reason(person,g,why)
    if S.pending[person.name] then return "Pending" end
    local unavailable=eligibility(person,S.scope)
    if unavailable then return unavailable end
    if not g then return why end
    if g.members[person.name] then return "In party" end
    if person.grouped then return "In a group" end
    if g.size>=g.capacity then return "Group full" end
    if g.size+S.total(S.pending)>=g.capacity then return "Seats held" end
    if not unlocked() then return "In combat" end
    local api=C_PartyInfo
    if not api or type(api.InviteUnit)~="function" then return "Unavailable" end
    if read(api.CanInvite)~=true or (g.size>1 and read(UnitIsGroupLeader,"player",LE_PARTY_CATEGORY_HOME)~=true) then
        return "No authority"
    end
end
local function invite(person)
    local now=GetTime()
    S.Reconcile(now)
    local r,why=current(person)
    local block=why or reason(r,group())
    if block then return F:Toast(block) end
    if (S.inviteNext or 0)>now then return F:Toast("Wait before inviting again") end
    S.inviteNext=now+1
    local ok,result=pcall(C_PartyInfo.InviteUnit,r.name)
    if not ok or not safe(result) or result==false then return F:Toast("Invite blocked") end
    -- Local bookkeeping only. Never use UninviteUnit to cancel a pending
    -- request because a successful join in the meantime would kick a member.
    S.pending[r.name]={person=r,expires=now+35}
    F:Refresh()
    F:Toast("Invite requested. Holding a seat for 35s.")
end
function S.Reconcile(now,rosterChanged)
    if not next(S.pending) then return end
    local g=rosterChanged and group()
    for name,hold in pairs(S.pending) do
        if now>=hold.expires or g and g.members[name] or rosterChanged and not current(hold.person) then
            S.pending[name]=nil
            S.dirty=true
        end
    end
end
local function inviteButton(person,x,y,w,g,why)
    local blocked=reason(person,g,why)
    if blocked=="Pending" then
        local hold=S.pending[person.name]
        F:Button(x,y,w,37,"Release hold",function()
            if S.pending[person.name]==hold then S.pending[person.name]=nil end
            F:Refresh()
            F:Toast("Seat released locally. Check native invite.")
        end,F.card,F.fg,15)
    elseif blocked then F:Text(x,y,w,37,blocked,15,F.dim,"CENTER")
    else F:Button(x,y,w,37,"Invite",function() invite(person) end,blue,"ffffff",16) end
end

-- Only track a conversation after its owner opens it. Neither the whispers,
-- drafts nor the list of other open conversations is written to disk.
local function rememberLine(thread,body,mine)
    if #thread.lines>=18 then table.remove(thread.lines,1) end
    table.insert(thread.lines,{body=body,mine=mine})
    if thread.older and thread.older>0 then thread.older=thread.older+1 end
end
function S.OnEvent(event,text,sender)
    if event=="CHAT_MSG_WHISPER" then
        if not next(S.threads) or not S.open() or not S.chat() or not plain(text,255)
            or not safe(sender) or not S.same(S.context(),S.scope) then return end
        local who=S.localName(sender,S.scope.realm)
        if not who or not S.allowed(who) then return end
        local touched=false
        for _,thread in pairs(S.threads) do
            if thread.person.name==who and current(thread.person) then
                rememberLine(thread,text,false)
                touched=true
            end
        end
        if touched then
            if F.mode=="awake" and S.person and S.person.name==who and S.paint
                and (F.app=="contacts" or F.app=="match") then S.paint()
            else F:Notify("contacts","New whisper","Check your open conversations.","contacts") end
        end
        return
    end
    if not (S.visible or next(S.pending) or F.app=="contacts" or F.app=="match") then return end
    if event=="IGNORELIST_UPDATE" then
        for name in pairs(S.peers) do
            if not S.allowed(name) then
                S.peers[name],S.matches[name],S.threads["match:"..name]=nil,nil,nil
                if S.person and S.person.name==name then S.person=nil end
            end
        end
    end
    if next(S.pending) then S.Reconcile(GetTime(),true) end
    S.dirty=true
end
local function closePerson()
    if S.person and S.person.source=="match" then S.tab="matches" end
    S.person,S.paint=nil,nil
    F:Refresh()
end
local function conversation(person)
    local name,id=person.name,key(person)
    local matched=person.source=="match"
    local peer=matched and S.Live(name)
    local known=matched and S.saved[name]
    local usable,reasonText=current(person)
    local thread=S.threads[id]
    if not thread then
        if S.total(S.threads)>=32 then S.threads[next(S.threads)]=nil end
        thread={person=person,lines={}}
        S.threads[id]=thread
    end
    local g,why=group()
    F:Title(person.mutual and "You matched!" or labels[person.source],closePerson)
    F:Box(14,8,348,80,F.card)
    S.Face(name,25,18,60)
    F:Text(99,17,250,29,name,21)
    F:Text(99,48,249,23,labels[person.source].."  ·  "..(reasonText or "Online")..(known and "  ·  Saved" or ""),15,F.dim)
    local starred=S.stars[id]
    F:Button(14,98,104,37,starred and "Unstar" or "Star",function()
        S.stars[id]=not starred
        F:Refresh()
    end,starred and pink or F.card,starred and "ffffff" or F.fg,16)
    inviteButton(person,124,98,116,g,why)
    if matched and not known and usable then
        F:Button(246,98,116,37,"Save name",function()
            S.Remember(name)
            F:Refresh()
        end,F.card,F.fg,15)
    elseif not matched or not usable then
        F:Button(246,98,116,37,"Share profile",function()
            if not S.visible then
                S.person,S.tab=nil,"discover"
                F:Open("match")
            elseif matched and known or current(person) then S.Share(name)
            else F:Toast("Contact unavailable") end
        end,F.card,F.fg,15)
    else F:Text(246,98,116,37,"Remembered",15,F.dim,"CENTER") end
    if matched then
        F:Text(14,141,348,24,known and "Saved on this character. Re-match after login." or "Save name keeps only the character, region and realm.",14,F.dim,"CENTER")
    else F:Text(14,141,348,24,"Stars and chat reset on reload.",14,F.dim,"CENTER") end
    local bubbles={}
    for i=1,3 do
        local y=174+(i-1)*60
        F:Box(14,y,348,56,F.card)
        bubbles[i]=S.Wrap(25,y+3,326,50,"",15,F.fg,"LEFT")
    end
    S.paint=function()
        local n=#thread.lines-(thread.older or 0)
        for i,b in ipairs(bubbles) do
            local line=thread.lines[n-3+i]
            local content=""
            if line then content=(line.mine and "You (requested)  " or "Received  ")..line.body
            elseif i==3 and n==0 then content=peer and peer.bio~="" and peer.bio or "Whispers appear here after you open this chat." end
            b:SetText(content)
        end
    end
    S.paint()
    F:Button(14,358,84,31,"Older",function()
        thread.older=math.min(math.max(0,#thread.lines-3),(thread.older or 0)+3)
        S.paint()
    end,F.card,F.fg,15)
    F:Button(104,358,84,31,"Latest",function() thread.older=0 S.paint() end,F.card,F.fg,15)
    if matched then
        F:Button(228,358,134,31,"Forget match",function()
            if not person.confirm or person.confirmPage~=F.generation or GetTime()>person.confirm then
                person.confirmPage=F.generation
                person.confirm=GetTime()+5
                F:Toast("Tap again to delete this match")
            else
                S.Forget(name)
                closePerson()
            end
        end,F.card,F.fg,15)
    else
        F:Button(228,358,134,31,"Clear chat",function()
            thread.lines,thread.draft,thread.older={},nil,nil
            F:Refresh()
        end,F.card,F.fg,15)
    end
    local box
    local function send(text,preset)
        if person~=S.person or not plain(text,240) or not text:find("[%w\128-\255]") then
            return F:Toast("Use plain text up to 240 bytes")
        end
        local r,problem=current(person)
        if not r or not S.chat() or type(C_ChatInfo.SendChatMessage)~="function" then return F:Toast(problem or "Chat unavailable") end
        if (S.sendNext or 0)>GetTime() then return F:Toast("Wait before sending again") end
        S.sendNext=GetTime()+1
        local ok,result=pcall(C_ChatInfo.SendChatMessage,text,"WHISPER",nil,r.name)
        if not ok or not safe(result) or result==false then return F:Toast("Whisper blocked") end
        thread.older=0
        rememberLine(thread,text,true)
        if not preset then thread.draft=nil box:SetText("") end
        S.paint()
        F:Sound("send")
    end
    if matched then
        F:Text(14,395,348,20,"Tap a phrase to whisper",14,F.dim,"CENTER")
        for i,label in ipairs(presets) do
            local text=label
            F:Button(14+((i-1)%2)*177,421+math.floor((i-1)/2)*42,171,37,text,function() send(text,true) end,F.card,F.fg,14)
        end
    else
        S.Wrap(26,423,324,65,"A whisper goes to this WoW character. Share profile offers your Match card. Only Invite requests a party invitation.",15,F.dim,"CENTER")
    end
    box=F:Input(14,511,263,40,thread.draft or "",128,function(text) send(text,false) end,"Whisper "..name)
    S.editing=box
    local update=box:GetScript("OnTextChanged")
    box:SetScript("OnTextChanged",function(edit,byUser)
        if update then update(edit,byUser) end
        if byUser and S.person==person then
            local text=read(edit.GetText,edit)
            if plain(text,512) then thread.draft=text end
        end
    end)
    F:Button(283,511,79,40,"Send",function() send(read(box.GetText,box),false) end,blue,"ffffff",16)
    if matched then
        F:Button(14,565,165,39,"Keep matching",function()
            S.person,S.paint,S.tab=nil,nil,"discover"
            F:Open("match")
        end,pink,"ffffff",16)
    else F:Button(14,565,165,39,"Back to contacts",closePerson,F.card,F.fg,16) end
    F:Button(186,565,176,39,"Check status",function() F:Refresh() end,F.card,F.fg,16)
    F:Text(15,607,346,20,"A request does not confirm delivery or a party join.",14,F.dim,"CENTER")
end
local function list(source,g,why)
    local roster,message=rows(source,S.scope)
    local selected={}
    local function search(text)
        if plain(text,160) then S.query=text S.page=1 F:Refresh() end
    end
    local find=F:Input(14,82,198,37,S.query or "",40,search,"Find a player")
    S.editing=find
    F:Button(218,82,56,37,"Find",function() search(read(find.GetText,find)) end)
    F:Button(280,82,82,37,S.starred and "All" or "Starred",function()
        S.starred=not S.starred
        S.page=1
        F:Refresh()
    end,S.starred and pink or F.card,S.starred and "ffffff" or F.fg,15)
    local q=(S.query or ""):lower()
    for _,r in ipairs(roster) do
        if (not S.starred or S.stars[key(r)]) and (r.name.." "..(r.class or "")):lower():find(q,1,true) then
            selected[#selected+1]=r
        end
    end
    table.sort(selected,function(a,b)
        if a.online~=b.online then return a.online end
        return a.name<b.name
    end)
    local pages=math.max(1,math.ceil(#selected/5))
    S.page=math.min(pages,S.page or 1)
    if #selected==0 then
        S.Face("1",140,210,96)
        S.Wrap(28,321,320,74,message or (S.starred and "Open a player and tap Star." or q~="" and "No players found."
            or source=="match" and "Mutual matches and remembered names appear here." or "No visible characters."),18,F.dim,"CENTER")
    end
    for i=1,5 do
        local r=selected[(S.page-1)*5+i]
        if not r then break end
        local y=130+(i-1)*79
        F:Box(14,y,348,73,F.card)
        S.Face(r.name,25,y+12,49)
        F:Text(83,y+6,156,23,(S.stars[key(r)] and "* " or "")..r.name,18)
        F:Text(83,y+30,156,18,r.class or labels[source],14,F.dim)
        F:Text(83,y+49,156,18,r.reason or (r.online and "Online" or "Offline"),14,F.dim)
        F:Button(14,y,222,73,"",function()
            S.person=r
            F:Refresh()
        end,false)
        inviteButton(r,242,y+18,114,g,why)
    end
    if S.page>1 then F:Button(14,532,105,36,"Previous",function() S.page=S.page-1 F:Refresh() end) end
    F:Button(125,532,126,36,"Refresh "..S.page.."/"..pages,function()
        if source=="guild" and C_GuildInfo and unlocked() then read(C_GuildInfo.GuildRoster) end
        S.query=""
        F:Refresh()
    end)
    if S.page<pages then F:Button(257,532,105,36,"Next",function() S.page=S.page+1 F:Refresh() end) end
    local hint=source=="bnet" and "Only Forever character names are shown."
        or source=="match" and "Remembered names need fresh mutual interest."
        or "Tap a name to whisper or share a Match profile."
    S.Wrap(16,573,344,48,hint.." Releasing a hold only affects iPeel.",14,F.dim,"CENTER")
end
local function page(contacts)
    local c=S.context()
    if not c then
        F:Title(contacts and "Contacts" or "Match")
        S.Wrap(25,183,326,94,"Waiting for a readable character, faction, region and realm. Try again outside combat.",17,F.dim,"CENTER")
        if S.visible then F:Button(18,325,340,43,"Hide my profile",function() S.Hide() F:Refresh() end) end
        return
    end
    S.Scope(c)
    S.editing,S.dirty,S.paint=nil,nil,nil
    if S.lastApp~=F.app then S.person,S.query,S.starred,S.page=nil,nil,nil,1 end
    S.lastApp=F.app
    if S.person then return conversation(S.person) end
    F:Title(contacts and "Contacts" or "Match")
    local tabs=contacts and {"bnet","wow","guild","match"} or {"discover","matches","profile"}
    local width=math.floor(348/#tabs)
    for i,id in ipairs(tabs) do
        local target=id
        local selected=(contacts and S.source or S.tab)==target
        F:Button(14+(i-1)*width,6,width-4,36,labels[id],function()
            if contacts then S.source=target else S.tab=target end
            S.query,S.page,S.starred=nil,1,nil
            F:Refresh()
        end,selected and (contacts and blue or pink) or F.card,selected and "ffffff" or F.fg,15)
    end
    local g,why=group()
    local region=read(GetCurrentRegionName)
    F:Text(18,47,175,24,(plain(region,12) and region or "Region "..c.region).."  ·  "..c.realm,15,F.dim)
    local held=S.total(S.pending)
    F:Text(196,47,162,24,g and "Group "..g.size.."/"..g.capacity..(held>0 and "  ·  "..held.." held" or "") or why,15,F.dim,"RIGHT")
    if contacts or S.tab=="matches" then list(contacts and S.source or "match",g,why)
    elseif S.tab=="profile" then S.editing=true S.edit()
    else S.discover() end
end
F:Register("contacts",function() page(true) end)
F:Register("match",function() page(false) end)
