'use strict';
// EQuestFax uses a labelled fixture. Do not load native saves into the storyboard.
const assert=require('node:assert/strict');
const {resolve,join}=require('node:path');
const {readFileSync,existsSync}=require('node:fs');
const {createServer}=require('node:http');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

async function exercise(browser,url){
 const context=await browser.newContext({viewport:{width:1366,height:768},reducedMotion:'reduce',hasTouch:true});
 const page=await context.newPage();
 const faults=[];
 page.on('pageerror',e=>faults.push(e.message));
 page.on('requestfailed',req=>faults.push(req.url().slice(-80)));
 page.setDefaultTimeout(5000);
 const find=s=>page.locator(s);
 const control=(action,i)=>find('[data-st="'+action+'"]'+(i!==undefined?'[data-i="'+i+'"]':''));
 const click=(action,i)=>control(action,i).click();
 const text=()=>find('.standing').textContent();
 const card=code=>find('[data-area="'+code+'"]');
 const back=()=>page.keyboard.press('Escape');
 async function swipe(button){
  const box=await button.boundingBox();
  await page.mouse.move(box.x+box.width*.8,box.y+25);
  await page.mouse.down();await page.mouse.move(box.x+20,box.y+25,{steps:10});await page.mouse.up();
 }
 const proof=process.env.IPEEL_STANDING_PROOF;
 const snap=async name=>{
  if(proof)await find('#handset').screenshot({path:join(proof,'equestfax-'+name+'-'+page.viewportSize().width+'-'+(url.startsWith('http')?'web':'offline')+'.png')});
 };
 async function fits(){
  await find('#stage').scrollIntoViewIfNeeded();
  const problems=await page.evaluate(()=>{
   const root=document.querySelector('.standing'),frame=document.getElementById('page');
   const issues=[];
   if(document.body.scrollWidth>innerWidth||frame.scrollWidth>frame.clientWidth||frame.scrollHeight>frame.clientHeight)issues.push('overflow');
   const box=frame.getBoundingClientRect();
   for(const b of root.querySelectorAll('button')){
    const r=b.getBoundingClientRect();
    if(r.top<box.top-1||r.bottom>box.bottom+1||r.left<box.left-1||r.right>box.right+1||
     !b.contains(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)))issues.push(b.textContent);
   }
   return issues;
  });
  assert.deepEqual(problems,[]);
 }
 try{
  await page.goto(url+'phone/index.html#home');
  const launcher=find('.application[data-app="reputation"]');
  assert.equal(await launcher.innerText(),'EQuestFax');
  await launcher.click();
  assert.equal(await find('#title').textContent(),'EQuestFax');
  const values=await page.evaluate(()=>window.sampleReputations());
  assert.equal(values.length,4);
  const [wsg,ab,ds,av]=values;
  assert.deepEqual([ab.current,ab.total,ab.toNext,ab.remaining,ab.n,ab.played],[7500,12000,4500,25500,19,20]);
  assert.deepEqual(ab.plans.map(p=>[p.next,p.exalted]),[[20,108],[28,155],[105,595]]);
  assert.deepEqual([wsg.mixed,wsg.gainD,ds.d,ds.mixed,av.mixed],[26,0,null,158,0]);
  assert.match(await text(),/Sample data · Alliance/);
  const totals=[['Exalted',3],['Revered',3],['Honored',4],['Friendly',4],['Neutral',2],['Unfriendly',1],['Hostile',1],['Hated',2]];
  assert.deepEqual(await control('tier').evaluateAll(rows=>rows.map(b=>[b.firstChild.textContent,+b.querySelector('b').textContent])),totals);
  assert.equal(await find('.eqScale i').count(),8);
  assert.match(await control('score').textContent(),/630/);
  assert.match(await control('honors').textContent(),/3Exalted/);
  assert.match(await control('collections').textContent(),/4Debt collectors/);
  assert.equal(await find('.eqNav [aria-pressed=true]').evaluate(b=>getComputedStyle(b).backgroundColor),'rgba(0, 0, 0, 0)');
  await find('.standing').evaluate(root=>Promise.all(Array.from(root.querySelectorAll('img'),img=>img.decode())));
  await control('score').press('Enter');
  await fits();await snap('score');
  // A wider system font can wrap the score explanation onto extra lines.
  const wrap=await page.addStyleTag({content:'.standing[data-screen=score] .eqNote p{max-width:32ch}'});
  try{await fits()}finally{await wrap.evaluate(el=>el.remove())}
  assert.match(await text(),/300 . 550 . 84 \/ 140 . 630/);
  await back();
  for(const [index,[name,n]] of totals.entries()){
   await click('tier',8-index);
   assert.equal(await control('file').count(),n);
   for(const value of await find('.eqList button span').allTextContents())assert.ok(value.startsWith(name));
   for(let i=0;i<n;i++){
    const faction=await control('file',i).locator('b').innerText();
    await click('file',i);await fits();
    assert.equal(await find('.eqFile h2').innerText(),faction);
    assert.equal(await find('.eqVotes .filled').count(),7-index);
    assert.equal(await find('.eqForecast').count(),Number(index!==0));
    if(name==='Hostile'||(name==='Friendly'&&i===0))await snap(name.toLowerCase());
    await back();
   }
   await back();
   assert.ok(await control('tier',8-index).evaluate(b=>document.activeElement===b));
   assert.match(await control('score').textContent(),/630/);
  }
  await click('list');await fits();await snap('list');
  assert.equal(await control('file').count(),7);
  assert.ok(await control('prev').isDisabled());
  await swipe(control('file',0));await fits();
  assert.match(await text(),/8 to 14 of 20/);
  await click('next');await fits();
  assert.ok(await control('next').isDisabled());
  assert.match(await text(),/15 to 20 of 20/);
  await click('file',19);await fits();await click('return');
  assert.ok(await control('file',19).evaluate(b=>document.activeElement===b));
  await click('prev');await click('prev');
  assert.match(await text(),/1 to 7 of 20/);
  await click('home');
  await click('honors');await fits();await snap('honors');
  assert.equal(await control('file').count(),3);
  await click('file',0);await fits();await snap('medal');
  assert.match(await text(),/Hall of fame.*Argent Dawn.*7 \/ 7/s);
  assert.equal(await find('.eqVotes .filled').count(),7);
  assert.equal(await find('.eqForecast').count(),0);
  await back();
  await click('file',2);
  await click('open',3);await fits();
  assert.match(await text(),/Stormpike Guard/);
  await back();assert.match(await text(),/Hall of fame/);
  await back();await back();
  for(const [width,height] of [[320,640],[390,844],[1366,768],[1920,1080]]){
   await page.setViewportSize({width,height});
   await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(done))));
   await fits();await snap('report');
   await control('collections').tap();await fits();await snap('collections');
   assert.deepEqual(await find('.eqList button span').allTextContents(),['Hated','Hated','Hostile','Unfriendly']);
   await click('file',0);await fits();await snap('bounty');
   assert.match(await text(),/WANTED.*Bloodsail Buccaneers.*imaginary.*634 \(\+4\).*0 \/ 7/s);
   assert.equal(await find('.eqVotes .filled').count(),0);
   await back();await click('all');await fits();
   await click('pvp');await fits();await snap('pvp');
   assert.equal(await find('.standing .stCard svg image').count(),4);
   await card('AB').tap();
   await fits();
   await click('tab',1);await fits();
   await click('tab',2);await fits();
   await find('#back').click();
   assert.equal(await control('open').count(),4);
   await back();
  }
  await click('pvp');
  await click('goal',1);assert.match(await card('DS').textContent(),/~158 BGs/);
  await click('goal',0);
  await card('AB').press('Enter');
  assert.match(await text(),/63%This tier/);
  await control('step',4).press('Enter');
  assert.match(await text(),/39%Overall/);
  assert.match(await text(),/25,500 rep left/);
  await click('toggle');assert.match(await text(),/4,500 rep left/);
  await click('cycle');assert.match(await text(),/19 timed/);
  await click('scenario',2);assert.match(await text(),/~595 BGs/);
  await click('pace',0);assert.match(await text(),/~108 BGs/);
  await click('tab',2);assert.match(await text(),/\+255 rep/);
  await click('round',2);assert.match(await text(),/\+0 rep/);
  await click('round',5);assert.match(await text(),/Other faction/);
  await click('older');await click('older');assert.match(await text(),/1 to 4 of 20/);
  await click('newer');assert.match(await text(),/5 to 12 of 20/);
  // A horizontal sweep changes fields without also triggering a header tap.
  await swipe(control('cycle'));
  assert.match(await text(),/Theramore Expeditionary Force/);
  assert.match(await text(),/Gain unknown/);
  await click('tab',1);await click('scenario',2);assert.match(await text(),/Need a loss/);
  await click('field',3);assert.match(await text(),/Exalted!/);
  await click('field',0);await click('scenario',2);assert.match(await text(),/earns no reputation/);
  await page.keyboard.press('Escape');
  assert.equal(await control('open').count(),4);
  await find('#done').click();
  await find('#team').selectOption('H');
  await find('#apps [data-app=settings]').click();
  await find('#page [data-theme=Dusk]').click();
  await find('#done').click();
  await find('.application[data-app="reputation"]').click();
  assert.match(await text(),/Sample data · Horde/);
  await fits();await snap('dark');
  await click('honors');assert.match(await text(),/Thunder Bluff/);
  await click('pvp');
  for(const name of ['Warsong Outriders','The Defilers','Darkspear Raiders','Frostwolf Clan'])assert.ok((await text()).includes(name));
  await card('DS').click();
  await page.keyboard.press('Escape');
  await click('tablet');
  assert.equal(await find('#peelTablet [data-pt="rep"][aria-pressed="true"]').getAttribute('data-val'),'2');
  assert.match(await find('#peelTablet').textContent(),/Darkspear Raiders/);
  await find('#peelTablet [data-pt="close"]').click();
  await find('#peelTablet').waitFor({state:'detached'});
  assert.deepEqual(faults,[]);
 }finally{await context.close()}
}

async function run(){
 const dist=resolve(process.env.IPEEL_STANDING_DIST||join(__dirname,'../storyboard/dist'));
 const server=createServer((req,res)=>{
  const route=req.url.slice(1);
  if(!/^(?:phone\/index\.html|art\/(?:match\/|partners\/)?[\w-]+\.(?:png|svg|webp))$/.test(route)||!existsSync(join(dist,'web',route)))return res.writeHead(404).end();
  const mime={html:'text/html;charset=utf-8',png:'image/png',svg:'image/svg+xml',webp:'image/webp'};
  res.setHeader('Content-Type',mime[route.split('.').pop()]);
  res.end(readFileSync(join(dist,'web',route)));
 });
 const browser=await chromium.launch({headless:true,channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome')});
 try{
  await new Promise(done=>server.listen(0,'127.0.0.1',done));
  for(const root of [pathToFileURL(join(dist,'offline')).href+'/','http://127.0.0.1:'+server.address().port+'/']){
   await exercise(browser,root);
   console.log('PASS EQuestFax, score, 8 standings, honors, collections, both sides, fields, projections, history, swipe, tablet and layout · '+(root.startsWith('http')?'web':'offline'));
  }
 }finally{server.close();await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
