-- A group invite, a summon prompt, taking the summon and arriving are
-- different observations. No game prompt is clicked by an event handler.
local _, P = ...
local S=P.Mobility
local N=S.Net
local prompt,invite,taken,tradeTip,prior,noted
local function who()
    local name=S.Read(C_SummonInfo and C_SummonInfo.GetSummonConfirmSummoner or GetSummonConfirmSummoner)
    if not name or name==UNKNOWN or name==UNKNOWNOBJECT then return "" end
    return S.Clean(name,100)
end
local function expected(r,name)
    return S.RideMember(r,name)
end
local function same(proof,r)
    return proof and proof.trip==r and r==N.ride and S.Now()-proof.at<100
end
local function acceptNotice()
    local r=N.ride
    if not r or not same(prompt,r) or not expected(r,prompt.source) or r.state=="requesting" or r.state=="arrived" then return end
    taken={trip=r,at=S.Now(),map=prompt.map,zone=prompt.zone}
    prompt=nil
    if not r.confirmed then N.SummonAccepted() end
    S.Refresh()
end
local function confirm()
    local r=N.ride
    if not r or not same(prompt,r) or S.Busy() or not expected(r,who()) or S.Key(who())~=S.Key(prompt.source) then
        S.Note("The summoner changed. Review the game's prompt.")
        return
    end
    local fn=C_SummonInfo and C_SummonInfo.ConfirmSummon or ConfirmSummon
    if not fn or not pcall(fn) then S.Note("Use the game's own summon prompt.") end
end
local function arrival()
    local r=N.ride
    if not r or not same(taken,r) or r.marked or r.state=="requesting" then return end
    local zone,map,x,y=S.Location()
    local sub=S.Clean(S.Read(GetSubZoneText))
    if not map or not taken.map or taken.map==map or zone=="" then return end
    local a=S.Atlas[r.dest]
    local geographic=a and a.map==map and x and y and math.abs(x-a.x)+math.abs(y-a.y)<.033
    if r.dest~=zone and r.dest~=sub and not geographic then return end
    taken=nil
    if N.MarkArrived() then S.Note("Arrival reported. Review the fare in your trip.") end
end
local function delayedArrival()
    local r=N.ride
    if not r or not taken then return end
    C_Timer.After(.6,function() if r==N.ride then S.Guard(arrival) end end)
end
S.On("READY",function()
    if not hooksecurefunc then return end
    if C_SummonInfo and type(C_SummonInfo.ConfirmSummon)=="function" then
        pcall(hooksecurefunc,C_SummonInfo,"ConfirmSummon",acceptNotice)
    elseif type(ConfirmSummon)=="function" then pcall(hooksecurefunc,"ConfirmSummon",acceptNotice) end
end)
S.On("PARTY_INVITE_REQUEST",function(name)
    local r=N.ride
    if r and expected(r,name) then
        invite={trip=r,at=S.Now(),source=S.Clean(name)}
        S.Note("The invite matches your booking. Review the game's group prompt.")
    else invite=nil end
end)
S.On("PARTY_INVITE_CANCEL",function() invite=nil end)
S.On("GROUP_ROSTER_UPDATE",function() invite=nil end)
S.On("CONFIRM_SUMMON",function()
    local r=N.ride
    if not r or r.state=="requesting" or r.state=="arrived" then return end
    local zone,map=S.Location()
    local candidate={source=who(),trip=r,at=S.Now(),zone=zone,map=map}
    prompt=candidate
    local function inspect()
        if prompt~=candidate or N.ride~=r then return end
        candidate.source=who()
        if candidate.source=="" and S.Now()-candidate.at<5 then C_Timer.After(1,inspect) return end
        if expected(r,candidate.source) then S.Note("Summon from your crew. Check the destination.")
        else S.Note("Summoner not verified. Check the name before accepting.") end
        S.Refresh()
    end
    inspect()
end)
S.On("CANCEL_SUMMON",function() prompt=nil S.Refresh() end)
for _,e in ipairs({"PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA","ZONE_CHANGED_INDOORS","ZONE_CHANGED"}) do S.On(e,delayedArrival) end
S.On("SECOND",function()
    local r=N.ride
    if prompt and not same(prompt,r) then prompt=nil end
    if invite and not same(invite,r) then invite=nil end
    if taken and not same(taken,r) then taken=nil end
end)
S.On("RIDE",function(r)
    if r~=prior then
        tradeTip=0
        noted=nil
        prior=r
    end
end)
function S.TripStatus(ui,r)
    local title={requesting="Finding a crew",accepted="Booking accepted",queued="In the queue",summoning="Ritual in progress",
        arrived="At destination",paying="Review payment",invited="Group invite",ingroup="Joined the group",portal="Portal ready"}
    local subtitle={requesting="Waiting for the driver",accepted="Watch for the group invite",invited="Check the group prompt",
        queued="Waiting for your turn",ingroup="Waiting for the ritual",paying="Verify the fare",
        summoning="Waiting for helpers",portal="Watch for the summon prompt",arrived="Verify the fare"}
    local phase=r.state
    if r.state=="summoning" and r.stage=="portal" then phase="portal"
    elseif r.state=="accepted" and r.stage=="invited" then phase="invited" end
    local label=title[phase] or S.Clean(phase)
    local sub=subtitle[phase] or "Waiting for an update"
    if r.confirmed and r.state~="arrived" then
        label,sub="Summon accepted","Confirm when you reach the destination"
    end
    if r.etaAt and r.etaAt>S.Now() and (r.state=="queued" or r.state=="accepted") then
        sub=sub.."   /   ~"..math.ceil(r.etaAt-S.Now()).."s"
    end
    local wait=r.state=="requesting" and r.expires and math.max(0,math.ceil(r.expires-S.Now()))
    ui:Row(label,sub,nil,r.position and "#"..r.position or wait and wait.."s" or nil,"clock")
    if r.state=="arrived" then return end
    if same(prompt,r) then
        if expected(r,prompt.source) then
            ui:Action("Take summon from "..S.Nick(prompt.source),confirm,"primary")
        else ui:Text("Check the summoner. The name does not match this trip.") end
    elseif same(invite,r) then ui:Text("Matching invite from "..S.Nick(invite.source)..".") end
end
function S.TravelPaid(id)
    return S.PaidForRide and S.PaidForRide(id) or 0
end
function S.Outstanding(r)
    local paid=S.TravelPaid(r.id)
    local tip=math.floor(r.price*(tradeTip or 0)/100+.5)
    if r.gift or r.price<=0 then return 0,0,paid end
    return math.max(0,r.price+tip-paid),tip,paid
end
S.Page("payment",function(ui)
    local r=N.ride
    if not r or r.state=="requesting" then
        ui:Text("No ride awaiting payment.")
        ui:Action("View ticket",function() S.Go("track") end)
        return
    end
    local due,tip,paid=S.Outstanding(r)
    S.TripTicket(ui,r)
    ui:Row("Recorded trades","Matched to this ticket",nil,S.Gold(paid),"receipt")
    ui:Row("Still to trade",r.gift and "Gift ride" or "Includes "..S.Gold(tip).." in tips",nil,S.Gold(due),"coin")
    local partner=r.payee or r.name
    local targeted=S.Key(S.Unit("target"))==S.Key(partner) and S.RideMember(r,partner)
    ui:Row("Payment contact",S.Nick(partner),nil,targeted and "Targeted" or nil,"crew")
    if r.driverClosed then
        ui:Text("The driver closed the ride. Check your trades before finishing.")
    elseif not r.gift and r.price>0 then
        if due>0 then
            ui:Text("Verify the recipient and prior payments. Enter the amount yourself.")
            if targeted then
                ui:Action("Open trade",function() S.OpenFareTrade(r,partner,due) end,"primary")
            else ui:Text("Target the contact to open a trade.") end
        end
        ui:Pair("No tip",function() if N.ride==r then tradeTip=0 end end,
            "Tip 10%",function() if N.ride==r then tradeTip=10 end end)
        ui:Input("Custom tip (%)",tradeTip or 0,function(s)
            if N.ride~=r then return end
            local n=S.Num(s)
            if n and n>=0 and n<=100 then tradeTip=math.floor(n) else S.Note("Enter a percentage from 0 to 100.") end
        end,3)
    end
end)
function S.Aftercare(ui,last)
    if not last or last.source~="Wuber" and last.source~="Soulber" then return end
    if S.TravelPaid(last.id)>=last.price and last.price>0 and last.state~="done" and S.Now()-last.changed<1800 and not noted then
        ui:Action("Request a raincheck",function()
            if N.lastRide~=last or noted or S.Now()-last.changed>=1800 then return end
            if N.Post(last.source=="Wuber" and "V" or "DRV",last.name,"ask",last.id) then
                noted=true
                S.Note("Request submitted. Check Travel credits for a reply.")
            end
        end)
    end
    ui:Action("Travel credits",function() S.Go("credits") end)
end
