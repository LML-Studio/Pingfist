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
   // Keep both portrait controls automatic for the full fan-deck test.
   await click('#apps [data-app=settings]');
   await page.selectOption('#playerRace','Human');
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
async function chosenPortrait(browser,build){
 const page=await browser.newPage({hasTouch:true,reducedMotion:'reduce',
  viewport:build==='web'?{width:1440,height:940}:{width:320,height:680}});
 page.setDefaultTimeout(10000);
 const errors=[];
 page.on('pageerror',error=>errors.push(error.message));
 page.on('requestfailed',request=>errors.push(request.resourceType()));
 await page.route(/^https?:/,route=>{errors.push('Unexpected network request');return route.abort()});
 const at=s=>page.locator(s),tap=s=>at(s).tap();
 const capture=async name=>{
  if(process.env.IPEEL_CHEERS_PROOF)await at('#fit').screenshot({path:resolve(process.env.IPEEL_CHEERS_PROOF,build+'-'+name+'.png')});
 };
 const milestones=()=>page.evaluate(()=>JSON.parse(localStorage.getItem('ipeel.phone.milestones.v1')||'[]'));
 const results=()=>page.evaluate(()=>JSON.parse(localStorage.getItem('pingfist.phone.partner.history.v1')||'[]'));
 const boost=async n=>{
  await page.clock.runFor(50);
  await at('#kill').evaluate((button,n)=>{while(n--)button.click()},n);
 };
 const settings=()=>tap('#apps [data-app=settings]');
 const album=async()=>{
  await tap('#apps [data-app=photos]');await tap('#openPartnerAlbum');
  await at('#partnerRoll').waitFor();
  assert.ok(await at('#page').evaluate(node=>node.scrollWidth<=node.clientWidth&&node.scrollHeight<=node.clientHeight));
 };
 const portrait=async node=>{
  assert.equal(await node.locator('.partnerPortrait').getAttribute('data-race'),'Human');
  assert.equal(await node.locator('.partnerPortrait').getAttribute('data-gender'),'Female');
 };
 const inspect=async ko=>{
  const row=(await milestones()).at(-1);
  assert.equal(row.ko,ko);
  assert.equal(row.cell,1);
  assert.ok(row.photo>=12&&row.photo<=16);
  const message=at('#partnerThread [data-milestone="'+ko+'"]');
  await portrait(message);
  assert.ok((await message.innerText()).includes(ko+' K.O.s!'));
  const photo=message.locator('.partnerSelfie');
  assert.equal(await photo.locator('img').getAttribute('data-shot'),'mira-'+row.photo);
  await photo.tap();
  assert.equal(await at('#partnerViewer header strong').textContent(),'Mira ♥');
  assert.equal(await at('#partnerViewer .albumFrame img').getAttribute('data-shot'),'mira-'+row.photo);
  await at('#partnerViewer .albumFrame img').evaluate(img=>img.decode());
  assert.equal(await at('#partnerViewer footer small').innerText(),'Milestone · '+ko+' K.O.s');
  if(ko===20)await capture('attachment');
  await page.keyboard.press('Escape');
 };
 try{
  const now=new Date('2027-01-15T12:00:00');
  await page.clock.install({time:now});
  await page.clock.pauseAt(new Date(+now+60000));
  const file=resolve('storyboard/dist',build,'phone/index.html');
  await page.goto((build==='offline'?await portablePhone(page,file):pathToFileURL(file).href)+'#home');
  await page.clock.runFor(1500);
  await tap('#readTip');await tap('#choosePortrait');await tap('#portraitPicker [data-cell="1"]');
  await tap('#choosePartner');await tap('#done');
  await settings();
  if(build==='offline')await tap('button[data-theme=Dusk]');
  assert.equal(await page.inputValue('#playerRace'),'Gnome');
  assert.match(await at('#milestoneHint').innerText(),/Mira/);
  await tap('#done');await tap('#reset');
  await boost(4);await tap('#death');await boost(1);
  const preview=at('#partnerAlert');
  assert.match(await preview.innerText(),/Mira/);await portrait(preview);
  await capture('home');
  await preview.tap();
  assert.equal(await at('#pickContact b').innerText(),'Mira ♥');
  await inspect(5);
  const draft=at('#loveInput');
  await draft.fill('Still typing');
  await draft.evaluate(input=>input.setSelectionRange(5,5));
  await boost(5);
  assert.deepEqual(await draft.evaluate(input=>[input===document.activeElement,input.selectionStart,input.value]),[true,5,'Still typing']);
  await inspect(10);
  await tap('#done');
  for(const ko of [15,20,25]){
   await boost(5);await preview.tap();await inspect(ko);
   if(ko===20)await capture('thread');
   await tap('#done');
  }
  const five=await milestones();
  assert.equal(five.length,5);
  assert.equal(new Set(five.map(r=>r.photo)).size,5);
  assert.deepEqual(await results(),[]);
  await tap('#endMatch');
  assert.equal((await results()).length,1);
  await page.reload();
  assert.deepEqual(await milestones(),five);
  assert.ok(await preview.isHidden(),'A reload never replays an earned photo');
  await album();
  const photos=at('#partnerRoll img');
  assert.equal(await photos.count(),6);
  assert.ok(await photos.evaluateAll(imgs=>imgs.every(i=>i.dataset.shot.startsWith('mira-'))));
  await capture('album');
  await photos.nth(1).tap();
  assert.equal(await at('#partnerViewer header strong').innerText(),'Mira ♥');
  await page.keyboard.press('Escape');await page.keyboard.press('Escape');
  assert.ok(await at('#openPartnerAlbum').isVisible());
  await tap('#done');await settings();
  await at('#partnerRace').selectOption('Orc');await at('#partnerGender').selectOption('Auto');
  await tap('#done');await tap('#reset');await boost(5);
  assert.match(await preview.innerText(),/Drog/);
  const six=await milestones();
  assert.deepEqual(six.slice(0,5),five);
  assert.notEqual(six.at(-1).photo,five.at(-1).photo);
  await preview.tap();await tap('#returnTeam');await tap('#partner-1');
  assert.equal(await at('#partnerThread [data-milestone]').count(),5);
  await tap('#done');await settings();await at('#partnerEnabled').uncheck();
  await tap('#done');await tap('#reset');await boost(5);
  assert.deepEqual(await milestones(),six);
  await tap('#alerts [data-kind=cheer]:visible [data-message]');
  assert.equal(await at('#koThread .squarePhoto').count(),1);
  await tap('#done');await settings();await at('#partnerEnabled').check();
  await at('#partnerCheers').uncheck();await tap('#done');
  await tap('#reset');await boost(5);
  assert.deepEqual(await milestones(),six);
  assert.equal(await at('#alerts [data-kind=cheer]').count(),0);
  await settings();await at('#partnerCheers').check();await tap('#done');
  await tap('#reset');await boost(110);
  assert.equal((await milestones()).length,20);
  assert.equal((await milestones()).at(-1).ko,110);
  await album();
  assert.equal(await photos.count(),12);await tap('#turnAlbum');
  assert.equal(await photos.count(),8);await tap('#turnAlbum');
  await tap('#done');await settings();await tap('#clearCheers');await tap('#cheerCancel');
  assert.equal((await milestones()).length,20);
  await tap('#clearCheers');await tap('#cheerConfirm');
  assert.deepEqual(await milestones(),[]);assert.equal((await results()).length,1);
  await tap('#done');await tap('#reset');await boost(5);
  await settings();await tap('#partnerClear');await tap('#partnerConfirm');
  assert.deepEqual(await milestones(),[]);assert.deepEqual(await results(),[]);
  await tap('#done');await tap('#dock [data-app=messages]');
  assert.equal(await at('#inbox .fan').count(),4,'Deleting partner history keeps fan messages');
  assert.equal(await page.evaluate(()=>JSON.stringify(localStorage).includes('Still typing')),false);
  assert.equal(await page.evaluate(()=>chat.some(m=>m.from==='You')),false);
  // Discard damaged rows. Never use a stored sender name, line or image URL.
  await page.evaluate(row=>{
   const bad=[{ko:4},{cell:99},{time:'never'},{photo:17},{voice:''}].map(patch=>({...row,...patch}));
   localStorage.setItem('ipeel.phone.milestones.v1',JSON.stringify([null,...bad,
    {...row,name:'Invalid',text:'Invalid',src:'https://invalid.test/dont-fetch'}]));
  },five[0]);
  await page.reload();await album();
  assert.equal(await photos.count(),1);
  assert.equal(await photos.first().getAttribute('data-shot'),'mira-'+five[0].photo);
  assert.equal(await at('#partnerRoll button span').first().innerText(),'Mira');
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · partner milestones, sender and album, drafts, reload, automatic fallback, muting and separate retention');
 }finally{await page.close()}
}
(async()=>{
 const b=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web']){await run(b,build);await chosenPortrait(b,build)}}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
