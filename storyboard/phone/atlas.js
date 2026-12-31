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
    list:'M16.5 16.5 21 21M18 10.5a7.5 7.5 0 1 1-15 0 7.5 7.5 0 0 1 15 0Z',
    map:'M3 5l6-2 6 2 6-2v16l-6 2-6-2-6 2ZM9 3v16m6-14v16'
  };
  const icon=k=>'<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="'+iconPaths[k]+'"/></svg>';
  const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('');
  const group=(body,attr='')=>'<g '+attr+'>'+body+'</g>';
  const detail=body=>group(body,'class="atlasDetail"');
  const path=(d,fill,stroke='none',w=0,extra='')=>'<path d="'+d+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+w+'" '+extra+'/>';
  const line=(d,color,w,extra)=>path(d,'none',color,w,extra);
  // A small vector tile set drawn in phone pixels. Relief is a visual guide,
  // not height data. Each line and bridge follows the project field notes.
  const paper=['#cee5bc','#dae8c0','#7bc5d9','#e3eced'][map];
  const zoomArt=body=>group(body,'class="atlasClose"');
  const tx=(x,y,r,s,body)=>group(body,'transform="translate('+x+' '+y+') rotate('+r+') scale('+s+')"');
  const gradient=(id,stops,dir='x2=".35" y2="1"')=>'<linearGradient id="pfm'+id+'" '+dir+'>'+
    stops.map((c,i)=>'<stop offset="'+i/(stops.length-1)+'" stop-color="'+c+'"/>').join('')+'</linearGradient>';
  const paint=id=>'url(#pfm'+id+')';
  const pattern=(id,w,h,d)=>'<pattern id="pfm'+id+'" width="'+w+'" height="'+h+'" patternUnits="userSpaceOnUse">'+d+'</pattern>';
  const tileDefs=()=>'<defs>'+
    gradient('Sea',['#78c6cf','#4baabf','#36a3b9','#68c8cf','#399ebc'])+
    gradient('Rill',['#75bcdb','#6fbcd7','#77c7e1','#78bfd5'])+
    gradient('Snow',['#f9fcff','#dfecf0','#bbd0dd','#adc8d8'])+
    gradient('Park',['#c5e0b5','#dfecc8','#bfdcb4'])+
    gradient('Dune',['#e2ca9b','#fff1c7','#e2dcac'])+
    pattern('Crop',37,32,path('M0 0h37v32H0Z','#e5dba8')+
      line('M0 1H37M0 5H37M0 9H37M0 13H37M0 17H37M0 21H37M0 25H37M0 29H37','#cbb975',1))+
    pattern('Canopy',39,35,
      path('M0 0h39v35H0Z','#a4d5af')+
      path('M-2 0Q11 1 8 12Q21 6 20 18T30 30H-2ZM38 0H23Q20 11 32 9T38 19Z','#96cca8')+
      line('M3 6h3M9 17h4M30 4h2M21 30h1M26 22h3M5 28h3M17 10h1','#bfe4b8',3)+
      line('M11 21h2M33 8h1M17 3h1M6 32h2M31 26h3','#72b696',2))+
    pattern('Pines',40,37,path('M0 0h40v37H0Z','#afcfc4')+
       path('M3 8 6 2 9 8ZM18 21l3-7 3 7ZM28 11l3-6 3 6ZM31 31l3-6 3 6ZM7 30l3-7 3 7Z','#8db6ae')+
       line('M14 3h2M31 16h1M18 30h2M3 20h1M26 6h1','#cce1c9',2))+
    pattern('Surf',72,47,line('M9 12q4-2 8 0t9 0M39 34q5-2 9 0t8 0M68 19h2M10 26h3M35 39h3M29 8h4M47 19h9','#e0f9fc65',1.3))+
    '</defs>';
  const tag=(x,y,word,angle=0,fill='#476550',size=10.5)=>'<text transform="translate('+x+' '+y+') rotate('+angle+')" fill="'+fill+'" text-anchor="middle" font-size="'+size+'" font-weight="650" letter-spacing=".75" stroke="#ffffffc7" stroke-width="2.2" paint-order="stroke">'+word+'</text>';
  const smallTag=(x,y,word,r,fill)=>zoomArt(tag(x,y,word,r,fill,7.5));
  const patch=(x,y,w,h,r,seed,fill,stroke='none',sw=0)=>{
    const d=repeat(21,i=>{
      const a=Math.PI*i*2/21;
      const bump=1+.13*Math.sin(a*4+seed)+.068*Math.sin(a*7+seed*3)+.045*Math.cos(a*9-seed);
      return (i?'L':'M')+Math.round(w*Math.cos(a)*bump)+' '+Math.round(h*Math.sin(a)*bump);
    });
    return tx(x,y,r,1,path(d+'Z',fill,stroke,sw));
  };
  const grove=(x,y,w,h,r=0)=>detail(
    patch(x,y,w+6,h+6,r,x,'#99c49c50')+patch(x,y,w,h,r,x,paint(map===3?'Pines':'Canopy'))+
    patch(x-2,y-2,w*.78,h*.72,r,x,'#327e6c10'));
  const hill=(x,y,w,h,r=0,quarry=false)=>detail(
    repeat(6,j=>{
      const c=quarry?['#c5c3ac','#d7ccbb','#c4bcad','#e3d8bf','#bfbaaa','#aec8bc'][j]:
       map===3?['#c8dbe340','#abbfcd44','#adc3d284','#dfedf198','#f4fafaaf','#f0f8fb'][j]:
       ['#8eb98734','#a5c38765','#b8c7768a','#dddb9b7a','#e9e5ae75','#f3e6ae7a'][j];
      const z=1-j*.128;
      return patch(x-j*1.4,y-j,w*z,h*z,r,x+23+j*.06,c,quarry?'#a89b85':'#587e6f44',.75);
    }));
  const peak=(x,y,w,r)=>detail(tx(x,y,r,w,
    path('M-49 26-32-2-24 5-15-14 0-26 16-16 22-5 44 6 49 25 35 21 25 31 4 32-20 21Z','#a3bdcf')+
    path('M-49 26-32-2-24 5-15-14 0-26 16-16 8-12 1 9-15 19-21 15Z','#e8f3f6')+
    path('M0-26-9 4-26 12-14-5-15-14ZM3-15 2 9 22 20 15 2ZM17-11 44 6 49 25 24 6Z','#bed3e0')+
    path('M-22 3-15-14 0-26 16-16 22-5 12-8 8-1 0-15-11-4-11-8Z','#fdfefe')+
    line('M-36 13-24 6-19 11M6 30 6 19 11 28M29 12 43 22M17-11 26 1 39 7','#789ab659',1)));
  const farm=(x,y,w,h,angle)=>detail(tx(x,y,angle,1,
    '<rect width="'+w+'" height="'+h+'" rx="5" fill="'+paint('Crop')+'" stroke="#f4ecc7" stroke-width="2.5"/>'+
    line('M'+w*.4+' 1v'+(h-2),'#f8eed0',2)));
  const road=(d,width=7,color='#fffefa')=>line(d,'#384f5536',width+2.5)+line(d,width>=8?'#c69a58':'#c1b9ae',width+1.3)+
    line(d,width>=8?'#fffdfa':color,width)+(width>=8?line(d,'#ffdb88',width-2.5):'')+
    zoomArt(line(d,'#ffffff',.8,'stroke-dasharray="3 3"'));
  const trail=d=>line(d,'#00000015',3.2)+line(d,'#ffffeb',2.65)+line(d,'#af8965',.95,'stroke-dasharray="2.7 2.7"');
  const bridge=(x,y,length,width,angle)=>tx(x,y,angle,1,group(
    path('M-6 -1H6V'+(length+2)+'H-6Z','#855630','#fcf4dd',1.35)+
    path('M-4 -1H4V'+(length+2)+'H-4Z','#efcb8a')+
    line('M-3.5 0v'+length+'M3.5 0v'+length,'#f5d498',1.85,'stroke-dasharray="1 2"')+
    line('M0 0V'+length,'#ae774e96',7.2,'stroke-dasharray=".9 3"')+
    path('M-7 -1h14v3H-7ZM-7 '+(length-1)+'h14v3h-14Z','#997454'),
    'transform="scale('+width+' 1)"'));
  const roof=(x,y,w,h,r=0,tone='clay')=>{
    const [wall,lit,dark]=({clay:['#ac8776','#efd1b7','#d9b199'],ice:['#859cac','#dce7ef','#b1c6d2'],wood:['#a99070','#f8dfad','#d6b684']})[tone];
    return tx(x,y,r,1,
      path('M2 2h'+w+'v'+h+'H2Z','#3852693d')+
      path('M0 0H'+w+'V'+h+'H0Z',lit,wall,.85)+
      path('M0 '+h+' '+w*.22+' '+h*.49+'H'+w*.78+'L'+w+' 0V'+h+'Z',dark)+
      zoomArt(line('M0 0L'+w*.22+' '+h*.49+'H'+w*.78+'L'+w+' '+h,wall,.45)));
  };
  const settlement=(x,y,r=0,material='clay')=>tx(x,y,r,1,
    path('M-28-26h47l16 21-10 36h-56l-11-24Z','#f4e6ce99')+
    roof(-32,-20,21,10,0,material)+roof(9,-26,13,18,0,material)+roof(-23,9,12,16,0,material)+
    roof(9,15,17,10,0,material)+roof(-3,-6,12,11,0,material)+
    zoomArt(line('M-31 3H35M0-25V27','#fefbf4',2)));
  const compass=(x,y)=>group('<circle r="15" cy="-2" fill="#18324025"/><circle r="15" cy="-4" fill="#ffffffed"/>'+
    path('M0-15-6-4 0-6 6-4Z','#ec514b')+path('M0 7-6-4 0-6 6-4Z','#4a6278'),
    'transform="translate('+x+' '+y+')"');
  const gulch=()=>{
    const half=south=>{
      const tint=south?'#d1e7f1':'#f7dbc6',fringe=south?'#78a5c5':'#c79875';
      const pad=south?'ice':'clay';
      const plateau='M-5 0H405V117Q377 148 351 148T281 144Q252 135 246 152L218 165H171Q139 134 111 143T48 140L-5 117Z';
      const loop='M35 93Q122 96 172 91T277 89C349 88 374 114 312 154L260 185Q239 217 200 235';
      return path(plateau,'#c8c18e','#90b68d',9)+path(plateau,'#e5dcb6','#f4e7b8',4)+
        path('M0 0H400V58L356 76 303 62 269 36H156L84 65 39 75 0 60Z',tint)+
        hill(21,163,43,34,-12)+hill(387,154,33,42)+
        grove(17,29,49,42)+grove(370,34,47,33,-12)+grove(55,173,42,29)+grove(355,173,31,21)+
        grove(266,204,14,20,51)+grove(40,217,34,15,-25)+grove(112,202,18,9)+
        detail(line('M-9 137Q80 170 116 151T168 171 249 163 288 154T370 143L410 126M0 154Q54 169 90 164T135 163M341 156 390 143','#978f5c80',.95))+
        path('M83 24H134V32H159L169 22H227L238 31H267V24H316V72H291V82H232V75H167V82H101V74H83Z','#ece4d4',fringe,1.6)+
        path('M94 34H127V40H167L177 29H221L232 40H278V34H302V68H272V59H235V67H163V61H120V68H94Z',tint,fringe,1.4)+
        detail(line('M0 65 33 59 74 76 82 55M318 53L333 67 369 63 400 78M144 166Q167 193 187 193T230 178Q258 158 288 171','#ffffec88',2))+
        zoomArt(line('M38 89L34 112M32 104H19M80 54H110M276 37V82M166 64H231M178 85H220M251 192L266 213','#fffeec',2.5))+
        road('M37 94Q60 57 91 55H296L333 91M106 56V93M176 54V93M271 55V92M133 95 119 130 143 169 200 235',5)+
        road(loop,9)+
        trail('M260 185 314 191 339 230M120 167 94 191 73 234M34 95 16 134 61 146M310 77 285 115 217 121M197 170 202 228')+
        roof(101,43,31,22,0,pad)+roof(151,29,19,11,0,pad)+roof(216,62,18,12,0,pad)+roof(238,40,48,20,0,pad)+
        roof(29,102,15,11,-17,pad)+roof(52,76,17,11,-19,pad)+roof(339,118,13,8,-30,pad)+roof(308,171,19,20,18,pad)+
        detail(path('M52 112h11v8H52ZM84 68h8v10h-8ZM296 69h8v8h-8Z',fringe)+
         line('M111 114H172M221 114H286','#987c56',3,'stroke-dasharray="1.5 2"'))+
        zoomArt(roof(306,161,9,6,28,pad)+roof(338,192,8,6,7,pad)+roof(152,37,10,7,-7,pad))+
        line('M196 53V156','#707575',12)+line('M196 53V156','#e3dfda',8)+line('M196 53V156','#fff',3,'stroke-dasharray="5 4"')+
        path('M186 164V151Q195 141 206 151V164Z','#60737a','#f1eddb',2)+
        smallTag(147,111,south?'Fence':'Courtyard',south?180:0,'#805c42')+
        smallTag(246,83,south?'South terrace':'North terrace',south?180:0,'#815b38');
    };
    return path('M0 0H400V470H0Z',paint('Park'))+
      path('M0 157Q110 194 124 243T0 332ZM400 153Q325 193 314 239T400 318Z','#a5d5ac')+
      half(false)+group(half(true),'transform="translate(400 470) rotate(180)"')+
      path('M178 225 204 217 230 234 209 255 174 248Z','#e7e3bc66')+
      tag(196,15,'WARSONG',0,'#98502c',11)+tag(198,460,'SILVERWING',0,'#296795',11)+
      zoomArt(patch(131,226,22,8,32,3,'#c0dfac')+patch(276,241,24,8,-25,3,'#c0dfac')+
       line('M138 210Q160 217 159 236M266 223Q247 233 252 251','#99bf8c',1.4))+
      smallTag(56,247,'West flank',-17)+smallTag(342,227,'East flank',-18)+compass(373,28);
  };
  const basin=()=>{
    const water='M-16-8Q70 18 102 46C142 79 127 107 146 144S145 196 137 229Q127 258 158 284Q177 301 191 339T242 401Q274 430 274 490H304C299 444 284 399 256 377Q223 348 244 309T275 227Q282 154 223 153C118 149 187 57 78-8Z';
    const smith='M159 213Q153 188 180 179L222 172Q247 185 247 215L233 265Q215 295 193 279T162 245Z';
    const quarry='M316 89 391 71 412 138 385 182 334 180 297 151Z';
    const circuit='M82 96C136 84 159 122 204 105S277 101 320 117C271 173 250 264 308 349C252 368 138 362 78 345C49 298 38 169 82 96Z';
    return path('M0 0H400V470H0Z',paint('Park'))+
      hill(9,300,46,105,13)+hill(88,353,90,64,12)+hill(200,15,87,41,-3)+hill(357,251,74,33,-67)+
      hill(333,435,86,60,19)+
      farm(65,29,43,27,-12)+farm(92,57,29,19,-7)+farm(133,58,47,23,13)+farm(67,132,51,40,4)+
      farm(285,280,38,33,12)+farm(327,295,32,31,21)+farm(285,372,41,21,-6)+farm(320,361,41,48,-4)+
      farm(339,414,65,34,-9)+farm(255,425,57,42,19)+farm(115,308,38,22,28)+
      grove(226,27,48,35)+grove(31,111,27,63,20)+grove(20,189,29,44)+grove(93,239,22,41,18)+
      grove(109,425,59,37,-3)+grove(180,395,24,34)+grove(390,306,27,42)+grove(322,195,19,38,10)+grove(376,50,45,20)+
      path(water,paint('Rill'),'#eaf2dc',5)+path(water,'none','#50a7ce87',1.5)+path(water,paint('Surf'))+
      path(smith,'#cee2b7','#dbe9c6',5)+path(smith,'none','#6da9a7',1.1)+grove(227,238,9,14)+
      path(quarry,'#d4d2bd','#c2b59e',3)+hill(359,132,56,43,-17,true)+
      trail('M336 128Q347 100 370 113T386 149Q369 160 344 144L320 116M94 121L114 151 95 241 103 304 78 345M339 167L361 206 318 285 308 352M267 386 305 390 354 377 356 318M81 59 70 97 84 129')+
      road(circuit,10)+road('M15 18 46 59 82 96M308 349Q343 394 384 450M204 105L193 226L213 356',7)+
      bridge(133,106,26,.73,-87)+bridge(198,145,35,.74,4)+bridge(201,274,52,.8,-10)+bridge(191,361,34,.87,-94)+
      settlement(78,97,17,'wood')+settlement(79,341,-23)+settlement(195,225,-7)+settlement(315,345,-7,'wood')+
      roof(310,114,20,11,19)+roof(288,129,11,17,22)+roof(343,168,18,8,-15)+roof(267,394,17,9,11)+
      line('M350 112q30 0 28 32M348 142l22 9','#fcf1dc',2.1)+
      tag(18,282,'Highlands',-78)+tag(368,247,'East ridge',-72)+tag(210,74,'North road',-8,'#816e46')+
      tag(162,381,'South road',4,'#806649')+
      smallTag(174,157,'North bridge',1,'#25648e')+smallTag(238,294,'South bridge',-18,'#25648e')+
      smallTag(352,158,'Quarry',-15,'#7f694e')+compass(374,28);
  };
  const islands=()=>{
    const shore='M-25-15H440V103Q398 97 380 119T349 147Q322 149 297 145T245 156L205 185 178 176Q144 133 105 160T40 168L-25 110Z';
    const sand='M137 137Q172 159 172 193C172 209 156 222 161 238T179 276L163 341H243Q216 293 230 262T223 206Q215 172 267 128Z';
    const sw=()=>path(shore,paint('Dune'),'#e3f5db',7)+
      path('M-7-9H406V70Q366 98 337 112T276 117Q265 105 228 142L191 154Q155 133 141 119L98 134 70 124 30 142 0 112Z','#b4dc9e','#e7e3a7',4)+
      hill(318,80,67,39,-23)+hill(188,28,97,34,5)+grove(30,39,57,56)+grove(357,17,71,32)+grove(247,103,28,25)+grove(146,104,16,19)+
      patch(85,111,48,22,-17,2,'#eed7a9')+
      road('M85 114Q107 74 142 78L200 43Q219 57 257 63T315 114M200 43C184 81 217 98 199 159',7)+
      trail('M91 119L137 136 202 131 234 123 301 115M143 79 90 55 23 70M255 62 317 35 379 72')+
      settlement(200,40,26,'wood')+roof(330,97,16,11,30,'wood')+roof(290,101,15,18,-22,'wood')+
      roof(78,97,17,15,-11,'wood')+roof(97,115,16,10,-11,'wood');
    const reverse=body=>group(body,'transform="translate(400 470) rotate(180)"');
    const breakers=(d,t)=>line(d,'#64c6cb',t*3)+line(d,'#8cdbd3',t*1.95)+line(d,'#b4ebd6',t);
    const launch=group(line('M-1-32V28','#604637',4)+path('M-16-21 0-35 16-18 11 20 0 31-11 20Z','#b27b53','#604637',2)+line('M-10-15H10M-8 8H8','#fce0b3',3),'transform="translate(40 136) rotate(-23)"');
    return path('M0 0H400V470H0Z',paint('Sea'))+breakers(shore,28)+reverse(breakers(shore,28))+breakers(sand,27)+
      path('M0 0H400V470H0Z',paint('Surf'))+path(sand,'#f7e5b2','#eff7d2',4)+sw()+reverse(sw())+
      path('M175 156Q194 164 215 144L212 169Q216 183 194 191L175 176ZM174 304Q191 294 217 288L224 314Q208 320 169 322Z','#f7e5b2')+
      detail(line('M174 226Q168 237 174 242M217 204Q233 233 216 254M152 206Q145 218 149 246M240 253Q246 246 244 230','#ffffffa6',1.3))+
      trail('M199 147L193 209 201 242 194 277 200 328')+
      road('M81 115L70 160 72 285 78 356M315 114L334 174 332 300 322 356',7)+
      bridge(75,143,201,.84,.1)+bridge(323,125,201,.84,-.8)+launch+
      detail(path('M316 363h38v27h-10v-15h-13v25h-15ZM289 366h15v16h-15ZM342 335h35v19h-8v-9h-27Z','#cbc0aa','#978567',1.3))+
      tag(99,232,'West bridge',-90,'#256583')+tag(301,232,'East bridge',90,'#256583')+
      smallTag(188,190,'Sandbar',-12,'#7c6545')+smallTag(201,92,'North path',12)+smallTag(195,379,'South path',-8)+compass(374,28);
  };
  const valley=()=>{
    const drift='M-10-15H174L189 49 204 51 233 3 418-20V196L362 209 380 277 327 329 358 376 306 396 243 480H130L80 397 13 319 45 265 21 234 49 169 117 163 109 126-10 124Z';
    const ice='M141 0L168 32 165 59 187 95 171 124 131 130 168 129 200 107 230 65 238 21 261 0Z';
    const course='M58 32Q47 51 57 83L83 69 149 70H237L271 76Q240 97 241 119L266 159 275 175Q281 209 200 224L189 233Q215 249 223 285L265 315 305 329 272 353 247 373 218 391 138 406Q169 445 221 444';
    return path('M0 0H400V470H0Z',paint('Snow'))+path(drift,'#f0f5f7','#ccdde2',5)+
      hill(3,122,66,67,15)+hill(356,84,52,65,17)+hill(20,212,61,84)+hill(373,278,38,111,28)+hill(68,392,77,43,-11)+
      detail(path('M85 215 112 150 145 122 132 149 179 200 158 223 141 197Z M260 227 299 176 319 164 301 215 314 249Z M155 264 195 279 181 304 196 342 166 324 143 283Z','#d5e6eb')+
        line('M111 146 141 132 122 159 152 200M299 180 281 211 298 222M147 257 179 287 175 309 181 325','#acc4d1',1.4))+
      peak(8,14,1.3,12)+peak(97,8,.83,23)+peak(314,1,1.2,5)+peak(386,59,1.3,-8)+
      peak(28,129,.96,-17)+peak(76,119,.53,12)+peak(364,126,.82,1)+peak(30,191,.78,6)+
      peak(2,288,.72,12)+peak(379,309,1.2,2)+peak(24,352,1.1,-13)+peak(301,421,1.17,18)+peak(363,409,1.2,14)+peak(68,431,1.1,-18)+
      grove(27,90,29,29)+grove(79,160,46,14,18)+grove(356,88,26,32)+grove(97,207,38,21,-9)+
      grove(368,240,20,39)+grove(111,316,38,31)+grove(68,425,26,32)+grove(316,392,36,19,16)+
      grove(128,263,23,13,11)+grove(240,303,12,15,57)+grove(188,125,18,18)+
      path(ice,paint('Rill'),'#f6ffff',3)+path('M251 98 268 88 301 91 305 116 283 127 269 117Z','#8ccde7','#d4f2f9',2)+
      line('M198 96C198 119 262 105 278 144S224 218 228 227Q222 237 260 251C290 269 314 313 279 358S325 409 320 484','#acd9ec',9)+
      road(course,8)+
      road('M153 32 149 70M146 83V70M271 76 331 32M266 159 333 161M275 175 226 181 129 147M226 181 185 204 66 192M78 249 189 233 306 247M223 285 153 279 64 306M247 373 133 363 138 406',4.8)+
      bridge(166,70,68,.81,-90)+bridge(275,306,29,.77,-38)+
      trail('M129 147 66 192 78 249 64 306M333 161 370 202 306 247 305 329M57 83 146 83 241 119M133 363 73 313')+
      settlement(99,52,-4,'ice')+settlement(146,407,-15,'ice')+
      repeat(10,j=>{
        const [x,y]=pins[[4,5,6,7,9,10,11,13,14,15][j]];
        return roof(x-16,y-16,11,13,j*41,'ice')+roof(x+8,y+4,15,13,j*11,'ice');
      })+
      tag(142,115,'Dun Baldar',-8,'#4e6781')+tag(206,334,'Frostwolf',3,'#4e6781')+
      smallTag(201,99,'Ravine bridge',0,'#42567b')+smallTag(205,211,'Field of Strife',1,'#4d6581')+
      smallTag(281,111,'Pond',5,'#357491')+compass(375,91);
  };
  const root=document.createElement('section');
  root.className='atlas';
  root.dataset.ground=String(map);
  root.setAttribute('aria-label',['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'][map]+' map');
  root.innerHTML='<div class="atlasViewport" tabindex="0" aria-label="Drag to pan, use plus and minus to zoom">'+
    '<div class="atlasSurface" style="background:'+paper+'"><svg class="atlasTerrain" aria-hidden="true" viewBox="0 0 400 470" fill="none" stroke-linejoin="round" stroke-linecap="round">'+
    tileDefs()+[gulch,basin,islands,valley][map]()+'</svg></div></div>'+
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
  let scale=1,x=0,y=0;
  const navigation=atlasNavigation(port,470,3,()=>({scale,x,y}), (z,u,v)=>{
    scale=z;x=u;y=v;draw();
  });
  const marks=pins.map(([px,py,k,title],i)=>{
    const own=map===0?(i===5?'N':i<=4||i>=11&&i<=13?'H':'A'):owners?.[i]||'N';
    const control={A:'Alliance',H:'Horde',C:'Contested',N:'Neutral'}[own];
    const text=title||names[i];
    const name=names[i]+' · '+control+(team===own?' (your side)':'');
    const badge='<span class="atlasBadge">'+icon(k)+'</span>';
    const mark=mk(surface,'Pin',name,()=>pick(i),badge+'<span></span>');
    mark.lastElementChild.textContent=text;
    mark.lastElementChild.className='atlasName';
    mark.dataset.spot=i;mark.dataset.owner=own;
    mark.style.left=px+'px';mark.style.top=py+'px';
    mark.onfocus=()=>{
      if(!mark.matches(':focus-visible')||navigation.dragging())return;
      const mx=px*scale+x,my=py*scale+y;
      if(mx<mark.offsetWidth/2+3||mx>397-mark.offsetWidth/2||my<22||my>448){
        x=200-px*scale;y=235-py*scale;draw();
      }
    };
    const row=mk(places,'Place',name,()=>pick(i),badge+'<span></span><small></small>');
    row.dataset.owner=own;
    row.children[1].textContent=names[i];row.lastChild.textContent=control;
    return {mark,row,text,terms:[names[i],short?.[i],text,control].join(' ').toLowerCase()};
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
  const viewAt=i=>streetScene({map,index:i,owner:marks[i].mark.dataset.owner,name:names[i]});
  const walk=document.createElement('section');
  walk.className='atlasWalk';walk.hidden=true;
  root.append(walk);
  let lastPlace=null;
  const explore=mk(tools,'Explore','Explore illustrated views',()=>{
    port.hidden=true;tools.hidden=true;walk.hidden=false;
    showPlace(lastPlace??[5,2,4,8][map]);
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
    if(lastPlace!==null){
      for(const {mark} of marks)mark.removeAttribute('aria-current');
      marks[lastPlace].mark.setAttribute('aria-current','location');
      const [px,py]=pins[lastPlace];
      if(scale>1){x=200-px*scale;y=235-py*scale;draw()}
    }
    explore.focus({preventScroll:true});
  },icon('map')+'Map');
  const send=mk(controls,'Send','',()=>pick(+select.value),icon('flag')+(map===0?'Report EFC here':'Call here'));
  const steps=[0,1].map(which=>mk(get('Steps'),'Step','',()=>{
    showPlace(nearby[+select.value][which]);
  },''));
  function showPlace(i){
    lastPlace=i;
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
  const minus=mk(tools,'Minus','Zoom out',()=>navigation.zoom(.66666667),icon('minus'));
  const fit=mk(tools,'Fit','Reset map view',()=>{x=y=0;scale=1;draw()},'');
  const plus=mk(tools,'Plus','Zoom in',()=>navigation.zoom(1.5),icon('plus'));
  const level=document.createElement('span');level.className='atlasLevel';fit.append(level);
  function draw(){
    x=Math.min(0,Math.max(x,400*(1-scale)));
    y=Math.min(0,Math.max(y,470*(1-scale)));
    surface.style.transform='translate('+x+'px,'+y+'px) scale('+scale+')';
    surface.style.setProperty('--atlasInverse',1/scale);
    surface.classList.toggle('atlasZoom',scale>=1.45);
    const expanded=scale>=2.2;
    if(surface.classList.contains('atlasExpanded')!==expanded){
      surface.classList.toggle('atlasExpanded',expanded);
      marks.forEach(({mark,text},i)=>{mark.lastElementChild.textContent=expanded?names[i]:text});
    }
    level.textContent=Math.round(scale*100)+'%';
    plus.disabled=scale===3;minus.disabled=scale===1;
  }
  draw();
  return root;
}

// Both map modes have a 400-unit viewport. Use its rendered size for input,
// since the studio can scale the handset independently of the browser.
function atlasNavigation(port,height,maximum,read,paint){
  let drag=null,suppress=false;
  const clamp=value=>Math.min(maximum,Math.max(1,value));
  function zoom(by,cx=200,cy=height/2){
    const {scale,x,y}=read();
    const next=clamp(Math.round(scale*by*100)/100);
    paint(next,cx-(cx-x)*next/scale,cy-(cy-y)*next/scale);
  }
  port.addEventListener('wheel',event=>{
    if(event.ctrlKey||event.deltaY===0)return;
    event.preventDefault();event.stopPropagation();
    if(port.contains(document.activeElement))port.focus({preventScroll:true});
    const {x,y}=location(event);
    zoom(event.deltaY<0?1.25:.8,x,y);
  },{passive:false});
  port.addEventListener('keydown',e=>{
    const dx=(e.key==='ArrowLeft')-(e.key==='ArrowRight');
    const dy=(e.key==='ArrowUp')-(e.key==='ArrowDown');
    const {scale,x,y}=read();
    if(dx||dy)paint(scale,x+dx*58,y+dy*58);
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
    return {x:(e.clientX-r.left)*400/r.width,y:(e.clientY-r.top)*height/r.height};
  }
  port.addEventListener('pointerdown',e=>{
    if(e.button)return;
    pointers.set(e.pointerId,location(e));
    suppress=pointers.size>1;
    drag={...midpoint(),...read()};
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
    const scale=clamp(drag.scale*distance/drag.distance);
    paint(scale,cx-(drag.cx-drag.x)*scale/drag.scale,cy-(drag.cy-drag.y)*scale/drag.scale);
  });
  function finish(e){
    if(!pointers.delete(e.pointerId))return;
    if(pointers.size){drag={...midpoint(),...read()};return}
    drag=null;port.classList.remove('atlasDrag');
  }
  for(const type of ['pointerup','pointercancel','lostpointercapture'])port.addEventListener(type,finish);
  port.addEventListener('click',e=>{
    if(suppress&&e.detail){e.preventDefault();e.stopImmediatePropagation()}
  },true);
  return {zoom,dragging:()=>!!drag};
}
