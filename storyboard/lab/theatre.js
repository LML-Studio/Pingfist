// Hand-inked scenes. All parts are painted in local pixels, including the moving props.
(() => {
  'use strict';
  const ink='#1b082c', shadow='#391244', purple='#642195', plum='#992181', pink='#fb348f',
    violet='#ba81ff', gold='#ffcc31', bronze='#cb5d23', light='#fff3b0', ice='#67eeff', teal='#107b91';
  const path=(d,c=ink,b=ink,n=4)=>`<path d="${d}" fill="${c}" stroke="${b}" stroke-width="${n}"/>`;
  const line=(d,c=gold,n=2)=>path(d,'none',c,n);
  const dot=(x,y,r,c=gold,b=ink,n=2)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}" stroke="${b}" stroke-width="${n}"/>`;
  const group=(transform,body)=>`<g transform="${transform}">${body}</g>`;
  const mirror=(w,half)=>half+group(`translate(${w} 0) scale(-1 1)`,half);
  const repeat=(n,draw)=>Array.from({length:n},(_,j)=>draw(j)).join('');
  const star=(x,y,r=9,c=light)=>path(`M${x} ${y-r}l${r*.24} ${r*.76} ${r*.71} ${r*.24} -${r*.71} ${r*.24} -${r*.24} ${r*.76} -${r*.24} -${r*.76} -${r*.71} -${r*.24} ${r*.71} -${r*.24}Z`,c,'none');
  const jewel=(x,y,r=11,c=pink)=>group(`translate(${x} ${y}) scale(${r/12})`,
    path('M0 -16L11 0 0 16 -11 0Z',c,gold,3)+path('M0 16L11 0 0 -4Z','#1b082c66','none')+line('M-6 -1L0 -10',light,2));
  const paint=(api,w,h,body,cls='')=>api.art(0,0,w,h,`<svg aria-hidden="true" width="${w}" height="${h}" stroke-linecap="round" stroke-linejoin="round">${body}</svg>`,'drawing '+cls);
  const tilt=deg=>`rotate:${deg}deg;`;
  const number=n=>`<em>${String(n+1).padStart(2,'0')}</em>`;
  const column={vertical:true,icon:35,size:16};
  const center=(j,list)=>j-(list.length-1)/2;
  const next=(api,predicate)=>[...api.row.slice(api.idx+1),...api.row.slice(0,api.idx)].find(predicate);

  study(31,['High Regent','Royal succession',
    'Five jewels sit in the points of a crown. The royal seal beneath your portrait offers the next site held by the same side.',
    'Pick a jewel, then use the seal to jump between matching colors. Issue a decree from the velvet cushion.',
    'If a color stands alone, the seal names the next site in the line. Watch it change when control flips.'],api=>{
    const {w,h}={w:522,h:386};
    const {row,s,site,idx,place,side,origin,abbr,nearby,calls,act,button,label,hero,koMark,gauge,aid,name}=api;
    const peer=next(api,i=>owner[i]===owner[s]), heir=peer??row[(idx+1)%5];
    const mounts=repeat(5,j=>{
      const top=32*Math.abs(j-2), x=261+(j-2)*103;
      return group(`translate(${x} ${top})`,
        path('M-47 79L0 7 47 79 31 157H-31Z',bronze)+
        path('M-44 74L0 9 44 74 31 142 0 119 -31 142Z',gold,light,2)+
        path('M-41 70L0 11 -10 79 21 121 0 119 -31 142Z','#fff4aa','none')+
        dot(0,9,8,j===idx?light:pink)+star(-1,7,j===idx?14:6));
    });
    paint(api,w,h,
      path('M45 280Q5 302 34 330L19 368Q128 352 261 378 401 352 503 368L488 330Q517 302 477 280Z',plum)+
      path('M16 294Q248 265 506 294L480 350Q261 386 42 350Z',pink,ink,6)+
      line('M15 367Q123 353 261 378Q401 353 507 367',gold,5)+
      path('M45 151L261 40 477 151 450 310Q261 339 72 310Z',shadow)+
      mounts+
      path('M25 184Q261 121 497 184L469 288Q261 333 53 288Z',gold,ink,6)+
      path('M41 191Q261 140 481 191L459 277Q261 318 63 277Z',shadow,bronze,4)+
      mirror(w,line('M78 277L67 232Q83 274 195 278M65 214Q116 165 185 175',gold,3)+
      path('M41 213Q-3 196 11 151L38 186Q59 180 81 154Q85 190 41 213Z',gold)+
      line('M11 156L41 203 78 162',light,3)+jewel(41,207,13,ice))+
      dot(261,206,76,gold)+dot(261,206,69,purple)+
      repeat(12,j=>group(`rotate(${30*j} 261 206)`,dot(261,133,3,pink,bronze,1))));
    row.forEach((i,j)=>{
      const x=216+103*(j-2),y=23+32*Math.abs(j-2);
      site(i,x,y,90,99,'ruby',{...column,style:tilt(6*(j-2))});
    });
    hero(196,128,130);
    label(58,184,132,24,abbr+'  ·  '+origin,16,'metal');
    label(58,207,132,34,place,25,'target');
    label(58,239,132,23,side.toUpperCase(),16);
    label(333,186,132,23,nearby,16);
    gauge(342,214,112,11);
    koMark(337,228,118,42);
    aid('heal',18,232,43,49,'cut');aid('dispel',461,232,43,49,'cut');
    button(180,251,162,43,`<small>${peer===undefined?'NEXT':api.code(s)+' AGAIN'}</small> › ${name(heir)}`,'pick|'+heir,'sealpress','Select '+api.long(heir));
    const step=Math.min(155,477/calls.length);
    calls.forEach((a,j)=>{
      const d=center(j,calls);
      act(a,261+step*d-(step-4)/2,311-4*d*d,step-4,52,'velvet',{size:18,icon:step>103?24:0,style:tilt(-5*d)});
    });
    return {w,h};
  });

  study(32,['Wyrmfire','Threat hunt',
    'A dragon tracks the selected scale with a glowing vein. Its jaw breathes one tongue of fire for every available order.',
    'Press Hunt to move straight to another enemy or contested site. Pick a flame at the mouth.',
    'If there is no other threat, Hunt changes to Next and names the next scale. Try it after a turnover.'],api=>{
    const {s,row,site,idx,label,origin,abbr,nearby,place,aid,koMark,gauge,calls,act,hero,button}=api;
    const w=616,h=390;
    const danger=next(api,i=>owner[i]==='C'||owner[i]===(team==='A'?'H':'A')), to=danger??row[(idx+1)%5];
    const scales=[[15,278],[5,184],[40,91],[136,45],[236,16]];
    const [x,y]=scales[idx];
    paint(api,w,h,
      path('M50 350Q-9 149 160 55L273 29 360 74 469 8 419 85 453 71 432 109 468 132 453 182 356 178 328 202Q365 257 455 236L429 284 353 309Q247 322 189 377L60 366Z',purple,ink,7)+
      path('M111 368Q90 239 157 182L271 100Q218 210 357 241L433 249Q357 287 308 280L203 381Z',plum)+
      path('M304 123L465 132 449 184 423 176 418 203 404 176 382 194 379 176 355 189 353 210 379 223 389 209 400 230 423 229 441 207 445 244 402 270 366 266Q309 255 304 123Z',light)+
      path('M288 134L313 79 405 61 485 4 430 91 415 112 466 129 451 165 348 162 324 181 304 179Z',pink)+
      path('M291 114L266 94 403 66 475 12 406 93Z',gold)+
      path('M318 116L392 104Q399 137 356 133Z',gold,ink,4)+
      path('M365 107L378 105 375 131Z',ink,ink,1)+dot(373,113,3,light,'none')+
      path('M395 138L437 110 424 131Z',purple,ink,3)+
      path('M451 134L465 129 459 142Z',ink)+
      path('M316 224Q353 262 454 230L431 275 375 295 341 271 292 304Z',pink)+
      line('M331 246Q383 274 441 246M440 148L414 150',light,4)+
      path('M111 302L134 261 229 240 320 265 399 300 372 359 215 380 100 359Z',shadow)+
      line('M119 345L217 368 369 349 391 303',violet,2)+
      line(`M${x+44} ${y+44}Q220 182 311 128`,gold,9)+star(298,124,13)+
      repeat(9,j=>path(`M${366+j*9} 202l${26+j}-${4+j} -${6+j} 13Z`,j%2?pink:gold,'none')));
    hero(147,106,162,'rider');
    row.forEach((i,j)=>site(i,...scales[j],93,87,'scale',{...column,style:tilt([-7,-4,1,-3,-6][j])}));
    label(118,268,112,23,abbr+' · '+origin,16,'metal');
    label(115,291,122,37,place,26,'target');
    gauge(129,335,105,10);
    label(250,307,129,23,nearby,17);
    koMark(260,326,108,33,'short');
    aid('heal',103,210,46,50,'tusk');aid('dispel',277,206,46,50,'tusk');
    button(345,27,143,39,`${danger===undefined?'Next':'Hunt'} › ${api.name(to)}`,'pick|'+to,'hunt','Select '+api.long(to),tilt(-8));
    const gap=Math.min(67,343/calls.length);
    calls.forEach((a,j)=>{
      const d=center(j,calls);
      act(a,438+6*d*d,197+gap*d-30,172-6*d*d,61,'flame',{icon:29,size:21,style:tilt(d*6)});
    });
    return {w,h};
  });

  study(33,['Ghostwake','Return course',
    'A privateer records your route in the wake. Orders catch the wind in the sails while the five gunports keep their bearings.',
    'Visit three ports along the hull. Use the curved arrow under the captain twice to retrace your route.',
    'The wake records deliberate port selections only. Try changing the flag while the sails are full.'],api=>{
    const {row,site,s,mem,select,name,gauge,koMark,aid,hero,place,origin,abbr,nearby,label,act,button,calls}=api;
    const w=564,h=406,trail=mem.trail||[],last=trail.at(-1);
    paint(api,w,h,
      line('M7 245L172 220 410 269 555 197',ink,9)+line('M7 245L172 220 410 269 555 197',gold,3)+
      line('M37 251L86 70 257 36 419 73 538 230M89 225L256 39 450 214M408 76L339 202',light)+
      line('M78 252L78 60M270 237L270 18M421 252L421 62',ink,11)+line('M76 252V60M268 237V18M419 252V62',gold,3)+
      path('M268 13Q293 17 317 7T379 12L359 25 389 43Q362 31 336 44T268 44Z',pink)+
      star(301,31,12)+star(327,25,7)+
      path('M80 64Q168 61 160 24L138 40 113 34 78 39Z',purple)+
      path('M420 63Q471 71 504 46L478 36 510 18Q470 37 419 27Z',teal)+
      path('M182 58H350Q320 129 364 217Q240 194 159 228Q200 135 182 58Z',purple)+
      line('M186 57H352M160 225L360 219',gold,6)+
      path('M372 87H481Q472 146 531 200Q435 175 370 219Q396 147 372 87Z',plum)+
      line('M369 85L487 85',gold,5)+
      path('M21 179L164 192 188 240Q376 272 541 201L495 296 439 360Q291 388 93 365L35 291Z',shadow,ink,7)+
      path('M31 232Q349 310 540 206L515 254Q304 328 44 271Z',bronze)+
      line('M28 238Q344 304 539 207M50 272Q282 330 519 252',gold,5)+
      line('M88 354Q245 384 473 345',bronze,7)+
      path('M16 390Q-6 347 62 357L39 333Q116 360 155 342Q198 393 276 364Q330 383 402 354Q466 368 490 325Q568 300 553 349Q524 328 511 359Q503 394 451 381Q403 410 351 384Q262 411 203 382Q137 408 80 371Z',teal)+
      line('M12 368Q50 349 85 375M166 357Q210 391 268 369M411 359Q474 362 492 329Q540 307 551 341',ice,5)+
      repeat(13,j=>dot(80+j*34,280+28*Math.sin(j/12*Math.PI),3,gold,ink,1)));
    paint(api,w,h,path('M172 224L343 208 401 211 493 181 523 213Q311 294 171 245Z',shadow,ink,2));
    hero(14,68,139,'skipper');
    label(218,9,45,28,abbr,20,'metal');
    koMark(176,214,98,42);
    label(270,211,133,27,place,26,'target');
    label(268,237,136,22,origin,15,'metal');
    label(399,195,132,24,nearby,17,'',tilt(-9));gauge(400,225,103,11,'',tilt(-12));
    aid('heal',16,171,47,44);aid('dispel',119,171,47,44);
    if(last!==undefined)button(26,216,140,36,'↶ '+name(last),()=>{
      mem.trail=trail.slice(0,-1);select(last);
    },'helm','Return to '+api.long(last),tilt(2));
    else label(16,213,152,39,'↶ FIRST PORT',17,'metal',tilt(7));
    row.forEach((i,j)=>site(i,35+j*100,253+[0,16,23,17,-2][j],94,85,'port',{
      ...column,style:tilt(7-3.5*j),on:()=>{if(i!==s){mem.trail=[...trail,s].slice(-8);select(i)}}
    }));
    const fore=Math.floor(calls.length/2),main=calls.length-fore;
    calls.forEach((a,j)=>{
      const left=j<main, n=left?main:fore, k=left?j:j-main;
      const space=(left?145:101)/n;
      act(a,left?[192,184,175][k]:380+8*k,(left?62:87)+k*space,left?154:122+8*k,space-2,'sail',{size:19,icon:left?26:21,vertical:space>82,style:tilt(left?-2:-6)});
    });
    if(!fore)label(391,112,99,50,api.side.toUpperCase(),20,'metal',tilt(-7));
    return {w,h};
  });

  study(34,['Nightbloom','Scout garden',
    'Five luminous leaves grow from a scout’s satchel. A visit leaves a pearl of dew on the stem, even after you switch objectives.',
    'Tap Scout to visit the next dry leaf. Once all five are marked, start another patrol with New round.',
    'The dew tracks visits in this set, independent of changes in ownership. Can you finish a patrol out of order?'],api=>{
    const {row,s,idx,place,origin,abbr,nearby,mem,select,label,hero,koMark,gauge,aid,act,site,button,calls}=api;
    const w=484,h=506,visited=new Set([...(mem.seen||[]),s]);
    const fresh=next(api,i=>!visited.has(i));
    const visit=i=>{mem.seen=[...visited,i];select(i)};
    const leaves=[[25,162,-10],[65,65,-20],[183,5,0],[301,65,20],[341,162,10]];
    const stem=(x,y)=>`M242 327Q242 ${y+27} ${x+59} ${y+33}`;
    paint(api,w,h,
      mirror(w,
        path('M222 331Q24 327 41 238Q191 245 222 331Z',teal)+line('M53 252Q129 307 207 319',ice,3)+
        path('M158 275Q86 161 140 134Q189 142 191 225Z',purple)+
        line('M81 205C-63 155 42 3 66 99C78 152 18 109 48 88',ink,10)+
        line('M81 205C-63 155 42 3 66 99C78 152 18 109 48 88',pink,5)+
        star(45,86,12)+star(26,51,6)+star(13,192,6)+
        line('M245 278C112 210 222 98 150 65C84 31 193 -39 183 50',teal,7)+dot(183,48,5,ice))+
      leaves.map(([x,y],j)=>line(stem(x,y),ink,20)+line(stem(x,y),j===idx?gold:teal,13)+line(stem(x,y),j===idx?light:ice,2)).join('')+
      repeat(9,j=>group(`rotate(${40*j} 242 218)`,path('M242 218Q161 151 242 106Q307 153 242 218Z',j%2?plum:pink,ink,3)+line('M240 121L232 172',gold)))+
      dot(242,217,73,bronze)+dot(242,217,67,gold)+
      path('M96 279Q242 263 388 279L356 377Q240 414 128 377Z',purple,ink,6)+
      path('M83 292Q242 260 401 292L388 330Q242 303 96 330Z',shadow,gold,4)+
      path('M106 349Q239 383 378 349L351 388Q235 416 133 388Z',shadow)+
      line('M127 351Q239 385 357 351',gold,3)+
      repeat(calls.length,j=>{
        const d=center(j,calls);
        return line(`M242 386Q${242+d*62} 358 ${242+d*94} ${446-Math.abs(d)*12}`,ink,13)+
          line(`M242 386Q${242+d*62} 358 ${242+d*94} ${446-Math.abs(d)*12}`,ice,5);
      }));
    leaves.forEach(([x,y,d],j)=>{
      const i=row[j],wet=visited.has(i);
      site(i,x,y,118,69,'leaf',{icon:23,size:16,style:tilt(d),on:()=>visit(i)});
      const tx=x+(j<2?98:j===2?57:20),ty=y+(j===2?72:54);
      paint(api,w,h,dot(tx,ty,10,wet?ice:shadow,wet?light:teal,3)+(wet?star(tx-2,ty-3,5):''));
    });
    hero(174,145,136);
    label(95,286,89,31,abbr+' · '+origin,16,'metal');
    label(177,278,130,37,place,26,'target');
    koMark(306,287,81,32,'short');
    label(105,323,142,28,nearby,17);
    gauge(249,331,119,12);
    aid('heal',87,229,55,53);aid('dispel',342,229,55,53);
    button(166,352,152,43,fresh===undefined?'New round':'Scout '+visited.size+' / 5 ›',()=>{
      if(fresh===undefined)mem.seen=[s];else visit(fresh);
    },'seed',fresh===undefined?'Clear visit marks':'Scout '+api.long(fresh));
    calls.forEach((a,j)=>{
      const d=center(j,calls);
      act(a,199+d*94,414-Math.abs(d)*11,86,85,'bud',{vertical:true,icon:28,size:17,style:tilt(-8*d)});
    });
    return {w,h};
  });

  study(35,['Spellbound','Living index',
    'A two-page field book sets a spell in the margin for each order. The silk bookmark remembers your last order and its original destination.',
    'Use a spell, change pages by picking a location on the left, then pull the bookmark to repeat that order.',
    'The bookmark fades when a change in control invalidates the spell. INC returns to the enemy count.'],api=>{
    const {mem,row,s,site,label,button,aid,calls,act,hero,send,origin,target,place,abbr,nearby,gauge,koMark}=api;
    const w=552,h=430,mark=mem.mark, valid=mark&&choices(mark.i).includes(mark.a);
    paint(api,w,h,
      mirror(w,
        path('M276 99Q198 54 10 76L12 377Q212 342 276 395Z',plum,ink,8)+
        path('M276 88Q187 54 23 63L23 360Q179 342 276 383Z',bronze)+
        repeat(3,j=>group(`translate(${j*3} -${j*6})`,path('M275 93Q175 34 29 64L29 351Q169 317 275 368Z','#ffc76b',ink,2)))+
        path('M276 83Q187 15 43 39L43 334Q186 309 276 360Z',light,bronze,3)+
        line('M53 323L53 51Q169 32 266 90L266 343Q208 302 53 323Z',bronze)+
        path('M276 82Q253 62 244 64L244 338 276 360Z','#b74a1c30','none')+
        group('translate(49 320) scale(.8)',path('M0 -46Q5 -6 46 0L-2 6Z',purple)+jewel(4,-4,7,pink))+
        star(28,366,8))+
      path('M267 87Q276 64 285 87V358Q276 374 267 358Z',bronze,ink,2)+
      path('M321 39L451 6 532 54 504 92 396 56 324 71Z',pink)+
      line('M326 46L399 21 506 62',light,2)+jewel(431,41,16,ice)+star(373,42,11)+star(485,57,11)+
      dot(83,76,65,gold)+dot(83,76,59,shadow)+star(36,29,10)+star(14,75,7));
    hero(15,15,118,'scribe');
    label(143,68,106,23,abbr+'  /  '+origin,17,'inked');
    label(137,94,122,21,nearby,16,'inked');gauge(145,119,94,10);
    koMark(73,325,118,40);
    aid('heal',211,324,45,43,'wax');aid('dispel',291,324,43,43,'wax');
    label(307,70,184,33,place,28,'inked');
    label(292,102,210,27,target===api.name(s)?api.side:target,17,'inked');
    row.forEach((i,j)=>site(i,64,134+j*37,191,36,'page',{
      icon:23,size:18,html:number(j)+api.sigil(i,23)+'<b>'+api.name(i)+'</b><small>'+api.code(i)+'</small>'
    }));
    const pitch=Math.min(66,180/calls.length);
    calls.forEach((a,j)=>act(a,301,220+center(j,calls)*pitch-pitch/2,184,pitch-1,'spell',{
      icon:pitch<40?23:31,size:20,on:()=>{mem.mark={a,i:s};return send(a)}
    }));
    if(valid)button(340,340,191,67,`<small>REPEAT</small>${mark.a} · ${api.name(mark.i)}`,()=>send(mark.a,mark.i),'bookmark',sentence(mark.a,mark.i));
    else label(340,340,191,67,mark?'SPELL UNAVAILABLE':'NO SPELL MARKED',16,'bookmark muted');
    return {w,h};
  });

  study(36,['Potion Class','Recipe drill',
    'A master alchemist sets a recipe inside the flask. Find the ingredient with the matching place name and use the right order to brew a new challenge.',
    'Read the gold recipe. Pick the named bubble, then press the required order in the potion. Use New if you want a different recipe.',
    'A wrong order still works but leaves the recipe on screen. INC counts as a match when you open its number picker.'],api=>{
    const {row,s,idx,mem,site,label,hero,koMark,gauge,aid,act,calls,button,place,origin,abbr,nearby,send,name}=api;
    const w=572,h=429,turn=mem.turn||0;
    const goal=row[(turn*3+2)%5],available=choices(goal),spell=available[(turn+1)%available.length];
    const trial=()=>{mem.turn=turn+1};
    const spots=[[12,243],[33,121],[127,40],[238,6],[364,10]];
    const [x,y]=spots[idx];
    paint(api,w,h,
      line('M133 306C-35 301 71 10 271 61Q420 86 475 42',ink,25)+
      line('M133 306C-35 301 71 10 271 61Q420 86 475 42',teal,17)+
      line('M133 306C-35 301 71 10 271 61Q420 86 475 42',ice,3)+
      path('M38 311L206 301 247 359 226 396 46 400 15 359Z',shadow,gold,4)+
      path('M368 45H453V134C604 219 596 394 453 409H307C209 388 182 269 272 182Q301 150 368 127Z',purple,ink,8)+
      path('M370 43H451V126H370Z',bronze)+
      path('M359 67H463V89H359Z',gold)+
      path('M235 255Q342 207 401 253C464 287 512 197 541 236Q602 372 454 399H310Q215 361 235 255Z',plum,ice,4)+
      line('M290 182L372 137M508 360Q548 329 542 283',light,6)+
      repeat(10,j=>dot(290+24*j,245+Math.sin(j*1.6)*28,4+j%6,pink,ice,2))+
      path('M264 144Q391 120 495 155L512 224 253 219Z',shadow,gold,4)+
      line(`M${x+46} ${y+45}Q181 63 352 102`,gold,3)+
      dot(155,233,81,gold)+dot(155,233,73,purple)+
      dot(259,119,7,plum,ice)+dot(461,63,8,purple,ice)+dot(485,99,15,'#722b6a',ice)+
      star(286,127,13)+star(526,73,17)+star(539,116,7)+jewel(208,381,11,ice));
    hero(89,163,136,'sage');
    spots.forEach(([px,py],j)=>site(row[j],px,py,94,89,'ingredient',{...column,icon:38}));
    label(47,312,149,25,abbr+' · '+origin,16,'metal');
    label(38,337,163,28,place,26,'target');
    label(34,365,146,25,nearby,17);
    gauge(50,394,129,10);
    koMark(461,127,107,41);
    aid('heal',81,66,46,47);aid('dispel',203,116,46,47);
    label(260,150,173,25,'RECIPE '+(turn+1),17,'metal');
    label(255,176,183,36,name(goal).toUpperCase()+' + '+spell.toUpperCase(),19,goal===s?'ready':'recipe');
    button(438,167,59,42,'New',trial,'brew','Draw another recipe');
    const levels=calls.length>2?[calls.slice(0,2),calls.slice(2)]:[calls];
    levels.forEach((list,k)=>list.forEach((a,j)=>{
      const pitch=Math.min(154,290/list.length);
      act(a,389+pitch*center(j,list)-pitch/2,levels.length===1?269:247+k*66,pitch-4,60,'phial',{
        icon:pitch<120?0:23,size:19,on:()=>{if(a===spell&&s===goal)trial();return send(a)}
      });
    }));
    return {w,h};
  });

  study(37,['Silk & Thunder','Harp glissando',
    'Each string runs all the way from its tuning peg to the bridge. Play any part of a string to bring its orders down to the soundboard.',
    'Press a string, or roll the wheel over the strings to glide across sites. Play a note along the lower curve.',
    'The strings have different lengths. Try selecting on the bare gold line as well as on the emblem.'],api=>{
    const {idx,row,site,label,origin,abbr,place,nearby,aid,gauge,koMark,hero,calls,act}=api;
    const w=573,h=438;
    const pegs=[26,64,112,139,120],bridge=[294,316,329,317,289];
    paint(api,w,h,
      path('M16 35C162 -92 323 244 442 79Q475 23 520 65Q549 87 520 114Q495 130 480 102C443 212 474 318 321 402C240 444 48 371 52 199Q29 85 16 35Z','#281047cc',ink,7)+
      path('M29 66Q98 87 98 188C123 318 423 318 452 167L450 323Q389 425 250 429C159 412 41 360 35 237Z',purple,ink,6)+
      path('M14 25C181 -67 311 250 452 81Q488 18 531 67Q550 109 514 116Q484 115 507 85Q474 68 446 126C298 271 155 8 40 78Z',gold,ink,5)+
      line('M23 33C174 -50 306 270 462 87Q490 31 518 66',light,5)+
      path('M44 44Q135 58 94 165L71 118 64 307Q13 275 22 124L8 137Z',gold)+
      path('M43 62L71 92 50 272Z',bronze,'none')+
      path('M467 115Q476 160 459 270L518 248C470 290 482 391 322 418Q476 350 441 258Z',gold)+
      line('M32 297Q228 529 462 330',gold,7)+
      repeat(5,j=>dot(120+j*67,pegs[j],9,j===idx?light:pink))+
      jewel(42,71,15)+jewel(498,71,12,teal)+star(542,65,15)+star(531,35,8));
    row.forEach((i,j)=>{
      const top=pegs[j]+7;
      site(i,88+j*67,top,64,bridge[j]-top,'string',{
        html:`<span>${api.sigil(i,34)}<b>${api.name(i)}</b><small>${api.code(i)}</small></span>`,
        style:`--knot:${[75,85,74,21,55][j]}px;`
      });
    });
    paint(api,w,h,path('M440 226L550 215 560 334 503 394 439 343Z',shadow,gold,3));
    hero(427,99,132,'muse');
    label(424,229,137,33,place,26,'target');
    label(432,261,119,24,abbr+' · '+origin,16,'metal');
    label(436,286,119,27,nearby,16);gauge(450,317,95,10);
    koMark(446,332,101,42);
    aid('heal',20,167,49,52);aid('dispel',20,224,49,52);
    const pitch=Math.min(121,400/calls.length);
    calls.forEach((a,j)=>{
      const d=center(j,calls),x=248+pitch*d,y=352-13*d*d;
      paint(api,w,h,line(`M${x+23} ${y+8}v-59l16 11`,ink,9)+line(`M${x+23} ${y+8}v-59l16 11`,api.tone(a),4));
      act(a,x-(pitch-3)/2,y,pitch-3,54,'note',{icon:pitch>80?21:0,size:17,style:tilt(8*d-9)});
    });
    return {w,h};
  });
  document.getElementById('hud').addEventListener('wheel',e=>{
    if(!e.target.closest('.v37 .string')||!e.deltaY||document.getElementById('chooser'))return;
    e.preventDefault();
    const strings=[...e.currentTarget.querySelectorAll('.v37 .string')];
    strings[(strings.findIndex(el=>el.classList.contains('chosen'))+Math.sign(e.deltaY)+5)%5].click();
  },{passive:false});

  study(38,['Borrowed Time','Held order',
    'The upper bulb catches a location. A spell dropped into the lower bulb waits at the waist of the hourglass, even while you scout other sites.',
    'Choose an order below. Switch sites, check the stored location, then tap Release to send the held order.',
    'A new order replaces the old one. Change control to see how the glass blocks an order that has expired.'],api=>{
    const {row,s,mem,site,button,aid,hero,koMark,label,gauge,nearby,origin,abbr,place,calls,act,send}=api;
    const w=466,h=491,held=mem.held,valid=held&&choices(held.i).includes(held.a);
    const chalk=mirror(w,
      path('M24 12L233 20V48L21 58 9 41Z',gold,ink,4)+
      path('M15 473L233 480V444L22 431 9 452Z',gold,ink,4)+
      path('M32 42L65 42 62 429 38 434Z',bronze)+
      line('M47 56V414',light,5)+jewel(48,452,14,purple)+
      path('M65 47C65 168 177 198 215 246Q43 336 66 438H233V47Z','#42166c',ice,3)+
      line('M82 66Q99 162 197 215M80 395Q88 333 177 288',violet,4)+
      path('M126 159Q210 174 233 130V242Z',plum,'none')+
      line('M139 172Q207 208 232 248',pink,4)+
      path('M64 421Q110 355 198 403L233 370V437H64Z',plum,'none'));
    paint(api,w,h, chalk+path('M226 23H240V49H226Z M227 446H239V477H227Z',gold,'none')+
      path('M211 49H255V385L211 399 207 271 222 245 204 200Z','#42166c','none')+
      repeat(13,j=>dot(233+Math.sin(j)*6,183+j*13,2+j%3,light,'none'))+
      path('M17 221Q240 190 449 221L444 274Q220 290 21 274Z',shadow,gold,4)+
      star(108,286,9)+star(350,284,7)+star(161,209,5)+star(279,202,7));
    row.forEach((i,j)=>site(i,...[[72,58],[183,54],[294,58],[123,127],[243,127]][j],99,64,'stone',{icon:24,size:16,vertical:true}));
    label(85,16,296,34,abbr+'  ·  '+place+'  ·  '+origin,21,'engraved');
    hero(13,176,115,'keeper');
    koMark(340,227,86,37,'short');
    aid('heal',9,97,55,57);aid('dispel',402,97,55,57);
    if(valid)button(130,213,206,57,`<small>RELEASE</small>${held.a} · ${api.name(held.i)}`,()=>{
      mem.held=null;return send(held.a,held.i);
    },'release',sentence(held.a,held.i));
    else label(130,213,206,57,held?'EXPIRED · PICK AGAIN':'HOLD AN ORDER ↓',19,'metal');
    const levels=calls.length>3?[calls.slice(0,2),calls.slice(2)]:[[],calls];
    levels.forEach((list,l)=>list.forEach((a,j)=>{
      const bw=l?(list.length===3?103:132):106;
      act(a,233+bw*center(j,list)-bw/2,l?360:303,bw-3,54,'sand',{
        icon:bw>110?25:0,size:19,on:()=>{mem.held={a,i:s}},tip:'Hold '+a+' at '+api.long(s)
      });
    }));
    if(!levels[0].length)label(106,301,254,46,api.target,23,'metal');
    gauge(249,450,111,13);label(95,439,142,32,nearby,18,'engraved');
    return {w,h};
  });

  study(39,['The Night Watch','Alarm bell',
    'Every brazier follows the balance of nearby forces. Outnumbered, the keep favors urgent calls. Ahead, the warden offers an offensive call instead.',
    'Change Pressure and watch the fires. Read the action on the bell, then ring it or use any gate below.',
    'The alarm suggests a legal action from the current location. Pressure describes your surroundings, even when you select a distant tower.'],api=>{
    const {row,site,button,label,hero,aid,gauge,koMark,place,abbr,nearby,origin,act,calls}=api;
    const w=590,h=471,[friends,foes]=nearby.match(/\d+/g).map(Number),danger=friends<foes;
    const priorities=danger?['Help','Protect','Defend','Hold']:friends>foes?['Attack','Offense','Clear','Cap Now']:['Defend','INC','Our FC'];
    const bell=priorities.find(a=>calls.includes(a))||calls[0];
    const fire=Math.ceil(5*foes/(friends+foes));
    const towers=[[257,103],[367,61],[477,19],[307,241],[440,202]];
    const flame=danger?'#ff5d54':ice;
    paint(api,w,h,
      path('M18 388L54 295L237 245L312 136L530 101L553 410H56Z',shadow,ink,8)+
      path('M276 224L536 108L547 272L265 371Z',purple)+
      repeat(6,k=>line('M275 '+(268+15*k)+'l264 -133',plum,3))+
      towers.map(([x,y],j)=>group('translate('+x+' '+y+')',
        path('M5 1H23V15H39V1H61V15H77V1H95L98 28 87 44V134L68 149H31L13 134V44L2 29Z',plum,ink,5)+
        line('M9 6H18V19H43V6H57V19H82V6H92M13 130H85',gold,3)+
        repeat(4,k=>line('M'+(22+k*18)+' 116v10',violet,7))+
        (j<fire?path('M34 9Q19 -7 52 -13L47 -3Q61 0 60 -7Q80 -2 63 10Z',flame,ink,3)+star(47,2,10):''))).join('')+
      path('M10 393H570L585 461H4Z',plum,ink,7)+
      line('M18 393H556M14 456H567',gold,4)+
      dot(118,88,72,shadow,gold,5)+star(54,27,14)+star(198,68,10)+
      path('M9 128L227 114L232 176L11 190Z',purple,ink,6)+
      line('M10 126L231 112',gold,4)+
      line('M38 219Q2 241 26 285M51 227Q27 251 41 270 M207 215Q244 231 233 262M192 226Q222 235 217 247',flame,5)+
      star(243,184,10)+star(20,212,8,ice)+
      path('M45 344L286 338L274 386L23 388Z',ink,ink,4));
    hero(41,0,148,'warden');
    label(28,124,179,30,place,29,'target',tilt(-4));
    label(29,154,180,25,abbr+' · '+origin,17,'metal',tilt(-4));
    towers.forEach(([x,y],j)=>site(row[j],x+5,y+24,90,91,'belfry',column));
    label(41,344,145,24,nearby,17,'metal');gauge(53,369,120,11);
    koMark(179,343,98,41,'short');
    aid('heal',201,9,47,49,'belfry');aid('dispel',251,6,47,49,'belfry');
    const bellArt='<svg aria-hidden="true" viewBox="0 0 158 150">'+
      dot(79,19,13,bronze,ink,4)+dot(79,19,6,shadow,light,2)+
      path('M7 111L24 87L28 55C30 13 126 13 130 55L134 87L151 111L146 123H12Z',gold,ink,6)+
      path('M91 27Q113 37 109 86L130 111H149L131 84L126 50Q117 30 91 27Z',bronze,'none')+
      path('M32 102L44 90L54 37Q33 45 33 69L28 89L19 102Z',light,'none')+
      path('M10 115Q79 101 148 115Q131 133 71 130Q28 130 10 115Z',shadow,ink,3)+
      dot(79,127,15,bronze,ink,4)+dot(74,122,6,light,'none')+'</svg>';
    button(43,183,160,153,bellArt+'<b>'+bell+'</b>',()=>api.send(bell),'watch'+(danger?' lit':''),sentence(bell,api.s));
    const pitch=Math.min(181,550/calls.length);
    calls.forEach((a,j)=>act(a,296+pitch*center(j,calls)-pitch/2,389,pitch-4,68,'gate',{vertical:true,icon:26,size:17}));
    return {w,h};
  });

  study(40,['Velvet Lynx','Twin sight',
    'Two eyes scan out from the face of a lynx. One seeks friendly territory, the other looks for enemy ground. Every whisker carries a different order.',
    'Pick a cheek, then use the eyes to jump to the next friendly or enemy crest. Strike a whisker to report.',
    'A closed eye has no other match. Contested sites stay reachable on the cheeks and forehead.'],api=>{
    const {row,site,button,hero,label,aid,koMark,gauge,place,origin,abbr,nearby,act,calls,name}=api;
    const w=590,h=436;
    paint(api,w,h,
      mirror(w,
        path('M295 71L189 87 50 5 72 166 27 219 66 231 36 272 117 287 87 326 175 331 220 391 295 428Z',purple,ink,7)+
        path('M178 123L68 27 89 168 122 134 115 154Z',pink)+
        path('M66 185L98 168 184 114 295 68V354L209 367 167 288 84 277 98 251Z',plum,ink,3)+
        path('M62 207L166 155 291 222 269 299 185 277 121 250Z',ink)+
        path('M133 166L166 136 254 175 267 211 222 181Z',gold)+
        path('M102 253L136 266 222 264 260 296 173 286Z',pink,ink,2)+
        path('M131 308Q231 302 295 267V415L222 381Z',shadow)+
        line('M75 216L112 238 179 257M112 270L187 288M174 315L219 355',gold,4)+
        path('M214 330Q204 395 266 417L256 339Z',light)+
        repeat(3,j=>line(`M244 ${307+13*j}Q158 ${231+j*72} 4 ${278+j*68}`,light,3))+
        star(60,80,12)+jewel(151,123,11,ice))+
      path('M184 104Q295 39 406 104L337 214 295 260 253 214Z',shadow,gold,4)+
      path('M252 224L295 201 338 224 328 262 295 280 262 262Z',ink,gold,4)+
      path('M263 266H327L295 293Z',pink,ink,3));
    hero(236,95,118,'mask');
    [[246,7],[93,45],[399,45],[14,109],[478,109]].forEach(([x,y],j)=>{
      const d=[0,-5,5,-12,12][j];
      site(row[j],x,y,98,80,'fang',{...column,icon:30,style:tilt(d)});
    });
    [team,team==='A'?'H':'A'].forEach((side,j)=>{
      const to=next(api,i=>owner[i]===side);
      const x=j?343:86,d=j?-10:10;
      if(to===undefined)label(x,194,161,57,j?'NO OTHER FOE':'NO OTHER ALLY',17,'shut',tilt(d));
      else button(x,194,161,57,`<small>${j?'FOE':'ALLY'}</small>${name(to)}`,'pick|'+to,'eye '+(j?'east':''),'Select '+api.long(to),tilt(d)+'--iris:'+api.tint(to));
    });
    label(255,220,80,36,abbr,25,'metal');
    label(214,281,162,35,place,27,'target');
    label(232,313,126,23,origin,16,'metal');
    label(222,335,146,24,nearby,17,'whiskercount');gauge(246,361,98,10);
    koMark(249,375,92,33,'short');
    aid('heal',5,202,48,47);aid('dispel',537,202,48,47);
    const left=Math.ceil(calls.length/2);
    calls.forEach((a,j)=>{
      const east=j>=left,k=east?j-left:j,n=east?calls.length-left:left;
      const y=310+(k-(n-1)/2)*52,d=(k-(n-1)/2)*5;
      act(a,east?407:7,29+y-26,176,46,'whisker',{size:20,icon:26,style:tilt(east?d:-d)});
    });
    return {w,h};
  });

  study(41,['Sky Courier','Patrol route',
    'A paper fox carries your chosen route beneath five lanterns. Contested lanterns move to the front of the route.',
    'Press Plot, tap two or three lanterns, then press Fly. Give an order and take the next flight when you are ready.',
    'Flip control and check the flight numbers. Tap a numbered lantern again while plotting to remove it.'],api=>{
    const {row,s,site,mem,select,label,abbr,place,origin,nearby,aid,hero,gauge,koMark,button,calls,act}=api;
    const w=548,h=475,plot=mem.plot||false;
    const itinerary=mem.route||[];
    const route=[...itinerary].sort((a,b)=>Number(owner[b]==='C')-Number(owner[a]==='C'));
    const lamps=[[12,6,-8],[118,38,-4],[224,50,1],[330,34,6],[436,4,9]];
    const redCord='M-1 4Q270 100 549 6';
    paint(api,w,h,
      line(redCord,ink,8)+line(redCord,pink,4)+
      lamps.map(([x,y,d],j)=>group(`translate(${x+50} ${y+60}) rotate(${d})`,
        line('M0 -44V94',ink,5)+path('M-9 55L8 55 15 94 0 88 -13 96Z',pink)+
        path('M-35 -42H35V-31H-35ZM-31 43H31V53H-31Z',gold,ink,3)+
        dot(0,60,7,route.includes(row[j])?ice:gold))).join('')+
      path('M26 340L4 280 32 233 32 154 124 216 190 197 238 151 238 264 292 310 220 394 133 448Z',light,ink,6)+
      path('M43 182L99 228 47 243ZM184 222L228 176 216 247Z',pink)+
      path('M8 278L122 223 230 244 272 319 164 406 75 392Z',purple,ink,4)+
      path('M94 360L32 350 124 427 241 391 254 311 186 286Z',shadow)+
      path('M24 331L13 269 100 247 58 275 102 308Z',pink)+
      path('M17 287L57 275 52 297Z',gold,ink,3)+line('M39 281L43 293',ink,7)+
      path('M8 289L28 293 16 309Z',ink)+
      path('M176 382C302 258 408 424 519 117C591 364 457 469 228 400Z',light)+
      path('M221 381C296 288 461 397 522 193C534 361 430 437 221 381Z',pink)+
      path('M29 375L32 348 195 323 263 356 247 421 87 425Z',shadow,gold,3)+
      line('M53 367L3 377 46 382M66 396L20 413 58 414',ice,3)+
      star(321,205,12)+star(291,238,7)+star(527,185,10));
    lamps.forEach(([x,y,d],j)=>{
      const i=row[j],k=route.indexOf(i);
      site(i,x+5,y+23,91,79,'lamp',{...column,icon:34,size:16,style:tilt(d),on:()=>{
        if(plot){mem.route=k>=0?itinerary.filter(n=>n!==i):[...itinerary,i]}else select(i);
      },tip:plot?(k<0?'Add ':'Remove ')+api.long(i):undefined});
      if(k>=0)label(x+36,y+103,29,29,k+1,17,'knot');
    });
    hero(78,206,137,'pilot');
    label(50,352,99,27,abbr+' · '+origin,16,'metal');
    label(128,342,137,38,place,27,'target');
    label(64,383,139,26,nearby,17);gauge(88,407,103,10);
    koMark(182,374,81,37,'short');
    aid('heal',27,313,49,45,'tail');aid('dispel',213,294,49,45,'tail');
    button(5,428,104,43,plot?'Done':route.length?'Replot':'Plot',()=>{mem.plot=!plot},'routekey',plot?'Finish plotting':'Edit patrol route');
    if(route.length)button(115,429,145,43,'Fly › '+api.name(route[0]),()=>{
      select(route[0]);mem.route=itinerary.filter(i=>i!==route[0]);mem.plot=false;
    },'routekey fly','Fly to '+api.long(route[0]));
    else label(138,432,145,34,plot?'TAP LANTERNS':'NO STOPS',16,'metal');
    const pitch=Math.min(72,259/calls.length);
    calls.forEach((a,j)=>{
      const d=center(j,calls);
      act(a,283-8*d,300+pitch*d-23,232,48,'tail',{icon:29,size:20,style:tilt(-6+d)});
    });
    return {w,h};
  });

  study(42,['Inkling','Ink cloud',
    'A little deep-sea courier holds five sites in its coils. An ink cloud can quiet the crests and stretch your order bubbles into a wide current.',
    'Choose a pearl and tap Ink. Try the larger call bubbles, then tap a small pearl to surface at a different site.',
    'The smaller pearls still carry their names and colors. Compare how much of the arena remains visible at game size.'],api=>{
    const {mem,row,site,select,hero,label,aid,koMark,gauge,place,abbr,origin,nearby,calls,act,button}=api;
    const w=524,h=446,deep=!!mem.ink;
    const mouths=deep?[[8,199],[113,199],[218,199],[323,199],[428,199]]:
      [[6,142],[13,274],[216,317],[419,274],[426,142]];
    const tentacles=mouths.map(([x,y],j)=>{
      const xx=x+46,yy=y+(deep?23:45),d=(j-2);
      const curve=`M${262+d*34} 124C${265+d*46} ${deep?182:299} ${xx+d*22} ${yy+92} ${xx} ${yy}`;
      return line(curve,ink,42)+line(curve,plum,32)+line(curve,pink,15)+
        `<path d="${curve}" fill="none" stroke="${light}" stroke-width="6" stroke-dasharray="0 16"/>`;
    }).join('');
    paint(api,w,h,
      (deep?path('M52 219Q8 192 49 144T153 150C243 109 422 87 476 150Q523 221 485 270Q569 398 403 400C301 473 181 390 144 418Q-33 447 38 320Q2 253 52 219Z','#180632ec',purple,3):'')+
      tentacles+
      mirror(w, path('M243 134C113 225 20 95 95 49C159 13 191 95 142 107C101 118 90 83 116 72Q68 143 195 114Z',purple)+
        dot(42,90,11,'#75d7fb38',ice,2)+dot(30,51,6,teal,ice,2)+star(36,85,7))+
      path('M127 121Q151 7 260 9Q366 -8 397 121L366 186 159 186Z',pink,ink,6)+
      line('M183 48Q232 8 304 22',light,4)+
      mirror(w,dot(175,112,38,light)+dot(187,120,24,ink)+dot(195,106,7,'white')+line('M145 74L190 53',ink,7))+
      path('M111 151Q263 128 414 151L399 191 127 191Z',shadow,gold,3));
    hero(205,13,114,'diver');
    label(129,150,97,33,abbr+' · '+origin,16,'metal');
    label(211,150,102,32,place,23,'target');
    koMark(305,150,100,33,'short');
    label(11,8,133,24,nearby,17);gauge(22,33,111,11);
    aid('heal',79,80,48,51);aid('dispel',397,80,48,51);
    button(211,109,102,40,deep?'Surface':'Ink',()=>{mem.ink=!deep},'siphon',deep?'Lift the ink cloud':'Expand the call bubbles');
    mouths.forEach(([x,y],j)=>{
      const i=row[j];
      site(i,x,y,92,deep?46:89,'pearl'+(deep?' submerged':''),{
        vertical:!deep,icon:deep?0:37,size:16,on:()=>{select(i);mem.ink=false}
      });
    });
    const large=calls.length>3;
    const arcs=deep?(large?[calls.slice(0,2),calls.slice(2)]:[calls]):
      (large?[calls.slice(0,3),calls.slice(3)]:[calls]);
    arcs.forEach((list,k)=>list.forEach((a,j)=>{
      const width=Math.min(deep?252:148,(deep?471:300)/list.length);
      const y=deep?(large?261+k*82:279):(large?198+k*54:209);
      act(a,264+width*center(j,list)-width/2,y,width-5,deep?74:51,'bubble',{
        icon:deep?34:width>108?22:0,size:deep?23:18,style:tilt(center(j,list)*5)
      });
    }));
    return {w,h};
  });

  study(43,['Glasswing','Paired wings',
    'Five stained-glass spots make a butterfly. Its lower wings offer two legal command sets at once, one for the selected spot and one for the spot across from it.',
    'Choose an outer spot. Read the names on the two wings, then issue a call to the opposite site directly.',
    'The gold wing follows the active site. The center spot pairs with the next site to its right. Try a pair with different owners.'],api=>{
    const {row,idx,s,site,label,hero,aid,origin,abbr,nearby,gauge,koMark,act,place,code,name,tint}=api;
    const w=632,h=506,pair=row[idx===2?3:4-idx];
    const spots=[[26,61,-13],[156,134,-6],[265,37,0],[374,134,6],[504,61,13]];
    const wing=path('M311 248C253 112 7 -88 6 73C5 164 39 183 98 237C-1 332 27 446 107 432Q88 455 122 490C146 455 240 491 298 296Z',purple,ink,7)+
      path('M283 220C230 143 11 -48 19 70C17 158 75 227 211 230Z',plum,violet,3)+
      path('M284 262Q238 448 128 448L112 404Q28 424 55 329Q117 205 284 262Z',shadow,pink,3)+
      line('M38 64Q59 213 285 221M138 58Q123 180 278 219M96 235Q217 220 294 252M52 354Q208 383 292 260M129 445Q202 399 254 297',gold,3)+
      path('M67 172Q124 214 171 202Q99 215 67 172Z',teal,ice,3)+
      line('M304 173Q308 30 245 14Q195 -5 203 34Q212 52 219 31',ink,8)+
      line('M304 173Q308 30 245 14Q195 -5 203 34Q212 52 219 31',gold,3)+
      repeat(7,j=>dot(30+2*j*j,95+j*21,3+(j%3),light,bronze,1))+
      jewel(118,432,13,ice)+jewel(132,464,8,pink)+star(54,198,12)+star(27,223,6);
    paint(api,w,h, mirror(w,wing)+
      path('M267 150Q316 115 365 150L393 263 353 402 316 486 279 402 239 263Z',shadow,ink,5)+
      line('M268 228Q316 263 364 228M291 367L316 406 341 367',gold,4)+
      jewel(316,423,17,ice)+jewel(316,460,9,pink));
    spots.forEach(([x,y,d],j)=>site(row[j],x,y,102,81,'wing',{...column,style:tilt(d)}));
    hero(256,120,120,'imago');
    label(252,240,128,27,abbr+' · '+origin,17,'metal');
    label(248,266,136,24,nearby,17);gauge(260,294,112,11);
    koMark(265,317,102,42);
    aid('heal',213,406,53,52,'wing');aid('dispel',366,406,53,52,'wing');
    [s,pair].forEach((i,k)=>{
      const list=choices(i),x=k?484:148;
      label(x-99,224,198,36,(k?'↔ ':'★ ')+(k?name(i).toUpperCase():place)+'  ·  '+code(i),21,'wingname','--spot:'+tint(i));
      const bands=list.length>3?[list.slice(0,2),list.slice(2,4),list.slice(4)]:list.map(a=>[a]);
      const count=bands.filter(b=>b.length).length;
      bands.forEach((band,t)=>band.forEach((a,j)=>{
        const bw=band.length>1?91:151;
        const xx=x+(k?-1:1)*(t-1)*10;
        act(a,xx+center(j,band)*bw-bw/2,266+(3-count)*22+t*46,bw-3,43,'scalelet '+(k?'echo':'lead'),{
          i,icon:bw>100?23:0,size:18,tip:name(i)+' · '+sentence(a,i)
        });
      }));
    });
    return {w,h};
  });
})();
