'use strict';

// Local, nonmusical effects for the storyboard only. One mono buffer per gesture.
// No samples, device access, text inspection or network requests.
const phoneSounds=(()=>{
 const prefKey='pingfist.phone.feedback.v1';
 const Context=window.AudioContext||window.webkitAudioContext;
 let enabled=true,volume=38,started=false,context,master,unavailable=!Context;
 let ringTimer,ringSource,ringEnd,ringDeadline=0,lastSample=-Infinity,unlocked=false;
 let buzzDevice,buzzSource;
 const clips=new Map(),active=new Set();
 let localOnly=false;
 try{
  const saved=JSON.parse(localStorage.getItem(prefKey));
  if(typeof saved?.enabled==='boolean')enabled=saved.enabled;
  if(Number.isInteger(saved?.volume)&&saved.volume>=0&&saved.volume<=100)volume=saved.volume;
 }catch{localOnly=true}
 function save(){
  try{localStorage.setItem(prefKey,JSON.stringify({enabled,volume}));localOnly=false}
  catch{localOnly=true}
 }
 // Length, initial resonance, glide, grit, amplitude, damping, rebound.
 // Irregular pitch falls and short filtered noise create a mechanical sound.
 const types={
  static:[2.2,0,0,1,.067,0,0],
  key:[.031,935,-440,.35,.14,6,0],
  tap:[.047,814,-480,.33,.25,6,0],
  back:[.065,650,-450,.17,.24,5,0],
  toggle:[.068,1250,-920,.41,.21,6,.023],
  open:[.087,370,543,.09,.29,6,0],
  hardware:[.07,475,-298,.48,.31,6,.024],
  buzz:[.435,124,27,.13,.32,1.3,.24],
  swipe:[.108,490,-310,.88,.21,3,0],
  mark:[.066,1130,-738,.22,.25,5,0],
  dispatch:[.121,493,833,.16,.28,5,0],
  shutter:[.129,352,-173,.84,.42,6,.052],
  message:[.148,984,-590,.034,.24,5,.052],
  alarm:[.345,1247,-290,.03,.38,5,.129]
 };
 function synth(kind){
  if(clips.has(kind))return clips.get(kind);
  const [duration,hz,slide,noise,amp,decay,echo]=types[kind];
  const rate=context.sampleRate,b=context.createBuffer(1,Math.ceil(duration*rate),rate);
  const samples=b.getChannelData(0);
  let random=623;
  const strike=(start,strength)=>{
   let phase=0,smooth=0;
   // Leave a quiet gap between the two motor pulses in the same buffer.
   const first=Math.floor(start*rate),length=samples.length-(kind==='buzz'?Math.floor(echo*rate):first);
   for(let i=0;i<length;i++){
    const u=i/length,t=i/rate;
    const attack=kind==='buzz'?0.018:kind==='swipe'?0.028:kind==='alarm'?0.005:0.0014;
    const envelope=Math.min(1,t/attack)*Math.exp(-decay*u)*Math.min(1,(1-u)*15);
    random=(Math.imul(random,1664525)+1013904223)>>>0;
    const white=random/2147483648-1;
    smooth+=(white-smooth)*(kind==='swipe'?0.23:0.55);
    phase+=Math.PI*2/rate*(hz+slide*(1-Math.exp(-4*u)));
    const body=.78*Math.sin(phase)+.22*Math.sin(phase*2.37);
    const level=kind==='static' ? .36+.23*Math.sin(6*t)**2+.41*Math.sin(13*t)**22:1;
    samples[first+i]+=amp*strength*envelope*((1-noise)*body+noise*smooth)*level;
   }
  };
  strike(0,1);
  if(echo)strike(echo,kind==='alarm'||kind==='buzz'?0.93:0.58);
  clips.set(kind,b);return b;
 }
 function hush(source){
  try{source?.stop()}catch{}
  active.delete(source);
 }
 function stopRing(){
  clearInterval(ringTimer);clearTimeout(ringEnd);ringDeadline=0;
  hush(ringSource);ringSource=null;
 }
 function stopBuzz(){
  if(pending==='buzz')pending='';
  if(buzzDevice)delete buzzDevice.dataset.buzz;
  buzzDevice=null;
  hush(buzzSource);buzzSource=null;
 }
 function update(){
  const panel=document.getElementById('soundPanel');
  const toggle=panel?.querySelector('#soundEnabled');
  if(!toggle)return;
  toggle.checked=enabled;toggle.disabled=unavailable;
  panel.querySelector('#soundVolume').disabled=!enabled||unavailable;
  panel.querySelector('#soundVolume').value=volume;
  panel.querySelector('#soundTest').disabled=!enabled||!volume||unavailable;
  panel.querySelector('output').textContent=volume+'%';
  const info=panel.querySelector('.soundStatus');
  info.textContent=unavailable?'Audio unavailable in this browser.':localOnly?'Sound preferences last for this visit only.':'';
  info.hidden=!info.textContent;
 }
 function setGain(){
  if(master)master.gain.value=enabled?volume/100:0;
  if(!volume||!enabled){
   stopRing();
   for(const source of active)hush(source);
  }
 }
 function connect(){
  if(!unlocked||unavailable||!volume||!enabled)return false;
  if(!context||context.state==='closed'){
   context=new Context({latencyHint:'interactive'});
   master=context.createGain();
   master.connect(context.destination);setGain();clips.clear();
  }
  return true;
 }
 let scanner;
 function play(kind,device=buzzDevice){
  try{
   if(kind==='static'&&(document.hidden||!device?.isConnected||device!==document.getElementById('guardRadio')))return;
   if(kind==='buzz'&&(document.hidden||!device?.isConnected||device!==buzzDevice))return;
   if(!connect())return;
   if(context.state!=='running'){
    const stamp=performance.now(),deadline=ringDeadline;
    context.resume().then(()=>{
     if(context.state==='running'&&performance.now()-stamp<240&&
        (kind!=='alarm'||(ringDeadline&&deadline===ringDeadline)))play(kind,device);
    }).catch(()=>{});
    return;
   }
   // Bound work even during a sustained key repeat or rapid scrubbing.
   if(active.size>=8)hush(active.values().next().value);
   const voice=context.createBufferSource();
   voice.buffer=synth(kind);voice.connect(master);
   active.add(voice);
   voice.onended=()=>{active.delete(voice);voice.disconnect()};
   if(kind==='alarm')ringSource=voice;
   if(kind==='static'){hush(scanner);scanner=voice}
   if(kind==='buzz')buzzSource=voice;
   if(kind==='buzz'&&device===document.getElementById('handset'))voice.start(0,0,.18);
   else voice.start();
  }catch{
   unavailable=true;stopRing();update();
  }
 }
 function ring(){
  if(!unlocked||!enabled||!volume||unavailable||ringDeadline)return;
  ringDeadline=performance.now()+5700;
  let count=0;
  function chime(){
   if(count>=6||performance.now()>=ringDeadline){stopRing();return}
   count++;play('alarm');
  }
  ringTimer=setInterval(chime,950);ringEnd=setTimeout(stopRing,5700);
  chime();
 }
 function settings(){
  const group=document.createElement('section');
  group.className='soundSettings';group.setAttribute('aria-label','Phone sounds');
  group.innerHTML='<label for="soundEnabled">Phone sounds</label>'+
   '<input id="soundEnabled" type="checkbox" role="switch">'+
   '<div class="soundMix"><svg width="20" height="20" viewBox="0 0 24 24" aria-hidden="true" fill="currentColor">'+
   '<path d="M3 8h4l6-5v18l-6-5H3z"/><path d="M16 8q4 4 0 8m3-11q7 7 0 14" stroke="currentColor" stroke-width="2" fill="none" stroke-linecap="round"/></svg>'+
   '<input id="soundVolume" type="range" min="0" max="100" step="1" aria-label="Phone volume">'+
   '<output for="soundVolume"></output><button type="button" id="soundTest">Test</button></div>'+
   '<small class="soundStatus" role="status" hidden></small>';
  const input=group.querySelector('#soundVolume');
  group.querySelector('#soundEnabled').onchange=e=>{
   enabled=e.target.checked;setGain();save();update();if(enabled)play('toggle');
  };
  input.oninput=()=>{
   volume=input.valueAsNumber;setGain();update();
   if(performance.now()-lastSample>84){play('tap');lastSample=performance.now()}
  };
  input.onchange=save;
  group.querySelector('#soundTest').onclick=()=>play('dispatch');
  queueMicrotask(update);
  return group;
 }
 // A tap can also swap desktops, dismiss a panel or trigger a submit.
 // Give the original control priority and merge those follow-up events.
 let pending='',timer=0;
 function cue(kind,fallback=false){
  if(!unlocked||!volume||!enabled||unavailable)return;
  if(!pending||!fallback)pending=kind;
  if(timer)return;
  timer=setTimeout(()=>{
   const effect=pending;pending='';timer=0;
   if(effect)play(effect);
  },0);
 }
 function init(){
  const stage=document.getElementById('stage');
  if(started||!stage)return;
  started=true;
  const activate=e=>{if(e.isTrusted)unlocked=true};
  // Keyboard activation uses button clicks and text input events. No keys,
  // characters, field contents or message values are read by the sound layer.
  for(const type of ['pointerdown','keydown','click','change','input'])document.addEventListener(type,activate,true);
  const inside=node=>node?.closest?.('#studio,#capture,#timepieceAlert');
  document.addEventListener('click',e=>{
   const node=e.target.closest?.('button,a,summary,#capture');
   if(!node||!inside(node)||node.closest('#soundPanel')||node.disabled)return;
   // Mode and launcher changes are observed below, including a long press
   // where browsers synthesize a click on the newly opened sheet.
   if(node.matches('#volumeUp,#volumeDown,#power,#launcher,#pageOne,#pageTwo,[data-launcher]'))return;
   if(node.matches('#gesture')&&document.getElementById('desktops')?.hidden===false)return;
   if(node.closest('.lxSheet')&&e.defaultPrevented)return;
   if(node.closest('.lxSheet')){
    // Allow the sheet's held-touch guard to reject synthetic clicks first.
    setTimeout(()=>{if(!e.defaultPrevented)play(node.matches('[role=switch]')?'toggle':node.matches('[data-lx=close]')?'back':'tap')},0);
    return;
   }
   if(node.matches('#shoot'))cue('tap');
   else if(node.matches('#back,#done,#gesture,#capture,[data-tp=stop],[data-back],[data-cancel],[data-social=pass],.dismiss,.atlasLeave'))cue('back');
   else if(node.matches('[data-social=send],[data-social=invite],[data-social=like],[data-count],.atlasSend,#ally,#reply button,.soSend'))cue('dispatch');
   else if(node.matches('[role=switch],[aria-pressed],[data-theme],.atlasLayer'))cue('toggle');
   else if(node.matches('[data-app],[data-message],[data-demo]'))cue('open');
   else if(node.matches('[data-spot],[data-action],[data-location],[data-nearby]'))cue('mark');
   else cue('tap');
  },true);
  document.addEventListener('input',e=>{
   const node=e.target;
   if(!inside(node)||node.closest('#soundPanel')||e.isComposing)return;
   if(node.matches('textarea,input:not([type]),input[type=text],input[type=search],input[type=number],[contenteditable=true]'))cue('key');
  },true);
  document.addEventListener('change',e=>{
   const node=e.target;
   if(!inside(node)||node.closest('#soundPanel'))return;
   if(node.matches('select,input[type=checkbox],input[type=radio],input[type=range],input[type=time],input[type=date]'))cue('toggle');
  },true);
  document.addEventListener('submit',e=>{if(inside(e.target))cue('dispatch',true)},true);
  stage.addEventListener('pointerup',e=>{
   // The swipe handler removes the row before this event bubbles. A tap
   // leaves it connected until its subsequent click opens the thread.
   const alert=e.target.closest?.('[data-message]');
   if(alert&&!alert.isConnected)cue('swipe',true);
  });
  const observer=new MutationObserver(records=>{
   for(const change of records){
    const src=change.target,key=change.attributeName;
    if(src.getAttribute(key)===change.oldValue)continue;
    if(src===stage&&key==='data-mode')cue('hardware',true);
    if(src.id==='pageTwo'&&key==='aria-pressed')cue('swipe',true);
    if(src.id==='glass'&&key==='data-current')cue(src.dataset.current?'open':'back',true);
    if(src.classList.contains('lxSheet')&&key==='hidden'&&!src.hidden)cue('open',true);
   }
  });
  observer.observe(stage,{subtree:true,attributes:true,attributeOldValue:true,attributeFilter:['data-mode','aria-pressed','data-current','hidden']});
  document.addEventListener('visibilitychange',()=>{if(document.hidden)stopBuzz()});
  window.addEventListener('pagehide',()=>{
   stopBuzz();stopRing();clearTimeout(timer);timer=0;pending='';
   for(const source of active)hush(source);
  });
 }
 return {init,settings,ring,stopRing,notify:()=>cue('message'),shutter:()=>cue('shutter'),
  scan:root=>play('static',root),stopScan(){hush(scanner);scanner=null},
  buzz(device){buzzDevice=device;cue('buzz')},
  pickup(device){buzzDevice=device;play('buzz',device)},stopBuzz};
})();
