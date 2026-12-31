-- Lifetime counts are independent from the short activity list. Never turn
-- a quoted price or a group message into a receipt.
local _, P = ...
local S=P.Mobility
local db, day, weekly, marker, inWorld
local counters={"rides","jobs","raids","reports","paid","tickets","flights","gold","saved"}
local driverTitles={{0,"Apprentice"},{10,"Gatekeeper"},{50,"Rift guide"},{250,"Pathfinder"},
    {1000,"Void marshal"},{2000,"Mist rider"},{3000,"Gate master"},{4000,"Line keeper"},
    {5000,"Sky warden"},{10000,"Nether pilot"},{20000,"Twilight caller"},{30000,"World walker"},
    {40000,"Portal monarch"},{50000,"Keeper of souls"}}
local riderTitles={{0,"Traveller"},{3,"Bronze ticket"},{10,"Silver ticket"},{25,"Golden ticket"}}
local function title(list,n)
    for i=#list,1,-1 do
        if n>=list[i][1] then
            local t=list[i+1]
            return list[i][2],t and (t[1]-n).." until "..t[2] or "Top tier"
        end
    end
end
local function num(v) return math.max(0,math.floor(S.Num(v) or 0)) end
local function fresh(t)
    if type(t)~="table" then t={} end
    for _,k in ipairs(counters) do t[k]=num(t[k]) end
    return t
end
-- Local Mondays. Rebuild midnight from a noon date to avoid a 23-hour
-- daylight-saving day being mistaken for the start of a new week.
local function boundary(offset)
    local now=S.Time()
    local d=S.Read(date,"*t",now)
    if type(d)=="table" and d.wday then
        d.day=d.day-(d.wday+5)%7+offset*7
        d.hour,d.min,d.sec,d.isdst=0,0,0,nil
        return S.Num(S.Read(time,d))
    end
    return now-((now-345600)%604800)+offset*604800
end
local function calendar()
    local today=math.floor(S.Time()/86400)
    if day~=today then day=today db.seen={} db.day=today end
    local b=boundary(0)
    if db.week~=b then
        db.previous=db.week==boundary(-1) and db.current or fresh()
        db.week=b
        db.current=fresh()
    end
end
local function count(key,n)
    db.total[key]=db.total[key]+(n or 1)
    db.current[key]=db.current[key]+(n or 1)
end
local function collect(row)
    calendar()
    local k=row.kind
    if k=="Ride" then
        count("rides")
        if row.copper then count("tickets",num(row.copper)) end
    elseif k=="Paid" then count("paid",num(row.copper))
    elseif k=="Drive" or k=="Raid" then
        if row.completed then count(k=="Drive" and "jobs" or "raids") end
        count("gold",num(row.copper))
    elseif k=="Flight" then count("flights") end
end
S.On("RECORDED",collect)
S.On("ENDORSED",function(key)
    calendar()
    if db.seen[key] then return end
    db.seen[key]=true
    local before=title(driverTitles,db.total.reports)
    count("reports")
    local after=title(driverTitles,db.total.reports)
    if after~=before then S.Note("New driver title   /   "..after) end
end)
local timing
S.On("RIDE",function(r)
    if not r then return end
    if r.state=="requesting" and (not timing or timing.r~=r) then
        local _,seconds=S.AirQuote(r.dest)
        timing={r=r,at=S.Now(),seconds=seconds}
    elseif timing and timing.r==r then
        if r.state=="arrived" and not timing.landed then timing.landed=S.Now() end
        if r.state=="done" and timing.seconds and timing.landed then
            calendar()
            count("saved",num(timing.seconds-(timing.landed-timing.at)))
            timing=nil
        elseif r~=S.Net.ride then timing=nil end
    end
end)
local function recap(t)
    return "Taxi   /   "..t.rides.." rides, "..t.jobs.." summons, "..t.raids.." raid arrivals and "..t.flights.." flights."
end
local function share(t)
    if not S.Read(IsInGroup) then S.Note("Join a party or raid first.") return end
    local lane=S.Read(IsInRaid) and "RAID" or "PARTY"
    local text=recap(t)
    S.Confirm("Share with your "..lane:lower().."?   "..text,function()
        if not S.Read(IsInGroup) or lane~=(S.Read(IsInRaid) and "RAID" or "PARTY") or not S.SendChat(text,lane) then
            S.Note("Could not share. Check your current group.")
        end
    end)
end
local index=1
local function openWeek()
    index=3
    S.Go("passport")
end
function S.UnreadWeek()
    calendar()
    local p=db.previous
    return db.opened~=db.week and p.rides+p.jobs+p.raids+p.flights>0
end
function S.WeekLink(ui)
    if S.UnreadWeek() then ui:Row("Last week is ready",recap(db.previous),openWeek,"Recap","star") end
end
S.Page("passport",function(ui)
    calendar()
    local t=({db.total,db.current,db.previous})[index]
    local label=({"Lifetime","This week","Last week"})[index]
    if index==3 then db.opened=db.week end
    ui:Hero(label,t.rides.." rides   /   "..t.jobs.." summons   /   "..t.raids.." raid arrivals")
    ui:Pair("Change period",function() index=index%3+1 S.Go("passport") end,"Share with group",function() share(t) end)
    local name,nextTier=title(riderTitles,db.total.rides)
    ui:Row(name,nextTier,nil,db.total.rides,"ticket")
    name,nextTier=title(driverTitles,db.total.reports)
    ui:Row(name,nextTier,nil,db.total.reports,"shield")
    ui:Title(label.."   /   travel")
    ui:Row("Summon fares","Paid in matched trades",nil,S.Gold(t.paid),"coin")
    ui:Row("Flights",math.floor(t.saved/60).." min saved vs. estimated flight time",nil,t.flights,"flight")
    ui:Row("Shift receipts","Includes amounts recorded by hand",nil,S.Gold(t.gold),"coin")
    ui:Text("Titles are local. Driver credit requires a matching rider report after a cast, once per rider each UTC day. Weeks begin Monday in local time.")
    ui:Text("Time saved counts positive differences only when a flight estimate and an arrival were both observed.")
    ui:Toggle("Notify me about weekly recaps",S.prefs.weekly~=false,function(v) S.prefs.weekly=v end)
    ui:Action("Clear passport",function()
        S.Confirm("Erase this character's passport totals, titles and weekly counts? The ledger and activity list remain.",function()
            db.current,db.previous,db.total=fresh(),fresh(),fresh()
            db.opened=db.week
        end)
    end,"danger")
end)
local function stream()
    if not inWorld or not S.prefs.marker then
        if marker then marker:Hide() end
        return
    end
    local p=WorldFrame or UIParent
    if not marker then
        marker=CreateFrame("Frame",nil,p)
        marker:SetFrameStrata("TOOLTIP")
        marker:SetPoint("TOPLEFT",p,"TOPLEFT")
        marker:EnableMouse(false)
        for i=1,2 do
            local t=marker:CreateTexture(nil,"OVERLAY")
            t:SetColorTexture(2-i,i-1,2-i,1)
            marker[i]=t
        end
    end
    local _,h=S.Read(GetPhysicalScreenSize)
    local size=(h and h>0) and p:GetHeight()*16/h or 16
    marker:SetSize(2*size,size)
    for i=1,2 do
        local t=marker[i]
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT",marker,"TOPLEFT",(i-1)*size,0)
        t:SetSize(size,size)
    end
    marker:Show()
end
S.On("PLAYER_ENTERING_WORLD",function() inWorld=true stream() end)
S.On("PLAYER_LEAVING_WORLD",function() inWorld=false stream() end)
S.On("UI_SCALE_CHANGED",stream)
S.On("DISPLAY_SIZE_CHANGED",stream)
S.On("READY",function()
    db=type(S.db.passport)=="table" and S.db.passport or {}
    S.db.passport=db
    db.total,db.previous,db.current=fresh(db.total),fresh(db.previous),fresh(db.current)
    day=num(db.day)
    db.seen=type(db.seen)=="table" and db.seen or {}
    calendar()
    weekly=S.Now()+12
end)
S.On("SECOND",function(now)
    if not weekly or now<weekly or not inWorld or S.Busy() or S.Visible() or S.Net.ride or S.OldTrip()
       or S.Driver.Active() or S.Read(IsInInstance) or S.Read(UnitOnTaxi,"player") then return end
    weekly=nil
    if S.prefs.weekly~=false and S.UnreadWeek() and db.notified~=db.week then
        db.notified=db.week
        S.Note("Your weekly recap is ready. Open More > Trip log or use /ipeel taxi week.")
    end
end)
function S.OpenWeek() index=3 S.Open("passport") end
S.Page("guide",function(ui)
    ui:Hero("Quick setup","Taxi   /   "..S.version)
    S.Palette(ui)
    ui:Toggle("Reduce iPeel motion",P.db.reduce==true,function(v) P.db.reduce=v end)
    ui:Toggle("Sound for trip updates",S.prefs.sound==true,function(v) S.prefs.sound=v end)
    ui:Toggle("Hide names in ride listings",S.prefs.private==true,function(v) S.prefs.private=v end)
    ui:Title("Get there")
    ui:Text("Choose Need a ride? and tap a destination to check the fare and queue. Request the summon, then confirm. A group invite is separate from the ritual.")
    ui:Pair("Find a ride",function() S.Go("stops") end,"Watch a place",function() S.Go("places") end)
    ui:Title("Start a service")
    ui:Text("Check your Soul Shards and recruit two helpers under Crew. Set the fare, tap Go live and confirm the location. Check payments in the game trade window.")
    ui:Pair("Crew",function() S.Go("crew") end,"Offer a ride",function() S.Go("drive") end)
    ui:Title("Streaming")
    ui:Toggle("Show stream capture marker",S.prefs.marker==true,function(v) S.prefs.marker=v stream() end)
    ui:Text("Displays two colour blocks in the upper left during play. External capture software is separate. Check the broadcast preview before relying on a scene switch.")
    ui:Title("Support")
    ui:Text("Network status and local error counts appear under More. Share only details you choose. Taxi never uploads a diagnostic report.")
end)
