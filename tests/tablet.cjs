'use strict';
const assert=require('node:assert/strict');
const {resolve,join}=require('node:path');
const {readFileSync,existsSync}=require('node:fs');
const {createServer}=require('node:http');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

async function exercise(browser,url){
 const context=await browser.newContext({viewport:{width:1440,height:960},reducedMotion:'reduce',hasTouch:true});
 const page=await context.newPage(),errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',req=>errors.push(req.url().slice(-72)));
 page.on('request',r=>{if(/^https?:/.test(r.url())&&!r.url().startsWith(url))errors.push('Unexpected network request')});
 page.setDefaultTimeout(5000);
 const at=s=>page.locator(s);
 const click=s=>at(s).click();
 const pt=(action,value)=>at('#peelTablet [data-pt="'+action+'"]'+(value===undefined?'':'[data-val="'+value+'"]'));
 const press=(action,value)=>pt(action,value).click();
 const tablet=at('#peelTablet');
 async function fits(tag){
  const overflow=await tablet.evaluate(el=>{
   const fail=[];
   if(document.body.scrollWidth>innerWidth+1||el.scrollWidth>el.clientWidth+1)fail.push('page');
   const glass=el.querySelector('.ptScreen'),home=el.querySelector('[data-pt="home"]');
   const key=home.getBoundingClientRect(),body=el.querySelector('.ptCase').getBoundingClientRect();
   if(glass.scrollWidth>glass.clientWidth+1)fail.push('glass');
   if(key.top<glass.getBoundingClientRect().bottom-2||key.bottom>innerHeight||
       Math.abs(key.left+key.width/2-(body.left+body.width/2))>1)fail.push('fingerprint position');
   if(document.elementFromPoint(key.left+key.width/2,key.top+key.height/2)!==home)fail.push('home input');
   if(innerWidth>=1256&&innerHeight>=928&&glass.scrollHeight>glass.clientHeight+1)fail.push('desktop height');
   for(const b of el.querySelectorAll('button')){
    if(b.offsetWidth&&(b.scrollWidth>b.clientWidth+1||b.scrollHeight>b.clientHeight+1))fail.push(b.innerText);
   }
   return fail;
  });
  assert.deepEqual(overflow,[],tag+' clipped '+overflow.join(', '));
 }
 async function mobileFits(tag){
  assert.equal(await at('#page').evaluate(v=>v.scrollWidth<=v.clientWidth&&v.scrollHeight<=v.clientHeight+1),true,tag);
 }
 try{
  await page.goto(url+'phone/index.html#home');
  await click('.application[data-app="stats"]');
  await mobileFits('Phone results');
  assert.match(await at('.rankTile').innerText(),/960 RP left/);
  assert.equal(await at('[data-picker=source]').getAttribute('data-active'),'2');
  await click('[data-picker=source]');
  await click('[data-source="0"]');
  await mobileFits('Session ribbon');
  await click('[data-details]');
  assert.match(await at('.pvKpi').innerText(),/Honor\/h/);
  await at('[data-pick]').last().tap();
  assert.equal(await at('[data-round][aria-pressed="true"]').getAttribute('data-round'),'5');
  await mobileFits('Phone card');
  await click('[data-report="3"]');
  await mobileFits('Phone maps');
  await click('[data-report="1"]');
  await mobileFits('Phone rank');
  assert.match(await at('.psPace').innerText(),/9 BGs/);
  await click('[data-compare]');
  await mobileFits('Phone rank scenarios');
  await click('[data-scenario="1"]');
  const phoneField=()=>at('[data-picker=field]').getAttribute('data-active');
  assert.equal(await phoneField(),'2');
  await click('[data-report="0"]');
  await click('#openTablet');
  assert.match(await at('.ptTitle').innerText(),/6,120 Lifetime HKs/);
  assert.equal(await pt('field',1).getAttribute('aria-pressed'),'true');
  assert.equal(await tablet.locator('nav img').count(),5);
  assert.ok(await tablet.locator('nav img').evaluateAll(async ns=>{
   await Promise.all(ns.map(n=>n.decode()));
   return ns.every(n=>n.naturalWidth===64&&n.naturalHeight===64);
  }));
  await press('queue');
  assert.match(await pt('queue').innerText(),/Arathi Basin/);
  await press('minimize');
  await at('#ptMini').waitFor();
  await at('#ptMini').press('Enter');
  await tablet.waitFor();
  assert.equal(await pt('field',1).getAttribute('aria-pressed'),'true');
  await press('lock');
  await pt('resize').press('ArrowLeft');
  assert.equal(await tablet.evaluate(t=>t.style.scale),'0.95');
  await pt('resize').press('Home');
  await press('lock');
  assert.ok(await pt('resize').isHidden());
  await press('field',-1);
  assert.match(await at('.ptSummary').innerText(),/KO and K\/D from 8\/10 matches/);
  assert.equal(await tablet.locator('.ptLine').count(),5);
  assert.equal(await pt('point',1).locator('i').count(),0);
  await press('point',1);
  assert.match(await at('.ptReadout').innerText(),/N\/A K\.O\./);
  await press('point',2);
  assert.equal(await pt('point',2).locator('i').count(),1);
  assert.match(await at('.ptReadout').innerText(),/0 K\.O\./);
  await press('metric','honor');
  await press('point',0);
  assert.match(await at('.ptReadout').innerText(),/82 Honor/);
  await fits('overview');
  await press('compare');
  assert.equal(await pt('scope',2).getAttribute('aria-pressed'),'true');
  await fits('objectives');
  await click('.ptObjective[data-val="1"]');
  assert.match(await at('.ptSummary').innerText(),/60.0%/);
  await press('tab','best');
  await fits('records');
  await press('record',0);
  assert.equal(await pt('field',0).getAttribute('aria-pressed'),'true');
  await press('field',-1);
  await press('sort','k');
  assert.equal(await at('tbody tr:first-child td:nth-child(3)').innerText(),'12');
  await fits('sorted history');
  await press('sort','k');
  assert.equal(await at('tbody tr:first-child td:nth-child(3)').innerText(),'0');
  assert.equal(await at('tbody tr:nth-child(2) td:nth-child(3)').innerText(),'1');
  await press('page',6);
  assert.equal(await at('tbody tr').count(),4);
  assert.equal(await at('tbody tr:last-child td:nth-child(3)').innerText(),'N/A');
  await press('sort','k');
  assert.equal(await at('tbody tr').count(),6);
  await press('tab','rep');
  await press('rep',1);
  await at('#peelTablet input').press('End');
  assert.match(await at('.ptSlider output').innerText(),/108 matches/);
  await fits('reputations');
  await press('rep',2);
  await at('#peelTablet input').press('Home');
  assert.match(await at('.ptSlider output').innerText(),/Need measured gains/);
  await press('rep',3);
  assert.match(await at('.ptSlider output').innerText(),/0 matches/);
  await press('tab','rank');
  await press('inspect',1);
  assert.match(await at('.ptRank p').innerText(),/AB .*6 BGs/);
  await fits('rank');
  for(const [width,height] of [[320,640],[390,844],[740,780],[970,710],[982,750],[1080,720],[1366,768]]){
   await page.setViewportSize({width,height});
   for(const tab of ['board','session','best','rep','rank']){
    await press('tab',tab);
    await fits(width+' '+tab);
    if(tab==='board'){
     await press('scope',1);
     await fits(width+' plot');
     await press('scope',2);
     await fits(width+' objectives');
     // A wider fallback font wraps the long Darkspear labels to two lines.
     const wide=await page.addStyleTag({content:'#peelTablet .ptObjective small{font-family:Verdana,sans-serif;letter-spacing:1px}'});
     await fits(width+' wide labels');
     await wide.evaluate(el=>el.remove());
    }
   }
  }
  await page.keyboard.press('Escape');
  await tablet.waitFor({state:'detached'});
  assert.equal(await phoneField(),'2');
  await click('#openTablet');await press('close');await tablet.waitFor({state:'detached'});
  await click('#openTablet');await press('home');await tablet.waitFor({state:'detached'});
  assert.equal(await phoneField(),'2');
  await click('#done');
  await click('.application[data-app="reputation"]');
  await click('[data-st="pvp"]');
  await click('[data-st="tablet"]');
  assert.equal(await pt('tab','rep').getAttribute('aria-pressed'),'true');
  await press('return');
  await tablet.waitFor({state:'detached'});
  await at('.standing').waitFor();
  await click('[data-st="tablet"]');
  await page.setViewportSize({width:390,height:844});
  await pt('home').tap();
  await tablet.waitFor({state:'detached'});
  await at('.standing').waitFor();
  await page.goto(url+'phone/index.html#tablet');
  await tablet.waitFor();
  assert.equal(await pt('scope',2).getAttribute('aria-pressed'),'true');
  await press('tab','session');
  await press('reset');
  assert.equal(await at('tbody tr').count(),6);
  await press('reset');
  assert.equal(await at('tbody tr').count(),0);
  assert.deepEqual(await at('.ptSession .ptKpi b').allTextContents(),['0','0','0',...Array(10).fill('N/A')]);
  await press('history',1);
  assert.equal(await at('tbody tr').count(),6);
  await press('tab','rank');
  assert.match(await at('.ptRank p').innerText(),/Finish a full match/);
  await press('return');
  await tablet.waitFor({state:'detached'});
  assert.equal(new URL(page.url()).hash,'#stats');
  assert.equal(await at('#statsSample').inputValue(),'login');
  await page.setViewportSize({width:1440,height:960});
  await at('#statsSample').selectOption('short');
  await click('#openTablet');
  assert.equal(await pt('scope',1).getAttribute('aria-pressed'),'true');
  await press('scope',2);
  assert.match(await at('.ptSummary').innerText(),/60\.0%[\s\S]+5\s+MATCHES\s+19 KO/);
  await click('[data-pt="go"][data-val="rep"]');
  assert.equal(await pt('tab','rep').getAttribute('aria-pressed'),'true');
  await page.keyboard.press('Escape');
  await tablet.waitFor({state:'detached'});
  await at('#openTablet').waitFor();
  assert.deepEqual(errors,[]);
 }finally{await context.close()}
}
async function main(){
 const dir=resolve(__dirname,'../storyboard/dist');
 const server=createServer((req,res)=>{
  const path=req.url.slice(1),file=join(dir,'web',path);
  if(!/^(?:phone\/index\.html|art\/(?:[\w-]+\/)?[\w-]+\.(?:png|svg|webp))$/.test(path)||!existsSync(file))return res.writeHead(404).end();
  const mime={html:'text/html;charset=utf-8',svg:'image/svg+xml',png:'image/png',webp:'image/webp'};
  res.setHeader('Content-Type',mime[path.split('.').pop()]);
  res.end(readFileSync(file));
 });
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{
  await new Promise(ok=>server.listen(0,'127.0.0.1',ok));
  for(const url of [pathToFileURL(join(dir,'offline')).href+'/','http://127.0.0.1:'+server.address().port+'/']){
   await exercise(browser,url);
   console.log('PASS PvP handset and tablet, 5 pages, sort, forecasts, EQuestFax and return · '+(url.startsWith('http')?'web':'offline'));
  }
 }finally{server.close();await browser.close()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
