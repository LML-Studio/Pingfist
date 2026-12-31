// KekTok. Original vector scenery, actors and blocking for the phone.
// The same drawing commands bake the native atlases and draw the portable edition.
const warArt=(()=>{
 const clips=[],tau=2*Math.PI;
 // Keyframes are percentages, centre x and y, diameter, opacity.
 const track=(sprite,...keys)=>[sprite,...keys];
 const float=(sprite,x,y,size,dy=8,dx=0)=>track(sprite,[0,x,y,size],[25,x+dx,y-dy,size],[50,x,y,size],[75,x-dx,y+dy,size],[100,x,y,size]);
 const pop=(sprite,t,x,y,size,span=22,dx=0,dy=-18)=>track(sprite,[t,x,y,6,0],[t+5,x,y-6,size*1.12],[t+10,x,y-8,size],[t+span,x+dx,y+dy,size*.8,0]);
 const shade=(x,y,w)=>float(51,x,y,w,0);
 const scatter=(sprite,t,x,y,r,n=5,s=32)=>Array.from({length:n},(_,i)=>{
  const a=tau*i/n-.6,xx=x+Math.cos(a)*r,yy=y+Math.sin(a)*r;
  return track(sprite,[t,x,y,4,0],[t+7,xx,yy,s],[t+18,xx+(xx-x)*.18,yy+20,s*.7,0]);
 });
 const dust=(sprite,count=6,h=28)=>Array.from({length:count},(_,i)=>{
  const t=7+Math.floor(i*57/count),x=28+(127*i)%307,s=18+(i%3)*4;
  return track(sprite,[t,x,90+i*23,4,0],[t+10,x-17,119+i*23,s],[t+32,x+10,180+i*23+h,s*.6,0]);
 });
 const clip=(name,place,line,seconds,poster,scene,palette,...tracks)=>clips.push({name,place,line,seconds,poster,scene,palette,tracks});
 // The actor reacts with a second beat after the initial reveal.
 // The first four posts use custom scenes. Keep their original tracks for the atlas and portraits.
 clip('FlipWhisk','Butterbell Inn','Perfect landing. Wrong plate.','6',48,'docks','teal',
  shade(118,406,170),float(0,113,310,191,10,-6),
  track(37,[0,264,346,76],[20,264,334,76],[43,251,116,76],[76,251,116,76],[100,264,346,76]),
  track(21,[15,267,378,68,0],[29,257,304,91],[43,247,177,113],[76,247,177,113],[92,264,376,87,0]),
  ...scatter(29,22,243,347,63,6,42),pop(26,48,114,184,69,35),pop(17,65,164,159,46,31));
 clip('TorqueTink','Copper Reef','Zero to sixty in one sneeze.','6',50,'city','violet',
  shade(182,400,209),float(35,184,268,266,9),
  track(6,[0,176,287,190],[21,179,277,195],[28,185,267,16,0],[78,186,267,16,0],[86,188,268,201],[100,176,287,190]),
  track(1,[25,181,276,30,0],[33,181,223,208],[42,181,314,188],[56,181,292,188],[75,181,314,188],[82,186,267,16,0]),
  ...scatter(18,23,182,258,120),...scatter(25,78,187,265,84),pop(26,44,257,157,52,28));
 clip('VialViolet','Moonwell Market','You asked if it really works.','6',55,'vault','gold',
  shade(176,389,206),float(9,173,295,212,14),
  ...Array.from({length:7},(_,i)=>{const t=3+i*8;return track(19,[t,166,289,8,0],[t+14,56+41*i,98+31*(i%3),51],[t+32,46+44*i,385,40],[t+43,45+44*i,424,25,0])}),
  pop(16,37,95,128,46),pop(16,63,290,192,52));
 clip('BarrelDash','Bellgate','Fresh produce. No brakes.','6',45,'alpine','ice',
  ...dust(30,7),track(7,[0,74,193,106],[18,167,297,121],[36,235,196,126],[57,188,348,129],[68,117,365,104],[88,81,263,100],[100,74,193,106]),
  track(47,[0,74,240,102],[18,167,350,118],[36,235,251,124],[57,188,391,112],[68,117,406,101],[88,81,307,98],[100,74,240,102]),
  pop(27,29,173,153,53),...scatter(25,56,190,365,67,6,61));
 clip('AirMail','Menethil Harbor','Your parcel is out for delivery. So am I.','5.8',42,'port','coral',
  track(45,[0,190,321,108],[22,181,304,108],[53,182,167,102],[64,189,223,100],[73,174,402,89],[85,179,351,101],[100,190,321,108]),
  track(5,[0,207,244,177],[22,200,223,176],[53,200,95,163],[65,267,141,143],[81,185,222,170],[100,207,244,177]),
  ...scatter(29,71,171,369,60),pop(27,68,253,210,58),pop(17,23,72,164,51));
 clip('WhelpDesk','Blackrock Mountain','One toasted marshmallow. One very small dragon.','5.2',55,'cavern','lava',
  shade(100,386,147),float(4,110,299,181,7,-4),float(55,257,267,103,4),
  track(24,[14,162,274,27,0],[28,209,269,76],[53,247,251,158],[61,238,269,90,0]),
  ...scatter(18,33,240,252,68),pop(25,59,257,249,112,35,3,-97),pop(26,68,118,167,53,26));
 clip('GraveMistake','Duskwood','The run back was faster in the brochure.','6.6',40,'graves','mint',
  float(2,178,212,194,22,20),
  track(21,[0,64,358,68],[26,169,415,76],[44,293,346,65],[69,210,305,49],[100,64,358,68]),
  track(21,[0,99,371,53],[24,195,410,62],[44,299,320,54],[69,185,310,50],[100,99,371,53]),
  pop(26,32,270,157,60,40),...dust(18,4));
 clip('PortalPaws','Mage Quarter','My familiar keeps using both ends of the shortcut.','5.9',47,'city','dusk',
  track(35,[0,104,339,182],[12,104,339,146],[23,104,339,217],[34,104,339,139],[60,104,339,160],[76,104,339,210],[86,104,339,149],[100,104,339,182]),
  track(35,[0,241,176,142],[20,241,176,165],[32,241,176,219],[45,241,176,179],[64,241,176,133],[85,241,176,163],[100,241,176,142]),
  track(12,[0,104,309,157],[10,116,255,183],[18,105,324,110],[23,104,339,20,0],[25,241,176,20,0],[36,241,150,172],[45,215,185,161],[55,175,137,177],[65,126,206,186],[76,104,339,42,.5],[85,103,280,175],[92,100,334,147],[100,104,309,157]),
  ...scatter(18,17,104,339,82,4,40),...scatter(18,25,241,176,86,4,40),pop(17,39,125,161,55,20),...scatter(18,70,104,339,85,4,40));
 clip('Oakward','Teldrassil','First date. Brought flowers. Grew more flowers.','7.4',61,'forest','lilac',
  track(51,[0,137,404,199],[53,137,404,199],[63,137,404,129],[72,137,404,214],[100,137,404,199]),
  track(3,[0,137,297,229],[16,137,304,210],[26,137,296,232],[37,137,301,220],[48,137,291,241],[55,137,304,212],[63,137,262,245],[72,137,302,219],[78,137,292,240],[100,137,297,229]),
  ...[205,137,69].map((x,i)=>{const t=16+16*i,y=i===1?188:220;return track(38,[t,x,y,9,0],[t+4,x,y-10,80],[t+6,x,y,64],[55,x,y+9,61],[63,x,y-39,73],[72,x,y+5,68],[78,x,y-6,70],[84+i*4,x,y-56,17,0])}),
  track(14,[0,258,302,105],[10,244,177,102],[16,205,214,75],[24,178,124,95],[32,137,180,74],[40,79,141,98],[48,69,211,77],[56,65,117,101],[64,198,104,94],[74,260,233,112],[82,261,282,99],[90,252,251,107],[100,258,302,105]),
  pop(17,70,246,156,76,29,15,-53));
 clip('FlightFee','The Hinterlands','One carry-on. The rest is now weather.','5.6',51,'peaks','sky',
  track(52,[0,105,165,161],[25,52,165,161,0],[30,307,165,161,0],[65,207,165,161],[100,105,165,161]),
  track(13,[0,111,193,185],[13,147,164,201],[24,170,195,198],[36,189,158,205],[46,205,193,189],[57,217,151,199],[67,215,196,187],[76,188,150,207],[88,137,170,194],[100,111,193,185]),
  track(47,[0,111,269,90],[13,147,245,90],[24,170,276,90],[36,189,242,90],[46,205,270,90],[57,217,232,90],[67,215,272,95],[76,207,351,99],[84,196,429,85,0],[89,135,235,26,0],[100,111,269,90]),
  track(21,[15,144,244,26,0],[21,132,289,74],[31,94,362,93],[40,64,438,64,0]),
  track(40,[30,175,255,25,0],[37,154,293,68],[46,142,365,88],[55,127,438,65,0]),
  track(32,[47,205,266,25,0],[54,238,301,75],[62,257,362,89],[71,269,438,65,0]),
  pop(27,17,65,170,56,31),pop(26,68,275,128,61,29));
 clip('FuseIssues','Tanaris','Field test number 42. Field now missing.','4.9',53,'desert','sand',
  shade(174,404,203),float(7,167,310,182,10),float(33,279,203,72,11),
  track(24,[0,123,177,32],[34,126,172,60],[46,128,163,81],[51,147,211,21,0],[89,118,180,21,0],[100,123,177,32]),
  ...scatter(25,48,168,289,98,7,109),...scatter(18,50,168,290,139,6),pop(26,68,131,171,65,29));
 clip('BearEssentials','Moonglade','Fishing level one. Confidence level three hundred.','6.3',49,'lake','teal',
  float(6,117,283,196,8),float(29,174,376,66,3,35),
  track(20,[0,248,381,47,0],[20,246,349,93],[43,214,141,138],[50,185,133,125],[70,122,249,69],[78,138,325,28,0]),
  ...scatter(29,17,249,341,72),pop(17,67,197,186,76,29),pop(27,28,78,141,48));
 clip('EscortService','The Barrens','Quest timer says hurry. My escort says scenery.','8.2',60,'savanna','gold',
  track(10,[0,78,320,153],[36,112,320,155],[58,129,311,160],[86,275,320,148],[93,305,317,124,0],[94,76,319,135,0],[100,78,320,153]),
  pop(21,41,111,358,78,34,104,11),...scatter(25,61,81,309,50,4,47),pop(27,55,233,261,54,26),float(22,218,132,78,5));
 clip('HammerTime','Ironforge','Two stacks of ore. One perfectly tiny sword.','4.3',64,'forge','lava',
  shade(180,413,186),float(8,180,337,160,2),
  track(22,[0,132,216,137],[20,105,130,146],[31,157,277,156],[38,130,210,143],[58,96,159,132],[100,132,216,137]),
  ...scatter(18,30,173,277,90,6,44),track(41,[32,185,270,4,0],[45,196,181,84],[70,190,200,69],[89,192,263,16,0]),pop(16,54,263,172,58,29));
 clip('RollModel','Silithus','Rolled a one. I have seen the void and it laughed.','5.1',75,'desert','violet',
  float(11,176,199,192,16,16),track(43,[0,68,389,78],[18,145,336,106],[32,230,374,99],[48,188,307,114],[63,176,368,107],[80,173,369,107],[100,68,389,78]),
  ...scatter(18,60,176,355,90),pop(26,68,289,185,65,28));
 clip('CapClub','Darkshore','After hours at the mushroom circle. No cover, just caps.','4.4',52,'forest','mint',
  ...[78,175,270].map((x,i)=>track(32,[0,x,337,133],[14+i*6,x,235-32*(i%2),160],[40,x,337,133],[55+i*6,x,224,151],[88,x,337,133],[100,x,337,133])),
  ...[74,176,265].map((x,i)=>pop(31,5+i*16,x,154,65,39,20,-65)),...scatter(16,67,183,258,100));
 clip('RaidBrunch','Molten Core','The floor is lava. Breakfast is ready.','6.9',55,'cavern','gold',
  ...[94,189,273].map((x,i)=>float(24,x,345,120,14,9)),
  track(23,[0,183,181,78],[21,183,254,142],[40,181,196,125],[48,183,256,12,0],[88,180,257,9,0],[100,183,181,78]),
  track(49,[43,183,246,6,0],[55,180,174,149],[79,182,238,148],[89,179,212,33,0]),
  ...scatter(25,42,179,242,78,6,60),pop(27,60,282,177,58,32));
 clip('SnowRefund','Alterac Valley','The snowball fight got a little woolly.','5.7',65,'alpine','dusk',
  ...dust(30,7),float(1,176,320,197,8),
  ...[0,1,2].map(i=>track(56,[6+i*23,42,134,65,0],[12+i*23,83,161,88],[26+i*23,182,289,81],[29+i*23,176,278,95,0])),
  ...scatter(25,70,177,277,102,6,71),pop(26,30,259,163,70,28));
 clip('InboxFull','Stormwind','Thank you for contacting support. You are parcel 847.','6.1',63,'port','sky',
  float(9,175,327,200,7),
  ...Array.from({length:6},(_,i)=>{const t=4+i*9;return track(45,[t,65+i*46,89,36,0],[t+12,124+i*24,145,83],[t+29,167+i*3,294,71],[t+35,166,297,8,0])}),
  pop(27,66,277,201,72,32),...scatter(19,80,169,278,84,5,45));
 clip('PeelDealer',"Tel'Abim",'Local fruit discovers flight mode. Warranty void.','7.7',53,'docks','coral',
  float(15,157,279,213,24,21),
  track(4,[0,237,391,133],[25,222,356,141],[54,232,221,170],[72,132,356,147],[100,237,391,133]),
  ...scatter(18,43,162,217,115,7),pop(42,45,156,112,83,35),pop(17,75,95,220,55));
 // Every figure is drawn in a 100-unit cell with an inset transparent gutter.
 const ink='#201835',honey='#ffd553',milk='#fff6ca',dark='#100d25',blush='#ff8e7e';
 function pen(g){
  g.lineCap='round';g.lineJoin='round';
  function brush(shape,fill,line=ink,w=2.2){
   if(fill){g.fillStyle=fill;g.fill(shape)}
   if(line&&w){g.lineWidth=w;g.strokeStyle=line;g.stroke(shape)}
  }
  const oval=(x,y,w,h,c,l,t)=>{const p=new Path2D();p.ellipse(x,y,w,h,0,0,tau);brush(p,c,l,t)};
  const ball=(x,y,r,c,l,t)=>oval(x,y,r,r,c,l,t);
  const box=(x,y,w,h,r,c,l,t)=>{const p=new Path2D();p.roundRect(x,y,w,h,r);brush(p,c,l,t)};
  const path=(d,c,l,t)=>brush(new Path2D(d),c,l,t);
  const line=(d,c=ink,w=2.2)=>path(d,null,c,w);
  function grad(a,b,c,y=12,end=90){
   const q=g.createLinearGradient(0,y,0,end);
   q.addColorStop(0,a);q.addColorStop(.56,b);q.addColorStop(1,c);return q;
  }
  function at(x,y,s,fn,sy=s){g.save();g.translate(x,y);g.scale(s,sy);fn();g.restore()}
  const dot=(x,y,r,c)=>ball(x,y,r,c,null);
  return {oval,ball,box,path,line,grad,at,dot};
 }
 const replies=[
  'The hat counts as a plate.',
  'Do the brakes cost extra?',
  'We can still see your glasses.',
  'The guards need a faster lunch.',
  'Marked as delivered. To the sea.',
  'Mine came with a side of smoke.',
  'Try turning it off and haunting it again.',
  'Now put a box beside each portal.',
  'He really branched out.',
  'That was my good boot.',
  'He found a second field.',
  'Teach a fish to bear.',
  'We left on Tuesday.',
  'At least the repair bill is small.',
  'The eye was the only witness.',
  'Invite me to the spore afterparty.',
  'Free range. Very short range.',
  'That scarf was a player.',
  'Please hold. Forever.',
  'I ordered a phone. It grew a tree.'
 ];
 clips.forEach((item,i)=>{item.seconds=Number(item.seconds);item.reply=replies[i]});
 const star='M50 5Q56 41 92 50Q56 55 50 95Q42 57 7 50Q43 42 50 5Z';
 const heart='M50 89Q6 61 7 33C8 8 37 7 50 24C68 3 94 14 93 36Q90 62 50 89Z';
 const peel='M6 43L13 37C30 63 72 54 78 23L77 15L89 12L94 23C98 55 76 84 43 84C22 84 8 67 6 43ZM14 50C25 73 64 82 83 39C62 67 30 66 14 50Z';
 function draw(g,n){
  const {oval:o,ball:b,box:r,path:p,line:l,grad,at,dot:d}=pen(g);
  const gold=grad('#fff9ad','#ffc536','#e55c21'),mint=grad('#dcffae','#66eea9','#098b96'),
   white=grad('#ffffff','#f9eefb','#a693e3'),red=grad('#ffcc76','#ff5d60','#aa1668'),
   blue=grad('#c4ffff','#53dafa','#3529ae'),plum=grad('#e89cff','#9764ce','#4b267e'),
   wood=grad('#fdd78b','#ce6d34','#712f46'),metal=grad('#e1f3ff','#9b9eca','#434270'),
   pitch=grad('#514473','#332750','#130e27');
  const twins=fn=>{at(0,0,1,fn);at(100,0,-1,fn,1)};
  const eye=(x,y,s=1)=>at(x,y,s,()=>{o(0,0,5.6,7.6,ink,null);d(1,-3,2,'white');d(-2,3,.9,'#c2afff')});
  function mug(y=52,s=1){
   at(50,y,s,()=>{
    eye(-15,0);eye(15,0);
    o(-22,7,5,2.6,blush,null);o(22,7,5,2.6,blush,null);
    l('M-5 7Q0 12 5 7',ink,2);
   });
  }
  const foot=(x,y,c)=>o(x,y,10,6,c);
  const rim=(q)=>l(q,'#fffbd9c2',2.3);
  const wing=()=>p('M31 50Q14 53 7 38Q4 55 12 56Q8 67 21 63Q30 62 32 53Z',white);
  switch(n){
   case 0: // Reef runner
    p('M28 42Q23 22 15 20L33 21L35 10L49 22L61 7L63 26L83 15L75 43Z',red);
    twins(()=>{p('M28 79L20 91L40 87L43 76Z',mint);p('M26 36L6 31L12 42L6 48L21 59Z',red)});
    o(50,65,28,21,mint);o(50,71,17,12,milk,null);
    twins(()=>p('M27 61Q12 63 12 80L19 76L21 82L31 69Z',mint));
    o(50,48,34,23,mint);[30,70].forEach(x=>{b(x,40,15,honey);eye(x+1,39,1.42);rim('M'+(x-10)+' 37q1 -6 8 -8')});
    o(50,58,23,10,red);o(50,58,17,6.2,dark,null);
    p('M38 55L41 60L45 53M54 53L58 60L61 55',milk,null);
    break;
   case 1:
    [29,68].forEach(x=>foot(x,83,pitch));o(50,51,37,32,white);
    for(let i=0;i<12;i++){const a=tau*i/12;b(50+32*Math.cos(a),51+27*Math.sin(a),12,white)}
    o(50,51,32,29,'#fff9ef',null);twins(()=>o(23,44,12,7,pitch));
    o(50,53,24,21,'#6e4980');twins(()=>{o(40,51,6,8,milk,null);eye(41,51,.69);o(22,32,8,9,gold);l('M22 36q-5 -5 2 -6')});
    o(50,65,12,6,'#d7a2c9');[46,54].forEach(x=>d(x,65,1.5,ink));
    [37,49,60].forEach((x,i)=>b(x,34-(i%2)*4,9,white));b(50,80,6,gold);break;
   case 2:
    p('M10 88Q20 78 18 41A32 32 0 0 1 82 41Q82 74 92 85Q84 91 70 77Q60 98 49 80Q36 101 27 79Z',grad('#fff','#99f8fc','#459aff'));
    twins(()=>{o(17,59,9,13,white);eye(37,42);d(27,53,4,'#f3aae8')});o(50,56,6,8,ink,null);
    rim('M25 32Q29 19 45 17');l('M37 70q14 6 24 0','#66afeb',3);break;
   case 3:
    p('M35 40L27 58L12 50L22 69L34 71L24 89L42 84L53 92L64 83L80 89L68 67L84 51L66 58L63 37Z',wood);
    l('M37 68L32 82 M49 79L54 86 M58 70L62 79','#884143',3);
    for(const [x,y,a] of [[23,41,15],[37,29,16],[53,24,18],[70,28,14],[78,43,15],[52,41,20]])b(x,y,a,mint);
    o(50,37,31,11,'#9df49b',null);mug(59,.68);[28,44,68].forEach((x,i)=>{b(x,33-(i%2)*11,4,red);d(x-1,32-(i%2)*11,1.2,milk)});break;
   case 4:
    twins(()=>{p('M44 65L18 35L7 29L12 63L20 55L34 78Z',pitch);p('M23 42L9 34L14 47L22 49L29 60Z',red,null)});
    o(51,69,24,21,pitch);o(50,74,13,14,red,null);twins(()=>{foot(33,85,plum);p('M27 37L18 9L41 27Z',gold);p('M25 34L12 27L21 48L31 43Z',plum)});
    o(50,44,29,25,pitch);twins(()=>{o(36,43,8,9,honey);eye(38,42,.8);l('M30 30L43 35','#d37cd8',3)});
    o(50,57,17,9,'#865795');d(43,54,2,ink);d(57,54,2,ink);
    p('M39 62L42 69L46 64M54 64L58 69L61 62',milk,null);break;
   case 5:
    twins(wing);o(50,59,24,24,white);twins(()=>foot(38,82,gold));o(50,39,27,23,white);
    p('M32 50Q49 41 68 50L48 61Z',gold);eye(38,40,.8);b(63,41,9,pitch);l('M26 25L62 41L78 39',ink,3);
    p('M19 31L17 11L31 18Q51 1 70 18L84 11L82 31Q51 20 19 31Z',pitch);l('M45 15l10 6M45 21l10 -6','white',2);break;
   case 6:
    twins(()=>{b(29,31,13,wood);b(29,31,6,ink,null);foot(31,84,wood)});
    o(50,64,35,25,wood);twins(()=>o(26,69,10,14,wood));o(50,46,33,24,wood);
    twins(()=>{eye(36,45,.83);l('M31 34L40 35',ink,2)});o(50,57,13,11,milk);o(50,53,7,4,ink,null);l('M50 55L50 59Q46 64 44 60M50 59Q55 64 56 60');
    p('M29 69L73 71L54 84Z',red);break;
   case 7:
    twins(()=>{p('M31 38L5 26Q8 51 29 58Z',mint);foot(34,83,pitch)});o(50,68,21,21,wood);o(50,46,30,25,mint);
    p('M24 36Q23 12 48 12L50 7L56 12Q77 15 77 36Z',gold);r(19,32,62,9,4,wood);
    [36,64].forEach(x=>{b(x,43,13,wood);b(x,43,10,blue);l('M'+(x-6)+' 44l7 -7 M'+(x-1)+' 48l6 -6','white',2)});
    p('M49 48L43 57Q50 61 57 57L52 48',mint);l('M40 61Q49 66 62 59',ink,2);
    b(50,76,5,gold);break;
   case 8:
    p('M7 28L94 28L84 48L69 50Q54 63 83 77L83 83H24V77Q45 54 31 51Q13 48 7 28Z',metal);
    r(29,21,59,15,3,metal);rim('M34 26h43');mug(43,.52);l('M35 74H69','#9591c5',2);break;
   case 9:
    r(11,24,78,56,8,wood);r(9,46,82,35,5,wood);r(9,34,82,35,5,pitch);
    for(let i=0;i<6;i++)p('M'+(14+i*12)+' 35l6 12 5 -12M'+(14+i*12)+' 69l6 -11 5 11',milk,null);
    o(50,64,10,17,red);r(9,18,82,19,5,wood);[15,78].forEach(x=>r(x,18,8,20,2,gold));
    [34,66].forEach(x=>{b(x,24,9,milk);eye(x,25,.78)});r(40,35,20,10,2,gold);break;
   case 10:
    b(37,51,28,red);l('M14 51q5 -30 29 -18q22 11 5 27q-16 13 -22 -3q-2 -16 14 -11q6 2 0 8','#8e315e',4);
    p('M7 77Q19 69 41 69Q60 68 58 45C55 18 93 26 87 54L87 77Q36 86 7 77Z',gold);
    [64,83].forEach(x=>{l('M'+x+' 39v-16',ink,3);b(x,22,8,milk);eye(x+1,22,.7)});l('M65 47Q71 51 77 46');break;
   case 11:
    for(let i=0;i<8;i++){g.save();g.translate(50,50);g.rotate(i*tau/8);p('M-14 -10Q-9 -49 1 -42Q13 -32 15 -11Z',plum);g.restore()}
    b(50,50,32,pitch);o(50,50,28,19,milk);b(50,50,18,red);o(50,50,6,16,ink,null);d(56,43,4,'white');d(45,58,1.7,'white');break;
   case 12:
    l('M68 78Q91 79 85 54Q81 41 91 36',ink,13);l('M68 78Q91 79 85 54Q81 41 91 36','#ec993f',8);
    o(48,68,23,21,gold);p('M17 44L19 15L40 26Q50 23 61 26L81 15L82 44Q92 68 49 69Q9 67 17 44Z',gold);
    twins(()=>{p('M24 24L33 28L24 34Z',blush,null);foot(37,85,white);l('M22 50L7 47M23 55L8 57')});
    mug(45,1.1);p('M46 49H54L50 53Z',ink,null);l('M41 27L43 32M50 26v7M59 27l-2 5','#b44b32',3);break;
   case 13:
    twins(()=>{p('M35 65Q11 63 6 23L18 32L21 22L29 31L38 58Z',wood);foot(37,78,gold)});
    o(50,60,22,21,wood);p('M26 22L32 10L39 18L57 14L64 24Q87 44 68 65L61 60L50 68L41 60L29 67Q12 47 26 22Z',white);
    twins(()=>{eye(38,41,.88);l('M28 28L44 35',ink,3)});p('M38 51Q49 39 62 51L49 62Z',gold);break;
   case 14:
    twins(()=>{o(27,29,14,17,white);l('M43 42L34 18',ink,2.8);b(34,18,3,ink)});
    o(50,56,35,26,gold);p('M18 47Q47 66 81 46L82 58Q45 74 18 57Z',ink,null);
    p('M24 65Q50 79 76 65L72 75Q46 85 27 73Z',ink,null);
    o(50,49,24,19,gold);mug(46,.8);break;
   case 15:p(peel,gold);rim('M21 50Q60 70 80 34');break;
   case 16:p(star,gold);break;
   case 17:p(heart,red);rim('M17 34Q19 20 33 22');break;
   case 18:p(star,milk,null);break;
   case 19:b(50,50,41,gold,ink,4);b(50,50,32,gold,'#a34933',3);p(star,honey,'#ae5330',4);break;
   case 20:p('M70 42L92 25L87 70L70 59Q49 90 9 54Q36 13 70 42Z',blue,ink,4);eye(33,46,1.25);l('M60 45L48 52L62 58',ink,3);break;
   case 21:p('M41 13H82L76 74Q53 89 10 81Q3 53 40 51Z',wood,ink,4);p('M40 21H83V32H40Z',gold);l('M42 37L61 39M42 47L61 49M16 75H70',ink,4);break;
   case 22:p('M11 80L64 27L75 38L21 91Z',wood,ink,5);p('M17 23L36 7L92 59L75 79Z',metal,ink,5);p('M48 16L83 49L68 69L31 34Z',gold);break;
   case 23:o(50,54,31,39,white,ink,4);[29,53,71].forEach((x,i)=>d(x,43+i*10,6,'#8a78d5'));break;
   case 24:p('M44 6Q95 52 78 77Q64 98 34 89Q2 74 23 34L36 46Q51 36 44 6Z',red,'#ae3658',3);p('M47 47Q19 79 50 89Q71 84 47 47',milk,null);break;
   case 25:for(let i=0;i<5;i++)b(48+20*Math.sin(i*1.25),50+18*Math.cos(i*1.25),23,'#fff7f1ca',null);break;
   case 26:l('M24 36C29 -4 96 12 66 44Q48 58 48 64',ink,20);l('M24 36C29 -4 96 12 66 44Q48 58 48 64',milk,12);b(48,84,8,milk,ink,4);break;
   case 27:r(36,7,26,56,10,gold,ink,5);b(49,80,10,gold,ink,5);break;
   case 29:b(50,50,36,'#a5f6ff40','#ddfaff',5);l('M24 46Q32 27 45 26','#fff',6);break;
   case 30:for(let i=0;i<3;i++){g.save();g.translate(50,50);g.rotate(i*tau/6);l('M0 -40V40M-9 -31L0 -20L9 -31M-9 31L0 20L9 31','white',6);g.restore()}break;
   case 31:l('M32 75V23L78 13V63M32 39L78 30',ink,10);o(22,77,14,11,gold,ink,5);o(68,65,14,11,gold,ink,5);break;
   case 32:r(30,44,40,44,16,white,ink,4);p('M8 50C8 -1 88 -12 92 50Q50 65 8 50Z',red,ink,4);d(33,29,8,milk);d(64,37,10,milk);mug(67,.69);break;
   case 33:for(let i=0;i<8;i++){g.save();g.translate(50,50);g.rotate(i*tau/8);r(-8,-43,16,22,2,honey,ink,3);g.restore()}b(50,50,30,gold,ink,4);b(50,50,15,ink);break;
   case 35:b(50,50,43,'#24175899','#70fffa',3);b(50,50,39,null,'#fff9d4',2);b(50,50,31,null,'#fdbbff',2);for(let i=0;i<10;i++)d(50+35*Math.cos(i*tau/10),50+35*Math.sin(i*tau/10),1.7,'white');break;
   case 37:l('M45 10V68Q43 89 63 86Q83 82 77 63',ink,9);l('M45 10V68Q43 89 63 86Q83 82 77 63','white',4);b(45,12,6,metal);p('M76 48L65 66L86 63Z',metal);break;
   case 38:for(let i=0;i<6;i++)b(50+25*Math.cos(i*tau/6),50+25*Math.sin(i*tau/6),16,red);b(50,50,18,gold);break;
   case 40:p('M11 45L58 14L88 41L88 76L12 81Z',gold,ink,4);[24,49,67].forEach((x,i)=>b(x,52+i*9,6,'#cb6b29'));break;
   case 41:p('M24 61L66 11L87 8L85 32L38 77Z',white,ink,5);l('M12 89L30 71',ink,14);l('M9 53L48 87',ink,13);l('M9 53L48 87',honey,8);break;
   case 42:p('M18 81L6 24L32 45L51 10L70 44L93 22L82 81Z',gold,ink,4);b(50,62,9,red);break;
   case 43:r(11,11,78,78,13,white,ink,5);r(17,17,66,66,7,milk,'#d1a76c');b(50,50,12,red);break;
   case 45:r(7,24,86,57,5,milk,ink,4);p('M9 24L50 61L91 24Z',white,ink,4);b(50,53,9,red);break;
   case 47:r(16,9,68,82,16,wood,ink,5);for(const y of [23,63])r(10,y,80,14,4,metal,ink,3);l('M33 14V86M67 14V86','#512342',2);break;
   case 49:o(50,57,32,26,white);o(50,37,25,21,white);p('M40 44L61 43L51 54Z',gold);eye(38,34,.9);eye(62,34,.9);b(34,18,7,red);b(47,12,8,red);b(59,16,7,red);break;
   case 51:o(50,50,42,7,'#160b27a0',null);break;
   case 52:b(37,47,18,'#fff4',null);b(60,43,22,'#fff4',null);r(7,49,86,14,7,'#fff4',null);break;
   case 55:l('M12 83L64 31','#41213a',9);r(39,12,44,52,12,white,ink,5);mug(38,.7);break;
   case 56:b(50,50,37,white,ink,4);rim('M24 43Q32 23 45 23');break;
   case 64:p(heart,'white',null);break;
   case 65:p('M22 12H78V89L50 70L22 89Z','white',null);break;
   case 66:p('M24 12L88 50L24 88Z','white',null);break;
   case 67:r(21,17,20,66,5,'white',null);r(59,17,20,66,5,'white',null);break;
   case 68:l('M16 66L50 32L84 66','white',12);break;
   case 69:l('M16 34L50 68L84 34','white',12);break;
   case 70:b(50,50,46,'#141325bf',null);break;
   case 71:p('M10 70Q23 15 53 30L70 42L88 12L88 88L69 58L55 68Q18 80 10 70Z','white',null);break;
  }
 }
 const skies={
  teal:['#0a5388','#26cad9','#fff2ac','#3f91ae','#0d5474','#0c3752'],
  dusk:['#342f93','#ab74de','#ffbb94','#8655af','#3d2a7e','#171840'],
  gold:['#972241','#f37651','#ffe47b','#b35152','#743747','#311833'],
  lava:['#4c123a','#ea3e3a','#ffce4f','#962644','#571534','#210c28'],
  ice:['#3c67ce','#70daf0','#f2eaff','#74a8de','#4870a8','#172c57'],
  mint:['#0d214c','#2b8897','#93fff7','#346684','#123653','#091733'],
  coral:['#66247b','#fc7974','#ffe398','#ac4474','#553268','#241938'],
  lilac:['#372871','#c86fd4','#ffd7d9','#74489e','#4a2862','#25182f'],
  violet:['#191154','#693cb1','#ff8abe','#603777','#332560','#150c32'],
  sand:['#0b6299','#55d6ec','#ffe57d','#ff9751','#c75743','#582741'],
  sky:['#244faf','#69d8ff','#fff2e8','#659fed','#42469b','#252255']
 };
 function scenery(g,index){
  const {oval:o,ball:b,box:r,path:p,line:l,grad,at,dot:d}=pen(g);
  const {scene,palette}=clips[index];
  const [top,mid,light,far,base,floor]=skies[palette];
  const cold=scene==='alpine',forest=scene==='forest'||scene==='graves'||scene==='lake';
  let seed=349+index*1009;
  const random=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
  r(0,0,376,640,0,grad(top,mid,light,-15,303),null);
  const sunX=index%2?85:279,sunY=118+index%4*23;
  for(let i=5;i>=0;i--)d(sunX,sunY,31+i*14,i?'#ffffd910':'#fff9c7ed');
  for(let i=0;i<52;i++)d(random()*376,random()*245,random()*1.9,'#fff6');
  for(let i=0;i<12;i++){
   const x=random()*376,y=random()*223,s=random()*41+12;
   o(x,y,s,5,'#fff4',null);o(x+7,y-5,s*.51,8,'#fff3',null);
  }
  const hill=(x,y,w,h,c)=>{
   p('M'+(x-w)+' '+y+'L'+x+' '+(y-h)+'L'+(x+w)+' '+y+'Z',c,null);
   p('M'+x+' '+(y-h)+'l'+w+' '+h+'h-'+w+'Z','#1b093f33',null);
   if(cold||scene==='peaks')p('M'+(x-w*.33)+' '+(y-h*.67)+'l'+w*.33+' -'+h*.33+'l'+w*.33+' '+h*.33+'l-'+w*.21+' -'+h*.1+'l-'+w*.17+' '+h*.13+'l-'+w*.12+' -'+h*.12+'Z','#fffaffd9',null);
  };
  for(let j=0;j<2;j++)for(let i=0;i<=6;i++)hill(i*72-23,334+45*j,61+random()*43,93+random()*117-21*j,j?base:far);
  function pine(x,y,h,c){
   at(x,y,h/100,()=>{
    r(-4,-73,8,73,0,c,null);
    for(let j=0;j<3;j++){
     p('M0 '+(-100+21*j)+'l'+(21+j*5)+' 45h-'+(42+j*10)+'Z',c,null);
     if(cold)p('M0 '+(-100+21*j)+'l12 23l-10 -5l-12 4Z',milk,null);
    }
   });
  }
  if(scene==='city'||scene==='port'){
   for(let i=0;i<11;i++){
    const x=i*43-16,y=154+random()*114,w=19+random()*27;
    r(x-w/2,y,w,192,1,base,null);r(x-w/2-4,y-3,w+8,11,2,floor,null);
    p('M'+(x-w*.7)+' '+y+'l'+w*.7+' -61l'+w*.7+' 61Z',floor,null);
    d(x,y-61,3.2,light);
    for(let j=0;j<4;j++)r(x-3,y+12+j*19,6,10,3,random()>.5?light:floor,null);
   }
   p('M-5 151Q123 266 208 173M208 173Q298 111 384 225',null,base,3);
   for(let i=0;i<7;i++)d(i*25,157+i*21-i*i*2,3,light);
  }
  r(0,351,376,289,0,grad(far,base,floor,340,552),null);
  if(cold||scene==='peaks'||forest){
   for(let i=0;i<18;i++)pine(i*26-29,366+random()*48,62+random()*105,base);
   for(let i=0;i<4;i++)pine(i%2?364-i*14:3+i*22,385+i*10,146+random()*116,floor);
   if(cold||scene==='peaks'){
    o(128,451,355,85,'#deecff',null);o(375,489,263,141,'#adc7ff',null);
    for(let j=0;j<60;j++)o(15+random()*359,380+random()*105,1+random()*5,1.8,'#fff8',null);
   }
  }
  if(scene==='docks'||scene==='lake'||scene==='port'){
   r(0,285,376,178,0,grad(mid,base,floor,266,470),null);
   for(let i=0;i<97;i++){
    const x=random()*376,y=284+random()*144;
    r(x,y,2+random()*38,random()*3,1,Math.abs(x-sunX)<40?'#ffffd6aa':'#d9f9ff55',null);
   }
   if(scene==='docks'){
    for(let i=0;i<4;i++)p('M-5 '+(370+i*28)+'l'+(195+i*20)+' -12l20 31L-5 '+(397+i*28)+'Z','#b86135',floor,3);
    for(const x of [15,175]){r(x-9,342,24,64,5,'#a34c3a',floor,3);o(x+3,342,12,7,'#edb84a',floor);r(x-10,358,26,10,3,milk,floor)}
    for(const s of [-1,1])at(s===1?-10:386,0,s,()=>{
     l('M5 356Q61 194 17 96',floor,17);
     for(let j=0;j<6;j++){g.save();g.translate(16,95);g.rotate(-1.9+j*.68);p('M0 0Q57 -46 119 26Q48 -2 0 9Z',floor,null);g.restore()}
    },1);
   }
  }
  if(scene==='desert'||scene==='savanna'){
   for(let i=0;i<4;i++)o(i%2?359:21,380+i*47,262,81,[far,base,far,floor][i],null);
   for(const x of [22,335])at(x,348,1,()=>{
    if(scene==='desert'){l('M0 0v-101 M-16 -72v20l16 8 M21 -63v22l-20 9',floor,11)}
    else{l('M0 0l7 -95l22 -40M6 -89L-33 -143',floor,10);o(1,-143,72,18,floor,null);o(51,-132,46,14,floor,null)}
   });
   for(let j=0;j<45;j++)o(random()*376,366+random()*110,random()*9,1.5,'#ffe49b77',null);
  }
  if(scene==='graves')for(const [x,y] of [[20,403],[308,389],[62,468],[211,436],[363,494]]){
   r(x-18,y-48,36,48,12,far,floor,3);l('M'+x+' '+(y-37)+'v23m-8 -14h16',floor,4);
  }
  if(scene==='cavern'||scene==='forge'||scene==='vault'){
   for(let j=0;j<10;j++){
    const x=j*44-12,h=42+random()*116;
    p('M'+x+' 0l20 '+h+'L'+(x+58)+' 0Z',base,null);
   }
   for(let k=0;k<3;k++)for(const x of [k*16,376-k*16])r(x-21,54+k*42,43,319,7,k===0?floor:base,null);
   if(scene==='vault'||scene==='forge'){
    for(let i=0;i<3;i++)o(188,213,186-14*i,159-14*i,null,[floor,far,base][i],17);
    for(let i=0;i<12;i++)d(188+172*Math.cos(i*tau/12),213+145*Math.sin(i*tau/12),5,light);
    for(let i=0;i<5;i++){r(0,344+i*41,376,40,2,i%2?base:far,floor,2)}
   }
   if(scene==='vault')for(let i=0;i<81;i++)o(random()*376,363+random()*123,11,6,i%2?honey:'#e49918','#ab4b2b',1.5);
   else{
    r(0,371,376,110,0,grad(light,mid,base,371,487),null);
    for(let i=0;i<44;i++)r(random()*376,376+random()*40,random()*46,2,1,'#fff2a3be',null);
    o(177,451,156,57,floor,null);
   }
  }
  for(let j=0;j<2;j++){
   const x=j?380:-6;
   for(let i=0;i<16;i++)o(x+(random()-.5)*95,452+random()*102,21,36,floor,null);
  }
  // Quiet edges behind the creator, actions and seek bar.
  r(0,0,376,640,0,grad('#080b25ee','#080b2500','#080b2500',0,144),null);
  r(0,0,376,640,0,grad('#080b2500','#090a21e8','#090a21',386,525),null);
 }
 function sheet(type){
  const cast=type==='Cast',per=cast?4:8;
  const c=document.createElement('canvas');
  c.width=c.height=1024;
  const g=c.getContext('2d');
  for(let i=0;i<per*per;i++){
   const s=1024/per;
   g.save();g.translate(i%per*s,Math.floor(i/per)*s);g.scale(s/100,s/100);
   draw(g,i+(cast?0:16));g.restore();
  }
  return c;
 }
 function background(i){
  const c=document.createElement('canvas');c.width=256;c.height=512;
  const g=c.getContext('2d');g.scale(c.width/376,c.height/640);scenery(g,i);return c;
 }
 function badge(g,folder){
  const {box,path,grad,at}=pen(g);
  function war(){
   box(0,0,100,100,25,grad('#282242','#131227','#06071b'),null);
   const mark='M22 19H40V44L61 19H82L54 50L82 81H58L40 57V81H22Z';
   at(3,3,1,()=>path(mark,'#00efde',null));
   at(-3,-3,1,()=>path(mark,'#ff4566',null));
   path(mark,'white',null);
  }
  if(!folder){war();return}
  box(0,0,100,100,25,grad('#d4e2fff0','#a8b7e9f0','#9099d0f0'),null);
  at(11,12,.36,war);
  at(53,12,.36,()=>{
   // Miniature version of the SpotiFight pennant in tools/music-icon.cjs.
   box(0,0,100,100,25,grad('#303f38','#101917','#08110e'),null);
   path('M43 17L59 13L57 21C70 24 79 23 89 16L72 46L87 41L58 70L68 50L56 54L65 38L54 37L46 70C43 85 19 93 14 79C9 65 26 57 35 58Z',grad('#90ffab','#4df790','#13d981'),null);
   path('M43 17L59 13L57 21C70 24 79 23 89 16L73 32L52 29L35 58Z M14 79C9 65 26 57 35 58Z','#ccffd685',null);
   path('M23 22L26 31L35 34L26 37L23 46L20 37L11 34L20 31Z','#ffdf58',null);
  });
 }
 // Allocate only the active landscape and two reusable sprite atlases.
 function player(){
  const cast=sheet('Cast'),props=sheet('Props');
  let base,index=-1;
  function paint(g,i,t){
   g.save();
   g.scale(g.canvas.width/376,g.canvas.height/640);
   if(i<4){
    paintKekScene(g,i,t/100);
    g.restore();
    return;
   }
   if(index!==i){base=background(i);index=i}
   g.drawImage(base,0,0,376,640);
   for(const keys of clips[i].tracks){
    const sprite=keys[0],actor=sprite<16,n=actor?4:8,id=actor?sprite:sprite-16,size=1024/n;
    if(t<keys[1][0])continue;
    for(let k=2;k<keys.length;k++){
     const a=keys[k-1],b=keys[k];
     if(t>b[0])continue;
     const u=(t-a[0])/(b[0]-a[0]),s=u*u*(3-2*u);
     const x=a[1]+s*(b[1]-a[1]),y=a[2]+s*(b[2]-a[2]),w=a[3]+s*(b[3]-a[3]);
     g.globalAlpha=(a[4]??1)*(1-s)+(b[4]??1)*s;
     g.drawImage(actor?cast:props,(id%n)*size,Math.floor(id/n)*size,size,size,x-w/2,y-w/2,w,w);
     break;
    }
   }
   g.restore();
  }
  paint.avatar=(g,i)=>{
   if(i<4){
    const [x,y,w,t]=[[39,129,166,.18],[68,145,126,0],[67,120,182,0],[158,151,114,0]][i];
    g.save();
    g.scale(g.canvas.width/w,g.canvas.height/w);
    g.translate(-x,-y);
    paintKekScene(g,i,t);
    g.restore();
    return;
   }
   const tracks=clips[i].tracks;
   const [sprite]=tracks.find(track=>track[0]<16)||tracks[0];
   const actor=sprite<16,n=actor?4:8,id=actor?sprite:sprite-16,size=1024/n;
   g.clearRect(0,0,g.canvas.width,g.canvas.height);
   g.drawImage(actor?cast:props,(id%n)*size,Math.floor(id/n)*size,size,size,0,0,g.canvas.width,g.canvas.height);
  };
  return paint;
 }
 return {clips,sheet,background,badge,player};
})();
