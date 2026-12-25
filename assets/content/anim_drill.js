/* Moving drawings of drilling and hole finishing. The engine is anim.js; load it first. */
(() => {
const { SC, h: { INK, clamp, lerp, n1, text, move } } = KAnim;
const sin = Math.sin, cos = Math.cos, PI = Math.PI, seg = (u, a, b) => clamp((u - a) / (b - a));
const sw = (w = 2) => `stroke="${INK}" stroke-width="${w}"`, PAINT = '#4f8398';
const rnd = i => { const x = sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const more = p => `<defs>
<linearGradient id="${p}pt" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#3f7288"/><stop offset=".4" stop-color="#8dbccd"/><stop offset="1" stop-color="#38667a"/></linearGradient>
<linearGradient id="${p}tl" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#4a5762"/><stop offset=".4" stop-color="#e3eaef"/><stop offset="1" stop-color="#3b4751"/></linearGradient>
<linearGradient id="${p}cut" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#6d7a85"/><stop offset=".5" stop-color="#eef3f6"/><stop offset="1" stop-color="#5f6c77"/></linearGradient></defs>`;
/* A turning helix seen from the side: only the front half of each flute shows. */
const flutes = (r, y1, y2, w, pitch = 34) => { let d = ''; const s = ((w / PI * pitch) % pitch + pitch) % pitch; for (let y = y1 - pitch * 2 + s; y < y2 + pitch; y += pitch) { let p = ''; for (let i = 0; i <= 8; i++) { const k = i / 8, yy = y + k * pitch; if (yy < y1 || yy > y2) continue; p += `${p ? 'L' : 'M'}${n1(-r * cos(k * PI))} ${n1(yy)}`; } d += p; } return d; };
const curls = (x, y, t, n, r) => { let d = ''; for (let i = 0; i < n; i++) { const c = t * (1.1 + rnd(i) * .5) + rnd(i + 30), k = c % 1, s = i % 2 ? 1 : -1, X = x + s * (r + 60 * k), Y = y - 46 * sin(k * PI) + 6 * k; d += `M${n1(X)} ${n1(Y)}q${5 * s} -9 9 -2t8 -1`; } return d; };

/* ---------- 1. the machine ---------- */
SC.drillm = {
  en: 'Pillar drilling machine', mr: 'पिलर ड्रिलिंग मशीन', vb: 460, slider: ['वर', 'खाली'], slideName: 'फीड हँडल', marks: [['वर', 0], ['खाली', 1]],
  init: () => ({ o: 0, goal: 0, run: true, w: 0, sp: 0, deep: 0, fast: false }),
  auto(st, t) { const c = t % 15; st.run = true; st.goal = c < 1.5 ? 0 : c < 9 ? clamp((c - 1.5) / 6.5) : 0; if (c < .1) st.deep = 0; st.fast = c > 13; },
  step(st, dt) { st.sp += clamp((st.run ? (st.fast ? 1.6 : 1) : 0) - st.sp, -dt * 1.5, dt * 1.5); st.w += st.sp * dt * 9; const need = st.o * 74 - 18; if (need > st.deep) { if (st.sp > .5) st.deep = need; else { st.o = Math.min(st.o, (st.deep + 18) / 74); st.stop = true; } } if (st.sp > .5) st.stop = false; st.cut = st.sp > .5 && st.o > .25 && need >= st.deep - .6 && st.goal > st.o - .01 && st.deep < 46; },
  svg: p => more(p) + `<path d="M96 300H350L364 322H82Z" fill="url(#${p}pt)" ${sw(2.5)}/><rect x="276" y="62" width="34" height="240" fill="url(#${p}st)" ${sw(2.5)}/>` +
    `<g transform="translate(0 46)"><path d="M120 214H290V236H262L230 250H150L120 236Z" fill="url(#${p}pt)" ${sw(2.5)}/><path d="M112 206H276V216H112Z" fill="#b9c6cf" ${sw()}/>` +
    `<g><rect x="136" y="172" width="100" height="34" fill="url(#${p}g)" ${sw(2.5)}/><path d="M120 206V184H136M236 184H254V206" fill="none" stroke="#5d6b76" stroke-width="10"/><path d="M254 190H284" stroke="#8d9aa5" stroke-width="7"/><path d="M286 178V202" ${sw(4)}/></g><path data-k="hole" fill="#fff" ${sw(1.5)}/></g>` +
    `<path d="M140 62H330V118Q330 126 322 126H150Q140 126 140 116Z" fill="url(#${p}pt)" ${sw(2.5)}/><rect x="330" y="40" width="58" height="92" rx="8" fill="#6f7d88" ${sw(2.5)}/><path d="M338 54H380M338 66H380M338 78H380M338 90H380M338 102H380" stroke="#44515c" stroke-width="3"/>` + text(359, 122, 'मोटर', { size: 13, fill: '#fff' }) +
    `<path d="M148 20H384V62H148Z" fill="#dfe9ee" ${sw(2.5)} rx="8"/><g data-k="pul"></g><path data-k="belt" fill="none" stroke="#2b2f33" stroke-width="6"/><path data-k="bd" fill="none" stroke="#d9dfe3" stroke-width="2" stroke-dasharray="6 12"/>` +
    `<g data-k="sp"><rect x="172" y="100" width="28" height="42" fill="url(#${p}st)" ${sw()}/><path d="M166 118H206V136L198 146H174L166 136Z" fill="url(#${p}tl)" ${sw()}/><path d="M180 146H192V194L186 200L180 194Z" fill="url(#${p}tl)" ${sw(1.5)}/><path data-k="fl" fill="none" stroke="#2f3b45" stroke-width="3"/><path data-k="ck" stroke="#2f3b45" stroke-width="2.500"/></g>` +
    `<g data-k="hd"><circle r="14" fill="#8d9aa5" ${sw()}/>${[0, 120, 240].map(a => `<g transform="rotate(${a})"><path d="M0 -12V-58" stroke="#8d9aa5" stroke-width="6"/><circle cy="-62" r="8" fill="#b3231b" ${sw(1.5)}/></g>`).join('')}</g><path data-k="chip" fill="none" stroke="#8a6a2a" stroke-width="3" stroke-linecap="round"/><g data-k="btn"><circle cx="420" cy="84" r="13" ${sw()}/></g>`,
  draw(q, st, t) {
    const y = st.o * 74; move(q('sp'), 0, y); q('fl').setAttribute('d', flutes(5.5, 150, 192, st.w, 18).replace(/M(-?[\d.]+)/g, (m, x) => 'M' + n1(+x + 186)).replace(/L(-?[\d.]+)/g, (m, x) => 'L' + n1(+x + 186))); q('ck').setAttribute('d', `M${n1(186 + 18 * cos(st.w))} 122V134`);
    const d = clamp(st.deep, 0, 34); q('hole').setAttribute('d', st.deep > 0 ? `M179 172H193V${n1(172 + d)}${st.deep < 36 ? `L186 ${n1(172 + d + 4)}` : ''}L179 ${n1(172 + d)}Z` : '');
    const f = st.fast ? [16, 10] : [10, 18]; q('pul').innerHTML = [[186, f[1] * 1.5], [359, f[0] * 1.9]].map(([x, r]) => `<g transform="translate(${x} 42)"><rect x="${-r}" y="-8" width="${2 * r}" height="16" rx="3" fill="#8d9aa5" ${sw()}/><path d="M${n1(r * .8 * cos(st.w))} -7V7" stroke="${INK}" stroke-width="3"/></g>`).join(''); const b = `M${186} 38H359M186 47H359`; q('belt').setAttribute('d', b); q('bd').setAttribute('d', b); q('bd').setAttribute('stroke-dashoffset', n1(-st.w * 14));
    q('hd').setAttribute('transform', `translate(238 94) rotate(${n1(st.o * 200)})`); q('chip').setAttribute('d', st.cut ? curls(186, 216, t, 6, 6) : ''); q('btn').firstChild.setAttribute('fill', st.run ? '#1f9d55' : '#c62828');
  },
  buttons: [['run', st => st.run ? 'मशीन बंद करा' : 'मशीन सुरू करा'], ['fast', st => st.fast ? 'बेल्ट: जास्त वेग' : 'बेल्ट: कमी वेग', st => { if (st.sp < .05) st.fast = !st.fast; else st.warn = 1; }], ['deep', () => 'नवीन जॉब', st => { st.deep = 0; st.goal = 0; }]],
  read: st => st.cut ? 'छिद्र पडत आहे' : st.sp > .1 ? 'ड्रिल फिरत आहे' : 'थांबलेले',
  note: st => st.stop ? 'ड्रिल <b>फिरत नाही</b>, म्हणून आत जात नाही. आधी मशीन सुरू करा. जोर लावला तर ड्रिल तुटते.' : st.cut ? '<b>ड्रिल फिरते आणि खाली उतरते.</b> चिप्स फ्लूटमधून वर येतात. शेवटी आरपार जाताना <b>दाब कमी</b> करा.' : 'फीड हँडल सरकवा. मध्येच ड्रिल <b>वर घेऊन</b> चिप्स मोकळ्या करा. बेल्ट बदलताना मशीन <b>बंद</b> हवी.',
  parts: [['Spindle', 'स्पिंडल', 'फिरतो व वर-खाली होतो. आत मोर्स टेपर असतो.', st => [186, 108 + st.o * 74]], ['Drill chuck', 'ड्रिल चक', 'सरळ शँकचे ड्रिल पकडतो. चावीने घट्ट करतात.', st => [186, 130 + st.o * 74]], ['Stepped pulley', 'स्टेप पुली', 'बेल्ट दुसऱ्या पायरीवर टाकून वेग बदलतात.', () => [186, 42]], ['Feed handle', 'फीड हँडल', 'फिरवले की स्पिंडल खाली येतो.', () => [238, 94]], ['Table', 'टेबल', 'यावर व्हाइस किंवा जॉब बोल्टने घट्ट करतात.', () => [140, 270]], ['Column', 'पिलर', 'संपूर्ण मशीनला आधार. टेबल यावर वर-खाली होते.', () => [293, 160]], ['Machine vice', 'मशीन व्हाइस', 'जॉब पकडतो. हाताने जॉब कधीच धरू नका.', () => [250, 238]]],
};

/* ---------- 2. what each tool does to the hole ----------
   st.r[i] is the radius cut away at depth i; the tool really lowers it. */
const Y0 = 150, H = 110, DY = 2, N = H / DY + 1, CX = 230;
const HOPS = {
  drill: { en: 'Drilling', mr: 'ड्रिलिंग', r: 24, tool: 'drill', at: u => -10 + 146 * seg(u, .05, .75) - 156 * seg(u, .82, 1), cut: (y, d) => y <= d ? Math.min(24, (d - y) * 1.7) : 0, note: 'दोन कडांनी धातू कापत <b>नवीन छिद्र</b> पडते. पृष्ठभाग थोडा खडबडीत राहतो.' },
  ream: { en: 'Reaming', mr: 'रीमिंग', stock: 24, tool: 'ream', at: u => -10 + 135 * seg(u, .05, .75) - 145 * seg(u, .82, 1), cut: (y, d) => y <= d ? 27 : 0, note: 'आधीच असलेले छिद्र <b>किंचित मोठे, गुळगुळीत व अचूक मापाचे</b> करते. थोडाच धातू काढते. उलट फिरवू नका.' },
  csink: { en: 'Countersinking', mr: 'काउंटर सिंकिंग', stock: 24, tool: 'csink', at: u => -10 + 40 * seg(u, .1, .7) - 40 * seg(u, .82, 1), cut: (y, d) => y <= d ? Math.max(0, 24 + (d - y)) : 0, note: 'छिद्राचे तोंड <b>शंकूसारखे</b> (90°) करते. चपट्या डोक्याचा (CSK) स्क्रू पृष्ठभागाबरोबर बसतो.' },
  cbore: { en: 'Counterboring', mr: 'काउंटर बोअरिंग', stock: 24, tool: 'cbore', at: u => -10 + 56 * seg(u, .1, .7) - 56 * seg(u, .82, 1), cut: (y, d) => y <= d ? 48 : 0, note: 'तोंडाशी <b>सपाट तळाचा मोठा भाग</b> करते. ॲलन (सॉकेट हेड) स्क्रूचे डोके आत लपते. खालचा पायलट मध्यावर ठेवतो.' },
  spot: { en: 'Spot facing', mr: 'स्पॉट फेसिंग', stock: 24, tool: 'spot', at: u => -10 + 17 * seg(u, .1, .7) - 20 * seg(u, .82, 1), cut: (y, d) => y <= d ? 62 : 0, note: 'छिद्राभोवतीचा खडबडीत भाग फक्त <b>सपाट</b> करते, जेणेकरून वॉशर व नट नीट बसतात. खोली फार कमी.' },
  tap: { en: 'Tapping', mr: 'टॅपिंग', stock: 22, tool: 'tap', at: u => -10 + 135 * seg(u, .05, .75) - 145 * seg(u, .82, 1), cut: (y, d) => y <= d - 14 ? 22 + 7 * Math.abs((y % 12) / 6 - 1) : y <= d ? 22 + 3 * Math.abs((y % 12) / 6 - 1) : 0, note: 'छिद्राच्या आत <b>आट्या (threads)</b> कापते. <b>अर्धी फेरी पुढे, पाव फेरी मागे</b>, म्हणजे चिप्स तुटतात. तेल द्या.' },
};
const tools = { drill: r => `<path d="M${-r} -190H${r}V0L0 ${r * .6}L${-r} 0Z"/>`, ream: r => `<path d="M-27 -110H27V-8L22 0H-22L-27 -8Z"/><rect x="-14" y="-190" width="28" height="80"/>`, csink: () => `<path d="M-56 -56H56L0 0Z" transform="translate(0 24)"/><rect x="-18" y="-190" width="36" height="158"/>`, cbore: () => `<rect x="-48" y="-54" width="96" height="54"/><rect x="-23" y="0" width="46" height="46"/><rect x="-18" y="-190" width="36" height="136"/>`, spot: () => `<rect x="-62" y="-34" width="124" height="34"/><rect x="-23" y="0" width="46" height="34"/><rect x="-18" y="-190" width="36" height="156"/>`, tap: () => `<path d="M-29 -104H29V-14L20 0H-20L-29 -14Z"/><rect x="-16" y="-170" width="32" height="66"/><rect x="-74" y="-190" width="148" height="20" rx="8"/>` };
const holeScene = fixed => {
  const set = (st, k) => { const O = HOPS[k]; st.k = k; st.u = 0; st.w = 0; st.r = new Float32Array(N).fill(O.stock || 0); };
  return { en: fixed ? HOPS[fixed].en : 'Hole operations', mr: fixed ? HOPS[fixed].mr : 'छिद्रावरील क्रिया', vb: 460,
    init() { const st = {}; set(st, fixed || 'drill'); return st; },
    auto(st, t) { if (st.u >= 1.25) { if (fixed) set(st, fixed); else { const K = Object.keys(HOPS); set(st, K[(K.indexOf(st.k) + 1) % K.length]); } } },
    step(st, dt) { st.u += dt * .17; const O = HOPS[st.k], d = O.at(Math.min(1, st.u)); st.d = d; let on = false; for (let i = 0; i < N; i++) { const c = O.cut(i * DY, d); if (c > st.r[i] + .01) { st.r[i] = c; on = true; } } st.on = on; st.w += dt * (st.k === 'tap' ? (sin(st.u * 90) > -.4 ? 5 : -3) : 9); },
    svg: p => more(p) + `<rect x="50" y="${Y0}" width="360" height="${H}" fill="url(#${p}g)" ${sw(2.5)}/><path data-k="wall" fill="url(#${p}cut)" ${sw(2)}/><path data-k="bore" fill="#fff" opacity=".35"/><path data-k="new" fill="none" stroke="#c62828" stroke-width="3"/><g data-k="tool"><g data-k="body" fill="url(#${p}tl)" ${sw(2)}></g><path data-k="fl" fill="none" stroke="#3a4650" stroke-width="4"/></g><path data-k="chip" fill="none" stroke="#8a6a2a" stroke-width="3.500" stroke-linecap="round"/><g data-k="dir"><path d="M-44 0A44 11 0 1 0 30 -8M30 -8l-13 -3m13 3l-7 11" fill="none" stroke="#c62828" stroke-width="4.500" stroke-linecap="round"/></g>` + (fixed ? '' : text(70, 40, '', { k: 'nm', at: 'start', size: 20, fill: '#c62828' })),
    draw(q, st, t) {
      const O = HOPS[st.k]; if (st.cut !== st.k) { st.cut = st.k; q('body').innerHTML = tools[O.tool](O.r || 24); if (!fixed) q('nm').textContent = O.en; }
      let a = '', b = ''; for (let i = 0; i < N; i++) { if (!st.r[i]) continue; const y = Y0 + i * DY; a += `L${n1(CX - st.r[i])} ${y}`; b = `L${n1(CX + st.r[i])} ${y}` + b; } const any = st.r.some(x => x > 0); q('wall').setAttribute('d', any ? 'M' + (a + b).slice(1) + 'Z' : ''); q('bore').setAttribute('d', any ? 'M' + (a + b).slice(1) + 'Z' : '');
      const T = Y0 + st.d - (O.tool === 'drill' ? 14 : O.tool === 'csink' ? 24 : 0); move(q('tool'), CX, T);
      const r = { drill: 24, ream: 27, csink: 0, cbore: 48, spot: 62, tap: 29 }[O.tool], y1 = { drill: -150, ream: -108, cbore: -52, spot: -32, tap: -102 }[O.tool]; let d = '';
      if (O.tool === 'drill') d = flutes(r, y1, 0, st.w, 60); else if (O.tool === 'csink') for (let i = 0; i < 4; i++) { const an = st.w + i * PI / 2; if (sin(an) > 0) d += `M${n1(54 * cos(an))} -30L0 24`; } else { for (let i = 0; i < 6; i++) { const an = st.w + i * PI / 3; if (sin(an) > 0) d += `M${n1(r * cos(an))} ${y1}V-4`; } if (O.tool === 'tap') for (let y = -100; y < -12; y += 12) d += `M-29 ${y}l58 5`; } q('fl').setAttribute('d', d); q('fl').setAttribute('stroke-width', O.tool === 'drill' ? 6 : 3);
      q('chip').setAttribute('d', st.on ? curls(CX, Y0 - 4, t, 8, O.tool === 'spot' ? 64 : r || 40) : ''); move(q('dir'), CX, Math.max(24, T - 164));
    },
    buttons: fixed ? undefined : Object.keys(HOPS).map(k => [k, () => HOPS[k].mr, st => set(st, k), st => st.k === k]), read: st => fixed ? '' : HOPS[st.k].en, note: st => HOPS[st.k].note, parts: [] };
};
SC.holes = holeScene();
for (const k in HOPS) SC['ho_' + k] = holeScene(k);

/* ---------- 3. drill point faults ---------- */
const PF = [{ n: 'योग्य (118°)', l: -26, r: 26, tip: 0, big: 26, h: 0, t: 'दोन्ही कडा <b>सारख्या लांबीच्या</b>, कोन 118° (माइल्ड स्टील). छिद्र अचूक मापाचे, दोन्ही फ्लूटमधून सारखे चिप्स.' }, { n: 'कडा असमान', l: -26, r: 26, tip: 8, big: 34, h: .3, t: 'एक कड लांब, एक लहान. टोक मध्यावर नाही, म्हणून ड्रिल <b>गोल फिरताना डोलते</b> आणि छिद्र <b>मोठे</b> पडते.' }, { n: 'क्लिअरन्स नाही', l: -26, r: 26, tip: 0, big: 26, h: 1, t: 'कडेच्या मागे जागा (lip clearance 8-12°) नाही. ड्रिल कापत नाही, <b>घासते आणि तापून लाल होते</b>. आत जातच नाही.' }];
SC.point = {
  en: 'Drill point grinding faults', mr: 'ड्रिलचे टोक चुकीचे घासले तर', vb: 460, init: () => ({ k: 0, d: 0, w: 0, hot: 0 }), auto(st, t) { const c = t % 21; const k = Math.floor(c / 7); if (k !== st.k) { st.k = k; st.d = 0; st.hot = 0; } },
  step(st, dt) { st.w += dt * 8; st.d = Math.min(st.k === 2 ? 5 : 104, st.d + dt * (st.k === 2 ? 1.5 : 20)); st.hot += clamp(PF[st.k].h * (st.d < 104 ? 1 : 0) - st.hot, -dt * .5, dt * .35); },
  svg: p => more(p) + `<defs><radialGradient id="${p}ho"><stop offset="0" stop-color="#ffd24a"/><stop offset=".5" stop-color="#ff5a1a" stop-opacity=".85"/><stop offset="1" stop-color="#e02a0a" stop-opacity="0"/></radialGradient></defs><rect x="60" y="${Y0}" width="250" height="130" fill="url(#${p}g)" ${sw(2.5)}/><path data-k="hole" fill="#fff" ${sw(2)}/><g data-k="tool"><path data-k="body" fill="url(#${p}tl)" ${sw(2)}/><path data-k="fl" fill="none" stroke="#3a4650" stroke-width="6"/></g><circle data-k="hot" r="46" fill="url(#${p}ho)"/><path data-k="chip" fill="none" stroke="#8a6a2a" stroke-width="3.500" stroke-linecap="round"/>` +
    `<rect x="326" y="40" width="126" height="150" rx="10" fill="#fff" stroke="#0d4a73" stroke-width="2"/>` + text(389, 60, 'टोक मोठे करून', { size: 13, fill: '#0d4a73' }) + `<path data-k="z" fill="url(#${p}tl)" ${sw(2.5)}/><path data-k="zc" fill="none" stroke="#c62828" stroke-width="3"/>` + text(389, 182, '', { k: 'za', size: 15, fill: '#c62828' }) + `<path data-k="dm" stroke="#c62828" stroke-width="2.500" fill="none"/>` + text(185, 316, '', { k: 'dt', size: 17, fill: '#c62828' }),
  draw(q, st, t) {
    const P = PF[st.k], X = 185, wob = st.k === 1 ? 8 * sin(st.w) : 0, tip = P.tip * cos(st.w), y = Y0 + st.d - 2; q('hole').setAttribute('d', st.d > 2 ? `M${X - P.big} ${Y0}V${n1(Math.min(280, y))}L${X} ${n1(Math.min(280, y + 15))}L${X + P.big} ${n1(Math.min(280, y))}V${Y0}Z` : ''); move(q('tool'), X + wob, y); q('body').setAttribute('d', `M-26 -150H26V0L${n1(tip)} 15L-26 0Z`); q('fl').setAttribute('d', flutes(26, -148, 0, st.w, 62));
    q('hot').setAttribute('cx', n1(X + wob)); q('hot').setAttribute('cy', n1(y + 5)); q('hot').setAttribute('opacity', st.hot.toFixed(2)); q('chip').setAttribute('d', st.k < 2 && st.d < 104 ? curls(X, Y0 - 3, t, st.k ? 3 : 8, 26) : '');
    const tp = st.k === 1 ? 18 : 0; q('z').setAttribute('d', `M344 76H434V116L${389 + tp} 148L344 116Z`); q('zc').setAttribute('d', st.k === 2 ? 'M344 116L389 148L434 116' : `M344 116L${389 + tp} 148M${389 + tp} 148L434 116`); q('za').textContent = ['118°', 'लांबी असमान', 'मागे जागा नाही'][st.k];
    const B = P.big; q('dm').setAttribute('d', st.d > 20 ? `M${X - B} 284V298M${X + B} 284V298M${X - B} 291H${X + B}` : ''); q('dt').textContent = st.d > 20 ? (st.k ? '10 mm हवे, 11 mm झाले' : '10 mm, बरोबर') : '';
  },
  buttons: PF.map((f, i) => ['k' + i, () => f.n, st => { st.k = i; st.d = 0; st.hot = 0; }, st => st.k === i]), read: st => st.k === 2 ? 'घासत आहे' : 'कापत आहे', note: st => PF[st.k].t,
  parts: [['Cutting edges (lips)', 'कटिंग एज', 'दोन्ही सारख्या लांबीच्या हव्यात.', () => [366, 132]], ['Chisel edge', 'चिझेल एज', 'अगदी मध्यभागाची कड. दाबाने धातू बाजूला सारते.', st => [389 + (st.k === 1 ? 18 : 0), 146]], ['Flute', 'फ्लूट', 'यातून चिप्स बाहेर व कूलंट आत जातो.', st => [185, Math.max(60, 80 + st.d)]]],
};
})();
