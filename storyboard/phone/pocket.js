// Guided messages stay local to this preview. The native deck is read by the
// build and indexed by personality. No saved strings are interpreted as HTML.
const pocket=(()=>{
 const deck=/* voice bank */{};
 const key='ipeel.phone.letters.v1';
 const options=['Follow portrait','Feminine','Masculine'];
 const {prefs,profiles,portrait,sender}=romance;
 const defaults={rows:[],tips:true,known:false,voice:options[0],due:0};
 let state=defaults,temporary=false;
 const validTime=t=>Number.isSafeInteger(t)&&t>0&&t<=Date.now()+180000;
 const voice=()=>state.voice===options[0]?(sender().gender==='Male'?'Masculine':'Feminine'):state.voice;
 const kinds=['hello','welcome','match','queue'];
 function restore(){
  try{
   const data=JSON.parse(localStorage.getItem(key)||'{}')||{};
   const rows=[];
   let legacyIntro;
   if(Array.isArray(data.rows))for(const r of data.rows.slice(-4)){
    if(!r||!Number.isInteger(r.cell)||!profiles[r.cell]||
     !kinds.includes(r.kind)||!options.slice(1).includes(r.voice)||!validTime(r.time)||
     !Number.isInteger(r.i)||r.i<0||r.i>=deck[r.voice][r.kind].length)continue;
    rows.push({cell:r.cell,kind:r.kind,voice:r.voice,time:r.time,i:r.i,
     unread:r.unread===true,dismissed:r.dismissed===true||typeof r.unread!=='boolean'});
    if(r.kind==='hello'&&r.unread===undefined&&(r.dismissed===undefined||r.dismissed===false))legacyIntro=rows.at(-1);
   }
   state={rows,tips:data.tips!==false,known:data.known===true||!!rows.length||!prefs.enabled||
     prefs.partnerRace!=='Auto'||prefs.partnerGender!=='Auto'||!!romance.summary().time,
    voice:options.includes(data.voice)?data.voice:options[0],
    due:prefs.enabled&&data.tips!==false&&validTime(data.due)?data.due:0};
   // In beta 3 only a pending portrait invitation was actionable after a
   // reload. Save its status once. Other historical tips stay in the thread.
   if(legacyIntro&&legacyIntro===rows.at(-1)&&prefs.enabled&&!state.due&&
     prefs.partnerRace==='Auto'&&prefs.partnerGender==='Auto'&&
     !rows.some(r=>r.kind==='welcome')&&!romance.summary().time){
    legacyIntro.unread=true;
    legacyIntro.dismissed=false;
    save();
   }
  }catch{temporary=true}
 }
 restore();
 if(prefs.enabled)for(const row of state.rows){
  if(!row.dismissed&&(state.tips||row.kind==='hello'||row.kind==='welcome'))addNotice('partner',row,!row.unread,true);
 }
 function save(){
  try{localStorage.setItem(key,JSON.stringify(state));temporary=false}
  catch{temporary=true}
 }
 function read(row){
  const profile=profiles[row.cell];
  return {...profile,...row,text:deck[row.voice][row.kind][row.i].replace('{name}',profile.name)};
 }
 function saveGuide(n,dismissed=false){
  n.entry.unread=!n.read;
  n.entry.dismissed=dismissed;
  save();
 }
 function syncGuides(){
  notices=notices.filter(n=>n.kind!=='partner'||prefs.enabled&&(!n.entry.kind||
   state.rows.includes(n.entry)&&!n.entry.dismissed));
  notifications();
 }
 function clear(){
  notices=notices.filter(n=>n.kind!=='partner');
  notifications();
  state.rows=[];
  state.due=0;
  state.known=true;
  save();
 }
 function latest(){
  return state.rows.length?read(state.rows.at(-1)):null;
 }
 function summary(){
  const m=romance.summary(),r=latest();
  return r&&r.time>=(m.time||0)?{...r,image:portrait(r)}:m;
 }
 function record(kind){
  if(!prefs.enabled||!state.tips&&['match','queue'].includes(kind))return;
  const v=voice(),set=deck[v][kind],last=state.rows.findLast(r=>r.kind===kind&&r.voice===v);
  const possible=set.map((_,i)=>i).filter(i=>i!==last?.i);
  const i=possible[Math.floor(Math.random()*possible.length)]??0;
  const row={kind,i,voice:v,time:Date.now(),cell:sender().cell,unread:kind!=='welcome'};
  if(kind==='hello')state.rows=state.rows.filter(r=>r.kind!=='hello');
  if(kind==='welcome')for(const previous of state.rows)previous.dismissed=true;
  if(kind==='match'||kind==='hello')state.due=0;
  state.rows.push(row);
  state.rows=state.rows.slice(-4);
  state.known=true;
  save();
  addNotice('partner',row,!row.unread);
  if(row.unread)phoneSounds.notify();
  syncGuides();
 }
 function check(){
  if(!prefs.enabled||app||mode!=='open'||el('studio').dataset.tab!=='home'||
    isLibrary()||document.hidden||el('devicePreview')||el('alerts').querySelector('.unread[data-kind=partner]')||
    el('koText')&&!el('koText').hidden||document.querySelector('dialog[open]'))return;
  if(!state.known)record('hello');
  else if(state.tips&&state.due&&Date.now()>=state.due)record('match');
 }
 function changes(id){
  if(!prefs.enabled||id==='partnerRace'||id==='partnerGender'){
   state.known=true;
   state.rows=state.rows.filter(r=>r.kind!=='hello');
   for(const row of state.rows)row.dismissed=true;
   syncGuides();
  }
  if(!prefs.enabled)state.due=0;
  save();
  sync();
 }
 function gallery(fromSettings=false){
  const page=el('page');
  let chosen=sender().cell;
  page.innerHTML='<section id="portraitPicker"><h2>Who’s on the other side?</h2>'+
   '<p>Private fiction · Change this any time in Settings.</p>'+
   '<div role="group" aria-label="Choose a portrait">'+profiles.map(m=>
    '<button data-cell="'+m.cell+'" aria-pressed="'+(m.cell===chosen)+'">'+portrait(m)+m.name+'</button>').join('')+
   '</div><output></output><button id="choosePartner"></button><button id="cancelPartner"></button></section>';
  const picker=el('portraitPicker'),confirm=el('choosePartner'),cancel=el('cancelPartner');
  const cells=picker.querySelectorAll('[data-cell]');
  function update(){
   const m=profiles[chosen];
   cells.forEach((b,i)=>b.setAttribute('aria-pressed',i===chosen));
   picker.querySelector('output').textContent=m.race+' · '+m.gender;
   confirm.textContent=(prefs.enabled?'Choose ':'Enable texts with ')+m.name;
  }
  update();
  cells.forEach((b,i)=>b.onclick=()=>{chosen=i;update()});
  cancel.textContent=fromSettings?'Back to Settings':'Back to message';
  cancel.onclick=()=>fromSettings?romance.showSettings():romance.open();
  confirm.onclick=()=>{
   const m=profiles[chosen];
   prefs.partnerRace=m.race;
   prefs.partnerGender=m.gender;
   prefs.enabled=true;
   romance.savePreferences();
   state.rows=state.rows.filter(r=>r.kind!=='hello'||r.cell===chosen);
   state.due=state.tips?Date.now()+180000:0;
   record('welcome');
   sync();
   romance.open();
  };
  page.scrollTop=0;
  cells[chosen].focus({preventScroll:true});
 }
 function skip(){
  prefs.enabled=false;
  romance.savePreferences();
  changes('partnerEnabled');
  thread();
  el('openPartner').focus();
 }
 function guide(feed){
  if(!state.rows.length)return;
  feed.querySelector('.partnerEmpty')?.remove();
  const results=[...feed.querySelectorAll('article')];
  for(const row of state.rows){
   const m=read(row),section=document.createElement('section');
   const welcome=m.kind==='welcome',hello=m.kind==='hello',match=m.kind==='match';
   const intro=welcome||hello;
   const current=state.rows.at(-1)===row&&prefs.enabled;
   const appId=match?'match':'stats';
   section.dataset.tip=m.kind;
   section.dataset.time=m.time;
   section.innerHTML='<header>'+portrait(m)+'<div><strong>'+m.name+' <span>♥</span></strong>'+
    '<small>'+m.race+' · '+m.gender+'</small></div><time>'+clock(m.time)+'</time></header>'+
    (intro?'<button class="guideSelfie" aria-label="Open selfie from '+m.name+'" aria-haspopup="dialog">'+portrait(m)+'</button>':
      '<button class="inviteLink" data-app="'+appId+'">'+'<i class="icon icon-'+appId+'">'+symbol(appId,36)+'</i>'+
      '<span><b>'+(match?'Match':'PvP Stats')+'</b><small>'+(match?'Find a teammate':'Check your last matches')+'</small></span>'+symbol('next',20)+'</button>')+
    '<p>'+esc(m.text)+'</p>'+
    (intro&&current?'<button class="guideAction" id="choosePortrait">'+(hello?'Pick a portrait':'Pick a different portrait')+'</button>'+
      (hello?'<button id="skipPartner">Skip partner texts</button>':'<small>Change the portrait or personality in Settings.</small>'):
     !intro?'<button class="guideAction" data-app="'+appId+'">'+(match?'Explore Match':'See PvP Stats')+'</button>'+
      '<small>'+(match?'You decide whether to show a profile.':'A quick look at your stats on this phone.')+'</small>':'');
   const photo=section.querySelector('.guideSelfie');
   if(photo)photo.onclick=()=>{
    partnerAlbum.open(photo,[m],0,portrait,true);
    el('partnerViewer').querySelector('footer small').textContent='Profile photo · Private fiction';
   };
   const choose=section.querySelector('#choosePortrait');
   if(choose)choose.onclick=()=>gallery();
   const decline=section.querySelector('#skipPartner');
   if(decline)decline.onclick=skip;
   feed.insertBefore(section,results.find(a=>Number(a.dataset.time)>row.time)||null);
  }
 }
 function settings(panel){
  panel.querySelector('.partnerChoices').insertAdjacentHTML('beforeend',
   '<label>Personality<select id="partnerVoice">'+options.map(x=>'<option'+(state.voice===x?' selected':'')+'>'+x+'</option>').join('')+'</select></label>'+
   '<label class="partnerToggle">Match & queue tips<input type="checkbox" id="partnerTips" role="switch" '+(state.tips?'checked':'')+'></label>'+
   '<button type="button" id="editPortrait">'+symbol('match',18)+(prefs.enabled?'Choose a portrait':'Pick a portrait and enable texts')+symbol('next',18)+'</button>');
  panel.querySelector('#editPortrait').onclick=()=>gallery(true);
  panel.querySelector('#partnerVoice').onchange=e=>{state.voice=e.target.value;save()};
  panel.querySelector('#partnerTips').onchange=e=>{
   state.tips=e.target.checked;
   if(!state.tips){
    state.due=0;
    for(const row of state.rows)if(['match','queue'].includes(row.kind))row.dismissed=true;
    syncGuides();
   }
   save();
   sync();
  };
 }
 function sync(){
  if(!el('tipDemos'))return;
  for(const b of el('tipDemos').querySelectorAll('button[data-tip]')){
   b.disabled=!prefs.enabled||b.dataset.tip!=='hello'&&!state.tips;
  }
  el('tipDemos').querySelector('small').textContent=!prefs.enabled?'Partner texts are off in Settings.':
    state.tips?'Replay each private text without waiting.':'Match and queue tips are off in Settings.';
 }
 function panel(){
  el('guide').insertAdjacentHTML('beforeend','<div id="tipDemos"><b>'+symbol('messages',17)+' Partner texts</b>'+
   '<div role="group" aria-label="Preview private texts"><button data-tip="hello">Hello</button><button data-tip="match">Match</button>'+
   '<button data-tip="queue">Queue</button></div><small></small></div>');
  sync();
  el('tipDemos').onclick=e=>{
   const b=e.target.closest('button[data-tip]');
   if(!b||b.disabled)return;
   change('open');
   romance.start();
   record(b.dataset.tip);
   el('readTip')?.focus();
  };
 }
 return {deck,voice,latest,summary,read,saveGuide,clear,changes,guide,settings,panel,check,
    temporary:()=>temporary,cheers:fallback=>prefs.enabled?deck[voice()].cheers:fallback};
})();
