// Local samples only. Nothing here can join chat, contact a driver or read a location.
function dispatchView(key,team,returnToCall){
 const root=document.createElement('section');
 root.className='dispatch';
 root.setAttribute('aria-label',appLabels[key]+' demo');
 const horde=team==='H';
 const origin=horde?'Orgrimmar':'Ironforge';
 const capital=horde?'Undercity':'Stormwind City';
 const backTo=returnToCall?'Call':'Apps';
 const header=(icon,title,line)=>`<header>${symbol(icon,68)}<div><h2>${title}</h2><span>${line}</span></div></header>`;
 const action=(name,label,kind='')=>`<button type="button" data-dx="${name}" class="${kind}">${label}</button>`;
 const sample=text=>`<p class="dxSample">${text}</p>`;
 const get=name=>root.querySelector(`[data-dx="${name}"]`);
 const focus=name=>get(name)?.focus({preventScroll:true});
 if(key==='doughdash'){
  root.innerHTML=`<header style="background-image:url('${appArt.kitchen}')"><div><h2>DoughDash</h2>${origin} · Level 60</div></header>`+
   '<h3>Open kitchens</h3><div class="dxReceipt"><strong>Elowen’s kitchen</strong>'+
   `<span>${capital} · No travel fee</span><hr>`+
   `<p>${symbol('water',42)}Conjured water <b>3 stacks</b></p><p>${symbol('bread',42)}Conjured food <b>3 stacks</b></p>`+
   '<hr><p>Fee per order <b>35s</b></p><span>20 items per stack. Up to six stacks per order.</span></div>'+
   sample('Sample menu only. No orders or payments.')+'<button class="dxPrimary" data-app="media">Back to Apps</button>';
  root.goBack=()=>false;
  return root;
 }

 // Each destination groups all matching offers. Amounts are integer copper.
 const stops=[
  {name:capital,offers:[['Theron',20000],['Nessa',25000]]},
  {name:'Booty Bay',offers:[['Fenn',15000]]},
  {name:'Blackrock Mountain',offers:[['Vexa',30000],['Corvin',35000]]}
 ];
 const min=5000,max=99999999;
 function coins(n){
  return [Math.floor(n/10000),Math.floor(n/100)%100,n%100].map((v,i)=>v?v+'gsc'[i]:'').filter(Boolean).join(' ');
 }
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
 let view='roles',stop,offer,price=20000,quote,booked=false,live=false,paused=false;
 const listing=()=>live?(paused?'Paused':'Live in demo')+' · '+coins(price):'Detected location · Off duty';
 const ticket=()=>`<div class="dxTicket"><div><span>From ${origin}</span><strong>${stop.name}</strong>Summon with ${offer[0]}</div><b>${coins(offer[1])}</b></div>`;
 const station=()=>header('taxi',origin,listing());
 const row=(id,name,detail,amount)=>action(id,`<span><strong>${name}</strong>${detail}</span><b>${amount}</b>${symbol('next',20)}`,'dxRow');
 const role=(id,icon,title,detail)=>action(id,`${symbol(icon,142)}<strong>${title}</strong><span>${detail}</span>`,'dxRole');
 function tabs(){
  if(['roles','quote','confirm'].includes(view))return '';
  const active=view==='info'?'info':view==='live'||view==='drive'?'drive':'rides';
  const more='<svg width="26" height="26" viewBox="0 0 24 24" aria-hidden="true" fill="currentColor"><circle cx="4" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="20" cy="12" r="2"/></svg>';
  const tab=(id,icon,label)=>`<button data-dx="${id}" aria-pressed="${id===active}">${icon}${label}</button>`;
  return '<nav aria-label="Taxi">'+tab('rides',symbol('map',26),'Rides')+tab('drive',symbol('taxi',26),'Drive')+tab('info',more,'More')+'</nav>';
 }
 const pages={
  roles:()=>role('rides','map','Need a ride?',booked?'Track · '+stop.name:'Browse destinations and fares')+
   role('drive','taxi','Offer a ride',live?listing():'Set a fare for your location'),
  rides:()=>header('map','Where to?','From '+origin)+'<h3>Available destinations</h3>'+
   stops.map(({name,offers},i)=>{
    const many=offers.length>1;
    return row('stop'+i,name,many?offers.length+' drivers · All open':'Open · '+offers[0][0],
     (many?'From ':'')+coins(Math.min(...offers.map(([,fare])=>fare))));
   }).join('')+sample('Sample offers. Choose a destination to compare fares.'),
  offers:()=>header('map',stop.name,'From '+origin)+'<h3>Choose a driver</h3>'+
   stop.offers.map(([driver,fare],i)=>row('offer'+i,driver,'Open · No queue',coins(fare))).join('')+
   sample('Select a sample driver to review the fare.'),
  quote:()=>'<h2>Review your ride</h2>'+ticket()+
   sample('Demo only. No request, invite or payment will be sent.')+
   action('book','Book mock ride','dxPrimary')+action('cancel','Cancel'),
  ride:()=>'<h2 role="status">Mock ride booked</h2>'+ticket()+
   sample('This booking exists only in the demo. No driver was contacted.')+action('endRide','Cancel ride'),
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
  appBack(view==='roles'?backTo:'');
  root.innerHTML=pages[view]()+tabs();
  if(root.isConnected)(get(selected)||root.querySelector('button'))?.focus({preventScroll:true});
 }
 root.goBack=()=>{
  if(view==='roles'){
   returnToCall?.();
   return !!returnToCall;
  }
  if(view==='confirm')draw('drive','publish');
  else if(view==='quote')draw('offers','offer'+stop.offers.indexOf(offer));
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
  else if(id==='book'){booked=true;draw('ride')}
  else if(id==='endRide'){booked=false;draw('roles','rides')}
  else if(id==='less'||id==='more')edit(id==='less'?-5000:5000);
  else if(id==='publish')edit(0,true);
  else if(id==='confirm'){price=quote;live=true;paused=false;draw('live')}
  else if(id==='pause'){paused=!paused;draw('live','pause')}
  else if(id==='endShift'){live=false;draw('drive','publish')}
 };
 draw('roles');
 return root;
}
