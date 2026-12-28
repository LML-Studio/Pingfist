'use strict';
// Exercise the finished phone through its controls. No live match or account is needed.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

const races=['Human','Dwarf','Night Elf','Gnome','Orc','Undead','Tauren','Troll'];
const reactions={
 breakup:/break up|dumping|over between|breaking up/i,
 unimpressed:/waiting to be impressed|yawn|seen better|expecting more/i,
 impressed:/impressed|impressive|proud|wow/i,
 swooning:/swoon|knees|marry|faint/i
};

async function run(browser,build){
 const viewport=build==='web'?{width:320,height:640}:{width:1366,height:768};
 const page=await browser.newPage({viewport,hasTouch:true,reducedMotion:'reduce'});
 const errors=[];
 page.setDefaultTimeout(5000);
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()+' '+r.failure().errorText));
 const find=s=>page.locator(s);
 const click=s=>find(s).click();
 const settings=()=>click('#apps [data-app=settings]');
 const messages=()=>click('#dock [data-app=messages]');
 const choose=(id,value)=>find('#'+id).selectOption(value);
 const feed=()=>find('#feed>div>span').allTextContents();
 const alerts=()=>find('#alerts .msg').allTextContents();
 const items=find('#partnerThread article');
 const end=find('#endMatch');
 const score=async n=>assert.equal(await find('.ko strong').textContent(),String(n));
 const portrait=async(container,race,gender)=>{
  const face=container.locator('.partnerPortrait');
  assert.equal(await face.isVisible(),true);
  assert.equal(await face.getAttribute('data-race'),race);
  assert.equal(await face.getAttribute('data-gender'),gender);
  // The 4 x 4 artwork pairs male and female portraits in each race's row.
  const tile=races.indexOf(race)*2+Number(gender==='Female');
  const crop=await face.evaluate(node=>{
   const style=getComputedStyle(node,'::after');
   if(style.backgroundImage==='none')return [];
   return [style.backgroundPositionX,style.backgroundPositionY].map(p=>Math.round(parseFloat(p)*3/100));
  });
  assert.deepEqual(crop,[tile%4,Math.floor(tile/4)],gender+' '+race+' artwork');
  return face;
 };
 const fits=async selector=>{
  const excess=await find(selector).evaluate(node=>node.scrollWidth-node.clientWidth);
  assert.ok(excess<=1,selector+' has '+excess+'px horizontal overflow at '+viewport.width);
 };
 try{
  // Serve only local build assets to an isolated web origin. Reject any outbound requests.
  const root=resolve(__dirname,'../storyboard/dist',build),origin='https://pingfist.test/';
  const url=build==='web'?origin+'phone/index.html':pathToFileURL(resolve(root,'phone/index.html')).href;
  await page.route(/^https?:/,route=>{
   const request=route.request(),file=request.url().slice(origin.length);
   if(build==='web'&&request.method()==='GET'&&request.url().startsWith(origin)&&
     /^(?:phone\/index\.html|art\/[\w-]+\.(?:png|svg))$/.test(file)){
    return route.fulfill({path:resolve(root,file)});
   }
   errors.push('Unexpected '+request.method()+' request');
   return route.abort();
  });
  await page.goto(url);
  await end.waitFor();
  const startingScore=await find('.ko strong').textContent();
  assert.match(await end.innerText(),/End match/i);
  await messages();
  await click('#openPartner');
  assert.equal(await items.count(),0,'The starting score must not generate a text');
  await click('#partnerSettings');
  assert.equal(await find('#partnerEnabled').isChecked(),true);
  assert.equal(await page.inputValue('#partnerRace'),'Auto');
  assert.equal(await page.inputValue('#partnerGender'),'Auto');
  await portrait(find('#partnerPreview'),'Gnome','Male');

  // Compare the rendered portraits, including the actual atlas crop, across all 16 choices.
  const portraits=new Set();
  for(const race of races){
   await choose('playerRace',race);
   for(const gender of ['Female','Male']){
    await choose('playerGender',gender);
    const face=await portrait(find('#partnerPreview'),race,gender==='Male'?'Female':'Male');
    portraits.add((await face.screenshot()).toString('base64'));
    await fits('#page');
   }
  }
  assert.equal(portraits.size,16,'Every race and gender should have distinct artwork');
  await choose('playerRace','Gnome');
  await choose('playerGender','Female');
  await click('#done');

  let partner=['Gnome','Male'];
  const history=[];
  for(const [ko,tier] of [[0,'breakup'],[1,'unimpressed'],[4,'unimpressed'],[5,'impressed'],[10,'impressed'],[11,'swooning']]){
   if(ko===1){
    await settings();
    await choose('playerRace','Night Elf');
    await choose('playerGender','Male');
    partner=['Night Elf','Female'];
    await portrait(find('#partnerPreview'),...partner);
    await click('#done');
   }
   if(ko===5){
    await settings();
    await choose('partnerRace','Troll');
    await portrait(find('#partnerPreview'),'Troll','Female');
    await choose('partnerGender','Male');
    partner=['Troll','Male'];
    await portrait(find('#partnerPreview'),...partner);
    await click('#done');
   }
   if(ko===4)await choose('team','H');
   else if(ko===10)await choose('field','3');
   else await click('#reset');
   await score(0);
   assert.equal(await end.isEnabled(),true);
   assert.equal(await find('#partnerAlert').isVisible(),false);
   const prior=await alerts();
   assert.equal(prior.length,2);
   if(ko===10){
    for(let i=0;i<3;i++)await click('#boost');
   }else{
    for(let i=0;i<ko;i++)await click('#kill');
   }
   if(ko===5||ko===11){
    await click('#death');
    assert.equal(await find('.meter').getAttribute('aria-valuenow'),'0');
   }
   await score(ko);
   assert.equal(await find('#partnerAlert').isVisible(),false,'Only ending a match triggers a text');
   if(ko===4)await click('#pageTwo');
   if(ko===11){
    await messages();
    await page.fill('#reply input','Unsent team draft');
   }
   if(ko===0)await end.press('Enter');
   else await end.click();
   assert.equal(await end.isDisabled(),true);
   // Replay the event directly to exercise the match guard even on a disabled button.
   await end.dispatchEvent('click');
   await find('#kill').dispatchEvent('click');
   await score(ko);
   assert.deepEqual(await alerts(),prior);
   if(ko===4){
    assert.equal(await find('#partnerPeek').isVisible(),true);
    await click('#pageOne');
    assert.equal(await find('#partnerPeek').isVisible(),false,'Only the Home alert should remain');
   }
   const notice=find(ko===11?'#partnerPeek':'#partnerAlert');
   assert.match(await notice.innerText(),/simulated/i);
   await portrait(notice,...partner);
   const preview=await notice.textContent();
   if(ko===1){
    await page.getByRole('button',{name:'Dismiss partner notification'}).click();
    assert.equal(await notice.isVisible(),false);
    await messages();
    await click('#openPartner');
   }else await notice.tap();
   assert.match(await find('#page').innerText(),/simulated/i);
   assert.equal(await find('#reply').count(),0,'The private thread cannot send to the team');
   const latest=items.first();
   await portrait(latest,...partner);
   const line=await latest.locator('p').innerText();
   assert.match(line,new RegExp('\\b'+ko+' K\\.O\\.'));
   assert.match(line,reactions[tier]);
   assert.ok(preview.includes(line),'The preview must match the saved message');
   history.unshift([String(ko),tier,line]);
   const actual=await items.evaluateAll(rows=>rows.map(r=>[r.dataset.ko,r.dataset.tier,r.querySelector('p').innerText]));
   assert.deepEqual(actual,history,'Exactly one new text per match, with earlier messages intact');
   await portrait(items.last(),'Gnome','Male');
   await fits('#partnerThread');
   await fits('body');
   await click('#returnTeam');
   if(ko===11){
    assert.equal(await page.inputValue('#reply input'),'Unsent team draft');
    assert.equal(await find('#reply input').isEditable(),false);
    assert.equal(await find('#reply button').isDisabled(),true);
    await find('#reply').evaluate(form=>form.requestSubmit());
   }
   assert.deepEqual(await feed(),prior.slice().reverse(),'No team sends');
   await click('#openCheers');
   assert.equal(await find('#koThread article').count(),ko,'K.O. cheers remain separate');
   await click('#done');
  }

  // Settings survive a reload. Scores, drafts and private messages belong to this visit.
  const stored=await page.evaluate(()=>[...Object.values(localStorage),...Object.values(sessionStorage)].join(' '));
  for(const [,,line] of history)assert.ok(!stored.includes(line),'Private messages must stay out of browser storage');
  await page.reload();
  await score(startingScore);
  await messages();
  assert.equal(await page.inputValue('#reply input'),'');
  await click('#openPartner');
  assert.equal(await items.count(),0);
  await click('#done');
  await settings();
  for(const [id,value] of Object.entries({playerRace:'Night Elf',playerGender:'Male',partnerRace:'Troll',partnerGender:'Male'})){
   assert.equal(await page.inputValue('#'+id),value);
  }
  await portrait(find('#partnerPreview'),...partner);
  await find('#partnerEnabled').uncheck();
  await page.reload();
  await settings();
  assert.equal(await find('#partnerEnabled').isChecked(),false);
  await click('#done');
  await click('#reset');
  await click('#kill');
  await end.click();
  assert.equal(await find('#partnerAlert').isVisible(),false);
  await settings();
  await find('#partnerEnabled').check();
  await click('#done');
  await messages();
  await click('#openPartner');
  assert.equal(await items.count(),0,'Re-enabling cannot backfill a muted result');
  await click('#reset');
  await end.click();
  await click('#partnerAlert');
  assert.equal(await items.count(),1);
  await portrait(items.first(),...partner);
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · private partner texts, all tier boundaries, death, duplicate, reset, 16 portraits, overrides and mute');
 }finally{await page.close()}
}

(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
