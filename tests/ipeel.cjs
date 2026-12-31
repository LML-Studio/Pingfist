'use strict';
// Compare the current device to the native data without loading any player profile.
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),{pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const art=path.resolve(__dirname,'../design/ipeel');
const manifest=fs.readFileSync(path.resolve(__dirname,'../iPeel/iPeel.toc'),'utf8');
const version=manifest.match(/^## Version:\s*(\S+)/m)[1];
const mark=fs.readFileSync(path.join(art,'mark.svg'),'utf8');
const pathData=Array.from(mark.matchAll(/\bd="(M[^"]+)"/g),m=>m[1]);
assert.equal(pathData.length,3);
for(const size of [64,256]){
 const mask=fs.readFileSync(path.join(art,'Peel'+size+'.tga'));
 assert.equal(mask.length,18+4*size*size);
 assert.equal(mask[2],2);
 assert.equal(mask[16],32);
 assert.equal(mask[17],8);
 assert.equal(mask.readUInt16LE(12),size);
 assert.equal(mask.readUInt16LE(14),size);
 const alpha=mask.filter((_,i)=>i>=21&&(i-21)%4===0);
 assert.ok(alpha.includes(0)&&alpha.includes(255)&&alpha.some(n=>n>0&&n<255));
}
const lua=fs.readFileSync(path.resolve(__dirname,'../iPeel/Calls.lua'),'utf8').replaceAll('\r','');
const nodeBlock=lua.split('P.nodes = {')[1].split('\n}')[0];
const names=['WSG','AB','DS','AV'].map(field=>{
 const block=nodeBlock.split('    '+field+' = {')[1].split('\n    }')[0];
 return [...block.matchAll(/\b(?:spot|site)\((?:(true|false|nil),\s*)?"([^"]+)"/g)].map(([,north,label])=>
  (north==='true'?'North ':north==='false'?'South ':'')+({'second level':'second floor',ToT:'top of tunnel'}[label]||label));
});
assert.deepEqual(names.map(list=>list.length),[17,5,5,21]);
const messages=Object.fromEntries([...lua.split('P.defaultMessages = {')[1].split('\n}')[0].matchAll(/(\w+)\s*=\s*"([^"]+)"/g)].map(([,key,line])=>[key,line]));
const nativeKey={protect:'guard',efc:'efc',heal:'heal',dispel:'dispel',INC:'inc',Help:'help',Clear:'clear',Attack:'attack',Defend:'defend','Take Mid':'mid',Hold:'hold','Cap Now':'cap'};
const tokens=text=>(text.match(/\{\w+\}/g)||[]).sort();

async function check(browser,build){
 const compact=build==='web';
 const page=await browser.newPage({hasTouch:true,reducedMotion:compact?'reduce':'no-preference',viewport:compact?{width:320,height:680}:{width:1440,height:960}});
 const url=pathToFileURL(path.resolve(__dirname,'../storyboard/dist',build,'phone/index.html')).href;
 const find=s=>page.locator(s),click=s=>find(s).click(),errors=[];
 const checkMark=async selector=>{
  const svg=find(selector+' svg');
  assert.equal(await svg.getAttribute('fill-rule'),'evenodd');
  assert.equal(await svg.getAttribute('fill'),'currentColor');
  assert.deepEqual(await svg.locator('path').evaluateAll(paths=>paths.map(p=>p.getAttribute('d'))),pathData,selector);
 };
 const front=()=>find('#devicePreview').waitFor({state:'detached'});
 page.setDefaultTimeout(15000);
 page.setDefaultNavigationTimeout(45000);
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.failure().errorText));
 try{
  await page.goto(new URL('../signatures.html',url).href);
  assert.equal(await find('#id').textContent(),'iPeel 01 / 30');
  assert.equal(await find('.tile').count(),30);
  await click('#prev');
  assert.equal(await find('#id').textContent(),'iPeel 30 / 30');
  await click('#next');
  assert.equal(await find('#id').textContent(),'iPeel 01 / 30');
  // Hold both startup windows until we have checked the actual controls.
  // Reduced motion otherwise replaces the Skip button after just 1.1 s.
  await page.clock.install({time:new Date('2026-12-28T12:00:00Z')});
  await page.clock.pauseAt(new Date('2026-12-28T12:01:00Z'));
  await page.goto(url);
  assert.equal(await find('#phoneName').textContent(),'iPeel');
  assert.equal(await find('#handset').getAttribute('data-edition'),'gold');
  await checkMark('#wordmark');
  await checkMark('#launcher');
  if(!compact)await find('#devicePreview [role=progressbar]').waitFor();
  await page.clock.fastForward(2500);
  await front();
  const data=await page.evaluate(()=>({sites:full,words:phDefaults}));
  assert.deepEqual(data.sites,names,'Keep the native site order including both Warsong ends');
  assert.deepEqual(Object.keys(data.words).sort(),Object.keys(nativeKey).sort());
  for(const [key,line] of Object.entries(data.words)){
   const native=messages[nativeKey[key]];
   assert.ok(native,key);
   assert.deepEqual(tokens(line.replace('{place}',key==='efc'?'{position}':'{site}')),tokens(native),key);
  }
  await page.goto(url+'#ipeel');
  await find('#devicePreview[data-view=boot]').waitFor();
  await checkMark('#devicePreview .stamp');
  await page.clock.fastForward(2500);
  await find('#devicePreview[data-view=peel]').waitFor();
  await checkMark('#devicePreview .stamp');
  await page.keyboard.press('Enter');
  await page.clock.fastForward(400);
  await front();
  await click('#flipPhone');
  await checkMark('#devicePreview .stamp');
  assert.equal(await find('#devicePreview small').innerText(),"TEL'ABIM MOBILE");
  await page.keyboard.press('Escape');
  await click('#runIntro');
  await click('nav [href="#build"]');
  await find('#buildDetail').waitFor();
  await front();
  assert.ok((await find('#context').textContent()).includes(version));
  assert.match(await find('#context').textContent(),/phone by default/);
  assert.equal(await find('#buildDetail a[href*="github.com"]').getAttribute('href'),'https://github.com/LML-Studio/iPeel/issues/53');
  const items=await find('#buildSelect option').evaluateAll(rows=>rows.map(row=>row.value));
  assert.equal(new Set(items).size,13);
  assert.ok(items.includes('media'));
  assert.ok(items.includes('dispatch'));
  let tests=0;
  for(const id of items){
   if(compact)await page.selectOption('#buildSelect',id);
   else await click('[data-build="'+id+'"]');
   assert.equal(await page.inputValue('#buildSelect'),id);
   assert.equal(await find('#buildDetail li').count(),3);
   assert.doesNotMatch(await find('#buildDetail').textContent(),/Forever alpha|The alpha|installed package is still/i);
   assert.equal(await find('#buildDetail [data-try]').count(),2);
   assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
   for(const b of await find('#buildDetail [data-try]').all()){
    const key=await b.getAttribute('data-try');
    await b.click();
    if(key==='boot'){
     await click('#devicePreview[data-view=boot]');
     await find('.peelSheet').waitFor();
     await page.keyboard.press('Escape');
     await front();
    }else if(key==='library')assert.ok(await find('#library').isVisible());
    else if(key==='home')assert.ok(await find('#home').isVisible());
    else assert.equal(await find('#glass').getAttribute('data-current'),key);
    tests++;
   }
  }
  await click('nav [href="#home"]');
  await find('.mediaLinks').waitFor();
  for(const [route,label,key] of [['kektok','KekTok','wartalk'],['spotifight','SpotiFight','music']]){
   await click('.mediaLinks [href="#'+route+'"]');
   await find('#glass[data-current="'+key+'"]').waitFor();
   assert.equal(await find('#title').textContent(),label);
   assert.ok(await find('#stopMusic').isHidden());
   await page.keyboard.press('Escape');
   assert.equal(await find('#title').textContent(),'Apps');
   assert.equal(await find('.wtFolder [data-app="'+key+'"]').evaluate(b=>document.activeElement===b),true);
   await click('#back');
   assert.ok(await find('#home').isVisible());
  }
  await page.goto(url+'#media');
  await find('.wtFolder').waitFor();
  await click('.wtFolder [data-app=music]');
  await click('nav [href="#home"]');
  await find('#home').waitFor();
  await click('#apps [data-app=settings]');
  await click('#peelLock');
  await click('#showStartup');
  assert.ok(await find('#peelLock').isDisabled());
  await page.reload();
  await click('#apps [data-app=settings]');
  assert.ok(!await find('#showStartup').isChecked());
  assert.ok(await find('#peelLock').isChecked());
  await click('#showStartup');
  await click('#showCase');
  await find('#devicePreview[data-view=back]').waitFor();
  await page.keyboard.press('Escape');
  await click('#apps [data-app=settings]');
  await click('#replayBoot');
  await click('#devicePreview[data-view=boot]');
  await find('.peelSheet').waitFor();
  await page.keyboard.press('Escape');
  await click('#apps [data-app=settings]');
  await click('#page [data-app=music]');
  assert.ok(await find('.sfMusic').isVisible());
  assert.ok(await find('#stopMusic').isHidden());
  await click('#done');
  async function closePhone(){
   await find('#power').focus();
   await page.keyboard.down('Enter');
   await page.clock.fastForward(3100);
   await page.keyboard.up('Enter');
   await find('#off input').waitFor();
  }
  for(const command of ['/ipeelui','/pingfistui','/ipeel phone']){
   await closePhone();
   await find('#off input').fill(command);
   await page.keyboard.press('Enter');
   if(!compact){
    await page.clock.fastForward(2500);
    await find('.peelSheet').waitFor();
    await page.keyboard.press('Escape');
   }
   await front();
   assert.ok(await find('#home').isVisible());
  }
  for(const [command,selector] of [['/ipeel spotifight','.sfMusic'],['/ipeelui music','.sfMusic'],['/pingfistui KeKToK','.wtFeed'],['/pingfist media','.wtFolder'],
   ['/ipeel apps','.wtFolder'],['/ipeel taxi','[data-dx=rides]'],['/ipeel doughdash','.dxReceipt'],['/ipeel equestfax','.standing']]){
   await closePhone();
   await find('#off input').fill('/ipeel invalid');
   await page.keyboard.press('Enter');
   assert.ok(await find('#off input').isVisible());
   await find('#off input').fill(command);
   await page.keyboard.press('Enter');
   await find(selector).waitFor();
   assert.ok(await find('#stopMusic').isHidden());
   await click('#done');
  }
  await click('#reset');
  await click('[data-demo=call]');await click('[data-action=INC]');await click('[data-location="2"]');await click('[data-count="2-3"]');
  await click('[data-demo=map]');await click('.atlasPin[data-spot="2"]');await click('[data-action=INC]');await click('[data-count="2-3"]');
  await click('#dock [data-app=messages]');await click('#openTeam');
  assert.deepEqual(await find('#feed .out span').allTextContents(),Array(2).fill('INC Blacksmith ×2-3!'));
  await page.goto(new URL('../index.html?preview=1#spotifight',url).href,{waitUntil:'commit'});
  await page.waitForURL(url+'?preview=1#spotifight');
  await find('.sfMusic').waitFor();
  assert.ok(await find('#stopMusic').isHidden());
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · iPeel, '+tests+' previews, '+items.length*3+' checks listed, 48 native site labels and 12 template shapes');
 }finally{await page.close()}
}
(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await check(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
