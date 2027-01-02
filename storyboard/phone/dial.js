'use strict';

// Original two-colour symbols for the browser. Native textures stay in WoW.
// Each row holds the action, short key, default phrase, tint and vector art.
const callShortcuts=[
 ['heal','Heal','Could I get a heal, please?','#58efae','<path fill="currentColor" d="M18 5h12v13h13v12H30v13H18V30H5V18h13Z"/><path stroke="white" d="M12 24h7l3-6 4 12 3-6h7"/>'],
 ['mana','Mana','I am low on mana.','#69ccff','<path d="M18 6h12m-10 1v9L10 30q-6 12 6 12h16q12 0 6-12L28 16V7"/><path fill="currentColor" d="M15 29q6-4 10-1t8 0l4 7q1 4-5 4H16q-6 0-5-4Z"/><path stroke="white" d="M19 21l-3 5"/>'],
 ['dispel','Dispel','Could I get a dispel, please?','#ffe68e','<path d="M39 24A16 16 0 1 1 23 8M7 11l5 5m20 16 6 6"/><path fill="currentColor" d="m31 4 3 9 9 3-9 3-3 9-3-9-9-3 9-3Z"/><path stroke="white" d="M18 24v9m-4-4h8"/>'],
 ['backup','Backup','I need backup!','#ffc76e','<path fill="currentColor" d="M8 19h9l17-9v26l-17-9H8Z"/><path d="M14 28l3 11h6l-3-10m20-17 3-4m-3 15h5m-5 10 3 4"/><path stroke="white" d="M27 16v14"/>'],
 ['magic','Magic','Dispel magic on me, please!','#d2acff','<path fill="currentColor" d="M7 37 27 17l5 5-20 20Z"/><path d="m17 27 5 5m8-24V4m12 13h-4m-1-7 4-4m-2 20 3 3M19 9l3 3"/><path stroke="white" d="M11 11v9m-4-5h8"/>'],
 ['curse','Curse','Remove my curse, please!','#eaa0ff','<path d="M13 32Q2 23 9 13L5 5l13 5q6-3 12 0l13-5-4 8q7 10-4 19l-2 8H15Z"/><path fill="currentColor" d="m14 19 6 3-1 4-6-1Zm20 0-6 3 1 4 6-1Z"/><path stroke="white" d="M21 35v4m6-4v4"/>'],
 ['poison','Poison','Cure poison on me, please!','#9deb66','<path d="M29 39c17-7 6-16-4-13S7 24 11 15q3-10 18-7l6 6-8 4-10-3m17-2 8-3m0 6-8-3"/><path stroke="white" d="M24 11h1"/><path fill="currentColor" d="M7 38c0-4 5-9 5-9s5 5 5 9c0 6-10 6-10 0Z"/>'],
 ['disease','Disease','Cure disease on me, please!','#f7cb6b','<circle cx="24" cy="24" r="13"/><path d="M24 4v7m0 26v7M4 24h7m26 0h7M10 10l5 5m18 18 5 5m0-28-5 5M15 33l-5 5"/><circle fill="currentColor" cx="20" cy="21" r="2"/><path stroke="white" d="M28 19h1m-4 9h1"/>'],
 ['bleed','Bleed','I am bleeding. Help!','#ff8996','<path fill="currentColor" d="M24 5C16 18 10 23 10 30a14 14 0 0 0 28 0c0-7-6-12-14-25Z"/><path stroke="white" d="M16 29q0 6 6 8"/>'],
 ['purge','Purge','Purge their buffs!','#6fe6f8','<path d="M5 16q10-10 20-5t12 0q2-7-5-6M4 24h36L26 39m-15-8h10"/><path stroke="white" d="m31 17 10 7-3 12"/>'],
 ['enrage','Enrage','Remove enrage!','#ff925f','<path fill="currentColor" d="M22 42Q6 40 9 19q6 5 9 3 6-5 4-17 8 6 10 14l6-5q8 24-12 28Z"/><path stroke="white" d="m16 27 5 3m10-3-5 3"/>'],
 ['retreat','Retreat','Fall back and regroup!','#a9caff','<path fill="currentColor" d="M8 24 23 9v30Zm17 0L40 9v30Z"/>'],
 ['inc','INC','Incoming!','#ffb663','<path d="M24 6 4 41h40Z"/><path stroke="white" stroke-width="5" d="M24 18v10m0 6v.1"/>'],
 ['clear','Clear','Area clear.','#7af8c0','<circle cx="24" cy="24" r="18"/><path stroke="white" stroke-width="5" d="m14 24 7 7 14-15"/>'],
 ['attack','Attack','Attack my target!','#ff949c','<path fill="currentColor" d="M8 6 16 8l19 22-5 5L8 15Zm32 0-8 2L13 30l5 5 22-20Z"/><path stroke="white" d="m8 28 12 12m8 0 12-12M7 41l7-7m20 0 7 7"/>'],
 ['defend','Defend','Defend this position!','#8fc5ff','<path d="M24 4 6 11v10q1 14 18 23 17-9 18-23V11Z"/><path fill="currentColor" d="M24 11v25q11-7 11-16v-5Z"/>'],
 ['hold','Hold flag','HOLD! Do not cap yet!','#ffde92','<path d="M10 6h28M10 42h28M14 6q0 13 10 18 10 5 10 18M34 6q0 13-10 18-10 5-10 18"/><path fill="currentColor" d="m18 15 6 7 6-7ZM17 40l7-8 7 8Z"/>'],
 ['cap','Cap now','CAP NOW! Take the next flag!','#8df7ac','<path d="M9 43V6h30l-7 10 7 10H9"/><path stroke="white" d="m15 16 4 4 7-8M5 43h10"/>'],
 ['mid','Take mid','Take mid! Secure the next flag!','#e1b2ff','<circle cx="24" cy="24" r="14"/><path d="M24 3v11m0 20v11M3 24h11m20 0h11"/><circle fill="white" stroke="white" cx="24" cy="24" r="3"/>'],
 ['regroup','Regroup','Group up!','#a8d7ff','<circle cx="24" cy="14" r="7"/><path d="M12 40v-3a12 12 0 0 1 24 0v3ZM10 11a6 6 0 0 0 0 12M4 36a8 8 0 0 1 7-8m27-17a6 6 0 0 1 0 12m6 13a8 8 0 0 0-7-8"/>'],
 ['guard','Protect','Protect our flag carrier!','#9eefff','<path d="M24 4 6 11v10q1 14 18 23 17-9 18-23V11Z"/><path stroke="white" d="M19 31V14h12l-3 4 3 4H19"/>'],
 ['push','Get flag','Go offense! Take their flag!','#ffab83','<path d="M10 43V7"/><path fill="currentColor" d="M10 9c10-10 20 7 29-1v19c-9 8-19-9-29 1Z"/>'],
 ['intercept','Intercept','Go offense! Intercept the EFC!','#ddb9ff','<path d="M8 9h8l23 30m-10 0h10V28M8 39h8l23-30m-10 0h10v11"/><circle cx="24" cy="24" r="4" fill="white" stroke="white"/>'],
 ['offense','Charge','Go offense together!','#ffdc71','<path fill="currentColor" d="M27 4 10 28h13l-3 16 19-26H25Z"/>']
];
const callSymbol=(entry,size)=>`<svg width="${size}" height="${size}" viewBox="0 0 48 48" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="3.1" stroke-linecap="round" stroke-linejoin="round" style="color:${entry[3]}">${entry[4]}</svg>`;

// Both routes share the same eligibility rules and final dispatch.
// A map pin fixes the location. Opening Call fixes the action first.
function dialView({map,names,short,owners,team,hasFlag,spot,send,close,signal,over,town}) {
 const screen=document.createElement('section');
 screen.className='dialApp';
 screen.setAttribute('aria-label','Team calls');
 const field=['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'][map];
 screen.field=field;
 const hangUp=`<button class="dcHang" data-cancel><span>${symbol('call',34)}</span>Cancel</button>`;
 // A rehearsal belongs to this panel only. Never add a town call to a
 // battleground's history or carry a stale target across a studio change.
 function quickPad(inField,leave){
  const ready=inField||group>1;
  const heading=inField?'Team calls':ready?'Party':'Solo';
  const hint=inField?'Left click  /bg · Right click  /rw with permission':ready?'Select a call to preview a party message.':'Set Party size to 2 or more to try a call.';
  const aliases={heal:'heal',dispel:'dispel',hold:'Hold',cap:'Cap Now',mid:'Take Mid',guard:'protect'};
  const keys=callShortcuts.slice(0,inField?12:24);
  const phrases=keys.map(([key,,text])=>{
   const alias=aliases[key];
   return alias&&wording[alias]!==phDefaults[alias]?wording[alias]:text;
  });
  const route=inField?'Battleground /bg · Raid warning /rw if permitted':ready?'Party':'Solo · No group';
  const header=inField?`<div class="dcPadTop"><button data-leave>${symbol('back',20)}Orders</button><b>${heading}</b></div>`:
   `<button class="dcTaxi" data-app="taxi">${symbol('taxi',53)}Call a taxi${symbol('next',20)}</button>
    <div class="dcPadTop"><b>Team calls</b><span>${heading}</span></div>`;
  const buttons=keys.map((entry,i)=>{
   const label=esc(entry[1]+'. '+phrases[i]+' '+route);
   const tooltip=esc(phrases[i]+'\n'+(inField?'Left click  /bg · Right click  /rw with permission':route));
   return `<button data-quick="${entry[0]}" title="${tooltip}" aria-label="${label}" aria-disabled="${!ready}" aria-describedby="callPreview">${callSymbol(entry,inField?65:42)}<b>${entry[1]}</b></button>`;
  });
  const pad=document.createElement('div');
  pad.className='dcPad '+(inField?'dcField':'dcParty');
  pad.innerHTML=header+`<div class="dcGrid">${buttons.join('')}</div>
   <div class="dcPreview" id="callPreview" role="status" aria-live="polite"><b>Preview only</b><span>${hint}</span></div>`;
  const out=pad.querySelector('.dcPreview');
  const controls=[...pad.querySelectorAll('button')];
  const grid=controls.slice(1);
  function show(button,selected=false,warning=false){
   if(!pad.isConnected||!screen.contains(pad))return;
   const index=grid.indexOf(button);
   const active=index>=0&&selected&&ready;
   const where=inField?warning?'Raid warning /rw':'Battleground /bg':route;
   out.classList.toggle('dcChosen',active);
   out.firstElementChild.textContent=active?'Simulated · '+where:index>=0?route:'Preview only';
   out.lastElementChild.textContent=index>=0?phrases[index]:hint;
  }
  pad.querySelector('[data-leave]')?.addEventListener('click',leave);
  for(const button of grid){
   button.onpointerenter=button.onfocus=()=>show(button);
   button.onpointerleave=()=>{if(!out.classList.contains('dcChosen'))show(document.activeElement)};
   button.onblur=()=>{if(!out.classList.contains('dcChosen'))show(null)};
   button.onclick=()=>show(button,true);
   if(inField)button.oncontextmenu=event=>{event.preventDefault();show(button,true,true)};
  }
  pad.onkeydown=event=>{
   const index=grid.indexOf(event.target.closest('button'));
   if(event.altKey||event.ctrlKey||event.metaKey)return;
   if(event.key==='Escape'&&inField){
    event.preventDefault();event.stopPropagation();
    if(!event.repeat)leave();
    return;
   }
   const cols=inField?3:4;
   const offset={ArrowLeft:-1,ArrowRight:1,ArrowUp:-cols,ArrowDown:cols}[event.key];
   if(!offset)return;
   event.preventDefault();event.stopPropagation();
   const next=index<0?grid[0]:grid[index+offset]||(offset<0?controls[0]:null);
   next?.focus({preventScroll:true});
  };
  screen.replaceChildren(pad);
  if(inField)grid[0].focus({preventScroll:true});
 }
 if(town){
  screen.field='Call';
  screen.classList.add('dcOffline','dcTown');
  quickPad(false);
  screen.goBack=()=>close(true);
  return screen;
 }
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
  <div class="dcIntro" role="status"><h2>${over?'Off duty':'No signal'}</h2>
   <div>${over?'Match over. Choose New game to call again.':'Join a battleground to make team calls.'}</div></div>
  ${hangUp}`;
  if(over)screen.querySelector('.dcRadio').innerHTML=symbol('map',32);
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
  efc:'M12 22c2-3 8-7 8-13a8 8 0 1 0-16 0c0 6 6 10 8 13ZM9 9a3 3 0 1 1 6 0 3 3 0 1 1-6 0',
  sent:'M3 11 21 3l-8 18-2-8zM11 13 21 3',
  next:'m9 5 7 7-7 7'
 };
 const icon=(key,size=24)=>{
  const id={protect:'guard',Help:'backup','Take Mid':'mid','Cap Now':'cap'}[key]||key.toLowerCase();
  const entry=callShortcuts.find(row=>row[0]===id);
  return entry?callSymbol(entry,size):`<svg width="${size}" height="${size}" viewBox="0 0 24 24" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"><path d="${drawing[key]}"/></svg>`;
 };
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
   ${pads}<button class="dcAid" data-aid aria-label="Team calls. Open 12 support shortcuts">${callSymbol(callShortcuts[0],42)}<b>Team</b></button>${hangUp}`;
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
  if(screen.querySelector('.dcField')){render('[data-aid]');return}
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
  if('aid' in step){
   screen.classList.remove('dcLine');
   quickPad(true,back);
   return;
  }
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
