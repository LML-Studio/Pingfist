// Reference desk. Never sends a command to the game.
const h=(label,body)=>`<section><h3>${label}</h3>${body}</section>`;
const line=html=>'<div class="line">'+html+'</div>';
const buttons=(a,items,value)=>line(items.map((t,i)=>bit(a,i,t,i===value)).join(''));
const help=s=>'<p class="explain">'+s+'</p>';
const tabs=(list)=>line(list.map(([id,str])=>bit('open',id,str,tab===id)).join(''));
const link=(n,href)=>/^https:\/\//.test(href)?`<a target="_blank" rel="noopener noreferrer" href="${esc(href)}">${esc(n)} ↗</a>`:'';
const topic=()=>names[m]+' • '+(mode?'Coin':'Atelier')+' • 13';
function noteView(){
 return help('Notes pour '+topic())+`<textarea id="memo" maxlength="10000" rows="5" aria-label="Notes" placeholder="Ce qui fonctionne, ce qu’il reste à essayer…">${esc(notes.notes[topic()])}</textarea>`+line(b('export',0,'Exporter la revue','go')+b('import',0,'Importer une copie'))+help('Sauvegarde locale dans ce navigateur. Exporte une copie avant de changer d’appareil ou de déplacer le fichier.')+Object.entries(notes.notes).filter(([k])=>k!==topic()).map(([k,t])=>h(esc(k),'<p class="pre">'+esc(t)+'</p>')).join('')
}
function setupView(){
 const point=selected===4&&m===2?0:selected;
 return h('Je joue',buttons('team',teams,side)+line(b('open','nearby','Nearby pressure · effectifs')))+
 (m===1||m===2?h('Contrôle des bases',targets[m].slice(0,m===1?5:4).map((n,i)=>`<div class="selector"><b>${esc(n)}</b><select aria-label="Contrôle de ${esc(n)}" data-base="${i}">${stateNames.map((v,j)=>`<option value="${j}" ${j===controls[m][i]?'selected':''}>${v}</option>`).join('')}</select></div>`).join('')+help('Un point contesté ouvre les quatre commandes. À l’ennemi, seule l’attaque est proposée.')):m===0?h('Porteurs',b('open','flags','Situation des drapeaux','go')):h('Vallée',b('open','sites','Choisir un objectif','go')))+h('Canal fictif',buttons('rights',['Chat du BG','Alerte centrale','Repli chat','Bloqué'],role)+help('Un seul canal par geste. Deux messages en cinq secondes pour les quatre cartes réunies. Heal et Dispel passent uniquement par Dire. Le mode Bloqué simule l’indisponibilité de tous les canaux. Le routage est à vérifier dans Forever.'))+line(b('close',0,'Retour au terrain','go')+b('open','intro','Préparation'))
}
function flagView(){
 const match=presets.findIndex(pair=>pair.every((v,i)=>flags[i]===v));
 return h('Drapeaux portés · simulation',buttons('situation',['Les deux','Our FC seul','EFC seul','Aucun','Inconnu'],match))+
 [0,1].map(i=>{
  const r=reports[i],name=i?'Our FC · notre porteur':'EFC · porteur adverse';
  const field='<div class="selector"><strong>'+(i?'Leur drapeau':'Notre drapeau')+'</strong><select aria-label="'+name+'" data-flag="'+i+'">'+flagStates.map((k,j)=>'<option value="'+j+'" '+(j===flags[i]?'selected':'')+'>'+k+'</option>').join('')+'</select></div>';
  const last=canReport(i)?r?(r.moving?'En route vers ':'Dernier signalement · ')+spotName(r.i)+' · '+Math.floor((Date.now()-r.at)/1000)+' s au moment de l’ouverture.':'Aucune position signalée.':noCarrier(i)+' · clic bloqué.';
  return h(name,field+help(last)+line(b('aim',i,svg('target')+' Cibler '+carrierNames[i]+' sans annonce','',canTarget(i)?'Cibler '+carrierNames[i]+' sans annonce':noCarrier(i),canTarget(i)?'':'disabled')))
 }).join('')+
 h('Message sur la carte',buttons('direction',['Sur place','En route'],direction)+help('Clic gauche pour signaler l’EFC, clic droit pour soutenir notre FC. Au clavier, Entrée ou Maj + Entrée. Sur écran tactile, touche brièvement ou maintiens une demi-seconde puis relâche.')+
 help('ToT signifie Top of Tunnel, au-dessus de la galerie. Tunnel désigne son intérieur. La Horde reste au nord. Les deux feuilles sont des repères.')+
 help('Le scénario simule les porteurs. Le ciblage et la reconnaissance des reprises en combat restent à valider dans Forever.'))+line(b('close',0,'Retour au terrain','go'))
}
function bonusView(){
 const list=boosts[m],p=list[currentBoost]||list[0];
 return buttons('boost',list.map((o,i)=>o.n+' · '+clockText(o)),currentBoost)+h(esc(p.n),buttons('evidence',['Inconnu','Pris par moi','Estimation','Vu disponible'],p.state)+
 (m===1?line([8,9,10].map((n,i)=>bit('kind',n,move(n)+['Berserker','Régénération','Vitesse'][i],p.icon===n)).join('')):'')+
 (p.state===1||p.state===2?`<div class="selector"><label for="sec">Durée fictive en secondes</label><input id="sec" type="number" value="${p.sec}" min="1" max="600"></div>`+line(b('restart',0,'Lancer le décompte','go')):'')+
 help('Chaque relevé est indépendant. Le symbole ~ indique une estimation. Une fois le délai écoulé, le point revient à « ? » en attendant une observation.'))+line(b('close',0,'Voir sur la carte','go'))
}
function scoreView(){
 if(m===3)return h('Objectifs en cours',line(b('node',5,'Icewing · 1:42')+b('node',11,'Tower Point · 0:35'))+help('Temps fictifs affichés directement sur les deux positions. Pas de projection de score dans la vallée.'))+line(b('open','sites','Les 21 objectifs'))
 const ds=m===2;return h('Score affiché',`<div class="stat">${ds?'940 – 860':'1 430 – 1 290'}</div>`+help('Alliance et Horde · données de démonstration'))+h('Si le contrôle reste stable',buttons('flow',['Stable','En évolution','Inconnu'],forecast)+`<div class="stat">${forecast===2?'—':forecast===1?'Recalcul…':ds?'≈ 2 000 – 1 920 · 8:50':'≈ 2 000 – 1 752 · 3:00'}</div>`+help(forecast?'La projection est suspendue.':(ds?'Deux bases contre deux, sans dépôt futur.':'Trois bases contre deux.')+' Scénario indépendant des changements manuels de la carte. Rythmes et score à valider sur Forever.'))
}
function openerView(){
 return buttons('team',teams,side)+h('Appel d’ouverture',`<textarea id="opener" aria-label="Appel de départ" maxlength="200" rows="3">${esc(introText())}</textarea>`+line(b('begin',0,'Tester le départ · 8 s','go')+b('restore',0,'Phrase initiale'))+help('La fiche se retire au départ. Seul un clic sur la commande de la fiche produit un appel simulé.'))
}
function siteView(){
 return `<div class="find">${targets[m].map((t,i)=>b('node',i,mark(layout[m][i][2])+esc(t),selected===i?'on':'')).join('')}</div>`+help('Sélectionner un lieu ne produit aucun appel.')
}
function configView(){
 return tabs([['config','Affichage'],['arcade','Son & effets'],['options','Options'],['installed','AddOns']])+
 (tab==='arcade'?audioMenu():
 (tab==='options'?h('Échap → Options → AddOns',help('Pingfist · page native légère, simulée.')+line(b('showPanel',0,'Ouvrir le panneau','go')+b('recoverDemo',0,'Recentrer'))):tab==='installed'?
 h('Échap → AddOns',`<input type="search" aria-label="Recherche" placeholder="Rechercher…" id="search"><div id="item">${move(1)}<b>Ping<em>fist</em></b> <span id="itemState">Enabled</span></div><p id="miss" hidden>Aucun résultat</p><select id="stateDemo" aria-label="État"><option>Enabled</option><option>Disabled</option><option>Unavailable</option></select>`+help('Aperçu du titre. Un seul emblème de 20 px. Les états, les couleurs et la recherche native restent à confirmer.')) :
 h('En coin d’écran',`<label>Largeur <output>${scale} px</output><input type="range" id="size" min="304" max="480" step="2" value="${scale}"></label>
 <label>Opacité <output>${opacity} %</output><input type="range" id="alpha" min="60" max="100" value="${opacity}"></label>`+help('Fais glisser la poignée du panneau pour le déplacer. Le format s’ajuste si la fenêtre est étroite.')+line(b('showPanel',0,'Vue à l’échelle','go')+b('recoverDemo',0,'Recentrer')))+
 h('Accès',`<label><input type="checkbox" id="displayLauncher" ${visible?'checked':''}> Afficher le lanceur</label><label><input id="smb" type="checkbox" ${smb?'checked':''}> SMBHUD actif dans cette session</label>`+
 help('Lanceur déplacé par glissement, suspendu uniquement quand SMBHUD est actif. Les autres accès restent disponibles.')+
 `<div class="selector"><label for="binding">Raccourci de démonstration</label><select id="binding">${['','F6','F7','F8'].map(k=>`<option value="${k}" ${k===binding?'selected':''}>${k||'Aucun'}</option>`).join('')}</select></div>`+help('Le raccourci agit dans la vue à l’échelle. Commande proposée pour le jeu · /pingfist.'))+
 h('Son et effets',line(b('open','arcade',svg('sound')+' Mixage et animations','go'))+help('Règle les volumes, écoute les sons, teste les bonus ou la bulle de coup décisif.'))))
}
function bookView(){
 const v=book.maps[m];
 let nav=tabs([['book','Terrain'],['trail','Parcours'],['ideas','10 idées'],['docs','Sources']]);
 if(tab==='ideas')return nav+docs.ideas.map(([name,txt,d,s,u],i)=>h(esc(name),help(esc(txt)+' '+esc(d)) + line(choices.map((v,j)=>bit('vote',i+'-'+j,v,notes.votes[i]===j)).join(''))+link(s,docs.urls[u]))).join('');
 if(tab==='docs')return nav+h('Pour cette carte',v.refs.map(([t,s])=>link(t,s)).join(''))+docs.sources.map(r=>h(esc(r[0]),help(esc(r[1]))+link(r[2],docs.urls[r[3]]))).join('');
 if(tab==='trail')return nav+h('Tracés de principe',v.trace.map(([k,t],i)=>line(b('path',i,esc(k),'go'))+help(esc(t))).join('')+b('path',-1,'Sans tracé'))+help('Les traits indiquent les connexions. Les distances et les temps en jeu ne sont pas mesurés.');
 return nav+h(esc(v.title),help(esc(v.aspect))+'<img class="plan" alt="Schéma tactique de Pingfist" src="'+$('#ref'+m).src+'">'+help(esc(v.brief)))+h('Limites',help(esc(v.limit)))+h('Décisions de conception',v.revisions.map((p,i)=>help('<b>'+String(i+1).padStart(2,'0')+'</b> · '+esc(p))).reverse().join(''))
}
const styleLabels=['Couleurs','Cadre','Typographie','Lumière','Gestes'];
const styleNote=n=>'Interface '+String(n).padStart(2,'0')+' · '+styles.items[n-1][0];
const styleReport=()=>styles.items.map(([name,subject,,,,,,colors,material],i)=>({number:i+1,name,material,subject,colors,keep:styleLabels.filter((_,j)=>notes.parts[i+1]&(1<<j)),choice:['Favori','À creuser','Écarter'][notes.votes['u'+(i+1)]]||'Sans avis',note:notes.notes[styleNote(i+1)]||''}));
let duo=0;
function looksView(){
 function panel(n){
  const [t,,desc,,img,,[x,y,w,h]]=styles.items[n-1];
  return `<figure><div class="tester" style="aspect-ratio:${w}/${h};width:min(100%,${Math.round(300*w/h)}px)"><svg role="img" aria-label="${esc(t)}" viewBox="${x} ${y} ${w} ${h}"><image width="${sheets[img][0]}" height="${sheets[img][1]}" href="styles/${img}.png"/></svg>${styles.items[n-1][9].map(([t,x,y,w,h],i)=>b('demo',i,'','demo',t,'style="'+at(x,y)+';width:'+w+'%;height:'+h+'%"')).join('')}</div><figcaption>${n} · ${esc(t)}</figcaption>${help(esc(desc))}${line(['Favori','À creuser','Écarter'].map((t,i)=>bit('vote','u'+n+'-'+i,t,notes.votes['u'+n]===i)).join(''))}${line(styleLabels.map((t,i)=>bit('part',n+'-'+i,t,!!(notes.parts[n]&(1<<i)))).join(''))}<textarea data-stylenote="${n}" maxlength="10000" rows="2" aria-label="Note pour ${esc(t)}" placeholder="À retenir de ce panneau…">${esc(notes.notes[styleNote(n)])}</textarea></figure>`
 }
 return line(b('look',26,'26 · Contre-attaque','go')+b('compare',0,duo?'Fermer le duo':'Comparer avec le 26'))+
 `<div class="duo">${duo&&selectedStyle!==26?panel(26):''}${panel(selectedStyle)}</div>`+
 `<select id="lookSel" aria-label="Direction">${styles.items.map(([s],i)=>`<option value="${i+1}" ${i===selectedStyle-1?'selected':''}>${notes.votes['u'+(i+1)]===0?'★ ':''}${i+1} · ${esc(s)}</option>`).join('')}</select>`+
 line(styles.items.map(([n],i)=>bit('look',i+1,''+(i+1),i+1===selectedStyle,n)).join(''))
}

// All samples are fictional. Observation quality gates the entire display.
function nearbyView(){
 const {a,e,tier}=localBalance();
 const display=nearby.quality?'Effectifs non comparables':a+' alliés · '+e+' ennemis';
 return h('Autour de moi',help('Scénario de démonstration · rayon souhaité de 80 verges. La jauge suit ta position, même si ton appel vise un objectif éloigné.')+
 '<div class="compareLocal">'+nearbyBar()+'</div><div id="nearRead" aria-live="polite">'+display+'</div>'+
 buttons('sample',['Avantage','Égalité','Danger','Critique'],nearby.quality?-1:samples.findIndex(v=>v[0]===a&&v[1]===e))+
 '<div class="sliders">'+['Alliés, toi compris','Ennemis'].map((t,i)=>'<label>'+t+' <output>'+(i?e:a)+'</output><input type="range" min="'+(i?0:1)+'" max="40" step="1" id="'+(i?'foes':'friends')+'" value="'+(i?e:a)+'" '+(nearby.quality?'disabled':'')+'></label>').join('')+'</div>'+
 buttons('coverage',['Simulation','Partiel','Indisponible'],nearby.quality)+
 help('L’avantage est en vert, l’équilibre en jaune, le danger en orange. Au double d’ennemis, la barre rouge pulse doucement. Une observation incomplète reste grise. Aucun appel automatique.'))+
 h('Ce que Forever permet de tester',help('Les plaques visibles ne garantissent pas un décompte complet. Les distances en champ de bataille sont à vérifier. Le prototype ne lit aucune donnée du jeu.')+
 help('Heal et Dispel demandent de l’aide dans le canal Dire uniquement. Une bulle dépend des réglages des joueurs proches. Les deux demandes partagent la limite des appels tactiques.')+line(b('close',0,'Retour au terrain','go')))
}
function pressureInputs(){
 const bar=$('#sheet .compareLocal');if(!bar)return;
 bar.innerHTML=nearbyBar();bar.firstElementChild.disabled=true;bar.firstElementChild.removeAttribute('title');
}
const texts={names:'Pingfist · Identité',arcade:'Son & effets',nearby:'Nearby pressure',notes:'Mes notes',setup:'Scénario',flags:'Porteurs',buffs:'Bonus',score:'Chrono',intro:'Départ',sites:'Objectifs',config:'Réglages',options:'Options',installed:'AddOns',book:'Carnet',trail:'Parcours',ideas:'Idées',docs:'Sources',looks:'Styles'};
const writers={names:brandView,arcade:configView,nearby:nearbyView,notes:noteView,setup:setupView,flags:flagView,buffs:bonusView,score:scoreView,intro:openerView,sites:siteView,config:configView,options:configView,installed:configView,book:bookView,trail:bookView,ideas:bookView,docs:bookView,looks:looksView};
function openSheet(k,keep=false){
 if(!sheet.open){endKo(true);stageFX.replaceChildren()}
 tab=k;const y=keep?sheet.scrollTop:0;if(k==='buffs'&&!boosts[m][currentBoost])currentBoost=0;
 sheet.className=k==='looks'?'folio':k==='names'?'nameLab':'';
 sheet.innerHTML=`<div class="crest">${face(m)}<div><small>${k==='names'?'PINGFIST · 36 PISTES ÉTUDIÉES':names[m]+' · SIMULATION'}</small><h2 id="sheetTitle">${texts[k]}</h2></div>${b('close',0,svg('close'),'','Fermer')}</div><article>${writers[k]()}</article>`;
 if(k==='nearby')pressureInputs();if(k==='names')brandScroll();if(!sheet.open)sheet.showModal();sheet.scrollTop=y
}
sheet.addEventListener('click',e=>{if(e.target===sheet&&e.offsetX<0)sheet.close()});
sheet.addEventListener('input',e=>{
 const v=e.target,id=v.id;
 if(id==='friends'||id==='foes'){
  nearby[id]=+v.value;v.parentElement.querySelector('output').textContent=v.value;
  pressureInputs();$('#nearRead').textContent=nearby.friends+' alliés · '+nearby.foes+' ennemis';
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
 case 'export':{const url=URL.createObjectURL(new Blob([JSON.stringify({...notes,identity:brandReport(),styles:styleReport(),choices:docs.ideas.map(([idea],i)=>({idea,choice:choices[notes.votes[i]]||'Sans avis'}))},null,2)],{type:'application/json'})),l=document.createElement('a');l.href=url;l.download='Pingfist-review.json';l.click();setTimeout(()=>URL.revokeObjectURL(url),5000);return}
 case 'import':$('#file').click();return;
 default:return
 }
 called=warn='';scene();openSheet(tab,true)
}
$('#file').addEventListener('change',async e=>{
 let f=e.target.files[0];if(!f)return;
 try{if(f.size>2000000)throw Error();const obj=JSON.parse(await f.text());if(!obj?.notes||!obj?.votes||!obj?.phrases)throw Error();const copy=sanitize(obj);if(confirm('Fusionner la copie ? Ses entrées remplaceront les doublons.')){for(const k of Object.keys(copy))Object.assign(notes[k],copy[k]);save();openSheet('notes')}}catch{alert('Format de revue non reconnu.')}finally{e.target.value=''}
});
function deep(){const k=location.hash.slice(1);let i=ids.indexOf(k.toUpperCase());if(i!==-1)setMap(i);if(k==='queue'&&!sheet.open)startQueue();if(k==='noms'||k==='names')openSheet('names');if(k==='styles')openSheet('looks');if(k==='relief')openSheet('book')}
window.addEventListener('hashchange',deep);
scene();deep();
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
