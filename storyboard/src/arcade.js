// Studio 11. All effects stay local. A single sound is chosen for each completed action.
const catalog={
 TapA:['Tap A','keys'],TapB:['Tap B','keys'],TapC:['Tap C','keys'],Focus:['Aim','keys'],
 Charge:['Charge','calls'],Call:['Call','calls'],Shield:['Warhorn','calls'],Blocked:['Blocked','calls'],Mend:['Heal','calls'],Cleanse:['Dispel','calls'],
 Knockout:['Killing blow','ko'],Double:['Double','ko'],Surge:['Streak','ko']
};
const mixNames={keys:'Interface',calls:'Tactical calls',ko:'Killing blows'};
const mix={keys:limit(prefs.keys,0,1,.53),calls:limit(prefs.calls,0,1,.9),ko:limit(prefs.ko,0,1,.82)};
let arcadeOn=prefs.arcade!==false,ambient=prefs.ambient!==false,bubbles=prefs.bubbles!==false;
let stamp=0,ac=null,master=null,activeCues={},nextPlay={},niceTry=false,lastCall=-1e6,lastKO=-1e6;
let bag=[],lastTap='';
const buffers={},bus={};
function tuneAudio(){
 if(!ac)return;
 const now=ac.currentTime;
 master.gain.setTargetAtTime(quiet?0:volume,now,.01);
 for(const k in mix)bus[k].gain.setTargetAtTime(mix[k],now,.009);
}
function unlock(){
 if(quiet||!window.AudioContext)return;
 if(!ac){
  try{
   ac=new AudioContext({latencyHint:'interactive'});
   master=ac.createGain();master.gain.value=volume;master.connect(ac.destination);
   for(const k in mix){bus[k]=ac.createGain();bus[k].gain.value=mix[k];bus[k].connect(master)}
   for(const name in catalog){
    const bytes=Uint8Array.from(atob(fxBank[name==='Charge'?'Call':name]),c=>c.charCodeAt(0));
    buffers[name]=ac.decodeAudioData(bytes.buffer).catch(()=>null)
   }
  }catch{ac=null;return}
 }
 if(ac.state==='suspended')ac.resume().catch(()=>{})
}
function stopCue(k){
 nextPlay[k]=(nextPlay[k]||0)+1;
 const prev=activeCues[k];if(!prev)return;
 const t=ac.currentTime;
 prev.gain.gain.cancelScheduledValues(t);prev.gain.gain.setTargetAtTime(0,t,.006);
 try{prev.src.stop(t+.03)}catch{}
 delete activeCues[k]
}
function silence(){
 for(const k of Object.keys(mix))stopCue(k);
 lastCall=lastKO=-1e6
}
function duckKo(time){
 const k=activeCues.ko;if(!k)return;
 const v=k.gain.gain;v.cancelScheduledValues(time);v.setTargetAtTime(.18,time,.012);
 v.setTargetAtTime(k.level,time+.32,.095)
}
function play(name){
 stamp++;
 if(quiet||document.hidden||!volume)return;
 if(name==='Tap'){
  if(!bag.length){
   bag=['TapA','TapB','TapC'];
   for(let i=2;i;i--){const j=Math.floor(Math.random()*(i+1));[bag[i],bag[j]]=[bag[j],bag[i]]}
   if(bag[2]===lastTap)[bag[0],bag[2]]=[bag[2],bag[0]]
  }
  lastTap=name=bag.pop()
 }
 const group=catalog[name]?.[1];if(!group||!mix[group])return;
 unlock();
 if(!ac||!buffers[name]){if(!niceTry)toast('Audio unavailable. Visual cues are still on.');niceTry=true;return}
 const when=performance.now();
 if(name==='Shield'||name==='Charge'){
  if(when<field.gate){if($('#mixNotice'))$('#mixNotice').textContent='Tactical sound ready in '+Math.ceil((field.gate-when)/1000)+'s';return}
  field.gate=when+5000
 }
 if(group==='ko'&&when-lastKO<175)return;
 if(group==='ko')lastKO=when;
 if(group==='calls')lastCall=when;
 stopCue(group);
 const seq=nextPlay[group];
 buffers[name].then(data=>{
  if(seq!==nextPlay[group]||quiet||document.hidden||!mix[group]||!volume)return;
  if(!data){if(!niceTry)toast('Could not decode sound.');niceTry=true;return}
  const src=ac.createBufferSource(),gain=ac.createGain(),t=ac.currentTime;
  src.buffer=data;
  const level=({TapB:1.38,Blocked:.68,Shield:.86,Surge:.86})[name]||1;
  gain.gain.value=level;
  src.connect(gain);gain.connect(bus[group]);
  activeCues[group]={src,gain,level};
  if(group==='calls'||group==='ko'&&performance.now()-lastCall<340)duckKo(t);
  src.onended=()=>{src.disconnect();gain.disconnect();if(activeCues[group]?.src===src)delete activeCues[group]};
  src.start()
 })
}
function soundSwitch(on){
 quiet=!on;if(quiet)silence();else unlock();
 tuneAudio();save();stageTop();
 if(!quiet)play('Tap')
}
// Original lettering and a torn impact silhouette. The overlay never owns input or chat.
const koDrawing = `<svg viewBox="0 0 600 320" aria-hidden="true" focusable="false">
 <defs>
  <linearGradient id="koLeftInk" x1="0" y1="0" x2="0" y2="1">
   <stop stop-color="#fff"/><stop offset=".49" stop-color="#fff9d7"/><stop offset=".5" stop-color="#ffdf55"/><stop offset="1" stop-color="#ff9c18"/>
  </linearGradient>
  <linearGradient id="koRightInk" x1=".25" y1=".1" x2=".34" y2="1">
   <stop stop-color="#fff98c"/><stop offset=".44" stop-color="#ffdc0a"/><stop offset=".45" stop-color="#ffb500"/><stop offset="1" stop-color="#ff5727"/>
  </linearGradient>
  <pattern id="koSpots" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(30)">
   <circle cx="4" cy="4" r="2.7" fill="#250826"/>
  </pattern>
  <path id="koBurst" d="M18 152L140 139 48 61 201 109 165 32 272 88 297 4 334 82 441 19 414 89 566 34 489 123 592 117 493 175 561 209 466 213 496 290 367 239 328 308 291 253 170 299 194 233 27 272 106 195 5 190 119 167Z"/>
  <path id="koK" d="M106 76L178 70 176 137 220 72 298 66 220 152 267 234 190 239 166 183 163 238 98 242Z"/>
  <path id="koO" fill-rule="evenodd" d="M368 70L441 66Q481 69 484 103L480 190 439 234 354 238Q317 235 318 202L324 108ZM397 112L382 127 377 187 402 186 418 172 423 112Z"/>
  <path id="koDot" d="M274 199L311 195 310 232 299 241 266 241 266 211Z"/>
  <path id="koStar" d="M0-28L6-7 25 0 6 6 0 27 -6 6 -24 0 -6-7Z"/>
 </defs>
 <g class="koShock">
  <use href="#koBurst" fill="#130620" stroke="#130620" stroke-width="10" stroke-linejoin="round"/>
  <use href="#koBurst" fill="var(--ko-edge)" stroke="#fff3ae" stroke-width="3"/>
  <use href="#koBurst" fill="url(#koSpots)" opacity=".55"/>
  <path fill="#250c36" d="M12 226L83 168 23 167 192 100 82 49 254 109 338 68 466 96 584 76 482 165 560 166 476 197 544 253 329 221 231 273 241 231Z"/>
  <path fill="#ffe31f" d="M2 116L152 130 125 141ZM412 111L584 67 481 113ZM158 199L21 254 148 225ZM438 198L598 224 475 194Z"/>
 </g>
 <g transform="translate(34 0) skewX(-12)" stroke-linejoin="round">
  <g class="koKnuckle">
   <g stroke="#120718" stroke-width="23"><use href="#koK" y="14"/><use href="#koDot" y="14"/></g>
   <g fill="#f0206e" stroke="#f0206e" stroke-width="12"><use href="#koK" y="9"/><use href="#koDot" y="9"/></g>
   <g stroke="#190522" stroke-width="15" paint-order="stroke fill" fill="url(#koLeftInk)"><use href="#koK"/><use href="#koDot"/></g>
   <path fill="#fff" d="M111 81L168 76 118 89 108 156ZM225 78L274 73 224 86 201 110Z"/>
   <path fill="#c95812" opacity=".55" d="M107 217L151 222 121 225 108 233ZM187 204L240 224 201 219Z"/>
  </g>
  <g class="koOrbit">
   <g stroke="#120718" stroke-width="23"><use href="#koO" y="14"/><use href="#koDot" x="218" y="12"/></g>
   <g fill="#f0206e" stroke="#f0206e" stroke-width="12"><use href="#koO" y="9"/><use href="#koDot" x="218" y="9"/></g>
   <g stroke="#190522" stroke-width="15" paint-order="stroke fill" fill="url(#koRightInk)"><use href="#koO"/><use href="#koDot" x="218"/></g>
   <path fill="#fffbc9" d="M371 77L448 72 379 84 334 120 334 111ZM497 206L521 203 492 214Z"/>
   <path fill="#d34228" d="M333 202L352 222 440 214 432 227 352 232 332 226Z"/>
  </g>
 </g>
 <g fill="#fffce3" stroke="#18061d" stroke-width="7" paint-order="stroke fill">
  <g transform="translate(145 86)"><use href="#koStar" class="koTwinkle"/></g>
  <g transform="translate(472 188) scale(.8)"><use href="#koStar" class="koTwinkle"/></g>
 </g>
</svg>`;
let koDuration = [0,3,4,5].includes(prefs.koDuration) ? prefs.koDuration : 3;
let koStamp=null, koExpiry;
function clearStamp(){
 clearTimeout(koExpiry);
 koStamp?.remove();
 koStamp=null;
}
// Keep the initial hit centered. Fit the resting mark between visible HUD controls.
function fitStamp(stamp){
 const w=stamp.getBoundingClientRect().width;
 const cx=innerWidth/2,cy=innerHeight/2;
 const avoid=all('#rig button,.heatMark,.edgeGrip,#allyAlert,#callSpeech,#koBalloon,#top,#bottom,.miniTop,.recovery,.launcher')
   .map(el=>el.getBoundingClientRect()).filter(r=>r.width&&r.height);
 let best=Infinity, fit;
 for(const scale of [.66,.56,.46,.38,.31,.24]){
  if(w*scale<96&&scale!==.66)break;
  const hw=w*scale*.52+3,hh=w*scale*.32+3;
  const shrink=(.66-scale)*w*.50;
  for(let dy=0;dy<=Math.min(cy-hh,cy*.6);dy+=8){
   if(dy+shrink>=best)break;
   for(const y of dy?[cy-dy,cy+dy]:[cy]){
    const row=avoid.filter(r=>r.top<y+hh&&r.bottom>y-hh);
    const bounds=[cx,...row.flatMap(r=>[r.left-hw,r.right+hw])];
    for(const x of bounds){
     const cost=shrink+Math.abs(x-cx)*1.1+dy;
     if(cost>=best||x<hw||x>innerWidth-hw||Math.abs(x-cx)>cx*.44)continue;
     if(row.some(r=>r.left<x+hw-.01&&r.right>x-hw+.01))continue;
     fit=[x-cx,y-cy,scale];best=cost;
    }
   }
  }
  if(!best)break;
 }
 if(!fit)fit=[0,0,.35];
 stamp.style.setProperty('--ko-rest','translate('+fit[0]+'px,'+fit[1]+'px) rotate(-6deg) scale('+fit[2]+')');
}
function showStamp(tier){
 clearStamp();
 if(!koDuration)return;
 const stamp=document.createElement('div');
 stamp.id='koStamp';
 stamp.setAttribute('aria-hidden','true');
 stamp.style.setProperty('--ko-edge',['#ff2480','#22e5fb','#ff782d'][tier]);
 stamp.style.setProperty('--ko-life',koDuration+'s');
 stamp.innerHTML=koDrawing;
 koStamp=stamp;
 document.body.append(stamp);
 if(!bubbles||fieldSpeaking())fitStamp(stamp);
 koExpiry=setTimeout(clearStamp,koDuration*1000);
}

function audioMenu(){
 const check=(id,ok,label)=>'<label><input type="checkbox" id="'+id+'" '+(ok?'checked':'')+'> '+label+'</label>';
 const slider=(k,val,label)=>'<label>'+label+' <output>'+Math.round(val*100)+' %</output><input id="'+k+'" type="range" min="0" max="100" value="'+Math.round(val*100)+'"></label>';
 return h('Mixer',check('sound',!quiet,'Enable sound')+slider('volume',volume,'Master volume')+
 '<p class="explain" id="mixNotice" role="status">Silent hover. Warhorn and Charge share a five-second cooldown. The storyboard uses public effects.</p>')+
 Object.keys(mix).map(g=>h(mixNames[g],slider('mix-'+g,mix[g],'Volume')+
 line(Object.entries(catalog).filter(([,v])=>v[1]===g).map(([name,v])=>b('listen',name,svg('sound')+v[0],'','Listen · '+v[0])).join('')))).join('')+
 h('Animations','<div class="selector"><label for="koDuration">Center K.O.</label><select id="koDuration">'+
 [0,3,4,5].map(sec=>'<option value="'+sec+'" '+(sec===koDuration?'selected':'')+'>'+(sec?sec+' s':'Off')+'</option>').join('')+
 '</select></div>'+check('bubbles',bubbles,'Portrait bubbles for calls and K.O.s')+check('arcade',arcadeOn,'Sparks and impacts')+check('ambient',ambient,'Flames, pickups and glints')+check('quiet',mutedMotion,'Reduce motion')+
 help('Press K to try a private K.O. Press again within four seconds to start a streak. This demo sends no chat and leaves match scores alone. System motion preferences apply.')+
 line(b('tryko',0,'Try on map','go')+(m===3?'':b('tryfire',0,'Show a ready Berserker buff'))))+
 line(b('close',0,'Back to map'))
}
function previewCue(name){
 if(!Object.hasOwn(catalog,name))return;
 if(quiet||!volume||!mix[catalog[name][1]]){
  const label=$('#mixNotice');if(label)label.textContent='Sound is muted or volume is at zero. Check the mixer.';return
 }
 if($('#mixNotice'))$('#mixNotice').textContent=catalog[name][0]+' · preview';
 play(name)
}
const mediaReduce=matchMedia('(prefers-reduced-motion: reduce)');
const still=()=>mutedMotion||mediaReduce.matches;
const canFx=()=>arcadeOn&&!still()&&!document.hidden;
const stageFX=document.createElement('div');
stageFX.id='stageFx';stageFX.setAttribute('aria-hidden','true');
document.body.append(stageFX);
function sparks(x,y,n=9,tone='#ffde16',power=1){
 if(!canFx()||sheet.open||!isFinite(x+y))return;
 const box=document.createElement('div');
 box.className='comicBurst';box.style.cssText='left:'+x+'px;top:'+y+'px;--tone:'+tone;
 while(stageFX.childElementCount>=4)stageFX.firstElementChild.remove();
 for(let k=0;k<n;k++){
  const angle=360*(k+Math.random()*.55)/n;
  const s=document.createElement('i');
  s.className=['popStar','popLine','popDot','popLine'][k%4];
  s.style.cssText='--angle:'+angle+'deg;--reach:'+Math.round((28+Math.random()*39)*power)+'px;--size:'+Math.round((4+Math.random()*8)*power)+'px;--life:'+(275+Math.random()*195)+'ms';
  box.append(s)
 }
 stageFX.append(box);setTimeout(()=>box.remove(),510)
}
function markClick(el,event){
 if(!canFx()||sheet.open||!el)return;
 const r=el.getBoundingClientRect();
 const point=event?.detail&&event.clientX>0;
 if(!r.width&&!point)return;
 const key=el.dataset.val;
 const color=key==='heal'?'#67ffb7':key==='dispel'?'#7aefff':el.classList.contains('friend')?'#52eaff':'#ffdf1b';
 sparks(point?event.clientX:r.left+r.width*.5,point?event.clientY:r.top+r.height*.43,el.closest('.punches,.selfCare')?10:6,color,mode?.64:.84)
}
function accent(el,cls){
 if(!el||!canFx())return;
 el.classList.remove(cls);void el.offsetWidth;el.classList.add(cls);
 setTimeout(()=>el.classList.remove(cls),620)
}
function touchBonus(p){
 const has=p&&p.state!==0&&(!p.until||p.until>Date.now());
 return has?(p.state===3?'ready':'spent'):'unknown'
}
const flames='<i class="auraFire" aria-hidden="true"><i></i><i></i><i></i><b></b><b></b><b></b></i>';
function decorateBonus(){
 for(const tag of all('.inkMap [data-tick]')){
  const el=tag.parentElement,p=boosts[m][+tag.dataset.tick];
  if(!p||m===1&&!p.state)continue;
  el.dataset.heat=touchBonus(p);
  el.classList.add(p.icon===8?'powerFire':p.icon===9?'powerLeaf':'powerRush');
  if(p.icon===8)el.insertAdjacentHTML('afterbegin',flames);
 }
}
function readyBonus(){
 if(m===3)return;
 let i=boosts[m].findIndex(o=>o.icon===8);if(i<0&&m===1)i=selected>=0&&boosts[m][selected]?selected:0;if(i<0)return;
 const p=boosts[m][i];p.icon=8;p.state=3;p.until=0;currentBoost=i;
 sheet.close();adjust(true);
 const target=$('[data-tick="'+i+'"]')?.parentElement;
 if(target){const r=target.getBoundingClientRect();sparks(r.left+r.width*.5,r.top+r.height*.35,12,'#ff8c09',.85)}
 toast('Berserker ready · simulation')
}

// The scoreboard, Nearby Pressure and the shared chat quota never generate a celebration.
const quips=[
 ['Fast travel,','on the house!'],['That one','had style.'],['Queue up','the replay!'],['Did I just','crit in cursive?'],['Signed, sealed,','respawned.'],['I do my own','stunts.']
];
const doubles=[['Two for one?','Keep the change!'],['Twice as nice.','Next!'],['Oh good,','a combo!']];
const runs=[['Somebody','clip that!'],['I’m gonna need','a bigger cape.'],['Is this thing','on fire?!'],['Okay, now','I’m warmed up.']];
const regional=[['Gulch express,','all aboard!'],['Fresh off','the anvil!'],['Surf’s up,','champ!'],['Snow day?','Showtime!']];
const turns=[0,0,0];
let comboAt=-1e6,comboCount=0,kTimer,kBubble=null;
const kBadge='<svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 0L2 9H7L5 16L15 6H9Z"/></svg>';
function koButton(){
 return b('ko',0,kBadge+'<span>KO</span>','testKO','Test a killing blow · K','aria-keyshortcuts="K" '+(prepare>Date.now()||!fieldVisible()?'disabled':''))
}
function endKo(reset=false){
 clearTimeout(kTimer);kBubble?.remove();kBubble=null;
 if(reset){clearStamp();comboAt=-1e6;comboCount=0;stopCue('ko')}
}
function placeKo(){
 if(!kBubble){if(koStamp)fitStamp(koStamp);return;}
 if(!active&&mode)return endKo(true);
 const ref=$(mode?'.miniTop .face':'.visual .face');if(!ref)return endKo(true);
 const p=ref.getBoundingClientRect(),bar=$('.combo').getBoundingClientRect(),nav=$('#top').getBoundingClientRect();
 const maxW=innerWidth-30,space=p.top-Math.max(8,nav.bottom);
 let w=mode?204:limit(bar.width*.47,180,257),x=p.left+p.width*.84,y,edge='down',tilt=-6;
 const compactBar=mode?$('.miniTop').getBoundingClientRect():null;
 if(mode&&compactBar.left>w+36){
  edge='side';tilt=4;x=compactBar.left-w-16;y=p.top+3
 }else if(mode&&innerWidth-compactBar.right>w+34){
  edge='other';tilt=-5;x=compactBar.right+15;y=p.top+5
 }else if(mode&&innerWidth<=750){
  w=Math.min(innerWidth*.43,153);x=p.left+p.width*.68;y=compactBar.top-w*.41-5;edge='down';tilt=-2
 }else if(!mode&&(innerWidth<=750||space<76)){
  const h=$('.headword').getBoundingClientRect();w=Math.min(187,bar.width*.45);x=h.left-3;y=h.top-18;edge='name';tilt=-4
 }else{
  if(space<115)w=Math.min(w,Math.max(168,space*1.94));
  y=p.top-w*.448+5;
 }
 if(p.top>innerHeight-28||p.bottom<18||y<2){
  w=Math.min(212,maxW);x=(innerWidth-w)/2;y=12;edge='free';tilt=-2
 }
 w=Math.min(maxW,w);x=limit(x,12,innerWidth-w-26);
 kBubble.style.cssText='--kw:'+w+'px;--tilt:'+tilt+'deg;top:'+Math.round(limit(y,7,innerHeight-w*.45-8))+'px;left:'+Math.round(x)+'px';
 kBubble.dataset.tail=edge;
 if(koStamp)fitStamp(koStamp);
}
function knockout(){
 if(document.hidden||sheet.open||qBoard.open||prepare||fan||!fieldVisible()||holding?.drag)return;
 const now=performance.now();
 comboCount=now-comboAt<4000?comboCount+1:1;comboAt=now;
 const tier=Math.min(2,comboCount-1);
 const lines=[quips.concat([regional[m]]),doubles,runs][tier],idx=turns[tier]++%lines.length;
 const [a,z]=lines[idx],tag=['Killing blow','Double KO','Combo ×'+comboCount][tier];
 endKo(false);fieldHit();accent($('.visual .face'),'heroHit');
 play(['Knockout','Double','Surge'][tier]);
 showStamp(tier);
 if(!bubbles||fieldSpeaking())return;
 const el=document.createElement('div');kBubble=el;
 el.id='koBalloon';el.className='level'+tier;el.setAttribute('role','status');
 el.innerHTML='<div class="koArt"><div class="koShell"><i>'+kBadge+tag+'</i><span>'+a+'</span><strong>'+z+'</strong><em>'+(tier===0?'!!':tier===1?'×2':'×'+comboCount)+'</em></div></div>';
 document.body.append(el);placeKo();
 const r=el.getBoundingClientRect(),color=['#ffe014','#66f5ff','#ff68b2'][tier];
 sparks(r.left+r.width*.12,r.top+r.height*.69,10+tier*3,color,mode?.8:1.15);
 sparks(r.right-9,r.top+r.height*.25,8+tier*3,color,mode?.7:1);
 accent($(mode?'.miniTop>.face':'.visual .face'),'heroHit');
 kTimer=setTimeout(()=>endKo(),2150)
}
function refreshFx(){
 document.body.classList.toggle('noIdle',!ambient);
 document.body.classList.toggle('noHits',!arcadeOn);
 document.body.classList.toggle('quiet',mutedMotion);
 if(still()||!arcadeOn)stageFX.replaceChildren()
}
window.addEventListener('scroll',placeKo,{passive:true});
window.addEventListener('resize',placeKo);
document.addEventListener('visibilitychange',()=>{
 document.body.classList.toggle('pausedFx',document.hidden);
 if(document.hidden){silence();endKo(true);stageFX.replaceChildren()}
});
mediaReduce.addEventListener('change',refreshFx);
for(const key of ['keydown','pointerdown'])document.addEventListener(key,unlock,{capture:true,passive:true});
