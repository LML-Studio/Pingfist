// Volume V. Message studies share one private history. Opening a call in
// Chat uses its current offset in the thread, never a cached row number.
(()=>{
 const keys=[['stats','PvP stats'],['rep','Reputation'],['duo','Duo'],['wuber','Wuber']];
 const mark=m=>m.sequence??m.ms;
 const recent=(p,n=3)=>p.history.slice(-n).reverse();
 const vector=(path,size=22)=>'<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round" width="'+size+'" height="'+size+'"><path d="'+path+'"/></svg>';
 const clock=p=>'<div class="ibClock"><span class="ibClockDay">'+p.day+'</span><time class="ibClockTime">'+p.clock+'</time></div>';
 const settings=p=>p.btn('settings',p.ico('settings',21),'Settings','ibPrefs');
 // Phone history is escaped for HTML. Search and accessible names need
 // plain text. The common button helper escapes its attributes itself.
 const entities={amp:'&',lt:'<',gt:'>',quot:'"','#39':"'"};
 const plain=m=>m.text.replace(/&(amp|lt|gt|quot|#39);/g,(_,name)=>entities[name]);
 const pointer=(p,m,body,cls='')=>p.btn('recall|'+(p.history.length-1-p.history.indexOf(m)),body,m.who+' · '+m.at+' · '+plain(m)+' · Open in chat','ibPointer '+cls);
 const user=(p,m)=>'<span aria-hidden="true" class="ibUser ibUser'+m.who+'">'+(m.who===p.me?p.face(36):m.who[0])+'</span>';
 const summary=m=>'<span class="ibLine"><span><b>'+m.who+'</b><time>'+m.at+'</time></span><span class="ibWords">'+m.text+'</span></span>';
 const row=(p,m,cls='')=>pointer(p,m,user(p,m)+summary(m),cls);
 const launcher=(p,round=false)=>'<div class="ibApps">'+keys.map(([key,label])=>p.btn(key,p.appIcon(key,52,round?'round':'squircle')+label,'Open '+label,'ibApp')).join('')+'</div>';
 const profile=(p,size=64)=>'<div class="ibPlayer ibTier'+p.tier+'"><span class="ibFace">'+p.face(size)+'</span><div class="ibGauge"><div><b>'+p.short+'</b><span>Streak <strong>'+p.streak+'</strong></span></div>'+p.heat()+'</div><span class="ibScore"><strong>'+p.ko+'</strong>K.O.</span></div>';
 const layout=(p,style,wall,content)=>'<div class="ibBase ib'+style+'">'+wall+clock(p)+settings(p)+content+'</div>';
 const scene=content=>'<svg aria-hidden="true" class="ibLandscape" viewBox="0 0 400 600">'+content+'</svg>';
 const stars=Array.from({length:43},(_,i)=>'<circle cx="'+(i*127%397)+'" cy="'+(4+(i*i*23)%139)+'" r="'+(i%5?.62:1.55)+'" fill="white" opacity="'+(.24+.12*(i%6))+'"/>').join('');
 const aurora=scene(stars+'<path fill="#ffebc4" d="M63 51A17 17 0 0 0 42 76 18 18 0 1 1 63 51"/>'+
  '<path fill="#5373aa" d="M0 136 42 97 63 128 93 107 149 152 197 171 254 133 270 140 301 113 320 121 344 92 371 121 400 115V310H0Z"/>'+
  '<path fill="#b3c4e3" d="M0 136 42 97 32 119 27 113ZM70 123 93 107 113 123 101 119 91 113 89 118ZM320 121 344 92 371 121 342 102 337 114 336 110Z"/>'+
  '<path fill="#203566" d="M0 142 43 130 102 149 137 165 235 197 306 150 329 156 400 109V260H0Z"/>'+
  '<path fill="#151d4a" d="M0 135Q174 238 400 142V333H0Z"/>'+
  Array.from({length:52},(_,i)=>'<path fill="#151d4a" transform="translate('+(8*i)+' '+Math.round(185-43*((i-25)/25)**2)+') scale('+(.28+((31*i)%13)/18)+')" d="M0 -48 9 -21 6 -24 13 -8 8 -12 18 11 H-18L-8 -12 -13 -8 -6 -24 -9 -21Z"/>').join(''));
 const support=(p,m)=>m.who!==p.me&&/\b(help|support|heal|dispel|hold|defend)\b/i.test(m.text);

 qStudy(131,['Care Line','Triage',
  'Keep the latest three calls visible. Lift ally requests for help to the top without changing the order in Chat.',
  'Tap Help first. Compare the names and timestamps. Add an Ally call, then switch to By time to recover the original order.',
  'Does seeing an older request first help you respond, or does it hide a newer update?'],
 {shell:'#8d9bd0',accent:'#94f7d6',cut:'island',radius:57,light:false,
  wall:'radial-gradient(ellipse 96% 32% at -15% 5%,#0d1942 43%,#11507578 54%,#82e3df77 61%,transparent 63%),radial-gradient(ellipse 109% 39% at 100% -24%,#22245a 78%,#86dfeb88 97%,transparent 98%),linear-gradient(173deg,#100d36 0%,#24549c 15%,#77ddd0 22%,#b3a4eb 28%,#151d4a 41%,#151d4a 56%,#343066 99%)'},p=>{
   const help=p.mem.helpFirst;
   const incoming=recent(p);
   if(help)incoming.sort((a,b)=>Number(support(p,b))-Number(support(p,a)));
   const items=incoming.map(m=>{
    const high=help&&support(p,m);
    return pointer(p,m,(high?'<span class="ibAid">'+p.ico('heart',23)+'</span>':user(p,m))+summary(m),high?'ibUrgent':'');
   });
   const order=p.btn(()=>{p.mem.helpFirst=!help},(help?vector('M5 6h14M5 12h10M5 18h6',18):p.ico('heart',18))+(help?'By time':'Help first'),help?'Show newest first':'Prioritize requests for help','ibOrder v5Demo');
   return layout(p,'Care',aurora,profile(p)+launcher(p)+'<div class="ibTriage"><div class="ibTop"><b>'+(help?'Help first':'Recent calls')+'</b>'+order+'</div>'+items.join('')+'</div>');
 });

 qStudy(132,['Ready Reply','Quick replies',
  'Open a short set of replies for one teammate. Their name stays attached to your reply even if someone else calls.',
  'Use the arrow on a message, add an Ally call and check the name. Tap a phrase to send it to team chat, or close the reply.',
  'Can you tell which teammate your response names before sending it?'],
 {shell:'#adc5c1',accent:'#247777',cut:'dot',radius:48,light:true,
  wall:'radial-gradient(ellipse 70% 39% at 91% 4%,#dffff0 8%,#87dfca 73%,#51aa9b 84%,#e4fdff 85%,transparent 86%),radial-gradient(ellipse 105% 54% at 18% 68%,#aee2d7 62%,#edf0c8 86%,#fff7dd 89%,transparent 89.4%),linear-gradient(122deg,#ffedbf,#87bebe)'},p=>{
   const current=p.history.find(m=>mark(m)===p.mem.replyTo);
   const close=()=>{delete p.mem.replyTo};
   let panel;
   if(current){
    const send=phrase=>()=>{
     // When a call is gone, the reply tray no longer has a valid recipient.
     close();
     if(p.history.includes(current))p.reply(current.who+', '+phrase);
    };
    panel='<div class="ibTo">To '+current.who+' in team chat'+p.btn(close,vector('M6 6 18 18M18 6 6 18',20),'Cancel reply','ibCancel v5Demo')+'</div>'+
      '<div class="ibQuoted">'+current.text+'</div><div class="ibPhrases">'+
      ['on my way!','need backup?','I can’t get there.'].map((s,i)=>p.btn(send(s),['On my way!','Need backup?','I can’t get there.'][i],'Send to team chat · '+current.who+', '+s,'ibReply')).join('')+'</div>';
   }else{
    const calls=p.history.filter(m=>m.who!==p.me).slice(-2).reverse();
    const reply=m=>p.btn(e=>{
     p.mem.replyTo=mark(m);
     // The second arrow would otherwise hand keyboard focus to a send action.
     if(!e.detail)queueMicrotask(()=>surface.querySelector('.ibCancel')?.focus({preventScroll:true}));
    },vector('M10 5 3 11l7 6v-4c6 0 8 1 11 5-1-8-5-10-11-10Z',22),'Reply to '+m.who+' in team chat','ibArrow'+(calls[0]===m?' v5Demo':''));
    const line=m=>'<div class="ibReplyLine">'+row(p,m)+reply(m)+'</div>';
    panel='<b class="ibLabel">Latest from allies</b>'+calls.map(line).join('')+(calls.length?'':p.btn('chat','No ally calls · Open chat','Open team chat','ibEmpty v5Demo'));
   }
   return layout(p,'ReplyHome','',profile(p,56)+launcher(p,true)+'<div class="ibReplies">'+panel+'</div>');
 });

 const coast=scene('<circle cx="286" cy="81" r="65" fill="#ffd082"/><circle cx="286" cy="81" r="78" fill="none" stroke="#ffd082" stroke-width="1" opacity=".5"/>'+
  '<path fill="#7787af" d="M0 43Q50 65 55 89L152 144H0Z"/><path fill="#ffd7bd" d="M117 120H400V165H117Z"/>'+
  '<path fill="#777cc5" d="M314 121L347 103 370 77 400 73V122Z"/><path fill="#324885" d="M275 133 310 131 335 118 360 116 378 105 400 96V152H300Z"/>'+
  '<path fill="#385fba" d="M0 134H400V410H0Z"/><path fill="#fbaf9a" d="M253 134h59l-29 2h15l-18 4h20l-36 3h26l-11 3h-19l16-4-24-1 26-5Z"/>'+
  Array.from({length:25},(_,i)=>'<path stroke="#ffcfba" opacity="'+(.23+(i%5)*.11)+'" d="M'+(221+(i*7)%70)+' '+(141+(i*i)%136)+'h'+(2+(23*i)%47)+'"/>').join('')+
  '<path fill="#1d2e69" d="M0 103 36 95 100 131 109 155 183 177 217 206 73 242 0 251ZM400 109 347 148 342 205 296 212 258 300 400 320Z"/>'+
  '<path fill="#101e4d" d="M0 189Q135 234 224 259Q301 246 400 199V600H0Z"/>'+
  '<path stroke="#493966" fill="none" stroke-width="2" d="M197 40q8-5 13 4 7-8 14-6M228 30q5-2 8 2 5-4 10-3M199 66q4-1 7 2 4-3 6-2"/>');

 qStudy(133,['My Echo','Message context',
  'Your last call stays on one card. The other shows what a teammate said just before or after it.',
  'Compare Before and After around your last message. Send Protect on Warsong, return Home and add an Ally call to fill the empty card.',
  'Does comparing the two sides of a report make the next step clearer?'],
 {shell:'#c6a694',accent:'#ffbc75',cut:'island',radius:58,light:false,
  wall:'linear-gradient(#52478a,#ffc29e 21%,#101e4d 39%,#101e4d 56%,#172c6c)'},p=>{
   const pivot=p.history.findLastIndex(m=>m.who===p.me);
   const before=p.mem.before;
   const mine=p.history[pivot];
   const adjacent=before?p.history.slice(0,Math.max(pivot,0)).findLast(m=>m.who!==p.me):
                         p.history.slice(pivot+1).find(m=>m.who!==p.me);
   const card=(m,empty)=>m?pointer(p,m,'<span class="ibSpeaker">'+user(p,m)+'<span><b>'+m.who+'</b><time>'+m.at+'</time></span></span><span class="ibWords">'+m.text+'</span>',m===mine?'ibSelf':'ibTeam'):'<div class="ibWaiting">'+empty+'</div>';
   const cards=mine?[card(mine),card(adjacent,before?'No earlier call':'Waiting for a call')]:
                    p.history.slice(-2).map(m=>card(m));
   if(mine&&before)cards.reverse();
   const title=mine?(before?'Before':'After')+' my call':'Recent calls';
   const alt=before?'After':'Before';
   const flip=!mine?p.btn('chat','Chat','Open team chat','ibSwap v5Demo'):p.btn(()=>{p.mem.before=!before},vector('M5 6h15l-4-4m3 16H4l4 4',18)+alt,'Show the ally call '+alt.toLowerCase()+' your last message','ibSwap v5Demo');
   return layout(p,'Echo',coast,profile(p,72)+launcher(p)+'<div class="ibPair"><div class="ibTop"><b>'+title+'</b>'+flip+'</div><div class="ibCompare">'+cards.join('')+'</div></div>');
 });

 qStudy(134,['Clear Skies','Dismiss and undo',
  'Sweep individual notices off your home screen. Every message stays available in Chat, even after you clear a busy stack.',
  'Swipe left on a notification or tap its minus. Try Undo. Add an Ally call, hide two notices and check the full conversation.',
  'How much room would you leave clear before you start missing context?'],
 {shell:'#b591b6',accent:'#55195c',cut:'notch',radius:54,light:true,
  wall:'linear-gradient(transparent 35%,#ffecf7a1 46%,#461d56a8 54%,transparent 63%,transparent 91%,#ffd6ebbb),radial-gradient(ellipse 118% 38% at -23% 70%,#49286b 24%,#ac59a1 56%,#f6afd0 86%,#ffe2be 87%,transparent 87.4%),radial-gradient(ellipse 102% 48% at 105% 88%,#562e7e 45%,#e684a3 80%,#ffd098 90%,transparent 90.6%),radial-gradient(ellipse 118% 61% at 95% 100%,#bd5067 78%,#fbaf88 86%,#ffe8ed 87%,transparent 87.6%),linear-gradient(147deg,#ffefd3 4%,#f9d2de 15%,#ddb8ed 34%,#bd91ca 51%,#993769)'},p=>{
   const hidden=(p.mem.hiddenCalls||[]).filter(key=>p.history.some(m=>mark(m)===key));
   const visible=p.history.filter(m=>!hidden.includes(mark(m))).slice(-3).reverse();
   const undo=()=>{p.mem.hiddenCalls=hidden.slice(0,-1)};
   const rows=visible.map((m,i)=>{
    const hide=()=>{p.mem.hiddenCalls=[...hidden,mark(m)]};
    return '<div class="ibRibbon">'+row(p,m)+p.btn(hide,vector('M5 12h14',19),'Hide '+m.who+' at '+m.at+' on Home','ibMinus'+(i===0&&!hidden.length?' v5Demo':''))+'</div>';
   });
   return layout(p,'Clear','',profile(p,58)+launcher(p)+'<div class="ibNotices"><div class="ibTop"><b>Notifications</b>'+
    (hidden.length?p.btn(undo,vector('M8 4 3 9l5 5M3 9h11a6 6 0 0 1 0 12h-4',16)+'Undo','Restore last hidden message','ibUndo v5Demo'):'<span>Swipe to hide</span>')+
    '</div>'+(rows.join('')||'<span class="ibEmpty">All clear</span>')+'</div>');
 });

 // Pointer capture follows the original button. A swipe only hides that
 // notification. A short motion leaves the normal tap action intact.
 const surface=document.getElementById('hud');
 surface.addEventListener('pointerdown',e=>{
  const strip=e.target.closest('.ibRibbon');
  const button=e.target.closest('.ibPointer');
  if(!strip||!button||e.button||!e.isPrimary)return;
  const start=e.clientX,ratio=strip.getBoundingClientRect().width/strip.offsetWidth;
  const move=event=>{
   if(event.pointerId!==e.pointerId)return;
   strip.style.transform='translateX('+Math.min(0,(event.clientX-start)/ratio)+'px)';
  };
  const stop=event=>{
   if(event.pointerId!==e.pointerId)return;
   strip.style.transform='';
   button.removeEventListener('pointermove',move);
   button.removeEventListener('pointerup',stop);
   button.removeEventListener('lostpointercapture',stop);
   button.removeEventListener('pointercancel',stop);
   if(event.type==='pointerup'&&start-event.clientX>60*ratio&&strip.isConnected){
    strip.querySelector('.ibMinus').click();
   }
  };
  button.setPointerCapture(e.pointerId);
  button.addEventListener('pointermove',move);
  button.addEventListener('pointerup',stop);
  button.addEventListener('lostpointercapture',stop);
  button.addEventListener('pointercancel',stop);
 });

 // Keep the search box mounted between keystrokes for selection and IME.
 // Build links from the same bounded sample history as the main thread.
 const lookups=new WeakMap();
 function results(rows,query){
  const words=query.trim().toLowerCase().split(/\s+/);
  const matches=rows.filter(r=>words.every(word=>r.source.includes(word)));
  return matches.slice(0,3).map(r=>r.html).join('')||'<div class="ibNoResults">No recent calls match. Try a name.</div>';
 }
 surface.addEventListener('input',e=>{
  if(!e.target.matches('.ibSearch input'))return;
  const query=e.target.value;
  ph.mem.query=query;
  const rows=lookups.get(ph.mem);
  if(rows)surface.querySelector('.ibResults').innerHTML=results(rows,query);
 });
 const findSky=scene(stars+'<circle cx="281" cy="84" r="56" fill="#a8ebe7" opacity=".14"/><circle cx="281" cy="84" r="43" fill="#d3f4eb"/>'+
  '<path fill="#44728c" d="M0 42 58 83 84 76 176 133 221 103 261 121 290 83 339 104 400 67V235H0Z"/>'+
  '<path fill="#193d56" d="M0 60Q202 174 260 139T400 107V250H0Z"/>'+
  '<path fill="#082839" d="M0 99Q118 187 209 153T400 126V290H0Z"/>'+
  '<g fill="#102e44" transform="translate(344 99)"><path d="M-17 20h34v-20a17 17 0 0 0-34 0Z"/><path stroke="#102e44" stroke-width="7" d="M-12 -9 -32 -24"/></g>');
 qStudy(135,['Quick Find','Search recent calls',
  'Filter recent messages by teammate, place or phrase right from Home. A tap opens the exact line in Chat.',
  'Open Search, type Lyra or a landmark, and add an Ally call. Tap a result to find that call in the conversation.',
  'Is it faster to search for a location here or scroll through Chat?'],
 {shell:'#649894',accent:'#84f4df',cut:'dot',radius:47,light:false,
  wall:'linear-gradient(164deg,#081835 4%,#3a718f 19%,#72b6b6 28%,#082839 35%,#0f454e)'},p=>{
   const search=p.mem.search;
   const query=search?p.mem.query||'':'';
   const toggle=()=>{
    p.mem.search=!search;
    p.mem.query='';
    if(!search)queueMicrotask(()=>surface.querySelector('.ibSearch input')?.focus({preventScroll:true}));
   };
   const rows=p.history.slice().reverse().map(m=>({source:(m.who+' '+plain(m)).toLowerCase(),html:row(p,m)}));
   lookups.set(p.mem,rows);
   const glyph=vector('M21 21l-5-5m-6 2a8 8 0 1 1 0-16 8 8 0 0 1 0 16',19);
   const head=search?'<label>'+glyph+'<input type="search" maxlength="48" placeholder="Name or keyword" aria-label="Search calls" value="'+phEscape(query)+'"></label>'+
    p.btn(toggle,'Cancel','Close search','ibEnd v5Demo'):
    p.btn(toggle,glyph+'Search calls','Search recent messages','ibStart v5Demo');
   return layout(p,'Find',findSky,profile(p,52)+launcher(p,true)+'<div class="ibLookup"><div class="ibSearch">'+head+'</div><div class="ibResults">'+results(rows,query)+'</div></div>');
 });
})();
