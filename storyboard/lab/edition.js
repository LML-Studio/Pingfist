// Volume II / the print room. Type and paper carry information and input.
(()=>{
  'use strict';
  const punch=(ink,layer)=>'color:'+ink+';text-shadow:3px 3px 0 '+layer+',5px 5px 0 #160a26;';
  const caps=(n,i)=>'<strong>'+n(i)+'</strong>';

  study(70,['Late Edition','Live front page',
    'Five columns file reports for one headline. Swap the lead verb without losing the name printed in huge type.',
    'Pick a column, promote Help on the strip, then press the big headline to speak.',
    'Can you identify the destination before the illustration? The star marks the live headline.'],p=>{
    const {art,label,hero,aid,gauge,site,act,koMark,row,mem,s,place,origin,abbr,calls,nearby}=p;
    const lead=calls.includes(mem.lead)?mem.lead:calls[0];
    art(8,0,484,440,'','broadsheet');
    label(23,13,454,38,'THE '+abbr+' BUGLE',41,'mast');
    label(26,18,72,24,origin,16,'byline');
    koMark(388,8,96,47,'price');
    gauge(24,58,312,12);label(338,52,136,24,nearby,17,'byline');
    art(23,80,145,135,'','engraving');
    hero(29,76,133);
    ['heal','dispel'].forEach((a,j)=>aid(a,24+j*74,197,69,42,''));
    act(lead,175,80,299,159,'headline',{html:'<span>★ '+lead+' &nbsp; ↗</span><b>'+place+'!</b>',size:place.length>7?60:75});
    calls.forEach((a,k)=>{
      const w=450/calls.length;
      act(a,24+k*w,248,w-3,40,lead===a?'ink':'proof',{html:'<b>'+a+'</b>',on:()=>{mem.lead=a},tip:'Promote '+a+' to the headline'});
    });
    row.forEach((i,j)=>{
      site(i,24+91*j,301,86,108,'news',{html:p.sigil(i,43)+caps(p.name,i)+'<em>'+stateText[owner[i]]+'</em>',size:16});
    });
    return {w:500,h:440};
  });

  study(71,['Between Lines','Open parentheses',
    'Two parentheses frame the fight. Shorten the space between them for close play or open the sightline for a long view.',
    'Scroll over a location. Pull the gold name to the left to pinch the brackets, or click it. Choose a verb.',
    'Try game size. Do your eyes travel too far when the two sides separate?'],p=>{
    const {art,hero,aid,label,koMark,gauge,site,act,s,row,calls,origin,place,abbr,nearby}=p;
    const tight=p.mem.tight;
    art(0,0,628,412,'<svg viewBox="0 0 628 412"><g stroke="#19092c" fill="none" stroke-width="35"><path d="M225 34 Q68 208 225 377"/><path d="M403 34 Q560 208 403 377"/></g><g stroke="#fb3899" fill="none" stroke-width="15"><path d="M225 34 Q68 208 225 377"/><path d="M403 34 Q560 208 403 377"/></g><path d="M219 38 Q78 208 219 372 M409 38 Q550 208 409 372" stroke="#fff1cf" stroke-width="2" fill="none"/></svg>','',tight?'scale:.89 .95':'');
    hero(254,0,120);
    aid('heal',211,54,49,49);aid('dispel',368,54,49,49);
    koMark(265,101,98,40);
    row.forEach((i,j)=>site(i,(tight?[31,49,59,49,31]:[57,19,5,19,57])[j],53+j*63,145,53,'bracket',{size:19,icon:31}));
    calls.forEach((a,j)=>{
      const angle=calls.length===1?0:(j/(calls.length-1)-.5)*2.04;
      act(a,tight?467-41*Math.cos(angle):413+70*Math.cos(angle),179+65*(j-(calls.length-1)/2),143,56,'reply',{size:21,icon:32});
    });
    label(213,268,202,25,abbr+'  /  '+origin,16,'cutline');
    p.button(213,294,202,52,'<i>'+(tight?'‹':'›')+'</i>'+place+'<i>'+(tight?'›':'‹')+'</i>',()=>{p.mem.tight=!tight},'loupe','Adjust the gap between brackets',punch('#ffeb53','#761458'));
    gauge(223,351,182,13);label(214,371,200,30,nearby,20,'cutline');
    return {w:628,h:411};
  });

  study(72,['Admit One','Tear to send',
    'The destination prints into a numbered pass. Each ticket edge is an order. Tear the perforation by pulling right or click the stub.',
    'Select Camp, then pull the Help stub to the right. A short pull cancels.',
    'Is the extra travel useful when a crowded fight makes taps imprecise?'],p=>{
    const {art,label,hero,koMark,aid,gauge,row,site,calls,act,s,origin,abbr,place,nearby}=p;
    art(3,25,601,323,'','ticket');
    art(3,25,125,323,'','punches');
    label(12,41,108,31,abbr+' · '+pad(s+1),25,'serial');
    hero(4,76,124);koMark(16,204,99,54);
    aid('heal',13,281,50,48);aid('dispel',69,281,50,48);
    label(145,48,261,20,origin+'   /   '+p.side.toUpperCase(),17,'serial');
    label(138,66,276,74,place,place.length>7?50:63,'print');
    gauge(154,142,243,33);
    label(154,179,243,24,nearby,18,'serial');
    row.forEach((i,j)=>{
      const top=j<3;
      site(i,143+(top?j*91:(j-3)*137),212+(top?0:60),top?88:133,55,'station',{icon:0,size:16});
    });
    const dh=293/calls.length;
    calls.forEach((a,j)=>act(a,428,40+j*dh,164,dh-4,'tear',{html:p.icon(a,27)+'<b>'+a+'</b> <i>»</i>',tip:'Pull right or click · '+sentence(a,s)}));
    return {w:610,h:372};
  });

  study(73,['Loud Type','Letter shortcuts',
    'A graffiti alphabet doubles as a keyboard. Five oversized initials recruit the nearest free key from each name, even when two begin alike.',
    'Type the letter painted above a name. Press a number from 1 to 5 for a visible verb. Clicking works too.',
    'Change to Warsong and check if the shortcuts are easy to relearn in the next set.'],p=>{
    const {art,label,hero,koMark,aid,gauge,row,site,calls,act,origin,abbr,place,nearby}=p;
    const keys=new Set(['S']);
    const letters=row.map(i=>{
      const c=[...(p.name(i)+'ZXCVBNMLK').toUpperCase()].find(k=>/[A-Z]/.test(k)&&!keys.has(k));
      keys.add(c);return c;
    });
    art(9,41,536,323,'','spray');
    hero(190,7,175);
    koMark(318,6,108,68);
    label(9,22,174,39,abbr+' / '+origin,20,'subtitle');
    label(6,55,188,68,place,place.length>7?37:49,'shout',punch('#ffdf37','#e52987'));
    aid('heal',393,55,66,72);aid('dispel',466,65,65,72);
    label(20,123,164,33,nearby,20,'subtitle');gauge(17,158,177,15);
    row.forEach((i,j)=>site(i,8+j*107,183+[15,-8,9,-6,17][j],104,142,'alpha',{
      html:'<em>'+letters[j]+'</em><b>'+p.name(i)+'</b><small>'+p.code(i)+'</small>',size:17,style:'--turn:'+(j%2?5:-5)+'deg'}));
    const dw=531/calls.length;
    calls.forEach((a,j)=>act(a,12+dw*j,356,dw-5,56,'spraykey',{html:'<small>'+(j+1)+'</small>'+a,size:dw<114?16:23}));
    return {w:555,h:420};
  });

  study(74,['Cut & Paste','Transfer a verb',
    'Cut one verb into a transferable sticker. Paste it onto a destination, then press the stamped message when ready.',
    'Cut Help. Tap Camp to stick it there. Pick another site, then press the yellow Camp sticker.',
    'A clipped order remembers its address until sent or replaced. Change its control to check the safety catch.'],p=>{
    const {art,label,hero,koMark,aid,gauge,row,site,calls,act,mem,s,origin,abbr,place,nearby}=p;
    art(132,9,358,236,'','scrap');art(22,13,160,202,'','rip');
    hero(18,22,155);
    label(156,14,210,53,place,place.length>7?36:46,'ransom');
    label(178,78,151,25,abbr+' • '+origin,19,'glue');
    gauge(357,53,138,16);label(342,81,161,28,nearby,18,'paste');
    koMark(358,6,108,43);
    aid('heal',29,160,55,56);aid('dispel',95,155,55,56);
    const {verb,dest}=mem,cutting=verb&&dest==null,valid=dest!=null&&choices(dest).includes(verb);
    if(valid)act(verb,184,125,245,82,'copy',{i:dest,html:'<em>USE ↗</em><b>'+verb+'<br>'+p.name(dest)+'</b>',size:24,on:()=>{
      delete mem.dest;delete mem.verb;return p.send(verb,dest);
    }});
    else label(179,126,250,68,cutting?'PASTE '+verb.toUpperCase()+' ON A BASE':verb?'RE-CUT · CONTROL CHANGED':'CUT A VERB BELOW',20,'copy idle');
    const pos=[[5,256],[79,340],[180,226],[296,305],[366,216]];
    row.forEach((i,j)=>{
      const legal=choices(i).includes(verb),paste=cutting&&legal;
      site(i,...pos[j],137,68,'clipping'+(paste?' viable':'')+(i===dest&&valid?' sticky':''),{
        icon:33,size:17,style:'--turn:'+[-6,6,-4,-7,6][j]+'deg',
        on:()=>{if(paste)mem.dest=i;p.select(i)},
        tip:(paste?'Paste '+verb+' here · ':'')+p.long(i)+' · '+stateText[owner[i]]
      });
    });
    const dw=494/calls.length;
    calls.forEach((a,j)=>act(a,7+j*dw,428,dw-5,58,'cut',{html:'✂ '+a,size:dw<108?16:20,
      on:()=>{mem.verb=a;delete mem.dest},tip:'Cut '+a+' for a new message'}));
    return {w:510,h:498};
  });

  study(75,['Fan Fold','Accordion poster',
    'Lift one fold of a continuous print. The active pleat opens into a full-height menu while its neighbors turn edge on.',
    'Choose the last pleat. Press Mirror to bring its calls back under your other hand.',
    'Do you prefer the verbs moving with the objective, or staying at a fixed point?'],p=>{
    const {art,hero,label,aid,gauge,koMark,site,row,mem,s,calls,act,origin,abbr,place,nearby,button}=p;
    const seq=mem.mirror?row.slice().reverse():row;
    let x=4;
    const fold=j=>j%2?-1:1;
    seq.forEach((i,j)=>{
      const active=i===s,w=active?222:88;
      art(x,74,w,290,'','pleat '+(active?'open':''),'transform:skewY('+Math.atan(28*fold(j)/w)+'rad);--skin:'+p.tint(i));
      if(active){
        hero(x+53,0,116);
        aid('heal',x+5,56,44,46);aid('dispel',x+173,56,44,46);
        site(i,x+8,113,w-16,49,'spread',{icon:32,size:23});
        const dy=179/calls.length;
        calls.forEach((a,k)=>act(a,x+8,167+k*dy,206,dy-3,'fly',{icon:Math.min(dy-7,42),size:21}));
      }else{
        site(i,x+3,101,w-6,232,'closed',{html:p.sigil(i,52)+'<b>'+p.name(i)+'</b><small>'+p.code(i)+'</small>',size:24,style:'--lean:'+fold(j)*6+'deg'});
      }
      x+=w;
    });
    art(5,375,574,55,'','crease');label(12,380,160,41,abbr+' / '+origin,19);
    gauge(171,384,150,13);label(163,400,166,23,nearby,16);
    koMark(335,378,102,45);
    button(443,380,127,44,(mem.mirror?'←':'→')+' Mirror',()=>{mem.mirror=!mem.mirror},'mirror','Reverse the folds');
    return {w:583,h:435};
  });

  study(76,['Postmark','Delivery record',
    'Mark each destination with the number of calls made there. The stamp counts only complete orders. Removing a mark clears its tally.',
    'Ask for Help twice at Tower, then lift the numbered stamp by clicking it. A cancelled count leaves no mark.',
    'Would this stop duplicate calls or encourage you to look at old information?'],p=>{
    const {hero,koMark,art,label,gauge,aid,site,row,button,mem,place,calls,abbr,origin,nearby,act}=p;
    art(26,26,431,361,'','envelope');art(207,12,203,90,'','postlines');
    art(345,0,126,148,'','portraitStamp');
    hero(351,6,114);koMark(361,105,98,43);
    label(47,43,197,43,abbr+' EXPRESS',32,'airMail');label(42,97,230,20,'TO    /    '+origin,15,'address');
    label(39,122,237,66,place,place.length>7?45:58,'address hand');
    gauge(282,171,151,17);label(273,192,166,20,nearby,18,'address');
    aid('heal',282,100,54,56);aid('dispel',286,36,51,52);
    row.forEach((i,j)=>{
      const x=5+94*j,y=221+[7,-4,1,-8,4][j],count=mem['mark'+i]||0;
      site(i,x,y,91,98,'stampSlot',{html:p.sigil(i,40)+caps(p.name,i)+'<small>'+p.code(i)+'</small>',size:16,style:'rotate:'+(j%2?4:-3)+'deg'});
      if(count)button(x+23,y+98,50,43,String(count),()=>{mem['mark'+i]=0},'tally','Lift the stamp at '+p.name(i));
      else label(x+21,y+102,51,35,'○',29,'emptyMark');
    });
    const dx=476/calls.length;
    calls.forEach((a,j)=>act(a,5+j*dx,397,dx-6,62,'post',{icon:dx<115?0:27,size:19}));
    return {w:486,h:470};
  });

  study(77,['Split Ink','Plate separation',
    'Peel away one color of a screen print. Objective names stay in their slots as one side recedes. Tap a muted name to restore it.',
    'Isolate red. Check the lit locations, then touch the blue Tower to put the plates back together.',
    'The filter must never make a site look neutral or independent of its owner.'],p=>{
    const {art,hero,label,koMark,aid,gauge,site,row,select,button,mem,calls,origin,abbr,place,nearby,act}=p;
    const plate=mem.plate;
    art(0,39,328,335,'','plate redInk'+(plate==='A'?' ghost':''));
    art(119,9,336,350,'','plate blueInk'+(plate==='H'?' ghost':''));
    art(91,87,264,225,'','overprint');
    hero(144,56,162);koMark(249,48,89,49);
    label(109,205,237,51,place,place.length>7?38:49,'register');
    label(150,252,156,29,abbr+' · '+origin,17,'registerName');
    gauge(147,283,165,14);label(143,300,172,25,nearby,19,'registerName');
    aid('heal',92,135,50,49);aid('dispel',310,134,50,49);
    ['H','A'].forEach((k,j)=>button(j?269:46,j?2:45,140,45,(plate===k?'Show both':k==='H'?'Red only':'Blue only'),()=>{
      mem.plate=plate===k?null:k;
      if(mem.plate){const i=row.find(i=>owner[i]===k);if(i!==undefined)select(i)}
    },'layer '+(j?'bluePlate':'redPlate'),k==='H'?'Focus Horde objectives':'Focus Alliance objectives'));
    [[0,102],[1,234],[124,340],[345,242],[352,84]].forEach(([x,y],j)=>{
      const i=row[j],m=plate&&plate!==owner[i];
      site(i,x,y,j===2?195:99,78,'dots'+(m?' faint':''),{
        vertical:j!==2,html:p.sigil(i,32)+caps(p.name,i)+'<small>'+p.code(i)+'</small>',size:16,
        on:()=>{if(m)mem.plate=null;select(i)}});
    });
    const size=90;
    art(465,9,104,409,'','swatches');
    calls.forEach((a,j)=>{
      const h=392/calls.length;
      act(a,472,18+j*h,size,h-5,'inkpot',{vertical:true,icon:Math.min(55,h*.5),size:17});
    });
    return {w:575,h:426};
  });

  study(78,['Knockout','Living letterforms',
    'The fighter lives inside a giant O. The two tips of the K request aid. Press the number to announce the visible group size.',
    'Use 1 to 5 to pick a site, then change Pressure. Try the gold INC total or set your own count with the normal INC key.',
    'The count comes from your immediate surroundings, which might differ from the place you picked.'],p=>{
    const {hero,label,art,aid,koMark,gauge,button,row,site,abbr,origin,place,s,calls,act,nearby}=p;
    art(10,17,330,234,'<svg viewBox="0 0 330 234"><path d="M4 8H65V89L110 8H177L113 113L178 228H108L66 145V228H4Z" fill="#ffe336" stroke="#1d092d" stroke-width="7"/><ellipse cx="246" cy="118" rx="81" ry="108" fill="#fe3185" stroke="#1d092d" stroke-width="8"/></svg>','letterKO');
    hero(178,55,162);
    aid('heal',76,20,48,45);aid('dispel',57,205,48,44);
    koMark(344,95,125,94);
    label(349,46,112,42,abbr+' / '+origin,17,'cap');
    label(338,194,128,40,place,place.length>7?23:28,'cap');
    gauge(21,267,161,19);label(185,258,157,37,nearby,20,'cap');
    if(calls.includes('INC')){
      const n=(pressureSamples[pressure]||pressureSamples[0])[1];
      button(348,238,115,72,'<b>'+n+'</b> INC',()=>{extra=0;callCount(n);return true},'loud','Practice '+n+' incoming at '+p.long(s));
    }else label(348,237,111,45,p.side.toUpperCase(),18,'cap');
    row.forEach((i,j)=>site(i,6+92*j,317,89,106,'sound',{
      html:'<em>'+String(j+1)+'</em><b>'+p.name(i)+'</b><small>'+p.code(i)+'</small>',size:16,
      tip:'Select '+p.long(i)+' · '+stateText[owner[i]]+' · '+(j+1)}));
    const dx=459/calls.length;
    calls.forEach((a,j)=>act(a,6+j*dx,431,dx-3,56,'underline',{icon:0,size:19}));
    return {w:474,h:495};
  });

  study(79,['Back Patch','Reorder the seams',
    'The portrait is printed into a sleeveless jacket. Pull the gold zipper to move the selected patch directly into a different slot.',
    'Pick the last patch. Drag the zipper up, or click it once to promote the patch to the top.',
    'How quickly can you find an action when sites change order but the thumb rail stays put?'],p=>{
    const {hero,aid,art,label,koMark,gauge,site,calls,act,origin,place,abbr,nearby,row,mem,s,button}=p;
    const sorted=mem.file||row;
    const slot=sorted.indexOf(s);
    art(0,0,437,482,'<svg viewBox="0 0 437 482"><path d="M11 49L107 6L139 55L177 4L240 31L281 4L317 58L352 8L424 39Q379 134 430 165L419 455L305 463L252 448L214 460L13 465L4 155Q55 101 11 49Z" fill="#30164c" stroke="#160723" stroke-width="9"/><path d="M18 55L100 21L136 91L181 14L229 43L246 404L232 438L19 450L17 165Q67 102 18 55M259 443L270 25L284 16L317 79L353 19L410 43Q369 137 417 172L408 444Z" fill="none" stroke="#d09bde" stroke-dasharray="5 5" stroke-width="2"/><path d="M110 7L172 36L136 86Z M281 3L355 8L317 66Z" fill="#170822"/><path d="M240 25L244 454" stroke="#ff3787" stroke-width="19"/></svg>','jacket');
    art(232,44,18,385,'','teeth');
    hero(44,51,167);
    koMark(126,174,99,48);
    label(34,222,181,25,abbr+'  /  '+origin,17,'chapter');
    label(30,247,190,45,place,place.length>7?32:42,'booktitle');
    gauge(43,303,160,13);label(32,319,181,29,nearby,18,'chapter');
    aid('heal',33,356,76,54,'',{html:'✚ Heal',size:19});
    aid('dispel',113,356,91,54,'',{html:'✦ Dispel',size:18});
    button(217,50+slot*80,50,70,'<i></i><b>'+pad(slot+1)+'</b>',()=>{
      mem.file=[s,...sorted.filter(i=>i!==s)];
    },'zip','Drag to reorder or click to promote '+p.long(s));
    sorted.forEach((i,j)=>site(i,271,48+j*80,125,74,'tab',{icon:0,size:17,html:'<div>'+p.sigil(i,32)+'<small>'+p.code(i)+'</small></div>'+caps(p.name,i)}));
    const dx=421/calls.length;
    calls.forEach((a,j)=>act(a,8+dx*j,461,dx-3,52,'guild',{icon:dx>101?23:0,size:dx<90?16:20}));
    return {w:437,h:521};
  });

  study(80,['Out Loud','Live lettering',
    'Order words fan out from the mouth of a megaphone. Dial the announcement from a compact word to a full sentence without changing what the team receives.',
    'Choose Tower, then use the mouthpiece to expand the words. Try a complete call and switch back to shorthand.',
    'Try longer place names in Alterac. Which label mode would you leave on in combat?'],p=>{
    const {hero,art,koMark,label,gauge,aid,button,row,calls,act,site,s,abbr,place,origin,nearby,mem}=p;
    const long=mem.spell,wh=long?360:222;
    const mid=217;
    art(0,91,256,242,'<svg viewBox="0 0 256 242"><path d="M72 99L135 89L166 223L129 235Z" fill="#ffcc2d" stroke="#1c082b" stroke-width="7"/><path d="M31 67L112 69L227 10V203L108 139L31 142Z" fill="#fb3285" stroke="#180b2d" stroke-width="8"/><path d="M106 68V143L220 194V23Z" fill="#ffda38"/><ellipse cx="222" cy="107" rx="30" ry="95" fill="#32113e" stroke="#130622" stroke-width="8"/><ellipse cx="219" cy="107" rx="15" ry="62" fill="#ab2b87"/></svg>');
    hero(23,84,166);koMark(22,234,92,49);
    label(24,39,203,51,place,place.length>7?37:48,'cry');
    label(44,11,132,26,abbr+' · '+origin,18,'subcry');
    aid('heal',18,295,54,48);aid('dispel',78,301,51,48);
    button(159,283,104,61,long?'Shorten':'Expand',()=>{mem.spell=!long},'voice','Toggle full call text');
    gauge(32,361,195,15);label(27,380,202,29,nearby,19,'subcry');
    const dy=382/calls.length;
    calls.forEach((a,j)=>{
      const y=mid-191+j*dy,h=dy-9,offset=Math.abs((j+.5)/calls.length-.5);
      const t=sentence(a,s),x=261+offset*43;
      act(a,x,y,wh-offset*43,h,'word',{html:long?'<b>'+t+'</b>':p.icon(a,Math.min(57,h*.45))+'<b>'+a+'</b>',size:long?(t.length>29?18:23):32,style:'--tilt:'+((j+.5)/calls.length-.5)*11+'deg'});
    });
    const dx=(wh+249)/5;
    row.forEach((i,j)=>site(i,10+j*dx,426,dx-4,82,'echo',{icon:0,html:p.sigil(i,32)+caps(p.name,i)+'<small>'+p.code(i)+'</small>',size:16}));
    return {w:wh+268,h:518};
  });

  const live=selector=>document.querySelector('#hud '+selector);
  const preview=document.getElementById('hud');
  preview.addEventListener('wheel',e=>{
    if(!e.deltaY||!e.target.closest('.v71 .bracket')||live('#chooser'))return;
    e.preventDefault();
    const set=strip();
    pick(set[step(set.indexOf(selected),Math.sign(e.deltaY),set.length)]);
  },{passive:false});

  let pinch;
  preview.addEventListener('pointerdown',e=>{
    const el=e.target.closest('.v71 .loupe');
    if(!el||!e.isPrimary||e.button!==0)return;
    el.setPointerCapture(e.pointerId);
    pinch={el,pid:e.pointerId,start:e.clientX};
  });
  preview.addEventListener('pointermove',e=>{
    if(!pinch||pinch.pid!==e.pointerId)return;
    const dx=(e.clientX-pinch.start)/scale;
    pinch.el.style.scale=1+Math.max(-.14,Math.min(.14,dx/250));
  });
  for(const type of ['pointerup','pointercancel','lostpointercapture'])preview.addEventListener(type,e=>{
    if(!pinch||pinch.pid!==e.pointerId)return;
    const {el,start}=pinch;pinch=null;
    el.style.scale='';
    if(type==='pointerup'&&el.isConnected&&Math.abs(e.clientX-start)>10*scale){
      studyState.tight=e.clientX<start;refresh();
    }
  });
  let zip;
  preview.addEventListener('pointerdown',e=>{
    const el=e.target.closest('.v79 .zip');
    if(!el||e.button!==0||!e.isPrimary||live('#chooser'))return;
    el.setPointerCapture(e.pointerId);
    const sorted=studyState.file||strip();
    zip={el,pid:e.pointerId,sorted,start:e.clientY,from:sorted.indexOf(selected)};
  });
  preview.addEventListener('pointermove',e=>{
    if(!zip||e.pointerId!==zip.pid)return;
    const dy=(e.clientY-zip.start)/scale;
    if(Math.abs(dy)<6&&!zip.moved)return;
    zip.moved=true;
    zip.to=Math.min(4,Math.max(0,zip.from+Math.round(dy/80)));
    zip.el.style.translate='0 '+(zip.to-zip.from)*80+'px';
    preview.querySelectorAll('.v79 .tab').forEach((el,j)=>el.classList.toggle('drop',j===zip.to));
  });
  for(const type of ['pointerup','pointercancel','lostpointercapture'])preview.addEventListener(type,e=>{
    if(!zip||e.pointerId!==zip.pid)return;
    const {el,moved,sorted,from,to}=zip;zip=null;
    if(!moved||!el.isConnected)return;
    if(type==='pointerup'){
      const next=sorted.slice();
      next.splice(to,0,next.splice(from,1)[0]);studyState.file=next;
    }
    refresh();
  });
  // Capture on the stub. An aborted pull must not generate a synthetic order.
  let tear,blocked;
  preview.addEventListener('pointerdown',e=>{
    const el=e.target.closest('.v72 .tear');
    blocked=null;
    if(!el||e.button!==0||!e.isPrimary)return;
    el.setPointerCapture(e.pointerId);
    tear={el,start:e.clientX,y:e.clientY,id:e.pointerId,moved:false};
  });
  preview.addEventListener('pointermove',e=>{
    if(!tear||tear.id!==e.pointerId)return;
    const dx=(e.clientX-tear.start)/scale;
    if(Math.hypot(dx,(e.clientY-tear.y)/scale)>5)tear.moved=true;
    if(tear.moved){
      tear.el.classList.toggle('pulling',dx>=37);
      tear.el.style.translate=Math.max(0,Math.min(dx,44))+'px';
    }
  });
  preview.addEventListener('click',e=>{
    if(blocked&&e.target.closest('.tear')===blocked&&e.detail){e.stopPropagation();blocked=null}
  },true);
  function finish(e){
    if(!tear||tear.id!==e.pointerId)return;
    const {el,start,moved,y}=tear;
    tear=null;el.style.translate='';el.classList.remove('pulling');
    if(!moved)return;
    blocked=el;
    if(e.type==='pointerup'&&el.isConnected&&e.clientX-start>=37*scale&&Math.abs(y-e.clientY)<el.offsetHeight*scale)handle(el.dataset.do,e.shiftKey);
  }
  for(const event of ['pointerup','pointercancel','lostpointercapture'])preview.addEventListener(event,finish);
  document.addEventListener('keydown',e=>{
    if(gallery.open||live('#chooser')||e.repeat||e.ctrlKey||e.altKey||e.metaKey)return;
    if(id===77&&/^[1-5]$/.test(e.key))pick(strip()[+e.key-1]);
    if(id!==72)return;
    const key=e.key.toUpperCase();
    if(/^[1-5]$/.test(key))preview.querySelectorAll('.spraykey')[+key-1]?.click();
    else [...preview.querySelectorAll('.alpha')].find(el=>el.querySelector('em').textContent===key)?.click();
  });
})();
