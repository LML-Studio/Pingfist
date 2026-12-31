'use strict';

// Exercise both generated phones through the controls a player sees. Keep the
// expected words and place order independent of the prototype's template data.
const {chromium}=require('playwright-core');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const assert=require('node:assert/strict');

const locations=[
 ['North roof','North tunnel','North ramp','North graveyard','North Berserker Hut','Midfield','South Berserker Hut','South graveyard','South ramp','South tunnel','South roof','North flag room','North second floor','North top of tunnel','South flag room','South second floor','South top of tunnel'],
 ['Stables','Lumber Mill','Blacksmith','Mine','Farm'],
 ['Shipwreck Cove','Abandoned Tower','Camp','Ruins','Midfield'],
 ['Stormpike Aid Station','Dun Baldar North Bunker','Dun Baldar South Bunker','Irondeep Mine','Stormpike Graveyard','Icewing Bunker','Stonehearth Graveyard','Stonehearth Bunker','Snowfall Graveyard','Iceblood Tower','Iceblood Graveyard','Tower Point','Coldtooth Mine','Frostwolf Graveyard','East Frostwolf Tower','West Frostwolf Tower','Frostwolf Relief Hut','Balinda','Galvangar','Vanndar',"Drek'Thar"]
];

// Batch DOM visits in the browser. A scripted click alone would also activate
// controls behind overlays, so check the hit target at each button's center.
function routes({field,team,flag,names}){
 const query=selector=>document.querySelector(selector);
 const all=selector=>Array.from(document.querySelectorAll(selector));
 const counts=['1','2-3','4-5','6-8','9-12','13-15'];
 if(field===3)counts.push('16-20','21-30','31-40');
 const keys=['INC','Help','Clear','Attack','Defend'];
 let context='opening',sends=0;
 function check(value,message){
  if(!value)throw Error('Field '+field+' '+team+' flag='+flag+' / '+context+' / '+message);
 }
 function hit(selector){
  const b=query(selector);
  check(b&&!b.disabled,'Unavailable '+selector);
  const r=b.getBoundingClientRect();
  check(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2)?.closest('button')===b,'Obscured '+selector);
  b.click();
 }
 const launch=app=>hit('.application[data-app="'+app+'"]');
 const choose=(key,value)=>hit('#page [data-'+key+'="'+value+'"]');
 function options(key,expected){
  const actual=all('#page [data-'+key+']').map(el=>el.dataset[key]).sort();
  check(actual.join('|')===expected.map(String).sort().join('|'),key+' options '+actual+' expected '+expected);
 }
 const latest=()=>chat.slice(-2).reverse();
 function sent(expected,before){
  check(query('#opened').hidden,'Expected to return Home');
  const messages=latest();
  check(messages[0].text===expected,'Expected "'+expected+'", saw "'+messages[0].text+'"');
  check(messages[0].from==='You'&&messages[1]===before,'Expected exactly one outbound call');
  check(query('#banner').textContent===expected,'Expected a receipt for the call');
  check(!all('#alerts .msg').some(el=>el.textContent===expected),'Outbound call displaced an incoming alert');
  sends++;
  return messages[0].text;
 }
 function expected(key,place,n){
  switch(key){
   case 'efc':return 'EFC at '+place+'!';
   case 'INC':return 'INC '+place+' ×'+n+'!';
   case 'Help':return 'Help at '+place+'!';
   case 'Clear':return place+' clear!';
   case 'Attack':return 'Attack '+place+'!';
   case 'Defend':return 'Hold '+place+'!';
   case 'Take Mid':return 'Take mid! Secure the next flag!';
   case 'Hold':return 'Hold the flag!';
   case 'Cap Now':return 'Cap the flag now!';
   default:throw Error('Missing expectation for '+key);
  }
 }
 launch('map');
 options('spot',names.map((_,i)=>i));
 const menus=names.map((name,i)=>{
  const pin=query('[data-spot="'+i+'"]');
  check(pin.getAttribute('aria-label').startsWith(name+' · '),'Wrong landmark '+name);
  if(field===0)return ['efc'];
  if(field===3)return keys;
  if(field===2&&i===4){
   check(pin.dataset.owner===(flag?team:'N'),'Midfield marker contradicts flag state');
   return flag?['Hold','Cap Now']:['Take Mid'];
  }
  const owner=pin.dataset.owner;
  check(['A','H','C','N'].includes(owner),'Missing control for '+name);
  if(owner==='C')return ['INC','Help','Clear','Attack'];
  if(owner===team)return ['INC','Help','Clear'];
  return field===1?['INC','Attack']:['Attack'];
 });
 hit('#back');
 const available=[...new Set(menus.flat())];
 if(field===0){
  available.push('protect');
  const prior=latest()[0];
  launch('call');
  options('action',available);
  choose('action','protect');
  sent('Support our flag carrier!',prior);
 }
 const jobs=menus.flatMap((actions,i)=>actions.map(key=>({key,i})));
 const mapResults=[];
 for(const route of ['map','call']){
  for(const [index,{key,i}] of jobs.entries()){
   const place=names[i];
   const count=i===0?'1':counts.at(-1);
   context=route+' / '+place+' / '+key;
   const prior=latest()[0];
   launch(route);
   if(route==='map'){
    choose('spot',i);
    if(field!==0){
     options('action',menus[i]);
     choose('action',key);
    }
   }else{
    options('action',available);
    choose('action',key);
    if(!(field===2&&i===4)){
     const eligible=menus.flatMap((list,n)=>list.includes(key)?[n]:[]);
     options('location',eligible);
     choose('location',i);
    }
   }
   if(key==='INC'){
    options('count',counts);
    choose('count',count);
   }
   const text=sent(expected(key,place,count),prior);
   if(route==='map')mapResults.push(text);
   else check(mapResults[index]===text,'Map and Call disagree');
  }
 }
 // Browse every illustration on one faction. The full two-faction matrix above
 // has already established the expected actions for each location.
 if(team==='A'&&!flag){
  for(const [i,place] of names.entries()){
   context='Explore / '+place;
   const prior=latest()[0];
   launch('map');
   hit('.atlasExplore');
   const select=query('.atlasChoose select');
   check(select.options[i]?.textContent===place,'Incorrect place name');
   select.value=String(i);
   select.dispatchEvent(new Event('change',{bubbles:true}));
   check(query('.atlasScene svg')&&query('.atlasScene').getAttribute('aria-label').includes(place),'Wrong illustration');
   const steps=all('.atlasStep').map(el=>Number(el.dataset.nearby));
   check(steps.length===2&&new Set([i,...steps]).size===3&&steps.every(j=>names[j]),'Need two other places');
   hit('.atlasSend');
   const key=menus[i][0];
   if(field!==0){
    options('action',menus[i]);
    choose('action',key);
    if(key==='INC')choose('count','2-3');
   }
   sent(expected(key,place,'2-3'),prior);
  }
 }
 return sends;
}

async function run(browser,build){
 const page=await browser.newPage({viewport:{width:1440,height:960},hasTouch:true,reducedMotion:'reduce'});
 const errors=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('requestfailed',r=>errors.push(r.resourceType()));
 page.setDefaultTimeout(4500);
 try{
  const url=pathToFileURL(resolve(__dirname,'../storyboard/dist',build,'phone/index.html'));
  await page.goto(url.href);
  await page.locator('#readTip').waitFor();
  await page.evaluate(()=>document.fonts.ready);
  let sends=0;
  for(const [field,names] of locations.entries())for(const team of ['A','H']){
   await page.selectOption('#field',String(field));
   await page.selectOption('#team',team);
   for(const flag of field===2?[false,true]:[false]){
    if(field===2)await page.locator('#flag').setChecked(flag);
    sends+=await page.evaluate(routes,{field,team,flag,names});
   }
  }

  // Use genuine touch and keyboard input for the navigation and cancellation
  // cases. Backing out of an incoming count must leave the alerts unchanged.
  const tap=selector=>page.locator(selector).tap();
  const recent=()=>page.locator('#alerts .msg').allTextContents();
  await page.selectOption('#field','1');
  const before=await recent();
  await tap('.application[data-app="call"]');
  assert.equal(await page.locator('#done').isVisible(),false);
  assert.equal(await page.locator('#dock').isVisible(),false);
  assert.equal(await page.locator('#title').textContent(),'Arathi Basin');
  assert.equal(await page.locator('#page [data-back]').count(),0);
  const pads=await page.locator('.dcAction .dcIcon').evaluateAll(nodes=>nodes.map(n=>[n.offsetTop,n.offsetWidth,n.offsetHeight,getComputedStyle(n).borderRadius]));
  assert.equal(pads.length,4);
  assert.ok(pads.every(([,w,h,r])=>w===h&&w>=78&&r==='50%'));
  const rows=await page.locator('.dcAction').evaluateAll(nodes=>nodes.map(n=>n.offsetTop));
  assert.equal(new Set(rows.slice(0,3)).size,1);
  assert.ok(rows[3]>rows[0]);
  await tap('#page [data-action="INC"]');
  await tap('#page [data-location="4"]');
  await page.keyboard.press('Escape');
  assert.equal(await page.locator('#page [data-location]').count(),5);
  await tap('#back');
  await tap('#page [data-cancel]');
  await tap('.application[data-app="map"]');
  await tap('#page [data-spot="4"]');
  await tap('#back');
  assert.equal(await page.locator('#home').isVisible(),true);
  assert.deepEqual(await recent(),before);
  await tap('.application[data-app="map"]');
  await tap('#page .atlasExplore');
  const near=page.locator('.atlasStep').first();
  const destination=await near.getAttribute('data-nearby');
  await near.tap();
  assert.equal(await page.locator('.atlasChoose select').inputValue(),destination);
  await tap('#back');
  const visited=page.locator('.atlas [aria-current="location"]');
  assert.equal(await visited.getAttribute('data-spot'),destination);
  await tap('#page .atlasExplore');
  assert.equal(await page.locator('.atlasChoose select').inputValue(),destination);
  await tap('#page .atlasLeave');
  await tap('#page .atlasLayers');
  assert.equal(await page.locator('.atlasLayers').getAttribute('aria-pressed'),'true');
  await tap('#page .atlasLayers');
  assert.equal(await page.locator('.atlasLayers').getAttribute('aria-pressed'),'false');
  assert.deepEqual(await recent(),before);
  await tap('#page .atlasPlus');
  assert.equal(await page.locator('.atlasLevel').textContent(),'150%');
  await tap('#page .atlasFit');
  await tap('#page .atlasToggle');
  await page.fill('#page input[type="search"]','Farm');
  assert.equal(await page.locator('#page .atlasPlace:visible').count(),1);
  await tap('#page .atlasPlace:visible');
  await tap('#page [data-action="INC"]');
  await tap('#page [data-count="13-15"]');
  assert.equal(await page.locator('#banner').textContent(),'INC Farm ×13-15!');
  assert.deepEqual(await recent(),before);
  await page.selectOption('#field','0');
  await tap('.application[data-app="map"]');
  await tap('#page [data-spot="1"]');
  assert.equal(await page.locator('#banner').textContent(),'EFC at North tunnel!');
  assert.deepEqual(errors,[]);
  console.log('PASS '+build+' · 48 places, 2 factions, both flag states, '+(sends+2)+' simulated sends, illustrated routes, touch and cancellation');
 }finally{
  await page.close();
 }
}
async function main(){
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({headless:true,channel});
 try{
  for(const build of ['offline','web'])await run(browser,build);
 }finally{
  await browser.close();
 }
}
if(require.main===module)main().catch(error=>{console.error(error);process.exitCode=1});
