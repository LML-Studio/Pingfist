'use strict';

// One lifetime subscription for Home. Transport operations all go through the
// same player as the full screen, including queue consumption and failed loads.
function musicWidget(){
 const root=el('musicWidget'),player=musicPlayer;
 const commands={previous:'Previous',play:'Play',pause:'Pause',next:'Next'};
 const mixes={OpenWorld:'Open World',Dungeon:'Dungeon',Boss:'Boss',Fanfare:'Fanfare'};
 const get=key=>root.querySelector('[data-mw="'+key+'"]');
 root.innerHTML='<button data-mw="open">'+symbol('music',54)+'<span><b></b><small></small></span>'+symbol('next',19)+'</button>'+
  Object.entries(commands).map(([key,name])=>'<button data-mw="'+key+'" aria-label="'+name+'" title="'+name+'">'+musicGlyph(key,30)+'</button>').join('');
 const open=get('open'),play=get('play');
 root.onclick=event=>{
  const button=event.target.closest('button');
  if(!event.isTrusted||!button||button.disabled||app||mode==='off'||activeDemo||isLibrary())return;
  const action=button.dataset.mw;
  if(action==='open'||action==='play'&&play.dataset.launch==='true'){
   if(mode==='dock')change('open');
   openApp('music');
  }
  else if(action==='play')player.play();
  else if(action==='pause')player.stop();
  else if(action==='next')player.next();
  else if(action==='previous')player.previous();
 };
 let last;
 player.subscribe(s=>{
  const state=!s.auto?'off':s.error?'error':!s.volume?'muted':s.loading?'loading':s.suspended?'stopped':
   s.paused?'paused':s.playing?'playing':s.waiting?'waiting':'idle';
  const signature=[state,s.index,s.kind,s.queue.length,s.error,s.loading,s.playing].join('/');
  if(last===signature)return;
  last=signature;
  root.dataset.state=state;
  const track=player.tracks[s.index],active=s.loading||s.playing||s.paused;
  const status={off:'Music off · Open to enable',playing:'Now playing · '+mixes[s.kind],
   loading:'Loading preview',error:s.error,muted:'Music is muted',stopped:'Paused · Play restarts mix',
   waiting:mixes[s.kind]+' mix off',idle:'Choose a track',paused:'Paused'};
  open.querySelector('b').textContent=active?track.title:'SpotiFight';
  open.querySelector('small').textContent=status[state];
  open.title='Open SpotiFight · '+(active?track.title+' · '+track.artist+' · ':'')+status[state];
  const skip=s.auto&&s.volume&&!s.loading&&!s.suspended;
  get('previous').disabled=!skip||!active;
  get('next').disabled=!skip||(!active&&!s.queue.length);
  get('pause').disabled=!s.volume||!s.auto||!active&&!s.waiting;
  get('pause').title='Pause · Play starts a new track in the current mix';
  const launch=['off','muted','idle','waiting'].includes(state);
  play.dataset.launch=String(launch);
  play.title=launch?'Play · Open SpotiFight':s.error?'Retry playback':'Play';
  play.disabled=s.loading||s.playing&&!launch;
 });
}

// Both keys control only the existing tab player. A drag, interrupted press,
// changed phone posture or right click never changes the mix or sends a call.
function volumeKeys(){
 const level=el('level');
 let hide;
 for(const [id,delta] of [['volumeUp',5],['volumeDown',-5]]){
  const key=el(id);
  let arm;
  const cancel=()=>{arm=null};
  key.onpointerdown=e=>{
   arm=e.isPrimary&&!e.button?{x:e.clientX,y:e.clientY,id:e.pointerId,mode,app}:null;
  };
  key.onpointermove=e=>{
   if(arm&&Math.hypot(e.clientX-arm.x,e.clientY-arm.y)>8)cancel();
  };
  // A tap also fires pointerleave after release, before the synthetic click.
  key.onpointerleave=e=>{if(e.buttons&1)cancel()};
  key.onpointercancel=key.onblur=cancel;
  window.addEventListener('blur',cancel);
  key.onclick=e=>{
   const ready=arm;
   cancel();
   if(mode==='off'||activeDemo||e.button||!e.isTrusted)return;
   if(e.detail&&(!ready||ready.mode!==mode||ready.app!==app||e.pointerId>0&&ready.id!==e.pointerId||
      Math.hypot(e.clientX-ready.x,e.clientY-ready.y)>8))return;
   musicPlayer.setVolume(musicPlayer.state().volume+delta);
   level.textContent='Music  '+musicPlayer.state().volume+'%';
   level.hidden=false;
   clearTimeout(hide);
   hide=setTimeout(()=>level.hidden=true,1500);
  };
  musicPlayer.subscribe(s=>{
   const hint='Music volume '+(delta>0?'up':'down')+' · '+s.volume+'%';
   if(key.title!==hint){key.title=hint;key.setAttribute('aria-label',hint)}
  });
 }
}

// Independently observed estimates. A hidden tab never replays missed texts.
// Background tabs, powered-off phones and changing fields retire the callbacks.
const pickupPreview=(()=>{
 const buffs={
  regen:{title:'Restoration',span:30,tile:9,effect:'Recover health and mana over 10 seconds.',
   soon:'Ten seconds on Restoration. Save me a sip?',due:'Restoration might be back. Check the spot!'},
  berserk:{title:'Berserking',span:120,tile:8,effect:'Deal 30% more damage and take 10% more for 1 minute.',
   soon:'Berserking in about ten. Ready for round two?',due:'Berserking might be back. Go take a look!'}
 };
 const cells={},jobs={};
 let tip,bar,lastBuzz=-Infinity;
 function init(){
  tip=el('pickupTip');
  bar=el('picks');
  bar.dataset.buzz='0';
  for(const key of ['berserk','regen']){
   const buff=buffs[key];
   const cell=cells[key]=document.createElement('span');
   cell.tabIndex=0;
   cell.setAttribute('role','img');
   cell.hidden=true;
   cell.dataset.pickup=key;
   // The same compact glyphs as the add-on fallback, without client-only spell art.
   const region=[buff.tile%4*64,Math.floor(buff.tile/4)*64,64,64].join(' ');
   cell.innerHTML='<svg width="46" height="46" viewBox="'+region+'" aria-hidden="true"><image width="256" height="256" href="'+appArt.moves+'"/></svg><b></b>';
   const show=()=>{
    tip.textContent=buff.title+' · '+buff.effect+' '+(map===3||town||ended?'No estimate here.':
     'Your pickup starts a ~'+(map===1?90:buff.span)+' s estimate. '+(map===1?'The next buff is random. ':'')+'Check the spot at zero.');
    tip.hidden=false;
    cell.setAttribute('aria-describedby','pickupTip');
   };
   const hide=()=>{tip.hidden=true;cell.removeAttribute('aria-describedby')};
   cell.onmouseenter=cell.onfocus=cell.onclick=show;
   cell.onmouseleave=cell.onblur=hide;
   cell.onkeydown=e=>{if(e.key==='Escape')hide()};
   bar.append(cell);
  }
  document.addEventListener('visibilitychange',()=>{if(document.hidden)cancel()});
  window.addEventListener('pagehide',cancel);
 }
 function refresh(){
  if(!bar)return;
  let any=false;
  for(const [key,cell] of Object.entries(cells)){
   const seconds=Math.max(0,Math.ceil(((deadlines[key]||0)-Date.now())/1000));
   cell.hidden=!seconds||!hasSignal()||map===3||mode==='off';
   if(cell.hidden){
    if(cell.hasAttribute('aria-describedby'))cell.onblur();
    cell.querySelector('b').textContent='';
    continue;
   }
   any=true;
   const label='~'+Math.floor(seconds/60)+':'+String(seconds%60).padStart(2,'0');
   const value=cell.querySelector('b');
   if(value.textContent===label)continue;
   value.textContent=label;
   cell.classList.toggle('soon',seconds>0&&seconds<=10);
   cell.setAttribute('aria-label',buffs[key].title+', about '+seconds+' seconds');
  }
  if(bar.hidden===any){bar.hidden=!any;layout()}
 }
 function clear(key){
  const job=jobs[key];
  if(job){clearTimeout(job.soon);clearTimeout(job.due);clearTimeout(job.expire);delete jobs[key]}
  delete deadlines[key];
 }
 function cancel(){
  for(const key of Object.keys(buffs))clear(key);
  romance.retirePickups();
  if(tip)tip.hidden=true;
  refresh();
 }
 function observe(key,seconds){
  if(!hasSignal()||map===3||mode==='off'||document.hidden)return;
  clear(key);
  romance.retirePickups(key);
  const buff=buffs[key],span=seconds??(map===1?90:buff.span);
  const deadline=deadlines[key]=Date.now()+1000*span;
  const job=jobs[key]={};
  const partner=romance.prefs.enabled?romance.sender().cell:null;
  function remind(left){
   if(jobs[key]!==job)return;
   if(!left){
    delete deadlines[key];
    romance.retirePickups(key,true);
    job.expire=setTimeout(()=>{
     if(jobs[key]!==job)return;
     romance.retirePickups(key,true);
     delete jobs[key];
    },10000);
   }
   refresh();
   if(document.hidden||mode==='off'||!hasSignal()||Date.now()>deadline-1000*left+1250||
      !romance.prefs.enabled||partner!==romance.sender().cell||seconds===undefined&&pocket.waiting(partner))return;
   const text=map===1?(left?buff.title+' spot in ~10s. Random buff!':'Check your '+buff.title+' spot. New buff?'):left?buff.soon:buff.due;
   romance.reminder(key,left,text);
   if(!left&&performance.now()-lastBuzz>180){
    lastBuzz=performance.now();
    bar.dataset.buzz=String(Number(bar.dataset.buzz)+1);
    phoneSounds.pickup(phone);
    if(!reducedMotion())phone.animate([{translate:'0'},{translate:'-3px'},{translate:'3px'},{translate:'0'}],{duration:118,iterations:2});
   }
  }
  job.soon=setTimeout(()=>remind(10),(span-10)*1000);
  job.due=setTimeout(()=>remind(0),span*1000);
  refresh();
 }
 return {init,refresh,cancel,observe};
})();
