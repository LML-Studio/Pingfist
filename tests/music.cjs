'use strict';

// Exercise the portable page and the public build under a project subpath.
// The browser decodes real Ogg previews. No mock media or simulated clock here.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const http=require('node:http');
const path=require('node:path');
const {chromium}=require('playwright-core');
const portablePhone=require('./story-fixture.cjs');
const dist=path.resolve(process.env.MUSIC_DIST||path.join(__dirname,'../storyboard/dist'));
const kinds=['Chill','Battle','Fanfare'];
const tracks=['Rested XP','Pull First','Loot Window'];
const seconds=[24,20,4.8];
const proof=process.env.MUSIC_PROOF;
const musicDir=path.join(dist,'web/phone/music');
assert.deepEqual(fs.readdirSync(musicDir).sort(),kinds.map(k=>k+'.ogg').sort(),'Only public previews belong in the web library');
for(const kind of kinds){
 const file=kind+'.ogg';
 const bundled=fs.readFileSync(path.resolve(__dirname,'../iPeel/Media/Music',file));
 assert.ok(fs.readFileSync(path.join(musicDir,file)).equals(bundled),'Unexpected preview bytes for '+kind);
}

// Serve only phone assets. Seeking can issue another byte range request.
const server=http.createServer((req,res)=>{
 const file=req.url.slice('/iPeel/'.length);
 if(!req.url.startsWith('/iPeel/')||!/^phone\/index\.html$|^phone\/music\/(Chill|Battle|Fanfare)\.ogg$|^art\/(?:[\w-]+\/)?[\w-]+\.(svg|png|webp)$/.test(file)){
  return res.writeHead(404).end();
 }
 const source=path.join(dist,'web',file);
 if(!fs.existsSync(source))return res.writeHead(404).end();
 const type={html:'text/html; charset=utf-8',ogg:'audio/ogg',svg:'image/svg+xml',png:'image/png',webp:'image/webp'};
 const size=fs.statSync(source).size;
 res.setHeader('Content-Type',type[file.split('.').pop()]);
 res.setHeader('Accept-Ranges','bytes');
 const range=/^bytes=(\d+)-(\d*)$/.exec(req.headers.range);
 const start=range?Number(range[1]):0,end=range?.[2]?Math.min(size-1,Number(range[2])):size-1;
 if(start>end)return res.writeHead(416).end();
 res.setHeader('Content-Length',end-start+1);
 if(range)res.writeHead(206,{'Content-Range':'bytes '+start+'-'+end+'/'+size});
 fs.createReadStream(source,{start,end}).pipe(res);
});

// Measure actual displayed sizes after the phone's CSS transform. Check the
// center of each control against the rendered stack, including the mini player.
function inspect(root){
 const bounds=root.getBoundingClientRect(),issues=[];
 const controls=[...root.querySelectorAll('button,input')].filter(b=>b.getClientRects().length);
 const sizes=[];
 for(const button of controls){
  const label=(button.getAttribute('aria-label')||button.innerText||button.labels?.[0]?.innerText||'').trim();
  const box=button.getBoundingClientRect(),x=box.left+box.width/2,y=box.top+box.height/2;
  if(!label||button.tabIndex<0)issues.push('Missing name or keyboard access: '+button.outerHTML.slice(0,85));
  if(box.left<bounds.left-1||box.right>bounds.right+1)issues.push('Outside phone: '+label);
  if(button.scrollWidth>button.clientWidth+1)issues.push('Clipped: '+label);
  if(button.disabled)continue;
  sizes.push(Math.min(box.width,box.height));
  if(y>bounds.top&&y<bounds.bottom&&!button.contains(document.elementFromPoint(x,y)))issues.push('Covered: '+label);
 }
 if(root.scrollWidth>root.clientWidth+1||document.documentElement.scrollWidth>innerWidth)issues.push('Horizontal overflow');
 return {width:Math.round(bounds.width),height:Math.round(bounds.height),count:controls.length,min:Math.round(Math.min(...sizes)),issues};
}

// A more specific rule once made the enabled badges black on charcoal.
function contrast(badges){
 function luminance(color){
  const [r,g,b]=color.match(/\d+/g).slice(0,3).map(v=>Number(v)/255)
   .map(v=>v<=.04045?v/12.92:((v+.055)/1.055)**2.4);
  return .2126*r+.7152*g+.0722*b;
 }
 return badges.map(node=>{
  let parent=node;
  while(getComputedStyle(parent).backgroundColor==='rgba(0, 0, 0, 0)')parent=parent.parentElement;
  const a=luminance(getComputedStyle(node).color),b=luminance(getComputedStyle(parent).backgroundColor);
  return (Math.max(a,b)+.05)/(Math.min(a,b)+.05);
 });
}

async function run(browser,build){
 const web=build==='web',viewport=web?{width:360,height:740}:{width:1440,height:960};
 const page=await browser.newPage({viewport,hasTouch:web,reducedMotion:web?'reduce':'no-preference'});
 const errors=[],requests=new Set(),measurements={};
 page.on('pageerror',e=>errors.push(e.message));
 page.on('response',r=>{if(r.status()>=400)errors.push(r.status()+' '+r.url().slice(0,90))});
 page.on('request',r=>{
  if(/^https?:/.test(r.url())&&(!web||!r.url().startsWith(base)))errors.push('Unexpected network request '+r.url().slice(0,90));
  if(r.url().endsWith('.ogg'))requests.add(r.url().split('/').pop());
 });
 const base='http://127.0.0.1:'+server.address().port+'/iPeel/';
 const find=selector=>page.locator(selector);
 const activate=s=>web?find(s).tap():find(s).click();
 const sf=key=>'[data-sf="'+key+'"]';
 const press=key=>activate(sf(key));
 const state=()=>page.evaluate(()=>musicPlayer.state());
 const view=async name=>{
  const root=find('.sfMusic');
  assert.equal(await root.getAttribute('data-view'),name);
  await root.scrollIntoViewIfNeeded();
  const metrics=measurements[name]=await root.evaluate(inspect);
  assert.deepEqual(metrics.issues,[],build+' / '+name+' / '+JSON.stringify(metrics));
  assert.ok(metrics.count>0&&metrics.min>=24,build+' / '+name+' / '+JSON.stringify(metrics));
 };
 const snap=async name=>{
  if(!proof)return;
  if(!web)await page.mouse.move(2,2);
  await find('#handset').screenshot({path:path.resolve(proof,'after-'+build+'-'+name+'.png')});
 };
 const playing=async index=>{
  await page.waitForFunction(i=>{
   const s=musicPlayer.state();
   if(s.error)throw Error(s.error);
   return s.index===i&&s.playing&&s.elapsed>0;
  },index);
  assert.ok(Math.abs((await state()).duration-seconds[index])<.1,'Unexpected '+kinds[index]+' duration');
  assert.equal(await find('.sfTitle').textContent(),tracks[index]);
  assert.equal(await find(sf('play')).getAttribute('aria-label'),'Stop');
  assert.equal((await state()).auto,true,'Manual tracks and automatic mixes both keep power on');
 };
 const surface=async()=>{
  const palette=await find('#glass').evaluate(glass=>{
   const css=selector=>getComputedStyle(glass.querySelector(selector));
   return {base:getComputedStyle(glass).backgroundColor,wall:css('#wall').visibility,
    radius:css('#opened').borderTopLeftRadius,colors:['#opened','.osnav','.sfMusic'].map(s=>css(s).backgroundColor)};
  });
  assert.equal(palette.radius,'0px');
  assert.equal(palette.wall,'hidden');
  assert.deepEqual(palette.colors,Array(3).fill(palette.base),'The app and the status and grip areas share one surface');
 };
 const transport=async()=>{
  const controls=await find('.sfTransport button').evaluateAll(buttons=>buttons.map(b=>({
   id:b.dataset.sf,text:b.innerText,icon:!!b.querySelector('svg[aria-hidden=true]'),title:b.title,label:b.getAttribute('aria-label')
  })));
  assert.deepEqual(controls.map(b=>b.id),['previous','play','next','power']);
  assert(controls.every(b=>b.icon&&!b.text&&b.label&&b.label===b.title));
  assert(await find(sf('play')).evaluate(b=>{
   const style=getComputedStyle(b),rgb=style.backgroundColor.match(/\d+/g).map(Number);
   return style.borderRadius==='50%'&&b.offsetWidth===b.offsetHeight&&rgb[1]>rgb[0]&&rgb[1]>rgb[2];
  }),'A round green Play / Stop control');
 };
 page.setDefaultTimeout(15000);
 page.setDefaultNavigationTimeout(45000);
 try{
  const url=web?base+'phone/index.html':await portablePhone(page,path.join(dist,'offline/phone/index.html'));
  await page.goto(url+'#home');
  await snap('home');
  await activate('#apps [data-app=media]');
  await snap('apps');
  const launcher='.wtFolder [data-app=music]';
  assert.equal((await find(launcher).innerText()).trim(),'SpotiFight');
  await activate(launcher);
  await snap('music');await view('home');await surface();await transport();
  assert.equal(await find('#title').textContent(),'SpotiFight');
  assert.equal(await find('#back').getAttribute('aria-label'),'Back to Apps');
  assert.equal(await find('[data-sf-track]').count(),3);
  for(const [i,title] of tracks.entries())assert.ok((await find('[data-sf-track="'+i+'"]').innerText()).includes(title));
  assert.equal((await state()).auto,false);
  assert.equal((await state()).playing,false);
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'false');
  assert(await find(sf('play')).isDisabled());
  await activate('[data-sf-track="0"]');
  assert.match(await find('#banner').textContent(),/Turn on music/);
  await find('#banner').waitFor({state:'hidden'});
  assert.equal(requests.size,0,'Do not fetch music on entry');

  // Four independent switches, three public files. Browsing is always silent.
  assert.equal(await find('[data-sf-category]').count(),4);
  for(const [kind,label,index] of [['Boss','Boss',1],['Dungeon','Dungeon',0],['OpenWorld','Open World',0],['Fanfare','Fanfare',2]]){
   const tile='[data-sf-category="'+kind+'"]';
   await activate(tile);await view('category');
   assert.equal(await find('.sfMusic h2').textContent(),label);
   assert.equal(await find('[data-sf-track]').getAttribute('data-sf-track'),String(index));
   if(kind==='Dungeon'){
    assert.match(await find('.sfBody').innerText(),/shares Rested XP with Open World/);
    await snap('dungeon');
   }
   await press('back');await view('home');
   assert.ok(await find(tile).evaluate(b=>b===document.activeElement));
  }
  assert.equal(requests.size,0,'Opening mixes must not fetch music');

  // Leaving music restores the active wallpaper. Both other themes cover the entire phone.
  for(const theme of ['Lagoon','Dusk']){
   await activate('#done');
   assert.equal(await find('#wall').evaluate(node=>getComputedStyle(node).visibility),'visible');
   await activate('#apps [data-app=settings]');
   await activate('button[data-theme="'+theme+'"]');
   await activate('#done');
   await activate('#apps [data-app=media]');await activate(launcher);
   assert.equal(await find('#glass').getAttribute('data-theme'),theme);
   await surface();await view('home');await snap(theme);
  }

  // Library navigation, distinct Back gestures and a keyboard round trip.
  await find(sf('artists')).press('Enter');await view('artists');
  await activate('[data-sf-artist="0"]');await view('artist');await snap('artist');
  assert.ok((await find('.sfBody').innerText()).includes('The Innkeepers'));
  await activate('[data-sf-album="0"]');await view('album');await snap('album');
  assert.ok((await find('.sfBody').innerText()).includes('One More Pull'));
  await page.keyboard.press('Escape');await view('artist');
  assert.ok(await find('[data-sf-album="0"]').evaluate(b=>b===document.activeElement));
  await press('back');await view('artists');
  await press('albums');await view('albums');
  await press('help');await view('help');await snap('help');
  assert.match(await find('.sfBody').innerText(),/Forever/);
  await activate('#back');
  assert.ok(await find(launcher).isVisible());
  await activate(launcher);await view('home');

  // Queue editing must remain silent, including the last removal.
  const add=index=>activate('[data-sf-add="'+index+'"]');
  await add(2);await add(1);await press('queue');
  assert.deepEqual((await state()).queue,[2,1]);
  await find('#banner').waitFor({state:'hidden'});
  await view('queue');await snap('queue');
  await activate('[data-sf-remove="0"]');
  assert.deepEqual((await state()).queue,[1]);
  await press('clear');assert.deepEqual((await state()).queue,[]);
  assert.equal((await state()).playing,false);
  assert.equal(requests.size,0);
  await activate('.sfBody [data-sf=home]');
  await find(sf('auto')).press('Space');await playing(0);
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'true');
  await transport();await snap('playing');
  await add(1);
  await press('play');
  assert((await state()).suspended&&!(await state()).playing);
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'true');
  assert.equal(await find(sf('play')).getAttribute('aria-label'),'Play');
  assert(await find(sf('previous')).isDisabled()&&await find(sf('next')).isDisabled());
  await find('#banner').waitFor({state:'hidden'});
  await snap('stopped');
  const narrow=await page.addStyleTag({content:'.sfMusic footer [data-sf=player]{max-width:280px}'});
  try{
   const mini=find('footer [data-sf=player]');
   assert.equal(await mini.locator('.sfState').textContent(),'Press Play to resume');
   assert(await mini.evaluate(b=>b.scrollWidth<=b.clientWidth+1),'Stopped player overflows');
  }finally{await narrow.evaluate(el=>el.remove())}
  await press('play');await playing(0);
  assert(!(await state()).manual);
  assert.deepEqual((await state()).queue,[1],'Play must resume Open World and keep Pull First queued');
  await press('next');await playing(1);
  assert.deepEqual((await state()).queue,[]);
  await press('power');
  assert(!(await state()).auto&&!(await state()).playing);
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'false');
  await press('power');await playing(0);
  await press('settings');
  for(const mix of ['Boss','Fanfare','Dungeon','OpenWorld'])await activate('[data-mix="'+mix+'"]');
  assert((await state()).auto&&!(await state()).playing);
  assert(await find(sf('play')).isDisabled());
  await press('back');
  await activate('[data-sf-track="0"]');await playing(0);
  assert((await state()).manual);
  await press('settings');
  for(const mix of ['Boss','Fanfare','Dungeon','OpenWorld'])await activate('[data-mix="'+mix+'"]');
  await press('back');
  await add(0);await add(1);await press('queue');
  await press('play-queue');await playing(0);
  assert.deepEqual((await state()).queue,[1]);
  assert.equal(await find('.sfBars i').first().evaluate(node=>getComputedStyle(node).animationName!=='none'),!web,'Respect reduced motion during playback');
  await press('next');await playing(1);
  assert.deepEqual((await state()).queue,[]);
  await press('previous');await playing(0);
  await press('player');await view('player');await transport();
  await find('#banner').waitFor({state:'hidden'});
  await snap('player');
  const artistLink='.sfArtist button[data-sf-artist="0"]',albumLink='.sfArtist button[data-sf-album="0"]';
  const returnFocus=async selector=>{
   await view('player');
   assert.ok(await find(selector).evaluate(b=>document.activeElement===b),'Restore the player link after Back');
  };
  assert.equal(await find(artistLink).innerText(),'The Innkeepers');
  assert.equal(await find(albumLink).innerText(),'One More Pull');
  await find(artistLink).press('Enter');await view('artist');
  await page.keyboard.press('Escape');await returnFocus(artistLink);
  await find(albumLink).press('Space');await view('album');
  await press('back');await returnFocus(albumLink);
  await playing(0);
  await find(sf('play')).press('Space');
  assert.ok((await state()).suspended);
  assert.equal((await state()).elapsed,0);
  assert(await find(sf('seek')).isDisabled());
  // The player opened from this very album must still own the return trip.
  await activate('#back');await activate(launcher);
  await activate('[data-sf-album="0"]');await press('player');
  await activate(albumLink);await view('album');
  await press('back');await returnFocus(albumLink);
  assert.ok((await state()).suspended);
  await press('play');await playing(0);
  await find(sf('seek')).press('Home');await find(sf('seek')).press('ArrowRight');
  const seekTime=(await state()).elapsed;
  assert.ok(seekTime>=.09&&seekTime<2);
  await press('settings');await view('settings');
  assert.match(await find('.sfBody').innerText(),/WoW/);
  await find(sf('volume')).press('Home');
  assert.equal((await state()).volume,0);
  await find(sf('volume')).press('ArrowRight');
  assert.equal((await state()).volume,5);

  // The real Fanfare clip finishes before the latest zone returns without a tap.
  await playing(0);
  assert.equal((await state()).kind,'OpenWorld');
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'true');
  await press('dungeon');await playing(0);
  assert.equal((await state()).kind,'Dungeon');
  assert.match(await find('.sfState').textContent(),/Dungeon/);
  await activate('[data-sf=mix][data-kind=Dungeon]');
  assert.equal((await state()).playing,false);
  assert.equal((await state()).mixes.OpenWorld,true);
  await activate('[data-sf=mix][data-kind=Dungeon]');await playing(0);
  await press('combat');await playing(1);await snap('settings');
  assert.equal((await state()).kind,'Boss');
  const ratios=await find('.sfBody button[aria-pressed=true] span').evaluateAll(contrast);
  assert.equal(ratios.length,7);
  assert.ok(ratios.every(n=>n>=4.5),'Check enabled settings contrast: '+ratios.join(', '));
  await press('combat');await playing(2);
  await press('combat');await playing(1);
  await press('combat');await playing(2);await playing(0);
  assert.equal((await state()).kind,'Dungeon');
  await press('combat');await playing(1);
  await press('combat');await playing(2);
  const cueTime=(await state()).elapsed;
  await press('dungeon');
  assert.equal((await state()).kind,'Fanfare');
  assert.ok((await state()).elapsed>=cueTime,'Changing zone must not restart the cue');
  await playing(0);
  assert.equal((await state()).kind,'OpenWorld');
  await activate('[data-sf=mix][data-kind=Battle]');
  await press('combat');assert.equal((await state()).playing,false);
  await press('combat');await playing(2);
  await press('play');await press('combat');
  assert.ok((await state()).suspended&&!(await state()).playing);
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'true');
  await press('auto');await activate('#back');await activate(launcher);
  assert(!(await state()).auto);
  await press('auto');
  assert.equal((await state()).mixes.Boss,false);
  assert((await state()).waiting);
  await activate('[data-sf-track="0"]');await playing(0);
  assert((await state()).manual);
  assert.equal(await find(sf('auto')).getAttribute('aria-pressed'),'true');
  await activate('#sleep');
  assert.equal(await find('#stage').getAttribute('data-mode'),'dock');
  const last=(await state()).elapsed;
  await page.waitForFunction(t=>musicPlayer.state().elapsed>t,last);
  await activate('#stopMusic');
  assert.equal((await state()).playing,false);
  assert.equal((await state()).auto,true);
  if(web)assert.deepEqual([...requests].sort(),kinds.map(k=>k+'.ogg').sort());
  await page.reload();
  assert.equal((await state()).playing,false);
  if(web){
   // A missing file must not start the next song or silently discard the request.
   await activate('#apps [data-app=media]');await activate(launcher);
   await add(0);
   const pattern='**/phone/music/Chill.ogg';
   await page.route(pattern,route=>route.abort());
   await press('auto');await find('.sfError').waitFor();
   assert.ok((await state()).suspended);
   assert.deepEqual((await state()).queue,[0]);
   await page.unroute(pattern);await press('play');await playing(0);
   assert.deepEqual((await state()).queue,[0],'Retrying the mix must preserve even a duplicate queue entry');
   await press('next');await playing(0);
   assert.deepEqual((await state()).queue,[]);
   assert.equal(await find('.sfError').innerText(),'');
   await press('play');
  }
  assert.deepEqual(errors,[]);
  if(proof)fs.writeFileSync(path.resolve(proof,'after-'+build+'.json'),JSON.stringify({browser:browser.version(),viewport,measurements,errors},null,2));
  console.log('PASS '+build+' SpotiFight. Library, queue, keyboard, audio, combat, dock and '+Object.keys(measurements).length+' measured views.');
 }finally{await page.close()}
}

(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{
  await new Promise((resolve,reject)=>server.once('error',reject).listen(0,'127.0.0.1',resolve));
  for(const build of ['web','offline'])await run(browser,build);
 }finally{server.close();await browser.close()}
})().catch(error=>{console.error(error);process.exitCode=1});
