'use strict';
// A shot is rendered exclusively from the two bundled art layers. Never request the webcam or screen.
const qShots=[];
function qCamera(p){
 const {btn,ico,mem}=p;
 const nav=()=>btn('home',ico('back',16)+' Home','Home','qsExit');
 if(mem.browse&&qShots.length){
  const i=Math.min(qShots.length-1,mem.frame||0),photo=qShots[i];
  return '<div class="qsCamera"><div class="qsTop">'+nav()+'<b>Practice roll</b>'+btn(()=>{mem.browse=false},'Camera','Back to camera','qsExit')+'</div>'+
   '<img class="qsPrint" alt="Practice '+(photo.wide?'scenery':'selfie')+'" src="'+photo.data+'"><div class="qsMeta"><span>'+photo.bg+' · '+photo.time+'</span><a download="Pingfist-'+photo.when+'.png" href="'+photo.data+'">Save PNG</a></div>'+
   '<div class="qsStrip">'+qShots.map((frame,j)=>btn(()=>{mem.frame=j},'<img alt="" src="'+frame.data+'">','Show photo '+(j+1),'qsThumb'+(j===i?' selected':''))).join('')+'</div><small>Six latest shots · Cleared on reload</small></div>';
 }
 return '<div class="qsCamera"><div class="qsTop">'+nav()+'<b>Camera</b><span>3 s</span></div>'+
  '<div class="qsFinder">'+(mem.land?'':p.face(306))+'<i></i></div>'+
  '<div class="qsModes">'+['Selfie','Scenery'].map((label,j)=>btn(()=>{mem.land=!!j},label,label,'qsMode'+(!!j===!!mem.land?' current':''))).join('')+'</div>'+
  '<div class="qsTools">'+btn(()=>{if(qShots.length){mem.browse=true;mem.frame=0}},qShots.length?'<img alt="" src="'+qShots[0].data+'">':'Empty',qShots.length?'Open practice roll':'No photos yet','qsThumb qsRoll')+
  btn(()=>{setTimeout(qShutter,0)},'<i></i>','Take a practice photo after three seconds','qsShutter')+
  btn(()=>{mem.land=!mem.land},'<svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 11a8 8 0 0 1 14-5l2 3m0-6v6h-6M20 13a8 8 0 0 1-14 5l-2-3m0 6v-6h6"/></svg>','Switch camera','qsFlip')+
  '</div><small>Practice art only · No camera or screen access</small></div>';
}
function qsImage(node){
 const source=getComputedStyle(node).backgroundImage;
 const image=new Image();
 image.src=source.slice(5,-2);
 return image.decode().then(()=>image);
}
async function qShutter(){
 const view=hud.querySelector('.qsFinder');
 if(!view||document.querySelector('.qsStudio'))return;
 const face=view.querySelector('.phPortrait');
 const session=ph;
 const stage=document.createElement('dialog');
 stage.className='qsStudio';
 stage.setAttribute('aria-label','Practice countdown. Click or press Escape to cancel.');
 stage.innerHTML='<canvas width="960" height="1200"></canvas><strong role="status"></strong>';
 const canvas=stage.firstChild,caption=stage.lastChild,g=canvas.getContext('2d');
 const valid=()=>stage.open&&ph===session&&ph.screen==='camera'&&ph.mode==='open'&&!document.hidden;
 document.body.append(stage);
 stage.showModal();
 stage.onclick=()=>stage.close();
 const cancel=()=>{if(document.hidden)stage.close()};
 document.addEventListener('visibilitychange',cancel);
 try{
  const [world,portrait]=await Promise.all([qsImage(document.querySelector('#world')),face?qsImage(face):null]);
  const h=world.height,w=Math.min(h*.8,world.width);
  g.drawImage(world,(world.width-w)*(portrait ? .82 : .50),0,w,h,0,0,960,1200);
  if(portrait){
   const css=getComputedStyle(face);
   const sw=portrait.width/2,sh=portrait.height/2;
   g.imageSmoothingEnabled=false;
   g.drawImage(portrait,sw*parseInt(css.backgroundPositionX)/100,sh*parseInt(css.backgroundPositionY)/100,sw,sh,-2,238,964,964);
  }
  const wait=ms=>new Promise(resolve=>setTimeout(resolve,ms));
  for(const n of [3,2,1,0]){
   if(!valid())return;
   caption.textContent=n;
   await wait(n?1000:260);
  }
  caption.hidden=true;
  await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
  if(!valid())return;
  const when=Date.now();
  qShots.unshift({when,time:phTime(when).at,bg:maps[map],wide:!portrait,data:canvas.toDataURL('image/png')});
  if(qShots.length>6)qShots.pop();
  await wait(240);
  if(valid()){ph.mem.browse=true;ph.mem.frame=0;refresh()}
 }catch{
  if(valid())phNotice('No image saved. Open the bundled offline or hosted playbook.');
 }finally{
  document.removeEventListener('visibilitychange',cancel);
  stage.close();stage.remove();
  hud.querySelector('.qsRoll,.qsExit')?.focus({preventScroll:true});
 }
}
document.addEventListener('keydown',event=>{
 const dialog=document.querySelector('.qsStudio[open]');
 if(!dialog)return;
 event.stopImmediatePropagation();
 if(event.key==='Escape'){event.preventDefault();dialog.close()}
},true);
