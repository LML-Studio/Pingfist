-- Native conversation index, private reactions, archive and re-entry boundaries.
local ui=dofile("tests/alpha/wow.lua")
local now,started=1800000000,nil
function GetServerTime() return now end
function UnitRace() return "Night Elf","NightElf" end
function UnitSex() return 2 end
function UnitName(unit) return unit=="player" and "Hero" or "Ally" end
function UnitGUID() return "Player-0-ABC" end
C_PvP={
    GetActiveMatchState=function() return live and 3 or 0 end,
    GetActiveMatchDuration=function() return started and now-started end
}
local reload
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then
        assert(loadfile("iPeel/"..name))("iPeel",P)
        if name=="Inbox.lua" then reload=P.Phone.initializers[#P.Phone.initializers] end
    end
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
local F=P.Phone
local function find(text)
    for i=1,F.pool.Text.used do
        local t=F.pool.Text[i]
        if t:GetText()==text then return t end
    end
end
local function key(label)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.caption:GetText()==label then return b end
    end
    local t=find(label)
    if t then
        local x,y=t.point[4]+t.width/2,-t.point[5]+t.height/2
        for i=1,F.pool.Button.used do
            local b=F.pool.Button[i]
            local left,top=b.point[4],-b.point[5]
            if x>=left and x<left+b.width and y>=top and y<top+b.height then return b end
        end
    end
end
local function tap(label)
    local b=assert(key(label),label)
    if b.messageReveal then b.messageReveal() end
    ui.press(b)
end
local function field(code)
    live=code~=nil
    started=code and now-60 or nil
    F:NewField(code)
    P.mapCode=code
end
local function list()
    F:Open("messages")
    assert(F.app=="messages" and not F.thread and find("Recent"))
end
local function title(s) assert(F.bar.title:GetText()==s,F.bar.title:GetText()) end
list()
assert(find("Selene") and not find("Announcer") and not find("Arathi Basin"))
tap("Selene")
title("Selene")
F:Back()
assert(not find("Fan club"))
-- One received call and one submitted request have distinct, anonymous
-- save records. Anything over the cap or with an unsafe body is discarded.
field("AB")
tap("Arathi Basin")
title("Arathi Basin")
assert(F.thread=="team")
for n=1,24 do
    now=now+1
    F:Team("HiddenName","Call "..n,false)
end
F:Team("You","Blacksmith - 3 incoming!",true)
local archive=F.db.inbox.battles
local one=archive[1]
assert(#archive==1 and #one.rows==20 and one.rows[1].text=="Call 6")
assert(one.rows[20].mine and not one.rows[1].sender and find("HiddenName"))
F:Team("You","/invite Bad",true)
F:Team("Player","|cff00ff00No",false)
assert(one.rows[#one.rows].text=="Blacksmith - 3 incoming!")
local oldSubmit=F.teamEdit:GetScript("OnEnterPressed")
F.teamEdit:SetText("Private draft")
F.teamEdit:run("OnTextChanged",true)
F:Back()
tap("Arathi Basin")
assert(F.teamEdit:GetText()=="Private draft")
field(nil)
assert(not F.draft and F.thread=="archive" and not key("Send"))
local archived=key("Blacksmith - 3 incoming!")
archived:run("OnMouseWheel",1)
assert(F.messageScroll.position==F.messageScroll.max-72 and find("Call 24"))
key("Call 24").swipe(0,72)
assert(F.messageScroll.position==F.messageScroll.max)
tap("Blacksmith - 3 incoming!")
assert(find("Blacksmith - 3 incoming!") and not key("Send"))
F:Back()
F:Back()
assert(not F.thread and find("Team   "..date("%b %d, %Y",one.at)))
-- Two different matches on the same day stay separate. A reload in the
-- same match may reuse an archive, never its old input or roster names.
now=now+900
field("AB")
tap("Arathi Basin")
F.teamEdit:SetText("Stale")
oldSubmit(F.teamEdit)
assert(#ui.sends==0)
F:Team("HiddenName","Hold this base",false)
assert(#archive==2)
now=now+20
reload(F)
F:Thread("team")
assert(find("Teammate") and find("Hold this base") and not find("HiddenName"))
F:Team("SecondName","Stay here",false)
assert(#F.db.inbox.battles==2 and #F.db.inbox.battles[2].rows==2)
F:Credit(22,false,22)
assert(#F.db.inbox.cheers==0 and F:Unread("cheer")==0)
-- Read a legacy save with more than twenty entries and discard sender data.
for i=1,22 do
    F.db.inbox.cheers[i]={avatar=1+i%3,at=now-22+i,line=i,sender="Fixture"}
end
reload(F)
local legacy=F.db.inbox.cheers
assert(#legacy==20 and legacy[1].line==3 and legacy[20].line==22)
assert(legacy[20].avatar==2 and not legacy[20].sender and F:Unread("cheer")==0)
field(nil)
-- Legacy partner history migrates into named conversations. Never swipe
-- from one person's photo into a different conversation.
F.db.partner.history={
    {code="AB",ended=now-1000,id=6,k=3,line=1,photo=3,mask=1},
    {code="WSG",ended=now-500,id=2,k=7,line=2,photo=6,mask=1},
    {code="AB",ended=now,id=6,k=11,line=3,photo=9,mask=1},
}
F.db.inbox.battles[3]={code="AB",at=now,rows={{at=now,text="|Tpath|t"}}}
F.db.inbox.cheers[21]={at=now,line=900}
reload(F)
assert(#F.db.partner.history==3 and #F.db.inbox.battles==2 and #F.db.inbox.cheers==19)
list()
tap("Selene")
title("Selene")
assert(F.pool.Button[1].messagePhoto and F.messageScroll.position==F.messageScroll.max)
F.pool.Button[1].messageReveal()
local remained=F.messageScroll.position
ui.press(F.pool.Button[1])
assert(F.app=="attachment")
F.pool.Button[1].swipe(-80,0)
assert(F.pool.Image[1].file:find("selene-09",1,true))
F:Back()
title("Selene")
assert(F.messageScroll.position==remained)
F:Back()
tap("Mira")
title("Mira")
F:Home()
list()
-- Direct conversations are a transient view owned by Contacts.
local opened=0
local contacts=F.MessageContacts
function F:MessageContacts()
    return {{name="Teal",source="wow",at=now+1,text="Ready?",open=function() opened=opened+1 end}}
end
F:Refresh()
tap("Teal")
assert(opened==1 and #ui.sends==0)
F.MessageContacts=contacts
for i=1,25 do
    now=now+1000
    field("AB")
    F:Team("Ally","Match "..i,false)
    field(nil)
end
list()
local count=#F.db.inbox.battles
assert(count==20 and find("Match 25") and key("Contacts"))
assert(F.messageScroll.max==20*84-509 and not key("Older"))
key("Match 25").swipe(0,72)
assert(F.messageScroll.position==72)
F.messageScroll:move(3000,true)
assert(F.messageScroll.position==F.messageScroll.max)
tap("History")
tap("Save team history    On")
tap("Cancel")
assert(#F.db.inbox.battles==count)
tap("Save team history    On")
tap("Stop saving and delete")
assert(not F.db.inbox.save and #F.db.inbox.battles==0)
field("WSG")
-- A stale record with the same start cannot silently restore saving.
F.db.inbox.battles={{code="WSG",at=now,start=started,rows={{text="Do not restore",at=now}}}}
reload(F)
F:Thread("team")
assert(not find("Do not restore") and not F.db.inbox.save)
F:Team("Captain","Check the tunnel",false)
assert(find("Check the tunnel") and #F.db.inbox.battles==0)
field(nil)
assert(not F.thread and find("Recent") and not key("Send"))
tap("History")
tap("Clear K.O. cheers")
tap("Delete cheers")
assert(#F.db.inbox.cheers==0 and #F.db.partner.history==3)
assert(#ui.sends==0)
-- Exercise the full app route with a real pooled editor and the native
-- Contacts provider, including the delayed availability of realm data.
local whispers,ignored,restricted={},false,false
function UnitFullName() return "Hero","Training" end
function GetNormalizedRealmName() return "Training" end
function GetCurrentRegion() return 1 end
C_FriendList={
    IsIgnored=function() return ignored end,
    GetNumFriends=function() return 2 end,
    GetFriendInfoByIndex=function(i) return {name=i==1 and "Lena Vale" or "Tess River",connected=true} end,
}
C_ChatInfo={
    InChatMessagingLockdown=function() return restricted end,
    SendChatMessage=function(text,channel,_,player)
        assert(channel=="WHISPER" and player=="Lena Vale")
        whispers[#whispers+1]=text
    end,
}
list()
tap("New message in Contacts")
assert(find("Lena Vale") and not key("Lena Vale"))
function GetRealmID() return 42 end
F:Refresh()
tap("Lena Vale")
local edit=F.social.editing
edit:SetText("See you at the gate")
edit:run("OnTextChanged",true)
fire("CHAT_MSG_WHISPER","Meet at five?","Lena Vale-Training")
assert(edit:GetText()=="See you at the gate" and F:Unread("contacts")==0)
F:Home()
fire("CHAT_MSG_WHISPER","No thread yet","Tess River-Training")
fire("CHAT_MSG_WHISPER","Wrong realm","Lena Vale-Other")
assert(F:Unread("contacts")==0)
list()
tap("New message in Contacts")
assert(not F.social.person and key("Lena Vale") and not key("Send"))
tap("Tess River")
F:Home()
fire("CHAT_MSG_WHISPER","I am here","Tess River-Training")
fire("CHAT_MSG_WHISPER","Ready?","Lena Vale-Training")
assert(F:Unread("contacts")==2)
local cards=F:Previews()
assert(#cards==2 and cards[1].title=="New whisper" and not next(cards[1].row))
assert(cards[2].text=="Check your open conversations." and not next(cards[2].row))
restricted=true
F:Follow(cards[1])
assert(F.app=="home" and F:Unread("contacts")==2)
restricted=false
F:Follow(cards[1])
assert(F.app=="contacts" and F.social.person.name=="Tess River" and find("I am here"))
assert(F:Unread("contacts")==1 and not cards[1].unread and cards[2].unread)
tap("Clear chat")
F:Home()
F:Follow(cards[1])
local remaining=F:Previews()
assert(F.app=="home" and remaining[#remaining]==cards[2] and remaining[1]~=cards[1])
list()
assert(find("Ready?") and find("Lena Vale") and find("1"))
tap("Lena Vale")
assert(F:Unread("contacts")==0 and not cards[2].unread and find("Meet at five?"))
assert(F.app=="contacts" and key("Back to messages") and F.social.editing:GetText()=="See you at the gate")
tap("Send")
assert(#whispers==1 and whispers[1]=="See you at the gate")
for i=1,4 do fire("CHAT_MSG_WHISPER","Line "..i,"Lena Vale-Training") end
assert(find("Line 4") and F:Unread("contacts")==0)
F:Home()
F:Follow(cards[2])
assert(find("Ready?") and F.messageScroll.position<F.messageScroll.max and not key("Latest"))
F.messageScroll:move(5000,true)
assert(F.messageScroll.position==F.messageScroll.max and find("Line 4"))
tap("Back to messages")
assert(F.app=="messages" and not F.thread and find("Lena Vale"))
assert(F:Unread("contacts")==0)
fire("CHAT_MSG_WHISPER","Later","Lena Vale-Training")
assert(F:Unread("contacts")==1)
ignored=true
fire("IGNORELIST_UPDATE")
assert(F:Unread("contacts")==0)
for _,preview in ipairs(F:Previews()) do assert(preview.kind~="contacts") end
F:Follow(cards[2])
assert(F.app=="messages" and not F.thread)
assert(not find("Lena Vale") and #F.db.inbox.battles==0 and #F.db.social.remembered==0)
local function private(t)
    for k,v in pairs(t) do
        assert(k~="whisper" and k~="threads" and k~="draft")
        if type(v)=="table" then private(v)
        elseif type(v)=="string" then
            assert(v~="Lena Vale" and v~="Tess River" and v~="See you at the gate" and v~="Meet at five?")
        end
    end
end
private(F.db)
assert(#whispers==1 and #ui.sends==0)
print("PASS Messages list, date and team isolation, session contacts, retention, privacy, gestures and legacy attachments")
