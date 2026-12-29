'use strict';
// Phone Factions uses a labelled fixture. Do not load native saves into the storyboard.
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
  await find('.application[data-app="reputation"]').click();
  const values=await page.evaluate(()=>window.sampleReputations());
  assert.equal(values.length,4);
  const [wsg,ab,ds,av]=values;
  assert.deepEqual([ab.current,ab.total,ab.toNext,ab.remaining,ab.n,ab.played],[7500,12000,4500,25500,19,20]);
  assert.deepEqual(ab.plans.map(p=>[p.next,p.exalted]),[[20,108],[28,155],[105,595]]);
  assert.deepEqual([wsg.mixed,wsg.gainD,ds.d,ds.mixed,av.mixed],[26,0,null,158,0]);
  assert.match(await text(),/Sample data · Alliance/);
  assert.equal(await find('.standing .stCard svg image').count(),4);
  for(const [width,height] of [[320,640],[390,844],[1366,768],[1920,1080]]){
   await page.setViewportSize({width,height});
   await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(done))));
   await fits();
   await card('AB').tap();
   await fits();
   await click('tab',1);await fits();
   await click('tab',2);await fits();
   await find('#back').click();
   assert.equal(await control('open').count(),4);
  }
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
  const hero=await control('cycle').boundingBox();
  await page.mouse.move(hero.x+hero.width*.8,hero.y+25);
  await page.mouse.down();await page.mouse.move(hero.x+20,hero.y+25,{steps:10});await page.mouse.up();
  assert.match(await text(),/Theramore Expeditionary Force/);
  assert.match(await text(),/Gain unknown/);
  await click('tab',1);await click('scenario',2);assert.match(await text(),/Need a loss/);
  await click('field',3);assert.match(await text(),/Exalted!/);
  await click('field',0);await click('scenario',2);assert.match(await text(),/earns no reputation/);
  await page.keyboard.press('Escape');
  assert.equal(await control('open').count(),4);
  await find('#done').click();
  await find('#team').selectOption('H');
  await find('.application[data-app="reputation"]').click();
  assert.match(await text(),/Sample data · Horde/);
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
 const dist=resolve(__dirname,'../storyboard/dist');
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
   console.log('PASS Factions, both sides, all fields, projections, history, swipe, tablet route and layout · '+(root.startsWith('http')?'web':'offline'));
  }
 }finally{server.close();await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
