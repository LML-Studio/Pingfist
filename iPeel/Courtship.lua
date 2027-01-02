-- Local companion and fan-club messages. Only variant IDs enter the save.
-- Each voice has a separate twenty-line deck for each of the four score bands.
-- Existing beta 2 postcards retain their original wording in Texts.lua.
local _,P=...
local F=P.Phone
local C={}
F.letters=C
local voices={
    [2]={
        hello="Hi! I made blush swatches for our first date. Tiny snag. Which face am I putting this on?",
        welcome={
            "It’s me, {name}! I practiced looking casual for this selfie. It took 47 tries and a priest.",
            "{name} here! I changed earrings three times. You’re looking at a portrait the size of a grape.",
            "Hi, I’m {name}! I was going to play it cool. I’ve already named our two matching mounts.",
        },
        match={
            "Match finds PvP buddies. Great! My left eye just twitched in Morse code. It spells HEALER.",
            "Match? Go find a tank, darling. I’m completely calm. I braided my hair into a question mark.",
            "Match is for teammates, right? I’ve put on my waterproof mascara. For the rain. Indoors.",
            "Take a peek at Match. I adore a little competition. That noise is just my spoon bending.",
        },
        queue={
            "You’re queued! I made a scrapbook of your best games. It’s under PvP Stats. Spellchecked twice.",
            "Stats date? I brought a highlighter the exact shade of your win rate. It was a whole quest.",
            "Quick peek at your next rank before the gate opens? I need a title to embroider on your cape.",
            "Still waiting? Let’s read your stats. I drew a heart around the best part. It was the entire page.",
            "PvP Stats is calling. I’m bringing tea and enough gossip to explain every single loss.",
            "Our table’s ready at PvP Stats. I reserved a booth for two and a tiny chair for your pie chart.",
        },
        results={
            {
                "{score}? I’m returning the ring. They’ll only give me store credit and a turnip.",
                "Breaking news! {score}. I’ve moved out. I’m at the mailbox. Come get me, it’s chilly.",
                "Babe. {score}. I’m keeping the cat in the breakup. You can have its threat meter.",
                "{score}? I just sent us a breakup letter. I forgot the stamp. We have an hour.",
                "It’s over. {score}. I told my mother. She thinks you were on objectives and took your side.",
                "Roses are red, {score}. This breakup poem is going as well as your scoreboard.",
                "{score}? I’m taking our names off the wedding cake. Pass a fork, this may take a while.",
                "Sweetheart, {score}. I packed your things. It’s one sock and an alarming amount of cheese.",
                "{score}? We’re on a break. Our matching tabards are having a very hard time with this.",
                "My diary now says single. {score}. I used erasable ink. Don’t make a thing of it.",
                "{score}?! I’m cancelling our date. Meet me at the dummy. Wear the nice shirt.",
                "I asked my mirror about {score}. Even the mirror said we should see other trainers.",
                "I’m giving back your key. {score}. Actually, how do I remove a key from a keyring?",
                "{score}? I caught the bouquet and threw it back. A very happy dwarf says thanks.",
                "I just uninvited you from dinner. {score}. Wait. Who’s bringing the bread?",
                "{score}. Our song came on and I asked the bard for a refund. He gave me a copper.",
                "We’re through, love. {score}. Can you still open this pickle jar first?",
                "{score}? I’m deleting your number. It’s fine. I embroidered it on every pillow.",
                "I called a carriage over {score}. We’re splitting up. It only goes as far as the bank.",
                "{score}. Divorce papers ready. Apparently we have to get married first. Free Saturday?",
            },
            {
                "{score}? Darling, my cheer routine has a longer cooldown than that.",
                "I painted five tiny hearts on my nails. {score}. What am I supposed to do with the spares?",
                "{score}. I was hoping to swoon. Best I can do is a slightly dramatic sit.",
                "I booked a fireworks show. {score}. We’re getting one sparkler and a polite clap.",
                "Honey, {score}? My tea was barely steeped when the good bit ended.",
                "{score}! I have a more exciting story about buying thread. It involves a queue.",
                "I told the girls to expect a legend. {score}. We’ve changed the subject to hats.",
                "{score}? I love a little mystery, like where the rest of that score went.",
                "I saved the last dance for you. {score}. It’ll be the short version.",
                "{score}. I’m wearing my disappointed earrings. Yes, they’re the big ones.",
                "Love, {score} is a little shy. Shall I give your scoreboard a pep talk?",
                "I made a banner that said WOW. {score}. I’m turning the W’s into M’s and calling home.",
                "{score}? At least the lighting on your good side was spectacular.",
                "I promised the inn a tale of glory. {score}. I’m adding a dragon for pacing.",
                "{score}. Fashionably late, were we? The fight started before your entrance music.",
                "I put glitter in my hair for {score}. Now I’m disappointed and so is the bathtub.",
                "Babe, {score}. My heart skipped a beat. Turns out my corset was too tight.",
                "{score}? I’ve seen more action in the auction house over a pink shirt.",
                "I baked a victory tart. {score}. We’re calling it a perfectly nice Tuesday tart.",
                "{score}. I’ll save my lipstick for next time. You can still have a hug.",
            },
            {
                "{score}! I’m smiling at my phone. The tailor just took my measurements wrong.",
                "Oh, {score}! I said “that’s my date” so loud the auctioneer tried to sell you.",
                "{score}! I blushed straight through the foundation. That stuff usually stops arrows.",
                "I just drew a heart around {score}. The scoreboard is now our wedding china.",
                "I told the girls about {score}. They want the story. I want a kiss by the fountain.",
                "{score}! My lucky earrings work! Fine, fine, you helped a little.",
                "Sweetheart, {score}! I’m wearing the dress with pockets. One is full of confetti.",
                "I saw {score} and did a little spin. The skirt was perfect. The vase was expensive.",
                "{score}! You made me forget my own shopping list. It had one thing on it.",
                "Excuse me, {score}? I need a second. I just called the waiter gorgeous by mistake.",
                "Look at those {score}! I saved you a seat beside me. The cat filed a complaint.",
                "{score}! Tonight you get the big spoon and the good half of the blanket.",
                "My cheeks hurt from smiling at {score}. Come kiss them better?",
                "{score}. Oh my. I’m fanning myself with your scorecard and it’s not helping.",
                "I made a little charm for {score}. It jingles every time I brag about you.",
                "Darling, {score}! I wrote that number in the steam on the bakery window.",
                "You and {score}! I tried to act unimpressed. My giggle betrayed the entire operation.",
                "{score}! I sent a thank-you note to your healer. Sealed yours with a kiss.",
                "Proud of you, babe. {score}! I’m ordering dessert first and holding your hand.",
                "{score}! I was going to send a wink. I accidentally sent the whole selfie album.",
            },
            {
                "{score}?! I just tossed my bouquet. We haven’t had the wedding yet. Tiny detail.",
                "OH, {score}! I dropped my phone on my nose. Come kiss the world’s dumbest bruise.",
                "{score}!! I ran down the stairs yelling your name. We live on the ground floor.",
                "I saw {score} and proposed. To your portrait. It’s taking its time.",
                "{score}?! My heart just rolled need. There isn’t even a loot window.",
                "My love, {score}! The innkeeper asked if I’m okay. I ordered champagne for the stairs.",
                "{score}!! I turned our date into a parade. Follow the trail of rose petals and fines.",
                "I got a tattoo of {score}. Relax. It’s frosting. Meet me at the bakery.",
                "{score}?! I’m putting on every nice thing I own. I look like an enchanted chandelier.",
                "I said your name six times after {score}. A mage opened a portal to your house.",
                "{score}! I’m writing vows on the back of the menu. The soup is getting emotional.",
                "That was {score}?! I squealed so high the gryphons came back.",
                "{score}! I need a fainting couch, a fan, and your autograph. In that order.",
                "I blinked at {score} and my lashes flew off. One just landed on the mayor.",
                "{score}!! My butterflies have butterflies. They’re starting a family.",
                "{score}?! I kissed the screen. You can have the original when you get here.",
                "I made you a crown for {score}. It’s too big for your head and perfect for my ego.",
                "{score}! Cancel the flowers. I’m bringing the entire garden. Open the gate!",
                "My heart after {score} is a percussion section. I’m trying to dance to it.",
                "{score}?! I ordered a carriage for two. The other four are for my feelings.",
            },
        },
    },
    [1]={
        hello="Hey. I built us a cabin. Minor issue. I need a face for the portrait over the fireplace.",
        welcome={
            "{name} here. I can lift a kodo. Sending you one selfie took both hands and a pep talk.",
            "I’m {name}. I wrestled a bear for this jacket. He’s fine. He’s taking the picture.",
            "{name}. Strong jaw. Steady hands. Just spent a full minute trying to wink at my own lens.",
        },
        match={
            "Match finds PvP buddies. Sure. I’ll be over here, casually outlifting a siege engine.",
            "Need a tank on Match? Cool. I’m not flexing. The sleeves did that on their own.",
            "Go on, check Match for teammates. This log needed splitting anyway. Into toothpicks.",
            "Try Match for a healer. If they ask, my shoulders are natural. Both of them.",
        },
        queue={
            "Got time before the gates? I laid out your PvP Stats on the war table. Move my sandwich.",
            "Let’s scout your next rank. Open PvP Stats. I’ve got the maps and a very sharp pencil.",
            "Still queued? Pick a fight with your old record in PvP Stats. I’ll hold your coat.",
            "I brought coffee and a battle plan. Your PvP Stats have the numbers. I have the biceps.",
            "While we wait, let’s check your win rate. I’ve been training to understand pie charts.",
            "Meet me in PvP Stats. I found your best game and gave it a standing ovation. Alone.",
        },
        results={
            {
                "{score}. I packed my bags. They’re heavy. I’ll do three sets and come back.",
                "It’s over. {score}. I walked off into the sunset. Wrong gate. See you in five.",
                "{score}? I’m keeping the cabin. You get the emotional support anvil.",
                "We’re done, champ. {score}. I built a wall between us. Obviously it has a door.",
                "{score}. I’m sailing away. I forgot to untie the boat. Can you reach that knot?",
                "I need space after {score}. I cleared a whole yard. Bring a training dummy.",
                "{score}? I ripped up our love letter. Had it engraved in steel, so I’ll be a while.",
                "Our date is cancelled. {score}. I told the cook. He sent two bowls anyway.",
                "I’m taking back my lucky belt. {score}. It was holding up our entire relationship.",
                "{score}. I crossed the bridge alone. I’m coming back for my hammer. And you.",
                "I’m leaving. {score}. I went ten paces and remembered who knows the way home.",
                "{score}? I cut our bench in half. Congratulations, we now own two stools.",
                "I challenged heartbreak to a duel over {score}. It brought a healer. Typical.",
                "{score}. You broke my heart. Good thing I trained blacksmithing. Hand me the tongs.",
                "Breaking up over {score}. I gave the dog a choice. He’s at your place.",
                "{score}? Your half of the loot is by the door. I put a sandwich on top.",
                "This is goodbye, {score}. I rehearsed a dramatic exit. The wolf won’t start.",
                "{score}. I need a long walk. Meet me around the corner with two meat pies.",
                "I wrote us a breakup speech after {score}. It’s one grunt. You know the one.",
                "{score}? I built a second cabin. It’s right next door. I’m bad at breakups.",
            },
            {
                "{score}. I’ve seen bigger numbers on a tab for two ales.",
                "I had a victory speech ready. {score}. Let’s stick to a firm nod.",
                "{score}? My beard grew more than your score did. And I shaved at halftime.",
                "I split a log for every K.O. With {score} we’re cooking dinner over a candle.",
                "{score}. All right, champ. Tomorrow we train. Tonight we blame the stairs.",
                "I expected a roar. {score}. I can do a respectable cough.",
                "{score}? Not your finest hour. Great shoulders, though. Solid fundamentals.",
                "I ordered a whole roast. {score}. I’ll see if it comes in sandwich form.",
                "{score}. I’ve had tougher fights getting a cork out. Want to spar?",
                "I marked your score on the doorframe. {score}. The puppy is winning.",
                "{score}? I put the big drum away. This feels like a triangle moment.",
                "My shield took more hits on the way to lunch. {score}. We’ll work on it.",
                "{score}. My battle cry was halfway out. I turned it into a yawn.",
                "I’ve seen your best. {score} wasn’t it. I still saved you the biggest steak.",
                "{score}? I raised a toast early. My arm’s getting tired.",
                "Small score. {score}. Good news, I can carry the whole highlight reel myself.",
                "{score}. I promised my mates a saga. I’ve got enough for a haiku.",
                "I’ll give {score} one slow clap. The second one’s on layaway.",
                "{score}? Let’s say it was a scouting mission. Very thorough scouting.",
                "I sharpened the good axe for {score}. Fine. I’ll chop vegetables.",
            },
            {
                "{score}. That’s my champion. Walk tall. I’ll clear the doorway.",
                "I saw {score} and stood up to salute. Knocked the rafters loose. Worth it.",
                "{score}! Come here. You’ve earned a bear hug. The bear agreed to sit this one out.",
                "Strong finish. {score}. I’m carving it into the table. Our table, this time.",
                "{score}? I told the boys you had it. They owe us dinner.",
                "Nice work, love. {score}. I saved two seats by the fire and took the drafty one.",
                "{score}! My chest puffed up. The tailor says I’m on my last warning.",
                "You put up {score}. I put up a flag on the roof. Same spirit.",
                "{score}. I’m proud of you. I said that out loud, too. Ask the horse.",
                "I watched {score} land. That’s how you do it. Take my cloak, it’s cold out.",
                "{score}! I’m putting your name on my shield. That’s the fancy side.",
                "I’ll admit it. {score} got a grin out of me. A big one. Teeth and everything.",
                "{score}. I like your style. My wolf does too. He’s moved his bed to your side.",
                "Strong showing at {score}. Dinner’s on me. So is the gravy. Long story.",
                "{score}! I just picked you up in my head. Let’s test the real thing.",
                "I hammered {score} into a medal. It’s heavy. I’ll help you carry it.",
                "{score}. You made that look easy. I’m taking you dancing. Bring sturdy boots.",
                "I was ready to give advice. {score}. I’m shutting up and pouring the good stuff.",
                "{score}! You get first pick of the loot. I call the slow dance.",
                "I’ve seen giants look less impressive. {score}. That’s going on the wall.",
            },
            {
                "{score}?! I bent a horseshoe into a heart. Forgot to take it off the horse. He’s fine.",
                "I roared at {score}. Three guards saluted. One asked for your number.",
                "{score}! I put a ring on the table. It’s an entire wheel of cheese. Say yes.",
                "I saw {score} and lifted the couch. I don’t know why. Hold the door.",
                "{score}?! My knees buckled. Tell everyone I was proposing. Actually, leave that in.",
                "I hammered out a love song about {score}. The smiths want an encore.",
                "{score}! I’m running to meet you. I’m carrying the horse. It was too slow.",
                "I flexed when I saw {score}. Four buttons down. One chandelier at risk.",
                "{score}?! I need a minute to regain my composure. And find my shirt buttons.",
                "I climbed a mountain to shout about {score}. Even the echo sounds impressed.",
                "{score}! I wrote a poem. It starts with your name and ends with me forgetting how to read.",
                "My heart hit the enrage timer at {score}. Meet me at the inn. I’ll bring flowers.",
                "{score}?! I cut a dance floor into the deck. Captain says we’re getting married now.",
                "I saw {score} and hugged the nearest thing. The pillar and I need a moment.",
                "{score}! I built you a throne. I’ll be the one kneeling beside it with dessert.",
                "My battle cry after {score} came out as a squeak. Anyone asks, that was the gate.",
                "{score}?! I’ve faced dragons. You smiling at me after that game? I need backup.",
                "I just spent my whole reward on roses for {score}. The cart’s blocking traffic.",
                "{score}! I’m taking you to the coast. I’ve already carried the picnic there. And the table.",
                "I saw {score}. That’s it. I’m learning to waltz. Give me ten minutes and a helmet.",
            },
        },
    },
}
C.voices=voices
-- Fan-club reactions stay separate from the whisper transport.
voices[2].cheers={
    "That finish? Gorgeous.", "Saving this for the scrapbook!", "Oh, you made that sparkle!",
    "I just squealed!", "I’m stealing that move.", "You made it look like dancing.",
    "Somebody frame that!", "That timing was divine!", "You did THAT!",
    "My jaw is on the floor.", "A round of applause, please!", "That deserves a close-up!",
    "The crowd just lost it!", "That was pure style!", "I need a replay!",
    "I’m throwing petals!", "You had that all the way!", "What a moment!",
    "Save a spot for me next queue!", "Clean as a whistle!", "The score just got prettier.",
    "I’m grinning over here!", "Worth the manicure!", "A little magic right there!",
    "I nearly dropped my tea!", "Oh, that was elegant!", "You made my day!",
    "My side just got louder!", "I’m cheering in all caps!", "K.O. of the evening!",
    "That one gets a gold star!", "I got chills!", "Another one for the album!",
    "I’m on my feet!", "Just the boost we needed!", "That one sings!",
    "I’m telling the whole inn!", "How did you even see that?", "You stole the show!",
    "What a finish!", "A little bow is in order!", "I’m waving both pom-poms!",
    "That was delightfully sneaky.", "You lit up the scoreboard!", "Okay, show me how!",
    "I have stars in my eyes!", "That was worth the wait!", "Our team looks fabulous!",
    "That gets a standing ovation!", "Time for confetti!", "You’re making us shine!",
    "I blinked and missed it!", "That one was picture perfect.", "The timing! The drama!",
    "Ooh, a highlight!", "That’s how you make an entrance!", "Another little masterpiece!",
    "Did you rehearse that?", "What a dazzling play!", "Take a bow, superstar!",
}
voices[1].cheers={
    "Solid finish!", "Right on cue!", "That’s how it’s done.",
    "A clean hit, champ!", "That one shook the gate.", "Put that on the banner!",
    "You read it perfectly.", "I felt that from here!", "One for the record book.",
    "Textbook timing.", "That earns a salute!", "Standing tall!",
    "I’ll drink to that!", "That’s our opening!", "You called it.",
    "Fine work!", "The squad saw that!", "You held your nerve!",
    "That’s the spirit!", "That’ll do nicely.", "Straight to the highlights.",
    "What a clutch play!", "We’ve got your back!", "That one broke the silence.",
    "You’re setting the pace.", "That was a masterclass.", "Strong as an ox!",
    "Earned that one!", "Hear the crowd?", "Save that move for later.",
    "Good eye!", "Big play under pressure.", "You kept your cool!",
    "You make it look simple.", "A heavyweight finish!", "I’m taking notes.",
    "My shield’s still ringing!", "Well played, captain!", "That’s my teammate!",
    "Good instincts!", "You found the gap!", "I’m on your flank!",
    "That’s a hard act to follow.", "A roar from the back line!", "That’s what we needed.",
    "What a read!", "Worth a round at the inn.", "You brought the thunder!",
    "The whole line just cheered.", "You’re in the zone!", "Mark that on the map!",
    "That was a beauty.", "Couldn’t plan it better.", "That’s one for the bard.",
    "You make us proud!", "That’s a proper finish.", "Another notch on the shield!",
    "That’s got my vote.", "The drums are rolling!", "I’ll raise a mug to that!",
}
-- The welcome, optional reminders and score attachments are distinct.
-- A tip has a script index only. It never enters the score ledger or photo album.
local partner,guide,identity,emit
local nextCheck,waiting,idle=0,nil,nil
local function integer(n,min,max)
    return type(n)=="number" and n>=min and n<=max and n==math.floor(n)
end
local function when()
    local stamp=F:Read(GetServerTime) or F:Read(time)
    return integer(stamp,1,4294967295) and stamp or nil
end
local function validVoice(v) return integer(v,1,2) and v or nil end
function C.voice(id)
    return partner.voice or (id and id%2==1 and 1 or 2)
end
-- The inbox merges these temporary rows into the same fictional conversation.
-- Keep them outside the guide, saved turns, album and score history.
C.pickupRows={}
function C.clearPickups(k)
    local count=#C.pickupRows
    for i=count,1,-1 do
        if not k or C.pickupRows[i].pickup==k then table.remove(C.pickupRows,i) end
    end
    if count==#C.pickupRows then return end
    F:RemoveNotes(function(n)
        return type(n.row)=="table" and n.row.pickup and (not k or n.row.pickup==k)
    end)
    return true
end
function C.pickup(k,text)
    if not partner or not partner.enabled or guide.state=="waiting" then return end
    local id,stamp=identity(),when()
    if not integer(id,1,16) or not stamp then return end
    -- As with a typed reply, the literal text takes precedence over any
    -- script key. Never select a reward photo or schedule a reply.
    local row={pickup=k,id=id,voice=C.voice(id),ended=stamp,key=0,text=text,mine=false,ephemeral=true}
    C.pickupRows[#C.pickupRows+1]=row
    return emit(row)
end
function C.cheer(row)
    local speaker=voices[row.voice]
    return speaker and speaker.cheers[row.line] or P.cheers[row.line]
end
-- The home notification has room for a single line. Preserve the entire
-- punch line and the interactive attachment inside its conversation.
local previews={
    {hello="Hey. I need a face.",welcome="How’s my good side?",match="Match? I am not flexing.",queue="Stats, coffee, game plan?"},
    {hello="Hi! Pick my good side?",welcome="My first selfie for you!",match="Match? My eyelid twitched.",queue="Stats date? I made tea!"}
}
function C.preview(row)
    return previews[row.voice][row.tip]
end
function C.text(row,name)
    local lines=voices[row.voice][row.tip]
    return ((row.tip=="hello" and lines or lines[row.line]):gsub("{name}",name))
end
local function removeNotes()
    for _,row in ipairs(guide.rows) do row.dismissed,row.unread=true,false end
    F:RemoveNotes(function(n) return n.guide end)
end
local function record(kind,id,stamp)
    local v=C.voice(id)
    local rows=guide.rows
    local options=voices[v][kind]
    local line=1
    if kind~="hello" then
        local choices={}
        for i=1,#options do choices[i]=i end
        for i=#rows,1,-1 do
            if rows[i].tip==kind and rows[i].voice==v then table.remove(choices,rows[i].line) break end
        end
        line=choices[math.random(#choices)]
    end
    local row={id=id,tip=kind,ended=stamp,voice=v,line=line,unread=kind~="welcome"}
    if #rows>=4 then
        local old=table.remove(rows,1)
        F:RemoveNotes(function(n) return n.guide==old end)
    end
    rows[#rows+1]=row
    guide.last=stamp
    return row
end
function C.load(old,profile,who,notify)
    partner,identity,emit=profile,who,notify
    partner.voice=validVoice(old.voice)
    local raw=type(old.guide)=="table" and old.guide or {}
    local state=raw.state
    if state~="new" and state~="waiting" and state~="done" then
        -- Previously customized profiles never have to choose again.
        state=(partner.race or partner.gender or #partner.history>0 or partner.pending) and "done" or "new"
    end
    if not partner.enabled then state="done" end
    guide={state=state,rows={},tips=raw.tips~=false,announced=raw.announced==true}
    partner.guide=guide
    local now=when()
    for _,key in ipairs({"last","lastQueue","matchAt"}) do
        local t=raw[key]
        if integer(t,1,4294967295) and (not now or t<=now+(key=="matchAt" and 180 or 0)) then guide[key]=t end
    end
    if not partner.enabled or not guide.tips or state~="done" then guide.matchAt=nil end
    local notes=type(raw.rows)=="table" and raw.rows or {}
    for i=math.max(1,#notes-3),#notes do
        local r=notes[i]
        if type(r)=="table" and validVoice(r.voice) and integer(r.id,1,16) and integer(r.ended,1,4294967295)
            and (r.tip=="hello" or r.tip=="welcome" or r.tip=="match" or r.tip=="queue")
            and integer(r.line,1,r.tip=="hello" and 1 or #voices[r.voice][r.tip]) then
            -- Earlier profiles tracked the outstanding portrait invitation
            -- without tracking reads. Do not replay old match or queue tips.
            local legacy=r.unread==nil and state=="waiting" and r.tip=="hello" and i==#notes
            local unread=legacy or r.unread==true
            local dismissed=r.dismissed==true or not legacy and type(r.unread)~="boolean"
            table.insert(guide.rows,{id=r.id,tip=r.tip,ended=r.ended,voice=r.voice,line=r.line,
                unread=not dismissed and unread,dismissed=dismissed or nil})
        end
    end
    if state=="waiting" and (#guide.rows==0 or guide.rows[#guide.rows].tip~="hello") then guide.state="done" end
    nextCheck,waiting,idle=0,nil,nil
end
function C.restore()
    if not partner.enabled then return end
    for _,row in ipairs(guide.rows) do
        if not row.dismissed and (row.tip=="hello" and guide.state=="waiting"
            or row.tip=="welcome" or guide.tips and (row.tip=="queue" or row.tip=="match")) then
            emit(row,true)
        end
    end
end
function C.clear()
    C.clearPickups()
    guide.rows,guide.state,guide.matchAt={},"done",nil
    removeNotes()
end
function C.stopTutorial()
    C.clearPickups()
    if guide.state=="waiting" then guide.rows={} end
    guide.state="done"
    if not partner.enabled then guide.matchAt=nil end
    removeNotes()
end
function C.choose(id)
    if not integer(id,1,16) then return end
    C.clearPickups()
    if guide.state=="waiting" and guide.rows[#guide.rows].id~=id then guide.rows={} end
    guide.state="done"
    partner.race,partner.gender,partner.enabled=math.ceil(id/2),2-id%2,true
    removeNotes()
    local stamp=when()
    if stamp then
        -- Choosing a portrait opens its welcome immediately.
        emit(record("welcome",id,stamp),true)
        guide.matchAt=guide.tips and stamp+180 or nil
    end
end
function C.field()
    -- Never leave a tutorial toast in front of a live request.
    F:RemoveNotes(function(n) return n.guide end,true)
    waiting,idle=nil,nil
end
function C.quiet()
    guide.tips=not guide.tips
    if not guide.tips then
        guide.matchAt=nil
        local function tip(row) return row and (row.tip=="match" or row.tip=="queue") end
        for _,row in ipairs(guide.rows) do
            if tip(row) then row.dismissed,row.unread=true,false end
        end
        F:RemoveNotes(function(n) return tip(n.guide) end)
    end
end
local function inQueue()
    for _,ticket in ipairs(P.queues or {}) do
        if not ticket.suspended then return true end
    end
    return false
end
F:Tick(function(self,now)
    if now<nextCheck or not self.active or not partner or not partner.enabled then return end
    nextCheck=now+1
    if P.demo or P.invited or P.activeBattlefield or P.mapCode then
        waiting,idle=nil,nil
        return
    end
    local queued=inQueue()
    if queued then
        idle=nil
        waiting=waiting or now
    else
        waiting=nil
        if not P.queues or #P.queues==0 then
            idle=idle or now
            if now-idle>=6 then guide.announced=nil end
        end
    end
    if guide.state=="waiting" or guide.state=="done" and not guide.tips then return end
    local first=guide.state=="new"
    if first and (self.mode~="awake" or self.introAt and now<self.introAt
        or P.whatsNew and P.whatsNew:IsShown()) then return end
    if not first and not guide.matchAt and (not waiting or guide.announced or now-waiting<8) then return end
    -- Let the player finish a real chat, take a photo or deal with an invite.
    -- Only the Home screen can announce a guide. No app is opened automatically.
    if self.app~="home" or self.mode=="off" or self.cover:IsShown() or not self.root:IsVisible()
        or self.toast:IsShown() or InCombatLockdown() or (P.lobby and P.lobby:IsShown()) then return end
    local stamp=when()
    if not stamp then return end
    local id=identity() or (first and 2)
    if not id then return end
    if first then
        guide.state="waiting"
        emit(record("hello",id,stamp))
    elseif not guide.last or stamp-guide.last>=30 then
        if waiting and now-waiting>=8 and not guide.announced and (not guide.lastQueue or stamp-guide.lastQueue>=900) then
            guide.announced,guide.lastQueue=true,stamp
            emit(record("queue",id,stamp))
        elseif guide.matchAt and stamp>=guide.matchAt and not queued then
            guide.matchAt=nil
            emit(record("match",id,stamp))
        end
    end
end)
