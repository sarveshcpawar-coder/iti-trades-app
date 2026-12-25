/* Moving drawings for the lesson pages, drawn as SVG: no pictures, no internet.
   KAnim.step(host, key)      one drawing with its controls, note and parts
   KAnim.mini(host, key)      a small drawing that plays by itself
   KAnim.guess(host, step)    "name what you see" game
   The drawings are in SC, filled by anim_valves.js, anim_lathe.js and so on.
   A drawing: en, mr (names), init() its state, svg(p) draws it once,
   draw(q, st, t) moves it, step(st, dt) its physics, auto(st, t) plays it,
   flow(st) 0..1 for the bar, read(st) and note(st) the texts,
   parts [English, Marathi, use, st => [x, y]].
   A state with a goal gets a slider; buttons are [key, label(st), act(st), on(st)]. */
(() => {
const INK = '#14222e', clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x)), lerp = (a, b, t) => a + (b - a) * t;
const calm = () => matchMedia('(prefers-reduced-motion:reduce)').matches;
const n1 = x => x.toFixed(1);
let uid = 0;

/* ---------- drawing helpers ---------- */
const defs = p => `<defs>
<linearGradient id="${p}br" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f7e3ad"/><stop offset=".45" stop-color="#e2b557"/><stop offset="1" stop-color="#b07d2a"/></linearGradient>
<linearGradient id="${p}st" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8b98a3"/><stop offset=".4" stop-color="#f2f6f9"/><stop offset="1" stop-color="#75828d"/></linearGradient>
<linearGradient id="${p}gt" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#a86b1c"/><stop offset=".45" stop-color="#ffd98a"/><stop offset="1" stop-color="#95590f"/></linearGradient>
<linearGradient id="${p}wh" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff7d6b"/><stop offset="1" stop-color="#b3231b"/></linearGradient>
<radialGradient id="${p}bl" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#ffffff"/><stop offset=".5" stop-color="#b9c4cd"/><stop offset="1" stop-color="#6d7a85"/></radialGradient>
<radialGradient id="${p}fl" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#ffb38a"/><stop offset="1" stop-color="#c9501a"/></radialGradient>
<pattern id="${p}h" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="#ecc777"/><path d="M0 0V8" stroke="#8a5f1c" stroke-width="2"/></pattern>
<pattern id="${p}g" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="#c7d0d8"/><path d="M0 0V8" stroke="#77848f" stroke-width="2"/></pattern>
</defs>`;
const EMPTY = '#eef2f5', WATER = '#2f97e0';
const el = (tag, attrs) => `<${tag} ${Object.entries(attrs).map(([k, v]) => `${k}="${v}"`).join(' ')}/>`;
const lines = n => `<g data-k="flow" fill="none" stroke="#fff" stroke-width="3.2" stroke-linecap="round" stroke-dasharray="15 23" opacity="0">${'<path/>'.repeat(n)}</g>`;
/* A straight pipe cut along its length. */
const pipe = (p, x, w, cy, r, t = 12) =>
  el('rect', { x, y: cy - r - t, width: w, height: t, fill: `url(#${p}g)`, stroke: INK, 'stroke-width': 2 }) +
  el('rect', { x, y: cy + r, width: w, height: t, fill: `url(#${p}g)`, stroke: INK, 'stroke-width': 2 });
const text = (x, y, s, o = {}) => `<text x="${x}" y="${y}" font-size="${o.size || 15}" font-weight="700" fill="${o.fill || INK}" stroke="none" text-anchor="${o.at || 'middle'}" ${o.k ? `data-k="${o.k}"` : ''}>${s}</text>`;
const arrow = (x, y) => `<path d="M${x} ${y}h26m-8 -7l9 7l-9 7" fill="none" stroke="#0d4a73" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>`;
/* Handwheel seen from the side; its grips slide across as it turns. */
const wheel = p => `<g data-k="wheel"><rect x="232" y="-14" width="16" height="14" rx="3" fill="url(#${p}st)" stroke="${INK}" stroke-width="2"/><rect x="180" y="-9" width="120" height="17" rx="8" fill="url(#${p}wh)" stroke="${INK}" stroke-width="2"/>${'<rect data-grip="1" y="-6" height="11" rx="3" fill="#7c1510"/>'.repeat(6)}</g>`;
function turnWheel(q, y, th) {
  q('wheel').setAttribute('transform', `translate(0 ${n1(y)})`);
  q('wheel').querySelectorAll('[data-grip]').forEach((g, i) => {
    const a = th + i * Math.PI / 3, front = Math.sin(a) > 0, w = 9 * Math.abs(Math.sin(a));
    g.setAttribute('x', n1(240 + 52 * Math.cos(a) - w / 2)); g.setAttribute('width', n1(w)); g.setAttribute('opacity', front ? .75 : 0);
  });
}
const thread = (x, w, y1, y2) => { let d = ''; for (let y = y1; y < y2; y += 6) d += `M${x} ${y + 3}l${w} -3`; return `<path d="${d}" stroke="#4d5a65" stroke-width="1.6"/>`; };
function setFlow(q, ds, f, phase) {
  const g = q('flow'); g.setAttribute('opacity', f > .01 ? .92 : 0);
  if (f <= .01) return;
  [...g.children].forEach((c, i) => { c.setAttribute('d', ds[i]); c.setAttribute('stroke-dashoffset', n1(-phase - i * 13)); });
}
const move = (e, x, y, r) => e.setAttribute('transform', `translate(${n1(x)} ${n1(y)})` + (r === undefined ? '' : ` rotate(${n1(r)})`));

const SC = {};

/* ---------- running a drawing ---------- */
function mount(host, key, opt = {}) {
  const sc = SC[key], p = 'kv' + (++uid), st = sc.init();
  host.innerHTML = `<svg viewBox="0 0 ${sc.vb || 480} 330" role="img" aria-label="${opt.hide ? 'चलचित्र' : sc.en}" class="kv-svg">${defs(p)}${sc.svg(p)}<g data-k="mark" style="display:none"><circle r="19" fill="none" stroke="#c62828" stroke-width="4"/><circle r="26" fill="none" stroke="#c62828" stroke-width="2" opacity=".5"/></g></svg>`;
  const svg = host.firstChild, map = {}; svg.querySelectorAll('[data-k]').forEach(e => map[e.dataset.k] = e);
  const q = k => map[k];
  const c = { sc, st, svg, auto: opt.auto !== false && !calm(), part: -1, onTick: opt.onTick };
  let last = 0, t = 0, seen = false;
  const paint = dt => {
    st.playing = c.auto; st.dt = dt; if (c.auto) sc.auto(st, t);
    if ('goal' in st) st.o += clamp(st.goal - st.o, -dt * .55, dt * .55);
    if (sc.step) sc.step(st, dt);
    const dir = st.v < 0 ? -1 : 1, f = sc.flow ? sc.flow(st) : 0;
    if (f > .01) st.ph += dir * dt * (35 + 150 * f);
    sc.draw(q, st, t);
    const m = q('mark'), part = sc.parts[c.part];
    m.style.display = part ? '' : 'none'; if (part) { const [x, y] = part[3](st); move(m, x, y); }
    c.onTick && c.onTick(c);
  };
  c.restart = () => { t = 0; c.auto = true; };
  paint(0);
  const loop = now => {
    if (!svg.isConnected) { if (seen) return; } else seen = true;
    const dt = last ? Math.min(.05, (now - last) / 1000) : 0; last = now; t += dt; paint(dt);
    requestAnimationFrame(loop);
  };
  requestAnimationFrame(loop);
  return c;
}

const CSS = `.kv{display:grid;grid-template-columns:minmax(0,1.35fr) minmax(0,1fr);gap:clamp(10px,1.6vw,26px);align-items:start}
.kv-pic{background:#fff;color:#14222e;border:2px solid var(--line);border-radius:16px;padding:6px;overflow:hidden}
.kv-svg{display:block;width:100%;height:auto;max-height:calc(100dvh - 262px);font-family:Mukta,"Nirmala UI","Noto Sans Devanagari",sans-serif}
.kv-note{border-left:6px solid var(--car);background:var(--sand);border-radius:0 12px 12px 0;padding:.45em .8em;min-height:4.7em}
.kv-meter{display:flex;gap:.6em;align-items:center;margin:.6em 0}.kv-meter .prog{flex:1;margin:0;height:14px}.kv-meter .prog i{background:#2f97e0}
.kv input[type=range]{width:100%;height:44px;accent-color:var(--car);margin:0;touch-action:pan-y}
.kv-ends{display:flex;justify-content:space-between;font-size:.8em;color:var(--mut);margin-top:-.5em}
.kv-row{display:flex;flex-wrap:wrap;gap:.4em;margin:.5em 0}.kv-row button{padding:.25em .7em}
.kv-parts button{font-size:.85em;border-color:var(--line);font-weight:600}
.kv-info{min-height:3.4em;font-size:.95em}
.kv-minis{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,270px),1fr));gap:.8em}
/* On a phone the drawing stays in view while the controls scroll under it. */
@media(max-width:800px){.kv{display:block}.kv>.kv-pic{position:sticky;top:-6px;z-index:2;margin-bottom:.6em;padding:2px}}`;
const style = document.createElement('style'); style.textContent = CSS; document.head.append(style);

function step(host, key) {
  const sc = SC[key], slider = 'goal' in sc.init(), marks = sc.marks || [['बंद', 0], ['अर्धा', .5], ['पूर्ण उघडा', 1]], ends = sc.slider || ['बंद', 'उघडा'], turn = sc.slideName || 'हँडल फिरवा', buttons = sc.buttons || [];
  host.innerHTML = `<div class="kv"><div class="kv-pic"></div><div>
<div class="kv-note" aria-live="off"></div>
<div class="kv-meter">${sc.flow ? `<b>${sc.meter || 'प्रवाह'}</b><span class="prog"><i></i></span>` : ''}<span class="tag kv-read"></span></div>
${slider ? `<input type="range" min="0" max="100" value="0" aria-label="${turn}"><div class="kv-ends"><span>${ends[0]}</span><b>${turn}</b><span>${ends[1]}</span></div>` : ''}
<div class="kv-row"><button class="kv-play"></button>${slider ? marks.map(m => `<button data-o="${m[1]}">${m[0]}</button>`).join('') : ''}${buttons.map((b, i) => `<button data-b="${i}"></button>`).join('')}</div>
<div class="kv-row kv-parts">${sc.parts.map((x, i) => `<button data-p="${i}">${x[1]}</button>`).join('')}</div>
<div class="kv-info mut"${(sc.parts || []).length ? '' : ' hidden'}>भागाचे नाव दाबा. चित्रात तो भाग दिसेल.</div></div></div>`;
  const g = s => host.querySelector(s), note = g('.kv-note'), bar = g('.prog i'), read = g('.kv-read'), rng = g('input'), play = g('.kv-play'), btns = host.querySelectorAll('[data-b]');
  let was = {}; const set = (e, k, v) => { if (was[k] !== v) { was[k] = v; e.innerHTML = v; } };
  const c = mount(g('.kv-pic'), key, { onTick: c => {
    set(note, 'n', sc.note(c.st)); set(read, 'r', sc.read(c.st)); set(play, 'p', c.auto ? '❚❚ थांबवा' : '▶ आपोआप');
    if (bar) { const w = Math.round(sc.flow(c.st) * 100) + '%'; if (was.w !== w) { was.w = w; bar.style.width = w; } }
    if (rng && c.auto) rng.value = c.st.o * 100;
    buttons.forEach((b, i) => { const e = btns[i]; set(e, 'b' + i, b[1](c.st)); if (b[3]) e.classList.toggle('on', !!b[3](c.st)); });
  } });
  if (rng) rng.oninput = () => { c.auto = false; c.st.goal = rng.value / 100; };
  play.onclick = () => { if (c.auto) { c.auto = false; if ('goal' in c.st) c.st.goal = c.st.o; } else c.restart(); };
  host.onclick = e => {
    const b = e.target.closest('button'); if (!b) return;
    if (b.dataset.o) { c.auto = false; c.st.goal = +b.dataset.o; rng.value = b.dataset.o * 100; }
    if (b.dataset.b) { c.auto = false; const [k, , act] = buttons[+b.dataset.b]; if (act) act(c.st); else c.st[k] = !c.st[k]; }
    if (b.dataset.p) {
      const i = +b.dataset.p; c.part = c.part === i ? -1 : i;
      host.querySelectorAll('[data-p]').forEach(x => x.classList.toggle('on', +x.dataset.p === c.part));
      const x = sc.parts[c.part]; g('.kv-info').innerHTML = x ? `<b class="en">${x[0]}</b> · <b>${x[1]}</b><br>${x[2]}` : 'भागाचे नाव दाबा. चित्रात तो भाग दिसेल.';
    }
  };
  return c;
}

function mini(host, key, hide) { host.classList.add('kv-pic'); return mount(host, key, { hide }); }

function guess(host, { scenes: keys, good, bad }) {
  const mix = a => { a = [...a]; for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
  let order = mix(keys), n = 0, sc = 0, done = false;
  const show = () => {
    if (n >= order.length) {
      host.innerHTML = `<div class="paper" style="text-align:center"><p class="big ok">${sc} / ${order.length}</p><p>${sc >= order.length - 1 ? good : bad}</p><p><button id="kvx">पुन्हा खेळा</button></p></div>`;
      host.querySelector('#kvx').onclick = () => { order = mix(keys); n = sc = 0; show(); }; return;
    }
    done = false; const k = order[n], opts = mix([k, ...mix(keys.filter(x => x !== k)).slice(0, 3)]);
    host.innerHTML = `<div class="kv"><div class="kv-pic"></div><div><p class="row"><span class="tag">चित्र ${n + 1} / ${order.length}</span><span class="tag">गुण: ${sc}</span></p><div class="opts" style="grid-template-columns:1fr;margin-top:.5em">${opts.map(o => `<button data-g="${o}"><b class="en">${SC[o].en}</b><br><span style="font-size:.85em">${SC[o].mr}</span></button>`).join('')}</div><p id="kvw" style="min-height:1.6em;font-weight:700"></p><p><button id="kvx" hidden>पुढचे →</button></p></div></div>`;
    mount(host.querySelector('.kv-pic'), k, { hide: true, auto: true });
    host.querySelector('.opts').onclick = e => {
      const b = e.target.closest('button'); if (!b || done) return; done = true; const ok = b.dataset.g === k; if (ok) sc++; else b.classList.add('wrong');
      host.querySelector(`[data-g="${k}"]`).classList.add('right'); host.querySelector('#kvw').innerHTML = ok ? '<span class="ok">बरोबर!</span>' : `<span class="bad">चूक.</span> योग्य उत्तर: ${SC[k].mr}.`;
      const x = host.querySelector('#kvx'); x.hidden = false; x.onclick = () => { n++; show(); };
    };
  };
  show();
}
window.KAnim = { step, mini, guess, SC, h: { INK, WATER, EMPTY, clamp, lerp, n1, el, lines, pipe, text, arrow, thread, setFlow, move, turnWheel, wheel } };
/* Which lessons are ticked. The app gives the person's own list in KDONE and
   keeps it with their account; a page opened alone keeps it here. */
window.KTicks = key => {
  const mine = window.KDONE;
  const kept = () => { try { return JSON.parse(localStorage.getItem(key) || '[]'); } catch (e) { return []; } };
  const tell = d => { const m = 'done:' + JSON.stringify([...d]); try { window.KLab ? KLab.postMessage(m) : parent.postMessage({ kaushalyaLab: m }, '*'); } catch (e) {} };
  return {
    load() {
      const old = kept();
      if (!mine) return new Set(old);
      const d = new Set([...mine, ...old]);
      // Ticks from an older app go to the first person who opens the page.
      if (old.length) { localStorage.removeItem(key); tell(d); }
      return d;
    },
    save(d) { if (mine) tell(d); else try { localStorage.setItem(key, JSON.stringify([...d])); } catch (e) {} },
  };
};
})();
