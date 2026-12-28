// Five pocket prints. All paper, decals, scenery and racing marks are local vectors.
(()=>{
  'use strict';
  const ink='#150922', cream='#fff9e6', sun='#ffdf34', ice='#67eeff', rose='#ff388c';
  const names={stats:'PvP Stats',rep:'Reputation',chat:'Chat',settings:'Settings'};
  const svg=(w,h,body,cls='pfArt')=>'<svg class="'+cls+'" aria-hidden="true" viewBox="0 0 '+w+' '+h+'">'+body+'</svg>';
  const path=(d,fill,stroke='none',width=0)=>'<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-linejoin="round" stroke-width="'+width+'"/>';
  const spark=(x,y,r,c)=>'<g transform="translate('+x+' '+y+') scale('+r/10+')">'+path('M0-11Q1-1 9 0Q1 1 0 11Q-1 1-9 0Q-1-1 0-11',c)+'</g>';
  const app=(p,k,body,cls='',style='')=>p.btn(k,body,'Open '+names[k],cls,style);
  const split=p=>(p.allies+p.foes?100*p.allies/(p.allies+p.foes):50)+'%';
  const teams=p=>'<span>'+p.allies+' ALLIES</span><span>'+p.foes+' FOES</span>';
  const appLabel=(p,k)=>'<span>'+names[k]+(k==='chat'&&p.unread?' • '+Math.min(p.unread,99):'')+'</span>';

  phoneStudy(96,['Splash Page','Comic strip',
    'Rewind the speech balloon to catch recent allied calls. Flip again to see which side has more players nearby.',
    'Tap Rewind, step through the earlier calls and tap Count sides. Change Pressure, then return to Live.',
    'Does the time on an earlier call make it clear that you are reading a replay?'],
  {shell:'#ee286e',accent:sun,wall:cream,radius:35},p=>{
    const {btn,face,ico,ko,mem,allies,foes,lastFrom,latest,history}=p;
    const delta=allies-foes;
    const side=delta>0?(delta===1?'ally':'allies'):(delta===-1?'foe':'foes');
    const rewind=mem.replay||history.slice(0,-1).filter(m=>m.who!==p.me).slice(-2).reverse();
    const frame=(mem.frame||0)%(rewind.length+2);
    const counting=frame===rewind.length+1;
    const past=rewind[frame-1];
    const speaker=counting?p.me+' • NEARBY':past?past.who+' • '+past.at:lastFrom+' • LIVE';
    const bubble=counting?(delta?Math.abs(delta)+' more '+side+' nearby!':'Even numbers!'):past?.text??latest;
    const flip=counting?'LIVE ↻':frame===rewind.length?'COUNT SIDES ↻':frame?'‹ OLDER CALL':'‹ REWIND';
    const panel=svg(400,302,
      path('M0 0H400V302H0Z',rose)+
      path('M0 0H90L116 166L145 0H258L120 164L335 0H400V47L130 172L400 109V181L117 175L400 251V302H336L107 181L210 302H125L105 181L75 302H3L93 181L0 239V179L82 171L0 144V68L86 154Z',sun)+
      path('M0 36L98 148L0 75ZM156 221L311 302H249ZM172 140L372 0H400ZM0 254L50 222L0 281Z',ink)+
      path('M0 87L81 153L0 109ZM155 133L272 0H308Z',cream));
    const balloon=svg(196,162,
      path('M12 83Q-9 15 71 8C146-1 189 8 189 67Q199 142 82 135L34 154L48 131Q15 129 12 83Z',ink)+
      path('M7 76Q-3 8 71 6C141-1 187 8 185 65Q192 136 78 129L25 150L42 123Q9 116 7 76Z',counting?'#c5fff2':past?'#ffdf94':cream,ink,5));
    const burst=svg(191,154,path('M2 66L43 57L17 22L65 41L80 6L96 35L135 2L129 40L187 24L152 64L188 80L153 91L179 131L123 109L125 147L97 122L54 151L58 118L12 135L38 97L2 94L31 83Z',sun,ink,5));
    return '<div class="pfPanel">'+panel+'<div class="pfHero">'+face(217)+'</div>'+
      '<div class="pfLogo">PING<span>FIST!</span></div><div class="pfYou">'+p.me+' / '+p.short+'</div>'+
      btn(()=>{mem.frame=(frame+1)%(rewind.length+2);mem.replay=mem.frame?rewind:null},balloon+'<span class="pfSpeaker">'+speaker+'</span><span class="pfBubble">'+bubble+'</span><span class="pfFlip">'+flip+'</span>',
        counting?'Return to the live call':frame===rewind.length?'Compare nearby forces':'Rewind to an earlier allied call','pfTalk')+
      btn('ko',burst+'<span>K.O. <b>'+ko+'</b></span>','Add a K.O.','pfBurst')+'</div>'+
      '<div class="pfDuel"><div>'+teams(p)+'</div><span style="--split:'+split(p)+'"></span>'+
      '<i>'+ico('bolt',30)+'</i></div>'+
      ['chat','stats','rep','settings'].map((k,i)=>app(p,k,ico(k,46)+appLabel(p,k),'pfFrame',
        'left:'+(10+96*i)+'px;--paper:'+ [ice,sun,'#ff78ae','#98f1ad'][i])).join('');
  });

  // Flat backing silhouettes keep the kiss-cut outlines independent of the icons.
  const decals={
    chat:'M7 47Q-1 28 23 24Q24 5 49 13Q68-2 80 20Q107 18 101 43Q113 63 87 68L92 83L61 73Q29 84 22 70Q-1 69 7 47Z',
    stats:'M51 3L66 18L92 11L97 33L107 50L94 64L90 83L69 78L52 86L33 76L12 82L13 59L4 43L17 31L18 12L38 17Z',
    rep:'M54 10Q78-1 97 12Q117 37 85 56L77 72L54 86L33 73L25 58Q-8 37 8 13Q26-2 54 10Z',
    settings:'M10 65Q-3 45 17 27Q16 2 43 13Q63-7 75 14Q107 9 96 33Q117 49 93 68Q92 91 61 78Q39 95 30 76Q6 86 10 65Z'
  };
  function decal(k,c) {
    return svg(110,90,path(decals[k],cream,cream,12)+path(decals[k],c,ink,4)+
      path('M19 39L27 44L16 48ZM90 25L84 34L98 31Z',ink)+spark(30,23,8,cream)+spark(85,59,7,cream));
  }
  function flower() {
    const d='M75 12C98-9 114 12 111 30C143 22 153 51 134 69C163 89 141 113 121 110C124 141 95 151 78 131C59 155 33 142 35 114C5 120-6 89 17 72C-7 56 6 23 34 32C30 8 56-8 75 12Z';
    return svg(154,150,path(d,cream,cream,13)+path(d,sun,ink,4)+spark(30,65,10,cream)+spark(124,78,9,cream));
  }
  phoneStudy(97,['Peel Club','Sticker sheet',
    'Stick an objective to your portrait as a reminder. Your quick calls still follow the current selection.',
    'Tap the portrait to pin a site, then choose another one below. Tap the sticker again to peel it off.',
    'Can you tell the pinned reminder apart from the place your next call will name?'],
  {shell:'#b497fc',accent:'#acfced',wall:'linear-gradient(155deg,#5536a7,#291455 74%)',radius:58},p=>{
    const {btn,face,ico,ko,mem,target}=p;
    const pinned=mem.pin;
    const confetti=svg(400,532,
      spark(120,28,14,ice)+spark(141,39,7,rose)+spark(279,43,18,sun)+spark(307,194,14,sun)+
      spark(92,213,11,'#ffc7fc')+spark(42,188,18,sun)+spark(365,210,8,ice)+spark(106,358,15,ice)+
      spark(293,366,13,'#ff94e4')+spark(367,369,6,cream)+spark(72,514,12,sun)+
      path('M145 313Q88 341 108 361M249 293Q291 276 277 251M62 20Q39 11 20 32M324 334Q361 365 393 317','none','#bc9aef',3));
    const crown=svg(114,65,path('M17 55L5 13L36 26L53 4L73 26L106 10L92 55Z',cream,cream,10)+
      path('M17 55L5 13L36 26L53 4L73 26L106 10L92 55Z',sun,ink,4)+path('M11 26L42 41L55 18L71 41L100 25L92 53H17Z','#f69a22')+spark(55,38,11,cream));
    return '<div class="pfMesh">'+confetti+'</div>'+
      btn(()=>{mem.pin=pinned?null:target},'<span class="pfCrown">'+crown+'</span>'+
        '<span class="pfPhoto">'+face(143)+'</span><span class="pfCurl"></span>'+
        '<span class="pfRibbon"><small>'+(pinned?'PINNED • PEEL OFF':'TAP TO PIN')+'</small>'+(pinned||target)+'</span>',
        pinned?'Peel off the objective reminder':'Pin the current objective as a reminder',
        'pfPeel','--wrap:'+(pinned?sun:'#8cfce3'))+
      '<div class="pfBloom">'+flower()+'<span>K.O.</span><b>'+ko+'</b></div>'+
      [['chat',10,42,ice,-10],['stats',279,44,'#ff84c5',11],['rep',14,235,'#ff9d63',8],['settings',275,235,'#a1f9a4',-7]].map(([k,x,y,c,r])=>
        app(p,k,decal(k,c)+ico(k,43)+appLabel(p,k),'pfDecal','left:'+x+'px;top:'+y+'px;rotate:'+r+'deg')).join('')+
      '<div class="pfPatch"><div>'+teams(p)+'</div><span style="--split:'+split(p)+'"></span></div>';
  });

  phoneStudy(98,['Flypost','Torn gig poster',
    'A fluorescent pull tab turns the venue poster into a live call board. Four admission tickets stay within reach.',
    'Drag the strip up or tap it to reveal the call. Trigger an allied call, then drag down to restore the poster.',
    'Is a permanent call board worth giving up most of the poster?'],
  {shell:'#f26a39',accent:'#cdff39',wall:'#1d1820',radius:28},p=>{
    const {btn,face,ico,ko,mem,latest,lastFrom}=p;
    const torn=svg(320,218,path('M0 3L20 5L49 0L60 5L83 4L87 8L111 3L150 5L162 1L169 4L181 0L198 4L201 1L228 5L260 1L292 4L320 1V206L310 202L295 212L283 207L260 214L246 208L219 212L203 205L174 214L167 209L157 217L134 210L106 215L94 211L87 217L52 209L47 213L21 207L0 211Z','#ff5387')+
      path('M320 140L221 157L320 122ZM320 160L247 167L320 150ZM320 197L220 178L320 183Z',ink));
    const strip=svg(81,532,path('M1 0H80L73 16L76 45L69 74L76 102L71 112L78 126L72 143L80 186L71 194L80 220L72 241L76 261L70 273L80 304L73 331L76 350L72 365L77 380L71 389L76 400L72 427L79 475L74 495L80 516L75 532H1Z','#caff44')+
      path('M15 49L36 20L58 49H46V74H26V49Z',ink)+
      path('M16 449H56M16 456H56M16 465H56M16 469H56M16 482H56M16 489H56M16 492H56M16 502H56M16 510H56','none',ink,3));
    return '<div class="pfBill'+(mem.torn?' pfPulled':'')+'">'+torn+'<span class="pfVenue">'+p.short+'</span>'+
      '<span class="pfPrint">'+face(mem.torn?103:211)+'</span>'+
      (mem.torn?'<div class="pfDispatch"><span>'+lastFrom+'</span><b>'+latest+'</b></div>':
        '<span class="pfVenueName">'+p.bg+'</span>')+
      '<span class="pfStamp">'+ko+' K.O.</span></div>'+
      btn(()=>{mem.torn=!mem.torn},strip+'<span>'+(mem.torn?'BACK TO POSTER':'PULL FOR CALLS')+'</span>',
        mem.torn?'Fold call board':'Unfold call board','pfPull')+
      '<div class="pfProof"><div>'+teams(p)+'</div><span style="--split:'+split(p)+'"></span></div>'+
      ['stats','rep','chat','settings'].map((k,i)=>app(p,k,ico(k,28)+(k==='stats'?'<span>PvP STATS</span>':appLabel(p,k))+'<b>0'+(i+1)+' ↗</b>','pfPass',
        'top:'+(302+57*i)+'px;--torn:'+['#ff8245','#fff3d1','#caff44','#aaa1ff'][i]+';rotate:'+[-1,1,-.7,.6][i]+'deg')).join('');
  });

  // Diamond slabs share the same vanishing angles, including the narrow bridges.
  function island([top,left,right]) {
    return svg(146,85,path('M2 35L73 1L144 35V50L73 84L2 50Z',ink,ink,3)+
      path('M3 35L73 2L143 35L73 68Z',top)+path('M3 38L72 71V82L3 49Z',left)+
      path('M74 71L143 38V49L74 82Z',right)+
      path('M13 35L73 7L133 35L73 63Z','none','#fff9e6a3',2)+
      path('M16 48L38 58M52 66L67 73M89 67L106 59','none','#fff9e66b',2)+
      spark(25,32,5,cream)+spark(114,35,6,cream));
  }
  const crystal={
    stats:['#ffe477','#d57924','#92421f'],rep:['#a2ffa0','#43be91','#176b7b'],
    chat:['#ff92d7','#d045a2','#842878'],settings:['#c1acff','#9361d2','#523dac']
  };
  function archipelago() {
    const bridge='M63 193L200 93L337 193L200 341Z';
    const cloud='M0 0Q8-18 26-12C33-49 88-46 90-15Q113-28 126 0H104L94 7H19L26 0Z';
    const tower='M0 40L13 47L26 40V7L13 0L0 7Z';
    const cliff=(x,y,s)=>'<g transform="translate('+x+' '+y+') scale('+s+')">'+
      path(tower,'#8060b1')+path('M13 47L26 40V7L13 14Z','#573778')+
      path('M0 7L13 0L26 7L13 14Z','#e8abe6')+'</g>';
    return svg(400,532,
      '<circle cx="321" cy="68" r="41" fill="#fff0b3"/>'+
      path('M5 51H105L79 56H5ZM270 48H364L324 51H270Z','#fff3f4ab')+
      '<g transform="translate(-21 95)">'+path(cloud,'#e3b5fe')+'</g>'+
      '<g transform="translate(294 104)">'+path(cloud,'#f2b9ee')+'</g>'+
      [cliff(-24,136,2.55),cliff(20,148,1.23),cliff(338,138,2.1),cliff(383,110,3),
        cliff(-12,283,2.33),cliff(33,308,1.43),cliff(309,317,1.8),cliff(355,295,2.32)].join('')+
      '<g transform="translate(-20 380) scale(1.65)">'+path(cloud,'#5a448b')+'</g>'+
      '<g transform="translate(228 372) scale(1.95)">'+path(cloud,'#553f80')+'</g>'+
      path('M0 372L57 379L110 350L206 374L242 369L293 385L380 365L400 378V532H0Z','#3a2b67')+
      path(bridge,'none',ink,15)+path(bridge,'none','#af93d8',10)+
      '<g stroke-dasharray="2 6">'+path(bridge,'none','#5b4284',10)+'</g>'+
      spark(54,35,9,cream)+spark(73,18,4,sun)+spark(259,44,9,cream)+spark(52,285,7,sun)+
      spark(116,135,9,cream)+spark(268,270,8,cream)+spark(359,274,7,sun)+spark(26,404,10,ice));
  }
  phoneStudy(99,['Pocket Isles','Floating city',
    'Four islands orbit your portrait. The gold landing previews whichever app you bring to the front.',
    'Tap Rotate until Chat reaches the landing. Trigger an allied call and read its preview before opening Chat.',
    'Is the preview useful enough to justify moving the apps?'],
  {shell:'#8d6ee8',accent:'#86ffda',wall:'linear-gradient(#53419d,#ffaec6 38%,#8b69c2 63%,#38285e 78%)',radius:50},p=>{
    const {btn,face,ico,ko,mem}=p;
    const order=['rep','settings','stats','chat'];
    const turn=mem.turn||0;
    const glance={
      stats:p.stat('wins')+' wins in '+p.stat('played')+' matches • '+p.stat('win'),
      rep:p.bg+' • '+p.stat('standing'),
      chat:p.lastFrom+' • '+p.latest,
      settings:p.volume===undefined?'Edit quick messages':'Notification volume • '+p.volume+'%'
    };
    return archipelago()+
      '<div class="pfPlaza">'+island([ice,'#328bd6','#15569c'])+'</div>'+
      btn(()=>{mem.turn=(turn+1)%4},face(101)+'<span>↻ ROTATE</span>','Rotate islands clockwise','pfSpin')+
      '<span class="pfGem">'+ko+' K.O.</span>'+
      [[128,6],[257,143],[31,277],[0,143]].map(([x,y],i)=>{
        const k=order[(i+4-turn)%4];
        const preview=i===2?'<small>'+glance[k]+'</small>':'';
        return app(p,k,island(crystal[k])+ico(k,40)+appLabel(p,k)+preview,'pfIsle'+(i===2?' pfFront':''),
          'left:'+x+'px;top:'+y+'px');
      }).join('')+
      '<div class="pfQuay"><div>'+teams(p)+'</div>'+p.meter(324,21)+'</div>';
  });

  function lanes() {
    const stroke='M-30 79C85 80 246-61 389 41C495 117 358 210 232 211C84 210 19 240-18 287';
    return svg(400,532,path('M169 0H400V187L274 216H46Z','#4b37eb')+
      path(stroke,'none',ink,85)+path(stroke,'none','#694cff',74)+
      [0,1,2,3,4].map(i=>'<g transform="translate(0 '+(i*12-24)+')">'+path(stroke,'none','#faf4ffac',2)+'</g>').join('')+
      path('M0 87L157 62L38 256H0Z',ink)+
      path('M209 33L342 4L281 32L371 19L246 62L275 40Z','#d9ff33')+
      path('M-1 355L58 306L32 317L203 177L146 297L395 165L400 198L397 257L0 430Z',ink)+
      path('M365 255H400V532H0V487L177 407Z','#362aae'));
  }
  phoneStudy(100,['Final Lap','Race bib',
    'The lime strip counts down to your next K.O. goal. Each filled mark brings you closer to the finish line.',
    'Tap the strip to change the distance. Add K.O.s until you see Finish, then tap +5 for another lap.',
    'Can you still read pressure at a glance when the finish line is one K.O. away?'],
  {shell:'#5848ff',accent:'#d9ff33',wall:ink,radius:41},p=>{
    const {btn,face,ico,ko,mem}=p;
    const start=mem.start??0;
    const distance=mem.distance||5;
    const end=Math.min(999,start+distance);
    const done=ko>=end;
    const next=done?5:end===999?5:distance===5?10:distance===10?20:5;
    const remaining=end-ko;
    const gap=done?'+'+Math.min(5,999-ko)+' ↻':remaining+' K.O.'+(remaining===1?'':'s')+' LEFT';
    const marks=Array.from({length:end-start},(_,i)=>'<i'+(ko>start+i?' class="pfRun"':'')+'></i>').join('');
    const strip='<span>'+(done?'FINISH':'GOAL '+end)+'</span><div>'+marks+'</div><b>'+(ko===999?'999 K.O.':gap)+'</b>';
    return lanes()+
      '<div class="pfSport"><i></i> PINGFIST <span>/ '+p.short+'</span></div>'+
      '<div class="pfRunner">'+face(207)+'</div>'+
      '<div class="pfScore"><span>K.O.</span><b style="font-size:'+(ko>99?109:ko>9?141:161)+'px">'+ko+'</b></div>'+
      (ko===999||start>=994?'<div class="pfLap">'+strip+'</div>':
        btn(()=>{if(done)mem.start=ko;mem.distance=next},strip,
          done?'Start a new lap to '+Math.min(999,ko+5)+' K.O.s':gap+'. Change goal to '+Math.min(999,start+next)+' K.O.s','pfLap'))+
      '<div class="pfHeat"><div>'+teams(p)+'</div><span style="--split:'+split(p)+'"></span></div>'+
      ['stats','rep','chat','settings'].map((k,i)=>app(p,k,ico(k,34)+appLabel(p,k),'pfLane',
        'left:'+((i%2)*186+(i<2?22:10))+'px;top:'+(i<2?383:452)+'px')).join('');
  });
})();
