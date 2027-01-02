// Image paths are resolved from bundled assets, never from saved URLs.
const partnerAlbum=(()=>{
 const titles=['Heart in two','All packed','Last petal','Cold coffee','Back to practice','Still waiting',
  'Baked for you','Date night','Heart at sunset','Feet up','Fireworks','Table for two',
  'A rose for you','Your trophy','Victory pancakes','A toast','Encore',
  'Bubble bath','Sealed with a heart','Moonlight','Dressed for dinner','On the balcony'];
 const descriptions=['holding a torn paper heart','at the door with a suitcase','under a blanket with a wilted flower',
  'looking skeptical over a mug','at the practice dummy','waiting beside a pie','offering a heart-shaped treat',
  'dressed up in a full-length mirror','making a heart at sunset','relaxing with feet up','blowing a kiss under fireworks',
  'surrounded by roses in candlelight','offering a rose','holding a trophy','serving pancakes','raising a toast',
  'celebrating with fireworks','in a candlelit bubble bath','holding a sealed love letter','blowing a kiss by moonlight',
  'dressed for a private dinner','on a balcony under the stars'];
 const bands=['0 K.O.s','1 to 4 K.O.s','5 to 9 K.O.s','10+ K.O.s'];
 // Ten unlocks the last photo set one score before the most excited text.
 const base=ko=>ko===0?0:ko<5?3:ko<10?6:9;
 function restore({photo,used,ko,deaths}){
  if(ko>10&&deaths===0&&Number.isInteger(photo)&&photo>=17&&photo<=21){
   const bit=1<<(photo-17);
   return {photo,deaths:0,used:Number.isInteger(used)&&used>=1&&used<=31&&(used&bit)?used:bit};
  }
  const start=base(ko);
  if(!Number.isInteger(photo)||photo<start||photo>start+2)return {};
  const bit=1<<(photo-start);
  return {photo,used:Number.isInteger(used)&&used>=1&&used<=7&&(used&bit)?used:bit};
 }
 function perfect(history){
  const last=history.findLast(m=>m.deaths===0);
  const used=last?.used===31?0:last?.used||0;
  const options=[0,1,2,3,4].filter(i=>!(used&(1<<i))&&last?.photo!==17+i);
  const pick=options[Math.floor(Math.random()*options.length)];
  return {photo:17+pick,used:used|(1<<pick)};
 }
 function draw(history,cell,ko){
  const start=base(ko);
  const last=history.findLast(m=>m.cell===cell&&m.photo>=start&&m.photo<start+3);
  const used=last?.used===7?0:last?.used||0;
  const available=[0,1,2].filter(i=>!(used&(1<<i))&&last?.photo!==start+i);
  const pick=available[Math.floor(Math.random()*available.length)];
  return {photo:start+pick,used:used|(1<<pick)};
 }
 const id=m=>m.name.toLowerCase()+'-'+String(m.photo).padStart(2,'0');
 function photoElement(m,portrait){
  // Pre-album messages keep the portrait that was originally attached.
  if(m.photo===undefined){
   const box=document.createElement('span');
   box.innerHTML=portrait(m);
   box.firstChild.setAttribute('role','img');
   box.firstChild.removeAttribute('aria-hidden');
   box.firstChild.setAttribute('aria-label',m.name+' · Original selfie');
   return box.firstChild;
  }
  const img=new Image();
  img.alt=(m.from||m.name)+' '+(m.race==='Tauren'&&m.photo===9?'relaxing with hooves up':descriptions[m.photo]);
  img.draggable=false;
  img.dataset.shot=id(m);
  img.onerror=()=>{
   const fallback=document.createElement('span');
   fallback.className='albumError';
   fallback.textContent='Photo unavailable';
   img.replaceWith(fallback);
  };
  return img;
 }
 function attach(button,m,portrait){
  const img=photoElement(m,portrait);
  button.classList.toggle('legacyPhoto',m.photo===undefined);
  button.classList.toggle('squarePhoto',m.photo>=12);
  button.prepend(img);
  if(m.photo!==undefined){
   img.loading='lazy';
   img.src=partnerAssets[id(m)];
   button.setAttribute('aria-label','Open '+titles[m.photo]+' from '+(m.from||m.name));
  }
 }
 let active;
 function close(focus=true){
  if(!active)return false;
  const {view,trigger,blocked}=active;
  active=null;
  view.remove();
  blocked.forEach(n=>n.inert=false);
  trigger.setAttribute('aria-expanded','false');
  if(focus&&trigger.isConnected){
   trigger.focus({preventScroll:true});
   trigger.closest('.storyFeed')?.resume?.();
  }
  return true;
 }
 function open(trigger,messages,index,portrait,preview=false){
  close(false);
  const items=messages.slice();
  const view=document.createElement('section');
  view.id='partnerViewer';
  view.setAttribute('role','dialog');
  view.setAttribute('aria-label',preview?'Preview album':items[index].from?'Fan photos':'Partner photos');
  view.innerHTML='<header><button id="albumClose" aria-label="Close photo">'+symbol('back',24)+'</button>'+
   '<div><strong></strong><small></small></div><span></span></header>'+
   '<div class="albumFrame"></div><footer><button id="albumPrev" aria-label="Previous photo">'+symbol('back',24)+'</button>'+
   '<div role="status" aria-atomic="true"><strong></strong><small></small></div><button id="albumNext" aria-label="Next photo">'+symbol('next',24)+'</button></footer>';
  const blocked=['opened','dock','gesture','server','layoutLock'].map(el).filter(n=>!n.inert);
  blocked.forEach(n=>n.inert=true);
  active={view,trigger,blocked};
  trigger.setAttribute('aria-expanded','true');
  glass.append(view);
  const frame=view.querySelector('.albumFrame'),prev=el('albumPrev'),next=el('albumNext'),done=el('albumClose');
  function display(i){
   if(i<0||i>=items.length||active?.view!==view)return;
   index=i;
   const m=items[index],image=photoElement(m,portrait);
   const author=m.from||m.name;
   view.querySelector('header strong').textContent=m.from||m.name+' ♥';
   view.querySelector('header small').textContent=preview?'Album preview · '+m.race:
    new Date(m.time).toLocaleDateString('en-US',{month:'short',day:'numeric'})+' · '+clock(m.time);
   view.querySelector('header span').textContent=(index+1)+' / '+items.length;
   const title=titles[m.photo]||'Original selfie';
   view.querySelector('footer strong').textContent=title;
   view.querySelector('footer [role=status]').setAttribute('aria-label',author+', photo '+(index+1)+' of '+items.length+', '+title);
   view.querySelector('footer small').textContent=preview?bands[Math.floor(index/3)]+' · Preview':
    m.kind?'Profile photo':m.key||m.custom?'Shared with you':(m.from?'Fan club':m.milestone?'Milestone':m.deaths===0?'Flawless':m.field)+' · '+m.ko+(m.ko===1?' K.O.':' K.O.s');
   frame.replaceChildren(image);
   if(m.photo!==undefined)image.src=partnerAssets[id(m)];
   const focused=document.activeElement;
   prev.disabled=index===0;next.disabled=index===items.length-1;
   if((focused===prev&&prev.disabled)||(focused===next&&next.disabled))done.focus({preventScroll:true});
  }
  done.onclick=()=>close();
  prev.onclick=()=>display(index-1);
  next.onclick=()=>display(index+1);
  view.onkeydown=e=>{
   if(e.key==='ArrowRight'||e.key==='ArrowLeft'){
    e.preventDefault();display(index+(e.key==='ArrowRight'?1:-1));
   }else if(e.key==='Escape'){
    e.preventDefault();close();
   }
  };
  let start;
  frame.onpointerdown=e=>{
   if(!e.isPrimary||e.button!==0)return;
   start=e;frame.setPointerCapture(e.pointerId);
  };
  frame.onpointercancel=frame.onlostpointercapture=()=>{start=null};
  frame.onpointerup=e=>{
   if(!start||e.pointerId!==start.pointerId)return;
   const dx=e.clientX-start.clientX,dy=e.clientY-start.clientY;
   start=null;
   if(Math.abs(dx)>Math.abs(dy)&&Math.abs(dx)>frame.getBoundingClientRect().width*.15)display(index+(dx<0?1:-1));
   else if(dy>frame.getBoundingClientRect().height*.15&&dy>Math.abs(dx))close();
  };
  display(index);
  done.focus({preventScroll:true});
 }
 function preview(trigger,who,portrait){
  open(trigger,titles.slice(0,12).map((_,photo)=>({...who,photo})),0,portrait,true);
 }
 // Camera practice and the private album have different lifetimes.
 // Restore the selected practice shot when the player returns.
 function install(page){
  const roll=page.firstElementChild;
  const entry=document.createElement('button');
  entry.id='openPartnerAlbum';
  entry.innerHTML=symbol('photos',20)+'Partner album';
  (roll.querySelector('header')||roll).append(entry);
  entry.onclick=()=>{
   const items=romance.album(),gallery=document.createElement('section');
   gallery.id='partnerRoll';
   gallery.setAttribute('aria-label','Partner album');
   gallery.innerHTML='<h2></h2><div></div>';
   const title=gallery.firstChild,grid=gallery.lastChild;
   el('title').textContent='Partner album';
   appBack('Photos');
   page.replaceChildren(gallery);
   page.scrollTop=0;
   gallery.back=()=>{
    appBack('');
    el('title').textContent=appLabels.photos;
    page.replaceChildren(roll);
    entry.focus({preventScroll:true});
   };
   function show(offset){
    title.textContent=items.length?'Private · Newest first':'No partner photos yet';
    grid.replaceChildren();
    for(let i=items.length-1-offset;i>=Math.max(0,items.length-offset-12);i--){
     const m=items[i],photo=document.createElement('button');
     photo.append(photoElement(m));
     photo.firstChild.src=partnerAssets[id(m)];
     const label=document.createElement('span');
     label.textContent=m.field?m.ko+' K.O.':m.name;
     photo.append(label);
     photo.setAttribute('aria-label','Open '+titles[m.photo]+' from '+m.name+(m.ko?' · '+m.ko+' K.O.s':''));
     photo.onclick=()=>open(photo,items,i,romance.portrait);
     grid.append(photo);
    }
    if(!items.length){
     const note=document.createElement('p');
     note.textContent='Photos from partner texts appear here. Your latest twenty stay on this browser.';
     gallery.append(note);
    }
    if(items.length>12){
     const more=gallery.querySelector('#turnAlbum')||document.createElement('button');
     more.id='turnAlbum';
     more.textContent=offset?'Latest photos':'Older photos';
     more.onclick=()=>show(offset?0:12);
     gallery.append(more);
    }
    (grid.firstChild||el('back')).focus({preventScroll:true});
   }
   show(0);
  };
 }
 return {restore,draw,perfect,attach,open,preview,close,install};
})();
