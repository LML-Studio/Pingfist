'use strict';
// Exercise the finished phone through its controls. No live match or account is needed.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const portablePhone=require('./story-fixture.cjs');
const {chromium}=require('playwright-core');

const races=['Human','Dwarf','Night Elf','Gnome','Orc','Undead','Tauren','Troll'];
const template=line=>line.replace(/\d+ K\.O\.s?/,'{score}');
// At ten the photo changes groups, while the text still belongs to the impressed tier.
function checkPhoto(row,record){
 const ko=Number(row.ko),first=ko===0?0:ko<=4?3:ko<=9?6:9;
 assert.ok(Number.isInteger(record.photo)&&record.photo>=first&&record.photo<first+3,'Photo eligibility at '+ko);
 const name=row.sender.split(' ')[0].toLowerCase();
 assert.equal(row.shot,name+'-'+String(record.photo).padStart(2,'0'));
}

async function run(browser,build){
 const viewport=build==='web'?{width:320,height:640}:{width:1366,height:768};
 const context=await browser.newContext({viewport,hasTouch:true,reducedMotion:'reduce'});
 const page=await context.newPage();
 const errors=[];
 page.setDefaultTimeout(10000);
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()+' '+r.failure().errorText));
 const find=s=>page.locator(s);
 const click=s=>find(s).click();
 const settings=()=>click('#apps [data-app=settings]');
 const messages=()=>click('#dock [data-app=messages]');
 const choose=(id,value)=>find('#'+id).selectOption(value);
 const feed=()=>find('#feed>div>span').allTextContents();
 const teamLines=()=>page.evaluate(()=>chat.map(m=>m.text));
 const thread=find('#partnerThread');
 const items=find('#partnerThread article:not([data-milestone])');
 const history=[],examples=[];
 const current=()=>history.filter(row=>row.sender===history.at(-1).sender);
 const historyKey='pingfist.phone.partner.history.v1';
 const stored=()=>page.evaluate(key=>JSON.parse(localStorage.getItem(key)||'[]'),historyKey);
 const readThread=(articles=items)=>articles.evaluateAll(rows=>rows.map(row=>{
  const {race,gender}=row.querySelector(':scope > .partnerPortrait').dataset;
  return {ko:row.dataset.ko,tier:row.dataset.tier,race,gender,
   sender:document.querySelector('#pickContact b').textContent,score:row.querySelector('.partnerScore').textContent,
   shot:row.querySelector('.partnerSelfie img')?.dataset.shot??null,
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
 const swipeDown=async frame=>{
  const {x,y,width,height}=await frame.boundingBox();
  const session=await context.newCDPSession(page);
  const send=(type,at)=>session.send('Input.dispatchTouchEvent',{type,touchPoints:at?[{x:x+width/2,y:y+height*at}]:[]});
  try{
   await send('touchStart',.3);
   for(const at of [.4,.5,.6,.7])await send('touchMove',at);
   await send('touchEnd');
  }finally{await session.detach()}
 };
 const viewPhoto=async(row,expected,swipe=false)=>{
  const {race,gender,shot,sender}=expected;
  const button=row.locator('.partnerSelfie');
  await portrait(find('#pickContact'),race,gender);
  await find('#stage').scrollIntoViewIfNeeded();
  await button.scrollIntoViewIfNeeded();
  const small=await button.boundingBox();
  const position=await thread.evaluate(node=>node.scrollTop);
  const thumb=button.locator('img');
  if(shot){
   await thumb.evaluate(image=>image.decode());
   assert.equal(await thumb.getAttribute('data-shot'),shot);
  }else await portrait(button,race,gender);
  assert.equal(await button.getAttribute('aria-expanded'),'false');
  await button.click();
  const viewer=find('#partnerViewer'),frame=viewer.locator('.albumFrame');
  await viewer.waitFor();
  assert.equal(await button.getAttribute('aria-expanded'),'true');
  assert.equal(await viewer.locator('header strong').textContent(),sender);
  assert.match(await viewer.locator('footer small').textContent(),new RegExp('\\b'+expected.ko+' K\\.O\\.'));
  assert.equal(await find('#opened').evaluate(node=>node.inert),true);
  const image=shot?frame.locator('img'):await portrait(frame,race,gender);
  if(shot){
   assert.equal(await image.getAttribute('data-shot'),shot);
   assert.equal(await image.evaluate(async node=>{
    await node.decode();
    return node.naturalWidth>=node.clientWidth&&node.naturalHeight>=node.clientHeight&&
     getComputedStyle(node).objectFit==='contain'&&node.src===document.querySelector('.partnerSelfie[aria-expanded=true] img').src;
   }),true,'Show the complete original photo at phone resolution');
  }else assert.equal(await viewer.locator('footer strong').textContent(),'Original selfie');
  const large=await image.boundingBox();
  assert.ok(large.width>small.width*1.5);
  const fits=await viewer.evaluate(node=>{
   const inside=(inner,outer)=>{
    const a=inner.getBoundingClientRect(),b=outer.getBoundingClientRect();
    return a.top>=b.top-1&&a.left>=b.left-1&&a.right<=b.right+1&&a.bottom<=b.bottom+1;
   };
   const photo=node.querySelector('.albumFrame');
   return inside(node,document.getElementById('glass'))&&inside(photo.firstElementChild,photo)&&
    inside(node.querySelector('footer'),node)&&inside(node.querySelector('header'),node);
  });
  assert.ok(fits,'Photo viewer clipped at '+page.viewportSize().width+'px');
  if(swipe)await swipeDown(frame);
  else await page.keyboard.press('Escape');
  await viewer.waitFor({state:'detached'});
  assert.equal(await button.getAttribute('aria-expanded'),'false');
  assert.equal(await button.evaluate(node=>document.activeElement===node),true);
  assert.equal(await thread.evaluate(node=>node.scrollTop),position,'Preserve the position in history');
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
  examples.push([partner[1]==='Male'?'Masculine':'Feminine',tier,template(latest.line)]);
  history.push(latest);
  if(history.length>20)history.shift();
  assert.deepEqual(actual,current(),'Show only results belonging to the selected sender');
  const records=await stored();
  assert.equal(records.length,history.length,'One saved result per match, up to 20');
  checkPhoto(latest,records.at(-1));
  await atBottom();
  return latest.line;
 };
 const fits=async selector=>{
  const excess=await find(selector).evaluate(node=>node.scrollWidth-node.clientWidth);
  assert.ok(excess<=1,selector+' has '+excess+'px horizontal overflow at '+viewport.width);
 };
 try{
  // Serve only local build assets to an isolated web origin. Reject any outbound requests.
  const root=resolve(__dirname,'../storyboard/dist',build),origin='https://ipeel.test/';
  const url=build==='web'?origin+'phone/index.html':await portablePhone(page,resolve(root,'phone/index.html'));
  await context.route(/^https?:/,route=>{
   const request=route.request(),file=request.url().slice(origin.length);
   if(build==='web'&&request.method()==='GET'&&request.url().startsWith(origin)&&
     /^(?:phone\/index\.html|art\/[\w-]+\.(?:png|svg)|art\/(?:partners|dates)\/[a-z]+-\d\d\.webp)$/.test(file)){
    return route.fulfill({path:resolve(root,file)});
   }
   errors.push('Unexpected '+request.method()+' request');
   return route.abort();
  });
  await page.goto(url+'#home');
  await end.waitFor();
  const startingScore=await find('.ko strong').textContent();
  assert.match(await end.innerText(),/End match/i);
  // Read the welcome before ending any matches. Otherwise the first idle tick
  // can deliver it between results, and the inbox correctly targets that unread guide.
  await find('#readTip').waitFor();
  await messages();
  await click('#openPartner');
  assert.equal(await find('#choosePortrait').isVisible(),true);
  assert.equal(await find('#tipNote.read').count(),1,'Read the first greeting before any match result (#84)');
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
   const prior=await teamLines();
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
   const milestone=ko===5||ko===10;
   assert.equal(await find('#partnerAlert').isVisible(),milestone,'Only a chosen milestone can precede a result');
   if(milestone)await portrait(find('#partnerAlert'),...partner);
   if(ko===4)await click('#pageTwo');
   if(ko===11){
    await messages();
    await click('#openTeam');await page.fill('#reply input','Unsent team draft');
   }
   if(ko===0)await end.press('Enter');
   else await end.click();
   assert.equal(await end.isDisabled(),true);
   // Replay the event directly to exercise the match guard even on a disabled button.
   await end.dispatchEvent('click');
   await find('#kill').dispatchEvent('click');
   await score(ko);
   assert.deepEqual(await teamLines(),prior,'Private texts stay out of team chat');
   assert.equal(await find('#alerts .alert').first().getAttribute('data-kind'),'partner');
   if(ko===4){
    assert.equal(await find('#partnerPeek').isVisible(),true);
    await click('#pageOne');
    assert.equal(await find('#partnerPeek').isVisible(),false,'Only the Home alert should remain');
   }
   const notice=find(ko===11?'#partnerPeek':'#partnerAlert');
   assert.doesNotMatch(await notice.innerText(),/simulated|fiction/i);
   await portrait(notice,...partner);
   const preview=await notice.textContent();
   if(ko===1){
    await page.getByRole('button',{name:'Dismiss partner notification'}).click();
    assert.equal(await notice.isVisible(),false);
    await messages();
    await click('#openPartner');
   }else await notice.tap();
   assert.doesNotMatch(await find('#page').innerText(),/simulated|fiction/i);
   assert.equal(await find('#reply').count(),0,'The private thread cannot send to the team');
   const line=await checkResult(ko,tier,partner);
   if(milestone)assert.equal(await thread.locator('[data-milestone]').last().getAttribute('data-milestone'),String(ko));
   assert.ok(preview.includes(line),'The preview must match the saved message');
   await portrait(items.first(),...partner);
   await fits('#partnerThread');
   await fits('body');
   await click('#returnTeam');await click('#openTeam');
   if(ko===11){
    assert.equal(await page.inputValue('#reply input'),'Unsent team draft');
    assert.equal(await find('#reply input').isEditable(),false);
    assert.equal(await find('#reply button').isDisabled(),true);
    await find('#reply').evaluate(form=>form.requestSubmit());
   }
   assert.deepEqual(await feed(),prior,'No team sends');
   await click('#back');
   if(ko){
    await click('#openCheers');
    assert.equal(await find('#koThread article').last().getAttribute('data-ko'),String(milestone?ko-1:ko),'Latest fan opens separately');
   }else assert.equal(await find('#inbox .fan').count(),0);
   await click('#done');
  }

  // Remove the separate cheers archive. The result archive must remain intact
  // and can still fill all twenty places in the current conversation.
  await settings();
  await click('#clearCheers');await click('#cheerConfirm');
  await find('#partnerCheers').uncheck();
  await click('#done');
  // Results and choices survive a reload. The team draft and live tally reset.
  const saved=await stored();
  assert.ok(!JSON.stringify(saved).includes('Unsent team draft'));
  await page.reload();
  await score(startingScore);
  await messages();
  await click('#openTeam');assert.equal(await page.inputValue('#reply input'),'');await click('#back');
  await click('#openPartner');
  assert.deepEqual(await readThread(),current());
  await atBottom();
  await portrait(items.first(),...partner);
  for(const [cell,race,gender] of [[6,'Gnome','Male'],[5,'Night Elf','Female']]){
   await click('#returnTeam');
   await click('#partner-'+cell);
   await portrait(items.first(),race,gender);
   assert.equal(await find('#loveInput').count(),0,'Previous partners do not receive new replies');
  }
  await click('#returnTeam');
  await click('#openPartner');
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
  assert.deepEqual(await readThread(),current(),'Re-enabling cannot backfill a muted result');

  // Fifteen more games give each result a unique score from 0 through 20.
  for(const ko of [2,3,6,7,8,9,12,13,14,15,16,17,18,19,20]){
   await click('#reset');
   await find('#kill').evaluate((button,n)=>{for(let i=0;i<n;i++)button.click()},ko);
   await score(ko);
   if(ko>10)await click('#death');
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
  assert.deepEqual(await readThread(),current());
  await atBottom();
  await viewPhoto(items.last(),history.at(-1));
  await thread.press('Home');
  await page.waitForFunction(()=>document.querySelector('#partnerThread').scrollTop<=1);
  assert.equal(await thread.evaluate(node=>node.scrollHeight>node.clientHeight),true);
  await viewPhoto(items.first(),current()[0],true);
  // A larger screen scales the phone above 100%. Open a selfie near the bottom edge.
  await page.setViewportSize({width:1920,height:1080});
  await find('#handset').scrollIntoViewIfNeeded();
  const middle=items.nth(10);
  await middle.locator('.partnerSelfie').evaluate(node=>node.scrollIntoView({block:'end'}));
  await viewPhoto(middle,current()[10]);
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
   await reopened.goto(url+'#home');
   await reopened.click('#dock [data-app=messages]');
   await reopened.click('#openPartner');
   assert.deepEqual(await readThread(reopened.locator('#partnerThread article')),current());
  }finally{await reopened.close()}
  await page.reload();
  await messages();
  await click('#openTeam');const team=await feed();await click('#back');
  await click('#openPartner');
  assert.deepEqual(await readThread(),current());
  assert.deepEqual(await stored(),full,'Reload must keep all 20 photo selections');
  await atBottom();
  await click('#partnerSettings');
  await click('#partnerClear');
  await click('#partnerCancel');
  assert.deepEqual(await stored(),full,'Cancel preserves every result');
  await click('#done');await messages();await click('#openPartner');
  assert.deepEqual(await readThread(),current());
  await click('#partnerSettings');await click('#partnerClear');await click('#partnerConfirm');
  assert.deepEqual(await stored(),[]);
  await click('#done');await messages();
  await click('#openTeam');assert.deepEqual(await feed(),team,'Clearing private texts cannot change team chat');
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
   await click(await find('#partner-5').count()?'#partner-5':'#openPartner');
  };
  const row=full[0];
  await restore(JSON.stringify([null,{...row,ko:-1},{...row,race:'Unknown'},{...row,time:'invalid'},
   {...row,text:' '},{...row,field:'Unknown'},{...row,name:'Other',cell:999,tier:'invalid'}]));
  assert.deepEqual(await readThread(),[history[0]]);
  await portrait(items.first(),'Night Elf','Female');
  // Messages from before the album and invalid photo choices keep their sender's portrait.
  const {photo,used,...legacy}=row;
  const invalid=[legacy,...[-1,0,3.5,6,12,'4'].map(photo=>({...row,photo}))];
  await restore(JSON.stringify(invalid));
  const original={...history[0],shot:null};
  assert.deepEqual(await readThread(),invalid.map(()=>original));
  assert.equal(await thread.locator('.partnerSelfie .partnerPortrait').count(),invalid.length);
  await viewPhoto(items.first(),original);
  await viewPhoto(items.last(),original,true);
  await restore('{incomplete');
  assert.equal(await items.count(),0);
  await click('#reset');
  await end.click();
  await click('#partnerAlert');
  assert.equal(await items.count(),1,'Recover after malformed history');
  assert.equal((await stored()).length,1);
  await click('#partnerSettings');
  await click('#partnerClear');
  await click('#partnerConfirm');
  // Check a full inbox of identical match totals in each tier, including a mid-cycle reload.
  await click('#done');
  const allLines=new Set();
  for(const voice of ['Feminine','Masculine']){
   await settings();
   await choose('partnerVoice',voice);
   await click('#done');
   for(const [ko,tier] of [[0,'breakup'],[3,'unimpressed'],[5,'impressed'],[11,'swooning']]){
   const simulate=n=>page.evaluate(([count,total])=>{
    const tap=id=>document.getElementById(id).click();
    for(let i=0;i<count;i++){
     tap('reset');
     for(let j=0;j<total;j++)tap('kill');
     if(total>10)tap('death');
     tap('endMatch');
    }
   },[n,ko]);
   await simulate(8);
   await page.reload();
   await simulate(12);
   await click('#partnerAlert');
   const rows=await readThread();
   assert.equal(rows.length,20);
   assert.ok(rows.every(row=>row.tier===tier&&Number(row.ko)===ko));
   const records=await stored();
   assert.equal(new Set(rows.map(row=>row.sender)).size,1);
   rows.forEach((row,index)=>checkPhoto(row,records[index]));
   for(let i=0;i<rows.length;i+=3){
    const cycle=rows.slice(i,i+3).map(row=>row.shot);
    assert.equal(new Set(cycle).size,cycle.length,'Use every photo before the next shuffle at '+ko);
    if(i)assert.notEqual(cycle[0],rows[i-1].shot,'No immediate repeat when reshuffling');
   }
   const pool=new Set(rows.map(row=>template(row.line)));
   assert.equal(pool.size,20,'No repeat within a 20-text thread for '+tier);
   for(const [speaker,expected,line] of examples)if(speaker===voice&&expected===tier)assert.ok(pool.has(line),'Consistent tone at each boundary');
   for(const line of pool){
    assert.ok(line.includes('{score}'));
    allLines.add(line);
   }
   await click('#done');
  }
  }
  assert.equal(allLines.size,160);
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · 160 reactions, 21 results, 20 saved photos, viewer, shuffle, legacy portraits, scroll, reopen, clear, recovery, tiers, death, duplicate, 16 portraits, overrides and mute');
 }finally{await context.close()}
}

(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
