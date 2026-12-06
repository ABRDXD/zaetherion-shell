// Registration measured on the supplied 1920 × 1080 desktop fixture.
const clockInk = new Image();
clockInk.src = 'plates/clock-ink.png';

function between(from, to, amount) {
  return from + (to - from) * amount;
}

function clockFigures(root) {
  return ['hours','minutes'].map((part, index) => {
    const el = root.querySelector('[data-part="'+part+'"]');
    const carrier = document.createElement('div'), mask = document.createElement('div');
    for (const layer of [carrier,mask]) layer.style.cssText='position:absolute;inset:0;transform-origin:0 0';
    carrier.style.setProperty('--'+part,'0px');
    el.before(carrier); carrier.append(mask); mask.append(el);

    // Measure the live font's baseline before fitting the same poster figures into the tile.
    const marker = document.createElement('span');
    marker.style.cssText='display:inline-block;width:0;height:0;vertical-align:baseline';
    el.prepend(marker);
    const style = getComputedStyle(el);
    ctx.save();
    ctx.font = style.fontWeight+' '+style.fontSize+' '+style.fontFamily;
    ctx.letterSpacing = style.letterSpacing;
    const ink = ctx.measureText(el.textContent);
    ctx.restore();
    const x = el.offsetLeft+marker.offsetLeft-ink.actualBoundingBoxLeft;
    const y = el.offsetTop+marker.offsetTop-ink.actualBoundingBoxAscent;
    marker.remove();
    const w = ink.actualBoundingBoxLeft+ink.actualBoundingBoxRight;
    const h = ink.actualBoundingBoxAscent+ink.actualBoundingBoxDescent;
    const [ox,oy] = style.transformOrigin.split(' ').map(parseFloat);
    return {el,carrier,mask,x,y,w,h,ox:el.offsetLeft+ox,oy:el.offsetTop+oy,
      sourceX:index ? 313 : 272, sourceW:index ? 37 : 31};
  });
}

function tileFace(x,y,w,h,radius) {
  ctx.beginPath(); ctx.roundRect(x,y,w,h,radius); ctx.clip();
  ctx.fillStyle='#000'; ctx.fillRect(x,y,w,h);
}

function openDock(desk,t) {
  const p = track(t,470,700), feed = track(t,490,420);
  if (p===0) return;
  const x=between(827,0,p), y=between(1006,936,p);
  const w=between(266,width,p), h=between(56,144,p);
  ctx.save();
  tileFace(x,y,w,h,21*(1-p));
  ctx.clearRect(x, y, w, h*feed);
  // Keep the original launcher icons in the lip until it carries them below the trim.
  const lip = 56*(1-feed);
  if (lip>0) {
    ctx.drawImage(desk,848,1006,224,lip,848,y+h-lip,224,lip);
  }
  ctx.restore();
}

function clockPull(desk,machineTime,locking,figures) {
  // Password release gets the first 135 ms. The return starts at the awake type positions.
  const t = locking ? machineTime : 1280*(1-Math.min(1,Math.max(0,(machineTime-135)/725)));
  const spread=track(t,0,300), swing=track(t,165,910);
  const print=track(t,255,390), chrome=1-track(t,75,330);
  const left=between(254,0,track(t,155,850));
  const right=between(456+96*spread,width,track(t,160,800));
  const top=between(404,0,track(t,280,750));
  const bottom=between(606,height,track(t,470,810));
  const open=track(t,130,660);
  paper.style.setProperty('--foot', (144*(1-track(t,490,570)))+'px');
  if (t<1280) {
    ctx.drawImage(desk,0,0);
    openDock(desk,t);
    if (t>0) {
      ctx.save();
      tileFace(left,top,right-left,bottom-top,21*(1-spread));
      // A slit at the figures' baseline exposes the print under their own black card.
      ctx.clearRect(left,between(564,top,open),right-left,(bottom-top)*open);
      if (chrome>0) {
        ctx.drawImage(desk,280,426,24,28, left+26,top+22*chrome,24,28*chrome);
        ctx.drawImage(desk,410,424,30,18, right-46,top+20*chrome,30,18*chrome);
        ctx.drawImage(desk,270,572,68,17, left+16,bottom-34*chrome,68,17*chrome);
      }
      if (spread<1) ctx.drawImage(clockInk,31,0,10,24,303,541+12*spread,10,24*(1-spread));
      ctx.restore();
    }
  }
  for (const [index,f] of figures.entries()) {
    // The native wake can already be in flight when the owner interrupts the pull.
    const transform = getComputedStyle(f.el).transform;
    const matrix = new DOMMatrixReadOnly(transform==='none' ? undefined : transform);
    const nativeX=f.ox+(f.x-f.ox)*matrix.a+matrix.e;
    const nativeY=f.oy+(f.y-f.oy)*matrix.d+matrix.f;
    const nativeW=f.w*matrix.a, nativeH=f.h*matrix.d;
    const x=between(f.sourceX+(index ? 96 : -24)*spread,nativeX,swing);
    const y=between(541,nativeY,swing);
    const w=between(f.sourceW,nativeW,swing), h=between(24,nativeH,swing);
    const sx=w/nativeW, sy=h/nativeH;
    f.carrier.style.transform = 'matrix('+[sx,0,0,sy,x-nativeX*sx,y-nativeY*sy].join(',')+')';
    // Hand each vertical slice of the captured ink directly to its typeset counterpart.
    f.mask.style.clipPath = print===1 ? 'none' : 'inset(0 '+(width-nativeX-nativeW*print)+'px 0 0)';
    if (t>0 && print<1) {
      const sw=f.sourceW*(1-print);
      ctx.drawImage(clockInk,f.sourceX-272+f.sourceW*print,0,sw,24,x+w*print,y,w*(1-print),h);
    }
  }
}
