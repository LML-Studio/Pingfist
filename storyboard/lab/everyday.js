// Five native launchers. Each keeps its home preference local to the current study.
(()=>{
 'use strict';
 const names={chat:'Team chat',stats:'PvP stats',rep:'Reputation',settings:'Settings'};
 const apps=Object.keys(names);
 const app=(p,key,contents,style)=>p.btn(key,contents,'Open '+names[key],style);
 const unread=(p,key)=>key==='chat'&&p.unread?'<span class="edUnread">'+p.unread+'</span>':'';
 const badge=(p,key,size,shape)=>'<span class="edBadge">'+p.appIcon(key,size,shape)+unread(p,key)+'</span>';
 const glyph=(d,size=22)=>'<svg width="'+size+'" height="'+size+'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="'+d+'"/></svg>';
 const rails=p=>'<span aria-hidden="true" class="edRails"><i style="flex:'+p.allies+'"></i><i style="flex:'+p.foes+'"></i></span>';
 const balance=p=>'<span class="edBalance"><span><b>'+p.allies+'</b> Allies</span><span><b>'+p.foes+'</b> Foes</span></span>'+rails(p);
 const knockout=p=>'<span class="edKo">K.O. <b>'+p.ko+'</b></span>';
 const row=(p,size)=>p.face(size)+'<span class="edNumbers">'+balance(p)+'</span>'+knockout(p);

 // Five-bit rows, drawn as actual diodes so the time and the signed count share a typeface.
 const digits={
   0:[14,17,17,17,17,17,14],1:[4,12,4,4,4,4,14],2:[14,17,1,2,4,8,31],
   3:[30,1,1,14,1,1,30],4:[2,6,10,18,31,2,2],5:[31,16,16,30,1,1,30],
   6:[14,16,16,30,17,17,14],7:[31,1,2,4,8,8,8],8:[14,17,17,14,17,17,14],
   9:[14,17,17,15,1,1,14],'-':[0,0,0,31,0,0,0],'+':[0,4,4,31,4,4,0],':':[0,0,1,0,1,0,0]
 };
 function matrix(value){
   let x=5,dots='';
   for(const digit of value){
     const w=digit===':'?1:5;
     digits[digit].forEach((bits,i)=>{
       for(let j=0;j<w;j++)if(bits&(1<<j))dots+='<circle cx="'+(x+10*(w-j-1))+'" cy="'+(5+i*10)+'" r="4.1"/>';
     });
     x+=10*(w+1);
   }
   return '<svg width="'+(x-15)+'" height="70" fill="currentColor" aria-hidden="true">'+dots+'</svg>';
 }
 phoneStudy(116,['Dot Shift','Dot matrix',
   'A dot clock doubles as a count of how many more allies or foes are nearby. The original counts stay below.',
   'Tap Show difference. Cycle Pressure to see the dots change sign. Tap Show clock to go back.',
   'When you glance down, is it easier to read a signed difference or compare both numbers?'],
 {shell:'#9e9da7',accent:'#ff817e',radius:44,cut:'corner',light:false,
  wall:'radial-gradient(ellipse at 80% 57%,#573a62,transparent 53%),linear-gradient(155deg,#25252b,#101016 56%,#171620)'},p=>{
   const diff=p.allies-p.foes,on=p.mem.diff;
   const value=on?(diff>0?'+':'')+diff:p.clock;
   const note=on?'Allies minus foes':p.day;
   const toggle=on?'Show clock':'Show difference';
   return '<div class="edHome edDot"><div class="edDisc"></div>'+
     '<div class="edMatrix" role="img" aria-label="'+note+' '+value+'"><span>'+note+'</span>'+matrix(value)+'</div>'+
     p.btn(()=>{p.mem.diff=!on},'<i></i>'+toggle,toggle,'edDiff v4Demo')+
     '<div class="edDotPanel">'+p.face(80)+'<span class="edNumbers"><span class="edLine">'+p.bg+knockout(p)+'</span>'+balance(p)+'</span></div>'+
     '<div class="edDock">'+apps.map(k=>app(p,k,badge(p,k,60,'mono')+names[k],'edShortcut')).join('')+'</div></div>';
 });

 phoneStudy(117,['Big Print','Easy mode',
   'An accessible launcher swaps a two-column grid for tall rows with larger text. All four apps stay within reach.',
   'Tap Larger text. Open Reputation on the new list and return Home. Tap Standard to restore the grid.',
   'Which is easier to pick out in a hurry, a familiar icon or an oversized name?'],
 {shell:'#b7c9ec',accent:'#adccff',radius:49,cut:'dot',light:true,
  wall:'radial-gradient(ellipse 65% 40% at 91% 30%,#ffcfed,transparent 90%),radial-gradient(ellipse at 2% 95%,#859dfc,transparent 68%),linear-gradient(148deg,#d7f6ff,#dedfff 35%,#b8bdf9 66%,#ffc9ec)'},p=>{
   const large=p.mem.large;
   const label=large?'Standard':'Larger text';
   return '<div class="edHome edPrint'+(large?' edLarge':'')+'">'+
     '<div class="edLine edPrintTop">'+p.day+p.btn(()=>{p.mem.large=!large},'<span>Aa</span>'+label,label,'edResize v4Demo')+'</div>'+
     '<div class="edPrintCard"><div class="edLine">'+p.face(64)+'<span>'+p.bg+'</span>'+knockout(p)+'</div>'+balance(p)+'</div>'+
     '<div class="edGrid">'+apps.map(k=>app(p,k,badge(p,k,large?52:76,'squircle')+names[k],'edPrintApp')).join('')+'</div></div>';
 });

 // Each column has a fixed footprint. Increase one widget and its partner shrinks.
 function widgets(p,left,top,bottom){
   const axis=left?'leftSplit':'rightSplit',split=p.mem[axis]||0;
   const value=p.stat('win');
   const data={
     chat:[p.lastFrom,p.latest,p.history.at(-1).at],
     stats:[value+' won',p.stat('wins')+' wins in '+p.stat('played')+' matches','All matches'],
     rep:[p.stat('standing'),(12000-p.repPoints).toLocaleString('en-US')+' points to Revered',p.short],
     settings:[p.volume?p.volume+'%':'Muted','Edit your quick messages','Call sounds']
   };
   const cards=[top,bottom].map((k,index)=>{
     const side=index?-1:1,expanded=side===split,compact=side===-split;
     const [title,detail,caption]=data[k];
     const meter=k==='chat'?'':'<span class="edMiniBar"><i style="width:'+({stats:value,rep:p.repPoints/120+'%',settings:p.volume+'%'})[k]+'"></i></span>';
     const inside='<span class="edWidgetName">'+badge(p,k,32,'round')+names[k]+'</span>'+
       '<strong>'+title+'</strong>'+(!compact?meter+'<span class="edCaption">'+caption+'</span>':'')+
       (expanded?'<span class="edClamp">'+detail+'</span>':'');
     const label=(expanded?'Restore ':'Expand ')+names[k]+' widget';
     const resize=p.btn(e=>{
       const handle=e.target.closest('.edGrip');
       p.mem[axis]=handle?.dataset.split===undefined?(expanded?0:side):Number(handle.dataset.split);
     },glyph(expanded?'M14 4v6h6m-6 0 7-7M4 14h6v6m0-6-7 7':'M14 4h6v6m0-6-7 7M4 14v6h6m-6 0 7-7',17),label,'edGrip'+(k==='chat'?' v4Demo':''));
     return '<div class="edPane edPane-'+k+(compact?' edLess':expanded?' edMore':'')+'">'+app(p,k,inside,'edWidget')+resize+'</div>';
   });
   return '<div class="edColumn" style="--split:'+split+'">'+cards.join('')+'</div>';
 }
 // Preview the snap points during a drag. A tap or Enter is the equivalent shortcut.
 document.addEventListener('pointerdown',e=>{
   const grip=e.target.closest('#hud .edGrip');
   if(!grip||e.button!==0||!e.isPrimary)return;
   const col=grip.closest('.edColumn'),origin=Number(col.style.getPropertyValue('--split'));
   const start=e.clientY,unit=col.getBoundingClientRect().height/6;
   const value=ev=>Math.min(1,Math.max(-1,origin+Math.round((ev.clientY-start)/unit)));
   const release=()=>{
     col.style.setProperty('--split',origin);
     grip.onpointermove=grip.onpointerup=grip.onpointercancel=grip.onlostpointercapture=null;
   };
   grip.setPointerCapture(e.pointerId);
   grip.onpointermove=ev=>{if(ev.pointerId===e.pointerId)col.style.setProperty('--split',value(ev))};
   grip.onpointercancel=grip.onlostpointercapture=release;
   grip.onpointerup=ev=>{
     if(ev.pointerId!==e.pointerId)return;
     release();
     if(Math.abs(ev.clientY-start)>6){
       grip.dataset.split=value(ev);
       grip.click();
     }
   };
 });
 phoneStudy(118,['Wide Angle','Resizable widgets',
   'Resize two pairs of home widgets independently. Each expanded app reveals a detail while its neighbor stays within reach.',
   'Tap the corner of Team chat. Drag the right column handle up to expand Settings. Tap the body of a widget to open it.',
   'What would you keep expanded as the match heats up?'],
 {shell:'#acbcdb',accent:'#d3eaff',radius:51,cut:'dot',light:false,
  wall:'radial-gradient(ellipse at 0% 68%,#9f7ae9,transparent 60%),radial-gradient(ellipse at 93% 24%,#6080df,transparent 57%),linear-gradient(160deg,#242758,#35388f 62%,#11183d)'},p=>{
   return '<div class="edHome edWidgets"><div class="edBloom"></div>'+
     '<div class="edLine edDate"><span>'+p.bg+'</span>'+p.day+'</div>'+
     '<div class="edLive">'+row(p,66)+'</div>'+
     '<div class="edPairs">'+widgets(p,true,'chat','rep')+widgets(p,false,'stats','settings')+'</div></div>';
 });

 // Distant ridges, evening mist, lake reflections and a single nearer headland.
 const hills='<svg class="edLandscape" viewBox="0 0 400 600" aria-hidden="true">'+
   '<circle cx="308" cy="116" r="30" fill="#fff5d8"/>'+
   '<path fill="#bd6da9" d="M0 121l59 7 75 32 72-11 23-13 42 3 129-35v120H0Z"/>'+
   '<path fill="#995b9c" d="M0 116l46 10 27 14 51 11 55 20 103-18 77-31 41-18v108H0Z"/>'+
   '<path fill="#704887" d="M0 126l35 11 17 11 76 14 57 17 62-15 19-2 64-19 40-6 30-15v80H0Z"/>'+
   '<path fill="#4c3672" d="M400 140l-62 20-68 11-23 7-18 2-32 10H0v-42l47 6 36 10 50 9 16 8 87 5 164 5Z"/>'+
   '<path d="M0 185h400v64H0Z" fill="#e293c1"/>'+
   '<path stroke="#ffe1bf" opacity=".9" d="M248 186h93m-48 2h48m-75 3h56m-31 3h35m-57 3h47m-23 4h47m-85 6h61m-41 4h52"/>'+
   '<path fill="#2c254e" d="M0 164l55 8 35 12 67 6 27 7-143 5 151 19 150 6 58-11v140H0Z"/>'+
   '<path fill="#221a40" d="M400 176l-47 9-21 11-22 4-30 12-74 6-92 13L0 210v336h400Z"/>'+
   '<path fill="none" stroke="#51386f" stroke-linecap="round" stroke-width="1.4" d="M228 105q5-2 8 2 1-4 7-5m11-10q4-1 6 2 2-3 5-3m-13 22q4 0 6 3 1-4 7-5"/></svg>';
 phoneStudy(119,['First Light','Text launcher',
   'Four app names sit against a mountain lake at dawn. A single star keeps the app you need at the top of the list.',
   'Star Team chat. Now star Settings and watch the list reorder. Tap the filled star to return to alphabetical order.',
   'Can you find your favorite quickly without losing track of the other three?'],
 {shell:'#b89daa',accent:'#ffd5ae',radius:50,cut:'dot',light:true,
  wall:'radial-gradient(circle at 77% 20%,#ffdd96 6%,#ffa39677 21%,transparent 38%),linear-gradient(#d1cfff,#ffafd4 13%,#ffc8bf 22%,#211937 45%,#13132c 80%)'},p=>{
   const pin=p.mem.pin;
   // Bind in a constant order so keyboard focus follows the star when the row moves.
   const list=['stats','rep','settings','chat'].map(k=>{
     const active=pin===k;
     const star=glyph('M12 2 15 8.5 22 9.4 16.9 14.4 18.2 21.4 12 18 5.8 21.4 7.1 14.4 2 9.4 9 8.5Z',26);
     return {active,html:'<div class="edLine edPlainRow'+(active?' edPinned':'')+'">'+
       app(p,k,names[k]+unread(p,k),'edWord')+
       p.btn(()=>{p.mem.pin=active?null:k},star,(active?'Unpin ':'Pin ')+names[k],'edStar'+(k==='chat'?' v4Demo':''))+'</div>'};
   });
   return '<div class="edHome edQuiet">'+hills+
     '<div class="edDusk"><span>'+p.clock+'</span>'+p.day+'</div>'+
     '<div class="edHorizon">'+row(p,60)+'</div>'+
     '<div class="edList">'+list.sort((a,b)=>Number(b.active)-Number(a.active)).map(item=>item.html).join('')+'</div></div>';
 });

 function callers(p){
   const byName=new Map();
   for(let i=p.history.length-1;i>=0;i--){
     const m=p.history[i];
     if(m.who===p.me||byName.has(m.who))continue;
     byName.set(m.who,{...m,offset:p.history.length-1-i});
   }
   const summary=byName.size+(byName.size===1?' caller':' callers');
   const rows=[...byName.values()].map(m=>p.btn('recall|'+m.offset,
     '<i data-caller="'+m.who+'">'+m.who[0]+'</i><span><b>'+m.who+'</b><span>'+m.text+'</span></span><small>'+m.at+'</small>',
     'Read '+m.who+' at '+m.at+' in Team chat','edCaller')).join('');
   return '<div class="edLine"><span>'+p.ico('ally',22)+summary+'</span>'+p.unread+' unread</div>'+
     (rows||'<span class="edNoCalls">No ally calls in recent messages</span>');
 }
 function goals(p){
   const goal=p.mem.goal||5,done=p.ko>=goal;
   const options=[5,10,15,20].map(n=>p.btn(()=>{p.mem.goal=n},String(n),'Target '+n+' K.O.'+(goal===n?', selected':''),'edTarget'+(goal===n?' edChosen':''))).join('');
   return '<div class="edLine"><span>'+p.ico('target',20)+(done?'Goal reached':'K.O. target')+'</span>'+p.ko+' / '+goal+'</div>'+
     '<div class="edGoalMeter"><i style="width:'+Math.min(100,p.ko*100/goal)+'%"></i></div><div class="edTargets">'+options+'</div>'+
     app(p,'rep',p.ico('rep',18)+(12000-p.repPoints).toLocaleString('en-US')+' points to Revered '+p.ico('back',16),'edRepLink');
 }
 phoneStudy(120,['Double Shift','Home profiles',
   'Team groups calls by sender. Personal lets you set a match K.O. target and check reputation progress without clearing unread alerts.',
   'Switch to Personal, choose a target and tap K.O. +1. Simulate an Ally call, switch back to Team and tap that caller to read the message.',
   'Does giving each activity its own home screen help you switch attention?'],
 {shell:'#8296c1',accent:'#a7f3ff',radius:55,cut:'dot',light:false,
  wall:'radial-gradient(ellipse at -8% 31%,#0976a1,transparent 63%),radial-gradient(ellipse at 84% 75%,#6e3ab2,transparent 61%),linear-gradient(155deg,#17183e,#19319c 62%,#140d33)'},p=>{
   const mine=!!p.mem.personal;
   const modes=['Team','Personal'].map((name,i)=>{
     const active=mine===!!i;
     return p.btn(()=>{p.mem.personal=!!i},p.ico(i?'target':'ally',20)+name,(active?'Current profile, ':'Switch to ')+name,'edMode'+(active?' edActive':' v4Demo'));
   });
   return '<div class="edHome edProfiles'+(mine?' edPersonal':'')+'"><div class="edSatin"></div>'+
     '<div class="edProfileBar">'+modes.join('')+'</div>'+
     '<div class="edProfile">'+p.face(72)+'<span>'+p.bg+'</span>'+knockout(p)+'<div>'+balance(p)+'</div></div>'+
     '<div class="edFeature">'+(mine?goals(p):callers(p))+'</div>'+
     '<div class="edDock">'+apps.map(k=>app(p,k,badge(p,k,60,'round')+names[k],'edShortcut')).join('')+'</div></div>';
 });
})();
