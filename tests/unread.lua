-- Real phone routes with synthetic events only. The saved guide contains
-- script indices. Session notifications and their renderers stay out of it.
local ui=dofile("tests/alpha/wow.lua")
local now=1800000000
function GetServerTime() return now end
function UnitRace() return "Night Elf","NightElf" end
function UnitSex() return 2 end
function UnitName(unit) return unit=="player" and "Hero" or "Ally" end
local reload
for line in io.lines("iPeel/iPeel.toc") do
    local name=line:match("^(%w+%.lua)")
    if name then
        assert(loadfile("iPeel/"..name))("iPeel",P)
        if name=="Inbox.lua" then reload=P.Phone.initializers[#P.Phone.initializers] end
    end
end
local F=P.Phone
local signals=0
local signal=F.Signal
function F:Signal(note)
    local recent=self:Previews()
    assert(note.unread and self.notes[#self.notes]==note and recent[#recent]==note)
    if self.homeData then assert(self.homeData.rows[1].note==note) end
    signals=signals+1
    if signal then signal(self,note) end
end
local function find(text)
    for i=1,F.pool.Text.used do
        local label=F.pool.Text[i]
        if label:GetText()==text then return label end
    end
end
local function button(s)
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        if b.caption:GetText()==s then return b end
    end
end
local function conversation(s,count)
    F:Open("messages")
    local t=assert(find(s),s)
    local y=-t.point[5]
    local badge
    for i=1,F.pool.Text.used do
        local v=F.pool.Text[i]
        if v.point[4]==240 and -v.point[5]==y then badge=v:GetText() end
    end
    assert(badge==(count and tostring(count) or nil),s.." badge")
    for i=1,F.pool.Button.used do
        local b=F.pool.Button[i]
        local top=-b.point[5]
        if y>=top and y<top+b.height then return ui.press(b) end
    end
    error("Missing conversation "..s)
end
fire("PLAYER_LOGIN")
fire("PLAYER_ENTERING_WORLD")
advance(3)
ui.press(P.whatsNew.close)
advance(2)
local hello=assert(F:Previews()[1])
assert(signals==1 and hello.guide.tip=="hello" and F:Unread()==1)
conversation("Selene",1)
assert(button("Pick a portrait") and not hello.unread and not hello.guide.unread and F:Unread()==0)
F:Home()
reload(F)
local restored=assert(F:Previews()[1])
assert(not restored.unread and signals==1 and F:Unread()==0)
F:DismissNote(restored)
F:Follow(restored)
assert(F.app=="home" and #F:Previews()==0)
reload(F)
advance(5)
assert(signals==1 and F:Unread()==0 and #F:Previews()==0)
-- Same sender and timestamp. Opening a conversation reads the displayed
-- card only, and paging back reads the older one.
F.db.partner={race=3,gender=2,guide={state="done",rows={
    {id=6,tip="match",ended=now,voice=2,line=1,unread=true},
    {id=6,tip="queue",ended=now,voice=2,line=1,unread=true},
}}}
reload(F)
local cards=F:Previews()
assert(F:Unread()==2 and signals==1)
conversation("Selene",2)
assert(button("See PvP Stats") and cards[1].unread and not cards[2].unread)
assert(F:Unread()==1 and F:Unread("partner6")==1)
conversation("Selene",1)
assert(button("Explore Match") and F:Unread()==0)
assert(not button("Newer") and not button("Older"))
F.messageScroll:move(3000,true)
F.messageScroll:move(0,true)
assert(button("Explore Match") and F:Unread()==0)
conversation("Selene")
F:Home()
F:Follow(cards[1])
assert(button("Explore Match") and F:Unread()==0)
F:Open("partner")
ui.press(button("Clear partner history"))
ui.press(button("Delete partner texts"))
F:Home()
F:Follow(cards[1])
assert(F.app=="home" and #F:Previews()==0 and F:Unread()==0)
-- A non-message alert and the player's own team request cannot increase
-- the Messages badge. Legacy supporters have their own read-only threads.
F.db.inbox.cheers={{at=now-2,avatar=1,line=1},{at=now-1,avatar=2,line=2}}
reload(F)
assert(#F.db.inbox.cheers==2 and F:Unread()==0 and #F:Previews()==0)
local function historicalCard(i,title)
    local row=F.db.inbox.cheers[i]
    return F:Notify("cheer",title,F.letters.cheer(row),"messages",true,row)
end
local alert=F:Notify("match","You matched!","Open Match.","match")
assert(F:Unread()==0 and #F.notes==1)
P.mapCode="AB"
F:NewField("AB")
F:Team("You","On my way",true)
assert(F:Unread()==0 and #F.notes==1 and signals==2)
F:Team("Ally","Watch Farm")
F:Team("Ally","Need help")
local calls=F:Previews()
assert(F:Unread()==2 and F:Unread("team")==2 and calls[2].text=="Need help")
-- Simulate two pending cards from the old build, independently of combat.
local pip=historicalCard(1,"Pip Finch")
local nell=historicalCard(2,"Nell Vale")
local before=signals
F:Credit(2,false,2)
assert(signals==before and #F.db.inbox.cheers==2 and F:Previews()[2]==nell)
assert(F:Unread()==4 and F:Unread("cheer")==2)
conversation("Arathi Basin",2)
assert(F:Unread()==2 and not calls[1].unread and not calls[2].unread)
F.teamEdit:SetFocus()
F:Team("Ally","Wait")
assert(F:Unread()==3 and F.teamPending)
F.teamEdit:ClearFocus()
advance(1)
assert(F:Unread()==2 and find("Wait"))
assert(not find("Announcer"))
conversation(nell.title,1)
assert(not nell.unread and pip.unread and F:Unread("cheer")==1)
conversation(pip.title,1)
assert(not pip.unread)
assert(F:Unread()==0 and #F.notes==1)
F:Home()
local recent=F:Previews()
assert(#recent==2 and not recent[1].unread and not recent[2].unread)
F:Follow(recent[2])
assert(F.thread=="team" and F:Unread()==0)
F:Home()
F:NewField(nil)
P.mapCode=nil
F:Follow(recent[1])
assert(F.app=="home" and #F:Previews()==1 and F:Previews()[1]==alert)
F:Follow(alert)
assert(F.app=="match" and #F.notes==0 and F:Unread()==0)
F:DismissNote(alert)
F:Home()
-- A retained card always has a retained source. Expired callbacks and
-- previews removed by deletion cannot open a different conversation.
P.mapCode="AB"
F:NewField("AB")
F:Team("Ally","First call")
local old=F:Previews()[1]
for i=1,23 do F:Team("Ally","Call "..i) end
assert(old.text=="First call" and not old.unread and F:Unread("team")==20)
assert(F:Unread()==20 and #F:Previews()==2)
F:Follow(old)
assert(F.app=="home" and F:Unread()==20)
F:Open("eraseCallHistory")
ui.press(button("Delete team calls"))
assert(F:Unread()==0 and #F:Previews()==0)
local archived=historicalCard(1,"Pip Finch")
assert(F:Unread("cheer")==1)
F:Open("eraseCheers")
ui.press(button("Delete cheers"))
assert(F:Unread()==0 and #F:Previews()==0)
F:NewField(nil)
P.mapCode=nil
F:Home()
F:Follow(archived)
assert(F.app=="home" and not archived.unread and #F.db.inbox.cheers==0)
-- A restored guide outside the shared twenty-message limit cannot leave a
-- badge for a card the player can no longer reach.
F.db.partner={race=3,gender=2,history={},guide={state="done",rows={
    {id=6,tip="queue",ended=now,voice=2,line=1,unread=true},
}}}
for i=1,20 do
    F.db.partner.history[i]={id=6,code="AB",ended=now+i,line=1,photo=3,k=3,mask=1}
end
reload(F)
assert(F:Unread()==0 and #F:Previews()==0)
assert(#ui.sends==0)
print("PASS Messages badge, read previews, greeting recovery, exact guide, focus, removal and sender isolation")
