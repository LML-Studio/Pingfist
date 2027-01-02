'use strict';
// Phone-wide paths. Map parity and social discovery have separate suites.
const assert=require('node:assert/strict');
const {resolve,join}=require('node:path');
const {readFileSync,existsSync}=require('node:fs');
const {createServer}=require('node:http');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

async function exercise(browser,root){
 const context=await browser.newContext({viewport:{width:1366,height:768},reducedMotion:'reduce',hasTouch:true});
 const page=await context.newPage();
 page.setDefaultTimeout(6000);
 const errors=[],failures=[];
 page.on('requestfailed',r=>failures.push(r));
 page.on('pageerror',e=>errors.push(e.message));
 page.on('request',r=>{if(/^https?:/.test(r.url())&&!r.url().startsWith(root))errors.push('External resource')});
 const find=s=>page.locator(s);
 const click=s=>find(s).click();
 // Fragment navigation completes before the browser necessarily dispatches hashchange.
 const tab=async name=>{
  await click('nav [href="#'+name+'"]');
  await find('#studio[data-tab="'+name+'"]').waitFor();
 };
 const app=k=>click('.application[data-app="'+k+'"]');
 const first=()=>find('#alerts .msg').first().textContent();
 const read=s=>find(s).textContent();
 const heat=async(n,t)=>{
  assert.equal(await read('.ko strong'),String(n));
  assert.equal(await find('#heat').getAttribute('data-tier'),String(t));
 };
 try{
  // The entry document calls location.replace before Chrome necessarily finishes
  // downloading the archived storyboard. Only that first response may be cancelled.
  const entry=await page.goto(root+'index.html',{waitUntil:'commit'});
  assert.equal(entry.status(),200);
  await page.waitForURL(root+'phone/index.html');
  await find('#clock').waitFor();
  // Let the first portrait invitation arrive before measuring the unread
  // badge. Otherwise that real notification can interrupt a two-swipe check.
  await find('#readTip').waitFor();
  assert.equal(await find('#apps .application').count(),8);
  assert.equal(await find('#dock .application').count(),4);
  for(const [width,height] of [[320,640],[390,844],[740,850],[970,700],[1366,768],[1920,1080]]){
   await page.setViewportSize({width,height});
   await page.evaluate(()=>scrollTo(0,0));
   await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(done))));
   const frame=await find('#handset').boundingBox();
   assert.ok(frame.y>=-1&&frame.y+frame.height<=height+1,'The whole phone should be visible on entry at '+width);
   await find('#stage').scrollIntoViewIfNeeded();
   const hidden=await page.evaluate(()=>{
    const issues=[];
    if(document.body.scrollWidth>innerWidth)issues.push('horizontal scroll');
    for(const b of document.querySelectorAll('#handset button:not(#opened *):not([hidden])')){
     const r=b.getBoundingClientRect();
     if(b.closest('#alerts .alert[hidden]')){
      if(r.width||r.height)issues.push('Inactive preview captures input');
      continue;
     }
     if(!r.width||r.top<0||r.bottom>innerHeight+1||!b.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)))issues.push(b.id||b.textContent);
    }
    return issues;
   });
   assert.deepEqual(hidden,[],'Hidden controls '+width+' '+hidden);
  }
  // The two positions and sizes are independent, and the padlock stays available while docked.
  const phoneBox=()=>find('#fit').boundingBox();
  const initial=await phoneBox();
  await click('#layoutLock');
  await find('#layoutLock').hover();await page.mouse.wheel(0,80);
  await page.waitForFunction(w=>document.getElementById('fit').getBoundingClientRect().width<w,initial.width,{timeout:3500});
  const scaled=await phoneBox();
  const status=await find('#lens').boundingBox();
  await page.mouse.move(status.x+10,status.y+14);await page.mouse.down();
  await page.mouse.move(status.x+48,status.y+36,{steps:5});await page.mouse.up();
  assert.ok((await phoneBox()).x>scaled.x+2);
  await click('#power');
  const dockDefault=await phoneBox();
  assert.ok(dockDefault.width>scaled.width);
  await find('#layoutLock').press('-');await find('#layoutLock').press('-');
  const docked=await phoneBox();
  // The dock has a different height constraint. Measure it against its own default.
  assert.ok(docked.width<dockDefault.width && Math.abs(docked.width-scaled.width)>1);
  await click('#layoutLock');await click('#power');
  assert.ok(Math.abs((await phoneBox()).width-scaled.width)<1);
  await page.reload();await find('#clock').waitFor();
  assert.equal(await find('#layoutLock').getAttribute('aria-pressed'),'false');
  await click('#power');
  assert.ok(Math.abs((await phoneBox()).width-docked.width)<1);
  await click('#power');await app('settings');await click('#layoutReset');await click('#done');
  assert.ok(Math.abs((await phoneBox()).width-initial.width)<1);
  await click('#reset');await heat(0,0);
  for(const n of [3,5]){
   await click('#boost');await heat(n,n);
   assert.equal(await find('.meter').getAttribute('aria-valuenow'),String(20*n));
  }
  for(const fire of [3,5,7,9,10,10]){
   await click('#kill');
   assert.equal(await find('.meter').getAttribute('aria-valuenow'),'100');
   assert.equal(await find('#heat').getAttribute('data-fire'),String(fire));
   assert.equal(await find('.meter .flames path').count(),3);
  }
  await heat(11,10);
  await click('#death');await heat(11,0);
  assert.equal(await find('.meter').getAttribute('aria-valuenow'),'0');
  assert.equal(await find('.flames').count(),0);
  await click('#kill');await heat(12,0);
  // A drag over a tile must not launch either app. The dock stays independent.
  const swipe=async(sel,dir)=>{
   const box=await find(sel).boundingBox(),x=box.x+box.width/2,y=box.y+box.height/2;
   await page.mouse.move(x,y);await page.mouse.down();
   await page.mouse.move(x+dir*114,y,{steps:7});await page.mouse.up();
   assert.equal(await find('#opened').isVisible(),false);
  };
  await swipe('#apps [data-app=match]',-1);
  assert.equal(await find('#library').isVisible(),true);
  await swipe('#library .launcherGrid button:first-child',1);
  assert.equal(await find('#home').isVisible(),true);
  const session=await context.newCDPSession(page);
  const slide=async(selector,dir)=>{
   const {x,y,width,height}=await find(selector).boundingBox();
   const finger=i=>[{x:x+width*.5+dir*12*i,y:y+height*.5}];
   const touch=(type,touchPoints)=>session.send('Input.dispatchTouchEvent',{type,touchPoints});
   await touch('touchStart',finger(0));
   for(let i=1;i<=9;i++)await touch('touchMove',finger(i));
   await touch('touchEnd',[]);
  };
  const activeCard='#alerts [data-message]:visible';
  const prior=await find(activeCard).getAttribute('data-message'),unread=await read('#messageBadge');
  await slide(activeCard,1);
  assert.notEqual(await find(activeCard).getAttribute('data-message'),prior);
  assert.equal(await read('#messageBadge'),unread);
  await slide(activeCard,1);
  assert.equal(await find(activeCard).getAttribute('data-message'),prior);
  assert.equal(await read('#messageBadge'),unread);
  await slide('#apps [data-app=match]',-1);
  assert.equal(await find('#library').isVisible(),true);
  await slide('#library [data-launcher=dbm]',1);
  assert.equal(await find('#home').isVisible(),true);
  for(let i=0;i<3;i++){
   await find('#pageTwo').tap();
   assert.equal(await find('#library').isVisible(),true);
   await slide('#library [data-launcher=dbm]',1);
   assert.equal(await find('#home').isVisible(),true);
  }
  await session.detach();
  await find('#pageOne').press('ArrowRight');
  assert.equal(await find('#library').isVisible(),true);
  await page.keyboard.press('Escape');
  assert.equal(await find('#home').isVisible(),true);
  await click('#pageTwo');await click('#gesture');
  assert.equal(await find('#stage').getAttribute('data-mode'),'dock');
  await click('#power');
  assert.equal(await find('#home').isVisible(),true);
  await click('#regen');await click('#berserk');
  assert.match(await read('#picks'),/~1:[23]\d~1:[23]\d/,'Arathi random pickups share a 90s estimate');
  await page.selectOption('#field','2');
  await click('#regen');await click('#berserk');
  assert.match(await read('#picks'),/~[12]:\d\d~0:\d\d/);
  await page.selectOption('#field','1');
  await click('#ally');
  const text=await first();
  const b=await find('[data-message]').first().boundingBox();
  await page.mouse.move(b.x+180,b.y+20);await page.mouse.down();
  await page.mouse.move(b.x+10,b.y+20,{steps:6});await page.mouse.up();
  assert.notEqual(await first(),text);
  assert.equal(await find('#home').isVisible(),true);
  await app('messages');assert.equal(await find('#dock').isVisible(),false);await click('#openTeam');assert.ok((await read('#feed')).includes(text));
  await page.evaluate(()=>{for(let i=0;i<12;i++)document.querySelector('#ally').click()});
  await find('#feed').evaluate(e=>e.scrollTop=0);await click('#ally');
  assert.equal(await find('#feed').evaluate(e=>e.scrollTop),0);
  await page.fill('#reply input','<b>Text</b>');await click('#reply button');
  assert.equal(await find('#feed b').count(),0);
  await page.evaluate(()=>{for(let i=0;i<22;i++)document.querySelector('#ally').click()});
  assert.equal(await find('#feed>div').count(),20);
  await click('#reset');await app('messages');
  await click('#past0');assert.equal(await find('#reply').count(),0);
  const archived=await read('#feed');
  await click('#ally');assert.equal(await read('#feed'),archived);
  await click('#back');assert.equal(await find('#inbox').isVisible(),true);
  await click('#done');
  await app('settings');
  await click('[data-theme=Dusk]');
  await page.selectOption('#editor select','INC');
  await page.fill('#editor textarea','Missing variables');await click('#editor .solid');
  assert.match(await read('#banner'),/placeholders/);
  await page.fill('#editor textarea','{count} at {place} and {place}');await click('#editor .solid');
  assert.match(await read('#banner'),/placeholders/);
  await page.fill('#editor textarea','{count} at {place}');
  await click('[data-theme=Lagoon]');await click('[data-theme=Dusk]');
  assert.equal(await find('#editor textarea').inputValue(),'{count} at {place}');
  await click('#editor .solid');
  await page.reload();
  assert.equal(await find('#glass').getAttribute('data-theme'),'Dusk');
  for(const from of ['call','map']){
   await app(from);
   if(from==='map')await click('[data-spot="2"]');
   await click('[data-action=INC]');
   if(from==='call')await click('[data-location="2"]');
   await click('[data-count="2-3"]');
   assert.equal(await read('#banner'),'2-3 at Blacksmith');
  }
  assert.equal(await find('.application[data-app="wuber"]').count(),0);
  assert.equal(await find('#apps .icon-clock [data-clock-hour]').count(),1);
  await click('#pageTwo');await click('[data-launcher=wuber]');
  assert.equal(await find('.lxSheet').getAttribute('data-mode'),'Ride');
  await click('[data-lx=close]');await click('#pageOne');
  await app('settings');await click('#transport');await click('#done');await click('#pageTwo');
  assert.equal(await find('[data-launcher=wuber]').count(),0);await click('#pageOne');
  for(const k of ['stats','reputation','photos']){await app(k);assert.ok((await read('#page')).trim());await click('#done')}
  const chooseStats=async(key,value)=>{
   await click('[data-picker='+key+']');
   await click('[data-'+key+'="'+value+'"]');
  };
  const activeStats=key=>find('[data-picker='+key+']').getAttribute('data-active');
  await app('stats');
  assert.equal(await activeStats('source'),'2');
  assert.match(await read('.insights article'),/225 played/);
  await chooseStats('field',0);
  await click('#ring');assert.match(await read('#ring'),/lost/i);
  const ring=await find('#ring').boundingBox();
  await page.mouse.move(ring.x+ring.width*.8,ring.y+ring.height/2);await page.mouse.down();
  await page.mouse.move(ring.x+ring.width*.2,ring.y+ring.height/2,{steps:4});await page.mouse.up();
  assert.match(await read('#ring'),/Win rate/);
  await click('[data-next]');assert.match(await read('.psPace'),/9 BGs.*6 W \/ 3 L/s);
  await click('[data-compare]');await page.keyboard.press('Escape');await find('.psPace').waitFor();
  await click('[data-compare]');await click('[data-scenario="1"]');
  assert.match(await read('.psPace'),/Session pace · AB/);
  await click('[data-report="0"]');
  await chooseStats('field',2);assert.match(await read('.insights article'),/Arathi/);
  await click('[data-next]');assert.match(await read('.psPair'),/RP \/ BG/);
  await click('[data-report="2"]');await chooseStats('source',0);
  for(const i of [3,4]){
   await click('[data-metric="'+i+'"]');
   assert.equal(await find('[data-round]').count(),2);
  }
  await click('[data-report="3"]');await click('[data-maprow="0"]');
  assert.equal(await activeStats('field'),'1');
  await click('#done');
  // A real zero is a measured game. Missing observations have no bar, and
  // changing the metric preserves the selected match across a repaint.
  await click('.mediaLinks [href="#trends"]');await find('.psPlot').waitFor();
  assert.equal(await activeStats('field'),'0');assert.equal(await activeStats('source'),'1');
  assert.equal(await find('[data-round]').count(),8);
  assert.equal(await find('[data-round="2"] .psZero').count(),1);
  assert.equal(await read('[data-round="2"] b'),'0');
  assert.equal(await read('[data-round="3"] b'),'?');
  assert.equal(await find('[data-round="3"] i').count(),0);
  assert.deepEqual(await find('.psTick span').allTextContents(),['0','5','10','15']);
  assert.deepEqual(await page.evaluate(()=>[pvpAxis([0,null]),pvpAxis([null])]),[{step:1,count:1,top:1},null]);
  await click('[data-round="3"]');assert.equal(await read('[data-metric="0"] b'),'N/A');
  await click('[data-metric="2"]');assert.equal(await read('[data-round="3"] b'),'162');
  assert.equal(await find('[data-round="3"]').getAttribute('aria-pressed'),'true');
  await click('[data-older]');assert.equal(await find('[data-round]').count(),2);
  await click('[data-newer]');assert.equal(await find('[data-round]').count(),8);
  await click('[data-picker=source]');assert.equal(await find('[data-source="2"]').count(),0);
  await page.keyboard.press('Escape');await find('.psPlot').waitFor();
  // At login both history sources survive independently. The larger
  // coverage wins initially. It is never added to the other record.
  await find('#statsSample').selectOption('short');await click('[data-report="0"]');
  assert.equal(await activeStats('source'),'1');assert.match(await read('.insights article'),/10 played/);
  await click('[data-other]');assert.match(await read('.insights article'),/5 played/);
  await find('#statsSample').selectOption('login');await click('[data-report="0"]');
  assert.equal(await activeStats('source'),'2');assert.match(await read('.insights article'),/225 played/);
  await click('[data-other]');assert.match(await read('.insights article'),/10 played/);
  const perf=await find('[data-details]').boundingBox();
  await page.mouse.move(perf.x+45,perf.y+perf.height/2);await page.mouse.down();
  await page.mouse.move(perf.x+130,perf.y+perf.height/2,{steps:4});await page.mouse.up();
  assert.match(await read('[data-details]'),/Duration/);
  await click('[data-details]');assert.match(await read('[data-details]'),/K\.O\./);
  await click('[data-pick="2"]');assert.equal(await read('[data-metric="0"] b'),'0');
  await chooseStats('source',0);await find('.psEmptyLog').waitFor();
  await click('[data-report="0"]');await find('.psEmpty').waitFor();
  await click('[data-report="3"]');assert.match(await read('.psObjectives'),/No finished games/);
  assert.deepEqual(await find('.psObjectives .pvKpi b').allTextContents(),['N/A','N/A','N/A']);
  await click('[data-report="2"]');await click('[data-totals]');
  assert.equal(await activeStats('source'),'2');
  await find('#statsSample').selectOption('active');
  await click('[data-report="0"]');await click('.mediaLinks [href="#trends"]');
  await find('.psPlot').waitFor();
  await click('.mediaLinks [href="#tablet"]');await find('#peelTablet[open]').waitFor();
  await click('[data-pt=shrink]');await find('#ptMini').waitFor();
  await click('.mediaLinks [href="#tablet"]');await find('#peelTablet[open]').waitFor();
  await page.keyboard.press('Escape');await find('#peelTablet').waitFor({state:'detached'});
  assert.equal(new URL(page.url()).hash,'#stats');
  await click('#done');
  await app('media');await click('#page [data-app=music]');
  assert.equal(await read('#title'),'SpotiFight');
  assert.equal(await find('[data-sf-track]').count(),3);
  assert.ok(await find('#stopMusic').isHidden(),'The player starts silent');
  await click('#done');
  assert.equal(await find('audio,video').count(),0);
  await app('camera');await click('#shoot');await page.keyboard.press('Escape');
  await click('#change');await click('#shoot');
  await find('.roll').waitFor({timeout:10000});
  assert.equal(await find('.roll [data-shot]').count(),1);
  assert.match(await find('.roll a').getAttribute('href'),/^data:image\/png/);
  await click('#enlargeShot');
  assert.equal(await find('#enlargeShot').getAttribute('aria-expanded'),'true');
  await click('#enlargeShot');
  await click('#done');
  const state=()=>page.evaluate(()=>[musicPlayer.state().volume,chat.length]);
  const [level,lines]=await state();
  await find('#volumeUp').focus();
  await page.keyboard.down('Enter');await page.keyboard.down('Enter');await page.keyboard.up('Enter');
  assert.deepEqual(await state(),[level+5,lines]);
  await click('#power');assert.equal(await find('#stage').getAttribute('data-mode'),'dock');
  await click('#volumeUp');assert.deepEqual(await state(),[level+10,lines]);
  await click('#volumeDown');assert.deepEqual(await state(),[level+5,lines]);
  await find('#heat').tap();assert.equal(await find('#stage').getAttribute('data-mode'),'open');
  await find('#power').focus();await page.keyboard.down('Enter');
  await find('#off').waitFor();await page.keyboard.up('Enter');
  await click('#ally');assert.equal(await find('#off').isVisible(),true);
  await page.fill('#off input','/pingfist');await page.keyboard.press('Enter');
  assert.equal(await find('#home').isVisible(),true);
  await tab('names');assert.equal(await find('[data-name]').count(),50);
  await click('[data-group="0"]');
  await click('[data-name="28"]');assert.equal(await read('#phoneName'),'iPhonor');
  await click('#namePrev');assert.equal(await read('#phoneName'),'GankTime');
  await click('#nameNext');assert.equal(await read('#phoneName'),'iPhonor');
  const seen=new Set();
  for(let f=0;f<5;f++){
   await page.selectOption('#nameFamily',String(f));
   assert.equal(await find('[data-name]').count(),10);
   for(let j=0;j<10;j++){
    const id=28+f*10+j;
    await click('[data-name="'+id+'"]');
    const name=await read('#phoneName');
    seen.add(name.toLowerCase().replace(/[^a-z0-9]/g,''));
    const url=new URL(await find('#lab a[href*="curseforge"]').getAttribute('href'));
    assert.equal(url.host,'www.curseforge.com');assert.equal(url.searchParams.get('search'),name);
    assert.ok((await read('.recipe')).length>4);
    assert.equal(await find('.namePager span').innerText(),(j+1)+' / 10');
   }
  }
  assert.equal(seen.size,50);
  await page.selectOption('#nameFamily','-1');
  for(const [group,start,end] of [[0,28,78],[1,6,26],[2,26,28],[3,0,6]]){
   await click('[data-group="'+group+'"]');
   assert.equal(await find('[data-name]').count(),end-start);
   for(let i=start;i<end;i++){
    await click('[data-name="'+i+'"]');
    assert.ok((await read('.listing')).includes(await read('#phoneName')));
    if(i===start)await click('#starName');
   }
  }
  await click('#compareNames');assert.equal(await find('[data-choose]').count(),4);
  await click('[data-choose="6"]');assert.equal(await read('#phoneName'),'Paladial');
  await page.reload();await find('#compareNames').waitFor();
  assert.equal(await read('#phoneName'),'Paladial');
  await click('#compareNames');assert.equal(await find('[data-choose]').count(),4);
  await page.keyboard.press('Escape');
  await page.evaluate(()=>{location.hash='names-pvp'});
  await find('#nameFamily').waitFor();
  assert.equal(await read('#phoneName'),'iPhonor');
  assert.equal(await find('[data-name]').count(),50);
  await click('#compareNames');assert.equal(await find('[data-choose]').count(),4);
  await page.keyboard.press('Escape');
  if(root.startsWith('http')){
   await tab('home');await app('match');await click('[data-social=enable]');
   const peer=await page.context().newPage();
   await peer.goto(root+'phone/index.html');await peer.click('.application[data-app=contacts]');
   await click('[data-social=profile]');await click('[data-social=visibility]');
   await peer.locator('#home').waitFor({timeout:4000});
   await peer.click('.application[data-app=contacts]');
   await peer.click('[data-social=invite][data-player=bnet0]');
   assert.equal(await page.evaluate(()=>JSON.parse(localStorage.getItem('pingfist.phone.social.v1')).realms['NA.PvP'].visible),false);
   await peer.close();
  }
  await tab('archive');assert.equal(await find('#guide a').count(),5);
  await tab('direction');assert.match(await read('#lab'),/Requires Forever/);
  // A bookmark must also work when opened from the site root with no
  // previous phone or dashboard instance mounted.
  const linked=await context.newPage();
  await linked.goto(root+'index.html#tablet',{waitUntil:'commit'});
  await linked.waitForURL(root+'phone/index.html#tablet',{timeout:10000});
  await linked.locator('#peelTablet[open]').waitFor({timeout:10000});
  await linked.close();
  for(const request of failures){
   const reason=request.failure().errorText;
   if(request===entry.request()&&reason==='net::ERR_ABORTED')continue;
   errors.push(request.resourceType()+' '+request.url().slice(-48)+' '+reason);
  }
  assert.deepEqual(errors,[]);
 }finally{await context.close()}
}
async function main(){
 const dir=resolve(__dirname,'../storyboard/dist');
 const server=createServer((req,res)=>{
  const route=req.url.slice(1);
  if(!/^(?:phone\/)?index\.html$|^art\/[\w-]+\.(png|svg)$/.test(route)||!existsSync(join(dir,'web',route)))return res.writeHead(404).end();
  res.setHeader('Content-Type',route.endsWith('.html')?'text/html;charset=utf-8':route.endsWith('.svg')?'image/svg+xml':'image/png');
  res.end(readFileSync(join(dir,'web',route)));
 });
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{
  await new Promise(done=>server.listen(0,'127.0.0.1',done));
  for(const root of [pathToFileURL(join(dir,'offline')).href+'/','http://127.0.0.1:'+server.address().port+'/']){
   await exercise(browser,root);
   console.log('PASS phone controls, notifications, heat, pickups, camera, names and recovery · '+(root.startsWith('http')?'web':'offline'));
  }
 }finally{server.close();await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
