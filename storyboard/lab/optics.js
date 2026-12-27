// Optical instruments. Paths and interaction coordinates share one HUD space.
(() => {
'use strict';
const sun='#ffde3d', ice='#86f7ff', pink='#ff54a6', plum='#b37bff', night='#170d34', paper='#fff7e9';
const repeat=(n,fn)=>Array.from({length:n},(_,j)=>fn(j)).join('');
const path=(d,stroke=ice,width=1,opacity=1,dash='',fill='none')=>
  `<path d="${d}" fill="${fill}" stroke="${stroke}" stroke-width="${width}" opacity="${opacity}" ${dash?'stroke-dasharray="'+dash+'"':''}/>`;
const plane=(d,fill,stroke=ice,width=1)=>path(d,stroke,width,1,'',fill);
const star=(x,y,r,c=paper)=>plane(`M${x} ${y-r}l${r/5} ${r*.8} ${r*.6} ${r/5} -${r*.6} ${r/5} -${r/5} ${r*.8} -${r/5} -${r*.8} -${r*.6} -${r/5} ${r*.6} -${r/5}Z`,c,'none');
const plot=({art},w,h,ink,cls='')=>art(0,0,w,h,`<svg viewBox="0 0 ${w} ${h}" fill="none" stroke-linejoin="round" aria-hidden="true">${ink}</svg>`,'ofield '+cls);
const mirror=(x,ink)=>ink+`<g transform="translate(${2*x} 0) scale(-1 1)">${ink}</g>`;
const notch=(x,y,w,h,r=10,c=ice)=>path(`M${x+r} ${y}h-${r}v${r} M${x+w-r} ${y}h${r}v${r} M${x+r} ${y+h}h-${r}v-${r}M${x+w-r} ${y+h}h${r}v-${r}`,c,3);
const flag=(api,i)=>`<em class="oflag">${api.code(i)}</em>`;
const tile=(api,i,n)=>api.sigil(i,n)+'<b>'+api.name(i)+'</b>'+flag(api,i);
const lights=(api,x,y,w,h,coords,cls='')=>['heal','dispel'].forEach((a,j)=>api.aid(a,x+j*coords[0],y+j*coords[1],w,h,cls));

// The flight path redraws with each destination. A trim button pulls only
// the actions toward the current pylon, preserving the five landing gates.
study(44,['Dive Angle','Flight visor',
 'Five gates cut across a swept visor. Follow the lit approach line to the firing keys.',
 'Pick an outer gate, then press Track to bring the call bank underneath it. Pick the other wing.',
 'Compare the shorter reach with the cost of moving the keys between calls.'],api=>{
 const {hero,art,site,label,koMark,gauge,button,act,nearby,place,abbr,origin,idx,row,mem,calls}=api;
 const w=616,h=355,shift=idx-2,reach=mem.track?shift*42:0;
 const x=308+shift*118,y=197-Math.abs(shift)*44,center=308+reach;
 plot(api,w,h,mirror(308,
   plane('M5 37L165 56L215 109L280 122L308 154V268L145 226L9 139Z','#24134eae',plum)+
   plane('M6 37L188 71L232 136L173 104Z','#7b4cca55','#bf92ff77')+
   path('M1 30L181 53L217 97M9 23L68 30',ice,2)+
   path('M13 153L140 235L225 251',pink,3)+
   path('M169 241l35 7',paper,2,1,'3 3')+
   repeat(18,j=>path(`M${12+j*8} ${45+j}l${j%4?-2:-5} ${j%4?6:12}`,ice,1.6,.76))+
   repeat(5,j=>path(`M${240-j*12} 125L${205-j*34} ${221-j*14}`,plum,1,.48))+
   path('M308 135H267L224 92L244 17L269 6H308',sun,3)+
   path('M308 140H263L224 101',paper,1)
 )+path(`M${x} ${y}L${center} 272`,night,8)+path(`M${x} ${y}L${center} 272`,sun,4,1,'8 3')+
   star(center,272,10,sun)+notch(x-58,y-45,116,90,14,sun));
 art(235,8,146,126,'','ocanopy');
 hero(245,0,126);
 label(141,13,80,37,abbr,31,'ovector');
 label(395,10,172,30,nearby,18);
 gauge(395,40,160,12);
 koMark(141,65,84,38);
 lights(api,38,159,44,43,[496,0]);
 label(267,127,82,24,origin,15,'oice olock');
 row.forEach((i,j)=>site(i,17+118*j,157-44*Math.abs(j-2),110,80,'ogate',{html:tile(api,i,39)}));
 label(15,213,134,44,place,25,'ovector');
 button(473,217,118,38,mem.track?'◆ Tracking':'⌖ Track',()=>{mem.track=!mem.track},'otrim','Toggle moving controls');
 const step=Math.min(151,420/calls.length);
 calls.forEach((a,j)=>{
   const t=j-(calls.length-1)/2;
   act(a,center+step*(t-.5)+2,281+Math.abs(t)*7,step-4,57,'obay',{vertical:true,icon:25,size:17});
 });
 return {w,h};
});

study(45,['Aperture','Magnification',
 'A glass eye opens wider at the point of focus. Three magnifications trade room between your current objective and its neighbors.',
 'Tap a site, then tap the iris to widen that site. Tap twice more to restore the original spacing.',
 'Look for the displaced neighbor after changing focus. The lower eyelid always carries the calls.'],api=>{
 const {site,hero,label,gauge,koMark,aid,button,act,nearby,abbr,origin,place,row,s,idx,calls,mem,sigil}=api;
 const w=592,h=358,level=mem.zoom||0,extra=level*36,side=106-extra/4;
 const arch=(x,rise)=>rise*Math.pow((x-w/2)/266,2);
 plot(api,w,h,
   plane('M3 172Q141 -6 296 21Q453 -6 589 172Q442 337 296 326Q129 326 3 172Z','#210c41be','#ff87d9',2)+
   path('M7 152Q296 -134 585 152',pink,3)+
   path('M21 208Q296 491 571 208',ice,2)+
   path('M20 218Q296 486 572 218',ice,6,.58,'1 6')+
   path('M28 173H558',plum,1,.85,'9 2 1 2')+
   repeat(12,n=>`<g transform="rotate(${30*n} 296 175)">`+plane('M296 104Q340 96 362 149L347 170Q337 122 296 104Z',n%2?'#442975':'#a151bc',ice,1)+'</g>')+
   star(345,132,13)+star(248,204,9)+star(422,116,6));
 let x=31;
 row.forEach(i=>{
   const b=i===s?106+extra:side;
   site(i,x+2,11+arch(x+b/2,81),b-4,71,'olid',{html:tile(api,i,i===s?36:28)});
   x+=b;
 });
 hero(106,101,124);
 label(44,151,63,38,abbr,29,'ogold');
 button(246,124,100,103,sigil(s,59)+'<span>×'+(level+1)+' &nbsp; ＋</span>',()=>{mem.zoom=(level+1)%3},'oiris','Change the magnification of '+api.name(s));
 label(196,83,200,28,place,23,'ogold');
 label(251,229,90,23,origin,16,'oice olock');
 label(357,146,175,31,nearby,20);
 gauge(380,179,132,13);
 koMark(384,193,117,42);
 aid('heal',6,144,40,50,'oyell');
 aid('dispel',543,144,43,50,'oyell');
 const p=Math.min(155,501/calls.length);
 calls.forEach((a,k)=>{
   const t=(k-(calls.length-1)/2)*p;
   act(a,296+t-p/2+2,275-arch(296+t,82),p-4,61,'otear',{icon:26,size:18,vertical:true});
 });
 return {w,h};
});

study(46,['Long Range','Signal scan',
 'A signal dish sweeps four tuning bands. Bright beacons match the band. The gold star shows which one comes next.',
 'Change Band to Loose to find contested or neutral sites. Check the gold star and scan for the next match.',
 'A quiet band has no other matches. The five receivers remain available for manual tuning.'],api=>{
 const {site,button,act,hero,label,gauge,koMark,art,mem,tint,place,abbr,origin,idx,row,s,calls,nearby,select}=api;
 const w=473,h=548,mode=mem.band||0;
 const targets=['All','Loose','Friendly','Hostile'];
 const match=i=>[true,owner[i]==='C'||owner[i]==='N',owner[i]===team,owner[i]===(team==='A'?'H':'A')][mode];
 const next=[1,2,3,4].map(k=>row[(idx+k)%5]).find(match);
 const xs=[53,142,236,330,420],ys=[140,63,16,63,140];
 plot(api,w,h,
   repeat(5,j=>path(`M${75-j*15} ${269-j*18}Q236 ${-7-j*48} ${397+j*15} ${269-j*18}`,plum,1.2,.7))+
   row.map((i,k)=>path(`M236 283L${xs[k]} ${ys[k]+44}`,i===s?sun:tint(i),i===s?4:2,i===s?1:.9,i===s?'':'5 6')).join('')+
   plane('M57 232Q236 339 415 232Q236 442 57 232Z','#502677d9',ice,2)+
   path('M58 242Q236 454 414 242',pink,6,.8,'2 4')+
   plane('M180 435L229 297H243L292 435Z','#281449d9',ice,2)+
   repeat(7,j=>path(`M${230-j*6} ${302+j*18}l${18+j*12} 18h-${24+j*12}Z`,plum,2))+
   star(236,279,18,sun)+(next===undefined?'':star(xs[row.indexOf(next)],ys[row.indexOf(next)]+89,13,sun)));
 row.forEach((i,j)=>site(i,xs[j]-44,ys[j],88,79,'omast'+(match(i)?' online':' quiet'),{html:tile(api,i,36)}));
 label(192,135,88,38,abbr,32,'ogold');
 label(179,174,114,23,origin,16);
 art(147,208,178,58,'','obeam');
 label(147,207,178,50,place,31,'ogold');
 button(4,279,124,44,'Band &nbsp; '+targets[mode]+' ›',()=>{mem.band=(mode+1)%4},'oband','Change scan filter');
 if(next!=null)button(346,279,124,44,'Scan › '+api.name(next),()=>select(next),'oscan','Select '+api.long(next));
 else label(343,279,130,42,'No other signal',16,'oband');
 hero(180,332,112);
 gauge(15,367,148,22);
 label(8,392,159,33,nearby,19);
 koMark(316,337,125,51);
 lights(api,330,395,46,42,[52,0]);
 const u=Math.min(170,470/calls.length);
 calls.forEach((a,k)=>{
   const tall=67+7*k;
   act(a,236+u*(k-calls.length/2)+2,543-tall,u-4,tall,'odish',{icon:28,vertical:true,size:18});
 });
 return {w,h};
});

study(47,['Afterimage','Signal history',
 'The portrait leaves a trail of cyan and magenta copies. Each copy can take you back to a different site you just visited.',
 'Visit three sites. Follow the smaller ghost to retrace two steps in one click.',
 'The trail remembers destinations on this page. Returning to a site never repeats its call.'],api=>{
 const {site,hero,button,act,art,koMark,label,gauge,aid,s,row,nearby,place,abbr,origin,calls,mem,name,select}=api;
 const w=548,h=407,echo=(mem.past||[]).filter(i=>i!==s&&row.includes(i));
 const visit=i=>()=>{
   if(i!==s){mem.past=[s,...echo.filter(k=>k!==i)].slice(0,2);select(i)}
 };
 plot(api,w,h,
   plane('M12 169L181 37L421 4L289 144L382 135L98 370L151 224L62 259L123 150Z','#2c174ddd','#e051cf',3)+
   plane('M6 195L124 146L71 249L158 216L117 329L263 181L177 192L238 93L143 99Z','#8d3af958','#cf98ff')+
   path('M38 83L214 28L323 10M26 92L120 61',ice,2)+
   path('M6 316L73 275L26 346L136 280',pink,4)+
   path('M11 300L54 273M45 365L77 343',sun,2)+
   repeat(10,j=>path(`M${290-j*9} ${153+j*16}l${173-j*4} -${73-j*4}`,ice,1,.5))+
   repeat(5,j=>path(`M${304-j*26} ${158+j*44}l51 -33`,pink,4,.9,'1 5'))+
   star(126,144,14)+star(157,215,13,sun)+star(58,260,9,pink));
 // Older positions become smaller echoes. Empty echoes are purely decorative.
 [[163,46,118],[74,80,88]].forEach(([x,y,u],j)=>{
   const i=echo[j];
   hero(x,y,u,'oecho oe'+j);
   if(i!=null)button(x+1,y,u-2,u+21,'<span>↶ '+name(i)+'</span>',visit(i),'oback oe'+j,'Return to '+api.long(i));
 });
 hero(250,12,145,'ooriginal');
 label(18,97,63,32,abbr,27,'oice');
 label(137,13,150,35,nearby,17);
 gauge(28,49,123,10);
 koMark(3,197,82,43);
 label(205,185,145,40,place,27,'ogold');
 label(202,223,108,20,origin,15,'oice');
 aid('heal',11,251,49,42,'oplug');
 aid('dispel',66,251,49,42,'oplug');
 row.forEach((i,j)=>site(i,410-j*22,17+j*65,134,61,'oslash',{icon:30,size:17,on:visit(i)}));
 const gap=Math.min(166,537/calls.length);
 calls.forEach((a,j)=>{
   const x=(w-gap*calls.length)/2+gap*j;
   act(a,x+3,345-(x<180?22:0),gap-6,55,'oflash',{icon:25,size:17});
 });
 return {w,h};
});

study(48,['Relief Map','Projection',
 'The five signals rise like peaks above a wireframe landscape. Pull the floor flat for an unobstructed plan view.',
 'Select a beacon to raise it. Press Plan to see the same points projected onto the ground.',
 'These are diagram positions. Judge whether the height change makes your selection easier to locate.'],api=>{
 const {site,hero,label,act,button,koMark,gauge,mem,tint,origin,place,abbr,nearby,s,row,calls}=api;
 const w=568,h=438,flat=mem.flat;
 const points=[[76,250],[181,219],[283,312],[388,219],[491,250]];
 // A diamond mesh, with contour height projected into screen space.
 function point(u,v){
   const x=(u-v)*10.7,y=(u+v-24)*5;
   const z=flat?0:Math.sin(u/24*Math.PI)*Math.sin(v/24*Math.PI)*(22+Math.cos(u*.62)*32*Math.sin(v*.56));
   return (284+x).toFixed(1)+' '+(238+y-z).toFixed(1);
 }
 const line=(u,swap)=>'M'+repeat(25,v=>(v?'L':'')+(swap?point(v,u):point(u,v)));
 plot(api,w,h,
   plane('M18 236L284 110L550 236L284 372Z','#251053cc',ice,1)+
   plane('M18 236L284 372L550 236V245L284 384L18 245Z','#452685',plum,2)+
   repeat(25,j=>path(line(j,false),j%4?plum:ice,1,.65)+path(line(j,true),j%4?plum:ice,1,.65))+
   repeat(4,j=>path(`M${18+j*5} ${260+j*5}l111 56M${550-j*5} ${260+j*5}l-111 56`,ice,1,.58))+
   path('M232 36H291L315 14H516L553 51',pink,2)+
   path('M530 23l9 10M521 23l5 6',sun,3)+
   row.map((i,j)=>{
     const [x,y]=points[j],lift=flat?0:i===s?51:30,c=i===s?sun:tint(i);
     return plane(`M${x-24} ${y}l24 -10 24 10 -24 10Z`,tint(i)+'ba',c,2)+
       path(`M${x} ${y}v-${lift+10}`,c,3)+
       (i===s?notch(x-50,y-76-lift,100,79,10,c):'')+star(x,y,7,c);
   }).join(''));
 hero(236,1,99);
 label(114,19,114,38,place,25,'ogold');
 label(121,52,105,24,origin,15,'oice');
 label(10,55,97,48,abbr,37);
 koMark(381,45,105,39);
 label(325,17,176,27,nearby,18);
 gauge(103,83,136,11);
 lights(api,497,34,44,41,[0,46]);
 button(231,102,106,36,flat?'◆ Relief':'◇ Plan',()=>{mem.flat=!flat},'olift','Switch projection');
 row.forEach((i,j)=>{
   const [x,y]=points[j];
   site(i,x-46,y-72-(flat?0:i===s?51:30),92,70,'obeacon',{html:tile(api,i,32)});
 });
 const u=Math.min(162,558/calls.length);
 calls.forEach((a,j)=>{
   const t=j-(calls.length-1)/2;
   act(a,284+u*(t-.5)+6,377-19*Math.abs(t),u-12,56,'oslide',{icon:28,size:17,style:'transform:skewX('+(-t*4)+'deg)'});
 });
 return {w,h};
});

study(49,['Refraction','Light splitter',
 'One beam enters a prism and exits as a spectrum of possible calls. Sample a color to see where else that call is available.',
 'Tap the small color swatch beside a call. Find another bright destination. Tap the larger key to use the call.',
 'A dim site can still be selected. Swatches only set a visual filter.'],api=>{
 const {site,hero,label,act,button,gauge,koMark,row,idx,mem,nearby,abbr,origin,place,calls,tone}=api;
 const w=641,h=374,pick=mem.sample;
 const ray=57+idx*60,ht=Math.min(101,319/calls.length);
 const y=j=>177+ht*(j-(calls.length-1)/2);
 plot(api,w,h,
   repeat(5,j=>path(`M126 ${57+j*60}L264 190`,j===idx?paper:plum,j===idx?6:1,j===idx?1:.8))+
   path(`M123 ${ray}L260 190L373 166`,sun,13,.3)+
   calls.map((a,j)=>plane(`M361 164L507 ${y(j)-20}V${y(j)+20}Z`,tone(a)+'89',tone(a),1.2)+
     path(`M361 164L513 ${y(j)}`,tone(a),pick===a?6:2)).join('')+
   plane('M311 11L447 287H174Z','#49106aa8',ice,3)+
   plane('M311 11L357 202L447 287Z','#12deff55',ice,1)+
   plane('M311 11L357 202L174 287Z','#6644bb86',paper,1)+
   plane('M357 202L447 287H174Z','#ff44806e',pink,2)+
   path('M311 36L198 273H425',paper,1.6)+
   path('M300 12L228 153M322 11L398 164',plum,2)+
   star(311,21,14)+star(204,233,13)+star(417,233,9,sun));
 hero(232,85,158);
 label(241,54,140,38,abbr,27,'oice');
 label(223,233,174,31,place,25,'ogold');
 label(241,264,140,20,origin,16);
 label(200,305,164,24,nearby,18);
 gauge(208,335,149,12);
 koMark(377,310,97,37);
 lights(api,158,74,45,43,[0,136]);
 row.forEach((i,j)=>site(i,2,30+j*60,148,54,'oinlet'+(pick&&!choices(i).includes(pick)?' odim':''),{icon:33,size:18}));
 calls.forEach((a,j)=>{
   const on=a===pick;
   button(462,y(j)-25,40,50,on?'✓':'◇',()=>{mem.sample=on?'':a},'osample'+(on?' on':''),'Highlight sites with '+a,'--ray:'+tone(a));
   act(a,504,y(j)-ht/2+3,135,ht-6,'oray',{icon:31,size:19});
 });
 if(pick)button(3,330,146,37,'× &nbsp; '+pick,()=>{mem.sample=''},'ofilter','Clear the filter','--ray:'+tone(pick));
 return {w,h};
});

study(50,['Blind Spot','Shutters',
 'Two corner shutters frame an open view of the fight. Close them to gather all ten controls at the bottom edge.',
 'Press Fold, pick a destination at the bottom and send a call. Press Open to restore the clear center.',
 'Look at the space around your character. The folded state leaves the top of the scene clear.'],api=>{
 const {site,hero,label,button,act,koMark,gauge,nearby,abbr,origin,place,row,calls,mem,s}=api;
 const w=558,h=419,fold=mem.fold;
 if(!fold){
   plot(api,w,h,
     mirror(279,
       path('M10 102V40H95L125 13H154M11 304V387H104L125 406H179',night,7)+
       path('M10 102V40H95L125 13H154M11 304V387H104L125 406H179',ice,2)+
       path('M55 41H98L130 13H150',pink,4)+
       repeat(15,j=>path(`M155 ${101+j*14}h${j%4?6:15}`,ice,1.8,.84))+
       path('M133 170V148H204M133 251V277H204',plum,2)+
       path('M222 193H239V176M222 226H239V243',ice,2)
     )+plane('M194 1H364L339 83H219Z','#280c43ca',plum,2)+
       path('M270 210h18M279 201v18',sun,2)+
       plane('M182 363L201 337H357L376 363V415H182Z','#150b2bba',ice));
   hero(238,2,86);
   label(11,1,87,39,abbr,32,'oice');
   label(188,91,182,31,nearby,17);
   gauge(198,122,162,8);
   koMark(454,0,100,41);
   label(193,294,172,31,place,28,'ogold');
   label(238,320,82,21,origin,16);
   lights(api,187,350,47,55,[136,0]);
 }else{
   plot(api,w,h,
     plane('M23 284L109 181H429L536 284Z','#191036bf',ice)+
     mirror(279,path('M21 263L100 183H177',pink,2)+
       path('M11 259L77 192',ice,4,.75,'2 4')+
       path('M12 339V411H196',ice,1.6)));
   hero(230,138,97);
   label(101,192,86,40,abbr,31,'oice');
   label(52,237,149,24,nearby,18);
   gauge(55,262,140,9);
   koMark(358,185,104,38);
   label(375,223,154,32,place,26,'ogold');
   label(415,256,78,21,origin,15);
   lights(api,204,238,45,41,[103,0]);
 }
 row.forEach((i,j)=>{
   if(fold)site(i,4+j*111,289,106,57,'oshut',{html:tile(api,i,25),size:16});
   else site(i,4+Math.abs(j-2)*12,55+j*62,114,57,'oview',{html:tile(api,i,27),size:16});
 });
 button(fold?251:237,fold?238:351,fold?56:84,fold?41:53,fold?'Open':'Fold',()=>{mem.fold=!fold},'ofold',fold?'Restore the open view':'Gather controls below');
 const d=Math.min(fold?149:112,(fold?552:310)/calls.length);
 calls.forEach((a,j)=>{
   const z=j-(calls.length-1)/2;
   if(fold)act(a,279+d*(z-.5)+2,352,d-4,54,'oshade',{size:17,icon:26});
   else act(a,441-13*Math.abs(z),207+d*(z-.5)+2,113,d-4,'odepth',{icon:29,size:17,vertical:true});
 });
 return {w,h};
});

study(51,['Vital Signs','Support access',
 'A pulse trace cuts through a medical cross. Mark one support request as urgent to give it a much larger surface.',
 'Press the corner arrows beside Heal or Dispel to change its size. Press the key itself to request aid.',
 'The trace is decorative. Nearby pressure lives on the segmented gauge, independent of the chosen objective.'],api=>{
 const {site,hero,label,aid,button,act,koMark,gauge,nearby,abbr,origin,place,row,calls,mem,idx}=api;
 const w=557,h=469;
 const jump=[0,-27,-57,-29,0],lead=mem.urgent;
 plot(api,w,h,
   plane('M208 7H350V127H477V257H350V430H208V257H81V127H208Z','#371347d9','#ff80c3',3)+
   plane('M222 22H336V141H464V242H336V418H222V242H94V141H222Z','#221137db',ice,1)+
   repeat(6,j=>path(`M${107+j*54} 143v96`,plum,1,.52,'2 2'))+
   repeat(4,j=>path(`M95 ${158+j*25}h368`,plum,1,.49))+
   path('M8 199H99L115 186L136 211L154 152L178 238L194 199H205M348 199L362 184L384 221L402 155L422 232L436 199H549',ice,3)+
   path('M7 209H94M449 209H550',pink,1.6,1,'4 5')+
   star(153,154,9)+star(402,156,9)+star(177,235,7)+star(421,231,7)+
   path(`M${58+idx*110} ${300+jump[idx]}v-21`,sun,4));
 hero(215,8,128);
 label(29,115,112,37,abbr,31,'ogold');
 koMark(419,114,115,39);
 label(183,134,192,27,nearby,20);
 gauge(191,166,176,11);
 label(215,183,128,40,place,26,'ogold');
 label(235,219,88,23,origin,15,'oice');
 ['heal','dispel'].forEach((a,j)=>{
   const active=lead===a;
   const x=j?358:3;
   aid(a,x,active?10:25,148,active?105:53,'omed '+(active?'ourgent':''),{html:`<i>${j?'✦':'✚'}</i>${a}`,size:active?28:20});
   const corners=active?'M2 9H9V2M15 22V15H22M3 3L9 9M15 15L21 21':'M2 9V2H9M15 22H22V15M2 2L9 9M15 15L22 22';
   button(x+151,27,42,48,'<svg width="24" height="24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="'+corners+'"/></svg>',()=>{mem.urgent=active?'':a},'oprior',(active?'Reduce ':'Enlarge ')+a);
 });
 row.forEach((i,j)=>site(i,6+110*j,300+jump[j],104,74,'opulse',{html:tile(api,i,37)}));
 const d=Math.min(163,545/calls.length);
 calls.forEach((a,j)=>{
   const t=j-(calls.length-1)/2;
   act(a,278+d*(t-.5)+3,383+Math.abs(t)*8,d-6,60,'opill',{icon:26,size:17,vertical:d<122});
 });
 return {w,h};
});

study(52,['Relay Logic','Control watch',
 'Arm any terminals to remember their banners. A broken circuit tells you which objectives have changed hands.',
 'Press Watch, touch the selected terminal, then press Done. Flip control and pick another site. Inspect the broken circuit to return.',
 'Inspect accepts the new banner as the reference. A page change clears the circuit.'],api=>{
 const {site,hero,label,act,koMark,button,gauge,nearby,abbr,origin,place,row,s,mem,calls,select,tint}=api;
 const w=557,h=449,edit=mem.edit,baseline=mem.baseline||{};
 const armed=row.filter(i=>baseline[i]),changed=armed.filter(i=>baseline[i]!==owner[i]);
 const terminal=[[6,14],[217,3],[429,14],[6,230],[429,230]];
 const traces=['M65 62V153H187L244 196','M278 50V138','M489 62V153H374L311 196','M65 270V225H187L228 210','M489 270V225H374L329 210'];
 plot(api,w,h,
   plane('M191 111H365L381 127V279L358 302H198L175 279V127Z','#341f58ef',plum,2)+
   mirror(278,
     path('M86 61H145L174 90H220M81 259V325H160L180 305H231',pink,2)+
     path('M58 37H161L188 64H243M15 260V346H156L173 328H236',ice,1.4)+
     repeat(9,j=>path(`M${165-j%2*11} ${135+j*17}h${16+j%2*11}`,ice,5))+
     repeat(5,j=>path(`M${190+j*16} 106v13M${190+j*16} 293v17`,plum,5))+
     repeat(3,j=>notch(131+j*17,299-j*16,6,6,2,ice))
   )+
   row.map((i,j)=>path(traces[j],night,10)+path(traces[j],changed.includes(i)?pink:armed.includes(i)?sun:tint(i),armed.includes(i)?4:2,1,changed.includes(i)?'9 6':armed.includes(i)?'':'3 2')).join('')+
   notch(187,124,182,166,17,ice));
 hero(216,119,124);
 label(194,236,168,30,place,26,'ogold');
 label(189,263,178,23,abbr+' / '+origin,16,'oice');
 label(4,114,158,29,nearby,18);
 gauge(12,158,137,11);
 koMark(415,103,97,42);
 lights(api,422,166,47,46,[58,0]);
 row.forEach((i,j)=>{
   const [x,y]=terminal[j],armedHere=baseline[i];
   site(i,x,y,122,86,'ochip'+(armedHere?' owired':'')+(changed.includes(i)?' otripped':''),{
    html:tile(api,i,41)+(armedHere?'<span>'+(changed.includes(i)?'!':'✓')+'</span>':edit?'<span>+</span>':''),
    tip:(edit?(armedHere?'Stop watching ':'Watch '):'Select ')+api.long(i),
    on:()=>{
      if(edit)mem.baseline={...baseline,[i]:armedHere?null:owner[i]};
      else select(i);
    }
   });
 });
 button(166,314,89,43,edit?'Done':'Watch',()=>{mem.edit=!edit},'oroute',edit?'Finish editing':'Choose terminals to watch');
 if(edit&&armed.length)button(264,314,130,43,'Reset '+armed.length,()=>{mem.baseline={}},'oreset','Clear the watch');
 else if(!edit&&changed.length)button(264,314,130,43,'Inspect '+changed.length,()=>{
   const i=changed[0];mem.baseline={...baseline,[i]:owner[i]};select(i);
 },'onext','Inspect '+api.long(changed[0])+' and accept its new banner');
 else label(262,316,133,39,edit?'Pick terminals':armed.length?'Watching '+armed.length:'Watch off',17,'oice');
 const p=Math.min(153,544/calls.length);
 calls.forEach((a,j)=>act(a,278+p*(j-calls.length/2)+3,374,p-6,70,'ocall',{icon:31,size:18,vertical:true}));
 return {w,h};
});

// One guided wavelength selects a stop on release. A cancelled pointer or
// a changed study invalidates the trace, and an ordinary click still works.
let scrub;
const viewport=document.querySelector('#hud');
function probe(e){
 if(!scrub||scrub.pid!==e.pointerId||!scrub.track.isConnected)return;
 const b=scrub.track.getBoundingClientRect();
 const k=Math.floor(Math.max(0,Math.min(.999,(e.clientX-b.left)/b.width))*5);
 scrub.track.style.setProperty('--wave',k);
 scrub.index=k;
 scrub.track.querySelector('b').textContent=scrub.track.dataset.labels.split('|')[k];
}
viewport.addEventListener('pointerdown',e=>{
 const track=e.target.closest('.v53 .owavelength');
 if(!track||e.button!==0||scrub)return;
 scrub={track,pid:e.pointerId,index:0};
 viewport.setPointerCapture(e.pointerId);
 probe(e);
});
viewport.addEventListener('pointermove',probe);
viewport.addEventListener('pointerup',e=>{
 if(!scrub||scrub.pid!==e.pointerId)return;
 const {track}=scrub;
 probe(e);
 const k=scrub.index;
 scrub=null;
 if(track.isConnected){
   const b=track.getBoundingClientRect();
   if(e.clientY>=b.top-26&&e.clientY<=b.bottom+26)viewport.querySelectorAll('.v53 .node')[k]?.click();
   else refresh();
 }
});
for(const event of ['pointercancel','lostpointercapture'])viewport.addEventListener(event,e=>{
 if(scrub?.pid===e.pointerId){
   const live=scrub.track.isConnected;
   scrub=null;
   if(live)refresh();
 }
});

study(53,['Wavelength','Scrubber',
 'Change the wavelength of a luminous interference pattern. The tuner previews each destination before you let go.',
 'Scrub the spectrum under the portrait. Release under the third site or tap the site itself. Pull well above the spectrum to cancel.',
 'Look at the name inside the tuning cursor during a slow sweep. A release only changes focus.'],api=>{
 const {site,label,hero,koMark,gauge,raw,row,idx,calls,act,nearby,abbr,place,origin,name}=api;
 const w=604,h=403;
 const ribbons=repeat(30,j=>{
   const c=j<11?ice:j<21?plum:pink;
   const d='M'+repeat(77,k=>{
     const x=k*7.75+7,off=x/593;
     const y=126+Math.sin(off*Math.PI*2.2+.35*j/3+idx*.65)*(63-15*Math.cos(off*Math.PI*2))+Math.sin(off*20+j*.18)*8+j*1.7;
     return (k?'L':'')+x.toFixed(1)+' '+y.toFixed(1);
   });
   return path(d,c,j%10?1:2,j%10?.52:1);
 });
 plot(api,w,h,ribbons+
   path('M15 267H589',night,7)+
   repeat(100,j=>path(`M${16+j*5.75} 260v${j%5?7:14}`,j%5?ice:sun,1.6))+
   path('M28 56L70 15H195M409 15H534L576 56',ice,1.5)+
   path('M27 42L60 9H115M489 9H544L577 42',pink,2)+
   star(128,97,11)+star(493,143,8,sun)+star(199,78,10));
 hero(240,1,124);
 label(82,15,125,46,abbr,38,'oice');
 koMark(419,18,98,38);
 label(219,128,166,28,place,26,'ogold');
 label(264,157,76,20,origin,15,'oice');
 label(43,66,159,26,nearby,18);
 gauge(44,95,153,18);
 lights(api,429,65,57,48,[65,0]);
 row.forEach((i,j)=>site(i,14+116*j,188-(j===idx?10:0),112,72,'ophase',{html:tile(api,i,37)}));
 raw(`<button class="part owavelength" type="button" data-labels="${row.map(name).join('|')}" style="left:12px;top:273px;width:580px;height:46px;--wave:${idx}" aria-label="Scrub the spectrum or press to advance" data-do="pick|${row[(idx+1)%5]}"><b>${name(row[idx])}</b></button>`);
 const p=Math.min(156,580/calls.length);
 calls.forEach((a,j)=>{
   const t=j-(calls.length-1)/2;
   act(a,302+p*(t-.5)+2,331+Math.round(8*Math.sin(t*1.7)),p-4,56,'otune',{icon:29,size:18});
 });
 return {w,h};
});

study(54,['Night Shift','Call skyline',
 'The more calls an objective offers, the taller its tower. Count lit windows to compare two rooftops at a glance.',
 'Press Sort to line up the towers by call count. Flip control on one building and watch its floor count change.',
 'Sorting can move the next building you meant to hit. Use Fixed to restore the original order.'],api=>{
 const {site,label,hero,gauge,button,koMark,aid,act,row,s,mem,place,abbr,origin,calls,nearby,tint}=api;
 const w=546,h=450,city=mem.sort?[...row].sort((a,b)=>choices(b).length-choices(a).length):row;
 const tower=(i,k)=>{
   const x=23+k*102,n=choices(i).length,y=309-22*n,c=tint(i);
   return plane(`M${x} ${y}h80v${359-y}h-80Z`,'#191134ed',c,1.4)+
     plane(`M${x+80} ${y}l11 10v${349-y}h-11Z`,c+'69',c)+
     repeat(n,f=>path(`M${x+9} ${351-f*20}h61`,c,8,1,'6 5'))+
     path(`M${x+26} ${y-48}v-43`,ice,2)+
     path(`M${x+52} ${y-40}v-32`,c,4)+star(x+26,y-92,6,i===s?sun:c);
 };
 plot(api,w,h,
   plane('M12 357V282L75 206L189 257L283 183L355 220L489 172L534 280V357Z','#26144bab','#8746a1')+
   repeat(29,j=>{
     const x=8+j*18,y=217+(j*111)%94;
     return plane(`M${x} 352V${y}h16V352Z`,j%2?'#291755':'#201342',plum,.65)+path(`M${x+5} ${y+6}V328`,ice,3,.57,'5 5');
   })+
   repeat(20,j=>star(22+(j*83)%498,4+(j*29)%128,j%3?2:5,j%2?ice:paper))+
   plane('M56 124A109 109 0 0 1 272 124Z','#ec528ecf',sun,1)+
   repeat(8,j=>path(`M${59+j*4} ${119-j*8}h${210-j*8}`,'#341143',j<3?5:2))+
   path('M11 359H537M21 366H526',pink,3)+
   city.map(tower).join('')+
   repeat(4,j=>path(`M${310+j*4} ${22+j*11}l${177-j*13} -${19-j*2}`,j===1?pink:plum,1.3,.73)));
 hero(92,1,132);
 label(14,41,76,45,abbr,35,'ogold');
 label(237,27,139,39,place,25,'ogold');
 label(257,65,99,28,origin,16,'oice');
 koMark(440,19,97,41);
 label(353,68,176,24,nearby,18);
 gauge(353,97,169,13);
 button(216,102,121,43,mem.sort?'↺ Fixed':'↓ Sort',()=>{mem.sort=!mem.sort},'osort','Order towers by available calls');
 aid('heal',8,102,53,43);
 aid('dispel',486,112,52,42);
 city.forEach((i,j)=>site(i,17+j*102,267-22*choices(i).length,94,75,'oroof',{html:tile(api,i,39)}));
 const p=Math.min(155,533/calls.length);
 calls.forEach((a,j)=>act(a,273+p*(j-calls.length/2)+3,378,p-6,62,'oneon',{vertical:true,icon:28,size:18}));
 return {w,h};
});

study(55,['Double Helix','Compatible calls',
 'One strand holds places and the other holds calls. A repeat key grows at the base when your last choice is still usable.',
 'Use Help at a friendly base. Select a different ally and hit Repeat. Try an enemy site to check the compatibility lock.',
 'Repeat uses the new destination. Incoming opens a fresh count, and position switches stay out of memory.'],api=>{
 const {hero,site,act,button,koMark,gauge,label,mem,row,s,idx,place,origin,abbr,nearby,icon,calls,send,tint,tone}=api;
 const w=465,h=573;
 const left=[15,90,35,90,15],right=[320,245,300,245,320];
 const ramp=(x,y,v,c)=>path(`M${x} ${y}C${x} ${y+46} ${v} ${y+36} ${v} ${y+79}`,c,3);
 plot(api,w,h,
   repeat(5,j=>{
     const a=left[j]+62,b=right[j]+62,y=135+j*79;
     const rope=repeat(8,n=>path(`M${a} ${y-16+4*n}L${b} ${y+16-4*n}`,j===idx?sun:tint(row[j]),1,.68));
     if(j===4)return rope;
     return rope+repeat(5,k=>ramp(a+12*k,y,right[j+1]+62-k*12,ice)+ramp(b-12*k,y,left[j+1]+62+k*12,pink));
   })+
   path('M8 79H160Q232 120 304 79H455',plum,2)+
   path('M77 465Q88 520 225 521Q371 521 389 465',plum,3)+
   star(228,169,14)+star(231,330,11)+star(230,414,16)+
   notch(left[idx]-5,98+idx*79,136,75,11,sun));
 hero(184,0,96);
 label(1,6,73,41,abbr,30,'ogold');
 label(65,10,124,35,place,23,'ogold');
 label(55,47,88,25,origin,16,'oice');
 label(283,7,173,25,nearby,17);
 gauge(292,42,156,16);
 koMark(2,183,80,51);
 lights(api,5,328,49,41,[0,46]);
 row.forEach((i,j)=>site(i,left[j],103+j*79,126,65,'ogene',{icon:28,size:16}));
 calls.forEach((a,j)=>{
   const p=[[],[2],[1,3],[0,2,4],[0,1,3,4],[0,1,2,3,4]][calls.length][j];
   act(a,right[p],103+p*79,129,65,'obond',{icon:32,size:18,on:()=>{
     if(a!=='Heading'&&a!=='Position')mem.echo=a;
     return send(a,s);
   }});
 });
 if(mem.echo&&calls.includes(mem.echo))button(116,499,233,61,icon(mem.echo,34)+' Repeat · '+mem.echo,()=>send(mem.echo,s),'orepeat','Use '+mem.echo+' at '+api.long(s),'--tone:'+tone(mem.echo));
 else label(92,501,281,49,mem.echo?mem.echo+' unavailable':'Use a call to enable repeat',18,'ohelix');
 return {w,h};
});

study(56,['Event Horizon','Handedness',
 'A portrait bends light above a dark horizon. Mirror the whole instrument to put the action cluster under your preferred hand.',
 'Tap Mirror beside the horizon. Choose one of the five points on the outside arc and call from the opposite bank.',
 'The player and nearby pressure stay together when the two banks trade sides.'],api=>{
 const {site,hero,act,koMark,label,gauge,button,row,mem,abbr,place,origin,nearby,calls,idx}=api;
 const w=610,h=444,flip=mem.flip;
 const at=(x,width)=>flip?w-width-x:x;
 const rim=[177,77,17,63,167];
 const halo=repeat(18,j=>{
    const t=j-8,c=j<6?pink:j<12?sun:paper;
    return path(`M19 ${264+t}Q${153+t*4} ${263+2*t} ${209+t} 193C${266+t} ${54+t} ${440-t} ${85-t*2} ${471+t} 183Q${502+t*2} 229 601 ${221+t}`,c,j%5?1:2,j%3?.55:.92);
 });
 const lens=plane('M174 261C197 84 377 32 478 184Q455 319 363 349Q274 381 174 261Z','#100724c7','#f178c5',2)+halo+
   repeat(22,j=>path(`M39 ${260+j}C187 ${261+j} 399 ${230+j*6} 593 ${221+j/3}`,j%3?sun:pink,1.4,.66))+
   repeat(32,j=>star(6+(73*j)%584,8+(41*j)%393,j%6?2:5,j%2?ice:paper))+
   path('M135 364Q282 453 443 305',pink,2)+path('M131 372Q295 456 451 303',plum,5,.8,'2 6')+
   star(162,265,16)+star(452,147,16)+star(512,230,11);
 plot(api,w,h,flip?'<g transform="translate(610 0) scale(-1 1)">'+lens+'</g>':lens);
 hero(at(276,148),92,148);
 label(at(281,144),12,144,31,nearby,19);
 gauge(at(278,151),49,151,13);
 koMark(at(448,103),22,103,43);
 label(at(196,76),147,76,38,abbr,32,'oice');
 label(at(271,166),265,166,42,place,31,'ogold');
 label(at(301,102),305,102,24,origin,16,'oice');
 button(at(283,124),369,124,50,'⇆ Mirror',()=>{mem.flip=!mem.flip},'omirror','Reverse the control banks');
 lights(api,at(176,47),273,47,47,[flip?-54:54,32]);
 row.forEach((i,j)=>site(i,at(rim[j],99),11+j*87,99,80,'ospark',{html:tile(api,i,38)}));
 const pitch=Math.min(114,359/calls.length);
 calls.forEach((a,j)=>{
   const t=j-(calls.length-1)/2,x=481-13*t*t;
   act(a,at(x,126),253+pitch*(t-.5)+3,126,pitch-6,'orift',{size:19,icon:31});
 });
 return {w,h};
});
})();
