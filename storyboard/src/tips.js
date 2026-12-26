// One silent hint for the current control. The detailed call and graph previews
// remain owned by the map and queue, including their keyboard modifiers.
;(()=>{
 const selector='button,[role="button"],[data-tip],select,input:is([type="checkbox"],[type="radio"],[type="range"])';
 const tip=document.createElement('div');
 tip.id='microTip';
 tip.setAttribute('role','tooltip');
 tip.hidden=true;
 if(tip.showPopover)tip.popover='manual';
 let owner=null,hover=null,title='',timer=0,keyboard=false;

 function caption(el){
  const {do:a,val:v,q,i,tip:custom}=el.dataset;
  if(custom)return custom;
  if(q){
   if(q==='filter')return +i<0?'All battlegrounds':names[+i];
   if(q==='faction')return qFactions[side][+i];
   if(q==='metric')return i==='rep'?'Reputation':i==='k'?'Killing blows':qFields[i];
   if(q==='pick'){
    const [map,...stats]=el.getAttribute('aria-label').split(' · ');
    return [ids[names.indexOf(map)]||map,...stats].join(' · ')
   }
   if(q==='queue')return 'Invitation · '+names[+i];
   if(q==='queues'&&el.getAttribute('aria-expanded')==='true')return 'Close queue selection';
   const hint={log:'Add a sample match',detail:'Estimate matches to Exalted',new:'Reset session'}[q];
   if(hint)return hint
  }
  switch(a){
   case 'move':{
    const [k,n]=v.split(':');
    if(k==='open')return el.disabled?'Opening message is empty':'Opening call';
    if(k==='protect')return el.disabled?noCarrier(1):flags[1]===3?'Protect · Confirm Our FC':'Protect · Our FC';
    if(k==='offense')return el.disabled?'Offense unavailable':canReport(0)?'Offense · EFC':flags[1]===1?'Offense · Flag':'Go offense together';
    if(['hold','mid','cap'].includes(k))return acts[k][0];
    return acts[k][0]+' · '+siteName(+n)
   }
   case 'aim':return canTarget(+v)?'Target '+carrierNames[+v]+' · No call':noCarrier(+v);
   case 'local':return (v==='heal'?'Heal':'Dispel')+' · /say';
   case 'node':return siteName(+v)+(m===1||m===2&&+v!==4?' · '+stateNames[controls[m][+v]]+' · Select':' · Select');
   case 'boost':return 'Pickup · '+boosts[m][+v].n;
   case 'count':return v==='x'?'Call exact count':v+' enemies';
   case 'assist':return v?v+' reinforcement'+(v==='1'?'':'s'):'No reinforcements';
   case 'snd':return quiet?'Enable sound':'Mute sound';
   case 'launch':return (active?'Close':'Open')+' · Drag to move';
   case 'slash':return 'Open with a simulated command';
   case 'mode':return +v?'Game size':'Studio view';
   case 'lineup':return el.disabled?'Match starting':qSession?el.getAttribute('aria-label'):'Simulate a PvP queue';
   case 'path':if(+v<0)return 'Hide route';break;
   case 'open':
    if(v==='nearby'){
     const {a,e,tier}=localBalance();
     return tier<4?a+' allies · '+e+' enemies':tier===4?'Partial count':'Unknown counts'
    }
    if(v==='score'&&m===3)return 'Active sieges';
    break
  }
  const field=el.labels?.[0]||el.closest('label');
  return el.getAttribute('aria-label')||el.title||(el===hover&&title)||field?.textContent||el.textContent
 }

 function label(text,style=''){
  const span=document.createElement('span');
  span.className=style;span.textContent=text;tip.append(span)
 }
 function content(el){
  tip.replaceChildren();
  const spot=el.dataset.do==='report';
  tip.classList.toggle('carrierHint',spot);
  if(!spot){
   const text=caption(el).replace(/\s+/g,' ').trim();
   if(text)label(text.length>56?text.slice(0,55)+'…':text);
   return
  }
  const place=spotName(+el.dataset.val).replace('ToT','Top of Tunnel');
  label(direction?'Heading to '+place:place[0].toUpperCase()+place.slice(1),'hintPlace');
  for(const who of [0,1]){
   const ready=canAttempt(who);
   const gesture=who?'Right · Our FC':'Left · EFC';
   const state=flags[who]===3?'Confirm twice':ready?(keyboard?(who?'Shift + Enter':'Enter'):''):flagStates[flags[who]];
   const color=ready?(who?'hintAlly':'hintEnemy'):'hintOff';
   label(gesture,color);
   label(state,ready?'hintKey':'hintOff')
  }
 }

 // Suppress the browser's second bubble only during the actual hover.
 // The style gallery reads the original title synchronously on click.
 function restore(){
  if(hover&&title&&hover.title==='')hover.title=title
 }
 function mute(el){
  if(hover!==el){restore();hover=el;title=el?.title||''}
  if(title&&el.title===title){
   if(!el.getAttribute('aria-label')&&!el.textContent.trim())el.setAttribute('aria-label',title);
   el.title=''
  }
 }
 document.addEventListener('click',restore,true);
 window.addEventListener('click',()=>mute(hover?.isConnected?hover:null));

 function clear(){
  clearTimeout(timer);
  observer.disconnect();
  if(owner){
   const desc=owner.getAttribute('aria-describedby')?.split(/\s+/);
   if(desc?.includes(tip.id)){
    const rest=desc.filter(id=>id!==tip.id).join(' ');
    if(rest)owner.setAttribute('aria-describedby',rest);else owner.removeAttribute('aria-describedby')
   }
  }
  owner=null;
  if(tip.isConnected){
   if(tip.hidePopover&&tip.matches(':popover-open'))tip.hidePopover();
   tip.hidden=true;tip.remove()
  }
 }
 function valid(){
  return owner?.isConnected&&!owner.closest('[hidden],[inert],dialog:not([open])')&&
   (!document.querySelector('dialog[open]')||owner.closest('dialog[open]'))
 }
 // Redrawing a sheet, changing maps and expiring the briefing can remove
 // the target without a pointerout or focusout event.
 const observer=new MutationObserver(()=>{
  if(!valid()||!tip.isConnected)clear()
 });
 function place(){
  if(!valid())return clear();
  const point=owner.dataset.q==='pick'&&owner.querySelector('i')||owner;
  const r=point.getBoundingClientRect();
  const view=window.visualViewport,pad=9,gap=11;
  const left=(view?.offsetLeft||0)+pad,top=(view?.offsetTop||0)+pad;
  const right=left+Math.min(view?.width||innerWidth,document.documentElement.clientWidth)-2*pad;
  const bottom=top+(view?.height||innerHeight)-2*pad;
  if(!r.width||!r.height||r.bottom<top||r.top>bottom||r.left>right||r.right<left)return clear();
  tip.style.maxWidth=Math.min(268,right-left)+'px';
  const w=tip.offsetWidth,h=tip.offsetHeight,center=(r.left+r.right)/2;
  const x=Math.max(left,Math.min(center-w/2,right-w));
  const below=r.top-h-gap<top;
  if(below&&r.bottom+gap+h>bottom)return clear();
  tip.classList.toggle('hintBelow',below);
  tip.style.left=Math.round(x)+'px';
  tip.style.top=Math.round(below?r.bottom+gap:r.top-h-gap)+'px';
  tip.style.setProperty('--tip-x',Math.round(Math.max(11,Math.min(w-11,center-x)))+'px')
 }
 function show(el,keys){
  clear();owner=el;keyboard=keys;
  if(!valid())return clear();
  timer=setTimeout(()=>{
   if(!valid())return clear();
   content(el);
   if(!tip.childElementCount)return clear();
   (el.closest('dialog[open]')||document.body).append(tip);
   tip.hidden=false;
   if(tip.showPopover)tip.showPopover();
   place();if(!owner)return;
   const desc=el.getAttribute('aria-describedby');
   if(tip.textContent!==(el.getAttribute('aria-label')||el.textContent.trim()))
    el.setAttribute('aria-describedby',desc?desc+' '+tip.id:tip.id);
   observer.observe(document.body,{childList:true,subtree:true,attributes:true,attributeFilter:['open','inert','hidden']})
  },keys?45:110)
 }
 document.addEventListener('pointerover',e=>{
  if(e.pointerType==='touch')return;
  const el=e.target.closest(selector);
  if(!el||el.contains(e.relatedTarget))return;
  mute(el);
  if(!e.buttons)show(el,false)
 });
 document.addEventListener('pointerout',e=>{
  if(!hover||!hover.contains(e.target)||hover.contains(e.relatedTarget))return;
  if(hover===owner&&!keyboard)clear();
  mute(null)
 });
 document.addEventListener('focusin',e=>{
  const el=e.target.closest(selector);
  if(el&&el.matches(':focus-visible'))show(el,true)
 });
 for(const event of ['focusout','input'])document.addEventListener(event,e=>{if(owner===e.target)clear()});
 document.addEventListener('keydown',e=>{if(['Escape','Enter',' ','Tab'].includes(e.key))clear()},true);
 for(const event of ['click','pointerdown','pointercancel','visibilitychange'])
  document.addEventListener(event,clear,true);
 document.addEventListener('close',e=>{if(owner&&e.target.contains(owner))clear()},true);
 window.addEventListener('blur',()=>{clear();mute(null)});
 window.addEventListener('resize',clear);
 document.addEventListener('scroll',()=>{if(tip.isConnected)clear()},{capture:true,passive:true});
 for(const event of ['transitionend','animationend'])
  document.addEventListener(event,e=>{if(tip.isConnected&&e.target.contains(owner))place()})
})();
