// Browser-only tactical phones. All messages are local examples.
const assert=require('node:assert/strict');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright-core');

async function run(browser,build){
 const p=await browser.newPage({viewport:{width:1440,height:900},reducedMotion:'reduce'});
 const errors=[];
 p.on('pageerror',e=>errors.push(e.message));
 p.on('requestfailed',r=>errors.push(r.resourceType()));
 p.on('console',m=>{if(m.type()==='error')errors.push(m.text().slice(0,96))});
 p.setDefaultTimeout(4000);
 await p.goto(pathToFileURL(resolve('storyboard/dist/'+build+'/playbook/index.html')).href+'#81');
 await p.evaluate(()=>document.fonts.ready);
 const button=s=>p.locator('#hud [data-do="phone|'+s+'"]').first();
 const play=s=>button(s).click();
 const stage=()=>p.evaluate(()=>[ph.mode,ph.screen]);
 const peek=()=>p.evaluate(()=>ph.thread.at(-1).text);
 const count=()=>p.evaluate(()=>ph.thread.length);
 const flag=()=>p.locator('#hud .phMap');
 const label=()=>p.locator('#hud .phQuick button').allTextContents();
 assert.equal(await p.evaluate(()=>new Set(ideas.map(a=>a[0])).size),140);
 assert.deepEqual(await label(),['Protect','Enemy FC','Heal','Dispel']);
 assert.equal(await flag().count(),0);
 await play('protect');assert.equal(await count(),4);
 assert.equal(await peek(),'Support our flag carrier!');
 assert.equal(await flag().count(),0);
 await play('efc');assert.equal(await flag().count(),1);
 await p.keyboard.press('Escape');assert.equal(await flag().count(),0);
 assert.equal(await count(),4);
 await button('efc').focus();await p.keyboard.press('Enter');assert(await p.evaluate(()=>document.activeElement.classList.contains('phPin')));
 assert.equal(await p.locator('#hud .phPin').count(),17);
 await play('spot|7');assert.equal(await peek(),'EFC at South graveyard!');
 assert.equal(await flag().count(),0);
 await play('heal');assert.match(await peek(),/Heal/);
 await play('dispel');assert.match(await peek(),/Dispel/);
 const num=await count();await play('lock');assert.deepEqual(await stage(),['dock','home']);
 await p.click('#incoming');assert.equal(await count(),num+1);
 assert((await button('open').textContent()).includes(await peek()));
 await play('open');await play('chat');
 assert.equal(await p.locator('.phMsg.mine').count(),5);
 assert.equal(await p.locator('.phMsg:not(.mine) .phPortrait').count(),3);
 assert(await p.locator('.phMessages').evaluate(n=>n.scrollTop+n.clientHeight>=n.scrollHeight-1));
 await play('home');await play('settings');
 const input=p.locator('.phSettings textarea');
 await p.selectOption('.phSettings select','efc');
 await input.fill('No token');await play('save');assert.match(await p.locator('.phToast').textContent(),/place/);
 await input.fill('Spotted <EFC> at {place}!');
 await play('louder');assert.equal(await input.inputValue(),'Spotted <EFC> at {place}!');
 assert.equal(await p.evaluate(()=>phVol),60);await play('save');
 await p.reload();await play('efc');await play('spot|1');
 assert.equal(await peek(),'Spotted <EFC> at North tunnel!');
 assert.equal(await p.locator('.phMsg efc').count(),0);assert.equal(await p.evaluate(()=>phVol),60);
 await play('home');await play('settings');await p.selectOption('.phSettings select','efc');await play('defaults');
 await play('quieter');
 const powerTip=async label=>{
  const power=button('power');await power.hover();
  const tip=await power.evaluate(b=>{const s=getComputedStyle(b,'::after');return [s.content,s.position]});
  assert(tip[0].includes(label));assert.equal(tip[1],'absolute');
 };
 await powerTip('Dock');await play('power');assert.equal((await stage())[0],'dock');await powerTip('Open');await play('open');
 await p.click('[data-map="1"]');await play('sites');await play('target|4');await play('send|Attack');assert.equal(await peek(),'Attack Farm!');
 await play('sites');await play('target|2');await play('send|INC');await play('help|2');await play('foes|12');await play('confirm');
 assert.equal(await peek(),'INC Blacksmith ×12! Send 2!');
 await play('calls');await play('send|INC');const pre=await count();await p.click('[data-lab="flip"]');
 assert.equal(await button('confirm').count(),0);assert.equal(await count(),pre);
 await p.click('[data-map="2"]');await play('sites');await play('target|4');
 assert.equal(await button('send|Cap Now').count(),0);await play('send|Take Mid');
 assert.match(await peek(),/Take mid/);await p.click('#flag');await play('calls');await play('send|Cap Now');
 assert.equal(await peek(),'Cap the flag now!');await p.click('#flag');await play('calls');assert.equal(await button('send|Hold').count(),0);
 await p.click('[data-map="3"]');await play('sites');await play('target|20');await play('send|INC');await play('foes|40');await play('confirm');assert.match(await peek(),/Drek'Thar ×40/);
 await p.click('[data-map="0"]');
 await p.click('#keep');await p.keyboard.press('ArrowRight');await p.click('#keep');await p.click('#compare');
 assert.equal(await p.locator('.tile .phHome').count(),2);await p.keyboard.press('Escape');
 await p.click('#list');await p.click('[data-set="three"]');await p.click('.tile[data-n="99"]');assert.equal(await p.locator('#title').textContent(),'Final Lap');
 await p.click('#next');assert.equal(await p.locator('#num').textContent(),'101');await p.click('#prev');
 await p.evaluate(()=>{phVol=0});
 const drills=await p.evaluate(()=>{
   const fails=[];
   const check=(ok,what)=>{if(!ok)fails.push([id+1,what])};
   const jump=n=>{map=0;reset();advancePage(n-1,false)};
   const press=s=>{const b=hud.querySelector(s);if(!b)throw Error('Missing '+s+' on '+(id+1));b.click()};
   const act=k=>press('[data-do="phone|'+k+'"]');
   jump(81);press('.pkGlass');check(hud.querySelector('.pkDelta').textContent==='60+s apart','opening interval');phRecord(true);phRecord(true);check(hud.querySelector('.pkDelta').textContent==='<1s apart','burst');press('.pkEvent');check(!!hud.querySelector('.phRecalled'),'call timeline');
   jump(82);press('.pkGrip');press('.pkReach');check(ph.mem.tight&&ph.mem.mirror,'thumb distance');
   jump(83);press('.pkHinge');const old=hud.querySelector('.pkPreview').textContent;
   phRecord(true);check(old===hud.querySelector('.pkPreview').textContent,'held call');
   press('.pkHinge');check(old!==hud.querySelector('.pkPreview').textContent,'live call');
   jump(84);press('.pkVeil');phRecord(true);check(!hud.textContent.includes(ph.thread.at(-1).text),'veil toast');
   jump(85);press('.pkExpress');press('.phTransfer');check(ph.screen==='stats','through service');
   jump(86);press('.gj-rose');check(hud.querySelector('.gj-pane').textContent.includes('8200'),'faction window');
   jump(87);press('.gj-bell');act('heal');act('home');
   check([...hud.querySelectorAll('.gj-river b')].every(m=>!m.textContent.includes('You'))&&hud.querySelectorAll('.gj-river b').length===2,'sender berths');
   press('.gj-river');check(!!hud.querySelector('.phRecalled'),'call return');
   jump(88);press('.gj-pin');press('.gj-tails');check(!!hud.querySelector('.gj-deltas'),'sky marker');
   jump(89);press('.gj-sonar');check(hud.querySelector('.gj-verdict').textContent.includes('Swing'),'sonar');
   jump(90);press('.gj-paper');const paper=hud.querySelector('.gj-note').textContent;phRecord(true);
   check(paper===hud.querySelector('.gj-note').textContent,'paper stays open');check(!!hud.querySelector('.gj-next'),'new seal');
   jump(91);for(let k=0;k<4;k++)press('.hw-scope');press('.hw-rotary');
   check(!!hud.querySelector('.hw-lamp.hot'),'four ahead of three');press('.hw-rotary');
   check(!hud.querySelector('.hw-lamp.hot'),'four below five');show('list');check(document.querySelectorAll('#tiles .tile').length===140,'all previews');gallery.close();
   jump(92);act('heal');act('home');press('.hw-receive');check(hud.querySelector('.hw-message').textContent.includes('Lyra')&&ph.thread.length===4,'ally recall');
   jump(93);press('.flipRight');check(ko===5&&ph.mem.flipper==='right','flipper');press('.flipLeft');check(ko===6&&ph.mem.flipper==='left'&&ph.mem.attack===1&&ph.mem.defense===1,'flipper');
   jump(94);const a=hud.querySelector('.phHome').textContent;press('.hw-a');check(hud.querySelector('.phHome').textContent!==a,'battleground comparison');
   jump(95);press('.hw-shutter');press('.hw-live');check(ph.mem.shot?.n===1&&!!hud.querySelector('.hw-stamp'),'print');
   jump(96);press('.pfTalk');check(ph.mem.frame===1,'rewind');
   const balloon=hud.querySelector('.pfBubble').textContent;phRecord(true);phRecord(true);
   check(hud.querySelector('.pfBubble').textContent===balloon,'replay stays pinned');
   press('.pfTalk');phRecord(true);check(hud.querySelector('.pfSpeaker').textContent.includes('NEARBY'),'count stays pinned');
   press('.pfTalk');check(!ph.mem.replay,'return live');
   jump(97);press('.pfPeel');const pin=ph.mem.pin;act('efc');act('spot|2');act('home');check(ph.mem.pin===pin&&!!pin,'reminder');
   jump(98);press('.pfPull');check(ph.mem.torn,'pull tab');
   jump(99);press('.pfSpin');check(ph.mem.turn===1,'islands');
   jump(100);press('.pfLap');check(ph.mem.distance>0,'goal');
   jump(81);pickup();pickup();check(hud.querySelectorAll('.timer').length===2,'two pickups');act('lock');
   check(hud.querySelectorAll('.timer').length===2,'docked clocks');
   return fails;
 });
 assert.deepEqual(drills,[]);
 await p.evaluate(()=>{reset();advancePage(80,false)});
 const checks=await p.evaluate(()=>{
  let destinations=0,appRuns=0;
  const bad=new Set();
  const click=(op,root=hud)=>{
   const b=root.querySelector('[data-do="phone|'+op+'"]');
   if(!b)throw Error('Missing button '+(id+1)+'/'+map+'/'+op);
   b.scrollIntoView({block:'nearest',inline:'nearest'});
   const r=b.getBoundingClientRect();
   if(document.elementFromPoint(r.left+r.width/2,r.top+r.height/2)?.closest('button')!==b)bad.add([id+1,map,op].join('/'));
   b.click();
  };
  for(let i=80;i<140;i++){
   for(map=0;map<4;map++){
    reset();advancePage(i,false);
    for(const key of ['chat','stats','rep','settings']){
      click(key,i>=120?hud:hud.querySelector('.phHome'));
      if(ph.screen!==key)bad.add([i+1,map,key,'did not open'].join('/'));
      click('home');appRuns++;
    }
    for(const j of all()){
      if(map===0){
       click('efc');
       const boxes=[...hud.querySelectorAll('.phPin')].map(n=>n.getBoundingClientRect());
       if(boxes.some((a,k)=>boxes.some((b,l)=>l>k&&b.left<a.right&&a.left<b.right&&b.top<a.bottom&&a.top<b.bottom)))bad.add('overlapping pin');
       click('spot|'+j);
       if(ph.screen!=='chat'||ph.thread.at(-1).text!=='EFC at '+phBases[j]+'!'||hud.querySelector('.phMap'))bad.add([i+1,'efc',j].join('/'));
      }else{
       click('sites');click('target|'+j);
       if(ph.screen!=='calls'||selected!==j)bad.add([i+1,map,j].join('/'));
       const op=choices(j).find(x=>x!=='INC');
       const expected=phCopy(op);
       click('send|'+op);
       if(ph.thread.at(-1).text!==expected)bad.add([i+1,map,op,j].join('/'));
      }
      destinations++;
    }
   }
  }
  map=0;reset();advancePage(80,false);
  return {bad:[...bad].slice(0,15),destinations,appRuns};
 });
 assert.deepEqual(checks,{bad:[],destinations:2880,appRuns:960});
 if(build==='web'){
  await p.evaluate(()=>advancePage(97,false));
  const drag=async dy=>{
   const box=await p.locator('#hud .pfPull').boundingBox();
   const x=box.x+box.width/2,y=box.y+box.height/2;
   await p.mouse.move(x,y);await p.mouse.down();await p.mouse.move(x,y+dy,{steps:5});await p.mouse.up();
   return p.evaluate(()=>!!ph.mem.torn);
  };
  assert(!await drag(50));assert(await drag(-50));assert(await drag(-50));assert(!await drag(50));
  await p.evaluate(()=>advancePage(92,false));await p.locator('#hud .flipRight').focus();
  await p.keyboard.press('Enter');await p.keyboard.press('Enter');
  assert.equal(await p.evaluate(()=>ph.mem.flipper),'right');
  await p.evaluate(()=>advancePage(80,false));
  const power=button('power');
  await power.hover();await p.mouse.down();await p.mouse.move(14,14);await p.mouse.up();
  assert.equal((await stage())[0],'open');
  await power.hover();await p.mouse.down();await p.waitForTimeout(2200);
  assert.equal((await stage())[0],'open');await p.waitForSelector('.phOff');await p.mouse.up();
  assert.equal(await p.locator('#hud .phDevice').count(),0);
  await p.fill('.phOff input','/pingfist');await p.click('#incoming');assert.equal(await p.inputValue('.phOff input'),'/pingfist');await p.focus('.phOff input');await p.keyboard.press('Enter');assert.equal((await stage())[0],'open');
  await power.focus();await p.keyboard.down('Space');await p.waitForSelector('.phOff');await p.keyboard.down('Space');await p.keyboard.up('Space');
  await p.locator('.phMini').click();assert.equal((await stage())[0],'open');
 }
 for(const [width,height] of [[390,844],[1366,768],[320,670]]){
  await p.setViewportSize({width,height});
  const bad=await p.evaluate(()=>{
   const out=[];
   for(let i=80;i<140;i++){
    advancePage(i,false);
    for(const compact of [true,false])for(const mode of ['open','dock']){
     small=compact;ph.mode=mode;refresh();
     const r=hud.getBoundingClientRect();
     if(document.body.scrollWidth>innerWidth||r.right>innerWidth+1||r.left<0||r.top<$('#review').getBoundingClientRect().bottom-1||r.bottom>$('#labbar').getBoundingClientRect().top+1)out.push([i+1,compact,mode]);
    }
   }
   return out.slice(0,4);
  });
  assert.deepEqual(bad,[],width+' layout '+JSON.stringify(bad));
 }
 await p.close();assert.deepEqual(errors,[]);
 console.log('PASS '+build+' · 60 phones, 960 app openings, 2880 destination calls, controls, chat, settings, sizes and pickups');
}
(async()=>{
 const channel=process.env.PF_BROWSER||(process.platform==='win32'?'msedge':'chrome');
 const browser=await chromium.launch({channel,headless:true});
 try{await run(browser,'offline');await run(browser,'web')}finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
