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
/* Circuit parts: a wire with moving charge, lamp, meter, resistor, coil, motor, graph. */
const flow = (d, t, sp = 40, c = '#c62828', w = 5) => Ln(d, c, w) + (sp ? Ln(d, '#ffe082', w * .7, `stroke-dasharray="1 17" stroke-dashoffset="${n1(-t * sp)}"`) : '');
const bulb = (x, y, b, r = 20) => (b > .03 ? C(x, y, r * (1.2 + b), `rgba(255,196,0,${n1(b * .45)})`, 0) : '') + R(x - r * .42, y + r * .8, r * .84, r * .7, '#8b98a3') + C(x, y, r, b > .03 ? `rgba(255,${Math.round(240 - 30 * b)},${Math.round(200 - 140 * b)},1)` : '#f3f6f8') + Ln(`M${n1(x - r * .3)} ${n1(y + r * .8)}L${n1(x - r * .4)} ${n1(y)}l${n1(r * .2)} ${n1(-r * .3)}l${n1(r * .2)} ${n1(r * .3)}l${n1(r * .2)} ${n1(-r * .3)}l${n1(r * .2)} ${n1(r * .3)}L${n1(x + r * .3)} ${n1(y + r * .8)}`, b > .03 ? '#d35400' : '#5d6a75', 2);
const met = (x, y, l, v = '', r = 24, c = '#fff') => C(x, y, r, c, 3) + T(x, y + 7, l, 20) + (v ? T(x, y + r + 18, v, 15, '#0d4a73') : '');
const zig = (x, y, w = 70, c = '#fbe3c0') => R(x, y - 11, w, 22, c, { rx: 4 }) + Ln(`M${x} ${y}` + many(6, i => `l${n1(w / 12)} ${i % 2 ? 9 : -9}l${n1(w / 12)} ${i % 2 ? -9 : 9}`), '#7a4a12', 2.5);
const coil = (x, y, n, w, r = 14, c = '#b8651b') => many(n, i => `<ellipse cx="${n1(x + w * (i + .5) / n)}" cy="${n1(y)}" rx="${n1(w / n * .42)}" ry="${r}" fill="none" stroke="${c}" stroke-width="4"/>`);
const batt = (x, y, l = '12 V', w = 90, h = 50) => R(x, y, w, h, '#2b3f50', { rx: 5 }) + R(x + 10, y - 9, 16, 9, '#c62828') + R(x + w - 26, y - 9, 16, 9, '#444') + T(x + 18, y + 20, '+', 18, '#fff') + T(x + w - 18, y + 20, '−', 18, '#fff') + T(x + w / 2, y + h - 9, l, 16, '#ffd54a');
const mot = (x, y, r, a, c = '#2a78d6') => R(x - r * .9, y + r * .8, r * 1.8, r * .4, '#5d6a75') + C(x, y, r, c) + C(x, y, r * .72, '#dfe6ec') + G(x, y, a, many(5, i => G(0, 0, i * 72, P(`M0 0L${n1(-r * .14)} ${n1(-r * .62)}Q0 ${n1(-r * .72)} ${n1(r * .26)} ${n1(-r * .58)}Z`, '#5d6a75', 1)))) + C(x, y, r * .16, '#c62828', 1.5);
const axes = (x, y, w, h, lx = '', ly = '') => Ar(x, y, x + w, y, INK, 2.5) + Ar(x, y, x, y - h, INK, 2.5) + T(x + w, y + 20, lx, 14, INK, 'end') + T(x + 8, y - h + 4, ly, 14, INK, 'start');
const curve = (f, x, y, w, c = '#c62828', k = 3.5, n = 60) => Ln(many(n + 1, i => `${i ? 'L' : 'M'}${n1(x + w * i / n)} ${n1(y - f(i / n))}`), c, k);
return { R, C, P, Ln, T, G, Ar, rnd, seg, many, spray, mk, flow, bulb, met, zig, coil, batt, mot, axes, curve, OK: '#1f7a3d', BAD: '#c62828', BLUE: '#2a78d6', W: '#58a9e0' };
})();
