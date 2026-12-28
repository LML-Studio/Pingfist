// Five enchanted objects. Each scene is drawn in the local coordinates of its phone.
(() => {
'use strict';
const ink='#160e2a', ivory='#fff6dd', gold='#ffda85', ice='#68f0ff', pink='#ff579b';
const repeat=(count,fn)=>Array.from({length:count},(_,i)=>fn(i)).join('');
const at=(x,y,w,h)=>'left:'+x+'px;top:'+y+'px;width:'+w+'px;height:'+h+'px;';
const box=(cls,x,y,w,h,inside)=>'<div class="'+cls+'" style="'+at(x,y,w,h)+'">'+inside+'</div>';
const svg=(w,h,inside,cls='')=>'<svg class="gj-art '+cls+'" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'" fill="none" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true">'+inside+'</svg>';
const shape=(d,fill,edge='none',size=1)=>'<path d="'+d+'" fill="'+fill+'" stroke="'+edge+'" stroke-width="'+size+'"/>';
const line=(d,edge,size=1)=>shape(d,'none',edge,size);
const dot=(x,y,r,fill,edge='none',size=1)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+fill+'" stroke="'+edge+'" stroke-width="'+size+'"/>';
const group=(inside,transform,cls='')=>'<g transform="'+transform+'" class="'+cls+'">'+inside+'</g>';
const place=(inside,x,y,scale=1,angle=0,cls='')=>group(inside,'translate('+x+' '+y+') rotate('+angle+') scale('+scale+')',cls);
const mirror=(width,one)=>one+group(one,'translate('+width+' 0) scale(-1 1)');
const glint=(x,y,r,c=ivory)=>place(shape('M0 -10 Q1 -1 8 0 Q1 1 0 10 Q-1 1 -8 0 Q-1 -1 0 -10Z',c),x,y,r/10);
const wheel=(n,x,y,fn,span=360,start=0)=>repeat(n,i=>place(fn(i),x,y,1,start+i*span/n));
const caption={stats:'PvP Stats',rep:'Rep',chat:'Chat',settings:'Settings'};
const apps=(p,cls,layout,draw)=>layout.map(([key,x,y,w,h],i)=>
  p.btn(key,draw(key,i),'Open '+(key==='rep'?'reputation':caption[key]),cls+' gj-'+key,at(x,y,w,h))).join('');
const scene=(cls,inside)=>'<div class="gj-home '+cls+'">'+inside+'</div>';
const balance=p=>p.allies/(p.allies+p.foes);
const tally=p=>'<b>'+p.allies+' ALLIES</b><b>'+p.foes+' FOES</b>';
const roundFace=(p,w)=>'<span class="gj-face">'+p.face(w)+'</span>';
const callText=p=>p.latest||'No calls yet';

// 86. A sixteen-petal rose window, with hinged side panels and four lancets.
function windowGlass(turned,fraction){
  const fuchsia=['#ae2264','#f94c8c','#822d80','#f78191'];
  const jade=['#136a89','#4fcdcf','#305998','#9aefd6'];
  const a=turned?jade:fuchsia,b=turned?fuchsia:jade;
  const vine=shape('M0 0H95Q69 17 53 60Q6 62 0 116Z',b[0],ink,4)
    +shape('M0 14Q34 13 36 55Q10 42 0 14M37 54Q37 15 70 7Q46 25 37 54',b[1],ink,3)
    +line('M0 72Q19 47 36 55M37 55Q20 31 20 0',gold,1.4)
    +dot(37,55,8,a[1],ink,3)+dot(37,55,4,ivory)
    +shape('M8 232Q53 214 55 177Q61 219 8 232M8 241Q55 239 88 192Q96 231 8 241',b[1],ink,4)
    +shape('M16 248Q58 238 74 248T125 244Q68 288 16 248',b[0],ink,3)
    +line('M0 247Q34 243 86 216M0 247Q59 262 97 256',gold,1.4)
    +dot(14,245,7,a[1],gold,2)+glint(35,208,10);
  const petal=i=>{
    const tint=i<Math.round(16*fraction)?(i%2?a:b):['#25203d','#3e3556','#2c1d46','#736287'];
    return shape('M0 -56Q-43 -101 0 -132Q43 -101 0 -56',tint[0],ink,4)
      +shape('M0 -72Q-31 -107 0 -126Q31 -107 0 -72Z',tint[1],gold,1.4)
      +shape('M0 -75L-12 -102L0 -118L12 -102Z',tint[2],ink,2)
      +shape('M0 -78L0 -117L11 -102Z',tint[3])
      +dot(0,-66,4.5,gold,ink,2)+glint(0,-103,5);
  };
  return svg(400,532,
    mirror(400,vine)+dot(200,124,140,'#35246f',ink,6)+dot(200,124,136,'none',gold,2)
    +wheel(16,200,124,petal)+dot(200,124,62,ink,gold,3)
    +wheel(32,200,124,()=>dot(0,-130,2.5,gold),360,5.625)
    +mirror(400,line('M6 0V268L20 282H124M12 0V261L27 276H102M7 341V516L17 526H196',gold,1.8)
      +shape('M9 127Q9 87 54 68Q99 87 99 127V164L54 190L9 164Z','#201435',gold,2)
      +shape('M14 125Q14 91 54 74Q94 91 94 125V161L54 184L14 161Z',b[0]+'42','#b18e68')
      +glint(54,86,9,gold)+glint(54,169,7,gold))
    +line('M0 333H400M0 341H400',gold,1.5)
    +repeat(5,i=>glint(9+95.5*i,337,8,gold))+glint(200,526,11,gold),'gj-glass');
}
function lancet(i){
  const [shadow,light]=[['#123e81','#4aded9'],['#78104f','#ff658f'],['#6d2e9a','#e193f9'],['#a34933','#ffcd65']][i];
  return svg(90,169,shape('M2 164V64Q2 27 45 2Q88 27 88 64V164Z',shadow,gold,2)
    +mirror(90,shape('M45 4Q2 29 3 71V114L18 96L13 58Z',light,ink,3)
      +shape('M10 63Q12 37 45 15L36 36Z',shadow,ink,2)
      +line('M8 110V64Q8 44 45 10',ivory,1.2)
      +shape('M4 158V136L39 158Z',light,ink,2))
    +shape('M45 33L75 55V88L45 110L15 88V55Z',ink,gold,1.4)
    +shape('M2 106Q45 92 88 106V138Q45 150 2 138Z',ink,gold,1.6)
    +glint(45,24,7,ivory)+glint(45,153,6,gold));
}
phoneStudy(86,['Roseglass','Stained glass','The rose window is a sixteen-petal gauge. Turn it from wins to faction progress. Colored petals show the fraction of a full window.','Turn the glass. Compare lit petals with the two numbers beside the portrait. Switch battlegrounds to compare factions.','Can you read both side panes quickly enough to keep the window closed between fights?'],
  {shell:'#562780',accent:'#ffda85',wall:'linear-gradient(145deg,#452272,#261348 55%,#190e2c)',radius:42},p=>{
    const turned=!!p.mem.turned;
    const pane=(x,val,text)=>box('gj-pane',x,92,86,71,'<b>'+val+'</b>'+text);
    const row=repeat(12,i=>place(shape('M0 0L8 -10L16 0L8 10Z',i<Math.round(balance(p)*12)?ice:pink,ink,1.5)
      +shape('M0 0L8 -10V0Z','#ffffff80'),i*16,11));
    return scene(turned?'gj-turned':'',windowGlass(turned,turned?p.repPoints/12000:.72)
      +pane(11,turned?p.repPoints:p.stat('win'),turned?'POINTS':'WIN RATE')
      +pane(303,turned?12000-p.repPoints:p.stat('wins'),turned?'TO GO':'WINS')
      +p.btn(()=>{p.mem.turned=!turned},roundFace(p,112)
        +'<span class="gj-turn">TURN GLASS</span>','Turn the glass to show '+(turned?'win rate and wins':'reputation points earned and remaining'),'gj-rose',at(116,63,168,206))
      +box('gj-frag',130,194,140,41,p.ico('star',24)+'<b>'+p.ko+'</b> K.O.')
      +p.btn('pressure',tally(p)+svg(192,22,row),'Cycle nearby pressure','gj-diamonds',at(9,285,382,42))
      +apps(p,'gj-window',[['stats',12,346,90,169],['chat',107,346,90,169],['rep',202,346,90,169],['settings',297,346,90,169]],
        (key,i)=>lancet(i)+'<span>'+p.ico(key,36)+'</span><b>'+caption[key]+'</b>'));
});

// 87. The app lanterns hang from two strings above a canal at dusk.
function pagoda(levels){
  const roof=shape('M-26 1Q-12 -2 0 -14Q12 -2 26 1L18 5H-18Z','#261849')
    +line('M-26 1Q-9 2 0 -11Q9 2 26 1','#9c4770',1.3);
  return shape('M-13 0H13L18 116H-18Z','#271345')+line('M0 0V-28','#2c1949',2)
    +repeat(levels,j=>place(roof+repeat(4,i=>shape('M'+(i*6-10)+' 7h3v5h-3Z',(i+j)%3?'#ffd583':'#b25386')),0,j*19,.86+j*.16));
}
function canal(){
  const lights=repeat(28,i=>{
    const x=7+(i*73)%391,y=54+(i*111)%289;
    return place(shape('M-5 -7H5L4 5L0 9L-4 5Z','#ff985a')+dot(0,1,3,'#fff1a7')+line('M-4 -6H4','#ffdb7f',2),x,y,.25+(i*7%9)/12,(x%23)-12);
  });
  const hills=shape('M0 299L70 236L86 260L145 224L182 270L217 236L239 261L286 204L307 238L341 193L400 228V410H0Z','#822459')
    +shape('M0 302L39 250L89 299L120 273L184 325L306 265L366 289L400 248V410H0Z','#56184f');
  const bridge=shape('M0 361Q200 314 400 361V406H307Q200 322 93 406H0Z','#1a1034')
    +line('M0 344Q200 297 400 344M0 360Q200 313 400 360','#ff9261',3)
    +repeat(17,i=>line('M'+(i*25)+' '+(314+((i-8)**2)*.36)+'v25','#1c1032',5)+dot(i*25,314+((i-8)**2)*.36,2.5,gold));
  return svg(400,532,hills
    +dot(200,153,82,'#ffb87236')+dot(200,153,75,'#ffd580')+dot(200,153,71,'#ffedb7')
    +mirror(400,shape('M0 166Q8 146 30 153Q55 117 77 151Q100 146 107 165H151Q146 176 129 176H0Z','#d56a89')
      +line('M0 182H144M58 190H128','#ffce97',2))
    +lights+place(pagoda(3),114,278,.8)+place(pagoda(4),282,254,.95)
    +place(pagoda(2),152,317,.57)+place(pagoda(2),22,314,1.4)+place(pagoda(3),368,309,1.4)
    +bridge+shape('M0 404H400V532H0Z','#341444')
    +repeat(52,i=>line('M'+((i*59)%391)+' '+(406+(i*17)%126)+'h'+(7+i%24),['#df5784','#fd9d61','#873380','#482755'][i%4],1.4))
    +mirror(400,line('M0 40Q110 93 200 57M57 60V245M0 185Q48 236 101 212','#260f31',3)
      +repeat(6,i=>dot(18+i*16,48+i*6.6-i*i*.6,2,gold)))+glint(143,75,8)+glint(277,94,8));
}
function lantern(i){
  const [shade,mid,lit]=[['#9f0c45','#ff555c','#ffd269'],['#13478e','#2caec6','#a7fce8'],['#9e440e','#ff9942','#fff295'],['#7a2575','#c560ce','#ffd3fe']][i];
  const rib=mirror(104,shape('M52 12Q20 12 12 34Q-3 70 12 109Q21 128 52 128Z',shade,ink,2)
    +shape('M52 15Q29 14 20 37Q7 70 20 107Q29 126 52 124Z',mid)
    +shape('M52 17Q27 14 28 71T52 124Z',lit)
    +line('M34 18Q12 67 34 122M20 32Q5 75 22 109','#ffefbd70',1.5));
  const bands=repeat(9,j=>line('M10 '+(35+j*9)+'q42 '+(j-4)*2+' 84 0','#6310383d',1.5));
  const cap=shape('M29 6Q52 0 75 6V15H29Z',ink,gold,1.5)+line('M36 10H68',mid,3);
  return svg(104,155,line('M52 0V16M52 120V152M47 140V151M57 140V151',gold,2)+rib+bands+cap
    +group(cap,'translate(104 140) rotate(180)')+dot(52,138,4,mid,gold,1.5)
    +dot(52,56,24,ink,ivory,1.4)+shape('M5 81Q52 75 99 81V107Q52 113 5 107Z',ink,gold,1.5));
}
phoneStudy(87,['Wicklight','Lantern festival','Four app lanterns light the canal. Each teammate has a berth for their latest call. Your replies never replace it.','Ring the bell twice. Watch each sender update in place. Reply with Heal, return Home and tap a lantern on the water to find its call.','Does the preview carry enough of the message to justify a second way into Chat?'],
  {shell:'#b63271',accent:'#ffc36e',wall:'linear-gradient(#211046 0%,#762974 23%,#fb6882 47%,#ffbf6a 61%,#25153b 80%)',radius:48},p=>{
    const beads=repeat(15,i=>dot(8+i*12,9+Math.sin(Math.PI*i/14)*9,4.8,i<Math.round(15*balance(p))?ice:pink,ink,1.5));
    const bell=svg(54,59,line('M27 1V13',gold,3)+dot(27,46,6,gold,ink,3)
      +shape('M7 43Q15 35 13 26A14 14 0 0 1 41 26Q39 35 47 43Z','#ffbd4e',ink,3)
      +shape('M18 33Q16 18 25 17L21 33Z',ivory)+line('M10 41H44M4 19L1 11M50 19L53 11',ivory,3));
    return scene('',canal()
      +p.btn('pressure',tally(p)+svg(184,27,line('M7 9Q92 27 177 9',ink,3)+beads),'Cycle nearby pressure','gj-cord',at(18,6,364,42))
      +box('gj-moon',139,92,122,122,roundFace(p,114))
      +p.btn('ko','<b>'+p.ko+'</b> K.O.','Add a K.O.','gj-seal',at(143,205,114,43))
      +p.btn('ally',bell+'<b>RING BELL</b>','Ring for an incoming ally call','gj-bell',at(134,254,132,87))
      +apps(p,'gj-lantern',[['chat',8,65,104,155],['stats',288,65,104,155],['rep',8,226,104,155],['settings',288,226,104,155]],
        (key,i)=>'<span class="gj-hanging">'+lantern(i)+'<span>'+p.ico(key,32)+'</span><b>'+caption[key]+'</b></span>')
      +['Sable','Lyra'].map((who,i)=>{const m=p.history.findLast(item=>item.who===who);return !m?box('gj-river',14+185*i,393,181,127,'<b>'+who+'</b><em>No recent call</em>'):p.btn('recall|'+(p.history.length-1-p.history.indexOf(m)),'<span>'+p.ico('chat',22)+'</span><b>'+m.who+' · '+m.at+'</b><em>'+m.text+'</em>','Find call from '+m.who,'gj-river',at(14+185*i,393,181,127))}).join(''));
});

// 88. A sky chart can keep one moment for a live comparison.
function nightSky(marked){
  const pinetree=shape('M0 0L-8 20L-5 19L-13 33L-8 31L-18 49H18L8 31L13 33L5 19L8 20Z','#12112e');
  const stars=repeat(172,i=>{
    const x=(67*i+49*i*i)%397,y=83+(41*i+11*i*i)%307;
    return i%11?dot(x,y,i%3*.42+.38,i%4?'#d9deffc9':gold):glint(x,y,3+i%6);
  });
  const chart=dot(200,242,157,'none','#d3e2ff4e')+dot(200,242,149,'none','#c1cbff30')
    +wheel(72,200,242,i=>line(i%3?'M0 -156v5':'M0 -156v11','#ffe5b660',1.1))
    +line('M0 234Q173 102 400 215M0 312Q200 181 400 314M19 87L346 396M358 85L60 396','#9cb6ee47')
    +shape('M74 240L151 135L203 199L337 155L266 281L170 248L120 316Z','#629dfb1e',ivory,1.5)
    +line('M151 135L337 155L203 199L266 281M74 240L203 199L170 248L120 316L266 281',gold,1.7)
    +[ [120,316],[203,199],[170,248] ].map(([x,y])=>glint(x,y,12,gold)+dot(x,y,3,ivory)).join('');
  const observatory=shape('M2 96V55Q8 14 48 14T94 55V96Z','#18143a')
    +shape('M6 51Q15 15 49 15Q29 31 31 51Z','#372668')+line('M4 55H93M11 61H88','#6f64b0',3)
    +place(shape('M-3 -5H65V7H-3Z','#241841',ink,2)+shape('M44 -10H68V12H44Z','#3a2463',ink,2)
      +line('M64 -9V11M48 -9V11',gold,2),67,37,1,-34)
    +repeat(4,i=>shape('M'+(15+i*19)+' 76v-7a4 4 0 0 1 8 0v7Z',i%3?'#ffbe65':'#594c9a'));
  return svg(400,532,stars+chart
    +line('M10 122Q83 126 118 100','#cabdff93',1.4)+glint(10,122,5,ivory)
    +shape('M0 346L72 318L107 353L145 338L207 375L282 363L359 307L400 333V437H0Z','#613990')
    +shape('M294 360L359 307L400 333L361 321L371 338L344 323Z','#cf85d5')
    +shape('M0 391L127 366L251 405L364 359L400 371V440H0Z','#372260')
    +place(observatory,20,327,.9)+repeat(15,i=>place(pinetree,i*30+5,363+(i*23)%31,.8+(i*7%5)/5))
    +shape('M0 406Q76 398 200 416T400 398V532H0Z','#12112e')
    +(marked?line('M120 316L156 372L64 468','#ffdc77',2)+glint(156,372,10):''));
}
phoneStudy(88,['Sky Atlas','Star chart','The brass star saves your K.O. count and nearby forces for this battle. Its numbers show what changed since that moment.','Mark the sky. Tap the K.O. count and the pressure bar to make the comparison change. Tap the star to clear it.','Are signed changes easier to read beside the sky or right under the live totals?'],
  {shell:'#353778',accent:'#97e2ff',wall:'linear-gradient(157deg,#080e2c 10%,#173e80 35%,#9858b3 48%,#492573 56%,#fda482 73%,#151132 78%)',radius:38},p=>{
    const mark=p.mem.mark;
    const delta=(value,was)=>value>was?'+'+(value-was):String(value-was);
    const result=(key,label)=>'<span><b>'+delta(p[key],mark[key])+'</b>'+label+'</span>';
    const star=(key,i)=>{
      const color=[gold,'#8af3ff','#e0aefe','#ffb6cf'][i];
      return svg(98,90,wheel(4,49,38,()=>shape('M-8 -24L0 -38L8 -24Z',color))
        +dot(49,38,30,'#201943',color,2)+dot(49,38,26,'none',color+'9f')
        +wheel(4,49,38,()=>glint(0,-35,6),360,45))+'<span>'+p.ico(key,34)+'</span><b>'+caption[key]+'</b>';
    };
    return scene(mark?'gj-marked':'',nightSky(mark)
      +box('gj-eclipse',12,4,76,76,roundFace(p,70))
      +p.btn('ko','<b>'+p.ko+'</b> K.O.<i>+</i>','Add a K.O.','gj-nova',at(92,12,103,57))
      +p.btn('pressure',tally(p)+'<span>'+p.meter(171,12)+'</span>','Cycle nearby pressure','gj-tails',at(209,11,176,57))
      +apps(p,'gj-star',[['stats',25,202,98,103],['chat',102,97,98,103],['settings',217,243,98,103],['rep',288,117,98,103]],star)
      +p.btn(()=>{p.mem.mark=mark?null:{ko:p.ko,allies:p.allies,foes:p.foes}},
        '<span class="gj-pole">'+p.ico('star',38)+'</span>'
        +(mark?'<b>SINCE MARK</b><small>CLEAR</small><span class="gj-deltas">'+result('ko','K.O.')+result('allies','Allies')+result('foes','Foes')+'</span>':
          '<b>MARK THE SKY</b><em>Track changes in this battle</em>'),
        mark?'Clear the saved mark':'Save K.O.s and nearby forces','gj-pin',at(21,422,358,97)));
});

// 89. Both the dial and the illuminated contacts respond to the same ping.
function ocean(p){
  const brass='#e8ae5e',deep='#062738';
  const tentacle=shape('M-12 135C58 245 -6 138 46 117S61 48 39 48Q7 49 26 76Q37 84 37 67C18 72 31 44 44 61C66 92 13 87 0 122Z','#992d73','#3d194d',4)
    +line('M8 128C20 89 66 102 53 63M40 50Q21 42 21 64','#ff77a4',5)
    +repeat(5,i=>dot(16+i*8,133-i*7,3.5,'#ffa890','#892156',2));
  const fish=shape('M0 0Q18 -13 31 0Q17 10 0 0L-9 6V-7Z','#052c42')+dot(24,-1,1,gold);
  const water=repeat(7,i=>shape('M'+(i*57)+' 0h'+(13+i*4)+'l-140 253Z','#91ffea1a'))
    +repeat(25,i=>dot((i*97)%400,13+(i*53)%337,i%5+1,'#74f9ff22','#c8fffa88',1.3))
    +place(fish,40,62,.91,-21)+place(fish,17,94,.57,-18)+place(fish,335,23,.75,14)
    +mirror(400,place(tentacle,0,182,1.15));
  const frame=dot(200,165,155,'#553642',ink,4)+dot(200,165,151,brass,'#ffedbc',2)
    +dot(200,165,139,'#2f2033','#945532',5)+dot(200,165,131,deep,'#ffe5a5',2)
    +wheel(12,200,165,()=>dot(0,-146,4,brass,'#5f3627',2)+line('M-2 -148L2 -144','#5f3627',1.4))
    +wheel(60,200,165,i=>line(i%5?'M0 -127v4':'M0 -127v9','#86ded4',1.4))
    +repeat(4,j=>dot(200,165,36+j*24,'none','#38c3b87f'))
    +wheel(8,200,165,()=>line('M0 -36V-115','#2eb4bf5e'))
    +shape('M200 165L295 94Q265 66 232 55Z','#63ffdd22')+line('M200 165L295 94','#53f6b5',2);
  const gauge=wheel(24,200,165,i=>shape('M-6 -117H6L5 -103H-5Z',i<Math.round(24*balance(p))?ice:pink),168,-80.5);
  const floats=(count,side,c)=>repeat(count,i=>{
    const x=200+side*(65+(i*19)%37),y=114+(i*29)%99;
    return dot(x,y,7,c+'32')+dot(x,y,3,c,ivory);
  });
  return svg(400,532,water+frame+gauge+floats(p.allies,-1,ice)+floats(p.foes,1,pink)
    +dot(200,165,55,'#1b334c',brass,3)+dot(200,165,52,'#1c112b',ivory)
    +mirror(400,line('M0 334H70L89 318H117M0 340H74L93 324H120',brass,2.4)
      +shape('M0 349H200V532H0Z','#07202e')+line('M0 351H200M0 522H200',brass,2.5)
      +repeat(3,i=>dot(18+i*74,337,4,brass,deep,1.5))));
}
phoneStudy(89,['Sounding Bell','Diving compass','A brass sonar dial floats above the app keys. Each light stands for one nearby fighter. The arc compares the two groups.','Ping the next group. Compare the new balance with the previous echo to see whether the fight is turning.','Do individual lights tell you anything the arc and the two counts leave out?'],
  {shell:'#116374',accent:'#62ffdb',wall:'linear-gradient(#2eaebe,#00506b 30%,#052236 65%,#0d2533)',radius:35},p=>{
    const gap=p.allies-p.foes;
    const verdict=gap===0?'EVEN FIGHT':Math.abs(gap)+' MORE '+(gap>0?'ALLIES':'FOES');
    const swing=gap-p.mem.echo;
    const pod=(x,n,label)=>box('gj-pod gj-'+label,x,143,84,71,'<b>'+n+'</b>'+label);
    return scene('',ocean(p)
      +pod(8,p.allies,'ALLIES')+pod(308,p.foes,'FOES')
      +p.btn('sonar',roundFace(p,98)+'<b>PING SONAR</b>','Ping sonar for another group','gj-sonar',at(116,114,168,170))
      +box('gj-depth',144,204,112,38,'<b>'+p.ko+'</b> K.O.')
      +box('gj-verdict',74,286,252,66,verdict+'<small>'+(Number.isFinite(swing)?'Swing '+(swing>0?'+':'')+swing+' since last ping':'Ping to compare')+'</small>')
      +apps(p,'gj-key',[['chat',12,364,182,70],['rep',206,364,182,70],['stats',12,443,182,70],['settings',206,443,182,70]],
        key=>'<span>'+p.ico(key,32)+'</span><b>'+caption[key]+'</b>'));
});

// 90. The paper phoenix is a single sheet with separate facets on every fold.
function ashwing(open){
  const dark='#641334',lacquer='#ca2443',flare='#fa4f45',amber='#f99932',rose='#ff8995';
  const bird=shape('M133 180L48 208L-1 305L56 266L-20 330L127 244Z',dark)
    +shape('M133 180L61 227L-8 315L92 241Z',flare)
    +shape('M145 178L85 274L-1 360L105 310L166 212Z',lacquer)
    +shape('M145 178L117 261L44 321L107 299Z',amber)
    +shape('M143 173L155 262L125 346L180 243L167 179Z',flare)
    +shape('M147 182L155 261L170 236Z',dark)
    +shape('M143 177L216 86L264 17L256 114L172 190Z',dark)
    +shape('M156 184L227 78L264 17L242 109Z',lacquer)
    +shape('M186 155L256 109L284 46L274 136L178 179Z',flare)
    +shape('M186 155L284 46L258 123Z',amber)
    +shape('M147 198L100 171L31 154L4 109L126 132Z',dark)
    +shape('M144 190L57 131L-1 54L132 98Z',flare)
    +shape('M11 70L84 120L141 176L42 126Z',lacquer)
    +shape('M63 88L3 9L112 77L161 182Z',amber)
    +shape('M84 81L3 9L107 63L161 182Z',flare)
    +shape('M103 85L78 0L135 55L165 184Z',lacquer)
    +shape('M117 72L78 0L132 42L147 95Z',rose)
    +shape('M127 145L145 104L164 180L141 176Z',dark)
    +shape('M64 223L141 147L203 146L143 217Z',dark)
    +shape('M64 223L141 147L183 168Z',lacquer)
    +shape('M67 221L141 147L147 178Z',flare)
    +shape('M144 217L177 156L207 98L250 100L217 126Z',dark)
    +shape('M147 178L207 98L194 144Z',amber)
    +shape('M205 99L230 83L265 112L228 105L193 141Z',flare)
    +shape('M230 83L265 112L235 96Z',ink)
    +shape('M205 99L173 66L225 86Z',lacquer)+shape('M208 97L187 49L225 86Z',amber)
    +shape('M212 98L226 93L223 99Z',ink)
    +line('M1 10L117 103L162 182M60 224L147 178L218 122M104 310L155 195','#fff9bb8a',1.3);
  return svg(400,532,
    dot(153,250,129,'#f8bf55')+dot(153,250,120,'none','#fff0b8',2)
    +repeat(7,i=>line('M'+(i*57%180)+' '+(149+i*29)+'h'+(33+i*9),'#ffe6a0',3))
    +shape('M0 388L48 390L109 341L131 361L186 300L278 374L400 326V532H0Z','#c58768')
    +shape('M0 430L80 373L115 412L216 355L400 438V532H0Z','#83475e')
    +shape('M0 497L123 429L204 448L310 370L400 411V532H0Z','#39233b')
    +place(bird,open?55:6,open?100:96,open?0.63:0.99,open?-6:0,'gj-bird')
    +repeat(30,i=>place(shape('M0 -7L5 -3L0 7L-4 2Z',[dark,lacquer,amber,ivory][i%4]),(i*73)%398,93+(i*37)%344,.4+(i%7)/10,i*31))
    +line('M0 89H400M0 94H400',dark,1.4));
}
phoneStudy(90,['Ashwing','Paper courier','A folded phoenix guards the latest call. Break its seal to read the dispatch on your home screen.','Trigger an allied call while reading. Fold and reopen to read the new dispatch.','Is it useful to reread one dispatch here when Chat is one tap away?'],
  {shell:'#9e2542',accent:'#ffcd60',wall:'linear-gradient(120deg,#fef3ce,#f5d599 54%,#fff3ca)',radius:33},p=>{
    const open=!!p.mem.paper;
    const pending=open&&(p.history.at(-1).sequence||0)>(p.mem.paper.sequence||0);
    const dispatch=open?'<span class="gj-note'+(p.mem.paper.text.length>75?' gj-long':'')+'"><b>'+p.mem.paper.who+' • '+p.mem.paper.at+'</b><em>'+p.mem.paper.text+'</em></span>':'';
    const brush=repeat(14,i=>place(shape('M0 0L13 -1L10 13L-2 14Z',i<Math.round(balance(p)*14)?'#007a8a':'#ce194d'),i*13+3,2));
    return scene('',ashwing(open)
      +box('gj-stamp',14,5,75,75,roundFace(p,67))
      +p.btn('ko','<b>'+p.ko+'</b> K.O.','Add a K.O.','gj-ember',at(94,13,98,58))
      +p.btn('pressure',tally(p)+svg(188,17,brush),'Cycle nearby pressure','gj-brush',at(196,13,188,56))
      +p.btn(()=>{p.mem.paper=open?null:p.history.at(-1)},dispatch+(pending?'<span class="gj-next">NEW SEAL</span>':'')+'<span class="gj-wax">'+p.ico(open?'flag':'bolt',36)+'</span><b>'+(open?'FOLD BACK':'BREAK SEAL')+'</b>',
        open?(pending?'Fold this message to open a new seal':'Fold the message away'):'Unfold the latest message','gj-paper',at(12,110,268,404))
      +apps(p,'gj-slip',[['chat',294,108,90,94],['stats',294,211,90,94],['rep',294,314,90,94],['settings',294,417,90,94]],
        key=>'<span>'+p.ico(key,34)+'</span><b>'+caption[key]+'</b>'));
});
})();
