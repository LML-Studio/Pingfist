// Everyday phones · five homes built around familiar mobile interactions.
(()=>{
 const keys=['chat','stats','rep','settings'], labels=['Messages','PvP stats','Reputation','Settings'];
 const row=(p,style='',size=60)=>'<div class="ocRow '+style+'">'+keys.map((key,i)=>p.btn(key,p.appIcon(key,size)+'<span>'+labels[i]+'</span>'+(key==='chat'&&p.unread?'<sup>'+p.unread+'</sup>':''),labels[i],'ocApp')).join('')+'</div>';
 const v=(cls,txt)=>'<div class="'+cls+'">'+txt+'</div>';
 const face=(p,w)=>'<span class="ocFace">'+p.face(w)+'</span>';
 const balance=p=>'<span class="ocBalance"><span>'+p.allies+' allies</span><span>'+p.foes+' foes</span></span>'+p.meter('100%',9);
 const recent=p=>'<span class="ocRecent">'+p.appIcon('chat',37)+'<span><strong>'+p.lastFrom+'</strong><small>'+p.history.at(-1).at+'</small><span>'+p.latest+'</span></span></span>';
 const pills=(i,n)=>'<span class="ocPills">'+Array.from({length:n},(_,k)=>'<i class="'+(k===i?'here':'')+'"></i>').join('')+'</span>';
 const phone=(n,meta,theme,paint)=>phoneStudy(n,meta,{cut:'island',radius:58,...theme},p=>'<div class="ocBase">'+paint(p)+'</div>');
 phone(101,['Glass Stack','Widget stack','A stack of previews sits below a familiar app grid. Check the latest call, win rate or faction progress in one place.','Swipe the wide widget or tap to cycle through the last message, win rate and reputation. Your quick calls stay put.','Which widget would you leave on top during a match?'],
 {wall:'radial-gradient(ellipse 122% 75% at 116% 52%,#160b43 18%,#5636ca 49%,#b4a5ff 52%,#ffbbd6 53%,transparent 53.3%),radial-gradient(ellipse 160% 91% at 98% 74%,#170d53 5%,#792b9f 51%,#ff6898 53%,#ffc3ab 55%,#2b1967 56%,#181342 75%,#3d62dd)',shell:'#b3aec6',accent:'#95bfff'},p=>{
  const i=p.mem.page||0;
  const details=[recent(p),p.appIcon('stats',43)+'<div><b>72% wins</b><small>36 of 50 matches</small></div>',p.appIcon('rep',43)+'<div><b>Honored · '+p.short+'</b><small>'+p.repPoints.toLocaleString('en-US')+' of 12,000 points</small></div>'];
  return v('ocPair',p.btn('stats',face(p,83)+'<span><b>'+p.ko+'</b> K.O.</span><small>'+p.short+' · Live</small>','Open PvP stats','ocProfile ocPane')+
   p.btn('pressure','<small>Nearby '+p.ico('target',17)+'</small><b>'+p.allies+'<i> / </i>'+p.foes+'</b>'+p.meter('100%',11)+'<span>Allies &nbsp; / &nbsp; Foes</span>','Change nearby pressure','ocNearby ocPane'))+
   row(p)+p.btn(()=>{p.mem.page=(i+1)%3},'<span class="ocWidget">'+details[i]+'</span>'+pills(i,3),'Next widget','ocStack ocPane v4Demo')+
   v('ocCaption','Smart stack');
 });
 // A dusk wallpaper with the terrain receding naturally through the mist.
 const peaks='<svg aria-hidden="true" class="ocPeaks" viewBox="0 0 400 600"><circle cx="274" cy="162" r="40" fill="#ffe8c5"/>'+
 ['M0 207 40 199 71 163 84 170 132 99 142 113 151 108 203 177 258 195 306 147 325 165 362 129 400 158','M0 144 40 167 63 156 99 201 122 195 174 230 210 219 245 231 312 169 369 120 400 110','M0 220 69 243 115 267 157 251 193 253 268 207 341 189 400 138','M0 212 57 231 74 253 183 290 250 269 311 256 358 224 400 203','M0 304 93 326 178 315 285 285 360 289 400 256'].map((path,i)=>'<path d="'+path+' V600 H0Z" fill="'+['#e59a93','#ad6c89','#79587d','#51476c','#2e2f54'][i]+'"/>').join('')+
 Array.from({length:61},(_,i)=>{const x=i*7,y=Math.round(334+34*Math.sin(x/90)+23*Math.sin(x/54));return '<path fill="#222441" transform="translate('+x+' '+y+') scale('+(0.45+((i*41)%10)/10)+')" d="M0 -45 8 -16 4 -18 13 7 7 4 18 33 H-17 L-7 3 -13 6 -4 -20 -8 -16Z"/>'}).join('')+'<path d="M0 327Q153 431 400 287V600H0Z" fill="#222441"/></svg>';
 phone(102,['Quiet Hours','Focus','An alpine home with one quiet switch. Incoming calls still reach the thread while banners and sounds take a break.','Turn on Focus. Try Ally call, then check the unread badge and open Messages. Turn Focus off to restore alerts.','Can the unread count replace banners while you concentrate?'],
 {wall:'linear-gradient(#51295f,#bf587b 14%,#ffb980 29%,#ffcb87 45%,#222441 70%)',shell:'#dea793',accent:'#ffc992',cut:'notch'},p=>{
  const quiet=p.mem.quiet;
  return peaks+v('ocTime','<span>'+p.day+'</span><strong>'+p.clock+'</strong>')+
    p.btn(()=>{p.mem.quiet=!quiet},'<svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor"><path d="M20 15A10 10 0 0 1 9 3a10 10 0 1 0 11 12"/></svg>Focus '+(quiet?'on':'off')+'<i></i>',quiet?'Resume incoming banners and tones':'Silence incoming banners and tones','v4Demo ocFocus'+(quiet?' ocQuiet':''))+
    v('ocBand',face(p,64)+'<div>'+balance(p)+'</div><b>'+p.ko+'<small>K.O.</small></b>')+row(p)+
    p.btn('chat',quiet?p.ico('bell',19)+'Alerts paused · '+p.unread+' unread':recent(p),'Open conversation','ocSummary');
 });
 const activity=(p,i)=>{
  const win=Number(p.stat('wins')),rep=p.repPoints;
  const data=[[p.ko,p.mem.goal||10,'K.O.'],[win,50,'Wins'],[rep,12000,'Rep']];
  const paths=data.map(([n,d],j)=>'<g fill="none" stroke="'+['#ff427d','#9cee50','#4adeff'][j]+'" stroke-width="15"><circle cx="81" cy="81" r="'+(72-20*j)+'" opacity=".22"/><circle cx="81" cy="81" r="'+(72-20*j)+'" pathLength="100" stroke-dasharray="'+Math.min(100,n*100/d)+' 100" transform="rotate(-90 81 81)" stroke-linecap="round"/></g>').join('');
  const summary=[p.ko>=(p.mem.goal||10)?'Goal reached':'Match K.O. goal','Total wins',p.short+' reputation'];
  return '<svg viewBox="0 0 162 162" width="161" height="161">'+paths+'</svg><span class="ocRingsText">'+data.map(([n,d,t],j)=>'<span class="'+(i===j?'active':'')+'">'+t+' <b>'+n+'</b></span>').join('')+'</span><span class="ocReadout">'+summary[i]+'<b>'+data[i][0]+' / '+data[i][1]+'</b></span>';
 };
 phone(103,['Daily Motion','Activity','Three rings hold a personal K.O. goal, win rate and faction progress. Tap to read the exact values behind each ring.','Set the goal to five. Use K.O. +1 to close the pink ring, then tap the chart to inspect wins or reputation.','Is the difference between a match goal and career progress clear?'],
 {wall:'radial-gradient(ellipse at 109% 100%,#06595d,#081e24 43%,#06060c 78%)',shell:'#54565d',accent:'#aef85a',radius:53},p=>{
  const i=p.mem.detail||0;
  return v('ocToday',face(p,54)+'<div><small>'+p.day+'</small><b>Activity</b></div>'+p.ico('ko',27))+
   p.btn(()=>{p.mem.detail=(i+1)%3},activity(p,i),'Read next activity ring','ocRings v4Demo')+
   v('ocGoals','<b>K.O. goal</b>'+[5,10,15,20].map(g=>p.btn(()=>{p.mem.goal=g;p.mem.detail=0},String(g),'Set goal to '+g+' K.O.s','ocGoal'+((p.mem.goal||10)===g?' current':''))).join(''))+
   p.btn('pressure','<strong>Nearby</strong><div>'+balance(p)+'</div>','Change nearby pressure','ocTrack')+row(p);
 });
 phone(104,['Field Notes','App folders','Two app pairs live beside a compact scorecard. Expand a folder to read the details under each icon.','Open the Match folder for a larger preview of Messages and PvP stats. Switch to Profile to see your reputation.','Does opening a folder help you choose an app or cost an extra tap?'],
 {light:true,wall:'radial-gradient(ellipse 86% 73% at 90% 20%,#fff7f2,#fff1 90%),linear-gradient(146deg,#c1cbff 6%,#f8dbf7 44%,#e6cdff 45%,#a6c2ff 79%,#859eef)',shell:'#bfc6ef',accent:'#9fb2ff',cut:'island'},p=>{
  const open=p.mem.folder||0;
  const preview=[p.latest,p.stat('win')+' wins','Honored · '+p.short,p.volume+'% volume'];
  return v('ocJournal','<span>'+p.day+'</span><b>'+p.bg+'</b>')+
   v('ocDigest',face(p,57)+'<div>'+balance(p)+'</div><b>'+p.ko+'<small>K.O.</small></b>')+
   v('ocFolders pos'+open,[1,2].map((g)=>'<div class="ocFolder f'+g+'">'+
    p.btn(()=>{p.mem.folder=g===open?0:g},(g===1?'Match':'Profile')+'<span>'+(open===g?'−':'+')+'</span>',(open===g?'Collapse ':'Expand ')+(g===1?'Match':'Profile')+' folder','ocExpand'+(g===1?' v4Demo':''))+
    keys.map((key,j)=>Math.floor(j/2)===g-1?p.btn(key,p.appIcon(key,open===g?45:49)+'<span>'+labels[j]+(open===g?'<small>'+preview[j]+'</small>':'')+'</span>',labels[j],'ocFile'):'').join('')+'</div>').join(''))+
   (!open?p.btn('chat',recent(p),'Read last message','ocSheet'):'');
 });
 phone(105,['Control Suite','Quick settings','Switch from all tones to a smart bell. Incoming messages always appear, but only make a sound while enemies outnumber allies.','Tap the bell mode tile. Use Pressure to change the balance, then try Ally call. Keep volume above zero.','Can you tell whether the next incoming message will make a sound?'],
 {shell:'#8d9ca2',accent:'#75dcff',wall:'radial-gradient(at 90% 45%,#256a96,transparent 50%),radial-gradient(at 10% 68%,#883b71,transparent 51%),#101625',cut:'dot',radius:40},p=>{
  const bright=p.mem.sun,muted=!p.volume,auto=p.mem.autoTone,ring=!muted&&(!auto||p.foes>p.allies);
  return '<div class="ocSuite'+(bright?' ocDay':'')+'">'+v('ocHead',face(p,50)+'<strong>'+p.short+'</strong><b>'+p.ko+' K.O.</b>')+
   p.btn('pressure','<strong>Nearby</strong>'+balance(p),'Change nearby pressure','ocGauge')+
   p.btn(()=>{p.mem.sun=!bright},'<svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="4"/>'+Array.from({length:8},(_,i)=>'<path transform="rotate('+45*i+' 12 12)" d="M12 1V4"/>').join('')+'</svg><span>'+(bright?'Light':'Dark')+'</span>','Switch appearance','ocSun')+
   p.btn(()=>{p.mem.autoTone=!auto},p.ico('bell',26)+'<span>'+(auto?'Outnumbered':'All calls')+'</span><small>'+(ring?'Will ring':'Silent')+'</small>','Bell mode · '+(auto?'Switch to all calls':'Ring only when outnumbered'),'ocAuto v4Demo'+(auto?' smart':''))+
   p.btn('mute',p.ico('speaker',30)+'<span>'+(muted?'Muted':p.volume+'%')+'</span>',muted?'Restore notification volume':'Mute notifications','ocSound'+(muted?' muted':''))+
   p.btn('chat',recent(p),'Read team chat','ocMessage')+row(p)+'</div>';
 });
})();
