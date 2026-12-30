'use strict';
const {readFileSync,statSync,writeFileSync,unlinkSync}=require('node:fs');
const {tmpdir}=require('node:os');
const {randomUUID}=require('node:crypto');
const {join}=require('node:path');
const {pathToFileURL}=require('node:url');
const {setTimeout:delay}=require('node:timers/promises');

// The portable HTML is large and another local build may truncate it during
// navigation or reload. Pin a complete, unmodified file for this page only.
// Never retry a failed browser action, script error or product assertion.
module.exports=async function portablePhone(page,source){
 for(let i=0;i<8;i++){
  const before=statSync(source);
  const html=readFileSync(source);
  const after=statSync(source);
  if(before.mtimeMs===after.mtimeMs&&html.length===before.size&&html.length===after.size&&
    html.subarray(-128).toString('utf8').trimEnd().endsWith('</script></body></html>')){
   const file=join(tmpdir(),'ipeel-story-'+randomUUID()+'.html');
   writeFileSync(file,html,{flag:'wx'});
   page.once('close',()=>unlinkSync(file));
   return pathToFileURL(file).href;
  }
  await delay(100);
 }
 throw Error('Incomplete or changing offline phone. Finish the build before running browser checks.');
};
