// Fictional partner texts live only in this tab. Save only the sample choices.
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
 function portrait({race,gender,name,cell}){
  const pos=(cell%4)*100/3+'% '+Math.floor(cell/4)*100/3+'%';
  return '<i class="partnerPortrait" data-race="'+race+'" data-gender="'+gender+'" aria-hidden="true" style="--cell:'+pos+'">'+name[0]+'</i>';
 }
 const lines={
  breakup:[
   '{score}? Babe, we need to break up. You can win me back at the training dummy in five.',
   'I’m dumping you over those {score}. See you at practice in ten? Bring flowers.',
   '{score}?! It’s over between us. At least until you land a hit. I’ll hold the target.',
   'We’re breaking up. {score} and I wore my lucky socks for you! Rematch after dinner?'
  ],
  unimpressed:[
   '{score}? Still waiting to be impressed, babe. Stick with your healer next time.',
   'I love you, but {score}? Yawn. Save your big hits for the finish.',
   '{score}… I’ve seen better, love. Let’s work on your timing before our date.',
   'I was expecting more than {score}. You owe me a round of practice and a kiss.'
  ],
  impressed:[
   '{score}! Okay, I’m impressed. Same game plan next time. Dinner’s on me tonight.',
   'Wow, {score}! You’re making me blush. Come collect your kiss.',
   'Look at you with {score}! So proud of you, babe. Save a dance for me.',
   '{score} is an impressive finish. I’m framing that scoreboard right next to our first date photo.'
  ],
  swooning:[
   '{score}?! I’m weak in the knees. Cancel practice, gorgeous. I want you all to myself tonight. ♥',
   'MARRY ME. {score}?! I’m throwing out the playbook and writing our vows.',
   '{score}!! I might faint. Get over here and kiss me before I propose in guild chat.',
   'You had me swooning at ten. {score}?! I just booked the whole inn for our date. ♥'
  ]
 };
 const history=[],nextLine={};
 let unread=false,peekTimer;
 const score=n=>n+(n===1?' K.O.':' K.O.s');
 function compose(ko,field){
  const tier=ko===0?'breakup':ko<5?'unimpressed':ko<=10?'impressed':'swooning';
  const pool=lines[tier];
  const i=nextLine[tier]??Math.floor(Math.random()*pool.length);
  nextLine[tier]=(i+1)%pool.length;
  return {...sender(),ko,field,tier,time:Date.now(),text:pool[i].replace('{score}',score(ko))};
 }
 function hide(){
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
  const m=compose(ko,field);
  history.unshift(m);
  if(mode!=='off')phoneSounds.notify();
  if(el('partnerThread')){paint();return}
  unread=true;
  const card=document.createElement('div');
  card.id='partnerNote';
  card.dataset.noPage='';
  card.setAttribute('aria-live','polite');
  card.innerHTML='<button id="partnerAlert">'+portrait(m)+'<span><b>'+m.name+' ♥ <small>Simulated · Partner</small></b><span>'+esc(m.text)+'</span></span></button>'+
   '<button aria-label="Dismiss partner notification">'+symbol('cross',16)+'</button>';
  card.firstChild.onclick=open;
  card.lastChild.onclick=start;
  el('home').querySelector('.time').after(card);
  if(mode==='open'&&(app||isLibrary())){
   const peek=document.createElement('button');
   peek.id='partnerPeek';peek.setAttribute('aria-live','polite');
   peek.innerHTML=card.firstChild.innerHTML;
   peek.onclick=open;el('glass').append(peek);
   peekTimer=setTimeout(hide,6000);
  }
 }
 function paint(){
  const feed=el('partnerThread');
  feed.innerHTML=history.length?history.map(m=>
   '<article data-ko="'+m.ko+'" data-tier="'+m.tier+'">'+
   '<header>'+portrait(m)+'<div><strong>'+m.name+' <span>♥</span></strong><small>'+m.race+' · '+m.gender+'</small></div></header>'+
   '<div class="partnerScore">'+m.field+' · '+score(m.ko)+' · <time>'+clock(m.time)+'</time></div>'+
   '<p>'+esc(m.text)+'</p></article>'
  ).join(''):'<div class="partnerEmpty">'+portrait(sender())+'<strong>'+sender().name+'</strong><p>'+
   (prefs.enabled?'Choose End match to get a text about your final K.O. total.':'Turn on partner texts in Settings for your next match.')+'</p></div>';
  feed.scrollTop=0;
 }
 function open(){
  if(mode!=='open')return;
  kudos.hide();start();unread=false;
  if(app!=='messages')openApp('messages',null,false);
  el('page').innerHTML='<div class="thread"><div class="threadName"><button id="returnTeam">'+symbol('back',16)+' Team</button>Partner texts'+
   '<button id="partnerSettings" aria-label="Partner settings">'+symbol('settings',20)+'</button></div>'+
   '<div class="simHint">Simulated · Only you can see these texts</div>'+
   '<div id="partnerThread" role="region" aria-label="Partner texts" tabindex="0"></div>'+
   '<small class="partnerFoot">Texts disappear when you reload the page.</small></div>';
  el('returnTeam').onclick=()=>{thread();el('openPartner').focus({preventScroll:true})};
  el('partnerSettings').onclick=()=>{
   openApp('settings',null,false);
   el('page').scrollTop=el('partnerPanel').offsetTop-el('page').offsetTop-12;
   el('partnerEnabled').focus({preventScroll:true});
  };
  paint();
  el('returnTeam').focus({preventScroll:true});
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
   '<small role="status"></small>';
  function update(){
   const m=sender();
   panel.querySelector('#partnerPreview').innerHTML=portrait(m)+'<div><strong>'+m.name+' <span>♥</span></strong> · '+m.race+' · '+m.gender+
    '<small>'+(prefs.enabled?'One simulated text after each match':'Partner texts are off')+'</small></div>';
   panel.querySelector('[role=status]').textContent=temporary?'Partner settings last for this visit only.':'';
  }
  panel.onchange=e=>{
   const {id,value,checked}=e.target;
   if(id==='partnerEnabled'){
    prefs.enabled=checked;
    if(!checked)start();
   }else if(choices[id]?.includes(value))prefs[id]=value;
   try{localStorage.setItem(key,JSON.stringify(prefs));temporary=false}catch{temporary=true}
   update();
  };
  update();return panel;
 }
 return {start,finish,hide,badge,open,settings};
})();
