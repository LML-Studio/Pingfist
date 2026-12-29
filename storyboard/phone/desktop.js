'use strict';

let sampleApps=12,desktopIndex=0;
const lastPage=()=>Math.ceil((sampleApps-(transport?0:1))/12);
const dotId=i=>['pageOne','pageTwo'][i]||'page'+(i+1);
function refreshPages(){
 const pager=el('pager');
 while(pager.children.length>lastPage()+1)pager.lastElementChild.remove();
 while(pager.children.length<=lastPage()){
  const i=pager.children.length;
  pager.insertAdjacentHTML('beforeend','<button id="'+dotId(i)+'" aria-label="Add-ons '+i+'"></button>');
  bindDot(i);
 }
 if(isLibrary())showDesktop(Math.min(lastPage(),desktopIndex));
}
const isLibrary=()=>!el('library').hidden;
function showDesktop(second,animate=false){
 kudos.hide();romance.hide();
 const old=desktopIndex;
 desktopIndex=Number(second);
 const panel=el(second?'library':'home');
 if(second)panel.replaceChildren(launcherView({wuber:transport,offset:(desktopIndex-1)*12,count:sampleApps}));
 el('library').hidden=!second;
 el('home').hidden=second;
 [...el('pager').children].forEach((b,i)=>b.setAttribute('aria-pressed',String(i===desktopIndex)));
 if(!second)el('library').replaceChildren();
 el('banner').hidden=true;
 if(animate&&!matchMedia('(prefers-reduced-motion: reduce)').matches){
  panel.animate([{transform:'translateX('+(desktopIndex>old?1:-1)*170+'px)',opacity:.4},{transform:'none',opacity:1}],{duration:220,easing:'cubic-bezier(.22,.75,.27,1)'});
 }
}

function bindDot(second){
  const dot=el(dotId(second));
  const activate=()=>{if(mode==='open'&&!app&&desktopIndex!==second)showDesktop(second,true)};
  dot.onclick=activate;
  // A quick tap after a swipe may not synthesize a click on touch screens.
  let tap;
  dot.onpointerdown=e=>{tap=e.pointerType==='touch'&&e.isPrimary?e:null};
  dot.onpointercancel=()=>{tap=null};
  dot.onpointerup=e=>{
   if(tap&&tap.pointerId===e.pointerId&&Math.hypot(e.clientX-tap.clientX,e.clientY-tap.clientY)<8)activate();
   tap=null;
  };
}
function initDesktops(){
 const surface=el('desktops');
 let drag=null;
 bindDot(0);bindDot(1);
 function reset(){
  if(!drag)return;
  const {node}=drag;
  node.style.transform='';node.style.opacity='';drag=null;
 }
 function go(second){
  if(second<0||second>lastPage())return;
  showDesktop(second,true);
  el(dotId(Number(second))).focus({preventScroll:true});
 }
 surface.addEventListener('keydown',e=>{
  if(e.defaultPrevented||e.target.closest('input,textarea,select,[data-no-page]'))return;
  if(['ArrowLeft','ArrowRight'].includes(e.key)){
   e.preventDefault();
   go(desktopIndex+(e.key==='ArrowRight'?1:-1));
  }else if(e.key==='Escape'&&isLibrary()){e.preventDefault();go(false)}
 });
 surface.addEventListener('pointerdown',e=>{
  if(!e.isPrimary||e.button||e.target.closest('#alerts,#pager,input,textarea,select,[data-no-page]'))return;
  const node=el(isLibrary()?'library':'home');
  drag={id:e.pointerId,x:e.clientX,y:e.clientY,second:desktopIndex,node,started:false};
 },true);
 surface.addEventListener('pointermove',e=>{
  if(!drag||drag.id!==e.pointerId)return;
  if(app||desktopIndex!==drag.second||mode!=='open'||drag.node.querySelector('.lxSheet:not([hidden])')){reset();return}
  const x=e.clientX-drag.x,y=e.clientY-drag.y;
  if(!drag.started){
   if(Math.abs(y)>10&&Math.abs(y)>Math.abs(x)){reset();return}
   if(Math.abs(x)<10||Math.abs(x)<Math.abs(y)*1.35)return;
   drag.started=true;
   surface.setPointerCapture(e.pointerId);
  }
  const f=x/surface.getBoundingClientRect().width;
  const shift=((f>0?desktopIndex>0:desktopIndex<lastPage())?1:.12)*Math.max(-1,Math.min(1,f));
  drag.node.style.transform='translateX('+shift*100+'%)';
  drag.node.style.opacity=1-Math.abs(shift)*.6;
 },true);
 surface.addEventListener('pointerup',e=>{
  if(!drag||drag.id!==e.pointerId)return;
  const distance=Math.abs(e.clientX-drag.x),next=desktopIndex+(e.clientX>drag.x?-1:1);
  const flip=drag.started&&mode==='open'&&!app&&desktopIndex===drag.second&&
   distance>surface.getBoundingClientRect().width*.16&&distance>Math.abs(e.clientY-drag.y)*1.2;
  reset();
  if(flip)go(next);
 },true);
 for(const event of ['pointercancel','lostpointercapture'])surface.addEventListener(event,e=>{
  if(drag?.id===e.pointerId&&(!drag.started||e.target===surface))reset();
 },true);
 window.addEventListener('blur',reset);
 window.addEventListener('pointerup',reset);
}

// Layered flame crests stay below the value and never carry tactical meaning.
function flameLayer(level){
 const ribbon=(density,height,phase,color)=>{
  const w=320/density;
  let d='M0 32';
  for(let i=0;i<density;i++){
   const rise=height*(.57+.43*Math.cos(phase+i*9.74));
   const x=i*w,y=30-rise;
   d+='Q'+(x+w*.12)+' '+(y+3)+' '+(x+w*.65)+' '+y+
      ' Q'+(x+w*.35)+' '+(y+rise*.62)+' '+(x+w)+' 32';
  }
  return '<path d="'+d+'Z" fill="'+color+'"/>';
 };
 const h=10+level*1.84;
 return '<svg class="flames" aria-hidden="true" preserveAspectRatio="none" viewBox="0 0 320 32">'+
  ribbon(27,h,4,'#ff431e')+ribbon(36,h*.78,1,'#ff9622')+ribbon(40,h*.47,6,'#ffeb91')+'</svg>';
}
