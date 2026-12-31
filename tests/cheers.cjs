'use strict';
// Private messages and the tactical thread must never share a destination.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const portablePhone=require('./story-fixture.cjs');
const {chromium}=require('playwright-core');
// The supporter at each portrait index has a stage name, independent of player data.
const fans=['Pip Finch','Nell Vale','Tarn Brass','Winnie Flint','Fenn Oak','Lua Bloom','Bolt Mox','Penny Zip',
 'Rok Iron','Rika Ash','Mort Gray','Vee Cinder','Horn Reed','Mika Dawn','Zim Echo','Nala Moon'];
async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1366,height:930},hasTouch:true,reducedMotion:'reduce'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('unexpected network request')});
 page.setDefaultTimeout(5000);
 await page.clock.install({time:new Date('2026-06-28T13:05:10')});
 const file=resolve('storyboard/dist',build,'phone/index.html');
 await page.goto((build==='offline'?await portablePhone(page,file):pathToFileURL(file).href)+'#home');
 await page.locator('#readTip').waitFor();
 const click=sel=>page.locator(sel).click();
 const alerts=()=>page.locator('#alerts .msg').allTextContents();
 const items=page.locator('#koThread article');
 const inbox=()=>click('#dock [data-app=messages]');
 const bursts=n=>page.evaluate(n=>Array.from({length:n},()=>{
  document.querySelector('#kill').click();
  const {from,cell,line,ko,photo}=kudos.latest();
  return {from,cell,line,ko,photo};
 }),n);
 const shown=()=>items.evaluateAll(rr=>rr.map(r=>Number(r.dataset.ko)));
 const fan=cell=>page.locator('#inbox .fan[data-cell="'+cell+'"]');
 await page.selectOption('#field','0');
 await click('#reset');
 const prior=await alerts();
 const [first]=await bursts(1);
 const card=await page.locator('#alerts [data-kind=cheer]').innerText();
 assert.match(card,/K\.O\. 1/);
 assert.ok(card.includes(fans[first.cell]));
 assert.doesNotMatch(card,/Simulated|Announcer|fiction/i);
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
 await inbox();
 assert.equal(await fan(first.cell).count(),1,'Fan history survives a new match');
 await click('#openTeam');await page.fill('#reply input','Unsaved call');
 const [second]=await bursts(1);
 await page.locator('#koText').tap();
 assert.ok((await items.last().innerText()).includes(second.line));
 await click('#returnTeam');await click('#openTeam');
 assert.equal(await page.inputValue('#reply input'),'Unsaved call');
 await click('#back');await click('#openCheers');
 await click('#back');await click('#openTeam');
 assert.equal(await page.inputValue('#reply input'),'Unsaved call');
 await click('#done');await click('#reset');
 await inbox();
 await click('#openTeam');assert.equal(await page.inputValue('#reply input'),'');
 await click('#done');
 // A death at four must not postpone the fifth K.O. photo.
 await page.reload();
 await click('#reset');
 await bursts(4);
 await click('#death');
 const [award,next]=await bursts(2);
 assert.equal(award.ko,5);
 assert.ok(award.photo>=12&&award.photo<=16);
 assert.equal(next.photo,undefined);
 // Choose the older of the two cards, leaving the newest one unread.
 const cheer=page.locator('#alerts [data-kind=cheer] [data-message]:visible');
 assert.equal(await cheer.count(),1);
 await cheer.press('ArrowRight');
 await cheer.tap();
 assert.deepEqual(await shown(),[5]);
 const photo=page.locator('#koThread .partnerSelfie');
 const id=await page.evaluate(cell=>romance.profiles[cell].name.toLowerCase(),award.cell)+'-'+award.photo;
 assert.equal(await photo.locator('img').getAttribute('data-shot'),id);
 await photo.tap();
 const full=page.locator('#partnerViewer .albumFrame img');
 assert.equal(await full.getAttribute('data-shot'),id);
 assert.equal(await full.evaluate(async img=>{await img.decode();return img.naturalWidth===img.naturalHeight}),true);
 await page.keyboard.press('Escape');
 await click('#back');
 assert.equal(await fan(award.cell).getAttribute('data-unread'),'0');
 assert.equal(await fan(next.cell).getAttribute('data-unread'),'1');
 assert.equal(await page.locator('#inbox .fan').count(),6);
 assert.doesNotMatch(await page.locator('#inbox').innerText(),/Simulated|Announcer|fiction/i);
 await click('#openCheers');
 assert.deepEqual(await shown(),[6]);
 assert.equal(await photo.count(),0);
 await click('#done');
 const visited=new Set();
 for(let field=0;field<4;field++){
  await page.reload();
  if(field===3){
   // Free the original portrait for the crowd and exclude the new partner.
   await click('#apps [data-app=settings]');
   await page.selectOption('#partnerRace','Human');
   await click('#done');
  }
  await page.selectOption('#field',String(field));
  await click('#reset');
  if(field===0)for(let i=0;i<5;i++)await click('#reset');
  const initial=await page.evaluate(()=>chat.map(m=>m.text));
  const partner=await page.evaluate(()=>romance.sender().cell);
  // 21 rounds of 15 supporters overflow every contact on the first field.
  const rows=await bursts(field===0?315:61);
  await click('#death');
  assert.deepEqual(await alerts(),rows.slice(-2).reverse().map(m=>m.line));
  assert.deepEqual(await page.evaluate(()=>chat.map(m=>m.text)),initial);
  const cells=rows.map(m=>m.cell);
  for(let i=0;i+15<=rows.length;i+=15)assert.equal(new Set(cells.slice(i,i+15)).size,15);
  const rewards=rows.filter(m=>m.ko%5===0).map(m=>m.photo);
  for(let i=0;i+5<=rewards.length;i+=5)assert.equal(new Set(rewards.slice(i,i+5)).size,5);
  assert.equal(new Set(rows.slice(0,60).map(m=>m.line)).size,60);
  for(const [i,m] of rows.entries()){
   assert.equal(m.ko,i+1);
   assert.ok(fans[m.cell]&&fans[m.cell]===m.from);
   visited.add(m.cell);
   assert.notEqual(m.cell,partner);
   if(m.ko%5===0)assert.ok(Number.isInteger(m.photo)&&m.photo>=12&&m.photo<=16);
   else assert.equal(m.photo,undefined);
   if(i)assert.notEqual(m.cell,rows[i-1].cell);
  }
  await inbox();
  assert.equal(await page.locator('#inbox .fan').count(),15);
  if(field===0)assert.equal(await page.locator('#inbox .letter').count(),20,'Older battles make way for new conversations');
  const latest=rows.at(-1).cell;
  assert.equal(await page.locator('#openCheers').getAttribute('data-cell'),String(latest));
  await click('#openCheers');
  const own=rows.filter(m=>m.cell===latest).slice(-20);
  assert.deepEqual(await shown(),own.map(m=>m.ko));
  assert.deepEqual(await items.locator('p').allTextContents(),own.map(m=>m.line));
  assert.equal(await photo.count(),own.filter(m=>m.photo!==undefined).length);
  await click('#returnTeam');await click('#openTeam');
  assert.equal(await page.locator('#feed>div').count(),2);
  await click('#done');
  await click('#reset');
  await inbox();
  await fan(latest).click();
  assert.deepEqual(await shown(),own.map(m=>m.ko));
  await click('#done');
 }
 assert.equal(visited.size,16);
 // Three distinct notifications for three rapid events. No replays after reset.
 await page.reload();
 await click('#reset');
 await inbox();
 await bursts(3);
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
 await inbox();
 await click('#openCheers');
 assert.equal((await shown()).at(-1),1);
 await page.reload();
 await inbox();
 assert.equal(await page.locator('#inbox .fan').count(),0,'Supporters stay in this session only');
 await click('#done');
 await click('#apps [data-app=settings]');
 await page.uncheck('#partnerCheers');
 await page.reload();
 await click('#reset');
 await click('#boost');await click('#boost');
 assert.equal(await page.locator('.ko strong').textContent(),'5');
 assert.equal(await page.locator('#alerts [data-kind=cheer]').count(),0);
 await inbox();
 assert.equal(await page.locator('#inbox .fan').count(),0);
 assert.equal(await page.locator('#openPartner').count(),1,'Muting supporters keeps partner texts enabled');
 assert.deepEqual(errors,[]);
 console.log('PASS '+build+' · per-fan threads, four fields, fifth K.O. photos across deaths, targeted badges, bursts and session privacy');
 await page.close();
}
(async()=>{
 const b=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web'])await run(b,build)}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
