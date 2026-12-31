'use strict';
// Read only the literal data. Neither source file runs in this check.
const assert=require('node:assert/strict');
const {readFileSync}=require('node:fs');
const {resolve}=require('node:path');

const source=file=>readFileSync(resolve(__dirname,'..',file),'utf8');
const lua=source('iPeel/Heart.lua');
const browser=source('storyboard/phone/romance.js');
const heart=JSON.parse(browser.match(/const heart=(\{[\s\S]*?\n \});/)[1]);

function readTable(key){
 const rows=key==='themes'?lua.match(/themes=\{(.*?)\}/)[1]:
  lua.split('local '+key+'={')[1].split(/\r?\n\}/)[0];
 // Convert Lua's array delimiters, leaving punctuation in quoted text alone.
 const json=rows.trim().replace(/,$/,'').replace(/"(?:\\.|[^"\\])*"|[{}]/g,
  token=>token==='{'?'[':token==='}'?']':token);
 return JSON.parse('['+json+']');
}
for(const [key,size] of Object.entries({themes:8,lines:72,prompts:26,replies:6,perfect:5,rewards:5})){
 assert.deepEqual(heart[key],readTable(key),'Heart.lua and browser disagree on '+key);
 assert.equal(heart[key].length,size,key);
}
assert.equal(new Set(heart.lines.map(row=>row[0].toLowerCase())).size,72);
for(const [keyword,id] of heart.prompts){
 assert.ok(keyword&&Number.isInteger(id)&&heart.lines[id-1],'Invalid keyword '+keyword);
}
for(const [prompt,masculine,feminine,photo] of heart.lines){
 assert.ok(prompt&&masculine&&feminine&&masculine!==feminine,prompt);
 if(photo!==undefined)for(const frame of [photo].flat()){
  assert.ok(Number.isInteger(frame)&&frame>=0&&frame<12,'Bonus frame in ordinary reply for '+prompt);
 }
}
console.log('PASS · 8 topics, 72 prompts, both voices, keyword IDs, photos and bonus captions match Heart.lua');
