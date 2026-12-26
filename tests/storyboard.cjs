'use strict';
const { chromium } = require('playwright-core');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const { pathToFileURL } = require('node:url');
const web = process.argv.includes('--web');
const dist = path.resolve(__dirname, '../storyboard/dist', web?'web':'offline');
const html = fs.readFileSync(path.join(dist,'index.html'),'utf8');
assert.match(html, /<html lang="en">/);
for (const name of ['fighters','moves','ridges','roster','sites']) {
  assert.equal(html.includes('url("art/'+name+'.png")'),web,'Unexpected asset mode for '+name);
  assert.equal(fs.existsSync(path.join(dist,'art',name+'.png')),web,'Unexpected file set for '+name);
}
const server = http.createServer((req, res) => {
  const file = req.url === '/' ? 'index.html' : req.url.slice(1);
  if (!/^(index\.html|(styles|art)\/[\w-]+\.(svg|png))$/.test(file) ||
      !fs.existsSync(path.join(dist,file))) return res.writeHead(404).end();
  res.setHeader('Content-Type', file.endsWith('.svg')?'image/svg+xml':file.endsWith('.png')?'image/png':'text/html; charset=utf-8');
  fs.createReadStream(path.join(dist, file)).pipe(res);
});
async function run() {
  let url = pathToFileURL(path.join(dist,'index.html')).href;
  if (web) {
    await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
    url = 'http://127.0.0.1:'+server.address().port+'/';
  }
  const channel = process.env.PF_BROWSER || (process.platform==='win32'?'msedge':'chrome');
  const browser = await chromium.launch({channel, headless:true});
  try {
    const errors = [];
    const p = await browser.newPage({viewport:{width:1440,height:900},reducedMotion:'reduce'});
    p.on('pageerror', e=>errors.push(e.message));
    p.on('requestfailed', r=>errors.push(r.url().slice(0,90)));
    p.on('response', r=>{if (r.status()>=400) errors.push(r.url().slice(0,90))});
    p.setDefaultTimeout(10000);
    const go = async key => {
      // Let the last render finish before replacing the document. Edge may otherwise
      // cancel pending sprite loads as the previous page's object URLs expire.
      if (p.url() !== 'about:blank') {
        await p.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(() => done()))));
        await p.waitForLoadState('networkidle');
      }
      await p.goto('about:blank');
      await p.goto(url+'#'+key);
      await p.waitForSelector('html[data-moves][data-roster][data-faces][data-sites][data-ridges]');
    };
    const gesture = (a,b) => p.click('[data-do="'+a+'"][data-val="'+b+'"]');
    async function terrain(key, cls) {
      await go(key);
      await p.locator('.'+cls+' .ground').evaluate(async el=>{
        const im = new Image();
        im.src = getComputedStyle(el).backgroundImage.slice(5,-2);
        await im.decode();
        if (!im.naturalWidth) throw Error('Blank terrain');
      });
    }
    // A received alert can coexist with a call without spending more quota.
    await terrain('AB','basin');
    assert.match(await p.textContent('.scopeTarget'),/Farm.*Selected/);
    await gesture('toggleSite',0);
    assert.match(await p.textContent('.scopeTarget'),/Stables.*Local/);
    await p.click('.cmd.help');
    assert.equal(await p.textContent('#callSpeech strong'),'HELP Stables! Reinforce now!');
    await p.keyboard.press('a');
    assert.equal(await p.textContent('#allyAlert strong'),'Attack Mine!');
    assert.equal(await p.textContent('#stocks'),'1');
    await p.keyboard.press('k');
    assert.equal(await p.textContent('.heatMark strong'),'1');
    assert.equal(await p.textContent('#callSpeech strong'),'HELP Stables! Reinforce now!');
    await gesture('mode',1);
    assert.equal(await p.locator('.edgeGrip.west:not(.pinned)').count(),1);
    await p.click('.edgeGrip');
    assert.equal(await p.isVisible('#rig'),false);
    const grip=p.locator('.edgeGrip.pinned.west');
    const rectGrip=await grip.boundingBox();
    await grip.press('ArrowUp');
    const movedGrip=await grip.boundingBox();
    assert(movedGrip.y<rectGrip.y && movedGrip.x===rectGrip.x);
    await grip.click();
    assert.equal(await p.isVisible('#rig'),true);
    assert.equal(await p.locator('.edgeGrip.west:not(.pinned)').count(),1);
    await p.click('.launcher',{button:'right'});
    await p.click('[data-do=fieldEditor]');
    assert.equal(await p.locator('#fieldChoice option').count(),25);
    await p.fill('#fieldDraft','/run');
    assert(await p.isDisabled('[data-do=saveMessage]'));
    await p.keyboard.press('Escape');

    await terrain('AB','basin');
    assert.match(await p.textContent('.balanceLabel'),/Nearby pressure/);
    assert.equal(await p.textContent('footer [data-val=book] span'),'Fieldbook');
    await p.click('.cmd.inc');
    assert.equal(await p.textContent('#picker .label strong'),'Send help');
    assert.equal(await p.textContent('#picker [data-do=count][data-val=x]'),'Call exact');
    await gesture('assist','2');
    await gesture('count','x');
    assert.equal(await p.innerText('#text'),'Farm - 12 incoming, send 2!');
    await terrain('AB','basin');
    await p.evaluate(()=>{ window.at = 100000; Date.now=()=>window.at });
    const advance = ms=>p.evaluate(t=>{
      window.at = 100000+t;
      document.dispatchEvent(new Event('visibilitychange'));
    },ms);
    const stock = async n=>assert.equal(await p.textContent('#stocks'),String(n));
    await gesture('node',0);
    await p.click('.cmd.inc');
    await gesture('assist',1);
    await p.fill('#qty','7');
    await gesture('count','x');
    assert.equal(await p.innerText('#text'),'Stables - 7 incoming, send 1!');
    await stock(1);
    await advance(3000);
    await gesture('map',0);
    const north = '.spot[data-val="1"]';
    await p.click(north);
    assert.equal(await p.innerText('#text'),'EFC in their tunnel!');
    await stock(0);
    await advance(4000);
    await p.click(north,{button:'right'});
    assert.match(await p.innerText('#text'),/Two calls/);
    await advance(4999); await stock(0);
    await advance(5000); await stock(1);
    await advance(7999); await stock(1);
    await advance(8000); await stock(2);
    assert.doesNotMatch(await p.innerText('#text'),/Support our FC/);
    await terrain('WSG','gulch');
    assert.equal(await p.locator('.spot').count(),17);
    const tot = p.locator('.spot.tot').first();
    await tot.hover();
    await p.waitForSelector('#microTip .hintAlly');
    const hint = await p.innerText('#microTip');
    for (const s of ['Top of Tunnel','Left · EFC','Right · Our FC']) assert(hint.includes(s),hint);
    await tot.click();
    assert.match(await p.innerText('#text'),/^EFC .*ToT/);
    await tot.click({button:'right'});
    assert.match(await p.innerText('#text'),/^Support our FC .*ToT/);
    await stock(0);
    await terrain('WSG','gulch');
    await p.click('footer [data-val=setup]');
    await gesture('team',1);
    await p.keyboard.press('Escape');
    await p.click('.titlepin');
    await p.selectOption('select[data-flag="0"]','3');
    await p.keyboard.press('Escape');
    await p.click(north);
    assert.match(await p.innerText('#text'),/unknown/i);
    await stock(2);
    await p.click(north,{button:'right'});
    assert.equal(await p.innerText('#text'),'Support our FC in our tunnel!');
    await stock(1);
    await go('WSG');
    await p.click('footer [data-val=setup]');
    await gesture('team',1);
    await p.keyboard.press('Escape');
    await p.click('.titlepin');
    await p.selectOption('select[data-flag="0"]','0');
    await p.keyboard.press('Escape');
    await p.click(north);
    assert.equal(await p.innerText('#text'),'EFC in our tunnel!');
    await p.click('.spot[data-val="13"]',{button:'right'});
    assert.equal(await p.innerText('#text'),'Support our FC on our ToT!');
    await go('AB');
    // The three route previews must match the drawing, including the two junctions.
    const model = JSON.parse(fs.readFileSync(path.resolve(__dirname,'../storyboard/src/carnet.json'),'utf8')).maps[1];
    const art = fs.readFileSync(path.resolve(__dirname,'../storyboard/art/basin.svg'),'utf8');
    const [loop,forks,cliff] = model.trace.map(t=>t[2]);
    assert(art.includes('id="loop" d="'+loop+'"')&&art.includes('id="cross" d="'+forks+'"'));
    assert.equal(loop.match(/M/g).length,1);
    assert.equal(forks.match(/M/g).length,2);
    assert(loop.includes(cliff.slice(1)) && loop.endsWith('Z'));
    for(const fork of forks.matchAll(/M(\d+ \d+)L/g)) assert(loop.includes(fork[1]));
    for(let i=0;i<3;i++){
      await gesture('open','book');await gesture('open','trail');await gesture('path',i);
      assert.equal(await p.getAttribute('.inkMap .track path','d'),model.trace[i][2]);
      await gesture('path',-1);
    }
    // Reduced motion still gives one private, static mark, never an extra message.
    const koCount = async n=>assert.equal(await p.locator('#koStamp').count(),n);
    const initial = await p.innerText('#text');
    await p.keyboard.press('k');
    await koCount(1);
    assert.equal(await p.locator('#koStamp').evaluate(el=>el.getAnimations({subtree:true}).length),0);
    assert.equal(await p.locator('#koStamp').evaluate(el=>getComputedStyle(el).pointerEvents),'none');
    assert.equal(await p.innerText('#text'),initial);
    await p.keyboard.press('k');
    await koCount(1);
    assert.equal(await p.locator('#koBalloon.level1').count(),1);
    await stock(2);
    await p.click('.cmd.inc');await koCount(0);
    await p.keyboard.press('k');await koCount(0);
    await p.keyboard.press('Escape');
    const effects = async()=>{await p.click('header [data-val=config]');await gesture('open','arcade')};
    await effects();await p.selectOption('#koDuration','0');await p.keyboard.press('Escape');
    await p.keyboard.press('k');await koCount(0);
    assert.equal(await p.locator('#koBalloon').count(),1);
    await effects();await p.selectOption('#koDuration','3');await p.uncheck('#bubbles');
    await p.keyboard.press('Escape');
    await go('AB');
    await p.keyboard.press('k');await koCount(1);
    assert.equal(await p.locator('#koBalloon').count(),0);
    await p.waitForSelector('#koStamp',{state:'detached',timeout:5500});
    await stock(2);
    await effects();await p.check('#bubbles');await p.keyboard.press('Escape');
    await gesture('mode',1);
    for (const show of [false,true]) {
      await p.click('header [data-val=config]');
      await p.setChecked('#displayLauncher',show);
      await p.keyboard.press('Escape');
      assert.equal(await p.locator('.launcher').count(),Number(show));
    }
    await gesture('mode',0);
    await terrain('DS','isles');
    assert.equal(await p.locator('.river button').count(),3);
    await terrain('AV','pass');
    assert.equal(await p.locator('.avkey').count(),21);
    await go('queue');
    assert.match(await p.textContent('#qTitle'),/PvP Report/);
    assert.deepEqual(await p.locator('.qTabs button span').allTextContents(),['Overview','Session','Records','Reputation']);
    const clocks = () => p.locator('#qBoard [data-clock]').evaluateAll(xs=>new Set(xs.map(x=>x.dataset.clock)).size);
    assert.equal(await clocks(),1);
    await p.click('.qLock');
    const report=await p.locator('#qBoard').boundingBox();
    await p.press('.qGrip','ArrowLeft');
    assert((await p.locator('#qBoard').boundingBox()).width<report.width);
    await p.click('.qLock');
    assert.equal(await p.isVisible('.qGrip'),false);
    await p.click('[data-q=queues]');
    await p.click('[data-q=all]');
    assert.equal(await clocks(),4);
    await p.click('[data-q=invite]');
    await p.click('.lineup');
    assert.equal(await clocks(),3);
    await go('names');
    assert.equal(await p.locator('.npItem').count(),36);
    assert.equal(await p.textContent('#npGroup option:first-child'),'All 36 names');
    await go('styles');
    await p.waitForSelector('figure .demo');
    assert.equal(await p.locator('#lookSel option').count(),40);
    assert.equal(await p.textContent('figure figcaption'),'26 · Counterattack');
    await go('relief');
    await p.waitForSelector('img.plan');
    await p.setViewportSize({width:390,height:844});
    await terrain('AB','basin');
    await p.locator('.cmd.inc').click();
    await p.keyboard.press('Escape');
    assert.equal(await p.locator('[data-do=count]').count(),0);
    await stock(2);
    await p.click('.cmd.inc');
    await gesture('assist',2);
    await gesture('count','x');
    assert.equal(await p.innerText('#text'),'Farm - 12 incoming, send 2!');
    await stock(1);
    await p.click('.cmd.inc');
    await p.click('#picker .ranges button');
    await stock(0);
    assert.equal(await p.innerText('#text'),'Farm - 1–2 incoming!');

    // Use Chromium touch input on a separate small device. Dragging away must cancel.
    const phone = await browser.newPage({viewport:{width:390,height:844},hasTouch:true,isMobile:true,reducedMotion:'reduce'});
    phone.on('pageerror', e=>errors.push(e.message));
    phone.setDefaultTimeout(10000);
    await phone.goto(url+'#WSG');
    await phone.waitForSelector('html[data-moves]');
    const spot = phone.locator(north);
    await spot.scrollIntoViewIfNeeded();
    const rect = await spot.boundingBox();
    const finger = {x:rect.x+rect.width/2,y:rect.y+rect.height/2};
    const cdp = await phone.context().newCDPSession(phone);
    const touch = (type, ...touchPoints) => cdp.send('Input.dispatchTouchEvent',{type,touchPoints});
    await touch('touchStart',finger);
    await touch('touchMove',{x:finger.x+55,y:finger.y});
    await touch('touchEnd');
    assert.equal(await phone.textContent('#stocks'),'2');
    await touch('touchStart',finger);
    await phone.waitForTimeout(550);
    await touch('touchEnd');
    assert.equal(await phone.innerText('#text'),'Support our FC in their tunnel!');
    assert.equal(await phone.textContent('#stocks'),'1');
    await spot.tap();
    assert.equal(await phone.innerText('#text'),'EFC in their tunnel!');
    assert.equal(await phone.textContent('#stocks'),'0');
    await phone.close();

    // Move a fresh HUD to the opposite half without disturbing the other exercises.
    const left=await browser.newPage({viewport:{width:1440,height:900},reducedMotion:'reduce'});
    left.on('pageerror', e=>errors.push(e.message));
    left.setDefaultTimeout(10000);
    await left.goto(url+'#AB');
    // Reproduce a 106px overflow with wider system fonts, even on Windows.
    await left.addStyleTag({content:'header{min-width:1546px}'});
    await left.click('[data-do="mode"][data-val="1"]');
    await left.click('.launcher',{button:'right'});
    await left.click('#sheet [data-do="fieldLock"]');
    const portrait=await left.locator('.heroStrip .visual').boundingBox();
    const start=portrait.x+portrait.width/2, y=portrait.y+portrait.height/2;
    await left.mouse.move(start,y);
    await left.mouse.down();
    await left.mouse.move(start-810,y,{steps:12});
    await left.mouse.up();
    await left.click('.lockHud');
    const tab=left.locator('.edgeGrip:not(.west)');
    const before=await tab.boundingBox();
    assert(before.x>0 && before.x<720);
    await tab.click();
    const folded=await left.locator('.edgeGrip.pinned:not(.west)').boundingBox();
    assert(folded.x>=0 && folded.x<12);
    await tab.click();
    assert.equal((await tab.boundingBox()).x,before.x);
    await left.close();
    assert.deepEqual(errors,[]);
    console.log(channel,web?'http':'file','OK · Farm, Stables, 0/3/4/5/8s, both factions, hidden launcher, two carrier gestures, hints, four terrains, 21 AV sites, queues 1→4→3, design, mobile and three touch gestures, routes and private K.O.');
  } finally { await browser.close() }
}
run().catch(e=>{ console.error(e);process.exitCode=1 }).finally(()=>server.close());
