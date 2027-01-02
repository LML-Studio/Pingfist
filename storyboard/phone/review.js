'use strict';

// Keep each posture relative to its safe travel area when the stage changes size.
const handsetLayout=(()=>{
 const key='ipeel.layout.v1';
 // Leave automatic scales unset so a narrow viewport can still use its full width.
 const initial=()=>({locked:true,pocketSize:1,open:{x:0,y:0},dock:{x:0,y:1}});
 const scaleFor=p=>p.scale??(matchMedia('(max-width:700px)').matches?1:.85);
 const clamp=(n,low,high)=>Math.max(low,Math.min(high,n));
 let value=initial(),drag;
 try{
  const data=JSON.parse(localStorage.getItem(key));
  if(data?.locked===false)value.locked=false;
  for(const kind of ['open','dock'])for(const k of ['x','y','scale']){
   const n=data?.[kind]?.[k];
   // Earlier builds wrote the factory 1 even when the user never resized.
   if(k==='scale'&&n===1&&!data.pocketSize)continue;
   if(Number.isFinite(n))value[kind][k]=k==='scale'?clamp(n,.65,1):clamp(n,-1,1);
  }
 }catch{}
 const save=()=>{try{localStorage.setItem(key,JSON.stringify(value))}catch{}};
 function fit(){
  if(mode==='off')return;
  // Fit the top card and the optional right-hand timer rail at the same
  // scale as the case. Drag travel is limited by their outer edges.
  const stage=el('stage'),h=mode==='dock'?410:820,p=value[mode];
  const rail=el('picks').hidden?0:78,headroom=90;
  const ratio=Math.max(.1,Math.min(1.14,(stage.clientWidth-40)/(430+rail),(stage.clientHeight-8)/(h+headroom)))*scaleFor(p);
  const width=(430+rail)*ratio,height=(h+headroom)*ratio;
  const dx=Math.max(0,(stage.clientWidth-width-40)/2),dy=Math.max(0,(stage.clientHeight-height-8)/2);
  const frame=el('fit');
  frame.style.cssText='width:'+width+'px;height:'+height+'px;transform:translate('+dx*p.x+'px,'+dy*(p.y-(mode==='dock'?1:0))+'px)';
  phone.style.top=headroom*ratio+'px';
  phone.style.transform='scale('+ratio+')';
  return {dx,dy};
 }
 function update(){
  const button=el('layoutLock');
  const label=value.locked?'Unlock layout':'Lock layout';
  button.title=label+' · Drag the status bar and use the wheel while unlocked';
  button.setAttribute('aria-label',label);
  button.setAttribute('aria-pressed',String(!value.locked));
  button.innerHTML='<svg viewBox="0 0 20 22" width="16" height="17" aria-hidden="true"><path d="M5 10V7a5 5 0 1 1 10 0'+(value.locked?'v3':'')+'" stroke="currentColor" stroke-width="2.3" fill="none"/><rect x="2" y="9" width="16" height="12" rx="3" fill="currentColor"/></svg>';
  el('head').classList.toggle('unlocked',!value.locked);
  if(el('layoutState'))el('layoutState').textContent=value.locked?'Unlock layout':'Lock layout';
  save();
 }
 function toggle(){
  value.locked=!value.locked;
  update();
  toast(value.locked?'Layout locked':'Drag the status bar · Scroll to resize');
 }
 function resize(step){
  const p=value[mode];
  p.scale=clamp(Math.round(100*scaleFor(p)+step)/100,.65,1);
  save();fit();toast((mode==='dock'?'Dock':'Phone')+' · '+Math.round(p.scale*100)+'%');
 }
 function init(){
  const head=el('head'),lock=el('layoutLock');
  lock.onclick=toggle;
  head.onpointerdown=e=>{
   if(value.locked||!e.isPrimary||e.button||mode==='off'||e.target.closest('#layoutLock'))return;
   drag={...fit(),...value[mode],startX:e.clientX,startY:e.clientY,id:e.pointerId,mode};
   head.setPointerCapture(drag.id);
  };
  head.onpointermove=e=>{
   if(!drag||drag.id!==e.pointerId||mode!==drag.mode||value.locked)return;
   if(drag.dx)value[mode].x=clamp(drag.x+(e.clientX-drag.startX)/drag.dx,-1,1);
   if(drag.dy)value[mode].y=clamp(drag.y+(e.clientY-drag.startY)/drag.dy,-1,1);
   fit();
  };
  head.onlostpointercapture=()=>{if(drag)save();drag=null};
  phone.addEventListener('wheel',e=>{
   if(value.locked||mode==='off'||e.ctrlKey||!e.deltaY||e.target.closest('#page'))return;
   e.preventDefault();resize(e.deltaY<0?5:-5);
  },{passive:false});
  lock.onkeydown=e=>{
   if(value.locked||mode==='off')return;
   const p=value[mode];
   if(['-','+','='].includes(e.key))resize(e.key==='-'?-5:5);
   else if(['ArrowDown','ArrowUp','ArrowLeft','ArrowRight'].includes(e.key)){
    const axis=['ArrowDown','ArrowUp'].includes(e.key)?'y':'x';
    p[axis]=clamp(p[axis]+(['ArrowDown','ArrowRight'].includes(e.key)?.2:-.2),-1,1);save();fit();
   }else return;
   e.preventDefault();
  };
  update();
 }
 return {fit,init,toggle,locked:()=>value.locked,reset(){value=initial();update();fit()}};
})();

function decorateSettings(page){
 const opts=page.querySelector('.options');
 const icon=(key,color)=>'<i class="settingMark" style="background:'+color+'">'+symbol(key,19)+'</i>';
 const section=(name,key,color)=>'<h3>'+icon(key,color)+name+'</h3>';
 const h=opts.querySelectorAll('h3');
 h[0].insertAdjacentHTML('afterbegin',icon('photos','#1977de'));
 h[1].insertAdjacentHTML('afterbegin',icon('call','#0baa68'));
 el('soundPanel').insertAdjacentHTML('beforebegin',section('Sounds','sounds','#eb415a'));
 el('soundPanel').insertAdjacentHTML('afterend','<div class="layoutControls"><button data-app="music">'+
  '<span>'+symbol('music',24)+' SpotiFight · Separate music controls</span></button></div>');
 el('partnerPanel').insertAdjacentHTML('beforebegin',section('Post-match','match','#f02e88'));
 opts.querySelector('.transport').insertAdjacentHTML('beforebegin',section('Add-ons','settings','#858ca1'));
 opts.insertAdjacentHTML('afterbegin',section('Phone layout','settings','#627898')+
  '<div class="layoutControls"><button id="layoutState">'+(handsetLayout.locked()?'Unlock layout':'Lock layout')+'</button><button id="layoutReset">Reset position and size</button></div>');
 el('layoutState').onclick=handsetLayout.toggle;
 el('layoutReset').onclick=handsetLayout.reset;
 if(nameIndex===peelIndex){
  opts.insertAdjacentHTML('beforeend',section('Startup','power','#976914')+
   '<div class="layoutControls" id="bootOptions"><label>Show startup<input type="checkbox" role="switch" id="showStartup"></label>'+
   '<label>Peel lock<input type="checkbox" role="switch" id="peelLock"></label>'+
   '<button id="replayBoot">Replay startup</button><button id="showCase">View back</button></div>'+
   '<p>Reduced motion skips automatic startup and the Peel lock. You can still replay them here.</p>');
  el('showStartup').checked=showStartup;
  el('peelLock').checked=peelLock;
  el('peelLock').disabled=!showStartup;
  el('showStartup').onchange=e=>{
   showStartup=e.target.checked;el('peelLock').disabled=!showStartup;save();
  };
  el('peelLock').onchange=e=>{peelLock=e.target.checked;save()};
  el('replayBoot').onclick=()=>startup(el('gesture'));
  el('showCase').onclick=()=>previewDevice('back',el('gesture'));
 }
}
