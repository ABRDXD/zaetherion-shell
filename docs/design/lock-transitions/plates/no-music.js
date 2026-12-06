// Adapted from lock-deck/no-music.dc.html, fixed at 15:52 for frame comparison.
plates["no-music"] = `<style>
body{margin:0;background:#000}
a{color:#ddd}a:hover{color:#fff}
.wall{background:url(plates/wall.svg) 0 0/1920px 1080px no-repeat}
.lens{background:url(plates/wall.svg) 0 0/1920px 1080px no-repeat;-webkit-background-clip:text;background-clip:text;color:transparent}
.grain{background:url(plates/grain.svg) 0 0/300px 300px repeat}
/* One curve for the whole wake: a hard start, a long settle. */
.mv{transition-property:transform,opacity,filter,clip-path;transition-timing-function:cubic-bezier(.76,0,.18,1)}
.frost{-webkit-backdrop-filter:blur(64px) brightness(.8);backdrop-filter:blur(64px) brightness(.8);--f:#000 28%,rgba(0,0,0,.7) 50%,rgba(0,0,0,.35) 72%,transparent;-webkit-mask-image:var(--m);mask-image:var(--m);--m:radial-gradient(600px 480px at 360px 320px,var(--f)),radial-gradient(340px 300px at 600px 520px,var(--f)),radial-gradient(330px 320px at 960px 470px,var(--f)),radial-gradient(300px 560px at 1640px 420px,var(--f)),radial-gradient(260px 200px at 1420px 820px,var(--f))}
.season{all:unset;cursor:pointer;display:flex;flex-direction:row-reverse;gap:26px}
.season:focus-visible{outline:2px solid #fff;outline-offset:8px}
.key{height:60px;border:0;border-radius:1px;padding:0 18px;cursor:pointer;color:#e8e8e8;background:linear-gradient(180deg,#3d3d3d,#1b1b1b);box-shadow:inset 0 1px 0 rgba(255,255,255,.2),inset 0 -2px 0 rgba(0,0,0,.6),0 3px 0 #000;display:flex;align-items:center;gap:10px;transition:transform .1s,box-shadow .1s;position:relative;font:500 14px 'Inter Tight','Inter',sans-serif}
.key:active,.key.down{transform:translateY(3px);box-shadow:inset 0 2px 5px rgba(0,0,0,.75);background:linear-gradient(180deg,#262626,#141414)}
.key:focus-visible{outline:2px solid #fff;outline-offset:3px}
.key .jp{font-family:'Shippori Mincho','Noto Serif CJK JP',serif;font-size:14px;letter-spacing:.16em;color:rgba(255,255,255,.8)}
.key .lamp{position:absolute;top:6px;right:8px;width:10px;height:3px;background:#2a2a2a}
.key.down .lamp{background:#f4f4f4}
.deck{display:flex;gap:2px;padding:3px;background:#070707;border-radius:2px;box-shadow:inset 0 2px 4px rgba(0,0,0,.9),0 1px 0 rgba(255,255,255,.14)}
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

  <div class="wall mv" style="position: absolute; inset: -40px; transition-duration: 1.1s; filter: blur(10px) brightness(.85); transform: scale(1)" data-awake=" filter: blur(30px) brightness(.55); transform: scale(1.06)"></div>
  <div class="mv" style="position: absolute; inset: 0; background: #000; transition-duration: .9s; opacity: 0.28" data-awake=" opacity: 0.45"></div>
  <div class="frost" style="position: absolute; inset: 0"></div>
  <div class="grain" style="position: absolute; inset: 0; opacity: .09; mix-blend-mode: overlay"></div>
  <svg style="position: absolute; inset: 0" width="1920" height="1080" aria-hidden="true">
    <g stroke="rgba(255,255,255,.4)" stroke-width="1" fill="none"><path d="M24 44V24h20M1876 24h20v20M24 1036v20h20M1876 1056h20v-20M950 24h20M960 14v20"></path></g>
  </svg>


  <div class="mv" style="position: absolute; inset: 0; transform-origin: 30% 40%; transition-duration: .8s; transform: none; opacity: 1">


    <div data-part="hours" class="lens mv" style="position: absolute; inset: 0; padding: 40px 0 0 40px; font-size: 700px; line-height: 560px; letter-spacing: -.07em; font-variant-numeric: tabular-nums; font-variation-settings: 'wght' 825; filter: brightness(1.7) contrast(1.15) drop-shadow(0 10px 40px rgba(0,0,0,.45)); transform-origin: 40px 40px; transition-duration: 1s; transform: none" data-awake=" transform: translate(28px, 6px) scale(.34)">15</div>
    <div data-part="minutes" class="mv" style="position: absolute; top: 372px; left: 812px; font-size: 260px; line-height: 208px; letter-spacing: -.06em; font-variant-numeric: tabular-nums; font-weight: 200; color: #fff; transform-origin: 0 0; transition-duration: 1s; transition-delay: .06s; transform: none" data-awake=" transform: translate(-512px, -322px) scale(.5)">52</div>
    <div data-part="caption" class="mv" style="position: absolute; top: 380px; left: 826px; padding-bottom: 14px; font-size: 14px; letter-spacing: .01em; color: rgba(255,255,255,.7); transition-duration: .4s; transform: translateY(-100%); opacity: 1" data-awake=" opacity: 0">01 — Thursday 3 December</div>


    <div data-part="title" class="mv" style="position: absolute; top: 72px; right: 96px; transition-duration: .9s; transition-delay: .04s; transform: none; opacity: 1" data-awake=" transform: translateX(70%); opacity: 0">
      <button class="season" lang="ja" aria-label="Season: The tachibana citrus begin to turn yellow. Show its reading">
        <span style="writing-mode: vertical-rl; font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 168px; line-height: 1; font-weight: 800; letter-spacing: .06em; color: #fff; text-shadow: 0 6px 30px rgba(0,0,0,.35)">橘始黄</span>
        <span style="writing-mode: vertical-rl; font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 22px; font-weight: 500; letter-spacing: .3em; color: rgba(255,255,255,.85); padding-top: 8px">たちばなはじめてきばむ</span>
        <span style="writing-mode: vertical-rl; font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 16px; font-weight: 500; letter-spacing: .4em; color: rgba(255,255,255,.6); padding-top: 8px">小雪　末候</span>
      </button>
    </div>
    <div class="mv" style="position: absolute; right: 96px; bottom: 120px; width: 360px; text-align: right; transition-duration: .6s; opacity: 0">
      <div style="font-size: 22px; line-height: 28px; font-weight: 500; letter-spacing: -.01em">The tachibana citrus begin to turn yellow</div>
      <div style="margin-top: 8px; font-size: 14px; color: rgba(255,255,255,.6)">2–6 December. One of the 72 seasons of the old calendar</div>
    </div>


    <div data-part="mark" lang="ja" aria-hidden="true" class="mv" style="position: absolute; right: 40px; top: 10px; font-family: 'Shippori Mincho','Noto Serif CJK JP', serif; font-size: 980px; line-height: 1; font-weight: 800; color: transparent; -webkit-text-stroke: 1.5px rgba(255,255,255,.42); transition-duration: 1.3s; transition-delay: 0s; clip-path: inset(0 0 100% 0)" data-awake=" transition-delay: 0.25s; clip-path: inset(0 0 0 0)">鍵</div>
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
        <button class="key" type="submit" aria-label="Unlock"><span class="jp" lang="ja">解錠</span><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="square" aria-hidden="true"><path d="M4 12h15"></path><path d="m13 6 6 6-6 6"></path></svg></button>
      </div>
    </div>
    <div class="mv" style="position: absolute; left: 120px; top: 760px; font-size: 14px; font-weight: 600; color: #fff; transition-duration: .3s; opacity: 0">That wasn’t it. Try again</div>

    <div data-part="power" class="mv" style="position: absolute; right: 64px; bottom: 40px; transition-duration: .6s; transition-delay: 0s; opacity: 0; transform: translateY(24px)" data-awake=" transition-delay: 0.85s; opacity: 1; transform: none">
      <div class="deck">
        <button class="key " aria-label="Restart"><span class="lamp"></span><span class="jp" lang="ja">再起動</span><span>Restart</span></button>
        <button class="key " aria-label="Shut down"><span class="lamp"></span><span class="jp" lang="ja">電源</span><span>Shut down</span></button>
      </div>
    </div>

    <div data-part="foot" style="position: absolute; left: 64px; right: 64px; bottom: 36px; display: flex; justify-content: space-between; font-size: 14px; color: rgba(255,255,255,.55); pointer-events: none">
      <span>Click to wake</span>
      <span style="opacity: 1" data-awake="opacity: 0">Battery 82%</span>
    </div>
  </div>
</div>
`;
