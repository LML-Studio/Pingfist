// Hand-drawn phone maps. The field notes in src/carnet.json and the layout in
// src/arena.js supply the paths and landmark order. Distances are schematic.
function atlasView({map,names,short,owners,team,pick}){
  const charts = [
    [[276,50,'roof','N Roof'],[126,143,'tunnel','N Tunnel'],[342,100,'ramp','N Ramp'],[51,96,'grave','N GY'],[317,189,'hut','N Hut'],[200,235,'flag','Midfield'],[83,281,'hut','S Hut'],[349,374,'grave','S GY'],[58,370,'ramp','S Ramp'],[126,327,'tunnel','S Tunnel'],[276,420,'roof','S Roof'],[103,50,'flag','N Flag'],[191,50,'steps','N 2F'],[245,143,'top','N Tunnel top'],[103,420,'flag','S Flag'],[191,420,'steps','S 2F'],[245,327,'top','S Tunnel top']],
    [[82,96,'stable'],[78,345,'wood'],[193,226,'forge'],[320,117,'mine'],[308,349,'farm']],
    [[85,114,'ship'],[307,114,'fort'],[78,356,'tent'],[322,356,'ruins'],[200,235,'flag']],
    [[57,83,'grave','Aid Station'],[153,32,'fort','N Bunker'],[161,83,'fort','S Bunker'],[331,32,'mine','Irondeep'],[271,76,'grave','SP GY'],[241,126,'fort','Icewing'],[333,161,'grave','SH GY'],[226,181,'fort','SH Bunker'],[66,192,'grave','Snowfall'],[189,233,'fort','Iceblood'],[306,247,'grave','IB GY'],[223,285,'fort','Tower Pt'],[64,306,'mine','Coldtooth'],[305,329,'grave','FW GY'],[247,373,'fort','E Tower'],[133,363,'fort','W Tower'],[221,444,'hut','Relief Hut'],[129,147,'lord','Balinda'],[78,249,'lord','Galvangar'],[58,32,'lord','Vanndar'],[138,406,'lord',"Drek"]]
  ];
  const pins = charts[map];
  const iconPaths = {
    flag:'M5 22V3q3-2 7 0t7 0v10q-3 2-7 0t-7 0',
    grave:'M4 20h16M7 20V8a5 5 0 0 1 10 0v12M10 10h4m-2-2v6',
    steps:'M3 19h6v-5h5V9h6V4M4 10l6-6m-6 0h6v6',
    roof:'M2 13 12 4l10 9M6 11v8h12v-8',
    tunnel:'M3 21V11a9 9 0 0 1 18 0v10h-5V11a4 4 0 0 0-8 0v10Z',
    top:'M3 21v-2a9 8 0 0 1 18 0v2M6 7h12M9 4l3-3 3 3',
    ramp:'M2 20h19V5ZM3 13l10-9M7 4h6v6',
    hut:'M2 12 12 4l10 8Z M5 13v7h14v-7M12 16v4',
    stable:'M7 4h10l4 5v11H3V9ZM7 20v-9h10v9M8 12l8 7m0-7-8 7',
    wood:'M12 3 6 11h3l-5 6h16l-5-6h3ZM12 17v4',
    forge:'m9 4 3-2 10 10-3 3ZM5 21l-2-2L13 9l2 2Z',
    farm:'M12 21V7m0 5Q4 13 4 5q8 1 8 7Zm0 5q8 0 8-7-7 0-8 7Zm0-10q-4-2 0-6 4 4 0 6Z',
    mine:'m5 20 13-13M6 4q12-1 14 14L13 10Z',
    ship:'M4 20h16M2 14h20l-4 4H6Zm10-12v12m-2-10-6 7h6Zm4 0 6 7h-6Z',
    tent:'M2 20 14 3M10 3l12 17H2m6 0 4-6 4 6',
    ruins:'M2 8l10-5 10 5ZM5 11v6m7-6v6m7-6v6M3 20h18',
    fort:'M4 4h3v3h3V4h4v3h3V4h3v6l-2 2v8H6v-8l-2-2ZM12 17v3',
    lord:'M3 6l5 5 4-7 4 7 5-5-2 11H5ZM6 20h12',
    eye:'M2 12Q12-4 22 12 12 28 2 12ZM9 12a3 3 0 1 1 6 0 3 3 0 1 1-6 0',
    plus:'M4 12h16M12 4v16',minus:'M4 12h16',
    fit:'M3 9V3h6m6 0h6v6M3 15v6h6m6 0h6v-6',
    layers:'m3 8 9-5 9 5-9 5Zm0 5 9 5 9-5m-18 4 9 5 9-5',
    list:'M3 6h1m4 0h13M3 12h1m4 0h13M3 18h1m4 0h13',
    map:'M3 5l6-2 6 2 6-2v16l-6 2-6-2-6 2ZM9 3v16m6-14v16'
  };
  const icon=k=>'<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="'+iconPaths[k]+'"/></svg>';
  const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('');
  const group=(body,attr='')=>'<g '+attr+'>'+body+'</g>';
  const detail=body=>group(body,'class="atlasDetail"');
  const path=(d,fill,stroke='none',w=0,extra='')=>'<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+w+'" '+extra+'/>';
  const line=(d,color,w,extra)=>path(d,'none',color,w,extra);
  const tag=(x,y,word,angle=0,fill='#536151')=>'<text transform="translate('+x+' '+y+') rotate('+angle+')" fill="'+fill+'" text-anchor="middle" font-size="11.5" font-weight="700" letter-spacing="1.5">'+word+'</text>';
  const road=(d,width=8,color='#fffefa')=>line(d,'#bba88f',width+2.1)+line(d,color,width);
  const trail=d=>line(d,'#fffcf4',3.5,'stroke-dasharray="6 4"');
  const bridge=(x,y,length,width,angle)=>group(
    path('M-8 -3H8V'+(length+3)+'H-8Z','#886a4c','#fffde5',2)+
    repeat(Math.floor(length/4),i=>line('M-6 '+i*4+'h12','#f8dd9f',3.2)),
    'transform="translate('+x+' '+y+') rotate('+angle+') scale('+width+' 1)"');
  const trees=(x,y,w,h,n,pine=false,invert=false)=>detail(repeat(n,i=>{
    const radius=Math.sqrt((i*29%n)/n),theta=i*2.4+x;
    const dx=Math.round(x+w*radius*Math.sin(theta)),dy=Math.round(y+h*radius*Math.cos(theta)),s=3+i%4;
    const color=pine?['#91b6af','#97b9a9','#a1c5bb'][i%3]:['#90bfa0','#7eb997','#9bc6a2'][i%3];
    return pine?path('M'+dx+' '+(invert?dy+s*2:dy)+'l-'+s+' '+(invert?-s*2:s*2)+'h'+s*2+'Z',color):
      '<circle cx="'+dx+'" cy="'+dy+'" r="'+s+'" fill="'+color+'"/>';
  }));
  const blocks=(x,y,angle=0,cold=false)=>detail(group(
    path('M-27 -24h18v12h-18ZM10 -19h16v11H10ZM-16 10H3v8h-19ZM16 13h12v15H16Z',cold?'#aec1cc':'#e8c7a6',cold?'#839fae':'#bb9b80',1.2)+
    line('M-25 -18h14M12 -13h12M-14 14H1M22 15v11','#fff6e1',1.5),
    'transform="translate('+x+' '+y+') rotate('+angle+')"'));
  const crest=(x,y,height)=>detail(group(
    path('M-19 24-10 9-4 13 7-8 14 7 19 6 29 24Z','#b3c6d5')+path('M7-8 14 7 19 6 29 24H3Z','#96b0c2')+
    path('M-1 8 7-8 15 9 8 5 5 10 3 6Z','#f6fbff'),
    'transform="translate('+x+' '+y+') scale('+height+')"'));
  const compass=(x,y)=>group(path('M0 -10 -6 5 0 2 6 5Z','#b24343')+path('M0 2 -6 5 0 9 6 5Z','#485664')+
    '<text text-anchor="middle" y="-12" font-size="11" fill="#273c50" font-weight="700">N</text>','transform="translate('+x+' '+y+')"');
  const paper=['#d9eace','#d2e6cd','#7bc7da','#c9dfe8'][map];
  const gulch=()=>{
    const half=flip=>path('M0 0H400V199Q383 206 367 198T313 205Q291 207 267 181T185 163Q134 172 106 198T33 217L0 213Z','#bfdcba')+
      path('M0 0H400V157Q331 135 303 156T244 136L235 106H152L138 160Q107 166 67 140L0 135Z','#e6dcbf','#d2c496',2)+
      path('M0 0H400V75L337 69 303 40 268 25 155 26 88 58 16 54 0 60Z','#c7dab4')+
      detail(line('M5 204Q55 219 107 181T170 158M250 156Q277 165 309 190T395 183M8 151 Q74 150 123 176M17 142 66 144 120 166','#92b987',1.2))+
      trees(34,23,52,27,23,true,flip)+trees(360,25,47,32,21,true,flip)+trees(56,166,59,32,23,true,flip)+trees(359,170,39,31,17,true,flip)+
      road('M49 87H268C344 84 354 108 333 130Q317 148 280 151L244 181',11)+
      road('M82 87V51H245V89M170 89V50M148 88 143 121 122 144',6)+
      path('M91 30H269V76H90Z','#e4c7af','#b4957c',2.4)+
      path('M97 34H138V70H97ZM150 34H193V70H150ZM204 34H263V70H204Z','#efdbbf','#c99476',1.1)+
      detail(line('M69 100H166M228 100H287','#a88f68',4,'stroke-dasharray="2 3"'))+
      line('M197 69V151','#716961',15)+line('M197 69V151','#e4d9c8',10)+trail('M197 69V151')+
      path('M183 151V144Q198 132 211 144V151Z','#828082','#514e52',1.6)+
      road('M197 156Q211 181 213 198L200 235M115 154Q144 183 157 201L200 235M254 168Q246 194 200 235',5)+
      trail('M243 191Q282 178 315 189L393 214')+blocks(321,187,-20)+blocks(51,85,13);
    return half(false)+group(half(true),'transform="translate(400 470) rotate(180)"')+
      path('M0 215Q29 222 58 212L92 203Q119 210 82 224T38 260L0 274ZM400 253Q369 250 343 265T298 256L339 239Q374 216 400 200Z','#afd5ae')+
      trees(37,233,41,25,19,true)+trees(377,234,32,28,12,true)+
      tag(197,19,'NORTH  /  WARSONG',0,'#80443b')+tag(203,458,'SOUTH  /  SILVERWING',0,'#355c88')+compass(377,38);
  };
  const basin=()=>path('M0 0H400V77Q370 60 338 81T284 69Q250 41 176 65T64 76L0 111Z M0 117 Q29 103 41 168T44 261L118 300Q146 371 75 408L0 420Z M225 470Q206 367 278 376T400 345V470Z','#b6d9b3')+
    path('M10 235Q81 264 117 317T68 397L0 404V246Z','#bacf99','#abbf86',2)+
    path('M400 60C302 47 243 127 298 175S355 249 400 218Z','#d6ceba','#c5b59a',3)+
    detail(line('M390 78C326 58 274 115 318 163S356 205 404 186M399 97C350 83 299 112 351 151S400 165 405 159M396 116 381 111 353 120 387 137 M0 286Q30 272 85 311T0 379M0 300Q32 288 74 318T0 362','#ae9a79',1.5))+
    path('M0 0C87 22 133 60 145 121S116 176 124 225L146 264Q127 286 165 327T239 356L256 410 312 470H333C268 388 294 376 245 328Q235 306 258 280T268 186C229 133 204 176 170 137Q144 121 154 76T40 0Z','#8ac6de','#f9f7d4',4)+
    path('M150 187 187 170 231 179 247 207 232 249 212 284 165 275 151 246Z','#bdd9b2','#f7f4cf',4)+
    trees(212,23,64,30,25)+trees(36,63,43,45,28)+trees(190,409,61,42,31)+trees(360,427,45,43,30)+trees(45,226,29,40,18)+trees(377,283,43,32,21)+
    road('M82 96C128 88 154 114 204 105S280 108 320 117C271 173 250 264 308 349C252 368 138 362 78 345C49 298 38 169 82 96Z',12)+
    road('M15 18Q42 74 82 96M308 349Q351 383 383 447M204 105L193 226L213 356',9)+
    bridge(145,100,17,.86,-88)+bridge(196,149,30,.77,5)+bridge(201,274,41,.84,-10)+bridge(227,356,34,.9,-87)+
    trail('M108 102L116 193 99 245 103 304 78 345M328 130L346 169 339 221 307 269 305 312 308 349')+
    blocks(79,93,12)+blocks(77,342,-30)+blocks(192,223,20)+blocks(311,347,-8)+blocks(321,117,-47)+
    tag(100,201,'West bank',-79)+tag(354,231,'East ridge',-73)+compass(374,42);
  const islands=()=>{
    const north=path('M0 0H400V86Q378 88 392 116T348 135Q296 129 271 164T195 170Q178 169 160 154Q130 134 105 155T43 157Q35 135 18 128L0 123Z','#f4e4ba','#9adee5',16)+
      path('M0 0H400V66L343 99Q299 144 279 124T228 130L200 157Q169 139 151 118L96 126Q50 114 0 105Z','#bfdbab')+
      path('M0 0H400V42Q357 58 340 90T265 83L228 51 189 82 114 56 75 93 0 73Z','#a7cd9f')+
      detail(line('M275 123Q278 80 307 73T377 71M260 113Q271 59 337 58L383 58M33 48Q97 15 145 53','#7fb38a',1.8))+
      trees(28,46,40,42,40)+trees(358,25,58,38,36)+trees(263,96,30,28,16)+trees(147,119,23,32,14)+
      road('M85 114Q107 74 142 78L200 43Q219 57 257 63T315 114M200 43C184 81 217 98 199 159',8)+
      trail('M91 119L137 136 202 131 234 123 301 115')+
      blocks(205,36,-20)+blocks(324,104,37)+
      path('M187 34l7-11h20l9 10-3 11h-29Z','#827e68','#fffee2',2)+
      path('M195 29h19v9h-19Z','#b9ad87');
    const surf=detail(repeat(60,i=>{
      const x=(i*53+19)%400,y=177+((i*i*73)%122),w=5+i%11;
      return line('M'+x+' '+y+'q'+w*.5+' -2 '+w+' 0','#bdebf1',1.3);
    }));
    return surf+north+group(north,'transform="translate(400 470) rotate(180)"')+
      path('M166 150Q193 197 167 227T174 285L176 320H229Q206 287 228 254T218 193Q216 172 249 149Z','#f5e3b5')+
      detail(line('M152 162Q190 190 157 228C129 270 171 290 163 318M246 161Q205 180 238 221T238 271Q214 290 249 313','#d1f2ef',2.5))+
      trail('M199 148L193 212 201 242 194 277 201 326')+
      road('M81 115L70 160 72 285 78 356M315 114L334 174 332 300 322 356',7)+
      bridge(73,148,202,.84,-1.5)+bridge(324,124,201,.88,-2.6)+
      detail(path('M41 127q8 26 24 31l-4 11-15-8-12-20Z','#b18d69','#776148',2)+
        line('M43 150l15-14m-11 5-3-14','#776148',2)+
        path('M327 377h18v8h-18ZM293 360h11v9h-11ZM357 321h23v16h-23Z','#baae90','#827c62',1.5))+
      tag(118,235,'West bridge',-90,'#275d75')+tag(283,235,'East bridge',90,'#275d75')+compass(374,37);
  };
  const valley=()=>{
    const ridge='M0 0H146L162 32 153 68 178 79 149 122 93 134 46 166 36 212 10 247 45 331 26 345 0 349Z M400 0H328L282 41 321 54 348 43 343 86 304 104 342 138 359 207 333 264 381 322 376 421 400 450Z';
    const snow=path('M21 0H165L188 59 201 62 259 13 400 0V190L362 209 373 277 327 329 358 376 306 396 243 472H130L80 397 13 319 45 265 21 234 49 169 117 163 109 126 16 124Z','#e6eff1','#b8d4df',4)+
      path(ridge,'#c6d7dc')+
      detail(line('M24 114L79 103 132 112 160 84 140 22M0 160L56 105 84 108 120 95M17 300L14 262 72 170 143 147 186 118M350 127L351 88 374 53 366 13M375 415L356 363 334 346 367 294 352 255M101 470L87 443 29 365','#b4c9d2',1.4))+
      path('M141 0L168 32 165 59 187 95 171 124 131 130 168 129 200 107 230 65 238 21 261 0Z','#95c9dc','#f4fafb',3)+
      path('M251 98 268 88 301 91 305 116 283 127 269 117Z','#8ccde7','#f7ffff',3)+
      path('M190 96C183 132 256 115 278 144S224 218 228 227Q222 237 260 251L285 267 292 307 255 363 290 415 305 470H318L301 421Q273 364 297 333L309 290 289 249 242 220 289 177 288 142Q267 114 214 114L200 92Z','#a0d6e6');
    return snow+crest(15,126,1.4)+crest(65,138,.75)+crest(341,90,1.2)+crest(375,115,.73)+crest(41,367,1.7)+crest(360,363,.96)+crest(313,403,1.55)+
      trees(41,114,22,16,20,true)+trees(379,80,43,28,17,true)+trees(103,198,34,33,29,true)+trees(368,240,20,39,21,true)+trees(111,316,38,31,22,true)+trees(68,425,26,32,19,true)+
      road('M58 32Q47 51 57 83L83 69 149 70H237L271 76Q240 97 241 119L266 159 275 175Q281 209 200 224L189 233Q215 249 223 285L265 315 305 329 272 353 247 373 218 391 138 406Q169 445 221 444',10)+
      road('M153 32 149 70M146 83V70M271 76 331 32M266 159L333 161M275 175 226 181 129 147M226 181 185 204 66 192M78 249 189 233 306 247M223 285 153 279 64 306M247 373 133 363 138 406',6)+
      bridge(166,70,68,.81,-90)+bridge(263,299,34,.82,-38)+
      trail('M129 147 66 192 78 249 64 306M333 161 370 202 306 247 305 329M57 83 146 83 241 119')+
      blocks(101,51,-4,true)+blocks(138,410,-15,true)+blocks(295,332,28,true)+
      detail(tag(208,211,'Field of Strife',1,'#4d6581'))+tag(143,115,'Dun Baldar',-8,'#4e6781')+tag(207,336,'Frostwolf',3,'#4e6781')+compass(377,81);
  };
  const root=document.createElement('section');
  root.className='atlas';
  root.setAttribute('aria-label',['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'][map]+' map');
  root.innerHTML='<div class="atlasViewport" tabindex="0" aria-label="Drag to pan, use plus and minus to zoom">'+
    '<div class="atlasSurface" style="background:'+paper+'"><svg class="atlasTerrain" aria-hidden="true" viewBox="0 0 400 470" fill="none" stroke-linejoin="round" stroke-linecap="round">'+
    [gulch,basin,islands,valley][map]()+'</svg></div></div>'+
    '<section class="atlasList" hidden><input type="search" placeholder="Find a place" aria-label="Find a place" autocomplete="off"><div class="atlasPlaces"></div></section>'+
    '<div class="atlasTools"></div>';
  const get=cls=>root.querySelector('.atlas'+cls);
  const port=get('Viewport'),surface=get('Surface'),list=get('List'),places=get('Places'),search=list.querySelector('input'),tools=get('Tools');
  const mk=(parent,cls,title,fn,html)=>{
    const b=document.createElement('button');
    b.type='button';b.className='atlas'+cls;b.title=title;b.setAttribute('aria-label',title);
    b.innerHTML=html;
    b.addEventListener('click',fn);parent.append(b);
    return b;
  };
  let scale=1,x=0,y=0,drag=null,suppress=false;
  const marks=pins.map(([px,py,k,title],i)=>{
    const own=map===0?(i===5?'N':i<=4||i>=11&&i<=13?'H':'A'):owners?.[i]||'N';
    const control={A:'Alliance',H:'Horde',C:'Contested',N:'Neutral'}[own];
    const text=title||names[i];
    const name=names[i]+' · '+control+(team===own?' (your side)':'');
    const badge='<span class="atlasBadge">'+icon(k)+'</span>';
    const mark=mk(surface,'Pin',name,()=>pick(i),badge+'<span></span>');
    mark.lastElementChild.textContent=text;
    mark.dataset.spot=i;mark.dataset.owner=own;
    mark.style.left=px+'px';mark.style.top=py+'px';
    mark.onfocus=()=>{
      if(!mark.matches(':focus-visible')||drag)return;
      const mx=px*scale+x,my=py*scale+y;
      if(mx<mark.offsetWidth/2+3||mx>397-mark.offsetWidth/2||my<22||my>448){
        x=200-px*scale;y=235-py*scale;draw();
      }
    };
    const row=mk(places,'Place',name,()=>pick(i),badge+'<span></span><small></small>');
    row.dataset.owner=own;
    row.children[1].textContent=names[i];row.lastChild.textContent=control;
    return {mark,row,terms:[names[i],short?.[i],text,control].join(' ').toLowerCase()};
  });
  const none=document.createElement('p');none.textContent='No matching places';none.hidden=true;places.append(none);
  function searchList(){
    let count=0;
    const terms=search.value.toLowerCase().trim().split(/\s+/);
    for(const item of marks){
      item.row.hidden=!terms.every(t=>item.terms.includes(t));
      if(!item.row.hidden)count++;
    }
    none.hidden=!!count;places.scrollTop=0;
  }
  search.oninput=searchList;
  search.onkeydown=e=>{
    if(e.key==='Escape'){e.stopPropagation();e.preventDefault();if(search.value){search.value='';searchList()}else toggle.click()}
  };
  const toggle=mk(tools,'Toggle','Browse places',()=>{
    const open=list.hidden;
    list.hidden=!open;port.hidden=open;
    toggle.innerHTML=icon(open?'map':'list')+(open?'Map':'Places');
    toggle.title=open?'Return to map':'Browse places';toggle.setAttribute('aria-label',toggle.title);
    for(const b of [layers,plus,minus,fit,explore])b.hidden=open;
    if(open){search.value='';searchList();search.focus({preventScroll:true})}
    else toggle.focus({preventScroll:true});
  },icon('list')+'Places');
  // Illustrated eye-level views. Links are places to browse, never pathfinding
  // instructions or distance measurements. Pins and the list still call directly.
  const nearby=[
    [[12,11],[13,5],[3,4],[2,11],[2,5],[1,9],[5,8],[8,14],[6,7],[5,16],[14,15],[12,1],[0,11],[1,2],[9,15],[14,10],[8,9]],
    [[1,3],[0,4],[0,4],[0,4],[1,3]],
    [[1,2],[0,3],[0,3],[2,1],[0,3]],
    [[19,2],[19,2],[0,1],[4,5],[2,5],[4,6],[5,7],[6,17],[17,9],[8,10],[9,11],[10,13],[11,13],[11,14],[13,15],[14,20],[20,14],[6,8],[8,9],[0,1],[15,16]]
  ][map];
  function viewAt(i){
    const kind=pins[i][2],snow=map===3,isles=map===2;
    const owner=marks[i].mark.dataset.owner;
    const banner={A:'#2d77dd',H:'#d23d3d',C:'#9957cf',N:'#e5af31'}[owner];
    const [sky,glow,far,hills,wood,earth,light,trail]=[
     ['#607fa6','#ffcd91','#ba8e86','#7b7365','#38554c','#889053','#ffe0a8','#c59c64'],
     ['#77bed9','#fff2bc','#afbac0','#88ad8b','#477c5c','#acb85e','#fff1ac','#cd9a65'],
     ['#2da9cb','#ffebb3','#83bed1','#358ea2','#136a63','#f3c983','#fff6cd','#d59d65'],
     ['#55799d','#dae6f2','#a1b6cd','#7293aa','#354e6b','#e0ecfa','#ffffff','#a9bfd4']
    ][map];
    const unique='pfView'+map+'x'+i;
    const place=(x,y,scale,html)=>group(html,'transform="translate('+x+' '+y+') scale('+scale+')"');
    const mist=(x,y,w)=>place(x,y,w,path('M0 0Q2-4 17-5Q22-17 32-10Q38-30 54-8Q68-10 72-3L92 0Z','#ffffff70'));
    const ridgePass=(x,y,s)=>place(x,y,s,
      path('M-135 145-77 45-62 52-19 8-10 13 0 0 35 31 47 24 135 145Z',far)+
      path('M0 0 35 31 47 24 135 145-13 145 13 73-9 68 6 41Z',hills)+
      path('M-45 35-19 8-10 13 0 0 35 31 47 24 68 54 45 36 42 46 25 34 6 18 12 46-6 26-13 37-18 21Z',snow?'#fcfcff':light+'88'));
    const sun=75+(i*83)%264;
    const horizon='<defs><linearGradient id="'+unique+'" x2="0" y2="1"><stop stop-color="'+sky+'"/><stop offset=".72" stop-color="'+glow+'"/></linearGradient></defs>'+
     path('M0 0H400V302H0Z','url(#'+unique+')')+
     '<circle cx="'+sun+'" cy="84" r="51" fill="#fff3c82f"/><circle cx="'+sun+'" cy="84" r="33" fill="#fff8c4"/>'+
     mist(-17,73,.9)+mist(96,55,.6)+mist(257,94,1.3)+mist(338,60,.75)+
     line('M105 87q5 0 6 4 2-4 6-4m7-8q4 0 6 3 1-3 5-3m-50 26q3 0 4 3 1-3 5-4','#39476099',1.6)+
     ridgePass(174,snow?64:116,.83)+ridgePass(302+(i*37)%56,snow?47:99,.96)+ridgePass(59,snow?73:124,.82)+
     path('M0 152Q49 125 115 169T245 159Q333 121 400 148V267H0Z',hills);
    const pine=(x,y,s)=>place(x,y,s,path('M-21 1-9-21-16-20-6-38-11-37 0-64 10-37 6-38 15-19 9-20 21 1Z',wood)+
     path('M-21 1-9-21-16-20-6-38-11-37 0-64 0-46-6-36 1-39-9-19-2-22-14 1Z',snow?'#cae8f4':'#ffffff27'));
    const palm=(x,y,s)=>place(x,y,s,line('M0 0Q-16-69 15-109','#725444',9)+line('M0 0Q-16-69 15-109','#b88046',6,'stroke-dasharray="4 3"')+
     path('M15-109Q-20-155-58-110Q-33-119-20-113L-14-117-15-112 10-108Q-42-120-49-66L-28-86-24-95-22-91 12-105Q-17-88 9-51Q6-78 17-104Q59-96 67-72Q65-110 24-112Q52-124 79-113Q54-146 19-115Q48-146 20-158Q13-134 15-109Z',wood)+
     path('M15-109Q-27-134-47-116Q-25-135 15-109Q47-138 70-117Q54-125 15-109Z','#90be74'));
    const background=horizon+(isles?
     path('M0 158H400V276H0Z','#40b3be')+repeat(29,j=>line('M'+(j*89%398)+' '+(163+j*7%57)+'h'+(6+j*13%32),'#b5edf1',1.9))+
     path('M0 233Q93 224 123 201T257 197Q348 232 400 204V317H0Z',earth,'#e6ffeb',4):
     repeat(33,j=>pine(j*13,180+(j*13%11),.29+(j*17%34)/70))+
     path('M0 176Q72 171 156 186T400 166V315H0Z',earth))+
     path('M0 234Q83 191 210 207T400 229V315H0Z',earth)+
     path('M194 197Q259 207 219 220T159 250L315 305H82Q146 237 181 233T194 197Z',trail)+
     path('M0 206 108 241 183 219 121 243 0 264ZM400 226 313 245 231 227 344 271 400 275Z',wood+'42');
    const flag=place(0,0,1,line('M0 0V-70','#513940',4)+path('M2-69Q17-79 44-64L35-52 43-42Q20-54 2-41Z',banner)+path('M13-57 20-64 27-57 20-50Z','#ffeac2'));
    const timber='#623f36',roof=snow?'#536080':'#874338';
    const stockade=repeat(11,j=>place(-96+j*18,1-j%3*2,.92,path('M0 0V-37L7-49 16-37V0Z',timber)+path('M0 0V-37L7-49V0Z','#a5724c')))+line('M-90 -10H90M-90 -30H90',timber,6);
    const fort=path('M-52 0-46-91H48L58 0Z',snow?'#98aabd':'#916547',timber,3)+
      path('M7 0V-83H49L58 0Z',snow?'#6f839f':'#6b4837')+
      line('M-52 -50H52M-49-80H46',timber,6)+
      path('M-65-84-59-112-40-116-37-101-20-101-20-119H2V-101H19V-119H42V-101L56-108 66-83Z',roof,timber,3)+
      path('M-23 0V-30Q0-61 25-30V0Z','#312b32',light,3)+
      path('M-33-61v-11h8v11Zm45 0v-11h8v11Z','#ffe5a5')+place(0,-110,.69,flag);
    const lodge=path('M-56 0V-63L8-91 75-66V0Z',timber)+
      path('M-50 0V-67H18V0Z','#cc8f5a')+
      line('M-20 0V-65M7 0V-65M-54-30H10',timber,5)+
      path('M-68-60-24-103H45L89-60Z',roof,timber,3)+
      path('M-70-62-44-102-18-63Z','#c47846',timber,5)+
      path('M-43 0V-41H-20V0ZM21 0V-43H62V0Z','#332d37')+
      path('M-12-44H0V-31H-12ZM30-38H43V-21H30Z','#ffcd77')+
      line('M-66-56H85',snow?'#f2f7fc':'#f9ba78',5)+place(-55,-62,.66,flag);
    const tunnel=path('M-109 0-84-61-59-66-42-88 11-102 57-89 78-60 108 0Z','#7f7974','#665345',3)+
      path('M-108-2-68-19-81-61-55-42-33-77-42-85 14-101 0-83 51-77 39-57 73-55 102-5Z','#b4a28a')+
      path('M-46 0V-42Q0-102 46-42V0Z','#221f2c',timber,9)+
      line('M-60-51H60M-54-36V-5M54-36V-5','#df9d62',6)+
      line('M-25 1-15-22M25 1 15-22','#997359',3)+
      path('M-49 -25h9v12h-9Zm89 0h9v12h-9Z','#ffc64c');
    const stone=path('M-22 0V-40Q0-65 22-40V0Z','#c5c5bc','#686876',4)+line('M0-38V-12M-10-30H10','#67687a',5);
    const ruin=path('M-99 0H93V-9H-99ZM-60-108H65V-97H-60Z','#907457')+
      repeat(4,j=>place(j*44-64,0,[1,.61,.45,1][j],path('M-15-98H15L10-86V-19L15-9H-15L-10-19V-86Z','#ffe7bc','#ad9771',2)+line('M4-15V-90','#c2a780',5)));
    const ship=group(path('M-85-49H92L63 0H-46Z',timber)+line('M-71-42H85M-68-30H79M-58-18H73','#ba815a',5)+
      line('M-11-50V-157M-59-133H40M43-53V-101',timber,6)+
      path('M-50-128H28Q9-96 32-73L-11-86-28-71-55-83Q-41-110-50-128Z','#f6e8c0')+
      path('M-33-127H-13L-9-104-23-97Z',banner),'transform="rotate(-11)"');
    const windmill=group(repeat(4,j=>group(path('M0 0V-66H12L7-12Z','#ffe0b6',timber,2),'transform="rotate('+(j*90+31)+')"')),'transform="translate(36 -75)"');
    const mill=repeat(7,j=>'<circle cx="'+(23+j%4*19+(j>=4?8:0))+'" cy="'+(4-(j>=4?17:0))+'" r="10" fill="#bd7a4e" stroke="'+timber+'" stroke-width="2"/><circle cx="'+(23+j%4*19+(j>=4?8:0))+'" cy="'+(4-(j>=4?17:0))+'" r="5" fill="none" stroke="'+timber+'"/>');
    const stable=path('M-38-41Q-31-66-42-73L-46-86-52-78-60-85-58-73-71-59-64-54-50-59-55-43Z','#423233')+
      line('M-56-68-51-68','#f8cd95',2)+
      line('M-89-36H-5M-89-16H-5M-80-44V0M-30-44V0',timber,6);
    const forge=path('M30 -98V-138H50V-60Z','#8d7167',timber,3)+
      path('M39-138Q17-157 32-170T20-210Q58-187 44-173T50-138Z','#fff9ea9e')+
      path('M-52-31H14L3-18H-8V0H-34V-16Z','#384151','#3f3338',3)+
      path('M-19-31Q-34-43-24-54Q-24-46-18-43Q-2-66-10-73Q12-47-8-31Z','#fc7925')+
      path('M-17-31-13-47-6-31Z','#ffd75d');
    const camp=path('M-83 1-19-88 49-84 86 0Z','#c48148',timber,3)+
      path('M-83 1-19-88 31 0Z','#ffcc88',timber,2)+path('M-46 1-19-59 1 0Z',timber)+
      line('M-28-102 40 1M-11-102-92 0',timber,5)+place(51,-78,.71,flag);
    const crest=place(0,9,1,line('M-43-16 38-94M43-16-38-94','#d4b584',5)+
      path('M-59-77-39-103-24-91-37-79ZM59-77 39-103 24-91 37-79Z','#e0edf4','#57424a',3)+
      path('M-26-66 0-74 26-66Q29-29 0-13Q-29-29-26-66Z',banner,'#f8d9a6',4)+
      path('M-16-57-7-49 0-63 7-49 16-57 12-39H-12Z','#ffdf74'));
    const balcony=path('M-119 0H109V13H-119Z',timber)+
      path('M-36 0-24-16H31L41 0Z','#908991','#544553',3)+place(0,-17,1.62,flag);
    const hall=()=>path('M0 0H400V312H0ZM103 234H297V121Q282 55 200 36Q118 55 103 121Z','#302b3a','none',0,'fill-rule="evenodd"')+
      path('M0 302 101 207H299L400 302Z','#665066')+
      line('M0 302 101 207H299L400 302M51 253H349M24 279H376','#463447',4)+
      path('M135 302 165 209H234L265 302Z',banner,'#ecc686',3)+
      line('M99 210V119Q115 49 200 32Q285 49 301 119V210','#86605a',11)+
      line('M105 209V120Q118 52 200 35Q282 52 295 120V209','#ffc289',2)+
      repeat(2,j=>place(j?343:57,180,1,
        path('M-30 -126H30V-70L0-54-30-70Z',banner,'#ce9463',3)+path('M-7-102 0-113 7-102 0-91Z','#ffe8b3')+
        line('M0 0V-27','#af754e',7)+
        '<circle cy="-30" r="26" fill="#ffae5a35"/>'+path('M0-23Q-17-33-5-48L0-40 8-54Q19-30 0-23Z','#ff9354')+
        path('M-7-26 1-39 5-26Z','#ffea90')+
        path('M-17-25H17L9-14H-9Z','#9f6445')));
    const emblem=kind==='tent'?camp:kind==='grave'?place(-53,-11,.68,stone)+place(48,-25,.6,stone)+stone+place(-34,0,1.4,flag):
      kind==='ship'?ship:kind==='ruins'?ruin:
      kind==='top'?tunnel+place(0,-98,.9,flag)+place(0,-88,.48,stockade):
      kind==='tunnel'||kind==='mine'?tunnel:
      kind==='flag'?place(-82,-8,.48,fort)+place(75,-6,.49,fort)+place(0,-3,1.55,flag):
      kind==='ramp'||kind==='steps'?place(44,-63,.63,fort)+
       repeat(10,j=>path('M'+(12-j*8)+' '+(-63+j*7)+'h'+(62+j*4)+'v7h-'+(62+j*4)+'Z','#b97949',timber,1.5)):
      kind==='roof'?place(0,-13,.94,fort)+stockade:
      kind==='fort'||kind==='lord'?place(0,-3,1.13,fort)+(kind==='lord'?stockade+crest:''):
      lodge+({farm:windmill,wood:mill,forge,stable}[kind]||'');
    const haze=path('M0 198Q133 181 184 207L0 204ZM241 200Q337 180 400 191V195Z',light+'40');
    const foreground=(isles?palm(26,269,1.45)+palm(376,250,1.37):
      pine(33,268,2.7)+pine(391,237,2.8)+pine(340,226,1.8)+pine(2,226,2.2))+
      repeat(31,j=>place((j%2?295:4)+(j*137+i*9)%106,231+j*37%68,.4+(j%6)*.11,
       path('M-9 0-12-9-5-4-6-11 0-4 7-13 4-4 12-7 8 0Z',wood+'8a')))+
      path('M0 245Q32 253 70 274L133 305H0ZM400 250 385 268 339 265 288 303H400Z',wood);
    return '<svg viewBox="0 0 400 302" width="400" height="302" aria-hidden="true" stroke-linecap="round" stroke-linejoin="round">'+background+haze+
     (map===0&&(i===11||i===14)?hall()+place(200,208,.95,balcony):place(198+(i*7%23)-10,210,.91+i%5*.037,path('M-125 14-13-5 89-8 114 9Z','#2b22384a')+emblem)+foreground)+'</svg>';
  }
  const walk=document.createElement('section');
  walk.className='atlasWalk';walk.hidden=true;
  root.append(walk);
  const explore=mk(tools,'Explore','Explore illustrated views',()=>{
    port.hidden=true;tools.hidden=true;walk.hidden=false;
    showPlace([5,2,4,8][map]);
    select.focus({preventScroll:true});
  },icon('eye')+'Explore');
  walk.innerHTML='<div class="atlasChoose"><select aria-label="Choose an illustrated location"></select></div>'+
    '<div class="atlasScenic"><div class="atlasScene"></div><span>Illustrated view</span></div>'+
    '<div class="atlasHike"><strong>Explore nearby</strong><div class="atlasSteps"></div></div>'+
    '<div class="atlasControls"></div>';
  const select=walk.querySelector('select');
  names.forEach((place,i)=>select.add(new Option(place,String(i))));
  select.onchange=()=>showPlace(+select.value);
  const controls=get('Controls');
  const exit=mk(controls,'Leave','Return to map',()=>{
    walk.hidden=true;tools.hidden=false;port.hidden=false;
    explore.focus({preventScroll:true});
  },icon('map')+'Map');
  const send=mk(controls,'Send','',()=>pick(+select.value),icon('flag')+(map===0?'Report EFC here':'Call here'));
  const steps=[0,1].map(which=>mk(get('Steps'),'Step','',()=>{
    showPlace(nearby[+select.value][which]);
  },''));
  function showPlace(i){
    select.value=String(i);
    const label=(map===0?'Report EFC at ':'Choose a call for ')+names[i];
    send.title=label;send.setAttribute('aria-label',label);
    get('Scene').innerHTML=viewAt(i);
    get('Scene').setAttribute('role','img');
    get('Scene').setAttribute('aria-label','Concept illustration of '+names[i]);
    steps.forEach((button,j)=>{
      const place=nearby[i][j];
      button.dataset.nearby=place;
      button.innerHTML=icon(pins[place][2])+'<span></span>';
      button.lastChild.textContent=names[place];
      button.title='Visit '+names[place];button.setAttribute('aria-label',button.title);
    });
  }
  walk.onkeydown=e=>{
    if(e.key==='Escape'){
      e.stopPropagation();e.preventDefault();
      exit.click();
    }
  };
  const layers=mk(tools,'Layers','Reduce map detail',()=>{
    const quiet=root.classList.toggle('atlasSimple');
    layers.setAttribute('aria-pressed',String(quiet));
    layers.title=quiet?'Show terrain details':'Reduce map detail';layers.setAttribute('aria-label',layers.title);
  },icon('layers'));
  layers.setAttribute('aria-pressed','false');
  const minus=mk(tools,'Minus','Zoom out',()=>zoom(.66666667),icon('minus'));
  const fit=mk(tools,'Fit','Reset map view',()=>{x=y=0;scale=1;draw()},'');
  const plus=mk(tools,'Plus','Zoom in',()=>zoom(1.5),icon('plus'));
  const level=document.createElement('span');level.className='atlasLevel';fit.append(level);
  function draw(){
    x=Math.min(0,Math.max(x,400*(1-scale)));
    y=Math.min(0,Math.max(y,470*(1-scale)));
    surface.style.transform='translate('+x+'px,'+y+'px) scale('+scale+')';
    surface.style.setProperty('--atlasInverse',1/scale);
    level.textContent=Math.round(scale*100)+'%';
    plus.disabled=scale===3;minus.disabled=scale===1;
  }
  function zoom(by,cx=200,cy=235){
    const next=Math.min(3,Math.max(1,Math.round(scale*by*100)/100));
    x=cx-(cx-x)*next/scale;y=cy-(cy-y)*next/scale;
    scale=next;draw();
  }
  port.addEventListener('wheel',event=>{
    if(event.ctrlKey||event.deltaY===0)return;
    event.preventDefault();event.stopPropagation();
    if(surface.contains(document.activeElement))port.focus({preventScroll:true});
    const rect=port.getBoundingClientRect();
    zoom(event.deltaY<0?1.25:.8,(event.clientX-rect.left)*400/rect.width,(event.clientY-rect.top)*470/rect.height);
  },{passive:false});
  port.addEventListener('keydown',e=>{
    const dx=(e.key==='ArrowLeft')-(e.key==='ArrowRight');
    const dy=(e.key==='ArrowUp')-(e.key==='ArrowDown');
    if(dx||dy){x+=dx*58;y+=dy*58;draw()}
    else if(e.key==='+'||e.key==='=')zoom(1.5);
    else if(e.key==='-')zoom(.66666667);
    else return;
    e.preventDefault();e.stopPropagation();port.focus({preventScroll:true});
  });
  // Keep pins the same physical size under zoom. A pan or pinch must never
  // count as a report, even if the gesture ends over the original pin.
  const pointers=new Map();
  function midpoint(){
    const [a,b]=pointers.values();
    return b?{cx:(a.x+b.x)/2,cy:(a.y+b.y)/2,distance:Math.max(1,Math.hypot(a.x-b.x,a.y-b.y))}:{cx:a.x,cy:a.y,distance:1};
  }
  function location(e){
    const r=port.getBoundingClientRect();
    return {x:(e.clientX-r.left)*400/r.width,y:(e.clientY-r.top)*470/r.height};
  }
  port.addEventListener('pointerdown',e=>{
    if(e.button)return;
    pointers.set(e.pointerId,location(e));
    suppress=pointers.size>1;
    drag={...midpoint(),scale,x,y};
    const target=e.target.closest('button')||port;
    target.setPointerCapture(e.pointerId);
  });
  port.addEventListener('pointermove',e=>{
    if(!pointers.has(e.pointerId))return;
    pointers.set(e.pointerId,location(e));
    const {cx,cy,distance}=midpoint();
    if(!suppress&&Math.hypot(cx-drag.cx,cy-drag.cy)<6)return;
    if(!suppress)port.focus({preventScroll:true});
    suppress=true;port.classList.add('atlasDrag');
    scale=Math.min(3,Math.max(1,drag.scale*distance/drag.distance));
    x=cx-(drag.cx-drag.x)*scale/drag.scale;
    y=cy-(drag.cy-drag.y)*scale/drag.scale;
    draw();
  });
  function finish(e){
    if(!pointers.delete(e.pointerId))return;
    if(pointers.size){drag={...midpoint(),scale,x,y};return}
    drag=null;port.classList.remove('atlasDrag');
  }
  for(const type of ['pointerup','pointercancel','lostpointercapture'])port.addEventListener(type,finish);
  port.addEventListener('click',e=>{
    if(suppress&&e.detail){e.preventDefault();e.stopImmediatePropagation()}
  },true);
  draw();
  return root;
}
