// Only the three public previews belong to this tab. Opening Media never starts audio.
const musicPlayer=(()=>{
 const tracks=musicAssets;
 const mixes={Chill:false,Battle:false,Fanfare:false};
 const queue=[],listeners=new Set();
 let audio=null,pendingItem=null,request=0,index=0,volume=35,status='idle',error='';
 let manual=false,combat=false,suspended=false;
 const valid=i=>Number.isInteger(i)&&i>=0&&i<tracks.length;
 const automatic=()=>Object.values(mixes).some(Boolean);
 const duration=()=>Number.isFinite(audio?.duration)?audio.duration:tracks[index].duration||0;
 function state(){
  return {index,volume,error,combat,manual,suspended,auto:automatic(),mixes:{...mixes},queue:queue.map(item=>item.index),
   playing:status==='playing',paused:status==='paused',loading:status==='loading',
   elapsed:audio?.currentTime||0,duration:duration()};
 }
 function subscribe(listener){
  listeners.add(listener);
  listener(state());
  return ()=>listeners.delete(listener);
 }
 function update(){
  if(!listeners.size)return;
  const snapshot=state();
  for(const listener of listeners)listener(snapshot);
 }
 // Retire both the event source and any pending play() promise before switching.
 function release(){
  const old=audio;
  audio=pendingItem=null;request++;status='idle';manual=false;
  if(old){
   old.pause();
   old.removeAttribute('src');
   old.load();
  }
 }
 function idle(message=''){
  release();
  error=message;
  update();
 }
 function stop(){
  suspended=true;
  idle();
 }
 function fail(reason){
  suspended=true;
  idle(reason?.name==='NotAllowedError'?'Playback blocked. Tap Play to retry.':'Preview unavailable. Try another track.');
 }
 function resume(){
  const id=++request;
  status='loading';
  try{
   audio.play().then(()=>{
    if(id!==request)return;
    // A refusal keeps the request in the queue. Duplicate tracks are distinct.
    if(pendingItem){
     const position=queue.indexOf(pendingItem);
     if(position!==-1)queue.splice(position,1);
     pendingItem=null;
    }
    status='playing';
    update();
   },reason=>{if(id===request)fail(reason)});
  }catch(reason){fail(reason);return}
  update();
 }
 function start(i,override=true,item=null){
  if(!valid(i))return;
  release();
  pendingItem=item;
  index=i;manual=override;suspended=false;error='';
  const track=tracks[index];
  if(!track.src){fail();return}
  try{
   const player=audio=new Audio();
   player.volume=volume/100;
   player.ontimeupdate=player.ondurationchange=()=>{if(audio===player)update()};
   player.onended=()=>{if(audio===player&&status!=='paused')advance()};
   player.onerror=()=>{if(audio===player)fail()};
   player.onpause=()=>{
    if(audio!==player||player.ended||!player.paused||status==='paused')return;
    request++;status='paused';update();
   };
   player.src=track.src;
  }catch(reason){fail(reason);return}
  resume();
 }
 // Fanfare is an edge of the simulated fight. It is never the resting mix.
 function follow(exiting=false){
  const kind=combat?'Battle':exiting&&mixes.Fanfare?'Fanfare':'Chill';
  if(mixes[kind])start(tracks.findIndex(t=>t.kind===kind),false);
  else idle();
 }
 function setCombat(value){
  if(combat===value)return;
  combat=value;
  if(automatic()&&!suspended&&status!=='paused')follow(!combat);
  else update();
 }
 function setMix(kind,value){
  if(!Object.hasOwn(mixes,kind)||mixes[kind]===value)return;
  mixes[kind]=value;
  if(suspended||manual||status==='paused'){update();return}
  const phase=combat?'Battle':'Chill';
  const affected=audio ? !mixes[tracks[index].kind] : kind===phase&&value;
  if(affected)follow();
  else update();
 }
 function setAuto(value){
  for(const kind of Object.keys(mixes))mixes[kind]=value;
  if(!value)idle();
  else if(!suspended&&status!=='paused')follow();
  else update();
 }
 function playQueued(position){
  if(!Number.isInteger(position)||position<0||position>=queue.length)return;
  const item=queue[position];
  start(item.index,true,item);
 }
 function play(i){
  if(i!==undefined)start(i);
  else if(status==='paused')resume();
  else if(queue.length)playQueued(0);
  else if(mixes[combat?'Battle':'Chill'])follow();
  else start(index);
 }
 function toggle(){
  if(status==='playing'||status==='loading'){
   request++;status='paused';audio.pause();update();
  }else play();
 }
 function advance(){
  // A victory cue returns directly to Chill. A manual Fanfare is an ordinary song.
  if(queue.length&&(manual||tracks[index].kind!=='Fanfare'))playQueued(0);
  else follow();
 }
 function step(delta){
  if(delta>0&&queue.length)playQueued(0);
  else if(!manual&&mixes[combat?'Battle':'Chill'])follow();
  else start((index+delta+tracks.length)%tracks.length);
 }
 function seek(seconds){
  if(audio&&Number.isFinite(seconds)&&duration()>0){
   audio.currentTime=Math.max(0,Math.min(duration(),seconds));
   update();
  }
 }
 function setVolume(percent){
  if(!Number.isFinite(percent))return;
  volume=Math.max(0,Math.min(100,Math.round(percent)));
  if(audio)audio.volume=volume/100;
  update();
 }
 function enqueue(i){
  if(!valid(i)||queue.length>=100)return false;
  queue.push({index:i});update();return true;
 }
 function remove(position){
  if(!Number.isInteger(position)||position<0||position>=queue.length)return;
  queue.splice(position,1);update();
 }
 function clearQueue(){queue.length=0;update()}
 window.addEventListener('pagehide',stop);
 return {tracks,state,subscribe,play,toggle,stop,next:()=>step(1),previous:()=>step(-1),seek,
  setVolume,setAuto,setMix,setCombat,enqueue,playQueued,remove,clearQueue};
})();
