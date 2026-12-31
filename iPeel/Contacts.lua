-- Four independent, on-demand sources. Never read a BattleTag or a Real ID.
-- A character row is only an address, not permission to act on a stale list.
local _,P=...
local F=P.Phone
local L=P.L or function(text) return text end
local S=F.social
local read,safe,plain,number=S.read,S.safe,S.plain,S.number
local pink,blue=S.pink,"1c63ba"
local presets={"Hey, up for a group?","Want to duo?","Join our five-player group?","One more game?"}
local labels={all="All",wow="WoW",guild="Guild",bnet="Battle.net",match="Match",discover="Discover",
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
    if safe(name) then
        return {name=name,level=level,class=class,online=safe(online) and safe(mobile) and online==true and not mobile}
    end
end
-- The guild club is an alternative source when no legacy roster has
-- arrived. Never inspect account IDs, notes, or Battle.net display names.
local function clubRow(club,member)
    if not safe(member) then return end
    local info=read(C_Club.GetMemberInfo,club,member)
    if type(info)~="table" or not safe(info.isSelf) or info.isSelf or not safe(info.presence) then return end
    local p=Enum and Enum.ClubMemberPresence
    local active=p and info.presence~=nil and (info.presence==p.Online or info.presence==p.Away
        or info.presence==p.Busy)
    local class=number(info.classID,255) and C_CreatureInfo and read(C_CreatureInfo.GetClassInfo,info.classID)
    local row={name=info.name,level=info.level,online=active==true}
    if type(class)=="table" then row.class=class.className end
    return row
end
local function clubRoster(add,find,seen)
    local club=C_Club and read(C_Club.GetGuildClubId)
    if not club then return false end
    local members=read(C_Club.GetClubMembers,club)
    if type(members)~="table" then return false end
    for i=1,count(#members,2000) do
        add(read(clubRow,club,members[i]))
        if find and seen[find] then break end
    end
    return true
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
    if not c.id then reason="View only"
    elseif not safe(g.regionID) or not safe(g.isInCurrentRegion) or g.isInCurrentRegion~=true or g.regionID~=c.region then
        reason="Check region"
    elseif not safe(g.realmID) or g.realmID~=c.id then reason="Other realm"
    elseif not safe(g.factionName) or g.factionName~=c.team then reason="Check faction" end
    return {name=g.characterName,level=g.characterLevel,class=g.className,
        online=g.isOnline==true and g.isAppearOffline==false,reason=reason}
end
local sources={"match","wow","guild","bnet"}
local function rows(source,c,find,snapshot)
    local list,seen={},{}
    local function add(r)
        if not r then return end
        local name=S.localName(r.name,c.realm)
        if not name or name==c.name or find and name~=find then return end
        r.source,r.name=r.source or source,name
        if not plain(r.class,48) then r.class=nil end
        if not number(r.level,255) then r.level=nil end
        if seen[name] then
            -- A single card must keep a single authoritative source. Prefer
            -- the local, reachable character over a stale or foreign record.
            local prior=seen[name]
            if r.reason or (not prior.reason and (prior.online or not r.online)) then return end
            r.index=prior.index
        else r.index=#list+1 end
        seen[name]=r
        list[r.index]=r
    end
    if source=="all" then
        for _,id in ipairs(sources) do
            local items=snapshot and snapshot[id] and snapshot[id].rows or rows(id,c,nil,snapshot)
            for _,r in ipairs(items) do add(r) end
        end
    elseif source=="guild" then
        if read(IsInGuild)~=true then return list,"No active guild" end
        local n=read(GetNumGuildMembers)
        if not GetGuildRosterInfo or count(n,2000)==0 then
            if read(clubRoster,add,find,seen)~=true then return list,"Guild roster unavailable" end
            return list
        end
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
    elseif source=="match" and c.id and S.same(c,S.scope) then
        for name in pairs(S.matches) do
            local p=S.peers[name]
            if p and (not find or find==name) then
                local online=S.Live(name,snapshot)==p
                add({name=name,online=online,reason=not online and "Check status" or nil,session=p.session,
                    class=p.class:sub(1,1)..p.class:sub(2):lower(),level=p.level,grouped=p.grouped})
            end
        end
        for name in pairs(S.saved) do
            if not seen[name] then add({name=name,online=false,reason="Re-match"}) end
        end
    end
    return list
end
function S.Online(source,name,c,snapshot)
    if not c or not c.id then return end
    if snapshot then
        if not snapshot[source] then
            local members={}
            local roster=rows(source,c)
            for _,row in ipairs(roster) do
                if row.online and not row.reason then members[row.name]=true end
            end
            snapshot[source]={rows=roster,members=members}
        end
        return snapshot[source].members[name]
    end
    local r=rows(source,c,name)[1]
    return r and r.online and not r.reason
end
local function eligibility(person,c,snapshot)
    if not c or not S.same(c,S.scope) or not S.open() then return "Unavailable" end
    if not S.allowed(person.name) then return "Restricted" end
    if person.reason then return person.reason end
    if not person.online then return "Offline" end
    if person.source=="match" then
        local peer=S.Live(person.name,snapshot)
        if not peer or not S.matches[person.name] or peer.session~=person.session then return "Re-match" end
        if peer.untilTime-GetTime()<S.refreshWindow then return "Refresh first" end
    end
end
local function current(person,snapshot)
    local c=S.context()
    if not S.same(c,S.scope) then return nil,"Identity changed" end
    local r=rows(person.source,c,person.name,snapshot)[1]
    if not r or r.session~=person.session then return nil,"Contact changed" end
    local reason=eligibility(r,c,snapshot)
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
        local who=S.scope and S.unitName("party"..i,S.scope.realm)
        if not who then return nil,"Check roster" end
        g.members[who]=true
    end
    return g
end
local function reason(person,g,why,snapshot)
    if S.pending[person.name] then return "Pending" end
    local unavailable=eligibility(person,S.scope,snapshot)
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
function S.PartyHint(p)
    -- Informational only. The real invite still needs a mutual match
    -- and all of the usual live checks when the player presses Invite.
    local g,why=group()
    return reason({name=p.name,online=true,grouped=p.grouped},g,why) or "Room to invite"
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
local function inviteButton(person,x,y,w,g,why,snapshot)
    local blocked=reason(person,g,why,snapshot)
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

-- Only track a conversation after its owner opens it. Keep at most 20
-- contacts with 20 lines per conversation for this login. A timestamp is
-- used to order the unified inbox. A local sequence breaks same-second ties.
local sequence=0
local function touch(thread)
    sequence=sequence+1
    thread.seq=sequence
end
-- A whisper can reach two already open sources for the same character.
-- One opaque token links both lines to one generic, session-only preview.
local function whisperIndex(thread,token)
    if not token then return false end
    for i,line in ipairs(thread.lines) do
        if line.whisper==token then return i end
    end
    return false
end
local function pruneWhispers()
    if not F.RemoveNotes then return end
    local retained={}
    for _,thread in pairs(S.threads) do
        for _,line in ipairs(thread.lines) do
            if line.whisper then retained[line.whisper]=true end
        end
    end
    F:RemoveNotes(function(n) return n.kind=="contacts" and not retained[n.row] end)
end
function S.DropThread(id)
    if not S.threads[id] then return end
    S.threads[id]=nil
    pruneWhispers()
end
local function reserve()
    if S.total(S.threads)<20 then return end
    local oldest
    for id,t in pairs(S.threads) do
        local first=oldest and S.threads[oldest]
        local blank=#t.lines==0 and not t.draft
        local other=first and #first.lines==0 and not first.draft
        if not first or blank and not other or blank==other and t.seq<first.seq then oldest=id end
    end
    S.DropThread(oldest)
end
local function rememberLine(thread,body,mine,token)
    if #thread.lines>=20 then
        local removed=table.remove(thread.lines,1)
        if thread.anchor==removed then thread.anchor,thread.offset=thread.lines[1],0 end
        if removed.whisper then pruneWhispers() end
    end
    thread.at=read(time) or read(GetServerTime) or 0
    table.insert(thread.lines,{body=body,mine=mine,at=thread.at,whisper=token})
    touch(thread)
    if thread.older and thread.older>0 then thread.older=math.min(#thread.lines-3,thread.older+1) end
end
local function available(id,thread)
    local person=thread.person
    return S.threads[id]==thread and #thread.lines>0 and S.allowed(person.name)
        and not S.blocked[person.name] and (person.source~="match" or S.visible and S.matches[person.name]
        and S.peers[person.name] and S.peers[person.name].session==person.session
        and S.peers[person.name].untilTime>GetTime())
end
function F:NewContactMessage()
    S.person,S.paint,S.openThread,S.fromMessages=nil,nil,nil,nil
    S.lastApp,S.query,S.starred,S.source,S.page=nil,nil,nil,"all",1
    self:Open("contacts")
end
local function openChat(id,thread,token)
    if not S.open() or not S.chat() or not S.same(S.context(),S.scope) or not available(id,thread) then
        return F:Toast("Chat unavailable")
    end
    local person=thread.person
    local r=rows(person.source,S.scope,person.name)[1]
    if not r or r.session~=person.session or r.reason then return F:Toast("Contact changed") end
    if r.source=="match" and not S.Live(r.name) then return F:Toast("Check this match again") end
    local index=whisperIndex(thread,token)
    thread.older=index and math.max(0,#thread.lines-index-2) or 0
    thread.target=index and thread.lines[index] or nil
    S.openThread=r
    F:Open("contacts")
end
function F:OpenWhisper(token)
    local selected
    for id,thread in pairs(S.threads) do
        if whisperIndex(thread,token) and available(id,thread)
            and (not selected or thread.seq>S.threads[selected].seq) then selected=id end
    end
    if not selected then return self:Toast("Chat unavailable") end
    openChat(selected,S.threads[selected],token)
end
function F:MessageContacts()
    local items={}
    if not next(S.threads) or not S.open() or not S.chat() or not S.same(S.context(),S.scope) then return items end
    for id,thread in pairs(S.threads) do
        if available(id,thread) then
            local person=thread.person
            local line=thread.lines[#thread.lines]
            items[#items+1]={id=id,name=person.name,source=person.source,text=line.body,mine=line.mine,
                at=thread.at,seq=thread.seq,contains=function(token) return whisperIndex(thread,token) end,
                open=function()
                    if F.app=="messages" and F.mode=="awake" then openChat(id,thread) end
                end}
        end
    end
    table.sort(items,function(a,b) return a.seq>b.seq end)
    local recent,seen={},{}
    for _,item in ipairs(items) do
        if not seen[item.name] then
            recent[#recent+1]=item
            seen[item.name]=true
        end
    end
    return recent
end
function S.OnEvent(event,text,sender)
    if event=="CHAT_MSG_WHISPER" then
        if not next(S.threads) or not S.open() or not S.chat() or not plain(text,255)
            or not safe(sender) or not S.same(S.context(),S.scope) then return end
        local who=S.localName(sender,S.scope.realm)
        if not who or not S.allowed(who) then return end
        local token={}
        local touched=false
        for _,thread in pairs(S.threads) do
            if thread.person.name==who and current(thread.person) then
                rememberLine(thread,text,false,token)
                touched=true
            end
        end
        if touched then
            local seen=F.mode=="awake" and S.person and S.person.name==who and S.paint
                and (F.app=="contacts" or F.app=="match") and S.paint(token)
            if not seen then
                F:Notify("contacts","New whisper","Check your open conversations.","messages",false,token)
                if F.mode=="awake" and F.app=="messages" and not F.thread then F:Refresh() end
            end
        end
        return
    end
    if event=="PLAYER_ENTERING_WORLD" and F.mode=="awake" and (F.app=="contacts" or F.app=="match")
        and S.rendered~=F.generation then
        -- Leaving a zone invalidates the previous page's input generation.
        if S.editor and F.app=="match" and S.tab=="profile" then S.bioDraft=read(S.editor.GetText,S.editor) end
        F:Refresh()
    end
    if event=="IGNORELIST_UPDATE" then
        for id,thread in pairs(S.threads) do
            if not S.allowed(thread.person.name) then
                S.DropThread(id)
                if S.person and S.person.name==thread.person.name then S.person,S.paint,S.editing=nil,nil,nil end
            end
        end
        for name,peer in pairs(S.peers) do
            if not S.allowed(name) then
                if peer.notice then F:DismissNote(peer.notice) end
                S.DropThread("match:"..name)
                S.peers[name],S.matches[name]=nil,nil
                if S.person and S.person.name==name then S.person=nil end
            end
        end
        if F.app=="messages" and F.mode=="awake" and not F.thread then F:Refresh() end
    end
    if not (S.visible or next(S.pending) or F.app=="contacts" or F.app=="match") then return end
    if next(S.pending) and event=="GROUP_ROSTER_UPDATE" then S.Reconcile(GetTime(),true) end
    S.dirty=true
end
local function closePerson()
    if S.person and S.person.source=="match" then S.tab="matches" end
    S.person,S.paint=nil,nil
    if S.fromMessages then
        S.fromMessages=nil
        return F:Open("messages")
    end
    F:Refresh()
end
local function introText(peer,fallback)
    return peer and peer.bio and peer.bio~="" and "Bio · "..peer.bio or L(fallback)
end
-- The compact contact view also works without the phone shell.
local function compactBubbles(thread,peer,matched)
    local bubbles,expanded={},nil
    local function shift(step)
        expanded=nil
        thread.older=math.max(0,math.min(#thread.lines-3,(thread.older or 0)+step))
        S.paint()
    end
    local stride=matched and 60 or 88
    for i=1,3 do
        local y=172+(i-1)*stride
        local b={bg=F:Box(14,y,304,stride-6,F.card),body=S.Wrap(26,y+4,280,stride-14,"",15,F.fg,"LEFT",true),
            stamp=F:Text(14,y,51,stride-6,"",13,F.dim,"CENTER")}
        bubbles[i]=b
        local hit=F:Button(14,y,348,stride-5,"",function()
            if b.down~=b.line then return end
            if expanded then expanded=nil else expanded=b.line end
            S.paint()
        end,false)
        hit.phoneDown=function() b.down=b.line end
        if hit.EnableMouseWheel then
            hit:EnableMouseWheel(true)
            hit:SetScript("OnMouseWheel",function(_,n) shift(n>0 and 1 or -1) end)
        end
        F:Swipe(hit,function(dx,dy)
            if math.abs(dy)>28 and math.abs(dy)>math.abs(dx) then shift(dy>0 and -1 or 1) end
        end)
    end
    S.paint=function(token)
        local n=#thread.lines-(thread.older or 0)
        if expanded and thread.lines[n]~=expanded and thread.lines[n-1]~=expanded
            and thread.lines[n-2]~=expanded then expanded=nil end
        for i,b in ipairs(bubbles) do
            local line=thread.lines[n-3+i]
            b.line=line
            local content
            if line then
                content=line.body
            elseif i==3 and n==0 then
                content=introText(peer,"Whispers appear here after you open this chat.")
            end
            local mine=line and line.mine
            if expanded and expanded~=line then content=nil end
            b.body:SetText(content or "")
            local width=read(b.body.GetUnboundedStringWidth,b.body) or #(content or "")*8
            local w=expanded and 348 or math.min(291,math.max(110,math.ceil(width)+40))
            local x=not expanded and mine and 362-w or 14
            local h=expanded and stride*3-6 or math.min(stride-6,math.max(43,math.ceil((width+1)/(w-36))*19+17))
            local y=expanded and 172 or 172+(i-1)*stride+math.floor((stride-6-h)/2)
            P.at(b.bg,x,y,w,h)
            P.at(b.body,x+(mine and 13 or 21),y+4,w-34,h-8)
            P.at(b.stamp,mine and x-54 or x+w+3,y,51,h)
            local timeLabel=not expanded and content and line and read(date,"%H:%M",line.at)
            b.stamp:SetText(timeLabel or "")
            if F.ShapeBubble then F:ShapeBubble(b.bg,mine,matched and mine and pink or nil)
            else b.bg:SetVertexColor(P.rgb(mine and (matched and pink or blue) or F.card)) end
            b.body:SetTextColor(P.rgb(mine and "ffffff" or F.fg))
            b.bg:SetAlpha(content and 1 or 0)
        end
        if not expanded then
            if F.MarkRead then
                F:MarkRead(function(note)
                    local i=note.kind=="contacts" and whisperIndex(thread,note.row)
                    return i and (n==#thread.lines or i>n-3 and i<=n)
                end)
            end
            return n==#thread.lines and whisperIndex(thread,token)
        end
    end
    S.paint()
end
local function conversationBubbles(thread,peer,matched)
    if not F.BeginMessages then return compactBubbles(thread,peer,matched) end
    -- Capture Match colors at paint time. Delayed whispers can arrive after
    -- the main phone palette has been restored for notifications.
    local incoming=F.fg
    local bubble=F.app=="match" and F.card or nil
    local pane=F:BeginMessages(170,matched and 183 or 268)
    local slots,gen={},F.generation
    for i=1,20 do
        local slot={}
        slots[i]=slot
        slot.bg=F:Box(0,0,1,1)
        slot.body=S.Wrap(0,0,240,280,"",16,F.fg,"LEFT",true)
        slot.time=F:Text(0,0,54,40,"",13,F.dim,"CENTER")
        slot.hit=pane:touch(F:Button(0,0,1,1,"",nil,false),0,1)
    end
    local function visible(obj,show)
        obj.messageHidden=not show
        obj:SetShown(show)
    end
    local function moved(api,pos)
        local latest=pos>=api.max
        local n=#thread.lines
        local last=0
        thread.anchor,thread.offset=nil,nil
        for i=1,n do
            local slot=slots[i]
            -- Keep the first visible bubble and the scroll offset inside it.
            -- Its index can change when the conversation reaches the line cap.
            if not latest and not thread.anchor and slot.top+slot.h>pos then
                thread.anchor,thread.offset=thread.lines[i],pos-slot.top
            end
            if slot.top+slot.h<=pos+api.height then last=i end
        end
        thread.older=latest and 0 or math.max(1,n-last)
        if F.MarkRead then
            F:MarkRead(function(note)
                local i=note.kind=="contacts" and whisperIndex(thread,note.row)
                return i and (latest or i<=last and slots[i].top>=pos)
            end)
        end
    end
    S.paint=function(token)
        if gen~=F.generation then return end
        local y,target,position,offset=0,thread.target,nil,0
        local n=#thread.lines
        if not target and (thread.older or 0)>0 then
            target,offset=thread.anchor,thread.offset or 0
            position=0
        end
        for i,slot in ipairs(slots) do
            local entry=thread.lines[i]
            local mine=entry and entry.mine
            local text=entry and entry.body
            if i==1 and n==0 then text=introText(peer,"Your first whisper goes here.") end
            visible(slot.bg,text~=nil)
            visible(slot.body,text~=nil)
            visible(slot.time,text~=nil)
            visible(slot.hit,text~=nil)
            if text then
                pane:anchor(slot.body,0,0,242,340)
                if slot.text~=text then
                    if P.FitPhone then P.FitPhone(slot.body,text,16,true) else slot.body:SetText(text) end
                    slot.text=text
                end
                slot.body:SetTextColor(P.rgb(mine and "ffffff" or incoming))
                local raw=read(slot.body.GetUnboundedStringWidth,slot.body) or #text*9
                local w=math.min(287,math.max(102,math.ceil(raw)+45))
                local x=mine and 364-w or 10
                local height=read(slot.body.GetStringHeight,slot.body)
                local h=math.max(40,height and height>0 and math.ceil(height)+18 or math.ceil(raw/(w-40))*21+19)
                F:ShapeBubble(slot.bg,mine,mine and matched and pink or not mine and bubble or nil)
                pane:anchor(slot.bg,x,y,w,h)
                pane:anchor(slot.body,x+(mine and 12 or 22),y+4,w-38,h-8)
                pane:anchor(slot.time,mine and x-56 or x+w+2,y,52,h)
                pane:anchor(slot.hit,6,y,360,h)
                slot.time:SetText(entry and read(date,"%H:%M",entry.at) or "")
                slot.top,slot.h=y,h
                if target and target==entry then position=y+offset end
                y=y+h+7
            end
        end
        thread.target=nil
        pane:finish(y,position,moved)
        return thread.older==0 and whisperIndex(thread,token)
    end
    S.paint()
end
local function conversation(person)
    local name,id=person.name,key(person)
    local matched=person.source=="match"
    -- Share roster reads within one paint only. Button actions check again.
    local snapshot=matched and {} or nil
    local peer=matched and S.Live(name,snapshot)
    local known=matched and S.saved[name]
    local usable,reasonText=current(person,snapshot)
    local thread=S.threads[id]
    if not thread and not matched and not person.reason then
        -- WoW, Guild and Battle.net can list the very same local character.
        -- The Match channel keeps its own lifetime and mutual-consent checks.
        for previous,t in pairs(S.threads) do
            if t.person.source~="match" and t.person.name==name and not t.person.reason then
                thread,t.person=t,person
                S.threads[previous],S.threads[id]=nil,t
                break
            end
        end
    end
    if not thread then
        reserve()
        thread={person=person,lines={}}
        S.threads[id]=thread
    end
    touch(thread)
    local g,why=group()
    F:Title(person.mutual and "You matched!" or labels[person.source],closePerson)
    if matched then F:Box(14,8,348,80,"911047") end
    S.MatchFace(person,25,18,60)
    if matched then S.MatchCrest(307,22,41) end
    F:Text(99,17,matched and 203 or 250,29,name,21,matched and "ffffff" or F.fg,nil,true)
    F:Text(99,48,matched and 204 or 249,23,L(labels[person.source]).."  ·  "..L(reasonText or "Online")..(known and "  ·  "..L("Saved") or ""),15,matched and "ffe1eb" or F.dim,nil,true)
    local starred=S.stars[id]
    F:Button(14,98,104,37,starred and "Unstar" or "Star",function()
        S.stars[id]=not starred
        F:Refresh()
    end,starred and pink or F.card,starred and "ffffff" or F.fg,16)
    inviteButton(matched and usable or person,124,98,116,g,why,snapshot)
    if matched and peer and (peer.requested or peer.untilTime-GetTime()<S.refreshWindow) then
        F:Button(246,98,116,37,"Share profile",function()
            if S.person==person and S.Live(name)==peer and peer.session==person.session then S.Share(name)
            else F:Toast("Contact unavailable") end
        end,pink,"ffffff",15)
    elseif matched and not known and usable then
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
    if matched and peer and (peer.route=="WHISPER" or peer.requested) then
        local line=F:Text(14,141,348,24,"",14,F.dim,"CENTER")
        local function update(now)
            local left=peer.untilTime-now
            local message
            if left<=0 then message=L("Profile expired.")
            elseif peer.requested or left<S.refreshWindow then
                local key=peer.requested and "Expires in %ds. Share profile to reply." or "Expires in %ds. Share profile to refresh."
                message=L(key):format(math.ceil(left))
            else
                local wait=math.ceil(left-S.refreshWindow)
                local hint=wait>0 and L("Refresh in %ds."):format(wait) or L("Refresh soon.")
                message=hint.." "..L(known and "Name saved on this character." or "Save name, region and realm.")
            end
            if line:GetText()~=message then
                if P.FitPhone then P.FitPhone(line,message,14,true) else line:SetText(message) end
            end
        end
        update(GetTime())
        S.expiryHint={gen=F.generation,update=update}
    elseif matched then
        F:Text(14,141,348,24,known and "Saved on this character. Re-match after login." or "Save name keeps only the character, region and realm.",14,F.dim,"CENTER")
    else F:Text(14,141,348,24,"Whisper   ·   Only stored for this session",14,F.dim,"CENTER") end
    conversationBubbles(thread,peer,matched)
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
        F:Button(228,444,134,31,"Clear chat",function()
            thread.lines,thread.draft,thread.older={},nil,nil
            thread.anchor,thread.offset,thread.target=nil,nil,nil
            pruneWhispers()
            F:Refresh()
        end,F.card,F.fg,15)
    end
    local box,generation=nil,F.generation
    local function send(text,preset)
        if person~=S.person or not S.ActiveInput(box,generation) then return end
        if not plain(text,240) or not text:find("[%w\128-\255]") then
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
            F:Button(14+((i-1)%2)*177,421+math.floor((i-1)/2)*42,171,37,text,function() send(text,true) end,F.card,F.fg,14,true)
        end
    else
        F:Text(9,477,358,28,"Share your profile or send a group invitation.",14,F.dim,"CENTER")
    end
    box=F:Input(14,574,263,45,thread.draft or "",128,function(text) send(text,false) end,"Whisper")
    if box.hint and P.FitPhone then P.FitPhone(box.hint,L("Whisper").." "..name,15,true) end
    if box.fill then box.fill:SetTexture(P.media.."Letters\\Pill.tga") end
    S.editing=box
    local update=box:GetScript("OnTextChanged")
    box:SetScript("OnTextChanged",function(edit,byUser)
        if update then update(edit,byUser) end
        if byUser and S.person==person and S.ActiveInput(box,generation) then
            local text=read(edit.GetText,edit)
            if plain(text,512) then thread.draft=text end
        end
    end)
    local sendKey=F:Button(283,574,79,45,"Send",function() send(read(box.GetText,box),false) end,matched and pink or blue,"ffffff",16)
    if sendKey.face then sendKey.face:SetTexture(P.media.."Letters\\Pill.tga") end
    if matched then
        F:Button(14,510,165,39,"Keep matching",function()
            S.person,S.paint,S.tab=nil,nil,"discover"
            F:Open("match")
        end,pink,"ffffff",16)
    else F:Button(14,510,165,39,S.fromMessages and "Back to messages" or "Back to contacts",closePerson,F.card,F.fg,16) end
    F:Button(186,510,176,39,"Check status",function()
        if S.person~=person or F.generation~=generation then return end
        F:Refresh()
        if matched then
            local contact,why=current(person)
            if why=="Check status" then F:Toast("Could not confirm this contact is online.")
            elseif why=="Refresh first" then F:Toast("Use Share profile to request a refresh.")
            else F:Toast(contact and "Online. Profile is current." or why) end
        end
    end,F.card,F.fg,16)
    F:Box(14,560,348,1,F.dim,.24)
end
-- Query only on an explicit visit or refresh. A roster event redraws the
-- list, never requests another update in a loop.
local function request(source,manual)
    if not unlocked() then return end
    local now=GetTime()
    if (source=="all" or source=="guild") and read(IsInGuild)==true and C_GuildInfo
        and (not S.lastGuild or now-S.lastGuild>=(manual and 5 or 30)) then
        S.lastGuild=now
        read(C_GuildInfo.GuildRoster)
    end
    if (source=="all" or source=="wow") and C_FriendList
        and (not C_FriendList.IsLegacyFriendSystemEnabled or read(C_FriendList.IsLegacyFriendSystemEnabled)==true)
        and (not S.lastFriends or now-S.lastFriends>=(manual and 5 or 30)) then
        S.lastFriends=now
        read(C_FriendList.ShowFriends)
    end
end
local function list(source,g,why,c)
    local snapshot=(source=="match" or source=="all") and {} or nil
    local roster,message=rows(source,c,nil,snapshot)
    local selected={}
    local find,generation=nil,F.generation
    local function search(text)
        if S.ActiveInput(find,generation) and plain(text,160) then S.query=text S.page=1 F:Refresh() end
    end
    find=F:Input(14,82,198,37,S.query or "",40,search,"Find a player")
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
        if F.app=="match" then S.MatchCrest(157,224,62)
        else S.Face("1",140,210,96) end
        S.Wrap(28,321,320,74,message or (S.starred and "Open a player and tap Star." or q~="" and "No players found."
            or source=="match" and "Mutual matches and remembered names appear here." or "No visible characters."),18,F.dim,"CENTER")
    end
    for i=1,5 do
        local r=selected[(S.page-1)*5+i]
        if not r then break end
        local y=130+(i-1)*79
        F:Box(14,y,348,73,F.card)
        S.MatchFace(r,25,y+12,49)
        F:Text(83,y+6,156,23,(S.stars[key(r)] and "* " or "")..r.name,18,nil,nil,true)
        local detail=r.class and ((r.level and r.level.." " or "")..(r.source=="match" and L(r.class) or r.class))
        F:Text(83,y+30,156,18,source=="all" and labels[r.source] or detail or labels[r.source],14,F.dim,nil,source~="all" and detail~=nil)
        F:Text(83,y+49,156,18,r.reason or (r.online and "Online" or "Offline"),14,F.dim)
        if c.id and (not r.reason or r.source=="match") then
            F:Button(14,y,222,73,"",function()
                S.person,S.fromMessages=r,nil
                F:Refresh()
            end,false)
            if r.online or S.pending[r.name] then inviteButton(r,242,y+18,114,g,why,snapshot)
            else F:Text(242,y+18,107,37,">",20,F.dim,"RIGHT") end
        elseif r.reason~="View only" then F:Text(242,y+18,114,37,"View only",15,F.dim,"CENTER") end
    end
    if S.page>1 then F:Button(14,532,105,36,"Previous",function() S.page=S.page-1 F:Refresh() end) end
    F:Button(125,532,126,36,L("Refresh").." "..S.page.."/"..pages,function()
        request(source,true)
        S.query=""
        F:Refresh()
    end,nil,nil,nil,true)
    if S.page<pages then F:Button(257,532,105,36,"Next",function() S.page=S.page+1 F:Refresh() end) end
    local hint=source=="bnet" and "Only Forever character names are shown."
        or source=="match" and "Remembered names need fresh mutual interest."
        or "Tap a name to whisper or share a Match profile."
    local note=c.id and L(hint).." "..L("Releasing a hold only affects iPeel.")
        or "You can browse available characters now. Refresh once the client can verify your identity."
    S.Wrap(16,573,344,48,note,14,F.dim,"CENTER",c.id~=nil)
end
local function page(contacts)
    local c,missing,partial=S.context()
    if c then S.Scope(c) end
    S.rendered,S.editing,S.editor,S.dirty,S.paint=F.generation,nil,nil,nil,nil
    if S.lastApp~=F.app then
        S.person,S.query,S.starred,S.page,S.fromMessages=nil,nil,nil,1,nil
        if contacts and not S.openThread then request(S.source) end
    end
    S.lastApp=F.app
    if not c then
        S.person,S.fromMessages,S.openThread=nil,nil,nil
        if not contacts then
            F:Title("Match")
            S.MatchSkin()
            S.cupid(135,105,106)
            S.Wrap(25,229,326,72,L("Match is paused. Your %s is unavailable."):format(L(missing)),19,F.fg,"CENTER",true)
            F:Button(18,315,340,43,"Check again",function() F:Refresh() end,pink,"ffffff")
            F:Button(18,370,340,43,"Browse Contacts",function() F:Open("contacts") end)
            if S.visible then F:Button(18,425,340,43,"Hide my profile",function() S.Hide() F:Refresh() end) end
            return
        end
    end
    if contacts and S.openThread then
        S.person,S.openThread,S.fromMessages=S.openThread,nil,true
    end
    if not contacts then S.MatchSkin() end
    if S.person then return conversation(S.person) end
    F:Title(contacts and "Contacts" or "Match")
    local tabs=contacts and {"all","wow","guild","bnet","match"} or {"discover","matches","profile"}
    local widths=contacts and {46,63,64,98,77} or {116,116,116}
    local x=14
    for i,id in ipairs(tabs) do
        local target=id
        local selected=(contacts and S.source or S.tab)==target
        local function openTab()
            S.detail=nil
            if contacts then S.source=target request(target) else S.tab=target end
            S.query,S.page,S.starred=nil,1,nil
            F:Refresh()
        end
        if contacts then F:Button(x,6,widths[i]-3,36,labels[id],openTab,selected and blue or F.card,selected and "ffffff" or F.fg,15)
        else S.MatchTab(i,x,widths[i]-3,labels[id],openTab,selected) end
        x=x+widths[i]
    end
    if not c then
        F:Text(18,47,344,24,L("View only").."   ·   "..L("Waiting for").." "..L(missing),15,F.dim,nil,true)
        return list(S.source,nil,nil,partial)
    end
    local g,why=group()
    local region=({[1]="NA",[2]="KR",[3]="EU",[4]="TW",[5]="CN"})[c.region]
    if not contacts and S.visible then
        F:Text(18,47,46,24,region or tostring(c.region),15,F.dim,nil,true)
        F:Button(58,45,134,28,"Sharing  ·  Manage",function()
            if S.tab=="profile" then return end
            S.tab,S.detail="profile",nil
            F:Refresh()
        end,"652241","ffdc93",14)
    else F:Text(18,47,175,24,(region or "Region "..c.region).."  ·  "..(c.realm or "Realm "..c.id),15,F.dim,nil,true) end
    local held=S.total(S.pending)
    local pending=L("Pending")
    local seats=held>0 and "  ·  "..(pending=="Pending" and held.." held" or pending.." "..held) or ""
    F:Text(196,47,162,24,g and L("Group").." "..g.size.."/"..g.capacity..seats or why,15,F.dim,"RIGHT",g~=nil)
    if contacts or S.tab=="matches" then list(contacts and S.source or "match",g,why,c)
    elseif S.tab=="profile" then S.editing=true S.edit()
    else S.discover() end
end
F:Register("contacts",function() page(true) end)
F:Register("match",function()
    local fg,dim,card=F.fg,F.dim,F.card
    page(false)
    F.fg,F.dim,F.card=fg,dim,card
end)
