'use strict';
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');
const [target,sha] = process.argv.slice(2);
assert(target && /^[a-f0-9]{40}$/.test(sha), 'Expected path to the wiki checkout and full source SHA');
const root = path.resolve(__dirname,'..');
const wiki = fs.realpathSync(target);
const git = (cwd,...args) => execFileSync('git',args,{cwd,encoding:'utf8'}).trim();
assert.equal(fs.realpathSync(git(wiki,'rev-parse','--show-toplevel')),wiki);
assert(/^(?:https:\/\/github.com\/|git@github.com:)LML-Studio\/iPeel\.wiki(?:\.git)?$/i.test(git(wiki,'remote','get-url','origin')));
assert.equal(git(wiki,'status','--porcelain'),'','Keep existing wiki edits before publishing');
assert.equal(git(wiki,'rev-parse','HEAD'),git(wiki,'rev-parse','@{u}'),'Sync with the wiki first');
assert.equal(git(root,'rev-parse','HEAD'),sha);
const source = path.join(root,'docs/wiki');
const pages = git(root,'ls-tree','--name-only',sha+':docs/wiki').split('\n');
const prefix = 'https://github.com/LML-Studio/iPeel';
const banner = 'https://raw.githubusercontent.com/LML-Studio/iPeel/'+sha+'/docs/media/phone/tour-home.jpg';
const output = new Map();
for (const page of pages) {
  assert(/^[_a-zA-Z-]+\.md$/.test(page),page);
  const original = git(root,'show',sha+':docs/wiki/'+page);
  assert.equal(original,fs.readFileSync(path.join(source,page),'utf8').trim().replace(/\r\n/g,'\n'));
  const published = original
    .replace(/\]\(([\w-]+)\.md(#[\w-]+)?\)/g,(_,p,anchor)=>{
      assert(pages.includes(p+'.md'),p);
      return ']('+prefix+'/wiki/'+p+(anchor||'')+')';
    })
    .replace(/\]\(\.\.\/media\/([\w./-]+)\)/g, (_, file) => {
      assert(!file.includes('..') && fs.existsSync(path.join(root,'docs','media',file)),file);
      return '](https://raw.githubusercontent.com/LML-Studio/iPeel/'+sha+'/docs/media/'+file+')';
    })
    .replace('git rev-parse HEAD','git checkout --detach '+sha+'\ngit rev-parse HEAD')
    .replaceAll(prefix+'/blob/main/',prefix+'/blob/'+sha+'/')
    .replaceAll(prefix+'/tree/main/',prefix+'/tree/'+sha+'/');
  const dest = path.join(wiki,page);
  if (fs.existsSync(dest)) assert(fs.lstatSync(dest).isFile(),page);
  output.set(dest,(page==='Home.md'?'[![iPeel by Tel&#39;Abim Mobile]('+banner+')](https://lml-studio.github.io/iPeel/phone/#ipeel)\n\n':'')+published+'\n');
}
for (const [dest,body] of output) fs.writeFileSync(dest,body);
console.log('Prepared',output.size,'guide files. Review the wiki diff before committing.');
