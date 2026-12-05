// Adapted from lock-deck/music-awake.dc.html, fixed at 15:52 for frame comparison.
plates["music-awake"] = `<style>
body{margin:0;background:#000}
a{color:#ddd}a:hover{color:#fff}
.cover{background-position:center;background-size:cover;background-repeat:no-repeat}
.lens{background-position:-20px -40px;background-size:820px 820px;background-repeat:no-repeat;-webkit-background-clip:text;background-clip:text;color:transparent}
.c-sun{background-image:url(plates/sun.svg)}
.grain{background:url(plates/grain.svg) 0 0/300px 300px repeat}
@keyframes driftA{0%{transform:scale(2.2) rotate(0deg)}50%{transform:scale(2.5) rotate(9deg) translate(4%,3%)}100%{transform:scale(2.2) rotate(0deg)}}
@keyframes driftB{0%{transform:scale(2.8) rotate(0deg)}50%{transform:scale(2.4) rotate(-12deg) translate(-5%,2%)}100%{transform:scale(2.8) rotate(0deg)}}
.driftA{animation:driftA 46s ease-in-out infinite}
.driftB{animation:driftB 61s ease-in-out infinite}
@media (prefers-reduced-motion:reduce){.driftA,.driftB{animation:none}}
/* Transport: three piano keys in one bezel, as on a cassette deck. Each key is printed with its kanji. The play key
   latches down while playing. Square throughout. */
.deck{display:flex;gap:2px;padding:3px;background:#070707;border-radius:2px;box-shadow:inset 0 2px 4px rgba(0,0,0,.9),0 1px 0 rgba(255,255,255,.14)}
.key{width:72px;height:60px;border:0;border-radius:1px;padding:0;cursor:pointer;color:#e8e8e8;background:linear-gradient(180deg,#3d3d3d,#1b1b1b);box-shadow:inset 0 1px 0 rgba(255,255,255,.2),inset 0 -2px 0 rgba(0,0,0,.6),0 3px 0 #000;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:5px;transition:transform .1s,box-shadow .1s,background-color .1s;position:relative}
.key:hover{background:linear-gradient(180deg,#474747,#202020)}
.key:active,.key.down{transform:translateY(3px);box-shadow:inset 0 2px 5px rgba(0,0,0,.75),0 0 0 #000;background:linear-gradient(180deg,#262626,#141414)}
.key:focus-visible{outline:2px solid #fff;outline-offset:3px}
.key .jp{font-family:'Shippori Mincho','Noto Serif CJK JP',serif;font-size:12px;font-weight:500;letter-spacing:.18em;color:rgba(255,255,255,.72)}
.key .lamp{position:absolute;top:6px;left:50%;width:14px;height:3px;margin-left:-7px;background:#2a2a2a}
.key.down .lamp{background:#f4f4f4}
/* Progress: a tuning scale. Ticks every ten seconds, a minute figure under each long tick, one needle. */
.scale{position:relative;height:44px}
.tick{position:absolute;bottom:18px;width:1px;background:rgba(255,255,255,.4)}
.mfig{position:absolute;bottom:0;font-size:11px;transform:translateX(-50%);color:rgba(255,255,255,.55)}
.needle{position:absolute;bottom:12px;width:2px;height:34px;margin-left:-1px;background:#fff;box-shadow:0 0 0 1px rgba(0,0,0,.4)}
/* Tape counter: each figure in its own recessed window. */
.digit{width:20px;height:30px;display:grid;place-items:center;background:#0a0a0a;border-radius:1px;box-shadow:inset 0 2px 3px rgba(0,0,0,.9),0 1px 0 rgba(255,255,255,.12);font-size:18px;font-weight:500;color:#f4f4f4}
/* The obi: the paper band a Japanese record wears down its left edge. */
.obi{position:absolute;left:8px;top:0;bottom:0;width:17px;background:#efefec;box-shadow:1px 0 2px rgba(0,0,0,.35);writing-mode:vertical-rl;font-family:'Shippori Mincho','Noto Serif CJK JP',serif;font-size:9px;font-weight:500;letter-spacing:.2em;color:#111;display:flex;align-items:center;justify-content:center;overflow:hidden;white-space:nowrap}
/* The record's sleeve with two inner sleeves stacked behind it, offset, each a step darker: depth without a disc. */
.stack{position:absolute;width:96px;height:96px;border-radius:1px;box-shadow:inset 0 1px 0 rgba(255,255,255,.12),0 8px 20px rgba(0,0,0,.55)}
.sleeve{position:absolute;left:0;top:0;width:96px;height:96px;border-radius:1px;box-shadow:inset 0 1px 0 rgba(255,255,255,.25),0 2px 4px rgba(0,0,0,.5),0 16px 32px rgba(0,0,0,.6)}

.foot{position:absolute;left:0;right:0;bottom:0;height:220px;background:linear-gradient(transparent,rgba(0,0,0,.55))}
.word{transition:color .18s linear}
.frost{-webkit-backdrop-filter:blur(64px) brightness(.8);backdrop-filter:blur(64px) brightness(.8);--f:#000 28%,rgba(0,0,0,.7) 50%,rgba(0,0,0,.35) 72%,transparent;-webkit-mask-image:var(--m);mask-image:var(--m);--m:radial-gradient(600px 480px at 360px 320px,var(--f)),radial-gradient(340px 300px at 600px 520px,var(--f)),radial-gradient(330px 320px at 960px 470px,var(--f)),radial-gradient(560px 230px at 300px 810px,var(--f)),radial-gradient(470px 210px at 760px 860px,var(--f)),radial-gradient(420px 190px at 1170px 790px,var(--f)),radial-gradient(260px 160px at 1420px 880px,var(--f))}
/* Waking: one curve for every move, a hard start and a long settle (the same as the no-music board). */
.mv{transition-property:transform,opacity,filter,clip-path;transition-timing-function:cubic-bezier(.76,0,.18,1)}
.pkey{height:60px;border:0;border-radius:1px;padding:0 18px;cursor:pointer;color:#e8e8e8;background:linear-gradient(180deg,#3d3d3d,#1b1b1b);box-shadow:inset 0 1px 0 rgba(255,255,255,.2),inset 0 -2px 0 rgba(0,0,0,.6),0 3px 0 #000;display:flex;align-items:center;gap:10px;transition:transform .1s,box-shadow .1s;position:relative;font:500 14px 'Inter Tight','Inter',sans-serif}
.pkey:active,.pkey.down{transform:translateY(3px);box-shadow:inset 0 2px 5px rgba(0,0,0,.75);background:linear-gradient(180deg,#262626,#141414)}
.pkey:focus-visible{outline:2px solid #fff;outline-offset:3px}
.pkey .jp{font-family:'Shippori Mincho','Noto Serif CJK JP',serif;font-size:14px;letter-spacing:.16em;color:rgba(255,255,255,.8)}
.pkey .lamp{position:absolute;top:6px;right:8px;width:10px;height:3px;background:#2a2a2a}
.pkey.down .lamp{background:#f4f4f4}
.cell{width:22px;height:22px;background:#f2f2f2;transition:transform .18s cubic-bezier(.2,1.4,.4,1)}
@keyframes shakeA{0%,100%{transform:translateX(0)}20%{transform:translateX(-14px)}40%{transform:translateX(12px)}60%{transform:translateX(-8px)}80%{transform:translateX(4px)}}
@keyframes shakeB{0%,100%{transform:translateX(0)}20%{transform:translateX(-14px)}40%{transform:translateX(12px)}60%{transform:translateX(-8px)}80%{transform:translateX(4px)}}
.shakeA{animation:shakeA .42s cubic-bezier(.36,.07,.19,.97)}
.shakeB{animation:shakeB .42s cubic-bezier(.36,.07,.19,.97)}
@media (prefers-reduced-motion:reduce){.mv{transition-duration:.01s!important;transition-delay:0s!important}.shakeA,.shakeB{animation:none}}

[data-part=hours]{translate:var(--hours,0px) 0}
[data-part=minutes],[data-part=caption]{translate:var(--minutes,0px) 0}
[data-part=title],[data-part=label]{translate:var(--side,0px) 0}
[data-part=lyric]{translate:0 var(--lyric,0px)}
[data-part=deck],[data-part=foot]{translate:0 var(--foot,0px)}
[data-part=strip]{translate:0 var(--strip,0px)}
[data-part=strip]>div{translate:0 var(--swallow,0px)}
[data-part=power]{translate:var(--power,0px) 0}
[data-part=mark]{translate:0 var(--mark,0px)}
[data-part=rule]{scale:var(--rule,1) 1}
[data-part=foot]{opacity:var(--legend,1)}

:host{display:block;width:1920px;height:1080px;pointer-events:none} .mv{transition:none!important}.driftA,.driftB{animation-play-state:paused}.password-blocks{display:none;color:white;font:28px sans-serif}:host([accepted]) .password-blocks{display:flex;gap:8px}:host([accepted]) .password-blocks+span{display:none}</style>
<div style="width: 1920px; height: 1080px; position: relative; overflow: hidden; font-family: 'Inter Tight','Inter', sans-serif; color: #f4f4f2; background: #0c0c0c; filter: grayscale(1); cursor: pointer" data-awake=" cursor: default">

  <div class="mv" style="position: absolute; inset: 0; transition-duration: 1.1s; filter: blur(10px) saturate(1.2) brightness(.78); transform: scale(1)" data-awake=" filter: blur(30px) saturate(1.2) brightness(.5); transform: scale(1.06)">
    <div class="cover c-sun driftA" style="position: absolute; left: 560px; top: 140px; width: 800px; height: 800px"></div>
    <div class="cover c-sun driftB" style="position: absolute; left: 560px; top: 140px; width: 800px; height: 800px; opacity: .55; mix-blend-mode: difference"></div>
  </div>
  <div class="mv" style="position: absolute; inset: 0; background: #000; transition-duration: .9s; opacity: 0.3" data-awake=" opacity: 0.47"></div>
  <div style="position: absolute; inset: 0; background: radial-gradient(ellipse at 30% 40%, transparent 40%, rgba(0,0,0,.5))"></div>

  <div class="frost" style="position: absolute; inset: 0"></div>
  <div class="grain" style="position: absolute; inset: 0; opacity: .09; mix-blend-mode: overlay"></div>


  <svg style="position: absolute; inset: 0" width="1920" height="1080" aria-hidden="true">
    <g stroke="rgba(255,255,255,.4)" stroke-width="1" fill="none">
      <path d="M24 44V24h20M1876 24h20v20M24 1036v20h20M1876 1056h20v-20"></path>
      <path d="M950 24h20M960 14v20"></path>
    </g>
  </svg>

  <div class="mv" style="position: absolute; inset: 0; transform-origin: 30% 40%; transition-duration: .8s; transform: none; opacity: 1">

  <div data-part="hours" class="lens c-sun mv" style="position: absolute; inset: 0; transform-origin: 40px 40px; transition-duration: 1s; transform: none; padding: 40px 0 0 40px; font-size: 700px; line-height: 560px; letter-spacing: -.07em; font-variant-numeric: tabular-nums; font-variation-settings: 'wght' 825; filter: drop-shadow(0 10px 40px rgba(0,0,0,.45))" data-awake=" transform: translate(28px, 6px) scale(.34)">15</div>
  <div data-part="minutes" class="mv" style="position: absolute; top: 372px; left: 812px; transform-origin: 0 0; transition-duration: 1s; transition-delay: .06s; transform: none; font-size: 260px; line-height: 208px; letter-spacing: -.06em; font-variant-numeric: tabular-nums; font-weight: 200; color: #fff" data-awake=" transform: translate(-512px, -322px) scale(.5)">52</div>
  <div data-part="caption" class="mv" style="position: absolute; top: 604px; left: 826px; transition-duration: .4s; opacity: 1; width: 236px; height: 2px; background: rgba(255,255,255,.2)" data-awake=" opacity: 0">
    <div style="width: 43.33%; height: 2px; background: #fff"></div>
  </div>
  <div data-part="caption" class="mv" style="position: absolute; top: 380px; left: 826px; transform: translateY(-100%); transition-duration: .4s; opacity: 1; padding-bottom: 14px; font-size: 14px; font-variant-numeric: tabular-nums; letter-spacing: .01em; color: rgba(255,255,255,.7)" data-awake=" opacity: 0">01 — Thursday 3 December</div>


  <div data-part="title" lang="ja" class="mv" style="position: absolute; top: 64px; right: 64px; transition-duration: .9s; transition-delay: .04s; transform: none; opacity: 1; display: flex; flex-direction: row-reverse; gap: 22px; font-family: 'Shippori Mincho','Noto Serif CJK JP', serif" data-awake=" transform: translateX(70%); opacity: 0">
    <div style="writing-mode: vertical-rl; font-size: 64px; font-weight: 800; letter-spacing: .14em; color: #fff">夜光</div>
    <div style="writing-mode: vertical-rl; font-size: 18px; font-weight: 500; letter-spacing: .34em; color: rgba(255,255,255,.75); padding-top: 6px">十二月三日　木曜日</div>
  </div>


  <div data-part="lyric" lang="ja" class="mv" style="position: absolute; top: 640px; left: 64px; transition-duration: .7s; transform: none; opacity: 1; width: 1300px; display: flex; flex-direction: column; gap: 16px" data-awake=" transform: translateY(60px); opacity: 0">
    <div style="font-family: 'Zen Kaku Gothic New', sans-serif; font-size: 22px; font-weight: 500; color: rgba(255,255,255,.45); white-space: nowrap; overflow: hidden; text-overflow: ellipsis">誰もいない交差点に　信号だけが歌う</div>
    <div style="font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 68px; line-height: 1.08; font-weight: 800; letter-spacing: .04em">
      <span class="word" style="color: #fff; -webkit-text-stroke: 0">君</span><span class="word" style="color: #fff; -webkit-text-stroke: 0">の</span><span class="word" style="color: #fff; -webkit-text-stroke: 0">名</span><span class="word" style="color: #fff; -webkit-text-stroke: 0">前</span><span class="word" style="color: #fff; -webkit-text-stroke: 0">を</span><span class="word" style="color: #fff; -webkit-text-stroke: 0">　</span><span class="word" style="color: #fff; -webkit-text-stroke: 0">数</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">え</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">る</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">よ</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">う</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">に</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">息</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">を</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">す</span><span class="word" style="color: rgba(255,255,255,.3); -webkit-text-stroke: 0">る</span>
    </div>
    <div style="font-family: 'Zen Kaku Gothic New', sans-serif; font-size: 22px; font-weight: 500; color: rgba(255,255,255,.6); white-space: nowrap; overflow: hidden; text-overflow: ellipsis">秒針が　静かに雨を刻んでいく</div>
  </div>


  <div style="position: absolute; left: 0; top: 0; right: 0; height: 920px; overflow: hidden; pointer-events: none; -webkit-mask-image: linear-gradient(#000 70%, transparent); mask-image: linear-gradient(#000 70%, transparent)">
    <div data-part="mark" lang="ja" aria-hidden="true" class="mv" style="position: absolute; right: 40px; top: 10px; font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 980px; line-height: 1; font-weight: 800; color: transparent; -webkit-text-stroke: 1.5px rgba(255,255,255,.42); transition-duration: 1.3s; transition-delay: 0s; clip-path: inset(0 0 100% 0)" data-awake=" transition-delay: 0.25s; clip-path: inset(0 0 0 0)">鍵</div>
  </div>
  <div data-part="rule" class="mv" style="position: absolute; left: 120px; right: 120px; top: 640px; height: 1px; background: rgba(255,255,255,.6); transform-origin: 0 0; transition-duration: .8s; transition-delay: 0.15s; transform: scaleX(0)" data-awake=" transition-delay: 0.3s; transform: scaleX(1)"></div>
  <div data-part="label" class="mv" style="position: absolute; left: 120px; top: 560px; display: flex; align-items: baseline; gap: 20px; transition-duration: .6s; transition-delay: 0s; opacity: 0; transform: translateY(16px)" data-awake=" transition-delay: 0.7s; opacity: 1; transform: none">
    <span style="font-size: 26px; font-weight: 500; letter-spacing: -.01em">[Your name]</span>
    <span lang="ja" style="font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 16px; letter-spacing: .3em; color: rgba(255,255,255,.65)">合言葉を</span>
  </div>
  <div data-part="strip" class="mv" style="position: absolute; left: 120px; top: 656px; width: 760px; height: 84px; transition-duration: .7s; transition-delay: 0s; clip-path: inset(0 0 100% 0)" data-awake=" transition-delay: 0.62s; clip-path: inset(0 0 0 0)">
    <div class="" style="width: 760px; height: 84px; display: flex; align-items: center; gap: 16px; box-sizing: border-box; padding: 0 12px 0 24px; background: #050505; border: 1px solid rgba(255,255,255,.16)">

      <div style="flex: 1; position: relative; height: 60px; display: flex; align-items: center; gap: 8px">
        <span class="password-blocks" aria-hidden="true"><i class="cell"></i><i class="cell"></i><i class="cell"></i><i class="cell"></i></span>
        <span style="font-size: 16px; color: rgba(255,255,255,.4)">Password</span>

      </div>
      <button class="pkey" type="submit" aria-label="Unlock"><span class="jp" lang="ja">解錠</span><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="square" aria-hidden="true"><path d="M4 12h15"></path><path d="m13 6 6 6-6 6"></path></svg></button>
    </div>
  </div>
  <div class="mv" style="position: absolute; left: 120px; top: 760px; font-size: 14px; font-weight: 600; color: #fff; transition-duration: .3s; opacity: 0">That wasn’t it. Try again</div>

  <div data-part="power" class="mv" style="position: absolute; right: 64px; top: 846px; transition-duration: .6s; transition-delay: 0s; opacity: 0; transform: translateY(24px); pointer-events: none" data-awake=" transition-delay: 0.85s; opacity: 1; transform: none; pointer-events: auto">
    <div class="deck">
      <button class="pkey " aria-label="Restart"><span class="lamp"></span><span class="jp" lang="ja">再起動</span><span>Restart</span></button>
      <button class="pkey " aria-label="Shut down"><span class="lamp"></span><span class="jp" lang="ja">電源</span><span>Shut down</span></button>
    </div>
  </div>
  <div data-part="foot" style="position: absolute; left: 64px; top: 900px; font-size: 13px; color: rgba(255,255,255,.5); pointer-events: none">Click to wake</div>


  <div class="foot"></div>
  <div style="position: absolute; left: 64px; right: 64px; top: 936px; height: 1px; background: rgba(255,255,255,.22)"></div>
  <div data-part="deck" style="position: absolute; left: 64px; right: 64px; top: 952px; height: 104px; display: grid; grid-template-columns: repeat(12, minmax(0, 1fr)); column-gap: 24px; align-items: center; font-size: 14px; font-variant-numeric: tabular-nums; color: rgba(255,255,255,.75)">
    <div style="grid-column: span 4; display: flex; align-items: center; gap: 24px; min-width: 0">
      <div style="position: relative; width: 124px; height: 96px; flex: none">
        <div class="stack" style="left: 28px; top: 0; background: #1b1b1b"></div>
        <div class="stack" style="left: 14px; top: 0; background: #2b2b2b"></div>
        <div class="cover c-sun sleeve" role="img" aria-label="Album art"><div class="obi" lang="ja" aria-hidden="true">夜光　Minase Sora</div></div>
      </div>
      <div style="min-width: 0; display: flex; flex-direction: column; gap: 4px">
        <div style="font-size: 20px; font-weight: 650; color: #fff; letter-spacing: -.01em; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; text-shadow: 0 2px 8px rgba(0,0,0,.5)">夜光</div>
        <div style="font-size: 14px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">Minase Sora</div>
      </div>
    </div>
    <div style="grid-column: span 4; padding-top: 6px" role="img" aria-label="0:52 of 3:34">
      <div class="scale">
        <div class="tick" style="left: 0.00%; height: 18px"></div><div class="tick" style="left: 4.67%; height: 6px"></div><div class="tick" style="left: 9.35%; height: 6px"></div><div class="tick" style="left: 14.02%; height: 11px"></div><div class="tick" style="left: 18.69%; height: 6px"></div><div class="tick" style="left: 23.36%; height: 6px"></div><div class="tick" style="left: 28.04%; height: 18px"></div><div class="tick" style="left: 32.71%; height: 6px"></div><div class="tick" style="left: 37.38%; height: 6px"></div><div class="tick" style="left: 42.06%; height: 11px"></div><div class="tick" style="left: 46.73%; height: 6px"></div><div class="tick" style="left: 51.40%; height: 6px"></div><div class="tick" style="left: 56.07%; height: 18px"></div><div class="tick" style="left: 60.75%; height: 6px"></div><div class="tick" style="left: 65.42%; height: 6px"></div><div class="tick" style="left: 70.09%; height: 11px"></div><div class="tick" style="left: 74.77%; height: 6px"></div><div class="tick" style="left: 79.44%; height: 6px"></div><div class="tick" style="left: 84.11%; height: 18px"></div><div class="tick" style="left: 88.79%; height: 6px"></div><div class="tick" style="left: 93.46%; height: 6px"></div><div class="tick" style="left: 98.13%; height: 11px"></div>
        <span class="mfig" style="left: 0.00%">0</span><span class="mfig" style="left: 28.04%">1</span><span class="mfig" style="left: 56.07%">2</span><span class="mfig" style="left: 84.11%">3</span>
        <div class="needle" style="left: 24.30%"></div>
      </div>
    </div>
    <div style="grid-column: span 2; display: flex; justify-content: center">
      <div class="deck">
        <button class="key" aria-label="Previous"><svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M19 5.5v13L9.5 12z"></path><rect x="5" y="5.5" width="2.6" height="13"></rect></svg><span class="jp" lang="ja">前曲</span></button>
        <button class="key down" aria-label="Pause" aria-pressed="true"><span class="lamp"></span><svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M7 4.5v15l12-7.5z"></path></svg><span class="jp" lang="ja">再生</span></button>
        <button class="key" aria-label="Next"><svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M5 5.5v13l9.5-6.5z"></path><rect x="16.4" y="5.5" width="2.6" height="13"></rect></svg><span class="jp" lang="ja">次曲</span></button>
      </div>
    </div>
    <div style="grid-column: span 2; display: flex; flex-direction: column; align-items: flex-end; gap: 8px">
      <div style="display: flex; align-items: center; gap: 3px; font-variant-numeric: tabular-nums" aria-label="Elapsed 0:52">
        <div class="digit">0</div><div class="digit">0</div><div class="digit">5</div><div class="digit">2</div>
        <span style="margin-left: 8px; font-size: 13px; color: rgba(255,255,255,.55)">/ 3:34</span>
      </div>
      <span style="font-size: 13px; color: rgba(255,255,255,.55)">Battery 82%</span>
    </div>
  </div>
</div>
  </div>
`;
