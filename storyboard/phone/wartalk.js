// KekTok. Reactions stay in this tab. Comments are part of the fictional cast.
const warTalkView=(()=>{
 const clips=[...featuredFilms,...warArt.clips],first=featuredFilms.length;
 const liked=new Set(),saved=new Set(),following=new Set();
 let index=0,shelf=null;
 const replies=[
  ...featuredFilms.map(item=>item.chatter),
  ["Finally, a chef with a well-rounded hat.","I ordered the short stack."],
  ["That exhaust just purred at me.","My mount has the same warranty."],
  ["Does it work on repair bills?","Blink twice if you can read this."],
  ["That turn cost three cabbages.","The watch is now hiring runners."],
  ["Fragile is a school of magic.","Was the postage refundable?"],
  ["My guild calls that medium rare.","The fire resist boots were for dessert."],
  ["How far to the nearest spirit healer?","You passed your body two turns ago."],
  ["Two portals. Still only one cat.","Try shaking the treat bag."],
  ["I think the forest likes you.","Never date a restoration druid in spring."],
  ["Is landing included in the fare?","My bag got there before I did."],
  ["Engineering skill increased by one.","I can see my tent from here."],
  ["The fish just rolled need.","Nice catch. Can I have my boot back?"],
  ["He's been walking since Tuesday.","Stop picking flowers, we're on a timer."],
  ["It looks bigger in the auction listing.","Fits a very small hero."],
  ["At least the dice are consistent.","The belt was for my off spec."],
  ["This place has a very strict dress cap.","Save me a spot by the glowing one."],
  ["Can I get mine a little less heroic?","Our healer brought orange juice."],
  ["Was that our tank?","Please return the scarf by reset."],
  ["Have you tried opening another ticket?","I got promoted to parcel 846."],
  ["My charger just sprouted leaves.","Is it ripe for an upgrade yet?"]
 ];
 const tags=[...featuredFilms.map(item=>item.tag),"#TavernTok","#GoblinGarage","#AskAnAlchemist","#CityWatch","#AirMail","#DragonChef",
    "#GhostWalk","#PortalPets","#DruidLife","#FlightPath","#Engineering","#GoneFishing",
    "#EscortQuest","#Blacksmithing","#RollNeed","#SporeClub","#RaidBreakfast","#SnowDay","#MailRoom","#TelAbim"];
 const likes=[...featuredFilms.map(item=>item.likes),1842,7123,4118,9352,502,6510,1240,871,220,974,8310,203,1544,801,991,1510,332,612,1934,129];
 const images={
  heart:'<path fill="currentColor" d="M12 21C-8 9 6 -2 12 6C18 -2 32 9 12 21Z"/>',
  reply:'<path fill="currentColor" fill-rule="evenodd" d="M12 2C5.8 2 1 5.8 1 11s4.8 9 11 9h1l5 2-.5-3.2C21 17 23 14 23 11c0-5.2-4.8-9-11-9ZM6 10h2v2H6ZM11 10h2v2h-2ZM16 10h2v2h-2Z"/>',
  save:'<path fill="currentColor" d="M5 3q0-1 1-1h12q1 0 1 1v19l-7-5-7 5Z"/>',
  prev:'<path d="M5 15l7-7 7 7" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" fill="none"/>',
  next:'<path d="M5 9l7 7 7-7" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" fill="none"/>',
  play:'<path fill="currentColor" d="M5 3L21 12 5 21Z"/>',
  pin:'<path fill="currentColor" fill-rule="evenodd" d="M12 23S3 15 3 10a9 9 0 0 1 18 0c0 5-9 13-9 13ZM12 6a3.5 3.5 0 1 0 0 7 3.5 3.5 0 1 0 0-7Z"/>',
  close:'<path stroke="currentColor" stroke-width="2.4" stroke-linecap="round" d="m5 5 14 14M5 19 19 5"/>'
 };
 const icon=name=>'<svg viewBox="0 0 24 24" aria-hidden="true">'+images[name]+'</svg>';
 const avatar='<canvas width="112" height="112" aria-hidden="true"></canvas>';
 function feed(root){
  root.className='wtFeed';
  root.innerHTML='<canvas width="564" height="960" aria-hidden="true"></canvas>'+
   '<div class="wtControls"><button class="wtStage" data-wt="stage" aria-describedby="wtHelp">'+icon('play')+'</button>'+
   '<div class="wtTabs"><i class="icon-wartalk">'+symbol('wartalk',26)+'</i><button data-wt="all">For You</button><button data-wt="following">Following</button><button data-wt="saved">Saved</button><span></span></div>'+
   '<div class="wtRail"><button data-wt="follow">'+avatar+'</button><button data-wt="like" aria-label="Like">'+icon('heart')+'<span></span></button>'+
   '<button data-wt="reply" aria-label="3 comments" aria-expanded="false" aria-controls="wtSheet">'+icon('reply')+'<span>3</span></button>'+
   '<button data-wt="save">'+icon('save')+'<span></span></button>'+
   '<button data-wt="prev" aria-label="Previous short">'+icon('prev')+'</button><button data-wt="next" aria-label="Next short">'+icon('next')+'</button></div>'+
   '<button class="wtInfo" data-wt="caption" aria-live="polite"><strong></strong><small>'+icon('pin')+'<b></b></small><span></span><em></em></button>'+
   '<small id="wtHelp"></small>'+
   '<div class="wtBurst" hidden>'+icon('heart')+'</div></div><progress aria-label="Clip progress" value="0" max="100"></progress>'+
   '<div class="wtComments" id="wtSheet" hidden><div role="dialog" aria-label="Comments">'+
   '<header>3 comments<button data-wt="close" aria-label="Close comments">'+icon('close')+'</button></header><ol></ol><footer>Local cast &middot; No live chat</footer></div></div>';
  const get=k=>root.querySelector('[data-wt="'+k+'"]'),canvas=root.querySelector('canvas');
  const g=canvas.getContext('2d'),paint=warArt.player(),progress=root.querySelector('progress');
  const controls=root.querySelector('.wtControls'),stage=get('stage'),sheet=root.querySelector('.wtComments'),burst=root.querySelector('.wtBurst');
  const motion=matchMedia('(prefers-reduced-motion: reduce)');
  let paused=false,elapsed=0,last=0,frame=0,start=null,swiped=false,tapTimer=0,burstTimer=0;
  function reactions(){
   get('all').setAttribute('aria-pressed',String(!shelf));
   get('saved').setAttribute('aria-pressed',String(shelf===saved));
   get('following').setAttribute('aria-pressed',String(shelf===following));
   get('follow').setAttribute('aria-pressed',String(following.has(index)));
   get('follow').setAttribute('aria-label','Follow @'+clips[index].name);
   root.querySelector('.wtTabs span').textContent=(index+1)+' / '+clips.length;
   for(const [key,active,on,off] of [['like',liked.has(index),'Liked',likes[index]],['save',saved.has(index),'Saved','Save']]){
    get(key).setAttribute('aria-pressed',String(active));
    get(key).querySelector('span').textContent=active?on:off;
   }
  }
  const sheets=new Map(),portraits=new Image();
  portraits.src=cityArt('KekTok/Creators');
  function portrait(node,i){
   const ctx=node.getContext('2d');
   if(i>=first){delete node.dataset.face;paint.avatar(ctx,i-first);return}
   ctx.clearRect(0,0,112,112);
   const reveal=()=>{
    if(root.isConnected&&node.isConnected&&node.dataset.face===String(i)&&portraits.naturalWidth)
     ctx.drawImage(portraits,i*128,0,128,128,0,0,112,112);
   };
   node.dataset.face=String(i);
   if(portraits.complete&&portraits.naturalWidth)ctx.drawImage(portraits,i*128,0,128,128,0,0,112,112);
   else portraits.addEventListener('load',reveal,{once:true});
  }
  function draw(){
   const phase=elapsed/(clips[index].seconds*1000)%1;
   progress.value=phase*100;
   if(index>=first){paint(g,index-first,phase*100);return}
   const item=clips[index];
   let sheet=sheets.get(index);
   if(!sheet){
    const n=index;
    sheet=new Image();
    sheets.set(n,sheet);
    sheet.onload=()=>{if(root.isConnected&&n===index)draw()};
    sheet.src=cityArt('KekTok/'+item.id);
   }
   if(sheet.naturalWidth!==1880||sheet.naturalHeight!==3600){
    const bg=g.createLinearGradient(0,0,canvas.width,canvas.height);
    bg.addColorStop(0,'#312058');bg.addColorStop(1,'#071635');
    g.fillStyle=bg;g.fillRect(0,0,canvas.width,canvas.height);
    g.fillStyle='#ffffff';g.font='bold 34px sans-serif';g.fillText('@'+item.name,50,475);
    return;
   }
   const pos=Math.floor(phase*72);
   g.drawImage(sheet,(pos%8)*235,Math.floor(pos/8)*400,235,400,0,0,canvas.width,canvas.height);
  }
  function tick(now){
   if(!root.isConnected)return;
   if(!last)last=now;
   if(now-last>=1000/30-1){
    elapsed+=Math.min(128,now-last);
    last=now;
    draw();
   }
   frame=requestAnimationFrame(tick);
  }
  function playback(){
   cancelAnimationFrame(frame);
   last=0;
   stage.setAttribute('aria-label',paused?'Play short':'Pause short');
   stage.classList.toggle('paused',paused);
   root.querySelector('#wtHelp').textContent=paused?'Tap to play \u00b7 Double-tap to like':'Tap to pause \u00b7 Swipe for more';
   if(!paused&&sheet.hidden)frame=requestAnimationFrame(tick);
  }
  function cancelTap(){clearTimeout(tapTimer);tapTimer=0}
  function select(i,direction=0){
   cancelTap();
   burst.hidden=true;
   index=i;
   const item=clips[index],info=root.querySelector('.wtInfo');
   root.dataset.short=String(index+1);
   portrait(root.querySelector('.wtRail canvas'),index);
   info.querySelector('strong').textContent='@'+item.name;
   info.querySelector('span').textContent=item.line;
   info.querySelector('b').textContent=item.place+' \u00b7 '+item.seconds+'s';
   info.querySelector('em').textContent=tags[index];
   paused=motion.matches;
   elapsed=paused?item.poster*item.seconds*10:0;
   reactions();draw();playback();
   // The canvas already holds the next complete scene. Keep its edges
   // opaque and covered even across rapid swipes. Move just the caption.
   for(const effect of info.getAnimations())effect.cancel();
   if(direction&&!motion.matches)info.animate([{transform:'translateY('+direction*12+'px)'},{transform:'none'}],{duration:175,easing:'ease-out'});
  }
  function step(direction){
   for(let n=1;n<=clips.length;n++){
    const i=(index+n*direction+clips.length)%clips.length;
    if(!shelf||shelf.has(i)){select(i,direction);return}
   }
   shelf=null;
   reactions();
  }
  for(const [name,items] of [['like',liked],['save',saved],['follow',following]]){
   get(name).onclick=()=>{
    cancelTap();
    if(items.has(index))items.delete(index);else items.add(index);
    if(shelf===items)step(1);else reactions();
   };
  }
  for(const [name,items] of [['all',null],['following',following],['saved',saved]]){
   get(name).onclick=()=>{
    cancelTap();
    if(items&&!items.size){toast(items===saved?'Save a clip with the bookmark.':'Follow a creator with the plus.');return}
    shelf=items;
    if(shelf&&!shelf.has(index))step(1);else reactions();
   };
  }
  function comments(open){
   cancelTap();
   if(open){
    const list=sheet.querySelector('ol');
    list.replaceChildren();
    [clips[index].reply,...replies[index]].forEach((line,n)=>{
     const author=(index+1+n)%clips.length;
     const row=document.createElement('li');
     row.innerHTML=avatar+'<strong></strong><span></span>';
     portrait(row.querySelector('canvas'),author);
     row.querySelector('strong').textContent='@'+clips[author].name;
     row.querySelector('span').textContent=line;
     list.append(row);
    });
   }
   sheet.hidden=!open;
   controls.inert=open;
   appBack(open?'KekTok':'Apps');
   get('reply').setAttribute('aria-expanded',String(open));
   get(open?'close':'reply').focus({preventScroll:true});
   playback();
  }
  get('caption').onclick=get('reply').onclick=()=>comments(true);
  get('close').onclick=()=>comments(false);
  sheet.onclick=e=>{if(e.target===sheet)comments(false)};
  get('prev').onclick=()=>step(-1);
  get('next').onclick=()=>step(1);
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
  // Delay a pointer tap only. Keyboard activation toggles playback immediately.
  function toggle(){tapTimer=0;paused=!paused;playback()}
  stage.onclick=e=>{
   if(e.detail&&swiped){swiped=false;return}
   if(!e.detail){cancelTap();toggle();return}
   if(!tapTimer){tapTimer=setTimeout(toggle,260);return}
   cancelTap();
   liked.add(index);reactions();
   burst.hidden=false;
   clearTimeout(burstTimer);
   burstTimer=setTimeout(()=>{burst.hidden=true},520);
  };
  let wheelAt=-Infinity;
  root.addEventListener('wheel',e=>{
   if(e.ctrlKey||!e.deltaY||!sheet.hidden)return;
   e.preventDefault();
   if(e.timeStamp-wheelAt<190)return;
   wheelAt=e.timeStamp;
   step(e.deltaY>0?1:-1);
  },{passive:false});
  root.onkeydown=e=>{
   if(sheet.hidden&&(e.key==='ArrowUp'||e.key==='ArrowDown')){
    e.preventDefault();e.stopPropagation();step(e.key==='ArrowDown'?1:-1);
   }
  };
  const resetMotion=()=>select(index);
  motion.addEventListener('change',resetMotion);
  root.dispose=()=>{
   for(const sheet of sheets.values())sheet.onload=null;
   sheets.clear();
   motion.removeEventListener('change',resetMotion);
   cancelTap();clearTimeout(burstTimer);cancelAnimationFrame(frame);
  };
  select(index);
 }
 return ()=>{
  const root=document.createElement('section');
  feed(root);
  return root;
 };
})();
