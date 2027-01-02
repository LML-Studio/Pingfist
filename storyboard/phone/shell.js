const phone=el('handset'),glass=el('glass');
// Keep the original media key, bookmarks and slash aliases for the Apps folder.
const appRoutes={media:'#apps',wartalk:'#kektok',music:'#spotifight',taxi:'#taxi',doughdash:'#doughdash',reputation:'#equestfax',
 craft:'#craft',bank:'#bank',news:'#news',radio:'#radio',map:'#map',stats:'#stats'};
function linkedApp(hash){
 const route=hash.toLowerCase();
 if(route==='#trends'||route==='#tablet')return 'stats';
 if(route==='#bonkbay')return 'craft';
 if(route==='#clamcents')return 'bank';
 if(route==='#dailycrit')return 'news';
 return route==='#world'?'map':route==='#media'?'media':Object.keys(appRoutes).find(key=>appRoutes[key]===route);
}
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
 const stamp=clock();
 if(el('clock').textContent!==stamp)el('clock').textContent=stamp;
 pickupPreview.refresh();
 if(mode!=='open'||app||isLibrary())return;
 const face=el('apps')?.querySelector('.icon-clock');
 if(face){
  const minutes=now.getMinutes(),seconds=now.getSeconds();
  for(const [unit,degree] of [['hour',now.getHours()*30+minutes/2],['minute',minutes*6+seconds/10],['second',seconds*6]]){
   face.querySelector('[data-clock-'+unit+']').setAttribute('transform','rotate('+degree+' 12 12)');
  }
 }
}
function heat(){
 const level=tier(),len=Math.min(100,streak*20);
 const fire=streak<5?0:Math.min(10,1+(streak-5)*2);
 const card=el('heat'),signature=[total,streak,ended,town].join('/');
 if(card.dataset.score===signature)return;
 card.dataset.score=signature;
 card.dataset.tier=level;
 card.dataset.fire=fire;
 card.style.setProperty('--intensity',fire/10);
 const sparks=Array.from({length:fire?7+fire:0},(_,i)=>
  '<i style="left:'+((i*41+3)%100)+'%;--rise:-'+(16+(i*17)%35+fire*1.5)+'px;animation-delay:-'+i*.178+'s"></i>').join('');
 card.innerHTML='<div class="ko"><span>Match K.O.<strong style="font-size:'+(total>=1000?35:total>=100?46:56)+'px">'+total+'</strong></span>'+
  '<div>'+phase()+'<small>'+streak+' this life</small></div><i class="flare" aria-hidden="true"></i></div>'+
  '<div class="meter" role="meter" aria-label="Heat" aria-valuetext="'+streak+' this life, '+phase()+'" aria-valuenow="'+len+'" aria-valuemin="0" aria-valuemax="100">'+
  '<b style="width:'+len+'%">'+(fire?flameLayer(fire):'')+sparks+'</b></div>';
}
function messageBadges(){
 const unread=notices.filter(n=>!n.read&&!n.dismissed);
 const count=unread.length;
 const label='Messages'+(count?', '+count+' unread':'');
 const badge=el('messageBadge');
 badge.hidden=!count;
 badge.textContent=count?String(count):'';
 badge.parentNode.setAttribute('aria-label',label);
 el('alerts').setAttribute('aria-label',label);
 for(const bubble of el('alerts').querySelectorAll('.messageCount'))bubble.textContent=badge.textContent;
 for(const row of document.querySelectorAll('#inbox [data-kind]')){
  const {kind,cell}=row.dataset;
  const pending=unread.filter(n=>n.kind===kind&&(cell===undefined||n.entry.cell===Number(cell))).length;
  row.classList.toggle('unread',!!pending);
  row.dataset.unread=String(pending);
  const name=row.querySelector('b').textContent;
  row.setAttribute('aria-label',name+(pending?', '+pending+' unread':''));
 }
}
function cardText(n){
 const m=n.entry;
 if(n.kind==='team')return {name:m.from,text:m.text,icon:'messages'};
 if(!m.kind)return {name:m.name+' ♥',text:m.text,portrait:m,tag:m.deaths===0?'Flawless':'Sweetheart'};
 const p=pocket.read(m);
 const text=m.kind==='hello'?'Tap to choose my portrait':m.kind==='welcome'?'My first selfie for you!':m.kind==='match'?'About that Match app…':'Stats date?';
 return {name:p.name+' ♥',portrait:p,text,tag:m.kind==='hello'?'Welcome':'Sweetheart'};
}
function alertCard(n,first){
 const {kind,id,entry}=n;
 const {name,text,icon,portrait,tag}=cardText(n);
 const guide=entry.kind,hello=guide==='hello';
 const node=document.createElement('div');
 node.className='alert unread'+(hello?' welcome':'');
 node.dataset.kind=kind;
 if(first)node.id=guide?'tipNote':'partnerNote';
 const dismissLabel=guide?'Dismiss private text':kind==='partner'?'Dismiss partner notification':'Dismiss '+name;
 node.innerHTML='<button data-message="'+id+'"'+(first?' id="'+(guide?'readTip':'partnerAlert')+'"':'')+'>'+
   (portrait?romance.portrait(portrait):'<i class="noteIcon">'+symbol(icon,25)+'</i>')+
   '<i class="messageCount" aria-hidden="true">'+el('messageBadge').textContent+'</i>'+
   '<span><b><span>'+esc(name)+'</span><time>'+clock(entry.time)+'</time></b>'+
   '<span class="msg">'+esc(text)+'</span></span></button>'+
   '<button class="dismiss" '+(first&&guide?'id="hideTip" ':'')+'aria-label="'+esc(dismissLabel)+'">'+symbol('cross',16)+'</button>';
 const row=node.firstChild;
 row.setAttribute('aria-label',(n.read?'Read':'Unread')+', '+name+', '+(tag?tag+', ':'')+text);
 if(n.fresh&&!n.read&&!reducedMotion()&&mode!=='off'&&!app&&!isLibrary()){
  node.classList.add('arrival');
  for(const event of ['animationcancel','animationend'])node.addEventListener(event,()=>node.classList.remove('arrival'),{once:true});
 }
 n.fresh=false;
 function dismiss(){
  if(!node.isConnected||node.hidden||app||activeDemo||mode==='off')return;
  const focused=node.contains(document.activeElement);
  n.dismissed=true;
  if(guide)pocket.saveGuide(n,true);
  notifications();
  if(mode!=='open')return;
  if(focused)el('alerts').querySelector('button')?.focus({preventScroll:true});
  toast('Dismissed · Undo');
  const banner=el('banner');
  banner.classList.add('undo');
  banner.removeAttribute('role');
  banner.tabIndex=0;
  banner.onclick=()=>{
   n.dismissed=false;
   if(guide&&notices.includes(n))pocket.saveGuide(n);
   notifications();
   banner.hidden=true;
   banner.onclick=null;
   el('alerts').querySelector('button')?.focus({preventScroll:true});
  };
 }
 node.lastChild.onclick=dismiss;
 let x=null,y,d=0,pressMode,dragged=false;
 row.onpointerdown=e=>{
  if(e.button||!e.isPrimary)return;
  x=e.clientX;y=e.clientY;d=0;pressMode=mode;dragged=false;
  row.setPointerCapture(e.pointerId);
 };
 row.onpointermove=e=>{
  if(x===null||!row.hasPointerCapture(e.pointerId))return;
  d=e.clientX-x;
  if(Math.hypot(d,e.clientY-y)>=6)dragged=true;
  if(!reducedMotion())node.style.transform='translateX('+Math.min(d,32)+'px)';
 };
 row.onpointercancel=row.onlostpointercapture=()=>{x=null;node.style.transform=''};
 row.onpointerup=e=>{
  if(x===null)return;
  d=e.clientX-x;
  x=null;node.style.transform='';
  if(Math.hypot(d,e.clientY-y)>=6)dragged=true;
  if(pressMode!==mode||Math.abs(d)<=Math.abs(e.clientY-y))return;
  if(d< -node.getBoundingClientRect().width*.2)dismiss();
  if(d>node.getBoundingClientRect().width*.2)flipPreview();
 };
 row.onkeydown=e=>{
  if(['ArrowRight','ArrowLeft'].includes(e.key)){
   e.preventDefault();flipPreview();
  }
 };
 row.onclick=e=>{
  if(!node.isConnected||node.hidden||app||activeDemo||mode==='off'||e.detail&&(dragged||pressMode!==mode))return;
  if(mode==='dock')change('open');
  if(kind==='partner'){romance.open(entry);return}
  openApp('messages',null,false);
  openTeam();el('returnTeam').focus({preventScroll:true});
 };
 return node;
}
function flipPreview(){
 const list=el('alerts');
 if(list.children.length!==2)return;
 list.firstChild.hidden=true;
 list.lastChild.hidden=false;
 list.prepend(list.lastChild);
 list.querySelector('[data-message]').focus({preventScroll:true});
}
function notifications(){
 messageBadges();
 const active=notices.filter(n=>!n.read&&!n.dismissed).slice(-2).reverse();
 const list=el('alerts'),signature=active.map(n=>n.id+'-'+n.read).join('/');
 list.hidden=!active.length||!!app||mode==='off';
 if(signature===list.dataset.signature)return;
 const focused=list.contains(document.activeElement)?document.activeElement:null;
 // Keep a selected preview in front until a new message arrives.
 const newest=active[0]?.id,front=list.firstChild?.firstChild?.dataset?.message;
 if(active.length===2&&list.dataset.newest===String(newest)&&front===String(active[1].id))active.reverse();
 list.dataset.newest=String(newest);
 list.dataset.signature=signature;
 if(!active.length){
  list.replaceChildren();
  if(focused&&!app)(mode==='dock'?el('fit'):el('dock').querySelector('[data-app=messages]')).focus({preventScroll:true});
  return;
 }
 const partner=active.find(n=>n.kind==='partner'&&!n.entry.kind);
 const guide=active.find(n=>n.entry.kind);
 list.replaceChildren(...active.map((n,index)=>{
  const card=alertCard(n,n===partner||n===guide);
  card.hidden=index>0;
  if(index)card.classList.remove('arrival');
  if(active.length>1)card.firstChild.setAttribute('aria-description','Swipe right or use the arrow keys to switch messages. Swipe left to dismiss.');
  return card;
 }));
 // Older entries can surface on dismissal, without replaying a new arrival.
 for(const n of notices)n.fresh=false;
 if(focused){
  const id=focused.parentNode?.querySelector('[data-message]')?.dataset.message;
  const row=list.querySelector('[data-message="'+id+'"]');
  const restore=row&&focused.classList.contains('dismiss')?row.nextSibling:row;
  (restore&&!restore.closest('[hidden]')?restore:list.querySelector('button')).focus({preventScroll:true});
 }
}
function updateHome(){
 el('server').title=region+' · '+realm+' · Set region and realm type';
 clockTick();heat();notifications();
}
function setup(){
 el('home').innerHTML='<section id="musicWidget" aria-label="SpotiFight"></section><button id="heat" data-app="stats"></button><nav id="apps" aria-label="Applications">'+
 ['stats','reputation','match','contacts','photos','clock','media','settings'].map(tile).join('')+'</nav>';
 el('heat').style.setProperty('--ridge','url("'+cityArt('Phone/Ridge')+'")');
 pickupPreview.init();
 musicWidget();
 el('dock').innerHTML=['call','messages','map','camera'].map(tile).join('');
 el('dock').querySelector('[data-app=messages]').insertAdjacentHTML('beforeend','<b id="messageBadge" class="messageCount" hidden></b>');
 el('bars').innerHTML='<svg width="79" height="16" viewBox="0 0 79 16" fill="currentColor" aria-hidden="true"><g class="cellLost"><circle cx="10" cy="8" r="8" fill="#35172f"/><path fill="none" stroke="#fff" stroke-width="1.5" d="M5 10v1m3-3v3m4-6v4m3-5v4"/><path stroke="#ff6374" stroke-width="2" stroke-linecap="round" d="M5 3l10 10"/></g><path class="cellBars" d="M1 14V10h3v4zm5 0V8h3v6zm5 0V5h3v9zm5 0V2h3v12z"/><path d="M25 6Q34-2 43 6L41 8Q34 2 27 8ZM28 9Q34 4 40 9L38 11Q34 8 30 11ZM31 12Q34 9 37 12L34 15Z"/><rect x="50" y="2" width="24" height="12" rx="3" fill="none" stroke="currentColor"/><rect x="52" y="4" width="18" height="8" rx="1"/><path d="M76 6v4q4-2 0-4"/></svg>';
 const stopMusic=el('stopMusic');
 stopMusic.onclick=()=>musicPlayer.stop();
 musicPlayer.subscribe(s=>{
  const active=s.playing||s.loading||s.paused||s.waiting;
  if(stopMusic.hidden===active)stopMusic.hidden=!active;
 });
 el('back').innerHTML=symbol('back');
 volumeKeys();el('power').innerHTML=symbol('power',15);
 glass.onclick=e=>{const b=e.target.closest('button[data-app]');if(b&&glass.contains(b))openApp(b.dataset.app)};
 el('page').onclick=e=>{if(app==='media'&&e.target===el('page'))openApp('')};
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
  const match=input.value.trim().toLowerCase().match(/^\/(?:ipeel|pingfist)(?:ui)?(?:\s+(\w+))?$/);
  const command=match?.[1];
  // Trends and the full tablet are bookmarks, not game slash commands.
  const shortcut=Object.hasOwn(appRoutes,command)?command:!['trends','tablet'].includes(command)&&linkedApp('#'+command);
  if(command==='whatsnew'){input.value='';change('open');openUpdates(el('gesture'));return}
  if(!match||(command&&command!=='phone'&&!shortcut)){input.select();return}
  input.value='';
  if(shortcut){change('open');openApp(shortcut)}
  else powerOn();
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
 el('fit').addEventListener('click',e=>{
  if(mode!=='dock'||e.target.closest('.side,#head,#alerts,#picks,#musicWidget'))return;
  e.stopPropagation();change('open');
 },true);
 window.addEventListener('keydown',e=>{
  if(e.key==='Escape'&&!e.defaultPrevented&&mode==='open'&&app&&!document.querySelector('dialog[open]'))back(e);
 });
 applyTheme();updateHome();route();layout();
 setInterval(()=>{clockTick();pocket.check()},1000);
}
function change(next){
 endDemo();
 if(next==='off')pickupPreview.cancel();
 kudos.hide();
 if(mode==='open')openApp('',null,false);
 mode=next;el('stage').dataset.mode=mode;
 el('fit').hidden=mode==='off';el('off').hidden=mode!=='off';
 glass.inert=mode==='off';
 for(const id of ['dock','gesture'])el(id).inert=mode!=='open';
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
function syncSignal(){
 const signal=hasSignal(),bars=el('bars');
 // The network display is independent of the battleground call gate.
 // Only the explicit outage preview should cross out the signal bars.
 bars.classList.toggle('noSignal',noSignal);
 bars.setAttribute('role','img');
 bars.setAttribute('aria-label',noSignal?'No signal':'Full signal');
 el('noSignal').checked=noSignal;
 el('noSignal').disabled=ended||town;
 el('callHint').hidden=!signal;
 el('signalHint').hidden=signal;
 el('signalHint').textContent=town?'Set Party size to 2 or more, then open Call to try the 24 team shortcuts. Open Map for a taxi.':ended?'Try Call a taxi, or choose New game to restore team calls.':'Try Call a taxi. Turn off Preview no signal to make team calls again.';
}
function syncMatch(){
 syncSignal();
 for(const id of ['ally','kill','boost','death','regen','berserk','flag','endMatch']){
  if(el(id))el(id).disabled=ended||town||((noSignal||map===3)&&['regen','berserk'].includes(id));
 }
 if(ended)el('endMatch').innerHTML=symbol('done',19)+'Final · '+total+' K.O.';
 syncTeam();
}
function paintStudioMark(){
 el('wordmark').innerHTML=nameCard(nameIndex)+'<b><strong id="phoneName">'+esc(brands[nameIndex][0])+'</strong> <span>/ Studio</span></b>';
 phone.dataset.edition=nameIndex===peelIndex?'gold':'study';
}
function panel(){
 el('context').innerHTML='<div class="eyebrow">'+symbol('signal',18)+' Tel&#39;Abim Mobile</div><h1>'+brands[nameIndex][0]+'</h1><p class="lead">'+deviceTitle(nameIndex)+'</p>'+
 choice('field','Location',[...maps,'Town · Azeroth'],[0,1,2,3,'town'],town?4:map)+duo(choice('team','Faction',['Alliance','Horde'],['A','H'],team==='H'?1:0),choice('group','Party size',['1 / 5','2 / 5','3 / 5','4 / 5','5 / 5'],[1,2,3,4,5],group-1))+
 (!town&&map===2?'<label class="held"><input id="flag" type="checkbox" '+(hasFlag?'checked':'')+'> Our team has the flag</label>':'')+
 '<label class="signalPreview">Preview no signal<input id="noSignal" type="checkbox" role="switch"></label>'+
 (town?'<label class="held"><input id="emptyTaxi" type="checkbox" '+(emptyTaxi?'checked':'')+'> No sample drivers</label>':'');
 el('guide').innerHTML=heading('01','Try both routes')+
 '<button data-demo="call">'+symbol('call')+'<span><b>Call</b>'+(town?'Team calls and taxis':'Choose an action first')+'</span>'+symbol('next',18)+'</button>'+
 '<button data-demo="map">'+symbol('map')+'<span><b>Map</b>'+(town?'Explore Azeroth':'Start with a location')+'</span>'+symbol('next',18)+'</button><p id="callHint">'+
 ['Report the enemy carrier at North tunnel. Protect sends immediately.','Try INC, Blacksmith, then 2-3. The last tap sends the call.','Try Midfield with and without the flag.','Try INC at Icewing Bunker. Use the list to find all 21 locations.'][map]+'</p><p id="signalHint" role="status" hidden></p>';
 if(nameIndex===peelIndex){
  el('guide').insertAdjacentHTML('beforeend','<button id="showUpdates">'+symbol('news',20)+'What&#39;s new</button><div class="deviceTours"><button id="runIntro">Power on</button><button id="flipPhone">View back</button><button id="unlockPhone">Peel to unlock</button></div>');
  el('showUpdates').onclick=e=>openUpdates(e.currentTarget);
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
 '<div class="mediaLinks"><a href="#kektok">'+symbol('wartalk',20)+'KekTok</a><a href="#spotifight">'+symbol('music',24)+'SpotiFight</a>'+
 '<a href="#world">'+symbol('map',20)+'Town map</a><a href="#pickups">'+symbol('regen',20)+'Buff alerts</a>'+
 '<a href="#radio">'+symbol('radio',20)+'Guard Radio</a><a href="#news">'+symbol('news',20)+'Daily Crit</a>'+
 '<a href="#trends">'+symbol('stats',20)+'PvP trends</a><a href="#tablet">'+symbol('regalia',20)+'Full report</a></div>'+
 choice('statsSample','PvP Stats sample',['Playing · 6 this session','Login · no games today','Login · shorter Forever record'],['active','login','short'],['active','login','short'].indexOf(statsSample))+
 heading('03','Match region')+duo(choice('region','Region',['NA','EU'],['NA','EU'],region==='NA'?0:1),choice('realm','Realm type',['PvP','PvE','RP-PvP'],['PvP','PvE','RP-PvP'],['PvP','PvE','RP-PvP'].indexOf(realm)))+
 choice('sampleApps','Sample add-ons',['12','24','27'],[12,24,27],[12,24,27].indexOf(sampleApps))+
 '<p>Tap a message above the phone to read it. Swipe right to switch or left to dismiss. The side keys adjust music. Swipe left on Home for add-ons.</p>'+duo(button('sleep','moon','Dock phone'),button('reset','restart','New game'))+'<p>Hold power for 3 seconds to close.</p>';
 pocket.panel();
 syncPower();syncMatch();
 const refresh=()=>{if(mode==='open')openApp('',null,false);updateHome();panel()};
 el('sampleApps').onchange=e=>{sampleApps=+e.target.value;refreshPages()};
 el('statsSample').onchange=e=>{
  setStatsSample(e.target.value);
  if(mode!=='open')change('open');
  openApp('stats');
 };
 el('field').onchange=e=>{selectField(e.target.value);refresh()};
 if(el('emptyTaxi'))el('emptyTaxi').onchange=e=>{emptyTaxi=e.target.checked;refresh()};
 for(const link of el('lab').querySelectorAll('.mediaLinks a'))link.onclick=e=>{
  if(location.hash.toLowerCase()===link.hash&&!e.button&&!e.ctrlKey&&!e.shiftKey&&!e.altKey&&!e.metaKey){
   e.preventDefault();
   if(link.hash==='#tablet'&&el('ptMini'))el('ptMini').click();
   else route();
  }
 };
 el('noSignal').onchange=e=>{
  noSignal=e.target.checked;
  if(noSignal)pickupPreview.cancel();
  syncMatch();
  // Drop a pending location or count on either transition. Do not post a result.
  if(mode==='open'&&(!app||app==='call'||app==='map')){
   const narrow=matchMedia('(max-width:700px)').matches;
   openApp('call',null,narrow);
   if(narrow)el('stage').scrollIntoView({block:'center',behavior:'instant'});
  }
 };
 el('team').onchange=e=>{team=e.target.value;selectField(town?'town':map);refresh()};
 if(el('flag'))el('flag').onchange=e=>{hasFlag=e.target.checked;refresh()};
 el('group').onchange=e=>{group=+e.target.value;refresh()};
 el('realm').onchange=e=>{realm=e.target.value;refresh()};
 el('region').onchange=e=>{region=e.target.value;refresh()};
 el('ally').onclick=()=>{
  if(ended)return;
  const i=chat.length%2;
  receive(i?'Vesper':'Kael',reports[map][i?0:1]);updateHome();
  if(app==='messages')paintThread(true);
  else if(app){
   toast(chat.at(-1).from+' · '+chat.at(-1).text);
   const banner=el('banner');
   banner.removeAttribute('role');banner.tabIndex=0;
   banner.onclick=()=>{openApp('messages',null,false);openTeam();el('returnTeam').focus({preventScroll:true})};
  }
 };
 el('sleep').onclick=()=>change(mode==='open'?'dock':'open');
 el('reset').onclick=()=>{selectField(map);refresh()};
 el('endMatch').onclick=()=>{
  if(ended)return;
  ended=true;noSignal=false;pickupPreview.cancel();kudos.hide();
  if(app==='call')openApp('call',null,false);
  romance.finish(total,maps[map],deaths);
  syncMatch();updateHome();
 };
 const progress=n=>{
  if(ended)return;
  for(let i=0;i<n;i++){total++;streak++;kudos.gain(total,i<n-1)}
  heat();notifications();
 };
 el('kill').onclick=()=>progress(1);
 el('boost').onclick=()=>progress(([3,5,10].find(x=>x>streak)??(streak+1))-streak);
 el('death').onclick=()=>{if(ended)return;if(deaths!==undefined)deaths++;streak=0;heat()};
 for(const k of ['regen','berserk'])el(k).onclick=()=>pickupPreview.observe(k);
}
function selectField(value){
 pickupPreview.cancel();
 town=value==='town';
 if(town){
  total=streak=0;
  ended=noSignal=hasFlag=false;
  notices=notices.filter(n=>n.kind==='partner');
 }else{
  emptyTaxi=false;
  map=Number(value);
  reset();
 }
}
function route(){
 endDemo();
 const tab=['#names-world','#names-pvp','#names-ipeel'].includes(location.hash)?'names':['names','archive','direction','build'].includes(location.hash.slice(1))?location.hash.slice(1):'home';
 document.querySelectorAll('#mast nav a').forEach(a=>a.setAttribute('aria-current',a.hash==='#'+tab?'page':'false'));
 const context=el('context'),guide=el('guide'),lab=el('lab');
 const intro=location.hash==='#ipeel';
 const shortcut=linkedApp(location.hash);
 const pickups=location.hash==='#pickups';
 const updates=['#updates','#whatsnew'].includes(location.hash.toLowerCase());
 if(tab==='build'||intro||updates||shortcut||!location.hash||location.hash==='#home'||pickups)nameIndex=peelIndex;
 el('launcher').innerHTML=nameCard(nameIndex);
 paintStudioMark();
 el('studio').dataset.tab=tab;
 if(tab==='home'){
  if(shortcut==='map'){
   if(location.hash.toLowerCase()==='#world')selectField('town');
   else if(town||ended||noSignal)selectField(map);
  }
  if(pickups)selectField(0);
  panel();
  if(updates){
   if(mode!=='open')change('open');
   history.replaceState(null,'','#home');openUpdates(el('showUpdates'));
  }else if(pickups){
   change('open');
   pickupPreview.observe('regen',13);
   pickupPreview.observe('berserk',18);
   if(matchMedia('(max-width:700px)').matches)el('stage').scrollIntoView({block:'center',behavior:'instant'});
  }else if(shortcut){
   if(mode!=='open')change('open');
   openApp(shortcut);
   if(location.hash.toLowerCase()==='#tablet')el('openTablet')?.click();
   if(matchMedia('(max-width:700px)').matches)el('stage').scrollIntoView({block:'center',behavior:'instant'});
  }else if(location.hash==='#home'&&app){
   change('open');
  }else if(intro){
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
   '<h3>Kept</h3><p>Personal pickup estimates sit beside the phone. Music keys sit on the left. Unread messages appear above Home.</p><h3>Retired here</h3><p>Nearby pressure, the portrait, Focus, heading, automatic invites and the extra send step.</p>';
  lab.innerHTML=archive?heading('01','Earlier field guide')+'<p>The original canvas, maps and queue dashboard are preserved for comparison.</p><a href="../index.html#AB" class="jump">Original storyboard '+symbol('next',18)+'</a>':
   heading('01','Playable here')+'<p>Compare Call and Map in Messages. Start a new game for a clean score. Try eleven K.O.s without a death, then end the match to see a private reply. Swipe left on Home for add-ons.</p><a href="#apps" class="jump">'+symbol('media',24)+'Open Apps</a>'+heading('02','Requires Forever')+'<p>Real chat, invitations, screenshots, add-on actions and combat events need the game. The browser only plays bundled tracks. Your imports and WoW volume stay private.</p>';
  if(!archive)guide.innerHTML+='<h3>Tel&#39;Abim Mobile</h3><p>The gold case carries a Tel&#39;Abim banana with a single curved cut in its peel. Choose a portrait and personality in Settings to meet a fictional partner by private text.</p><a href="#ipeel">Replay startup '+symbol('next',17)+'</a><a href="#build">Explore the build plan '+symbol('next',17)+'</a><a href="#names-world">Revisit the names '+symbol('next',17)+'</a>';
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
for(const link of document.querySelectorAll('#mast a[href="#home"]')){
 link.onclick=e=>{
  if(e.button||e.ctrlKey||e.shiftKey||e.altKey||e.metaKey)return;
  if(mode!=='open'||app||isLibrary())change('open');
 };
}
window.addEventListener('hashchange',route);
setup();
phoneSounds.init();
initTimepiece();
// A plain entry plays a short cold start. Direct links bypass it. Never gate a wake or a live alert.
if(!location.hash&&showStartup&&!reducedMotion()&&!document.querySelector('dialog[open]'))previewDevice('boot',el('gesture'),false,peelLock);
