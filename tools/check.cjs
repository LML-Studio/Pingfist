'use strict';
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {Script} = require('node:vm');
const assess = require('./rc-review.cjs');
const response = (totalCount,nodes) => ({data:{repository:{issues:{totalCount,nodes}}}});
assert.equal(assess(response(0,[])).totalCount,0);
assert.equal(assess(response(1,[{number:1}])).totalCount,1);
assert.equal(assess(response(200,Array(100).fill({}))).totalCount,200);
assert.throws(()=>assess(response(1,[])));
assert.throws(()=>assess({errors:[{}],...response(0,[])}));
assert.throws(()=>assess({}));
const root = path.resolve(__dirname, '..');
const dirs = new Set(['.git', 'node_modules', 'dist', 'test-results', 'playwright-report']);
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
const json = name => JSON.parse(read('storyboard/src/' + name + '.json'));
const names = new Set();
function visit(dir) {
  for (const f of fs.readdirSync(path.join(root, dir), {withFileTypes:true})) {
    if (dirs.has(f.name)) continue;
    const rel = path.posix.join(dir, f.name);
    assert(!f.isSymbolicLink(), rel);
    names.add(rel);
    if (f.isDirectory()) visit(rel);
  }
}
visit('');
// Scope the native build to a single named add-on. Pages still builds from storyboard/.
const toc = read('iPeel/iPeel.toc');
const modules = toc.split(/\r?\n/).filter(x => x && !x.startsWith('#')).map(x => x.replaceAll('\\','/'));
const loadOrder = read('docs/wiki/Architecture.md').split('## Load order')[1].split('## Browser architecture')[0];
assert.deepEqual(Array.from(loadOrder.matchAll(/\/iPeel\/((?:Apps\/)?\w+\.lua)\)/g), m => m[1]), modules, 'Wiki module order differs from TOC');
assert.deepEqual(modules, [
  'Language.lua', 'Locales.lua', 'ReportLocales.lua', 'PhoneLocales.lua', 'Core.lua', 'Calls.lua',
  'Messages.lua', 'Ledger.lua', 'Signals.lua', 'Readings.lua', 'Effects.lua', 'Field.lua', 'Board.lua',
  'Dashboard.lua', 'Panels.lua', 'Integration.lua', 'Alerts.lua', 'Phone.lua', 'Texts.lua', 'Courtship.lua',
  'Heart.lua', 'Pickups.lua', 'Home.lua', 'WarTalk.lua', 'LocalMusic.lua', 'Music.lua', 'MusicUI.lua', 'Factions.lua',
  'Insights.lua', 'Inbox.lua', 'Dial.lua', 'Atlas.lua', 'Social.lua', 'Contacts.lua', 'Clock.lua',
  'LocalPhotos.lua', 'Camera.lua', 'Launchers.lua', 'Device.lua', 'FieldCheck.lua',
  'Apps/Core.lua', 'Apps/Network.lua', 'Apps/Driver.lua', 'Apps/Bell.lua', 'Apps/ExtrasRoutes.lua',
  'Apps/Extras.lua', 'Apps/ExtrasMeals.lua', 'Apps/ExtrasField.lua', 'Apps/Rider.lua', 'Apps/World.lua',
  'Apps/Journey.lua', 'Apps/Legacy.lua', 'Apps/Provider.lua', 'Apps/TravelTools.lua', 'Apps/Passport.lua',
  'Apps/WorldMapData.lua', 'Apps/WorldMapLocales.lua', 'Apps/WorldMap.lua', 'Apps/Native.lua',
  'Apps/BankLedger.lua', 'Apps/BankLocales.lua', 'Apps/Bank.lua',
  'Apps/CraftLocales.lua', 'Apps/CraftScan.lua', 'Apps/CraftWire.lua', 'Apps/Craft.lua',
  'Apps/NewsEdition.lua', 'Apps/News.lua', 'Main.lua',
]);
assert.deepEqual(toc.split(/\r?\n/).filter(line=>/^##\s*SavedVariables/i.test(line)),[
  '## SavedVariables: PingfistWelcomeDB, iPeelBankDB',
  '## SavedVariablesPerCharacter: PingfistDB',
], 'Account and per-character storage');
assert.equal(read('iPeel/LocalPhotos.lua').trim().split(/\r?\n/).at(-1), 'P.LocalPhotos={}', 'Do not include private photos');
assert(!Array.from(names).some(name=>name.startsWith('iPeel/Media/Local/')), 'Private textures stay out of source');
assert(read('iPeel/LocalMusic.lua').replace(/\r\n/g, '\n').replace(/\n$/, '') === 'local _,P=...\nP.localMusic={}', 'Do not include a private music index');
assert(!Array.from(names).some(name=>/^iPeel\/Media\/LocalMusic\//i.test(name)), 'Private music stays out of source');
assert(names.has('iPeel/Media/Phone/music.tga'), 'SpotiFight icon');
const runtime = new Set(['iPeel/iPeel.toc', 'iPeel/Bindings.xml', ...modules.map(f => 'iPeel/'+f)]);
for (const file of runtime) assert(names.has(file), file);
assert.match(toc, /^## Interface: 16001\r?$/m);
assert.match(toc, /^## IconTexture: Interface\\AddOns\\iPeel\\Media\\Phone\\Key\.tga\r?$/m);
assert.match(toc.replace(/\|c[a-f0-9]{8}|\|r/gi,''), /^## Title: iPeel\s+Tel'Abim Mobile\r?$/m);
const bindings = read('iPeel/Bindings.xml');
assert.match(bindings, /Pingfist_Toggle\(\)/);
assert.match(bindings, /<Binding\s+name="CLICK iPeelRitualButton:LeftButton"\s+category="ADDONS"\s*\/>/);
const nativeApps = read('iPeel/Apps/Native.lua');
assert(nativeApps.includes('BINDING_NAME_CLICK iPeelRitualButton:LeftButton'), 'Taxi ritual binding label');
assert.match(nativeApps, /CreateFrame\("Button",\s*"iPeelRitualButton",\s*\w+,\s*"SecureActionButtonTemplate"\)/);
for (const f of ['Edge.tga','Speech.tga','Heat.tga','Logo.tga','KO0.tga','KO1.tga','KO2.tga','BarlowCondensed-Bold.ttf','BarlowCondensed-OFL.txt',
                 ...['AB','AV','DS','WSG'].flatMap(code => ['','A','H'].map(team => code+team+'.tga'))]) {
  assert(names.has('iPeel/Media/'+f),f);
}
for (const [id,height] of [['Speech',1024],['Heat',512]]) {
  const atlas=fs.readFileSync(path.join(root,'iPeel/Media/'+id+'.tga'));
  assert(atlas[2]===2 && atlas[16]===32 && atlas[17]===8 && atlas.readUInt16LE(12)===512 &&
    atlas.readUInt16LE(14)===height && atlas.length===18+512*height*4,id);
  const frames=new Set();
  for(let y=0;y<height;y+=128) for(let x=0;x<512;x+=128) {
    const rows=[];
    for(let row=0;row<128;row++){
      const i=18+4*((y+row)*512+x);
      rows.push(atlas.subarray(i,i+512));
    }
    const cel=Buffer.concat(rows);
    assert(cel.some((v,i)=>i%4===3 && v>0),id+' blank cel');
    frames.add(cel.toString('base64'));
  }
  assert.equal(frames.size,height/32,id+' repeated cel');
}
for (const id of ['Frame','Pane','Tab','Selected','Flash','Gauge','Ring','Glyphs','Slices','Heroes']) {
  const file = 'iPeel/Media/Dash'+id+'.tga';
  const tga = fs.readFileSync(path.join(root,file));
  const w=tga.readUInt16LE(12), h=tga.readUInt16LE(14);
  assert(tga[2]===2 && tga[16]===32 && tga[17]===8 && !(w&(w-1)) && !(h&(h-1)) && tga.length===18+w*h*4,file);
}
for (const [w,h,ids] of [
  [128,128,['folder','soulber','doughdash']],
  [512,128,['routes','kitchen','counter']],
  [1024,512,['taxiSpread','mealSpread']],
  [64,64,['bread','water','meal','bag','compass','tram','receipt','cloche']],
]) {
  for (const id of ids) {
    const file = 'iPeel/Apps/Art/'+id+'.tga';
    assert(names.has(file), file);
    const tga = fs.readFileSync(path.join(root,file));
    assert(tga[2]===2 && tga[16]===32 && tga[17]===8 && tga.readUInt16LE(12)===w &&
      tga.readUInt16LE(14)===h && tga.length===18+w*h*4,file);
    const pixels = tga.subarray(18);
    assert(pixels.some((v,i)=>i%4===3 && v===255) && pixels.some((v,i)=>i%4===3 && v===0),file+' alpha');
  }
}
for (const id of ['INDEX','NEXT','PREV','FOCUS','USE','BACK','REPORT']) {
  assert(bindings.includes('Pingfist_FieldKey("'+id+'")'), id);
}
const publicOgg = new Set(['Chill','Battle','Fanfare'].map(id => 'iPeel/Media/Music/'+id+'.ogg'));
publicOgg.add('iPeel/Media/Silence.ogg');
const cityArt=[
  ['WorldMap',2048,2048,'Day Night'], ['WorldMap',128,128,'Cab'],
  ['Bank',128,128,'Icon'], ['Bank',32,32,'Dot'], ['Bank',512,256,'Reef Sigh'],
  ['Bank',64,64,'Activity Coin Crew In Loot Mail Mob Next Out Quest Sale Trade Vendor Wallet'],
  ['Craft',128,128,'BonkBay Enchant Find Smith Stall'], ['Craft',256,256,'Clink Deal Nap'],
  ['Craft',512,256,'Backdrop'], ['News',128,128,'Icon'], ['News',512,128,'Mast'],
  ['News',128,256,'Paper'], ['News',512,256,'chest fish forge gate harbor press sheep'],
  ['News',512,256,'bounty chili comet daggers haste lock moose orb tier venom'],
  ['DailyCrit',512,256,'Alarm Clue Hound Seal Wanted Witness'],
].flatMap(([dir,w,h,items])=>items.split(' ').map(id=>[dir+'/'+id,w,h]));
const mediaFiles=cityArt.map(([id])=>'iPeel/Media/'+id+'.tga');
assert.deepEqual([...names].filter(n=>/^iPeel\/Media\/(Bank|Craft|News|DailyCrit|WorldMap)\//.test(n)).sort(),
  mediaFiles.sort(),'Unexpected or missing city artwork');
for (const [id,w,h] of [
  ...cityArt, ['Phone/stats',128,128], ['Moves',256,256],
  ['Stats/Arena',512,256], ['Stats/Ribbon',512,128],
  ...['Results','Rank','Trends','Maps','Report','Session','History','Filter','Source','Trophy','Honor',
    'Factions','Best','Settings'].map(id => ['Stats/'+id,64,64]),
  ...['sfPrevious','sfPlay','sfStop','sfNext','sfPower'].map(id => ['Phone/'+id,64,64]),
  ['Phone/reputation',128,128], ['EQuestFax/Mark',128,128], ['EQuestFax/Laurel',128,128],
  ['EQuestFax/Wanted',128,128], ['EQuestFax/Note',512,256], ['EQuestFax/Files',512,1024],
]) {
  const file='iPeel/Media/'+id+'.tga';
  assert(names.has(file),file);
  const tga=fs.readFileSync(path.join(root,file));
  assert(tga[2]===2 && tga[16]===32 && tga[17]===8 && tga.readUInt16LE(12)===w &&
    tga.readUInt16LE(14)===h && tga.length===18+w*h*4,file);
  assert(tga.subarray(18).some((v,i)=>i%4===3 && v>0),file+' blank texture');
}
for (const id of ['TapA','TapB','TapC','Focus','Call','Shield','Mend','Cleanse','Blocked','KO','Double','Surge','Buzz']) {
  for (const suffix of ['','Soft']) {
    const file = id==='KO' && !suffix ? 'tools/assets/Knockout.ogg' : 'iPeel/Media/'+id+suffix+'.ogg';
    publicOgg.add(file);
  }
}
for (const suffix of ['', 'Soft']) publicOgg.add('iPeel/Media/Phone/Static'+suffix+'.ogg');
// Earlier local installs can retain five ignored cues under the retired name.
// A force-added file must still fail, even if .gitignore lists its path.
for (const file of names) {
  if (!/\.ogg$/i.test(file) || publicOgg.has(file)) continue;
  const retired=/^Pingfist\/Media\/(?:KO|(?:Warhorn|Charge)(?:Soft)?)\.ogg$/.test(file);
  const ignored=retired && require('node:child_process').spawnSync('git',['check-ignore','-q','--',file],{cwd:root}).status===0;
  assert(ignored, 'Review public Ogg files: '+file);
}
for (const file of publicOgg) {
  assert(names.has(file), file);
  const bytes = fs.readFileSync(path.join(root,file));
  assert(bytes.toString('ascii',0,4)==='OggS' && bytes.toString('ascii',29,35)==='vorbis', file);
}
assert(!Array.from(names).some(name=>/^(?:iPeel|tools\/SpotiFight)\/.*\.(?:mp3|wav|flac|m4a|midi?|sf[23])$/i.test(name)),
       'Keep personal music inputs outside the checkout');
const tests = new Set(['run','hud','calls','signals','regressions','surfaces','field','wow','ledger','dashboard','rank','character','edge','locales','messages','field7','arcade7','speech8','heat8','rally9','hud10','alerts10','tactics7','readings7','recovery'].map(f => 'tests/alpha/'+f+'.lua'));
for(const part of ['partner_choice','wuber_rider','wuber_eats'])tests.add('tests/'+part+'.lua');
tests.add('tests/guard_radio.lua');
tests.add('tests/early_search.lua');
tests.add('tests/edition.lua');
tests.add('tests/zone_resume.lua');
for(const part of ['controls','history','login','tablet','trends'])tests.add('tests/stats-'+part+'.lua');
for(const part of ['side_volume','edge_notices','warsong_phone'])tests.add('tests/'+part+'.lua');
for(const part of ['dial','phone','utilities','social','inbox','insights','tablet','factions','letters','unread','glance','camera','heart','heart-rewards','comedy','wartalk','wake'])tests.add('tests/'+part+'.lua');
for(const part of ['music','music-engine','music-ui','localization','field_chat','taxi','equestfax','dispatch_locales','issue53_field','issue53_results','issue53_consent','issue53_town'])tests.add('tests/'+part+'.lua');
for(const part of ['bank','bank-ui','bank-persistence','city','craft','craft_scan','craft_wire','discovery','discovery_phone',
  'flicker','music_login','news','pickups','pvpmark','widget-music','worldmap','worldmap_data'])tests.add('tests/'+part+'.lua');
assert(names.has('tests/city.cjs'),'Interactive city tests');
const albums=Array.from(names).filter(name=>/^iPeel\/Media\/Album\/[a-z]+(?:-\d\d)?\.blp$/.test(name));
assert.equal(albums.length,353);
const matchArt=Array.from(names).filter(n=>/^iPeel\/Media\/Match\/(?:0\d|1\d|2[0-4])\.blp$/.test(n));
assert.equal(matchArt.length,25);
albums.push(...matchArt);
for(const name of albums)assert.equal(fs.readFileSync(path.join(root,name)).toString('ascii',0,4),'BLP2');
for (const test of tests) assert(names.has(test),test);
let links = 0;
for (const name of names) {
  assert(runtime.has(name) || albums.includes(name) || tests.has(name) || !/\.(toc|lua|wtf|blp|bak|zip)$/i.test(name), name);
  if (!runtime.has(name) && !tests.has(name) && !/\.(pyw?|md|js|json|css|html|yml|svg|cjs|yaml|txt|xml)$/i.test(name)) continue;
  const data = read(name);
  // Check literal punctuation and character references that would render the same way.
  assert(!data.includes(String.fromCodePoint(0x2014)) &&
         !/&(?:mdash|#0*8212|#x0*2014);|\\u(?:2014|\{2014\})/i.test(data),
         name + ': use a short sentence or a keyboard hyphen');
  assert(!/file:\/\/\/[a-z]:|[a-z]:[\\/]Users[\\/]|codex-clip[b]oard-|gh[pousr]_[A-Za-z0-9]{24,}|github_pat_[A-Za-z0-9_]{35,}/i.test(data), name + ': check for local data');
  if (!name.endsWith('.md')) continue;
  for (const match of data.matchAll(/\]\(<?([^\s)>]+)>?\)/g)) {
    let p = match[1].replace(/^https:\/\/github.com\/LML-Studio\/iPeel\/(?:tree|blob)\/main\//,'');
    if (/^(https?:|#)/.test(p)) continue;
    const dir = p === match[1] ? path.posix.dirname(name) : '';
    p = path.posix.normalize(path.posix.join(dir, decodeURIComponent(p.split('#')[0]))).replace(/\/$/,'');
    assert(names.has(p), name+' → '+p);
    links++;
  }
}
const maps = json('carnet').maps;
assert.equal(maps.length,4);
for (const item of maps) {
  assert.equal(item.trace.length,3);
  assert(names.has('storyboard/'+item.ref));
}
assert.equal(json('brands').items.length,36);
assert.equal(json('styles').items.length,40);
assert.equal(fs.readdirSync(path.join(root,'storyboard/audio')).filter(x=>x.endsWith('.mp3')).length,12);
const html = read('storyboard/dist/offline/index.html');
assert(!/asset\(|\/\* (theme|body) \*\//.test(html), 'Unresolved build directive');
const phone = read('storyboard/dist/offline/phone/index.html');
assert(!phone.includes('/* run */') && !phone.includes('/* style */') && !phone.includes('../art/'));
new Script(phone.split('<script>')[1].split('</script>')[0], {filename:'phone/index.html'});
const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/gi)];
assert.equal(scripts.length,1);
new Script(scripts[0][1], {filename:'index.html'});
console.log('Checked', links, 'local links, 4 terrains, 12 routes, 40 panel studies, 36 names, 12 storyboard sounds and both storyboard scripts.');
