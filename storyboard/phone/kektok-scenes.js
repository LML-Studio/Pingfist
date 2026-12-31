// KekTok's little stage. A complete frame depends only on the clip and its clock.
// The caller maps these 376 x 640 design units onto the canvas or atlas cell.
function paintKekScene(ctx,index,phase){
 const g=ctx,t=phase-Math.floor(phase),tau=2*Math.PI,A=t*tau;
 const {sin,cos,abs,min,max,pow}=Math,ink='#241830',milk='#fff5cf',snow='#fffdf0',gold='#ffc434';
 const frac=x=>x-Math.floor(x), sat=x=>min(1,max(0,x));
 function ease(a,b,x=t){const u=sat((x-a)/(b-a));return u*u*(3-2*u)}
 const arc=(a,b)=>{const q=sat((t-a)/(b-a));return 4*q*(1-q)};
 const beat=(a,w)=>Math.exp(-(((t-a)/w)**2));
 function at(x,y,a,s,fn,sy=s){
  g.save();g.translate(x,y);g.rotate(a);g.scale(s,sy);fn();g.restore();
 }
 function fade(op,fn){if(op<=0)return;g.save();g.globalAlpha*=sat(op);fn();g.restore()}
 function grad(y,h,...colors){
  const v=g.createLinearGradient(0,y,0,y+h);
  colors.forEach((c,i)=>v.addColorStop(i/(colors.length-1),c));return v
 }
 function draw(p,c,o,w){
  if(c){g.fillStyle=c;g.fill(p)}
  if(o){g.strokeStyle=o;g.lineWidth=w;g.stroke(p)}
 }
 function path(d,c,o=ink,w=3){draw(new Path2D(d),c,o,w)}
 function e(x,y,rx,ry,c,o=ink,w=3,a=0){
  const p=new Path2D();p.ellipse(x,y,rx,ry,a,0,tau);draw(p,c,o,w)
 }
 function box(x,y,b,h,r,c,o=ink,w=3){
  const p=new Path2D();p.roundRect(x,y,b,h,r);draw(p,c,o,w)
 }
 function ln(x,y,X,Y,c,w){g.strokeStyle=c;g.lineWidth=w;g.beginPath();g.moveTo(x,y);g.lineTo(X,Y);g.stroke()}
 function limb(x,y,X,Y,c,w){ln(x,y,X,Y,ink,w+5);ln(x,y,X,Y,c,w)}
 function fill(x,y,w,h,c){g.fillStyle=c;g.fillRect(x,y,w,h)}
 function glow(x,y,r,c){
  const v=g.createRadialGradient(x,y,0,x,y,r);v.addColorStop(0,c);v.addColorStop(1,'#ffae6200');
  fill(x-r,y-r,2*r,2*r,v)
 }
 function star(x,y,s,c=milk){
  at(x,y,0,s,()=>path('M0 -1 Q.08 -.1 .8 0 Q.08 .1 0 1 Q-.08 .1 -.8 0 Q-.08 -.1 0 -1',c,null))
 }
 function burst(x,y,u,s,c=gold){
  if(u<0||u>=1)return;
  for(let i=0;i<13;i++){
   const a=i*2.4,d=s*(.24+.76*u)*(1+.18*cos(i*67));
   const X=x+d*cos(a),Y=y+d*sin(a)+u*u*19;
   if(i%3===0)star(X,Y,(1-u)*16,c);
   else ln(X,Y,X+cos(a)*20*(1-u),Y+sin(a)*20*(1-u),i%2?milk:c,(1-u)*5)
  }
 }
 function eye(x,y,r,dx,dy,open=1,col=ink){
  if(open<.16){path('M'+(x-r)+' '+y+'q'+r+' -7 '+(2*r)+' 0',null,ink,3);return}
  at(x,y,0,r/10,()=>{
   e(0,0,10,13,snow,ink,2);e(dx,dy,6.2,8.6,col,null);
   e(dx+1,dy+1,4,6,ink,null);e(dx-1.4,dy-3.5,2.45,2.45,snow,null)
  },r*open/10)
 }
 function mouth(x,y,sz,h){
  at(x,y,0,sz,()=>{
   path('M-12 -2 Q0 1 12 -2 Q10 12 0 12 Q-10 12 -12 -2Z',ink,ink,2);
   path('M-7 7 Q0 2 7 7 Q0 14 -7 7','#ff7780',null)
  },h)
 }
 function hand(x,y,r,c,angle=0){
  at(x,y,angle,r/10,()=>{
   box(-10,-9,20,19,7,c,ink,2.4);
   path('M-6 -4 C-15 -8 -17 1 -9 3 L-6 4',c,ink,2);
   ln(-3,-6,-3,-2,ink,1.2);ln(3,-6,3,-2,ink,1.2);ln(-6,6,5,6,'#61293d55',2)
  })
 }
 function wheel(x,y,r,turn,wood){
  at(x,y,turn,r/40,()=>{
   e(0,0,40,40,wood?'#834031':'#271d37',ink,3);
   for(let j=0;j<12;j++)at(0,0,j*tau/12,1,()=>ln(-3,-37,4,-35,wood?'#efa345':'#584562',4));
   e(0,0,29,29,wood?'#4d2531':'#9aadbf',ink,3);
   e(0,0,24,24,wood?'#391e31':'#29314b',ink,1);
   for(let j=0;j<6;j++)at(0,0,j*tau/6,1,()=>limb(0,-23,0,-7,wood?'#d88436':'#ffd05b',5));
   e(0,0,11,11,gold);e(0,0,4,4,'#b44823',ink,1.6)
  })
 }
 function haze(){
  fill(0,0,376,90,grad(0,90,'#130e31c4','#130e3100'));
  fill(0,405,376,235,grad(405,235,'#140d2a00','#110d2cdc','#08091c'))
 }
 function bottle(x,y,s,a,liquid,level){
  at(x,y,a,s,()=>{
   path('M-7 -29H7V-10C7 -6 22 1 22 15C22 42 -22 42 -22 15C-22 1 -7 -6 -7 -10Z','#c1fbffa1',ink,2.8);
   g.save();g.clip(new Path2D('M-6 -10C-6 -5 -19 1 -19 15C-19 38 19 38 19 15C19 1 6 -5 6 -10Z'));
   at(0,11,-a,1,()=>{const top=23-level*34;fill(-34,top,68,64,grad(top,34,liquid,'#7d2169'));e(0,top,27,3,liquid,null)});
   g.restore();box(-10,-27,20,5,2,'#75e7df',ink,2);
   path('M-11 5Q-19 14 -13 20',null,snow,3.5);e(-6,1,2,3,snow,null)
  })
 }

 function kitchen(){
  fill(-36,-50,460,740,grad(20,550,'#61304c','#a45340','#49213a'));
  // A brick oven, suspended pans, jars, and light from the breakfast rush.
  for(let j=0;j<12;j++)for(let i=-1;i<=6;i++){
   const x=i*72-(j%2)*36,y=j*27;
   box(x,y,70,25,6,(i+2*j)%3?'#ac5245':'#cf6850','#7e3540',1.8)
  }
  path('M166 315V130C166 8 370 0 370 130V315Z','#ffe292','#7a343a',12);
  path('M179 301V132C179 24 357 24 357 132V301Z',grad(48,196,'#44bde0','#fff4aa','#fcae4d'),'#bc5a36',6);
  e(285,132,32,32,'#fff6b1',null);glow(288,132,90,'#fff8a7bb');
  for(let i=0;i<3;i++){
   const x=204+i*62+7*sin(A+i);
   e(x,112+24*i,24,5,'#ffffeab0',null);e(x+7,108+24*i,12,7,'#ffffeab0',null)
  }
  path('M182 235L220 179L236 200L299 152L353 201V301H182Z','#ce7c52',null);
  path('M182 263Q228 185 282 246Q312 201 353 187V301H182Z','#6b9580',null);
  for(const x of [205,332]){
   box(x,197,17,44,2,'#ffe896','#ae5539',2);
   path('M'+(x-6)+' 201l15 -31 14 31Z','#d24634','#ae5539',2)
  }
  for(const x of [222,312])ln(x,68,x,309,'#a84334',7);
  for(const y of [134,226])ln(180,y,356,y,'#a84334',8);
  for(const side of [0,1])at(side?374:164,53,0,side?-1:1,()=>{
   path('M-8 -8H86Q71 78 21 110L41 155L-8 247Z','#cf3348','#702036',4);
   path('M15 2Q32 45 15 98M53 5Q51 55 24 92',null,'#f65e4d',8);
   box(-3,96,34,13,5,gold,'#89402c',2)
  },1);
  box(126,290,264,24,4,'#af4b2c','#672539',4);
  box(-17,48,220,15,7,'#d98b40','#522336',5);
  for(let i=0;i<4;i++)at(10+44*i,61,.12*sin(A*2+i),1,()=>{
   const d=39+24*(i%2);
   ln(0,-3,0,d,'#552034',7);ln(0,0,0,d,'#faaa5d',2);e(0,d,22,22,'#ec8245','#61203c',4);
   e(0,d,17,17,grad(d-20,35,'#ffd071','#b74734'),'#ba5630',3);
   path('M-12 '+d+'q0 -9 8 -12',null,milk,3)
  });
  box(-30,269,190,12,4,'#d58a3a','#57263b',4);
  for(let i=0;i<3;i++){
   const x=9+37*i,y=232+6*cos(i*10);
   box(x,y,31,265-y,7,['#6ba7a7','#ffbe4c','#a1b967'][i],'#632c38',3);
   box(x-2,y-4,35,9,3,'#984534','#632c38',3);box(x+5,y+9,21,12,3,milk,null)
  }
  path('M342 75L388 83L178 423L-10 423Z','#fff79c3c',null);
  for(let i=0;i<23;i++){
   const n=frac(i*.618+t);
   e(245+92*sin(3*i+A),279-n*214,1.9,1.9,'#fff7aa9c',null)
  }
  fill(-35,340,462,301,grad(350,254,'#ce6032','#f9a54d','#6d2933'));
  for(let j=0;j<10;j++)ln(-45,355+j*32,423,348+j*32,'#9a422d',3)
 }
 function pancake(x,y,a,s){
  at(x,y,0,s,()=>{
   const flip=cos(a);
   e(0,0,41,7+12*abs(flip),'#b55720','#642135',3);
   e(0,-5,41,3.5+13*abs(flip),grad(-17,24,'#fff296','#ffa930'),'#8a3b1b',2);
   if(abs(flip)>.25)at(0,-5,0,1,()=>{
    e(0,0,33,12,'#ce6326',null);
    path('M-31 -1 Q-23 -13 -12 -8Q-5 -6 9 -10Q27 -13 32 0Q30 4 24 5Q21 16 16 12Q16 5 8 8Q-8 14 -12 7 Q-24 4 -31 -1Z','#ee9020',null);
    e(-19,-3,7,2,'#ffe478',null);
    if(flip>0){
     path('M-12 -5L5 -10L14 -5L14 0L-1 5L-12 1Z','#ffd626','#bf651b',1.5);
     path('M-12 -5L4 -10L14 -5L-2 0Z','#fff98b',null)
    }
   },abs(flip))
  })
 }
 function chef(){
  const first=arc(.085,.333),second=arc(.416,.642),third=arc(.793,.935);
  const hit=beat(.345,.026)+beat(.946,.024), bop=beat(.653,.028);
  const tossed=ease(.414,.642)-ease(.795,.935);
  const surprise=ease(.56,.605)-ease(.807,.912), tilt=ease(.71,.802)-ease(.82,.919);
  const nod=.055*sin(A*3)+.13*hit+.24*tilt-.14*second;
  const lean=sin(A*2)*5+18*tilt;
  const hx=118+lean,hy=223+sin(A*4)*4+hit*6+bop*16+4*tilt;
  const flick=beat(.08,.034)+beat(.419,.036);
  const px=239+9*flick-6*second,py=331+18*hit-30*flick+5*sin(A*4);
  const pan=-.075+.14*hit-.23*flick+.044*sin(A*4);
  const topX=hx+104*sin(nod),topY=hy-104*cos(nod);
  const cakeX=px+(topX-px)*tossed+14*first+41*second+15*third;
  const cakeY=py-25+(topY-py+25)*tossed-132*first-74*second-50*third;
  const zoom=1+.091*surprise;
  at(166+3*sin(A),236+hit*5+bop*5,0,zoom,()=>{
   g.translate(-166,-236);
   kitchen();
   // The counter sits behind the near edge of the stove.
   at(123,333,lean*.004,1,()=>{
    path('M-66 34Q-65 -69 -18 -79Q33 -100 59 -39L74 35Z',grad(-61,102,milk,'#edaa81'),ink,4);
    path('M-37 -59L-12 -38L20 -39L46 -59L60 32H-51Z',grad(-56,89,'#308997','#195064'));
    path('M-49 -73L-7 -49L-20 -24L-35 -45L-48 -23L-55 -52 M-7 -49L30 -31L44 -67Z','#d83638');
    e(-5,-45,10,11,'#ff5432');for(let j=0;j<2;j++)e(0,-13+j*20,4,4,gold,ink,2)
   });
   // Raised paw, with a moving elbow and a long metal turner.
   const wrist=294-48*surprise-23*sin(A*3);
   limb(68,295,43,318,milk,26);limb(43,318,45,wrist,'#944533',19);
   at(45,wrist,-.16+.22*sin(A*3),1,()=>{
    limb(0,13,0,-63,'#abc7cf',6);
    box(-16,-95,32,42,8,grad(-96,38,'#fbffff','#7b8d9c'),ink,3);
    for(let j=-1;j<=1;j++)ln(j*8,-85,j*8,-65,'#546381',4);
    hand(0,0,15,'#773436')
   });
   // Ears, cheeks and brows react independently of the hat.
   at(hx,hy,nod,1,()=>{
    for(const side of [-1,1])at(44*side,-34,side*.12*cos(A*6),side,()=>{
     path('M-26 -9Q18 -53 26 -36Q39 -11 16 22Z','#ffe5bf',ink,4);
     path('M-13 -6Q19 -41 19 -24L14 12Z','#893846',null)
    },1);
    path('M-63 -10C-62 -83 50 -83 64 -12L75 2L67 6L72 19Q55 57 8 55Q-45 59 -68 25L-64 20L-73 16L-64 1L-70 -6Z',grad(-64,118,'#ffb244','#fa5d21','#812038'),ink,4);
    for(const side of [-1,1])at(side*28,3,0,side,()=>{
     path('M-6 -19Q16 -34 29 -7L38 11L26 9L29 19L0 36L-14 13Z','#ffe3b8',null);
     path('M-13 -3Q4 -12 22 3L16 23L-1 29Z','#7e2933',null);
     path('M-12 -25Q0 -39 15 -28',null,'#fff6d9',8)
    },1);
    const blink=1-.98*(beat(.024,.015)+beat(.644,.022)+beat(.942,.016));
    for(const side of [-1,1])eye(4+side*25,-4,15+surprise*2,(cakeX-hx)/30,(cakeY-hy)/24,blink,'#87391e');
    e(5,27,29,21,'#ffedd2',null);
    path('M-6 10Q4 6 16 10Q17 17 6 20Q-5 17 -6 10',ink,ink,1);
    e(2,11,4,1.8,snow,null);
    if(surprise>.5)e(6,32,7,8+sin(A*11)*2,ink,null);
    else mouth(7,27,.94,.65+first*.3+.26*sin(A*6));
    for(const side of [-1,1])for(let i=0;i<2;i++)ln(46*side,15+i*7,80*side,9+i*16,milk,2.2);
    at(-3,-51,-.041*sin(A*3),1,()=>{
     path('M-43 4L-47 -13C-75 -18 -62 -62 -31 -54C-22 -88 24 -79 28 -60C56 -69 72 -34 46 -17L43 4Z',grad(-70,72,snow,'#fffdf7','#ddaaa0'),ink,4);
     path('M-45 -8Q-4 -16 46 -10L44 6Q-8 0 -43 8Z','#fff6df',ink,3);
     path('M-24 -36L-21 -13M7 -44L5 -14M33 -36L30 -14',null,'#eac6be',5);
     path('M-27 -51Q-17 -69 -2 -65',null,snow,5)
    },1-.22*bop)
   });
   // Pan handle meets the wrist as the elbow swings forward.
   const ax=px-69*cos(pan),ay=py-12-69*sin(pan);
   limb(161,298,155+flick*17,331-flick*12,milk,24);limb(155+flick*17,331-flick*12,ax,ay,'#883c2a',20);
   e(246,377,79,16,'#924031',null);
   box(169,359,153,26,11,'#203343',ink,4);e(244,359,75,12,'#3f4150');
   glow(245,351,70,'#ff9828c8');
   for(let i=0;i<9;i++){
    const x=191+i*13,y=328+6*sin(i+A*17);
    path('M'+(x-9)+' 361Q'+(x-8)+' 346 '+x+' '+y+' Q'+(x+14)+' 350 '+(x+5)+' 361Z',grad(325,36,'#ffd529','#fff6a6','#00eaff'),null)
   }
   at(px,py,pan,1,()=>{
    limb(-92,-17,-27,-3,'#7e4950',11);
    path('M-55 -11Q-50 13 -34 17Q0 26 39 15Q54 5 55 -11Z',grad(-14,32,'#899cb5','#344058','#152036'));
    e(0,-11,55,14,'#2b213a','#151529',3);
    path('M-54 -12Q0 13 53 -12',null,'#899fb8',4)
   });
   hand(ax,ay,15,'#9b4840',pan);
   for(let j=0;j<5;j++){
    const u=frac(2*t+.2*j);
    fade(.36*sin(u*Math.PI),()=>path('M'+(196+j*18)+' '+(py-25-u*90)+'q17 -13 4 -23q-11 -11 2 -18',null,'#fffbce',4))
   }
   pancake(cakeX,cakeY+11*bop,tau*(ease(.085,.333)+ease(.416,.642)*2+ease(.793,.935)),1);
   burst(hx,topY+8,(t-.63)*8,58);burst(px,py-14,(t-.329)*11,38);burst(px,py-14,(t-.927)*14,33);
   // Honey pot and waiting short stack in the foreground.
   e(71,427,92,24,'#408f98',ink,4);e(70,421,86,17,milk);
   for(let j=0;j<4;j++)pancake(66+4*cos(j),417-j*12,0,1.31);
   bottle(341,373,1.45,.095,'#ffa319',.85);
   for(let i=0;i<3;i++)e(128+i*11,417+7*sin(i*3),8,8,'#464185',ink,2);
  })
 }

 function reef(miles){
  fill(-95,-40,620,780,grad(24,326,'#4652ae','#ff8487','#ffd375','#fff2ab'));
  for(let i=0;i<6;i++){
   const x=580*frac(i*.287-t)-110,y=44+52*sin(i*4)+i*13;
   for(let j=0;j<3;j++)e(x+j*29,y,55-j*8,8+5*j,'#ffeab480',null)
  }
  e(243,142,58,58,'#fffac8',null);glow(243,144,98,'#fff699cc');
  for(let i=0;i<4;i++)fill(167,151+i*10,150,i+1,'#ffb37690');
  for(let i=0;i<6;i++){
   const u=frac(.179*i+t),x=470*u-36,y=87+sin(i*7+A)*12;
   at(x,y,0,.55+.17*(i%3),()=>path('M-13 '+(6*sin(A*4+i))+'Q-6 -2 0 4Q5 -2 12 '+(6*sin(A*4+i)),null,'#553562',2.7))
  }
  for(let i=-1;i<6;i++)at(120*i-120*miles,220+12*sin(5*(i-miles)),0,.86+.28*cos((i-miles)*2),()=>{
   path('M-126 43L-60 -4L-56 -26L-39 -25L-22 -98L7 -93L13 -72L23 -69L29 -34L92 40Z','#994a62',null);
   path('M-22 -98L7 -93L13 -72L23 -69L29 -34L52 3L18 -12L7 -40L-2 -38L-4 -82Z','#fe9753',null)
  });
  fill(-62,235,520,101,grad(235,90,'#4c9fbd','#2c6284','#48265e'));
  for(let i=0;i<46;i++){
   const u=frac(.377*i-2*miles);
   ln(u*430-22,239+43*frac(i*.632),u*430-11+12*sin(i),239+43*frac(i*.632),i%2?'#ffe3a299':'#7ac5cf',2.2)
  }
  for(let i=-1;i<3;i++){
   at(i*330-330*frac(2*miles),306,0,1,()=>{
    path('M-20 10Q-20 -54 30 -128',null,'#42254a',13);
    at(30,-125,sin(A*5)*.06,1,()=>{
     for(let j=-3;j<4;j++)at(0,0,j*.65-1.8,1,()=>{
      path('M0 0Q27 -32 83 11L45 4L38 -2L35 5Z','#472953',null)
     })
    })
   })
  }
  fill(-80,303,595,330,grad(301,213,'#753651','#372d5e','#232142'));
  fill(-95,300,605,11,'#fca44c');
  fill(-95,312,605,5,'#62334a');
  for(let i=-1;i<=4;i++)at(i*140-frac(miles*5)*140,314,0,1,()=>{
   box(0,-39,14,39,3,'#472640',ink,2);fill(0,-36,14,8,'#ffc14d');
   ln(-2,-21,143,-21,'#522149',7);ln(-2,-24,143,-24,'#ffbb63',2)
  });
  for(let j=0;j<3;j++)for(let i=-1;i<5;i++){
   const x=i*144-frac(miles*(8+3*j))*144;
   path('M'+x+' '+(342+j*54)+'h86l-10 7h-86Z',j===2?'#ffd18c':'#a46068',null)
  }
  for(let i=0;i<40;i++){
   const x=600*frac(.33*i-miles*(3+i%3))-141,y=332+145*frac(i*.739);
   ln(x,y,x+61+(i%5)*15,y,'#f9b8ff25',2+i%3)
  }
 }
 function driver(sneeze,wide,wave,flap){
  // Scarf tails bend downstream, sequenced from the knot outwards.
  for(let i=0;i<2;i++){
   const Y=66+14*i+12*sin(A*8+i);
   path('M-7 44 Q-41 '+(25+flap*8)+' -59 52 T-132 '+Y+'L-118 '+(Y-12)+'Q-128 '+(Y-24)+' -147 '+(Y-24)+' Q-81 32 -58 33 Q-33 20 -4 33Z',i?'#ac2046':'#ff4f39')
  }
  at(0,-3+6*sneeze,.1*flap+.26*sneeze-.15*wide,1,()=>{
   const leaf=grad(-32,78,'#cdf34e','#74c737','#21946c');
   for(const side of [-1,1]){
    at(side*38,-3,.19*flap*side,side,()=>{
     path('M-6 -16Q28 -22 65 -45 Q60 -18 36 4L45 3 Q19 31 -4 17Z',leaf,ink,4);
     path('M2 -8L47 -30Q30 -8 12 8L8 1Z','#a14939',null);e(29,6,6,9,null,gold,4)
    },1)
   }
   path('M-43 -26 Q-12 -69 37 -37 Q53 -19 40 16L48 27Q21 58 -12 42Q-52 31 -43 -26Z',leaf,ink,4);
   path('M-40 -25Q-73 -38 -54 -57L-70 -65Q-38 -72 -30 -61Q-32 -83 -17 -91Q-13 -68 14 -79L6 -71Q28 -77 41 -60L31 -59Q54 -42 31 -27L21 -40Q8 -27 -4 -40L-17 -26L-18 -39Z',grad(-85,65,'#fff493','#ff891c','#ad2337'),ink,4);
   path('M-15 -56 Q-7 -71 8 -64M-42 -55L-29 -52',null,'#fff599',4);
   path('M-44 -20L39 -21',null,ink,11);
   for(const j of [-1,1])at(j*24+6,-17,0,1,()=>{
    e(0,0,25,24,grad(-24,45,'#fff399','#fd8c28','#a33a30'),ink,4);
    e(0,0,19,18,grad(-18,38,'#7ceff4','#3f6986'),ink,2);
    eye(1,1,13,3,-1,1-.99*sneeze,'#205365');
    path('M-16 -7Q-12 -14 -4 -15',null,snow,3)
   });
   path('M5 1L20 -2Q41 12 23 16L5 13Z',leaf,ink,2.5);
   path('M-16 16Q10 28 37 16Q27 47 3 37Q-9 34 -16 16Z',ink);
   if(wide>.5)mouth(11,23,1.45,1.3);
   else path('M-12 19L-16 8L-5 21Q15 25 30 20L37 9L33 23Q5 38 -12 19Z',milk,ink,1.6)
  });
  path('M-42 43Q-19 54 23 43L31 58L-34 71Z','#fa3d31');
  const arm=72-wave*111;
  limb(-12,70,24,79,'#704553',16);limb(24,79,51,arm,'#78c742',15);
  hand(51,arm,13,'#984032',wave*-.5);
  if(wave>.45){
   limb(52,arm-8,52,arm-20,'#8eca39',7);limb(59,arm-8,68,arm-18,'#8eca39',7)
  }
 }
 function motor(){
  const anticipation=beat(.273,.061),snap=beat(.328,.02);
  const boost=ease(.31,.37)-ease(.74,.88);
  const air=arc(.415,.663),hit=beat(.67,.021);
  const x=150-17*anticipation+30*boost+8*sin(A*2);
  const y=337+3*cos(A*14)+11*hit-66*air;
  const angle=.026*cos(A*8)-.18*beat(.36,.05)-.25*air*cos((t-.41)*13)+.1*hit;
  const miles=t-.126*sin(A)+.022*sin(2*A);
  reef(miles);
  fade(boost,()=>{
   for(let i=0;i<18;i++){
    const Y=80+347*frac(i*.618),X=693*frac(i*.136-9*t)-180;
    ln(X,Y,X+64+70*sin(i),Y-3,'#fff7d470',1.4+i%3)
   }
  });
  e(x,399,142-43*air,16-8*air,'#180e32ae',null);
  // A springy undercarriage and two independent wheel hubs.
  at(x,y,angle,.92+boost*.015,()=>{
   for(let k=0;k<11;k++){
    const u=frac(t*4+k/11),p=-84-112*u;
    fade((1-u)*.84,()=>e(p,9+sin(k*14+A*4)*6-u*u*40,5+24*u,7+21*u,'#f7dcbb','#a67080',2))
   }
   if(boost>.02)at(-80,-18,0,boost,()=>{
    glow(-64,2,85,'#ffd21ecc');
    path('M12 -13L-38 -20L-33 -13L'+(-107+15*sin(A*11))+' -14L-78 0L-124 8L-83 19L-50 14L-56 24L7 14Z','#ff481b','#892532',3);
    path('M6 -9L-86 -8L-56 2L-107 12L6 9Z','#fff188',null);
   });
   box(-114,-33,174,61,12,'#4a2943');
   for(const i of [-1,1]){
    const X=i*90,Y=35+sin(A*15+i)*3+6*air-9*hit;
    limb(i*57,4,X,Y,'#fca840',9);
    wheel(X+12,Y-5,37,A*12,false)
   }
   // Exposed intake, chop-top windscreen and pilot.
   box(-95,-63,37,55,7,'#38435b');box(-110,-68,65,21,5,'#66aea7');
   const bounce=sin(A*9)*3+anticipation*16+14*hit;
   at(-21,-112+bounce,-.1*boost+.17*anticipation,.85,()=>driver(anticipation,boost,beat(.135,.060),sin(A*7)));
   path('M25 -32Q43 -85 59 -80L83 -38Z','#8ce0e9ad','#2e1d3c',4);
   path('M58 -73L69 -50',null,snow,4);
   const red=grad(-58,92,'#ffae37','#fd3c27','#bf1549','#6c1736');
   path('M-130 -46Q-107 -35 -84 -37L-74 -73L-51 -69Q-25 -28 16 -45L33 -51L113 -47Q137 -43 140 -15L133 24L-113 28Z',red,ink,5);
   path('M-118 -32Q-73 -22 -32 -28L41 -39L100 -40',null,'#ffbc43',5);
   path('M-66 10L-18 -17L-26 -4L29 -24L8 -5L43 -12L4 16L10 4L-43 16L-21 2Z','#ffc02c','#922035',2);
   box(55,-77,49,36,5,'#323443');
   for(let j=0;j<3;j++){
    const Y=-82+3*sin(A*21+j*2);
    box(57+j*17,Y,14,-40-Y,4,grad(Y,41,'#fffda6','#ad83a0','#4d4067'),ink,2);
    e(64+j*17,Y,8,4,'#281a35',ink,2)
   }
   for(let j=0;j<2;j++){
    box(117+j*6,-20+j*3,9,33,4,'#3e2d41',ink,2);
    limb(-67,10+j*12,-124,4+j*12,'#ad9bb0',7)
   }
   box(118,11,35,12,5,'#bfc3c4',ink,3);
   e(126,-29,13,14,milk);glow(128,-28,39,'#fff274bf');
   for(const i of [-1,1]){
    const X=i*90,Y=34+sin(A*15+i)*3+6*air-9*hit;
    wheel(X,Y,42,12*A,false);
    path('M'+(X-47)+' '+(Y-4)+'q8 -61 74 -37l9 13q-55 -22 -75 24Z',red,ink,3)
   }
   burst(10,-115,(t-.308)*9,56,'#d9ff7c');
   for(let j=0;j<2;j++)burst(88*j-52,71,(t-.653)*7,42);
   star(65,-56,10*beat(.747,.022),snow)
  });
  fade(snap*.45,()=>fill(0,0,376,640,'#fff29e'))
 }

 function observatory(){
  fill(0,0,376,640,grad(34,375,'#120c38','#543790','#213e89','#42b3a4'));
  e(177,232,147,171,grad(54,328,'#191846','#6441a4','#ea7abb','#ffbc82'),'#201436',14);
  e(177,232,135,161,null,'#fdac5d',3);
  glow(142,172,100,'#ffd2a099');e(142,172,58,58,'#fff8c6',null);
  for(let i=0;i<40;i++){
   const x=52+frac(i*.739)*255,y=88+frac(i*.197)*167;
   star(x,y,3+2*sin(A*2+i),snow)
  }
  for(let i=0;i<10;i++){
   const x=38*i,y=249-48*cos(i*2);
   box(x-19,y,39,162,4,'#543773','#412259',2);
   path('M'+(x-25)+' '+y+'h50l-18 -21l-7 -36l-7 36Z','#36245a','#2b2051',2);
   for(let j=0;j<3;j++)box(x-3,y+12+20*j,7,11,3,'#fca16b',null)
  }
  for(const side of [-1,1])at(side<0?0:376,0,0,-side,()=>{
   path('M-5 0H109Q108 80 56 164L67 284H-5Z',grad(0,300,'#321847','#6b1e5b','#472049'),ink,5);
   path('M-10 9Q71 81 41 146Q87 76 93 5',null,'#a34274',7);
   box(-5,153,68,17,8,'#ef8c43');
   for(let i=0;i<3;i++){
    const y=214+65*i;
    box(-5,y,80+i*9,12,5,'#763254');
    for(let j=0;j<2;j++)bottle(13+j*35,y-20,.56+.06*cos(i),0,['#32efdd','#ffac5f','#ff499e'][(i+j)%3],.67)
   }
  },1);
  path('M0 0Q181 155 376 15',null,ink,4);
  for(let i=0;i<12;i++){
   const u=i/12,x=u*376,y=310*u*(1-u)+u*u*15;
   ln(x,y,x,y+22,ink,2);e(x,y+25,6,10,milk,ink,1.5);
   glow(x,y+25,27+sin(A*4+i)*5,'#ffbf46bf')
  }
 }
 function familiar(startle){
  const black=grad(-46,85,'#614979','#291e46');
  path('M-33 12L-44 -44L-15 -29Q-5 -32 10 -29L35 -46L32 6Q12 40 -33 12Z',black);
  path('M-38 -35L-26 -28L-36 -21ZM29 -36L26 -22L18 -27Z','#fd828b',null);
  for(const i of [-1,1]){
   const x=i*15-5;
   e(x,-7,10,9+4*startle,'#f4c747',ink,2);
   e(x-4,-10,3+3*startle,7,ink,null);e(x-5,-12,2,2,snow,null);
   ln(26*i,4,47*i,0,milk,1.3);ln(24*i,7,43*i,13,milk,1.3)
  }
  path('M-10 2H0L-5 7Z','#ff7496',ink,1.5);
  mouth(-5,7,.5,.16+startle*.7);star(5,-23,6,gold);
  for(const j of [-1,1])e(j*18,26,10,8,'#fee8d6',ink,2)
 }
 function magic(){
  observatory();
  const drink=ease(.14,.255)-ease(.29,.389),gone=ease(.339,.39)-ease(.738,.795);
  const surprise=beat(.395,.047)+beat(.775,.06);
  const jump=arc(.35,.49)+arc(.756,.9);
  const X=158+6*sin(A*2)-drink*6+gone*29*sin(A*4),Y=219+6*cos(A*3)-drink*13-25*jump;
  const angle=.09*cos(2*A)-drink*.15+gone*.27*sin(A*6);
  const skin='#c697ee',robe='#007e8f',hair=grad(105,302,'#fa5b8d','#98297f','#451954','#2a1645');
  const hx=75+drink*(X-28-75)-9*sin(A*3)*(1-drink),hy=286+drink*(Y+13-286)+10*cos(A*4)*(1-drink)-jump*46;
  const wave=beat(.09,.047)+beat(.886,.05);
  fade(1-gone,()=>{
   for(const i of [-1,1]){
    for(let j=4;j>=0;j--)e(X+i*(61+11*sin(j+A*3)),Y-53+40*j,38,42,hair,ink,3);
   }
   path('M79 401Q64 285 154 272Q231 269 231 401Z',grad(274,103,'#28d4ba','#0c747e','#1f345c'),ink,5);
   path('M115 282L159 340L197 284L177 277L157 294L136 276Z',gold);
   e(157,326,12,14,'#f83577',ink,3);star(154,321,6);
   limb(108,304,91,339,robe,33);limb(91,339,hx,hy+10,skin,20);
   limb(203,311,230,346,robe,33);limb(230,346,253,308-62*wave,skin,20);
   hand(253,307-62*wave,14,skin,.39*sin(A*6));
   at(X,Y,angle,1,()=>{
    for(const j of [-1,1]){
     at(53*j,9,0,j,()=>{
      path('M-8 -17L44 -37Q25 8 0 11Z',skin);
      path('M4 -10L28 -24L9 -4Z','#9d4c94',null);
      ln(12,3,12,22,gold,3);star(12,27,12,gold)
     },1);
     e(59*j,-54-wave*7,38,38,grad(-96,56,'#fc78a4','#ad2e86','#822377'),ink,4);
     path('M'+(59*j-22)+' -66q10 -18 28 -13',null,'#ffa896',5);
     star(j*79,-67,13)
    }
    e(0,-2,60,60,grad(-62,117,'#9651ad','#edb7ff','#be76cf'),ink,4);
    path('M-58 3Q-87 -54 -25 -74Q32 -91 65 -41L60 4Q42 -14 36 -35Q23 -13 -9 -20L0 -32Q-46 -12 -51 -21Z',grad(-78,84,'#ff659e','#ae2377','#58144c'),ink,4);
    path('M-51 -38Q-32 -40 -19 -55M16 -55L36 -62',null,'#ff9d9d',5);
    star(0,-48,14,gold);
    for(const j of [-1,1]){
     e(39*j,22,12,6,'#fa779e',null);
     eye(j*26,4,13,-3+drink*3,2-5*drink,1-drink-beat(.936,.018),'#2c8c91');
     path('M'+(j*26-9)+' -13q9 -6 18 -2',null,ink,3)
    }
    mouth(-2,30,.88-.46*drink,.55+.3*sin(A*15)+.29*drink)
   })
  });
  // The gold rims and their reflections remain suspended after the spell.
  at(X,Y,angle,1,()=>{
   limb(-7,2,7,2,gold,3);
   for(const j of [-1,1])at(j*27,4,0,1,()=>{
    e(0,0,24,24,'#6cfeff44',ink,8);e(0,0,24,24,null,'#ffc64d',4);
    path('M-16 -8Q-13 -15 -6 -17M-11 -6L-8 -9',null,snow,3);
    star(17*j,-17,3+9*gone,gold)
   })
  });
  glow(hx,hy,54,'#42faffaa');
  bottle(hx,hy,1.12,drink*2.23+.11*cos(A*3),'#46ffb5',.8-.76*ease(.234,.298)+.76*ease(.786,.93));
  fade(1-gone,()=>hand(hx-12,hy+13,13,skin,.23));
  fill(0,388,376,252,grad(388,124,'#d06068','#5a264a','#251331'));
  fill(0,390,376,5,'#ffa462');fill(0,431,376,6,'#4c2042');
  for(let i=0;i<2;i++){
   const u=frac(t*2+i*.57);
   box(27+i*29,362-i*29,24,45+i*29,6,'#ffd597');
   e(39+i*29,350-i*29,6,12+sin(u*tau)*3,'#fff5ab','#ff9623',2);glow(39+i*29,350-i*29,37,'#ffad3999')
  }
  e(249,404,38,7,'#45163996',null);
  at(249,373-53*jump,-.12+.22*sin(3*A),1,()=>familiar(sat(gone+surprise)));
  for(let i=0;i<24;i++){
   const u=frac(t*2+i*.619),a=i*2.4+A*2;
   const x=156+(92+21*sin(i))*cos(a),y=392-291*u;
   fade(sin(u*Math.PI)*(.45+.55*gone),()=>{
    e(x,y,5+i%5,5+i%5,'#4bffdd52','#77ffef',1.7);star(x-3,y-3,4)
   })
  }
  for(const tt of [.333,.732]){
   const u=(t-tt)*5.8;
   if(u>=0&&u<1)for(let j=0;j<10;j++){
    const a=j*.628+u,r=24+110*u;
    const x=159+r*cos(a),y=240+r*sin(a);
    fade(1-u,()=>e(x,y,44,48,'#95ffea','#eaffef',4))
   }
   burst(162,219,u,157,'#44ffc2');burst(128,270,u,108,'#ffd041')
  }
 }

 function town(){
  fill(0,0,376,640,grad(0,280,'#278fc1','#81e0dd','#fff7ac'));
  for(let i=0;i<5;i++){
   const x=550*frac(.37*i-t)-84,y=95+32*sin(i*3);
   for(let j=0;j<4;j++)e(x+j*26-31,y,39,15+9*sin(j*2),'#fff8dc',null)
  }
  // Crocketed roofs, dormers and striped market stalls stream by at two depths.
  for(let i=-2;i<=4;i++){
   const u=i-2*frac(t),x=180*u,y=128+33*(i%2);
   at(x,y,0,1,()=>{
    box(-37,0,74,189,3,'#a399af','#565380',4);
    path('M-46 4L-23 -14L0 -89L23 -14L46 4Z','#455b8c','#465381');
    path('M-43 3L-25 -11L0 -82L-5 -19L-15 2Z','#68abb0',null);
    for(const j of [-1,1])box(17*j-8,17,14,32,7,'#635078',null);
    ln(0,-101,0,-84,'#65506c',3);path('M0 -101Q-12 -108 -39 -95L-26 -92L-34 -82L0 -87Z','#e74f39','#943441',2)
   })
  }
  for(let i=-1;i<=4;i++){
   const x=213*i-426*frac(t*3),h=i%2?193:169;
   at(x,h,0,1,()=>{
    box(-106,0,213,237,0,'#edaa68','#633747',6);
    path('M-113 7L-86 -45H75L114 7Z','#9a353e','#5a3445',5);
    path('M-106 0L-84 -40H78L93 -17H-43L-55 0Z','#da5e3a',null);
    for(let j=0;j<9;j++)ln(-86+j*19,-42,-104+j*24,2,'#ff9845',3);
    for(const j of [-1,0,1]){
     const X=j*65;
     box(X-24,21,48,67,20,'#4f3451','#80434d',6);
     ln(X,25,X,74,'#d07644',5);ln(X-19,53,X+19,53,'#d07644',5);
     for(let n=0;n<3;n++)e(X+n*15-15,81+4*sin(n),14,12,'#55945b','#455939',2);
     box(X-26,86,54,10,3,'#803447')
    }
    box(-84,114,168,112,5,'#5f3045','#7b394b',7);
    for(let j=0;j<10;j++)box(-102+j*20,109,21,39,8,j%2?'#d14c3b':'#ffe9ab','#743145',2)
   })
  }
  for(let i=-1;i<3;i++){
   const x=293*i-frac(t*3)*293;
   path('M'+x+' 11q146 141 293 0',null,'#5a4052',3);
   for(let j=0;j<8;j++){
    const u=(j+.5)/8;
    at(x+293*u,11+282*u*(1-u),.72-1.44*u+.14*sin(A*5+j),1,()=>{
     path('M-15 0H15L-9 37Z',['#149d8b','#fcbb37','#df364b','#fff0b3'][j%4],'#613545',2)
    })
   }
  }
  fill(0,360,376,280,grad(360,150,'#ffbd71','#e78749','#98524a'));
  for(let j=0;j<10;j++)for(let i=-1;i<=6;i++){
   const x=86*i-86*frac((14+j)*t+j*.43),y=361+j*17+j*j;
   box(x,y,82,14+j*2,6,j%2?'#a7494936':'#ffe79957',null);ln(x+8,y+2,x+69,y+2,'#ffedab61',2)
  }
 }
 function guard(x,y,s,k,shock){
  const run=A*8+k,step=sin(run),lift=abs(step),steel=grad(-103,100,'#defbff','#749abe','#40487c');
  at(x,y,0,s,()=>{
   e(-3,0,46,7,'#6f2c42aa',null);
   at(0,-78-lift*13,0,1,()=>{
    for(const q of [-1,1]){
     const knee=step*q*30+9,Y=50-13*q*sin(run);
     const foot=step*q*46-9,F=77-20*max(0,q*cos(run));
     limb(0,15,knee,Y,'#345381',17);limb(knee,Y,foot,F-12,steel,14);
     at(foot,F-10,.7*q*cos(run),1,()=>box(-9,-9,34,17,8,'#432438'))
    }
    path('M-19 -49L-85 '+(-53+15*sin(run))+'L-75 -34L-89 -21L-19 7Z','#ce2e48');
    limb(14,-31,44,-12,'#495f84',16);
    const reach=51-9*sin(run),h=-26+17*cos(run);
    limb(44,-12,reach,h,steel,15);hand(reach,h,11,'#823444');
    path('M-27 -38Q6 -63 32 -33L22 16H-30Z',steel,ink,4);
    box(-30,-1,58,12,3,'#722f3a');box(2,-3,15,17,2,gold);
    at(14,-67,-.14*shock+.09*step,1,()=>{
     path('M-4 -30Q-31 '+(-94+8*step)+' -92 '+(-48+14*cos(run))+'Q-48 -47 -21 -25Z','#cd2345',ink,4);
     path('M-74 -51Q-32 -66 -10 -33',null,'#ff853d',5);
     e(0,0,37,38,'#faa35f',ink,4);
     path('M-37 13Q-52 -42 -5 -48Q29 -53 36 -20L41 -5H-17L-22 22L-36 28Z',steel,ink,4);
     box(-39,-17,82,12,6,gold);e(-28,-1,9,9,'#6e6383');
     for(const j of [-1,1])eye(13+j*11,5,10,3,shock?-3:0,1,'#3d3041');
     e(30,14,11,7,'#ff7256',ink,2);
     path('M19 19Q3 12 -20 18Q-8 35 17 27Q24 33 37 28L28 17Z','#70303b');
     e(16,31,9,5+4*shock,ink,null)
    });
    const elbow=-33-10*step;
    limb(-15,-29,elbow,-7,steel,18);limb(elbow,-7,elbow-24*step,-30+14*sin(run),steel,15);
    hand(elbow-24*step,-30+14*sin(run),11,'#8a4040');
    e(-17,-32,18,15,steel);ln(-27,-38,-21,-41,snow,4)
   })
  })
 }
 function chicken(flap,alarm){
  for(const i of [-1,1]){
   at(i*24,58,i*(.6+flap*.8),i,()=>{
    path('M0 8Q-3 -27 49 -57Q68 -57 53 -31Q69 -31 55 -9Q68 -6 47 8Q15 24 0 8Z','#fff6cd',ink,4);
    path('M53 -31L33 -16M55 -9L36 -1',null,'#d99c77',4)
   },1)
  }
  e(0,59,46,49,grad(37,73,milk,'#eaad64'),ink,4);
  at(0,0,-.09+.2*flap,1,()=>{
   path('M-22 -29Q-52 -65 -14 -55Q-13 -84 8 -61Q31 -70 25 -28Z','#ea3041',ink,4);
   path('M-39 0C-43 -63 35 -63 39 -5L47 9L40 10Q45 44 -1 43Q-48 39 -39 0Z','#fff8ce',ink,4);
   e(24,37,10,18,'#ed3647');
   for(const i of [-1,1])eye(i*16+6,-3,14,-3+5*alarm,-1,1-beat(.092,.018),'#975331');
   path('M0 21Q7 15 32 15Q24 44 18 40Z','#fb6b28');
   path('M4 17Q16 9 30 15L20 31Z',ink,null);
   path('M-2 17Q16 -3 42 14L26 20Z',gold);
   e(-23,17,10,5,'#ffa569',null)
  })
 }
 function melon(x,y,a,s=1){
  at(x,y,a,s,()=>{
   e(0,0,25,23,'#89ce34',ink,3);
   for(const j of [-1,0,1])path('M'+j*8+' -19q'+(12*j-5)+' 18 0 38',null,'#208857',5);
   e(-13,-10,6,3,milk,null,1,-.56)
  })
 }
 function dash(){
  town();
  const air=arc(.306,.544),hit=beat(.556,.022),flee=beat(.76,.074);
  const x=214+9*sin(2*A)+19*flee,y=341+3*sin(13*A)-65*air+10*hit;
  const tilt=.033*sin(12*A)-.2*air*cos(12*(t-.306))+.08*hit;
  const gx=68+16*sin(2*A)-26*flee;
  guard(94+20*cos(2*A),322,.78,2,0);
  guard(gx,397,1,0,flee);
  for(let i=0;i<12;i++){
   const u=frac(5*t+i/12);
   fade(.82*(1-u),()=>e(x-72-152*u,395-49*u*u+8*sin(i*9+A*4),8+24*u,5+12*u,'#ffdea6','#df9e60',2))
  }
  e(x,398,104-19*air,11,'#72284290',null);
  at(x,y,tilt,.97,()=>{
   wheel(75,21,30,A*10,true);wheel(-58,23,30,A*10,true);
   box(-86,-45,167,71,5,'#613141');
   at(-1,-132-19*air+7*sin(9*A)+15*hit,-.12*sin(5*A),1,()=>chicken(sin(A*13),air));
   for(let i=0;i<7;i++){
    const X=-81+25*i,Y=-49-9*abs(sin(A*8+i))-10*air*(i%3);
    if(i%3===0)melon(X,Y,cos(i+3*A),.91);
    else at(X,Y,.52*sin(i*8),1,()=>{
     path('M-5 -6L-18 -29L-6 -24L0 -34L3 -23L16 -29L6 -7Z','#5ab337',ink,2);
     e(0,3,16,19,i%2?'#ed3741':'#ffac24');e(-6,-5,4,3,milk,null)
    })
   }
   for(let j=0;j<3;j++){
    const X=-93+3*j,Y=-47+22*j;
    box(X,Y,184-j*6,23,4,grad(Y,22,'#ffca5d','#c5592f'));
    path('M'+(X+20)+' '+(Y+11)+'q34 -7 68 0t56 -2',null,'#97412a',2);
    e(X+62,Y+10,7,3,'#b7532a',null)
   }
   for(const i of [-1,1]){
    const X=i*76-1;
    box(X-8,-53,16,77,3,'#7e4043');e(X,-43,4,4,gold,ink,1.5);
    wheel(i*61-6,24+3*sin(13*A+i)+6*air-9*hit,35,A*10,true)
   }
   burst(0,59,(t-.544)*7,80)
  });
  const toss=ease(.32,.664),drop=ease(.68,.882),fly=arc(.32,.664);
  if(t<.884||t>.90){
   const mx=x-49+(gx+61-x)*toss-115*drop;
   const my=y-75+(313-y)*toss-fly*120-arc(.68,.882)*57+drop*178;
   if(t>.90)melon(x-49,y-75+36*(1-ease(.90,.99)),A*5,ease(.90,.99));
   else melon(mx,my,A*5)
  }
  burst(gx+12,232,(t-.659)*6,76);
  for(let i=0;i<9;i++){
   const x=539*frac(i*.137-5*t)-120,y=115+296*frac(i*.772);
   ln(x,y,x+31+44*abs(cos(i)),y,'#fff8db66',2+i%2)
  }
 }


 g.save();
 try{
  g.beginPath();g.rect(0,0,376,640);g.clip();g.lineCap='round';g.lineJoin='round';
  if(index===0)chef();
  else if(index===1)motor();
  else if(index===2)magic();
  else if(index===3)dash();
  haze();
 }finally{g.restore()}
}
