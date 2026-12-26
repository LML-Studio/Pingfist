-- Real board gestures, in-memory sound and chat only. Times are measured
-- from playback start, never from the end of a file or the last muted call.
local ui=...
local press,audio,sends=ui.press,ui.audio,ui.sends
local stopped={}
function StopSound(handle) stopped[handle]=true end
local phase=3
C_PvP={GetActiveMatchState=function() return phase end}
fire("PLAYER_LOGIN")
local h,q,b=P.board,P.picker,P.balloon
local function expect(id,fn,...)
    local before=#audio
    fn(...)
    if id then
        assert(#audio==before+1 and audio[#audio]==P.media..id..".ogg",
            "Expected one "..id..", heard "..(#audio-before).." / "..tostring(audio[#audio]))
    else
        assert(#audio==before,"Unexpected sound "..tostring(audio[#audio]))
    end
end
local function at(t)
    assert(GetTime()<=t)
    expect(nil,advance,t-GetTime())
end
local function noRallySince(n)
    for i=n+1,#audio do
        assert(not audio[i]:find("Warhorn",1,true) and not audio[i]:find("Charge",1,true),audio[i])
    end
end

-- Selecting a count and changing support are not themselves tactical cues.
P:Preview("AB")
press(h.row[1])
q.input:SetText("12")
press(q.allies[2])
noRallySince(0)
local t=GetTime()
expect("Warhorn",press,q.exact)
assert(b.line:GetText()==P:Describe("inc",5,12,2))
local horn=#audio
expect(nil,press,h.row[2])
assert(b.line:GetText()==P:Describe("help",5) and P:Budget()==0)
expect(nil,press,h.row[2])
assert(h.message:GetText():find("Ready in",1,true) and not stopped[horn])
expect(nil,function() P:TestKO() end)
assert(P.ko:IsVisible() and P.chain==1 and b.kind=="call" and not stopped[horn])
at(t+5)
assert(P:Budget()==2 and #sends==0)

-- Both directions of the shared gate. The second valid call still commits
-- its text. A suppressed cue cannot move the deadline or play at expiry.
P:Preview("DS")
local hold,take,cap=h.row[1],h.row[2],h.row[3]
assert(hold.action=="hold" and take.action=="mid" and cap.action=="cap")
expect("Warhorn",press,hold)
at(t+9.999)
expect(nil,press,take)
assert(P:Budget()==0 and b.line:GetText()==P:Describe("mid",5))
at(t+10)
expect("Charge",press,cap)
at(t+14.999)
expect(nil,press,hold)
assert(b.line:GetText()==P:Describe("hold",5))
at(t+15)
expect("Warhorn",press,hold)
at(t+21)
assert(#sends==0)

-- Eligibility is keyed by the action, including customized messages.
P:Preview("AV")
assert(P:SetMessage("attack","Take {site} together!"))
for _,pair in ipairs({
    {"attack","Charge"},{"defend","Warhorn"},{"inc","Warhorn"},{"help","Warhorn"},
    {"clear","Call"},{"opening","Call"},{"heal","Mend"},{"dispel","Cleanse"},
}) do
    local action=pair[1]
    expect(pair[2],function() assert(P:SendBoardCall(action,1,3)) end)
    assert(b.line:GetText()==P:Describe(action,1,3))
    expect(nil,advance,6)
end
assert(#sends==0)

-- Stopping an active cue cannot shorten the gate. A muted action still
-- updates the portrait, and cannot consume the next available sound slot.
P:Preview("AV")
local mutedAt=GetTime()
P.db.muted.Charge=true
expect(nil,press,h.row[4])
assert(h.row[4].action=="attack" and b.line:GetText()==P:Describe("attack",P.chosen))
P.db.muted.Charge=nil
expect("Charge",press,h.row[4])
P:StopAudio("calls")
at(mutedAt+4.999)
expect(nil,function() P:CallCue("guard",true) end)
at(mutedAt+5)
expect("Warhorn",press,h.row[5])
assert(#sends==0)
expect(nil,advance,6)

-- Soft, individual mute, group mute and mixer preview share the same path.
P:ShowMixer()
local m=P.mixer
press(m.levels.calls[1])
press(m.sounds.Warhorn,"RightButton")
assert(P.db.muted.Warhorn)
expect(nil,press,m.sounds.Warhorn)
press(m.sounds.Warhorn,"RightButton")
expect("WarhornSoft",press,m.sounds.Warhorn)
m:Hide()
P:Preview("WSG")
expect(nil,press,h.row[1])
assert(P:Budget()==1)
expect(nil,advance,5)
expect("ChargeSoft",press,h.row[1])
P:ShowMixer()
expect(nil,press,m.sounds.Warhorn)
press(m.levels.calls[0])
expect(nil,advance,6)
expect(nil,press,m.sounds.Charge)
press(m.levels.calls[2])
m:Hide()
expect("Warhorn",press,h.row[2])
assert(#sends==0)

-- Practice, live reports, heading and flag ownership. A pending or denied
-- report must leave the next legitimate audio slot available.
live,wsg=true,true
fire("PLAYER_ENTERING_WORLD")
local pane=h.maps.WSG
local tunnel=pane.points[2]
expect(nil,advance,6)
local before=#audio
press(tunnel)
noRallySince(before)
assert(P:PendingCall() and #sends==0 and P:Budget()==2)
expect("Charge",press,tunnel)
assert(sends[1]=="INSTANCE_CHAT:"..P:Describe("efc",2))
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Horde flag was picked up!")
expect(nil,press,tunnel,"RightButton")
assert(sends[2]=="INSTANCE_CHAT:"..P:Describe("ffc",2) and P:Budget()==0)
assert(b.line:GetText()==P:Describe("ffc",2))
expect(nil,advance,5)
assert(#sends==2)
expect("Warhorn",press,tunnel,"RightButton")
expect(nil,advance,6)
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was returned!")
before=#audio
press(tunnel)
noRallySince(before)
assert(#sends==3 and P:Budget()==2)
fire("CHAT_MSG_BG_SYSTEM_NEUTRAL","The Alliance flag was picked up!")
press(pane.direction)
assert(P.heading)
expect("Charge",press,tunnel)
assert(#sends==4 and sends[4]=="INSTANCE_CHAT:"..P:Describe("efc",2))
expect(nil,advance,6)
local original=SendChatMessage
function SendChatMessage() return false end
before=#audio
press(h.row[1])
noRallySince(before)
assert(#sends==4 and P:Budget()==1)
SendChatMessage=original
expect("Charge",press,h.row[1])
assert(#sends==5 and sends[5]=="INSTANCE_CHAT:"..P:Describe("push"))
expect(nil,advance,10)
assert(#sends==5)
-- A definite playback refusal does not take a slot. A protected result
-- cannot establish silence, so do not fire a second cue over it.
local play=PlaySoundFile
PlaySoundFile=function() return false end
assert(not P:Audio("Warhorn"))
PlaySoundFile=play
expect("Charge",function() P:CallCue("attack",true) end)
expect(nil,advance,5)
local hidden={}
function issecretvalue(v) return rawequal(v,hidden) end
PlaySoundFile=function() return hidden,hidden end
assert(not P:Audio("Charge"))
PlaySoundFile=play
expect(nil,function() P:CallCue("guard",true) end)
expect(nil,advance,5)
expect("Warhorn",function() P:CallCue("guard",true) end)
assert(#sends==5)

-- Carry the old per-cue mutes forward exactly once.
P.db.rallyCues=nil
P.db.muted={Shield=true,Call=true}
P:InitAudio()
assert(P.db.muted.Warhorn and P.db.muted.Charge)
P.db.muted.Warhorn=nil
P:InitAudio()
assert(not P.db.muted.Warhorn and P.db.muted.Charge)
print("PASS shared five-second tactical audio gate, routes, mixer, WSG confirmations and no replay")
