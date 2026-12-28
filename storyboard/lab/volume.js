'use strict';
// One isolated painter per full HUD. Gallery renders never install handlers.
const studies=new Map();
let studyActions=[],studyState={},pressure=0;
const pressureSamples=[[6,8],[11,2],[3,3],[2,12]];
function study(number,copy,paint){
  if(number<31||number>80||studies.has(number)||copy.length!==5)throw Error('Invalid study '+number);
  ideas[number-1]=copy;
  studies.set(number,paint);
}
function fullCompose(number,more,chips,live){
  const group=number<44?'theatre':number<57?'optics':number<70?'kinetic':'edition';
  const handlers=[],body=[],s=selected,row=strip(),calls=choices(s);
  const [allies,foes]=pressureSamples[pressure]||pressureSamples[0],lit=allies/(allies+foes);
  const nearby=allies+' ALLIES / '+foes+' FOES';
  const name=i=>sites[map][i],long=i=>full[map][i],tint=i=>color[owner[i]];
  const code=i=>owner[i]==='C'?'!':owner[i];
  const sigil=(i,size=28)=>sprite(i,size),icon=(a,size=24)=>sprite(verbs[a][0],size,true);
  const inks={Y:'#ffdc32',P:'#ff4c92',G:'#57efbb',B:'#68e9ff',V:'#d5a3ff'};
  const tone=a=>inks[verbs[a][1]];
  const esc=t=>String(t).replaceAll('&','&amp;').replaceAll('"','&quot;').replaceAll('<','&lt;');
  const raw=t=>{body.push(t)};
  function art(x,y,w,h,html='',cls='',style=''){
    raw('<div class="piece '+cls+'" style="'+xy(x,y,w,h)+style+'">'+html+'</div>');
  }
  function label(x,y,w,h,text,size=19,cls='',style=''){
    art(x,y,w,h,text,'caption '+cls,'font-size:'+size+'px;'+style);
  }
  function hero(x,y,size,cls='',style=''){
    const atlas=(map<2)===(team==='H')?'roster':'fighters';
    art(x,y,size,size,'','hero '+atlas+' '+cls,'--fpos:'+map%2*100+'% '+(map>1?100:0)+'%;'+style);
  }
  function koMark(x,y,w,h,cls='',style=''){
    art(x,y,w,h,'<small>K.O.</small><strong>×'+ko+'</strong>','frag '+(ko>=10?'hot ':'')+cls,style);
  }
  function gauge(x,y,w,h,cls='',style=''){
    let segments='';
    for(let k=0;k<10;k++)segments+='<i style="--level:'+(k<Math.round(lit*10)?'#50d6ff':'#ff447d')+';--step:'+k+'"></i>';
    art(x,y,w,h,segments,'gauge '+cls,'--lit:'+lit+';'+style);
  }
  function button(x,y,w,h,html,handler,cls='',tip='',style=''){
    const cmd=typeof handler==='function'?'study|'+(handlers.push(handler)-1):handler;
    const hint=tip?' title="'+esc(tip)+'" aria-label="'+esc(tip)+'"':'';
    raw('<button class="part '+cls+'" data-do="'+esc(cmd)+'"'+hint+' style="'+xy(x,y,w,h)+style+'">'+html+'</button>');
  }
  function site(i,x,y,w,h,cls='',o={}){
    const vertical=o.vertical?' upright':'',size=o.icon??28;
    const html=o.html??((size?sigil(i,size):'')+'<b>'+name(i)+'</b><small>'+code(i)+'</small>');
    const base={A:'#1653c0',H:'#bb1d41',N:'#504062',C:'#8a2985'}[owner[i]];
    const paint='--team:'+base+';--rim:'+tint(i)+';--focus:'+(i===s?'#ffdf34':tint(i))+';font-size:'+(o.size||17)+'px;';
    button(x,y,w,h,html,o.on??'pick|'+i,'node '+cls+vertical+(i===s?' chosen':''),o.tip??long(i)+' · '+stateText[owner[i]],paint+(o.style||''));
  }
  function act(a,x,y,w,h,cls='',o={}){
    const i=o.i??s,size=o.icon??23;
    const html=o.html??((size?icon(a,size):'')+'<b>'+a+'</b>');
    const ink=verbs[a][1]==='P'?'#260b23':'#1c0d2b';
    button(x,y,w,h,html,o.on??'act|'+i+'|'+a,'order '+cls+(o.vertical?' upright':''),o.tip??sentence(a,i),
      '--btn:'+tone(a)+';--inkbtn:'+ink+';font-size:'+(o.size||18)+'px;'+(o.style||''));
  }
  function orders(x,y,w,h,cls='',list=calls,vertical=false){
    const dx=vertical?0:w/list.length,dy=vertical?h/list.length:0,bw=vertical?w:dx-4;
    list.forEach((a,j)=>act(a,x+j*dx,y+j*dy,bw,vertical?dy-4:h,cls,{icon:bw<96?0:bw<120?19:26,size:bw<95?16:19}));
  }
  function aid(which,x,y,w,h,cls='',o={}){
    const heal=which==='heal';
    button(x,y,w,h,o.html??(heal?'✚':'✦'),o.on??which,'relief '+which+' '+cls,o.tip??(heal?'Heal me, please!':'Dispel, please!'),
      '--btn:'+(heal?'#58f4bc':'#8feaff')+';--inkbtn:#1c0d2b;font-size:'+(o.size||26)+'px;'+(o.style||''));
  }
  const api={s,row,idx:row.indexOf(s),calls,mem:live?studyState:{},nearby,place:name(s).toUpperCase(),title:maps[map],
    abbr:['WSG','AB','DS','AV'][map],target:long(s),origin:placed?'PICKED':'LOCAL',side:stateText[owner[s]],
    name,long,tint,code,sigil,icon,tone,raw,art,label,hero,koMark,gauge,button,site,act,orders,aid,
    select:i=>{change(i)},send:(a,i=s)=>{report(a,i);return true}};
  const {w,h}=studies.get(number)(api);
  if(live)studyActions=handlers;
  return '<div class="panel full v'+number+' '+group+'" style="--current:'+tint(s)+';width:'+w+'px;height:'+(h+(more||chips?43:0))+'px">'+body.join('')+
    '<div class="hudfoot" style="top:'+h+'px">'+more+chips+'</div></div>';
}
