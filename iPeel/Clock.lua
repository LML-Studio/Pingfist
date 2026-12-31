-- Elapsed clocks use GetTime. Only the timer crosses a reload. Daily alarms
-- use local calendar minutes so a repeated hour cannot ring twice.
local _, P = ...
local F = P.Phone
local floor, min, max, ceil = math.floor, math.min, math.max, math.ceil
local fmt = string.format
local cfg, deadline, lastMinute, lastTime, nextCheck
local tab, alarmPage, lapPage = "Timer", 1, 1
local started, elapsed, laps = nil, 0, {}
local display, progress, hint, previous
local marks={}
local alert, pulses, pulseAt, silenceAt, alerts, sound
local INK, LIMIT = "172033", 24

local function valid(value, low, high)
    return type(value) == "number" and value >= low and value <= high
end
local function wall()
    local now = GetServerTime and GetServerTime()
    if valid(now,1,1e11) then return now end
    return time and time()
end
local function digits(s)
    if type(s) ~= "string" then return end
    local m, s = s:match("^(%d%d?):(%d%d)$")
    if m and tonumber(s) < 60 then return tonumber(m)*60 + tonumber(s) end
end
local function duration(seconds)
    seconds = max(0,ceil(seconds))
    return fmt("%02d:%02d",floor(seconds/60),seconds%60)
end
local function watch(seconds)
    local ticks = floor(seconds*100)
    local hours = floor(ticks/360000)
    return (hours>0 and hours..":" or "")..fmt("%02d:%02d.%02d",floor(ticks/6000)%60,floor(ticks/100)%60,ticks%100)
end
local function sortByTime(a,b) return a.at < b.at end
local function minuteStamp(now)
    if date and now then return tonumber(date("%Y%m%d%H%M",now)) end
end
local function stampFor(day, at)
    return day*10000 + floor(at/60)*100 + at%60
end

F:Init(function(self)
    local old = type(self.db.clock) == "table" and self.db.clock or {}
    cfg = {period=valid(old.period,1,5999) and floor(old.period) or 300,alarms={}}
    self.db.clock = cfg
    local used = {}
    if type(old.alarms)=="table" then
        for i=1,LIMIT do
            local a = old.alarms[i]
            if type(a)=="table" and valid(a.at,0,1439) and floor(a.at)==a.at and not used[a.at] then
                used[a.at]=true
                table.insert(cfg.alarms,{at=a.at,enabled=a.enabled==true,
                    last=valid(a.last,10000101,99991231) and floor(a.last) or nil})
            end
        end
        table.sort(cfg.alarms,sortByTime)
    end
    local now = wall()
    if valid(old.left,0.000001,cfg.period) then
        if old.due==nil then
            cfg.left = old.left
        elseif now and valid(old.due,1,1e11) then
            cfg.due, cfg.left = old.due, old.left
            deadline = GetTime()+max(0,min(cfg.left,cfg.due-now))
        end
    end
    lastTime=time and time()
    lastMinute=minuteStamp(lastTime)
end)

-- Keep dismissal independent of both the phone and compact board, including
-- when sound is disabled or the phone has been powered down.
local function dismiss()
    if sound and StopSound then pcall(StopSound,sound,25) end
    sound=nil
    pulses, alerts = nil, nil
    alert:Hide()
end
local function ring(line, now)
    if not alert then
        alert=CreateFrame("Button",nil,UIParent)
        alert:SetSize(304,62)
        alert:SetPoint("BOTTOM",UIParent,"BOTTOM",0,134)
        alert:SetFrameStrata("HIGH")
        alert:SetClampedToScreen(true)
        local bg=alert:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints(alert)
        bg:SetColorTexture(.045,.075,.13,.98)
        local mark=P.at(alert:CreateTexture(nil,"ARTWORK"),0,0,5,62)
        mark:SetColorTexture(1,.77,.2,1)
        P.label(alert,"iPeel   /   Clock",18,5,186,21,15,"FFCE55","LEFT")
        alert.line=P.label(alert,"",18,24,193,30,20,"FFFFFF","LEFT")
        P.label(alert,"Dismiss",210,8,89,46,19,"FFCE55")
        alert:RegisterForClicks("LeftButtonUp")
        alert:SetScript("OnClick",dismiss)
    end
    alerts=(alerts or 0)+1
    P.Fit(alert.line,alerts==1 and line or fmt("%d alerts   /   %s",alerts,line),true)
    alert:Show()
    if not pulses or now>=silenceAt then pulses,pulseAt,silenceAt=6,now,now+6 end
end

local function current()
    return F.active and F.mode=="awake" and F.app=="clock"
end
local function remaining(now)
    return deadline and max(0,deadline-now) or cfg.left or cfg.period
end
local function reading(now)
    return elapsed+(started and max(0,now-started) or 0)
end
local function checkAlarms(now)
    if not time or not date then return end
    local t=time()
    if not t or (lastTime and floor(t/60)==floor(lastTime/60)) then return end
    local stamp=minuteStamp(t)
    if stamp and lastMinute and stamp>lastMinute then
        local today, before=floor(stamp/10000),floor(lastMinute/10000)
        for _,a in ipairs(cfg.alarms) do
            local day=today
            -- A short sleep can cross midnight. Don't replay days of missed alarms.
            if stampFor(today,a.at)>stamp and before~=today and t-lastTime<86400 then day=before end
            local at=stampFor(day,a.at)
            if a.enabled and at>lastMinute and at<=stamp and a.last~=day then
                a.last=day
                ring(P.L("%s alarm"):format(duration(a.at)),now)
            end
        end
    end
    lastMinute,lastTime=stamp,t
end
local function update(now)
    if not display or not current() then return end
    if tab=="Stopwatch" then
        if started then display:SetText(watch(reading(now))) end
    elseif tab=="Timer" then
        local left=ceil(remaining(now))
        if left~=previous then
            display:SetText(duration(left))
            local visible=ceil(60*left/cfg.period)
            if visible~=progress then
                for i=1,60 do marks[i]:SetAlpha(i<=visible and 1 or .18) end
                progress=visible
            end
            previous=left
        end
    elseif date and time then
        local t=time()
        if t and previous~=t then
            previous=t
            display:SetText(date("%H:%M:%S",t))
            local nextTime, first
            local minute=minuteStamp(t)
            if not minute then return end
            local day=floor(minute/10000)
            for _,a in ipairs(cfg.alarms) do
                if a.enabled then
                    first=first or a.at
                    if a.last~=day and stampFor(day,a.at)>minute then nextTime=a.at break end
                end
            end
            local message=nextTime and P.L("Next today at %s"):format(duration(nextTime)) or
                first and P.L("Next tomorrow at %s"):format(duration(first)) or P.L("No upcoming alarm")
            if hint:GetText()~=message then P.FitPhone(hint,message,16,true) end
        end
    end
end
local function check(now)
    if deadline and deadline<=now then
        deadline,cfg.left,cfg.due=nil,nil,nil
        ring(P.L("%s timer finished"):format(duration(cfg.period)),now)
        if current() and tab=="Timer" then F:Refresh() end
    end
    if #cfg.alarms>0 and (not nextCheck or now>=nextCheck) then
        nextCheck=now+.8
        checkAlarms(now)
    end
    if pulses then
        if now>=silenceAt then pulses,sound=nil,nil
        elseif pulses>0 and now>=pulseAt then
            pulses,pulseAt=pulses-1,now+.95
            local handle=F:Sound("alarm")
            if not (issecretvalue and issecretvalue(handle)) and (not canaccessvalue or canaccessvalue(handle))
                and type(handle)=="number" and handle>0 then sound=handle end
        end
    end
end
F:Tick(function(_,now)
    if not cfg then return end
    check(now)
    update(now)
end)

local function primary(x,y,w,label,fn)
    return F:Button(x,y,w,48,label,fn,F.accent,INK,19)
end
local function pager(page,total,y,go)
    if total<=1 then return end
    if page>1 then F:Button(20,y,88,34,"Previous",function() go(page-1) end) end
    F:Text(110,y,156,34,P.L("%s of %s"):format(page,total),15,F.dim,"CENTER",true)
    if page<total then F:Button(268,y,88,34,"Next",function() go(page+1) end) end
end
local function timer()
    local now=GetTime()
    local dot=F.path.."Dot.tga"
    local amber=F.db.theme=="Light" and "BF6400" or "FFB547"
    F:Box(55,13,266,266,F.card):SetTexture(F.path.."DialFace.tga")
    -- Reuse the shell's rounded masks. Only the alpha of the minute marks
    -- changes during a countdown, including after a long frame or a pause.
    for i=1,60 do
        local angle=(i-1)*math.pi/30
        local d=i%5==1 and 9 or 4
        local x=188+121*math.sin(angle)-d/2
        local y=146-121*math.cos(angle)-d/2
        marks[i]=F:Box(x,y,d,d,amber)
        marks[i]:SetTexture(dot)
    end
    F:Text(89,73,198,28,deadline and "REMAINING" or cfg.left and "PAUSED" or "DURATION",16,F.dim,"CENTER")
    display=F:Text(84,104,208,80,duration(remaining(now)),56,F.fg,"CENTER",true)
    local note
    if deadline and date and time then note=P.L("Ends at %s"):format(date("%H:%M:%S",time()+ceil(remaining(now))))
    elseif not deadline and cfg.left then note=P.L("Even time needs mana.")
    else note=P.L("Minutes and seconds") end
    F:Text(91,190,194,26,note,15,F.dim,"CENTER",true)
    local function begin()
        if deadline then return end
        cfg.left=cfg.left or cfg.period
        deadline=GetTime()+cfg.left
        local stamp=wall()
        cfg.due=stamp and stamp+cfg.left or nil
        F:Refresh()
    end
    if cfg.left then
        F:Text(20,312,336,34,P.L("%s timer"):format(duration(cfg.period)),22,F.fg,"CENTER",true)
        F:Button(18,384,164,48,"Cancel",function()
            deadline,cfg.left,cfg.due=nil,nil,nil
            F:Refresh()
        end)
        if deadline then
            primary(194,384,164,"Pause",function()
                if not deadline then return end
                local now=GetTime()
                if now>=deadline then check(now) return end
                cfg.left,deadline,cfg.due=remaining(now),nil,nil
                F:Refresh()
            end)
        else primary(194,384,164,"Resume",begin) end
    else
        for i=1,4 do
            local period=i*300
            local selected=cfg.period==period
            F:Button(18+(i-1)*87,297,79,42,(i*5).." min",function()
                cfg.period=period
                F:Refresh()
            end,selected and F.accent or F.card,selected and INK or F.fg,17)
        end
        local function custom(text)
            local value=digits(text)
            if not value or value<1 then F:Toast("Enter 00:01 to 99:59") return end
            cfg.period=value
            begin()
        end
        F:Text(20,354,178,41,"Custom time",18,F.dim)
        local entry=F:Input(203,355,153,40,duration(cfg.period),5,custom,"MM:SS")
        primary(18,416,340,"Start",function() custom(entry:GetText()) end)
    end
    F:Text(14,493,348,24,"Running timers keep going with iPeel off.",15,F.dim,"CENTER")
    F:Text(14,518,348,24,"Alerts only while logged in on this character.",15,F.dim,"CENTER")
end
local function stopwatch()
    local has=elapsed>0 or #laps>0
    F:Box(18,69,340,105,F.card)
    F:Text(22,78,332,22,started and "RUNNING" or has and "PAUSED" or "SESSION",15,F.dim,"CENTER")
    display=F:Text(22,97,332,64,watch(reading(GetTime())),44,F.fg,"CENTER",true)
    if started then
        F:Button(18,187,164,48,"Lap",function()
            if #laps>=100 then F:Toast("100 laps saved. Pause and reset to clear.") return end
            laps[#laps+1]=reading(GetTime())
            lapPage=1
            F:Refresh()
        end)
        primary(194,187,164,"Pause",function()
            elapsed,started=reading(GetTime()),nil
            F:Refresh()
        end)
    else
        if has then F:Button(18,187,164,48,"Reset",function()
            elapsed,laps,lapPage=0,{},1
            F:Refresh()
        end) end
        primary(has and 194 or 18,187,has and 164 or 340,has and "Resume" or "Start",function()
            started=GetTime()
            F:Refresh()
        end)
    end
    F:Text(26,248,70,24,"Lap",16,F.dim)
    F:Text(82,248,117,24,"Split",16,F.dim,"RIGHT")
    F:Text(220,248,126,24,"Total",16,F.dim,"RIGHT")
    if #laps==0 then
        local prompt=started and "Tap Lap to record a split." or has and "Resume to record a lap."
            or "Tap Start to time a corpse run."
        F:Text(20,341,336,32,prompt,19,F.dim,"CENTER")
    end
    for row=1,6 do
        local i=#laps-(lapPage-1)*6-row+1
        if i<1 then break end
        local y=276+(row-1)*34
        if row%2==1 then F:Box(18,y,340,32,F.card) end
        F:Text(26,y,55,32,tostring(i),17,F.accent,nil,true)
        F:Text(82,y,117,32,watch(laps[i]-(laps[i-1] or 0)),17,F.fg,"RIGHT",true)
        F:Text(220,y,126,32,watch(laps[i]),17,F.fg,"RIGHT",true)
    end
    pager(lapPage,ceil(#laps/6),482,function(n) lapPage=n F:Refresh() end)
    F:Text(15,521,346,22,"Stopwatch and laps reset on reload.",15,F.dim,"CENTER")
end
local function alarms()
    F:Text(18,59,340,20,"LOCAL TIME",15,F.dim,"CENTER")
    display=F:Text(18,81,340,54,"--:--:--",42,F.fg,"CENTER")
    hint=F:Text(18,132,340,25,"Local time unavailable",16,F.dim,"CENTER")
    if not (time and date and minuteStamp(time())) then return end
    local function add(text)
        local at=digits(text)
        if not at or at>1439 then F:Toast("Use local time, 00:00 to 23:59") return end
        checkAlarms(GetTime())
        local found
        for _,a in ipairs(cfg.alarms) do if a.at==at then found=a end end
        if not found then
            if #cfg.alarms>=LIMIT then F:Toast("Remove an alarm to add another.") return end
            found={at=at}
            table.insert(cfg.alarms,found)
            table.sort(cfg.alarms,sortByTime)
        end
        found.enabled=true
        for i,a in ipairs(cfg.alarms) do if a==found then alarmPage=ceil(i/5) break end end
        F:Refresh()
    end
    local entry=F:Input(18,169,156,44,"",5,add,"HH:MM")
    F:Button(184,169,174,44,"Add alarm",function() add(entry:GetText()) end,F.accent,INK,18)
    F:Text(21,223,335,27,"Daily alarms",17,F.dim)
    if #cfg.alarms==0 then F:Text(24,333,328,30,"No alarms. Let the peons sleep.",19,F.dim,"CENTER") end
    local pages=max(1,ceil(#cfg.alarms/5))
    alarmPage=min(alarmPage,pages)
    for row=1,5 do
        local i=(alarmPage-1)*5+row
        local a=cfg.alarms[i]
        if not a then break end
        local y=251+(row-1)*46
        F:Box(18,y,340,42,F.card)
        F:Text(30,y,106,42,duration(a.at),24,nil,nil,true)
        F:Button(153,y+4,91,34,a.enabled and "On" or "Off",function()
            checkAlarms(GetTime())
            a.enabled=not a.enabled
            F:Refresh()
        end,a.enabled and F.accent or F.dim,INK,16)
        F:Button(251,y+4,100,34,"Remove",function()
            table.remove(cfg.alarms,i)
            F:Refresh()
        end,F.card,F.db.theme=="Light" and "942811" or "FF967F",16)
    end
    pager(alarmPage,pages,483,function(n) alarmPage=n F:Refresh() end)
    F:Text(14,521,348,24,"Only while logged in on this character.",15,F.dim,"CENTER")
end

F:Register("clock",function(self)
    self:Title("Clock")
    INK=self.db.theme=="Light" and "FFFFFF" or "172033"
    display,hint,progress,previous=nil,nil,nil,nil
    if tab=="Timer" then timer()
    elseif tab=="Stopwatch" then stopwatch()
    else alarms() end
    for i,label in ipairs({"Timer","Stopwatch","Alarms"}) do
        local on=tab==label
        self:Button(11+(i-1)*120,564,114,47,label,function()
            tab=label
            self:Refresh()
        end,on and self.accent or self.card,on and INK or self.fg,17)
    end
    update(GetTime())
end)
