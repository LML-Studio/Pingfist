const phone=el('handset'),glass=el('glass');
const button=(id,icon,label)=>'<button id="'+id+'">'+symbol(icon,19)+label+'</button>';
const choice=(id,label,labels,values,idx)=>'<label>'+label+'<select id="'+id+'">'+labels.map((n,i)=>'<option value="'+(values?values[i]:i)+'" '+(idx===i?'selected':'')+'>'+n+'</option>').join('')+'</select></label>';
const duo=(a,b)=>'<div class="pair">'+a+b+'</div>';
const heading=(n,text)=>'<h3><small>'+n+'</small>'+text+'</h3>';
const nameCard=i=>brandTile(brands[i],i);
function applyTheme(){
 glass.dataset.theme=theme;
}
function layout(){handsetLayout.fit()}
new ResizeObserver(layout).observe(el('stage'));
function clockTick(){
 if(!el('clock'))return;
 const now=new Date();
 el('clock').textContent=clock();
 const face=el('apps')?.querySelector('.icon-clock');
 if(face){
  const minutes=now.getMinutes(),seconds=now.getSeconds();
  for(const [unit,degree] of [['hour',now.getHours()*30+minutes/2],['minute',minutes*6+seconds/10],['second',seconds*6]]){
   face.querySelector('[data-clock-'+unit+']').setAttribute('transform','rotate('+degree+' 12 12)');
  }
 }
 el('date').textContent=now.toLocaleDateString('en-US',{weekday:'long',month:'long',day:'numeric'});
 el('picks').innerHTML=['regen','berserk'].map(k=>{
  const t=Math.max(0,Math.ceil(((deadlines[k]||0)-Date.now())/1000));
  return '<span class="'+k+(t?'':' idle')+'">'+symbol(k==='regen'?'regen':'bolt',18)+(k==='regen'?'Regen':'Berserking')+'<b>'+(t?'~'+Math.floor(t/60)+':'+String(t%60).padStart(2,'0'):'Off')+'</b></span>';
 }).join('');
}
function heat(){
 const level=tier(),len=Math.min(100,streak*20);
 const fire=streak<5?0:Math.min(10,1+(streak-5)*2);
 const sparks=Array.from({length:level+fire},(_,i)=>'<i style="left:'+((i*41+3)%100)+'%;animation-delay:-'+i*.178+'s"></i>').join('');
 el('heat').dataset.tier=level;
 el('heat').dataset.fire=fire;
 el('heat').style.setProperty('--intensity',fire/10);
 el('heat').innerHTML='<div class="ko"><span><strong>'+total+'</strong> K.O.</span><div>'+phase()+'<small>'+streak+' this life</small></div></div>'+
 '<div class="meter" role="meter" aria-label="Heat" aria-valuetext="'+streak+' this life, '+phase()+'" aria-valuenow="'+len+'" aria-valuemin="0" aria-valuemax="100"><b style="width:'+len+'%">'+(fire?flameLayer(fire):'')+sparks+'</b></div>';
}
function notifications(){
 const active=chat.filter(m=>!m.seen).slice(-2).reverse();
 el('alerts').innerHTML=active.map(m=>'<div class="alert"><button data-message="'+m.id+'"><i>'+symbol('messages',22)+'</i><span><b>'+m.from+'<time>'+clock(m.time)+'</time></b><span class="msg">'+esc(m.text)+'</span></span></button><button class="dismiss" aria-label="Dismiss '+m.from+'">'+symbol('cross',15)+'</button></div>').join('')+
 (active.length?'':'<button id="empty" data-app="messages">No recent notifications · Team chat</button>');
 el('alerts').querySelectorAll('.alert').forEach(node=>{
  const row=node.firstChild;
  const dismiss=()=>{
   const m=chat.find(x=>x.id===+row.dataset.message);
   if(!m)return;
   m.seen=true;notifications();
   if(mode==='open'){toast('Dismissed · Undo');el('banner').classList.add('undo');el('banner').removeAttribute('role');el('banner').tabIndex=0;el('banner').onclick=()=>{m.seen=false;notifications();el('banner').hidden=true;el('banner').onclick=null}}
  };
  node.lastChild.onclick=dismiss;
  let x=null,d=0;
  row.onpointerdown=e=>{
   if(e.button||!e.isPrimary)return;
   x=e.clientX;d=0;row.setPointerCapture(e.pointerId);
  };
  row.onpointermove=e=>{
   if(x===null||!row.hasPointerCapture(e.pointerId))return;
   d=e.clientX-x;node.style.transform='translateX('+Math.min(d,0)+'px)';
  };
  row.onpointercancel=row.onlostpointercapture=()=>{x=null;node.style.transform=''};
  row.onpointerup=e=>{
   if(x===null)return;
   x=null;node.style.transform='';
   if(d< -node.getBoundingClientRect().width*.2)dismiss();
  };
  row.onclick=e=>{if(node.isConnected&&(Math.abs(d)<6||!e.detail)){openApp('messages');openTeam()}};
 });
}
function updateHome(){
 el('server').textContent=region+' · '+realm;
 el('phoneName').textContent=brands[nameIndex][0];
 clockTick();heat();notifications();
}
function setup(){
 el('home').innerHTML='<div class="time"><b id="clock"></b><span><b id="date"></b><small id="phoneName"></small></span></div>'+
 '<div id="alerts"></div><button id="heat" data-app="stats"></button><div id="picks" title="Estimates from your last personal pickups"></div><nav id="apps" aria-label="Applications">'+
 ['stats','reputation','match','contacts','photos','clock','music','settings'].map(tile).join('')+'</nav>';
 el('dock').innerHTML=['call','messages','map','camera'].map(tile).join('');
 el('bars').innerHTML='<svg width="79" height="16" viewBox="0 0 79 16" fill="currentColor" aria-hidden="true"><path d="M1 14V10h3v4zm5 0V8h3v6zm5 0V5h3v9zm5 0V2h3v12z"/><path d="M25 6Q34-2 43 6L41 8Q34 2 27 8ZM28 9Q34 4 40 9L38 11Q34 8 30 11ZM31 12Q34 9 37 12L34 15Z"/><rect x="50" y="2" width="24" height="12" rx="3" fill="none" stroke="currentColor"/><rect x="52" y="4" width="18" height="8" rx="1"/><path d="M76 6v4q4-2 0-4"/></svg>';
 el('back').innerHTML=symbol('back');
 el('heal').innerHTML=symbol('heal',16);el('dispel').innerHTML=symbol('dispel',16);el('power').innerHTML=symbol('power',15);
 el('heal').onclick=()=>send('heal');el('dispel').onclick=()=>send('dispel');
 glass.onclick=e=>{const b=e.target.closest('button[data-app]');if(b&&glass.contains(b))openApp(b.dataset.app)};
 el('back').onclick=back;el('done').onclick=()=>openApp('');
 initDesktops();handsetLayout.init();
 el('gesture').onclick=()=>app?openApp(''):change('dock');
 el('server').onclick=()=>{
  if(mode!=='open'||!handsetLayout.locked())return;
  if(!el('region')){
   window.addEventListener('hashchange',()=>el('region')?.focus(),{once:true});
   location.hash='home';
  }else el('region').focus();
 };
 phone.addEventListener('keydown',e=>{
  if(e.repeat&&[' ','Enter'].includes(e.key)&&e.target.closest('button'))e.preventDefault();
 },true);
 el('launcher').onclick=powerOn;
 el('off').onsubmit=e=>{
  e.preventDefault();const input=e.target.querySelector('input');
  if(['/ipeel','/pingfist'].includes(input.value.trim().toLowerCase())){input.value='';powerOn()}else input.select();
 };
 const power=el('power');
 let hold,pressed=false;
 function start(){
  if(pressed)return;
  pressed=true;power.classList.add('press');
  hold=setTimeout(()=>{stop();change('off')},3000);
 }
 function stop(){pressed=false;power.classList.remove('press');clearTimeout(hold)}
 const toggle=()=>change(mode==='open'?'dock':'open');
 function release(){if(pressed){stop();toggle()}}
 power.onpointerdown=e=>{if(e.isPrimary&&!e.button){power.setPointerCapture(e.pointerId);start()}};
 power.onpointerup=e=>{if(e.isPrimary)release()};
 power.onpointercancel=power.onlostpointercapture=power.onblur=stop;
 document.addEventListener('visibilitychange',()=>{if(document.hidden)stop()});
 power.onkeydown=e=>{if(['Enter',' '].includes(e.key)){e.preventDefault();if(!e.repeat)start()}};
 power.onkeyup=e=>{if(['Enter',' '].includes(e.key)){e.preventDefault();release()}};
 power.onclick=e=>{if(e.detail===0&&!pressed&&mode!=='off')toggle()};
 window.addEventListener('blur',stop);
 el('fit').addEventListener('click',e=>{if(mode==='dock'&&!e.target.closest('.side,#head')){e.stopPropagation();change('open')}},true);
 window.addEventListener('keydown',e=>{
  if(e.key==='Escape'&&!e.defaultPrevented&&mode==='open'&&app&&!document.querySelector('dialog[open]'))back();
 });
 applyTheme();updateHome();route();layout();
 setInterval(()=>{clockTick();pocket.check()},1000);
}
function change(next){
 endDemo();
 kudos.hide();
 if(mode==='open')openApp('',null,false);
 mode=next;el('stage').dataset.mode=mode;
 el('fit').hidden=mode==='off';el('off').hidden=mode!=='off';
 glass.inert=mode==='off';
 for(const id of ['desktops','dock','gesture'])el(id).inert=mode!=='open';
 el('fit').tabIndex=mode==='dock'?0:-1;
 el('fit').setAttribute('aria-label',mode==='dock'?'Wake phone':'Phone');
 el('fit').onkeydown=e=>{
  if(mode==='dock'&&e.target===el('fit')&&!e.repeat&&['Enter',' '].includes(e.key)){
   e.preventDefault();change('open');
  }
 };
 layout();updateHome();syncPower();
 (mode==='off'?el('launcher'):mode==='dock'?el('fit'):el('gesture')).focus({preventScroll:true});
}
function syncPower(){
 if(el('sleep'))el('sleep').innerHTML=symbol(mode==='open'?'moon':'power',20)+(mode==='open'?'Dock phone':'Wake phone');
}
function syncMatch(){
 for(const id of ['ally','kill','boost','death','regen','berserk','flag','heal','dispel','endMatch']){
  if(el(id))el(id).disabled=ended;
 }
 if(ended)el('endMatch').innerHTML=symbol('done',19)+'Final · '+total+' K.O.';
 syncTeam();
}
function paintStudioMark(){
 el('wordmark').innerHTML=nameCard(peelIndex)+'<b>iPeel <span>/ Studio</span></b>';
 phone.dataset.edition=nameIndex===peelIndex?'gold':'study';
}
function panel(){
 el('context').innerHTML='<div class="eyebrow">'+symbol('signal',18)+' Tel&#39;Abim Mobile</div><h1>'+brands[nameIndex][0]+'</h1><p class="lead">'+deviceTitle(nameIndex)+'</p>'+
 choice('field','Battlefield',maps,null,map)+duo(choice('team','Faction',['Alliance','Horde'],['A','H'],team==='H'?1:0),choice('group','Party size',['1 / 5','2 / 5','3 / 5','4 / 5','5 / 5'],[1,2,3,4,5],group-1))+
 (map===2?'<label class="held"><input id="flag" type="checkbox" '+(hasFlag?'checked':'')+'> Our team has the flag</label>':'');
 el('guide').innerHTML=heading('01','Try both routes')+
 '<button data-demo="call">'+symbol('call')+'<span><b>Call</b>Choose an action first</span>'+symbol('next',18)+'</button>'+
 '<button data-demo="map">'+symbol('map')+'<span><b>Map</b>Start with a location</span>'+symbol('next',18)+'</button><p>'+
 ['Report the enemy carrier at North tunnel. Protect sends immediately.','Try INC, Blacksmith, then 3. The last tap sends the call.','Try Midfield with and without the flag.','Try INC at Icewing Bunker. Use the list to find all 21 locations.'][map]+'</p>';
 if(nameIndex===peelIndex){
  el('guide').insertAdjacentHTML('beforeend','<div class="deviceTours"><button id="runIntro">Power on</button><button id="flipPhone">View back</button><button id="unlockPhone">Peel to unlock</button></div>');
  el('runIntro').onclick=e=>startup(e.currentTarget);
  el('flipPhone').onclick=e=>previewDevice('back',e.currentTarget);
  el('unlockPhone').onclick=e=>previewDevice('peel',e.currentTarget);
 }else{
  el('guide').insertAdjacentHTML('beforeend','<a href="#ipeel">Return to iPeel '+symbol('next',17)+'</a>');
 }
 el('lab').innerHTML=heading('02','Sample events')+duo(button('ally','messages','Ally call'),button('kill','bolt','K.O. +1'))+
 duo(button('boost','signal','Next tier'),button('death','cross','Death'))+
 duo(button('regen','regen','Regen'),button('berserk','bolt','Berserking'))+
 button('endMatch','flag','End match')+
 heading('03','Match region')+duo(choice('region','Region',['NA','EU'],['NA','EU'],region==='NA'?0:1),choice('realm','Realm type',['PvP','PvE','RP-PvP'],['PvP','PvE','RP-PvP'],['PvP','PvE','RP-PvP'].indexOf(realm)))+
 choice('sampleApps','Sample add-ons',['12','24','27'],[12,24,27],[12,24,27].indexOf(sampleApps))+
 '<p>Swipe left for add-ons. Unlock at the top to drag the status bar or resize with the wheel. Each view remembers its size.</p>'+duo(button('sleep','moon','Dock phone'),button('reset','restart','New game'))+'<p>Hold power for 3 seconds to close.</p>';
 pocket.panel();
 syncPower();syncMatch();
 const refresh=()=>{if(mode==='open')openApp('',null,false);updateHome();panel()};
 el('sampleApps').onchange=e=>{sampleApps=+e.target.value;refreshPages()};
 el('field').onchange=e=>{map=+e.target.value;reset();refresh()};
 el('team').onchange=e=>{team=e.target.value;reset();refresh()};
 if(el('flag'))el('flag').onchange=e=>{hasFlag=e.target.checked;refresh()};
 el('group').onchange=e=>{group=+e.target.value;refresh()};
 el('realm').onchange=e=>{realm=e.target.value;refresh()};
 el('region').onchange=e=>{region=e.target.value;refresh()};
 el('ally').onclick=()=>{
  if(ended)return;
  const i=chat.length%2;
  receive(i?'Vesper':'Kael',reports[map][i?0:1]);updateHome();
  if(app==='messages')paintThread(true);
  else if(app||isLibrary())toast(chat.at(-1).from+' · '+chat.at(-1).text);
 };
 el('sleep').onclick=()=>change(mode==='open'?'dock':'open');
 el('reset').onclick=()=>{reset();refresh()};
 el('endMatch').onclick=()=>{
  if(ended)return;
  ended=true;deadlines={};kudos.hide();
  romance.finish(total,maps[map]);
  syncMatch();updateHome();
 };
 const progress=n=>{
  if(ended)return;
  for(let i=0;i<n;i++){total++;streak++;kudos.gain(total)}
  heat();
 };
 el('kill').onclick=()=>progress(1);
 el('boost').onclick=()=>progress(([3,5,10].find(x=>x>streak)??(streak+1))-streak);
 el('death').onclick=()=>{if(ended)return;streak=0;heat()};
 for(const k of ['regen','berserk'])el(k).onclick=()=>{if(ended)return;deadlines[k]=Date.now()+(k==='regen'?30000:120000);clockTick()};
}
function route(){
 endDemo();
 const tab=['#names-world','#names-pvp','#names-ipeel'].includes(location.hash)?'names':['names','archive','direction','build'].includes(location.hash.slice(1))?location.hash.slice(1):'home';
 document.querySelectorAll('#mast nav a').forEach(a=>a.setAttribute('aria-current',a.hash==='#'+tab?'page':'false'));
 const context=el('context'),guide=el('guide'),lab=el('lab');
 const intro=location.hash==='#ipeel';
 if(tab==='build'||intro||!location.hash||location.hash==='#home')nameIndex=peelIndex;
 const [n]=brands[nameIndex];
 el('launcher').innerHTML=nameCard(nameIndex);
 paintStudioMark();
 el('studio').dataset.tab=tab;
 el('phoneName').textContent=n;
 if(tab==='home'){
  panel();
  if(intro){
   history.replaceState(null,'','#home');
   startup(el('runIntro'));
  }
  return;
 }
 if(tab==='build'){
  change('open');
  buildReview(context,guide,lab);
  return;
 }
 if(tab==='names'&&(app||mode!=='open'||isLibrary()))change('open');
 if(tab==='names'){
  identityReview(context,guide,lab);
 }else{
  const archive=tab==='archive';
  context.innerHTML='<div class="eyebrow">iPeel / '+(archive?'Archive':'Direction')+'</div><h1>'+(archive?'140 studies':'One phone')+'</h1><p>'+(archive?'Revisit the options that led here. Older controls and visual rules belong to those studies.':'Start with an action or a location. The same call reaches the same team thread.')+'</p>';
  guide.innerHTML=archive?['01 · Controls / 1 to 30','02 · Shapes / 31 to 80','03 · Devices / 81 to 100','04 · Realism / 101 to 120','05 · Widgets / 121 to 140'].map((name,i)=>'<a href="../playbook/index.html#'+[1,31,81,101,125][i]+'">'+name+symbol('next',17)+'</a>').join(''):
   '<h3>Kept</h3><p>Personal pickup timers from study 125. Heal and Dispel on the left edge. A home screen built for recent calls.</p><h3>Retired here</h3><p>Nearby pressure, the portrait, Focus, heading, automatic invites and the extra send step.</p>';
  lab.innerHTML=archive?heading('01','Earlier field guide')+'<p>The original canvas, maps and queue dashboard are preserved for comparison.</p><a href="../index.html#AB" class="jump">Original storyboard '+symbol('next',18)+'</a>':
   heading('01','Playable here')+'<p>Call and Map share one message. Each K.O. gets a simulated text in Messages. Heat fills at five and peaks at ten. Home includes Clock. Swipe left for Wuber and quick add-on controls. Adjust sounds in Settings. Try the three partner texts in the studio to see onboarding, Match or a queue tip.</p>'+heading('02','Requires Forever')+'<p>The launchers use sample data. Real add-on icons, clicks, group eligibility, delivery and the camera need client checks.</p>';
  if(!archive)guide.innerHTML+='<h3>Tel&#39;Abim Mobile</h3><p>iPeel can introduce a fictional partner through a private welcome text. Choose a portrait and personality in Settings. Its gold case and banana mark nod to an island in the South Seas.</p><a href="#ipeel">Replay startup '+symbol('next',17)+'</a><a href="#build">Explore the build plan '+symbol('next',17)+'</a><a href="#names-world">Revisit the names '+symbol('next',17)+'</a>';
  lab.innerHTML+='<a class="jump" href="https://github.com/LML-Studio/iPeel/blob/main/docs/PHONE.md">Read the project review '+symbol('next',17)+'</a>';
  if(!archive)lab.innerHTML+='<a class="jump" href="https://github.com/LML-Studio/iPeel/blob/main/docs/HANDOFF.md">Project handoff '+symbol('next',17)+'</a>';
 }
}
el('guide').onclick=e=>{
 const b=e.target.closest('button');
 if(!b)return;
 if(b.dataset.demo){change('open');openApp(b.dataset.demo)}
 if(b.dataset.name!==undefined)previewName(Number(b.dataset.name));
};
window.addEventListener('rosterchange',()=>{
 if(el('inbox'))thread();
 if(app==='match'||app==='contacts'){
  openApp('');
  toast('Contacts changed in another tab. Reopen to review.');
 }
});
window.addEventListener('hashchange',route);
setup();
phoneSounds.init();
kudos.init();
initTimepiece();
// A plain entry plays a short cold start. Direct links bypass it. Never gate a wake or a live alert.
if(!location.hash&&!reducedMotion()&&!document.querySelector('dialog[open]'))previewDevice('boot',el('gesture'),false);
