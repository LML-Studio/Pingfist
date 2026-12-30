// A local vertical feed. Reactions stay in memory and leave with the browser tab.
const warTalkView=(()=>{
 const {clips}=warArt;
 const liked=new Set(),saved=new Set();
 let index=0,shelf=false;
 const images={
  heart:'<path fill="currentColor" d="M12 21C-8 9 6 -2 12 6C18 -2 32 9 12 21Z"/>',
  save:'<path fill="currentColor" d="M5 3h14v19l-7-5-7 5Z"/>',
  prev:'<path d="M5 15l7-7 7 7" stroke="currentColor" stroke-width="3" stroke-linecap="round" fill="none"/>',
  next:'<path d="M5 9l7 7 7-7" stroke="currentColor" stroke-width="3" stroke-linecap="round" fill="none"/>',
  play:'<path fill="currentColor" d="M5 3L21 12 5 21Z"/>'
 };
 const icon=name=>'<svg viewBox="0 0 24 24" aria-hidden="true">'+images[name]+'</svg>';
 function feed(root){
  root.className='wtFeed';
  root.innerHTML='<canvas width="564" height="960" aria-hidden="true"></canvas>'+
   '<div class="wtTabs"><i class="icon-wartalk">'+symbol('wartalk',24)+'</i><button data-wt="all">For you</button><button data-wt="saved">Saved</button><span></span></div>'+
   '<button class="wtStage" data-wt="stage">'+icon('play')+'</button>'+
   '<div class="wtRail"><button data-wt="like">'+icon('heart')+'<span></span></button><button data-wt="save">'+icon('save')+'<span></span></button>'+
   '<button data-wt="prev" aria-label="Previous short">'+icon('prev')+'</button><button data-wt="next" aria-label="Next short">'+icon('next')+'</button></div>'+
   '<button class="wtInfo" data-wt="reply" aria-live="polite"><canvas width="112" height="112" aria-hidden="true"></canvas><strong></strong><small></small><span></span><b></b></button>'+
   '<small class="wtHint"></small><progress aria-label="Clip progress" value="0" max="100"></progress>';
  const get=k=>root.querySelector('[data-wt="'+k+'"]'),canvas=root.querySelector('canvas');
  const g=canvas.getContext('2d'),paint=warArt.player(),progress=root.querySelector('progress');
  const motion=matchMedia('(prefers-reduced-motion: reduce)');
  let paused=false,reply=false,elapsed=0,last=0,frame=0,start=null,swiped=false;
  function controls(){
   const item=clips[index],info=get('reply');
   root.dataset.short=String(index+1);
   get('all').setAttribute('aria-pressed',String(!shelf));
   get('saved').setAttribute('aria-pressed',String(shelf));
   root.querySelector('.wtTabs span').textContent=(index+1)+' / '+clips.length;
   for(const [key,active,on,off] of [['like',liked.has(index),'Liked','Like'],['save',saved.has(index),'Saved','Save']]){
    get(key).setAttribute('aria-pressed',String(active));
    get(key).querySelector('span').textContent=active?on:off;
   }
   const author=reply?(index+1)%clips.length:index;
   paint.avatar(info.querySelector('canvas').getContext('2d'),author);
   info.querySelector('strong').textContent='@'+clips[author].name;
   info.querySelector('small').textContent=reply?'Top comment':item.place+'   /   '+item.seconds+'s';
   info.querySelector('span').textContent=reply?item.reply:item.line;
   info.querySelector('b').textContent=reply?'View caption':'1 comment   +';
   info.setAttribute('aria-pressed',String(reply));
   get('stage').setAttribute('aria-label',motion.matches?'Still frame, swipe to browse':paused?'Play short':'Pause short');
   get('stage').querySelector('svg').style.visibility=paused&&!motion.matches?'visible':'hidden';
   root.querySelector('.wtHint').textContent=motion.matches?'Still frame   /   Swipe for more':paused?'Paused   /   Tap to play':'Tap to pause   /   Swipe for more';
  }
  function draw(){
   const t=100*(elapsed/(clips[index].seconds*1000)%1);
   progress.value=t;
   paint(g,index,t);
  }
  function tick(now){
   frame=0;
   if(!root.isConnected||app!=='wartalk'||mode!=='open'||paused)return;
   if(motion.matches){select(index);return}
   if(!last)last=now;
   if(now-last>=1000/24){
    elapsed+=Math.min(128,now-last);
    last=now;
    draw();
   }
   frame=requestAnimationFrame(tick);
  }
  function play(){
   cancelAnimationFrame(frame);
   last=0;
   if(!paused)frame=requestAnimationFrame(tick);
  }
  function select(i,direction=0){
   index=i;
   reply=false;
   paused=motion.matches;
   elapsed=paused?clips[index].poster*clips[index].seconds*10:0;
   controls();draw();play();
   if(direction&&!paused)canvas.animate([{transform:'translateY('+direction*8+'%)',opacity:.6},{transform:'translateY(0)',opacity:1}],{duration:185,easing:'ease-out'});
  }
  function step(direction){
   for(let n=1;n<=clips.length;n++){
    const i=(index+n*direction+clips.length)%clips.length;
    if(!shelf||saved.has(i)){select(i,direction);return}
   }
   shelf=false;
   toast('Save a clip first. Even the boot counts.');
   controls();
  }
  get('like').onclick=()=>{if(liked.has(index))liked.delete(index);else liked.add(index);controls()};
  get('save').onclick=()=>{
   if(saved.has(index))saved.delete(index);else saved.add(index);
   if(shelf)step(1);else controls();
  };
  get('all').onclick=()=>{shelf=false;controls()};
  get('saved').onclick=()=>{shelf=true;if(!saved.has(index))step(1);else controls()};
  get('reply').onclick=()=>{reply=!reply;controls()};
  get('prev').onclick=()=>step(-1);
  get('next').onclick=()=>step(1);
  const stage=get('stage');
  stage.onpointerdown=e=>{
   if(!e.isPrimary||e.button!==0)return;
   stage.setPointerCapture(e.pointerId);
   swiped=false;start={x:e.clientX,y:e.clientY,id:e.pointerId};
  };
  stage.onpointercancel=()=>{start=null};
  stage.onpointerup=e=>{
   if(start?.id!==e.pointerId)return;
   const dy=e.clientY-start.y;
   swiped=Math.abs(dy)>Math.max(20,Math.abs(e.clientX-start.x));
   start=null;
   if(swiped)step(dy<0?1:-1);
  };
  stage.onclick=e=>{
   if(e.detail&&swiped){swiped=false;return}
   if(motion.matches){toast('Reduced motion is on. Swipe to browse.');return}
   paused=!paused;controls();play();
  };
  let wheelAt=-Infinity;
  root.addEventListener('wheel',e=>{
   if(e.ctrlKey||!e.deltaY)return;
   e.preventDefault();
   if(e.timeStamp-wheelAt<170)return;
   wheelAt=e.timeStamp;
   get(e.deltaY>0?'next':'prev').click();
  },{passive:false});
  root.onkeydown=e=>{
   if(e.key==='ArrowUp'||e.key==='ArrowDown'){
    e.preventDefault();e.stopPropagation();get(e.key==='ArrowDown'?'next':'prev').click();
   }
  };
  select(index);
 }
 return key=>{
  const root=document.createElement('section');
  if(key==='media'){
   root.className='wtFolder';
   root.innerHTML='<div><strong>Media</strong>'+tile('wartalk')+tile('music')+'</div><p>Twenty shorts. There goes your queue.</p>';
  }else if(key==='music'){
   root.className='wtFolder';
   root.innerHTML='<i class="icon icon-music">'+symbol('music',52)+'</i><p>Still tuning the lute. Music is coming later.</p>';
  }else feed(root);
  return root;
 };
})();
