// Original street-level studies. Layered terrain, masonry and foliage use a
// stable seed per stop. The scenes are illustrative, never navigation data.
function streetScene({map,index,owner}){
 const memo=streetScene.cache||(streetScene.cache=new Map()), key=map+'.'+index+'.'+owner;
 if(memo.has(key))return memo.get(key);
 const c=document.createElement('canvas');
 c.width=800;c.height=604;
 const g=c.getContext('2d',{alpha:false,willReadFrequently:true});
 g.scale(2,2);
 g.lineJoin='round';g.lineCap='round';
 let seed=(map*51+index+24)*198325;
 const r=(a=0,b=1)=>a+(b-a)*((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
 const pick=arr=>arr[Math.floor(r(0,arr.length))];
 function repeat(n,fn){for(let j=0;j<n;j++)fn(j)}
 function at(x,y,k,fn,angle=0,s=k){
  g.save();g.translate(x,y);g.rotate(angle);g.scale(s,k);fn();g.restore();
 }
 function paint(shape,color,ink,w=1){
  if(color){g.fillStyle=color;g.fill(shape)}
  if(ink){g.strokeStyle=ink;g.lineWidth=w;g.stroke(shape)}
 }
 function poly(pts,color,ink,w){
  const p=new Path2D();p.moveTo(pts[0],pts[1]);
  for(let j=2;j<pts.length;j+=2)p.lineTo(pts[j],pts[j+1]);
  if(color)p.closePath();
  paint(p,color,ink,w);
 }
 const path=(d,...rest)=>paint(new Path2D(d),...rest);
 const line=(x,y,a,b,color,w=1)=>poly([x,y,a,b],null,color,w);
 const box=(x,y,w,h,color)=>{g.fillStyle=color;g.fillRect(x,y,w,h)};
 const dot=(x,y,w,h,color)=>{g.fillStyle=color;g.beginPath();g.ellipse(x,y,w,h,0,0,7);g.fill()};
 function shade(v,colors){colors.forEach((s,i)=>v.addColorStop(i/(colors.length-1),s));return v}
 const grad=(a,b,...colors)=>shade(g.createLinearGradient(0,a,0,b),colors);
 const ray=(x,y,size,...colors)=>shade(g.createRadialGradient(x,y,0,x,y,size),colors);
 const glow=(x,y,size,col)=>dot(x,y,size,size,ray(x,y,size,col,col.slice(0,7)+'00'));
 const kind=[
  'roof tunnel ramp grave hut mid hut grave ramp tunnel roof hall steps top hall steps top',
  'stable lumber smith mine farm',
  'ship lighthouse tent ruins mid',
  'aid fort fort mine grave fort grave fort grave fort grave fort mine grave fort fort hut lord lord lord lord'
 ][map].split(' ')[index];
 const snow=map===3,sea=map===2,basin=map===1;
 const north=map===0&&(index<5||index>=11&&index<=13);
 const dusk=[0,3,4,6,9,10,14].includes(index)&&map===0||snow&&[4,5,9,12,15,18,20].includes(index)||sea&&index===2||basin&&index===1;
 const stone=snow?['#c7d0d3','#868f9f','#52627c']:['#d4b184','#946c55','#584555'];
 const flag={N:'#e7a822',H:'#d73936',A:'#2576d6',C:'#a448d9'}[owner]||'#e7a822';
 const bark='#392831',shadeWood='#673e32',oak='#a4693a',edge='#efb675';
 const [sky,horizon,far,hill,tree,earth]=dusk?
  (snow?['#324266','#ffbb89','#bb8c98','#776989','#243455','#d7cedf']:['#5f6095','#ffc87f','#bb8390','#815778','#363240','#d79048']):
  snow?['#386da1','#d3eef4','#99b6d0','#617f9e','#153555','#f6fdff']:
  sea?['#087ab2','#bcf5ef','#7fbdbd','#408e9d','#00585d','#ffdc9a']:
  basin?['#388cc2','#fff7cd','#a2bcc3','#759896','#194848','#abb64a']:
  north?['#5275ac','#fee8ba','#a898a5','#876773','#443349','#c99759']:
  ['#49799d','#ffe5ab','#979b9d','#5f7874','#1c4344','#9daa58'];
 const sun=index%2?r(45,108):r(288,360),sy=dusk?r(80,118):r(39,80);
 const viewX=[205,180,230,245,175,190,210,170,190,235,234,200,160,155,200,187,223];
 const x=map===0?viewX[index]:map===3?135+index*83%132:[158,230,167,232,203][index];
 const floor=sea?199:192;
 // Sky, backlit cloud banks and ridges.
 box(0,0,400,205,grad(0,147,sky,dusk?'#e59b94':sea?'#82dbec':'#afcfde',horizon));
 glow(sun,sy,128,'#fff2b2c9');
 dot(sun,sy,dusk?13:9,dusk?13:9,'#fff9d9');
 repeat(17,()=>{
  const cx=r(-35,440),cy=r(18,125),width=r(24,100);
  at(cx,cy,width/94,()=>{
   const col=grad(-20,2,dusk?'#fff2bcab':'#fffbe8ad',dusk?'#c58482a0':'#dae5e6a8');
   const outline=[-54,0];
   repeat(22,j=>outline.push(-54+j*5,-r(.42,1)*Math.sin(Math.PI*j/22)**2*r(5,19)));
   poly(outline.concat(61,1),col);
   repeat(4,()=>dot(r(-35,35),r(-2,3),r(15,32),r(.4,1.4),'#fff6dd66'));
  });
 });
 repeat(5,j=>{
  const a=sun+(sun>190?-1:1)*(j*9+12),b=sy+r(0,21);
  path('M'+a+' '+b+'q3 -1 5 2q1 -3 5 -4',null,'#4a3e4caa',r(.6,1.1));
 });
 function ridge(high,base,color,light){
  let j=-70;
  const peaks=[];
  while(j<500){
   const h=r(high,base-14),wide=r(57,134);
   peaks.push([j,h,wide]);
   j+=r(51,100);
  }
  for(const [cx,cy,w] of peaks){
   const slope=(a,b)=>{const f=r(.05,.19);return [cx+w*a,cy+(base-cy)*(b+f)]};
   const left=[cx,cy];
   const right=[cx,cy];
   for(let j=1;j<=10;j++){left.push(...slope(-j/10,j/10));right.push(...slope(j/10,j/10))}
   poly([...left,cx-w,base+18,cx+w,base+18],grad(cy,base,color,horizon));
   poly([...right,cx+w,base+18,cx,base+8,...slope(-.11,.57),...slope(.03,.38),...slope(-.07,.17)],grad(cy,base,light,horizon));
   if(snow){
    const cut=base-cy;
    poly([cx,cy,...left.slice(2,8),cx-.23*w,cy+.32*cut,cx-.28*w,cy+.49*cut,cx-.10*w,cy+.22*cut,cx-.07*w,cy+.39*cut,cx,cy+.23*cut,cx+.18*w,cy+.41*cut,cx+.14*w,cy+.26*cut,...right.slice(4,6),...right.slice(2,4)],dusk?'#ffe6cfff':'#ffffffdc');
   }
  }
 }
 ridge(snow?19:sea?95:61,159,far,dusk?'#776083':hill);
 ridge(snow?70:103,170,hill,tree);
 box(0,103,400,71,grad(103,174,horizon+'00',horizon+'98'));
 function pine(x,y,s,color=tree){
  at(x,y,s,()=>{
   box(-.9,-49,1.8,49,bark);
   for(let j=9;j>=1;j--){
    const a=j*4.3-52,w=2+j*.99;
    const pts=[0,a-8];
    repeat(10,i=>pts.push((i-5)*w/5,a+r(-2.5,2.3)));
    poly(pts.concat(w,a+1),color);
    poly([0,a-8,-w,a,-w*.49,a-1,-w*.65,a+1,-w*.15,a-2],snow?'#f5faffb8':'#ebdc8c3e');
   }
  });
 }
 function oakTree(x,y,s){
  at(x,y,s,()=>{
   poly([-5,0,-3,-28,-24,-54,-5,-41,1,-66,4,-32,21,-51,3,-20,6,0],bark);
   repeat(11,()=>{
    const a=r(-27,26),b=-47-r(0,17)+Math.abs(a)*.54,w=r(8,20);
    dot(a,b,w,w*.81,grad(b-w,b+w,dusk?'#d19b4d':'#a1bd4e',dusk?'#854a3b':'#496c3d',tree));
    repeat(7,()=>dot(a+r(-w*.81,w*.81),b-r(1,w*.75),r(2,7),r(1,4),'#ffe78244'));
   });
  });
 }
 function palm(x,y,s){
  at(x,y,s,()=>{
   path('M-4 0Q13 -67 -5 -99L-2 -101Q19 -65 6 0Z',grad(0,-99,'#452e37','#af7346','#795737'));
   repeat(12,j=>line(5+Math.sin(j*.29)*3,-j*7,0+Math.sin(j*.29)*3,-j*7+1,'#2e232b66',2));
   repeat(11,j=>{
    at(-4,-96,r(.64,1.17),()=>{
     const foliage=pick([tree,'#235c46','#398552','#174639','#44823c']);
     path('M-4 1Q22 -12 55 9Q24 -7 -4 1',foliage);
     repeat(13,k=>{
      const a=k*4,b=(a-21)**2/65-5,l=Math.sin(k*.225)*r(8,19);
      poly([a,b,a+l*.75,b+l,a+6,b+2],foliage);
     });
    },(j%5)*.51-.84,j%2?1:-1);
   });
  });
 }
 function treeline(y,color,amp){
  let pts=[-10,y+25];
  repeat(117,i=>pts.push(i*3.55,y+Math.sin(i/9)*4-r(1,amp)));
  poly(pts.concat(415,y+25),color);
 }
 treeline(153,hill,11);treeline(164,tree,17);
 if(!sea)repeat(27,j=>pine(j*16,177,r(.27,.93)));
 box(0,140,400,48,grad(140,188,horizon+'00',horizon+'b8'));
 // Shoreline, valley floor and winding route to the landmark.
 function water(a,b){
  box(0,a,400,b-a,grad(a,b,sea?'#24678b':'#4e788f',sea?'#1cbcbf':'#74b2c0',sea?'#a5ead5':'#9ebbbc'));
  repeat(160,()=>{const a1=r(0,400);dot(a1,r(a,b),r(1,17),r(.2,1.2),Math.abs(a1-sun)<30?'#fffbd7ae':'#d1fff96b')});
 }
 if(sea){
  water(161,302);
  path('M0 178 C128 182 238 169 307 196 Q332 208 400 191V310H0Z',grad(180,302,earth,'#dea567','#704b45'),'#cdf7ec',3);
 }else{
  path('M-10 153Q106 186 202 171T420 155V310H-10Z',grad(165,306,earth,snow?'#b0c6dd':dusk?'#bd6535':'#8d943e',snow?'#5e78a1':'#343e2b'));
  if(basin&&[0,2].includes(index)||snow&&index===6){
   water(174,225);
   path('M-5 181Q207 167 278 196T435 228V318H-5Z',grad(182,302,earth,snow?'#7399bf':'#5b6a31'));
  }
 }
 const bend=(index%2?-1:1)*(.45+(index%5)*.2);
 const roadX=t=>x+((index%3===0?239:index%3===1?171:209)-x)*t+bend*Math.sin(t*5)*31;
 const roadW=t=>13+t*t*117+t*13;
 function route(scale,color){
  const pts=[],back=[];
  repeat(54,j=>{
   const t=j/50,y=floor+t*(302-floor),m=roadX(t),w=roadW(t)*scale+r(-3,3);
   pts.push(m-w,y);back.unshift(m+w,y);
  });
  poly(pts.concat(back),color);
 }
 route(1.09,snow?'#e7f2ff':'#62493574');
 route(1,grad(188,305,snow?'#98b3cb':'#d19759',snow?'#d5dffa':'#e1ae6b',snow?'#90acd2':'#956148'));
 repeat(710,()=>{
  const t=r(),m=roadX(t),w=roadW(t),y=floor+t*(302-floor),a=r(0,400);
  const onRoad=Math.abs(a-m)<w;
  dot(a,y,r(.65,5)*(t+.25),r(.22,.82),onRoad?pick(['#ffe4ae6e','#1b253921']):pick(['#ffecaa6e','#0b302d44']));
 });
 function rock(x,y,s){
  at(x,y,s,()=>{
   poly([-13,0,-9,-9,0,-15,9,-10,13,0,6,2],stone[2]);
   poly([-13,0,-9,-9,0,-15,5,-9,-4,-4],stone[1]);
   poly([-10,-7,-9,-10,0,-15,9,-10,1,-7,-2,-9],snow?'#fff':stone[0]);
  });
 }
 const forest=sea?palm:basin?oakTree:pine;
 repeat(6,j=>forest(j%2?400-r(4,72):r(4,68),sea?209:r(175,205),r(.55,sea?1:1.8)));
 // Reusable building elements, all anchored at the ground.
 function shadow(w){dot(0,0,w,w*.105,'#20192a55')}
 function pennant(h=57){
  line(0,0,0,-h,bark,2.8);line(-1,0,-1,-h,edge,.8);
  dot(0,-h-2,2,2,'#f8bd5e');
  at(0,-h,1,()=>{
   path('M0 1C13 -6 19 9 42 3L33 13L41 22Q25 25 19 21Q12 15 0 19Z',flag,'#4d334751',1.2);
   path('M1 2Q7 -1 15 2V18Q8 16 1 18Z','#ffffff38');
   path('M12 10L18 5L24 13L18 17Z','#fff2bc');
  });
 }
 function lantern(a,b){
  glow(a,b,18,'#ff8d2aab');box(a-2.5,b-5,5,10,bark);box(a-1.65,b-3,3.3,6,'#fff29b');glow(a,b,6,'#ffba59bc');
 }
 function brick(x,y,w,h){
  box(x,y,w,h,grad(y,y+h,...stone));
  repeat(Math.ceil(h/7),j=>{
   const q=y+j*7;line(x,q,x+w,q,'#251e3544',.8);
   for(let a=x+j%2*6;a<x+w;a+=13){
    line(a,q,a,q+6,'#29213850',1);
    box(a,q+1,Math.min(w+x-a,12),5,pick(['#32345029','#fbe2c139','#ffffff0a']));
   }
  });
 }
 function gate(w,h){
  at(0,0,w/20,()=>{
   path('M-20 0V-24A20 20 0 0 1 20 -24V0',grad(-41,0,'#101321','#432e35','#976452'),stone[0],5);
   repeat(12,j=>{
    const a=j/11*Math.PI;
    line(18*Math.cos(a),-24-18*Math.sin(a),23*Math.cos(a),-24-23*Math.sin(a),stone[2],1);
   });
   box(-16,-30,32,2,bark);
   if(h)repeat(8,j=>poly([j*4-16,-31,j*4-12,-31,j*4-14,-20+r(-3,3)],bark));
   lantern(-26,-24);lantern(26,-24);
  });
 }
 function roof(w,h,top){
  poly([-w,0,0,-h,w,0],grad(-h,0,top||'#944433',bark),bark,2);
  poly([-w,0,0,-h,6,0],'#ffb46349');
  for(let j=7;j<h;j+=6){const a=w*(1-j/h);line(-a,-j,a,-j,'#fecc8059',1.3)}
  line(-w,0,0,-h,snow?'#f7ffff':edge,snow?4:1.5);
  line(-w,0,w,0,snow?'#f5faff':oak,3);
 }
 function turret(w,h,style){
  brick(-w,-h,w*2,h);
  box(0,-h,w,h,'#1717354f');
  repeat(Math.floor(h/23),j=>{box(-7,-h+j*22+7,4,11,bark);box(-6,-h+j*22+8,1.8,6,'#ffc266')});
  box(-w-4,-h-7,2*w+8,10,bark);
  box(-w-2,-h-5,2*w+4,4,oak);
  if(style===0){
   repeat(5,j=>brick(-w-4+j*(2*w+2)/5,-h-16,6,10));
   if(snow)line(-w-4,-h-7,w+4,-h-7,'#eff9ff',2);
  }else{
   at(0,-h-5,1,()=>roof(w+9,style===1?w+15:w*1.9,snow?'#314b71':north?'#a14031':'#286574'));
  }
 }
 function fort(variant){
  shadow(110);
  const v=variant===5?0:variant%3;
  const h=variant===17?110:variant%2?91:70;
  at(v===1?-18:12,-34,.87,()=>{turret(26,h,v===0?2:0);at(0,-h-(v===0?50:13),.7,()=>pennant(39))});
  brick(-75,-55,150,55);
  box(-75,-41,150,3,shadeWood);
  repeat(9,j=>brick(j*17-75,-62,9,8));
  for(const j of [-1,1])at(j*67,1,j===1?.9:1,()=>turret(19,h+j*12,v));
  gate(21,true);
 }
 function house(kind){
  shadow(99);
  const tile=kind==='farm'||north?'#a3422e':snow?'#58617c':map===0?'#155874':'#70483a';
  if(kind==='smith'){
   brick(26,-118,23,82);box(23,-118,29,6,bark);
   repeat(10,j=>dot(36+j*2+Math.sin(j)*4,-123-j*5,6+j*.6,6+j*.6,'#44445933'));
  }
  box(-60,-58,128,58,grad(-58,0,'#3e2425','#9a5834'));
  repeat(29,j=>line(j*4.5-60,-55,j*4.5-60,0,'#fbd78c3d',.85));
  poly([-80,-54,-28,-101,33,-101,80,-54],grad(-99,-54,tile,bark),bark,2);
  repeat(8,j=>line(31+j*5,-100+j*5,33+j*5+8,-100+j*5,'#ffdb9944',1));
  line(-70,-54,78,-54,snow?'#fff7f6':edge,3);
  box(-49,-56,55,56,grad(-56,0,bark,'#382428'));
  if(kind==='smith'){
   glow(-22,-10,34,'#ff5a11');box(-41,-10,40,10,shadeWood);
   repeat(11,()=>dot(r(-39,-7),r(-19,-10),r(.7,2),r(1,6),'#ffcf4b'));
  }else{
   for(let i=0;i<2;i++){
    const a=-49+i*26;
    box(a,-31,25,30,oak);
    line(a,-31,a+24,0,edge,3);line(a,0,a+24,-31,edge,3);
   }
  }
  for(const a of [-58,-50,-23,4,58]){
   box(a,-58,5,58,shadeWood);line(a,-55,a,-3,edge,1.6);
  }
  at(-20,-56,1,()=>roof(48,44,tile));
  box(19,-39,24,20,bark);
  repeat(6,j=>box(22+j%3*7,-36+Math.floor(j/3)*8,5,6,'#ffb450'));
  lantern(10,-29);glow(33,-32,24,'#ffbb4a7c');
  at(61,0,.72,()=>pennant(63));
  if(kind==='hut'&&map===0){
   at(-21,-71,1,()=>{
    dot(0,0,11,11,shadeWood);dot(0,0,9,9,flag);
    poly([-1,-7,-5,2,0,1,-2,7,6,-3,1,-2,3,-7],'#ffe878');
    glow(0,0,16,'#ff911c52');
   });
   at(88,0,.85,()=>{
    brick(-11,-13,22,13);glow(0,-25,29,'#f65c0ead');
    path('M-8 -14Q-12 -20 -7 -32L-4 -26 1 -42 9 -22Q10 -17 6 -14Z','#fe852d');
    poly([-5,-14,1,-31,5,-14],'#ffe994');line(-12,-13,12,-13,bark,4);
   });
  }
  if(kind==='lumber'){
   repeat(9,j=>{
    const a=56+j%3*15,b=-5-Math.floor(j/3)*12;
    dot(a,b,8,8,bark);dot(a,b,6,6,edge);dot(a,b,3,3,oak);
   });
  }
 }
 function mine(){
  shadow(128);
  repeat(30,()=>{const a=r(-82,83);rock(a,Math.min(-4,-r(0,48)+.39*Math.abs(a)-23),r(2,4.6))});
  brick(-39,-73,78,73);
  gate(28,false);
  box(-47,-68,94,7,shadeWood);
  for(const a of [-1,1]){
   line(a*38,-61,a*41,0,bark,7);line(a*38,-61,a*41,0,oak,4);
   line(a*17,-65,a*36,-45,bark,6);
  }
  at(-5,-94,1,()=>pennant(38));
 }
 function memorial(){
  shadow(81);
  repeat(14,j=>{
   const a=r(-102,106);
   at(a,(j-9)*1.6,.6+j*.034,()=>{
    path('M-8 0V-16Q0 -30 8 -16V0Z',stone[1],stone[0],1);
    box(-6,-13,10,1.5,stone[2]);box(-4,-10,6,1,stone[2]);
   },r(-.14,.14));
  });
  if(snow&&index===8){
   brick(-30,-8,60,9);
   brick(-5,-74,10,67);brick(-35,-73,70,10);
   at(0,-73,.65,()=>pennant());
   for(const a of [-24,24]){line(a,-63,a,-45,bark,1);lantern(a,-43)}
  }else{
   brick(-32,-12,64,13);brick(-24,-23,48,11);
   poly([-15,-23,-10,-72,0,-90,10,-72,15,-23],stone[0]);
   poly([0,-90,10,-72,15,-23,0,-23],stone[2]);
   poly([-7,-57,0,-66,7,-57,0,-48],flag,edge,2);
   glow(0,-57,16,'#fef09fcc');
   at(38,-1,.84,()=>pennant(70));
  }
 }
 function wreck(){
  at(0,0,1,()=>{
   shadow(117);
   poly([-103,-54,-68,-38,-22,-38,1,-31,34,-34,45,-49,95,-64,71,-10,55,-3,-68,-3],grad(-52,2,oak,bark),shadeWood,4);
   repeat(5,j=>path('M'+(-99+j*7)+' '+(-50+j*8)+'Q-3 '+(-18+j*6)+' '+(91-j*5)+' '+(-54+j*9),null,edge+'9a',1.6));
   for(const a of [-1,1]){
    const h=a===1?145:106;
    at(23*a,-29,a>0?1:.77,()=>{
     box(-3,-h+26,6,h-26,shadeWood);
     line(-51,1,0,-h+26,bark,.8);
     line(50,1,0,-h+26,bark,.8);
     line(-34,-h+43,35,-h+43,shadeWood,3);
     at(0,-h+43,1,()=>{
      path('M-31 0H33Q20 25 39 51L24 48L19 35L18 47L-5 53L-8 43L-10 53L-29 54Q-40 23 -31 0',grad(0,52,'#fff2bf','#d39260','#fcefaf'));
      path('M6 4Q-1 30 10 45L-9 42L-13 5Z',flag+'bb');
     });
    },a<0?-.26:.05);
   }
   at(30,-136,.8,()=>pennant(22));
  },.08);
 }
 function tent(){
  shadow(88);
  for(const a of [-1,1])line(-a*53,0,a*11,-109,bark,4);
  poly([-66,0,1,-97,68,0],grad(-85,0,'#edc592','#bb7751','#734440'),bark,2);
  poly([-25,0,0,-62,24,0],bark);
  poly([-59,-11,-43,-34,-28,-20,-16,-34,-22,-11],flag);
  poly([58,-11,42,-34,27,-20,15,-34,22,-11],flag);
  lantern(16,-18);
  at(2,-91,.83,()=>pennant(34));
 }
 function ruin(){
  shadow(94);
  for(const a of [-1,1]){
   brick(a*57-14,-72,28,72);
   brick(a*57-19,-80,38,8);
   brick(a*57-18,-12,36,12);
   brick(a*57-17,-96,34,16);
   line(a*57,-16,a*57,-71,'#ffe3a265',3);
   repeat(6,j=>dot(a*54+r(-13,13),-90+j*2,9,r(3,7),tree));
  }
  path('M-75 -99L-16 -135L43 -108H-29L-23 -93H-75Z',stone[0],stone[2],2);
  path('M-75 -95H-32M-12 -107L34 -100M-75 -92L-56 -100',null,stone[1],4);
  at(-3,0,1,()=>pennant(69));
  repeat(8,()=>rock(r(-73,76),r(1,12),r(.6,1.7)));
 }
 function windmill(){
  shadow(48);poly([-22,0,-13,-85,11,-85,23,0],grad(-87,0,'#fff1c2','#986842'));
  at(0,-81,1,()=>roof(22,22));
  at(-2,-77,1,()=>{
   repeat(4,j=>at(0,0,1,()=>{
    line(0,0,0,47,shadeWood,3);box(2,10,12,36,'#fff3bc');
    repeat(6,k=>line(0,10+k*7,14,10+k*7,oak,.95));
   },j*Math.PI*.5+.55));
   dot(0,0,5,5,bark);
  });
 }
 function timberRamp(){
  at(31,-42,.79,()=>{turret(26,81,north?0:1);at(0,-91,.75,()=>pennant(38))});
  const rail=(s,u)=>[26-73*u+s*(32+34*u),-44+46*u];
  const shape=[...rail(-1,0),...rail(1,0),...rail(1,1),...rail(-1,1)];
  poly([-113,3,31,-92,90,-61,123,-4],stone[2]);
  repeat(9,j=>rock(36+j*8,-r(9,31),r(1,2.2)));
  poly(shape,grad(-41,0,shadeWood,'#be7d49'),bark,2);
  repeat(15,j=>line(...rail(-1,j/15),...rail(1,j/15),bark,1.1));
  for(const s of [-1,1]){
   line(...rail(s,0),...rail(s,1),edge,2);
   repeat(6,j=>{
    const [a,b]=rail(s,j/5);
    line(a,b,a,b-14-j,bark,4);line(a,b,a,b-14-j,oak,2);
    if(j===5)lantern(a,b-21);
   });
   line(26+s*32,-57,-47+s*66,-16,shadeWood,3);
  }
 }
 function rooftop(){
  shadow(118);
  at(-42,-44,.72,()=>turret(34,111,north?0:1));
  at(68,-40,.61,()=>turret(21,88,north?0:2));
  brick(-111,-48,219,49);gate(15,true);
  if(north){
   line(-121,-52,120,-52,bark,9);
   repeat(16,j=>{const m=j*15-114;poly([m,-51,m+5,-70-j%3*4,m+14,-52],shadeWood,bark,1.1);poly([m,-58,m+5,-75-j%3*3,m+9,-58],edge)});
  }else{
   at(0,-42,1,()=>roof(131,45,'#226275'));
   repeat(8,j=>{const m=j*24-84;line(m,-38,m,-3,oak,3)});
  }
  at(5,north?-57:-87,1.17,()=>pennant(62));
 }
 function bridge(){
  const span=u=>[x+(200-x)*u+8*Math.sin(3*u),19+118*u*u,204+105*u];
  for(let j=0;j<19;j++){
   const u=(Math.exp(j/12)-1)/(Math.exp(19/12)-1),v=(Math.exp((j+1)/12)-1)/(Math.exp(19/12)-1);
   const [a,w,b]=span(u),[c,z,d]=span(v);
   poly([a-w,b,a+w,b,c+z,d,c-z,d],j%2?oak:'#a9754d',shadeWood,.9);
   line(a-w,b+1,a+w,b+1,edge,.7);
   for(const k of [-1,1])dot(a+k*w*.86,b+1.6,.8+u,.35+u,bark);
  }
  for(const k of [-1,1]){
   let prev;
   for(const t of [0,.14,.36,.66,1]){
    const [a,w,b]=span(t),m=a+k*w,n=b-12-36*t;
    line(m,n-2,m,b+6,shadeWood,4+9*t);line(m-1,n-2,m-1,b+3,oak,2+4*t);
    if(snow)dot(m,n-2,3+t*7,1+t*2,'#fff');
    if(prev)path('M'+prev.join(' ')+'Q'+(m+prev[0])/2+' '+(n+7)+' '+m+' '+n,null,bark,1+t*3);
    prev=[m,n];
   }
  }
 }
 function stairs(){
  at(33,-48,.72,()=>house('steps'));
  repeat(10,j=>{
   const a=20-5*j,w=34+5*j,h=-52+5*j;
   box(a-w,h,w*2,6,shadeWood);box(a-w,h,w*2,2,edge);
  });
  for(const a of [-1,1]){
   line(26+a*41,-82,-26+a*81,-24,oak,5);
   repeat(4,j=>line(26+a*41+j*(-17+a*13),-82+j*19,26+a*41+j*(-17+a*13),-50+j*19,bark,3));
  }
 }
 function bastion(){
  shadow(100);
  turret(33,index===11?127:110,[1,11,15].includes(index)?0:2);
  at(4,index===1?-124:-133,.76,()=>pennant(38));
  if(kind==='lighthouse'){gate(15,true);return}
  at(0,0,1,()=>{
   repeat(15,j=>{
    const a=j*12-93,h=29+r(0,11);
    poly([a,0,a,-h,a+5,-h-9,a+11,-h,a+11,0],grad(-45,0,oak,bark),bark,1);
    line(a+2,-h,a+2,-3,oak,1.5);
   });
   line(-96,-18,89,-18,bark,6);
  });
 }
 // One composition per landmark. A flag-room interior is lit by the valley
 // beyond the arch. The towers and bunkers have separate silhouettes.
 at(x,floor,r(.87,1.03),()=>{
  if(kind==='grave'){
   if(index===4||index===10||index===7)at(index===4?75:-68,-2,.6,()=>turret(24,84,index===10?0:1));
   memorial();
  }
  else if(kind==='ship')wreck();
  else if(kind==='tent'){at(-73,-6,.61,tent);tent()}
  else if(kind==='ruins')ruin();
  else if(kind==='mid'){
   if(!sea){
    at(-94,-12,.45,()=>fort(1));
    at(109,-9,.36,()=>fort(2));
   }
   shadow(51);brick(-22,-6,44,6);brick(-13,-13,26,7);
   at(0,-11,1.48,()=>pennant(72));
  }
  else if(kind==='steps')stairs();
  else if(kind==='ramp')timberRamp();
  else if(kind==='roof')rooftop();
  else if(kind==='lighthouse')bastion();
  else if(['top','tunnel','mine'].includes(kind)){
   if(kind==='top')at(-7,-67,.62,bastion);
   mine();
  }
  else if(kind==='lord'){
   if(index===17||index===19)fort(index);
   else if(index===20){at(-60,-14,.68,()=>turret(24,124,0));at(62,-13,.69,()=>turret(24,124,0));house('keep')}
   else{at(-65,-7,.7,tent);at(66,-5,.62,tent);tent()}
   for(const a of [-83,84]){
    box(a,-99,3,99,bark);line(a-18,-86,a+20,-86,edge,3);
    poly([a-15,-84,a+16,-84,a+16,-39,a,-29,a-15,-39],flag,edge,1.4);
    poly([a-10,-63,a,-78,a+11,-63,a,-47],edge);
    lantern(a,-18);
   }
  }
  else if(kind==='fort'){
   if(index>=9){if(index!==11)at(50,-12,.67,()=>turret(31,117,index===14?1:0));bastion()}
   else fort(index);
  }
  else if(kind==='hall'){
   at(5,0,.62,()=>fort(index));at(0,6,1.46,()=>pennant(68));
  }
  else{
   if(kind==='farm')at(101,-19,1.12,windmill);
   if(kind==='stable')at(-64,-7,.58,()=>house('stable'));
   house(kind);
   if(kind==='aid'){
    box(-45,-42,22,22,'#efeae1');box(-36,-39,5,16,'#c1463b');box(-41,-34,15,5,'#c1463b');
   }
  }
 },0,index%2?1:-1);
 const crossing=kind==='smith'||snow&&index===6||sea&&index===4;
 if(crossing){
  water(206,302);bridge();
  for(const side of [1,-1])at(side>0?0:400,0,1,()=>{
   path('M-4 215Q25 223 43 259Q83 268 144 310H-4Z',grad(223,302,earth,snow?'#5e78a1':sea?'#ab855d':'#49562a'),'#d7f9ec',1.3);
  },0,side);
 }
 if(kind==='hall'){
  path('M0 0H400V302L322 247V165C322 98 275 58 200 45C125 58 78 98 78 165V247L0 302Z',grad(0,240,'#121326','#65443e','#281f2c'),bark,8);
  path('M77 242V158Q86 63 200 45Q311 60 323 158V242',null,oak,9);
  for(const a of [48,350]){
   box(a-16,0,32,244,shadeWood);box(a-12,0,6,244,oak);
   poly([a-22,10,a+22,10,a+22,119,a,142,a-22,119],flag,edge,3);
   poly([a-14,75,a,47,a+14,75,a,101],edge);
   at(a,184,2,()=>lantern(0,0));
  }
 }else{
  for(const side of [1,-1]){
   const off=side>0?0:400;
   if(!snow||index%2===0)forest(off+side*r(2,21),249,r(sea?1.5:2,sea?2.2:3.5));
   else pine(off+side*r(0,45),247,r(2.6,4.1));
   at(off,0,1,()=>{
    if(!sea&&index%3!==1&&!crossing){
     const post=j=>[112-j*39,213+j*25];
     repeat(2,k=>line(113,192+k*11,-5,236+k*16,shadeWood,4));
     repeat(4,j=>{
      const [a,b]=post(j);
      box(a-2,b-28-j*7,5+j,28+j*7,shadeWood);
      box(a-2,b-28-j*7,2,28+j*7,oak);
      if(snow)dot(a,b-28-j*7,6,2.2,'#f6fcff');
     });
    }
    repeat(16,j=>{
     const b=r(235,312),a=r(0,crossing?Math.max(8,(b-239)*1.3):95);
     if(j%3===0)rock(a,b,r(.48,1.7));
     if(snow){dot(a,b+r(4,10),r(12,34),r(3,8),'#eefaff95');return}
     repeat(sea?8:18,()=>{
      const x=a+r(-12,12),h=r(4,sea?42:23),d=r(-h,h)*.64;
      poly([x,b,x+d,b-h,x+r(1,sea?13:5),b],pick([tree,'#aaad51','#4d7936','#192d2c']));
      if(r()<.12)dot(x+d,b-h,1.8,1.4,pick(['#ffab3a','#ffedd3','#ff6246']));
     });
    });
   },0,side);
  }
 }
 if(snow)repeat(135,()=>dot(r(0,400),r(0,302),r(.2,1.15),r(.2,1.2),'#ffffffe0'));
 // A touch of low sun unifies the layers. Canvas pixels stay in the local
 // preview and require no external assets or capture permissions.
 glow(sun,sy,dusk?163:123,dusk?'#ffbc5aa0':'#fff4c962');
 box(0,0,400,302,ray(200,145,247,'#36323500','#23213700','#0d162253'));
 const svg='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 302" width="400" height="302" aria-hidden="true"><image width="400" height="302" href="'+c.toDataURL('image/jpeg',.91)+'"/></svg>';
 if(memo.size>=48)memo.delete(memo.keys().next().value);
 memo.set(key,svg);
 return svg;
}
