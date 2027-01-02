'use strict';
// Private messages and the tactical thread must never share a destination.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const portablePhone=require('./story-fixture.cjs');
const {chromium}=require('playwright-core');
// The scanner is a session log. It never becomes a message, a sound cue,
// a player identity, or a saved match record.
async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1366,height:930},hasTouch:true,reducedMotion:'reduce'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 await page.route(/^https?:/,route=>{errors.push('Unexpected network request');return route.abort()});
 page.setDefaultTimeout(10000);
 const at=sel=>page.locator(sel),click=sel=>at(sel).click();
 const inbox=()=>click('#dock [data-app=messages]');
 const radio=async()=>{await click('#apps [data-app=media]');await click('.wtFolder [data-app=radio]')};
 const nav=key=>at('#guardRadio [data-radio='+key+']');
 const field=()=>at('.grScene h3').textContent();
 const numbers=()=>at('.grDial span').textContent().then(s=>s.split(/\s/)[0]);
 const tally=()=>at('#guardRadio nav small').textContent();
 const score=n=>at('#kill').evaluate((button,n)=>{while(n--)button.click()},n);
 const alerts=()=>page.evaluate(()=>notices.map(n=>[n.kind,n.id,n.read,n.dismissed]));
 const capture=async name=>{
  if(process.env.IPEEL_CHEERS_PROOF)await at('#fit').screenshot({path:resolve(process.env.IPEEL_CHEERS_PROOF,build+'-'+name+'.png')});
 };
 const fits=async()=>{
  await at('#guardRadio img').evaluateAll(imgs=>Promise.all(imgs.map(img=>img.decode())));
  assert.equal(await at('#page').evaluate(p=>p.scrollHeight<=p.clientHeight&&p.scrollWidth<=p.clientWidth),true);
 };
 try{
  await page.clock.install({time:new Date('2027-01-15T13:05:10')});
  const file=resolve('storyboard/dist',build,'phone/index.html');
  await page.goto((build==='offline'?await portablePhone(page,file):pathToFileURL(file).href)+'#home');
  await at('#readTip').waitFor();
  await radio();
  assert.equal(await at('.grDial b').innerText(),'STANDBY','Opening mid-match never invents older cases');
  assert.equal(await at('.grIdle figure').count(),0);
  assert.equal(await at('.grBands small').count(),4);
  assert.doesNotMatch(await at('#guardRadio header').innerText(),/local simulation/i);
  assert.equal(await at('#guardRadio nav').isVisible(),false);
  await fits();await capture('standby');
  const initial=await alerts();
  await click('#kill');
  assert.equal(await numbers(),'#1');
  assert.match(await at('.grScene span').innerText(),/Killing blow 10 \/ Direct/);
  assert.deepEqual(await alerts(),initial);
  assert.equal(await at('.grDial i').count(),41);
  assert.equal(await at('#guardRadio.receiving').count(),0);
  assert.equal(await nav('older').isDisabled(),true);
  assert.equal(await nav('latest').isDisabled(),true);
  await fits();await capture('dispatch');
  await click('#death');
  assert.equal(await numbers(),'#1','Death does not add a report');
  await click('#boost');
  assert.equal(await numbers(),'#4');
  assert.equal(await tally(),'1 of 4 / This session');
  assert.equal(await at('.grCase dd').last().innerText(),'Unidentified');
  await nav('older').tap();
  assert.equal(await numbers(),'#3');
  assert.equal(await at('.grDial b').innerText(),'PLAYBACK');
  await click('#kill');
  assert.equal(await numbers(),'#3','New dispatches do not interrupt playback');
  assert.equal(await tally(),'3 of 5 / This session');
  await nav('newer').press('Enter');
  assert.equal(await numbers(),'#4');
  await nav('latest').click();
  assert.equal(await numbers(),'#5');
  assert.equal(await nav('newer').isDisabled(),true);
  assert.deepEqual(await alerts(),initial);
  assert.equal(await page.evaluate(()=>localStorage.getItem('ipeel.phone.milestones.v1')),null);
  await page.keyboard.press('Escape');
  assert.equal(await at('.wtFolder [data-app=radio]').evaluate(node=>node===document.activeElement),true);
  await click('#done');await inbox();await click('#openTeam');
  await page.fill('#reply input','Unsaved call');
  const before=await alerts();
  await score(5);
  assert.equal(await page.inputValue('#reply input'),'Unsaved call');
  assert.equal(await at('#feed>div').count(),2);
  assert.deepEqual(await alerts(),before);
  assert.equal(await at('#koText,#partnerPeek,[data-kind=cheer]').count(),0);
  await click('#back');
  assert.equal(await at('#inbox .fan').count(),0);
  await click('#done');
  const maps=['Warsong Gulch','Arathi Basin','Darkspear Islands','Alterac Valley'];
  for(const [i,name] of maps.entries()){
   await page.selectOption('#field',String(i));
   await click('#reset');
   const initial=await alerts();
   await score(1);await radio();
   assert.equal(await field(),name);
   assert.equal(await numbers(),'#'+(11+i));
   assert.match(await at('.grScene span').innerText(),/Killing blow 1 /);
   assert.deepEqual(await alerts(),initial);
   await fits();
   await click('#done');
  }
  await click('#power');await click('#kill');await click('#power');await radio();
  assert.equal(await numbers(),'#15');
  await nav('older').click();
  await score(33);
  assert.equal(await numbers(),'#48','An expired selection returns to the latest case');
  assert.equal(await tally(),'1 of 32 / This session');
  await at('#guardRadio').evaluate(root=>{
   const button=root.querySelector('[data-radio=older]');
   for(let i=0;i<33;i++)button.click();
  });
  assert.equal(await tally(),'32 of 32 / This session');
  assert.equal(await numbers(),'#17');
  assert.equal(await nav('older').isDisabled(),true);
  await nav('latest').click();
  await click('#endMatch');
  await at('#kill').dispatchEvent('click');
  assert.equal(await numbers(),'#48');
  assert.equal(await page.evaluate(()=>JSON.stringify(localStorage).includes('grand theft life')),false);
  await page.reload();await radio();
  assert.equal(await at('.grDial b').innerText(),'STANDBY');
  assert.equal(await at('.grCase .grScene').count(),0);
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · Guard Radio, 4 fields, playback, burst and session cap, no fan messages or draft changes');
 }finally{await page.close()}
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
  const openPhotos=async()=>{
   assert.equal(await preview.count(),0,'The fifth K.O. must not announce a new message');
   await tap('#dock [data-app=messages]');
   assert.equal(await at('#openPartner').getAttribute('data-unread'),'0');
   await tap('#openPartner');
  };
  await capture('home');
  await openPhotos();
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
   await boost(5);await openPhotos();await inspect(ko);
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
  const six=await milestones();
  assert.deepEqual(six.slice(0,5),five);
  assert.notEqual(six.at(-1).photo,five.at(-1).photo);
  await openPhotos();
  assert.match(await at('#pickContact b').innerText(),/Drog/);
  await tap('#returnTeam');await tap('#partner-1');
  assert.equal(await at('#partnerThread [data-milestone]').count(),5);
  await tap('#done');await settings();await at('#partnerEnabled').uncheck();
  await tap('#done');await tap('#reset');await boost(5);
  assert.deepEqual(await milestones(),six);
  assert.equal(await at('#alerts [data-kind=cheer],#partnerAlert').count(),0);
  await settings();await at('#partnerEnabled').check();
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
  assert.equal(await at('#inbox .fan').count(),0);
  await tap('#done');await tap('#apps [data-app=media]');await tap('.wtFolder [data-app=radio]');
  assert.equal(await at('#guardRadio nav small').innerText(),'1 of 32 / This session','Partner history and Guard Radio remain independent');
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
  console.log('PASS '+build+' · quiet partner milestones, sender and album, drafts, reload, muting and separate retention');
 }finally{await page.close()}
}
(async()=>{
 const b=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web']){await run(b,build);await chosenPortrait(b,build)}}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
