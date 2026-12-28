'use strict';
const $=s=>document.querySelector(s), $$=s=>[...document.querySelectorAll(s)];
const maps=['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'];
const sites=[
 ['N Roof','N Tunnel','N Ramp','N GY','N Hut','Midfield','S Hut','S GY','S Ramp','S Tunnel','S Roof','N Flag','N Floor 2','N ToT','S Flag','S Floor 2','S ToT'],
 ['Stables','Mill','Smith','Mine','Farm'],['Cove','Tower','Camp','Ruins','Midfield'],
 ['Aid','N Bunker','S Bunker','Irondeep','SP GY','Icewing','SH GY','SH Keep','Snowfall','Iceblood','IB GY','Point','Coldtooth','FW GY','E Tower','W Tower','Hut','Balinda','Galv','Vanndar','Drek']
];
const full=[sites[0],['Stables','Lumber Mill','Blacksmith','Mine','Farm'],['Shipwreck Cove','Abandoned Tower','Camp','Ruins','Midfield'],['Stormpike Aid Station','Dun Baldar North Bunker','Dun Baldar South Bunker','Irondeep Mine','Stormpike Graveyard','Icewing Bunker','Stonehearth Graveyard','Stonehearth Bunker','Snowfall Graveyard','Iceblood Tower','Iceblood Graveyard','Tower Point','Coldtooth Mine','Frostwolf Graveyard','East Frostwolf Tower','West Frostwolf Tower','Frostwolf Relief Hut','Balinda','Galvangar','Vanndar',"Drek'Thar"]];
const art=[[13,9,6,14,7,9,7,14,6,9,13,9,12,6,9,12,6],[0,4,2,1,3],[5,6,7,8,9],[14,13,13,1,14,13,14,13,14,12,14,12,1,14,12,12,15,11,10,11,10]];
const stateText={A:'Alliance',H:'Horde',N:'Neutral',C:'Contested'};
const color={A:'#51c7ff',H:'#ff5d70',C:'#fa8fff',N:'#d7b9f0'};
const countText=(i,j)=>'INC '+full[map][i]+' ×'+j+'!'+(extra?' Send '+extra+'!':'');
const filteredSites=()=>all().filter(i=>full[map][i].toLowerCase().includes(search));
const verbs={INC:[0,'Y'],Help:[1,'P'],Clear:[2,'G'],Attack:[3,'Y'],Defend:[4,'B'],'Take Mid':[5,'Y'],Hold:[6,'P'],'Cap Now':[7,'G'],EFC:[3,'Y'],'Our FC':[4,'B'],Offense:[3,'P'],Protect:[4,'G'],Heading:[8,'V'],Position:[8,'V']};
const pad=n=>String(n).padStart(2,'0'),all=()=>sites[map].map((_,i)=>i),step=(i,n,len)=>(i+n+len)%len;
let id=0,map=2,team='A',selected=1,pinned=[0,1],deck=0,combo=0,drawer=false,heading=false;
let picks=[],ko=4,small=false,placed=false,bubbleTimer,clockId,raid={},last='',extra=0,search='',firstAction='',mixed={},rival,foldRow=false,resultsPage=0,draft=3,armed=true,pinnedSets={};
try{picks=[...new Set(JSON.parse(localStorage.getItem('pingfist.plays')||'[]').filter(i=>Number.isInteger(i)&&ideas[i]))]}catch{}
let owner;
if(ideas.length!==140||studies.size!==50||phones.size!==60)throw Error('Incomplete playbook');
function reset(){
 resetPhone();ko=4;heading=false;studyState={};pressure=0;
 owner=['HHHHHNAAAAAHHHAAA','ACAHH','HAACH','AAANAACCNHHHNAHHHAHAH'][map].split('');
 selected=[1,2,1,1][map];deck=0;combo=0;drawer=false;heading=false;search='';firstAction='';pinned=[0,1];mixed={};rival=null;armed=true;pinnedSets={};placed=false;raid={};ko=4;resultsPage=0;extra=0;draft=3;clearInterval(clockId);
}
function strip(){const n=sites[map].length;return Array.from({length:5},(_,i)=>(deck*5+i)%n)}
function choices(i){
 if(map===0)return ['EFC','Our FC',heading?'Position':'Heading','Offense','Protect'];
 if(map===2&&i===4)return owner[i]===team?['Hold','Cap Now']:['Take Mid'];
 if(map===3)return ['INC','Help','Clear','Attack','Defend'];
 return owner[i]==='C'?['INC','Help','Clear','Attack']:owner[i]===team?['INC','Help','Clear']:['Attack'];
}
function sentence(a,i){
 const n=full[map][i];
 const where=heading?'heading to ':'at ';
 return ({INC:'Incoming at '+n+'!',Help:'Help at '+n+'!',Clear:n+' clear!',Attack:'Attack '+n+'!',Defend:'Hold '+n+'!','Take Mid':'Take mid! Secure the next flag!',Hold:'Hold the flag!','Cap Now':'Cap the flag now!',EFC:'EFC '+where+n+'!','Our FC':'Our FC '+where+n+'! Send support!',Offense:'Push for their flag!',Protect:'Protect our flag carrier!',Heading:'Report destination',Position:'Report current position'})[a]||a;
}
const xy=(x,y,w,h)=>'left:'+x+'px;top:'+y+'px;width:'+w+'px;height:'+h+'px;';
function sprite(i,size,move=false){
 const v=move?i:art[map][i];
 const pos=move?[(v%4)*100/3,Math.floor(v/4)*50]:[[7.56,35.78,63.55,92.63][v%4],[7.27,35.57,63.41,91.9][Math.floor(v/4)]];
 return '<i class="'+(move?'act':'symbol')+'" style="--xy:'+pos[0]+'% '+pos[1]+'%;width:'+size+'px;height:'+size+'px"></i>';
}
function cap(){
 const corner=map%2*100+'% '+(map>1?100:0)+'%';
 const atlas=(map<2)===(team==='H')?'roster':'fighters';
 const source=placed?'PICKED':map===0?'POSITION':'LOCAL';
 return '<div class="crest"><div class="face '+atlas+'" style="--fpos:'+corner+'"></div>'+
 '<div class="bigtitle">'+maps[map]+'</div><div class="near">NEARBY &nbsp; 6 ALLIES &nbsp; / &nbsp; 8 FOES</div>'+
 '<div class="badge '+(ko>=10?'hot':'')+'"><em>K.O.</em><strong>×'+ko+'</strong></div>'+
 '<div class="meter">'+('<i></i>'.repeat(10))+'</div><button class="aid" title="Heal me, please!" data-do="heal">✚</button><button class="aid dispel" title="Dispel, please!" data-do="dispel">✦</button></div>'+
 '<div class="statusline"><strong>◎</strong> '+full[map][selected]+' <small>'+source+'</small><i style="color:'+color[owner[selected]]+'">'+stateText[owner[selected]].toUpperCase()+'</i></div>';
}
function layout(n){
 const row=strip(),s=selected,idx=row.indexOf(s),other=row.filter(i=>i!==s),calls=choices(s);
 const main=calls[combo%calls.length], name=i=>sites[map][i], short=i=>name(i).toUpperCase();
 let out='';
 const binding=k=>'<small class="bind">'+k+'</small>';
 const prim=i=>{const acts=choices(i);return acts.includes(mixed[i])?mixed[i]:acts[0]};

 function box(cls,x,y,w,h,body='',style=''){out+='<div class="'+cls+'" style="'+xy(x,y,w,h)+style+'">'+body+'</div>'}
 const field=(x,y,w,h,c='')=>box('sheet '+c,x,y,w,h);
 const bar=(x,y,w,h,angle=0)=>box('stem',x,y,w,h,'','transform:rotate('+angle+'deg)');
 const text=(x,y,w,h,t,size=18,c='#fff5e4',angle=0)=>box('letter',x,y,w,h,t,'font-size:'+size+'px;color:'+c+';transform:rotate('+angle+'deg)');
 const stamp=(i,x,y,w)=>box('sticker',x,y,w,w,sprite(i,w));
 const route=(path,c='#ffde36',w=5)=>{out+='<svg class="route" width="432" height="1" aria-hidden="true"><path d="'+path+'" stroke="#150427" stroke-width="'+(w+6)+'"/><path d="'+path+'" stroke="'+c+'" stroke-width="'+w+'"/></svg>'};
 function key(cmd,x,y,w,h,fill,inner,cls='',size=20,tip='',tilt=0){
    if(cmd.startsWith('queen|'))tip+=' · '+sentence(choices(s)[0],s);
    out+='<button data-do="'+cmd+'" style="'+xy(x,y,w,h)+'font-size:'+size+'px;--tilt:'+tilt+'deg" class="key '+cls+'" data-color="'+fill+'" title="'+tip.replaceAll('"','&quot;')+'"><span></span>'+inner+'</button>';
 }
 const badge=i=>'<i class="seal">'+(owner[i]==='C'?'!':owner[i])+'</i>';
 function site(i,x,y,w,h,c='',ico=0,sz=19,tilt=0,custom,cmd='pick'){
    let txt='<b class="symtext">'+name(i)+'</b>';
    let html=custom??((ico?sprite(i,ico):'')+txt+badge(i));
    key(cmd+'|'+i,x,y,w,h,owner[i],html+(s===i?'<b class="tagged">▼</b>':''),c+(s===i?' pick':''),sz,full[map][i]+' · '+stateText[owner[i]],tilt);
 }
 function action(a,x,y,w,h,c='',ico=23,sz=20,i=s,tilt=0,inner){
   if(!a)return;
   key('act|'+i+'|'+a,x,y,w,h,verbs[a][1],inner??((ico?sprite(verbs[a][0],ico,true):'')+'<b>'+a+'</b>'),c,sz,sentence(a,i),tilt)
 }
 function line(y,height=56,x=0,width=432,arr=calls,cls=''){
    const count=arr.length;if(!count)return;const w=width/count;
    arr.forEach((a,j)=>action(a,x+j*w,y,w-1,height,cls,w>132?27:w>95?18:0,w<92?16:19))
 }
 const tabs=(y,h=49,cls='flat')=>row.forEach((i,j)=>site(i,1+j*86,y,85,h,cls,0,15));
 const finish=h=>({body:out,h});
 const picker=(dir,x,y,w,h)=>key('jump|'+dir,x,y,w,h,'V',dir<0?'‹':'›','slab',36,dir<0?'Previous objective':'Next objective');
 function byOrder(y,h=49){const others=calls.filter(a=>a!==main);line(y,h,0,432,others);return y+(others.length?h:0)}
 switch(n){
 case 0:
   bar(4,11,424,13);
   row.forEach((i,j)=>{
     site(i,j*86, s===i?9:0,87,s===i?155:133,'flag vert',54,16,0,sprite(i,54)+'<b>'+name(i)+'</b><small>'+badge(i)+'</small>');
     box('stem',j*86+13,7,60,6);
   });
   line(169,66);return finish(236);
 case 1:
   field(0,0,432,316);
   row.forEach((i,j)=>{
     const y=10+j*60;
     site(i,10,y,254,56,'flat',42,22,0,sprite(i,40)+'<b style="width:121px;text-align:left">'+name(i)+'</b>'+badge(i));
     action(choices(i)[0],265,y,157,56,'arrow',24,19,i);
   });line(320,48);return finish(370);
 case 2:
   field(48,1,336,309,'round');
   [[156,1],[300,80],[240,221],[60,221],[0,80]].forEach(([x,y],j)=>{
     bar(210,143,12,85,36+j*72);
     site(row[j],x,y,132,86,'oval vert',37,16);
   });
   action(main,151,86,130,130,'round vert',46,20);
   if(calls.length>1){key('cycle|-1',101,164,51,47,'V','‹','round',31,'Previous · '+calls[step(combo,-1,calls.length)]);key('cycle|1',280,164,51,47,'V','›','round',31,'Next · '+calls[step(combo,1,calls.length)])}
   return finish(312);
 case 3:
   field(0,0,432,322);
   text(0,5,214,33,'LEFT HAND  /  SITE',17,'#ffeb68');text(218,5,215,33,'RIGHT HAND  /  CALL',17,'#74edff');
   row.forEach((i,j)=>site(i,8,38+j*54,207,51,'flat',35,18,0,binding('ASDFG'[j])+sprite(i,27)+'<b>'+name(i)+'</b>'+badge(i)));
   calls.forEach((a,j)=>{let h=270/calls.length;action(a,219,38+j*h,204,h-2,'slab',0,20,s,0,binding('HJKL;'[j])+sprite(verbs[a][0],Math.min(50,h*.57),true)+'<b>'+a+'</b>')});
   return finish(326);
 case 4:
   row.forEach((i,j)=>{
     const x=17+76*j,y=Math.abs(j-2)*13+(i===s?0:33);
     site(i,x,y,94,166,'card vert hand',48,16,(j-2)*5,
        badge(i)+sprite(i,50)+'<b style="position:absolute;bottom:28px;font-size:14px">'+short(i)+'</b>');
   });
   const pin=64+idx*76;
   route('M'+pin+' 173 V219 H216 V233','#ffe444',6);
   field(0,222,432,99);text(0,226,432,29,full[map][s]+'  /  '+stateText[owner[s]],19,'#ffed8b');
   line(254,57,6,420,calls,'card');return finish(324);
 case 5:{
   let y=0;
   for(const i of row){
     site(i,0,y,432,48,'flat',35,19,0,sprite(i,35)+'<b style="width:190px;text-align:left">'+full[map][i]+'</b>'+badge(i)+'<b style="width:60px">'+(s===i&&!foldRow?'−':'+')+'</b>');
     y+=48;
     if(i===s&&!foldRow){line(y,58,8,416);y+=60}
   }
   return finish(y+1);
 }
 case 6:
   field(0,19,429,217,'angled');
   [[80,0],[160,84],[80,168],[0,84],[80,84]].forEach(([x,y],j)=>{
     const i=row[j];
     site(i,x,y,80,83,'slab vert',0,15,0,'<b class="n">'+['I','L',',','J','K'][j]+'</b>'+sprite(i,30)+'<b>'+name(i)+'</b>'+badge(i))
   });
   calls.forEach((a,j)=>{let pts=calls.length===1?[[278,66]]:[[245,35],[336,86],[245,137],[337,175],[337,0]];
     const [x,y]=pts[j],w=calls.length===1?128:86;
     action(a,x,y,w,w,'round vert',0,w===128?20:15,s,0,'<small>'+(j+1)+'</small>'+sprite(verbs[a][0],w*.27,true)+'<b>'+a+'</b>');
   });return finish(263);
 case 7:{
   const wings=[...other.slice(0,2),...other.slice(2),s];
   [[13,0],[233,0],[13,112],[233,112],[123,56]].forEach(([x,y],j)=>{
     let i=wings[j];site(i,x,y,186,109,'hex vert',43,17,0,undefined,j===4?'queen':'pick');
   });
   line(226,59,0,432,calls,'slab');return finish(286);
 }
 case 8:{
   tabs(0,50);field(0,52,432,226);
   stamp(s,18,64,101);text(9,162,121,39,short(s),21);if(calls.includes("INC"))text(10,194,118,35,"INCOMING",17,"#6aebff");
   const legal=calls.includes('INC');
   if(!legal){
     text(10,194,118,35,map===0?'CARRIER':'OBJECTIVE',17,'#6aebff');
     calls.forEach((a,j)=>action(a,134+(j%2)*146,62+Math.floor(j/2)*70,calls.length===1?285:144,calls.length===1?199:66,calls.length===1?'card vert':'flat',calls.length===1?79:24,20));
     return finish(282);
   }
   for(let j=0;j<9;j++)key('digit|'+(j+1),131+j%3*95,60+Math.floor(j/3)*53,93,51,legal?'Y':'N',j+1,'flat',29,legal?'Report '+(j+1)+' incoming':'Select an allied base');
   key('digit|0',130,221,284,47,'P','MORE &nbsp; + &nbsp; REINFORCE','flat',17,'More counts');
   line(282,52,0,432,calls.filter(a=>a!=='INC'));return finish(335);
 }
 case 9:
   field(22,0,388,218,'angled');box('flash',68,10,296,162);
   stamp(s,151,4,130);text(50,132,332,45,full[map][s],30,'#ffda25',-5);
   picker(-1,3,60,70,90);picker(1,359,60,70,90);
   tabs(184,48);line(236,57);return finish(295);
 case 10:{
   let cols=[row.filter(i=>owner[i]==='A'),row.filter(i=>owner[i]==='H')];
   field(0,0,432,56+Math.max(...cols.map(c=>c.length))*55);
   text(10,6,174,35,'ALLIANCE',24,'#61cbff');text(244,6,170,35,'HORDE',24,'#ff6b77');text(190,0,52,45,'VS',29,'#ffdc21',-7);
   cols.forEach((c,k)=>c.forEach((i,j)=>site(i,7+211*k,46+55*j,207,54,'slab',34)));
   let y=58+Math.max(...cols.map(c=>c.length))*55;
   const rest=row.filter(i=>!['A','H'].includes(owner[i]));
   rest.forEach((i,j)=>site(i,j*432/rest.length,y,432/rest.length,53,'flat',24,16));
   if(rest.length)y+=55;
   line(y,52);return finish(y+54);
 }
 case 11:
   field(15,0,231,311);
   for(let j=0;j<25;j++)bar(21+9*(j%5?1:0),8+j*12,j%5?10:19,3);
   row.forEach((i,j)=>{
    site(i,46,8+j*59,188,56,'slab',32,20,0,undefined,'rail');
    if(i===s)key('rail|'+i,0,9+j*59,46,54,'Y','➤','handle',28,'Drag the pointer');
   });
   bar(245,9+idx*59,11,55);
   action(main,255,5,171,298,'vert paddle',88,28,s,0,sprite(verbs[main][0],80,true)+'<b>'+main+'</b><small>'+short(s)+'</small>');
   return finish(byOrder(315)+1);
 case 12:
   field(0,1,432,310);
   row.forEach((i,j)=>{
     const x=6+j*84,acts=choices(i),a=prim(i),k=acts.indexOf(a);
     site(i,x,9,83,76,'flat vert',34,15);
     const y=acts.length===1?40:9+Math.round(67*k/(acts.length-1));
     key('mix|'+i,x+3,86,77,119,'V','<b style="position:absolute;top:'+y+'px;left:7px;width:63px;padding:5px 0;background:#ffe654;color:#271137;text-shadow:none;border:2px solid #220a22;border-radius:3px">'+(k+1)+' / '+acts.length+'</b>','mix flat',16,'Turn fader at '+name(i));
     action(a,x,207,83,94,'card vert',34,15,i);
   });
   return finish(313);
 case 13:
   bar(0,57,432,18);row.forEach((i,j)=>site(i,3+j*86,0,82,78,'card vert',32,15,0,sprite(i,32)+'<b>'+short(i)+'</b><small class="n">[ '+(j+1)+' ]</small>'+badge(i)));
   calls.forEach((a,j)=>{let w=394/calls.length;action(a,19+j*w,82,w,65,'flat',0,17,s,0,'<div><small>['+'QWERT'[j]+']</small><br>'+a+'</div>')});return finish(151);
 case 14:{
   const opponent=other.includes(rival)?rival:(other.find(i=>owner[i]===(owner[s]==='H'?'A':'H'))??other[0]);
   field(4,0,424,161,'angled');
   [s,opponent].forEach((i,j)=>site(i,8+226*j,10,191,139,'slab vert',73,22,j?-3:3,undefined,'duel'));
   text(182,55,68,56,'VS',44,'#fff159',-14);
   other.filter(i=>i!==opponent).forEach((i,j)=>site(i,3+j*143,169,140,54,'oval',0,17,0,undefined,'reserve'));
   line(229,54);return finish(285);
 }
 case 15:{
   const allCalls=[...new Set(row.flatMap(choices))],a=allCalls.includes(firstAction)?firstAction:allCalls[0];
   const columns=allCalls.length>4?Math.ceil(allCalls.length/2):allCalls.length;
   allCalls.forEach((v,j)=>{
     const w=432/(j>=columns?allCalls.length-columns:columns);
     key('intent|'+v,j%columns*w,Math.floor(j/columns)*57,w-1,56,a===v?'Y':'V',v,'slab',19,'Choose '+v)
   });
   const y=58*Math.ceil(allCalls.length/columns);
   text(0,y,432,36,a+' &nbsp; ▾ &nbsp; CHOOSE DESTINATION',18,'#ffde38');
   row.forEach((i,j)=>{
    const legal=choices(i).includes(a);
    site(i,1+86*j,y+38,85,109,'card vert',35,15,0,sprite(i,33)+'<b>'+name(i)+'</b><small>'+(legal?'GO':'×')+'</small>'+badge(i),legal?'order':'exclude');
   });
   return finish(y+149);
 }

 case 16:{
   field(6,0,420,307,'angled');
   route('M25 184 Q74 -61 215 54 Q364 -60 407 184','#ed3699',9);
   [[27,28],[159,3],[293,28],[82,126],[229,126]].forEach(([x,y],j)=>site(row[j],x,y,110,110,'round vert',46,17));
   action(calls[0],9,244,194,56,'oval',26,20,s,11);
   if(calls[1])action(calls[1],228,244,194,56,'oval',26,20,s,-11);
   else key('jump|1',228,244,194,56,'V','NEXT ›','oval',20,'Next objective',-11);
   line(321,46,0,432,calls.slice(2));return finish(calls.length>2?370:318);
 }
 case 17:{
   row.forEach((i,j)=>site(i,3+j*85,0,84,79,'vert oval',30,15));
   let y=92;
   calls.forEach((a,j)=>{
     const x=j%2?53:1;
     key('act|'+s+'|'+a,x,y,378,54,verbs[a][1],sprite(verbs[a][0],26,true)+'<b>'+sentence(a,s)+'</b>','card',sentence(a,s).length>30?16:19,sentence(a,s));
     text(x+(j%2?310:15),y+36,36,23,'▼',23,'#fdd232',j%2?-15:15);y+=65
   });return finish(y+1);
 }
 case 18:{
   const matches=filteredSites(),filtered=matches.slice(resultsPage*6,resultsPage*6+6);
   field(0,0,432,320);
   out+='<input aria-label="Search objectives" placeholder="Find an objective…" maxlength="26" style="position:absolute;'+xy(14,11,403,48)+'">';
   filtered.forEach((i,j)=>site(i,10+206*(j%2),69+Math.floor(j/2)*66,206,63,'flat',32,17));
   if(!matches.length)text(0,90,432,105,'No match. Try a shorter name.',19);
   if(matches.length>6){
     key('result|-1',10,268,85,44,'V','‹','flat',28,'Previous results');
     key('result|1',337,268,85,44,'V','›','flat',28,'Next results');
   }
   text(97,270,238,36,matches.length?'RESULTS '+(resultsPage*6+1)+' TO '+(resultsPage*6+filtered.length)+' OF '+matches.length:'NO RESULTS',17,'#7aefff');
   if(filtered.includes(s))line(325,56);else text(0,326,432,48,'Pick a result to unlock its calls',17);
   return finish(384);
 }
 case 19:{
   field(2,0,428,201,'angled');
   for(let k=0;k<2;k++){
     const x=14+208*k;
     for(const d of [-1,1]){
       if(k&&calls.length===1)continue;
       const next=k?calls[step(combo,d,calls.length)]:name(row[step(idx,d,5)]);
       key((k?'cycle':'jump')+'|'+d,x,d<0?8:143,195,48,'N',(d<0?'▲ ':'▼ ')+next,'flat',17,'Turn drum')
     }
     if(!k)site(s,x,57,195,84,'flat',49,23);
     else if(calls.length===1){stamp(s,x+64,20,67);text(x,100,195,39,main,25,'#ffea4b');text(x,145,195,35,'ONLY ORDER',16)}
     else key('cycle|1',x,57,195,84,'V',sprite(verbs[main][0],46,true)+main,'flat',22,'Next action')
   }
   key('act|'+s+'|'+main,2,206,428,65,'Y','SEND &nbsp; ◆ &nbsp; '+short(s)+' + '+main,'slab',24,sentence(main,s));
   return finish(274);
 }
 case 20:
   field(177,0,78,285);route('M216 10 L216 282','#ffb528',8);
   row.forEach((i,j)=>{
     const y=3+j*51, left=j%2===0;
     bar(left?174:218,y+18,41,9);
     key('pick|'+i,194,y+1,44,44,s===i?'Y':'V',pad(j+1),'round',17,name(i));
     site(i,left?0:240,y,192,54,'slab',33,21,left?4:-4);
   });
   line(274,58,0,432,calls,'oval');return finish(334);
 case 21:
   field(0,0,432,260);
   [[0,0,182,120],[184,0,248,120],[0,121,142,132],[142,121,146,132],[288,121,144,132]].forEach(([x,y,w,h],j)=>{
    const i=row[j];
    site(i,x,y,w,h,(s===i?'boom':'slab')+' vert',0,21,j%2?2:-1,sprite(i,56)+'<b>'+short(i)+'</b>'+badge(i),'comic');
   });
   key('act|'+s+'|'+main,1,261,430,58,'Y','“'+sentence(main,s)+'”','card',18,sentence(main,s));
   return finish(byOrder(322)+1);
 case 22:{
   const slots=pinned.every(i=>row.includes(i))?pinned:row.slice(0,2);
   slots.forEach((i,j)=>{
     site(i,2+j*216,0,212,122,'slab vert',57,22);
     key('pin|'+j,7+216*j,122,202,45,'V','◆ PIN '+(j+1),'flat',18,'Pin '+name(s));
   });
   row.filter(i=>!slots.includes(i)).forEach((i,j)=>site(i,j*144,176,143,51,'card',26,17));line(234,54);return finish(290);
 }
 case 23:{
   const top=idx*56;
   field(98,top+3,334,52);
   row.forEach((i,j)=>{
      site(i,0,j*56,155,54,'slab',27,16);
      if(i!==s){bar(161,j*56+23,85,7);text(242,j*56+2,141,49,stateText[owner[i]],17,color[owner[i]])}
   });
   action(main,144,top,287,55,'arrow',31,23);
   return finish(byOrder(287)+1);
 }
 case 24:{
   field(0,0,432,290);
   const sy=33+idx*56;
   row.forEach((i,j)=>{
     site(i,6,5+j*56,142,53,'flat',0,19);
     key('wire|'+i,138,13+j*56,42,42,i===s?'Y':'V','●','round',16,'Select '+name(i))
   });
   calls.forEach((a,j)=>{
     const h=272/calls.length,y=9+j*h;
     route('M160 '+sy+' C240 '+sy+' 184 '+(y+h*.5)+' 266 '+(y+h*.5),['#ffdd32','#59e1ff','#75ffa5','#fd4087','#cd80ff'][j],5);
     action(a,256,y,167,h-2,h>100?'vert flat':'flat',Math.min(59,h*.43),19);
   });return finish(293);
 }
 case 25:{
   field(1,0,430,154);
   box('flash',2,3,166,143);stamp(s,25,5,132);
   text(164,1,265,47,full[map][s],full[map][s].length>18?19:25,'#ffdd30',-4);
   action(main,160,57,261,80,'slab',41,23,s,-3);
   text(161,139,253,26,'◆ '+stateText[owner[s]]+'  /  '+main,16,color[owner[s]]);
   row.forEach((i,j)=>site(i,1+j*86,167,85,92,'vert flat',45,15,0,sprite(i,48)+'<b>'+short(i)+'</b>'+badge(i),'fighter'));
   return finish(byOrder(260)+1);
 }
 case 26:{
   const w=137;
   key('drawer',0,1,w,61,owner[s],short(s)+(drawer?' ▲':' ▼'),'slab',18,'Choose location');
   if(calls.length>3){action(main,140,1,213,61,'',27,20);key('cycle|1',353,1,79,61,'V','NEXT','flat',17,'Next action')}
   else line(1,61,w,432-w);
   if(drawer)row.forEach((i,j)=>site(i,0,64+j*48,189,48,'arrow',27,19));
   return finish(drawer?307:65);
 }
 case 27:
   field(0,0,432,195);
   row.forEach((i,j)=>{
      const x=6+j*84,on=s===i&&armed;
      text(x,6,82,25,on?'ARMED':'OFF',15,on?'#6bffbc':'#dcbae4');
      site(i,x,34,83,151,'vert flat inlay',0,15,0,
      '<b style="position:absolute;top:'+(on?62:12)+'px;display:block;width:54px;height:50px;border:3px solid '+(on?'#77ffb7':'#cf92d7')+';border-radius:7px;background:#22142f;box-shadow:0 4px 0 #160421">'+sprite(i,44)+'</b>'+
      '<b style="position:absolute;bottom:12px">'+short(i)+'</b>'+badge(i),'arm');
   });
   if(armed)line(199,65,0,432,calls,'card');
   else {field(0,198,432,66);text(0,199,432,63,'SAFE  /  ARM A SWITCH TO CALL',22,'#94f7e9')}
   return finish(266);
 case 28:{
   const cx=216,cy=157;
   row.forEach((i,j)=>{
     const a=(j*72-90)*Math.PI/180,x=cx+157*Math.cos(a),y=cy+112*Math.sin(a);
     route('M216 157 L'+x+' '+y,color[owner[i]],4);
     site(i,x-62,y-43,124,86,'diamond vert',29,15,0,sprite(i,30)+'<b>'+name(i)+'</b>'+badge(i));
   });
   key('pad',161,104,110,110,'Y','<b>FLICK</b>','round trackpad',24,'Drag toward an objective');
   line(298,55);return finish(354);
 }
 case 29:{
   const w=432/calls.length,modeSwitch=main==='Heading'||main==='Position';
   const preview=main==='INC'?countText(s,draft):sentence(main,s);
   field(0,2,432,91,'angled');text(21,6,390,75,'“'+preview+'”',preview.length>28?20:28,'#ffda22',-3);
   calls.forEach((a,j)=>key('verb|'+j,j*w,97,w-1,55,main===a?'Y':'V',a,'flat',18,'Choose '+a));
   row.forEach((i,j)=>site(i,1+86*j,157,85,87,'card vert',35,15));
   let y=254;
   if(main==='INC'){
      key('draft|-1',0,y,58,50,'V','−','card',27,'Fewer enemies');
      key('draft|1',154,y,58,50,'V','+','card',27,'More enemies');
      text(55,y,100,47,draft+' FOES',19);
      key('assist',226,y,206,50,'V',extra?'SEND '+extra:'ADD SUPPORT','card',18,'Cycle reinforcements');
      y+=57;
   }
   key(main==='INC'?'count|'+draft:'act|'+s+'|'+main,30,y,372,57,'G',(modeSwitch?'MODE':'SEND')+' &nbsp; ▶ &nbsp; '+main,'arrow',23,preview);
   return finish(y+59);
 }
 }
}
function compose(n,live=false){
 const total=sites[map].length,pages=Math.ceil(total/5);
 let more=pages>1&&n!==18?'<button data-do="page|-1">‹</button><div>SET '+(deck+1)+' / '+pages+'</div><button data-do="page|1">›</button>':'';
 let chips=Object.keys(raid).map(k=>'<div class="timer" data-clock="'+k+'">'+k+' ~'+timer(k)+'</div>').join('');
 if(n>=80)return phoneCompose(n+1,chips,live);
 if(n>=30)return fullCompose(n+1,more,chips,live);
 const model=layout(n);
 return '<div class="panel" style="height:'+(146+model.h+(more||chips?43:0))+'px">'+cap()+'<div class="hands" style="height:'+model.h+'px">'+model.body+'</div><div class="hudfoot" style="top:'+(146+model.h)+'px">'+more+chips+'</div></div>'
}
const hud=$('#hud'),gallery=$('#gallery');
let scale=1;
function resize(){
 const p=hud.firstChild;if(!p)return;
 const a=$('#space');
 hud.style.width=p.offsetWidth+'px';
 if(p.matches('.osPhone.ph-dock')){
  const offset=$('#labbar').getBoundingClientRect().top-a.getBoundingClientRect().bottom;
  hud.style.setProperty('--dock-offset',Math.ceil(-offset)+'px');
 }
 scale=Math.min(small?(id>=80?.62:.82):1.24,a.clientWidth/p.offsetWidth,a.clientHeight/p.offsetHeight);
 if(p.classList.contains('ph-dock'))scale=Math.min(scale,a.clientHeight/(id>=100?810:728),1.18)*.91;
 hud.style.setProperty('--offScale',Math.min(scale,1));hud.classList.toggle('tiny',small);
 hud.style.transform=(p.classList.contains('ph-dock')?(small?'translateY(0)':'translateX(-50%)'):(small?'translateY(-50%)':'translate(-50%,-50%)'))+' scale('+scale+')';
 if(!gallery.open)return;
 gallery.querySelectorAll('.thumbnail').forEach(t=>{
  const cap=t.firstChild;
  const z=Math.min((t.parentNode.clientWidth-20)/cap.offsetWidth,(t.parentNode.clientHeight-65)/cap.offsetHeight,1.14);
  t.style.transform='translate(-50%,calc(-50% + 21px)) scale('+z+')';
 });
}
function message(t,burst=false){
 last=t;clearTimeout(bubbleTimer);
 $('#status').textContent=t;
 if(burst){
   hud.querySelector('.float')?.remove();
   const tip=document.createElement('div');tip.className='float';tip.textContent=t;tip.style.top='103px';hud.firstChild.append(tip);
   const face=hud.querySelector('.hero');
   if(face){
     const mid=face.offsetLeft+face.offsetWidth/2,y=face.offsetTop+face.offsetHeight/2;
     const above=y>hud.offsetHeight/2;
     const edge=Math.min(58,face.offsetHeight*.42);
     const x=Math.max(2,Math.min(hud.offsetWidth-tip.offsetWidth-2,mid-tip.offsetWidth/2));
     tip.classList.toggle('above',above);
     tip.style.left=x+'px';tip.style.right='auto';
     tip.style.setProperty('--tail',Math.max(13,Math.min(tip.offsetWidth-34,mid-x-9))+'px');
     tip.style.top=(above?y-edge-tip.offsetHeight:y+edge)+'px';
   }
   hud.classList.add('shock');
 }
 bubbleTimer=setTimeout(()=>{hud.querySelector('.float')?.remove();hud.classList.remove('shock');$('#status').textContent='';last=''},2100);
}
function change(i){
 if(!sites[map][i])return;
 const intent=choices(selected)[combo];selected=i;combo=(id===19||id===29)?Math.max(0,choices(i).indexOf(intent)):0;drawer=false;placed=true;foldRow=false;
 if(!strip().includes(i)){studyState={};deck=Math.floor(i/5);pinned=pinnedSets[deck]||strip().slice(0,2)}}
function pick(i){change(i);refresh()}
function refresh(){
 clearTimeout(bubbleTimer);last='';
 $('#status').textContent='';hud.classList.remove('shock');
 hud.innerHTML=compose(id,true);
 $('#pressure').hidden=id<30||id>=120;
 $('#death').hidden=$('#ramp').hidden=id<120;
 $('#incoming').hidden=id<80;
 $('#sideHints').hidden=id<100;
 $('#world').classList.toggle('phMode',id>=80);
 if(id>=80)phoneMounted();
 const input=id<80&&hud.querySelector('input');
 if(input){
   input.value=search;
   input.oninput=e=>{resultsPage=0;search=e.target.value.toLowerCase();refresh();const next=hud.querySelector('input');next.focus({preventScroll:true});next.setSelectionRange(search.length,search.length)};
   input.onkeydown=e=>{if(e.key==='Escape'){resultsPage=0;search='';refresh()}if(e.key==='Enter'){const b=hud.querySelector('[data-do^="pick|"]');if(b)b.click()}};
 }
 $('#team').textContent=team==='A'?'Alliance':'Horde';
 $('#flag').hidden=map!==2;
 $('#flag').textContent=owner[4]===team?'Drop flag':'Take flag';
 $('#size').textContent=small?'Enlarge':'Game size';
 $('#maps').innerHTML=maps.map((m,i)=>'<button data-map="'+i+'" class="'+(map===i?'chosen':'')+'">'+m+'</button>').join('');
 resize();
}
function advancePage(n,write=true){
 studyState={};id=(n+ideas.length)%ideas.length;
 phoneSwitch();
 $('.brand small').textContent='PLAYBOOK   /   VOL. '+(id<30?'01':id<80?'02':id<100?'03':id<120?'04':'05');
 const [t,k,p,d,w]=ideas[id];
 search='';combo=0;extra=0;foldRow=false;resultsPage=0;drawer=false;firstAction='';
 $('footer small').textContent=id===3?'← →   Flip   •   ☆   Save':'← →   Flip   •   S   Save';
 $('#title').textContent=t;$('#num').textContent=pad(id+1);$('#type').textContent=k;
 $('#pitch').textContent=p;$('#drill').textContent=d;$('#watch').textContent=w;
 $('#notes').scrollTop=0;voting();refresh();
 if(write)try{history.replaceState(null,'','#'+pad(id+1))}catch{}
}
function voting(){
 $('#keep').textContent=picks.includes(id)?'★ Saved':'☆ Save';$('#picks').textContent='★ Picks '+picks.length;
 $('#rail').innerHTML=ideas.map(([t],i)=>'<button title="'+t+'" class="'+(id===i?'on ':'')+(picks.includes(i)?'fav':'')+'" data-n="'+i+'">'+pad(i+1)+'</button>').join('');
 $('#nextpick').hidden=picks.length<2;
 const active=$('#rail .on');$('#rail').scrollLeft=active.offsetLeft-$('#rail').offsetLeft-$('#rail').clientWidth/2;
}
function save(){picks=picks.includes(id)?picks.filter(v=>v!==id):picks.concat(id);try{localStorage.setItem('pingfist.plays',JSON.stringify(picks))}catch{}voting()}
function show(which,set='all'){
 const indexes=ideas.map((_,i)=>i);
 const order=set==='one'?indexes.slice(0,30):set==='two'?indexes.slice(30,80):set==='three'?indexes.slice(80,100):set==='four'?indexes.slice(100,120):set==='five'?indexes.slice(120):indexes.slice(120).concat(indexes.slice(100,120),indexes.slice(80,100),indexes.slice(30,80),indexes.slice(0,30));
 let list=which==='list'?order:picks;
 $('#filters').hidden=which!=='list';
 for(const b of $$('#filters button'))b.classList.toggle('active',b.dataset.set===set);
 if(which==='compare'){
   if(picks.length>=2)list=picks;
   else if(picks.length===1&&picks[0]!==id)list=[picks[0],id];
   else list=[id,(id+1)%ideas.length];
 }
 $('#gtitle').textContent=which==='list'?list.length+' plays':which==='compare'?'Compare plays':'Your picks';
 $('#tiles').classList.toggle('comparing',which==='compare');
 $('#tiles').innerHTML=list.map(i=>'<div class="tile" tabindex="0" role="button" data-n="'+i+'"><strong><b>'+pad(i+1)+'</b>'+ideas[i][0]+(picks.includes(i)?'<i>★</i>':'')+'</strong><div class="thumbnail" inert>'+compose(i)+'</div></div>').join('')||'<p>Save a play with the star to see it here.</p>';
 if(!gallery.open)gallery.showModal();
 gallery.scrollTop=0;$('#tiles').scrollTop=0;resize();
}
function timer(k){let s=Math.max(0,Math.ceil((raid[k]-Date.now())/1000));return Math.floor(s/60)+':'+pad(s%60)}
function pickup(){
 const k=raid.REGEN?'BERSERK':'REGEN';raid[k]=Date.now()+(k==='REGEN'?30000:120000);
 clearInterval(clockId);refresh();clockId=setInterval(()=>{
   for(const key of Object.keys(raid))if(Date.now()>=raid[key])delete raid[key];
   for(const t of document.querySelectorAll('[data-clock]')){const k=t.dataset.clock;if(!raid[k]||Date.now()>=raid[k]){delete raid[k];t.remove()}else t.textContent=k+' ~'+timer(k)}
   const buff=hud.querySelector('.qaBuff'),active=Object.keys(raid);
   if(buff)buff.textContent=active.length?active.map(k=>(k==='REGEN'?'Regen':'Berserk')+' ~'+timer(k)).join(' · '):'No active buffs';
   if(!active.length)clearInterval(clockId)
 },250);
}
function report(a,i){
 if(!choices(i).includes(a))return message('Check control first');
 change(i);refresh();
 if(a==='INC')return amount();
 if(a==='Heading'||a==='Position'){heading=!heading;refresh();message(heading?'Report the destination':'Report the current position');return}
 stampCall(i);message(sentence(a,i),true);
}
function amount(){
 if(!choices(selected).includes('INC'))return message('Choose an allied or contested objective.');
 const el=document.createElement('div');el.id='chooser';
 const count=map===3?40:15;
 el.innerHTML='<strong>INC &nbsp; / &nbsp; '+full[map][selected]+'</strong><p>Request support</p>'+[0,1,2,3,4].map(j=>'<button data-do="plus|'+j+'" class="'+(j===extra?'active':'')+'">'+(j?'+'+j:'None')+'</button>').join('')+'<p>Enemies</p><div class="grid">'+Array.from({length:Math.min(count,15)},(_,j)=>'<button data-do="count|'+(j+1)+'">'+(j+1)+'</button>').join('')+'</div><p>'+(count>15?'<input style="position:static;width:100px" type="number" min="1" max="40" placeholder="1 to 40"><button data-do="count|0">OK</button>':'')+'<button data-do="cancel">Cancel</button></p>';
 for(const child of hud.firstChild.children)child.inert=true;
 hud.firstChild.append(el);hud.firstChild.style.minHeight='485px';hud.firstChild.style.minWidth='424px';resize();el.querySelector('button.active').focus({preventScroll:true})
}
function stampCall(i){
 if(id!==75)return;
 const key='mark'+i;
 studyState[key]=(studyState[key]||0)+1;
 refresh();
}
function callCount(j){
 if(!choices(selected).includes('INC'))return message('Choose an allied or contested objective.');
 if(!Number.isInteger(j)||j<1||j>(map===3?40:15))return message('Choose a valid enemy count');
 const line=countText(selected,j);if(id!==29)extra=0;refresh();stampCall(selected);message(line,true);
}
function handle(cmd,shift){
 const [op,v,a]=cmd.split('|'),i=+v,inds=strip(),opts=choices(selected);
 if(op==='arm'){armed=selected!==i||!armed;return pick(i)}
 if(op==='wire')return pick(i);
 if(op==='comic'){if(selected===i)combo=step(combo,1,opts.length);else change(i);return refresh()}
 if(op==='fighter')return i===selected?report(opts[0],i):pick(i);
 if(op==='assist')extra=(extra+1)%5;
 if(op==='draft')draft=Math.max(1,Math.min(map===3?40:15,draft+i));
 if(op==='queen')return report(opts[0],selected);
 if(op==='pick'&&id===5&&selected===i){foldRow=!foldRow;return refresh()}
 if(op==='pick')return pick(i);
 if(op==='cancel'){extra=0;return refresh()}
 if(op==='act'){extra=shift?2:0;return report(a,i)}
 if(op==='heal'||op==='dispel')return message(op==='heal'?'A heal, please!':'Could I get a dispel?',true);
 if(op==='result'){
    resultsPage=step(resultsPage,i,Math.ceil(filteredSites().length/6));
    refresh();hud.querySelector('input')?.focus({preventScroll:true});return;
 }
 if(op==='rail')return pick(i);
 if(op==='mix'){const list=choices(i);mixed[i]=list[step(Math.max(0,list.indexOf(mixed[i])),1,list.length)];selected=i;placed=true;return refresh()}
 if(op==='duel'&&i!==selected){rival=selected;return pick(i)}
 if(op==='reserve'){rival=i;return refresh()}
 if(op==='cycle')combo=step(combo,i,opts.length);
 if(op==='verb')combo=i;
 if(op==='drawer')drawer=!drawer;
 if(op==='jump'&&id===9)return pick(step(selected,i,sites[map].length));
 if(op==='jump')return pick(inds[step(inds.indexOf(selected),i,5)]);
 if(op==='intent')firstAction=v;
 if(op==='exclude')return message('Choose a lit destination.');
 if(op==='order'){
   const available=[...new Set(inds.flatMap(choices))];
   return report(available.includes(firstAction)?firstAction:available[0],i);
 }
 if(op==='pin'){
    if(pinned[i]===selected)return;
    if(pinned.includes(selected))pinned.reverse();else pinned[i]=selected;
    pinnedSets[deck]=pinned.slice();
 }
 if(op==='page'){
    studyState={};rival=null;
    deck=step(deck,i,Math.ceil(sites[map].length/5));change(strip()[0]);pinned=pinnedSets[deck]||strip().slice(0,2);search='';
 }
 if(op==='digit'){extra=shift?2:0;return i?callCount(i):amount()}
 if(op==='plus'){
    const n=$('#chooser input')?.value;extra=i;refresh();amount();
    if(n)$('#chooser input').value=n;
    return;
 }
 if(op==='count')return callCount(i||Number($('#chooser input')?.value));
 refresh();
}
document.addEventListener('click',e=>{
 const b=e.target.closest('[data-do],[data-map],[data-lab],[data-n]');if(!b)return;
 if(b.dataset.n!=null){gallery.close();return advancePage(+b.dataset.n)}
 if(b.dataset.map!=null){map=+b.dataset.map;reset();return refresh()}
 if(id>=80&&phoneDispatch(b,e))return;
 if(b.dataset.do?.startsWith('study|')){
   const fn=studyActions[+b.dataset.do.split('|')[1]];
   if(fn&&!fn(e))refresh();
   return;
 }
 if(b.dataset.do)return handle(b.dataset.do,e.shiftKey);
 switch(b.dataset.lab){
 case 'team':team=team==='A'?'H':'A';break;
 case 'flip':owner[selected]=({A:'H',H:'C',C:'N',N:'A'})[owner[selected]];break;
 case 'flag':owner[4]=owner[4]===team?'N':team;change(4);break;
 case 'pressure':pressure=step(pressure,1,pressureSamples.length);break;
 case 'ko':ko++;refresh();hud.querySelector('.badge,.frag').classList.add('impact');return message('Fast travel, on the house!',true);
 case 'size':small=!small;break;
 case 'pickup':return pickup();
 }
 combo=0;refresh()
});
// Cords and faders also have click alternatives.
let patch;
const surface=()=>hud.querySelector('.hands');
hud.addEventListener('wheel',e=>{
 if(id!==11||!e.deltaY||!e.target.closest('.hands')||$('#chooser'))return;
 e.preventDefault();handle('jump|'+Math.sign(e.deltaY))
},{passive:false});
hud.addEventListener('pointerdown',e=>{
 const src=e.target.closest('[data-do^="wire|"],[data-do^="rail|"],[data-do^="mix|"]');
 if(!src||e.button!==0||patch)return;
 const [op,i]=src.dataset.do.split('|');
 hud.setPointerCapture(e.pointerId);
 patch={op,i:+i,x:e.clientX,y:e.clientY,pid:e.pointerId,n:id};
 if(op==='wire'){
   change(+i);refresh();
   surface().insertAdjacentHTML('beforeend','<svg class="route wire" width="432" height="1" aria-hidden="true"><path stroke="#fff29d" stroke-width="7"/></svg>');
 }
});
function trace(e){
 if(!patch||patch.pid!==e.pointerId||patch.n!==id)return;
 const {op,i}=patch;
 const bounds=surface().getBoundingClientRect(),x=(e.clientX-bounds.x)/scale,y=(e.clientY-bounds.y)/scale;
 if(Math.hypot(e.clientX-patch.x,e.clientY-patch.y)>6*scale)patch.moved=true;
 if(!patch.moved)return;
 if(op==='wire'){
   const cable=hud.querySelector('.wire path');
   if(!cable)return;
   cable.setAttribute('d','M160 '+(33+56*strip().indexOf(i))+' Q200 '+Math.max(0,y-20)+' '+x+' '+y);
   const hit=document.elementFromPoint(e.clientX,e.clientY)?.closest('[data-do^="act|"]');
   patch.drop=hit?.dataset.do;
   surface().querySelectorAll('.key').forEach(b=>b.classList.toggle('linked',b===hit));
 }else if(op==='rail'){
   const t=strip()[Math.max(0,Math.min(4,Math.floor((y-8)/59)))];
   if(t!==selected)pick(t);
 }else{
   const list=choices(i);
   mixed[i]=list[Math.round(Math.max(0,Math.min(1,(y-109)/67))*(list.length-1))];
   selected=i;placed=true;refresh();
 }
}
hud.addEventListener('pointermove',trace);
hud.addEventListener('pointerup',e=>{
 if(!patch||patch.pid!==e.pointerId)return;
 trace(e);
 const {op,i,moved,drop,n}=patch;patch=null;
 if(n!==id)return;
 if(moved&&op==='wire'&&drop)return handle(drop,e.shiftKey);
 if(!moved)return handle(op+'|'+i,e.shiftKey);
 refresh();
});
hud.addEventListener('lostpointercapture',e=>{if(patch&&patch.pid===e.pointerId){patch=null;refresh()}});
let stroke;
hud.addEventListener('pointerdown',e=>{
 const p=e.target.closest('[data-do="pad"]');if(!p)return;
 p.setPointerCapture(e.pointerId);stroke=[e.clientX,e.clientY,p]
});
hud.addEventListener('pointercancel',()=>stroke=null);
hud.addEventListener('pointerup',e=>{
 if(!stroke)return;
 const [x,y,b]=stroke;stroke=null;b.releasePointerCapture(e.pointerId);
 if(Math.hypot(e.clientX-x,e.clientY-y)<30*scale)return;
 const a=Math.atan2((e.clientY-y)/112,(e.clientX-x)/157);
 pick(strip()[(Math.round((a+Math.PI/2)*5/(2*Math.PI))+5)%5]);
});
$('#nextpick').onclick=()=>{
 if(picks.length)advancePage(picks[(picks.indexOf(id)+1)%picks.length]);
};
let light=0;
$('#lighting').onclick=()=>{
 light=(light+1)%3;
 document.body.dataset.light=light;
 $('#lighting').textContent=['◐ Arena','☀ Daylight','☾ Night'][light];
};
$('#prev').onclick=()=>advancePage(id-1);$('#next').onclick=()=>advancePage(id+1);
$('#filters').onclick=e=>{if(e.target.dataset.set)show('list',e.target.dataset.set)};
$('#list').onclick=()=>show('list');$('#picks').onclick=()=>show('saved');$('#compare').onclick=()=>show('compare');
$('#close').onclick=()=>gallery.close();$('#keep').onclick=save;
window.addEventListener('resize',resize);
document.addEventListener('keydown',e=>{
 if(gallery.open){if((e.key==='Enter'||e.key===' ')&&e.target.closest('.tile')){e.preventDefault();e.target.closest('.tile').click()}return}
 if(id>=80&&phoneKey(e))return;
 if(e.ctrlKey||e.altKey||e.metaKey||e.repeat||e.target.closest('input'))return;
 if(e.key==='Escape'){if($('#chooser'))extra=0;refresh();return}
 if(e.key==='ArrowRight'||e.key==='ArrowLeft')advancePage(id+(e.key==='ArrowRight'?1:-1));
 if($('#chooser'))return;
 const key=e.key.toLowerCase();
 if(id===3||id===6){
   const j=(id===3?'asdfg':'il,jk').indexOf(key);
   if(j!==-1){pick(strip()[j]);return}
   const a=(id===3?'hjkl;':'12345').indexOf(key);
   if(a!==-1&&choices(selected)[a]){report(choices(selected)[a],selected);return}
 }
 if(key==='s'&&id!==3)save();
 if(id===13){const k=e.key.toLowerCase(),j='qwert'.indexOf(k);
    if(/^[1-5]$/.test(k))pick(strip()[Number(k)-1]);
    if(j!==-1&&choices(selected)[j])report(choices(selected)[j],selected)
 }
});
function initialPage(){
 const n=Number(location.hash.slice(1));return Number.isInteger(n)&&n>0&&n<=ideas.length?n-1:120;
}
window.addEventListener("hashchange",()=>advancePage(initialPage(),false));
if(initialPage()>=80)map=0;
reset();advancePage(initialPage(),false);
