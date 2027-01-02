const musicGlyph=(()=>{
 const shapes={
  help:'<circle cx="12" cy="12" r="9.5"/><path d="M9 9a3 3 0 1 1 4 2.8c-.9.4-1 .9-1 1.7M12 17v.1"/>',
  play:'<path fill="currentColor" d="M6 4v16l14-8Z"/>',
  pause:'<path d="M8 5v14m8-14v14" stroke-width="4"/>',
  stop:'<rect x="6" y="6" width="12" height="12" rx="1.5" fill="currentColor"/>',
  previous:'<path fill="currentColor" stroke-width="3" d="M4 4v16m15 0V4L7 12Z"/>',
  next:'<path fill="currentColor" stroke-width="3" d="M20 4v16M5 4v16l12-8Z"/>',
  power:'<path stroke-width="2.75" d="M12 2v9m5.5-6a9 9 0 1 1-11 0"/>',
  add:'<circle cx="12" cy="12" r="9.5"/><path d="M12 8v8m-4-4h8"/>',
  queue:'<path d="M3 5h18M3 12h9M3 19h9m5-8v9l5-4.5Z"/>',
  dungeon:'<path d="M3 21V11a9 9 0 1 1 18 0v10ZM8 21V11a4 4 0 1 1 8 0v10M12 2v5m-9 4h5m8 0h5M6 5l3 3m9-3-3 3"/>',
  battle:'<path d="M4 3l4 1 11 12-3 3L4 7ZM20 3l-4 1-3 3m6 0-3 3M7 13l-3 3 3 3 3-3m4 5 7-7M3 14l7 7m8-3 3 3m-15-3-3 3"/>'
 };
 return (key,size=24)=>shapes[key]?'<svg width="'+size+'" height="'+size+'" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none" aria-hidden="true">'+shapes[key]+'</svg>':symbol(key,size);
})();

// The view owns navigation and focus. Playback belongs to the tab, even with the phone docked.
function musicView(){
 const player=musicPlayer,{tracks}=player;
 const root=document.createElement('section');
 root.className='sfMusic';
 root.setAttribute('aria-label','SpotiFight demo');
 const find=selector=>root.querySelector(selector);
 const get=key=>find('[data-sf="'+key+'"]');
 const time=seconds=>{
  const s=Math.max(0,Math.round(seconds));
  return Math.floor(s/60)+':'+String(s%60).padStart(2,'0');
 };
 const icon=musicGlyph;
 const control=(key,label)=>'<button data-sf="'+key+'" title="'+label+'" aria-label="'+label+'">'+icon(key)+'</button>';
 const kinds={
  Boss:{label:'Boss',icon:'battle',caption:'In combat',id:'Battle',bars:[9,22,14,27,9,21,15,10,16]},
  Dungeon:{label:'Dungeon',icon:'dungeon',caption:'In an instance',id:'Dungeon',bars:[6,11,19,12,7,15,23,19,9]},
  OpenWorld:{label:'Open World',icon:'moon',caption:'Out of combat',id:'Chill',bars:[6,12,20,25,18,10,6,12,7]},
  Fanfare:{label:'Fanfare',icon:'regalia',caption:'After combat',id:'Fanfare',bars:[5,8,12,17,23,28,19,13,7]}
 };
 const glyph=kind=>'<i class="sfGlyph" data-kind="'+kinds[kind].id+'">'+icon(kinds[kind].icon,26)+'</i>';
 const bars='<i class="sfBars" aria-hidden="true"><i></i><i></i><i></i><i></i><i></i></i>';
 const labels={home:'Tracks',artists:'Artists',albums:'Albums',queue:'Queue',artist:'Artist',album:'Album',settings:'Settings',help:'Help',player:'Player'};
 const library=['home','artists','albums','queue'];
 const artists=[...new Set(tracks.map(t=>t.artist))];
 const albums=tracks.filter((t,i)=>tracks.findIndex(other=>other.album===t.album&&other.artist===t.artist)===i);
 const history=[];
 let view='home',item=0,queueKey,controlsKey;

 function trackRow(index,position){
  const t=tracks[index],queued=position!==undefined,kind=view==='category'?item:player.trackKind(index);
  return '<div class="sfRow"><button '+(queued?'data-sf-queued="'+position+'"':'data-sf-track="'+index+'"')+
   ' aria-label="Play '+esc(t.title)+'">'+(queued?'<i class="sfNumber">'+(position+1)+'</i>':glyph(kind))+
   '<span><b>'+esc(t.title)+'</b><small>'+kinds[kind].label+'</small></span><time>'+time(t.duration)+'</time></button>'+
   (queued?'<button data-sf-remove="'+position+'" aria-label="Remove '+esc(t.title)+' from queue" title="Remove">'+icon('cross'):
    '<button data-sf-add="'+index+'" aria-label="Add '+esc(t.title)+' to queue" title="Add to queue">'+icon('add'))+'</button></div>';
 }
 function collection(kind,index,name,detail){
  return '<button class="sfCollection" data-sf-'+kind+'="'+index+'"><span><b>'+esc(name)+'</b><small>'+esc(detail)+'</small></span>'+symbol('next',22)+'</button>';
 }
 function albumRow(album,i){
  const songs=tracks.filter(t=>t.album===album.album&&t.artist===album.artist);
  const length=time(songs.reduce((total,t)=>total+t.duration,0));
  const info=songs.length+(songs.length===1?' track':' tracks')+' · '+length;
  return collection('album',i,album.album,view==='artist'?info:album.artist);
 }
 function mixGrid(){
  return '<div class="sfMixGrid">'+Object.entries(kinds).map(([key,mix])=>
   '<button data-sf-category="'+key+'" data-kind="'+mix.id+'">'+
   '<i aria-hidden="true">'+mix.bars.map(h=>'<i style="height:'+h+'px"></i>').join('')+'</i>'+
   '<b>'+mix.label+'</b><small>'+mix.caption+'</small><small class="sfTracks">1 track</small></button>'
  ).join('')+'</div>';
 }
 function browse(){
  if(view==='category')return '<p>'+kinds[item].caption+'</p>'+trackRow(player.trackIndex(item))+
   (item==='Dungeon'?'<p>Dungeon shares Rested XP with Open World until you import dungeon tracks in Forever.</p>':'')+
   '<button data-sf="mixes">'+symbol('tone')+'Mix settings<b></b>'+symbol('next',18)+'</button>';
  if(view==='artists')return artists.map((artist,i)=>{
   const n=albums.filter(t=>t.artist===artist).length;
   return collection('artist',i,artist,n+(n===1?' album':' albums'));
  }).join('');
  if(view==='albums')return albums.map(albumRow).join('');
  if(view==='artist')return '<h3>'+esc(artists[item])+'</h3>'+
   albums.map((album,i)=>album.artist===artists[item]?albumRow(album,i):'').join('')+
   tracks.map((t,i)=>t.artist===artists[item]?trackRow(i):'').join('');
  const album=albums[item];
  const title=view==='album'?'<h3>'+esc(album.album)+'</h3><p>'+esc(album.artist)+'</p>':mixGrid()+albumRow(album,item);
  return title+tracks.map((track,i)=>view==='home'||(track.artist===album.artist&&track.album===album.album)?trackRow(i):'').join('');
 }
 const automatic='<button data-sf="auto" aria-label="Automatic music">Automatic music<span></span></button>';
 function settingsPage(){
  return '<label class="sfLevel">Demo volume <b></b><input type="range" min="0" max="100" step="5" data-sf="volume" aria-label="Demo volume"></label>'+
   '<p>The side keys and this slider change only this tab. In Forever, the side keys adjust WoW’s shared Music volume.</p>'+
   automatic+
   '<p class="sfAutoHint"></p>'+
   Object.entries(kinds).map(([key,mix])=>'<button data-sf="mix" data-kind="'+mix.id+'" data-mix="'+key+'">'+icon(mix.icon,22)+'<b>'+mix.label+'</b><small>'+mix.caption+'</small><span></span></button>').join('')+
   '<div class="sfScene"><button data-sf="login" title="Restart the current mix with Automatic music on">'+symbol('restart',18)+'Simulate login</button></div>'+
   '<div class="sfScene"><button data-sf="dungeon">In a dungeon<span></span></button>'+
   '<button data-sf="combat">Simulate combat<span></span></button></div>'+
   '<p>End combat to hear one Fanfare, then the zone mix.</p>';
 }
 function helpPage(){
  return '<h3>Play a demo</h3><p>Turn on Automatic music in Library. Tap a track to play it or tap + to add it to the queue. Open the mini player to seek. Music continues when you close the phone.</p>'+
   '<h3>Stop or switch off</h3><p>Stop keeps music silent. Play resumes the current mix. Tap Next or Play queue to hear queued tracks first. Power turns Automatic music off. Your mix choices stay in this tab.</p>'+
   '<h3>Follow the fight</h3><p>In Settings, try In a dungeon, then Simulate combat. Boss takes over. End the fight to hear one Fanfare before Dungeon or Open World returns. A new fight cuts the celebration short.</p>'+
   '<h3>Audio in Forever</h3><p>SpotiFight replaces the game score by default. Turn on Mix with WoW in Audio to hear both. Confirming a volume change affects the shared Music channel.</p>'+
   '<h3>Import music in Forever</h3><p>Close WoW. In SpotiFight Studio, drop your WAV, MP3, Ogg or MIDI files into Battle (Boss), Dungeon, Chill (Open World) or Fanfare. Double-click Import in that folder, choose _forever_, confirm and relaunch WoW. The demo only plays the three bundled tracks.</p>';
 }
 const transport='<div class="sfTransport">'+control('previous','Previous')+control('play','Play')+control('next','Next')+control('power','Turn on SpotiFight')+'</div>';
 function fullPlayer(){
  return '<div class="sfFull">'+bars+'<small class="sfState"></small><h3 class="sfTitle"></h3>'+
   '<div class="sfArtist"><button data-sf-artist title="View artist"></button><span aria-hidden="true">·</span><button data-sf-album title="View album"></button></div>'+
   '<input type="range" step="0.1" min="0" data-sf="seek" aria-label="Seek">'+
   '<div class="sfTimes"><time></time><time></time></div>'+transport+
   '<button data-sf="queue">'+icon('queue')+'Queue <b class="sfCount"></b></button></div>';
 }
 function render(){
  root.dataset.view=view;
  const isLibrary=library.includes(view);
  const header=view==='home'?symbol('music',35):control('back','Back');
  const tabs=isLibrary?'<nav aria-label="Library">'+library.map(key=>'<button data-sf="'+key+'" aria-pressed="'+(view===key)+'">'+labels[key]+(key==='queue'?'<b class="sfCount"></b>':'')+'</button>').join('')+'</nav>':'';
  const content=view==='queue'?'<div class="sfQueue"></div>':view==='player'?fullPlayer():view==='help'?helpPage():view==='settings'?settingsPage():browse();
  const mini=view==='player'?'':'<footer><button data-sf="player" title="Open player">'+bars+'<b class="sfTitle"></b><small class="sfState"></small>'+symbol('next',18)+'</button><progress aria-label="Track progress"></progress>'+transport+'</footer>';
  root.innerHTML='<header>'+header+'<h2>'+(isLibrary?'Library':view==='category'?kinds[item].label:labels[view])+'</h2><small>Demo</small>'+
   (view==='help'?'':control('help','Help'))+(view==='settings'?'':control('settings','Settings'))+'</header>'+tabs+
   (isLibrary?automatic:'')+'<div class="sfBody">'+content+'</div><div class="sfError" role="status"></div>'+mini;
  queueKey=controlsKey=null;
  sync(player.state());
 }
 function syncQueue(queue){
  // A time update must not disturb focus or replace controls under a finger.
  const list=find('.sfQueue'),key=queue.join(',');
  if(!list||queueKey===key)return;
  queueKey=key;
  const focused=list.contains(document.activeElement)?document.activeElement.dataset:null;
  list.innerHTML=queue.length?'<div class="sfQueueHead"><button data-sf="play-queue">'+icon('play',16)+'Play queue</button><button data-sf="clear">Clear queue</button></div>'+
   queue.map(trackRow).join(''):'<div class="sfEmpty">'+icon('queue',44)+'<h3>Queue is empty</h3><p>Tap + beside a track to add it here.</p><button data-sf="home">Browse tracks</button></div>';
  if(focused){
   const action=focused.sfRemove!==undefined?'remove':'queued';
   const position=Number(focused.sfRemove??focused.sfQueued);
   const target=Number.isInteger(position)&&find('[data-sf-'+action+'="'+Math.min(position,queue.length-1)+'"]');
   (target||get(focused.sf)||get('play-queue')||get('home')).focus({preventScroll:true});
  }
 }
 function pressed(button,on){
  button.setAttribute('aria-pressed',String(on));
  button.querySelector('span').textContent=on?'On':'Off';
 }
 function sync(s){
  if(view==='player'){
   const seek=get('seek');
   seek.disabled=!s.playing&&!s.paused;
   seek.max=s.duration;
   seek.value=s.elapsed;
   seek.setAttribute('aria-valuetext',time(s.elapsed)+' of '+time(s.duration));
   find('.sfTimes time').textContent=time(s.elapsed);
   find('.sfTimes time:last-child').textContent=time(s.duration);
  }else{
   const progress=find('progress');
   progress.max=s.duration;
   progress.value=s.elapsed;
  }
  if(view==='queue')syncQueue(s.queue);
  const t=tracks[s.index],active=s.loading||s.playing;
  const status=!s.auto?'Music off':s.loading?'Loading':s.playing?'Playing':s.paused?'Paused':s.suspended?'Stopped':s.waiting?'Waiting':'Ready';
  const signature=[s.index,s.kind,s.manual,status,s.volume,s.combat,s.dungeon,...Object.values(s.mixes),s.queue.length,s.error].join('|');
  if(signature===controlsKey)return;
  controlsKey=signature;
  const action=active||s.waiting?'Stop':'Play';
  const needsTrack=s.auto&&!active&&!s.paused&&!Object.values(s.mixes).some(Boolean);
  root.dataset.playing=String(s.playing);
  const power=s.auto?'Turn off SpotiFight':'Turn on SpotiFight';
  get('power').title=power;
  get('power').setAttribute('aria-label',power);
  get('power').setAttribute('aria-pressed',String(s.auto));
  get('previous').disabled=!s.auto||s.suspended||needsTrack;
  get('next').disabled=!s.auto||s.suspended||(needsTrack&&!s.queue.length);
  get('play').disabled=!s.auto||needsTrack;
  if(get('play').title!==action){
   get('play').title=action;
   get('play').setAttribute('aria-label',action);
   get('play').innerHTML=icon(action.toLowerCase());
  }
  find('.sfError').textContent=s.error;
  const idleTitle=!s.auto?'Music off':s.suspended?'Playback stopped':s.waiting?'Automatic music':'Choose a track';
  find('.sfTitle').textContent=view==='player'||active||s.paused?t.title:idleTitle;
  find('.sfState').textContent=!s.auto?'Tap power to start':needsTrack?(s.queue.length?'Use Play queue':'Select a song or mix'):s.waiting?'Waiting for a mix':s.suspended?'Press Play to resume':
   (s.volume===0?'Muted':status)+' · '+kinds[s.kind].label;
  const count=find('.sfCount');
  if(count)count.textContent=s.queue.length||'';
  const mixes=get('mixes');
  if(mixes)mixes.querySelector('b').textContent=s.mixes[item]?'On':'Off';
  if(get('auto'))pressed(get('auto'),s.auto);
  for(const button of root.querySelectorAll('[data-sf-category]')){
   button.classList.toggle('sfCurrent',active&&!s.manual&&button.dataset.sfCategory===s.kind);
  }
  if(view==='player'){
   const artist=find('[data-sf-artist]'),album=find('[data-sf-album]');
   artist.textContent=t.artist;
   artist.dataset.sfArtist=artists.indexOf(t.artist);
   album.textContent=t.album;
   album.dataset.sfAlbum=albums.findIndex(a=>a.artist===t.artist&&a.album===t.album);
  }else get('player').setAttribute('aria-label','Open player, '+t.title+', '+status);
  if(view==='settings'){
   find('.sfLevel b').textContent=s.volume+'%';
   get('volume').value=s.volume;
   pressed(get('combat'),s.combat);
   pressed(get('dungeon'),s.dungeon);
   for(const button of root.querySelectorAll('[data-sf=mix]'))pressed(button,s.mixes[button.dataset.mix]);
   find('.sfAutoHint').textContent=!s.auto?'Turn on music to play a track or follow combat.':s.suspended||s.paused?'Press Play to resume music and combat changes.':'Turning on a mix starts it when its phase is active.';
  }
  for(const button of root.querySelectorAll('[data-sf-track]')){
   button.classList.toggle('sfCurrent',active&&Number(button.dataset.sfTrack)===s.index);
  }
 }
 function navigate(next,index,trigger){
  if(view===next&&item===index)return;
  const scroll=find('.sfBody').scrollTop;
  // A new song may be playing on return. Restore the same control, even if its destination changed.
  const focus=trigger.dataset.sf?'[data-sf="'+trigger.dataset.sf+'"]':
   view==='player'?'[data-sf-'+next+']':'[data-sf-'+next+'="'+index+'"]';
  // Player links open a new detail over the player, including an album already below it.
  const found=next==='artist'||next==='album'?-1:history.findIndex(entry=>entry.view===next&&entry.item===index);
  if(found>=0)history.length=found;
  else history.push({view,item,scroll,focus});
  view=next;item=index;render();
  (get('back')||get('home')).focus({preventScroll:true});
 }
 root.back=()=>{
  if(!history.length)return false;
  const last=history.pop();
  view=last.view;item=last.item;render();
  find('.sfBody').scrollTop=last.scroll;
  (find(last.focus)||get('back')||get('home')).focus({preventScroll:true});
  return true;
 };
 root.onclick=event=>{
  const button=event.target.closest('button');
  if(!button||!root.contains(button)||!root.isConnected)return;
  const d=button.dataset,key=d.sf;
  if(key==='back')return root.back();
  if(d.sfCategory!==undefined)return navigate('category',d.sfCategory,button);
  if(key==='mixes')return navigate('settings',0,button);
  if(library.includes(key)||['settings','help','player'].includes(key))return navigate(key,0,button);
  if(d.sfAlbum!==undefined)return navigate('album',Number(d.sfAlbum),button);
  if(d.sfArtist!==undefined)return navigate('artist',Number(d.sfArtist),button);
  if(d.sfAdd!==undefined)return toast(player.enqueue(Number(d.sfAdd))?'Added to queue':'Queue full');
  if(d.sfRemove!==undefined)return player.remove(Number(d.sfRemove));
  if(key==='clear')return player.clearQueue();
  if(!event.isTrusted)return;
  const state=player.state();
  if(key==='auto'||key==='power')return player.setAuto(!state.auto);
  if(key==='login'){
   if(state.auto)player.login();
   else toast('Automatic music is off. Login stays silent.');
   return;
  }
  if(!state.auto&&(d.sfTrack!==undefined||d.sfQueued!==undefined||key==='play-queue'))return toast('Turn on music to play a track.');
  if(d.sfTrack!==undefined)return player.play(Number(d.sfTrack),view==='category'?item:undefined);
  if(d.sfQueued!==undefined)return player.playQueued(Number(d.sfQueued));
  if(key==='play-queue')return player.playQueued(0);
  if(key==='play')return player.toggle();
  if(key==='next')return player.next();
  if(key==='previous')return player.previous();
  if(key==='mix')player.setMix(d.mix,!state.mixes[d.mix]);
  if(key==='combat')player.setCombat(!state.combat);
  if(key==='dungeon')player.setDungeon(!state.dungeon);
 };
 root.oninput=event=>{
  const input=event.target;
  if(input.dataset.sf==='volume')player.setVolume(input.valueAsNumber);
  if(input.dataset.sf==='seek')player.seek(input.valueAsNumber);
 };
 render();
 root.dispose=player.subscribe(sync);
 return root;
}
