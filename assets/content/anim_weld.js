/* Moving drawings for welding and gas cutting. The engine is anim.js; load it first. */
(() => {
const { SC, h: { INK, clamp, lerp, n1, text, move } } = KAnim;
const sin = Math.sin, cos = Math.cos, RAD = Math.PI / 180;
/* Steady "random" numbers, so sparks flicker but a saved bead does not change. */
const rnd = i => { const x = sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const more = p => `<defs>
<linearGradient id="${p}pl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a9b6c0"/><stop offset="1" stop-color="#76848f"/></linearGradient>
<linearGradient id="${p}wm" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#eef4f8"/><stop offset="1" stop-color="#b4c1cb"/></linearGradient>
<radialGradient id="${p}ar"><stop offset="0" stop-color="#fff"/><stop offset=".3" stop-color="#dff1ff" stop-opacity=".95"/><stop offset=".6" stop-color="#8fd0ff" stop-opacity=".5"/><stop offset="1" stop-color="#8fd0ff" stop-opacity="0"/></radialGradient>
<radialGradient id="${p}ht"><stop offset="0" stop-color="#fff6b0"/><stop offset=".35" stop-color="#ffb020"/><stop offset=".7" stop-color="#e8401a" stop-opacity=".75"/><stop offset="1" stop-color="#b31b0c" stop-opacity="0"/></radialGradient>
<linearGradient id="${p}tr" data-k="trail" gradientUnits="userSpaceOnUse" x1="0" x2="150" y1="0" y2="0"><stop offset="0" stop-color="#a31608" stop-opacity="0"/><stop offset=".45" stop-color="#d93412" stop-opacity=".75"/><stop offset=".8" stop-color="#ff9a1f"/><stop offset="1" stop-color="#fff3a3"/></linearGradient>
<linearGradient id="${p}hd" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#1e2a34"/><stop offset=".5" stop-color="#5d6d7a"/><stop offset="1" stop-color="#1b252d"/></linearGradient>
</defs>`;
const sw = (w = 2) => `stroke="${INK}" stroke-width="${w}"`;
const sparks = (x, y, t, n, size, up = 1) => { let d = ''; for (let i = 0; i < n; i++) { const c = t * (1.6 + rnd(i)) + rnd(i + 40), k = c % 1, s = Math.floor(c) * 13 + i, a = (rnd(s) - .5) * 2.6, r = size * (.4 + rnd(s + 7)) * k; const px = x + sin(a) * r, py = y - up * cos(a) * r + (up > 0 ? 34 * k * k : 0); d += `M${n1(px)} ${n1(py)}l${n1(sin(a) * 6)} ${n1(-up * cos(a) * 5)}`; } return d; };
const btnNext = (k, names, title) => [k, st => `${title}: ${names[st[k]]}`, st => { st[k] = (st[k] + 1) % names.length; }];

/* ---------- 1. the welding circuit ---------- */
const POL = ['DCEN (सरळ)', 'DCEP (उलट)', 'AC'];
SC.circuit = {
  en: 'SMAW circuit', mr: 'वेल्डिंग सर्किट', vb: 520,
  init: () => ({ arc: true, clamp: true, pol: 0, ph: 0, h: .5 }),
  auto: (st, t) => { const c = t % 18; st.pol = c < 6 ? 0 : c < 12 ? 1 : 2; st.clamp = true; st.arc = c % 6 > 1.2; },
  step(st, dt) {
    st.on = st.arc && st.clamp; const dir = st.pol === 2 ? Math.sign(sin((st.tt = (st.tt || 0) + dt) * 6)) : st.pol ? -1 : 1;
    if (st.on) st.ph -= dir * dt * 90; st.h += clamp((st.pol === 2 ? .5 : st.pol ? .33 : .67) - st.h, -dt * .5, dt * .5);
  },
  svg: p => more(p) + `<rect x="16" y="92" width="128" height="172" rx="10" fill="#f2b233" ${sw(2.5)}/><rect x="28" y="106" width="104" height="58" rx="5" fill="#1d2b36"/>` + text(80, 130, 'वेल्डिंग मशीन', { fill: '#fff', size: 13 }) + text(80, 152, '', { k: 'amp', fill: '#7dffb0', size: 17 }) +
    `<path d="M34 186H126M34 194H126M34 202H126" stroke="#8a5f10" stroke-width="3"/><circle cx="50" cy="236" r="13" fill="#444" ${sw()}/><circle cx="112" cy="236" r="13" fill="#444" ${sw()}/>` + text(50, 242, '', { k: 'pa', fill: '#fff', size: 20 }) + text(112, 242, '', { k: 'pb', fill: '#fff', size: 20 }) +
    `<rect x="26" y="264" width="20" height="14" rx="6" fill="#333"/><rect x="112" y="264" width="20" height="14" rx="6" fill="#333"/>` +
    `<path d="M112 236V300H232Q250 300 250 282V256" fill="none" stroke="#1f2a33" stroke-width="10"/><path d="M50 236V284Q50 290 44 290H14Q7 290 7 282V62Q7 40 30 40H290Q344 40 372 70" fill="none" stroke="#1f2a33" stroke-width="10"/>` +
    `<g data-k="e" fill="none" stroke="#ffd640" stroke-width="4" stroke-linecap="round" stroke-dasharray="1 17"><path d="M50 236V284Q50 290 44 290H14Q7 290 7 282V62Q7 40 30 40H290Q344 40 372 70L392 104L356 210"/><path d="M356 224H250V282Q250 300 232 300H112V236"/></g>` +
    `<rect x="200" y="226" width="300" height="24" fill="url(#${p}pl)" ${sw(2.5)}/><circle data-k="hj" cx="352" cy="230" r="34" fill="url(#${p}ht)"/><path d="M300 226Q326 212 350 226Z" fill="url(#${p}wm)" ${sw()}/>` +
    `<g data-k="cl"><path d="M236 214H268V262H236" fill="none" stroke="#b3231b" stroke-width="9" stroke-linejoin="round"/><path d="M228 208L250 218M228 268L250 258" stroke="#b3231b" stroke-width="7" stroke-linecap="round"/></g>` +
    `<g transform="translate(354 214) rotate(17)"><circle data-k="he" cy="-16" r="26" fill="url(#${p}ht)"/><rect x="-5" y="-108" width="10" height="98" fill="#c98f5a" ${sw(1.6)}/><rect x="-2" y="-122" width="4" height="116" fill="#dfe6eb" ${sw(1)}/><rect x="-10" y="-150" width="20" height="40" rx="5" fill="url(#${p}hd)" ${sw()}/></g>` +
    `<circle data-k="arc" cx="352" cy="219" r="26" fill="url(#${p}ar)"/><path data-k="sp" stroke="#ff9d1c" stroke-width="2.500" stroke-linecap="round"/>` +
    text(450, 128, 'इलेक्ट्रोड', { size: 13 }) + text(450, 150, '', { k: 'te', size: 19, fill: '#c62828' }) + text(450, 178, 'जॉब', { size: 13 }) + text(450, 200, '', { k: 'tj', size: 19, fill: '#c62828' }) + text(450, 104, 'उष्णता', { size: 15, fill: '#526676' }),
  draw(q, st, t) {
    q('amp').textContent = st.on ? '120 A' : '0 A'; q('pa').textContent = st.pol === 2 ? '~' : st.pol ? '+' : '−'; q('pb').textContent = st.pol === 2 ? '~' : st.pol ? '−' : '+';
    q('e').setAttribute('stroke-dashoffset', n1(st.ph)); q('e').style.opacity = st.on ? 1 : .15;
    move(q('cl'), 0, st.clamp ? 0 : 56); const f = st.on ? .8 + .2 * rnd(Math.floor(t * 24)) : 0;
    q('arc').setAttribute('opacity', f); q('sp').setAttribute('d', st.on ? sparks(352, 220, t, 7, 46) : '');
    q('hj').setAttribute('opacity', st.on ? n1(.3 + st.h) : 0); q('hj').setAttribute('r', n1(16 + 34 * st.h)); q('he').setAttribute('opacity', st.on ? 1 : 0); q('he').setAttribute('r', n1(8 + 34 * (1 - st.h)));
    q('tj').textContent = ['2/3', '1/3', '1/2'][st.pol]; q('te').textContent = ['1/3', '2/3', '1/2'][st.pol];
  },
  buttons: [['arc', st => st.arc ? 'आर्क बंद करा' : 'आर्क सुरू करा'], ['clamp', st => st.clamp ? 'अर्थ क्लॅम्प काढा' : 'अर्थ क्लॅम्प लावा'], btnNext('pol', POL, 'पोलॅरिटी')],
  read: st => st.on ? 'विद्युत प्रवाह सुरू' : 'प्रवाह बंद',
  note: st => !st.clamp ? '<b>अर्थ क्लॅम्प सुटला</b>, त्यामुळे सर्किट तुटले. आर्क लागत नाही. क्लॅम्प स्वच्छ धातूवर घट्ट लावा.' : !st.arc ? 'आर्क नाही, म्हणून सर्किट अपूर्ण. टीप जॉबला <b>हलके घासून</b> लगेच थोडी वर उचला.' : ['<b>Straight polarity (DCEN)</b>: इलेक्ट्रोड निगेटिव्ह. जॉबकडे सुमारे 2/3 उष्णता.', '<b>Reverse polarity (DCEP)</b>: इलेक्ट्रोड पॉझिटिव्ह. इलेक्ट्रोडकडे सुमारे 2/3 उष्णता. जाड कोटिंगचे रॉड, अ‍ॅल्युमिनियम, कास्ट आयर्नसाठी.', '<b>AC</b>: दिशा सतत बदलते, उष्णता दोन्हीकडे सारखी. <b>Arc blow</b> होत नाही.'][st.pol],
  parts: [['Welding machine', 'वेल्डिंग मशीन', 'कमी व्होल्टेज, जास्त करंट देते. ट्रान्सफॉर्मर, रेक्टिफायर, जनरेटर किंवा इन्व्हर्टर.', () => [80, 178]], ['Electrode holder', 'होल्डर', 'इलेक्ट्रोड पकडतो व त्याला करंट देतो. बाहेरून इन्सुलेटेड.', () => [393, 92]], ['Electrode', 'इलेक्ट्रोड', 'आत धातूची कोअर वायर, बाहेर फ्लक्सचे कोटिंग. स्वतः वितळून जोड भरतो.', () => [374, 156]], ['Arc', 'आर्क', 'टीप व जॉबमधील हवेतून जाणारा करंट. तापमान सुमारे 3600°C पेक्षा जास्त.', () => [353, 219]], ['Earth clamp', 'अर्थ क्लॅम्प', 'जॉबमधून करंट मशीनकडे परत नेतो. सर्किट पूर्ण करतो.', st => [262, st.clamp ? 238 : 292]]],
};

/* ---------- 2. the electrode melts, the bead grows ---------- */
const S0 = 118, S1 = 430, ST = 3, NS = (S1 - S0) / ST + 1, TOP = 226;
const LOW = ['कमी', 'योग्य', 'जास्त'], SPD = ['हळू', 'योग्य', 'जलद'], ARC = ['फार जवळ', 'योग्य', 'लांब'];
/* What a setting gives: height, half width and depth of the bead. */
const bead = st => ({ h: 13 * [1.35, 1, .75][st.cur] * [1.5, 1, .6][st.spd] * [1, 1, .7][st.arcl], w: 25 * [.72, 1, 1.25][st.cur] * [1.3, 1, .66][st.spd] * [.85, 1, 1.3][st.arcl], d: 20 * [.4, 1, 1.6][st.cur] * [.9, 1, .55][st.spd] * [1.1, 1, .5][st.arcl] });
const fresh = () => ({ x: S0, h: new Float32Array(NS), d: new Float32Array(NS), len: 178, hot: 0, slag: 1, done: 0, stuck: false });
SC.smaw = {
  en: 'Electrode melting', mr: 'रॉड वितळतो, बीड तयार होते', vb: 500,
  init: () => ({ ...fresh(), cur: 1, spd: 1, arcl: 1, run: 0, chip: false, wait: 0 }),
  auto(st) { if (st.done > 1.6) st.chip = true; if (st.done > 4.8) { st.run = (st.run + 1) % 4; Object.assign(st, fresh(), { chip: false }, [{ cur: 1, spd: 1, arcl: 1 }, { cur: 1, spd: 2, arcl: 1 }, { cur: 2, spd: 1, arcl: 1 }, { cur: 1, spd: 1, arcl: 2 }][st.run]); } },
  step(st, dt) {
    st.t = (st.t || 0) + dt; st.stuck = st.x < S1 && st.arcl === 0 && st.t % 3 > 1.7; st.on = st.x < S1 && !st.stuck;
    st.hot += clamp((st.on ? 1 : 0) - st.hot, -dt * .35, dt * 3);
    if (st.on) {
      const v = [22, 38, 62][st.spd] * dt, b = bead(st), a = st.x; st.x = Math.min(S1, st.x + v); st.len -= dt * 11 * [.75, 1, 1.3][st.cur];
      for (let i = 0; i < NS; i++) { const x = S0 + i * ST; if (x > a - ST && x <= st.x) { const wob = st.arcl === 2 ? (rnd(i) - .5) * 9 : st.arcl === 0 ? (rnd(i) - .5) * 4 : 0; st.h[i] = Math.max(2, b.h + wob + 1.3 * sin(i * 1.4)); st.d[i] = b.d + (st.arcl === 2 ? (rnd(i + 9) - .5) * 6 : 0); } }
    } else if (st.x >= S1) st.done += dt;
    if (st.chip && st.slag > 0) st.slag = Math.max(0, st.slag - dt * .7);
  },
  svg: p => more(p) + `<rect x="40" y="${TOP}" width="430" height="58" fill="url(#${p}pl)" ${sw(2.5)}/><path data-k="pen" fill="url(#${p}wm)"/><path data-k="up" fill="url(#${p}wm)" ${sw(1.6)}/><path data-k="rip" fill="none" stroke="#7b8a96" stroke-width="1.5"/><path data-k="slag" fill="#4a3b31" stroke="#241a14" stroke-width="1.5"/><path data-k="glow" fill="url(#${p}tr)"/><g data-k="bits" fill="#4a3b31"></g>` +
    `<ellipse data-k="pool" rx="25" ry="15" fill="url(#${p}ht)"/><g data-k="gas" fill="#9fb3c2"><ellipse cx="-22" cy="-12" rx="32" ry="22" opacity=".3"/><ellipse cx="20" cy="-16" rx="30" ry="24" opacity=".25"/><ellipse cx="0" cy="-34" rx="26" ry="18" opacity=".2"/></g><circle data-k="arc" r="34" fill="url(#${p}ar)"/><path data-k="cone" fill="#fff" opacity=".9"/><circle data-k="drop" r="4" fill="#ffb020" stroke="#c94a10"/>` +
    `<g data-k="rod"><rect data-k="coat" x="-8" width="16" fill="#c98f5a" ${sw(1.8)}/><rect data-k="core" x="-3.500" width="7" fill="#dfe7ec" ${sw(1)}/><path data-k="tip" d="M-8 -7H8L4 0H-4Z" fill="#ff8a1c"/><g data-k="hold"><rect x="-7" y="-16" width="14" height="20" fill="#dfe7ec" ${sw(1.4)}/><rect x="-14" y="-60" width="28" height="48" rx="7" fill="url(#${p}hd)" ${sw()}/></g></g><path data-k="sp" stroke="#ff8f14" stroke-width="2.600" stroke-linecap="round"/>` +
    `<g data-k="dir"><path d="M0 0h40m-10 -8l11 8l-11 8" fill="none" stroke="#c62828" stroke-width="4.500" stroke-linecap="round" stroke-linejoin="round"/></g>` +
    `<rect x="8" y="8" width="132" height="104" rx="8" fill="#fff" stroke="#0d4a73" stroke-width="2"/>${text(74, 25, 'आडवा छेद', { size: 13, fill: '#0d4a73' })}<rect x="18" y="62" width="112" height="38" fill="url(#${p}pl)" ${sw(1.5)}/><path data-k="sec" fill="url(#${p}wm)" ${sw(1.5)}/>`,
  draw(q, st, t) {
    const n = Math.min(NS, Math.floor((st.x - S0) / ST) + 1), xe = S0 + (n - 1) * ST; let u = `M${S0 - 3} ${TOP}`, d = u, g = '', r = '';
    for (let i = 0; i < n; i++) { const x = S0 + i * ST, e = Math.min(1, (i + 1) / 5, st.done ? (n - i) / 5 : 1); u += `L${x} ${n1(TOP - st.h[i] * e)}`; d += `L${x} ${n1(TOP + st.d[i] * e)}`; if (i % 4 === 0 && i < n - 3) r += `M${x} ${n1(TOP - st.h[i] * e + 1)}q5 ${n1(st.h[i] * .5)} 0 ${n1(st.h[i] * e - 1)}`; }
    const back = `L${xe + 3} ${TOP}Z`; q('up').setAttribute('d', n > 1 ? u + back : ''); q('pen').setAttribute('d', n > 1 ? d + back : ''); q('rip').setAttribute('d', r);
    /* Slag sits on the bead behind the pool; when chipped it breaks off from the start. */
    const from = Math.round((1 - st.slag) * n), to = st.done ? n : n - 9; let s1 = '', s2 = '';
    for (let i = from; i < to; i++) { const x = S0 + i * ST, e = Math.min(1, (i + 1) / 5), y = TOP - st.h[i] * e; s1 += `L${x} ${n1(y - 5 - 1.2 * sin(i * .9))}`; s2 = `L${x} ${n1(y)}` + s2; }
    q('slag').setAttribute('d', s1 ? 'M' + (s1 + s2).slice(1) + 'Z' : '');
    q('bits').innerHTML = st.chip && st.slag > 0 && from < to ? [0, 1, 2, 3, 4, 5].map(i => { const k = (t * 1.7 + i / 6) % 1, x = S0 + from * ST; return `<path d="M0 0l9 -3l3 6l-8 4z" transform="translate(${n1(x - 40 * k * (1 + rnd(i)))} ${n1(TOP - 18 - 70 * k * (1 - k) * 2 * (1 + rnd(i + 5)) + 20 * k)}) rotate(${n1(k * 400)})"/>`; }).join('') : '';
    q('trail').setAttribute('x1', n1(st.x - 150)); q('trail').setAttribute('x2', n1(st.x + 3)); q('glow').setAttribute('d', n > 1 ? u + `L${xe + 3} ${TOP}` + d.slice(1).split('L').slice(1).reverse().map(c => 'L' + c).join('') + 'Z' : ''); q('glow').setAttribute('opacity', st.hot.toFixed(2));
    const gap = st.stuck ? 2 : [9, 17, 34][st.arcl], b = bead(st), y = TOP - 3, ty = y - gap; const run = st.on;
    q('pool').setAttribute('cx', n1(st.x - 4)); q('pool').setAttribute('cy', TOP + 1); q('pool').setAttribute('ry', n1(6 + b.d * .55)); q('pool').setAttribute('opacity', st.hot.toFixed(2));
    move(q('gas'), st.x, ty + 14); q('gas').setAttribute('opacity', run ? (st.arcl === 2 ? .5 : 1) : 0);
    const f = run ? .75 + .25 * rnd(Math.floor(t * 26)) : 0; q('arc').setAttribute('cx', n1(st.x)); q('arc').setAttribute('cy', n1(ty + gap / 2)); q('arc').setAttribute('r', n1([26, 34, 42][st.cur] + gap * .3)); q('arc').setAttribute('opacity', f);
    q('cone').setAttribute('d', run ? `M${n1(st.x - 3)} ${n1(ty)}L${n1(st.x - 8 - gap * .35)} ${y}H${n1(st.x + 6 + gap * .3)}L${n1(st.x + 4)} ${n1(ty)}Z` : '');
    const k = (t * [2, 3, 4.5][st.cur]) % 1; q('drop').setAttribute('cx', n1(st.x + (st.arcl === 2 ? sin(t * 9) * 8 * k : 0))); q('drop').setAttribute('cy', n1(ty + gap * k)); q('drop').setAttribute('opacity', run ? 1 : 0);
    const lift = st.done ? Math.min(70, st.done * 90) : 0, L = Math.max(60, st.len); move(q('rod'), st.x + 1, ty - lift, 14);
    for (const [e, z] of [['coat', 0], ['core', 6]]) { q(e).setAttribute('y', n1(-L)); q(e).setAttribute('height', n1(L - z)); } move(q('hold'), 0, -L); q('tip').setAttribute('opacity', st.stuck ? 1 : st.hot.toFixed(2));
    q('sp').setAttribute('d', run ? sparks(st.x, y, t, st.arcl === 2 || st.cur === 2 ? 16 : 5, st.arcl === 2 || st.cur === 2 ? 95 : 48) : '');
    move(q('dir'), Math.min(430, st.x + 26), 306); q('dir').style.opacity = st.done ? 0 : 1;
    const w = b.w * 1.05, h = b.h * 1.3; q('sec').setAttribute('d', `M${n1(74 - w)} 62Q74 ${n1(62 - 2 * h)} ${n1(74 + w)} 62Q${n1(74 + w * .55)} ${n1(62 + b.d * 1.15)} 74 ${n1(62 + b.d * 1.15)}Q${n1(74 - w * .55)} ${n1(62 + b.d * 1.15)} ${n1(74 - w)} 62Z`);
  },
  buttons: [btnNext('arcl', ARC, 'आर्क लांबी'), btnNext('spd', SPD, 'वेग'), btnNext('cur', LOW, 'करंट'), ['chip', st => 'स्लॅग काढा', st => { if (st.done) st.chip = true; }], ['new', () => 'नवीन प्लेट', st => { Object.assign(st, fresh(), { chip: false }); }]],
  read: st => st.done ? (st.slag <= 0 ? 'बीड तपासा' : 'रन पूर्ण') : `रॉड शिल्लक ${Math.round(clamp((st.len - 40) / 138) * 100)}%`,
  note: st => st.stuck ? '<b>रॉड चिकटला!</b> आर्क फार जवळ. हलकेच वाकवून सोडवा आणि अंतर थोडे वाढवा.' : st.done ? (st.slag > 0 ? 'रन पूर्ण. वरचा काळा थर म्हणजे <b>स्लॅग</b>. गॉगल घालून चिपिंग हॅमरने काढा.' : st.cur === 1 && st.spd === 1 && st.arcl === 1 ? 'सुंदर बीड! <b>सारखी रुंदी, सारख्या लहरी</b> आणि पुरेसे penetration.' : 'बीड नीट पाहा. वरच्या छेदात रुंदी व खोली बघा. <b>सेटिंग बदलून</b> पुन्हा करा.')
    : st.arcl === 2 ? '<b>लांब आर्क:</b> बीड रुंद व वेडीवाकडी, spatter जास्त, penetration कमी.' : st.arcl === 0 ? '<b>फार जवळ:</b> फट-फट आवाज येतो आणि रॉड सारखा चिकटतो.' : st.spd === 2 ? '<b>फार जलद:</b> बीड बारीक, धातू कमी भरतो, penetration कमी.' : st.spd === 0 ? '<b>फार हळू:</b> बीड जाड व रुंद होते, जास्त धातू साचतो.' : st.cur === 2 ? '<b>करंट जास्त:</b> खोल जाते, spatter उडतो, अंडरकट किंवा छिद्र पडू शकते.' : st.cur === 0 ? '<b>करंट कमी:</b> धातू वरच बसतो, आत मिसळत नाही.' : 'रॉड <b>वितळून लहान</b> होतो. त्याचे थेंब पूलमध्ये पडतात. कोटिंगचा <b>वायू</b> हवेला दूर ठेवतो.',
  parts: [['Core wire', 'कोअर वायर', 'आतली धातूची तार. वितळून जोड भरते.', st => [st.x + 14, TOP - 74]], ['Flux coating', 'फ्लक्स कोटिंग', 'आर्क स्थिर ठेवते, संरक्षक वायू व स्लॅग तयार करते.', st => [st.x + 26, TOP - 108]], ['Shielding gas', 'संरक्षक वायू', 'वितळलेल्या धातूला हवेपासून वाचवतो.', st => [st.x - 24, TOP - 26]], ['Molten pool', 'वितळलेला पूल', 'प्लेट व रॉडचा धातू इथे एकत्र मिसळतो.', st => [st.x - 4, TOP + 2]], ['Slag', 'स्लॅग', 'बीड हळू थंड होऊ देते. पुढच्या रनआधी पूर्ण काढावी.', st => [Math.max(S0 + 10, st.x - 70), TOP - 16]], ['Penetration', 'पेनिट्रेशन', 'धातू प्लेटमध्ये किती खोल मिसळला.', st => [Math.max(S0 + 8, st.x - 50), TOP + 14]]],
};

/* ---------- 3. a V butt joint filled run by run ---------- */
const RUNS = ['रूट रन', 'दुसरी रन', 'तिसरी रन', 'कॅप रन'];
SC.vbutt = {
  en: 'V butt joint, runs', mr: 'V बट जोड: रननुसार भरणे', vb: 500,
  init: () => ({ u: 0, to: 4, pre: false }),
  auto(st) { st.to = 4; if (st.u >= 4) { st.w = (st.w || 0) + st.dt; if (st.w > 3) { st.w = 0; st.u = 0; st.pre = !st.pre; } } },
  step(st, dt) { if (st.u < st.to) st.u = Math.min(st.to, st.u + dt * .3); const k = st.u - Math.floor(st.u), n = Math.floor(st.u) + clamp(k / .7); st.a = (st.pre ? -6 : 0) + n * 1.5; },
  svg: p => more(p) + `<path d="M20 262H480" stroke="#b9a27a" stroke-width="9"/><path d="M20 250H480" stroke="#7d8a95" stroke-width="2" stroke-dasharray="8 6"/><g data-k="l"><path d="M34 172H196L230 238V248H34Z" fill="url(#${p}g)" ${sw(2.5)}/></g><g data-k="r"><path d="M466 172H304L270 238V248H466Z" fill="url(#${p}g)" ${sw(2.5)}/></g><g data-k="runs"></g><path data-k="slag" fill="#4a3b31" ${sw(1)}/><circle data-k="ht" r="26" fill="url(#${p}ht)"/><circle data-k="arc" r="28" fill="url(#${p}ar)"/><g data-k="rod"><rect x="-7" y="-120" width="14" height="118" fill="#c98f5a" ${sw(1.8)}/><rect x="-3" y="-120" width="6" height="122" fill="#dfe7ec" ${sw(1)}/><rect x="-13" y="-160" width="26" height="46" rx="6" fill="url(#${p}hd)" ${sw()}/></g><path data-k="sp" stroke="#ff8f14" stroke-width="2.600" stroke-linecap="round"/>${text(410, 34, '', { k: 'nm', size: 20, fill: '#c62828' })}<g data-k="ham"><rect x="-26" y="-8" width="52" height="13" rx="3" fill="#6f7d88" ${sw()}/><path d="M26 -8L42 0L26 5Z" fill="#6f7d88" ${sw()}/><path d="M0 0L20 -80" stroke="#8a5a26" stroke-width="8" stroke-linecap="round"/></g>`,
  draw(q, st, t) {
    const a = st.a * RAD, i = Math.min(3, Math.floor(st.u)), k = st.u >= 4 ? 1 : st.u - i, weld = k < .7 && st.u < 4, P = (s, x, y) => { const X = s * x, Y = y - 248, b = -s * a; return [250 + X * cos(b) - Y * sin(b), 248 + X * sin(b) + Y * cos(b)]; };
    const lv = [252, 226, 206, 188, 172], hw = y => y >= 238 ? 20 : 20 + (238 - y) * 34 / 66 + 2, S = q => q.map(n1).join(' ');
    /* The plates turn about the bottom of the groove as each run shrinks. */
    q('l').setAttribute('transform', `rotate(${n1(st.a)} 250 248)`); q('r').setAttribute('transform', `rotate(${n1(-st.a)} 250 248)`);
    let g = ''; for (let j = 0; j <= i; j++) { const f = j < i ? 1 : clamp(k / .7), y0 = lv[j], y1 = lerp(y0, lv[j + 1], f); if (f < .03) continue; const c = j === 3 ? 13 * f : 3, w1 = hw(y1) + (j === 3 ? 6 * f : 0), m = P(1, 0, y1 - c * 1.8), root = j === 0 ? `Q${S(P(1, 0, y0 + 7))} ${S(P(-1, hw(y0), y0))}` : `L${S(P(-1, hw(y0), y0))}`; g += `<path d="M${S(P(1, hw(y0), y0))}${root}L${S(P(-1, w1, y1))}Q${S(m)} ${S(P(1, w1, y1))}Z" fill="${['#cdd9e2', '#bccad5', '#d6e0e8', '#c4d1db'][j]}" stroke="${INK}" stroke-width="1.8"/>`; if (j < i || !weld) g += text(250, (y0 + y1) / 2 + 5 - (j === 3 ? 4 : 0), j + 1, { size: 14 }); }
    q('runs').innerHTML = g; const ty = lerp(lv[i], lv[i + 1], clamp(k / .7)) - 4, wv = Math.max(0, hw(ty) - 17), x = 250 + (i ? sin(t * 5) * wv : sin(t * 5) * 5);
    const sl = !weld && st.u < 4 && k < .97 ? clamp((1 - k) / .15) : 0, yt = lv[i + 1], w = hw(yt) - 1; q('slag').setAttribute('d', sl ? `M${250 - w} ${yt - 2}Q250 ${yt - 14} ${n1(250 - w + 2 * w * sl)} ${yt - 2}V${yt + 2}H${250 - w}Z` : '');
    move(q('rod'), x, ty - 14 - (weld ? 0 : 60), 0); for (const e of ['arc', 'ht']) { q(e).setAttribute('cx', n1(x)); q(e).setAttribute('cy', n1(ty - 4)); q(e).setAttribute('opacity', weld ? .8 + .2 * rnd(Math.floor(t * 25)) : 0); }
    q('sp').setAttribute('d', weld ? sparks(x, ty - 6, t, 6, 55) : ''); q('nm').textContent = st.u >= 4 ? 'जोड तयार' : RUNS[i];
    const h = k >= .7 && st.u < 4 && st.u > 0; q('ham').style.opacity = h ? 1 : 0; q('rod').style.opacity = h ? .15 : 1; move(q('ham'), 300, yt - 12 - Math.abs(sin(t * 9)) * 16, 180 + 18 * sin(t * 9));
  },
  buttons: [['n', () => 'पुढची रन', st => { if (st.u >= 4) st.u = 0; st.to = Math.min(4, Math.floor(st.u + 1e-6) + 1); }], ['pre', st => st.pre ? 'प्रीसेट: आहे' : 'प्रीसेट: नाही', st => { st.pre = !st.pre; st.u = 0; st.to = 4; }], ['z', () => 'पुन्हा सुरू', st => { st.u = 0; st.to = 4; }]],
  read: st => `वाकणे ${n1(Math.abs(st.a))}°`,
  note: st => { const i = Math.floor(st.u), k = st.u - i; if (st.u >= 4) return st.pre ? 'प्लेट आधीच उलट वाकवून ठेवल्या होत्या. थंड होताना ओढल्या गेल्या आणि शेवटी <b>सपाट</b> झाल्या.' : 'धातू थंड होताना <b>आकसतो</b>. वरची बाजू रुंद, म्हणून प्लेट <b>वर वाकल्या</b>. याला angular distortion म्हणतात. आता प्रीसेट करून पाहा. (चित्रात वाकणे मुद्दाम जास्त दाखवले आहे.)'; if (k > .7) return 'रन झाली की <b>स्लॅग पूर्ण काढा</b>. नाहीतर ती पुढच्या रनखाली अडकते (slag inclusion).'; return ['<b>रूट रन</b>: बारीक रॉड, छोटा आर्क. खालपर्यंत वितळले पाहिजे. हीच सर्वात महत्त्वाची रन.', '<b>फिलिंग</b>: रॉड दोन्ही बाजूंना हलवा (weaving), कडा वितळू द्या.', '<b>फिलिंग</b>: जवळजवळ वरपर्यंत भरा, थोडी जागा कॅपसाठी सोडा.', '<b>कॅप रन</b>: शेवटची. प्लेटपेक्षा थोडीशी उंच, गुळगुळीत.'][i]; },
  parts: [['Root gap', 'रूट गॅप', 'खालची फट. यामुळे धातू तळापर्यंत जातो.', () => [250, 246]], ['Root face', 'रूट फेस', 'V च्या खालचा सरळ भाग. कड एकदम जळून जात नाही.', () => [228, 242]], ['Groove angle', 'V चा कोन', 'दोन्ही प्लेट मिळून साधारण 60°.', () => [214, 200]], ['Reinforcement', 'रीइन्फोर्समेंट', 'प्लेटच्या वर थोडा जादा धातू. साधारण 1.5 ते 3 mm.', () => [250, 163]]],
};

/* ---------- 4. the three flames ---------- */
const kind = o => o < .16 ? 0 : o < .44 ? 1 : o < .62 ? 2 : 3;
SC.flame = {
  en: 'Oxy-acetylene flames', mr: 'गॅस वेल्डिंगच्या ज्योती', vb: 500, slider: ['ऑक्सिजन कमी', 'ऑक्सिजन जास्त'], slideName: 'ऑक्सिजन वाल्व', marks: [['कार्ब्युरायझिंग', .3], ['न्यूट्रल', .53], ['ऑक्सिडायझिंग', .92]],
  init: () => ({ o: 0, goal: .53, m: 0 }),
  auto: (st, t) => { const c = t % 24; st.goal = c < 3 ? 0 : c < 9 ? .3 : c < 16 ? .53 : .92; },
  step(st, dt) { st.m += clamp((kind(st.o) ? 1 : 0) - st.m, -dt * .5, dt * .35); },
  svg: p => more(p) + `<defs><linearGradient id="${p}e1" x1="0" x2="1" y1="0" y2="0"><stop offset="0" stop-color="#3b7dff" stop-opacity=".85"/><stop offset=".6" stop-color="#7fb0ff" stop-opacity=".5"/><stop offset="1" stop-color="#b9d4ff" stop-opacity="0"/></linearGradient><linearGradient id="${p}e2" x1="0" x2="1" y1="0" y2="0"><stop offset="0" stop-color="#ffdf70"/><stop offset=".6" stop-color="#ff9a1f" stop-opacity=".9"/><stop offset="1" stop-color="#7a4a20" stop-opacity=".2"/></linearGradient></defs><rect x="4" y="6" width="492" height="196" rx="12" fill="#16222c"/>` +
    `<path data-k="env" fill="url(#${p}e1)"/><path data-k="yel" fill="url(#${p}e2)"/><path data-k="fea" fill="#cfe9ff"/><path data-k="cone" fill="#fff"/>` +
    `<path d="M8 84H64V120H8Z" fill="url(#${p}br)" ${sw()}/><path d="M64 88L132 95V109L64 116Z" fill="url(#${p}br)" ${sw()}/><g data-k="vo"><rect x="14" y="58" width="34" height="12" rx="4" fill="#2f7fe0" ${sw()}/></g><rect x="28" y="68" width="6" height="16" fill="#cfd9e0" ${sw(1.4)}/><rect x="28" y="120" width="6" height="16" fill="#cfd9e0" ${sw(1.4)}/><rect x="14" y="134" width="34" height="12" rx="4" fill="#c62828" ${sw()}/>` + text(76, 67, 'O₂', { fill: '#8fc3ff', size: 16 }) + text(76, 150, 'C₂H₂', { fill: '#ff9c90', size: 16 }) + `<g data-k="smoke" fill="#3a3a3a"></g>` +
    text(480, 32, '', { k: 'nm', at: 'end', fill: '#ffd640', size: 21 }) + text(480, 54, '', { k: 'mr', at: 'end', fill: '#fff', size: 15 }) + text(18, 224, 'धातूवर परिणाम', { at: 'start', size: 14, fill: '#526676' }) +
    `<rect x="60" y="262" width="380" height="24" fill="url(#${p}pl)" ${sw(2.5)}/><ellipse data-k="hot" cx="250" cy="266" rx="90" ry="26" fill="url(#${p}ht)"/><path data-k="pud" stroke="#c94a10" stroke-width="1.500"/><g data-k="bub"></g><path data-k="sp" stroke="#ff8f14" stroke-width="2.800" stroke-linecap="round"/>`,
  draw(q, st, t) {
    const o = st.o, k = kind(o), j = 1 + .03 * sin(t * 31) + .02 * sin(t * 47), y = 102, F = (x, L, w) => `M${x} ${n1(y - w * .45)}Q${n1(x + L * .3)} ${n1(y - w * 1.25)} ${n1(x + L)} ${y}Q${n1(x + L * .3)} ${n1(y + w * 1.25)} ${x} ${n1(y + w * .45)}Z`;
    const blue = clamp((o - .06) / .14); q('yel').setAttribute('d', F(132, 300 * j, 40)); q('yel').setAttribute('opacity', (1 - blue).toFixed(2));
    q('env').setAttribute('d', F(132, lerp(330, 180, clamp((o - .2) / .75)) * j, lerp(34, 20, o))); q('env').setAttribute('opacity', blue.toFixed(2));
    const cone = lerp(74, 34, clamp((o - .4) / .55)), fea = lerp(200, cone, clamp((o - .16) / .34)); q('cone').setAttribute('d', o > .62 ? `M132 95L${n1(132 + cone * j)} 102L132 109Z` : F(132, cone * j, 12)); q('cone').setAttribute('opacity', blue.toFixed(2));
    q('fea').setAttribute('d', F(132, fea * j + 2, 17)); q('fea').setAttribute('opacity', fea - cone > 4 ? (blue * .55).toFixed(2) : 0); q('vo').setAttribute('transform', `translate(31 64) scale(${(.35 + .65 * Math.abs(cos(o * 9))).toFixed(2)} 1) translate(-31 -64)`);
    q('smoke').innerHTML = k ? '' : [0, 1, 2, 3, 4, 5, 6].map(i => { const u = (t * .3 + i / 7) % 1; return `<circle cx="${n1(330 + u * 120 + 14 * sin(i * 3 + t))}" cy="${n1(92 - u * 70)}" r="${n1(6 + 12 * u)}" opacity="${(.8 * (1 - u)).toFixed(2)}"/>`; }).join('');
    q('nm').textContent = ['Acetylene only', 'Carburising flame', 'Neutral flame', 'Oxidising flame'][k]; q('mr').textContent = ['फक्त अ‍ॅसिटिलीन', 'अ‍ॅसिटिलीन जास्त', 'दोन्ही सारखे', 'ऑक्सिजन जास्त'][k];
    q('hot').setAttribute('opacity', st.m.toFixed(2)); const w = 46 * st.m, bo = k === 1 ? 5 : k === 3 ? 6 : 1; let d = `M${n1(250 - w)} 263`; for (let i = 1; i <= 12; i++) d += `L${n1(250 - w + w * i / 6)} ${n1(263 - (i < 12 ? bo * st.m * (.5 + .5 * sin(t * (k === 2 ? 3 : 14) + i * 2)) : 0))}`; q('pud').setAttribute('d', w > 3 ? d + `Q250 ${n1(263 + 22 * st.m)} ${n1(250 - w)} 263Z` : ''); q('pud').setAttribute('fill', k === 2 ? '#ffd45a' : k === 1 ? '#d98a3a' : '#ffbf4a');
    q('bub').innerHTML = k === 1 || k === 3 ? [0, 1, 2, 3, 4, 5, 6].map(i => { const u = (t * 1.6 + rnd(i)) % 1; return `<circle cx="${n1(250 + (rnd(i + 3) - .5) * 80 * st.m)}" cy="${n1(262 - 9 * u)}" r="${n1(2 + 4 * u)}" fill="${k === 1 ? '#5d3a1d' : '#fff3c9'}" opacity="${((1 - u) * st.m).toFixed(2)}" stroke="#8a4a18"/>`; }).join('') : '';
    q('sp').setAttribute('d', k === 3 && st.m > .4 ? sparks(250, 258, t, 14, 60) : '');
  },
  read: st => ['पेटवताना', 'O₂ कमी', 'O₂ : C₂H₂ = 1 : 1', 'O₂ जास्त'][kind(st.o)],
  note: st => ['फक्त अ‍ॅसिटिलीन: <b>पिवळी, धूर सोडणारी</b> ज्योत. आता ऑक्सिजन वाल्व हळू उघडा.', '<b>तीन भाग</b> दिसतात: कोन, पिसासारखा feather आणि बाहेरची ज्योत. पूल <b>उकळतो</b>, धातूत कार्बन जातो. हार्ड फेसिंगसाठी.', 'Feather नाहीशी झाली. <b>स्वच्छ गोल कोन</b>. पूल शांत व स्वच्छ. <b>माइल्ड स्टील, कॉपर, SS</b> साठी.', 'कोन <b>लहान व टोकदार</b>, सू-सू आवाज. पूलमधून <b>ठिणग्या व फेस</b>. स्टीलला नको, <b>ब्रास</b> वेल्डिंगला योग्य.'][kind(st.o)],
  parts: [['Inner cone', 'आतील कोन', 'पांढरा चमकदार. याच्या टोकापासून साधारण 2 ते 3 mm वर सर्वात जास्त उष्णता.', () => [158, 102]], ['Feather', 'फेदर', 'फक्त carburising ज्योतीत. जादा अ‍ॅसिटिलीनची खूण.', () => [236, 102]], ['Outer envelope', 'बाहेरील ज्योत', 'निळसर. हवेपासून पूलचे संरक्षण करते.', () => [300, 102]], ['Oxygen valve', 'ऑक्सिजन वाल्व', 'निळा किंवा काळा. यानेच ज्योत बदलतात.', () => [31, 64]], ['Acetylene valve', 'अ‍ॅसिटिलीन वाल्व', 'लाल / मरून. पेटवताना हा आधी उघडा.', () => [31, 140]]],
};

/* ---------- 5. oxygen burns the steel away ---------- */
const CX0 = 70, CX1 = 440, CT = 190, CB = 248, plate = () => ({ x: CX0, sx: [], T: 30, lever: false, end: 0 });
SC.gascut = {
  en: 'Oxy-acetylene cutting', mr: 'गॅस कटिंग', vb: 500,
  init: () => ({ ...plate(), spd: 1, n: 0 }),
  auto(st, t) { if (!st.lever && st.T >= 890) st.lever = true; if (st.end > 2.5) { st.n = (st.n + 1) % 3; Object.assign(st, plate(), { spd: [1, 2, 0][st.n] }); } },
  step(st, dt) {
    const go = st.lever && st.T >= 870 && st.x < CX1; st.cut = go;
    if (st.x < CX1) st.T += clamp((st.lever && !go ? 300 : 900) - st.T, -dt * 260, dt * 300); else { st.T = Math.max(30, st.T - dt * 300); st.end += dt; }
    if (go) { st.x = Math.min(CX1, st.x + dt * [22, 42, 78][st.spd]); const l = st.sx[st.sx.length - 1]; if (!l || st.x - l[0] > 7) st.sx.push([st.x, st.spd]); }
  },
  svg: p => more(p) + `<path d="M50 ${CT - 16}H456L440 ${CT}H70Z" fill="#c2cdd5" ${sw()}/><rect x="70" y="${CT}" width="370" height="${CB - CT}" fill="url(#${p}pl)" ${sw(2.5)}/><path data-k="face" fill="#5b5f63"/><path data-k="drag" fill="none" stroke="#c4ccd2" stroke-width="1.700"/><path data-k="un" fill="url(#${p}pl)"/><path data-k="drs" fill="#3a2d25"/><path data-k="hotf" fill="url(#${p}tr)"/><circle data-k="spot" r="26" fill="url(#${p}ht)"/>` +
    `<path data-k="jet" stroke="#fff" stroke-width="5" opacity=".9"/><path data-k="slag" stroke="#ff8a14" stroke-width="4" stroke-linecap="round"/><path data-k="slag2" stroke="#ffe27a" stroke-width="2.500" stroke-linecap="round"/>` +
    `<g data-k="torch"><path d="M-12 0L-9 26L-6 0ZM6 0L9 26L12 0Z" fill="#bfe3ff"/><path d="M-16 0L-12 34L-4 0ZM4 0L12 34L16 0Z" fill="#4f9dff" opacity=".55"/><path d="M-15 0H15L20 -26V-52H-20V-26Z" fill="url(#${p}gt)" ${sw(2.2)}/><path d="M-3 0V-52M3 0V-52M-10 0V-52M10 0V-52" stroke="#7a4a12" stroke-width="1.600"/><path d="M-14 -52H14V-84H150V-62H20V-52Z" fill="url(#${p}st)" ${sw(2.2)}/><g data-k="lev"><path d="M34 -90H142" stroke="#b3231b" stroke-width="8" stroke-linecap="round"/></g></g>` +
    `<rect x="8" y="4" width="150" height="52" rx="8" fill="#eef5fb" stroke="#0d4a73" stroke-width="2"/>${text(83, 22, 'पृष्ठभागाचे तापमान', { size: 13, fill: '#526676' })}${text(83, 47, '', { k: 'T', size: 23, fill: '#c62828' })}`,
  draw(q, st, t) {
    const x = st.x, lag = [2, 8, 30][st.spd], on = st.cut, fast = st.spd === 2; let d = '', un = '', dr = '';
    st.sx.forEach(([a, s], i) => { const l = [2, 8, 30][s]; d += `M${n1(a)} ${CT}Q${n1(a - l * .2)} ${CT + 34} ${n1(Math.max(CX0, a - l))} ${s === 2 ? CB - 10 : CB}`; if (s === 2) un += `M${n1(a - 9)} ${CB - 11 - 4 * rnd(i)}H${n1(a + 2)}V${CB}H${n1(a - 9)}Z`; if (s === 0) dr += `M${n1(a - 6)} ${CB}q3 ${n1(10 + 9 * rnd(i))} 7 0Z M${n1(a - 6)} ${CT}q4 6 8 0Z`; });
    q('face').setAttribute('d', x > CX0 ? `M${CX0} ${CT}H${n1(x)}Q${n1(x - lag * .2)} ${CT + 34} ${n1(Math.max(CX0, x - lag))} ${CB}H${CX0}Z` : ''); q('drag').setAttribute('d', d); q('un').setAttribute('d', un); q('drs').setAttribute('d', dr);
    q('trail').setAttribute('x1', n1(x - 90)); q('trail').setAttribute('x2', n1(x + 3)); q('hotf').setAttribute('d', x > CX0 ? `M${n1(Math.max(CX0, x - 90))} ${CT}H${n1(x)}L${n1(Math.max(CX0, x - lag))} ${CB}H${n1(Math.max(CX0, x - 90))}Z` : ''); q('hotf').setAttribute('opacity', st.end ? n1(clamp(1 - st.end)) : .85);
    q('spot').setAttribute('cx', n1(x + 3)); q('spot').setAttribute('cy', CT + 2); q('spot').setAttribute('r', n1(12 + 18 * clamp((st.T - 300) / 600))); q('spot').setAttribute('opacity', clamp((st.T - 250) / 600).toFixed(2));
    q('torch').setAttribute('transform', `translate(${n1(x)} ${CT - 34 - (st.end ? 26 : 0)})`); q('lev').setAttribute('transform', st.lever ? 'translate(0 5)' : 'rotate(-7 34 -90)');
    q('jet').setAttribute('d', st.lever && !st.end ? `M${n1(x)} ${CT - 32}V${on ? (fast ? CB - 12 : CB + 26) : CT - 3}` : '');
    const S = (n, z) => { let s = ''; for (let i = 0; i < n; i++) { const c = t * (1.8 + rnd(i + z)) + rnd(i + z + 20), k = c % 1, a = (rnd(Math.floor(c) * 7 + i + z) - .5); s += `M${n1(x - lag + a * 60 * k)} ${n1(CB + 4 + 74 * k)}l${n1(a * 9)} 9`; } return s; };
    q('slag').setAttribute('d', on && !fast ? S(12, 0) : ''); q('slag2').setAttribute('d', on ? (fast ? sparks(x, CT - 2, t, 20, 90) : S(12, 50)) : st.lever && !st.end ? sparks(x, CT - 2, t, 4, 24) : '');
    q('T').textContent = Math.round(st.T) + ' °C';
  },
  buttons: [['lever', st => st.lever ? 'कटिंग O₂ लिव्हर सोडा' : 'कटिंग O₂ लिव्हर दाबा'], btnNext('spd', SPD, 'वेग'), ['n', () => 'नवीन प्लेट', st => Object.assign(st, plate())]],
  read: st => st.end ? 'कट पूर्ण' : st.cut ? 'कापत आहे' : st.T >= 870 ? 'लाल झाले, लिव्हर दाबा' : 'तापवत आहे',
  note: st => st.end ? ['हळू कटमुळे <b>वरची कड वितळून गोल</b> झाली आणि खाली स्लॅग चिकटली.', 'छान कट! <b>ड्रॅग लाइन जवळजवळ सरळ</b>, कड स्वच्छ, स्लॅग सहज सुटते.', 'फार जलद: ड्रॅग लाइन मागे वाकल्या आणि प्लेट <b>खालपर्यंत कापली नाही</b>.'][st.spd] : st.lever && !st.cut ? 'लिव्हर <b>लवकर दाबला</b>! स्टील अजून पुरेसे तापले नाही, म्हणून कट सुरू होत नाही. लिव्हर सोडा आणि लाल होऊ द्या.' : !st.lever ? (st.T >= 870 ? 'पृष्ठभाग <b>चेरी-लाल</b> झाला. आता कटिंग ऑक्सिजनचा लिव्हर दाबा.' : 'आधी <b>प्रीहीट</b>: बाहेरच्या छोट्या ज्योतींनी स्टील सुमारे 870-900°C पर्यंत तापवतात.') : st.spd === 2 ? '<b>फार जलद:</b> ठिणग्या वर उडत आहेत. म्हणजे कट खालपर्यंत जात नाही.' : st.spd === 0 ? '<b>फार हळू:</b> वरची कड जास्त वितळते.' : 'शुद्ध ऑक्सिजन तापलेल्या स्टीलला <b>जाळतो</b> (iron oxide) आणि प्रवाहाने <b>उडवून</b> देतो. म्हणूनच फट तयार होते.',
  parts: [['Cutting nozzle', 'कटिंग नोझल', 'मध्यभागी मोठे छिद्र कटिंग ऑक्सिजनचे. भोवती लहान छिद्रे प्रीहीट ज्योतींची.', st => [st.x, CT - 62]], ['Cutting oxygen lever', 'ऑक्सिजन लिव्हर', 'स्टील लाल झाल्यावरच दाबायचा.', st => [Math.min(470, st.x + 88), CT - 122]], ['Kerf', 'कर्फ', 'कट झाल्यावर तयार झालेली फट.', st => [Math.max(CX0 + 8, st.x - 14), CT + 26]], ['Drag lines', 'ड्रॅग लाइन', 'कापलेल्या बाजूवरील रेषा. जवळजवळ सरळ असतील तर वेग बरोबर.', st => [Math.max(CX0 + 8, st.x - 60), CT + 32]], ['Slag', 'स्लॅग', 'जळालेले लोखंड (iron oxide). खालून खाली पडते.', st => [st.x - 8, CB + 30]]],
};

/* ---------- 6. defects, growing in the section of a joint ---------- */
const DEF = {
  good: { en: 'Good weld', mr: 'चांगला जोड', note: 'पूर्ण penetration, सारखी उंची, कडा गुळगुळीत मिसळलेल्या.', g: () => '' },
  undercut: { en: 'Undercut', mr: 'अंडरकट', note: 'बीडच्या कडेला प्लेटमध्ये <b>खाच</b>. कारण: करंट जास्त, आर्क लांब, वेग जास्त.', g: u => `<path d="M186 169q8 ${n1(24 * u)} 17 ${n1(9 * u)}V168ZM314 169q-8 ${n1(24 * u)} -17 ${n1(9 * u)}V168Z" fill="#fff" stroke="#c62828" stroke-width="2.500"/>` },
  overlap: { en: 'Overlap', mr: 'ओव्हरलॅप', note: 'धातू प्लेटवर <b>सांडतो पण चिकटत नाही</b>. कारण: करंट कमी, वेग हळू.', wide: 40, g: u => `<path d="M${n1(190 - 36 * u)} 171H190M${n1(310 + 36 * u)} 171H310" stroke="#c62828" stroke-width="4"/>` },
  porosity: { en: 'Porosity', mr: 'पोरोसिटी', note: 'आत अडकलेल्या वायूची <b>गोल छिद्रे</b>. कारण: ओले रॉड, गंज-तेल असलेली प्लेट.', g: (u, t) => [0, 1, 2, 3, 4, 5, 6, 7, 8].map(i => { const k = clamp(u * 1.6 - rnd(i) * .6); return `<circle cx="${n1(250 + (i * 37 % 9 - 4) * 8)}" cy="${n1(212 - 44 * k * (i * 5 % 9) / 8 - 4 * k)}" r="${n1((3 + 4 * rnd(i + 8)) * k)}" fill="#1d2b36"/>`; }).join('') },
  slag: { en: 'Slag inclusion', mr: 'स्लॅग इन्क्लूजन', note: 'मागच्या रनची <b>स्लॅग न काढल्याने</b> आत अडकली. आकार वेडावाकडा.', g: u => `<g opacity="${n1(u)}" fill="#4a3b31" stroke="#241a14"><path d="M214 206l22 -7l14 8l-12 9l-20 0z"/><path d="M262 202l20 4l4 9l-18 1z"/></g>` },
  lack: { en: 'Lack of penetration', mr: 'अपुरे पेनिट्रेशन', note: 'धातू <b>तळापर्यंत पोहोचलाच नाही</b>. कारण: करंट कमी, रूट गॅप कमी, जाड रॉड.', shallow: true, g: () => '' },
  crack: { en: 'Crack', mr: 'क्रॅक (तडा)', note: 'सर्वात <b>धोकादायक</b> दोष. कारण: पटकन थंड होणे, चुकीचा रॉड, ताठ पकडलेला जॉब.', late: true, g: u => `<path d="M250 156L246 172L254 186L247 202L253 216L249 236" fill="none" stroke="#111" stroke-width="4.500" stroke-linecap="round" pathLength="1" stroke-dasharray="${n1(u)} 2"/>` },
};
const defect = D => ({
  en: D.en, mr: D.mr, vb: 500, init: () => ({ u: 0 }), auto(st) { if (st.u > 1.9) st.u = 0; }, step(st, dt) { st.u = Math.min(2, st.u + dt * .28); },
  svg: p => more(p) + `<path d="M24 170H206L240 240V250H24Z" fill="url(#${p}g)" ${sw(2.5)}/><path d="M476 170H294L260 240V250H476Z" fill="url(#${p}g)" ${sw(2.5)}/><path data-k="w" fill="url(#${p}wm)" ${sw(2.5)}/><path data-k="gl" fill="#ff7a1a"/><g data-k="df"></g><circle data-k="arc" r="34" fill="url(#${p}ar)"/><g data-k="rod"><rect x="-8" y="-130" width="16" height="128" fill="#c98f5a" ${sw(1.8)}/><rect x="-3" y="-130" width="6" height="132" fill="#dfe7ec" ${sw(1)}/></g><path data-k="sp" stroke="#ff8f14" stroke-width="2.600" stroke-linecap="round"/>`,
  draw(q, st, t) {
    const u = clamp(st.u / .9), y0 = D.shallow ? 216 : 252, w0 = D.shallow ? 25 : 14, y = lerp(y0, 170, u), w = lerp(w0, 48, u) + (D.wide || 0) * clamp((u - .8) * 5), c = lerp(4, 34, u), on = u < 1;
    const d = `M${250 - w0} ${y0}Q250 ${D.shallow ? 220 : 260} ${250 + w0} ${y0}L${n1(250 + Math.min(w, 48))} ${n1(y)}H${n1(250 + w)}Q250 ${n1(y - c)} ${n1(250 - w)} ${n1(y)}H${n1(250 - Math.min(w, 48))}Z`; q('w').setAttribute('d', d); q('gl').setAttribute('d', d); q('gl').setAttribute('opacity', (on ? .8 : .8 * clamp(1 - (st.u - .9) * 2)).toFixed(2));
    const x = 250 + sin(t * 5) * Math.max(0, w - 20) * .8; move(q('rod'), x, on ? y - 20 : y - 80, 0); q('rod').style.opacity = on ? 1 : 0; q('arc').setAttribute('cx', n1(x)); q('arc').setAttribute('cy', n1(y - 9)); q('arc').setAttribute('opacity', on ? .85 : 0); q('sp').setAttribute('d', on ? sparks(x, y - 8, t, 8, 62) : '');
    q('df').innerHTML = D.g(clamp((st.u - (D.late ? 1.15 : .55)) / .4), t);
  },
  read: () => '', note: () => D.note, parts: [],
});
SC.df_good = defect(DEF.good);
SC.df_undercut = defect(DEF.undercut);
SC.df_overlap = defect(DEF.overlap);
SC.df_porosity = defect(DEF.porosity);
SC.df_slag = defect(DEF.slag);
SC.df_lack = defect(DEF.lack);
SC.df_crack = defect(DEF.crack);
})();
