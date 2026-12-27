// Reference desk. Never sends a command to the game.
const h=(label,body)=>`<section><h3>${label}</h3>${body}</section>`;
const line=html=>'<div class="line">'+html+'</div>';
const buttons=(a,items,value)=>line(items.map((t,i)=>bit(a,i,t,i===value)).join(''));
const help=s=>'<p class="explain">'+s+'</p>';
const tabs=(list)=>line(list.map(([id,str])=>bit('open',id,str,tab===id)).join(''));
const link=(n,href)=>/^https:\/\//.test(href)?`<a target="_blank" rel="noopener noreferrer" href="${esc(href)}">${esc(n)} ↗</a>`:'';
const topic=()=>names[m]+' • '+(mode?'Game size':'Studio');
// The first review export used translated labels as keys. Keep the author's
// text verbatim and recognize those keys in saved and imported notebooks.
function migrateReview(copy) {
 const memo=copy.notes;
 for(const key of Object.keys(memo)){
   const study=key.match(/^Interface (\d\d) · /);
   let updated=key;
   if(study&&styles.items[+study[1]-1])updated=styleNote(+study[1]);
   else if(/^Identit. • /.test(key))updated=key.replace(/^Identit. • /,'Identity • ');
   else if(names.some(s=>key.startsWith(s+' • '))&&key.endsWith(' • 13')){
     updated=key.split(' • ')[0]+' • '+(key.includes(' • Coin • ')?'Game size':'Studio')
   }
   if(updated!==key&&!Object.hasOwn(memo,updated)){memo[updated]=memo[key];delete memo[key]}
 }
 return copy
}
function noteView(){
 return help('Notes for '+topic())+`<textarea id="memo" maxlength="10000" rows="5" aria-label="Notes" placeholder="What works? What still needs testing?">${esc(notes.notes[topic()])}</textarea>`+line(b('export',0,'Export review','go')+b('import',0,'Import a copy'))+help('Saved in this browser. Export a copy before moving the file or switching devices.')+Object.entries(notes.notes).filter(([k])=>k!==topic()).map(([k,t])=>h(esc(k),'<p class="pre">'+esc(t)+'</p>')).join('')
}
function setupView(){
 const point=selected===4&&m===2?0:selected;
 return h('My faction',buttons('team',teams,side)+line(b('open','nearby','Nearby pressure · set counts')))+
 (m===1||m===2?h('Base control',targets[m].slice(0,m===1?5:4).map((n,i)=>`<div class="selector"><b>${esc(n)}</b><select aria-label="Control of ${esc(n)}" data-base="${i}">${stateNames.map((v,j)=>`<option value="${j}" ${j===controls[m][i]?'selected':''}>${v}</option>`).join('')}</select></div>`).join('')+help('Contested bases offer four actions. Enemy bases offer Attack only.')):m===0?h('Carriers',b('open','flags','Flag status','go')):h('Valley',b('open','sites','Select an objective','go')))+h('Simulated channel',buttons('rights',['BG chat','Raid warning','Chat fallback','Blocked'],role)+help('One channel per action. All maps share two calls per five seconds. Heal and Dispel use Say only. Choose Blocked to simulate channel failure. Channel access still needs testing in Forever.'))+line(b('close',0,'Back to map','go')+b('open','intro','Preparation'))
}
function flagView(){
 const match=presets.findIndex(pair=>pair.every((v,i)=>flags[i]===v));
 return h('Flag carriers · simulation',buttons('situation',['Both','Our FC only','EFC only','None','Unknown'],match))+
 [0,1].map(i=>{
  const r=reports[i],name=i?'Our FC · allied carrier':'EFC · enemy carrier';
  const field='<div class="selector"><strong>'+(i?'Their flag':'Our flag')+'</strong><select aria-label="'+name+'" data-flag="'+i+'">'+flagStates.map((k,j)=>'<option value="'+j+'" '+(j===flags[i]?'selected':'')+'>'+k+'</option>').join('')+'</select></div>';
  const last=canAttempt(i)?r?(r.moving?'Heading to ':'Last report · ')+spotName(r.i)+' · '+Math.floor((Date.now()-r.at)/1000)+' s ago when opened.':flags[i]===3?'Unknown state. Repeat the same report within three seconds to confirm.':'No sightings yet.':noCarrier(i)+' · Click disabled.';
  return h(name,field+help(last)+line(b('aim',i,svg('target')+' Target '+carrierNames[i]+' without a call','',canTarget(i)?'Target '+carrierNames[i]+' without a call':noCarrier(i),canTarget(i)?'':'disabled')))
 }).join('')+
 h('Position report',buttons('direction',['At location','Moving'],direction)+help('Left-click to report the enemy carrier or right-click to support ours. Use Enter or Shift + Enter on a keyboard. On a touchscreen, tap or hold for half a second and release.')+
 help('ToT means Top of Tunnel. Use Tunnel for the passage itself. Horde stays north. Leaves mark restoration huts.')+
 help('Sightings expire after 30 seconds. These carrier states are simulated. Targeting and changes of carrier in combat still need testing in Forever.'))+line(b('close',0,'Back to map','go'))
}
function bonusView(){
 const list=boosts[m],p=list[currentBoost]||list[0];
 return buttons('boost',list.map((o,i)=>o.n+' · '+clockText(o)),currentBoost)+h(esc(p.n),buttons('evidence',['Unknown','I took it','Estimate','Seen ready'],p.state)+
 (m===1?line([8,9,10].map((n,i)=>bit('kind',n,move(n)+['Berserker','Restoration','Speed'][i],p.icon===n)).join('')):'')+
 (p.state===1||p.state===2?`<div class="selector"><label for="sec">Simulated seconds</label><input id="sec" type="number" value="${p.sec}" min="1" max="600"></div>`+line(b('restart',0,'Start timer','go')):'')+
 help('Each pickup has its own timer. A tilde (~) marks an estimate. Once the clock expires, the marker shows “?” until someone checks it again.'))+line(b('close',0,'Show on map','go'))
}
function scoreView(){
 if(m===3)return h('Active objectives',line(b('node',5,'Icewing · 1:42')+b('node',11,'Tower Point · 0:35'))+help('Both sites show sample timers. The valley has no projected score.'))+line(b('open','sites','All 21 objectives'))
 const ds=m===2;return h('Current score',`<div class="stat">${ds?'940 – 860':'1,430 – 1,290'}</div>`+help('Alliance and Horde · sample data'))+h('If control holds',buttons('flow',['Stable','Changing','Unknown'],forecast)+`<div class="stat">${forecast===2?'-':forecast===1?'Updating…':ds?'≈ 2,000 – 1,920 · 8:50':'≈ 2,000 – 1,752 · 3:00'}</div>`+help(forecast?'Forecast paused.':(ds?'Two bases each, assuming no further flag captures.':'Three bases to two.')+' This scenario runs independently of your base selections. Scoring rates and totals need verification in Forever.'))
}
function openerView(){
 return buttons('team',teams,side)+h('Opening call',`<textarea id="opener" aria-label="Opening call" maxlength="200" rows="3">${esc(introText())}</textarea>`+line(b('begin',0,'Test opening · 8 s','go')+b('restore',0,'Restore default'))+help('The opening card closes when the match starts. Only the call button sends a simulated message.'))
}
function siteView(){
 return `<div class="find">${targets[m].map((t,i)=>b('node',i,mark(layout[m][i][2])+esc(t),selected===i?'on':'')).join('')}</div>`+help('Selecting a location sends nothing.')
}
function configView(){
 return tabs([['config','Display'],['arcade','Sound & effects'],['options','Options'],['installed','AddOns']])+
 (tab==='arcade'?audioMenu():
 (tab==='options'?h('Esc → Options → AddOns',help('Pingfist · sample Blizzard settings page.')+line(b('showPanel',0,'Open panel','go')+b('recoverDemo',0,'Center'))):tab==='installed'?
 h('Esc → AddOns',`<input type="search" aria-label="Search" placeholder="Search…" id="search"><div id="item">${move(1)}<b>Ping<em>fist</em></b> <span id="itemState">Enabled</span></div><p id="miss" hidden>No matches</p><select id="stateDemo" aria-label="Status"><option>Enabled</option><option>Disabled</option><option>Unavailable</option></select>`+help('Title preview with one 20 px icon. Verify states, colors and search in the game.')) :
 h('Game size',`<label>Width <output>${scale} px</output><input type="range" id="size" min="304" max="480" step="2" value="${scale}"></label>
 <label>Opacity <output>${opacity} %</output><input type="range" id="alpha" min="60" max="100" value="${opacity}"></label>`+help('Unlock the layout and drag the portrait to move the panel. It scales down in narrow windows.')+line(b('showPanel',0,'Game size','go')+b('recoverDemo',0,'Center')))+
 h('Access',`<label><input type="checkbox" id="displayLauncher" ${visible?'checked':''}> Show launcher</label><label><input id="smb" type="checkbox" ${smb?'checked':''}> SMBHUD active this session</label>`+
 help('Drag to move the launcher. It disappears while SMBHUD is active. Other ways to open Pingfist remain available.')+
 `<div class="selector"><label for="binding">Demo shortcut</label><select id="binding">${['','F6','F7','F8'].map(k=>`<option value="${k}" ${k===binding?'selected':''}>${k||'None'}</option>`).join('')}</select></div>`+help('The shortcut works in Game size. In the game, type /pingfist.'))+
 h('Sound and effects',line(b('open','arcade',svg('sound')+' Mixer and animation','go'))+help('Adjust volume, listen to cues, or try a pickup and portrait reaction.'))))
}
function bookView(){
 const v=book.maps[m];
 let nav=tabs([['book','Terrain'],['trail','Routes'],['ideas','10 ideas'],['docs','Sources']]);
 if(tab==='ideas')return nav+h('Thirty ways to call', '<a href="playbook/index.html" target="_blank" rel="noopener">Open the interactive playbook ↗</a>')+docs.ideas.map(([name,txt,d,s,u],i)=>h(esc(name),help(esc(txt)+' '+esc(d)) + line(choices.map((v,j)=>bit('vote',i+'-'+j,v,notes.votes[i]===j)).join(''))+link(s,docs.urls[u]))).join('');
 if(tab==='docs')return nav+h('This map',v.refs.map(([t,s])=>link(t,s)).join(''))+docs.sources.map(r=>h(esc(r[0]),help(esc(r[1]))+link(r[2],docs.urls[r[3]]))).join('');
 if(tab==='trail')return nav+h('Route overlays',v.trace.map(([k,t],i)=>line(b('path',i,esc(k),'go'))+help(esc(t))).join('')+b('path',-1,'Hide routes'))+help('Lines show connections. They do not measure distance or travel time.');
 return nav+h(esc(v.title),help(esc(v.aspect))+help(esc(v.intro))+'<img class="plan" alt="Pingfist tactical diagram" src="'+$('#ref'+m).src+'">'+help(esc(v.brief)))+h('Limitations',help(esc(v.limit)))+h('Next review',help(esc(v.next)))+h('Art direction',help(esc(book.rules)))+h('Design decisions',v.revisions.map((p,i)=>help('<b>'+String(i+1).padStart(2,'0')+'</b> · '+esc(p))).reverse().join(''))
}
const styleLabels=['Colors','Frame','Type','Light','Controls'];
const styleNote=n=>'Interface '+String(n).padStart(2,'0')+' · '+styles.items[n-1][0];
migrateReview(notes);
const styleReport=()=>styles.items.map(([name,subject,,,,,,colors,material],i)=>({number:i+1,name,material,subject,colors,keep:styleLabels.filter((_,j)=>notes.parts[i+1]&(1<<j)),choice:['Favorite','Explore','Pass'][notes.votes['u'+(i+1)]]||'Undecided',note:notes.notes[styleNote(i+1)]||''}));
let duo=0;
function looksView(){
 function panel(n){
  const [t,,desc,,img,,[x,y,w,h]]=styles.items[n-1];
  return `<figure><div class="tester" style="aspect-ratio:${w}/${h};width:min(100%,${Math.round(300*w/h)}px)"><svg role="img" aria-label="${esc(t)}" viewBox="${x} ${y} ${w} ${h}"><image width="${sheets[img][0]}" height="${sheets[img][1]}" href="styles/${img}.png"/></svg>${styles.items[n-1][9].map(([t,x,y,w,h],i)=>b('demo',i,'','demo',t,'style="'+at(x,y)+';width:'+w+'%;height:'+h+'%"')).join('')}</div><figcaption>${n} · ${esc(t)}</figcaption>${help(esc(desc))}${line(['Favorite','Explore','Pass'].map((t,i)=>bit('vote','u'+n+'-'+i,t,notes.votes['u'+n]===i)).join(''))}${line(styleLabels.map((t,i)=>bit('part',n+'-'+i,t,!!(notes.parts[n]&(1<<i)))).join(''))}<textarea data-stylenote="${n}" maxlength="10000" rows="2" aria-label="Notes for ${esc(t)}" placeholder="What should we keep from this panel?">${esc(notes.notes[styleNote(n)])}</textarea></figure>`
 }
 return line(b('look',26,'26 · Counterattack','go')+b('compare',0,duo?'End comparison':'Compare with 26'))+
 `<div class="duo">${duo&&selectedStyle!==26?panel(26):''}${panel(selectedStyle)}</div>`+
 `<select id="lookSel" aria-label="Design direction">${styles.items.map(([s],i)=>`<option value="${i+1}" ${i===selectedStyle-1?'selected':''}>${notes.votes['u'+(i+1)]===0?'★ ':''}${i+1} · ${esc(s)}</option>`).join('')}</select>`+
 line(styles.items.map(([n],i)=>bit('look',i+1,''+(i+1),i+1===selectedStyle,n)).join(''))
}

// All samples are fictional. Observation quality gates the entire display.
function nearbyView(){
 const {a,e,tier}=localBalance();
 const display=nearby.quality?'Counts cannot be compared':a+' allies · '+e+' enemies';
 return h('Near me',help('Sample data. Our original target was 80 yards. This meter follows your position even when you call a distant objective.')+
 '<div class="compareLocal">'+nearbyBar()+'</div><div id="nearRead" aria-live="polite">'+display+'</div>'+
 buttons('sample',['Ahead','Even','Danger','Critical'],nearby.quality?-1:samples.findIndex(v=>v[0]===a&&v[1]===e))+
 '<div class="sliders">'+['Allies, including you','Enemies'].map((t,i)=>'<label>'+t+' <output>'+(i?e:a)+'</output><input type="range" min="'+(i?0:1)+'" max="40" step="1" id="'+(i?'foes':'friends')+'" value="'+(i?e:a)+'" '+(nearby.quality?'disabled':'')+'></label>').join('')+'</div>'+
 buttons('coverage',['Simulation','Partial','Unavailable'],nearby.quality)+
 help('Green means the odds favor your side. Yellow is even. Orange warns of danger. Red pulses when enemies outnumber allies two to one. Partial readings stay gray. The meter never sends a call.'))+
 h('What to test in Forever',help('Enemy nameplates can miss players. Check the actual range on a battleground. The browser has no game data.')+
 help('Heal and Dispel use Say only. Nearby players see speech bubbles if their settings allow it. Both actions share the tactical call limit.')+line(b('close',0,'Back to map','go')))
}
function pressureInputs(){
 const bar=$('#sheet .compareLocal');if(!bar)return;
 bar.innerHTML=nearbyBar();bar.firstElementChild.disabled=true;bar.firstElementChild.removeAttribute('title');
}
const texts={names:'Pingfist · Identity',arcade:'Sound & effects',nearby:'Nearby pressure',notes:'My notes',setup:'Scenario',flags:'Carriers',buffs:'Pickups',score:'Score',intro:'Opening',sites:'Objectives',config:'Settings',options:'Options',installed:'AddOns',book:'Fieldbook',trail:'Routes',ideas:'Ideas',docs:'Sources',looks:'Styles'};
const writers={names:brandView,arcade:configView,nearby:nearbyView,notes:noteView,setup:setupView,flags:flagView,buffs:bonusView,score:scoreView,intro:openerView,sites:siteView,config:configView,options:configView,installed:configView,book:bookView,trail:bookView,ideas:bookView,docs:bookView,looks:looksView};
function openSheet(k,keep=false){
 if(!sheet.open){endKo(true);stageFX.replaceChildren()}
 tab=k;const y=keep?sheet.scrollTop:0;if(k==='buffs'&&!boosts[m][currentBoost])currentBoost=0;
 sheet.className=k==='looks'?'folio':k==='names'?'nameLab':'';
 sheet.innerHTML=`<div class="crest">${face(m)}<div><small>${k==='names'?'PINGFIST · 36 NAME IDEAS':names[m]+' · SIMULATION'}</small><h2 id="sheetTitle">${texts[k]}</h2></div>${b('close',0,svg('close'),'','Close')}</div><article>${writers[k]()}</article>`;
 if(k==='nearby')pressureInputs();if(k==='names')brandScroll();if(!sheet.open)sheet.showModal();sheet.scrollTop=y
}
sheet.addEventListener('click',e=>{if(e.target===sheet&&e.offsetX<0)sheet.close()});
sheet.addEventListener('input',e=>{
 const v=e.target,id=v.id;
 if(id==='friends'||id==='foes'){
  nearby[id]=+v.value;v.parentElement.querySelector('output').textContent=v.value;
  pressureInputs();$('#nearRead').textContent=nearby.friends+' allies · '+nearby.foes+' enemies';
  all('[data-do=sample]').forEach((el,i)=>{const on=samples[i][0]===nearby.friends&&samples[i][1]===nearby.foes;el.classList.toggle('on',on);el.setAttribute('aria-pressed',String(on))});
  $('#rig .balance').outerHTML=nearbyBar();return
 }
 if(v.dataset.stylenote){const k=styleNote(+v.dataset.stylenote);if(v.value.trim())notes.notes[k]=v.value;else delete notes.notes[k];save()
 }else if(id==='volume'||id.startsWith('mix-')){
  if(id==='volume')volume=+v.value/100;else if(Object.hasOwn(mix,id.slice(4)))mix[id.slice(4)]=+v.value/100;
  v.parentElement.querySelector('output').textContent=v.value+' %';tuneAudio();save()
 }else if(id==='memo'){
  if(v.value.trim())notes.notes[topic()]=v.value;else delete notes.notes[topic()];save()
 }else if(id==='opener'){notes.phrases[m+'-'+side]=v.value;save()}
 else if(id==='search'){
  const ok='pingfist'.includes(v.value.toLowerCase().trim());$('#item').hidden=!ok;$('#miss').hidden=ok
 }else if(id==='size'||id==='alpha'){
  if(id==='size')scale=+v.value;else opacity=+v.value;v.parentElement.querySelector('output').textContent=v.value+(id==='size'?' px':' %');save();if(mode)scene()
 }
});
sheet.addEventListener('change',e=>{
 if(!m&&e.target.hasAttribute('data-flag')){
  const next=flags.slice(),k=+e.target.dataset.flag;next[k]=+e.target.value;
  changeFlags(next);called=warn='';scene();openSheet('flags',true);
  $('#sheet [data-flag="'+k+'"]')?.focus({preventScroll:true});return
 }
 const el=e.target;
 if(el.dataset.base!==undefined){controls[m][+el.dataset.base]=+el.value;called=warn='';scene();return}
 switch(el.id){
 case 'sound':soundSwitch(el.checked);return;
 case 'koDuration':if([0,3,4,5].includes(+el.value))koDuration=+el.value;break;
 case 'bubbles':bubbles=el.checked;break;
 case 'arcade':arcadeOn=el.checked;break;
 case 'ambient':ambient=el.checked;break;
 case 'quiet':mutedMotion=el.checked;break;
 case 'smb':smb=el.checked;break;
 case 'displayLauncher':visible=el.checked;break;
 case 'binding':binding=el.value;break;
 case 'stateDemo':$('#itemState').textContent=el.value;$('#item').className=el.value;return;
 case 'lookSel':selectedStyle=+el.value;openSheet(tab);return;
 default:return
 }
 save();scene();play('Tap')
});
function toolEvent(a,v,source){
 const i=Number(v),p=boosts[m]?.[currentBoost];
 switch(a){
 case 'brand':brandAct(v,source);return;
 case 'close':sheet.close();return;
 case 'sample':nearby={friends:samples[i][0],foes:samples[i][1],quality:0};break;
 case 'coverage':nearby.quality=i;break;
 case 'team':if(side!==i){qResetClock();endKo(true);side=i;reports=[null,null];if(!m)selected=-1}break;
 case 'rights':role=i;break;
 case 'flow':forecast=i;break;
 case 'situation':if(!m&&presets[i])changeFlags(presets[i]);break;
 case 'direction':direction=i;break;
 case 'evidence':p.state=i;p.until=0;break;
 case 'kind':p.icon=i;if(!p.state)p.state=3;break;
 case 'restart':if(!$('#sec').reportValidity())return;p.sec=limit(+$('#sec').value,1,600,30);p.until=Date.now()+p.sec*1000;sheet.close();scene();return;
 case 'begin':if(!introText().trim()){$('#opener').focus();return}qResetClock();prepare=Date.now()+8000;active=true;called=warn='';sheet.close();scene();return;
 case 'restore':delete notes.phrases[m+'-'+side];save();break;
 case 'showPanel':case 'recoverDemo':sheet.close();mode=true;if(a==='recoverDemo'){offX=.97;offY=.38;save()}adjust(true);return;
 case 'listen':previewCue(v);return;
 case 'vote':{const [k,n]=v.split('-');if(notes.votes[k]===+n)delete notes.votes[k];else notes.votes[k]=+n;save();openSheet(tab,true);return}
 case 'part':{const [k,n]=v.split('-');notes.parts[k]=(notes.parts[k]||0)^(1<<+n);save();openSheet(tab,true);return}
 case 'look':selectedStyle=i;openSheet(tab);return;
 case 'demo':{const f=source.closest('figure');f.querySelectorAll('.demo').forEach(el=>el.classList.remove('touched'));source.classList.add('touched');f.querySelector('figcaption').dataset.demo=' · '+source.title;return}
 case 'compare':duo=1-duo;openSheet(tab);return;
 case 'export':{const url=URL.createObjectURL(new Blob([JSON.stringify({...notes,identity:brandReport(),styles:styleReport(),choices:docs.ideas.map(([idea],i)=>({idea,choice:choices[notes.votes[i]]||'Undecided'}))},null,2)],{type:'application/json'})),l=document.createElement('a');l.href=url;l.download='Pingfist-review.json';l.click();setTimeout(()=>URL.revokeObjectURL(url),5000);return}
 case 'import':$('#file').click();return;
 default:return
 }
 called=warn='';scene();openSheet(tab,true)
}
$('#file').addEventListener('change',async e=>{
 let f=e.target.files[0];if(!f)return;
 try{if(f.size>2000000)throw Error();const obj=JSON.parse(await f.text());if(!obj?.notes||!obj?.votes||!obj?.phrases)throw Error();const copy=migrateReview(sanitize(obj));if(confirm('Import review? Matching entries will be replaced.')){for(const k of Object.keys(copy))Object.assign(notes[k],copy[k]);save();scene();openSheet('notes')}}catch{alert('Unrecognized review file.')}finally{e.target.value=''}
});
function deep(){const k=location.hash.slice(1);let i=ids.indexOf(k.toUpperCase());if(i!==-1)setMap(i);if(k==='queue'&&!sheet.open)startQueue();if(k==='noms'||k==='names')openSheet('names');if(k==='styles')openSheet('looks');if(k==='relief')openSheet('book')}

// Keep the original sheets intact. Select an appropriate texture resolution
// for each sprite group so the ink survives subpixel rendering at HUD scale.
async function sampleSheet(name,dimensions) {
 const root=document.documentElement;
 const selector={sites:'.site',roster:'.altFace',faces:'.face',moves:'.move',ridges:'.ridge'}[name];
 const src=Array.from(document.styleSheets[0].cssRules).find(rule=>rule.selectorText===selector).style.backgroundImage;
 if(name==='moves'||name==='sites')root.style.setProperty('--print-'+name,src);
 const img=new Image();
 img.src=src.slice(4,-1).replace(/^["']|["']$/g,'');
 await img.decode();
 for(const [size,w] of Object.entries(dimensions)){
  const width=Math.min(img.naturalWidth,w*Math.ceil(Math.min(3,devicePixelRatio||1)));
  const c=document.createElement('canvas');
  c.width=width;c.height=Math.round(width*img.naturalHeight/img.naturalWidth);
  const g=c.getContext('2d');g.imageSmoothingQuality='high';g.drawImage(img,0,0,c.width,c.height);
  const data=await new Promise(r=>c.toBlob(r));
  if(!data)return;
  const texture=new Image();texture.src=URL.createObjectURL(data);await texture.decode();
  root.style.setProperty('--'+size+'-'+name,'url('+texture.src+')')
 }
 root.dataset[name]="";
}
Promise.allSettled([sampleSheet('roster',{small:156,large:524}),sampleSheet('faces',{small:156,large:524}),sampleSheet('ridges',{small:415}),sampleSheet('sites',{small:525}),sampleSheet('moves',{small:192,large:432})]);
