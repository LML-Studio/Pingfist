-- Pocket dialogue. Published numeric keys are append-only. A saved exchange
-- contains the keys and portrait, never custom input or a player's name.
local _,P=...
local F=P.Phone
local H={themes={"Flirt","Date night","Photos","Long day","Battle plans","What if…","Tiny secrets","After hours"}}
F.heart=H
-- Each prompt has two authored answers. Optional frames depict the answer,
-- so a kitchen text never randomly attaches the suitcase at the front door.
local lines={
    {"Miss me yet?", "I lasted nine seconds. My personal best is eleven.", "I miss you in your own typing pauses. So yes."},
    {"Kiss for luck?", "One now. One after. I collect in person.", "On both cheeks. I refuse to leave a flank exposed."},
    {"How bad is your crush?", "I carried a couch up three flights just to sit next to you.", "I wrote our initials on a healing potion. Now I can't drink it."},
    {"Flirt with me.", "I can hold aggro. I'd rather hold your hand.", "Your name lit up my phone and now I'm smiling at a rectangle."},
    {"I saved you a seat.", "Good. I was about to intimidate a stool.", "That tiny thing you just did? That's my entire type."},
    {"You're trouble.", "I prefer 'optional encounter with excellent loot'.", "In my defense, you smiled first."},
    {"I want a hug.", "Arms open. Armor off. No spikes this time.", "Already on my way. I'm bringing the really soft cloak."},
    {"Who fell first?", "Me. Straight off the dock. You waved.", "Me. I had to ask the flight master to repeat himself."},
    {"Can I call you mine?", "Say it again. I need to hear it without a helmet.", "Yes. Please put a little heart next to it."},
    {"Dinner tonight?", "Table for two. Twelve candles. One nervous waiter.", "I went a little far with the roses. Bring a vase.",11},
    {"Plan our date.", "Bridge at sunset. Meet me halfway. I'll do the rest.", "I found a spot where the flowers match my blush.",8},
    {"What's for breakfast?", "I forged you a pastry. The blacksmith wants his tongs back.", "It's shaped like my heart. One corner is mostly butter.",6},
    {"Are you ready yet?", "Boots polished. Collar up. Say the word.", "One tiny wardrobe crisis later, we're here. Thoughts?",7},
    {"Let's get lost.", "I know a shortcut that adds forty minutes. Perfect.", "Take the long road. I have a lot of hand-holding planned."},
    {"Meet me at the inn.", "Already here. Your pie has a very short life expectancy.", "I'm sitting here making eye contact with your dessert.",5},
    {"Rain check?", "Fine. I'll put the picnic under a shield until tomorrow.", "Of course. The picnic blanket is now a blanket fort."},
    {"Dance with me?", "I'll lead for the first step. After that it's a rescue mission.", "You can step on my toes. Just don't let go."},
    {"Bring a plus one.", "I am the plus one. I've brought a spare chair for my ego.", "I asked the cat. She has plans, apparently."},
    {"Send a selfie.", "You get the good side. The other one's on guard duty.", "For you, obviously. Please pretend this was my first take.",{7,8}},
    {"Mirror check?", "That mirror owes me rent. I've been in it all evening.", "Tell me you like the outfit before I change it again.",7},
    {"Show me your smile.", "This is classified. Don't tell my sparring partner.", "This is what happens when you say my name.",{6,8}},
    {"Blow me a kiss.", "Incoming. Look for the fireworks.", "Catch it! The fireworks were a coincidence. Mostly.",10},
    {"Heart with your hands?", "Both hands occupied. Defend this bridge for me.", "It's crooked because I saw you typing.",8},
    {"What's in your cup?", "Coffee. Black. Strong enough to repair my gear.", "My third tea. I can hear colors now.",3},
    {"What's in your bag?", "Clean shirt. Rope. Your spare boots. Priorities.", "I packed for one night. And six possible weather events.",1},
    {"Send a kitchen update.", "I beat the dough. The dough fought well.", "I made something sweet and got flour in my eyebrows.",6},
    {"Practice going well?", "That dummy hasn't landed a hit yet. Coward.", "He's a terrible listener. I miss you.",4},
    {"Rough day.", "I'll take first watch. You take five minutes to breathe.", "Come sit beside me. You don't have to be entertaining."},
    {"I need a laugh.", "I saluted a training dummy today. Twice. It looked familiar.", "I bought an invisibility potion and now I can't find it."},
    {"I need a minute.", "Take every minute you need. I'll hold the gate.", "Okay, love. I'll keep your tea warm."},
    {"I miss home.", "I'll light the fire. Follow the smoke. The good smoke.", "There's a dent in the cushion right next to me. It's yours."},
    {"I'm nervous.", "So am I. I just stand wider. Works most days.", "Let's be nervous together. I brought extra snacks."},
    {"Tell me a good thing.", "My hands smell like cedar. I finally fixed your chair.", "Our little plant grew a leaf. I've already named it."},
    {"Stay for a bit?", "I'm here. There isn't a boss alive who can move me.", "I'm here, sweetheart. We can just listen to the rain."},
    {"I lost again.", "There's room on my bench. We'll sharpen up together.", "You don't have to win anything to come home to me."},
    {"Five more minutes?", "Deal. I'll guard the door against all responsible adults.", "I've tucked the alarm clock into a drawer. Sleep tight."},
    {"Queue with me?", "I've got the snacks and a highly biased scouting report.", "I'm on snack duty. The queue is already jealous."},
    {"Give me a battle cry.", "FOR HONOR. FOR GLORY. FOR THE GOOD PARKING SPOT.", "GO GET THEM, LOVE! Sorry, I startled the whole inn."},
    {"How's my aim?", "You got me from across a crowded room. Flawless.", "You hit my heart through a stone wall. Check your talents."},
    {"What's the strategy?", "Hold the flag. Trust your feet. Come back in one piece.", "Look adorable, confuse the enemy, steal the flag."},
    {"I need a healer.", "One bandage and a dangerously firm pep talk, coming up.", "Hold still. I've got a bandage with tiny hearts on it."},
    {"Am I your MVP?", "Yes. I bought the trophy before the match.", "I voted for you six times. Democracy is beautiful."},
    {"What should I equip?", "Helmet. Boots. The grin that made me walk into a wall.", "Wear the cloak I like. The one that does the dramatic thing."},
    {"Want the recap?", "Every detail. Start with the bit where you looked heroic.", "Yes! Do the voices. Especially the angry flag guy."},
    {"What's my weakness?", "Stairs. We both saw it. I'll take that secret to my grave.", "You stop to pet every cat. I adore that about you."},
    {"What if I was a frog?", "I'd build you a pond. With a drawbridge.", "I'd kiss you. Then we'd discuss the lily pad budget."},
    {"If we ran an inn?", "I'd run the door. You keep me from eating the profits.", "Every room gets flowers. Ours gets the best view."},
    {"Would you fight a bear?", "I'd negotiate first. The bear and I go way back.", "Depends. Is it wearing your guild tabard again?"},
    {"One wish. Go.", "One slow morning. No horns, no armor. Just us.", "A little cottage with a window seat wide enough for two."},
    {"If the world ended?", "I'm stealing a boat. Meet me on the dock.", "I'd put on the good dress and come find you."},
    {"If I were a spell?", "Taunt. You have my undivided attention.", "Blink. I look away for a second and you're in my kitchen."},
    {"Two tickets to the moon?", "I'll pilot. You explain to the goblin why there's a cat aboard.", "Yes! I packed a picnic and a profoundly inadequate coat."},
    {"Would we survive a heist?", "Easily. You wink, I open the vault.", "We'd giggle in the bushes and get arrested immediately."},
    {"What if we swapped?", "You get my shoulders. I get to see how you look at me.", "I would finally know what my hair looks like from behind."},
    {"Confess something.", "I practiced saying hello in a mirror. For a week.", "I used to walk past your mailbox on purpose."},
    {"What was our first look?", "You looked up. I forgot the word for sword.", "I fixed my hair in a shield and got caught by its owner."},
    {"What's my nickname?", "Captain. You took command of my heart on day one.", "Honeybun. You're saved under Emergency Dessert."},
    {"What makes you blush?", "You adjusting my collar. Ask again and I'll deny it.", "When you hold my hand under the table. Every time."},
    {"Do you get jealous?", "Of your mount. That's a lot of quality time.", "I saw you smile at your map. Who's Blacksmith?"},
    {"Why me?", "You waited when I fell behind. I noticed.", "You came back for me without my having to ask."},
    {"Tell me a rumor.", "Apparently I'm in love. My sources are excellent.", "Someone at the inn has a crush on you. She's typing."},
    {"What's in your pocket?", "A smooth stone from our first walk. Don't laugh.", "The ribbon from your first gift. Still smells like cinnamon."},
    {"What did you dream?", "We built a house. A small one. Very large kitchen.", "We danced on a roof and the stars kept trying to cut in."},
    {"Still awake?", "Just me and the fire. There's room for one more.", "I was waiting for this exact little sound."},
    {"Come closer.", "Close enough to hear that? That's my heart.", "Any closer and I'll miss the look on your face."},
    {"Candlelight, just us?", "I cleared my schedule. And the table. Mostly.", "The candles are lit. Bring that smile, please.",11},
    {"Give me butterflies.", "I almost turned back at your door. Then you said my name.", "I still get them when your hand finds mine in a crowd."},
    {"One last kiss?", "That's what you said three kisses ago. Fine by me.", "Last one before midnight. After that we start over."},
    {"Can I steal your cloak?", "That's our cloak now. Get in here.", "Only if you leave your side warm for me."},
    {"Tell me goodnight.", "Sleep well, love. I've got the night shift.", "Sweet dreams. I'll meet you in the good one."},
    {"Save the last dance.", "Done. I'm staying until the lanterns go out.", "I asked them to play something slow. Very, very slow."},
    {"See you tomorrow?", "First light. I'll bring fresh bread and a ridiculous grin.", "Yes. And if I get there early, pretend to be surprised."},
}
H.lines=lines
local prompts={
    {"photo",19},{"selfie",19},{"picture",19},{"mirror",20},{"heart",23},{"kiss",22},
    {"miss",1},{"hug",7},{"love",60},{"dinner",10},{"date",11},{"breakfast",12},{"dance",17},
    {"night",70},{"sleep",70},{"tired",36},{"sad",28},{"rough",28},{"lost",35},
    {"battle",41},{"fight",38},{"flag",40},{"queue",37},{"secret",55},{"jealous",59},{"dream",63},
}
local replies={
    {"I'm listening. Keep going, love.", "That little typing bubble is my favorite thing today."},
    {"I'd walk the long way home just to hear the rest.", "Tell me more. I brought tea and my best blanket."},
    {"You've got my attention. All of it.", "I keep smiling at my phone. This is entirely your fault."},
    {"Save that thought. I want to hear it in your voice.", "I wish I could hear you saying that out loud."},
    {"Talk to me. I'm off duty and all yours.", "Come here and tell me the long version."},
    {"I was hoping you'd write. Don't stop on my account.", "You're a lovely interruption, you know that?"},
}
function H.match(text)
    local lower=text:lower()
    for i,row in ipairs(lines) do if row[1]:lower()==lower then return i end end
    for _,p in ipairs(prompts) do
        if lower:find("%f[%w]"..p[1].."%f[%W]") then return p[2] end
    end
    return -math.random(#replies)
end
function H.scene(key,last)
    local frames=lines[key] and lines[key][4]
    if type(frames)~="table" then return frames end
    local n=math.random(#frames)
    return frames[n]==last and frames[n%#frames+1] or frames[n]
end
function H.valid(key,photo)
    local row=lines[key]
    if not row then return false end
    if type(row[4])=="table" then
        for _,index in ipairs(row[4]) do if photo==index then return true end end
        return false
    end
    return photo==row[4]
end
function H.message(r)
    if r.text then return r.text end
    if r.key<0 then return replies[-r.key][r.voice] end
    return lines[r.key][r.mine and 1 or 1+r.voice]
end
-- Private rewards can only be selected by the verified final scoreboard.
local perfect={
    {"I ran the bath. Even the candles are impressed.", "You made it back without a scratch. Come steal half my bubbles."},
    {"I wrote a speech. Then I wrote you this instead.", "I put every little thing I love about you in this letter. The postman needs a cart."},
    {"The best spot in the house is right here beside me.", "I stole the covers. Come negotiate."},
    {"I dressed for a victory dinner. Just us.", "I saved this outfit for an extraordinary evening. Guess what you just earned?"},
    {"The stars are out. Meet me on the balcony.", "I found a star for every one of your K.O.s. Come count with me."},
}
function H.perfect(row)
    return row.k.." K.O.s, not a single death. "..perfect[row.photo-16][row.voice]
end
local rewards={
    "A rose for my favorite menace. Mind the thorns.",
    "That's it. I'm naming the trophy after you.",
    "I flipped a pancake every time you scored. Look at this.",
    "To your aim, and to my rapidly vanishing voice!",
    "Look up! That was the last of the fireworks budget.",
}
function H.reward(r)
    return r.total.." K.O.s! "..rewards[r.photo-11]
end
