/* More drawings for Employability Skills: money, learning, work and environment. The engine is anim.js; load it first. */
(() => {
const { SC, h: { INK, WATER, clamp, lerp, n1, text, move } } = KAnim;
const sin = Math.sin, cos = Math.cos, PI = Math.PI, seg = (u, a, b) => clamp((u - a) / (b - a)), ease = x => x * x * (3 - 2 * x);
const sw = (w = 2) => `stroke="${INK}" stroke-width="${w}"`, OKC = '#1f7a3d', BAD = '#c62828', BLUE = '#0d4a73', AMB = '#f0a63a';
const inr = x => '₹' + Math.round(x).toLocaleString('en-IN');
const pick = names => names.map((n, i) => ['k' + i, () => n, st => { st.k = i; st.u = 0; }, st => st.k === i]);
const timed = (end, n) => ({ init: () => ({ u: 0, k: 0 }), auto(st) { if (st.u > end - .1) { st.u = 0; if (n) st.k = (st.k + 1) % n; } }, step(st, dt) { st.u = Math.min(end, st.u + dt); } });
const slide = (o, speed = .35) => ({ init: () => ({ o, goal: o, ph: 0 }), auto(st, t) { st.goal = .5 - .5 * cos(t * speed); }, step(st, dt) { st.ph += dt; } });
const op = (q, k, v) => { q(k).style.opacity = n1(clamp(v)); };
/* head and shoulders */
const bust = (k, x, y, c, hair = '#24170e') => `<g data-k="${k}"><g transform="translate(${x} ${y})"><path d="M-26 44Q-26 14 0 14T26 44Z" fill="${c}" ${sw()}/><circle r="17" fill="#d29a6b" ${sw()}/><path d="M-17 -3Q-15 -20 0 -19T17 -3Q6 -12 -17 -3Z" fill="${hair}"/><circle cx="-6" cy="2" r="2"/><circle cx="6" cy="2" r="2"/><path data-k="${k}m" d="M-6 9Q0 13 6 9" fill="none" ${sw()}/></g></g>`;

/* ---------- learning: forgetting and revision ---------- */
SC.revise = {
  en: 'Forgetting and revision', mr: 'उजळणी केली तर?', vb: 520, ...timed(9, 2),
  svg: () => `<path d="M60 30V280H500" fill="none" ${sw(3)}/>${text(30, 40, '100%', { size: 15 })}${text(34, 284, '0%', { size: 15 })}${[['आज', 60], ['1 दिवस', 170], ['7 दिवस', 290], ['30 दिवस', 440]].map(([t, x]) => text(x + 10, 306, t, { size: 16 })).join('')}<path data-k="c" fill="none" stroke-width="6" stroke-linejoin="round"/><g data-k="rv">${[170, 290, 440].map((x, i) => `<g data-k="r${i}"><path d="M${x} 52V280" stroke="${AMB}" stroke-width="3" stroke-dasharray="6 6"/>${text(x, 26, '5 मिनिटे', { size: 14, fill: '#a8641a' })}</g>`).join('')}</g><circle data-k="d" r="9" fill="#fff" ${sw(3)}/>`,
  y(x, k) { const f = (d, s) => .2 + .8 * Math.exp(-d / s); if (!k) return f(x - 60, 70); return x < 170 ? f(x - 60, 150) : x < 290 ? f(x - 170, 330) : x < 440 ? f(x - 290, 800) : f(x - 440, 2000); },
  draw(q, st) {
    const X = lerp(60, 495, seg(st.u, .3, 7)); let d = ''; for (let x = 60; x <= X; x += 5) d += (d ? 'L' : 'M') + x + ' ' + n1(280 - 245 * this.y(x, st.k));
    q('c').setAttribute('d', d || 'M60 35'); q('c').setAttribute('stroke', st.k ? OKC : BAD); move(q('d'), X, 280 - 245 * this.y(X, st.k)); op(q, 'rv', st.k); [170, 290, 440].forEach((x, i) => op(q, 'r' + i, X >= x ? 1 : .15)); st.p = this.y(X, st.k);
  },
  buttons: pick(['एकदाच वाचले', 'उजळणी केली']), read: st => `लक्षात: ${Math.round((st.p || 1) * 100)}%`, note: st => st.k ? '1, 7 आणि 30 दिवसांनी <b>फक्त 5 मिनिटे उजळणी</b>. प्रत्येक वेळी विसरणे हळू होते.' : 'एकदाच वाचले तर पहिल्याच दिवशी <b>बरेच विसरते</b>. ही तुमची कमजोरी नाही, मेंदू असाच चालतो.',
  parts: [],
};
/* ---------- growth mindset ---------- */
SC.tryagain = {
  en: 'Growth mindset', mr: 'पडलो, मग काय?', vb: 520, ...timed(10, 2),
  svg: () => `<path d="M0 290H190L300 130L330 130L400 290H520V330H0Z" fill="#cfe3c7" ${sw(3)}/>${text(316, 120, '★', { size: 40, fill: AMB })}<g data-k="b">${`<circle r="20" fill="#2f7fbf" ${sw(3)}/><circle cx="-6" cy="-4" r="2.500" fill="#fff"/><circle cx="6" cy="-4" r="2.500" fill="#fff"/>`}<path data-k="m" fill="none" stroke="#fff" stroke-width="3"/></g>${text(110, 60, '', { k: 't', size: 22 })}${text(110, 90, '', { k: 't2', size: 17, fill: '#52616e' })}`,
  draw(q, st) {
    const u = st.u, k = st.k; let h, n = 1, msg = 'प्रयत्न 1', sub = '', ok = 1;
    if (!k) { h = u < 2 ? ease(u / 2) * .4 : u < 3 ? lerp(.4, 0, ease(u - 2)) : 0; if (u > 3) { msg = '"मला जमणारच नाही"'; sub = 'थांबला'; ok = -1; } }
    else { n = u < 3 ? 1 : u < 6 ? 2 : 3; const v = u - (n - 1) * 3, top = [.4, .7, 1][n - 1]; h = v < 1.8 ? ease(v / 1.8) * top : n === 3 ? 1 : lerp(top, 0, ease(seg(v, 1.8, 2.5))); msg = 'प्रयत्न ' + n; sub = ['', 'चूक शोधली', 'पद्धत बदलली'][n - 1]; if (n === 3 && v > 1.8) { msg = 'जमले!'; } }
    const x = h > 0 ? lerp(178, 300, h) : 170 - (!k && u > 3 ? 40 * seg(u, 3, 4) : 0), y = h > 0 ? 270 - 160 * h : 270; move(q('b'), x - (h === 1 ? -14 : 0), y); q('m').setAttribute('d', ok > 0 ? 'M-7 6Q0 13 7 6' : 'M-7 11Q0 4 7 11'); q('t').textContent = msg; q('t2').textContent = sub; st.h = h;
  },
  buttons: pick(['Fixed mindset', 'Growth mindset']), read: st => `उंची ${Math.round((st.h || 0) * 100)}%`, note: st => st.k ? 'प्रत्येक चुकीतून <b>एक गोष्ट बदला</b> आणि पुन्हा प्रयत्न. "जमत नाही" नाही, <b>"अजून जमले नाही"</b>.' : 'एकदा पडला आणि <b>थांबला</b>. क्षमता कमी नव्हती, प्रयत्न थांबले.',
  parts: [],
};
/* ---------- SMART goal ladder ---------- */
const ST = ['आज: ITI पहिले वर्ष', '3 महिने: रोज 1 जॉब', '6 महिने: 80% गुण', '1 वर्ष: अप्रेंटिसशिप', '3 वर्षे: स्वतःचे दुकान'];
SC.ladder = {
  en: 'Goal in steps', mr: 'ध्येयाच्या पायऱ्या', vb: 520, ...slide(0, .3), slider: ['आज', '3 वर्षे'], slideName: 'वेळ',
  svg: () => ST.map((s, i) => `<g data-k="s${i}"><rect x="${20 + i * 45}" y="${262 - i * 52}" width="${480 - i * 45}" height="${52}" fill="${['#dce9f2', '#c4dcec', '#a5c9e1', '#7fb2d4', '#5a9bc6'][i]}" ${sw(2.5)}/>${text(400 , 294 - i * 52, s, { size: 16, at: 'middle' })}</g>`).join('') + `<g data-k="p"><circle cy="-46" r="11" fill="#d29a6b" ${sw()}/><path d="M0 -35V-14M-10 -28H10M0 -14L-8 0M0 -14L8 0" fill="none" ${sw(5)} stroke-linecap="round"/></g>`,
  draw(q, st) { const v = st.o * 4, i = Math.min(3, Math.floor(v)), f = st.o >= 1 ? 1 : ease(seg(v - i, .3, .9)), j = i + f; move(q('p'), 44 + j * 45, 262 - j * 52 - sin(f * PI) * 14); ST.forEach((_, n) => op(q, 's' + n, n <= Math.round(j) ? 1 : .4)); },
  read: st => ST[Math.round(st.o * 4)], note: () => 'मोठे ध्येय एकदम गाठता येत नाही. <b>SMART</b>: Specific, Measurable, Achievable, Relevant, Time-bound. प्रत्येक पायरीला <b>तारीख</b> लिहा.',
  parts: [],
};
/* ---------- time: urgent and important ---------- */
const TK = [['उद्या परीक्षा', 0], ['रोज व्यायाम', 1], ['सतत येणारे फोन', 2], ['रील्स पाहणे', 3], ['मशीन बंद पडले', 0], ['नवीन कौशल्य', 1]], BX = [[150, 66], [385, 66], [150, 176], [385, 176]];
SC.matrix = {
  en: 'Urgent and important', mr: 'कोणते काम आधी?', vb: 520, ...timed(15),
  svg: () => [['आत्ताच करा', '#f7d2cb'], ['वेळ ठरवा', '#cdeed6'], ['दुसऱ्याला द्या', '#fbe7c4'], ['टाळा', '#e3e7ea']].map(([t, c], i) => `<rect x="${35 + (i % 2) * 235}" y="${30 + (i >> 1) * 112}" width="231" height="108" rx="6" fill="${c}" ${sw()}/>${text(BX[i][0], BX[i][1] - 14, t, { size: 17, fill: '#52616e' })}`).join('') + `${text(150, 20, 'तातडीचे', { size: 15 })}${text(385, 20, 'तातडीचे नाही', { size: 15 })}<text transform="translate(24 84) rotate(-90)" font-size="14" font-weight="700" text-anchor="middle" fill="${INK}">महत्त्वाचे</text><text transform="translate(24 196) rotate(-90)" font-size="14" font-weight="700" text-anchor="middle" fill="${INK}">महत्त्वाचे नाही</text>` + TK.map(([t], i) => `<g data-k="t${i}"><rect x="-78" y="-15" width="156" height="30" rx="15" fill="#fff" ${sw()}/>${text(0, 6, t, { size: 15 })}</g>`).join(''),
  draw(q, st) { const n = [0, 0, 0, 0]; TK.forEach(([, b], i) => { const r = n[b]++, v = seg(st.u, i * 2.2 + .8, i * 2.2 + 1.8), wait = st.u < i * 2.2; move(q('t' + i), lerp(260, BX[b][0], ease(v)), lerp(296, BX[b][1] + 12 + r * 34, ease(v))); op(q, 't' + i, wait ? 0 : 1); }); },
  read: st => { const i = Math.min(5, Math.floor(st.u / 2.2)); return TK[i][0]; }, note: () => 'दोन प्रश्न विचारा: <b>महत्त्वाचे आहे का? तातडीचे आहे का?</b> यशस्वी माणूस सर्वात जास्त वेळ <b>हिरव्या</b> चौकोनात देतो.',
  buttons: [['r', () => 'पुन्हा पाहा', st => { st.u = 0; }]], parts: [],
};
/* ---------- message passed on ---------- */
const WM = [['25 mm पाईप, 3 नग', '25 mm पाईप, 3', '20 mm पाईप 3', '20 mm चे 30!'], ['25 mm पाईप, 3 नग', '25 mm, 3 नग, बरोबर?', '25 mm, 3 नग, बरोबर?', '25 mm, 3 नग ✓']];
SC.whisper = {
  en: 'A message passed on', mr: 'निरोप कसा बदलतो?', vb: 520, ...timed(11, 2),
  svg: () => ['#7a4a2a', '#2f7fbf', '#a8325a', '#1f6b4f'].map((c, i) => bust('p' + i, 70 + i * 127, 236, c)).join('') + `<path data-k="ar" fill="none" stroke="${AMB}" stroke-width="5" stroke-dasharray="4 10" stroke-linecap="round"/>` + [0, 1, 2, 3].map(i => `<g data-k="b${i}"><rect x="${[6, 100, 214, 330][i]}" y="${i % 2 ? 24 : 96}" width="184" height="44" rx="12" data-k="r${i}" ${sw()}/>${text([98, 192, 306, 422][i], i % 2 ? 52 : 124, '', { k: 'x' + i, size: 16 })}<path d="M${70 + i * 127} ${i % 2 ? 70 : 142}V206" stroke="#8d9aa5" stroke-width="2.500" stroke-dasharray="4 5"/></g>`).join('') + text(260, 316, '', { k: 'res', size: 20 }),
  draw(q, st) { const u = st.u; for (let i = 0; i < 4; i++) { op(q, 'b' + i, seg(u, .4 + i * 2, .9 + i * 2)); q('x' + i).textContent = WM[st.k][i]; const bad = !st.k && i > 1; q('r' + i).setAttribute('fill', bad ? '#fde0da' : i === 3 ? '#dff5e3' : '#fff'); q('p' + i + 'm').setAttribute('d', u > 7.5 ? st.k ? 'M-6 8Q0 15 6 8' : 'M-6 12Q0 6 6 12' : 'M-6 9Q0 12 6 9'); } const j = Math.min(2, Math.floor(u / 2 - .6)); q('ar').setAttribute('d', j >= 0 && u < 7 ? `M${98 + j * 127} 236H${168 + j * 127}` : ''); q('res').textContent = u > 7.5 ? st.k ? 'बरोबर साहित्य आले' : 'चुकीचे साहित्य, पैसे वाया' : ''; q('res').setAttribute('fill', st.k ? OKC : BAD); },
  buttons: pick(['फक्त ऐकले', 'परत बोलून खात्री']), read: st => st.k ? 'Repeat back' : 'निरोप बदलला', note: st => st.k ? 'प्रत्येकाने ऐकलेले <b>परत बोलून दाखवले</b>. चूक लगेच कळते. मापे नेहमी <b>लिहून</b> घ्या.' : 'अर्धवट ऐकले, अंदाज केला, आणि चौथ्या माणसापर्यंत <b>निरोपच बदलला</b>.',
  parts: [],
};
/* ---------- saving with interest ---------- */
const fv = (m, r, n) => { const i = r / 1200; return m * ((1 + i) ** n - 1) / i; };
SC.saving = {
  en: 'Saving every month', mr: 'दर महिना ₹1000', vb: 520, ...slide(.3), slider: ['1 वर्ष', '20 वर्षे'], slideName: 'किती वर्षे', marks: [['5', 4 / 19], ['10', 9 / 19], ['15', 14 / 19]],
  svg: () => `<path d="M40 280H490" ${sw(3)}/>` + [['घरात ठेवले', 120, '#b9a58a'], ['RD / PPF 7%', 270, '#3f9d5f'], ['SIP 12% (जोखीम)', 420, '#2f7fbf']].map(([t, x, c], i) => `<rect data-k="b${i}" x="${x - 45}" width="90" fill="${c}" ${sw()}/>${i ? `<rect data-k="o${i}" x="${x - 45}" width="90" fill="#fff" opacity=".45"/>` : ''}${text(x, 304, t, { size: 16 })}${text(x, 0, '', { k: 'v' + i, size: 17 })}`).join(''),
  draw(q, st) { const y = 1 + Math.round(st.o * 19), n = y * 12, base = 1000 * n; [base, fv(1000, 7, n), fv(1000, 12, n)].forEach((v, i) => { const h = v * 230 / 1000000; q('b' + i).setAttribute('y', n1(280 - h)); q('b' + i).setAttribute('height', n1(h)); q('v' + i).setAttribute('y', n1(270 - h)); q('v' + i).textContent = inr(v); if (i) { const b = base * 230 / 1000000; q('o' + i).setAttribute('y', n1(280 - b)); q('o' + i).setAttribute('height', n1(b)); } }); },
  read: st => `${1 + Math.round(st.o * 19)} वर्षे`, note: st => st.o < .4 ? 'सुरुवातीला फरक छोटा दिसतो. <b>लवकर सुरुवात</b> आणि दर महिना सातत्य महत्त्वाचे.' : 'फिका भाग म्हणजे <b>तुमचे पैसे</b>, गडद भाग <b>व्याज</b>. व्याजावरही व्याज मिळते (compound interest). SIP मध्ये नफ्याची <b>हमी नसते</b>.',
  parts: [],
};
/* ---------- loan: bank and moneylender ---------- */
SC.loan = {
  en: 'Bank loan and moneylender', mr: '₹50,000 चे कर्ज', vb: 520, ...slide(.2), slider: ['0 महिने', '24 महिने'], slideName: 'महिने', marks: [['6', .25], ['12', .5], ['18', .75]],
  svg: () => `<path d="M60 20V280H500" fill="none" ${sw(3)}/><path d="M60 199H500" stroke="#8d9aa5" stroke-width="2" stroke-dasharray="6 6"/>${text(20, 205, '50K', { size: 15 })}${text(20, 124, '100K', { size: 15 })}${text(20, 43, '150K', { size: 15 })}<path data-k="s" fill="none" stroke="${BAD}" stroke-width="6"/><path data-k="b" fill="none" stroke="${OKC}" stroke-width="6"/>${text(0, 0, '', { k: 'st', size: 17, fill: BAD, at: 'end' })}${text(0, 0, '', { k: 'bt', size: 17, fill: OKC, at: 'end' })}${text(280, 308, 'परत न केल्यास देणे', { size: 15 })}`,
  draw(q, st) { const M = st.o * 24, X = m => 60 + m * 18, Y = v => 280 - v * .00162, s = m => 50000 * 1.05 ** m, b = m => 50000 * 1.01 ** m, P = f => { let d = ''; for (let m = 0; m <= M + .01; m += .5) d += (d ? 'L' : 'M') + n1(X(m)) + ' ' + n1(Y(f(m))); return d || 'M60 199'; }; q('s').setAttribute('d', P(s)); q('b').setAttribute('d', P(b)); const x = Math.max(250, X(M)); move(q('st'), x, Y(s(M)) - 14 - (M < 5 ? 14 : 0)); move(q('bt'), x, Y(b(M)) + 36); q('st').textContent = 'सावकार ' + inr(s(Math.round(M))); q('bt').textContent = 'बँक ' + inr(b(Math.round(M))); },
  read: st => `${Math.round(st.o * 24)} महिने`, note: () => 'सावकार म्हणतो "फक्त <b>5% महिना</b>". ते वर्षाला जवळपास <b>80%</b> होते. बँक 12% वर्षाला. कर्जाआधी विचारा: <b>महिन्याला की वर्षाला?</b>',
  parts: [],
};
/* ---------- salary slip ---------- */
SC.salary = {
  en: 'Gross and in-hand salary', mr: 'पगार किती हातात येतो?', vb: 520, ...slide(0, .3), slider: ['0 दिवस', '10 दिवस'], slideName: 'बिनपगारी रजा',
  svg: () => `<rect x="20" y="16" width="480" height="300" rx="10" fill="#fff" ${sw(2.5)}/><rect x="20" y="16" width="480" height="36" rx="10" fill="${BLUE}"/>${text(260, 41, 'SALARY SLIP (नमुना)', { size: 18, fill: '#fff' })}` + [['Basic + DA', 'a'], ['HRA व भत्ते', 'h'], ['PF 12%', 'p'], ['ESI 0.75%', 'e']].map(([t, k], i) => `${text(40, 84 + i * 34, t, { size: 18, at: 'start' })}<rect data-k="r${k}" x="190" y="${68 + i * 34}" height="20" rx="4" fill="${i > 1 ? '#e0705f' : '#58a9e0'}"/>${text(480, 84 + i * 34, '', { k: 'v' + k, size: 18, at: 'end', fill: i > 1 ? BAD : INK })}`).join('') + `<path d="M36 200H484" ${sw(2)}/><rect x="36" y="216" width="448" height="84" rx="10" fill="#dff5e3" ${sw()}/>${text(56, 266, 'हातात (Net)', { size: 21, at: 'start' })}${text(466, 270, '', { k: 'net', size: 32, at: 'end', fill: OKC })}`,
  draw(q, st) { const f = 1 - Math.round(st.o * 10) / 26, a = 10000 * f, h = 5000 * f, p = a * .12, e = (a + h) * .0075; [['a', a], ['h', h], ['p', p], ['e', e]].forEach(([k, v]) => { q('r' + k).setAttribute('width', n1(Math.max(4, v * .018))); q('v' + k).textContent = (k === 'p' || k === 'e' ? '− ' : '') + inr(v); }); q('net').textContent = inr(a + h - p - e); },
  read: st => `कामाचे दिवस ${26 - Math.round(st.o * 10)}`, note: () => 'Gross मधून <b>PF आणि ESI</b> कापतात. PF वाया जात नाही: कंपनीही तेवढेच भरते, <b>ते तुमचेच</b> आहे. ESI मधून उपचार मिळतात. मुलाखतीत विचारा: <b>"in-hand किती?"</b>',
  parts: [],
};
/* ---------- UPI: paying and being cheated ---------- */
SC.upi = {
  en: 'UPI payment and fraud', mr: 'UPI: PIN कधी?', vb: 520, ...timed(9, 2),
  svg: () => { const ph = (x, k, n) => `<rect x="${x}" y="40" width="130" height="230" rx="16" fill="#22303b" ${sw(3)}/><rect x="${x + 8}" y="56" width="114" height="198" rx="6" fill="#fff"/>${text(x + 65, 298, n, { size: 18 })}${[0, 1, 2].map(i => text(x + 65, 92 + i * 34, '', { k: k + i, size: 16 })).join('')}`; return ph(30, 'a', 'तुम्ही') + ph(360, 'b', '') + `${text(425, 298, '', { k: 'bn', size: 18 })}<path d="M170 160H350" stroke="#8d9aa5" stroke-width="4" stroke-dasharray="6 8"/><g data-k="c"><circle r="21" fill="#f7c948" ${sw(2.5)}/>${text(0, 8, '₹', { size: 23 })}</g>${text(260, 60, '', { k: 'm', size: 18 })}<g data-k="pin">${[0, 1, 2, 3].map(i => `<circle cx="${62 + i * 22}" cy="214" r="7" data-k="d${i}" fill="${BLUE}"/>`).join('')}</g>`; },
  draw(q, st) {
    const u = st.u, k = st.k, T = (id, s) => { q(id).textContent = s; }; T('bn', k ? 'ठग' : 'दुकानदार');
    T('a0', k ? (u > 1.5 ? '₹5000 मिळवा!' : '') : u > .5 ? 'QR स्कॅन' : ''); T('a1', k ? (u > 1.5 ? 'PIN टाका' : '') : u > 1.5 ? '₹200' : ''); T('a2', u > 2.6 ? 'UPI PIN' : ''); T('b0', k ? (u > .4 ? '"लॉटरी लागली"' : '') : ''); T('b1', u > 6.4 ? k ? '₹5000' : '₹200' : ''); T('b2', u > 6.4 ? 'मिळाले' : '');
    for (let i = 0; i < 4; i++) op(q, 'd' + i, u > 3 + i * .35 ? 1 : .12); op(q, 'pin', u > 2.6 ? 1 : 0); const v = ease(seg(u, 4.8, 6.4)); move(q('c'), lerp(180, 340, v), 160); op(q, 'c', u > 4.6 && u < 6.6 ? 1 : 0); T('m', u > 4.6 ? k ? 'पैसे गेले!' : 'पैसे दिले' : ''); q('m').setAttribute('fill', k ? BAD : OKC);
  },
  buttons: pick(['दुकानात पैसे देणे', 'फसवणूक']), read: st => st.k ? 'PIN = पैसे जातात' : 'बरोबर वापर', note: st => st.k ? 'पैसे <b>घेण्यासाठी PIN कधीच लागत नाही</b>. फसवणूक झाली तर लगेच <b>1930</b> वर फोन करा आणि बँकेला कळवा.' : 'PIN टाकला म्हणजे पैसे <b>तुमच्या खात्यातून जातात</b>. PIN, OTP कोणालाही सांगू नका. दुकानदाराचे <b>नाव तपासा</b>.',
  parts: [],
};
/* ---------- gig work and ratings ---------- */
SC.gig = {
  en: 'Work through an app', mr: 'ॲपवरचे काम आणि रेटिंग', vb: 520, ...timed(12, 2),
  svg: () => `<rect x="20" y="20" width="170" height="290" rx="18" fill="#22303b" ${sw(3)}/><rect x="30" y="38" width="150" height="254" rx="6" fill="#fff"/>${text(105, 66, 'माझे काम', { size: 18 })}${[0, 1, 2, 3].map(i => `<g data-k="j${i}"><rect x="38" y="${80 + i * 50}" width="134" height="42" rx="8" fill="#eef5fb" ${sw(1.5)}/>${text(105, 106 + i * 50, ['नळ दुरुस्ती ₹300', 'पंखा बसवणे ₹400', 'वायरिंग ₹900', 'पूर्ण घर ₹4000'][i], { size: 14 })}</g>`).join('')}${text(355, 60, 'रेटिंग', { size: 19 })}${[0, 1, 2, 3, 4].map(i => text(275 + i * 40, 106, '★', { k: 's' + i, size: 40 })).join('')}${text(355, 146, '', { k: 'n', size: 26 })}<path d="M240 285H480" ${sw(3)}/>${[0, 1, 2, 3].map(i => `<rect data-k="e${i}" x="${256 + i * 56}" width="40" fill="#3f9d5f" ${sw()}/>`).join('')}${text(360, 310, 'कमाई: आठवडा 1 ते 4', { size: 16 })}`,
  draw(q, st) { const w = Math.min(4, st.u / 2.6), R = st.k ? [4.2, 4.5, 4.7, 4.9] : [4, 3.4, 2.9, 2.5], E = st.k ? [18, 40, 70, 112] : [18, 14, 8, 3], i = Math.min(3, Math.floor(w)), r = R[i]; for (let n = 0; n < 5; n++) q('s' + n).setAttribute('fill', n < Math.round(r) ? AMB : '#d5dbe0'); q('n').textContent = r.toFixed(1); for (let n = 0; n < 4; n++) { const h = E[n] * ease(clamp(w - n)); q('e' + n).setAttribute('y', n1(284 - h)); q('e' + n).setAttribute('height', n1(h)); op(q, 'j' + n, (st.k ? n <= i : n <= Math.max(0, 1 - i)) ? 1 : .1); } st.r = r; },
  buttons: pick(['उशीर, निष्काळजी', 'वेळेवर, नीट काम']), read: st => `${(st.r || 4).toFixed(1)} ★`, note: st => st.k ? 'वेळेवर जा, स्वच्छ काम करा, हसून बोला. <b>रेटिंग वाढले की मोठी कामे</b> मिळतात.' : 'रेटिंग कमी झाले की ॲप <b>काम देणेच कमी करते</b>. ॲपमध्ये रेटिंग हाच तुमचा रिझ्युमे.',
  parts: [],
};
/* ---------- greenhouse effect ---------- */
SC.warm = {
  en: 'Greenhouse effect', mr: 'पृथ्वी का तापते?', vb: 520, ...slide(.3), slider: ['CO₂ कमी', 'CO₂ जास्त'], slideName: 'हवेतील CO₂',
  svg: () => `<rect width="520" height="330" rx="8" fill="#12304a"/><circle cx="60" cy="46" r="34" fill="#ffcf4a"/><path data-k="sk" d="M0 160Q260 60 520 160V330H0Z"/><path d="M360 262V196H380V262ZM396 262V180H416V262Z" fill="#8d99a3" ${sw()}/><path d="M0 270Q260 210 520 270V330H0Z" fill="#4f9a58" ${sw(2)}/>` + Array.from({ length: 22 }, (_, i) => `<circle data-k="c${i}" cx="${18 + (i * 181) % 484}" cy="${152 + (i * 29) % 58 - 40 * sin(((i * 181) % 484) / 484 * PI)}" r="7" fill="#c9d2d9" stroke="#52616e"/>`).join('') + [0, 1, 2, 3, 4].map(i => `<circle data-k="s${i}" r="6" fill="#ffe27a"/><circle data-k="h${i}" r="7" fill="#ff7a4a"/>`).join('') + `<rect x="452" y="24" width="24" height="120" rx="12" fill="#fff" ${sw(2.5)}/><circle cx="464" cy="146" r="18" fill="#d8352a" ${sw(2.5)}/><rect data-k="t" x="458" width="12" fill="#d8352a"/>`,
  draw(q, st) { const c = st.o; q('sk').setAttribute('fill', `rgb(${Math.round(lerp(110, 226, c))},${Math.round(lerp(178, 150, c))},${Math.round(lerp(220, 112, c))})`); for (let i = 0; i < 22; i++) op(q, 'c' + i, i < 3 + c * 19 ? .9 : 0); for (let i = 0; i < 5; i++) { const v = (st.ph * .3 + i / 5) % 1, gx = 120 + i * 70, gy = 248; move(q('s' + i), lerp(70, gx, v), lerp(60, gy, v)); const back = i < Math.round(1 + c * 3.4), w = (st.ph * .3 + i / 5 + .4) % 1, up = back ? w < .5 ? w * 2 : 2 - 2 * w : w; move(q('h' + i), gx + w * 40, lerp(gy, back ? 150 : -20, up)); } const h = 30 + c * 76; q('t').setAttribute('y', n1(140 - h)); q('t').setAttribute('height', n1(h)); },
  read: st => st.o < .35 ? 'समतोल' : st.o < .7 ? 'तापमान वाढते' : 'धोकादायक', note: st => st.o < .4 ? 'पिवळे: सूर्यकिरण. लाल: जमिनीची उष्णता. ती <b>अवकाशात परत</b> जाते, म्हणून समतोल.' : 'कोळसा, पेट्रोल जाळले की <b>CO₂ चे पांघरूण</b> जाड होते. उष्णता अडकते आणि परत खाली येते. <b>उष्णतेच्या लाटा, अवकाळी पाऊस</b>.',
  parts: [],
};
/* ---------- one thing leads to another ---------- */
const DM = [['प्लास्टिक', 'गटारात'], ['गटार', 'तुंबले'], ['पाणी', 'साचले'], ['डास', 'वाढले'], ['डेंग्यू', 'झाला'], ['काम बुडाले', 'पगार गेला']];
SC.domino = {
  en: 'Cause and effect', mr: 'एका गोष्टीचा दुसरीवर परिणाम', vb: 560, ...timed(9, 2),
  svg: () => `<path d="M10 270H550" ${sw(4)}/>` + DM.map((_, i) => `<g data-k="d${i}"><rect x="-9" y="-120" width="18" height="120" rx="3" fill="${['#2f7fbf', '#3f8f8f', '#5a9bc6', '#8a6db1', '#c0603f', '#c62828'][i]}" ${sw(2.5)}/></g>`).join('') + DM.map(([a, b], i) => `<g data-k="l${i}">${text(54 + i * 82, i % 2 ? 40 : 82, a, { size: 16 })}${text(54 + i * 82, i % 2 ? 59 : 101, b, { size: 16 })}</g>`).join('') + `<g data-k="h"><circle r="20" fill="${AMB}" ${sw(3)}/></g>${text(270, 306, '', { k: 'm', size: 19 })}`,
  draw(q, st) { const u = st.u, stop = st.k ? 1 : 6; for (let i = 0; i < 6; i++) { const a = i < stop ? ease(seg(u, 1 + i * .75, 2 + i * .75)) : 0; q('d' + i).setAttribute('transform', `translate(${46 + i * 78} 268) rotate(${n1(a * (i === 5 ? 88 : st.k ? 14 : 48))})`); op(q, 'l' + i, i < stop && u > 1.3 + i * .75 ? 1 : .15); } move(q('h'), st.k ? 108 : lerp(-30, 22, seg(u, 0, 1)), st.k ? 170 : 170); q('m').textContent = st.k ? u > 2 ? 'साखळी इथेच थांबली' : '' : u > 6 ? 'एक पिशवी, सहा परिणाम' : ''; q('m').setAttribute('fill', st.k ? OKC : BAD); },
  buttons: pick(['पिशवी गटारात टाकली', 'साखळी तोडली']), read: st => st.k ? 'गटार साफ ठेवले' : 'साखळी चालू', note: st => st.k ? 'जितक्या <b>लवकर साखळी तोडाल</b>, तितके स्वस्त. गटार साफ ठेवणे हा सर्वात सोपा उपाय.' : 'सर्व गोष्टी <b>एकमेकांशी जोडलेल्या</b>. छोटी चूक शेवटी तुमच्याच पगारावर येते.',
  parts: [],
};
/* ---------- sorting waste ---------- */
const WS = [['🍌', 0], ['📦', 1], ['🔋', 2], ['🥬', 0], ['🧴', 1], ['💡', 2]];
SC.waste = {
  en: 'Sorting waste', mr: 'कचरा वेगळा करा', vb: 520, ...timed(13, 2),
  svg: () => `<rect x="10" y="80" width="500" height="16" rx="8" fill="#52616e" ${sw()}/>${[20, 180, 340, 500].map(x => `<circle cx="${x}" cy="88" r="11" fill="#9aa7b1" ${sw()}/>`).join('')}` + [['ओला', '#3f9d5f', 95], ['सुका', '#2f7fbf', 260], ['घातक', '#c62828', 425]].map(([t, c, x], i) => `<path d="M${x - 58} 190H${x + 58}L${x + 46} 296H${x - 46}Z" fill="${c}" ${sw(3)} data-k="b${i}"/>${text(x, 254, t, { size: 21, fill: '#fff', k: 'n' + i })}`).join('') + WS.map(([e], i) => `<text data-k="w${i}" font-size="36" text-anchor="middle">${e}</text>`).join('') + text(260, 322, '', { k: 'm', size: 17 }),
  draw(q, st) { let c = 0; WS.forEach(([, b], i) => { const v = st.u - i * 1.8, B = st.k ? b : 1, x = [95, 260, 425][B], tx = (x + 30) / 200, X = Math.min(x, -30 + Math.max(0, v) * 200), f = seg(v, tx, tx + .5); q('w' + i).setAttribute('x', n1(X)); q('w' + i).setAttribute('y', n1(lerp(74, 196, f * f))); op(q, 'w' + i, v < 0 || f >= 1 ? 0 : 1); if (f >= 1) c++; }); [0, 1, 2].forEach(i => op(q, 'n' + i, 1)); q('m').textContent = c < 6 ? '' : st.k ? 'खत, पुनर्वापर, सुरक्षित विल्हेवाट' : 'सर्व खराब, डंपिंग ग्राउंडला'; q('m').setAttribute('fill', st.k ? OKC : BAD); st.c = c; },
  buttons: pick(['सर्व एकत्र', 'वेगळा केला']), read: st => `${st.c || 0} / 6 वस्तू`, note: st => st.k ? '<b>ओला</b>: खत. <b>सुका</b>: भंगार, पैसेही मिळतात. <b>घातक</b>: बॅटरी, ट्यूब, तेलाची चिंधी वेगळी.' : 'एकत्र टाकला की चांगला कागद, प्लास्टिकही <b>खराब होते</b>. बॅटरीतील रसायन पाण्यात जाते.',
  parts: [],
};
/* ---------- wind power ---------- */
SC.wind = {
  en: 'Wind turbine', mr: 'वाऱ्यापासून वीज', vb: 520, ...slide(.5), slider: ['0 m/s', '30 m/s'], slideName: 'वारा', init: () => ({ o: .4, goal: .4, ph: 0, a: 0, w: 0 }), step(st, dt) { st.ph += dt; const v = st.o * 30, T = v < 3 || v > 25 ? 0 : Math.min(1, .25 + (v - 3) / 11); st.w += clamp(T * 2.6 - st.w, -dt * 2, dt * 2); st.a += st.w * dt; },
  svg: () => `<rect width="520" height="330" rx="8" fill="#dcecf6"/><path d="M0 290Q160 262 320 286T520 280V330H0Z" fill="#7fb56f" ${sw()}/>${[0, 1, 2, 3, 4].map(i => `<path data-k="g${i}" d="M0 0Q30 -10 60 0T120 0" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round"/>`).join('')}<path d="M192 284L198 120H210L216 284Z" fill="#f4f6f8" ${sw(2.5)}/><g data-k="r" >${[0, 120, 240].map(a => `<path transform="rotate(${a})" d="M-5 0Q-13 -40 0 -100Q8 -40 5 0Z" fill="#fff" ${sw(2.5)}/>`).join('')}</g><circle cx="204" cy="118" r="11" fill="#c9d2d9" ${sw(2.5)}/><path d="M214 278H380" stroke="${AMB}" stroke-width="4"/><path data-k="f" d="M214 278H380" stroke="#fff" stroke-width="3" stroke-dasharray="4 14"/><path d="M380 282V230L420 200L460 230V282Z" fill="#f2e2c4" ${sw(2.5)}/><rect data-k="wi" x="404" y="236" width="32" height="26" ${sw()}/>${text(420, 60, '', { k: 'p', size: 26, fill: BLUE })}`,
  draw(q, st) { const p = st.w / 2.6; q('r').setAttribute('transform', `translate(204 118) rotate(${n1(st.a * 57.3 % 360)})`); for (let i = 0; i < 5; i++) { const x = (st.ph * (20 + st.o * 260) + i * 130) % 640 - 120; move(q('g' + i), x, 36 + i * 42); op(q, 'g' + i, st.o > .04 ? .9 : 0); } q('f').setAttribute('stroke-dashoffset', n1(-st.ph * 50 * p)); op(q, 'f', p > .05 ? 1 : 0); q('wi').setAttribute('fill', p > .1 ? '#ffd84a' : '#5b6670'); q('p').textContent = Math.round(p * 100) + '% वीज'; },
  read: st => `वारा ${Math.round(st.o * 30)} m/s`, note: st => { const v = st.o * 30; return v < 3 ? 'वारा कमी, पंखा <b>थांबलेला</b>. म्हणून सोलर, बॅटरी यांची जोड लागते.' : v > 25 ? 'वादळ! सुरक्षेसाठी <b>ब्रेक</b> लावून पंखा थांबवतात.' : 'वारा पाते फिरवतो, पाते <b>जनरेटर</b> फिरवतात. इंधन नाही, धूर नाही. <b>फिटर, इलेक्ट्रिशियन, वेल्डर</b> यांना यात काम आहे.'; },
  parts: [],
};
})();
