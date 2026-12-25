/* Runs a class page: home, module, lesson and step screens, and the step types.
   A page gives its bars and #main (see fitter.html), then calls
   ClassPage.start({key, tag, title, intro, source, SYL, L}).
   plumber.html and employability.html still carry their own older copy. */
(() => {
let C,SYL,L;const IMG={},SVG={};
/* ================= characters ================= */
const PEOPLE={sir:{s:'#c68a5a',h:'#2b1a10',c:'#0d4a73',g:1,mo:1},rahul:{s:'#b97a4e',h:'#1a110b',c:'#2f6db5',id:1},priya:{s:'#d9a074',h:'#1d120b',c:'#e07b1a',f:1,bi:1},mistri:{s:'#b9784a',h:'#22160d',c:'#1f6b8f',mo:1,cap:1}};
function person(k){const p=PEOPLE[k]||PEOPLE.sir,dk='rgba(0,0,0,.18)';let o=`<svg viewBox="0 0 120 160" aria-hidden="true"><ellipse cx="60" cy="157" rx="46" ry="3.5" fill="#000" opacity=".12"/>`;
 if(p.f)o+=`<path d="M31 56 Q30 18 60 18 Q90 18 89 56 L93 104 Q60 114 27 104Z" fill="${p.h}"/>`;
 o+=`<path d="M16 160 Q18 106 60 102 Q102 106 104 160Z" fill="${p.c}"/><path d="M16 160 Q18 106 60 102 L60 160Z" fill="${dk}" opacity=".35"/><path d="M47 104 L60 121 L73 104" fill="none" stroke="rgba(255,255,255,.55)" stroke-width="3"/>`;
 if(p.cap)o+=`<path d="M40 104 L40 160 M80 104 L80 160" stroke="#f2b233" stroke-width="5"/><rect x="47" y="130" width="26" height="14" rx="2" fill="#18506e"/>`;
 if(p.id)o+=`<path d="M50 104 L56 128 M70 104 L64 128" stroke="#e3a020" stroke-width="2"/><rect x="52" y="127" width="16" height="20" rx="2" fill="#fff"/><rect x="55" y="131" width="10" height="6" fill="${p.c}"/>`;
 o+=`<rect x="52" y="72" width="16" height="22" rx="7" fill="${p.s}"/><rect x="52" y="80" width="16" height="6" fill="${dk}"/><circle cx="35" cy="55" r="5.5" fill="${p.s}"/><circle cx="85" cy="55" r="5.5" fill="${p.s}"/><circle cx="60" cy="52" r="25" fill="${p.s}"/>`;
 o+=p.f?`<path d="M35 54 Q35 26 60 26 Q85 26 85 54 Q76 34 54 37 Q42 40 35 54Z" fill="${p.h}"/>`:`<path d="M35 52 Q33 22 60 23 Q87 22 85 52 Q82 35 62 35 Q44 35 35 52Z" fill="${p.h}"/>`;
 if(p.cap)o+=`<path d="M33 44 Q34 20 60 20 Q86 20 87 44Z" fill="#f2b233"/><path d="M30 44 L92 44 L96 49 L30 48Z" fill="#d99a1f"/><rect x="55" y="24" width="10" height="18" rx="3" fill="#e5a62a"/>`;
 o+=`<path d="M46 47 Q51 44 55 47 M65 47 Q69 44 74 47" stroke="${p.h}" stroke-width="2.4" fill="none" stroke-linecap="round"/><circle cx="51" cy="54" r="2.8" fill="#24150c"/><circle cx="69" cy="54" r="2.8" fill="#24150c"/><circle cx="52" cy="53" r=".9" fill="#fff"/><circle cx="70" cy="53" r=".9" fill="#fff"/><circle cx="45" cy="62" r="4" fill="#e06b5a" opacity=".22"/><circle cx="75" cy="62" r="4" fill="#e06b5a" opacity=".22"/>`;
 if(p.g)o+=`<circle cx="51" cy="54" r="7" fill="none" stroke="#3a2518" stroke-width="1.8"/><circle cx="69" cy="54" r="7" fill="none" stroke="#3a2518" stroke-width="1.8"/><path d="M58 54 L62 54" stroke="#3a2518" stroke-width="1.8"/>`;
 if(p.mo)o+=`<path d="M51 63 Q60 59 69 63 Q60 66 51 63Z" fill="${p.h}"/>`;
 o+=`<path d="M53 67 Q60 72 67 67" stroke="#7a3a24" stroke-width="2.2" fill="none" stroke-linecap="round"/>`;
 if(p.bi)o+=`<circle cx="60" cy="43" r="1.8" fill="#c62828"/>`;
 return o+`</svg>`}
const W=k=>`<div class="who">${person(k)}</div>`;
const mini=k=>`<span style="display:inline-block;width:46px;flex:none">${person(k)}</span>`;

/* ================= helpers for writing notes ================= */
const im=(k,cls='')=>`<img class="pic ${cls}" src="${IMG[k]||SVG[k]||''}" alt="" data-z="${k}">`;
const box=(t,h,c='')=>`<div class="nbox ${c}"><h3>${t}</h3>${h}</div>`;
const ul=a=>`<ul class="nl">${a.map(x=>`<li>${x}</li>`).join('')}</ul>`;
const ol=a=>`<ol class="nl">${a.map(x=>`<li>${x}</li>`).join('')}</ol>`;
const tb=(h,rows)=>`<table class="nt"><thead><tr>${h.map(x=>`<th>${x}</th>`).join('')}</tr></thead><tbody>${rows.map(r=>`<tr>${r.map(c=>`<td>${c}</td>`).join('')}</tr>`).join('')}</tbody></table>`;
const fig=(k,cap)=>`<figure class="fg">${im(k)}${cap?`<figcaption>${cap}</figcaption>`:''}</figure>`;
const en=t=>`<span class="en">${t}</span>`;

/* ================= state ================= */
const main=document.getElementById('main'),top=document.getElementById('top'),foot=document.getElementById('foot'),pills=document.getElementById('pills'),crumb=document.getElementById('crumb');
let done=new Set();
const save=()=>{try{localStorage.setItem(C.key,JSON.stringify([...done]))}catch(e){}};
let S={scr:'home',y:1,m:0,l:0,i:0};let timers=[];
const clearT=()=>{timers.forEach(t=>clearInterval(t));timers=[]};
const lesson=()=>SYL[S.y].mods[S.m].ls[S.l];
const lid=(y,m,l)=>y+'-'+m+'-'+l;

function render(){clearT();main.classList.remove('act');main.scrollTop=0;const inL=S.scr==='step';top.hidden=S.scr==='home';foot.hidden=!inL;document.getElementById('bMod').hidden=S.scr==='module';
 if(S.scr==='home')return home();
 const mod=SYL[S.y].mods[S.m];crumb.textContent=mod.n+': '+mod.t+(S.scr==='module'?'':' › '+lesson()[1]);
 pills.innerHTML='';
 if(S.scr==='module')return modView();
 if(S.scr==='soon')return soon();
 if(S.scr==='end')return endView();
 stepView()}

function home(){const Y=SYL[S.y];
 main.innerHTML=`<div class="hero"><div><p class="tag">${C.tag}</p><h1>${C.title}</h1><p class="mut" style="font-size:1.1em">${C.intro}</p>
 <div class="ytabs"${Object.keys(SYL).length<2?" hidden":""}>${Object.keys(SYL).map(y=>`<button class="${+y===S.y?'on':''}" data-y="${y}">${SYL[y].name}</button>`).join('')}</div></div>
 <div class="crew">${W('priya')}${W('sir')}${W('mistri')}${W('rahul')}</div></div>
 <p class="mut">${Y.sub}</p>
 <div class="mods">${Y.mods.map((m,i)=>{const ready=m.ls.filter(l=>l[3]).length,dn=m.ls.filter((l,j)=>done.has(lid(S.y,i,j))).length;return `<button class="mod" data-m="${i}"><span class="n">${m.n}${m.h?' · '+m.h+' तास':''}${m.wk?' · आठवडा '+m.wk:''}</span><b>${m.t}</b><span class="mut" style="font-size:.85em">${m.e}</span><span style="font-size:.85em">${m.ls.length} पाठ · <span class="ok">${ready} तयार</span> · ${dn} पूर्ण</span><span class="prog"><i style="width:${Math.round(dn/m.ls.length*100)}%"></i></span></button>`}).join('')}</div>
 <p class="mut" style="font-size:.8em;margin-top:1.5em">${C.source}</p>`;
 main.querySelector('.ytabs').onclick=e=>{const b=e.target.closest('button');if(b){S.y=+b.dataset.y;render()}};
 main.querySelector('.mods').onclick=e=>{const b=e.target.closest('.mod');if(b){S.m=+b.dataset.m;S.scr='module';render()}}}

function modView(){const mod=SYL[S.y].mods[S.m];
 main.innerHTML=`<div class="head">${W('sir')}<div class="bubble"><b>${mod.n}: ${mod.t}</b> <span class="mut">(${mod.e}${mod.h?' · '+mod.h+' तास':''})</span><br>पाठावर क्लिक करा. हिरवे "तयार" पाठ लगेच शिकवता येतात.</div></div>
 <div class="lessons">${mod.ls.map((l,j)=>`<button class="les ${l[3]?'':'soon'} ${done.has(lid(S.y,S.m,j))?'done':''}" data-l="${j}"><span class="no">${done.has(lid(S.y,S.m,j))?'✔':l[0]}</span><span>${l[1]}<br><span class="mut" style="font-size:.8em;font-weight:400">${l[2]}</span></span><span class="st ${l[3]?'ok':'mut'}">${l[3]?'तयार ▶':'तयार होत आहे'}</span></button>`).join('')}</div>`;
 main.querySelector('.lessons').onclick=e=>{const b=e.target.closest('.les');if(b)openLesson(+b.dataset.l)}}

function openLesson(l){S.l=l;S.i=0;S.scr=lesson()[3]&&L[lesson()[3]]?'step':'soon';render()}

function soon(){const l=lesson();
 main.innerHTML=`<div class="head">${W('sir')}<div class="bubble">पाठ <b>${l[0]}: ${l[1]}</b> <span class="mut">(${l[2]})</span> अजून तयार होत आहे.</div></div>
 <div class="row"><button class="on" id="nx">पुढचा पाठ →</button><button id="bk">मॉड्यूलकडे परत</button></div>`;
 main.querySelector('#nx').onclick=nextLesson;main.querySelector('#bk').onclick=()=>{S.scr='module';render()}}

function nextLesson(){const mods=SYL[S.y].mods;if(S.l+1<mods[S.m].ls.length)openLesson(S.l+1);else if(S.m+1<mods.length){S.m++;S.scr='module';render()}else{S.scr='home';render()}}

function endView(){const l=lesson(),Ld=L[l[3]];done.add(lid(S.y,S.m,S.l));save();
 const mods=SYL[S.y].mods,nxt=S.l+1<mods[S.m].ls.length?mods[S.m].ls[S.l+1]:null;
 main.innerHTML=`<div style="text-align:center"><div class="crew">${W('priya')}${W('sir')}${W('mistri')}${W('rahul')}</div><h2 style="font-size:clamp(32px,3.8vw,64px)">शाब्बास! "${l[1]}" पूर्ण 🎉</h2></div>
 <div class="paper" style="max-width:1000px;margin:1em auto">${Ld.end}</div>
 <p class="row" style="justify-content:center">${nxt?`<button class="on" id="nx">पुढचा पाठ: ${nxt[1]} →</button>`:S.m+1<mods.length?`<button class="on" id="nx">पुढचं मॉड्यूल →</button>`:''}<button id="bk">मॉड्यूलकडे परत</button></p>`;
 const nx=main.querySelector('#nx');if(nx)nx.onclick=nextLesson;main.querySelector('#bk').onclick=()=>{S.scr='module';render()}}

/* ================= steps ================= */
function stepView(){const Ld=L[lesson()[3]],st=Ld.steps[S.i];
 main.classList.toggle('act',['anim','guess','minis'].includes(st.type));
 pills.innerHTML=Ld.steps.map((s,i)=>`<button class="${i===S.i?'cur':''}" title="${s.t.replace(/"/g,'')}" data-i="${i}">${i+1}</button>`).join('');
 main.innerHTML=`<h2>${st.t}</h2><div class="head">${W(st.who)}<div class="bubble"><span class="lab">${st.lab}</span>${st.say}</div></div><div id="body"></div>`;
 const cur=pills.querySelector('.cur');pills.scrollLeft=cur.offsetLeft-pills.offsetLeft-(pills.clientWidth-cur.offsetWidth)/2;
 const body=main.querySelector('#body');(T[st.type]||T.html)(st,body);
 document.getElementById('prev').textContent=S.i===0?'← पाठांची यादी':'← '+Ld.steps[S.i-1].t;
 document.getElementById('next').textContent=S.i===Ld.steps.length-1?'पाठ पूर्ण →':'पुढे: '+Ld.steps[S.i+1].t+' →'}
pills.onclick=e=>{const b=e.target.closest('button');if(b&&S.scr==='step'){S.i=+b.dataset.i;render()}};
function step(d){if(S.scr!=='step')return;const n=L[lesson()[3]].steps.length;S.i+=d;if(S.i<0){S.scr='module'}else if(S.i>=n){S.scr='end'}render()}
document.getElementById('prev').onclick=()=>step(-1);
document.getElementById('next').onclick=()=>step(1);
document.getElementById('bHome').onclick=()=>{S.scr='home';render()};
document.getElementById('bMod').onclick=()=>{S.scr='module';render()};
document.addEventListener('keydown',e=>{if(document.getElementById('zoom').classList.contains('on')){if(e.key==='Escape')zoomClose();return}if(e.key==='ArrowRight'||e.key==='PageDown'){e.preventDefault();step(1)}if(e.key==='ArrowLeft'||e.key==='PageUp'){e.preventDefault();step(-1)}});
document.getElementById('fs').onclick=()=>{try{const d=document;if(d.fullscreenElement)d.exitFullscreen();else{const p=d.documentElement.requestFullscreen?.();if(p&&p.catch)p.catch(()=>{})}}catch(e){}};

/* zoom (click any picture) */
const zoomEl=document.getElementById('zoom');
function zoom(k,t,d){zoomEl.innerHTML=`<div class="zin"><img src="${IMG[k]||SVG[k]}" alt=""><div>${t?`<h3>${t}</h3>`:''}${d?`<p>${d}</p>`:''}<p class="mut" style="font-size:.8em">बंद करण्यासाठी कुठेही क्लिक करा</p></div></div>`;zoomEl.classList.add('on')}
function zoomClose(){zoomEl.classList.remove('on')}
zoomEl.onclick=zoomClose;
main.addEventListener('click',e=>{const p=e.target.closest('img.pic');if(p&&!p.closest('.pc')&&!p.closest('.idw'))zoom(p.dataset.z,p.closest('figure')?.querySelector('figcaption')?.innerHTML||'')});

const T={};
T.html=(s,b)=>{b.innerHTML=s.html||''};
T.cards=(s,b)=>{b.innerHTML=`<p class="row"><button data-a="1">सगळे उघडा</button><button data-a="0">लपवा</button></p><div class="cards" style="margin-top:.6em">${s.items.map(c=>`<div class="card"><b>${c[0]}</b><span class="back">${c[1]}</span></div>`).join('')}</div>${s.after||''}`;
 b.onclick=e=>{const c=e.target.closest('.card');if(c)c.classList.toggle('show');const a=e.target.closest('[data-a]');if(a)b.querySelectorAll('.card').forEach(x=>x.classList.toggle('show',a.dataset.a==='1'))}};

/* picture cards: items [img, English, मराठी, use/description] */
T.pics=(s,b)=>{let hide=false;
 b.innerHTML=`${s.before||''}<p class="row"><button id="ph">नावे लपवा (ओळखा खेळ)</button><span class="mut" style="font-size:.85em">चित्रावर क्लिक करा → मोठे चित्र व उपयोग</span></p><div class="pgrid ${s.big?'big':''}" style="margin-top:.6em">${s.items.map((it,i)=>`<div class="pc" data-i="${i}">${im(it[0])}<div class="nm"><b class="en">${it[1]}</b><span>${it[2]}</span></div></div>`).join('')}</div>${s.after||''}`;
 const g=b.querySelector('.pgrid'),ph=b.querySelector('#ph');
 ph.onclick=()=>{hide=!hide;g.classList.toggle('hid',hide);ph.classList.toggle('on',hide);ph.textContent=hide?'नावे दाखवा':'नावे लपवा (ओळखा खेळ)';g.querySelectorAll('.pc').forEach(x=>x.classList.remove('rv'))};
 g.onclick=e=>{const c=e.target.closest('.pc');if(!c)return;const it=s.items[+c.dataset.i];if(hide&&!c.classList.contains('rv')){c.classList.add('rv');return}zoom(it[0],`${it[1]} · ${it[2]}`,it[3]||'')}};

/* labelled diagram: img + parts [English, मराठी, काम] */
T.parts=(s,b)=>{b.innerHTML=`<div class="grid2"><div>${fig(s.img,s.cap||'')}</div><div><div class="plist">${s.parts.map((p,i)=>`<button data-i="${i}"><span class="pn">${i+1}</span><b class="en">${p[0]}</b> <span>${p[1]}</span></button>`).join('')}</div><div class="info" id="pi" style="margin-top:.6em"><h3>भागावर क्लिक करा</h3><p>चित्रात भाग दाखवा आणि त्याचे काम सांगा.</p></div>${s.after||''}</div></div>`;
 const pi=b.querySelector('#pi');b.querySelector('.plist').onclick=e=>{const x=e.target.closest('button');if(!x)return;b.querySelectorAll('.plist button').forEach(y=>y.classList.toggle('on',y===x));const p=s.parts[+x.dataset.i];pi.innerHTML=`<h3>${p[0]} · ${p[1]}</h3><p>${p[2]}</p>`}};

/* identify game: items [img, English, मराठी]; options drawn from same list */
T.idpic=(s,b)=>{const it=s.items.map((x,i)=>({x,i}));for(let i=it.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[it[i],it[j]]=[it[j],it[i]]}
 let n=0,sc=0,ans=false;
 b.innerHTML=`<div class="grid2 idw"><div class="paper" style="text-align:center;min-height:16em;display:grid;place-items:center" id="ii"></div><div><p class="row"><span class="tag" id="in"></span><span class="tag" id="is"></span></p><div class="opts" id="io" style="margin-top:.6em"></div><p id="iw" style="min-height:2em;margin-top:.5em;font-weight:700"></p><p class="row"><button id="ix">पुढचे चित्र →</button></p></div></div>`;
 const g=id=>b.querySelector('#'+id);
 function d(){if(n>=it.length){g('ii').innerHTML=`<p class="big ok">${sc} / ${it.length}</p>`;g('io').innerHTML='';g('in').textContent='निकाल';g('iw').textContent=sc>=it.length-1?'उत्कृष्ट! सगळी साधने ओळखली 👏':'पुन्हा प्रयत्न करा.';g('ix').textContent='पुन्हा खेळा';return}
  ans=false;const cur=it[n].x;g('ii').innerHTML=`<img class="pic" src="${IMG[cur[0]]||SVG[cur[0]]}" style="height:15em;width:100%;object-fit:contain">`;g('in').textContent='चित्र '+(n+1)+' / '+it.length;g('is').textContent='गुण: '+sc;g('iw').textContent='';g('ix').textContent='पुढचे चित्र →';
  const others=s.items.filter(y=>y!==cur);for(let i=others.length-1;i>0;i--){const j=Math.floor(Math.random()*(i+1));[others[i],others[j]]=[others[j],others[i]]}
  const op=[cur,...others.slice(0,3)].sort(()=>Math.random()-.5);
  g('io').innerHTML=op.map(o=>`<button data-k="${s.items.indexOf(o)}"><b class="en">${o[1]}</b><br><span style="font-size:.85em">${o[2]}</span></button>`).join('')}
 g('io').onclick=e=>{const x=e.target.closest('button');if(!x||ans)return;ans=true;const cur=it[n].x,k=+x.dataset.k,ok=s.items[k]===cur;
  g('io').querySelectorAll('button').forEach(y=>{if(s.items[+y.dataset.k]===cur)y.classList.add('right')});if(!ok)x.classList.add('wrong');else sc++;g('is').textContent='गुण: '+sc;g('iw').innerHTML=ok?'<span class="ok">बरोबर!</span>':`<span class="bad">चूक.</span> हे आहे: <b>${cur[1]}</b> (${cur[2]})`};
 g('ix').onclick=()=>{if(n>=it.length){n=0;sc=0}else n++;d()};d()};

/* glossary: rows [English, मराठी, अर्थ] */
T.gloss=(s,b)=>{b.innerHTML=`<p class="row"><button id="gh">मराठी लपवा (सराव)</button><span class="mut" style="font-size:.85em">लपवल्यावर ओळीवर क्लिक करून उत्तर पाहा</span></p><table class="nt gl" style="margin-top:.6em"><thead><tr><th>English</th><th>मराठी</th><th>अर्थ / उपयोग</th></tr></thead><tbody>${s.rows.map(r=>`<tr><td class="en"><b>${r[0]}</b></td><td class="mr">${r[1]}</td><td class="mr">${r[2]||''}</td></tr>`).join('')}</tbody></table>`;
 const t=b.querySelector('.gl'),gh=b.querySelector('#gh');gh.onclick=()=>{const on=t.classList.toggle('hm');gh.classList.toggle('on',on);gh.textContent=on?'मराठी दाखवा':'मराठी लपवा (सराव)';t.querySelectorAll('tr').forEach(r=>r.classList.remove('rv'))};
 t.onclick=e=>{const r=e.target.closest('tbody tr');if(r)r.classList.toggle('rv')}};

/* quiz: {q (English), m (मराठी), img?, o:[[en,mr]|str], a, w, src} */
T.quiz=(s,b)=>{const Q=s.qs;let i=0,sc=0,ans=false;
 b.innerHTML=`<div class="grid2 qz"><div><p class="row"><span class="tag" id="qn"></span><span class="tag" id="qsrc"></span><span class="tag" id="qs"></span></p><p id="qq" style="font-size:1.2em;font-weight:700;margin:.3em 0 0"></p><p id="qm" class="mut" style="margin:.1em 0 .7em;font-weight:600"></p><div id="qi"></div></div><div><div class="opts" id="op" style="grid-template-columns:1fr"></div><p id="qw" style="min-height:2.4em;margin-top:.6em;font-weight:600"></p><p class="row"><button id="qx">पुढचा प्रश्न →</button></p></div></div>`;
 const g=id=>b.querySelector('#'+id);
 function d(){if(i>=Q.length){g('qn').textContent='निकाल';g('qsrc').textContent='';g('qq').textContent='गुण: '+sc+' / '+Q.length;g('qm').textContent='';g('qi').innerHTML='';g('op').innerHTML='';g('qw').textContent=sc>=Q.length-1?'उत्कृष्ट! 👏 CBT साठी तयार.':'छान प्रयत्न. चुकलेले प्रश्न पुन्हा वाचूया.';g('qx').textContent='पुन्हा सुरू';return}
  ans=false;const x=Q[i];g('qn').textContent='प्रश्न '+(i+1)+' / '+Q.length;g('qsrc').textContent=x.src||'सराव';g('qq').innerHTML=x.q;g('qm').innerHTML=x.m||'';g('qi').innerHTML=x.img?`<img class="pic qimg" src="${IMG[x.img]||SVG[x.img]}" data-z="${x.img}">`:'';g('qw').textContent='';g('qx').textContent='पुढचा प्रश्न →';g('qs').textContent='गुण: '+sc;
  g('op').innerHTML=x.o.map((o,k)=>{const oo=Array.isArray(o)?o:[o,''];return `<button data-k="${k}">${'ABCD'[k]}) <span class="en">${oo[0]}</span>${oo[1]?`<span class="om"> · ${oo[1]}</span>`:''}</button>`}).join('')}
 g('op').onclick=e=>{const x=e.target.closest('button');if(!x||ans)return;ans=true;const q=Q[i],k=+x.dataset.k;g('op').children[q.a].classList.add('right');if(k!==q.a)x.classList.add('wrong');else sc++;g('qw').innerHTML=(k===q.a?'<span class="ok">बरोबर!</span> ':'<span class="bad">चूक.</span> ')+q.w;g('qs').textContent='गुण: '+sc};
 g('qx').onclick=()=>{if(i>=Q.length){i=0;sc=0}else i++;d()};d()};

/* tick: classify items into labels. items [text, correctIndex, note] */
T.tick=(s,b)=>{b.innerHTML=`${s.before||''}<p class="row"><span class="big" id="tk" style="font-size:1.4em;color:var(--brown)"></span><button id="tall">सर्व उत्तरे</button><button id="trs">पुन्हा</button></p><div id="tl" style="display:grid;gap:.45em;margin-top:.6em;max-width:1200px">${s.items.map((it,i)=>`<div class="row" style="border:2px solid var(--line);border-radius:12px;padding:.35em .8em;background:var(--paper);justify-content:space-between" data-i="${i}"><span style="flex:1;min-width:12em">${it[0]}${it[2]?`<span class="mut why" hidden style="font-size:.85em"> · ${it[2]}</span>`:''}</span><span class="row">${s.labels.map((lb,k)=>`<button data-k="${k}">${lb}</button>`).join('')}</span></div>`).join('')}</div>`;
 const rows=[...b.querySelectorAll('#tl>div')],tk=b.querySelector('#tk');let got=new Map();
 const u=()=>{tk.textContent='बरोबर: '+[...got.values()].filter(Boolean).length+' / '+s.items.length};
 const mark=(r,k)=>{const i=+r.dataset.i,ok=s.items[i][1]===k,why=r.querySelector('.why');got.set(i,ok);if(why)why.hidden=false;r.querySelectorAll('button').forEach(x=>{const kk=+x.dataset.k;x.style.background=kk===s.items[i][1]?'var(--green)':(kk===k?'var(--red)':'');x.style.color=(kk===s.items[i][1]||kk===k)?'#fff':'';x.style.borderColor=kk===s.items[i][1]?'var(--green)':(kk===k?'var(--red)':'')});r.style.borderColor=ok?'var(--green)':'var(--red)';u()};
 b.querySelector('#tl').onclick=e=>{const x=e.target.closest('button');if(!x)return;const r=x.closest('[data-i]');if(got.has(+r.dataset.i))return;mark(r,+x.dataset.k)};
 b.querySelector('#tall').onclick=()=>rows.forEach(r=>{if(!got.has(+r.dataset.i))mark(r,s.items[+r.dataset.i][1])});
 b.querySelector('#trs').onclick=()=>T.tick(s,b);u()};

/* order: put steps in correct order. items in correct order; shown shuffled */
T.order=(s,b)=>{const it=s.items.map((t,i)=>({t,i})).sort(()=>Math.random()-.5);let next=0;
 b.innerHTML=`${s.before||''}<p class="row"><span class="tag" id="oc"></span><button id="oa">योग्य क्रम दाखवा</button><button id="or">पुन्हा</button></p><div class="grid2" style="margin-top:.6em"><div id="ob" style="display:grid;gap:.45em"></div><ol class="nl paper" id="ol" style="min-height:8em;padding-left:2.4em"></ol></div>`;
 const ob=b.querySelector('#ob'),olEl=b.querySelector('#ol'),oc=b.querySelector('#oc');
 const u=()=>oc.textContent='पायरी '+Math.min(next+1,s.items.length)+' / '+s.items.length+' निवडा';
 ob.innerHTML=it.map(x=>`<button data-i="${x.i}" style="text-align:left">${x.t}</button>`).join('');
 ob.onclick=e=>{const x=e.target.closest('button');if(!x||x.disabled)return;if(+x.dataset.i===next){x.disabled=true;x.style.opacity=.35;olEl.insertAdjacentHTML('beforeend',`<li class="ok">${s.items[next]}</li>`);next++;if(next>=s.items.length)oc.textContent='शाब्बास! क्रम बरोबर ✔';else u()}else{x.classList.add('wrong');setTimeout(()=>x.classList.remove('wrong'),600)}};
 b.querySelector('#oa').onclick=()=>{olEl.innerHTML=s.items.map(t=>`<li>${t}</li>`).join('');ob.querySelectorAll('button').forEach(x=>{x.disabled=true;x.style.opacity=.35});next=s.items.length;oc.textContent='योग्य क्रम'};
 b.querySelector('#or').onclick=()=>T.order(s,b);u()};

/* moving drawings, from anim.js: anim {scene}, minis {items:[scene, title, text]}, guess {scenes, good, bad} */
T.anim=(s,b)=>KAnim.step(b,s.scene);
T.guess=(s,b)=>KAnim.guess(b,s);
T.minis=(s,b)=>{b.innerHTML=`${s.before||''}<div class="kv-minis">${s.items.map(x=>`<div class="nbox"><h3>${x[1]}</h3><div></div><p>${x[2]}</p></div>`).join('')}</div>`;b.querySelectorAll('.kv-minis>div>div').forEach((d,i)=>KAnim.mini(d,s.items[i][0]))};

window.ClassPage={box,ul,ol,tb,start(c){C=c;SYL=c.SYL;L=c.L;try{done=new Set(JSON.parse(localStorage.getItem(C.key)||'[]'))}catch(e){}
 S.y=+Object.keys(SYL)[0];window.__T={SYL,L,S,render};render()}};
})();
