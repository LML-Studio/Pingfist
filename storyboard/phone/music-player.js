// Only the three public previews belong to this tab. Opening Apps never starts audio.
const musicPlayer=(()=>{
 const tracks=musicAssets;
 // Public file IDs stay stable. Dungeon shares the Open World preview.
 const aliases={Chill:'OpenWorld',Battle:'Boss'};
 const tracksByMix={Boss:'Battle',Dungeon:'Chill',OpenWorld:'Chill',Fanfare:'Fanfare'};
 // Power, the four mix choices and a temporary Stop are independent in this tab.
 const mixes={Boss:true,Dungeon:true,OpenWorld:true,Fanfare:true};
 const trackIndex=mix=>tracks.findIndex(t=>t.kind===tracksByMix[mix]);
 const trackKind=i=>aliases[tracks[i].kind]||tracks[i].kind;
 const queue=[],listeners=new Set();
 let audio=null,pendingItem=null,request=0,index=0,volume=35,status='idle',error='';
 let enabled=false,manual=false,combat=false,dungeon=false,suspended=false,kind=trackKind(index);
 const phase=()=>combat?'Boss':dungeon?'Dungeon':'OpenWorld';
 const valid=i=>Number.isInteger(i)&&i>=0&&i<tracks.length;
 const waiting=()=>enabled&&!suspended&&status==='idle'&&!mixes[phase()]&&Object.values(mixes).some(Boolean);
 const duration=()=>Number.isFinite(audio?.duration)?audio.duration:tracks[index].duration||0;
 function state(){
  return {index,kind,volume,error,combat,dungeon,manual,suspended,auto:enabled,waiting:waiting(),mixes:{...mixes},queue:queue.map(item=>item.index),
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
  if(!enabled)return;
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
 function start(i,override=true,item=null,mix){
  if(!enabled||!valid(i))return;
  release();
  pendingItem=item;
  index=i;kind=trackIndex(mix)===index?mix:trackKind(index);manual=override;suspended=false;error='';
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
  const target=exiting&&mixes.Fanfare?'Fanfare':phase();
  if(mixes[target])start(trackIndex(target),false,null,target);
  else{kind=target;idle()}
 }
 function setCombat(value){
  if(combat===value)return;
  combat=value;
  if(enabled&&!suspended&&status!=='paused')follow(!combat);
  else update();
 }
 function setDungeon(value){
  if(dungeon===value)return;
  dungeon=value;
  // A zone change during a fight or its victory cue only changes the return mix.
  if(!enabled||combat||manual||suspended||status==='paused'||(audio&&kind==='Fanfare'))update();
  else follow();
 }
 function setMix(key,value){
  const mix=aliases[key]||key;
  if(!Object.hasOwn(mixes,mix)||mixes[mix]===value)return;
  mixes[mix]=value;
  if(!enabled||suspended||manual||status==='paused'){update();return}
  const affected=audio ? !mixes[kind] : mix===phase()&&value;
  if(affected)follow();
  else update();
 }
 function setAuto(value){
  if(typeof value!=='boolean'||enabled===value)return;
  enabled=value;
  suspended=false;
  if(enabled)follow();
  else idle();
 }
 // User-initiated login simulation. Replace any earlier playback request.
 // Never fetch audio on a real page load or when automatic music is off.
 function login(){
  if(!enabled)return;
  suspended=false;
  follow();
 }
 function playQueued(position){
  if(!Number.isInteger(position)||position<0||position>=queue.length)return;
  const item=queue[position];
  start(item.index,true,item);
 }
 function play(i,mix){
  if(!enabled)return;
  if(i!==undefined)start(i,true,null,mix);
  else if(status==='paused')resume();
  // Play after Stop resumes the current mix. Next, Play queue and track endings consume the queue.
  else{suspended=false;follow()}
 }
 function toggle(){
  if(status==='playing'||status==='loading'||waiting())stop();
  else play();
 }
 function advance(){
  // A victory cue returns to the current zone. A manual Fanfare is an ordinary song.
  if(queue.length&&(manual||kind!=='Fanfare'))playQueued(0);
  else follow();
 }
 function step(delta){
  if(!enabled||suspended)return;
  if(delta>0&&queue.length)playQueued(0);
  else if(!manual)follow();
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
 return {tracks,trackIndex,trackKind,state,subscribe,play,toggle,stop,next:()=>step(1),previous:()=>step(-1),seek,
  setVolume,setAuto,setMix,setCombat,setDungeon,login,enqueue,playQueued,remove,clearQueue};
})();
