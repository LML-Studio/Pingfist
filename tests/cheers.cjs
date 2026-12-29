'use strict';
// Private messages and the tactical thread must never share a destination.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1366,height:930},hasTouch:true,reducedMotion:'reduce'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('unexpected network request')});
 page.setDefaultTimeout(5000);
 await page.clock.install({time:new Date('2026-06-28T13:05:10')});
 await page.goto(pathToFileURL(resolve('storyboard/dist',build,'phone/index.html')).href);
 await page.locator('#readTip').waitFor();
 const click=sel=>page.locator(sel).click();
 const alerts=()=>page.locator('#alerts .msg').allTextContents();
 const items=page.locator('#koThread article');
 const log=async()=>{
  await click('#dock [data-app=messages]');
  await click('#openCheers');
 };
 await page.selectOption('#field','0');
 await click('#reset');
 const prior=await alerts();
 await click('#kill');
 assert.match(await page.locator('#alerts [data-kind=cheer]').innerText(),/Simulated · K.O. 1/);
 await click('#alerts [data-kind=cheer] [data-message]');
 assert.equal(await items.count(),1);
 assert.equal(await page.locator('#reply').count(),0);
 await click('#ally');
 assert.equal(await items.count(),1);
 await click('#back');await click('#openTeam');
 assert.equal(await page.locator('#feed>div').count(),3);
 await click('#done');
 await click('#reset');
 assert.deepEqual(await alerts(),prior);
 await click('#dock [data-app=messages]');
 await click('#openTeam');await page.fill('#reply input','Unsaved call');
 await click('#kill');
 await page.locator('#koText').tap();
 assert.equal(await items.count(),1);
 await click('#returnTeam');await click('#openTeam');
 assert.equal(await page.inputValue('#reply input'),'Unsaved call');
 await click('#back');await click('#openCheers');
 await click('#back');await click('#openTeam');
 assert.equal(await page.inputValue('#reply input'),'Unsaved call');
 await click('#done');await click('#reset');
 await click('#dock [data-app=messages]');
 await click('#openTeam');assert.equal(await page.inputValue('#reply input'),'');
 await click('#done');
 for(const [field,n] of [9,14,14,39].entries()){
  await page.selectOption('#field',String(field));
  await click('#reset');
  const initial=await alerts();
  const rows=await page.evaluate(()=>Array.from({length:61},()=>{
   document.querySelector('#kill').click();
   const {from,line}=kudos.latest();
   return [from,line];
  }));
  await click('#death');
  assert.deepEqual(await alerts(),rows.slice(-2).reverse().map(([,line])=>line));
  assert.deepEqual(await page.evaluate(()=>chat.map(m=>m.text)),initial.reverse());
  await log();
  assert.equal(await items.count(),20);
  const visible=await items.evaluateAll(rr=>rr.reverse().map(r=>[r.querySelector('strong').textContent,r.querySelector('p').textContent]));
  assert.deepEqual(visible,rows.slice(-20));
  const players=rows.map(([name])=>name),lines=rows.map(([,line])=>line);
  assert.ok(!players.includes('You'));
  assert.equal(new Set(players.slice(0,n)).size,n);
  assert.equal(new Set(players).size,n);
  assert.equal(new Set(lines.slice(0,60)).size,60);
  for(let i=1;i<rows.length;i++){
   assert.notEqual(lines[i-1],lines[i]);
   assert.notEqual(players[i-1],players[i]);
  }
  await click('#kill');
  assert.equal(await items.count(),20);
  await click('#returnTeam');await click('#openTeam');
  assert.equal(await page.locator('#feed>div').count(),2);
  await click('#done');
  await click('#reset');
  await log();
  assert.equal(await items.count(),0);
  await click('#done');
 }
 // Three distinct notifications for three rapid events. No replays after reset.
 await click('#dock [data-app=messages]');
 await page.evaluate(()=>{for(let i=0;i<3;i++)document.querySelector('#kill').click()});
 const note=page.locator('#koText');
 assert.match(await note.innerText(),/K.O. 1/);
 await page.clock.fastForward(870);
 assert.match(await note.innerText(),/K.O. 2/);
 await page.clock.fastForward(1600);
 assert.match(await note.innerText(),/K.O. 3/);
 await click('#reset');await page.clock.fastForward(5000);
 assert.equal(await note.isVisible(),false);
 await click('#power');await click('#kill');
 assert.equal(await page.locator('#alerts [data-kind=cheer]').isVisible(),true);
 assert.equal(await note.isVisible(),false);
 await click('#power');
 await log();
 assert.equal(await items.count(),1);
 await page.reload();await log();assert.equal(await items.count(),0);
 assert.deepEqual(errors,[]);
 console.log('PASS '+build+' · private K.O. texts, 60 unique lines, four pools, bursts, team separation, death, reset and reload');
 await page.close();
}
(async()=>{
 const b=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web'])await run(b,build)}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
