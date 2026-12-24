/* Moving drawings for Electrician and Wireman. The engine is anim.js; load it first. */
(() => {
const { SC, h: { INK, clamp, lerp, n1, text, move } } = KAnim;
const sin = Math.sin, cos = Math.cos, PI = Math.PI;
const RED = '#d32f2f', BLK = '#2b3640', GRN = '#1f9d55';
const sw = (w = 2) => `stroke="${INK}" stroke-width="${w}"`;
const rnd = i => { const x = sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const more = p => `<defs>
<radialGradient id="${p}lt"><stop offset="0" stop-color="#fffbe0"/><stop offset=".35" stop-color="#ffe26b" stop-opacity=".85"/><stop offset="1" stop-color="#ffd23f" stop-opacity="0"/></radialGradient>
<radialGradient id="${p}ht"><stop offset="0" stop-color="#ff7a1a"/><stop offset="1" stop-color="#e8401a" stop-opacity="0"/></radialGradient>
<linearGradient id="${p}cu" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#a45a1e"/><stop offset=".45" stop-color="#ffc48a"/><stop offset="1" stop-color="#8f4a14"/></linearGradient>
<linearGradient id="${p}cv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a45a1e"/><stop offset=".45" stop-color="#ffc48a"/><stop offset="1" stop-color="#8f4a14"/></linearGradient>
<linearGradient id="${p}ir" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8d9aa5"/><stop offset=".5" stop-color="#c3cdd5"/><stop offset="1" stop-color="#6f7c87"/></linearGradient>
</defs>`;
/* A wire with current dots on it; run() moves the dots and hides them when there is no current. */
const wire = (k, d, c, w = 6) => `<path data-k="${k}" d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round"/><path data-k="${k}_" d="${d}" fill="none" stroke="#ffe14d" stroke-width="${w * .75}" stroke-linecap="round" stroke-dasharray=".1 17"/>`;
const run = (q, k, ph, on) => { const e = q(k + '_'); e.style.opacity = on ? 1 : 0; if (on) e.setAttribute('stroke-dashoffset', n1(-ph)); };
const bulb = (p, k, x, y, s = 1) => `<g transform="translate(${x} ${y}) scale(${s})"><circle data-k="${k}g" r="58" fill="url(#${p}lt)"/><path d="M-10 18V8Q-22 -2 -22 -14A22 22 0 0 1 22 -14Q22 -2 10 8V18Z" data-k="${k}b" fill="#f4f8fb" ${sw()}/><path data-k="${k}f" d="M-6 14L-9 -10L-4 -16L0 -9L4 -16L9 -10L6 14" fill="none" stroke="#8a5a26" stroke-width="2"/><rect x="-11" y="18" width="22" height="16" rx="3" fill="#b6c1ca" ${sw()}/><path d="M-11 23H11M-11 28H11" stroke="#5d6b76" stroke-width="1.500"/></g>`;
const glow = (q, k, b) => { q(k + 'g').setAttribute('opacity', clamp(b).toFixed(2)); q(k + 'b').setAttribute('fill', b > .06 ? '#fff6bd' : '#eef3f6'); q(k + 'f').setAttribute('stroke', b > .06 ? '#ff9500' : '#8a5a26'); };
const man = (k, c = '#2f7fbf') => `<g data-k="${k}"><path d="M-6 0L-3 -26H3L6 0" fill="none" stroke="#2b3640" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><rect x="-8" y="-50" width="16" height="27" rx="6" fill="${c}" ${sw(1.5)}/><path data-k="${k}a" d="M5 -44L20 -36" stroke="#c98a5e" stroke-width="5" stroke-linecap="round"/><circle cy="-59" r="9" fill="#d79a6c" ${sw(1.5)}/><path d="M-9 -61Q-8 -70 1 -70Q9 -69 9 -61Q0 -66 -9 -61Z" fill="#241a14"/></g>`;
const zig = (x, y, t, s = 1) => { let d = `M${x} ${y}`; for (let i = 0; i < 5; i++) d += `l${n1((rnd(i + Math.floor(t * 20)) * 14 - 5) * s)} ${n1((i % 2 ? 8 : -8) * s)}`; return d; };
const swap = (k, names, title) => [k, st => `${title}: ${names[st[k]]}`, st => { st[k] = (st[k] + 1) % names.length; }];

/* ---------- 1. Ohm's law, series and parallel ---------- */
SC.bulbs = {
  en: 'Series and parallel circuit', mr: 'सिरीज व पॅरलल सर्किट', vb: 500, slider: ['0 V', '24 V'], slideName: 'व्होल्टेज', marks: [['6 V', .25], ['12 V', .5], ['24 V', 1]], meter: 'करंट',
  init: () => ({ o: .5, goal: .5, ph: 0, par: false, out: false, burn: 0, dead: false }),
  auto(st, t) { const c = t % 28; if (c < .1) st.dead = false; st.par = c >= 14; st.goal = c % 14 < 3.5 ? .25 : c % 14 < 7 ? .5 : c < 14 ? 1 : .5; st.out = c % 14 > 10.5; },
  I(st) { const V = 24 * st.o, a = !st.dead, b = !st.dead && !st.out; return st.par ? { a: a ? V / 12 : 0, b: b ? V / 12 : 0, i: (a + b) * V / 12, V } : { a: a && b ? V / 24 : 0, b: a && b ? V / 24 : 0, i: a && b ? V / 24 : 0, V }; },
  step(st, dt) { const c = this.I(st); st.c = c; st.burn = Math.max(c.a, c.b) > 1.7 ? st.burn + dt : 0; if (st.burn > 1.6) st.dead = true; },
  flow: st => clamp((st.c ? st.c.i : 0) / 4),
  svg: p => more(p) + `<g data-k="ser">${wire('s', 'M272 286H456V96H44V286H228', RED)}</g><g data-k="pr">${wire('m1', 'M272 286H456V196', RED)}${wire('pa', 'M456 196V96H44V196', RED)}${wire('pb', 'M456 196H44', RED)}${wire('m2', 'M44 196V286H228', RED)}</g>` +
    `<g data-k="ba">${bulb(p, 'a', 0, 0)}</g><g data-k="bb">${bulb(p, 'b', 0, 0)}</g>` +
    `<rect x="198" y="258" width="104" height="54" rx="7" fill="#2f3d49" ${sw()}/><rect x="270" y="258" width="32" height="54" rx="6" fill="#e2b557" ${sw()}/>${text(234, 292, '', { k: 'v', fill: '#fff', size: 19 })}${text(286, 292, '+', { size: 22 })}${text(208, 278, '−', { fill: '#fff', size: 17 })}` +
    `<circle cx="456" cy="244" r="27" fill="#fff" ${sw(3)}/>${text(456, 240, '', { k: 'i', size: 15, fill: '#c62828' })}${text(456, 256, 'A', { size: 14 })}` + text(250, 26, '', { k: 'nm', size: 19, fill: '#0d4a73' }) + `<rect data-k="gap" x="226" y="186" width="48" height="20" fill="#fff"/><rect data-k="gap2" x="326" y="86" width="48" height="20" fill="#fff"/><path data-k="pop" stroke="#ff7a1a" stroke-width="3" fill="none"/>`,
  draw(q, st, t) {
    const c = st.c || this.I(st), P = st.par; q('ser').style.display = P ? 'none' : ''; q('pr').style.display = P ? '' : 'none';
    run(q, 's', st.ph, c.i > .01); run(q, 'm1', st.ph, c.i > .01); run(q, 'm2', st.ph, c.i > .01); run(q, 'pa', st.ph * .6, c.a > .01); run(q, 'pb', st.ph * .6, c.b > .01);
    move(q('ba'), P ? 250 : 150, 78); move(q('bb'), P ? 250 : 350, (P ? 178 : 78) - (st.out ? 30 : 0)); q('bb').style.opacity = st.out ? .35 : 1;
    q('gap').style.display = P && st.out ? '' : 'none'; q('gap2').style.display = !P && st.out ? '' : 'none'; glow(q, 'a', c.a * c.a * .8); glow(q, 'b', c.b * c.b * .8); q('v').textContent = Math.round(c.V) + ' V'; q('i').textContent = c.i.toFixed(2);
    q('nm').textContent = P ? 'Parallel (पॅरलल)' : 'Series (सिरीज)'; q('pop').setAttribute('d', st.dead ? `M${P ? 236 : 136} 56l28 28m0 -28l-28 28` : '');
  },
  buttons: [['par', st => st.par ? 'सिरीज करा' : 'पॅरलल करा', st => { st.par = !st.par; st.dead = false; }], ['out', st => st.out ? 'बल्ब परत लावा' : 'एक बल्ब काढा'], ['dead', () => 'नवीन बल्ब', st => { st.dead = false; st.burn = 0; st.out = false; }]],
  read: st => st.c ? `I = ${n1(st.c.V)} V, ${st.c.i.toFixed(2)} A` : '',
  note: st => st.dead ? '<b>बल्ब उडाला!</b> 12 V च्या बल्बला जास्त व्होल्टेज मिळाले, जास्त करंट गेला आणि फिलामेंट वितळली.' : st.out ? (st.par ? 'पॅरलल: एक बल्ब काढला तरी <b>दुसरा पेटलेला</b>. म्हणूनच घराचे वायरिंग पॅरलल असते.' : 'सिरीज: एक बल्ब काढला आणि <b>सगळे बंद</b>. रस्ता एकच होता, तो तुटला.') : st.par ? 'प्रत्येक बल्बला <b>पूर्ण व्होल्टेज</b> मिळते, म्हणून तेजस्वी. एकूण करंट = दोन्ही शाखांची बेरीज.' : 'सगळीकडे <b>एकच करंट</b>. व्होल्टेज दोन बल्बमध्ये <b>वाटले जाते</b>, म्हणून प्रकाश मंद.',
  parts: [['Battery', 'बॅटरी', 'व्होल्टेज म्हणजे करंटला ढकलणारा दाब.', () => [250, 285]], ['Ammeter', 'अ‍ॅमीटर', 'करंट मोजतो. नेहमी सिरीजमध्ये जोडतात.', () => [456, 244]], ['Lamp', 'बल्ब (रेझिस्टन्स)', 'प्रत्येक बल्ब 12 Ω. करंट वाढला की जास्त तापतो व चमकतो.', st => [st.par ? 250 : 150, 66]]],
};

/* ---------- 2. staircase wiring ---------- */
SC.stair = {
  en: 'Staircase wiring', mr: 'जिन्याचे वायरिंग', vb: 500,
  init: () => ({ a: 0, b: 1, m: 0, three: false, ph: 0, u: 0, L: 0 }),
  auto(st, t) { const c = t % 16; st.three = false; st.a = c > 1.2 && c < 14 ? 1 : 0; st.b = c > 6.6 && c < 9 ? 0 : 1; st.u = c < 1.6 ? 0 : c < 6.4 ? (c - 1.6) / 4.8 : c < 9.3 ? 1 : c < 13.8 ? 1 - (c - 9.3) / 4.5 : 0; },
  step(st, dt) { st.lane = st.three && st.m ? 1 - st.a : st.a; st.on = st.lane === st.b; st.ph += dt * 70; st.L += clamp((st.on ? 1 : 0) - st.L, -dt * 6, dt * 6); if (!st.playing && st.walk) { const d = st.walk * dt * .24; st.u = clamp(st.u + d); if (st.u <= 0 || st.u >= 1) st.walk = 0; } },
  svg: p => { let d = 'M150 326V304'; for (let i = 0; i < 8; i++) d += `H${178 + i * 36}V${n1(304 - (i + 1) * 14)}`; d += 'H500V326Z'; const box = (x, y, n) => `<rect x="${x}" y="${y}" width="74" height="70" rx="8" fill="#fff" ${sw(2.5)}/>${text(x + 37, y + 88, n, { size: 14 })}`;
    return more(p) + `<rect data-k="bg" width="500" height="330"/><circle data-k="gl" cx="262" cy="172" r="210" fill="url(#${p}lt)"/><path d="${d}" fill="#c2a078" ${sw(2.5)}/>` +
      wire('n', 'M252 138H8', BLK, 5) + text(20, 132, 'N', { size: 15 }) + wire('p', 'M8 205H50', RED, 5) + text(18, 198, 'P', { fill: RED, size: 15 }) +
      wire('t0', 'M96 186H128V48H244', RED, 5) + wire('t1', 'M96 224H146V90H244', RED, 5) + `<g data-k="st"><path d="M240 48H410M240 90H410" stroke="none"/></g>` + wire('i0', 'M244 48H412', RED, 5) + wire('i1', 'M244 90H412', RED, 5) + wire('x0', 'M244 48H256L304 90H412', RED, 5) + wire('x1', 'M244 90H256L304 48H412', RED, 5) +
      `<g data-k="mid"><rect x="240" y="32" width="80" height="74" rx="8" fill="none" ${sw(2.5)}/></g>` + wire('c', 'M460 69H490V138H276', RED, 5) + `<g transform="rotate(180 264 150)">${bulb(p, 'l', 264, 144, .8)}</g>` +
      box(40, 170, 'स्विच 1 (खाली)') + box(398, 34, 'स्विच 2 (वर)') + `<path data-k="s1" stroke="#c98f2a" stroke-width="8" stroke-linecap="round"/><path data-k="s2" stroke="#c98f2a" stroke-width="8" stroke-linecap="round"/>` + [[52, 205], [96, 186], [96, 224], [412, 48], [412, 90], [460, 69]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="5.500" fill="#e2b557" ${sw(1.6)}/>`).join('') + man('man'); },
  draw(q, st) {
    q('bg').setAttribute('fill', st.L > .5 ? '#fdf8e6' : '#aebfcc'); q('gl').setAttribute('opacity', (st.L * .5).toFixed(2)); glow(q, 'l', st.L);
    for (const k of ['p', 'n', 'c']) run(q, k, st.ph, st.on); q('c').setAttribute('stroke', st.on ? RED : '#c79a9a');
    for (const i of [0, 1]) { const live = st.a === i, L = st.three && st.m; q('t' + i).setAttribute('stroke', live ? RED : '#c79a9a'); run(q, 't' + i, st.ph, live && st.on); for (const k of ['i', 'x']) { const show = (k === 'x') === !!L; q(k + i).style.display = show ? '' : 'none'; q(k + i).setAttribute('stroke', live ? RED : '#c79a9a'); run(q, k + i, st.ph, show && live && st.on); } }
    q('mid').style.display = st.three ? '' : 'none'; q('s1').setAttribute('d', `M52 205L92 ${st.a ? 222 : 188}`); q('s2').setAttribute('d', `M460 69L416 ${st.b ? 88 : 50}`);
    const u = st.u, x = 132 + u * 320, y = u < .04 ? 326 : 304 - clamp(Math.floor((x - 142) / 36) + 1, 0, 8) * 14; move(q('man'), x, u < .04 ? 324 : y); 
  },
  buttons: [['a', () => 'स्विच 1 दाबा', st => { st.a = 1 - st.a; if (st.u < .1) st.walk = 1; }], ['b', () => 'स्विच 2 दाबा', st => { st.b = 1 - st.b; if (st.u > .9) st.walk = -1; }], ['three', st => st.three ? '2 ठिकाणी करा' : '3 ठिकाणी करा', st => { st.three = !st.three; }], ['m', () => 'मधला स्विच दाबा', st => { st.three = true; st.m = 1 - st.m; }]],
  read: st => st.on ? 'दिवा चालू' : 'दिवा बंद',
  note: st => st.three ? 'मध्ये <b>इंटरमीडिएट स्विच</b>. तो दोन तारा सरळ जोडतो किंवा <b>उलटसुलट (cross)</b> करतो. म्हणून तिसऱ्या ठिकाणूनही दिवा चालू-बंद होतो.' : st.on ? 'दोन्ही स्विच <b>एकाच तारेवर</b> आहेत, म्हणून फेजचा रस्ता पूर्ण आणि दिवा चालू.' : 'दोन्ही स्विच <b>वेगवेगळ्या तारांवर</b> आहेत. रस्ता तुटला, दिवा बंद. कोणताही एक स्विच दाबा.',
  parts: [['Two way switch', 'टू-वे स्विच', '3 टर्मिनल: एक कॉमन, दोन बाहेर. बंद-चालू नाही, रस्ता बदलतो.', () => [77, 205]], ['Common terminal', 'कॉमन टर्मिनल', 'पहिल्या स्विचला फेज, दुसऱ्याला दिवा जोडतात.', () => [52, 205]], ['Strappers', 'दोन जोड तारा', 'दोन्ही स्विचना जोडणाऱ्या तारा (travellers).', () => [190, 69]], ['Neutral', 'न्यूट्रल', 'थेट दिव्याला. स्विच नेहमी फेजवर लावतात.', () => [180, 138]]],
};

/* ---------- 3. inside an MCB ---------- */
const MODE = ['नॉर्मल 10 A', 'ओव्हरलोड 25 A', 'शॉर्ट सर्किट'];
SC.mcb = {
  en: 'Inside an MCB', mr: 'MCB च्या आत', vb: 500, meter: 'करंट',
  init: () => ({ mode: 0, heat: 0, open: 0, trip: false, k: 0, ph: 0, at: 9, why: 0 }),
  auto(st, t) { const c = t % 26; if (c < .1 || (c > 13 && c < 13.1)) { st.trip = false; st.heat = 0; } st.mode = c < 3 ? 0 : c < 13 ? 1 : c < 16 ? 0 : 2; },
  step(st, dt) {
    const on = !st.trip; st.heat = clamp(st.heat + dt * (on && st.mode === 1 ? .24 : on && st.mode === 2 ? .3 : -.16)); st.k += clamp((on && st.mode === 2 ? 1 : 0) - st.k, -dt * 3, dt * 5);
    if (on && (st.heat >= 1 || st.k >= 1)) { st.trip = true; st.at = 0; st.why = st.mode; } st.at += dt; st.open += clamp((st.trip ? 1 : 0) - st.open, -dt * 4, dt * 9);
  },
  flow: st => st.trip ? 0 : [.22, .5, 1][st.mode],
  svg: p => { let coil = ''; for (let i = 0; i < 7; i++) coil += `<path d="M${98 + i * 14} 164Q${92 + i * 14} 128 ${104 + i * 14} 96" fill="none" stroke="url(#${p}cu)" stroke-width="8" stroke-linecap="round"/>`; let ch = ''; for (let i = 0; i < 7; i++) ch += `<rect x="248" y="${34 + i * 9}" width="78" height="4" fill="#8d9aa5" stroke="#44515c"/>`;
    return more(p) + `<rect x="34" y="12" width="432" height="306" rx="16" fill="#f3f0e6" ${sw(3)}/>` + wire('w1', 'M4 130H94', RED, 7) + `<rect data-k="pl" x="112" y="118" width="84" height="24" rx="4" fill="url(#${p}ir)" ${sw()}/>${coil}` + wire('w2', 'M190 164V192H232V130H244', RED, 7) + `<rect x="240" y="118" width="14" height="24" rx="3" fill="#cfd9e0" ${sw()}/>` + ch +
      `<path data-k="arc" fill="none" stroke="#6bb8ff" stroke-width="5" stroke-linejoin="round"/><path data-k="arc2" fill="none" stroke="#fff" stroke-width="2"/>` +
      wire('w3', 'M330 214Q352 236 372 220Q388 206 400 226', '#b0702c', 6) + `<g data-k="arm"><path d="M330 214L262 130" stroke="#c98f2a" stroke-width="12" stroke-linecap="round"/><path d="M330 214L262 130" stroke="#ffd98a" stroke-width="4" stroke-linecap="round"/><circle cx="262" cy="130" r="8" fill="#cfd9e0" ${sw()}/><circle cx="330" cy="214" r="8" fill="#5d6b76" ${sw()}/></g>` +
      `<circle data-k="bh" cx="404" cy="200" r="60" fill="url(#${p}ht)"/><path data-k="b1" fill="none" stroke="#d8dfe4" stroke-width="8"/><path data-k="b2" fill="none" stroke="#c0692a" stroke-width="8"/>` + wire('w4', 'M404 272H496', RED, 7) + `<path data-k="lk" fill="none" stroke="#44515c" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<g data-k="kn"><rect x="-13" y="-30" width="26" height="42" rx="6" fill="#26333d" ${sw()}/></g><circle cx="150" cy="262" r="17" fill="#cfd9e0" ${sw()}/><rect x="186" y="244" width="56" height="36" rx="5" fill="#fff" ${sw()}/>` + text(214, 268, '', { k: 'oo', size: 17 }) + text(146, 60, 'सोलेनॉइड', { size: 14 }) + text(286, 28, 'आर्क शूट', { size: 13 }) + text(420, 92, 'बायमेटल', { size: 14 }); },
  draw(q, st, t) {
    const on = !st.trip, hz = st.mode === 2 ? st.ph * 1.8 : st.ph; for (const k of ['w1', 'w2', 'w3', 'w4']) run(q, k, hz, on);
    q('pl').setAttribute('x', n1(112 + 46 * Math.max(st.k, st.why === 2 ? st.open : 0))); q('arm').setAttribute('transform', `rotate(${n1(28 * st.open)} 330 214)`);
    const b = 34 * st.heat, B = o => `M${404 + o} 272Q${n1(404 + o - b * .15)} 170 ${n1(404 + o - b)} 104`; q('b1').setAttribute('d', B(-4)); q('b2').setAttribute('d', B(4)); q('bh').setAttribute('opacity', (st.heat * .8).toFixed(2));
    q('lk').setAttribute('d', `M${n1(366 - 22 * st.open)} 118V150L340 ${n1(188 - 8 * st.open)}`);
    const a = st.trip && st.at < .9 ? 1 - st.at / .9 : 0, y = 122 - 78 * clamp(st.at / .7); let d = ''; if (a) { d = 'M252 118'; for (let i = 1; i < 7; i++) d += `L${252 + i * 10} ${n1(y + (rnd(i + Math.floor(t * 30)) - .5) * 16)}`; d += 'L318 112'; } q('arc').setAttribute('d', d); q('arc2').setAttribute('d', d); q('arc').setAttribute('opacity', n1(a)); q('arc2').setAttribute('opacity', n1(a));
    move(q('kn'), 150, 262, 38 - 100 * st.open); q('oo').textContent = on ? 'ON' : 'OFF'; q('oo').setAttribute('fill', on ? '#1f7a3d' : '#c62828');
  },
  buttons: [...[0, 1, 2].map(i => ['m' + i, () => MODE[i], st => { st.mode = i; }, st => st.mode === i]), ['r', () => 'MCB परत ON करा', st => { if (st.heat < .5) { st.trip = false; st.k = 0; } else st.hot = 1; }]],
  read: st => st.trip ? 'ट्रिप: 0 A' : ['10 A', '25 A', '600 A'][st.mode],
  note: st => st.trip ? (st.why === 2 ? '<b>लगेच ट्रिप!</b> सोलेनॉइडचा चुंबक जोरात ओढला गेला. कॉन्टॅक्ट उघडताना झालेला आर्क <b>आर्क शूटमध्ये</b> तुकडे होऊन विझतो.' : '<b>ओव्हरलोडमुळे ट्रिप.</b> बायमेटल तापून वाकले आणि लॅच सोडला. थंड झाल्यावरच परत ON होईल. आधी लोड कमी करा.') : st.mode === 1 ? 'करंट मर्यादेपेक्षा थोडा जास्त. <b>बायमेटल पट्टी तापून वाकत आहे</b>. थोड्या वेळाने ट्रिप होईल.' : st.mode === 2 ? 'फेज व न्यूट्रल थेट जुळले! करंट शेकडो अँपिअर.' : 'नॉर्मल करंट. पट्टी सरळ, कॉन्टॅक्ट बंद, वीज चालू. आता <b>ओव्हरलोड</b> व <b>शॉर्ट सर्किट</b> करून पाहा.',
  parts: [['Solenoid coil', 'सोलेनॉइड', 'शॉर्ट सर्किटमध्ये लगेच चुंबक बनून ट्रिप करतो.', () => [146, 130]], ['Bimetallic strip', 'बायमेटल पट्टी', 'दोन धातू वेगवेगळे प्रसरण पावतात, म्हणून वाकते. ओव्हरलोडसाठी.', () => [404, 180]], ['Contacts', 'कॉन्टॅक्ट', 'इथे सर्किट जोडले किंवा तुटते.', () => [254, 130]], ['Arc chute', 'आर्क शूट', 'पातळ धातूच्या पट्ट्या. आर्कचे तुकडे करून विझवतात.', () => [287, 62]], ['Knob', 'नॉब', 'ट्रिप झाल्यावर आधी पूर्ण खाली, मग वर करा.', () => [150, 250]]],
};

/* ---------- 4. earth leakage: RCCB / ELCB ---------- */
SC.rccb = {
  en: 'RCCB / ELCB working', mr: 'RCCB / ELCB कसे काम करते', vb: 500,
  init: () => ({ leak: false, trip: false, k: 0, ph: 0, open: 0 }),
  auto(st, t) { const c = t % 14; if (c < .1) { st.trip = false; st.k = 0; } st.leak = c > 4.5; },
  step(st, dt) { const on = !st.trip; st.ph += dt * 70; st.k = clamp(st.k + dt * (on && st.leak ? .55 : -.8)); if (st.k >= 1 && on) { st.trip = true; } st.open += clamp((st.trip ? 1 : 0) - st.open, -dt * 5, dt * 9); },
  svg: p => more(p) + `<rect x="60" y="28" width="250" height="270" rx="14" fill="#f3f0e6" ${sw(2.5)}/>` + `<path d="M230 62A22 82 0 0 0 230 226" fill="none" stroke="#7a8792" stroke-width="17"/>` + wire('p', 'M4 110H96M138 110H372', RED, 7) + wire('n', 'M372 178H138M96 178H4', BLK, 7) + `<path d="M230 62A22 82 0 0 1 230 226" fill="none" stroke="#9aa7b2" stroke-width="17"/><path data-k="fx" d="M230 62A22 82 0 0 1 230 226A22 82 0 0 1 230 62" fill="none" stroke="#7b4dff" stroke-width="5" stroke-dasharray="12 12"/>` +
    `<path d="M214 214L250 236M212 224L246 242M222 206L254 226" stroke="url(#${p}cu)" stroke-width="6" stroke-linecap="round"/>` + wire('s', 'M216 232V266H176', '#7b4dff', 4) + `<rect data-k="tc" x="118" y="250" width="58" height="32" rx="5" fill="#cbb6ff" ${sw()}/>` + text(147, 271, 'ट्रिप', { size: 14 }) +
    `<g data-k="k1"><path d="M96 110H138" stroke="#c98f2a" stroke-width="10" stroke-linecap="round"/></g><g data-k="k2"><path d="M96 178H138" stroke="#c98f2a" stroke-width="10" stroke-linecap="round"/></g><path d="M120 250V104" stroke="#44515c" stroke-width="3" stroke-dasharray="6 5"/>` +
    `<rect x="372" y="76" width="76" height="136" rx="12" fill="#fff" ${sw(2.5)}/><rect x="380" y="86" width="60" height="22" rx="6" fill="#dbe7ef"/><circle data-k="ld" cx="410" cy="150" r="24" fill="url(#${p}ht)"/><path d="M396 140q6 -9 13 0t13 0M396 156q6 -9 13 0t13 0" fill="none" stroke="#c9501a" stroke-width="4"/>` + text(410, 232, 'गीझर', { size: 13 }) +
    `<path d="M320 312H500" stroke="#9b7b52" stroke-width="8"/><g transform="translate(476 308) scale(-1.300 1.300)">${man('man', '#c9501a')}</g>` + wire('lk', 'M452 256L472 246V306', '#ff3d00', 4) + `<path data-k="zz" fill="none" stroke="#ff3d00" stroke-width="3"/>` +
    text(150, 88, '', { k: 'i1', size: 16, fill: RED }) + text(150, 204, '', { k: 'i2', size: 16 }) + text(186, 20, '', { k: 'df', size: 16, fill: '#6a35e0' }),
  draw(q, st, t) {
    const on = !st.trip, L = on && st.leak; run(q, 'p', st.ph, on); run(q, 'n', st.ph, on); run(q, 's', st.ph, L); run(q, 'lk', st.ph, L); q('lk').style.opacity = L ? 1 : 0;
    q('k1').setAttribute('transform', `rotate(${n1(-32 * st.open)} 96 110)`); q('k2').setAttribute('transform', `rotate(${n1(-32 * st.open)} 96 178)`); q('fx').setAttribute('opacity', L ? 1 : 0); q('fx').setAttribute('stroke-dashoffset', n1(-st.ph));
    q('tc').setAttribute('fill', L ? '#9a6bff' : '#e2dbf5'); q('ld').setAttribute('opacity', on ? .8 : 0); q('mana').setAttribute('d', st.leak ? 'M5 -44L24 -40' : 'M5 -44L10 -28'); q('zz').setAttribute('d', L ? zig(444, 246, t) + zig(466, 270, t + 3) : '');
    q('i1').textContent = on ? 'जाणारा 5.00 A' : '0 A'; q('i2').textContent = on ? `येणारा ${st.leak ? '4.96' : '5.00'} A` : '0 A'; q('df').textContent = on ? `फरक: ${st.leak ? '40' : '0'} mA` : 'ट्रिप झाले';
  },
  buttons: [['leak', st => st.leak ? 'हात काढा' : 'गळती होऊ द्या'], ['r', () => 'RCCB परत ON करा', st => { st.trip = false; st.k = 0; }]],
  read: st => st.trip ? 'OFF: माणूस वाचला' : 'ON',
  note: st => st.trip ? 'फरक 30 mA पेक्षा जास्त झाला, म्हणून RCCB ने <b>एका क्षणात वीज तोडली</b>. (चित्रात मुद्दाम हळू दाखवले आहे.)' : st.leak ? 'थोडा करंट <b>माणसातून जमिनीत</b> गेला. परत येणारा करंट कमी. कोअरमध्ये <b>फ्लक्स</b> तयार झाला आणि ट्रिप कॉइलला सिग्नल गेला.' : 'जाणारा व येणारा करंट <b>सारखाच</b>. दोघांचे चुंबकीय क्षेत्र एकमेकांना रद्द करते. कोअरमध्ये फ्लक्स शून्य.',
  parts: [['Core balance transformer', 'कोअर (CBCT)', 'फेज व न्यूट्रल दोन्ही यातून जातात.', () => [230, 70]], ['Sensing winding', 'सेन्सिंग कॉइल', 'फरक झाला की यात व्होल्टेज तयार होते.', () => [234, 224]], ['Trip coil', 'ट्रिप कॉइल', 'कॉन्टॅक्ट उघडते.', () => [147, 266]], ['Main contacts', 'कॉन्टॅक्ट', 'फेज व न्यूट्रल दोन्ही एकदम तोडतात.', () => [117, 144]]],
};

/* ---------- 5. a leaking machine with and without earth ---------- */
SC.shock = {
  en: 'Why earthing', mr: 'अर्थिंग कशासाठी?', vb: 500,
  init: () => ({ earth: false, fault: false, trip: false, k: 0, ph: 0 }),
  auto(st, t) { const c = t % 20; st.earth = c >= 10; if (c % 10 < .1) { st.trip = false; st.k = 0; } st.fault = c % 10 > 2.5; },
  step(st, dt) { st.ph += dt * (st.fault && st.earth ? 190 : 70); const f = st.fault && !st.trip; st.k = clamp(st.k + dt * (f && st.earth ? .8 : -1)); if (st.k >= 1) st.trip = true; },
  svg: p => more(p) + `<rect y="262" width="500" height="68" fill="#b08a5a"/><path d="M0 262H500" stroke="#6b4f2c" stroke-width="4"/><rect x="24" y="24" width="62" height="86" rx="8" fill="#f3f0e6" ${sw(2.5)}/>` + text(55, 44, 'MCB', { size: 14 }) + `<rect data-k="kn" x="45" width="20" height="24" rx="4" fill="#26333d"/>` + text(55, 102, '', { k: 'oo', size: 14 }) +
    wire('p', 'M86 58H226V120', RED, 6) + wire('n', 'M256 120V34H86', BLK, 6) + `<g data-k="mc"><rect x="180" y="120" width="124" height="138" rx="10" fill="#eef4f8" ${sw(3)}/><rect x="188" y="128" width="108" height="22" rx="5" fill="#cfdde7"/><circle cx="242" cy="204" r="38" fill="#9fb9ca" ${sw(3)}/><g data-k="dr"><path d="M216 204H268M242 178V230" stroke="#5d7686" stroke-width="5"/></g></g><path d="M192 262V256M292 262V256" stroke="#333" stroke-width="10"/>` +
    `<path data-k="lv" fill="none" stroke="${RED}" stroke-width="5"/><path data-k="z" fill="none" stroke="#ff3d00" stroke-width="4"/>` + wire('e', 'M184 226H140V318', GRN, 7) + `<g data-k="rod"><rect x="132" y="272" width="16" height="54" fill="url(#${p}ir)" ${sw()}/></g>` + text(98, 300, 'अर्थ', { size: 14, k: 'et' }) +
    `<g data-k="pm"><g transform="translate(372 262) scale(-1.900 1.900)">${man('man')}</g></g>` + wire('b', 'M306 180L352 176L372 190V262', '#ff3d00', 5) + `<path data-k="z2" fill="none" stroke="#ff3d00" stroke-width="4"/>` + text(446, 120, '', { k: 'mm', size: 19 }),
  draw(q, st, t) {
    const on = !st.trip, f = on && st.fault, sh = f && !st.earth; run(q, 'p', st.ph, on); run(q, 'n', st.ph, on && !(st.fault && st.earth)); run(q, 'e', st.ph, f && st.earth); run(q, 'b', st.ph, sh); q('b').style.opacity = sh ? .85 : 0;
    for (const k of ['e', 'rod', 'et']) q(k).style.opacity = st.earth ? 1 : 0; q('lv').setAttribute('d', st.fault ? 'M226 120V160L184 172' : 'M226 120V166'); q('z').setAttribute('d', f ? zig(176, 172, t) : ''); q('z2').setAttribute('d', sh ? zig(330, 150, t) + zig(384, 200, t + 4) : '');
    q('kn').setAttribute('y', on ? 52 : 68); q('oo').textContent = on ? 'ON' : 'OFF'; q('oo').setAttribute('fill', on ? '#1f7a3d' : '#c62828'); q('dr').setAttribute('transform', `rotate(${on ? n1((t * 160) % 360) : 20} 242 204)`); q('pm').setAttribute('transform', sh ? `translate(${n1(sin(t * 60) * 3)} 0)` : ''); q('mana').setAttribute('d', 'M5 -44L22 -44');
    q('mm').textContent = sh ? 'शॉक!' : st.fault && st.earth ? 'सुरक्षित' : ''; q('mm').setAttribute('fill', sh ? '#d50000' : '#1f7a3d'); q('mc').firstChild.setAttribute('fill', f && !st.earth ? '#ffd9d0' : '#eef4f8');
  },
  buttons: [['earth', st => st.earth ? 'अर्थ वायर काढा' : 'अर्थ वायर जोडा', st => { st.earth = !st.earth; st.trip = false; st.k = 0; }], ['fault', st => st.fault ? 'दोष दुरुस्त करा' : 'दोष निर्माण करा', st => { st.fault = !st.fault; st.trip = false; st.k = 0; }]],
  read: st => st.trip ? 'MCB ट्रिप' : st.fault ? 'दोष आहे' : 'नॉर्मल',
  note: st => !st.fault ? (st.earth ? 'मशीनच्या बॉडीला <b>हिरवी अर्थ वायर</b> जोडली आहे. आता दोष निर्माण करून पाहा.' : 'मशीन चालू आहे, पण <b>अर्थ वायर नाही</b>. वरून सगळे ठीक दिसते.') : st.trip ? 'खूप मोठा करंट अर्थमधून गेला, म्हणून <b>MCB लगेच ट्रिप</b> झाला. माणूस सुरक्षित.' : st.earth ? 'करंटला <b>अर्थ वायरचा सोपा रस्ता</b> मिळाला. रेझिस्टन्स फार कमी, म्हणून तो माणसातून जात नाही.' : 'फेज वायर सैल होऊन बॉडीला लागली. बॉडीला हात लावताच करंट <b>माणसातून जमिनीत</b> जातो. MCB ट्रिप होत नाही, कारण करंट कमी आहे.',
  parts: [['Earth wire', 'अर्थ वायर', 'हिरवी किंवा हिरवी-पिवळी. बॉडीला जोडतात.', () => [140, 236]], ['Earth electrode', 'अर्थ इलेक्ट्रोड', 'जमिनीत पुरलेला पाइप किंवा प्लेट.', () => [140, 300]], ['Metal body', 'धातूची बॉडी', 'सामान्यपणे यात करंट नसतो.', () => [242, 140]], ['MCB', 'MCB', 'मोठा करंट गेला की वीज तोडतो.', () => [55, 66]]],
};

/* ---------- 6. making a pipe earth ---------- */
const PIT = ['खड्डा खणा', 'पाइप उभा ठेवा', 'मीठ व कोळसा भरा', 'माती भरा', 'पाणी ओता', 'अर्थ वायर जोडा'], RES = [null, null, 22, 14, 3, 2];
SC.pit = {
  en: 'Pipe earthing', mr: 'पाइप अर्थिंग तयार करणे', vb: 500,
  init: () => ({ u: 0, to: 6 }), auto(st) { st.to = 6; if (st.u >= 6) { st.w = (st.w || 0) + 1 / 60; if (st.w > 4) { st.w = 0; st.u = 0; } } }, step(st, dt) { if (st.u < st.to) st.u = Math.min(st.to, st.u + dt * .3); },
  svg: p => more(p) + `<defs><pattern id="${p}so" width="26" height="22" patternUnits="userSpaceOnUse"><rect width="26" height="22" fill="#b98d5b"/><circle cx="6" cy="6" r="2.500" fill="#94693b"/><circle cx="18" cy="15" r="3" fill="#a3784a"/><circle cx="21" cy="5" r="1.500" fill="#7f5a31"/></pattern><clipPath id="${p}cp"><path d="M176 70H324V300H176Z"/></clipPath></defs>` +
    `<rect width="500" height="70" fill="#e6f3fb"/><rect y="70" width="500" height="260" fill="url(#${p}so)"/><path d="M0 70H500" stroke="#5c8a3a" stroke-width="7"/><path data-k="hole" fill="#4a3421"/><g clip-path="url(#${p}cp)" data-k="fill"></g><path data-k="heap" fill="url(#${p}so)" stroke="#7f5a31" stroke-width="2"/>` +
    `<g data-k="pipe"><rect x="238" y="0" width="24" height="248" fill="url(#${p}ir)" ${sw()}/>${[0, 1, 2, 3, 4, 5, 6].map(i => `<circle cx="${i % 2 ? 245 : 255}" cy="${66 + i * 26}" r="3.500" fill="#222"/>`).join('')}<path d="M238 248L250 262L262 248Z" fill="#7c8994" ${sw()}/></g>` +
    `<g data-k="wet" fill="#2f97e0"></g><g data-k="fun"><path d="M228 6H272L256 28V40H244V28Z" fill="#dfe8ee" ${sw()}/><path data-k="wat" stroke="#2f97e0" stroke-width="6" stroke-dasharray="10 6" fill="none"/></g>` +
    `<g data-k="top"><rect x="196" y="36" width="108" height="36" fill="#c9ced2" ${sw()}/><rect x="190" y="28" width="120" height="10" rx="3" fill="#7d8a95" ${sw()}/></g><g data-k="wire"><path d="M262 62H420V8" fill="none" stroke="${GRN}" stroke-width="7"/><circle cx="262" cy="62" r="7" fill="#e2b557" ${sw()}/></g>` +
    `<g data-k="spade"><path d="M0 -92V-20" stroke="#8a5a26" stroke-width="7"/><path d="M-13 -22H13V4Q0 20 -13 4Z" fill="#8d9aa5" ${sw()}/></g><g data-k="dim"><path d="M348 72V322M340 72H356M340 322H356" stroke="#fff" stroke-width="3"/></g>` + text(412, 200, '', { k: 'dt', fill: '#fff', size: 17 }) + `<rect x="8" y="238" width="152" height="80" rx="10" fill="#fff" stroke="#0d4a73" stroke-width="2"/>` + text(84, 262, 'अर्थ रेझिस्टन्स', { size: 14, fill: '#526676' }) + text(84, 300, '', { k: 'r', size: 30, fill: '#c62828' }),
  draw(q, st, t) {
    const u = st.u, S = i => clamp(u - i), e = x => x * x * (3 - 2 * x); const dg = 230 * e(S(0)); q('hole').setAttribute('d', `M176 70H324V${n1(70 + dg)}H176Z`);
    const sh = 46 * e(S(0)) * (1 - e(S(3)) * .8); q('heap').setAttribute('d', sh > 2 ? `M20 70Q56 ${n1(70 - sh * 1.5)} 100 ${n1(70 - sh)}Q140 ${n1(70 - sh * .7)} 160 70Z` : '');
    move(q('pipe'), 0, lerp(-240, 40, e(S(1)))); q('pipe').style.opacity = u > 1 ? 1 : 0;
    /* Alternate layers of salt and charcoal, then soil on top. */
    let f = ''; const n = 7, hh = 22, k = S(2) * n; for (let i = 0; i < n; i++) { const a = clamp(k - i); if (!a) break; const y = 300 - i * hh; f += `<rect x="176" y="${n1(y - hh * a)}" width="148" height="${n1(hh * a + .5)}" fill="${i % 2 ? '#f4f6f7' : '#2a2a2c'}"/>`; if (a < 1) for (let j = 0; j < 8; j++) f += `<circle cx="${184 + j * 18}" cy="${n1(80 + ((t * 170 + j * 43) % (y - 80)))}" r="4" fill="${i % 2 ? '#fff' : '#2a2a2c'}"/>`; } const so = 76 * S(3); f += `<rect x="176" y="${n1(146 - so)}" width="148" height="${n1(so)}" fill="#a87c4c"/>`; q('fill').innerHTML = f;
    const w = S(4); q('fun').style.opacity = u > 4 && u < 5 ? 1 : 0; q('wat').setAttribute('d', `M250 ${n1(-6)}V36`); q('wat').setAttribute('stroke-dashoffset', n1(-t * 60)); let wt = ''; if (u > 4) for (let i = 0; i < 7; i++) { const a = clamp(w * 9 - i); wt += `<ellipse cx="250" cy="${108 + i * 26}" rx="${n1(16 + 64 * a)}" ry="${n1(15 * a)}" opacity=".3"/>`; } q('wet').innerHTML = wt;
    q('top').style.opacity = u > 5 ? S(5).toFixed(2) : 0; q('wire').style.opacity = u > 5.3 ? 1 : 0; move(q('spade'), 200 + 90 * Math.abs(sin(t * 2)), 66 + dg - 12 * Math.abs(sin(t * 5))); q('spade').style.opacity = u < 1 ? 1 : 0;
    q('dim').style.opacity = u > 1.9 ? 1 : 0; q('dt').textContent = u > 1.9 ? 'पाइप 2.5 m' : ''; const i = Math.min(5, Math.floor(u)), r = RES[i], b = RES[Math.min(5, i + 1)]; q('r').textContent = u < 2.05 ? '—' : Math.round(lerp(r, b, u >= 6 ? 1 : u - i)) + ' Ω';
  },
  buttons: [['n', () => 'पुढची पायरी', st => { if (st.u >= 6) st.u = 0; st.to = Math.min(6, Math.floor(st.u + 1e-6) + 1); }], ['z', () => 'पहिल्यापासून', st => { st.u = 0; st.to = 6; }]],
  read: st => st.u >= 6 ? 'तयार' : `${Math.floor(st.u) + 1}. ${PIT[Math.floor(st.u)]}`,
  note: st => ['ओलसर जागी, इमारतीपासून सुमारे <b>1.5 m लांब</b> खड्डा खणा.', '<b>GI पाइप</b> (38 mm व्यास, 2.5 m लांब) उभा ठेवा. पाण्यासाठी त्याला <b>छिद्रे</b> असतात.', 'पाइपभोवती <b>कोळसा व मीठ</b> यांचे एकावर एक थर. कोळसा ओलावा धरतो, मीठ रेझिस्टन्स कमी करते.', 'वर माती घट्ट भरा.', '<b>पाणी ओता</b> आणि रेझिस्टन्स पाहा: ओलावा वाढला की रेझिस्टन्स पटकन कमी होतो. उन्हाळ्यात नियमित पाणी द्या.', 'क्लॅम्पने <b>अर्थ वायर</b> घट्ट जोडा व वर चेंबर बांधा.', 'अर्थिंग तयार. <b>अर्थ टेस्टर</b>ने मोजा. रेझिस्टन्स जितका कमी तितके चांगले. (आकडे उदाहरणासाठी आहेत.)'][Math.floor(st.u)],
  parts: [['GI pipe', 'GI पाइप', 'इलेक्ट्रोड. लांबी वाढली की रेझिस्टन्स कमी होतो.', () => [250, 160]], ['Charcoal and salt', 'कोळसा व मीठ', 'ओलावा टिकवतात व माती जास्त सुवाहक करतात.', () => [200, 220]], ['Funnel', 'फनेल', 'पाणी घालण्यासाठी.', () => [250, 26]], ['Earth wire', 'अर्थ वायर', 'मुख्य बोर्डाकडे जाते.', () => [380, 62]]],
};

/* ---------- 7. transformer ---------- */
const N2 = st => Math.round((50 + 950 * st.o) / 50) * 50;
SC.trafo = {
  en: 'Transformer', mr: 'ट्रान्सफॉर्मर', vb: 500, slider: ['50 turns', '1000 turns'], slideName: 'सेकंडरीचे turns', marks: [['50', 0], ['500', .4737], ['1000', 1]],
  init: () => ({ o: 0, goal: 0, dc: false, w: 0, heat: 0 }), auto(st, t) { const c = t % 24; st.dc = c > 18; st.goal = c < 6 ? 0 : c < 12 ? .4737 : 1; },
  step(st, dt) { st.w += dt * 3.2; st.heat = clamp(st.heat + dt * (st.dc ? .25 : -.5)); st.s = st.dc ? 1 : sin(st.w); },
  svg: p => { let c1 = ''; for (let i = 0; i < 10; i++) c1 += `<rect x="102" y="${92 + i * 15}" width="68" height="10" rx="5" fill="url(#${p}cu)" ${sw(1.4)}/>`; let fl = ''; return more(p) + `<circle data-k="hh" cx="136" cy="168" r="100" fill="url(#${p}ht)"/><path fill-rule="evenodd" d="M112 46H372V288H112ZM160 92V242H324V92Z" fill="url(#${p}ir)" ${sw(3)}/><path d="M118 52H366M122 58H362M118 282H366M122 276H362" stroke="#5d6b76" stroke-width="1.500"/>` +
    `<path data-k="fx" d="M136 268V70H348V268Z" fill="none" stroke="#7b4dff" stroke-width="7" stroke-dasharray="18 14" stroke-linecap="round"/>` + `<path d="M102 97H60V140M102 232H60V196" fill="none" stroke="${RED}" stroke-width="5"/><circle cx="60" cy="168" r="29" fill="#fff" ${sw(3)}/><path data-k="sig" fill="none" stroke="${RED}" stroke-width="3.500"/>` + text(48, 74, '', { k: 'v1', size: 18, fill: RED }) + c1 + `<g data-k="c2"></g><path data-k="w2" fill="none" stroke="#0d6fb8" stroke-width="5"/>${bulb(p, 'l', 458, 172, .95)}` + text(446, 74, '', { k: 'v2', size: 21, fill: '#0d6fb8' }) + text(136, 316, 'N₁ = 500', { size: 16 }) + text(348, 316, '', { k: 'n2', size: 16 }); },
  draw(q, st) {
    const n = N2(st), v = st.dc ? 0 : 240 * n / 500, m = Math.max(1, Math.round(n / 50)), g = Math.min(26, 142 / Math.max(1, m - 1)), h = Math.min(10, g * .72); let c = ''; for (let i = 0; i < m; i++) c += `<rect x="314" y="${n1(97 + (m === 1 ? 70 : i * g + (142 - (m - 1) * g) / 2) - h / 2)}" width="68" height="${n1(h)}" rx="${n1(h / 2)}" fill="#e79a55" stroke="${INK}" stroke-width="1.300"/>`; q('c2').innerHTML = c;
    q('w2').setAttribute('d', 'M382 120H434Q447 120 447 150V206M382 216H420V232H469V206'); q('sig').setAttribute('d', st.dc ? 'M42 160H78M42 174H50M56 174H64M70 174H78' : 'M40 168Q50 146 60 168T80 168');
    const f = st.s || 0; q('fx').setAttribute('stroke-width', n1(2 + 8 * Math.abs(f))); q('fx').setAttribute('opacity', (.15 + .85 * Math.abs(f)).toFixed(2)); q('fx').setAttribute('stroke-dashoffset', st.dc ? 0 : n1(34 * cos(st.w))); q('hh').setAttribute('opacity', (st.heat * .9).toFixed(2));
    glow(q, 'l', clamp(Math.pow(v / 240, 1.2) * (.75 + .25 * f * f))); q('v1').textContent = st.dc ? '240 V DC' : '240 V AC'; q('v1').setAttribute('x', 58); q('v2').textContent = Math.round(v) + ' V'; q('n2').textContent = 'N₂ = ' + n;
  },
  buttons: [['dc', st => st.dc ? 'AC सप्लाय द्या' : 'DC सप्लाय देऊन पाहा']],
  read: st => st.dc ? 'DC: आउटपुट 0' : N2(st) < 500 ? 'Step down' : N2(st) > 500 ? 'Step up' : '1 : 1 (isolation)',
  note: st => st.dc ? 'DC मध्ये फ्लक्स <b>बदलत नाही</b>, म्हणून सेकंडरीत व्होल्टेज तयार होत नाही. उलट प्रायमरी <b>तापून जळते</b>. DC कधीही देऊ नका!' : N2(st) < 500 ? 'सेकंडरीचे turns <b>कमी</b>, म्हणून व्होल्टेज <b>कमी</b>. हा <b>step-down</b> ट्रान्सफॉर्मर.' : N2(st) > 500 ? 'सेकंडरीचे turns <b>जास्त</b>, म्हणून व्होल्टेज <b>जास्त</b>. हा <b>step-up</b> ट्रान्सफॉर्मर.' : 'दोन्हीकडे सारखे turns, सारखे व्होल्टेज. फक्त विद्युत जोड तोडतो (isolation).',
  parts: [['Primary winding', 'प्रायमरी', 'सप्लायला जोडलेली कॉइल.', () => [136, 168]], ['Secondary winding', 'सेकंडरी', 'लोडला जोडलेली कॉइल. प्रायमरीशी तारेने जोडलेली नाही!', () => [348, 168]], ['Laminated core', 'लॅमिनेटेड कोअर', 'सिलिकॉन स्टीलच्या पातळ पट्ट्या. Eddy current loss कमी होतो.', () => [240, 268]], ['Magnetic flux', 'चुंबकीय फ्लक्स', 'जांभळ्या रेषा. दोन्ही कॉइलना जोडणारा दुवा.', () => [240, 70]]],
};

/* ---------- 8. DC motor ---------- */
SC.dcmotor = {
  en: 'DC motor', mr: 'DC मोटर कशी फिरते', vb: 500,
  init: () => ({ a: .3, w: 0, pol: 1, fld: 1, com: true, ph: 0 }),
  auto(st, t) { const c = t % 24; st.pol = c < 9 ? 1 : c < 17 ? -1 : 1; st.com = c < 17; st.fld = 1; },
  step(st, dt) { const s = st.com ? Math.abs(cos(st.a)) + .15 : cos(st.a), T = 9 * st.pol * st.fld * s; st.w += (T - st.w * 1.5) * dt; st.a += st.w * dt; st.ph += dt * 60; },
  svg: p => { let f = ''; for (const y of [84, 116, 148, 180, 212]) f += `<path d="M112 ${y}H388"/>`; return more(p) + `<path d="M8 52H96Q142 150 96 248H8Z" fill="#d8453b" ${sw(3)}/><path d="M492 52H404Q358 150 404 248H492Z" fill="#3b76d8" ${sw(3)}/>` + text(48, 162, 'N', { k: 'pn', fill: '#fff', size: 40 }) + text(452, 162, 'S', { k: 'ps', fill: '#fff', size: 40 }) + `<g data-k="fl" stroke="#8a97a3" stroke-width="2" stroke-dasharray="10 8" fill="none">${f}</g>` +
    `<circle cx="250" cy="148" r="86" fill="#dbe3e9" opacity=".75" stroke="#8a97a3" stroke-width="2"/><g data-k="rot"><rect x="-84" y="-9" width="168" height="18" rx="6" fill="url(#${p}ir)" ${sw()}/><g data-k="cm"><path d="M-24 -4A24 24 0 0 1 24 -4L9 -4A9 9 0 0 0 -9 -4Z" fill="#e0913f" ${sw()}/><path d="M-24 4A24 24 0 0 0 24 4L9 4A9 9 0 0 1 -9 4Z" fill="#e0913f" ${sw()}/></g><circle data-k="ring" r="24" fill="none" stroke="#e0913f" stroke-width="13"/><circle r="8" fill="#5d6b76" ${sw()}/></g>` +
    `<circle data-k="c1" r="17" ${sw(2.5)}/><circle data-k="c2" r="17" ${sw(2.5)}/><path data-k="m1" stroke="#fff" stroke-width="4" stroke-linecap="round"/><path data-k="m2" stroke="#fff" stroke-width="4" stroke-linecap="round"/><g data-k="f1" stroke="#0a8f3c" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round"><path/></g><g data-k="f2" stroke="#0a8f3c" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round"><path/></g>` +
    `<rect x="242" y="176" width="16" height="30" fill="#33373b" ${sw()}/><rect x="242" y="90" width="16" height="30" fill="#33373b" ${sw()}/>` + wire('wa', 'M250 206V286H212', RED, 5) + wire('wb', 'M288 286H312V262H338V26H250V90', BLK, 5) + `<rect x="196" y="268" width="104" height="38" rx="6" fill="#2f3d49" ${sw()}/>` + text(214, 294, '', { k: 'b1', fill: '#fff', size: 20 }) + text(284, 294, '', { k: 'b2', fill: '#fff', size: 20 }) + text(250, 292, 'DC', { fill: '#ffe14d', size: 15 }); },
  draw(q, st, t) {
    const a = st.a, x = 84 * cos(a), y = -84 * sin(a), X = 250, Y = 148; q('rot').setAttribute('transform', `translate(${X} ${Y}) rotate(${n1(-a * 180 / PI % 360)})`); q('cm').style.display = st.com ? '' : 'none'; q('ring').style.display = st.com ? 'none' : '';
    /* Current direction: with a commutator the side near N always carries it the same way. */
    const s1 = st.com ? (cos(a) >= 0 ? 1 : -1) * st.pol : st.pol; [[1, x, y, s1], [2, -x, -y, -s1]].forEach(([i, dx, dy, s]) => { const cx = X + dx, cy = Y + dy; q('c' + i).setAttribute('cx', n1(cx)); q('c' + i).setAttribute('cy', n1(cy)); q('c' + i).setAttribute('fill', s < 0 ? '#c62828' : '#1f5fae'); q('m' + i).setAttribute('d', s < 0 ? `M${n1(cx - 7)} ${n1(cy - 7)}l14 14m0 -14l-14 14` : `M${n1(cx - 2)} ${n1(cy)}h4`); const u = s * st.fld, L = 40; q('f' + i).firstChild.setAttribute('d', `M${n1(cx)} ${n1(cy - 22 * u)}v${-L * u}m-9 ${11 * u}l9 ${-11 * u}l9 ${11 * u}`); });
    run(q, 'wa', -st.ph * st.pol, true); run(q, 'wb', -st.ph * st.pol, true); q('b1').textContent = st.pol > 0 ? '+' : '−'; q('b2').textContent = st.pol > 0 ? '−' : '+'; q('pn').textContent = st.fld > 0 ? 'N' : 'S'; q('ps').textContent = st.fld > 0 ? 'S' : 'N'; q('fl').setAttribute('stroke-dashoffset', n1(-t * 30 * st.fld));
  },
  buttons: [['pol', () => 'सप्लाय उलट करा', st => { st.pol = -st.pol; }], ['fld', () => 'N-S उलट करा', st => { st.fld = -st.fld; }], ['com', st => st.com ? 'कम्युटेटर काढून पाहा' : 'कम्युटेटर लावा', st => { st.com = !st.com; }]],
  read: st => Math.abs(st.w) < 1.2 && !st.com ? 'डोलते, फिरत नाही' : st.w > 0 ? 'डावीकडे फिरते ↺' : 'उजवीकडे फिरते ↻',
  note: st => !st.com ? 'कम्युटेटर नसेल तर अर्ध्या फेरीनंतर बल <b>उलट दिशेने</b> लागते. आर्मेचर फक्त डोलते आणि थांबते.' : st.pol * st.fld < 0 ? '<b>एकच गोष्ट</b> उलट केली (सप्लाय किंवा फील्ड), म्हणून मोटर <b>उलट फिरते</b>. दोन्ही उलट केल्या तर दिशा बदलत नाही.' : 'चुंबकीय क्षेत्रातील तारेत करंट गेला की तिला <b>बल</b> मिळते (हिरवे बाण). दिशा: <b>फ्लेमिंगचा डावा हात</b>. कम्युटेटर दर अर्ध्या फेरीला करंट उलटवतो.',
  parts: [['Field poles', 'फील्ड पोल', 'N व S. चुंबकीय क्षेत्र देतात.', () => [70, 150]], ['Armature conductor', 'आर्मेचर वायर', '✕ म्हणजे करंट आत जातो, ● म्हणजे बाहेर येतो.', st => [250 + 84 * cos(st.a), 148 - 84 * sin(st.a)]], ['Commutator', 'कम्युटेटर', 'हार्ड-ड्रॉन कॉपरचे तुकडे. करंटची दिशा बदलतो.', () => [250, 148]], ['Carbon brush', 'कार्बन ब्रश', 'फिरत्या कम्युटेटरला करंट देतो. झिजला की बदला.', () => [250, 192]]],
};

/* ---------- 9. three phase induction motor ---------- */
const PH = ['#d32f2f', '#f2b705', '#1e6fd0'], PN = ['R', 'Y', 'B'];
SC.imotor = {
  en: '3 phase induction motor', mr: '3-फेज इंडक्शन मोटर', vb: 520, slider: ['लोड नाही', 'पूर्ण लोड'], slideName: 'लोड', marks: [['लोड नाही', 0], ['अर्धा', .5], ['पूर्ण', 1]],
  init: () => ({ o: 0, goal: 0, th: 0, r: 0, v: 0, rev: false, one: false }), auto(st, t) { const c = t % 24; st.goal = c < 6 ? 0 : c < 13 ? 1 : 0; st.rev = c > 15; st.one = false; },
  step(st, dt) { const d = st.rev ? -1 : 1, s = .015 + .045 * st.o, w = 2.2; st.wt = (st.wt || 0) + dt * w; st.th = d * st.wt; const run = st.one ? (Math.abs(st.v) > .6 ? .8 : 0) : 1; const goal = d * run * (1 - s * 3.5); st.v += clamp(goal - st.v, -dt * .9, dt * .9); st.r += st.v * w * dt; st.s = s; },
  svg: p => { let c = ''; for (let i = 0; i < 6; i++) { const a = i * 60; c += `<g transform="rotate(${a})"><path d="M-24 -128H24L18 -88H-18Z" fill="#aeb9c2" ${sw(1.6)}/><rect data-k="k${i}" x="-26" y="-116" width="52" height="19" rx="6" ${sw(1.6)}/></g>`; } let b = ''; for (let i = 0; i < 12; i++) b += `<circle cx="${n1(62 * cos(i * PI / 6))}" cy="${n1(62 * sin(i * PI / 6))}" r="7" fill="#e0913f" ${sw(1.4)}/>`; const wv = PH.map((x, j) => { let d = ''; for (let i = 0; i <= 60; i++) d += `${i ? 'L' : 'M'}${342 + i * 2.7} ${n1(70 - 34 * cos(i / 60 * 4 * PI - j * 2.094))}`; return `<path d="${d}" fill="none" stroke="${x}" stroke-width="3"/>`; }).join('');
    return more(p) + `<g transform="translate(164 165)"><circle r="152" fill="#4f8398" ${sw(3)}/><circle r="134" fill="#dbe3e9" ${sw()}/>${c}<circle r="82" fill="#f5f8fa" ${sw(1.5)}/><g data-k="rot"><circle r="74" fill="url(#${p}ir)" ${sw(2)}/>${b}<circle r="46" fill="#b9c4cd" ${sw(1.4)}/><circle r="15" fill="#5d6b76" ${sw()}/><rect x="-4" y="-22" width="8" height="12" fill="#5d6b76"/><circle cy="-34" r="7" fill="#c62828"/></g><g data-k="fld"><path d="M0 84V-84M-16 -64L0 -88L16 -64" fill="none" stroke="#7b4dff" stroke-width="11" stroke-linecap="round" stroke-linejoin="round" opacity=".85"/></g></g>` +
      `<rect x="334" y="22" width="178" height="96" rx="8" fill="#fff" stroke="#9fb0bd" stroke-width="2"/>${wv}<path data-k="cur" stroke="${INK}" stroke-width="2.500"/>` + text(424, 152, 'फील्डचा वेग Ns', { size: 14, fill: '#6a35e0' }) + text(424, 178, '3000 rpm', { size: 21, fill: '#6a35e0' }) + text(424, 210, 'रोटरचा वेग N', { size: 14 }) + text(424, 238, '', { k: 'n', size: 24, fill: '#c62828' }) + text(424, 270, '', { k: 'sl', size: 17 }) + text(424, 304, '', { k: 'pp', size: 16 }); },
  draw(q, st) {
    const wt = st.wt || 0; for (let i = 0; i < 6; i++) { let ph = [0, 2, 1][i % 3]; if (st.rev && ph) ph = 3 - ph; /* half a turn from a coil sits its own return side */ const cur = st.one && ph === 2 ? 0 : cos(wt - (i % 3) * (st.rev ? -1 : 1) * PI / 3); q('k' + i).setAttribute('fill', PH[ph]); q('k' + i).setAttribute('opacity', (st.one && ph === 2 ? .12 : .25 + .75 * Math.abs(cur)).toFixed(2)); }
    q('fld').setAttribute('transform', st.one ? `rotate(0) scale(1 ${n1(Math.abs(cos(wt)) * (cos(wt) < 0 ? -1 : 1) || .1)})` : `rotate(${n1(st.th * 180 / PI % 360)})`); q('rot').setAttribute('transform', `rotate(${n1(st.r * 180 / PI % 360)})`);
    const x = 342 + (wt % (4 * PI)) / (4 * PI) * 162; q('cur').setAttribute('d', `M${n1(x)} 28V112`); const n = Math.round(3000 * clamp(Math.abs(st.v) + (st.s || 0) * 2.5) * 1); const N = st.one ? (Math.abs(st.v) < .1 ? 0 : 2200) : Math.abs(st.v) > .7 ? Math.round(3000 * (1 - st.s)) : Math.min(n, 2800); q('n').textContent = N + ' rpm'; q('sl').textContent = `स्लिप ${n1((3000 - N) / 30)} %`; q('pp').textContent = st.one ? 'एक फेज गेली!' : st.rev ? 'R · B · Y' : 'R · Y · B';
  },
  buttons: [['rev', () => 'दोन फेज अदलाबदल करा', st => { st.rev = !st.rev; }], ['one', st => st.one ? 'फेज परत जोडा' : 'एक फेज तोडा'], ['v', () => 'मोटर थांबवा', st => { st.v = 0; }]],
  read: st => st.rev ? 'उलट दिशा' : 'सरळ दिशा',
  note: st => st.one ? (Math.abs(st.v) < .1 ? '<b>Single phasing:</b> मोटर गुणगुणते पण फिरत नाही, आणि वाइंडिंग जळते. लगेच बंद करा!' : '<b>Single phasing:</b> फिरती मोटर कमी वेगाने कशीबशी चालते, पण करंट वाढून <b>जळते</b>. आता "मोटर थांबवा" दाबा.') : st.rev ? 'कोणत्याही <b>दोन फेज बदलल्या</b> की फील्ड उलट फिरते आणि मोटरची <b>दिशा बदलते</b>.' : st.o > .3 ? 'लोड वाढला, रोटर थोडा <b>मागे पडला</b>. स्लिप वाढली, रोटर करंट वाढला आणि <b>टॉर्क वाढला</b>. (चित्रात फरक मोठा दाखवला आहे.)' : 'तीन फेजमुळे <b>चुंबकीय क्षेत्र (जांभळा बाण) आपोआप फिरते</b>. रोटर त्याच्या मागे धावतो, पण कधीच बरोबरीला येत नाही. हाच फरक म्हणजे <b>स्लिप</b>.',
  parts: [['Stator winding', 'स्टेटर वाइंडिंग', 'तीन फेजच्या कॉइल, एकमेकांपासून 120° वर.', () => [164, 58]], ['Rotating magnetic field', 'फिरते चुंबकीय क्षेत्र', 'वेग Ns = 120 f ÷ P. 50 Hz, 2 पोल: 3000 rpm. 4 पोल: 1500 rpm.', st => [164 + 80 * sin(st.th), 165 - 80 * cos(st.th)]], ['Squirrel cage rotor', 'स्क्विरल केज रोटर', 'तांब्याचे किंवा अ‍ॅल्युमिनियमचे बार, टोकांना रिंगने जोडलेले. बाहेरून वीज देत नाहीत.', () => [220, 165]], ['Air gap', 'एअर गॅप', 'स्टेटर व रोटरमधील बारीक फट.', () => [164, 87]]],
};
})();
