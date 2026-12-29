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
 const prefs={playerRace:'Gnome',playerGender:'Female',partnerRace:'Auto',partnerGender:'Auto',enabled:true};
 let temporary=false;
 try{
  const saved=JSON.parse(localStorage.getItem(key));
  for(const [name,values] of Object.entries(choices))if(values.includes(saved?.[name]))prefs[name]=saved[name];
  if(typeof saved?.enabled==='boolean')prefs.enabled=saved.enabled;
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
  try{localStorage.setItem(key,JSON.stringify(prefs));temporary=false}catch{temporary=true}
 }
 function portrait({race,gender,name,cell}){
  const pos=(cell%4)*100/3+'% '+Math.floor(cell/4)*100/3+'%';
  return '<i class="partnerPortrait" data-race="'+race+'" data-gender="'+gender+'" aria-hidden="true" style="--cell:'+pos+'">'+name[0]+'</i>';
 }
 const lines={
  breakup:[
   '{score}? Babe, we need to break up. You can win me back at the training dummy in five.',
   'I’m dumping you over those {score}. See you at practice in ten? Bring flowers.',
   '{score}?! It’s over between us. At least until you land a hit. I’ll hold the target.',
   'We’re breaking up. {score} and I wore my lucky socks for you! Rematch after dinner?',
   'I’m calling it. {score} and we’re on a break until the next queue pops.',
   '{score}? I’m taking my half of the gold and the good fishing pole. We’re done till dinner.',
   'I asked for one little K.O. You brought me {score}. Consider yourself single for the next five minutes.',
   'Roses are red, your score says {score}. This is my breakup poem. I’m still working on the rhyme.',
   '{score}?! Our romantic picnic is now a training session. I’m keeping both cupcakes.',
   'Meet me at the inn. Bring my sweater. We need to talk about those {score}.',
   '{score}? I’m returning the matching mounts. Okay, maybe just yours.',
   'Our love story just hit a loading screen. {score}? Win me back next match.',
   'Well, {score}. I’ve changed our status to “it’s complicated.”',
   '{score} and you promised me a victory dance. I’m taking my heart back for one song.',
   'I cheered so loud the neighbors came over. {score}?! I’m telling them we split up.',
   'Dear ex, {score} is a rough look. P.S. I’ll still save you a seat at dinner.',
   '{score}? I just crossed your name off my heart. In pencil. Hurry up and queue again.',
   'One tiny K.O. was all I wanted for our anniversary. {score}? I want my ring back.',
   'This is a formal notice of heartbreak. Exhibit A, {score}. Appeals accepted over pie.',
   '{score}?! I’m moving out. Mostly to get closer to the training dummies. Come find me.'
  ],
  unimpressed:[
   '{score}? Still waiting to be impressed, babe. Stick with your healer next time.',
   'I love you, but {score}? Yawn. Save your big hits for the finish.',
   '{score}… I’ve seen better, love. Let’s work on your timing before our date.',
   'I was expecting more than {score}. You owe me a round of practice and a kiss.',
   '{score}? I had a whole cheer ready. I’ll save it for the next one.',
   'Babe, {score} is a little light. Did you stop for a snack halfway through?',
   'That’s it? {score}? I put on my lucky earrings for this.',
   '{score}. Hmm. I think my battle pet had a better afternoon.',
   'I was hoping for more fireworks than {score}, love. Try again?',
   '{score}? The good news is you’re still cute. That’s all I’ve got.',
   'I promised the innkeeper a story. {score} makes for a very short one.',
   'Just {score}? I’m putting the confetti back in the bag.',
   '{score}. Okay. I’ll put the kettle on. You get back in that queue.',
   'Babe, I bet on five. You got {score}. Guess who’s doing the dishes?',
   '{score}? I love your confidence. The follow-through needs a little work.',
   'I kept checking the scoreboard. Is {score} really the final number?',
   '{score}? Even my lucky charm looks disappointed. Give it another shot.',
   'Cute selfie, rough scoreboard. {score} wasn’t quite what I had in mind.',
   '{score}. I won’t lie, I pictured a bigger finish. Want a practice partner?',
   'You said I’d be speechless. After {score}, I guess you were right.'
  ],
  impressed:[
   '{score}! Okay, I’m impressed. Same game plan next time. Dinner’s on me tonight.',
   'Wow, {score}! You’re making me blush. Come collect your kiss.',
   'Look at you with {score}! So proud of you, babe. Save a dance for me.',
   '{score} is an impressive finish. I’m framing that scoreboard right next to our first date photo.',
   '{score}! I just showed everyone at the inn. That’s my sweetheart!',
   'Okay, {score}! I owe you an apology for betting against you. And a kiss.',
   '{score} and you made it look easy. How am I supposed to focus on my quests now?',
   'That finish! {score}! I nearly spilled my drink cheering for you.',
   'You promised me a show and delivered {score}. I’m still smiling.',
   '{score} looks good on you, gorgeous. Let’s celebrate by the lake.',
   'I saw those {score}. You just earned the last slice of pie and a long kiss.',
   '{score}! I’m making that scoreboard my lock screen. You look amazing up there.',
   'You got {score}? I told the guild you’d do it. I love being right.',
   'I had to read that twice. {score}! Come here, champion.',
   '{score}! I’m writing your name on my shield before the next queue.',
   'Look who just hit {score}. My hero gets breakfast in bed tomorrow.',
   '{score}! I’m grinning so hard my cheeks hurt. Ride home with me?',
   'That’s my favorite player right there. {score}! Pick our date spot.',
   'You got {score} and I got butterflies. Pretty good match for both of us.',
   '{score}! Your timing was beautiful. I’m saving this one for the scrapbook.'
  ],
  swooning:[
   '{score}?! I’m weak in the knees. Cancel practice, gorgeous. I want you all to myself tonight. ♥',
   'MARRY ME. {score}?! I’m throwing out the playbook and writing our vows.',
   '{score}!! I might faint. Get over here and kiss me before I propose in guild chat.',
   'You had me swooning at ten. {score}?! I just booked the whole inn for our date. ♥',
   'Babe. {score}. I just dropped my phone on my face. Kiss it better?',
   '{score}?! I need a healer. My heart is going twice as fast as it should.',
   'I’m starting a fan club after those {score}. I get the first autograph and the first kiss.',
   '{score}!! I just ran straight past the inn screaming your name. Come get me!',
   '{score}?! That was ridiculous. I’m sending you a kiss for every last one.',
   'I saw {score} and forgot what I was casting. What are you doing to me?!',
   'OH. MY. {score}?! I’m putting on the fancy outfit. Meet me by the fountain.',
   'You got {score} and I just told the whole tavern we’re getting married. Too soon?',
   '{score}?! I’ve got fireworks, roses and a table for two. Run, don’t walk!',
   'I can’t type. I can’t breathe. {score}?! I’m blushing all the way to my ears.',
   '{score}!! I just invented a cheer for you. It ends with me jumping into your arms.',
   'My heart just crit. {score}?! I’m going to need a very long hug.',
   '{score}?! I’ve watched that finish in my head six times. You’re incredible, gorgeous.',
   'Forget dinner. {score} calls for a parade. I’ll be the one blowing kisses up front!',
   '{score}?! I need that scoreboard signed. And maybe a little heart next to your name.',
   'You’re the reason I’m yelling at my phone. {score}!! Come collect twenty kisses. ♥'
  ]
 };
 const history=[];
 const historyKey='pingfist.phone.partner.history.v1',limit=20;
 const tierOf=ko=>ko===0?'breakup':ko<5?'unimpressed':ko<=10?'impressed':'swooning';
 let transient=false;
 function restore(){
  if(transient)return;
  try{
   const records=JSON.parse(localStorage.getItem(historyKey)||'[]');
   if(!Array.isArray(records))return;
   history.length=0;
   for(const row of records.slice(-limit)){
    if(!row||!races.includes(row.race)||!genders.includes(row.gender)||!maps.includes(row.field))continue;
    const {race,gender,ko,field,time,text}=row;
    if(!Number.isSafeInteger(ko)||ko<0||!Number.isInteger(time)||time<0||time>8640000000000000)continue;
    if(typeof text!=='string'||!text.trim()||text.length>280)continue;
    const tier=tierOf(ko),sex=genders.indexOf(gender);
    history.push({race,gender,name:senders[race][sex],cell:races.indexOf(race)*2+sex,field,ko,time,text,tier,
      ...partnerAlbum.restore(row)});

   }
  }catch{transient=true}
 }
 function persist(){
  try{
   if(!history.length)localStorage.removeItem(historyKey);
   else localStorage.setItem(historyKey,JSON.stringify(history.map(({race,gender,ko,field,time,text,photo,used})=>({race,gender,ko,field,time,text,photo,used}))));
   transient=false;
  }catch{transient=true}
 }
 let unread=false,peekTimer;
 const score=n=>n+(n===1?' K.O.':' K.O.s');
 function compose(ko,field){
  const tier=tierOf(ko);
  // Preserve the 20-line rotation across character switches and reloads.
  const pool=pocket.deck[pocket.voice()].results[tier];
  const recent=history.filter(r=>r.tier===tier).map(r=>r.text.replace(score(r.ko),'{score}'));
  const available=pool.filter(line=>!recent.includes(line));
  const line=available.length?available[Math.floor(Math.random()*available.length)]:recent[0];
  const identity=sender();
  return {...identity,ko,field,tier,time:Date.now(),text:line.replace('{score}',score(ko)),
   ...partnerAlbum.draw(history,identity.cell,ko)};
 }
 function hide(){
  partnerAlbum.close(false);
  hidePeek();
 }
 function hidePeek(){
  clearTimeout(peekTimer);
  el('partnerPeek')?.remove();
 }
 function start(){
  hide();
  el('partnerNote')?.remove();
 }
 function badge(){
  const button=el('openPartner');
  if(!button)return;
  button.classList.toggle('unread',unread);
  button.setAttribute('aria-label',unread?'Partner texts, unread':'Partner texts');
 }
 function finish(ko,field){
  if(!prefs.enabled)return;
  restore();
  pocket.dismiss();
  const m=compose(ko,field);
  history.push(m);
  if(history.length>limit)history.shift();
  persist();
  if(mode!=='off')phoneSounds.notify();
  if(el('partnerThread')){partnerAlbum.close(false);paint();return}
  unread=true;
  const card=document.createElement('div');
  card.id='partnerNote';
  card.dataset.noPage='';
  card.setAttribute('aria-live','polite');
  card.innerHTML='<button id="partnerAlert">'+portrait(m)+'<span><b>'+m.name+' ♥ <small>'+symbol('camera',14)+' Simulated · Partner</small></b><span>'+esc(m.text)+'</span></span></button>'+
   '<button aria-label="Dismiss partner notification">'+symbol('cross',16)+'</button>';
  card.firstChild.onclick=open;
  card.lastChild.onclick=start;
  el('home').querySelector('.time').after(card);
  if(mode==='open'&&(app||isLibrary())){
   const peek=document.createElement('button');
   peek.id='partnerPeek';peek.setAttribute('aria-live','polite');
   peek.innerHTML=card.firstChild.innerHTML;
   peek.onclick=open;el('glass').append(peek);
   peekTimer=setTimeout(hidePeek,6000);
  }
 }
 function controls(confirm=false){
  const foot=el('partnerFoot');
  if(confirm){
   foot.innerHTML='<span>Clear all partner texts?</span><button id="partnerCancel">Cancel</button><button id="partnerConfirm">Clear</button>';
   el('partnerCancel').onclick=()=>{controls();el('partnerClear').focus({preventScroll:true})};
   el('partnerConfirm').onclick=()=>{
    history.length=0;pocket.clear();start();unread=false;persist();paint();
    el('returnTeam').focus({preventScroll:true});
   };
   el('partnerCancel').focus({preventScroll:true});
   return;
  }
  foot.innerHTML='<span role="status">'+(transient||pocket.temporary()?'Browser storage unavailable':history.length+' / '+limit+' match results saved')+'</span>'+
   (history.length||pocket.latest()?'<button id="partnerClear">Clear history</button>':'');
  if(history.length||pocket.latest())el('partnerClear').onclick=()=>controls(true);
 }
 function paint(){
  const feed=el('partnerThread');
  feed.innerHTML=history.length?history.map(m=>
   '<article data-time="'+m.time+'" data-ko="'+m.ko+'" data-tier="'+m.tier+'">'+
   '<header>'+portrait(m)+'<div><strong>'+m.name+' <span>♥</span></strong><small>'+m.race+' · '+m.gender+'</small></div></header>'+
   '<div class="partnerScore">'+m.field+' · '+score(m.ko)+' · <time>'+new Date(m.time).toLocaleDateString('en-US',{month:'short',day:'numeric'})+' · '+clock(m.time)+'</time></div>'+
   '<button class="partnerSelfie" aria-haspopup="dialog" aria-expanded="false" aria-label="Open photo from '+m.name+'">'+
   '<span aria-hidden="true">'+symbol('camera',16)+'</span></button><p>'+esc(m.text)+'</p></article>'
  ).join(''):'<div class="partnerEmpty">'+portrait(sender())+'<strong>'+sender().name+'</strong><p>'+
   (prefs.enabled?'Choose End match to get a text about your final K.O. total.':'Turn on partner texts in Settings for your next match.')+'</p></div>';
  pocket.guide(feed);
  controls();
  feed.querySelectorAll('.partnerSelfie').forEach((button,i)=>{
   partnerAlbum.attach(button,history[i],portrait);
   button.onclick=()=>partnerAlbum.open(button,history,i,portrait);
  });
  feed.scrollTop=feed.scrollHeight;
 }
 function open(){
  if(mode!=='open')return;
  kudos.hide();start();pocket.dismiss();unread=false;restore();
  if(app!=='messages')openApp('messages',null,false);
  el('page').innerHTML='<div class="thread"><div class="threadName"><button id="returnTeam">'+symbol('back',16)+' Messages</button>'+esc(pocket.summary().name)+' ♥'+
   '<button id="partnerSettings" aria-label="Partner settings">'+symbol('settings',20)+'</button></div>'+
   '<div class="simHint">Simulated · Only you can see these texts</div>'+
   '<div id="partnerThread" role="region" aria-label="Partner texts" tabindex="0"></div>'+
   '<div id="partnerFoot" class="partnerFoot"></div></div>';
  el('returnTeam').onclick=()=>{thread();el('openPartner').focus({preventScroll:true})};
  el('partnerSettings').onclick=showSettings;
  paint();
  el('returnTeam').focus({preventScroll:true});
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
   '<small role="status"></small>';
  pocket.settings(panel);
  const album=panel.querySelector('#partnerAlbumPreview');
  album.onclick=()=>partnerAlbum.preview(album,sender(),portrait);
  function update(){
   const m=sender();
   panel.querySelector('#partnerPreview').innerHTML=portrait(m)+'<div><strong>'+m.name+' <span>♥</span></strong> · '+m.race+' · '+m.gender+
    '<small>'+(prefs.enabled?pocket.voice()+' voice · Private fiction':'Partner texts are off')+'</small></div>';
   panel.querySelector('#editPortrait').childNodes[1].textContent=prefs.enabled?'Choose a portrait':'Pick a portrait and enable texts';
   panel.querySelector('[role=status]').textContent=temporary||pocket.temporary()?'Partner settings last for this visit only.':'';
  }
  panel.onchange=e=>{
   const {id,value,checked}=e.target;
   if(id==='partnerEnabled'){
    prefs.enabled=checked;
    if(!checked)start();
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
 return {start,finish,hide,badge,open,settings,summary,showSettings,sender,prefs,profiles,portrait,savePreferences};
})();
