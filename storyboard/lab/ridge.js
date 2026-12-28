// Quiet Hours, five illustrated landscapes. All state belongs to this study.
(()=>{
 const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('');
 const svg=(body,h=600)=>'<svg aria-hidden="true" class="rgArt" viewBox="0 0 400 '+h+'">'+body+'</svg>';
 const path=(fill,d)=>'<path fill="'+fill+'" d="'+d+'"/>';
 const glyph=d=>'<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="'+d+'"/></svg>';
 const birds=(x,y,color)=>'<path d="m0 0q7-1 10 4 3-6 11-6m-39 14q4-1 7 2 1-3 7-4m17 10q5-2 8 2 1-4 7-5" transform="translate('+x+' '+y+')" stroke="'+color+'" stroke-width="1.6" stroke-linecap="round" fill="none"/>';
 const pines=(color,base)=>'<path fill="'+color+'" d="'+repeat(66,i=>{
   const x=i*6.2-3,y=base(x),h=8+(i*43)%19;
   return 'M'+x+' '+y+'l-5 11 3-1-5 8 4-1-5 10h16l-5-10 4 1-5-8 3 1-5-11v'+h+'h1v17h-2Z';
 })+'"/>';
 const slot=(style,html)=>'<div class="rg'+style+'">'+html+'</div>';
 const clock=p=>'<time class="rgClock">'+p.clock+'</time>';
 const day=p=>'<span class="rgDay">'+p.day+'</span>';
 const prefs=p=>p.btn('settings',p.ico('settings',20),'Settings','rgPrefs');
 const face=(p,w)=>'<span class="rgFace">'+p.face(w)+'</span>';
 const apps=(p,round=false)=>slot('Tray',['stats','rep','duo','wuber'].map((key,i)=>{
   const label=['PvP stats','Reputation','Duo','Wuber'][i];
   return p.btn(key,p.appIcon(key,52,round?'round':'squircle')+'<span>'+label+'</span>',label,'rgLink');
 }).join(''));
 const messages=(p,count=2)=>slot('Messages',p.history.slice(-count).reverse().map((m,i)=>
   p.btn('recall|'+i,'<span class="rgFrom">'+m.who[0]+'</span><span class="rgText"><small>'+m.at+'</small><b>'+m.who+'</b><span>'+m.text+'</span></span>',m.who+' at '+m.at+' · Read message','rgChat'+(m.who===p.me?' rgMine':''))).join(''));
 const counts=p=>'<span class="rgPair"><b>'+p.ko+' K.O.</b><span>'+p.streak+' streak</span></span>';
 const heat=p=>'<div class="rgHeat">'+p.heat()+'</div>';
 const scene=(p,art,body)=>'<div class="rgScene rgTier'+p.tier+'">'+art+body+'</div>';

 // Alpenglow. The two cabins run on opposite cables in the foreground.
 const tram=(x,y,w)=>'<g transform="translate('+x+' '+y+') scale('+w+')">'+
 path('#35213b','M-3 -2h7v3H1v14h-2V1h-2Zm-7 15h20l5 6v12l-4 3h-22l-4-3V19Z')+
 path('#d34151','M-12 16h24l2 4v10l-4 3h-20l-4-3V20Z')+
 path('#372647','M-11 18h7v7h-9Zm8 0h6v7h-6Zm7 0h7l2 7H4Z')+
 path('#ffcf88','M-10 19h4l-6 5Zm9 0h3v1l-5 4v-3Zm7 0h3l3 5h-2Z')+'</g>';
 const alpine=svg('<circle cx="302" cy="130" r="46" fill="#fff4bf"/>'+
 path('#ef9793','M0 107 80 149 150 97 193 115 219 135 239 132 273 153 364 132 400 82V357H0Z')+
 path('#ffd4b5','M85 146 150 97 132 127 134 112 109 144 116 130ZM152 101l40 14 24 20-22-15-6 2-7-9 2 5Z')+
 path('#b36079','M0 108 35 131 69 119 124 160 162 143 223 173 273 147 295 150 352 104 370 122 400 80V360H0Z')+
 path('#ffc9b0','M5 112 35 131 69 119 45 140 59 132 46 144 27 131 32 139ZM295 150 352 104 324 143 334 121 317 141 317 136Z')+
 path('#794677','M0 103Q48 158 108 176T211 218L278 165 308 174 368 126 400 115V413H0Z')+
 path('#512e59','M0 169 102 188 221 218 289 187 362 165 400 149V600H0Z')+
 pines('#352545',x=>Math.round(191-38*Math.cos(x/62)+(x*17)%15))+
 path('#352545','M0 179Q170 253 297 200L400 172V600H0Z')+
 '<path stroke="#3a263f" stroke-width="1.7" fill="none" d="M0 92Q224 187 400 97M0 86Q224 183 400 91"/>'+
 tram(87,120,.64)+tram(257,137,.95));
 qStudy(126,['Alpenglow','Streak ladder',
  'The portrait sits between your match total and the current streak. Open the medal to see all four milestones.',
  'Tap the portrait and add a K.O. Watch for the fifth mark, then try a death. Only the current streak cools down.',
  'Can you tell which number survives a death without opening the stats app?'],
 {cut:'island',radius:59,shell:'#dbc1b2',accent:'#ffdc95',wall:'linear-gradient(#67315e,#dc6c81 13%,#ffc87b 25%,#352545 62%,#1f1732)'},p=>{
   const open=p.mem.ladder;
   const ladder=[3,5,10,20].map(step=>'<span class="'+(step<=p.streak?'reached':'')+'">'+(step<=p.streak?'✓ ':'')+step+'</span>').join('');
   return scene(p,alpine,prefs(p)+slot('AlpineTime',day(p)+clock(p))+
    p.btn(()=>{p.mem.ladder=!open},'<span class="rgScores"><span><b>'+p.ko+'</b>Match K.O.</span>'+face(p,73)+'<span><b>'+p.streak+'</b>Streak</span></span>'+heat(p)+
     (open?'<span class="rgLadder">'+ladder+'</span>':'<span class="rgSummit">Streak milestones '+glyph('m7 10 5 5 5-5')+'</span>'),
     open?'Close milestones':'See streak milestones','rgMedal v5Demo')+apps(p)+messages(p));
 });

 // Tide Pool. Sand, an inlet and breakers drawn at the same scale as the sails.
 const inlet=svg('<circle cx="297" cy="83" r="40" fill="#fff4c9"/>'+birds(232,51,'#53869c')+
 path('#6bacc0','M0 156 44 145 67 147 89 139 126 161 303 162 326 151 370 138 380 138 400 119V185H0Z')+
 path('#417b87','M0 129 20 133 37 150 66 155 95 168 295 172 342 157 370 147 387 149 400 141V182H0Z')+
 path('#278eaa','M0 163H400V246H0Z')+
 path('#6ecace','M0 179Q98 162 198 186T400 172V296H0Z')+
 path('#9ae2d6','M0 227Q189 236 263 201T400 196V355H0Z')+
 path('#cbf5e7','M0 248Q95 230 210 232T400 207V338H0Z')+
 path('#ffead0','M0 265Q120 238 229 240T400 222V600H0Z')+
 '<path d="M0 167H400M0 223Q142 234 257 211T400 198M0 252Q61 232 189 237T400 214" stroke="#fff" stroke-width="2" opacity=".82" fill="none"/>'+
 '<g fill="#fffcf2" opacity=".84">'+repeat(32,i=>'<rect x="'+(i*71%390)+'" y="'+(169+(i*37)%51)+'" width="'+(i*13%23+3)+'" height="1.3" rx=".65"/>')+'</g>'+
 path('#524860','M261 176h48l-7 6h-34Zm21-63h1v64h-1Z')+
 path('#ff794c','M280 115v57h-20Z')+path('#fffef3','M285 127v45h24Z')+
 path('#fa9e75','M274 184h17l-5 2h-11Zm2 4h17l-12 1Zm-6 4h11l-3 1Z'));
 qStudy(127,['Tide Pool','Personal best',
  'Set a personal mark on the current streak. The saved number stays in the player card when the live streak resets.',
  'Pin your streak, simulate a death and start a new run. Beat the pinned number or clear it to set a different goal.',
  'Do you prefer a goal you set yourself or fixed milestones?'],
 {cut:'dot',radius:44,light:true,shell:'#c4ede9',accent:'#7af8ef',wall:'linear-gradient(#b7e7f6,#f2f9ea 26%,#ffead0 47%,#ffe4cc)'},p=>{
   const pin=p.mem.mark,canPin=p.streak>0;
   const compare=pin?(pin>p.streak?(pin-p.streak)+' to tie':pin===p.streak?'Tied':'+'+(p.streak-pin)+' ahead'):'';
   const label=pin?'Clear saved mark':canPin?'Pin this streak':'Set one as a goal';
   return scene(p,inlet,prefs(p)+slot('CoastTime',clock(p)+day(p))+
    slot('Board',face(p,74)+slot('Bench',counts(p)+heat(p)+
     p.btn(()=>{p.mem.mark=pin?0:Math.max(1,p.streak)},glyph(pin?'M6 4h12v17l-6-5-6 5zm4 4 4 4m0-4-4 4':'M6 4h12v17l-6-5-6 5zm3 6h6m-3-3v6')+
     (pin?'Pinned '+pin+' · '+compare:label),label,'rgBookmark v5Demo')))+apps(p,true)+messages(p));
 });

 // Blue Hour. Each window pattern is deterministic, including the gallery preview.
 const city=svg(
  '<circle cx="320" cy="96" r="47" fill="#ffc8a8"/>'+
  path('#af6da7','M0 88Q95 162 163 127T400 109V218H0Z')+
  path('#774ea3','M0 122 51 134 128 121 176 143 236 116 321 155 400 109V206H0Z')+
  repeat(21,i=>{
    const x=i*20-10,y=94+(i*41)%68;
    return '<rect x="'+x+'" y="'+y+'" width="19" height="107" fill="#603c89"/><rect x="'+(x+2)+'" y="'+(y-4)+'" width="12" height="5" fill="#6b4c95"/>';
  })+repeat(13,i=>{
    const x=i*34-12,y=100+(i*59)%55-(i===8?46:0);
    const tint=i%2?'#342556':'#22224e';
    return '<g transform="translate('+x+' '+y+')">'+path(tint,'M0 0h30v121H0Zm3 0v-6h15v6Zm18-17h1v17h-1Z')+
      path('#f77a99','M21 -18h1v4h-1ZM0 0h30v1H0Z')+
      repeat(18,j=>j*i%5<2?'':'<rect x="'+(j%3*8+4)+'" y="'+(4+Math.trunc(j/3)*7)+'" width="4.5" height="2.5" fill="'+(j%3?'#ffbf91':'#c0b2ff')+'"/>')+'</g>';
  })+
  path('#141531','M0 187H400V600H0Z')+path('#3e3577','M0 189H400V190H0Z')+
  '<g transform="translate(0 68) scale(1 .65)"><path stroke="#b9a6fe" d="M0 74Q44 131 151 148T400 146" fill="none" stroke-width="1.3"/>'+
  path('#151636','M0 81Q47 133 151 151T400 146V155Q264 167 151 160T0 91Z')+
  path('#11102b','M67 61h4v130h-4Zm319 34h4v100h-4Zm-324 -34h14v4H62Zm319 33h14v4h-14Z')+
  '<path stroke="#352357" stroke-width="2" d="M0 71Q41 86 69 61Q210 179 387 95L400 99M27 78v25m19-27v42m47-39v53m36-33v45m39-26v36m41-25v28m45-21v22m45-26v20m45-34v30" fill="none"/></g>');
 qStudy(128,['Blue Hour','Life breakdown',
  'Your player tile opens a split view. Compare K.O.s earned this life with those earned earlier in the same match.',
  'Tap the two-tone chart. Simulate a death and add a K.O. Compare both parts with the total in the corner.',
  'When you return to the fight, is the full total or the current streak more helpful?'],
 {cut:'corner',radius:39,shell:'#a2afe9',accent:'#ffb2ac',wall:'linear-gradient(#181f5c,#8851a5 13%,#fc8b8a 20%,#171630 43%,#10122e)'},p=>{
   const open=p.mem.life,earlier=Math.max(0,p.ko-p.streak);
   const segments='<svg width="56" height="56" viewBox="0 0 56 56" aria-hidden="true"><circle fill="none" cx="28" cy="28" r="22" stroke="#7b82c8" stroke-width="10"/><circle fill="none" cx="28" cy="28" r="22" stroke="#ffae9b" stroke-width="10" transform="rotate(-90 28 28)" pathLength="100" stroke-dasharray="'+(p.ko&&p.ko===p.streak?'none':(p.ko?p.streak/p.ko*100:0)+' 100')+'"/></svg>';
   return scene(p,city,prefs(p)+slot('CityTime',clock(p)+day(p))+
    p.btn(()=>{p.mem.life=!open},face(p,75)+'<span class="rgReport"><span>'+p.short+'<b>'+p.ko+' K.O.</b></span>'+heat(p)+
    (open?'<span><i>'+p.streak+' this life</i><i>'+earlier+' earlier</i></span>':'<span>'+p.streak+' streak <i>See split ›</i></span>')+'</span>'+segments,open?'Close life breakdown':'Compare this life to earlier lives','rgLife v5Demo'+(open?' rgLifeOpen':''))+
    apps(p,true)+messages(p,3));
 });

 const leaf='M0 8l-5-1 1-2-5-4 3-1-1-3 5 2-1-6 2 1 2-5 2 5 2-1-1 7 5-2-1 3 2 1-5 4 1 2-5-1v5H0Z';
 const autumn=svg('<circle cx="253" cy="126" r="55" fill="#fff4c4"/>'+
  path('#f1ba82','M0 121Q60 75 133 144T285 124Q334 82 400 86V260H0Z')+
  path('#da8c58','M0 93Q48 82 153 155T336 156Q366 127 400 123V270H0Z')+
  path('#b95943','M0 104Q143 191 260 175T400 125V269H0Z')+
  path('#893042','M0 159Q220 233 400 148V259H0Z')+
  path('#632b3a','M0 168Q204 243 400 174V600H0ZM0 25Q31 39 66 42T153 31Q101 56 50 47L6 41Q58 71 118 94 79 88 31 63L0 51Z')+
  path('#92352e','M52 49Q58 50 61 94L55 62ZM85 46l36 19-32-13Z')+
  repeat(38,i=>{
   const x=i*51%128-8,y=(i*29%77)+28-Math.round(x/4);
   const color=['#e75730','#9c3931','#d54a2d','#ff9929','#c73326'][i%5];
   return '<path transform="translate('+x+' '+y+') scale('+(1+i%4*.37)+') rotate('+(i*41)+')" fill="'+color+'" d="'+leaf+'"/>';
  })+
  repeat(9,i=>'<path transform="translate('+(i*43%340+28)+' '+(i*31%68+105)+') scale('+(i%3*.22+.36)+') rotate('+(i*77)+')" fill="'+(i%3?'#bb482b':'#ffc24d')+'" d="'+leaf+'"/>'));
 const serial=p=>p.history.at(-1).sequence||0;
 qStudy(129,['Copperleaf','Match splits',
  'Mark a moment in the match. A split counts the K.O.s and messages since you tapped, even after your streak ends.',
  'Start a split, trigger Ally call and add a K.O. Try a death, then end the split whenever you want a fresh count.',
  'Can a small counter help you judge how busy the last push was?'],
 {cut:'island',radius:52,shell:'#e8baa6',accent:'#ffad61',wall:'linear-gradient(#ffe7c4,#ffbe70 27%,#64293a 43%,#351b29)',light:true},p=>{
   const mark=p.mem.split;
   return scene(p,autumn,prefs(p)+slot('AutumnTime',day(p)+clock(p))+
    slot('Copper',slot('Rim',face(p,84))+
     slot('Split',counts(p)+heat(p)+p.btn(()=>{p.mem.split=mark?null:{ko:p.ko,seq:serial(p)}},
     mark?glyph('M6 6h12v12H6Z')+(p.ko-mark.ko)+' K.O. · '+(serial(p)-mark.seq)+(serial(p)-mark.seq===1?' msg':' msgs'):glyph('M8 3v18M8 4h11l-2 5 2 5H8')+'Start split',
     mark?'End split':'Start split','rgTrack v5Demo')))+apps(p)+messages(p));
 });

 const northern=svg(
  repeat(72,i=>'<circle fill="#d0ecff" opacity="'+(.2+i%4*.17)+'" cx="'+(i*73%401)+'" cy="'+(i*23%157)+'" r="'+(.5+i%3*.34)+'"/>')+
  '<path fill="#ffefce" d="M332 43a27 27 0 1 0 28 38 26 26 0 0 1-28-38"/>'+
  // The curtain follows a pair of long curves. Thin rays soften its top edge.
  repeat(99,i=>{
   const x=i*4,y=108+Math.round(18*Math.sin(i*.087)+9*Math.sin(i*.143)),h=40+Math.round(9*Math.sin(i*.147)+8*Math.cos(i*.72));
   return '<path opacity="'+(.05+.06*(1+Math.cos(i*.11)))+'" fill="'+(i<38?'#47ffe1':'#c3a2ff')+'" d="M'+x+' '+y+'l-17 -'+h+' 22 1 2 '+h+'z"/>';
  })+
  path('#7af6d42e','M0 88Q109 126 198 91T400 64V117Q352 91 179 129T0 93Z')+
  path('#4f91af','M0 178 51 146 79 162 118 133 155 156 180 122 233 169 278 149 316 165 382 132 400 137V255H0Z')+
  path('#b1dce7','M72 168 118 133 112 149 107 147 99 156 99 151ZM148 165 180 122 203 142 179 132 176 152 172 143ZM318 168 382 132 368 150 369 143Z')+
  path('#344678','M0 123 99 181 156 175 223 146 310 188 400 139V284H0Z')+
  path('#14263f','M0 159Q124 216 279 197T400 151V600H0Z')+
  pines('#17233e',x=>Math.round(135+54*Math.sin(x/130)+(x*29)%9))+
  path('#142039','M0 164Q165 240 400 168V600H0Z')+
  path('#17162b','M280 187v-23l17-12 17 12v23Z')+
  path('#ffd582','M285 168h4v6h-4Zm10 0h4v6h-4Zm10 0h4v6h-4Z')+
  path('#d6eeff','M274 165 297 149 320 165H315L297 153 279 165Z'));
 // Local reminders never write to the thread. Opening a message jumps back to
 // its original row, even if new calls arrive while the timer runs.
 function timeLeft(until){return Math.max(0,Math.ceil((until-Date.now())/1000))}
 function reminderText(sec){return sec?sec+'s · Cancel':'Due · Clear'}
 let tick;
 function updateReminder(){
   clearTimeout(tick);
   const node=document.querySelector('#hud .rgNote');
   if(!node)return;
   const sec=timeLeft(+node.dataset.until);
   node.textContent=reminderText(sec);
   node.classList.toggle('rgDue',!sec);
   if(sec)tick=setTimeout(updateReminder,250);
 }
 function inbox(p){
   const token=m=>m.sequence||m.ms;
   const saved=p.mem.follow;
   const reminder=saved&&p.history.find(m=>token(m)===saved.key);
   const cards=reminder?[reminder,p.history.findLast(m=>token(m)!==saved.key)]:p.history.slice(-2).reverse();
   if(reminder)queueMicrotask(updateReminder);
   const later=m=>{
     const active=m===reminder;
     const sec=active&&timeLeft(saved.until);
     const icon=active?'<span class="rgNote'+(!sec?' rgDue':'')+'" data-until="'+saved.until+'">'+reminderText(sec)+'</span>':
      glyph('M12 4a8 8 0 1 1-8 8 8 8 0 0 1 8-8zm0 4v4l3 2M3 6l3-3m12 0 3 3');
     return p.btn(()=>{p.mem.follow=active?null:{key:token(m),until:Date.now()+15000}},icon,
       active?'Clear reminder':'Follow up with '+m.who+' in 15 seconds',
       'rgAlarm'+(active?' rgCancel':'')+(m===cards[0]?' v5Demo':''));
   };
   return slot('Inbox',p.btn('chat',p.ico('chat',17)+'Messages','Read team messages','rgOpen')+
    '<span class="rgHint">'+(reminder?'Follow-up pinned':'Remind in 15s')+'</span>'+
    cards.map(m=>slot('Post',p.btn('recall|'+(p.history.length-p.history.indexOf(m)-1),'<b>'+m.who+'</b> <small>'+m.at+'</small><span>'+m.text+'</span>','Read message from '+m.who,'rgPreview')+later(m))).join(''));
 }
 qStudy(130,['Starlit Pass','Follow-up timer',
  'Set a private reminder on a message. It stays at the top for follow-up without sending another call.',
  'Tap a clock, trigger Ally call twice and check the pinned message after 15 seconds. Tap the message to revisit it or clear the timer.',
  'Is a short reminder useful while the rest of the conversation moves on?'],
 {cut:'notch',radius:58,shell:'#819bad',accent:'#97ffea',wall:'linear-gradient(#0e183b,#2f4884 14%,#50c5c3 27%,#142039 39%,#0c1523)'},p=>
  scene(p,northern,prefs(p)+slot('NightTime',day(p)+clock(p))+
   slot('Ribbon',face(p,68)+slot('Signal',counts(p)+heat(p)))+
   apps(p,true)+inbox(p)));
})();
