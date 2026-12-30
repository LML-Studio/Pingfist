// Exercise the bundled phone in a private browser context with synthetic players only.
const {chromium}=require('playwright-core');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');

async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1366,height:900},hasTouch:true,reducedMotion:'reduce'});
 page.setDefaultTimeout(5000);
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.on('request',r=>{if(/^https?:/.test(r.url()))errors.push('unexpected network request')});
 const url=pathToFileURL(resolve('storyboard/dist',build,'phone/index.html')).href;
 await page.goto(url);
 const screen=page.locator('#page .social');
 const open=async key=>{
  await page.locator('.application[data-app="'+key+'"]').tap();
  await screen.waitFor();
 };
 const home=()=>page.locator('#done').click();
 const control=(key,id)=>screen.locator('[data-social="'+key+'"]'+(id?'[data-player="'+id+'"]':''));
 const tap=(key,id)=>control(key,id).tap();
 const blocked=(id,why)=>screen.locator('[data-player="'+id+'"][data-reason="'+why+'"]');
 const current=()=>page.evaluate(()=>JSON.parse(localStorage.getItem('pingfist.phone.social.v1')).realms['NA.PvP']);
 const card=screen.locator('.swipeCard');
 const swipe=async(dx,cancel=false)=>{
  const box=await card.boundingBox();
  const x=box.x+box.width/2,y=box.y+box.height*.8;
  await page.mouse.move(x,y);
  await page.mouse.down();
  await page.mouse.move(x+dx*box.width,y,{steps:4});
  if(cancel)await card.dispatchEvent('pointercancel');
  await page.mouse.up();
 };
 await page.selectOption('#group','3');
 await open('match');
 assert.equal(await card.count(),0,'Discovery requires opt-in');
 const voucher=screen.locator('.soVoucher');
 assert.match(await voucher.innerText(),/Potion of Commitment/);
 assert.equal(await voucher.locator('a,button,[tabindex]').count(),0,'Classifieds cannot intercept an action');
 assert.equal(await control('manage').count(),0);
 await tap('profile');
 const bio='Flags & <b>support</b>';
 await screen.locator('[name=bio]').tap();
 assert.equal(await screen.locator('[name=bio]:focus').count(),1,'A tap should leave the profile field focused');
 await screen.locator('[name=bio]').fill(bio);
 await tap('save');
 assert.equal((await current()).visible,false,'Saving a profile cannot enable discovery');
 await tap('discover');
 await tap('enable');
 assert.equal(await control('manage').count(),1);
 assert.match(await voucher.innerText(),/Blink & Sons/);
 assert.match(await card.innerText(),/Level 60 .*Shadow Priest/);
 const plate=card.locator('.soPlate');
 await plate.getByRole('button',{name:'Next illustration'}).tap();
 assert.equal(await plate.getAttribute('data-n'),'1');
 const image=await plate.boundingBox();
 const pull=async d=>{
  const x=image.x+image.width/2,y=image.y+image.height/3;
  await page.mouse.move(x,y);await page.mouse.down();await page.mouse.move(x+d*image.width,y,{steps:6});await page.mouse.up();
 };
 await pull(-.08);assert.equal(await plate.getAttribute('data-n'),'1','A short drag is not a new picture');
 await pull(-.32);assert.equal(await plate.getAttribute('data-n'),'2');
 await pull(.32);assert.equal(await plate.getAttribute('data-n'),'1');
 await plate.getByRole('button',{name:'Previous illustration'}).press('Enter');
 assert.equal(await plate.getAttribute('data-n'),'0');
 assert.equal(await card.getAttribute('data-player'),'p0');
 assert.equal((await current()).likes.length,0);
 await card.locator('.soDetails').tap();
 assert.equal(await screen.locator('.soTriplet img').count(),3);
 await tap('photo2');
 assert.equal(await plate.getAttribute('data-n'),'2');
 await card.locator('.soDetails').tap();
 await page.locator('#back').click();
 assert.equal(await plate.getAttribute('data-n'),'2');
 assert.equal(await card.getAttribute('data-player'),'p0');
 assert.equal((await current()).likes.length,0);
 await swipe(.32,true);
 await swipe(.04);
 assert.equal(await card.getAttribute('data-player'),'p0','Aborted and short swipes must leave the card alone');
 await swipe(.32);
 assert.equal(await screen.locator('.soSuccess').count(),1);
 assert.deepEqual((await current()).pending,{},'A match must not send an invite');
 assert.equal(await screen.locator('.soPhrase').count(),4);
 await tap('friend');
 for(let i=1;i<=4;i++){
  const key='preset'+i;
  const phrase=await control(key).textContent();
  await tap(key);
  assert.equal(await screen.locator('.soSent').last().textContent(),phrase);
 }
 const reply='Meet <i>after</i> the match?';
 await screen.locator('[name=message]').click();
 assert.equal(await screen.locator('[name=message]:focus').count(),1,'A click should leave the composer focused');
 await screen.locator('[name=message]').fill(reply);
 await screen.locator('[name=message]').press('Enter');
 assert.equal(await screen.locator('.soSent i').count(),0);
 assert.equal(await screen.locator('.soSent').count(),5);
 assert.deepEqual((await current()).pending,{},'Neither a preset nor free text should invite');

 // Match history and friends are shared between both apps on this server.
 await home();
 await open('contacts');
 await tap('match');
 assert.equal(await blocked('p17','Offline').count(),1);
 await tap('friends');
 assert.equal(await control('message').count(),1);
 await tap('message','p0');
 assert.equal(await screen.locator('.soSent').last().textContent(),reply);
 assert.equal(await screen.locator('.soPhrase').count(),4);
 await tap('invite','p0');
 assert.equal(await control('invite','p0').count(),0);
 assert.deepEqual(Object.keys((await current()).pending),['p0']);
 await tap('back');
 await tap('bnet');
 assert.equal(await blocked('bnet1','Other region').count(),1);
 assert.equal(await blocked('bnet2','Other realm type').count(),1);
 assert.equal(await blocked('bnet3','Offline').count(),1);
 await tap('guild');
 assert.equal(await blocked('guild1','In a group').count(),1);
 await tap('wow');
 await tap('invite','wow0');
 assert.equal(await blocked('wow3','Seats held').count(),1,'Two invites reserve the last two seats');
 assert.deepEqual(Object.keys((await current()).pending),['p0','wow0']);
 await tap('message','wow0');
 await tap('cancel');
 assert.deepEqual(Object.keys((await current()).pending),['p0']);

 // Only a direct message started in this sample region may appear in Messages.
 await home();
 await page.locator('#dock [data-app=messages]').tap();
 const contact=page.locator('#contact-p0');
 assert.ok((await contact.textContent()).includes(reply));
 assert.equal(await contact.locator('i').count(),1,'Rendered as plain text');
 await contact.tap();
 assert.equal(await screen.locator('.soSent').last().textContent(),reply);
 await home();
 // A full party can still discover and message people for a future match.
 await page.selectOption('#group','5');
 await open('match');
 await tap('like');
 assert.deepEqual((await current()).likes,['p1'],'A one-sided like is not a match');
 await tap('like');
 assert.equal(await blocked('p2','Group full').count(),1);
 assert.equal(await control('invite').count(),0);
 assert.equal(await screen.locator('.soPhrase').count(),4);
 await tap('next');
 await swipe(-.32);
 assert.deepEqual((await current()).passes,['p3']);
 await tap('profile');
 await screen.locator('[name=bio]').fill('!!!');
 await tap('visibility');
 assert.equal((await current()).visible,false,'Opt-out must bypass validation of a draft');
 assert.deepEqual((await current()).likes,[]);
 await page.reload();
 await open('match');
 assert.equal(await card.count(),0);
 await tap('profile');
 assert.equal(await screen.locator('[name=bio]').inputValue(),bio);
 await home();
 await open('contacts');
 await tap('match');
 await tap('friends');
 await tap('message','p0');
 assert.equal(await screen.locator('.soSent').last().textContent(),reply);

 // Isolate rosters by region AND realm type. A fresh deck has ten unique Priests.
 await page.selectOption('#region','EU');
 await open('match');
 await tap('matches');
 assert.equal(await control('message','p0').count(),0,'A saved match cannot leak to another region');
 await tap('profile');
 assert.equal(await screen.locator('[name=bio]').inputValue(),'');
 await tap('visibility');
 assert.equal(await card.count(),1);
 await page.selectOption('#realm','RP-PvP');
 await open('match');
 assert.equal(await card.count(),0);
 await tap('enable');
 await tap('priests');
 const portraits=new Set();
 for(let i=0;i<10;i++){
  assert.match(await card.innerText(),/Priest/);
  assert.match(await card.getAttribute('data-player'),/^p[0-9]+$/,'Exclude players outside the selected pairing pool');
  portraits.add(await card.locator('[data-art]').getAttribute('data-art'));
  await control('pass').press('Enter');
 }
 assert.equal(portraits.size,10);
 assert.match(await screen.locator('.soEnd').textContent(),/No priests here/);
 assert.equal(await card.count(),0);
 await tap('review');
 assert.equal(await card.count(),1);
 await page.selectOption('#realm','PvE');
 await page.selectOption('#group','1');
 await open('contacts');
 await tap('bnet');
 assert.equal(await control('invite','bnet0').count(),1);
 assert.equal(await blocked('bnet2','Other realm type').count(),1);
 await page.close();
 assert.deepEqual(errors,[]);
 console.log('PASS '+build+' · Match and Contacts, manual invites, four prompts, swipes, rosters and saved history');
}

(async()=>{
 const browser=await chromium.launch({channel:process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome'),headless:true});
 try{for(const build of ['offline','web'])await run(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
