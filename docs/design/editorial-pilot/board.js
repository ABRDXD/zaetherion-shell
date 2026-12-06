// Scale each 1920x1080 board to its slot, and replay its motion on the key over it.
function fit(){document.querySelectorAll('.frame').forEach(f=>{const s=f.clientWidth/1920;f.style.height=1080*s+'px';f.querySelector('.board').style.transform=`scale(${s})`;});}
function play(b){b.classList.add('reset');b.classList.remove('play');void b.offsetWidth;b.classList.remove('reset');requestAnimationFrame(()=>requestAnimationFrame(()=>b.classList.add('play')));}
addEventListener('resize',fit);
// #still: every board at its end state at once (for captures).
addEventListener('DOMContentLoaded',()=>{fit();if(location.hash==='#still'){document.querySelectorAll('.board').forEach(b=>b.classList.add('reset','play'));return;}document.querySelectorAll('.slot').forEach(s=>{const bs=[...s.querySelectorAll('.board')];s.querySelector('button')?.addEventListener('click',()=>bs.forEach(play));setTimeout(()=>bs.forEach(play),400);});});
