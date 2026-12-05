// Times are in milliseconds and dimensions are on the 1920 × 1080 press bed.
const width = 1920, height = 1080;
const rowEdges = [0, 640, 936, 1080];
const durations = {
  'clock-pull': { lock: 1280, unlock: 910 },
  'rule-press': { lock: 1160, unlock: 800 },
  concertina: { lock: 1220, unlock: 840 },
  galley: { lock: 1180, unlock: 820 }
};

function track(time, from, over) {
  const x = (time - from) / over;
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  // Invert the x component of the approved cubic-bezier(.76, 0, .18, 1).
  let lo = 0, hi = 1;
  for (let i = 0; i < 15; i++) {
    const t = (lo + hi) / 2, u = 1 - t;
    if (3*u*u*t*.76 + 3*u*t*t*.18 + t*t*t < x) lo = t;
    else hi = t;
  }
  const t = (lo + hi) / 2;
  return t*t*(3 - 2*t);
}

function rulePress(ctx, desk, time, lock) {
  const tongue = lock ? track(time, 0, 340) : 1 - track(time, 630, 130);
  const upper = lock ? track(time, 150, 1010) : 1 - track(time, 145, 540);
  const lower = lock ? track(time, 220, 820) : 1 - track(time, 180, 460);
  const top = Math.round(640 * (1-upper));
  const bottom = Math.round(640 + 440*lower);
  if (top) ctx.drawImage(desk, 0,0,width,top, 0,0,width,top);
  if (bottom < height) ctx.drawImage(desk, 0,bottom,width,height-bottom, 0,bottom,width,height-bottom);
  // Each jaw turns the next few lines of desktop back across its bevel.
  for (const [edge,sign,p] of [[top,-1,upper],[bottom,1,lower]]) {
    const jaw = 42 * Math.min(tongue, (1-p)*8, 1);
    if (jaw < .02) continue;
    ctx.save();
    ctx.translate(0,edge);
    ctx.scale(1,sign);
    const reach = width*Math.max(tongue,p);
    ctx.beginPath(); ctx.rect(0,0,reach,jaw); ctx.clip();
    ctx.fillStyle = '#131313'; ctx.fillRect(0,0,width,jaw);
    const sample = Math.max(0, Math.min(height-64, edge-32));
    ctx.drawImage(desk,0,sample,width,64, 0,5,width,jaw*.53);
    ctx.fillStyle = '#ededed'; ctx.fillRect(0,0,width,2);
    ctx.fillStyle = '#777'; ctx.fillRect(0,jaw*.72,width,2);
    ctx.fillStyle = '#b6b6b6';
    for (let x=24; x<width; x+=32) ctx.fillRect(x,jaw*.76,2,x%128===24 ? 10 : 4);
    ctx.restore();
  }
}

function concertina(ctx, desk, time, lock) {
  // The two facets keep their original texels. Their projected widths meet at the crease.
  for (let i=0; i<6; i++) {
    const order = [4,2,0,1,3,5][i];
    const p = lock ? track(time,order*74,850) : 1-track(time,130+(5-order)*42,450);
    if (p === 1) continue;
    const span = 320*(1-p), ridge = span*(.5+.32*Math.sin(Math.PI*p));
    const flip = i%2 === 1;
    ctx.save();
    ctx.translate((i+(flip ? 1 : 0))*320,0);
    if (flip) ctx.scale(-1,1);
    const depth = Math.sin(p*Math.PI);
    ctx.fillStyle = 'rgba(0,0,0,.43)';
    ctx.fillRect(span,0,42*depth,height);
    for (const [part,left,w] of [[0,0,ridge],[1,ridge,span-ridge]]) {
      ctx.save();
      if (flip) { ctx.translate(2*left+w,0); ctx.scale(-1,1); }
      ctx.drawImage(desk,i*320+(flip ? 1-part : part)*160,0,160,height,left,0,w,height);
      ctx.restore();
      ctx.fillStyle = part ? 'rgba(0,0,0,'+(.72*depth)+')' : 'rgba(255,255,255,'+(.21*depth)+')';
      ctx.fillRect(left,0,w,height);
    }
    ctx.fillStyle = 'rgba(255,255,255,'+depth+')';
    ctx.fillRect(ridge,0,Math.min(3,span-ridge),height);
    ctx.restore();
  }
}

function galley(ctx, desk, time, lock, rows) {
  const starts = lock ? [110,0,260] : [230,140,190];
  const lengths = lock ? [980,850,920] : [510,480,510];
  rows.forEach((row,i) => {
    const p = track(time,starts[i],lengths[i]);
    const seated = lock ? p : 1-p;
    const sign = i === 1 ? -1 : 1;
    const y = rowEdges[i], h = rowEdges[i+1]-y;
    const offset = sign*Math.round(width*seated);
    row.style.transform = 'translateX('+(offset-sign*width)+'px)';
    if (seated < 1) ctx.drawImage(desk,0,y,width,h,offset,y,width,h);
    const seam = sign === 1 ? offset : width+offset;
    const lip = Math.min(28,Math.abs(offset),width-Math.abs(offset));
    if (lip) {
      ctx.save(); ctx.translate(seam,y); ctx.scale(sign,1);
      ctx.fillStyle='#090909'; ctx.fillRect(0,0,lip,h);
      ctx.fillStyle='#aaa'; ctx.fillRect(0,0,Math.min(3,lip),h);
      ctx.fillStyle='#777';
      for(let k=8;k<h;k+=24) ctx.fillRect(4,k,Math.max(0,lip-8),2);
      ctx.restore();
    }
  });
}
