'use strict';
// Compare the current device to the native data without loading any player profile.
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),{pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');
const art=path.resolve(__dirname,'../design/ipeel');
const pathData=fs.readFileSync(path.join(art,'mark.svg'),'utf8').match(/\bd="(M[^"]+)"/)[1];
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
const lua=fs.readFileSync(path.resolve(__dirname,'../Pingfist/Calls.lua'),'utf8').replaceAll('\r','');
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
 const front=()=>find('#devicePreview').waitFor({state:'detached'});
 page.setDefaultTimeout(6500);
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.failure().errorText));
 try{
  await page.goto(url);
  assert.equal(await find('#phoneName').textContent(),'iPeel');
  assert.equal(await find('#handset').getAttribute('data-edition'),'gold');
  if(!compact)await find('#devicePreview [role=progressbar]').waitFor();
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
  await find('#devicePreview[data-view=peel]').waitFor();
  assert.equal(await find('#devicePreview .stamp path').getAttribute('d'),pathData);
  await page.keyboard.press('Enter');
  await front();
  await click('#flipPhone');
  assert.equal(await find('#devicePreview small').innerText(),"TEL'ABIM MOBILE");
  await page.keyboard.press('Escape');
  await click('#runIntro');
  await click('nav [href="#build"]');
  await find('#buildDetail').waitFor();
  await front();
  const items=await find('#buildSelect option').evaluateAll(rows=>rows.map(row=>row.value));
  assert.equal(new Set(items).size,11);
  let tests=0;
  for(const id of items){
   if(compact)await page.selectOption('#buildSelect',id);
   else await click('[data-build="'+id+'"]');
   assert.equal(await page.inputValue('#buildSelect'),id);
   assert.equal(await find('#buildDetail li').count(),3);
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
  await click('#reset');
  await click('[data-demo=call]');await click('[data-action=INC]');await click('[data-location="2"]');await click('[data-count="3"]');
  await click('[data-demo=map]');await click('.atlasPin[data-spot="2"]');await click('[data-action=INC]');await click('[data-count="3"]');
  assert.deepEqual(await find('#alerts .msg').allTextContents(),Array(2).fill('INC Blacksmith ×3!'));
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · iPeel, '+tests+' previews, 33 checks listed, 48 native site labels and 12 template shapes');
 }finally{await page.close()}
}
(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{for(const build of ['web','offline'])await check(browser,build)}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
