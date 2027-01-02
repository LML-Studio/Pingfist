// Keep the last 20 fictional results on this browser. Never include real player data.
const romance=(()=>{
 const key='pingfist.phone.partner.v1';
 // Sprite cells run left to right in pairs, male then female.
 const senders={
  Human:['Alden','Mira'],Dwarf:['Bram','Hildi'],'Night Elf':['Thalen','Selene'],Gnome:['Dex','Tilly'],
  Orc:['Drog','Kora'],Undead:['Silas','Vera'],Tauren:['Hanu','Muna'],Troll:['Zalo','Zina']
 };
 const races=Object.keys(senders),genders=['Male','Female'];
 const choices={playerRace:races,playerGender:genders,partnerRace:['Auto',...races],partnerGender:['Auto',...genders]};
 const prefs={playerRace:'Gnome',playerGender:'Female',partnerRace:'Auto',partnerGender:'Auto',enabled:true,cheers:true};
 let temporary=false;
 try{
  const saved=JSON.parse(localStorage.getItem(key));
  for(const [name,values] of Object.entries(choices))if(values.includes(saved?.[name]))prefs[name]=saved[name];
  if(typeof saved?.enabled==='boolean')prefs.enabled=saved.enabled;
  if(typeof saved?.cheers==='boolean')prefs.cheers=saved.cheers;
 }catch{temporary=true}
 function sender(){
  const race=prefs.partnerRace==='Auto'?prefs.playerRace:prefs.partnerRace;
  const opposite=prefs.playerGender==='Male'?'Female':'Male';
  const gender=prefs.partnerGender==='Auto'?opposite:prefs.partnerGender;
  const i=genders.indexOf(gender);
  return {name:senders[race][i],race,gender,cell:races.indexOf(race)*2+i};
 }
 const profiles=races.flatMap((race,i)=>genders.map((gender,j)=>({name:senders[race][j],race,gender,cell:i*2+j})));
 function savePreferences(){
  if(typing&&(!prefs.enabled||sender().cell!==typing.cell))cancelReply();
  try{localStorage.setItem(key,JSON.stringify(prefs));temporary=false}catch{temporary=true}
 }
 function portrait({race,gender,name,cell}){
  const pos=(cell%4)*100/3+'% '+Math.floor(cell/4)*100/3+'%';
  return '<i class="partnerPortrait" data-race="'+race+'" data-gender="'+gender+'" aria-hidden="true" style="--cell:'+pos+'">'+name[0]+'</i>';
 }
 // Keep the one-based dialogue keys and voice order in sync with iPeel/Heart.lua.
 const heart={
  "themes":["Flirt","Date night","Photos","Long day","Battle plans","What if…","Tiny secrets","After hours"],
  "lines":[
   ["Miss me yet?","I lasted nine seconds. My personal best is eleven.","I miss you in your own typing pauses. So yes."],
   ["Kiss for luck?","One now. One after. I collect in person.","On both cheeks. I refuse to leave a flank exposed."],
   ["How bad is your crush?","I carried a couch up three flights just to sit next to you.","I wrote our initials on a healing potion. Now I can't drink it."],
   ["Flirt with me.","I can hold aggro. I'd rather hold your hand.","Your name lit up my phone and now I'm smiling at a rectangle."],
   ["I saved you a seat.","Good. I was about to intimidate a stool.","That tiny thing you just did? That's my entire type."],
   ["You're trouble.","I prefer 'optional encounter with excellent loot'.","In my defense, you smiled first."],
   ["I want a hug.","Arms open. Armor off. No spikes this time.","Already on my way. I'm bringing the really soft cloak."],
   ["Who fell first?","Me. Straight off the dock. You waved.","Me. I had to ask the flight master to repeat himself."],
   ["Can I call you mine?","Say it again. I need to hear it without a helmet.","Yes. Please put a little heart next to it."],
   ["Dinner tonight?","Table for two. Twelve candles. One nervous waiter.","I went a little far with the roses. Bring a vase.",11],
   ["Plan our date.","Bridge at sunset. Meet me halfway. I'll do the rest.","I found a spot where the flowers match my blush.",8],
   ["What's for breakfast?","I forged you a pastry. The blacksmith wants his tongs back.","It's shaped like my heart. One corner is mostly butter.",6],
   ["Are you ready yet?","Boots polished. Collar up. Say the word.","One tiny wardrobe crisis later, we're here. Thoughts?",7],
   ["Let's get lost.","I know a shortcut that adds forty minutes. Perfect.","Take the long road. I have a lot of hand-holding planned."],
   ["Meet me at the inn.","Already here. Your pie has a very short life expectancy.","I'm sitting here making eye contact with your dessert.",5],
   ["Rain check?","Fine. I'll put the picnic under a shield until tomorrow.","Of course. The picnic blanket is now a blanket fort."],
   ["Dance with me?","I'll lead for the first step. After that it's a rescue mission.","You can step on my toes. Just don't let go."],
   ["Bring a plus one.","I am the plus one. I've brought a spare chair for my ego.","I asked the cat. She has plans, apparently."],
   ["Send a selfie.","You get the good side. The other one's on guard duty.","For you, obviously. Please pretend this was my first take.",[7,8]],
   ["Mirror check?","That mirror owes me rent. I've been in it all evening.","Tell me you like the outfit before I change it again.",7],
   ["Show me your smile.","This is classified. Don't tell my sparring partner.","This is what happens when you say my name.",[6,8]],
   ["Blow me a kiss.","Incoming. Look for the fireworks.","Catch it! The fireworks were a coincidence. Mostly.",10],
   ["Heart with your hands?","Both hands occupied. Defend this bridge for me.","It's crooked because I saw you typing.",8],
   ["What's in your cup?","Coffee. Black. Strong enough to repair my gear.","My third tea. I can hear colors now.",3],
   ["What's in your bag?","Clean shirt. Rope. Your spare boots. Priorities.","I packed for one night. And six possible weather events.",1],
   ["Send a kitchen update.","I beat the dough. The dough fought well.","I made something sweet and got flour in my eyebrows.",6],
   ["Practice going well?","That dummy hasn't landed a hit yet. Coward.","He's a terrible listener. I miss you.",4],
   ["Rough day.","I'll take first watch. You take five minutes to breathe.","Come sit beside me. You don't have to be entertaining."],
   ["I need a laugh.","I saluted a training dummy today. Twice. It looked familiar.","I bought an invisibility potion and now I can't find it."],
   ["I need a minute.","Take every minute you need. I'll hold the gate.","Okay, love. I'll keep your tea warm."],
   ["I miss home.","I'll light the fire. Follow the smoke. The good smoke.","There's a dent in the cushion right next to me. It's yours."],
   ["I'm nervous.","So am I. I just stand wider. Works most days.","Let's be nervous together. I brought extra snacks."],
   ["Tell me a good thing.","My hands smell like cedar. I finally fixed your chair.","Our little plant grew a leaf. I've already named it."],
   ["Stay for a bit?","I'm here. There isn't a boss alive who can move me.","I'm here, sweetheart. We can just listen to the rain."],
   ["I lost again.","There's room on my bench. We'll sharpen up together.","You don't have to win anything to come home to me."],
   ["Five more minutes?","Deal. I'll guard the door against all responsible adults.","I've tucked the alarm clock into a drawer. Sleep tight."],
   ["Queue with me?","I've got the snacks and a highly biased scouting report.","I'm on snack duty. The queue is already jealous."],
   ["Give me a battle cry.","FOR HONOR. FOR GLORY. FOR THE GOOD PARKING SPOT.","GO GET THEM, LOVE! Sorry, I startled the whole inn."],
   ["How's my aim?","You got me from across a crowded room. Flawless.","You hit my heart through a stone wall. Check your talents."],
   ["What's the strategy?","Hold the flag. Trust your feet. Come back in one piece.","Look adorable, confuse the enemy, steal the flag."],
   ["I need a healer.","One bandage and a dangerously firm pep talk, coming up.","Hold still. I've got a bandage with tiny hearts on it."],
   ["Am I your MVP?","Yes. I bought the trophy before the match.","I voted for you six times. Democracy is beautiful."],
   ["What should I equip?","Helmet. Boots. The grin that made me walk into a wall.","Wear the cloak I like. The one that does the dramatic thing."],
   ["Want the recap?","Every detail. Start with the bit where you looked heroic.","Yes! Do the voices. Especially the angry flag guy."],
   ["What's my weakness?","Stairs. We both saw it. I'll take that secret to my grave.","You stop to pet every cat. I adore that about you."],
   ["What if I was a frog?","I'd build you a pond. With a drawbridge.","I'd kiss you. Then we'd discuss the lily pad budget."],
   ["If we ran an inn?","I'd run the door. You keep me from eating the profits.","Every room gets flowers. Ours gets the best view."],
   ["Would you fight a bear?","I'd negotiate first. The bear and I go way back.","Depends. Is it wearing your guild tabard again?"],
   ["One wish. Go.","One slow morning. No horns, no armor. Just us.","A little cottage with a window seat wide enough for two."],
   ["If the world ended?","I'm stealing a boat. Meet me on the dock.","I'd put on the good dress and come find you."],
   ["If I were a spell?","Taunt. You have my undivided attention.","Blink. I look away for a second and you're in my kitchen."],
   ["Two tickets to the moon?","I'll pilot. You explain to the goblin why there's a cat aboard.","Yes! I packed a picnic and a profoundly inadequate coat."],
   ["Would we survive a heist?","Easily. You wink, I open the vault.","We'd giggle in the bushes and get arrested immediately."],
   ["What if we swapped?","You get my shoulders. I get to see how you look at me.","I would finally know what my hair looks like from behind."],
   ["Confess something.","I practiced saying hello in a mirror. For a week.","I used to walk past your mailbox on purpose."],
   ["What was our first look?","You looked up. I forgot the word for sword.","I fixed my hair in a shield and got caught by its owner."],
   ["What's my nickname?","Captain. You took command of my heart on day one.","Honeybun. You're saved under Emergency Dessert."],
   ["What makes you blush?","You adjusting my collar. Ask again and I'll deny it.","When you hold my hand under the table. Every time."],
   ["Do you get jealous?","Of your mount. That's a lot of quality time.","I saw you smile at your map. Who's Blacksmith?"],
   ["Why me?","You waited when I fell behind. I noticed.","You came back for me without my having to ask."],
   ["Tell me a rumor.","Apparently I'm in love. My sources are excellent.","Someone at the inn has a crush on you. She's typing."],
   ["What's in your pocket?","A smooth stone from our first walk. Don't laugh.","The ribbon from your first gift. Still smells like cinnamon."],
   ["What did you dream?","We built a house. A small one. Very large kitchen.","We danced on a roof and the stars kept trying to cut in."],
   ["Still awake?","Just me and the fire. There's room for one more.","I was waiting for this exact little sound."],
   ["Come closer.","Close enough to hear that? That's my heart.","Any closer and I'll miss the look on your face."],
   ["Candlelight, just us?","I cleared my schedule. And the table. Mostly.","The candles are lit. Bring that smile, please.",11],
   ["Give me butterflies.","I almost turned back at your door. Then you said my name.","I still get them when your hand finds mine in a crowd."],
   ["One last kiss?","That's what you said three kisses ago. Fine by me.","Last one before midnight. After that we start over."],
   ["Can I steal your cloak?","That's our cloak now. Get in here.","Only if you leave your side warm for me."],
   ["Tell me goodnight.","Sleep well, love. I've got the night shift.","Sweet dreams. I'll meet you in the good one."],
   ["Save the last dance.","Done. I'm staying until the lanterns go out.","I asked them to play something slow. Very, very slow."],
   ["See you tomorrow?","First light. I'll bring fresh bread and a ridiculous grin.","Yes. And if I get there early, pretend to be surprised."]
  ],
  "prompts":[["photo",19],["selfie",19],["picture",19],["mirror",20],["heart",23],["kiss",22],["miss",1],["hug",7],["love",60],["dinner",10],["date",11],["breakfast",12],["dance",17],["night",70],["sleep",70],["tired",36],["sad",28],["rough",28],["lost",35],["battle",41],["fight",38],["flag",40],["queue",37],["secret",55],["jealous",59],["dream",63]],
  "replies":[
   ["I'm listening. Keep going, love.","That little typing bubble is my favorite thing today."],
   ["I'd walk the long way home just to hear the rest.","Tell me more. I brought tea and my best blanket."],
   ["You've got my attention. All of it.","I keep smiling at my phone. This is entirely your fault."],
   ["Save that thought. I want to hear it in your voice.","I wish I could hear you saying that out loud."],
   ["Talk to me. I'm off duty and all yours.","Come here and tell me the long version."],
   ["I was hoping you'd write. Don't stop on my account.","You're a lovely interruption, you know that?"]
  ],
  "perfect":[
   ["I ran the bath. Even the candles are impressed.","You made it back without a scratch. Come steal half my bubbles."],
   ["I wrote a speech. Then I wrote you this instead.","I put every little thing I love about you in this letter. The postman needs a cart."],
   ["The best spot in the house is right here beside me.","I stole the covers. Come negotiate."],
   ["I dressed for a victory dinner. Just us.","I saved this outfit for an extraordinary evening. Guess what you just earned?"],
   ["The stars are out. Meet me on the balcony.","I found a star for every one of your K.O.s. Come count with me."]
  ],
  "rewards":[
   "A rose for my favorite menace. Mind the thorns.",
   "That's it. I'm naming the trophy after you.",
   "I flipped a pancake every time you scored. Look at this.",
   "To your aim, and to my rapidly vanishing voice!",
   "Look up! That was the last of the fireworks budget."
  ]
 };
 const history=[],milestones=[],turns=profiles.map(()=>[]),drafts=new Map();
 const milestoneKey='ipeel.phone.milestones.v1';
 const historyKey='pingfist.phone.partner.history.v1',turnKey='ipeel.phone.turns.v1',limit=20;
 const tierOf=ko=>ko===0?'breakup':ko<5?'unimpressed':ko<=10?'impressed':'swooning';
 const score=n=>n+(n===1?' K.O.':' K.O.s');
 const choose=pool=>pool[Math.floor(Math.random()*pool.length)];
 const voiceIndex=v=>v==='Masculine'?0:1;
 const validTime=t=>Number.isSafeInteger(t)&&t>=0&&t<=8640000000000000;
 let loaded=false,transient=false,typing,peekTimer;
 function load(key){
  try{
   const rows=JSON.parse(localStorage.getItem(key)||'[]');
   return Array.isArray(rows)?rows:[];
  }catch{transient=true;return []}
 }
 function save(key,rows){
  try{
   if(rows.length)localStorage.setItem(key,JSON.stringify(rows));
   else localStorage.removeItem(key);
  }catch{transient=true}
 }
 function restore(){
  if(loaded)return;
  loaded=true;
  for(const row of load(milestoneKey).slice(-limit)){
   if(!row)continue;
   const {cell,ko,time,photo,voice}=row;
   if(!Number.isInteger(cell)||!profiles[cell]||!Number.isInteger(ko)||ko<5||ko>9999||ko%5||
    !validTime(time)||time>Date.now()+180000||!Number.isInteger(photo)||photo<12||photo>16||
    !['Masculine','Feminine'].includes(voice))continue;
   milestones.push(rewardRow(cell,ko,time,photo,voice));
  }
  for(const row of load(historyKey).slice(-limit)){
   if(!row||!races.includes(row.race)||!genders.includes(row.gender)||!maps.includes(row.field))continue;
   const {race,gender,ko,field,time,text}=row;
   if(!Number.isSafeInteger(ko)||ko<0||ko>9999||!validTime(time)||time>Date.now()+180000)continue;
   if(typeof text!=='string'||!text.trim()||text.length>280)continue;
   const person=profiles[races.indexOf(race)*2+genders.indexOf(gender)];
   history.push({...person,field,ko,time,text,tier:tierOf(ko),...partnerAlbum.restore(row)});
  }
  for(const row of load(turnKey).slice(-profiles.length*limit)){
   if(!row||!Number.isInteger(row.cell)||!profiles[row.cell]||!validTime(row.time))continue;
   const {cell,key,mine,time,voice,photo}=row;
   if(typeof mine!=='boolean'||!['Masculine','Feminine'].includes(voice)||
    !Number.isInteger(key)||key<1||key>heart.lines.length)continue;
   const line=heart.lines[key-1];
   if(mine?photo!==undefined:![line[3]].flat().includes(photo))continue;
   turns[cell].push({...profiles[cell],key,mine,time,voice,photo,text:line[mine?0:1+voiceIndex(voice)]});
   if(turns[cell].length>limit)turns[cell].shift();
  }
 }
 function persist(){
  save(historyKey,history.map(({race,gender,ko,field,time,text,photo,used,deaths})=>({race,gender,ko,field,time,text,photo,used,deaths})));
 }
 function rewardRow(cell,ko,time,photo,voice){
  return {...profiles[cell],milestone:true,ko,time,photo,voice,text:score(ko)+'! '+heart.rewards[photo-12]};
 }
 function milestone(ko,quiet){
  if(!prefs.enabled||prefs.partnerRace==='Auto'&&prefs.partnerGender==='Auto')return false;
  restore();
  // A reload preserves the current run of unique bonus pictures.
  const taken=new Set();
  for(let i=milestones.length-1;i>=0;i--){
   if(taken.has(milestones[i].photo))break;
   taken.add(milestones[i].photo);
  }
  const choices=[12,13,14,15,16].filter(n=>taken.size===5?n!==milestones.at(-1).photo:!taken.has(n));
  const row=rewardRow(sender().cell,ko,Date.now(),choose(choices),pocket.voice());
  milestones.push(row);
  if(milestones.length>limit){
   const expired=milestones.shift();
   notices=notices.filter(n=>n.entry!==expired);
  }
  save(milestoneKey,milestones.map(({cell,ko,time,photo,voice})=>({cell,ko,time,photo,voice})));
  deliver(row,quiet);
  return true;
 }
 function clearMilestones(){
  milestones.length=0;
  save(milestoneKey,[]);
  notices=notices.filter(n=>!n.entry.milestone);
  if(el('partnerPeek')?.entry?.milestone)hidePeek();
  notifications();
 }
 function album(){
  restore();
  return [...milestones,...history,...turns.flat()].filter(m=>m.photo!==undefined)
   .sort((a,b)=>a.time-b.time).slice(-limit);
 }
 let pickupRows=[];
 function rows(cell){
  restore();
  return [...milestones,...history,...pocket.rows(),...turns[cell],...pickupRows].filter(m=>m.cell===cell).sort((a,b)=>a.time-b.time).slice(-limit);
 }
 function recent(){
  const result=[];
  for(const profile of profiles){
   const row=rows(profile.cell).at(-1);
   if(row)result.push(row.kind?pocket.read(row):row);
   else if(profile.cell===sender().cell)result.push(profile);
  }
  return result;
 }
 function prune(cell){
  const visible=new Set(rows(cell));
  notices=notices.filter(n=>n.kind!=='partner'||n.entry.cell!==cell||visible.has(n.entry));
 }
 function compose(ko,field,deaths){
  const tier=tierOf(ko),identity=sender(),voice=pocket.voice();
  const result={...identity,ko,field,tier,time:Date.now()};
  if(ko>10&&deaths===0){
   const {photo,used}=partnerAlbum.perfect(history);
   const text=score(ko)+', not a single death. '+heart.perfect[photo-17][voiceIndex(voice)];
   return {...result,text,photo,used,deaths:0};
  }
  const pool=pocket.deck[voice].results[tier];
  const recent=history.filter(r=>r.tier===tier).map(r=>r.text.replace(score(r.ko),'{score}'));
  const available=pool.filter(line=>!recent.includes(line));
  const line=available.length?choose(available):recent[0];
  return {...result,text:line.replace('{score}',score(ko)),...partnerAlbum.draw(history,identity.cell,ko)};
 }
 function hide(){
  partnerAlbum.close(false);
  hidePeek();
 }
 function hidePeek(){
  clearTimeout(peekTimer);
  el('partnerPeek')?.remove();
 }
 function deliver(m,quiet=false){
  const here=storyChat.viewing('partner',m.cell);
  const visible=here&&storyChat.atBottom(el('partnerThread'))&&!el('loveDrawer');
  prune(m.cell);
  addNotice('partner',m,visible);
  if(mode!=='off'&&!m.pickup&&!quiet)phoneSounds.notify();
  if(here)storyChat.paint('partner',rows(m.cell));
  if(el('inbox'))thread();
  notifications();
  if(!quiet&&!here&&mode==='open'&&(app||isLibrary())&&!el('partnerViewer')){
   kudos.hide();
   hide();
   const peek=document.createElement('button');
   peek.entry=m;
   peek.id='partnerPeek';peek.setAttribute('aria-live','polite');
   peek.innerHTML=portrait(m)+'<span><b>'+m.name+' ♥ <small>'+clock(m.time)+'</small></b><span>'+esc(m.text)+'</span></span>';
   peek.onclick=()=>open(m);el('glass').append(peek);
   peekTimer=setTimeout(hidePeek,6000);
  }
 }
 function reminder(pickup,remaining,text){
  // These estimates belong only to this tab. Do not persist or count them
  // as matches, dialogue choices or reward photos.
  if(!prefs.enabled)return;
  const row={...sender(),pickup,remaining,text,time:Date.now()};
  pickupRows.push(row);
  deliver(row);
 }
 function retirePickups(key,noticesOnly=false){
  const expired=new Set(pickupRows.filter(m=>!key||m.pickup===key));
  if(!expired.size)return;
  notices=notices.filter(n=>!expired.has(n.entry));
  if(!noticesOnly){
   pickupRows=pickupRows.filter(m=>!expired.has(m));
   const feed=el('partnerThread');
   if(feed)storyChat.paint('partner',rows(Number(feed.dataset.cell)));
   if(el('inbox'))thread();
  }
  if(expired.has(el('partnerPeek')?.entry))hidePeek();
  notifications();
 }
 function finish(ko,field,deaths){
  if(!prefs.enabled||!Number.isInteger(ko)||ko<0||ko>9999||!maps.includes(field))return;
  restore();
  const m=compose(ko,field,deaths);
  history.push(m);
  if(history.length>limit){
   const expired=history.shift();
   notices=notices.filter(n=>n.entry!==expired);
  }
  persist();
  deliver(m);
 }
 // Only authored choices and the corresponding replies can be restored.
 // Both ends of a typed exchange live only in this tab.
 function append(m){
  const list=turns[m.cell];
  list.push(m);
  if(list.length>limit)list.shift();
  if(!m.custom)save(turnKey,turns.flat().filter(t=>!t.custom).map(({cell,key,mine,time,voice,photo})=>({cell,key,mine,time,voice,photo})));
  prune(m.cell);
 }
 function match(text){
  const lower=text.toLowerCase();
  const exact=heart.lines.findIndex(line=>line[0].toLowerCase()===lower);
  const words=new Set(lower.match(/[\p{L}\p{N}]+/gu));
  return exact>=0?exact+1:heart.prompts.find(([word])=>words.has(word))?.[1];
 }
 const active=cell=>prefs.enabled&&cell===sender().cell&&!pocket.waiting(cell);
 function cancelReply(){
  clearTimeout(typing?.timer);
  typing=null;
 }
 function send(cell,key,text){
  if(typing||!active(cell)||!storyChat.viewing('partner',cell)||el('partnerViewer'))return;
  const custom=!key;
  if(custom){
   text=text.replaceAll(String.fromCharCode(8212),' ').replace(/[\p{Cf}\p{Cc}]/gu,'').trim().slice(0,150);
   if(!/[\p{L}\p{N}\p{S}]/u.test(text)){toast('Write a message or tap +');return}
   key=match(text);
   drafts.delete(cell);
  }
  const line=heart.lines[key-1],voice=pocket.voice();
  const pair={...profiles[cell],key,voice,custom};
  append({...pair,mine:true,time:Date.now(),text:custom?text:line[0]});
  const frames=line?.[3],last=turns[cell].findLast(m=>m.photo!==undefined)?.photo;
  const photo=Array.isArray(frames)?choose(frames.filter(n=>n!==last)):frames;
  const reply=line?line[1+voiceIndex(voice)]:choose(heart.replies)[voiceIndex(voice)];
  typing={cell,timer:setTimeout(()=>{
   typing=null;
   if(!active(cell))return;
   const answer={...pair,mine:false,time:Date.now(),photo,text:reply};
   append(answer);
   if(storyChat.viewing('partner',cell))composer(cell);
   deliver(answer);
  },1200)};
  composer(cell);
  storyChat.paint('partner',rows(cell),null,true);
  el('loveInput')?.focus({preventScroll:true});
 }
 function open(entry,cell=entry?.cell??sender().cell){
  if(mode!=='open'||!profiles[cell])return;
  const items=rows(cell);
  storyChat.open('partner',profiles[cell],items,entry);
 }
 // Aa and the physical keyboard edit the same draft. Only the form submits it.
 function keyboard(options,input,close){
  let shift=false;
  const key=(value,label=value)=>'<button type="button" data-key="'+esc(value)+'">'+esc(label)+'</button>';
  const letters=s=>[...s].map(c=>key(c)).join('');
  options.innerHTML='<div id="loveDrawer"><div id="loveKeyboard" role="group" aria-label="Touch keyboard">'+
   '<div>'+letters('qwertyuiop')+'</div><div>'+letters('asdfghjkl')+'</div>'+
   '<div>'+key('Shift')+letters('zxcvbnm')+key('Del')+'</div>'+
   '<div>'+key("'")+key('!')+key(' ','Space')+key('.')+key('?')+key('OK')+'</div></div></div>';
  const keys=el('loveKeyboard');
  keys.querySelector('[data-key=Shift]').setAttribute('aria-pressed','false');
  keys.onclick=e=>{
   const b=e.target.closest('[data-key]');
   if(!b||!b.isConnected)return;
   const value=b.dataset.key;
   if(value==='OK'){close();return}
   if(value==='Shift'){
    shift=!shift;
    b.setAttribute('aria-pressed',shift);
    keys.querySelectorAll('[data-key]').forEach(k=>{
     if(/^[a-z]$/.test(k.dataset.key))k.textContent=shift?k.dataset.key.toUpperCase():k.dataset.key;
    });
    return;
   }
   let start=input.selectionStart;
   const end=input.selectionEnd;
   if(value==='Del'&&start===end&&start)start-=[...input.value.slice(0,start)].at(-1).length;
   const insert=value==='Del'?'':shift?value.toUpperCase():value;
   if(input.value.length-(end-start)+insert.length>input.maxLength)return;
   input.setRangeText(insert,start,end,'end');
   input.dispatchEvent(new Event('input',{bubbles:true}));
   input.scrollLeft=input.scrollWidth;
  };
 }
 function composer(cell){
  const foot=el('partnerFoot');
  if(!foot)return;
  const person=profiles[cell],focus=foot.contains(document.activeElement);
  const editor=el('loveInput');
  const selection=editor&&editor===document.activeElement?[editor.selectionStart,editor.selectionEnd,editor.selectionDirection]:null;
  if(prefs.enabled&&pocket.waiting(cell)){
   foot.innerHTML='<button id="choosePortrait">Pick a portrait</button><button id="skipPartner">Skip partner texts</button>';
   el('choosePortrait').onclick=()=>pocket.gallery(false,cell);
   el('skipPartner').onclick=pocket.skip;
   return;
  }
  if(!active(cell)){
   foot.innerHTML='<button id="choosePortrait"></button>';
   el('choosePortrait').textContent=(prefs.enabled?'Choose ':'Enable texts with ')+person.name;
   el('choosePortrait').onclick=()=>pocket.gallery(false,cell);
   return;
  }
  const busy=typing?.cell===cell;
  foot.innerHTML='<div id="loveOptions"></div><form id="loveReply">'+
   '<button type="button" id="moreReplies" aria-label="Browse replies" aria-expanded="false">+</button>'+
   '<input id="loveInput" aria-label="Message '+person.name+'" placeholder="Message '+person.name+'" autocomplete="off" maxlength="150" enterkeyhint="send">'+
   '<button id="loveSend" aria-label="Send to '+person.name+'">↑</button></form>';
  const options=el('loveOptions'),input=el('loveInput'),more=el('moreReplies'),form=el('loveReply');
  input.value=drafts.get(cell)||'';
  input.oninput=()=>drafts.set(cell,input.value);
  input.onkeydown=e=>{if(e.key==='Enter'&&(e.repeat||e.isComposing))e.preventDefault()};
  form.onsubmit=e=>{
   e.preventDefault();
   if(form.isConnected)send(cell,null,input.value);
  };
  if(focus)input.focus({preventScroll:true});
  if(selection)input.setSelectionRange(...selection);
  if(busy){
   more.disabled=el('loveSend').disabled=true;
   options.innerHTML='<div role="status">'+person.name+' is typing…</div>';
   return;
  }
  const recent=new Set(turns[cell].map(m=>m.key));
  const quick=heart.lines.map((_,i)=>i+1).filter(k=>!recent.has(k)&&heart.lines[k-1][0].length<=20);
  const first=choose(quick),second=choose(quick.filter(k=>k!==first));
  const button=k=>'<button data-prompt="'+k+'">'+esc(heart.lines[k-1][0])+'</button>';
  let topic=0;
  function draw(expand){
   const feed=el('partnerThread'),follow=storyChat.atBottom(feed);
   more.textContent=expand?'×':'+';
   more.setAttribute('aria-expanded',expand);
   more.setAttribute('aria-label',expand?'Close replies':'Browse replies');
   input.inputMode=expand==='keys'?'none':'text';
   if(expand==='keys'){
    keyboard(options,input,()=>{draw(false);el('typeKeys').focus({preventScroll:true})});
   }else if(expand){
    options.innerHTML='<div id="loveDrawer"><nav><button aria-label="Previous topic">'+symbol('back',20)+'</button>'+
     '<select aria-label="Conversation topic">'+heart.themes.map((t,i)=>'<option value="'+i+'" '+(i===topic?'selected':'')+'>'+esc(t)+'</option>').join('')+'</select>'+
     '<button aria-label="Next topic">'+symbol('next',20)+'</button></nav><div>'+
     Array.from({length:9},(_,i)=>button(1+topic*9+i)).join('')+'</div></div>';
    const nav=options.querySelector('nav');
    const change=(n,selector)=>{
     topic=(n+heart.themes.length)%heart.themes.length;
     draw(true);
     options.querySelector(selector).focus({preventScroll:true});
    };
    nav.firstChild.onclick=()=>change(topic-1,'nav button:first-child');
    nav.lastChild.onclick=()=>change(topic+1,'nav button:last-child');
    nav.querySelector('select').onchange=e=>change(Number(e.target.value),'select');
   }else{
    options.innerHTML=button(first)+button(second)+'<button id="typeKeys" aria-label="Touch keyboard">Aa</button>';
    el('typeKeys').onclick=()=>{
     draw('keys');
     el('loveKeyboard').querySelector('button').focus({preventScroll:true});
    };
   }
   if(follow)feed.scrollTop=feed.scrollHeight;
  }
  draw(false);
  more.onclick=()=>{
   draw(!el('loveDrawer'));
   (options.querySelector('select')||more).focus({preventScroll:true});
  };
  options.onclick=e=>{
   const b=e.target.closest('[data-prompt]');
   if(b&&b.isConnected)send(cell,Number(b.dataset.prompt));
  };
 }
 function controls(panel,confirm=false){
  const foot=panel.querySelector('#partnerHistory');
  if(confirm){
   foot.innerHTML='<span>Clear all partner texts and photos?</span><button id="partnerCancel">Cancel</button><button id="partnerConfirm">Clear</button>';
   el('partnerCancel').onclick=()=>{controls(panel);el('partnerClear').focus()};
   el('partnerConfirm').onclick=()=>{
    cancelReply();drafts.clear();turns.forEach(list=>list.length=0);
    retirePickups();clearMilestones();
    history.length=0;pocket.clear();hide();persist();save(turnKey,[]);
    controls(panel);
    el('editPortrait').focus();
   };
   el('partnerCancel').focus();
   return;
  }
  foot.innerHTML='<span>'+(transient||pocket.temporary()?'Storage unavailable':history.length+' / '+limit+' results saved')+'</span>'+
   (history.length||milestones.length||pocket.latest()||turns.some(list=>list.length)?'<button id="partnerClear">Clear history</button>':'');
  const clear=foot.querySelector('#partnerClear');
  if(clear)clear.onclick=()=>controls(panel,true);
 }
 function showSettings(){
  openApp('settings',null,false);
  el('page').scrollTop=el('partnerPanel').offsetTop-el('page').offsetTop-12;
  el('partnerEnabled').focus({preventScroll:true});
 }
 function settings(){
  const panel=document.createElement('section');
  panel.id='partnerPanel';
  function select(name,label){
   return '<label>'+label+'<select id="'+name+'">'+choices[name].map(v=>'<option'+(prefs[name]===v?' selected':'')+'>'+v+'</option>').join('')+'</select></label>';
  }
  panel.innerHTML='<label class="partnerToggle">Partner texts<input type="checkbox" id="partnerEnabled" role="switch" '+(prefs.enabled?'checked':'')+'></label>'+
   '<div id="partnerPreview" aria-live="polite"></div>'+
   '<div class="partnerChoices">'+select('playerRace','Your race')+select('playerGender','Your gender')+
   select('partnerRace','Partner race')+select('partnerGender','Partner gender')+'</div>'+
   '<p>Auto picks your race and the opposite gender. Change either one for future texts.</p>'+
   `<button id="partnerAlbumPreview">${symbol('photos',20)} Preview album ${symbol('next',16)}</button>`+
   '<label class="partnerToggle">K.O. cheers<input type="checkbox" id="partnerCheers" '+(prefs.cheers?'checked':'')+'></label>'+
   '<p id="milestoneHint"></p><div id="cheerHistory"></div><div id="partnerHistory"></div><small role="status"></small>';
  pocket.settings(panel);
  restore();controls(panel);
  const cheerHistory=panel.querySelector('#cheerHistory');
  function manageCheers(confirm=false){
   cheerHistory.innerHTML=confirm?'<span>Remove fan messages and milestone photos?</span><button id="cheerCancel">Cancel</button><button id="cheerConfirm">Delete</button>':
    '<button id="clearCheers">Delete K.O. cheers</button>';
   if(confirm){
    const cancel=cheerHistory.querySelector('#cheerCancel');
    cancel.onclick=()=>{manageCheers();el('clearCheers').focus()};
    cheerHistory.querySelector('#cheerConfirm').onclick=()=>{
     kudos.clear();manageCheers();controls(panel);el('clearCheers').focus();toast('K.O. cheers deleted');
    };
    cancel.focus();
   }else cheerHistory.querySelector('#clearCheers').onclick=()=>manageCheers(true);
  }
  manageCheers();
  const album=panel.querySelector('#partnerAlbumPreview');
  album.onclick=()=>partnerAlbum.preview(album,sender(),portrait);
  function update(){
   const m=sender();
   const partner=prefs.enabled&&(prefs.partnerRace!=='Auto'||prefs.partnerGender!=='Auto');
   panel.querySelector('#milestoneHint').textContent=!prefs.cheers?'K.O. cheers and milestone photos are off.':
    partner?m.name+' sends a photo every five K.O.s. Find it in Photos → Partner album.':
    'The Fan club sends milestone photos. Choose a portrait and enable partner texts to get them from your sweetheart.';
   panel.querySelector('#partnerPreview').innerHTML=portrait(m)+'<div><strong>'+m.name+' <span>♥</span></strong> · '+m.race+' · '+m.gender+
    '<small>'+(prefs.enabled?pocket.voice()+' voice · Sweetheart':'Partner texts are off')+'</small></div>';
   panel.querySelector('#editPortrait').childNodes[1].textContent=prefs.enabled?'Choose a portrait':'Pick a portrait and enable texts';
   panel.querySelector('[role=status]').textContent=temporary||pocket.temporary()?'Partner settings last for this visit only.':'';
  }
  panel.onchange=e=>{
   const {id,value,checked}=e.target;
   if(id==='partnerEnabled'){
    prefs.enabled=checked;
    if(!checked)hide();
   }else if(id==='partnerCheers'){
    prefs.cheers=checked;
    if(!checked)kudos.hide();
   }else if(choices[id]?.includes(value))prefs[id]=value;
   savePreferences();
   pocket.changes(id);
   update();
  };
  update();return panel;
 }
 function summary(){
  restore();
  const entry=history.at(-1)||sender();
  return {...entry,image:portrait(entry)};
 }
 return {start:hide,finish,milestone,clearMilestones,album,reminder,retirePickups,hide,hidePeek,open,settings,summary,showSettings,sender,prefs,profiles,portrait,savePreferences,
  composer,recent,prune,reward:photo=>heart.rewards[photo-12]};
})();

// The index, notifications and detached photos all resolve to the same local contact.
const storyChat=(()=>{
 const feedFor=kind=>el(kind==='partner'?'partnerThread':'koThread');
 const viewing=(kind,cell)=>mode==='open'&&app==='messages'&&feedFor(kind)?.dataset.cell===String(cell);
 const atBottom=feed=>!el('partnerViewer')&&feed.scrollHeight-feed.scrollTop-feed.clientHeight<16;
 function paint(kind,items,target,force=false){
  const feed=feedFor(kind),partner=kind==='partner';
  // Keep the viewer's original trigger alive until the player dismisses it.
  if(el('partnerViewer')){
   feed.resume=()=>{
    delete feed.resume;
    paint(kind,items);
    if(atBottom(feed))readNotices(kind,items.at(-1));
   };
   return;
  }
  const top=feed.scrollTop,follow=force||atBottom(feed);
  const anchor=[...feed.children].find(n=>n.offsetTop+n.offsetHeight>top);
  const delta=anchor?anchor.offsetTop-top:0;
  const focused=feed.contains(document.activeElement)?document.activeElement.closest('[data-time]')?.entry:null;
  const photos=items.filter(m=>m.photo!==undefined||partner&&m.field);
  const nodes=items.map(row=>{
   const m=row.kind?pocket.read(row):row;
   const node=document.createElement(row.kind?'section':'article');
   node.entry=row;
   if(row.kind)node.dataset.tip=row.kind;
   if(m.pickup){node.dataset.pickup=m.pickup;node.dataset.remaining=m.remaining}
   if(m.milestone)node.dataset.milestone=m.ko;
   node.dataset.time=m.time;
   if(m.ko!==undefined)node.dataset.ko=m.ko;
   if(m.tier)node.dataset.tier=m.tier;
   const day=new Date(m.time).toLocaleDateString('en-US',{month:'short',day:'numeric'});
   const stamp=m.field?m.field+' · '+m.ko+(m.ko===1?' K.O.':' K.O.s')+' · '+day:partner&&!m.milestone?day:'K.O. '+m.ko;
   const sender=m.mine?'You':m.from||m.name;
   node.className=m.mine?'out':'in';
   node.innerHTML='<time class="partnerScore">'+esc(stamp)+' · '+clock(m.time)+'</time>'+
    (m.mine?'':romance.portrait(m))+'<p aria-label="'+esc(sender)+', '+esc(m.text||m.line)+'">'+esc(m.text||m.line)+'</p>';
   const index=photos.indexOf(row);
   if(index>=0){
    const button=document.createElement('button');
    button.className='partnerSelfie';
    button.setAttribute('aria-expanded','false');
    button.setAttribute('aria-haspopup','dialog');
    button.setAttribute('aria-label','Open photo from '+sender);
    button.innerHTML='<span aria-hidden="true">'+symbol('camera',16)+'</span>';
    partnerAlbum.attach(button,m,romance.portrait);
    button.onclick=()=>partnerAlbum.open(button,photos,index,romance.portrait);
    node.querySelector('p').before(button);
   }else if(row.kind)pocket.guide(node,m);
   return node;
  });
  feed.replaceChildren(...nodes);
  if(!nodes.length)feed.innerHTML='<div class="partnerEmpty"><strong>Say hello</strong><span>Try “Send a selfie.” The mirror has been waiting all day.</span></div>';
  const selected=nodes.find(n=>n.entry===target);
  const pinned=nodes.find(n=>n.entry===anchor?.entry);
  if(selected&&selected!==nodes.at(-1))feed.scrollTop=selected.offsetTop+selected.offsetHeight-feed.clientHeight;
  else feed.scrollTop=follow?feed.scrollHeight:pinned?pinned.offsetTop-delta:top;
  if(focused)nodes.find(n=>n.entry===focused)?.querySelector('button')?.focus({preventScroll:true});
  let last=feed.scrollTop;
  feed.onscroll=()=>{
   if(last===feed.scrollTop||!feed.isConnected||el('partnerViewer'))return;
   last=feed.scrollTop;
   for(const node of nodes){
    const end=node.offsetTop+node.offsetHeight-8;
    if(end>=last&&end<=last+feed.clientHeight)readNotices(kind,node.entry);
   }
  };
 }
 function open(kind,person,items,entry){
  const partner=kind==='partner',cell=person.cell,name=person.from||person.name;
  kudos.hide();romance.hide();
  if(app!=='messages')openApp('messages',null,false);
  const target=items.includes(entry)?entry:notices.findLast(n=>n.kind===kind&&!n.read&&!n.dismissed&&items.includes(n.entry))?.entry;
  if(target)readNotices(kind,target);
  const page=el('page');
  page.innerHTML='<div class="thread storyThread"><div class="threadName">'+
   '<button id="returnTeam">Messages</button>'+
   (partner?'<button id="pickContact" aria-label="Change portrait for '+name+'">'+romance.portrait(person)+'<b>'+name+' ♥</b><small>On this phone</small></button>'+
    '<button id="partnerSettings" aria-label="Partner settings">'+symbol('settings',22)+'</button>':
    '<div class="fanName">'+romance.portrait(person)+'<b>'+esc(name)+'</b></div><small>Fan club</small>')+'</div>'+
   '<div class="storyFeed" id="'+(partner?'partnerThread':'koThread')+'" data-cell="'+cell+'" role="log" aria-label="Messages with '+esc(name)+'" tabindex="0"></div>'+
   (partner?'<div id="partnerFoot"></div>':'')+'</div>';
  page.scrollTop=0;
  el('returnTeam').onclick=()=>{
   if(el('loveDrawer')){el('moreReplies').click();return}
   thread();
   const row=page.querySelector('[data-kind="'+kind+'"][data-cell="'+cell+'"]')||el('openTeam');
   row.focus();
  };
  if(partner){
   el('partnerSettings').onclick=romance.showSettings;
   el('pickContact').onclick=()=>pocket.gallery(false,cell);
   romance.composer(cell);
  }
  paint(kind,items,target,true);
  el('returnTeam').focus({preventScroll:true});
 }
 return {open,paint,viewing,atBottom};
})();
