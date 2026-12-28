// Five launcher patterns. The tactical tray belongs to the phone, never the wallpaper.
(()=>{
 const keys=['chat','stats','rep','settings'],labels=['Team chat','PvP stats','Reputation','Settings'];
 const box=(x,y,w,h)=>'left:'+x+'px;top:'+y+'px;width:'+w+'px;height:'+h+'px;';
 const div=(cls,x,y,w,h,inner)=>'<div class="pk '+cls+'" style="'+box(x,y,w,h)+'">'+inner+'</div>';
 const ink=['#ff639e','#59dcff','#ffda42','#c094ff'];
 const art=(s)=>'<svg class="pkDraw" width="400" height="532" viewBox="0 0 400 532" fill="none" aria-hidden="true">'+s+'</svg>';
 const path=(d,c,w=2,fill='none')=>'<path d="'+d+'" stroke="'+c+'" stroke-width="'+w+'" fill="'+fill+'" stroke-linecap="round" stroke-linejoin="round"/>';
 const disk=(x,y,r,c,w=2,fill='none')=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" stroke="'+c+'" stroke-width="'+w+'" fill="'+fill+'"/>';
 const app=(p,k,x,y,w,h,cls='',sz=32)=>p.btn(keys[k],p.ico(keys[k],sz)+'<span>'+labels[k]+'</span>','Open '+labels[k],'pkApp '+cls,box(x,y,w,h)+'--app:'+ink[k]);
 const near=(p,w)=>'<div class="pkSplit" style="width:'+w+'px"><span>'+p.allies+' Allies</span><span>'+p.foes+' Foes</span></div>'+p.meter(w,13);
 const note=p=>'<small>'+p.lastFrom+' &nbsp; / &nbsp; '+p.short+'</small><b>'+p.latest+'</b>';
 const tag=p=>'<small>K.O.</small> ×'+p.ko;
 const stars=(n)=>Array.from({length:n},(_,i)=>disk((i*77+15)%400,(i*39+15)%532,i%3*.65+.6,'none',0,i%2?'#ffffff9c':'#acebff72')).join('');
 phoneStudy(81,['Pulse Island','Live widgets','A glass launcher puts the current call and nearby pressure over a ribbon of light. Four apps sit above a fixed tactical tray.','Tap Last two calls. Trigger Ally call twice. Read the gap between messages on the portrait ring, then tap either call to jump into Chat.','Can you distinguish a burst of calls from a quiet minute without reading timestamps?'],
 {shell:'#be9fee',accent:'#68f3ff',radius:55,wall:'radial-gradient(ellipse at 16% 55%,#d13d9e,transparent 51%),linear-gradient(145deg,#20154f,#351064 45%,#11518b 85%,#0c1535)'},p=>{
   let streams='';
   for(let i=0;i<29;i++)streams+=path('M-30 '+(417-i*4)+' Q76 '+(339-i*7)+' 155 '+(337-i*6)+' T450 '+(11+i*7),i%4===0?'#fdd3ff85':'#ff73d4a1',i%4===0?3:1.4);
   for(let i=0;i<30;i++)streams+=path('M-40 '+(188+i*3)+' C90 '+(92+i*6)+' 213 '+(531+i*2)+' 460 '+(238+i*5),i%3===0?'#96ebff91':'#5690ff9c',2);
   const big=p.mem.read;
   const gap=Math.max(0,Math.floor((p.history.at(-1).ms-p.history.at(-2).ms)/1000));
   const ring=big?'<svg class="pkGap" viewBox="0 0 166 166" aria-hidden="true"><circle cx="83" cy="83" r="79" pathLength="60" fill="none" stroke="#fff2" stroke-width="5"/><circle cx="83" cy="83" r="79" pathLength="60" fill="none" stroke="'+(gap<5?'#ff689c':'#54f7ee')+'" stroke-width="5" stroke-linecap="round" transform="rotate(-90 83 83)" stroke-dasharray="'+Math.min(60,gap)+' 60"/></svg><span class="pkDelta">'+(gap>=60?'60+':gap||'&lt;1')+'s apart</span>':'';
   return art(stars(48)+streams)+(big?'':div('pkWord',23,12,351,46,'<b>Ping<span>fist</span></b><small>'+p.bg+'</small>'))+
   p.btn(()=>{p.mem.read=!big},'<div class="pkHalo">'+p.face(146)+ring+'</div><section><small>'+(big?'LAST TWO CALLS':'NEARBY')+'</small>'+(big?'<b>'+p.history.at(-2).who+' › '+p.lastFrom+'</b>':near(p,155))+'<strong>'+tag(p)+'</strong></section><span class="pkPager">'+(big?'‹ Live pressure':'Last two calls ›')+'</span>',big?'Show live pressure':'Compare the last two calls','pkGlass',box(19,74,362,190))+
   (big?div('pkQuickGauge',19,5,362,63,near(p,325))+p.history.slice(-2).map((m,i)=>p.btn('recall|'+(1-i),'<small>'+m.at+' · '+m.who+'</small><b>'+m.text+'</b>','Jump to '+m.who+' at '+m.at,'pkEvent',box(17+186*i,276,179,101))).join(''):p.btn('chat',p.ico('chat',30)+'<div>'+note(p)+'</div>','Read team chat','pkLast',box(19,278,362,88)))+
   keys.map((_,i)=>app(p,i,9+i*96,389,94,123,'pkTile',37)).join('');
 });
 phoneStudy(82,['Thumbprint','One hand','Apps follow the arc of a thumb around a raised grip. The character and quick messages keep their place while you change hands.','Mirror the shortcuts with Switch hand. Try a tighter arc with Reach. Return Home and repeat from the other side.','Do the outer icons stay within reach? The quick bar stays fixed so healing never swaps sides.'],
 {shell:'#ffda48',accent:'#ffdf34',radius:42,wall:'radial-gradient(circle at 20% 90%,#511d6b,#14102d 67%)'},p=>{
   const flip=p.mem.mirror,mirror=(x,w)=>flip?400-x-w:x;
   let rings='';
   for(let i=0;i<14;i++)rings+=disk(flip?400:0,532,70+i*23,i===5?'#ffdf34':'#bd92ff55',i===5?5:1.3);
   return art(rings)+div('pkGripHero',20,12,129,126,p.face(127))+div('pkGripStats',154,20,220,121,'<strong>'+tag(p)+'</strong>'+near(p,204))+
   p.btn('chat',note(p),'Read the latest call','pkGripMsg',box(20,146,360,78))+
   (p.mem.tight?[[9,261],[114,282],[198,369],[269,446]]:[[8,238],[133,260],[229,330],[291,431]]).map(([x,y],i)=>app(p,i,mirror(x,p.mem.tight?86:102),y,p.mem.tight?86:102,p.mem.tight?78:91,'pkArc',p.mem.tight?24:31)).join('')+
   p.btn(()=>{p.mem.tight=!p.mem.tight},'Reach '+(p.mem.tight?'+':'−'),'Adjust reach','pkReach',box(mirror(277,104),238,104,49))+
   p.btn(()=>{p.mem.mirror=!flip},'<b>'+(flip?'←':'→')+'</b> Switch hand','Mirror app shortcuts','pkGrip',box(mirror(14,137),390,137,129));
 });
 phoneStudy(83,['Split Signal','Twin display','Fold the home screen along a bright hinge. The upper pane keeps the team visible while the lower pane can hold a second app preview.','Tap the hinge to mark a call and the nearby counts together. Change pressure and cycle previews. The hinge keeps the original numbers.','Does keeping the preview still help when a new alert arrives? Try changing the nearby pressure.'],
 {shell:'#56e8d4',accent:'#5affcd',radius:28,wall:'linear-gradient(165deg,#153654,#102e3e 45%,#160e27 48%)'},p=>{
  const mode=p.mem.peek||0;
  let lines='';
  for(let i=0;i<=10;i++)lines+=path('M'+(i*40)+' 0v226 M0 '+i*22+' h400','#7dedf722',1);
  const pin=p.mem.pin||p.history.at(-1);
  const info=['<small>'+pin.who+' • '+pin.at+'</small><b>'+pin.text+'</b>','<small>50 MATCHES • PvP STATS</small><b>'+p.stat('win')+' won / 36 wins</b>','<small>'+p.short+' • REPUTATION</small><b>'+p.stat('standing')+'</b>'][mode];
  return art(lines+path('M-1 74h40l25 46 28-98 29 168 32-128 23 45h225','#60f5d5',4)+path('M-1 74h40l25 46 28-98 29 168 32-128 23 45h225','#d4fff1',1.4))+
    div('pkTwinFace',2,7,195,213,p.face(202))+div('pkTwin',193,17,188,178,'<small>NEARBY • '+p.short+'</small><strong>'+tag(p)+'</strong>'+near(p,173))+
    p.btn(()=>{p.mem.pin=p.mem.pin?null:{...p.history.at(-1),allies:p.allies,foes:p.foes};p.mem.peek=0},'<span>'+(p.mem.pin?'HELD  '+p.mem.pin.allies+' vs '+p.mem.pin.foes+'  /  RELEASE':'HOLD CALL + COUNTS')+'</span>','Freeze or release the last call and the nearby counts','pkHinge',box(0,215,400,34))+
    p.btn(()=>{p.mem.peek=(mode+1)%3},'CYCLE PREVIEW &nbsp; '+(mode+1)+' / 3 &nbsp; ›','Cycle app preview','pkCycle',box(101,248,198,42))+
    p.btn(keys[mode],p.ico(keys[mode],33)+'<span>'+info+'</span>','Open '+labels[mode],'pkPreview',box(15,299,370,93))+
    keys.map((_,i)=>app(p,i,10+i*96,404,93,110,'pkSwitch')).join('');
 });
 phoneStudy(84,['Bubble Wrap','Message privacy','The player sits in a floating lens. Hide the content of team alerts during a screen share while keeping their sender in view on Home.','Tap the message lens to veil it. Simulate an ally call, then tap again to read it or open Team chat.','Only the home preview is covered. Does a private preview help when chat and docked alerts remain readable?'],
 {shell:'#ee91ed',accent:'#ffb3eb',radius:59,wall:'radial-gradient(ellipse at 48% 94%,#165fa0,transparent 66%),linear-gradient(#260a49,#772985 51%,#1e215a)'},p=>{
  const veil=!!p.mem.veil;
  return art(stars(39)+Array.from({length:14},(_,i)=>disk((i*117)%400,50+i*35,i*2+5,'#facaff55',1,'#b377ff24')).join(''))+
   div('pkOrbHero',117,9,166,166,p.face(159))+
   div('pkPopKo',260,113,107,57,tag(p))+
   p.btn(()=>{p.mem.veil=!veil},p.ico(veil?'lock':'chat',25)+'<span><small>'+p.lastFrom+' / '+(veil?'TAP TO REVEAL':'TAP TO COVER')+'</small><b>'+(veil?'Message hidden':p.latest)+'</b></span>','Toggle message visibility','pkVeil',box(15,190,370,89))+
   p.btn('pressure',near(p,206),'Cycle nearby counts','pkBubbleBar',box(73,289,254,75))+
   [[5,358],[100,414],[199,414],[294,358]].map(([x,y],i)=>app(p,i,x,y,100,101,'pkOrb')).join('');
 });
 phoneStudy(85,['Night Line','Return stop','An illuminated transit line threads through four stations. The express key connects the apps into a continuous route.','Choose a stop, then press Express. Use the transfer key beside Home to ride through all four apps without returning.','Compare taking the express with tapping a station directly. Which icon deserves a permanent shortcut?'],
 {shell:'#ff65b1',accent:'#ffec69',radius:35,wall:'linear-gradient(152deg,#27124b,#110d27)'},p=>{
  const k=p.mem.station||0;
  let diagram='';
  const pts=[[27,183],[201,247],[27,313],[201,376]];
  const rails='M-30 159H91V212L272 277L103 344L279 405L315 532';
  for(let i=0;i<4;i++)diagram+=path(rails,['#642c75','#130a20','#ff4b9d','#ffdbea'][i],[29,20,12,3][i]);
  return art(diagram)+div('pkTrain',13,11,374,133,p.face(117)+'<div><strong>'+tag(p)+'</strong>'+near(p,210)+'</div>')+
   pts.map(([x,y],i)=>app(p,i,x,y,167,57,'pkStop '+(k===i?'lit':''),27)).join('')+
   p.btn(()=>{p.mem.station=(k+1)%4},'Next stop &nbsp; ›','Choose the next express station','pkNextStop',box(17,459,131,55))+
   p.btn('express','<small>EXPRESS</small>'+labels[k],'Express to '+labels[k],'pkExpress',box(157,459,228,55));
 });
})();
