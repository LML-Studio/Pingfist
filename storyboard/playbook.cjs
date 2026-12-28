// Publish the concept deck beside the original storyboard. The offline copy
// embeds the five atlases and the font so a single HTML file works in a browser.
const fs = require('node:fs');
const path = require('node:path');
module.exports = function buildPlaybook(dist,web,include) {
  const lab = path.join(dist,'playbook');
  const media = path.join(__dirname,'..','iPeel','Media');
  const read = name => fs.readFileSync(path.join(__dirname,'lab',name),'utf8');
  const data = (file,mime) => 'data:'+mime+';base64,'+fs.readFileSync(file,'base64');
  const names = ['arena','roster','fighters','moves','sites'];
  const font = 'BarlowCondensed-Bold.ttf';
  const license = 'BarlowCondensed-OFL.txt';
  fs.mkdirSync(lab,{recursive:true});
  fs.copyFileSync(path.join(media,license),path.join(lab,license));
  let html=read('index.html');
  const styles=[...html.matchAll(/<link rel="stylesheet" href="([\w-]+\.css)">/g)].map(m=>m[1]);
  const scripts=[...html.matchAll(/<script src="([\w-]+\.js)"><\/script>/g)].map(m=>m[1]);
  // Accept the original archive path as well as the current font location.
  let css=styles.map(read).join('\n').replace(/\.\.\/\.\.\/(?:Pingfist|iPeel)\/Media\/BarlowCondensed-Bold\.ttf/, () =>
    web ? './'+font : data(path.join(media,font),'font/ttf'));
  html=html.replace(/<link rel="stylesheet" href="(?!studio\.css)[\w-]+\.css">\s*/g,'');
  const terrain='art/gulch.svg';
  if(web)include(terrain);
  else css=css.replaceAll('../'+terrain,()=>data(path.join(__dirname,terrain),'image/svg+xml'));
  if (web) {
    for (const asset of names) include('art/'+asset+'.png');
    fs.copyFileSync(path.join(media,font),path.join(lab,font));
    for (const file of scripts) fs.writeFileSync(path.join(lab,file),read(file));
    fs.writeFileSync(path.join(lab,'studio.css'),css);
  } else {
    for (const asset of names) css=css.replaceAll('../art/'+asset+'.png', () =>
      data(path.join(__dirname,'art',asset+'.png'),'image/png'));
    html=html.replace('<link rel="stylesheet" href="studio.css">',()=>'<style>'+css+'</style>')
      .replace(/<script src="([\w-]+\.js)"><\/script>/g,(_,name)=>'<script>'+read(name)+'</script>')
      .replace('</head>',()=> '<!--\n'+fs.readFileSync(path.join(media,license),'utf8').replaceAll('--','- -')+'\n-->\n</head>');
  }
  fs.writeFileSync(path.join(lab,'index.html'),html);
};
