'use strict';

// Labels are a selection of the mainland projections from tools/worldmap_data.py,
// rounded to the nearest unit on the 1024 x 1024 artwork. No player coordinates.
function streetView(team,restore){
 const catalogue=restore?.catalogue||taxiDemo.rides(team,emptyTaxi);
 const {origin,stops}=catalogue;
 const capitals={
  'Stormwind City':[659,634],Ironforge:[737,484],Undercity:[677,229],
  Orgrimmar:[361,431],Darnassus:[90,108],Teldrassil:[135,98],'Thunder Bluff':[186,551]
 };
 const places={...capitals,'Booty Bay':[673,869],'Blackrock Mountain':[739,596],
  Auberdine:[165,247],Everlook:[373,235],Gadgetzan:[337,790],Theramore:[365,653],
  Southshore:[715,324],Ratchet:[335,538],Astranaar:[198,390],Crossroads:[291,520],
  'Menethil Harbor':[725,443],Hammerfall:[834,328],Darkshire:[743,712],Stratholme:[837,161],
  Nighthaven:[289,188],'Cenarion Hold':[155,773],'Camp Mojache':[175,677],
  'Stonetalon Peak':[127,396],Thelsamar:[810,508],Stonard:[824,709],Lakeshire:[782,668],
  'Freewind Post':[283,721],Kargath:[780,558],'The Sepulcher':[632,272],
  'Nethergarde Keep':[830,735],'Tidegear Coast':[658,466],"Grom'gol":[687,787],
  'Aerie Peak':[773,280],'Tarren Mill':[730,292],'Sentinel Hill':[652,716]
 };
 const root=document.createElement('section');
 root.className='streets';
 root.setAttribute('aria-label','Azeroth · Simulated Taxi offers');
 const tool=(id,label,body)=>'<button data-street="'+id+'" title="'+label+'" aria-label="'+label+'">'+body+'</button>';
 const locate='<svg width="24" height="24" viewBox="0 0 24 24" aria-hidden="true" stroke="currentColor" stroke-width="2" fill="none">'+
  '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3" fill="currentColor"/><path d="M12 0v4m0 16v4M0 12h4m16 0h4"/></svg>';
 root.innerHTML='<nav aria-label="Focus map">'+tool('world','Azeroth','Azeroth')+
  tool('west','Kalimdor','Kalimdor')+tool('east','Eastern Kingdoms','Eastern Kingdoms')+'</nav>'+
  '<div class="streetViewport" tabindex="0" role="region" aria-label="Drag or use arrow keys to pan. Scroll, pinch or press plus and minus to zoom.">'+
  '<img class="streetSheet" draggable="false" alt="Kalimdor and the Eastern Kingdoms">'+
  '<svg class="streetLine" aria-hidden="true" viewBox="0 0 400 400"><line/></svg>'+
  '<div class="streetPlace" aria-hidden="true"></div><div class="streetLabels" aria-hidden="true"></div>'+
  '<div class="streetPins"></div><div class="streetTip" role="tooltip" hidden></div></div>'+
  '<div class="streetTools">'+tool('minus','Zoom out','−')+tool('fit','Show all of Azeroth','100%')+tool('plus','Zoom in','+')+
   tool('locate','Center on sample location · '+origin,locate+origin)+'</div>'+
  '<p>Demo · Drag to pan. Scroll or pinch to zoom.</p>'+tool('clear','Clear my route','Clear my route')+
  '<div class="streetInfo">'+symbol('taxi',40)+'<span role="timer"></span>'+tool('search','Search for sample drivers','Search')+'</div>'+
  '<div class="streetActions">'+tool('offers','All offers','All offers')+
   tool('taxi','Open Taxi','Taxi'+symbol('next',17))+'</div>';
 const get=selector=>root.querySelector(selector);
 const key=id=>get('[data-street="'+id+'"]');
 const port=get('.streetViewport'),sheet=get('.streetSheet'),locator=get('.streetPlace');
 const tip=get('.streetTip'),bar=get('.streetInfo span'),search=key('search');
 sheet.src=cityArt(theme==='Dusk'?'WorldMap/Night':'WorldMap/Day');
 const maximum=6;
 let {scale=1,x=0,y=0}=restore||{};
 let count=restore?.count||0;
 let trace=stops[restore?.trace]?.offers.length?restore.trace:null;
 const line=get('.streetLine line');
 const read=()=>({scale,x,y});
 const nav=atlasNavigation(port,400,maximum,read,draw);
 const project=([u,v])=>[x+u*scale*400/1024,y+v*scale*400/1024];
 const setPos=(node,u,v)=>{node.style.transform='translate('+Math.round(u)+'px,'+Math.round(v)+'px)'};
 const labels=[];
 function label(name,point,kind,from=1){
  const node=document.createElement('span');
  node.className=kind;
  node.textContent=name;
  get('.streetLabels').append(node);
  const mark=document.createElement('i');
  get('.streetLabels').append(mark);
  labels.push({node,mark,point,kind,from,name,stop:stops.findIndex(s=>s.name===name)});
 }
 label('Kalimdor',[235,972],'continent');
 label('Eastern Kingdoms',[786,972],'continent');
 label(origin,places[origin],'here');
 for(const {name} of stops)label(name,places[name],'stop');
 for(const [name,point] of Object.entries(places)){
  if(!labels.some(a=>a.name===name))label(name,point,'town',capitals[name]?1:1.4);
 }
 if(restore?.source){
  appBack('Taxi');
  root.goBack=()=>{
   openApp('taxi',{returning:{...restore.source,scan:root.dataset.scan},catalogue});
   return true;
  };
 }
 function taxi(destination,routes=false){
  if(!root.isConnected||document.hidden)return;
  openApp('taxi',{...read(),destination,routes,trace,scan:root.dataset.scan,count,catalogue,source:restore?.source});
 }
 const pins=stops.map(({name,offers},i)=>{
  const pin=document.createElement('button');
  const quote=offers.map(({driver,fare})=>driver+' · '+taxiDemo.coins(fare));
  pin.dataset.stop=i;
  const hint=offers.length===1?'Review quote':'Choose an offer';
  pin.setAttribute('aria-label',name+' · '+quote.join(', ')+'. '+hint+'. Right-click for routes.');
  pin.innerHTML='<img alt="" draggable="false" src="'+cityArt('WorldMap/Cab')+'">'+
   (offers.length>1?'<b>'+offers.length+'</b>':'');
  pin.onclick=()=>{if(!pin.hidden&&!nav.dragging())taxi(i)};
  pin.oncontextmenu=e=>{
   e.preventDefault();
   if(!pin.hidden&&!nav.dragging())taxi(i,true);
  };
  const point=places[name];
  function show(){
   if(nav.dragging())return;
   const [,v]=project(point);
   tip.classList.toggle('above',v>=200);
   tip.innerHTML='<strong>'+name+'</strong>'+quote.join(' &nbsp; • &nbsp; ')+
    '<small>'+hint+' · Right-click for routes</small>';
   tip.hidden=false;
  }
  pin.onfocus=show;
  pin.onpointerenter=e=>{if(e.pointerType!=='touch')show()};
  pin.onpointerleave=pin.onblur=()=>{tip.hidden=true};
  get('.streetPins').append(pin);
  return {pin,point,offers};
 });
 // Keep the whole target inside the crop. The two close Alliance stops fan
 // apart at overview scale and return to their own coordinates on zoom.
 function layoutPins(){
  const fit=n=>Math.min(372,Math.max(28,n));
  const positions=pins.map(({point,offers})=>{
   if(!offers.length)return;
   const [u,v]=project(point);
   if(u>=0&&u<=400&&v>=0&&v<=400)return [fit(u),fit(v-20)];
  });
  const [capital,,mountain]=positions;
  if(capital&&mountain&&mountain[0]-capital[0]<56&&Math.abs(capital[1]-mountain[1])<56){
   capital[0]=Math.max(28,Math.min(316,(capital[0]+mountain[0])/2-28));
   mountain[0]=capital[0]+56;
  }
  return positions.slice(0,count);
 }
 function draw(z=scale,left=x,top=y){
  if(scale!==z||x!==left||y!==top)tip.hidden=true;
  scale=z;x=Math.max(400*(1-z),Math.min(0,left));y=Math.max(400*(1-z),Math.min(0,top));
  sheet.style.transform='translate('+x+'px,'+y+'px) scale('+scale+')';
  key('fit').textContent=Math.round(scale*100)+'%';
  key('plus').disabled=scale===maximum;
  key('minus').disabled=scale===1;
  key('world').setAttribute('aria-pressed',String(scale===1));
  key('west').setAttribute('aria-pressed',String(scale===1.9&&x===0));
  key('east').setAttribute('aria-pressed',String(scale===1.9&&x===400*(1-scale)));
  const points=layoutPins();
  const occupied=[];
  const [cx,cy]=project(places[origin]);
  const route=stops[trace];
  get('p').hidden=!!route;
  key('clear').hidden=!route;
  line.style.display=route?'':'none';
  if(route){
   const [u,v]=project(places[route.name]);
   for(const [name,value] of Object.entries({x1:cx,y1:cy,x2:u,y2:v}))line.setAttribute(name,value);
   key('clear').textContent='Clear route · '+route.name;
  }
  locator.hidden=cx<10||cx>390||cy<10||cy>390;
  setPos(locator,cx,cy);
  occupied.push([cx,cy,10,10]);
  pins.forEach(({pin},i)=>{
   pin.hidden=!points[i];
   if(pin.hidden)return;
   const [u,v]=points[i];
   setPos(pin,u-24,v-24);
   occupied.push([u,v,26,26]);
  });
  // Capital and settlement labels stay at reading size while the artwork
  // scales. Cull collisions with pins and higher-priority names at every zoom.
  for(const item of labels){
   const {node,mark,point,kind,from,width,stop}=item;
   const mainland=kind==='continent';
   const isCab=points[stop];
   const [u,v]=isCab||project(point);
   const dx=isCab?32:kind==='here'?17:10;
   const dy=isCab?42:kind==='here'?26:19;
   mark.hidden=node.hidden=true;
   if(!width||scale<from||mainland&&scale>1.3||u<0||u>400||v<0||v>400)continue;
   const a=width/2;
   const dot=!mainland&&!isCab&&kind!=='here';
   if(dot&&(u<5||u>395||v<5||v>395||occupied.some(([ox,oy,w,h])=>Math.abs(ox-u)<w+6&&Math.abs(oy-v)<h+6)))continue;
   const angles=mainland?[[0,0]]:item.name==='Teldrassil'?[[0,-dy],[dx+a,0]]:
    item.name==='Darnassus'?[[0,dy],[dx+a,0]]:[[dx+a,0],[-dx-a,0],[0,dy],[0,-dy]];
   for(const [du,dv] of angles){
    const px=Math.max(a+5,Math.min(395-a,u+du)),py=v+dv;
    if(py<13||py>387||du&&Math.abs(u-px)<a+dx-.1||occupied.some(([ox,oy,w,h])=>Math.abs(px-ox)<a+w+4&&Math.abs(py-oy)<h+12))continue;
    if(dot){
     mark.hidden=false;
     setPos(mark,u-4,v-4);
     occupied.push([u,v,4,4]);
    }
    setPos(node,px-a,py-10);
    occupied.push([px,py,a,10]);
    node.hidden=false;
    break;
   }
  }
 }
 function center(point,z){draw(z,200-point[0]*z*400/1024,200-point[1]*z*400/1024)}
 key('world').onclick=key('fit').onclick=()=>draw(1,0,0);
 key('west').onclick=()=>center([248,286],1.9);
 key('east').onclick=()=>center([771,494],1.9);
 key('plus').onclick=()=>nav.zoom(1.5);
 key('minus').onclick=()=>nav.zoom(2/3);
 key('locate').onclick=()=>center(places[origin],4);
 key('clear').onclick=()=>{trace=null;draw();port.focus({preventScroll:true})};
 key('offers').onclick=()=>taxi(null);
 key('taxi').onclick=()=>taxi('roles');
 const scan=taxiDemo.discover(root,(state,left)=>{
  const active=state==='active';
  const found=active?Math.min(stops.length,16-left):state==='done'?stops.length:count||stops.length;
  if(found>count){count=found;draw()}
  const n=pins.slice(0,count).reduce((sum,p)=>sum+p.offers.length,0);
  const status=active?'Searching '+left+'s':root.dataset.preloaded?'Login check':state==='done'?'Complete':left?'Retry in '+left+'s':'Stopped';
  bar.textContent=status+' · '+(!n&&state==='done'?'No drivers':n+' offers');
  search.textContent=active?'Stop':'Search';
  search.setAttribute('aria-label',search.title=active?'Stop search':'Search for sample drivers');
  search.disabled=!active&&!!left;
 },restore?.scan,catalogue);
 search.onclick=scan.toggle;
 queueMicrotask(()=>{
  if(!root.isConnected)return;
  for(const item of labels)item.node.hidden=false;
  for(const item of labels)item.width=item.node.offsetWidth;
  draw();
  if(restore&&'destination' in restore&&trace==null){
   const pin=pins[restore.destination]?.pin;
   (pin&&!pin.hidden?pin:key(restore.destination==='roles'?'taxi':'offers')).focus({preventScroll:true});
  }
 });
 return root;
}
