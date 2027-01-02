'use strict';
// Run in fresh browser profiles using the generated site and the portable file.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const portablePhone=require('./story-fixture.cjs');
const {chromium}=require('playwright-core');

async function run(browser,build){
 const compact=build==='web';
 const page=await browser.newPage({viewport:compact?{width:320,height:680}:{width:1440,height:960},
  hasTouch:true,reducedMotion:compact?'reduce':'no-preference'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('Unexpected HTTP request')});
 page.setDefaultTimeout(10000);
 const at=s=>page.locator(s),tap=s=>at(s).tap();
 const feed=at('#partnerThread'),input=at('#loveInput');
 const count=()=>feed.locator(':scope > *').count();
 const sent=()=>feed.locator('.out p').allTextContents();
 const storage=key=>page.evaluate(key=>JSON.parse(localStorage.getItem(key)||'[]'),key);
 const resultKey='pingfist.phone.partner.history.v1',turnKey='ipeel.phone.turns.v1';
 const history=()=>storage(resultKey);
 const team=()=>page.evaluate(()=>chat.map(m=>m.text));
 const inbox=()=>tap('#dock [data-app=messages]');
 const pick=async cell=>{
  await tap('#portraitPicker [data-cell="'+cell+'"]');
  await tap('#choosePartner');
  assert.equal(await feed.getAttribute('data-cell'),String(cell));
  assert.equal(await input.isEditable(),true);
 };
 const waitForAnswer=async()=>{
  await page.clock.fastForward(1300);
  assert.equal(await at('#loveOptions>[data-prompt]').count(),2);
 };
 const quick=async key=>{
  await tap('#moreReplies');
  await at('#loveDrawer select').selectOption(String(Math.floor((key-1)/9)));
  await tap('[data-prompt="'+key+'"]');
 };
 try{
  await page.clock.install({time:new Date('2027-01-15T12:00:00')});
  const file=resolve('storyboard/dist',build,'phone/index.html');
  await page.goto((build==='offline'?await portablePhone(page,file):pathToFileURL(file).href)+'#home');
  await at('#readTip').waitFor();
  const initial=await team();
  await tap('#readTip');await tap('#choosePortrait');await pick(5);
  assert.equal((await sent()).length,0,'Choosing a portrait never sends');
  assert.equal(await at('#reply').count(),0);
  assert.doesNotMatch(await at('#page').innerText(),/simulated|fiction/i);
  const controls=await page.evaluate(()=>['back','returnTeam','pickContact','partnerSettings','done','moreReplies','loveInput','loveSend'].map(id=>{
   const node=document.getElementById(id),r=node.getBoundingClientRect();
   return node.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))?null:id;
  }).filter(Boolean));
  assert.deepEqual(controls,[],'Header and composer targets');
  await tap('#moreReplies');
  const prompts=new Set();
  for(let i=0;i<8;i++){
   const options=at('#loveDrawer [data-prompt]');
   assert.equal(await options.count(),9);
   for(const text of await options.allTextContents())prompts.add(text);
   await tap('#loveDrawer [aria-label="Next topic"]');
  }
  assert.equal(prompts.size,72);
  await page.keyboard.press('Escape');
  assert.equal(await at('#loveDrawer').count(),0);
  assert.equal((await sent()).length,0);
  await quick(19);
  assert.deepEqual(await sent(),['Send a selfie.']);
  assert.equal(await at('#loveSend').isDisabled(),true);
  await input.fill('Draft for later');
  await input.evaluate(n=>n.setSelectionRange(2,5));
  await waitForAnswer();
  assert.deepEqual(await input.evaluate(n=>[n.value,n.selectionStart,n.selectionEnd]),['Draft for later',2,5]);
  const answer=feed.locator('article.in').last();
  assert.match(await answer.locator('p').innerText(),/first take/);
  assert.match(await answer.locator('.partnerSelfie img').getAttribute('data-shot'),/^selene-0[78]$/);
  assert.equal(await feed.locator('p .partnerSelfie').count(),0);
  assert.deepEqual(await team(),initial);
  const original=await storage(turnKey);
  assert.equal(original.length,2);
  assert.ok(original.every(r=>r.voice==='Feminine'&&r.cell===5&&!r.text));
  const typed='Dinner? <img src=x> Private text';
  await input.fill(typed);
  await input.press('Enter');
  assert.deepEqual(await sent(),['Send a selfie.',typed]);
  assert.equal(await feed.locator('.out img').count(),0);
  await tap('#partnerThread .partnerSelfie');
  await page.clock.fastForward(1500);
  assert.equal(await at('#partnerViewer').count(),1);
  await page.keyboard.press('Escape');
  assert.equal(await count(),5,'Incoming reply appears when the photo closes');
  assert.match(await answer.locator('p').innerText(),/roses/);
  assert.equal(await answer.locator('img').getAttribute('data-shot'),'selene-11');
  assert.deepEqual(await storage(turnKey),original,'Custom exchanges are session only');
  assert.equal(await page.evaluate(text=>JSON.stringify(localStorage).includes(text),typed),false);
  await input.fill('Keep this draft');
  await tap('#partnerSettings');
  await at('#partnerVoice').selectOption('Masculine');
  await tap('#done');await inbox();await tap('#openPartner');
  assert.equal(await input.inputValue(),'Keep this draft');
  await quick(19);await waitForAnswer();
  assert.match(await answer.locator('p').innerText(),/guard duty/);
  assert.equal(await input.inputValue(),'Keep this draft');
  assert.deepEqual(await team(),initial);
  await page.reload();await inbox();await tap('#openPartner');
  assert.deepEqual(await sent(),['Send a selfie.','Send a selfie.']);
  assert.equal(await input.inputValue(),'');
  assert.equal(await feed.locator('article.in').count(),2);
  assert.match(await feed.locator('article.in p').first().innerText(),/first take/);
  assert.match(await answer.locator('p').innerText(),/guard duty/);
  // Switch contacts while a private reply is pending.
  await input.fill('Dinner tonight?');await tap('#loveSend');
  await tap('#pickContact');await pick(2);
  await page.clock.fastForward(1400);
  assert.equal(await count(),1);
  assert.equal(await input.inputValue(),'');
  assert.equal(await at('#reply').count(),0);
  await tap('#returnTeam');await tap('#partner-5');
  assert.equal(await input.count(),0);
  assert.equal(await feed.locator('article.in').count(),2,'No late answer to a former partner');
  await tap('#returnTeam');await tap('#openPartner');
  // Both editors share a draft. OK and toggling never send.
  await tap('#typeKeys');
  const key=letter=>tap('#loveKeyboard [data-key="'+letter+'"]');
  await key('Shift');await key('h');await key('Shift');await key('i');
  await key(' ');await key('!');await key('Del');await key('OK');
  assert.equal(await input.inputValue(),'Hi ');
  assert.equal((await sent()).length,0);
  await input.fill('Hi 👋');await tap('#typeKeys');await key('Del');await key('OK');
  assert.equal(await input.inputValue(),'Hi ');
  for(const [msg,pattern] of [['update',/Bridge at sunset/],['mission',/lasted nine seconds/]]){
   await input.fill(msg);await tap('#loveSend');await waitForAnswer();
   assert.doesNotMatch(await answer.locator('p').innerText(),pattern);
   assert.equal(await answer.locator('img').count(),0);
  }
  await input.fill('A date?');await tap('#loveSend');await waitForAnswer();
  assert.match(await answer.locator('p').innerText(),/Bridge at sunset/);
  await input.fill('Miss me!');await input.press('Enter');await waitForAnswer();
  assert.match(await answer.locator('p').innerText(),/lasted nine seconds/);
  // Keep the same composer and contact visible while browsing a full thread.
  for(let i=0;i<11;i++){
   await input.fill(i===10?'a'.repeat(150):'Round '+i);
   await input.press('Enter');
   await waitForAnswer();
  }
  assert.equal(await count(),20);
  assert.equal((await sent()).length,10);
  const fixed=()=>page.evaluate(()=>[el('pickContact'),el('loveInput')].map(n=>n.getBoundingClientRect().y));
  const before=await fixed();
  const dimensions=await feed.evaluate(n=>{
   const bottom=n.scrollHeight-n.scrollTop-n.clientHeight;
   n.scrollTop=0;
   return [n.scrollHeight>n.clientHeight,n.scrollWidth<=n.clientWidth,Math.abs(bottom)<=1];
  });
  assert.deepEqual(dimensions,[true,true,true]);
  assert.deepEqual(await fixed(),before);
  await tap('#done');await inbox();
  assert.equal(await at('#inbox .romantic').count(),2);
  await tap('#openTeam');
  assert.deepEqual(await team(),initial);
  assert.equal(await page.inputValue('#reply input'),'');
  await tap('#done');
  // Isolate final scores from the separate five-K.O. milestones tested in cheers.
  await tap('#apps [data-app=settings]');
  await at('#partnerCheers').uncheck();
  await tap('#done');
  // Unknown deaths on the opening nine are not zero. New game starts a clean counter.
  const finish=async(n,death=false,restart=true)=>{
   if(restart)await tap('#reset');
   if(death)await tap('#death');
   await at('#kill').evaluate((node,n)=>{for(let i=0;i<n;i++)node.click()},n);
   const length=(await history()).length;
   await tap('#endMatch');await at('#endMatch').dispatchEvent('click');
   const saved=await history();
   assert.equal(saved.length,length+1,'One result per match');
   return saved.at(-1);
  };
  for(const row of [await finish(2,false,false),await finish(10),await finish(11,true)]){
   assert.ok(row.photo>=9&&row.photo<=11);
   assert.equal(row.deaths,undefined);
  }
  const photos=[];
  for(let i=0;i<6;i++){
   const row=await finish(11+i);
   assert.equal(row.deaths,0);
   assert.equal(row.ko,11+i);
   assert.ok(row.photo>=17&&row.photo<=21);
   assert.match(row.text,/not a single death/);
   photos.push(row.photo);
   if(i===1)await page.reload();
  }
  assert.equal(new Set(photos.slice(0,5)).size,5);
  assert.notEqual(photos[4],photos[5]);
  await tap('#partnerAlert');
  assert.equal(await feed.locator('article').last().locator('img').getAttribute('data-shot'),'bram-'+photos[5]);
  await feed.locator('article').last().locator('.partnerSelfie').tap();
  assert.match(await at('#partnerViewer footer').innerText(),/Flawless/);
  await page.keyboard.press('Escape');
  await tap('#done');await page.reload();await inbox();await tap('#openPartner');
  assert.equal(await feed.locator('.squarePhoto').count(),6);
  // A frame number alone must not promote malformed or unverified records.
  await page.evaluate(key=>{
   const last=JSON.parse(localStorage.getItem(key)).at(-1);
   localStorage.setItem(key,JSON.stringify([undefined,1,null,'0'].map(deaths=>({...last,deaths})).concat({...last,ko:10})));
  },resultKey);
  await page.reload();await inbox();await tap('#openPartner');
  assert.equal(await feed.locator('.squarePhoto').count(),0);
  assert.equal(await feed.locator('.legacyPhoto').count(),5);
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · local drafts, 72 prompts, Aa, whole words, 2 voices, viewer, privacy, 20 messages, 10/11 and flawless photos');
 }finally{await page.close()}
}
(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
