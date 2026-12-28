// A deterministic scene, rendered once. Native device gradients for the two themes.
function lake(w,h,seed){
 const cv=document.createElement('canvas');
 cv.width=w;cv.height=h;
 const g=cv.getContext('2d');
 const rand=()=>((seed=seed*16807%2147483647)/2147483647);
 const y0=h*.65,light=w*.72;
 function band(a,b,colors){
  const grad=g.createLinearGradient(0,a,0,b);
  colors.forEach((c,i)=>grad.addColorStop(i/(colors.length-1),c));
  g.fillStyle=grad;g.fillRect(0,a,w,b-a);
 }
 function glow(x,y,r,c){
  const grad=g.createRadialGradient(x,y,0,x,y,r);
  grad.addColorStop(0,c);grad.addColorStop(1,'transparent');
  g.fillStyle=grad;g.fillRect(x-r,y-r,r*2,r*2);
 }
 function dot(x,y,r,c){
  g.fillStyle=c;g.beginPath();g.arc(x,y,r,0,Math.PI*2);g.fill();
 }
 band(0,y0,['#0c2245','#315e9c','#968dc5','#f5a08a','#ffcf9d']);
 for(let i=0;i<430;i++)dot(rand()*w,rand()**2*y0*.6,rand()*1.65,'#ffffff88');
 glow(light,h*.42,h*.32,'#ffbf7d98');
 dot(light,h*.42,h*.044,'#fff0cc');
 for(let i=0;i<65;i++){
  let x=w*rand(),y=h*(.25+.25*rand());
  g.fillStyle='#ffd8c624';g.beginPath();
  g.ellipse(x,y,rand()*w*.32,h*.004*rand(),-.055,0,Math.PI*2);g.fill();
 }
 function pine(x,y,s){
  g.beginPath();g.moveTo(x,y-s);
  for(const dir of [1,-1]){
   for(let i=1;i<18;i++){
    const k=dir===1?i:18-i;
    g.lineTo(x+dir*s*(.012+.012*k*rand()),y-s+s*k/17);
    g.lineTo(x+dir*s*.004*k,y-s+s*(k+.1)/17);
   }
  }
  g.fill();
 }
 function ridge(base,slope,color,trees){
  let v=0;
  g.fillStyle=color;
  for(let i=0;i<w;i+=2){
   v=v*.957+(rand()-.5)*h*.012;
   const y=base*h+slope*h*(i/w-.5)+v+Math.sin(i/w*15+base*190)*h*.015;
   if(y<y0)g.fillRect(i,y,2.1,y0-y+1);
   if(trees&&rand()>.4&&y<y0)pine(i,y+10,h*(.008+rand()*trees)+10);
  }
 }
 ridge(.48,-.11,'#976b91',0);ridge(.5,.23,'#614f80',0);
 ridge(.54,-.25,'#493e70',.007);ridge(.58,.24,'#2a315c',.018);
 ridge(.638,-.15,'#192344',.032);
 g.save();g.translate(0,y0*2);g.scale(1,-1);g.drawImage(cv,0,0);g.restore();
 band(y0,h,['#41569542','#272e5788','#051332']);
 for(let i=0;i<740;i++){
  const y=rand()**1.5*h*.35;
  g.fillStyle=i%3?'#bfd2ff27':'#14183352';
  g.fillRect(rand()*w,y+y0,rand()*y*.56+8,1.4);
 }
 for(const d of [1,-1]){
  g.fillStyle='#0b1530';
  for(let i=0;i<160;i++){
   const x=rand()**2;
   pine((d===1?x*.26:1-x*.31)*w,h*1.08,h*(.15+rand()*.48)*(1-x));
  }
 }
 return cv;
}
document.querySelector('#wall').append(lake(800,1580,92));
document.querySelector('#ambience').append(lake(2200,1400,516));
