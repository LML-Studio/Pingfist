// Package the storyboard's two original portrait sheets and two vector masks.
// Run from the repository root with Node, playwright-core and Edge.
const fs = require('node:fs');
const {chromium} = require('playwright-core');
const source = fs.readFileSync('storyboard/phone/social.js', 'utf8');
const images = ['roster', 'fighters'].map(name =>
  'data:image/png;base64,' + fs.readFileSync('storyboard/art/'+name+'.png').toString('base64'));
for (const name of ['owl','fox']) {
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="256" height="256">' +
    source.split("const "+name+"='")[1].split("';")[0] + '</svg>';
  images.push('data:image/svg+xml;base64,'+Buffer.from(svg).toString('base64'));
}
async function build(){
  const browser = await chromium.launch({channel:process.env.PF_BROWSER || 'msedge',headless:true});
  try {
    const page = await browser.newPage();
    const output = await page.evaluate(async urls=>{
      const set = await Promise.all(urls.map(async url=>{
        const im = new Image();
        im.src=url;
        await im.decode();
        return im;
      }));
      const tint=['#4866f4','#fd734c','#00b5aa','#a769f8','#ca4ba0','#228ee3','#ef5361','#3e9c84','#885bc3','#d46a3c'];
      const canvas=document.createElement('canvas');
      canvas.width=canvas.height=256;
      const g=canvas.getContext('2d');
      g.imageSmoothingQuality='high';
      const files=[];
      for(let i=0;i<10;i++){
        g.clearRect(0,0,256,256);
        g.save();
        g.beginPath();
        g.arc(128,128,127,0,Math.PI*2);
        g.clip();
        const gradient=g.createRadialGradient(180,40,12,128,128,180);
        gradient.addColorStop(0,'#fff4c6');
        gradient.addColorStop(.65,tint[i]);
        gradient.addColorStop(1,'#281637');
        g.fillStyle=gradient;
        g.fillRect(0,0,256,256);
        if(i<8){
          const art=set[Math.floor(i/4)], w=art.width/2;
          g.translate(256,0);
          g.scale(-1,1);
          g.filter='hue-rotate(24deg)';
          g.drawImage(art,i%2*w,Math.floor(i%4/2)*w,w,w,0,0,256,256);
        } else g.drawImage(set[i-6],14,14,228,228);
        g.restore();
        const pixels=g.getImageData(0,0,256,256).data;
        let s='';
        for(let j=0;j<pixels.length;j+=8192)s+=String.fromCharCode(...pixels.subarray(j,j+8192));
        files.push(btoa(s));
      }
      return files;
    },images);
    fs.mkdirSync('iPeel/Media/Social',{recursive:true});
    output.forEach((file,index)=>{
      const pixels=Buffer.from(file,'base64'), bytes=Buffer.alloc(18+pixels.length);
      bytes[2]=2; bytes[16]=32; bytes[17]=8;
      bytes.writeUInt16LE(256,12); bytes.writeUInt16LE(256,14);
      for(let i=0;i<65536;i++){
        const a=i*4, b=18+4*((255-(i>>8))*256+(i%256));
        bytes[b]=pixels[a+2]; bytes[b+1]=pixels[a+1]; bytes[b+2]=pixels[a]; bytes[b+3]=pixels[a+3];
      }
      fs.writeFileSync('iPeel/Media/Social/Face'+(index+1)+'.tga',bytes);
    });
  } finally {await browser.close();}
}
build().catch(e=>{console.error(e);process.exitCode=1;});
