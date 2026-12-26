'use strict';

// Rebuild with node tools/dashboard-art.cjs on Windows with Edge and Impact.
// The design coordinates follow storyboard/src/queue.css. Only the fixed
// wordmark is baked in. The client supplies all portraits, labels and data.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const {chromium} = require('playwright-core');
const media = path.resolve(__dirname, '../Pingfist/Media');

function drawTextures() {
  const images = [];
  const radians = degrees => degrees * Math.PI / 180;
  function texture(name, width, height, w, h, draw) {
    // Author at twice the final resolution with the intended in-game aspect.
    const big = document.createElement('canvas');
    big.width = width * 2;
    big.height = height * 2;
    const g = big.getContext('2d', {willReadFrequently:true});
    g.scale(big.width / w, big.height / h);
    draw(g, w, h);
    const small = document.createElement('canvas');
    small.width = width;
    small.height = height;
    const out = small.getContext('2d', {willReadFrequently:true});
    out.drawImage(big, 0, 0, width, height);
    const bytes = out.getImageData(0, 0, width, height).data;
    let raw = '';
    for (let i = 0; i < bytes.length; i += 16384) {
      raw += String.fromCharCode(...bytes.subarray(i, i + 16384));
    }
    images.push({name, width, height, pixels:btoa(raw)});
  }
  function fill(g, color, x, y, w, h, corners = 0) {
    g.fillStyle = color;
    g.beginPath();
    g.roundRect(x, y, w, h, corners);
    g.fill();
  }
  function gradient(g, w, h, degrees, ...colors) {
    const dx = Math.sin(radians(degrees)), dy = -Math.cos(radians(degrees));
    const half = (Math.abs(w * dx) + Math.abs(h * dy)) / 2;
    const paint = g.createLinearGradient(w/2 - dx*half, h/2 - dy*half, w/2 + dx*half, h/2 + dy*half);
    colors.forEach(([stop, color]) => paint.addColorStop(stop, color));
    return paint;
  }
  function halftone(g, w, h, spacing, color) {
    g.fillStyle = color;
    g.beginPath();
    for (let y = spacing / 2; y < h; y += spacing) {
      for (let x = spacing / 2; x < w; x += spacing) {
        const r = spacing * .18;
        g.moveTo(x+r, y);
        g.arc(x, y, r, 0, 2 * Math.PI);
      }
    }
    g.fill();
  }
  function hatch(g, w, h, color) {
    g.strokeStyle = color;
    g.lineWidth = 2;
    g.beginPath();
    for (let x = 0; x < w + h * .58; x += 11.55) {
      g.moveTo(x, 0);
      g.lineTo(x - h * .57735, h);
    }
    g.stroke();
  }
  function masthead(g) {
    g.save();
    g.translate(5, 5);
    const w = 1084, h = 124;
    fill(g, gradient(g, w, h, 112, [.08,'#f91b83'], [.42,'#8d148e'], [.62,'#351564'], [1,'#190c28']), 0, 0, w, h);
    halftone(g, w, h, 7, '#0e061b52');
    g.scale(w * .54 / 100, h / 100);
    g.fillStyle = '#ffcd37bd';
    g.fill(new Path2D('M0 5L31 49 0 25 0 0 20 0 34 38 29 0 35 0 39 34 59 0 67 0 43 34 96 0 100 8 43 46 100 37 100 43 39 51 86 77 47 62 68 100 50 100 42 68 36 100 0 100 35 61 0 77Z'));
    g.restore();

    g.save();
    g.translate(294, 35);
    g.rotate(radians(-2));
    g.transform(1, 0, -.15, 1, 0, 0);
    fill(g, '#190825', -96, -12, 192, 24);
    g.restore();

    g.save();
    g.translate(198, 106);
    g.rotate(radians(-3));
    g.transform(1, 0, -.20, 1, 0, 0);
    g.font = '63px Impact';
    const width = g.measureText('PvP REPORT').width;
    if (Math.abs(width - 291) > 1) throw Error('The storyboard requires the local Impact typeface');
    g.scale(243 / width, .96);
    g.lineJoin = 'round';
    g.lineWidth = 2.4;
    for (const [x,y,ink] of [[5,6,'#ec1781'], [4,5,'#170621'], [2,3,'#170621'], [0,0,'#170621']]) {
      g.fillStyle = g.strokeStyle = ink;
      g.strokeText('PvP REPORT', x, y);
      g.fillText('PvP REPORT', x, y);
    }
    g.translate(0,-51);
    g.fillStyle = gradient(g, 0, 51, 180, [0,'#fff57c'], [.42,'#ffe624'], [1,'#ffbf0a']);
    g.fillText('PvP', 0, 51);
    g.fillStyle = gradient(g, 0, 51, 180, [0,'#ffffff'], [1,'#fff0d0']);
    g.fillText('REPORT', g.measureText('PvP ').width, 51);
    g.restore();
  }

  texture('Frame', 1024, 1024, 1094, 812, (g, w, h) => {
    fill(g, '#ecad35', 0, 0, w, h, [20,6,26,8]);
    fill(g, '#16091e', 2, 2, w-4, h-4, [18,4,24,6]);
    fill(g, '#10081d', 5, 5, w-10, h-10, [15,1,21,3]);
    g.clip();
    masthead(g);
    fill(g, '#0b0510', 5, 129, 1084, 4);
    fill(g, '#160822', 5, 133, 1084, 48);
    fill(g, '#733d91', 5, 181, 1084, 2);
    fill(g, '#724179', 5, 741, 1084, 1);
    g.translate(5,183);
    fill(g, '#1c0e2b', 0, 0, 1084, 558);
    g.clip();
    hatch(g, 1084, 558, '#2c143a66');
    g.scale(1084,558);
    const light = g.createRadialGradient(.38,-.4,0,.38,-.4,1.45);
    light.addColorStop(0, '#67218970');
    light.addColorStop(1, '#67218900');
    fill(g, light, 0, 0, 1, 1);
  });
  texture('Pane', 512, 512, 510, 428, (g, w, h) => {
    fill(g, '#0b0513', 0, 4, w, h-4, [12,4]);
    fill(g, '#52375f', 0, 0, w, h-4, [12,4]);
    fill(g, gradient(g, w, h, 119, [0,'#261437'], [.75,'#160e26']), 1, 1, w-2, h-6, [11,3]);
    g.clip();
    fill(g, '#ffffff0f', 1, 1, w-2, 1);
    hatch(g, w, h, '#ae8de402');
  });
  for (const selected of [false, true]) {
    texture(selected ? 'Selected' : 'Tab', 256, 64, 267, 48, (g,w,h) => {
      g.clip(new Path2D('M12 0H267L255 48H0Z'));
      const paint = selected ? gradient(g, w, h, 90, [0,'#ffd10e'], [1,'#fff272'])
                             : gradient(g, w, h, 135, [0,'#301447'], [1,'#2c143d']);
      fill(g, paint, 0, 0, w, h);
      if (selected) fill(g, '#ff8b08', 0, h-4, w, 4);
    });
  }
  texture('Flash', 512, 128, 502, 82, (g, w, h) => {
    g.clip(new Path2D('M5 3L482 0 477 5 502 5 492 75 251 82 0 77Z'));
    fill(g, gradient(g, w, h, 104, [0,'#ed097d'], [.48,'#8d168d'], [1,'#431b68']), 0, 0, w, h);
    halftone(g, w, h, 5, '#2406304f');
  });
  texture('Gauge', 512, 16, 390, 14, (g, w, h) => {
    fill(g, gradient(g, w, h, 180, [0,'#fff3a4'], [.33,'#ffcf18'], [1,'#ff9f15']), 0, 0, w, h);
    g.transform(1, 0, -.285, 1, 4, 0);
    for (let x = 18; x < w; x += 21) fill(g, '#1709126b', x, 0, 3, h);
  });
  texture('Ring', 256, 256, 120, 120, g => {
    g.translate(60,60);
    g.rotate(radians(-12));
    g.strokeStyle = '#443257';
    g.lineWidth = 1.5;
    g.beginPath();
    g.arc(0, 0, 54, 0, 2*Math.PI);
    g.stroke();
    const unit = 2*Math.PI*54 / 100;
    g.setLineDash([.35*unit, 2.15*unit]);
    g.strokeStyle = '#fffbe18c';
    g.lineWidth = 2;
    g.stroke();
  });
  texture('Glyphs', 256, 256, 96, 96, g => {
    // P.tile addresses a four-column atlas. Keep clear gutters on all sides.
    const controls = [
      'M3 20h18M5 16v-5h2v5zM11 16V4h2v12zM17 16V8h2v8z',
      'M12 4a9 9 0 1 0 .1 0M12 8v5l4 2M10 2h4',
      'M6 3h12v6a6 6 0 0 1-12 0zM6 5H2q0 7 5 7m11-7h4q0 7-5 7M12 15v5M7 21h10',
      'M5 21V3q3-2 7 0t7 0v10q-3 2-7 0t-7 0',
      'M5 12H19', 'M5 5l14 14M19 5 5 19', 'M5 12h14m-6-6 6 6-6 6', 'M5 12H19M12 5V19'
    ];
    g.lineCap = g.lineJoin = 'round';
    g.lineWidth = 2;
    g.strokeStyle = '#ffffff';
    controls.forEach((d,i) => {
      g.save();
      g.translate(i%4*24, Math.floor(i/4)*24);
      g.stroke(new Path2D(d));
      g.restore();
    });
    g.translate(0,48);
    g.strokeStyle = '#140920';
    g.lineWidth = 2.5;
    const win = new Path2D();
    win.arc(12,12,9,0,Math.PI*2);
    const loss = new Path2D('M36 2L46 12 36 22 26 12Z');
    const draw = new Path2D();
    draw.roundRect(51,3,18,18,1.5);
    for (const [shape, color] of [[win,'#5bf9e0'],[loss,'#ff5f9f'],[draw,'#b997db']]) {
      g.fillStyle = color;
      g.fill(shape);
      g.stroke(shape);
    }
    g.strokeStyle = '#ffdb21bb';
    g.lineWidth = 3;
    g.beginPath();
    g.arc(84,12,9.5,0,Math.PI*2);
    g.stroke();
    g.lineWidth = 1.5;
    g.strokeStyle = '#fff';
    g.stroke();
    g.translate(0,24);
    g.fillStyle = '#f50984';
    g.fill(new Path2D('M14 1H23L14 23H5Z'));
    g.fillStyle = '#ffd616';
    g.fill(new Path2D('M10 1H19L10 23H1Z'));
  });
  return images;
}

// WoW type 2 TGA, uncompressed straight-alpha BGRA, bottom row first.
function encode({width, height, pixels}) {
  const rgba = Buffer.from(pixels, 'base64');
  assert.equal(rgba.length, width * height * 4);
  const tga = Buffer.alloc(18 + rgba.length);
  tga[2] = 2;
  tga.writeUInt16LE(width, 12);
  tga.writeUInt16LE(height, 14);
  tga[16] = 32;
  tga[17] = 8;
  let j = 18;
  for (let y = height-1; y >= 0; --y) {
    for (let i = y*width*4; i < (y+1)*width*4; i += 4) {
      tga[j++] = rgba[i+2];
      tga[j++] = rgba[i+1];
      tga[j++] = rgba[i];
      tga[j++] = rgba[i+3];
    }
  }
  return tga;
}

async function main() {
  const verify = process.argv.includes('--check');
  const browser = await chromium.launch({channel:'msedge', headless:true, args:['--disable-gpu']});
  try {
    const page = await browser.newPage();
    // Compile the two existing storyboard sheets for large queue portraits.
    const sheets = ['fighters','roster'].map(id =>
      fs.readFileSync(path.resolve(__dirname,'../storyboard/art/'+id+'.png')).toString('base64'));
    const atlas = await page.evaluate(async sources => {
      const canvas=document.createElement('canvas');
      canvas.width=1024; canvas.height=512;
      const context=canvas.getContext('2d');
      context.imageSmoothingQuality='high';
      for (const [i, source] of sources.entries()) {
        const image=new Image();
        image.src='data:image/png;base64,'+source;
        await image.decode();
        context.drawImage(image,512*i,0,512,512);
      }
      const pixels=context.getImageData(0,0,1024,512).data;
      let data='';
      for (let j=0;j<pixels.length;j+=8192) data+=String.fromCharCode(...pixels.subarray(j,j+8192));
      return {name:'Heroes',width:1024,height:512,pixels:btoa(data)};
    },sheets);
    for (const image of [...await page.evaluate(drawTextures),atlas]) {
      const file = path.join(media, 'Dash' + image.name + '.tga');
      const data = encode(image);
      if (!verify) fs.writeFileSync(file, data);
      assert.ok(fs.readFileSync(file).equals(data), path.basename(file));
      console.log(path.basename(file), image.width, image.height, data.length);
    }
  } finally {
    await browser.close();
  }
}
main().catch(error => { console.error(error); process.exitCode = 1 });
