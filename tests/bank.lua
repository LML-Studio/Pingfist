-- Offline Lua 5.1, stand-alone event pump. No game, mail or saved files read.
local clock,when=100,1800044400
local guid,money="Player-41-A001",123456
local secret={}
function issecretvalue(value) return value==secret end
function canaccessvalue(value) return value~=secret end
function canaccesstable(value) return value~=secret end
function UnitGUID() return guid end
function UnitName() return "Test","Clam" end
function GetRealmName() return "Reef" end
function GetMoney() return money end
function GetServerTime() return when end
function GetTime() return clock end
local hooks,queue,frame
function hooksecurefunc(object,name,fn)
    if not fn then fn,name=name,object end
    hooks[name]=fn
end
function CreateFrame()
    frame={events={}}
    function frame:RegisterEvent(event) self.events[event]=true end
    function frame:SetScript(_,f) self.run=f end
    return frame
end
C_Timer={}
function C_Timer.NewTimer(t,fn)
    local h={at=clock+t,fn=fn}
    function h:Cancel() self.cancelled=true end
    queue[#queue+1]=h
    return h
end
local function step(n)
    n=n or 2
    clock,when=clock+n,when+math.floor(n)
    for i=#queue,1,-1 do
        local h=queue[i]
        if h.at<=clock then
            table.remove(queue,i)
            if not h.cancelled then h.fn() end
        end
    end
end
local function emit(event,...)
    assert(frame.events[event],event)
    frame.run(frame,event,...)
end
local function never() error("No game action is allowed") end
TakeInboxMoney,AutoLootMailItem,SendMail=never,never,never
GetInboxText,SendChatMessage,SendAddonMessage,AcceptTrade=never,never,never,never
local letters={}
function GetInboxNumItems() return #letters,999 end
function GetInboxHeaderInfo(i) return nil,nil,"SENDER","SUBJECT",letters[i][1],letters[i][3] or 0 end
function GetInboxInvoiceInfo(i)
    return letters[i][2],"ITEM","BUYER",letters[i][4] or 520,2000,5,25
end
function GetSendMailMoney() return 900 end
function GetSendMailPrice() return 30 end
function GetPlayerTradeMoney() return 200 end
function GetTargetTradeMoney() return 20 end
ERR_TRADE_COMPLETE="Deal."
ERR_TRADE_CANCELLED="Cancelled."
local mob,slots=true,1
function GetNumLootItems() return slots end
function GetLootSlotType() return 2 end
function GetLootSourceInfo()
    if mob==secret then return secret,1 end
    return "Creature-12",99,mob and "Vehicle-87" or "Object-22",7
end
Enum={LootSlotType={Money=2}}
YOU_LOOT_MONEY="You loot %s."
LOOT_MONEY_SPLIT_GUILD="Group %1$s. Guild %2$s."
GOLD_AMOUNT,SILVER_AMOUNT,COPPER_AMOUNT="%d Gold","%d Silver","%d Copper"
local B,receipts,base
local function login()
    hooks,queue={},{}
    local P={}
    assert(loadfile("iPeel/Apps/BankLedger.lua"))("iPeel",P)
    B=P.Bank
    local opening=money
    money=0
    emit("PLAYER_LOGIN")
    emit("PLAYER_MONEY")
    money=opening
    emit("PLAYER_ENTERING_WORLD")
    base=money
end
local function change(delta)
    money=money+delta
    emit("PLAYER_MONEY")
    emit("PLAYER_MONEY")
end
local function expect(kind,delta)
    step()
    local last=B.current.log[1]
    assert(last and last.kind==kind and last.delta==delta,(last and last.kind or "?").." expected "..kind)
    local summary=B.Summary(B.current,0)
    assert(summary.plus-summary.minus==money-base)
    receipts=(receipts or 0)+1
end
local function mail(payload,index,delta,action)
    letters=payload
    emit("MAIL_SHOW")
    hooks[action or "TakeInboxMoney"](index)
    table.remove(letters,index)
    change(delta)
    emit("MAIL_INBOX_UPDATE")
    emit("MAIL_INBOX_UPDATE")
    emit("MAIL_CLOSED")
end
local function loot(message,id)
    emit("CHAT_MSG_MONEY",message,nil,nil,nil,nil,nil,nil,nil,nil,nil,id)
end

login()
assert(B.current.money==money and B.current.name=="Test Clam" and #B.current.log==0)
assert(#B.current.days==1 and B.Summary(B.current,0).plus==0)
local _,history=B.Summary(B.current,30)
assert(#history==30 and history[29].money==nil and history[30].money==money)
emit("PLAYER_LOGIN")
emit("PLAYER_MONEY")
assert(#B.current.log==0)
letters={{500,"seller"}}
emit("MAIL_SHOW")
emit("MAIL_INBOX_UPDATE")
assert(not frame.events.MAIL_SUCCESS)
step()
assert(#B.current.log==0)
hooks.TakeInboxMoney(1)
emit("MAIL_FAILED")
letters={}
emit("MAIL_INBOX_UPDATE")
change(500)
expect("Other",500)
letters={{500,"seller"}}
emit("MAIL_SHOW")
hooks.TakeInboxMoney(1)
emit("MAIL_FAILED")
hooks.TakeInboxMoney(1)
letters={}
emit("MAIL_INBOX_UPDATE")
change(500)
expect("Auction mail",500)
mail({{500,"seller"}},1,500,"AutoLootMailItem")
expect("Auction mail",500)
-- A late failure invalidates a disappearing message, even if a same-value
-- unrelated wallet credit arrives before the matching interval ends.
letters={{500,"seller"}}
emit("MAIL_SHOW")
hooks.TakeInboxMoney(1)
letters={}
emit("MAIL_INBOX_UPDATE")
emit("MAIL_FAILED")
change(500)
expect("Other",500)
-- Do not truncate a receipt's matching interval at a previous event's timer.
emit("QUEST_TURNED_IN",198,0,214)
step(1.4)
letters={{500,"seller"}}
emit("MAIL_SHOW")
hooks.TakeInboxMoney(1)
letters={}
emit("MAIL_INBOX_UPDATE")
step(.2)
change(500)
expect("Auction mail",500)
mail({{500,"buyer"}},1,500)
expect("Mail in",500)
mail({{500,"seller_temp_invoice"}},1,500)
expect("Mail in",500)
mail({{500,"seller",0,900}},1,500)
expect("Mail in",500)
mail({{500,"seller",10}},1,500)
expect("Other",500)
mail({{500,"seller"}},1,490)
expect("Other",490)
letters={{500,"seller"},{500,"buyer"}}
emit("MAIL_SHOW")
hooks.TakeInboxMoney(1)
letters[2]=nil
emit("MAIL_INBOX_UPDATE")
change(500)
expect("Other",500)
letters={{500,"seller"}}
emit("MAIL_SHOW")
hooks.TakeInboxMoney(1)
letters={}
emit("MAIL_CLOSED")
change(500)
expect("Other",500)
letters={{500,"seller"},{200,nil}}
emit("MAIL_SHOW")
hooks.TakeInboxMoney(1)
hooks.AutoLootMailItem(1)
hooks.AutoLootMailItem(2)
letters={}
emit("MAIL_INBOX_UPDATE")
local prior=#B.current.log
change(700)
expect("Mail in",200)
assert(#B.current.log==prior+2 and B.current.log[2].kind=="Auction mail" and B.current.log[2].delta==500)
hooks.SendMail("PRIVATE")
emit("MAIL_SEND_SUCCESS")
change(-930)
expect("Mail sent",-930)
emit("MAIL_CLOSED")
emit("TRADE_SHOW")
emit("TRADE_ACCEPT_UPDATE",1,1)
emit("TRADE_REQUEST_CANCEL")
emit("TRADE_CLOSED")
change(-180)
expect("Other",-180)
emit("TRADE_SHOW")
emit("TRADE_ACCEPT_UPDATE",1,1)
emit("TRADE_CLOSED")
change(-180)
emit("UI_INFO_MESSAGE",213,ERR_TRADE_COMPLETE)
expect("Trade",-180)
emit("MERCHANT_SHOW")
change(-37)
emit("MERCHANT_CLOSED")
expect("At vendor",-37)
emit("QUEST_TURNED_IN",42,200,38)
emit("QUEST_TURNED_IN",42,200,38)
change(76)
expect("Other",76)
change(201)
emit("QUEST_TURNED_IN",43,190,201)
expect("Quest",201)
emit("LOOT_READY")
slots=0
emit("LOOT_OPENED",true,false)
change(222)
emit("LOOT_CLOSED")
loot("Group 2 Silver 22 Copper. Guild 45 Gold.",5)
expect("Mob loot",222)
slots,mob=1,false
emit("LOOT_READY")
loot("You loot 3 Gold 2 Copper.",6)
change(30002)
expect("Loot",30002)
mob=true
emit("LOOT_READY")
emit("LOOT_OPENED",false,true)
loot("You loot 12 Copper.",7)
change(12)
expect("Loot",12)
emit("LOOT_READY")
step(30)
loot("You loot 12 Copper.",8)
change(12)
expect("Loot",12)
emit("LOOT_READY")
loot("You loot 12 Copper.",9)
loot("You loot 12 Copper.",9)
change(24)
expect("Other",24)
loot("You loot 12 Copper.",9)
change(12)
expect("Other",12)
emit("LOOT_READY")
loot("You loot 1|TInterface\\MoneyFrame\\UI-GoldIcon:12:12|t 22|TInterface\\MoneyFrame\\UI-CopperIcon.blp:14|t.",10)
change(10022)
expect("Mob loot",10022)
Enum=nil
LOOT_SLOT_MONEY=2
YOU_LOOT_MONEY="Vous recevez %s."
SILVER_AMOUNT="%d pièces d'argent"
emit("LOOT_READY")
loot("Vous recevez 14 pièces d'argent.",11)
change(1400)
expect("Mob loot",1400)
-- A matching amount outside its own grace is stale, even in an active batch.
loot("Vous recevez 3 pièces d'argent.",209)
step(1.4)
emit("QUEST_TURNED_IN",199,0,211)
step(.2)
change(300)
expect("Other",300)
mob=secret
emit("LOOT_READY")
loot("Vous recevez 14 pièces d'argent.",12)
change(1400)
expect("Loot",1400)
loot(secret,13)
change(1123)
expect("Other",1123)
loot("Vous recevez 14 pièces d'argent + 5 tokens.",14)
change(1400)
expect("Other",1400)
emit("QUEST_TURNED_IN",981,1,210)
loot("Vous recevez 3 pièces d'argent.",15)
change(510)
expect("Loot",300)
assert(B.current.log[2].kind=="Quest" and B.current.log[2].delta==210)
emit("QUEST_TURNED_IN",982,1,200)
loot("Vous recevez 2 pièces d'argent.",16)
change(200)
expect("Other",200)
local previous=money
money=secret
emit("PLAYER_MONEY")
assert(B.waiting and B.current.money==previous)
money=previous
emit("PLAYER_REGEN_ENABLED")
assert(not B.waiting)
local first=B.current.first
emit("PLAYER_LOGOUT")
local oldCount=#B.current.log
money=money+682
login()
assert(B.current.first==first and B.current.money==money and #B.current.log==oldCount and #B.Entries(B.current,0)==0)
assert(B.Summary(B.current,0).plus==0)
local other=money
money,guid=0,"Player-42-A001"
login()
assert(B.waiting and not B.current and select(2,B.Wallets())==other)
step(1)
local list,sum=B.Wallets()
assert(sum==other and #list==2 and #B.current.log==0 and B.current.money==0)
step(86400*3)
change(999)
expect("Other",999)
local period,daily=B.Summary(B.current,7)
assert(period.plus==999 and daily[4].money==0 and not daily[5].money and not daily[6].money)
assert(select(2,B.Wallets())==other+999)
-- Cross 90 observed days and 160 itemized entries, including a midnight.
for i=1,104 do
    step(86400)
    for j=1,41 do change(j%3==0 and -2 or 2) end
    step()
end
assert(#B.current.days==90 and #B.current.log==160 and #B.Entries(B.current,0)==160)
local total,points=B.Summary(B.current,0)
assert(#points==12 and total.plus-total.minus==money)
local week=B.Summary(B.current,7)
assert(week.plus==7*28*2 and week.minus==7*13*2)
assert(B.Summary(list[2],30).missing)
assert(#queue==0)
local function privacy(node)
    for k,v in pairs(node) do
        assert(not tostring(v):match("PRIVATE") and v~="SENDER" and v~="SUBJECT" and v~="ITEM" and v~="BUYER")
        if type(v)=="table" then privacy(v) end
    end
end
privacy(iPeelBankDB)
-- Optional namespaced mail implementation with record-shaped headers.
C_Mail={GetInboxNumItems=GetInboxNumItems,GetInboxHeaderInfo=function(i) return {money=letters[i][1],codAmount=0} end,
    GetInboxInvoiceInfo=function() return {invoiceType="seller",bid=520,deposit=5,consignment=25} end,
    AutoLootMailItem=never}
GetInboxNumItems,GetInboxHeaderInfo,GetInboxInvoiceInfo,AutoLootMailItem=nil,nil,nil,nil
login()
mail({{500}},1,500,"AutoLootMailItem")
expect("Auction mail",500)
local saved=B.current
saved.days[2]="bad"
saved.log[1]={at=saved.seen,kind="|Tunsafe",delta=0/0}
saved.log[2]={at=saved.seen,kind="|Tunsafe",delta=3}
saved.log[3]={at=saved.seen,kind="Quest",delta=4}
saved.days[1].sources["-Quest"]=5
iPeelBankDB.wallets.bogus={money=1000}
login()
assert(B.current.log[1].kind=="Other" and B.current.log[2].delta==4 and B.current.days[1].sources["-Quest"]==nil)
assert(#B.Wallets()==2)
change(120)
emit("PLAYER_LOGOUT")
assert(B.current.log[1].delta==120)
iPeelBankDB={schema=2,wallets={}}
login()
assert(not B.current and not next(iPeelBankDB.wallets))
iPeelBankDB=nil
money=secret
login()
assert(not B.current)
money=42
emit("PLAYER_MONEY")
assert(B.current.money==42 and #B.current.log==0)
money=42.5
emit("PLAYER_MONEY")
assert(B.current.money==42)
print("ClamCents ledger OK",receipts,"signed receipt scenarios, 4264 burst deltas, 90 observed days, 160 details, reload and alt isolation")
