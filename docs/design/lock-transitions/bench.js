const byId = id => document.getElementById(id);
const study = document.body.dataset.study;
const length = durations[study];
const reduce = matchMedia('(prefers-reduced-motion: reduce)');
const paper = byId('paper'), scrub = byId('scrub'), screenButton = byId('screen');
const canvas = document.querySelector('canvas'), ctx = canvas.getContext('2d');
const desktop = new Image();
desktop.src = 'plates/desktop.png';
const rows = [], hosts = [], tracks = [];
let figures;
const wakeLength = 1550;
let mode = 'lock', time = 0, end = length.lock, playing = false;
let cut = null, handover = 0, raf = 0, previous = 0, loopHold = 0;

function makePoster() {
  tracks.forEach(anim => anim.cancel());
  rows.length = hosts.length = tracks.length = 0;
  paper.replaceChildren();
  const count = study === 'galley' ? 3 : 1;
  for (let i=0; i<count; i++) {
    const row = document.createElement('span');
    row.className = 'row';
    row.style.top = rowEdges[i]+'px';
    row.style.height = (count===1 ? height : rowEdges[i+1]-rowEdges[i])+'px';
    const host = document.createElement('span');
    host.className = 'plate';
    host.style.top = -rowEdges[i]+'px';
    const root = host.attachShadow({mode:'open'});
    root.innerHTML = plates[byId('music').value];
    row.append(host); paper.append(row);
    rows.push(row); hosts.push(host);
    if (study === 'clock-pull') figures = clockFigures(root);
    for (const el of root.querySelectorAll('.mv[data-awake]')) {
      const awake = document.createElement('span').style;
      awake.cssText = el.dataset.awake;
      const a = {}, b = {};
      for (const prop of ['transform','opacity','filter','clipPath']) {
        if (!awake[prop]) continue;
        a[prop] = el.style[prop]; b[prop] = awake[prop];
      }
      if (!Object.keys(a).length) continue;
      const anim = el.animate([a,b],{
        duration: parseFloat(el.style.transitionDuration)*1000,
        delay: parseFloat(awake.transitionDelay || el.style.transitionDelay || '0')*1000,
        easing: 'cubic-bezier(.76,0,.18,1)', fill:'both'
      });
      anim.pause(); anim.currentTime = 0; tracks.push(anim);
    }
  }
}

function resize() {
  const mount = byId('mount');
  const scale = Math.min(mount.clientWidth/width,mount.clientHeight/height);
  screenButton.style.width = width*scale+'px';
  screenButton.style.height = height*scale+'px';
  byId('scene').style.transform = 'scale('+scale+')';
}

function draw() {
  const locking = mode === 'lock';
  let machineTime = time, wakeTime = locking ? 0 : wakeLength;
  if (cut !== null && time >= cut) {
    wakeTime = time-cut;
    // Start the wake on the very same sheet. Finish only the untravelled stroke.
    machineTime = handover ? cut + (length.lock-cut)*Math.min(1,wakeTime/handover) : length.lock;
  }
  for (const anim of tracks) {
    const pose = Math.min(wakeLength,wakeTime);
    if (anim.currentTime !== pose) anim.currentTime = pose;
  }
  // Individual translation rides outside the poster's own wake transforms.
  const letter = locking ? 1-track(machineTime,320,640) : 0;
  const side = locking ? 1-track(machineTime,440,590) : track(time,80,300);
  const foot = locking ? 1-track(machineTime,590,480) : 0;
  const release = locking ? 0 : track(time,0,180);
  const support = locking ? 0 : track(time,110,360);
  paper.style.setProperty('--hours', (-820*letter-420*support)+'px');
  paper.style.setProperty('--minutes', (1150*letter-540*support)+'px');
  paper.style.setProperty('--side', (locking ? 380*side : -680*side)+'px');
  paper.style.setProperty('--foot', (220*foot+220*support)+'px');
  paper.style.setProperty('--lyric', (460*foot)+'px');
  paper.style.setProperty('--legend', 1-track(wakeTime,0,400));
  paper.style.setProperty('--strip', (-16*release)+'px');
  paper.style.setProperty('--swallow', (-84*release)+'px');
  paper.style.setProperty('--power', (520*support)+'px');
  paper.style.setProperty('--mark', (-1060*support)+'px');
  paper.style.setProperty('--rule', 1-support);
  hosts.forEach(host => {
    host.toggleAttribute('accepted', !locking);
  });
  ctx.clearRect(0,0,width,height);
  const grey = locking ? track(machineTime,0,72) : 1-track(time,length.unlock-90,90);
  canvas.style.filter = study !== 'clock-pull' && grey ? 'grayscale('+grey+')' : 'none';
  if (study === 'clock-pull') clockPull(desktop,machineTime,locking,figures);
  else if (study === 'rule-press') rulePress(ctx,desktop,machineTime,locking);
  else if (study === 'concertina') concertina(ctx,desktop,machineTime,locking);
  else galley(ctx,desktop,machineTime,locking,rows);
  scrub.max = end; scrub.value = Math.round(time);
  byId('readout').value = Math.round(time)+' / '+end+' ms';
  byId('phase').textContent = cut !== null && time >= cut ? 'Wake' : locking ? 'Lock' : 'Unlock';
  byId('play').textContent = playing ? 'Pause' : time>=end ? 'Replay' : 'Play';
  byId('lock').setAttribute('aria-pressed',locking);
  byId('unlock').setAttribute('aria-pressed',!locking);
  byId('wake').disabled = !locking || cut!==null;
}

function tick(now) {
  if (!playing) return;
  if (previous) {
    const elapsed = (now-previous)*(byId('slow').checked ? .25 : 1);
    if (time < end) time = Math.min(end,time+elapsed);
    else if (!byId('loop').checked) playing = false;
    else if ((loopHold += now-previous) >= 480) { time = 0; loopHold = 0; }
  }
  previous = now;
  draw();
  if (playing) raf = requestAnimationFrame(tick);
}

function pause() {
  cancelAnimationFrame(raf); playing = false; previous = 0;
}

function play() {
  pause();
  if (reduce.matches) time = end;
  else { playing = true; raf = requestAnimationFrame(tick); }
  draw();
}

function replay(next) {
  mode = next; time = 0; cut = null; end = length[next]; loopHold = 0;
  play();
}

function wake() {
  if (mode !== 'lock' || cut !== null) return;
  cut = time;
  handover = Math.min(240,length.lock-cut);
  end = Math.ceil(cut+wakeLength);
  play();
}

async function start() {
  await desktop.decode();
  if (study === 'clock-pull') await clockInk.decode();
  if (desktop.naturalWidth !== width || desktop.naturalHeight !== height)
    throw new Error('The desktop plate must match the 1920 × 1080 bed.');
  makePoster();
  new ResizeObserver(resize).observe(byId('mount'));
  byId('lock').onclick = () => replay('lock');
  byId('unlock').onclick = () => replay('unlock');
  byId('wake').onclick = screenButton.onclick = wake;
  byId('play').onclick = () => {
    if (playing) { pause(); draw(); }
    else { if (time>=end) { time=0; loopHold=0; } play(); }
  };
  scrub.oninput = () => {
    pause(); time = Number(scrub.value);
    if (reduce.matches) time = time < end/2 ? 0 : end;
    draw();
  };
  byId('music').onchange = () => { makePoster(); draw(); };
  reduce.onchange = () => { if (reduce.matches) { pause(); time=end; draw(); } };
  document.addEventListener('keydown', event => {
    if (event.ctrlKey || event.altKey || event.metaKey || event.key.length!==1 ||
        event.target.matches('input,select') || (event.key===' ' && event.target.closest('button,a'))) return;
    wake();
  });
  replay('lock');
}

start().catch(error => { byId('phase').textContent='Study could not load'; console.error(error); });
