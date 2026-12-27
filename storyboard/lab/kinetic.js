/* Kinetic studies. All scenery is local vector ink drawn in panel coordinates. */
(() => {
'use strict';
const ink='#160a2a', plum='#492169', violet='#893bc4', pink='#fa2883', blush='#ff8fcb', gold='#ffdc32', cream='#fff4c6', mint='#4af8de', tide='#1761b4';
const path=(d,fill='none',stroke=ink,w=4,attrs='')=>'<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+w+'" '+attrs+'/>';
const line=(d,c=cream,w=3,attrs='')=>path(d,'none',c,w,attrs);
const egg=(x,y,rx,ry,c=ink,edge=ink,w=3,attrs='')=>'<ellipse cx="'+x+'" cy="'+y+'" rx="'+rx+'" ry="'+ry+'" fill="'+c+'" stroke="'+edge+'" stroke-width="'+w+'" '+attrs+'/>';
const group=(svg,t)=>'<g transform="'+t+'">'+svg+'</g>';
const both=(width,svg)=>svg+group(svg,'translate('+width+' 0) scale(-1 1)');
const times=(n,fn)=>Array.from({length:n},(_,j)=>fn(j)).join('');
const board=(a,w,h,body,c='')=>a.art(0,0,w,h,'<svg viewBox="0 0 '+w+' '+h+'" width="'+w+'" height="'+h+'" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true">'+body+'</svg>','kin-drawing '+c);
const star=(x,y,r,c=gold)=>group(path('M0 -18 L4 -4 15 0 4 4 0 18 -4 4 -15 0 -4 -4Z',c,ink,1.7),'translate('+x+' '+y+') scale('+r/18+')');
const tilt=deg=>'transform:rotate('+deg+'deg)';
const mark=(a,i,size=32)=>a.sigil(i,size)+'<span class="kin-id">'+a.code(i)+'</span><b>'+a.name(i)+'</b>';
const next=(a,delta)=>a.row[(a.idx+delta+5)%5];
const indexOf=(a,key)=>a.calls.includes(a.mem[key])?a.calls.indexOf(a.mem[key]):0;
const dots='stroke-dasharray="2 8"';
const seam='stroke-dasharray="7 6"';

/* Optional strokes share the same click actions as keyboard and tap. */
const stage=document.getElementById('hud');
let drag;
stage.addEventListener('pointerdown',e=>{
  if(!e.isPrimary||e.button!==0)return;
  const key=e.target.closest('.kinetic .kin-stroke');
  drag=null;
  if(!key||stage.querySelector('#chooser'))return;
  const box=key.closest('.kinetic');
  key.setPointerCapture(e.pointerId);
  drag={key,box,x:e.clientX,y:e.clientY,id:e.pointerId,zoom:box.getBoundingClientRect().width/box.offsetWidth};
});
stage.addEventListener('pointermove',e=>{
  if(!drag||e.pointerId!==drag.id)return;
  const {key,box,x,y,zoom}=drag;
  const dx=(e.clientX-x)/zoom,dy=(e.clientY-y)/zoom;
  if(Math.hypot(dx,dy)<8&&!drag.moved)return;
  drag.moved=true;
  box.classList.add('kin-moving');
  if(key.matches('.punch')){
    drag.ready=dy>54&&Math.abs(dx)<65;
    key.style.setProperty('--press',Math.min(32,Math.max(0,dy/2))+'px');
  }else if(key.matches('.sling')){
    drag.ready=dy>44&&Math.abs(dx)<65;
    const pull=Math.min(64,Math.max(0,dy));
    box.style.setProperty('--pull',pull+'px');
    box.querySelector('.kin-elastic').setAttribute('d','M116 207 L264 '+(257+pull)+' 412 207');
  }else if(key.matches('.surf')){
    const fins=[...box.querySelectorAll('.fin')];
    const distance=Math.min(4,Math.round(Math.abs(dx)/40))*Math.sign(dx);
    const index=fins.findIndex(k=>k.classList.contains('chosen'));
    drag.drop?.classList.remove('kin-aim');
    drag.drop=distance&&Math.abs(dy)<65?fins[(index+distance+5)%5]:null;
    drag.drop?.classList.add('kin-aim');
    drag.ready=!!drag.drop;
    key.textContent=drag.ready?'RIDE · '+drag.drop.querySelector('b').textContent:'CANCEL';
    key.style.setProperty('--tide',distance*9+'px');
  }else{
    const under=document.elementFromPoint(e.clientX,e.clientY)?.closest('.part');
    const hit=box.contains(under)&&under.matches('.kin-stop');
    drag.drop?.classList.remove('kin-aim');
    drag.drop=hit?under:null;
    drag.drop?.classList.add('kin-aim');
    drag.ready=!!hit;
  }
  box.classList.toggle('kin-ready',drag.ready);
});
function endStroke(e){
  if(!drag||e.pointerId!==drag.id)return;
  const {box,key,ready,drop,moved}=drag;
  drag=null;
  if(!box.isConnected||!moved)return;
  if(e.type!=='pointerup'||!ready||box.querySelector('#chooser')){refresh();return}
  if(drop){drop.click();return}
  if(key.matches('.punch'))key.click();
  stage.querySelector('.v58 .order, .v62 .order')?.click();
}
for(const event of ['pointerup','pointercancel','lostpointercapture'])stage.addEventListener(event,endStroke);
stage.addEventListener('wheel',e=>{
  if(!e.target.closest('.v57 .steer')||stage.querySelector('#chooser')||!e.deltaY)return;
  e.preventDefault();
  const key=stage.querySelector('.v57 .node.chosen');
  const nodes=[...stage.querySelectorAll('.v57 .node')];
  nodes[(nodes.indexOf(key)+(e.deltaY<0?4:1))%5]?.click();
},{passive:false});

// 57. The front wing is a five-position steering rack.
study(57,['Slipstream','Open wheel','Steer from the cockpit. The front wing marks your destination and the rear wing carries the calls.','Click the driver to upshift or roll the wheel over the helmet in either direction. Hit a rear flap.','Watch how quickly you can read the selected gear without looking away from the actions.'],a=>{
  const {site,s,row,idx,hero,label,button,aid,gauge,koMark,act,calls}=a;
  const tyre=path('M3 9 Q4 0 15 0 H57 Q69 0 70 9 V88 Q69 98 58 98 H15 Q3 98 3 88Z','#271538',ink,6)
    +line('M16 7 V91 M57 7 V91','#7e6292',3)+line('M24 6 V91 M50 6 V91',ink,5)+line('M35 7 V92','#5e4576',7,seam);
  board(a,512,474,both(512,
    line('M84 108 L233 158 68 169 M84 345 L235 287 86 310',ink,14)
    +line('M84 108 L233 158 68 169 M84 345 L235 287 86 310',blush,3)
    +group(tyre,'translate(42 88)')+group(tyre,'translate(23 250) scale(1.2 1.25)')
    +path('M212 74 L197 150 127 185 104 263 170 253 183 329 146 391 230 367 256 74Z',pink)
    +path('M161 189 L198 177 169 238 126 246Z',plum)+line('M197 163 L136 195 119 236',gold,6)
    +line('M31 123 V170 M15 152 V230 M114 285 V356 M126 361 V343',mint,3)
    +path('M4 7 L129 2 152 78 12 100Z',gold)+line('M19 74 H117',cream,6)
    +path('M70 387 L70 464 8 471 16 382Z',pink))
    +path('M219 44 L293 44 307 136 354 282 320 367 292 424 218 424 175 313 163 271 204 143Z',violet,ink,6)
    +path('M236 58 H276 L293 150 256 213 217 150Z',gold)
    +egg(256,209,76,81,ink,gold,6)+egg(256,209,69,74,plum,ink)
    +path('M150 292 H362 L380 362 356 394 152 394 134 362Z',ink)
    +path('M58 395 H454 L490 468 H22Z',ink)
    +both(512,times(4,j=>times(4,k=>(k+j)%2?'':path('M'+(129+k*10)+' '+(302+j*10)+' h10 v10 h-10Z',cream,ink,0)))));
  row.forEach((i,j)=>site(i,19+j*95,6+Math.abs(j-2)*6,93,74,'wing',{html:mark(a,i,35)}));
  label(223,84,66,48,'0'+(idx+1),37,'kin-black','transform:skew(-8deg)');
  label(126,146,63,32,a.abbr,21,'speed-tab',tilt(-19));
  koMark(322,137,91,44,'speed-tab',tilt(14));
  hero(194,146,124,'pilot',tilt((idx-2)*7));
  button(193,145,126,137,'<b>STEER</b>',()=>a.select(next(a,1)),'steer','Shift forward or turn the mouse wheel to steer');
  aid('heal',115,198,56,56,'vent');aid('dispel',341,198,56,56,'vent');
  label(168,288,176,33,a.place,28,'kin-yellow');
  label(161,321,190,22,a.origin+' / '+a.nearby,15,'kin-mint');
  gauge(174,349,164,27,'tach');
  const lane=446/calls.length;
  calls.forEach((v,j)=>act(v,35+j*lane,396,lane-4,64,'diffuser',{vertical:calls.length>3,icon:24,size:calls.length>3?17:21}));
  return {w:512,h:474};
});

// 58. Stitched knuckles compress under a deliberate downward punch.
study(58,['Knuckle Up','Punch call','Four padded knuckles and a thumb pick destinations. Pull a pad past the gold seam to use its first call.','Tap a knuckle and choose a wrist strip. Try dragging the knuckle down until it lights, then release.','Try a short drag. It should cancel before the glove lights up.'],a=>{
  const {site,row,hero,label,aid,gauge,koMark,act,calls}=a;
  board(a,475,510,
    path('M92 351 C50 322 17 245 14 148 Q8 21 123 62 Q170 -10 225 34 Q267 12 316 66 Q393 47 389 160 Q449 116 464 191 Q473 287 388 335 L359 357 353 449 81 438Z',pink,ink,8)
    +path('M22 151 C59 262 161 137 224 195 Q290 140 385 173 L357 250 Q237 208 224 297 Q72 317 22 151Z','#ac0e66',ink,0)
    +path('M94 349 Q53 299 47 244 Q143 341 251 284 Q231 247 307 221 C262 314 397 298 454 242 Q431 311 363 356Z',plum)
    +line('M374 128 Q386 169 319 210 M262 231 Q210 259 235 293 M237 294 Q180 320 124 298',ink,7)
    +line('M23 185 Q29 285 107 338 H351 Q433 293 451 229',cream,3,seam)
    +line('M35 191 Q39 217 50 225 M411 169 Q443 152 451 195',blush,9)
    +path('M64 357 L375 345 401 490 47 501Z',cream,ink,7)
    +line('M71 369 L355 378 M61 484 L371 463 M64 479 L322 357 M139 489 L375 371', '#dc9754',4)
    +egg(144,248,78,78,plum,ink,6)+egg(144,248,71,71,ink,gold,4,'stroke-dasharray="12 5"')
    +star(53,295,18)+star(211,167,12)+star(442,121,17,mint));
  row.forEach((i,j)=>{
    const [x,y,w,h]=[[17,63,86,115],[105,15,89,137],[196,23,90,126],[288,53,87,107],[362,169,98,99]][j];
    site(i,x,y,w,h,'punch kin-stroke',{html:mark(a,i,39)+'<small>▼ '+choices(i)[0]+'</small>'});
  });
  hero(75,175,138,'grip');
  label(222,168,132,33,a.abbr+' / '+a.origin,17,'stitch');
  label(218,202,137,37,a.place,29,'knock');
  koMark(246,245,96,45,'kin-dark',tilt(-7));
  aid('heal',69,306,57,52,'stud');aid('dispel',296,302,57,52,'stud');
  gauge(131,318,159,24,'thread');
  label(126,351,170,26,a.nearby,18,'kin-black',tilt(-2));
  const lane=358/calls.length;
  calls.forEach((v,j)=>act(v,43+j*lane,385-2*j,lane-3,87,'tape',{vertical:true,icon:34,size:16}));
  return {w:475,h:510};
});

// 59. A breaking wave routes the player to the next threatened break.
study(59,['Rip Current','Surf report','Slide the board to ride the curl one fin at a time. A tap skips friendly sites and goes straight to the named break.','Drag the board sideways. Release when the destination appears on the deck, then hit a foam crest. If every break is held, tap a fin directly.','Try pulling the board all the way back to the middle to cancel a ride.'],a=>{
  const {site,row,s,hero,label,aid,gauge,koMark,button,act,calls}=a;
  const jump=[1,2,3,4].map(d=>next(a,d)).find(i=>owner[i]!==team);
  board(a,557,425,
    egg(375,130,107,107,gold,ink,6)
    +line('M304 70 H443 M283 94 H468 M271 119 H478 M271 147 H478',pink,6)
    +path('M4 281 Q83 256 111 165 C145 46 290 -39 388 42 Q413 65 390 97 Q406 72 361 62 Q338 74 344 87 C213 62 201 246 319 244 Q473 239 533 155 Q496 234 545 292 L546 392 27 393 Q65 325 4 281Z',tide,ink,6)
    +path('M18 280 C172 274 49 29 310 12 Q453 13 398 107 Q389 58 353 96 Q340 77 303 90 Q260 104 256 146 Q218 137 205 190 Q162 177 149 227 Q112 229 100 256 Q73 279 18 280Z',mint,ink,4)
    +path('M105 191 Q171 5 311 11 Q384 7 406 55 Q336 20 327 62 Q291 30 254 71 Q217 48 196 108 Q161 98 155 153Z',cream,ink,3)
    +path('M22 290 C195 282 117 150 234 104 Q151 212 305 265 Q480 263 544 202 Q507 240 541 284 L44 323Z',plum)
    +line('M148 233 Q166 188 199 175 Q172 242 248 261 M195 167 Q205 148 217 146 M291 280 Q414 292 486 262',mint,4)
    +line('M116 244 Q157 137 186 136 M223 94 Q261 49 298 70 M518 165 Q521 132 537 132',cream,5)
    +times(12,j=>egg(13+j*48,323+15*Math.sin(j),22+(j%3)*7,25,mint,ink,3))
    +path('M16 323 Q88 308 166 331 L493 315 Q525 312 548 331 L522 382 Q247 395 32 376Z',mint,mint,1)
    +star(460,29,22)+star(493,61,13,mint)+star(107,105,15,cream));
  hero(270,87,144,'surfer',tilt(12));
  koMark(393,65,96,42,'kin-dark',tilt(12));
  label(271,49,93,33,a.abbr,24,'kin-dark',tilt(-11));
  label(254,203,193,36,a.place+' / '+a.origin,20,'surf-name',tilt(-8));
  if(jump===undefined)label(246,242,266,46,owner[s]===team?'ALL HELD':'NO OTHER BREAK',18,'surf',tilt(-6));
  else button(246,242,266,46,'SURF &nbsp; › &nbsp; '+a.name(jump),()=>a.select(jump),'surf kin-stroke','Slide the board or jump to '+a.long(jump),tilt(-6));
  aid('heal',418,131,49,49,'bubble');aid('dispel',469,110,49,49,'bubble');
  row.forEach((i,j)=>{
    const [x,y]=[[4,194],[55,96],[136,19],[147,134],[100,241]][j];
    site(i,x,y,93,87,'fin',{html:mark(a,i,37)});
  });
  gauge(209,298,164,17,'swell');label(379,291,146,28,a.nearby,17,'kin-dark');
  const lane=534/calls.length;
  calls.forEach((v,j)=>act(v,12+lane*j,337+9*Math.sin(j*2),lane-4,65,'foam',{icon:25,vertical:calls.length>3,size:17}));
  return {w:557,h:425};
});


// 60. Reverse the trucks without changing the destination or call.
study(60,['Kickturn','Switch stance','Four wheels and a sticker ride a tilted deck. Reverse the stance to bring your preferred pair of wheels to your mouse hand.','Tap Switch on the tail. Choose a wheel or the center sticker and fire from the grip tape.','Switch back and check whether the selected wheel stays recognizable.'],a=>{
  const {site,row,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const wheels=[[115,81],[379,29],[242,156],[157,238],[419,238]];
  board(a,610,410,
    line('M33 134 L100 125 M6 166 L122 142 M15 311 L121 288 M75 337 L127 325 M489 61 L557 46',cream,5)
    +line('M9 190 L115 164 M87 360 L163 345 M467 42 L521 31',pink,7)
    +group(path('M93 10 H509 C649 10 649 198 509 198 H93 C-32 198 -32 10 93 10Z',gold,ink,6)
      +path('M93 7 H505 C636 7 636 186 505 186 H93 C-26 186 -26 7 93 7Z',plum,ink,6)
      +path('M127 17 L235 63 228 36 330 114 264 93 268 139 107 77Z',pink)
      +path('M325 17 L375 91 342 83 417 167 445 148 409 117 446 125 403 17Z',mint)
      +line('M101 22 H488 M110 170 H493',cream,3,dots)
      +both(602,path('M176 0 L163 198 193 198 202 0Z',ink)+line('M184 9 L176 187','#8d749b',5))
      +egg(89,94,71,73,ink,gold,5)
      +times(6,j=>star(300+j*23,160-j*8,j%2?8:12,cream)),
      'translate(10 164) rotate(-11)')+star(98,99,20)+star(531,255,19,mint));
  hero(36,180,131,'deck-rider',tilt(-11));
  label(35,296,125,29,a.abbr+' / '+a.origin,18,'kin-dark',tilt(-11));
  label(209,93,153,40,a.place,27,'tail-name',tilt(-11));
  gauge(276,257,133,20,'grip-tape',tilt(-11));
  label(270,278,157,27,a.nearby,17,'kin-dark',tilt(-11));
  koMark(450,98,94,47,'kin-dark',tilt(-11));
  aid('heal',498,135,49,48,'bolt');aid('dispel',550,122,49,48,'bolt');
  button(479,188,119,39,mem.flip?'REGULAR':'SWITCH',()=>{mem.flip=!mem.flip},'kick','Reverse wheel placement',tilt(-11));
  row.forEach((i,j)=>{
    const k=mem.flip?[1,0,2,4,3][j]:j;
    const [x,y]=wheels[k];
    site(i,x,y,k===2?119:94,k===2?85:92,k===2?'decal':'wheel',{html:mark(a,i,k===2?43:35),style:tilt(k===2?-11:0)});
  });
  const lane=471/calls.length;
  calls.forEach((v,j)=>act(v,92+j*lane,354-2*j,lane-4,53,'street',{size:18,icon:lane>108?22:0}));
  return {w:610,h:421};
});

// 61. Build and rehearse a sequence without ever sending automatically.
study(61,['Footwork','Dance rehearsal','Leave up to five footprints on a dance floor. Rehearse the sequence one step at a time, with a new choice of calls at every step.','Tap three soles in any order. Press Step to revisit the first one. Press Record to start a new run.','When a location repeats, does the numbered trail still tell you where you are?'],a=>{
  const {site,row,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const run=mem.run||[],playing=mem.beat!=null;
  const points=[[46,352],[172,297],[81,213],[199,152],[108,57]];
  const track=run.map(i=>points[row.indexOf(i)]).filter(Boolean);
  const record=i=>{
    mem.run=playing?[i]:[...run.slice(-4),i];
    mem.beat=null;
    a.select(i);
  };
  const step=()=>{
    const list=run.length?run:row;
    mem.run=list;mem.beat=playing?(mem.beat+1)%list.length:0;
    a.select(list[mem.beat]);
  };
  board(a,533,509,
    path('M22 447 L90 68 219 15 489 212 412 473 200 494Z',plum,ink,6)
    +path('M21 446 L84 65 216 13 484 208 413 465 201 486Z','#241033',violet,4)
    +times(6,j=>line('M'+(49+j*63)+' '+(368+j*10)+' l73 -271','#723279',2))
    +times(5,j=>line('M'+(84-j*12)+' '+(103+71*j)+' l346 64','#723279',2))
    +line('M67 24 L13 81 42 74 3 138 M454 401 L517 358 492 358 520 324',pink,8)
    +path('M105 6 L132 23 122 32 88 18 41 66 21 45 57 0Z',mint)
    +line('M71 411 Q200 344 244 333 L111 275 246 201 162 107',cream,4,seam)
    +(track.length>1?line('M'+track.map(([x,y])=>(x+50)+' '+(y+42)).join(' L'),gold,9,'class="kin-flow" '+seam):'')
    +path('M246 6 H477 L520 106 480 161 308 133Z',pink,ink,6)
    +line('M269 14 L334 103 466 133 M300 21 L309 34 M477 39 L493 78',blush,5)
    +star(232,60,18)+star(496,173,13,mint));
  hero(269,0,134,'spotlight');
  label(394,57,116,31,a.place,24,'kin-dark',tilt(6));
  label(395,27,91,24,a.abbr+' / '+a.origin,16,'kin-dark',tilt(6));
  koMark(387,95,98,44,'kin-dark',tilt(6));
  label(279,151,150,24,a.nearby,17,'kin-dark',tilt(5));
  gauge(307,182,149,21,'equalizer',tilt(5));
  row.forEach((i,j)=>{
    const [x,y]=points[j],r=j%2?12:-13;
    const ranks=run.flatMap((q,k)=>q===i?[k+1]:[]);
    site(i,x,y,95,108,'sole '+(j%2?'right':'left'),{html:mark(a,i,36)+'<em>'+ranks.join('·')+'</em>',on:()=>record(i),style:tilt(r)});
  });
  aid('heal',234,69,47,48,'spark');aid('dispel',489,96,44,48,'spark');
  const along=186/calls.length;
  calls.forEach((v,j)=>act(v,325-j*(54/calls.length),216+along*j,156,Math.min(62,along-4),'beat',{icon:24,size:19}));
  button(184,414,149,52,'▶ STEP '+(playing?(mem.beat+1)+'/'+run.length:''),step,'go','Rehearse the next step');
  button(337,414,121,52,'● RECORD',()=>{mem.beat=null;mem.run=[]},'record','Clear the trail and start recording');
  return {w:533,h:504};
});

// 62. A pullable pouch and five free-standing, hinged targets.
study(62,['Snap Shot','Elastic launch','Aim at a hinged plate. Draw the elastic to fire the call printed on the pouch, or tap an alternate grip.','Choose a plate. Pull the portrait down until the sling goes gold and release. A tap on the pouch works too.','Drag sideways to cancel the shot. Check that a short pull sends nothing.'],a=>{
  const {site,row,idx,hero,label,aid,gauge,koMark,button,act,calls}=a;
  const middle=56+idx*104;
  const arm=path('M235 426 L229 377 Q155 351 97 215 Q85 160 125 164 Q152 160 159 198 Q187 307 264 308 L264 500 226 496Z',gold,ink,7)
    +path('M246 364 Q135 302 114 181 Q96 264 230 369 L246 493Z','#e74d34',ink,0)
    +line('M142 190 Q163 288 213 304',cream,7)
    +line('M96 185 L151 179 M96 197 L153 192 M100 211 L157 205',ink,10);
  board(a,528,529,
    line('M11 114 H516',ink,15)+line('M14 111 H514',pink,5)
    +times(5,j=>path('M'+(43+104*j)+' 69 h24 v56 h-24Z',violet))
    +line('M264 209 Q'+middle+' 180 '+middle+' 97',ink,10)
    +line('M264 209 Q'+middle+' 180 '+middle+' 97',gold,4,'class="kin-flow" '+seam)
    +both(528,arm)
    +path('M212 382 L315 353 305 500 208 517Z',pink,ink,6)
    +line('M219 409 L302 390 M215 439 L304 414 M222 478 L299 450',blush,5)
    +line('M116 207 L264 257 412 207',ink,18,'class="kin-elastic"')
    +both(528,star(66,169,23)+star(31,202,12,mint)+line('M158 153 L177 173 M184 136 L193 158',cream,4)));
  row.forEach((i,j)=>site(i,9+j*104,8,94,90,'target-plate',{html:mark(a,i,40)}));
  label(142,118,244,33,a.abbr+' / '+a.place+' / '+a.origin,20,'target-name');
  aid('heal',30,244,58,58,'peg');aid('dispel',440,244,58,58,'peg');
  hero(203,183,122,'payload');
  act(calls[0],193,174,142,145,'sling kin-stroke',{html:'<b>↓ '+calls[0]+'</b>',tip:'Pull down or tap for '+calls[0]});
  label(186,328,156,27,'PULL TO FIRE',18,'kin-dark');
  koMark(215,390,93,51,'knot',tilt(-10));
  label(192,442,138,26,a.nearby,17,'kin-dark',tilt(-10));
  gauge(198,476,128,21,'rope',tilt(-9));
  calls.slice(1).forEach((v,j)=>{
    const [x,y]=[[8,338],[352,338],[8,408],[352,408]][j];
    act(v,x,y,164,58,'grip-call',{icon:26,size:19});
  });
  return {w:528,h:529};
});

// 63. A possession on a painted half court. Pass back to the previous player.
study(63,['Give and Go','Basketball','Pass between the corners, wings and point. The return pass remembers the last receiver even across a shot.','Select a teammate, tap Pass Back on the key, then shoot from the ball or call a play from the sideline.','Check the return target by name before switching possession.'],a=>{
  const {site,row,s,idx,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const court=[[27,134],[86,249],[222,328],[357,249],[414,134]],back=row.includes(mem.back)&&mem.back!==s?mem.back:undefined;
  const pass=i=>{if(s!==i)mem.back=s;a.select(i)};
  const [x,y]=court[idx];
  board(a,547,486,
    path('M61 96 H488 L543 401 7 401Z',plum,ink,7)
    +times(13,j=>line('M'+(78+j*32)+' 101 L'+(35+j*40)+' 393','#351952',17))
    +path('M197 103 H350 L369 242 Q273 283 178 242Z','#b92e81',cream,3)
    +line('M107 110 L100 220 C142 406 399 406 446 220 L439 110 M24 376 H523 M273 377 V396',cream,4)
    +egg(273,239,94,38,'none',cream,3,seam)
    +path('M94 12 H454 V100 H94Z',ink,ink,6)
    +path('M99 16 H448 V93 H99Z',plum,cream,2)
    +both(547,line('M213 87 L240 156 291 86 M237 86 L275 154',cream,4))
    +line('M218 108 H329',ink,18)+line('M218 108 H329',gold,9)
    +line('M'+(x+52)+' '+(y+32)+' Q'+(x+72)+' 53 273 109',ink,8)
    +line('M'+(x+52)+' '+(y+32)+' Q'+(x+72)+' 53 273 109',mint,4,'class="kin-flow" '+seam)
    +star(40,68,18)+star(500,48,18,pink));
  hero(205,-1,136,'backboard');
  label(99,19,107,29,a.abbr+' / '+a.origin,17,'kin-mint');
  koMark(107,50,96,45,'board-ko');
  label(334,17,127,33,a.place,23,'kin-yellow');
  gauge(338,51,108,17,'dots');
  label(328,69,129,22,a.nearby,15,'kin-mint');
  row.forEach((i,j)=>site(i,...court[j],104,75,'jersey',{html:mark(a,i,33),on:()=>pass(i)}));
  aid('heal',139,123,49,50,'ref');aid('dispel',358,123,49,50,'ref');
  act(calls[0],219,129,109,109,'ball',{html:'<b>'+calls[0]+'</b>'});
  if(back===undefined)label(200,259,149,52,'FIRST PASS',18,'pass');
  else button(200,259,149,52,'PASS BACK<br>'+a.name(back),()=>pass(back),'pass','Pass back to '+a.long(back));
  const other=calls.slice(1),lane=524/Math.max(1,other.length);
  other.forEach((v,j)=>act(v,13+lane*j,409,lane-4,61,'sideline',{icon:28,size:19}));
  return {w:547,h:other.length?482:407};
});


// 64. The acrobat's load bends the wire beneath the selected station.
study(64,['High Wire','Trapeze','Walk the acrobat across a suspended wire. The catcher rings keep their positions while the balancing pole swings.','Drag the performer to a ring or tap the ring directly. Drop a call into the net below.','Check whether you can still see both support weights when the acrobat is at an edge.'],a=>{
  const {site,row,idx,hero,label,aid,gauge,koMark,button,act,calls}=a;
  const shift=idx-2,cx=282+shift*69,cy=244-5*Math.abs(shift);
  const tent=path('M12 31 L34 4 53 33 48 278 65 350 8 350 24 271Z',pink,ink,6)
    +path('M23 43 L43 37 40 271 54 342 28 342 32 257Z',plum,ink,0)
    +times(7,j=>line('M24 '+(47+j*35)+' l22 -13',blush,5))
    +egg(34,18,12,13,gold,ink,4)+star(54,126,20);
  const wire='M34 172 Q'+(cx*.45)+' 201 '+cx+' '+cy+' Q'+(cx*.5+282)+' 201 530 172';
  board(a,564,458,
    both(564,tent)
    +path('M40 30 Q258 80 282 6 Q309 80 524 30 L513 53 Q375 132 282 68 Q206 128 51 56Z',violet)
    +line('M37 16 Q271 88 282 8 Q294 88 527 16',gold,5)
    +times(5,j=>line('M'+(93+j*94)+' 40 v30',gold,6))
    +line(wire,ink,12)+line(wire,gold,5)
    +group(line('M-87 -23 Q3 -43 87 -23',ink,13)+line('M-87 -23 Q3 -43 87 -23',mint,5),
      'translate('+cx+' '+cy+') rotate('+(shift*5)+')')
    +path('M31 283 Q282 341 533 283 L495 405 Q282 484 69 405Z',plum,ink,6)
    +times(13,j=>line('M'+(47+34*j)+' '+(310+17*Math.sin(j/4))+' l65 80',blush,2))
    +times(12,j=>line('M'+(131+33*j)+' '+(310+17*Math.sin(j/4))+' l-60 80',blush,2))
    +line('M35 292 Q282 350 529 292 M63 397 Q282 482 501 397',gold,7)
    +both(564,star(79,27,16,mint)+star(75,414,23,pink)+star(107,437,10,cream)));
  row.forEach((i,j)=>site(i,54+92*j,33-13*Math.cos(j*Math.PI/2),87,88,'trap kin-stop',{html:mark(a,i,37)}));
  hero(cx-56,cy-108,112,'acrobat',tilt(shift*5));
  button(cx-57,cy-105,114,120,'<b>WALK</b>',()=>a.select(next(a,1)),'walk kin-stroke','Drag to a catcher ring or take a step');
  aid('heal',cx-110,cy-47-shift*7,49,49,'weight');
  aid('dispel',cx+61,cy-47+shift*7,49,49,'weight');
  koMark(52,264,96,42,'kin-dark',tilt(9));
  label(149,265,266,42,a.abbr+' / '+a.place+' / '+a.origin,22,'act-name');
  label(408,262,130,27,a.nearby,16,'kin-dark',tilt(-9));
  gauge(409,289,127,20,'wire',tilt(-9));
  const gap=443/calls.length;
  calls.forEach((v,j)=>{
    const t=(j+.5)/calls.length-.5;
    act(v,62+j*gap,350-145*t*t,gap-5,66,'net',{vertical:calls.length>3,icon:25,size:17,style:tilt(-t*24)});
  });
  return {w:564,h:458};
});

// 65. This clip stays at a fixed hold while the climber moves.
study(65,['Belay','Climbing wall','Clip a safety line to a hold before climbing on. A single tug returns the climber to that hold.','Choose a hold and press Clip. Move to another hold and press Return. Unclip to choose a new anchor.','Flip control on the anchored hold. Check that the rope and letter update together.'],a=>{
  const {site,row,s,idx,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const holds=[[39,392],[159,307],[21,220],[140,132],[44,39]];
  const [x,y]=holds[idx],clip=row.indexOf(mem.pin),attached=clip!==-1;
  const karabiner=path('M127 53 C152 -9 238 -1 235 54 L222 187 C214 227 157 231 146 185 L129 120 147 121 164 182 Q185 217 205 181 L217 46 Q195 1 152 60Z',mint,ink,5)
    +line('M141 50 L137 131',ink,17)+line('M141 50 L137 131',gold,10)+line('M133 84 L146 85 M132 94 L146 95 M132 104 L146 105',plum,4);
  board(a,501,510,
    path('M15 483 L38 424 11 380 69 339 9 244 40 165 19 73 60 18 216 3 256 79 240 164 283 245 239 351 259 396 229 492Z',plum,ink,6)
    +path('M92 346 L61 279 174 166 153 76 205 9 251 73 218 157 273 241 219 289 164 264Z',violet,ink,2)
    +path('M21 359 L124 352 44 271 33 223 93 164 39 152 29 78 67 165 152 113 99 191 79 245 150 253Z','#341749',ink,2)
    +line('M78 32 L215 11 235 56 M45 147 L70 158 126 125 M266 238 L216 284 166 259',blush,3)
    +line('M75 479 L99 431 210 344 71 259 192 171 96 75 188 42',ink,10)
    +line('M75 479 L99 431 210 344 71 259 192 171 96 75 188 42',cream,4,dots)
    +group(karabiner,'translate(87 88) rotate(-25 157 46) scale(1.24)')
    +path('M288 126 L456 92 495 151 475 461 289 485 270 326Z','#22102e',ink,7)
    +line('M291 212 h177',violet,2,dots)
    +line('M'+(x+54)+' '+(y+37)+' Q262 223 344 78',ink,11)
    +line('M'+(x+54)+' '+(y+37)+' Q262 223 344 78',gold,6,'class="kin-flow" '+seam)
    +(attached?line('M'+(holds[clip][0]+53)+' '+(holds[clip][1]+42)+' Q163 512 317 449',mint,6):'')
    +star(298,40,19)+star(255,111,12,mint));
  row.forEach((i,j)=>site(i,...holds[j],110,79,'hold '+(j===clip?'fixed':''),{html:mark(a,i,33),style:tilt([6,-9,13,-5,11][j])}));
  hero(320,3,128,'climber',tilt(-8));
  aid('heal',263,76,49,49,'chalk');aid('dispel',443,74,49,49,'chalk');
  label(262,127,224,33,a.abbr+' / '+a.place,24,'kin-yellow',tilt(-6));
  label(271,159,210,25,a.origin+' / '+a.nearby,16,'kin-mint',tilt(-6));
  gauge(299,191,149,17,'quickdraw');
  koMark(165,395,95,52,'kin-dark',tilt(-8));
  const gap=Math.min(67,211/calls.length);
  calls.forEach((v,j)=>act(v,292+(j%2)*10,315+(j-calls.length/2)*gap,172,gap-3,'hook',{icon:25,size:19}));
  const returning=attached&&clip!==idx;
  const text=returning?'RETURN · '+a.name(mem.pin):attached?'UNCLIP':'CLIP · '+a.place;
  button(267,425,209,53,text,()=>{
    if(returning)a.select(mem.pin);
    else mem.pin=attached?null:s;
  },'belay '+(returning?'return':''),text,tilt(-5));
  return {w:501,h:507};
});

// 66. The cue ball sits inside a six-ball triangle. Every pocket is live.
study(66,['Corner Pocket','Billiards','The portrait is the cue ball. Sink a call in any open pocket around the table, with a guide to the last pocket you used.','Tap a striped ball. Drag the cue ball to a pocket or click the pocket. Look for the dotted bank line on your next shot.','Check how the table handles a location with just one legal call.'],a=>{
  const {site,row,idx,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const balls=[[177,97],[125,188],[229,188],[73,279],[281,279]];
  const pockets=[[17,25],[442,27],[10,370],[440,373],[227,2]];
  const lastPocket=indexOf(a,'lastSink'),[u,v]=pockets[lastPocket],[x,y]=balls[idx];
  board(a,552,461,
    path('M52 35 H501 Q533 35 533 73 V393 Q533 433 495 433 H51 Q19 433 19 393 V74 Q19 35 52 35Z',pink,ink,7)
    +path('M63 59 H489 Q512 59 512 84 V378 Q512 406 486 406 H64 Q41 406 41 380 V85 Q41 59 63 59Z','#144454',ink,5)
    +line('M46 225 H505 M360 62 V404','#2b6877',2)
    +egg(361,226,110,110,'none','#2b6877',2)
    +both(552,times(7,j=>egg(30,117+j*38,4,4,cream,ink,1)))
    +path('M216 86 Q227 73 237 85 L395 357 Q406 379 383 381 H69 Q48 379 58 355Z','none',ink,21)
    +path('M216 86 Q227 73 237 85 L395 357 Q406 379 383 381 H69 Q48 379 58 355Z','none',gold,11)
    +line('M389 362 L245 334 133 302 M391 361 L523 384',ink,12)
    +line('M390 362 L520 384',cream,6)
    +line('M226 328 L'+(x+49)+' '+(y+49)+' L'+(u+50)+' '+(v+40),mint,5,'class="kin-flow" '+seam)
    +line('M105 443 L435 441',ink,15)+line('M105 443 L435 441',cream,8)+line('M343 441 L435 441',violet,8));
  row.forEach((i,j)=>site(i,...balls[j],98,98,'pool',{html:mark(a,i,39)}));
  hero(183,286,86,'cue-ball');
  button(178,281,96,96,'<b>CUE</b>',()=>a.send(calls[lastPocket]),'cue kin-stroke','Drag to a pocket or repeat '+calls[lastPocket]);
  label(322,108,175,35,a.abbr+' / '+a.place,22,'felt');
  label(348,146,128,23,a.origin,16,'kin-yellow');
  koMark(355,174,107,51,'felt');
  gauge(345,238,140,17,'cue-score');
  label(343,259,147,27,a.nearby,17,'kin-mint');
  aid('heal',388,299,48,46,'cube');aid('dispel',444,299,48,46,'cube');
  calls.forEach((action,j)=>act(action,...pockets[j],101,80,'pocket kin-stop '+(lastPocket===j?'guide':''),{
    icon:32,vertical:true,size:17,on:()=>{mem.lastSink=action;return a.send(action)}
  }));
  return {w:552,h:460};
});


// 67. Port carries the stops. The blades to starboard are dedicated calls.
study(67,['Power Stroke','Sprint kayak','One bank of oars picks the stop, the other makes the call. Set your stride for a sweep or a leap along the bank.','Tap Stride until it reads +2. Pull below the cockpit twice. Try the highlighted stop and a blade on the other side.','Check the name under Pull against the stop you land on.'],a=>{
  const {site,row,idx,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const stride=mem.stride||1,landing=next(a,stride);
  const spray=path('M225 45 Q210 193 28 275 Q94 270 111 267 Q82 309 54 315 Q137 301 136 274 Q195 336 44 444 Q175 411 210 346 Q190 453 133 495 L233 440Z',tide,ink,5)
    +path('M211 158 Q164 235 130 230 Q178 241 149 302 Q177 296 185 265 Q217 331 138 392 Q207 361 221 279Z',mint,ink,3)
    +line('M189 141 Q205 82 220 72 M143 407 Q187 393 190 382 M142 197 Q165 191 166 171',cream,5)
    +times(6,j=>egg(200-j*18,34+j*73,3+j%3,11,mint,ink,2,'transform="rotate(20 '+(200-j*18)+' '+(34+j*73)+')"'));
  board(a,512,535,
    both(512,spray)
    +path('M256 6 C369 57 361 412 256 529 C148 412 144 58 256 6Z',gold,ink,7)
    +path('M256 27 Q367 222 256 501 Q142 222 256 27Z',pink,ink,3)
    +egg(256,247,81,178,ink,ink,4)
    +line('M256 26 V69 M256 424 V489',cream,5)
    +times(5,j=>{
      const y=64+j*91;
      return line('M115 '+y+' L197 '+(y+16),ink,13)+line('M115 '+y+' L197 '+(y+16),idx===j?gold:blush,6);
    })
    +times(calls.length,j=>{
      const y=238+(j-(calls.length-1)/2)*92;
      return line('M315 '+(y+14)+' L413 '+y,ink,14)+line('M315 '+(y+14)+' L413 '+y,mint,6);
    })
    +star(143,28,18)+star(384,433,21,cream));
  row.forEach((i,j)=>site(i,9+[0,14,24,13,0][j],23+j*91,139,72,'blade',{html:mark(a,i,34),style:tilt(7)}));
  hero(194,122,124,'paddler',tilt((idx-2)*5));
  label(190,84,132,31,a.abbr+' / '+a.origin,18,'kin-yellow');
  label(180,230,152,34,a.place,26,'kayak-name');
  gauge(199,273,115,18,'wake');label(186,295,140,20,a.nearby,16,'kin-mint');
  aid('heal',201,320,49,46,'buoy');aid('dispel',262,320,49,46,'buoy');
  koMark(210,367,93,42,'row-score');
  button(193,414,126,42,'STRIDE +'+stride,()=>{mem.stride=stride%4+1},'stride','Change stride');
  button(165,459,182,56,'PULL · '+a.name(landing),()=>a.select(landing),'stroke','Paddle to '+a.long(landing));
  calls.forEach((v,j)=>{
    const off=j-(calls.length-1)*.5;
    act(v,358+Math.abs(off)*6,203+off*92,133,69,'pull',{icon:26,size:19,style:tilt(-7)});
  });
  return {w:512,h:534};
});

// 68. Play the current fret immediately or silently store it on the pick.
study(68,['Thunderneck','Lead guitar','Tune the headstock to a location. Play a fret immediately, or mute the strings to store a call on the pick.','Tap Mute, choose a fret, then hit the triangular pick. Change the location and check whether the chord still fits.','An unavailable chord falls back to the first legal fret. Check the label before you play.'],a=>{
  const {site,row,hero,label,aid,gauge,koMark,button,act,calls,mem}=a;
  const chord=calls[indexOf(a,'chord')];
  const fret=302/calls.length;
  board(a,674,431,
    path('M14 37 L318 125 271 169 520 154 526 246 259 250 302 299 14 419 99 218Z',violet,ink,8)
    +path('M25 55 L290 136 232 184 234 251 277 293 30 404 133 211Z',pink,ink,4)
    +path('M56 84 L192 142 146 155 209 190 159 198 237 280 83 354 165 270 107 285 153 231 103 202 156 180Z',gold)
    +path('M503 113 L650 68 668 255 539 289 494 237Z',pink,ink,7)
    +path('M195 142 L538 125 551 268 195 256Z',plum,ink,6)
    +line('M212 151 V248 M525 137 L536 257',cream,7)
    +times(5,j=>line('M191 '+(167+j*17)+' L548 '+(149+j*23),gold,2))
    +line('M283 71 L465 72 M276 82 H463',ink,5)
    +line('M263 62 L303 27 M125 33 L160 33 M22 235 L47 215 39 253 69 226',mint,6)
    +star(53,185,25)+star(336,36,17,blush)+star(434,336,28,mint)+star(97,384,21));
  const keys=[[475,34],[573,4],[567,126],[575,247],[475,300]];
  row.forEach((i,j)=>site(i,...keys[j],92,95,'tuning',{html:mark(a,i,36),style:tilt([-9,6,2,-3,9][j])}));
  hero(75,127,138,'soloist',tilt(-9));
  label(92,78,139,30,a.abbr+' / '+a.origin,18,'kin-dark',tilt(14));
  koMark(240,15,88,43,'kin-dark',tilt(7));
  label(288,56,157,40,a.place,26,'amp');
  gauge(298,102,137,20,'strings');
  label(269,262,191,29,a.nearby,18,'kin-dark',tilt(2));
  aid('heal',16,92,47,46,'knob');aid('dispel',20,292,47,46,'knob');
  calls.forEach((v,j)=>act(v,217+fret*j,150,fret-3,104,'fret '+(v===chord?'tuned':''),{
    vertical:true,icon:29,size:calls.length>4?14:18,
    tip:mem.muted?'Store '+v+' on the pick':sentence(v,a.s),
    on:()=>{mem.chord=v;if(mem.muted){mem.muted=false;return}return a.send(v)}
  }));
  button(136,263,131,114,a.icon(chord,28)+'<b>'+chord+'</b>',()=>a.send(chord),'pick-up','Play '+chord);
  button(286,311,124,54,mem.muted?'UNMUTE':'MUTE',()=>{mem.muted=!mem.muted},'mute '+(mem.muted?'on':''),'Toggle silent tuning',tilt(-7));
  if(mem.muted)label(285,368,135,27,'PICK A FRET',17,'kin-dark',tilt(-7));
  return {w:674,h:429};
});

// 69. The canopy and suspension lines react to lateral steering.
study(69,['Cloudbreaker','Free flight','Five inflated cells carry the pilot. A brake on each side lets you steer by one stop. Hold a line and slide toward another cell to glide farther.','Pull a left or right brake with a click, or drag either brake to the far end of the canopy. Choose a call from the landing flares.','Try reaching the far outside cells. The pilot should lean while the flare positions stay put.'],a=>{
  const {site,row,idx,hero,label,aid,gauge,koMark,button,act,calls}=a;
  const bank=idx-2,cx=289+bank*41;
  const cells=[81,30,9,30,81];
  board(a,578,510,
    both(578,path('M5 277 Q29 232 66 252 Q77 210 108 224 Q158 223 159 285 Q201 264 226 301 L165 328 35 313Z',plum,ink,4)
      +line('M19 270 Q43 236 71 264 Q82 203 132 235',blush,5)
      +line('M35 51 L64 19 M59 61 L109 5 M11 219 L17 203',mint,5))
    +times(6,j=>{
      const end=cx+(j<3?-50:50);
      const cable='M'+(25+j*106)+' '+(110+12*(j-2.5)**2)+' L'+end+' 305';
      return line(cable,ink,7)+line(cable,j===idx||j===idx+1?gold:cream,3);
    })
    +path('M13 207 Q24 93 84 58 Q146 10 288 3 Q434 10 495 58 Q555 93 564 207 Q470 130 416 161 Q280 113 163 163 Q101 129 13 207Z',pink,ink,7)
    +path('M254 304 L323 304 368 389 193 388Z',violet,ink,5)
    +group(path('M-72 289 L-44 347 H44 L72 289 46 283 36 311 H-36 L-45 282Z',gold,ink,5)
      +line('M-51 281 L-31 323 H31 L51 281',cream,4),'translate('+cx+' 0)')
    +both(578,star(74,374,23)+star(96,204,13,mint)+line('M119 349 L147 322 M134 369 L159 344',cream,3))
    +path('M57 418 Q151 393 289 409 Q459 393 531 418 L538 482 Q379 453 287 486 Q143 448 41 482Z',plum,ink,5));
  row.forEach((i,j)=>site(i,24+j*107,cells[j],102,128,'canopy kin-stop',{html:mark(a,i,44),style:tilt((j-2)*5)}));
  hero(cx-67,188,134,'pilot',tilt(bank*9));
  label(cx-99,309,198,38,a.place,27,'harness');
  label(211,143,156,28,a.abbr+' / '+a.origin,17,'kin-dark');
  koMark(236,354,105,47,'kin-dark');
  label(392,352,149,25,a.nearby,17,'kin-dark',tilt(4));
  gauge(397,381,135,19,'contrail',tilt(4));
  aid('heal',89,331,50,50,'reserve');aid('dispel',144,346,50,50,'reserve');
  for(const d of [-1,1]){
    const i=next(a,d);
    button(d<0?12:450,243,116,67,(d<0?'‹ LEFT':'RIGHT ›')+'<b>'+a.name(i)+'</b>',()=>a.select(i),'brake kin-stroke','Steer to '+a.long(i),tilt(d*6));
  }
  const step=526/calls.length;
  calls.forEach((v,j)=>act(v,29+j*step,411+7*Math.cos(j*3),step-4,77,'flare',{icon:31,vertical:true,size:18}));
  return {w:578,h:506};
});
})();
