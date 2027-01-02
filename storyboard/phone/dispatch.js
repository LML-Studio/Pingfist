// Local samples only. Map and Taxi share destinations, integer copper fares and
// a 15-second search window. No chat, network, geolocation or saved data.
const taxiDemo=(()=>{
 let retryAt=0,sharedOffers=true,preload=true,scheduled=false,earlyRide,food;
 const duration=15000;
 const obscured=()=>document.hidden||el('devicePreview')||document.querySelector('dialog[open]');
 // First town entry represents entering the world in this local rehearsal.
 // A foreground lookup supersedes its scheduled check. Neither publishes an offer.
 function login(){
  if(scheduled||!town)return;
  scheduled=true;
  const ready=()=>town&&preload&&mode!=='off'&&!obscured();
  setTimeout(()=>{
   if(!ready()||retryAt||app==='taxi'||app==='map')return;
   earlyRide={team,empty:emptyTaxi,list:catalogue(team,emptyTaxi)};
   retryAt=Date.now()+duration;
  },5000);
  setTimeout(()=>{
   if(ready()&&!food&&app!=='doughdash')kitchens(team,true);
  },7000);
 }
 queueMicrotask(login);
 window.addEventListener('hashchange',()=>queueMicrotask(login));
 document.addEventListener('change',event=>{if(event.target.id==='field')login()});
 function rides(team,empty){
  if(town&&earlyRide?.team===team&&earlyRide.empty===empty&&retryAt>Date.now()){
   earlyRide.list.refresh();
   return earlyRide.list;
  }
  return catalogue(team,empty);
 }
 function kitchens(team,early=false){
  if(town&&food?.team===team&&Date.now()<food.retryAt)return food;
  const {origin,stops}=catalogue(team);
  const list=[
   {name:'Elowen',zone:origin,route:'Local only',fee:3500,stock:[[4,2],[3,2]]},
   {name:'Pip',zone:stops[0].name,route:'Any zone',fee:2500,stock:[[3,2],[4,1]]},
   {name:'Elowen',zone:origin,route:'Ask about travel',fee:2000,shared:true,stock:[[2],[2]]},
   {name:'Mallow',zone:'Booty Bay',route:'Ask about travel',fee:5000,shared:true,stock:[[2],[3]]}
  ];
  const result={origin,list,team,early,retryAt:town?Date.now()+60000:0};
  if(town)food=result;
  return result;
 }
 function catalogue(team,empty=false){
  const horde=team==='H';
  const stops=empty?[]:[horde?'Undercity':'Stormwind City','Booty Bay','Blackrock Mountain'].map(name=>({name}));
  // Simulate two independent lists. A direct fare wins over a duplicate,
  // even when the other listing is cheaper. Keep the backup on withdrawal.
  const direct=[['Theron',0,20000],['Vexa',2,30000]];
  const shared=[['Theron',0,18000,1],['Nessa',0,25000,1],['Fenn',1,15000],['Corvin',2,35000,2]];
  const listings=[...direct,...shared].map(([driver,stop,fare,ahead=0],i)=>({driver,stop,fare,ahead,shared:i>=direct.length}));
  function refresh(){
   const visible=new Set();
   for(const stop of stops)stop.offers=[];
   for(const offer of listings){
    if((offer.shared&&!sharedOffers)||visible.has(offer.driver)||!stops[offer.stop])continue;
    visible.add(offer.driver);
    stops[offer.stop].offers.push(offer);
   }
   for(const stop of stops)stop.offers.sort((a,b)=>Number(!!a.ahead)-Number(!!b.ahead)||a.fare-b.fare);
  }
  function update(offer,withdraw){
   const i=listings.indexOf(offer);
   if(i<0)return;
   if(withdraw)listings.splice(i,1);
   else listings[i]={...offer,fare:offer.fare+5000};
   refresh();
  }
  refresh();
  return {origin:horde?'Orgrimmar':'Ironforge',stops,update,refresh};
 }
 function coins(n){
  return [Math.floor(n/10000),Math.floor(n/100)%100,n%100].map((v,i)=>v?v+'gsc'[i]:'').filter(Boolean).join(' ');
 }
 function discover(root,paint,restore,catalogue){
  const early=earlyRide?.list===catalogue&&retryAt>Date.now();
  let timer,disposed=false,state=restore==='done'||early?'done':'stopped';
  if(early)root.dataset.preloaded='rides';
  const remaining=()=>Math.max(0,Math.ceil((retryAt-Date.now())/1000));
  function update(){
   clearTimeout(timer);
   const left=remaining();
   if(state==='active'&&(obscured()||disposed))state='stopped';
   if(state==='active'&&!left)state='done';
   root.dataset.scan=state;
   if(disposed)return;
   paint(state,left);
   if(left&&!obscured())timer=setTimeout(update,Math.min(1000,retryAt-Date.now()));
  }
  function start(){
   if(!disposed&&!remaining()&&!obscured()){
    earlyRide=null;
    delete root.dataset.preloaded;
    retryAt=Date.now()+duration;
    state='active';
   }
   update();
  }
  function stop(){if(state==='active')state='stopped';update()}
  const cover=new MutationObserver(update);
  cover.observe(glass,{childList:true});
  cover.observe(document.body,{subtree:true,attributes:true,attributeFilter:['open']});
  document.addEventListener('visibilitychange',update);
  window.addEventListener('pagehide',stop);
  root.dispose=()=>{
   disposed=true;
   cover.disconnect();
   document.removeEventListener('visibilitychange',update);
   window.removeEventListener('pagehide',stop);
   stop();
  };
  if(restore)update();else start();
  return {toggle:()=>state==='active'?stop():start(),stop,update};
 }
 // This preference belongs to this tab only. Both demos start with shared offers.
 return {rides,kitchens,coins,discover,get shared(){return sharedOffers},toggle(){sharedOffers=!sharedOffers},
  get preload(){return preload},togglePreload(){preload=!preload}};
})();

function dispatchView(key,team,returnToCall,fromMap){
 const root=document.createElement('section');
 root.className='dispatch';
 root.setAttribute('aria-label',appLabels[key]+' demo');
 const header=(icon,title,line)=>`<header>${symbol(icon,68)}<div><h2>${title}</h2><span>${line}</span></div></header>`;
 const action=(name,label,kind='')=>`<button type="button" data-dx="${name}" class="${kind}">${label}</button>`;
 const sample=text=>`<p class="dxSample">${text}</p>`;
 const get=name=>root.querySelector(`[data-dx="${name}"]`);
 const focus=name=>get(name)?.focus({preventScroll:true});
 const network=()=>`<button type="button" data-dx="shared" class="dxNetwork" aria-pressed="${taxiDemo.shared}">Shared offers (Taxi + food)<b>${taxiDemo.shared?'On':'Off'}</b></button>`;
 if(key==='doughdash')return kitchenDemo(root,{team,action,sample,network,get});
 const returning=fromMap?.returning;
 const catalogue=fromMap?.catalogue||taxiDemo.rides(team,emptyTaxi);
 if(returning){fromMap=returning.fromMap;returnToCall=returning.returnToCall}
 const {origin,stops}=catalogue,{coins}=taxiDemo;
 const backTo=fromMap?'Map':returnToCall?'Call':'Apps';
 const login=()=>'<button type="button" data-dx="preload" class="dxNetwork" aria-pressed="'+taxiDemo.preload+'">Check rides and mages at login<b>'+(taxiDemo.preload?'On':'Off')+'</b></button>';

 const min=5000,max=99999999;
 function parseFare(value){
  const s=value.toLowerCase().replace(/\s/g,'').replace(',','.');
  if(/^\d+(?:\.\d{1,4})?$/.test(s))return Math.round(Number(s)*10000);
  if(!/^(?:\d{1,8}[gsc])+$/.test(s))return;
  const amount={};
  for(const [,digits,unit] of s.matchAll(/(\d+)([gsc])/g)){
   if(Object.hasOwn(amount,unit))return;
   amount[unit]=Number(digits);
  }
  return (amount.g||0)*10000+(amount.s||0)*100+(amount.c||0);
 }
 let view='roles',stop,offer,price=20000,quote,booked='',live=false,paused=false,discovery;
 const active=()=>stop.offers.find(item=>item.driver===offer.driver);
 const count=()=>stops.reduce((n,s)=>n+s.offers.length,0);
 const point=stops[fromMap?.destination];
 const start=!fromMap||fromMap.destination==='roles'?'roles':!point?.offers.length?'rides':
  fromMap.routes?'routes':point.offers.length===1?'quote':'offers';
 const mapExit=()=>fromMap&&(view==='roles'||start!=='roles'&&view==='rides'||stop===point&&(
  view==='offers'&&start==='offers'||view==='routes'&&start==='routes'||start==='quote'&&['quote','changed'].includes(view)));
 const scanLabel=()=>town?'<span class="dxSearch"></span>':'';
 const mapLink=()=>town&&!booked&&!live?action('map',symbol('map',38)+'<span><strong>Map</strong>See driver locations</span>'+symbol('next',22),'dxMap'):'';
 const listing=()=>live?(paused?'Paused':'Live in demo')+' · '+coins(price):'Detected location · Off duty';
 const service=o=>o.ahead?'Busy · '+o.ahead+' ahead':'Open · No queue';
 const ticket=()=>`<div class="dxTicket"><div><span>From ${origin}</span><strong>${stop.name}</strong>Summon with ${offer.driver}</div><b>${coins(offer.fare)}</b></div>`;
 const simulation=(title,buttons)=>'<div class="dxDemo"><span>'+title+'</span>'+buttons+'</div>';
 const station=()=>header('taxi',origin,listing());
 const row=(id,name,detail,amount)=>action(id,`<span><strong>${name}</strong>${detail}</span><b>${amount}</b>${symbol('next',20)}`,'dxRow');
 const role=(id,icon,title,detail)=>action(id,`${symbol(icon,142)}<strong>${title}</strong><span>${detail}</span>`,'dxRole');
 function tabs(){
  if(['roles','quote','changed','confirm','request','routes'].includes(view))return '';
  const active=view==='info'?'info':view==='live'||view==='drive'?'drive':'rides';
  const more='<svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true" fill="currentColor"><circle cx="4" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="20" cy="12" r="2"/></svg>';
  const tab=(id,icon,label)=>`<button data-dx="${id}" aria-pressed="${id===active}">${icon}${label}</button>`;
  return '<nav aria-label="Taxi">'+tab('rides',symbol('map',26),'Rides')+tab('drive',symbol('taxi',26),'Drive')+tab('info',more,'More')+'</nav>';
 }
 const pages={
  roles:()=>role('rides','map','Need a ride?',booked?'Track · '+stop.name:scanLabel()||'Browse destinations and fares')+
   mapLink()+role('drive','taxi','Offer a ride',live?listing():'Set a fare for your location'),
  rides:()=>header('map','Where to?',scanLabel()||'From '+origin)+
   (town?action('find','Find drivers','dxPrimary')+mapLink():'')+'<h3>Available destinations</h3>'+
   stops.map(({name,offers},i)=>{
    if(!offers.length)return '';
    const many=offers.length>1;
    const available=offers.filter(o=>!o.ahead).length;
    return row('stop'+i,name,many?offers.length+' drivers · '+available+' open':offers[0].driver+' · '+(available?'Open':'Busy'),
     (many?'From ':'')+coins(offers[0].fare));
   }).join('')+sample(count()?'Sample offers. Choose a destination to compare fares.':'No drivers in this sample. Return Home to change the scenario.'),
  offers:()=>header('map',stop.name,'From '+origin)+'<h3>Choose a driver</h3>'+
   stop.offers.map((o,i)=>row('offer'+i,o.driver,service(o),coins(o.fare))).join('')+
   sample('Select a sample driver to review the fare.'),
  routes:()=>header('map','Summon stops','From '+origin)+row('compare',stop.name,stop.offers.length+' listed · '+service(stop.offers[0]),coins(stop.offers[0].fare))+
   action('trace','Trace a direct line','dxPrimary')+sample('A straight line between sample locations. It does not describe a flight path or live traffic.')+
   action('cancel','Back'),
  quote:()=>'<h2>Review your ride</h2>'+ticket()+
   '<p class="dxService">'+service(offer)+(offer.stop===2?' · PvP at destination':'')+'</p>'+
   sample('Demo only. No request, invite or payment will be sent.'+
    (offer.shared?' In game, this service may use credit, end a bounty or change groups.':''))+
   action('book','Request summon for '+coins(offer.fare),'dxPrimary')+
   (town?action('routes','Compare routes'):'')+action('cancel','Cancel')+
   simulation('Simulate a driver update',action('change','Raise by 50s')+action('withdraw','Withdraw offer')),
  request:()=>'<h2>Confirm mock ride</h2>'+ticket()+sample('Request this sample summon? No player, group or balance will be affected.')+
   action('confirmRide','Confirm','dxPrimary')+action('cancel','Cancel')+
   simulation('Simulate a driver update',action('change','Raise by 50s')+action('withdraw','Withdraw offer')),
  changed:()=>'<h2 role="status">'+(active()?'Fare changed':'Offer withdrawn')+'</h2>'+ticket()+
   sample('This quote is no longer valid. No request was sent.')+
   (active()?action('review','Review new fare · '+coins(active().fare),'dxPrimary'):'')+
   action('cancel',mapExit()?'Back to Map':stop.offers.length?'Compare drivers':'Other destinations'),
  ride:()=>'<h2 role="status">'+({waiting:'Mock ride booked',accepted:'Ride accepted',arrived:'Arrived',declined:'Ride declined'})[booked]+'</h2>'+ticket()+
   sample(({waiting:'Waiting for a reply.',accepted:'Wait for the summon.',arrived:'You reached your stop.',declined:'Choose another driver.'})[booked]+
    ' Demo only. No driver was contacted.')+
   action('endRide',booked==='arrived'?'End ride':booked==='declined'?'Dismiss':'Cancel ride')+
   (booked==='waiting'?simulation('Simulate a driver reply',action('accept','Accept')+action('decline','Decline')):
    booked==='accepted'?action('arrive','Simulate arrival','dxPrimary'):''),
  drive:()=>station()+
   `<div class="dxLabel"><label for="dxFare">Your fare</label>Type gold or coins</div>
    <div class="dxMeter">${action('less','- 50s')}
    <input id="dxFare" value="${coins(price)}" maxlength="18" autocomplete="off" spellcheck="false" aria-describedby="dxHelp">
    ${action('more','+ 50s')}</div><span id="dxHelp" role="status">For example, 2g 50s or 2.5</span>`+
   action('publish','Go live','dxPrimary')+sample('Demo only. Review your sample listing before you confirm.'),
  confirm:()=>'<h2>Review your offer</h2>'+header('taxi','Summon to '+origin,'Fare · '+coins(quote))+
   sample('Go live in this demo? Your location and fare stay on this page.')+
   action('confirm','Confirm','dxPrimary')+action('cancel','Cancel'),
  live:()=>station()+'<h2 role="status">Simulated listing</h2>'+
   sample('No listing was sent. Other players cannot see this offer.')+
   action('pause',paused?'Resume':'Pause')+action('endShift','End shift','dxPrimary'),
  info:()=>header('taxi','Taxi demo','Sample location · '+origin)+
   '<h3>Trip log</h3>'+(booked?ticket():sample('No active ride.'))+
   '<h3>Driver status</h3>'+sample(live?listing():'Off duty')+
   '<h3>Network</h3>'+network()+login()+sample('Sample offers only. No location or messages are shared.')
 };
 function draw(next,selected){
  view=next;
  root.dataset.view=view;
  appBack(view==='roles'||mapExit()?backTo:'');
  root.innerHTML=pages[view]()+tabs();
  if(discovery){
   if(booked||live)discovery.stop();
   else discovery.update();
  }
  if(root.isConnected)(get(selected)||root.querySelector('button'))?.focus({preventScroll:true});
 }
 root.goBack=()=>{
  if(mapExit()){
   openApp('map',fromMap);
   return true;
  }
  if(view==='roles'){
   returnToCall?.();
   return !!returnToCall;
  }
  if(view==='confirm')draw('drive','publish');
  else if(view==='request'||view==='routes')draw('quote','cancel');
  else if(view==='quote'||view==='changed'){
   if(stop.offers.length)draw('offers','offer'+Math.max(0,stop.offers.indexOf(active())));
   else draw('rides');
  }
  else if(view==='offers'&&start==='routes'&&stop===point&&stop.offers.length)draw('routes','compare');
  else if(view==='offers')draw('rides','stop'+stops.indexOf(stop));
  else draw('roles',view==='drive'||view==='live'?'drive':'rides');
  return true;
 };
 function edit(delta,review=false){
  const input=root.querySelector('#dxFare');
  const entered=parseFare(input.value);
  if(!(entered>=min&&entered<=max)){
   input.setAttribute('aria-invalid','true');
   root.querySelector('#dxHelp').textContent='Enter a fare from 50s to '+coins(max)+'.';
   input.focus({preventScroll:true});
   return;
  }
  if(review){quote=entered;draw('confirm','cancel');return}
  price=Math.max(min,Math.min(max,entered+delta));
  input.value=coins(price);
  input.removeAttribute('aria-invalid');
  root.querySelector('#dxHelp').textContent='Fare · '+coins(price);
 }
 root.onkeydown=e=>{
  if(e.target.id!=='dxFare')return;
  if(e.key==='Enter'){e.preventDefault();edit(0)}
  if(e.key==='Escape'){
   e.preventDefault();
   e.target.value=coins(price);
   edit(0);focus('publish');
  }
 };
 root.onclick=e=>{
  const button=e.target.closest('[data-dx]');
  if(!root.isConnected||!button||!root.contains(button))return;
  const id=button.dataset.dx;
  if(id==='rides'){
   if(live){toast('End your shift before booking a ride.');return}
   draw(booked?'ride':'rides');
  }else if(id==='drive'){
   if(booked){toast('Cancel your mock ride before offering one.');return}
   draw(live?'live':'drive');
  }else if(id==='info')draw('info','info');
  else if(id==='find')discovery?.toggle();
  else if(id==='preload'){taxiDemo.togglePreload();draw('info','preload')}
  else if(id==='map'||id==='trace'){
   if(!town||booked||live)return;
   const returning=!fromMap?{view:id==='trace'?'rides':view,returnToCall,price}:fromMap.source;
   openApp('map',{...fromMap,catalogue,scan:root.dataset.scan,count:stops.length,source:returning,
    trace:id==='trace'?stops.indexOf(stop):fromMap?.trace});
  }
  else if(id==='routes')draw('routes');
  else if(id==='compare')draw('offers');
  else if(id==='shared'){taxiDemo.toggle();catalogue.refresh();draw('info','shared')}
  else if(id.startsWith('stop')){
   stop=stops[Number(id.slice(4))];draw('offers');
  }else if(id.startsWith('offer')){
   offer=stop.offers[Number(id.slice(5))];draw('quote','cancel');
  }else if(id==='cancel')root.goBack();
  else if(id==='change'||id==='withdraw'){
   catalogue.update(offer,id==='withdraw');
   draw('changed','cancel');
  }
  else if(id==='review'&&active()){offer=active();draw('quote','cancel')}
  else if(id==='book'||id==='confirmRide'){
   if(active()!==offer){draw('changed','cancel');return}
   if(id==='book'){draw('request','cancel');return}
   booked='waiting';draw('ride');
  }
  else if((id==='accept'||id==='decline')&&booked==='waiting'){
   booked=id==='accept'?'accepted':'declined';draw('ride');
  }
  else if(id==='arrive'&&booked==='accepted'){booked='arrived';draw('ride')}
  else if(id==='endRide'){booked='';draw('roles','rides')}
  else if(id==='less'||id==='more')edit(id==='less'?-5000:5000);
  else if(id==='publish')edit(0,true);
  else if(id==='confirm'){price=quote;live=true;paused=false;draw('live')}
  else if(id==='pause'){paused=!paused;draw('live','pause')}
  else if(id==='endShift'){live=false;draw('drive','publish')}
 };
 if(point)stop=point;
 if(start==='quote')offer=stop.offers[0];
 if(returning)price=returning.price;
 draw(returning?.view||start);
 if(returning||start==='quote')queueMicrotask(()=>{if(root.isConnected)focus(returning?'map':'cancel')});
 if(town){
  discovery=taxiDemo.discover(root,(state,left)=>{
   const label=root.querySelector('.dxSearch');
   if(label)label.textContent=(state==='active'?'Searching · '+left+'s':root.dataset.preloaded?'Login check':state==='done'?'Complete':origin)+' · '+count()+(count()===1?' driver':' drivers');
   const find=get('find');
   if(find){
    find.disabled=state!=='active'&&!!left;
    find.textContent=state==='active'?'Stop search':left?'Find drivers in '+left+'s':'Find drivers';
   }
  },returning?.scan||fromMap?.scan,catalogue);
 }
 return root;
}

// One in-memory rehearsal. No browser storage, contacts, location or trade hooks.
function kitchenDemo(root,{team,action,sample,network,get}){
 const {coins}=taxiDemo;
 let search=taxiDemo.kitchens(team),timer,offset=0;
 const {origin}=search;
 if(search.early)root.dataset.preloaded='mages';
 root.dispose=()=>clearTimeout(timer);
 function offers(){
  // Direct menus come first so a second listing cannot replace the same mage.
  const seen=new Set();
  return search.list.filter(m=>{
   if((m.shared&&!taxiDemo.shared)||seen.has(m.name))return false;
   seen.add(m.name);
   return true;
  }).sort((a,b)=>Number(b.zone===origin)-Number(a.zone===origin)||a.fee-b.fee);
 }
 const kinds=['Water','Food'],images=['water','bread'];
 const stages=['Waiting for an answer','Preparing','On the way','Nearby','Ready to trade'];
 const banner=(title,detail)=>`<header style="background-image:url('${appArt.kitchen}')"><div><h2>${title}</h2>${detail}</div></header>`;
 const pair=(a,b)=>'<div class="dxPair">'+a+b+'</div>';
 const button=(name,label)=>action(name,label,'dxPrimary');
 let view,mage,pending,rankKind,rankFrom,order=null,lastOrder='',selection,quantities;
 function reset(next){
  mage=next;
  quantities=[0,0];
  selection=[0,0];
 }
 reset(null);
 const count=()=>quantities[0]+quantities[1];
 const stacks=()=>count()+(count()===1?' stack':' stacks');
 const rank=i=>7-selection[i];
 const stock=i=>mage.stock[i][selection[i]];
 const valid=()=>count()>0&&count()<=6&&offers().includes(mage)&&quantities.every((n,i)=>n<=stock(i));
 const menuLine=()=>kinds.map((kind,i)=>quantities[i]?quantities[i]*20+' × '+kind+' R'+rank(i):'').filter(Boolean).join(' · ');
 const details=()=>`<div class="dxReceipt"><strong>${mage.name} · ${coins(mage.fee)}</strong>${menuLine()}<hr>To ${origin} · ${mage.route}</div>`;
 const disclosure=()=>mage.shared?'In game, a shared order can send your zone, level and rest status, then share your position and change groups after acceptance.':'Live location off. Agree on a meeting point.';
 function menus(){
  const list=offers();
  return banner('DoughDash',origin+' · Level 60')+pair(button('find','Find mages'),action('options','Options'))+
   '<h3 role="status">'+(list.length?(search.early?'Login check · ':'Open kitchens · ')+list.length+(search.early?' kitchens':''):'No mages listed')+'</h3><div class="dxReceipt dxKitchens">'+
   list.map((m,i)=>action('mage'+i,
    '<span><strong>'+m.name+'</strong>'+m.zone+'</span><b>'+coins(m.fee)+'</b>'+
    '<small>Water R7 + Food R7 · '+m.route+'</small>','dxMage')).join('')+
   '</div>'+sample(list.length?'Choose a sample mage. No real orders or payments.':'Use Find mages to restore the sample kitchens.');
 }
 function cooldown(){
  clearTimeout(timer);
  const find=get('find');
  if(!find)return;
  const left=Math.max(0,Math.ceil((search.retryAt-Date.now())/1000));
  find.disabled=!!left;
  find.textContent=left?'Find mages · '+left+'s':'Find mages';
  if(left)timer=setTimeout(cooldown,1000);
 }
 function product(kind,i){
  const n=quantities[i],canAdd=count()<6&&n<stock(i);
  const step=(delta,label,enabled)=>`<button type="button" data-dx="${delta+i}" aria-label="${delta==='add'?'Add':'Remove'} one ${kind.toLowerCase()} stack" ${enabled?'':'disabled'}>${label}</button>`;
  const choose=mage.stock[i].length>1?`<button data-dx="rank${i}" aria-label="Choose rank for ${kind.toLowerCase()}">Choose rank ${symbol('next',15)}</button>`:'';
  return '<div class="dxProduct">'+symbol(images[i],39)+'<div><strong>Conjured '+kind+'</strong><br>'+
   'R'+rank(i)+' · Lv '+(55-selection[i]*10)+' · '+stock(i)+' ready'+choose+'</div>'+
   step('remove','−',n>0)+'<output aria-label="'+kind+' stacks">'+n+'</output>'+step('add','+',canAdd)+'</div>';
 }
 function browse(cart){
  if(!mage)return '<h2>Your cart is empty</h2>'+action('menus','Choose a mage');
  const fee=coins(mage.fee);
  const intro=cart?'<h3>Your cart · '+count()+' of 6 stacks</h3><p>'+mage.name+' · '+mage.zone+' · '+mage.route+'</p>':
   banner(mage.name,mage.zone)+'<p>'+mage.route+' · '+fee+' per order</p>';
  if(cart&&!count())return intro+sample('Your cart is empty. Add stacks from this mage’s menu.')+button('menu','Back to menu');
  const lines=kinds.map((kind,i)=>cart&&!quantities[i]?'':product(kind,i)).join('')+'<p>20 per stack. One fee for up to 6 stacks.</p>';
  const correction=quantities.some((n,i)=>n>stock(i))?'<p role="alert">Choose a stocked rank or remove extra stacks.</p>':'';
  if(!cart)return intro+lines+correction+(count()?button('cart','View cart · '+stacks()):'')+action('menus','Other mages');
  return intro+lines+correction+'<h3>Service fee · '+fee+'</h3><p>Deliver to '+origin+'. '+disclosure()+'</p>'+
   (valid()?button('review','Order for '+fee):'')+pair(action('menu','Menu'),action('menus','Other mages'))+
   (count()?action('empty','Empty cart','dxDanger'):'');
 }
 const question=(title,line,label)=>'<h2>'+title+'</h2>'+sample(line)+pair(action('cancel','Cancel'),button('confirm',label));
 const pages={
  menus,menu:()=>browse(false),cart:()=>browse(true),
  options:()=>'<h2>Options</h2>'+network()+sample('This switch filters sample offers in both apps for this tab. No search leaves the page.')+action('menus','Back to mages'),
  switch:()=>question('Switch kitchens?','Clear your cart with '+mage.name+' and start a new order with '+pending.name+'?','Switch'),
  empty:()=>question('Empty cart?','Remove all '+stacks()+' from your order with '+mage.name+'?','Remove'),
  ranks:()=>'<h2>'+kinds[rankKind]+' ranks</h2>'+sample('Choose one usable rank. Each stack contains 20 items.')+
   mage.stock[rankKind].map((n,i)=>action('pick'+i,'Rank '+(7-i)+' · Lv '+(55-i*10)+' · '+n+' ready'+(selection[rankKind]===i?' ✓':''))).join('')+
   action('cancel','Back to '+rankFrom),
  review:()=>'<h2>Review mock order</h2>'+details()+sample(disclosure())+
   sample('Demo only. No order, payment or location will be sent.')+pair(action('cancel','Cancel'),button('confirm','Confirm'))+
   '<div class="dxDemo"><span>Simulate a menu update</span>'+action('raise','Raise by 5s')+action('withdraw','Close kitchen')+'</div>',
  changed:()=>'<h2 role="status">'+(mage?'Service fee changed':'Kitchen closed')+'</h2>'+
   sample('No order was placed. '+(mage?'Review the new fee of '+coins(mage.fee)+'.':'Choose another mage.'))+
   (mage?button('cart','Review cart'):button('menus','Choose a mage')),
  orders:()=>'<h2>Orders</h2>'+sample(lastOrder||'No mock orders yet.')+action('menus','Back to mages'),
  delivery:()=>'<h2 role="status">'+stages[order]+'</h2>'+details()+
   sample('Demo only. No mage was contacted. Check the items and fee before trading in game.')+
   (order<stages.length-1?button('next','Simulate · '+stages[order+1]):button('finish','Finish mock delivery'))+
   action('stop','Cancel delivery','dxDanger')
 };
 function tabs(){
  const tab=(id,label)=>`<button data-dx="${id}Tab" aria-pressed="${view===id||id==='menus'&&view==='menu'}">${label}</button>`;
  return '<nav aria-label="DoughDash">'+tab('menus','Menus')+tab('cart',count()?'Cart ('+count()+')':'Cart')+tab('orders','Orders')+'</nav>';
 }
 function draw(next,focus){
  if(view==='menus')offset=root.querySelector('.dxKitchens').scrollTop;
  view=root.dataset.view=next;
  appBack(view==='menus'||view==='delivery'?'Apps':'');
  root.innerHTML=pages[view]()+(['menus','menu','cart','orders'].includes(view)?tabs():'');
  if(view==='menus')root.querySelector('.dxKitchens').scrollTop=offset;
  cooldown();
  if(root.isConnected){
   const target=get(focus);
   (target&&!target.disabled?target:root.querySelector('button:enabled'))?.focus({preventScroll:true});
  }
 }
 root.goBack=()=>{
  if(view==='menus'||view==='delivery')return false;
  if(view==='ranks')draw(rankFrom,'rank'+rankKind);
  else if(view==='review'||view==='empty')draw('cart',view);
  else if(view==='cart'&&mage)draw('menu','cart');
  else if(view==='changed'&&mage)draw('cart');
  else draw('menus',view==='options'?'options':'mage'+offers().indexOf(view==='switch'?pending:mage));
  return true;
 };
 root.onclick=e=>{
  const b=e.target.closest('[data-dx]');
  if(!root.isConnected||!b||b.disabled||!root.contains(b))return;
  const id=b.dataset.dx.replace(/Tab$/,''),i=Number(id.slice(-1));
  if(id.startsWith('mage')){
   pending=offers()[i];
   if(mage!==pending&&count())return draw('switch','cancel');
   if(mage!==pending)reset(pending);
   draw('menu','add0');
  }else if(id==='find'){
   if(town||!offers().length){
    search=taxiDemo.kitchens(team);
    delete root.dataset.preloaded;
    // Keep the cart with the selected kitchen. A fresh reply can change
    // its fee or stock and always goes through another checkout review.
    if(mage)mage=offers().find(m=>m.name===mage.name);
    if(!mage)reset(null);
    draw('menus','options');
   }
   const n=offers().length;
   root.querySelector('[role=status]').textContent='Found '+n+' sample kitchen'+(n===1?'':'s');
  }else if(id==='shared'){
   if(mage?.shared&&count())return toast('Empty this shared cart before turning off shared offers.');
   taxiDemo.toggle();
   if(mage?.shared)reset(null);
   draw('options','shared');
  }else if(id.startsWith('rank')){
   rankKind=i;rankFrom=view;draw('ranks','pick'+selection[i]);
  }else if(id.startsWith('pick')){
   selection[rankKind]=i;draw(rankFrom,'rank'+rankKind);
  }else if(id.startsWith('add')||id.startsWith('remove')){
   const plus=id.startsWith('add');
   quantities[i]+=plus?1:-1;
   draw(view,plus&&(count()===6||quantities[i]>=stock(i))?'remove'+i:!quantities[i]?'add'+i:id);
  }else if(id==='cancel')root.goBack();
  else if(id==='empty'||id==='review')draw(id,'cancel');
  else if(id==='raise'||id==='withdraw'){
   if(id==='raise')mage.fee+=500;
   else {search.list.splice(search.list.indexOf(mage),1);reset(null)}
   draw('changed');
  }else if(id==='confirm'){
   if(view==='switch'){reset(pending);draw('menu','add0')}
   else if(view==='empty'){reset(mage);draw('menu','add0')}
   else if(view==='review'&&valid()){order=0;draw('delivery')}
  }else if(id==='next'){order++;draw('delivery')}
  else if(id==='finish'||id==='stop'){
   lastOrder=mage.name+' · '+menuLine()+' · '+coins(mage.fee)+' · '+(id==='stop'?'Cancelled':'Mock delivery complete');
   order=null;reset(null);draw('orders');
  }else if(Object.hasOwn(pages,id))draw(id);
 };
 draw('menus');
 return root;
}
