'use strict';
// Exercise the finished phone through its controls. No live match or account is needed.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

const races=['Human','Dwarf','Night Elf','Gnome','Orc','Undead','Tauren','Troll'];
const template=line=>line.replace(/\d+ K\.O\.s?/,'{score}');

async function run(browser,build){
 const viewport=build==='web'?{width:320,height:640}:{width:1366,height:768};
 const context=await browser.newContext({viewport,hasTouch:true,reducedMotion:'reduce'});
 const page=await context.newPage();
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
 const thread=find('#partnerThread');
 const items=find('#partnerThread article');
 const history=[],examples=[];
 const historyKey='pingfist.phone.partner.history.v1';
 const stored=()=>page.evaluate(key=>JSON.parse(localStorage.getItem(key)||'[]'),historyKey);
 const readThread=(articles=items)=>articles.evaluateAll(rows=>rows.map(row=>{
  const {race,gender}=row.querySelector('.partnerPortrait').dataset;
  return {ko:row.dataset.ko,tier:row.dataset.tier,race,gender,
   sender:row.querySelector('strong').textContent,score:row.querySelector('.partnerScore').textContent,
   line:row.querySelector('p').textContent};
 }));
 const atBottom=async()=>{
  const gap=await thread.evaluate(node=>node.scrollHeight-node.clientHeight-node.scrollTop);
  assert.ok(Math.abs(gap)<=1,'Open at the most recent text');
 };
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
   if(style.backgroundImage==='none'||style.backgroundSize!=='400% 400%')return [];
   return [style.backgroundPositionX,style.backgroundPositionY].map(p=>Math.round(parseFloat(p)*3/100));
  });
  assert.deepEqual(crop,[tile%4,Math.floor(tile/4)],gender+' '+race+' artwork');
  return face;
 };
 const selfie=async(row,race,gender)=>{
  const button=row.locator('.partnerSelfie');
  const face=await portrait(row,race,gender);
  const small=await face.boundingBox();
  assert.equal(await button.getAttribute('aria-expanded'),'false');
  await button.click();
  assert.equal(await button.getAttribute('aria-expanded'),'true');
  await portrait(row,race,gender);
  const large=await face.boundingBox(),frame=await thread.boundingBox();
  assert.ok(large.width>small.width*1.5&&Math.abs(large.width-large.height)<1,'Enlarge a square selfie');
  const top=large.y-frame.y,bottom=frame.height-top-large.height;
  assert.ok(top>=-1&&bottom>=-1,'Selfie clipped at '+page.viewportSize().width+'px. Margins '+top+' and '+bottom);
  const pixels=await face.evaluate(async node=>{
   const image=new Image();
   image.src=getComputedStyle(node,'::after').backgroundImage.slice(5,-2);
   await image.decode();
   return Math.min(image.naturalWidth,image.naturalHeight)/4;
  });
  assert.ok(pixels>=large.width,'The source tile should cover the enlarged selfie without upscaling');
  await button.click();
  assert.equal(await button.getAttribute('aria-expanded'),'false');
  assert.equal((await face.boundingBox()).width,small.width);
 };
 const checkResult=async(ko,tier,partner)=>{
  await portrait(items.last(),...partner);
  const actual=await readThread();
  const latest=actual.at(-1);
  assert.equal(latest.ko,String(ko));
  assert.equal(latest.tier,tier);
  assert.match(latest.sender,/\p{L}/u);
  const count=new RegExp('\\b'+ko+' K\\.O\\.');
  assert.match(latest.score,count);
  assert.match(latest.line,count);
  assert.ok(latest.line.length>25&&!latest.line.includes('{score}'));
  examples.push([tier,template(latest.line)]);
  history.push(latest);
  if(history.length>20)history.shift();
  assert.deepEqual(actual,history,'Keep the last 20 results in match order with the original sender');
  assert.equal((await stored()).length,history.length,'One saved result per match, up to 20');
  await atBottom();
  return latest.line;
 };
 const fits=async selector=>{
  const excess=await find(selector).evaluate(node=>node.scrollWidth-node.clientWidth);
  assert.ok(excess<=1,selector+' has '+excess+'px horizontal overflow at '+viewport.width);
 };
 try{
  // Serve only local build assets to an isolated web origin. Reject any outbound requests.
  const root=resolve(__dirname,'../storyboard/dist',build),origin='https://pingfist.test/';
  const url=build==='web'?origin+'phone/index.html':pathToFileURL(resolve(root,'phone/index.html')).href;
  await context.route(/^https?:/,route=>{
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
   const line=await checkResult(ko,tier,partner);
   assert.ok(preview.includes(line),'The preview must match the saved message');
   await portrait(items.first(),'Gnome','Male');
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

  // Results and choices survive a reload. The team draft and live tally reset.
  const saved=await stored();
  assert.ok(!JSON.stringify(saved).includes('Unsent team draft'));
  await page.reload();
  await score(startingScore);
  await messages();
  assert.equal(await page.inputValue('#reply input'),'');
  await click('#openPartner');
  assert.deepEqual(await readThread(),history);
  await atBottom();
  await portrait(items.first(),'Gnome','Male');
  await portrait(items.nth(1),'Night Elf','Female');
  await portrait(items.last(),...partner);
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
  assert.deepEqual(await stored(),saved,'Muting leaves the previous results intact');
  await settings();
  await find('#partnerEnabled').check();
  await click('#done');
  await messages();
  await click('#openPartner');
  assert.deepEqual(await readThread(),history,'Re-enabling cannot backfill a muted result');

  // Fifteen more games give each result a unique score from 0 through 20.
  for(const ko of [2,3,6,7,8,9,12,13,14,15,16,17,18,19,20]){
   await click('#reset');
   await find('#kill').evaluate((button,n)=>{for(let i=0;i<n;i++)button.click()},ko);
   await score(ko);
   await end.click();
   await click('#partnerAlert');
   await checkResult(ko,ko<5?'unimpressed':ko<=10?'impressed':'swooning',partner);
  }
  const full=await stored();
  assert.equal(full.length,20);
  assert.equal(history[0].ko,'1','Only the first result should have expired');
  await click('#power');
  await click('#power');
  await messages();
  await click('#openPartner');
  assert.deepEqual(await readThread(),history);
  await atBottom();
  await selfie(items.last(),...partner);
  await thread.press('Home');
  await page.waitForFunction(()=>document.querySelector('#partnerThread').scrollTop<=1);
  assert.equal(await thread.evaluate(node=>node.scrollHeight>node.clientHeight),true);
  await selfie(items.first(),'Night Elf','Female');
  // A larger screen scales the phone above 100%. Open a selfie near the bottom edge.
  await page.setViewportSize({width:1920,height:1080});
  await find('#handset').scrollIntoViewIfNeeded();
  const middle=items.nth(10);
  await middle.locator('.partnerSelfie').evaluate(node=>node.scrollIntoView({block:'end'}));
  await selfie(middle,history[10].race,history[10].gender);
  await page.setViewportSize(viewport);
  await click('#returnTeam');
  await click('#openPartner');
  await atBottom();
  await choose('field','2');
  await choose('team','H');
  assert.deepEqual(await stored(),full,'Changing teams and fields cannot reset the archive');
  // A fresh tab has no access to this tab's session storage or in-memory state.
  const reopened=await context.newPage();
  try{
   reopened.on('pageerror',e=>errors.push(e.message));
   reopened.setDefaultTimeout(5000);
   await reopened.goto(url);
   await reopened.click('#dock [data-app=messages]');
   await reopened.click('#openPartner');
   assert.deepEqual(await readThread(reopened.locator('#partnerThread article')),history);
  }finally{await reopened.close()}
  await page.reload();
  await messages();
  const team=await feed();
  await click('#openPartner');
  assert.deepEqual(await readThread(),history);
  await atBottom();
  await click('#partnerClear');
  await click('#partnerCancel');
  assert.deepEqual(await stored(),full,'Cancel preserves every result');
  assert.deepEqual(await readThread(),history);
  await click('#partnerClear');
  await click('#partnerConfirm');
  assert.equal(await items.count(),0);
  assert.deepEqual(await stored(),[]);
  await click('#returnTeam');
  assert.deepEqual(await feed(),team,'Clearing private texts cannot change team chat');
  await page.reload();
  await messages();
  await click('#openPartner');
  assert.equal(await items.count(),0,'Cleared messages must not reappear');
  await click('#partnerSettings');
  await portrait(find('#partnerPreview'),...partner);

  // Use only the test profile. Discard bad rows and reconstruct the original sender.
  const restore=async raw=>{
   await page.evaluate(([key,value])=>localStorage.setItem(key,value),[historyKey,raw]);
   await page.reload();
   await messages();
   await click('#openPartner');
  };
  const row=full[0];
  await restore(JSON.stringify([null,{...row,ko:-1},{...row,race:'Unknown'},{...row,time:'invalid'},
   {...row,text:' '},{...row,field:'Unknown'},{...row,name:'Other',cell:999,tier:'invalid'}]));
  assert.deepEqual(await readThread(),[history[0]]);
  await portrait(items.first(),'Night Elf','Female');
  await restore('{incomplete');
  assert.equal(await items.count(),0);
  await click('#reset');
  await end.click();
  await click('#partnerAlert');
  assert.equal(await items.count(),1,'Recover after malformed history');
  assert.equal((await stored()).length,1);
  // Check a full inbox of identical match totals in each tier, including a mid-cycle reload.
  const allLines=new Set();
  for(const [ko,tier] of [[0,'breakup'],[3,'unimpressed'],[5,'impressed'],[11,'swooning']]){
   const simulate=n=>page.evaluate(([count,total])=>{
    const tap=id=>document.getElementById(id).click();
    for(let i=0;i<count;i++){
     tap('reset');
     for(let j=0;j<total;j++)tap('kill');
     tap('endMatch');
    }
   },[n,ko]);
   await simulate(9);
   await page.reload();
   await simulate(11);
   await click('#partnerAlert');
   const rows=await readThread();
   assert.equal(rows.length,20);
   assert.ok(rows.every(row=>row.tier===tier&&Number(row.ko)===ko));
   const pool=new Set(rows.map(row=>template(row.line)));
   assert.equal(pool.size,20,'No repeat within a 20-text thread for '+tier);
   for(const [expected,line] of examples)if(expected===tier)assert.ok(pool.has(line),'Consistent tone at each boundary');
   for(const line of pool){
    assert.ok(line.includes('{score}'));
    allLines.add(line);
   }
   await click('#done');
  }
  assert.equal(allLines.size,80);
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · 80 reactions, 21 results, 20 saved texts, scroll, reopen, clear, recovery, tiers, death, duplicate, 16 portraits, selfies, overrides and mute');
 }finally{await context.close()}
}

(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
