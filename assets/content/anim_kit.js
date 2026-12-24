/* Short ways to write a drawing. Load after anim.js, before the files that use it.
   mk(en, mr, o) makes one drawing:
     o.f(st, t, F)  returns the SVG of this moment; F.steel, F.brass... are fills
     o.pk, o.T      button names; st.k = chosen button, st.u runs 0..T seconds, then the next button plays
     o.sl           [low, high, name]: a slider; st.o runs 0..1 (st.u is then the time)
     o.read, o.note a text, a list with one text per button, or a function of st
     o.parts        [English, Marathi, use, st => [x, y]] */
window.AK = (() => {
const { h: { INK, clamp } } = KAnim, n1 = x => (+x).toFixed(1);
const R = (x, y, w, h, f = '#fff', o = {}) => `<rect x="${n1(x)}" y="${n1(y)}" width="${n1(Math.max(0, w))}" height="${n1(Math.max(0, h))}" rx="${o.rx || 0}" fill="${f}" stroke="${o.s || INK}" stroke-width="${o.w === undefined ? 2 : o.w}" ${o.x || ''}/>`;
const C = (x, y, r, f = '#fff', w = 2, s = INK) => `<circle cx="${n1(x)}" cy="${n1(y)}" r="${n1(Math.max(0, r))}" fill="${f}" stroke="${s}" stroke-width="${w}"/>`;
const P = (d, f = '#fff', w = 2, s = INK) => `<path d="${d}" fill="${f}" stroke="${s}" stroke-width="${w}" stroke-linejoin="round"/>`;
const Ln = (d, s = INK, w = 3, x = '') => `<path d="${d}" fill="none" stroke="${s}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${x}/>`;
const T = (x, y, s, z = 15, f = INK, at = 'middle') => `<text x="${n1(x)}" y="${n1(y)}" font-size="${z}" font-weight="700" fill="${f}" text-anchor="${at}">${s}</text>`;
const G = (x, y, r, s) => `<g transform="translate(${n1(x)} ${n1(y)})${r ? ` rotate(${n1(r)})` : ''}">${s}</g>`;
const Ar = (x1, y1, x2, y2, s = '#0d4a73', w = 4) => { const a = Math.atan2(y2 - y1, x2 - x1), h = 6 + w * 1.6, q = (d) => `L${n1(x2 - h * Math.cos(a + d))} ${n1(y2 - h * Math.sin(a + d))}`; return Math.hypot(x2 - x1, y2 - y1) < 3 ? '' : Ln(`M${n1(x1)} ${n1(y1)}L${n1(x2)} ${n1(y2)}${q(.5)}M${n1(x2)} ${n1(y2)}${q(-.5)}`, s, w); };
const rnd = i => { const x = Math.sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const seg = (u, a, b) => clamp((u - a) / (b - a)), many = (n, f) => Array.from({ length: n }, (_, i) => f(i)).join('');
const say = x => typeof x === 'function' ? x : Array.isArray(x) ? st => x[st.k] : () => x;
/* Sparks or drops flying from x, y towards angle a (radians). */
const spray = (x, y, a, t, n = 12, c = '#f59e0b', len = 60) => many(n, i => { const k = (t * 2 + rnd(i)) % 1, b = a + (rnd(i + 40) - .5) * .8, l = len * k; return Ln(`M${n1(x + l * Math.cos(b))} ${n1(y + l * Math.sin(b))}l${n1(7 * Math.cos(b))} ${n1(7 * Math.sin(b))}`, c, 2.2); });
const mk = (en, mr, o) => {
  const F = {}, n = (o.pk || []).length, end = o.T || 1e9;
  return {
    en, mr, vb: 480, parts: o.parts || [],
    init: () => Object.assign({ u: 0, k: 0 }, o.sl ? { o: .5, goal: .5 } : {}),
    ...(o.sl ? { slider: o.sl, slideName: o.sl[2], marks: [[o.sl[0], 0], ['मध्ये', .5], [o.sl[1], 1]] } : {}),
    ...(n ? { buttons: o.pk.map((x, i) => ['k' + i, () => x, st => { st.k = i; st.u = 0; }, st => st.k === i]) } : {}),
    auto(st, t) { if (o.sl) st.goal = .5 - .5 * Math.cos(t * .5); if (st.u >= end - .02) { st.u = 0; if (n) st.k = (st.k + 1) % n; } },
    step(st, dt) { st.u = Math.min(end, st.u + dt); },
    svg: p => `<g data-k="g" data-p="${p}"></g>`,
    draw(q, st, t) { const g = q('g'), p = g.dataset.p, u = k => `url(#${p}${k})`; if (!F[p]) F[p] = { steel: u('st'), cut: u('g'), brass: u('br'), brcut: u('h'), gold: u('gt'), red: u('wh'), ball: u('bl') }; g.innerHTML = o.f(st, t, F[p]); },
    read: say(o.read), note: say(o.note),
  };
};
return { R, C, P, Ln, T, G, Ar, rnd, seg, many, spray, mk, OK: '#1f7a3d', BAD: '#c62828', BLUE: '#2a78d6', W: '#58a9e0' };
})();
