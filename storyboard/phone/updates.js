'use strict';

// A manual preview of the four spreads in Dashboard.lua. No login hook,
// notification preference or sound. Reuse the art already packed in the phone.
function openUpdates(trigger){
 if(el('peelUpdates')){el('updatesMini')?.click();return}
 if(el('peelTablet')||document.querySelector('dialog[open]')){
  toast('Close the other window first.');
  return;
 }
 const edition=[
  {name:'Taxi',tag:'New routes',color:'#ffd665',icon:appArt.taxi,scene:appArt.taxiSpread,
   title:['Next stop,','the raid.'],
   copy:'Taxi checks for rides at login. Tap a yellow cab on either map to see the fare before you book.'},
  {name:'DoughDash',tag:'New menus',color:'#ffbc79',icon:appArt.doughdash,scene:appArt.mealSpread,
   title:['Water for','twenty, please.'],
   copy:'Menus arrive as mages reply. Choose a kitchen, check its stock and confirm the price in DoughDash.'},
  {name:'Daily Crit',tag:'New edition',color:'#ffc073',icon:cityArt('News/Icon'),scene:cityArt('News/harbor'),
   title:['Word on','the docks.'],
   copy:'Read Tavern Talk over breakfast. Then check Crime News for your last five battlegrounds.'},
  {name:'Call',tag:'Team calls',color:'#75eddb',icon:cityArt('Phone/Peel256'),scene:cityArt('Phone/Ridge'),badge:cityArt('Phone/Peel256'),
   title:['Out of mana?','One tap.'],
   copy:'Check the group and hover to read the message. Try the support keys in your next battleground.'}
 ];
 const dialog=document.createElement('dialog');
 dialog.id='peelUpdates';
 dialog.setAttribute('aria-labelledby','updatesTitle');
 const key=(id,title,icon)=>'<button data-update="'+id+'" aria-label="'+title+'" title="'+title+'">'+icon+'</button>';
 const picture=src=>'<img alt="" draggable="false" src="'+esc(src)+'">';
 const tabs=edition.map(({name,tag,icon},i)=>'<button data-spread="'+i+'">'+picture(icon)+
  '<span><small>'+tag+'</small>'+name+'</span></button>').join('');
 const title='What&#39;s new in iPeel';
 dialog.innerHTML='<div class="ptLead"></div><div class="ptCase"><div class="ptScreen">'+
  '<header><div class="updateTitle">'+picture(cityArt('Phone/Peel256'))+
  '<div><small>TEL&#39;ABIM MOBILE</small><h2 id="updatesTitle">'+title+'</h2></div><b>'+esc(nativeVersion)+'</b></div>'+
  '<div class="updateTools">'+key('smaller','Smaller','−')+key('larger','Larger','+')+key('lock','Unlock to move or resize',symbol('lock',22))+
  key('minimize','Minimize','<i></i>')+key('close','Close',symbol('cross',24))+'</div></header>'+
  '<section class="updateHero" aria-live="polite" aria-atomic="true"></section>'+
  '<nav aria-label="Changes">'+tabs+'</nav>'+
  '<footer><span>Preview only · Reopen with <b>/ipeel whatsnew</b></span><button data-update="done">Got it</button></footer></div>'+
  key('home','Return to phone','')+key('resize','Resize using the arrow keys or drag','')+'</div><div class="ptBuds"></div>';
 const mini=document.createElement('button');
 mini.id='updatesMini';
 mini.innerHTML=picture(cityArt('Phone/Peel256'))+title;
 mini.title='Restore updates';
 const find=id=>dialog.querySelector('[data-update="'+id+'"]');
 const view=dialog.querySelector('.ptScreen'),handle=dialog.querySelector('.updateTitle');
 const hero=dialog.querySelector('.updateHero'),buttons=[...dialog.querySelectorAll('[data-spread]')];
 let current=0,locked=true,scale=1,x=0,y=0,drag;
 function show(i){
  current=i;
  const entry=edition[i];
  hero.dataset.feature=entry.name;
  hero.style.setProperty('--tint',entry.color);
  hero.innerHTML=picture(entry.scene)+(entry.badge?picture(entry.badge):'')+
   '<div><small>0'+(i+1)+' / 0'+edition.length+' &nbsp; '+entry.tag+'</small>'+
   '<h3>'+entry.title[0]+'<br><span>'+entry.title[1]+'</span></h3><p>'+entry.copy+'</p></div>';
  buttons.forEach((b,j)=>b.setAttribute('aria-pressed',String(i===j)));
  view.scrollTop=0;
 }
 function place(){
  if(!dialog.open)return;
  const clamp=(value,limit)=>Math.min(limit,Math.max(-limit,value));
  scale=Math.max(.75,Math.min(1.35,innerWidth/dialog.offsetWidth,innerHeight/dialog.offsetHeight,scale));
  x=clamp(x,Math.max(0,(innerWidth-dialog.offsetWidth*scale)/2));
  y=clamp(y,Math.max(0,(innerHeight-dialog.offsetHeight*scale)/2));
  dialog.style.scale=String(scale);
  dialog.style.translate=x+'px '+y+'px';
 }
 function lock(){
  const label=locked?'Unlock to move or resize':'Lock position and size';
  dialog.dataset.locked=String(locked);
  find('lock').title=label;
  find('lock').setAttribute('aria-label',label);
  find('lock').setAttribute('aria-pressed',String(locked));
  find('resize').hidden=find('larger').hidden=find('smaller').hidden=locked;
  handle.tabIndex=locked?-1:0;
  handle.title=locked?'':'Drag or use arrows to move. Scroll to resize. Home resets the layout.';
  drag=null;
 }
 for(const node of [handle,find('resize')]){
  const sizing=node!==handle;
  node.onpointerdown=e=>{
   if(locked||!e.isPrimary||e.button)return;
   node.setPointerCapture(e.pointerId);
   drag={x,y,scale,u:e.clientX,v:e.clientY};
  };
  node.onpointermove=e=>{
   if(!drag||!node.hasPointerCapture(e.pointerId))return;
   const dx=e.clientX-drag.u,dy=e.clientY-drag.v;
   if(sizing)scale=drag.scale+dx/dialog.offsetWidth+dy/dialog.offsetHeight;
   else{x=drag.x+dx;y=drag.y+dy}
   place();
  };
  node.onlostpointercapture=()=>{drag=null};
  node.onkeydown=e=>{
   const dx=Number(e.key==='ArrowRight')-Number(e.key==='ArrowLeft');
   const dy=Number(e.key==='ArrowDown')-Number(e.key==='ArrowUp');
   if(locked)return;
   if(e.key==='Home'){x=y=0;scale=1}
   else if(!dx&&!dy)return;
   else if(sizing)scale+=(dx+dy)*.05;
   else{x+=dx*10;y+=dy*10}
   e.preventDefault();place();
  };
 }
 handle.onwheel=e=>{
  if(locked||e.ctrlKey||!e.deltaY)return;
  e.preventDefault();scale-=Math.sign(e.deltaY)*.05;place();
 };
 const watch=new MutationObserver(()=>{if(el('peelTablet'))close(false)});
 const navigate=()=>close(false);
 function close(restore=true){
  watch.disconnect();
  window.removeEventListener('hashchange',navigate);
  window.removeEventListener('resize',place);
  if(dialog.open)dialog.close();
  mini.remove();dialog.remove();
  if(!restore)return;
  if(location.hash.toLowerCase()==='#updates')history.replaceState(null,'','#home');
  (trigger?.isConnected?trigger:el('showUpdates'))?.focus({preventScroll:true});
 }
 function restore(){
  watch.disconnect();mini.remove();
  dialog.showModal();place();
  buttons[current].focus({preventScroll:true});
 }
 mini.onclick=restore;
 dialog.oncancel=e=>{e.preventDefault();close()};
 dialog.onclick=e=>{
  const button=e.target.closest('button');
  if(!button)return;
  if(button.hasAttribute('data-spread'))return show(Number(button.dataset.spread));
  const id=button.dataset.update;
  if(id==='minimize'){
   dialog.close();
   document.body.append(mini);
   mini.focus({preventScroll:true});
   watch.observe(document.body,{childList:true});
  }else if(id==='lock'){locked=!locked;lock()}
  else if(id==='smaller'||id==='larger'){scale+=id==='larger' ? .08 : -.08;place()}
  else if(id==='resize'){if(!e.detail){scale=1;x=y=0;place()}}
  else close();
 };
 dialog.querySelector('nav').onkeydown=e=>{
  if(!['ArrowLeft','ArrowRight'].includes(e.key))return;
  e.preventDefault();
  show((current+(e.key==='ArrowLeft'?-1:1)+edition.length)%edition.length);
  buttons[current].focus({preventScroll:true});
 };
 window.addEventListener('resize',place);
 window.addEventListener('hashchange',navigate);
 document.body.append(dialog);
 show(0);lock();restore();
}
