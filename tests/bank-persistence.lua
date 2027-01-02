-- Rebuild the Lua environment on every login, reload and restart. Only
-- synthetic account data crosses this boundary, never a shared live table.
local function clone(value)
    if type(value)~="table" then return value end
    local copy={}
    for k,v in pairs(value) do copy[k]=clone(v) end
    return copy
end
local function equal(a,b)
    if type(a)~="table" then return a==b end
    if type(b)~="table" then return false end
    for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
    for k in pairs(b) do if a[k]==nil then return false end end
    return true
end
local A,B,C="Player-5-AAAA","Player-6-AAAA","Player-5-BBBB"
local epoch=1800010000
local private={}
local function boot(account,id,money,realm,afterOnly)
    local fresh={now=0,id=id,reads=0,world=true,value=money}
    local timers,events,run={},{},nil
    local env=setmetatable({iPeelBankDB=clone(account)},{__index=_G})
    env._G=env
    function env.GetTime() return fresh.now end
    function env.GetServerTime() return epoch+math.floor(fresh.now) end
    function env.GetRealmName() return realm end
    function env.UnitName() return "Pearl","Diver" end
    function env.UnitGUID(unit) assert(unit=="player") return fresh.id end
    function env.IsPlayerInWorld() return fresh.world end
    function env.issecretvalue(value) return value==private end
    function env.GetMoney()
        fresh.reads=fresh.reads+1
        if fresh.block then error("Money unavailable") end
        return fresh.value
    end
    function env.CreateFrame()
        return {
            RegisterEvent=function(_,event) events[event]=true end,
            SetScript=function(_,key,callback) assert(key=="OnEvent") run=callback end,
        }
    end
    local function later(delay,fn)
        local timer={at=fresh.now+delay,fn=fn}
        function timer:Cancel() self.cancelled=true end
        timers[#timers+1]=timer
        return timer
    end
    env.C_Timer={After=later}
    if not afterOnly then env.C_Timer.NewTimer=later end
    local P={}
    local load=assert(loadfile("iPeel/Apps/BankLedger.lua"))
    setfenv(load,env)
    load("iPeel",P)
    fresh.bank=P.Bank
    function fresh.fire(event,...)
        if events[event] then run(nil,event,...) end
    end
    function fresh.advance(n)
        for _=1,math.ceil(n*10) do
            fresh.now=fresh.now+.1
            for i=#timers,1,-1 do
                local t=timers[i]
                if t.at<=fresh.now then
                    table.remove(timers,i)
                    if not t.cancelled then t.fn() end
                end
            end
        end
    end
    function fresh.money(n)
        fresh.value=n
        fresh.fire("PLAYER_MONEY")
    end
    function fresh.save()
        return clone(env.iPeelBankDB)
    end
    function fresh.logout()
        local reads=fresh.reads
        fresh.value=0
        fresh.fire("PLAYER_LOGOUT")
        local result=fresh.save()
        fresh.fire("PLAYER_MONEY")
        fresh.fire("PLAYER_REGEN_ENABLED")
        fresh.bank.Retry()
        fresh.advance(5)
        assert(equal(result,fresh.save()),"A stale callback wrote after logout")
        assert(fresh.reads==reads,"Read a transient wallet on exit")
        epoch=epoch+math.ceil(fresh.now)+30
        return result
    end
    fresh.fire("PLAYER_LOGIN")
    fresh.money(0)
    fresh.value=money
    fresh.fire("PLAYER_ENTERING_WORLD",true,false)
    return fresh
end

-- The currently installed release reread a zero at logout and posted a
-- final Other debit equal to the full wallet, even after real earnings.
local a=boot(nil,A,12000,"Shoal")
a.fire("QUEST_TURNED_IN",9,1,375)
a.money(12375)
local saved=a.logout()
local original=clone(saved.wallets[A])
assert(original.money==12375 and #original.log==1 and original.log[1].kind=="Quest")
assert(original.days[1].money==12375 and original.days[1].plus==375 and original.days[1].minus==0)
local b=boot(saved,B,800,"Reef")
assert(select(2,b.bank.Wallets())==13175 and #b.bank.Wallets()==2)
b.money(755)
b.fire("PLAYER_LEAVING_WORLD")
b.money(0)
b.fire("PLAYER_REGEN_ENABLED")
b.advance(2)
assert(b.bank.current.money==755)
saved=b.logout()
assert(equal(saved.wallets[A],original),"Another GUID rewrote A's data")
local beforeB=clone(saved.wallets[B])
assert(beforeB.days[1].minus==45 and #beforeB.log==1)
-- Same display name, distinct realm and GUID. A zero during loading and
-- even repeated money notifications cannot fabricate an opening gain.
a=boot(saved,A,0,"Shoal")
assert(a.bank.waiting and a.bank.current.money==12375)
a.money(0)
a.bank.Retry()
a.money(12375)
a.advance(3)
assert(a.bank.Summary(a.bank.current,0).plus==0 and #a.bank.Entries(a.bank.current,0)==0)
assert(select(2,a.bank.Wallets())==13130)
a.id=B
a.money(777)
a.id=A
a.money(12375)
a.fire("PLAYER_LEAVING_WORLD")
a.money(0)
a.value=0
a.fire("PLAYER_ENTERING_WORLD",false,false)
a.money(12375)
a.advance(3)
assert(#a.bank.current.log==1 and a.bank.current.money==12375)
saved=a.logout()
assert(equal(beforeB,saved.wallets[B]))
-- Reload with unavailable, restricted and throwing APIs. A stored
-- balance stays readable and the first valid sample has no delta.
a=boot(saved,A,nil,"Shoal")
assert(a.bank.waiting and a.bank.current.money==12375)
a.money(private)
a.block=true
a.money(0)
a.block=false
a.world=false
a.money(0)
a.advance(2)
assert(equal(a.save(),saved))
a.world=true
a.money(12500)
assert(a.bank.current.money==12500 and #a.bank.current.log==1 and a.bank.Summary(a.bank.current,0).plus==0)
a.money(0)
a.fire("PLAYER_LEAVING_WORLD")
a.advance(3)
saved=a.logout()
assert(saved.wallets[A].money==12500)
-- A real empty wallet is confirmed in world. The same holds for a
-- genuine spend down to the last copper on the After-only timer path.
local c=boot(saved,C,0,"Shoal")
assert(not c.bank.current and #c.bank.Wallets()==2)
c.advance(2)
assert(c.bank.current.money==0 and #c.bank.current.log==0)
assert(select(2,c.bank.Wallets())==13255 and #c.bank.Wallets()==3)
saved=c.logout()
b=boot(saved,B,755,"Reef",true)
b.money(0)
b.money(0)
b.advance(4)
assert(b.bank.current.money==0 and b.bank.current.log[1].delta==-755)
assert(b.bank.Summary(b.bank.current,0).minus==755 and #b.bank.current.log==2)
saved=b.logout()
local again=boot(saved,A,12500,"Shoal")
local list,sum,known=again.bank.Wallets()
assert(sum==12500 and known==3 and #list==3)
assert(list[1].realm=="Shoal" and list[2].money==0 and list[3].money==0)
assert(#again.bank.Entries(again.bank.current,30)==1 and #again.bank.Entries(again.bank.current,0)==0)
-- A previous release cannot distinguish this last debit from a real
-- purchase. Preserve the raw record, keep it out of the confirmed total
-- and reobserve only when this exact character enters the world.
local old=saved.wallets[B]
old.days[1].zeroConfirmed=nil
old.days[1].at=old.log[1].at
old.seen=old.days[1].at
old.log[1].kind="Other"
old.days[1].sources={["-Other"]=-800}
local legacy=clone(old)
local restart=boot(saved,A,12500,"Shoal")
list,sum,known=restart.bank.Wallets()
assert(sum==12500 and known==2 and #list==3)
local uncertain
for _,w in ipairs(list) do if w.realm=="Reef" then uncertain=w end end
assert(uncertain and uncertain.money==nil and #uncertain.log==2)
assert(select(2,restart.bank.Summary(uncertain,7))[7].money==nil)
saved=restart.logout()
assert(equal(saved.wallets[B],legacy),"Legacy evidence must survive another login")
b=boot(saved,B,755,"Reef")
assert(#b.bank.current.log==2 and b.bank.Summary(b.bank.current,0).plus==0)
saved=b.logout()
assert(saved.wallets[B].money==755 and saved.wallets[B].log[1].uncertainDebit)
local recoveredLog=clone(saved.wallets[B].log)
recoveredLog[1].uncertainDebit=nil
assert(equal(recoveredLog,legacy.log))
assert(saved.wallets[B].days[1].minus==800)
assert(b.bank.Summary(b.bank.current,7).uncertainDebit and not b.bank.Summary(b.bank.current,0).uncertainDebit)
local reloaded=boot(saved,B,755,"Reef")
assert(equal(reloaded.bank.current.log,saved.wallets[B].log))
assert(reloaded.bank.current.days[1].minus==800 and reloaded.bank.current.days[1].uncertainDebit)
-- Source a missing field only from a dated observation. Missing wallets
-- do not become zero and an unrelated account never acquires these alts.
saved.wallets[A].money=nil
restart=boot(saved,C,0,"Shoal")
restart.advance(2)
assert(select(2,restart.bank.Wallets())==13255)
local partial=clone(saved)
local wallet=partial.wallets[A]
wallet.days[1].at=wallet.first
wallet.log[1].at=wallet.seen
assert(wallet.seen>wallet.days[1].at)
local damaged=boot(partial,A,12500,"Shoal")
assert(equal(damaged.bank.current.log,wallet.log))
wallet.seen,wallet.days=nil,nil
damaged=boot(partial,A,12500,"Shoal")
assert(equal(damaged.bank.current.log,wallet.log) and damaged.bank.current.first==wallet.first)
local alternate=boot(nil,A,370,"Shoal")
assert(#alternate.bank.Wallets()==1 and select(2,alternate.bank.Wallets())==370)
print("PASS ClamCents logout, reload, restart, zoning, zero, missing reads, legacy history, GUID and account isolation")
