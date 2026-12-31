// Offline static build. Requires only Node's standard library.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = __dirname;
const dist = path.join(root, 'dist', process.argv.includes('--web')?'web':'offline');
const read = name => fs.readFileSync(path.join(root, 'src', name), 'utf8');
const json = name => JSON.parse(read(name + '.json'));
const book = json('carnet');
const styles = json('styles');
const docs = json('sources');
const brands = json('brands');
const sheets = {};
const bank = {};
const embed = data => JSON.stringify(data).replaceAll('<', '\\u003c');

fs.mkdirSync(dist, {recursive:true});
function include(name) {
  assert(/^(?:art|styles)\/[a-zA-Z0-9_-]+\.(png|svg)$/.test(name), name);
  const target = path.join(dist, name);
  fs.mkdirSync(path.dirname(target), {recursive:true});
  fs.copyFileSync(path.join(root,name), target);
  return name;
}
// Read sprite dimensions now. The browser only fetches a style on demand.
for (const key of new Set(styles.items.map(item=>item[4]))) {
  const filename = include('styles/'+key+'.png');
  const data = fs.readFileSync(path.join(root, filename));
  assert.equal(data.toString('hex', 0, 8), '89504e470d0a1a0a');
  sheets[key] = [data.readUInt32BE(16),data.readUInt32BE(20)];
}
for (const track of fs.readdirSync(path.join(root, 'audio')).sort()) {
  if (!/^[a-zA-Z]+\.mp3$/.test(track)) continue;
  bank[path.parse(track).name] = fs.readFileSync(path.join(root,'audio',track),'base64');
}
const graphics = book.maps.map((map,i)=>
  `<img id="ref${i}" alt="" src="${include(map.ref)}">`).join('');
function artwork(file) {
  // Browsers isolate separate file:// images from the canvas used to scale the HUD.
  if (process.argv.includes('--web') || file.endsWith('.svg') || file === 'arena.png') return include('art/'+file);
  return 'data:image/png;base64,'+fs.readFileSync(path.join(root,'art',file),'base64');
}
const css = ['ink','fx','queue','names','tips','field'].map(n=>read(n+'.css')).join('\n')
  .replaceAll(/asset\(([a-z]+\.[a-z]+)\)/g, (_,s)=>'url("'+artwork(s)+'")');
const body = [
  'const {brands,book,styles,docs,sheets}='+embed({brands,book,styles,docs,sheets})+';',
  read('arena.js'), 'const fxBank='+embed(bank)+';',
  ...['arcade','queue','names','tools','tips','field'].map(n=>read(n+'.js')),
  "window.addEventListener('hashchange',deep); scene();deep();"
].join('\n');
const html = read('index.html').replace('<!-- graphics -->',()=>graphics)
  .replace('/* theme */',()=>css).replace('/* body */',()=>body);
fs.writeFileSync(path.join(dist, 'index.html'), html);
fs.writeFileSync(path.join(dist, '.nojekyll'), '');
fs.copyFileSync(path.join(root, '../design/ipeel/signatures.html'), path.join(dist, 'signatures.html'));
require('./handset.cjs')(dist,process.argv.includes('--web'),include);
require('./playbook.cjs')(dist, process.argv.includes('--web'), include);
console.log(`Built iPeel · ${book.maps.length} maps · ${styles.items.length} styles · ${Object.keys(bank).length} cues`);
