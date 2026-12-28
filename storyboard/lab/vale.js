'use strict';
// Five descendants of Quiet Hours. Landscapes are layered paths, kept off the hit surface.
function qLandscape(kind){
 const colors=[
 ['#ffdda1','#cb7f83','#884671','#531e56','#351d45','#231934'],
 ['#f6f0bd','#90c6e0','#5584ae','#315578','#192d4b','#172141'],
 ['#ffe2b9','#fab78d','#db7881','#763b68','#402d53','#2b2147'],
 ['#acfbff','#6788c6','#365887','#203c6f','#121d41','#121630'],
 ['#ffffff','#b7d8c3','#7ab9a4','#3a7779','#1f525b','#103333']
 ][kind];
 const x=[284,93,109,305,277][kind],y=[207,161,100,189,166][kind];
 let s='<svg class="qScene" aria-hidden="true" viewBox="0 0 400 600"><circle cx="'+x+'" cy="'+y+'" r="61" fill="'+colors[0]+'" opacity=".15"/><circle cx="'+x+'" cy="'+y+'" r="42" fill="'+colors[0]+'"/>';
 if(kind===3)for(let j=0;j<58;j++)s+='<circle cx="'+j*43%402+'" cy="'+j*j*17%240+'" r="'+(j%4*.33+.3)+'" fill="#fff" opacity=".66"/>';
 const paths=[
 'M0 157 26 166 66 142 94 166 119 147 177 192 204 198 221 183 266 214 326 167 350 180 379 155 400 171',
 'M0 140 48 184 70 179 79 195 94 201 140 253 171 229 206 251 261 211 271 215 330 168 350 187 400 119',
 'M0 203 61 223 76 217 105 237 138 243 180 276 259 247 307 262 360 218 400 212',
 'M0 226 42 238 75 275 160 296 239 305 299 249 321 254 371 226 400 191',
 'M0 307Q60 282 180 341T400 269'
 ];
 paths.forEach((d,i)=>{
  const transform='translate('+(kind%2?400:0)+' '+((kind===2?-80:0)+(i*kind%4)*11)+') scale('+(kind%2?-1:1)+' 1)';
  s+='<g transform="'+transform+'"><path fill="'+colors[i+1]+'" d="'+d+'V600H0Z"/>';
  if(i===1)s+='<path opacity=".42" fill="'+colors[0]+'" d="M0 140 48 184 23 169 20 174 9 168 4 173 0 168M271 215 330 168 351 187 321 178 312 192 300 201 298 196 M351 188 400 119 400 142 377 169 373 167Z"/>';
  if(i===4)for(let j=0;j<60;j++){
   const tx=j*7,h=(j*137%35)+16;
   s+='<path fill="'+colors[5]+'" transform="translate('+tx+' '+(340+Math.sin((tx-140)/69)*24)+') scale('+(h/43)+')" d="M0 -52 9 -28 5 -29 13 -11 8 -13 16 6 3 5V14H-3V5H-16L-8 -14 -13 -11 -4 -30 -9 -28Z"/>';
  }
  s+='</g>';
 });
 return s+'</svg>';
}
function qDate(p){return '<div class="qaDate"><span class="qDay">'+p.day+'</span><time class="qTime">'+p.clock+'</time></div>'}
function qIdentity(p){
 return '<div class="qaHero">'+p.face(70)+'<div><b>'+p.short+' <small>· '+qLabels[p.tier]+'</small></b><span>'+p.streak+' this life</span>'+p.heat()+'</div><strong>'+p.ko+'<small>K.O.</small></strong></div>';
}
(()=>{
 const shell=(n,meta,i,theme,home)=>qStudy(n,meta,{wall:'linear-gradient('+['#51316b,#ea7182 18%,#ffcb89 37%,#251a39 71%','#15275c,#6b98d0 19%,#f3dec9 34%,#101c39','#803459,#fc9a87 13%,#ffd39a 22%,#592851','#141339,#304f90 18%,#80cfe3 35%,#1c2042','#215960,#8fc4b2 22%,#e6e7bf 32%,#17363a'][i]+')',shell:['#d9a791','#9cb0cf','#dfa996','#727486','#adc9c1'][i],accent:'#ffc992',...theme},p=>qLandscape(i)+'<div class="qaHome">'+home(p)+'</div>');
 shell(121,['Golden Hour','Live activity','The original mountain lock screen now has room for a character, four apps and three recent calls. Tap your portrait to see the next streak tier.','Tap the character card. Use Next tier, then Death. Only the streak cools down. Test Protect and Map in the dock.','Can you read the last three calls without opening Messages?'],0,{cut:'notch'},p=>{
  const detail=p.mem.forecast,next=qSteps[p.tier+1];
  return qDate(p)+p.btn(()=>{p.mem.forecast=!detail},detail?
   '<div class="qaHero">'+p.face(64)+'<div><b>'+(next?qLabels[p.tier+1]+' in '+(next-p.streak)+' K.O.':'Top tier reached')+'</b><span>'+p.streak+' this life · '+p.ko+' total</span>'+p.heat()+'</div></div>':qIdentity(p),
   detail?'Show match totals':'Check the next streak tier','qaHit v5Demo')+p.apps()+p.feed(3);
 });
 shell(122,['Snowline','Match clock','Switch the top clock between local time and the length of this practice session. Messages stay visible below your character.','Tap the clock. Switch apps and come back to see the time elapsed on this battleground.','Is elapsed time worth keeping on Home?'],1,{cut:'dot',radius:45},p=>{
  const run=p.mem.elapsed;
  return p.btn(()=>{p.mem.elapsed=!run},'<span>'+(run?p.short+'  ·  Elapsed':'Local  ·  '+p.day)+' &nbsp; ⇄</span><b class="'+(run?'qElapsed':'qTime')+'">'+(run?qElapsed():p.clock)+'</b>',run?'Show local time':'Show elapsed time','qaChrono v5Demo')+
   '<div class="qaGlass">'+qIdentity(p)+p.feed(2)+'</div>'+p.apps(55,'round');
 });
 shell(123,['Postcard','Portrait framing','Turn the character tile into a tiny camera contact sheet. Switch from the player to a landscape, then take the picture from the dock.','Tap the portrait to switch between selfie and scenery. Open Camera and use the shutter.','Does a preview on Home help you frame the next shot?'],2,{radius:49},p=>{
  const wide=p.mem.land;
  return '<div class="qaPostal">'+qDate(p)+p.btn(()=>{p.mem.land=!wide},(wide?'<span class="qaPic"></span>':p.face(100))+'<small>'+(wide?'Scenery':'Selfie')+'</small>','Change camera framing','qaPrint v5Demo')+'</div>'+
   '<div class="qaTape">'+p.face(47)+'<span><b>'+p.streak+' this life</b>'+p.heat()+'</span><strong>'+p.ko+' K.O.</strong></div>'+p.apps()+p.feed(3);
 });
 shell(124,['Night Ferry','Reading mode','A single moon switch boosts text contrast over the night sky. The portrait, streak and pending orders keep their places.','Tap the moon near the clock, then try Game size and send yourself an Ally call.','Is a solid background easier to read in combat?'],3,{cut:'dot'},p=>{
  return '<div class="qaNight'+(p.mem.paper?' qaPaper':'')+'"><div class="qaTop">'+qDate(p)+p.btn(()=>{p.mem.paper=!p.mem.paper},'<i></i><span>'+(p.mem.paper?'Use glass':'Go solid')+'</span>','Change contrast','qaMoon v5Demo')+'</div>'+qIdentity(p)+p.apps(48,'round')+p.feed(3)+'</div>';
 });
 shell(125,['Green Valley','Personal pickup log','One Home shortcut starts a personal practice pickup timer. No timers are inferred from the map or from teammates.','Tap Pick up to simulate Regen and then Berserking. Check the timers again after you dock the phone.','Is a timer easier to spot beside the apps than on the map?'],4,{cut:'notch'},p=>{
  const active=Object.keys(raid);
  return qDate(p)+qIdentity(p)+p.btn(()=>{pickup()},'<i>+</i><span>Pick up</span><b class="qaBuff">'+(active.length?active.map(k=>(k==='REGEN'?'Regen':'Berserk')+' ~'+timer(k)).join(' · '):'No active buffs')+'</b>','Simulate a pickup','qaPick v5Demo')+p.apps()+p.feed(2);
 });
})();
function qElapsed(){
 const m=Math.max(0,Math.floor((Date.now()-ph.started)/1000));return pad(Math.floor(m/60))+':'+pad(m%60)
}
setInterval(()=>{const e=document.querySelector('#hud .qElapsed');if(e)e.textContent=qElapsed()},1000);
