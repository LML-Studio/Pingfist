// Atelier 11. All effects stay local. A single sound is chosen for each completed action.
const catalog={
 TapA:['Clic A','keys'],TapB:['Clic B','keys'],TapC:['Clic C','keys'],Focus:['Ciblage','keys'],
 Call:['Appel','calls'],Shield:['Aide','calls'],Blocked:['Refus','calls'],Mend:['Heal','calls'],Cleanse:['Dispel','calls'],
 Knockout:['Killing blow','ko'],Double:['Double','ko'],Surge:['Série','ko']
};
const mixNames={keys:'Interface',calls:'Appels tactiques',ko:'Coups décisifs'};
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
    const bytes=Uint8Array.from(atob(fxBank[name]),c=>c.charCodeAt(0));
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
 if(!ac||!buffers[name]){if(!niceTry)toast('Audio indisponible. Les repères visuels restent actifs.');niceTry=true;return}
 const when=performance.now();
 if(group==='ko'&&when-lastKO<175)return;
 if(group==='ko')lastKO=when;
 if(group==='calls')lastCall=when;
 stopCue(group);
 const seq=nextPlay[group];
 buffers[name].then(data=>{
  if(seq!==nextPlay[group]||quiet||document.hidden||!mix[group]||!volume)return;
  if(!data){if(!niceTry)toast('Son non décodé.');niceTry=true;return}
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
function audioMenu(){
 const check=(id,ok,label)=>'<label><input type="checkbox" id="'+id+'" '+(ok?'checked':'')+'> '+label+'</label>';
 const slider=(k,val,label)=>'<label>'+label+' <output>'+Math.round(val*100)+' %</output><input id="'+k+'" type="range" min="0" max="100" value="'+Math.round(val*100)+'"></label>';
 return h('Mixage',check('sound',!quiet,'Activer le son')+slider('volume',volume,'Volume général')+
 '<p class="explain" id="mixNotice" role="status">Le survol reste silencieux. Un appel atténue la célébration.</p>')+
 Object.keys(mix).map(g=>h(mixNames[g],slider('mix-'+g,mix[g],'Volume')+
 line(Object.entries(catalog).filter(([,v])=>v[1]===g).map(([name,v])=>b('listen',name,svg('sound')+v[0],'','Écouter · '+v[0])).join('')))).join('')+
 h('Animations',check('bubbles',bubbles,'Bulle personnelle pour les coups décisifs')+check('arcade',arcadeOn,'Éclats et impacts')+check('ambient',ambient,'Flammes, bonus et reflets')+check('quiet',mutedMotion,'Réduire les mouvements')+
 help('Sur la carte, la touche K simule un coup décisif. Répète-la dans les quatre secondes pour la série. Sans appel ni changement du score. Les animations respectent aussi les préférences du système.')+
 line(b('tryko',0,'Essayer sur la carte','go')+(m===3?'':b('tryfire',0,'Simuler un Berserker prêt'))))+
 line(b('close',0,'Retour au terrain'))
}
function previewCue(name){
 if(!Object.hasOwn(catalog,name))return;
 if(quiet||!volume||!mix[catalog[name][1]]){
  const label=$('#mixNotice');if(label)label.textContent='Son coupé ou volume à zéro. Vérifie le mixage.';return
 }
 if($('#mixNotice'))$('#mixNotice').textContent=catalog[name][0]+' · écoute locale';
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
 toast('Berserker disponible · simulation')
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
 return b('ko',0,kBadge+'<span>KO</span>','testKO','Simuler un Killing Blow · K','aria-keyshortcuts="K" '+(prepare>Date.now()||mode&&!active?'disabled':''))
}
function endKo(reset=false){
 clearTimeout(kTimer);kBubble?.remove();kBubble=null;
 if(reset){comboAt=-1e6;comboCount=0;stopCue('ko')}
}
function placeKo(){
 if(!kBubble)return;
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
}
function knockout(){
 if(document.hidden||sheet.open||prepare||fan||mode&&!active||holding?.drag)return;
 const now=performance.now();
 comboCount=now-comboAt<4000?comboCount+1:1;comboAt=now;
 const tier=Math.min(2,comboCount-1);
 const lines=[quips.concat([regional[m]]),doubles,runs][tier],idx=turns[tier]++%lines.length;
 const [a,z]=lines[idx],tag=['Killing blow','Double KO','Combo ×'+comboCount][tier];
 endKo(false);
 play(['Knockout','Double','Surge'][tier]);
 if(!bubbles)return;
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
