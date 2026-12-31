'use strict';

// Both routes share the same eligibility rules and final dispatch.
// A map pin fixes the location. Opening Call fixes the action first.
function dialView({map,names,short,owners,team,hasFlag,spot,send,close,signal,over,town}) {
 const screen=document.createElement('section');
 screen.className='dialApp';
 screen.setAttribute('aria-label','Team calls');
 const field=['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'][map];
 screen.field=field;
 const hangUp=`<button class="dcHang" data-cancel><span>${symbol('call',34)}</span>Cancel</button>`;
 if(!signal){
  screen.field='Call';
  screen.classList.add('dcLine','dcOffline');
  screen.innerHTML=`<div class="dcCab" style="background-image:url('${appArt.routes}')">${symbol('taxi',110)}</div>
  <strong>Taxi</strong><p>Find a summon or offer one.</p>
  <button class="dcTaxi" data-app="taxi">Call a taxi${symbol('next',22)}</button>
  <div class="dcRadio" aria-hidden="true">
   <svg width="104" height="104" viewBox="0 0 104 104" fill="currentColor">
    <rect x="10" y="68" width="13" height="21" rx="5"/><rect x="33" y="50" width="13" height="39" rx="5"/>
    <rect x="56" y="32" width="13" height="57" rx="5"/><rect x="79" y="14" width="13" height="75" rx="5"/>
    <path d="M10 10 94 94" stroke="#6a5299" stroke-width="17" stroke-linecap="round"/>
    <path d="M10 10 94 94" stroke="#ff9ba8" stroke-width="9" stroke-linecap="round"/>
   </svg>
  </div>
  <div class="dcIntro" role="status"><h2>${town?'In town':over?'Off duty':'No signal'}</h2>
   <div>${over?'Match over. Choose New game to call again.':'Join a battleground to make team calls.'}</div></div>
  ${hangUp}`;
  if(town||over)screen.querySelector('.dcRadio').innerHTML=symbol('map',32);
  screen.querySelector('[data-cancel]').onclick=()=>close(false);
  screen.goBack=()=>close(true);
  return screen;
 }
 const ownerName={A:'Alliance',H:'Horde',N:'Neutral',C:'Contested'};
 const source=Number.isInteger(spot)?spot:null;
 const groups=['1','2-3','4-5','6-8','9-12','13-15'];
 if(map===3)groups.push('16-20','21-30','31-40');
 const labels={
  protect:['Protect','Support our flag carrier','Give our carrier cover'],
  efc:['Enemy carrier','Report their position','Choose a location'],
  INC:['INC','Warn of incoming enemies','Choose an enemy count'],
  Help:['Help','Ask for backup','Ask for backup here'],
  Clear:['Clear','Report an area clear','Report this area clear'],
  Attack:['Attack','Call for an attack','Call for an attack here'],
  Defend:['Defend','Hold an objective','Hold this objective'],
  'Take Mid':['Take mid','Secure the next flag','Secure the next flag'],
  Hold:['Hold the flag','Wait before capturing','Wait before capturing'],
  'Cap Now':['Cap now','Capture the flag now','Capture the flag now']
 };
 const drawing={
  INC:'M3 16l6-6 4 4 8-9m-6 0h6v6M3 20h18',
  Help:'M9 3h6v6h6v6h-6v6H9v-6H3V9h6Z',
  Clear:'M3 12a9 9 0 1 0 18 0 9 9 0 1 0-18 0m5 0 3 3 6-6',
  Attack:'m4 20 4-4m-3-3 6 6M7 13l9-9 5-1-1 5-9 9',
  Defend:'M12 2 4 5v6c0 5 5 9 8 11 3-2 8-6 8-11V5Zm-4 9 3 3 5-6',
  efc:'M12 22c2-3 8-7 8-13a8 8 0 1 0-16 0c0 6 6 10 8 13ZM9 9a3 3 0 1 1 6 0 3 3 0 1 1-6 0',
  Hold:'M3 12a9 9 0 1 0 18 0 9 9 0 1 0-18 0m7-3v6m4-6v6',
  'Take Mid':'M4 21V4c5-4 11 3 16 0v10c-5 3-11-4-16 0',
  'Cap Now':'M4 21V4h16l-4 5 4 5H4M8 9l2 2 3-4',
  sent:'M3 11 21 3l-8 18-2-8zM11 13 21 3',
  next:'m9 5 7 7-7 7'
 };
 const icon=(key,size=24)=>`<svg width="${size}" height="${size}" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"><path d="${drawing[key==='protect'?'Defend':key]}"/></svg>`;
 const escape=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');
 const flagAction=hasFlag?['Hold','Cap Now']:['Take Mid'];
 const bases=['INC','Help','Clear','Attack'];
 const actions=map===0?['protect','efc']:map===2?[...bases,...flagAction]:map===3?[...bases,'Defend']:bases;
 const direct=key=>key==='protect'||flagAction.includes(key);
 function eligible(key,i) {
  if(!Number.isInteger(i)||i<0||i>=names.length)return false;
  if(map===0)return key==='efc';
  if(map===2&&i===4)return flagAction.includes(key);
  if(map===3)return actions.includes(key);
  if(!bases.includes(key))return false;
  // The Arathi demo allows incoming reports at any base, including Farm.
  if(map===1&&key==='INC')return true;
  const own=owners[i];
  return own==='C'||(key==='Attack'?own!==team:own===team);
 }
 const places=key=>names.map((_,i)=>i).filter(i=>eligible(key,i));
 let action=null,location=source,finished=false;
 const here=()=>location===null?field:escape(names[location]);
 const phase=()=>action===null?'actions':location===null?'locations':'count';
 const control=i=>map===2&&i===4?(hasFlag?'Allied carrier':'No allied carrier'):ownerName[owners[i]];
 const marker=i=>`<span aria-hidden="true" class="dcMark dc${owners[i]}">${owners[i]==='C'?'!':owners[i]}</span>`;
 function top(title,tip) {
  return `<div class="dcNav"><span>Speed dial</span><button data-cancel>Cancel</button></div>
   <div class="dcIntro" aria-live="polite"><h2>${title}</h2><div>${tip}</div></div>`;
 }
 function menu() {
  const contextual=source!==null;
  const keys=actions.filter(k=>contextual?eligible(k,source):direct(k)||places(k).length);
  const tip=contextual?`${map===2&&source===4?'':marker(source)}${control(source)} · Available calls`:
   map===0?'Protect sends now. Locate their carrier.':
   map===2?(hasFlag?'We have the flag. Hold or Cap sends now.':'No allied carrier. Take mid sends on tap.'):'Choose an order, then a location.';
  const rows=keys.map(key=>{
   const now=direct(key)||(contextual&&key!=='INC');
   const title=labels[key][0],sub=labels[key][contextual?2:1];
   const tip=sub+' · '+(now?'Tap to call':key==='INC'&&contextual?'Pick a count':'Choose a location');
   return `<button class="dcAction" data-action="${key}"${now?' data-direct':''} aria-label="${title}. ${sub}. ${now?'Send now':key==='INC'&&contextual?'Pick a count':'Choose a location'}" title="${tip}">
    <span class="dcIcon">${icon(key,40)}</span><b>${title}</b></button>`;
  });
  const pads=`<div class="dcCards dcN${rows.length}">${rows.join('')}</div>`;
  if(contextual)return top(here(),tip)+pads;
  // Fixed fictional operators from the existing portrait sheet, independent of partner preferences.
  const operator=romance.profiles[[4,7,9,2][map]];
  return `<div class="dcOperator" role="img" aria-label="Tel'Abim operator ${operator.name}">
    ${romance.portrait(operator)}<span>${symbol('call',23)}</span>
   </div><div class="dcIntro" aria-live="polite"><h2>Team calls</h2><div>${tip}</div></div>
   ${pads}${hangUp}`;
 }
 function choices() {
  const count=action==='INC';
  const first=top(action==='efc'?'Enemy carrier':count?'Incoming':labels[action][0],
   count?'Choose a location, then the enemy count.':'Tap a location to send the call.');
  function key(i,text) {
   const owner=map===0?'':' · '+control(i);
   return `<button data-location="${i}" aria-label="${escape(names[i])+owner}" title="${escape(names[i])+owner}">${text}</button>`;
  }
  if(map===0) {
   // Pair corresponding north and south landmarks. Midfield is a single target.
   const sides=[11,14,12,15,0,10,13,16,1,9,2,8,3,7,4,6];
   const rows=sides.map(i=>key(i,`<span class="dcMark dc${owners[i]}">${escape(short[i][0])}</span><span>${escape(names[i].slice(6).replace(/^[a-z]/,s=>s.toUpperCase()))}</span>`));
   return first+`<div class="dcSites dcGulch">${key(5,escape(names[5]))}${rows.join('')}</div>`;
  }
  const rows=places(action).map(i=>map===3?
   key(i,`<span class="dcStrip dc${owners[i]}" aria-hidden="true"></span>${escape(names[i])}`):
   key(i,`${marker(i)}<b>${escape(names[i])}</b><small>${control(i)}</small>${icon(count?'next':'sent',18)}`));
  return first+`<div class="dcSites ${map===3?'dcValley':'dcBases'}">${rows.join('')}</div>`;
 }
 function numbers() {
  const keys=groups.map(label=>`<button data-count="${label}" aria-label="Send ${label} incoming at ${here()}">${label}</button>`);
  return top(here(),'Incoming · Tap the enemy count to send.')+`<div class="dcKeys ${map===3?'dcRaid':''}">${keys.join('')}</div>`;
 }
 function render(focus) {
  screen.classList.toggle('dcLine',source===null&&action===null);
  screen.innerHTML=phase()==='actions'?menu():phase()==='locations'?choices():numbers();
  if(focus)screen.querySelector(focus)?.focus({preventScroll:true});
 }
 function cancel(home=false) {
  finished=true;
  close(home);
 }
 function back() {
  if(finished)return;
  if(source!==null||action===null)return cancel(true);
  if(location!==null&&source===null) {
   const previous=location;
   location=null;
   render('[data-location="'+previous+'"]');
  } else {
   const previous=action;
   action=null;
   render('[data-action="'+previous+'"]');
  }
 }
 function dispatch(key,index,count) {
  if(finished||(!direct(key)&&!eligible(key,index)))return;
  finished=true;
  send(key,index,count);
 }
 screen.addEventListener('click',event=>{
  const button=event.target.closest('button');
  if(finished||!button||!screen.contains(button))return;
  const step=button.dataset;
  if('cancel' in step)return cancel();
  if('action' in step&&phase()==='actions') {
   const key=step.action;
   if(!actions.includes(key)||source!==null&&!eligible(key,source))return;
   if(direct(key))return dispatch(key,key==='protect'?0:4);
   if(source!==null&&key!=='INC')return dispatch(key,source);
   action=key;
  } else if('location' in step&&phase()==='locations') {
   const i=Number(step.location);
   if(!eligible(action,i))return;
   if(action!=='INC')return dispatch(action,i);
   location=i;
  } else if('count' in step&&phase()==='count') {
   const n=step.count;
   if(groups.includes(n))dispatch(action,location,n);
   return;
  } else return;
  render(event.detail===0?'[data-location],[data-count]':null);
 });
 screen.addEventListener('keydown',event=>{
  if(finished||event.altKey||event.ctrlKey||event.metaKey)return;
  if(event.key==='Escape') {
   event.preventDefault();
   event.stopPropagation();
   if(!event.repeat)back();
   return;
  }
  if(event.repeat&&['Enter',' '].includes(event.key)){event.preventDefault();return}
  const arrow=event.key;
  if(!['ArrowDown','ArrowUp','ArrowLeft','ArrowRight'].includes(arrow))return;
  const keys=Array.from(screen.querySelectorAll('button'));
  const current=event.target.closest('button');
  if(!keys.includes(current))return;
  const pos=b=>{
   const r=b.getBoundingClientRect();
   return [r.left+r.width/2,r.top+r.height/2];
  };
  const axis=arrow==='ArrowUp'||arrow==='ArrowDown'?1:0;
  const sign=arrow==='ArrowUp'||arrow==='ArrowLeft'?-1:1;
  const from=pos(current);
  let next=null,best=Infinity;
  for(const button of keys) {
   const to=pos(button),forward=sign*(to[axis]-from[axis]);
   if(forward<1)continue;
   const cross=Math.abs(to[1-axis]-from[1-axis]);
   const distance=forward+cross;
   if(distance<best){best=distance;next=button}
  }
  event.preventDefault();
  event.stopPropagation();
  next?.focus({preventScroll:true});
 });
 screen.goBack=back;
 render();
 return screen;
}
