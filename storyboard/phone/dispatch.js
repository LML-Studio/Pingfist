// Local samples only. Map and Taxi share destinations, integer copper fares and
// a 15-second search window. No chat, network, geolocation or saved data.
const taxiDemo=(()=>{
 let retryAt=0;
 const duration=15000;
 function catalogue(team,empty=false){
  const horde=team==='H';
  const stops=empty?[]:[horde?'Undercity':'Stormwind City','Booty Bay','Blackrock Mountain'].map(name=>({name}));
  // Simulate two independent lists. A direct fare wins over a duplicate,
  // even when the other listing is cheaper. Keep the backup on withdrawal.
  const direct=[['Theron',0,20000],['Vexa',2,30000]];
  const shared=[['Theron',0,18000],['Nessa',0,25000],['Fenn',1,15000],['Corvin',2,35000]];
  const listings=[...direct,...shared].map(([driver,stop,fare])=>({driver,stop,fare}));
  function refresh(){
   const visible=new Set();
   for(const stop of stops)stop.offers=[];
   for(const offer of listings){
    if(visible.has(offer.driver)||!stops[offer.stop])continue;
    visible.add(offer.driver);
    stops[offer.stop].offers.push(offer);
   }
   for(const stop of stops)stop.offers.sort((a,b)=>a.fare-b.fare);
  }
  function update(offer,withdraw){
   const i=listings.indexOf(offer);
   if(i<0)return;
   if(withdraw)listings.splice(i,1);
   else listings[i]={...offer,fare:offer.fare+5000};
   refresh();
  }
  refresh();
  return {origin:horde?'Orgrimmar':'Ironforge',stops,update};
 }
 function coins(n){
  return [Math.floor(n/10000),Math.floor(n/100)%100,n%100].map((v,i)=>v?v+'gsc'[i]:'').filter(Boolean).join(' ');
 }
 function discover(root,paint,restore){
  let timer,disposed=false,state=restore==='done'?'done':'stopped';
  const remaining=()=>Math.max(0,Math.ceil((retryAt-Date.now())/1000));
  const obscured=()=>document.hidden||el('devicePreview')||document.querySelector('dialog[open]');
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
 return {catalogue,coins,discover};
})();

function dispatchView(key,team,returnToCall,fromMap){
 const root=document.createElement('section');
 root.className='dispatch';
 root.setAttribute('aria-label',appLabels[key]+' demo');
 const catalogue=fromMap?.catalogue||taxiDemo.catalogue(team,key==='taxi'&&emptyTaxi);
 const {origin,stops}=catalogue,{coins}=taxiDemo;
 const backTo=fromMap?'Map':returnToCall?'Call':'Apps';
 const header=(icon,title,line)=>`<header>${symbol(icon,68)}<div><h2>${title}</h2><span>${line}</span></div></header>`;
 const action=(name,label,kind='')=>`<button type="button" data-dx="${name}" class="${kind}">${label}</button>`;
 const sample=text=>`<p class="dxSample">${text}</p>`;
 const get=name=>root.querySelector(`[data-dx="${name}"]`);
 const focus=name=>get(name)?.focus({preventScroll:true});
 if(key==='doughdash'){
  const capital=stops[0].name;
  root.innerHTML=`<header style="background-image:url('${appArt.kitchen}')"><div><h2>DoughDash</h2>${origin} · Level 60</div></header>`+
   '<h3>Open kitchens</h3><div class="dxReceipt"><strong>Elowen’s kitchen</strong>'+
   `<span>${capital} · No travel fee</span><hr>`+
   `<p>${symbol('water',42)}Conjured water <b>3 stacks</b></p><p>${symbol('bread',42)}Conjured food <b>3 stacks</b></p>`+
   '<hr><p>Fee per order <b>35s</b></p><span>20 items per stack. Up to six stacks per order.</span></div>'+
   sample('Sample menu only. No orders or payments.')+'<button class="dxPrimary" data-app="media">Back to Apps</button>';
  root.goBack=()=>false;
  return root;
 }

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
 const start=!fromMap||fromMap.destination==='roles'?'roles':stops[fromMap.destination]?'offers':'rides';
 const mapExit=()=>fromMap&&(view==='roles'||start!=='roles'&&view==='rides'||view==='offers'&&start==='offers'&&stop===stops[fromMap.destination]);
 const scanLabel=()=>town?'<span class="dxSearch"></span>':'';
 const listing=()=>live?(paused?'Paused':'Live in demo')+' · '+coins(price):'Detected location · Off duty';
 const ticket=()=>`<div class="dxTicket"><div><span>From ${origin}</span><strong>${stop.name}</strong>Summon with ${offer.driver}</div><b>${coins(offer.fare)}</b></div>`;
 const simulation=(title,buttons)=>'<div class="dxDemo"><span>'+title+'</span>'+buttons+'</div>';
 const station=()=>header('taxi',origin,listing());
 const row=(id,name,detail,amount)=>action(id,`<span><strong>${name}</strong>${detail}</span><b>${amount}</b>${symbol('next',20)}`,'dxRow');
 const role=(id,icon,title,detail)=>action(id,`${symbol(icon,142)}<strong>${title}</strong><span>${detail}</span>`,'dxRole');
 function tabs(){
  if(['roles','quote','changed','confirm'].includes(view))return '';
  const active=view==='info'?'info':view==='live'||view==='drive'?'drive':'rides';
  const more='<svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true" fill="currentColor"><circle cx="4" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="20" cy="12" r="2"/></svg>';
  const tab=(id,icon,label)=>`<button data-dx="${id}" aria-pressed="${id===active}">${icon}${label}</button>`;
  return '<nav aria-label="Taxi">'+tab('rides',symbol('map',26),'Rides')+tab('drive',symbol('taxi',26),'Drive')+tab('info',more,'More')+'</nav>';
 }
 const pages={
  roles:()=>role('rides','map','Need a ride?',booked?'Track · '+stop.name:scanLabel()||'Browse destinations and fares')+
   role('drive','taxi','Offer a ride',live?listing():'Set a fare for your location'),
  rides:()=>header('map','Where to?',scanLabel()||'From '+origin)+'<h3>Available destinations</h3>'+
   stops.map(({name,offers},i)=>{
    if(!offers.length)return '';
    const many=offers.length>1;
    return row('stop'+i,name,many?offers.length+' drivers · All open':'Open · '+offers[0].driver,
     (many?'From ':'')+coins(offers[0].fare));
   }).join('')+sample(count()?'Sample offers. Choose a destination to compare fares.':'No drivers in this sample. Return Home to change the scenario.'),
  offers:()=>header('map',stop.name,'From '+origin)+'<h3>Choose a driver</h3>'+
   stop.offers.map(({driver,fare},i)=>row('offer'+i,driver,'Open · No queue',coins(fare))).join('')+
   sample('Select a sample driver to review the fare.'),
  quote:()=>'<h2>Review your ride</h2>'+ticket()+
   sample('Demo only. No request, invite or payment will be sent.')+
   action('book','Book mock ride','dxPrimary')+action('cancel','Cancel')+
   simulation('Simulate a driver update',action('change','Raise by 50s')+action('withdraw','Withdraw offer')),
  changed:()=>'<h2 role="status">'+(active()?'Fare changed':'Offer withdrawn')+'</h2>'+ticket()+
   sample('This quote is no longer valid. No request was sent.')+
   (active()?action('review','Review new fare · '+coins(active().fare),'dxPrimary'):'')+
   action('cancel',stop.offers.length?'Compare drivers':'Other destinations'),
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
   '<h3>Connections</h3>'+sample('This demo uses fictional drivers. It never reads your location or sends a message. Closing Taxi clears this session.')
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
  else if(view==='quote'||view==='changed'){
   if(stop.offers.length)draw('offers','offer'+Math.max(0,stop.offers.indexOf(active())));
   else draw('rides');
  }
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
  else if(id==='book'){
   if(active()!==offer){draw('changed','cancel');return}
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
 if(start==='offers')stop=stops[fromMap.destination];
 draw(start);
 if(town){
  discovery=taxiDemo.discover(root,(state,left)=>{
   const label=root.querySelector('.dxSearch');
   if(label)label.textContent=(state==='active'?'Searching · '+left+'s':state==='done'?'Complete':origin)+' · '+count()+(count()===1?' driver':' drivers');
  },fromMap?.scan);
 }
 return root;
}
