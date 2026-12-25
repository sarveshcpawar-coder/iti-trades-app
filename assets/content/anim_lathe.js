/* Moving drawings of a centre lathe. The engine is anim.js; load it first. */
(() => {
const { SC, h: { INK, clamp, n1, text, thread, move } } = KAnim;
const RAD = Math.PI / 180, sin = Math.sin, cos = Math.cos;
const PAINT = '#5b93a8';
/* Extra colours; ids start with the drawing's own prefix. */
const more = p => `<defs>
<linearGradient id="${p}sh" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7d8a95"/><stop offset=".3" stop-color="#fbfdfe"/><stop offset=".6" stop-color="#bcc8d1"/><stop offset="1" stop-color="#5f6c77"/></linearGradient>
<linearGradient id="${p}cs" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4b5660"/><stop offset=".3" stop-color="#aab6bf"/><stop offset=".65" stop-color="#7a8791"/><stop offset="1" stop-color="#3b454e"/></linearGradient>
<linearGradient id="${p}pt" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8dbccd"/><stop offset="1" stop-color="#3f7288"/></linearGradient>
<linearGradient id="${p}tl" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#33404b"/><stop offset=".5" stop-color="#8f9da8"/><stop offset="1" stop-color="#2b353e"/></linearGradient>
</defs>`;
const rect = (x, y, w, h, fill, o = '') => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${fill}" stroke="${INK}" stroke-width="2" ${o}/>`;
const both = '<path d="M-26 0H26M-16 -9L-27 0L-16 9M16 -9L27 0L16 9" fill="none" stroke="#c62828" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>';

/* ---------- 1. the whole machine from the front ---------- */
SC.lathe = {
  en: 'Centre lathe', mr: 'सेंटर लेथ', vb: 560,
  init: () => ({ run: true, feed: true, w: 0, sp: 0, x: 330, dir: -1 }),
  auto: (st, t) => { st.run = t % 16 < 13; st.feed = t % 16 > 2; },
  step(st, dt) {
    st.sp += clamp((st.run ? 1 : 0) - st.sp, -dt * 1.5, dt * 1.5); st.w += st.sp * dt * 7;
    if (st.feed) { st.x += st.dir * st.sp * dt * 26; if (st.x < 206) st.dir = 1; if (st.x > 330) st.dir = -1; st.x = clamp(st.x, 205, 331); }
  },
  svg: p => more(p) +
    rect(112, 258, 72, 62, `url(#${p}pt)`, 'rx="4"') + rect(470, 258, 72, 62, `url(#${p}pt)`, 'rx="4"') + `<path d="M184 292H470" stroke="${INK}" stroke-width="8"/>` +
    rect(100, 228, 446, 32, `url(#${p}cs)`) + `<path d="M150 233H546" stroke="#e6edf2" stroke-width="4"/>` +
    rect(18, 86, 134, 174, `url(#${p}pt)`, 'rx="10"') + rect(30, 70, 110, 18, PAINT, 'rx="5"') +
    [[48, 120], [48, 212], [112, 212]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="11" fill="#dfe8ee" stroke="${INK}" stroke-width="2"/><path d="M${x} ${y}L${x + 14} ${y - 15}" stroke="#b3231b" stroke-width="6" stroke-linecap="round"/>`).join('') +
    `<rect x="70" y="164" width="60" height="26" rx="4" fill="#fff" stroke="${INK}" stroke-width="2"/>` + text(100, 182, 'rpm', { size: 13 }) +
    rect(150, 262, 330, 9, `url(#${p}sh)`) + `<g data-k="ls"></g>` + rect(150, 277, 330, 7, `url(#${p}sh)`) +
    rect(152, 104, 34, 92, `url(#${p}cs)`, 'rx="4"') + `<g data-k="jaws">${'<rect x="150" width="48" height="15" rx="3" fill="#dbe4ea" stroke="' + INK + '" stroke-width="1.8"/>'.repeat(3).replace(/^/, '')}</g>` +
    rect(196, 136, 212, 28, `url(#${p}sh)`) + `<path data-k="spin" fill="none" stroke="#44515c" stroke-width="2"/>` +
    `<g data-k="tail"><path d="M408 150L424 141V159Z" fill="#cfd9e0" stroke="${INK}" stroke-width="2"/>` + rect(424, 139, 26, 22, `url(#${p}sh)`) + `<path d="M446 122H512V178L524 228H436L446 178Z" fill="url(#${p}pt)" stroke="${INK}" stroke-width="2"/>` + rect(512, 143, 12, 14, '#cfd9e0') + rect(524, 122, 9, 56, `url(#${p}wh)`, 'rx="4"') + rect(470, 104, 9, 20, `url(#${p}wh)`, 'rx="3"') + `</g>` +
    `<g data-k="car">` + rect(0, 214, 96, 18, `url(#${p}cs)`, 'rx="3"') + `<path d="M4 232H92V290Q92 296 86 296H10Q4 296 4 290Z" fill="url(#${p}pt)" stroke="${INK}" stroke-width="2"/>` +
    rect(26, 200, 46, 14, '#b9c6cf') + rect(30, 188, 38, 12, '#dbe4ea') + `<path d="M45 166L49 153L53 166Z" fill="#222"/>` + rect(33, 164, 32, 24, `url(#${p}tl)`, 'rx="2"') + rect(45, 154, 8, 12, '#33404b') +
    `<g data-k="hw"><circle cx="28" cy="262" r="17" fill="none" stroke="#b3231b" stroke-width="6"/><path d="M28 245V279M11 262H45" stroke="#b3231b" stroke-width="4"/><circle cx="28" cy="249" r="5" fill="${INK}"/></g><path d="M70 246L82 262" stroke="${INK}" stroke-width="7" stroke-linecap="round"/><circle cx="49" cy="208" r="4" fill="${INK}"/></g>`,
  draw(q, st) {
    [...q('jaws').children].forEach((j, i) => { const a = st.w + i * 2.094, y = 150 + 34 * sin(a); j.setAttribute('y', n1(y - 7)); j.setAttribute('opacity', cos(a) > -.2 ? 1 : 0); });
    let d = ''; for (let i = 0; i < 4; i++) { const a = st.w + i * 1.571; if (cos(a) > 0) d += `M198 ${n1(150 + 13 * sin(a))}H406`; } q('spin').setAttribute('d', d);
    d = ''; const s = (st.w * 3) % 9; for (let x = 150 + s; x < 480; x += 9) d += `M${n1(x)} 271l4 -9`; q('ls').innerHTML = `<path d="${d}" stroke="#44515c" stroke-width="2"/>`;
    move(q('car'), st.x, 0); q('hw').setAttribute('transform', `rotate(${n1((331 - st.x) * -4)} 28 262)`);
  },
  buttons: [['run', st => st.run ? 'मशीन बंद करा' : 'मशीन सुरू करा'], ['feed', st => st.feed ? 'पॉवर फीड बंद' : 'पॉवर फीड सुरू']],
  read: st => st.run ? 'जॉब फिरतो' : 'थांबलेले',
  note: st => !st.run ? 'मशीन बंद. जॉब लावणे, मोजणे व साफ करणे <b>याच वेळी</b> करा.' : st.feed ? '<b>जॉब फिरतो</b> आणि <b>टूल सरकते</b>. म्हणून गोल आकार तयार होतो. कॅरेज फीड शाफ्टमुळे आपोआप सरकते.' : 'जॉब फिरतो आहे. फीड बंद, त्यामुळे कॅरेज <b>थांबलेले</b>. हाताने हँड व्हील फिरवूनही सरकवता येते.',
  parts: [['Headstock', 'हेडस्टॉक', 'डाव्या बाजूला पक्का. आत मेन स्पिंडल व गिअर. जॉब फिरवतो व वेग बदलतो.', () => [60, 104]],
    ['Chuck', 'चक', 'जॉब घट्ट पकडून फिरवतो.', () => [170, 122]],
    ['Tool post', 'टूल पोस्ट', 'कटिंग टूल पकडते. टॉप स्लाइडवर बसते.', st => [st.x + 49, 176]],
    ['Carriage', 'कॅरेज', 'सॅडल, क्रॉस स्लाइड, टॉप स्लाइड, टूल पोस्ट व एप्रन मिळून. बेडवर डावीकडे-उजवीकडे सरकते.', st => [st.x + 82, 222]],
    ['Apron', 'एप्रन', 'कॅरेजचा पुढचा भाग. आत फीडची यंत्रणा व हाफ नट.', st => [st.x + 58, 280]],
    ['Tailstock', 'टेलस्टॉक', 'लांब जॉबला दुसऱ्या टोकाने आधार. यात ड्रिल, रीमरही लावतात.', () => [480, 162]],
    ['Bed', 'बेड', 'मशीनचा पाया. कास्ट आयर्नचा, कारण तो कंपने शोषतो. यावर सरकण्याचे मार्ग (ways) असतात.', () => [440, 244]],
    ['Lead screw', 'लीड स्क्रू', 'आट्या असलेला लांब दांडा. फक्त थ्रेड कापताना वापरतात.', () => [200, 266]],
    ['Feed shaft', 'फीड शाफ्ट', 'नेहमीच्या टर्निंगसाठी कॅरेजला आपोआप फीड देतो.', () => [200, 283]]],
};

/* ---------- 2. the slides from above ---------- */
const MOVES = {
  car: ['कॅरेज', 'कॅरेज', '<b>कॅरेज</b> बेडवर जॉबच्या <b>समांतर</b> सरकते. लांबीचे (plain) टर्निंग असे होते.', 'Longitudinal'],
  cross: ['क्रॉस स्लाइड', 'क्रॉस स्लाइड', '<b>क्रॉस स्लाइड</b> जॉबच्या <b>काटकोनात</b> पुढे-मागे. काप किती खोल (depth of cut) ते देते, फेसिंग करते.', 'Cross'],
  top: ['टॉप स्लाइड', 'टॉप स्लाइड', '<b>टॉप स्लाइड (compound rest)</b> कोनात वळवता येते. आखूड <b>टेपर</b> यानेच काढतात.', 'Angular'],
  tail: ['टेलस्टॉक', 'टेलस्टॉक', '<b>टेलस्टॉक</b> बेडवर सरकवून लॉक करतात. मग हँड व्हीलने सेंटर किंवा ड्रिल पुढे येते.', 'Support'],
};
const pick = k => [k, () => MOVES[k][0], st => { st.m = k; }, st => st.m === k];
SC.slides = {
  en: 'Lathe slides', mr: 'लेथच्या स्लाइड्स', vb: 560,
  init: () => ({ m: 'car', car: 0, cross: 0, top: 0, tail: 0, sw: 0, k: 0 }),
  auto: (st, t) => { st.m = Object.keys(MOVES)[Math.floor(t / 5) % 4]; },
  step(st, dt) {
    st.k += dt; const w = (1 - cos(st.k * 2.2)) / 2;
    for (const m of ['car', 'cross', 'top', 'tail']) st[m] += clamp((st.m === m ? w : 0) - st[m], -dt * 2, dt * 2);
    st.sw += clamp((st.m === 'top' ? 32 : 0) - st.sw, -dt * 60, dt * 60);
  },
  svg: p => more(p) + rect(120, 62, 430, 26, `url(#${p}cs)`) + rect(120, 160, 430, 26, `url(#${p}cs)`) + `<path d="M124 75H546M124 173H546" stroke="#e6edf2" stroke-width="4"/>` +
    rect(-6, 36, 122, 176, `url(#${p}pt)`, 'rx="8"') + rect(116, 70, 34, 108, `url(#${p}cs)`, 'rx="4"') + rect(144, 84, 22, 20, '#dbe4ea') + rect(144, 144, 22, 20, '#dbe4ea') +
    rect(160, 104, 200, 40, `url(#${p}sh)`) + `<path d="M8 124H380" stroke="#c62828" stroke-width="1.500" stroke-dasharray="14 5 3 5"/>` +
    `<g data-k="tail"><path d="M362 124L384 112V136Z" fill="#cfd9e0" stroke="${INK}" stroke-width="2"/>` + rect(384, 111, 34, 26, `url(#${p}sh)`) + rect(416, 84, 92, 80, `url(#${p}pt)`, 'rx="8"') + rect(508, 114, 10, 20, '#cfd9e0') + rect(518, 96, 10, 56, `url(#${p}wh)`, 'rx="4"') + `</g>` +
    `<g data-k="car"><path d="M0 52H112V96H92V152H112V232H0V152H20V96H0Z" fill="url(#${p}cs)" stroke="${INK}" stroke-width="2" opacity=".96"/>` + rect(6, 232, 100, 18, PAINT, 'rx="3"') +
    `<g data-k="cross">` + rect(24, 128, 64, 104, '#b9c6cf', 'rx="3"') + rect(50, 232, 12, 34, `url(#${p}st)`) + rect(30, 264, 52, 11, `url(#${p}wh)`, 'rx="5"') +
    `<g data-k="sw"><circle cx="0" cy="0" r="27" fill="#8f9da8" stroke="${INK}" stroke-width="2"/><g data-k="top">` + rect(-20, -22, 40, 62, '#e3eaef', 'rx="3"') + rect(-4, 40, 8, 18, `url(#${p}st)`) + rect(-16, 56, 32, 9, `url(#${p}wh)`, 'rx="4"') + `<path d="M-5 -46L4 -40V-10H-5Z" fill="#222"/>` + rect(-16, -20, 32, 32, `url(#${p}tl)`, 'rx="3"') + `<circle cx="0" cy="-4" r="6" fill="#dbe4ea" stroke="${INK}"/></g></g></g></g>` +
    `<g data-k="arr">${both}</g>` + text(550, 316, 'वरून पाहताना', { at: 'end', size: 14, fill: '#526676' }) + text(52, 28, 'हेडस्टॉक', { size: 14 }) + text(300, 28, 'मागची बाजू', { size: 13, fill: '#526676' }) + text(60, 316, 'ऑपरेटर इकडे', { size: 13, fill: '#526676' }),
  draw(q, st) {
    const cx = 236 - 60 * st.car, cy = 14 - 14 * st.cross;
    move(q('car'), cx, 0); move(q('cross'), 0, cy); move(q('sw'), 56, 176, -st.sw); move(q('top'), 0, 12 - 14 * st.top); move(q('tail'), 34 * (1 - st.tail) * (st.m === 'tail' ? 1 : 0), 0);
    const a = { car: [cx + 56, 292, 0], cross: [cx + 132, 252, 90], top: [cx + 112, 204, 90 - st.sw], tail: [462, 200, 0] }[st.m]; move(q('arr'), ...a);
  },
  buttons: Object.keys(MOVES).map(pick),
  read: st => MOVES[st.m][3] + ' movement', note: st => MOVES[st.m][2],
  parts: [['Saddle', 'सॅडल', 'H आकाराचा भाग, बेडवर बसतो व सरकतो.', st => [250 - 60 * st.car, 74]],
    ['Compound rest', 'टॉप स्लाइड', 'वर्तुळाकार पायावर 360° वळवता येते.', st => [292 - 60 * st.car, 190]],
    ['Tool post', 'टूल पोस्ट', 'टूलची उंची जॉबच्या मध्याइतकी ठेवा.', st => [292 - 60 * st.car, 180]],
    ['Spindle axis', 'मध्य अक्ष', 'लाल तुटक रेषा. हेडस्टॉक व टेलस्टॉक याच रेषेत हवेत.', () => [210, 124]]],
};

/* ---------- 3. three-jaw and four-jaw chucks ---------- */
SC.chuck = {
  en: 'Chucks', mr: 'चक', slider: ['सैल', 'घट्ट'], slideName: 'चावी फिरवा', marks: [['सैल करा', 0], ['घट्ट करा', 1]],
  init: () => ({ o: 0, goal: 0, four: false, key: true, run: false, a: 0, v: 0, ph: 0, warn: 0 }),
  auto: (st, t) => { const c = t % 24; st.four = c >= 12; const k = c % 12; if (k < .5) { st.key = true; st.run = false; } st.goal = k < 1 ? 0 : 1; st.key = k < 6 || k > 11.4; st.run = k > 6.5 && k < 10.5; },
  tight: st => st.o > .97,
  step(st, dt) {
    if (st.run && (st.key || !SC.chuck.tight(st))) { st.run = false; st.warn = 4; }
    st.warn = Math.max(0, st.warn - dt); if (!st.key || st.goal < .97) st.warn = st.key ? st.warn : 0;
    if (st.goal !== st.o && !st.key) st.key = true;
    st.v += clamp((st.run ? 1 : 0) - st.v, -dt * 1.2, dt * 1.2); st.a += st.v * dt * 420;
    if (!st.run && st.v === 0) st.a += clamp(Math.round(st.a / 360) * 360 - st.a, -dt * 500, dt * 500);
  },
  svg: p => more(p) + `<circle cx="205" cy="168" r="146" fill="#dfe6eb" stroke="${INK}" stroke-width="2"/><g data-k="all"><circle r="138" fill="url(#${p}bl)" stroke="${INK}" stroke-width="3"/><path data-k="scroll" fill="none" stroke="#7a5a1c" stroke-width="3" opacity=".55"/>` +
    `<g data-k="slots"></g><path data-k="job" fill="url(#${p}br)" stroke="${INK}" stroke-width="3"/><g data-k="jaws">${`<g><path d="M0 -17H22V-24H46V-28H92V28H46V24H22V17H0Z" fill="#dbe4ea" stroke="${INK}" stroke-width="2.500" stroke-linejoin="round"/><path d="M4 -8V8M32 -14V14M60 -18V18" stroke="#7d8a95" stroke-width="3"/></g>`.repeat(4)}</g>` +
    `<circle data-k="dot" cx="0" cy="-126" r="5" fill="#c62828"/></g>` +
    `<g data-k="key" transform="translate(305 68) rotate(45)"><rect x="-7" y="-58" width="14" height="64" fill="url(#${p}st)" stroke="${INK}" stroke-width="2"/><g data-k="tbar"><rect x="-38" y="-68" width="76" height="13" rx="6" fill="url(#${p}wh)" stroke="${INK}" stroke-width="2"/></g></g>` +
    text(462, 316, '', { at: 'end', size: 15, k: 'kind' }) + `<g data-k="warn"><path d="M420 96L456 160H384Z" fill="#ffd23c" stroke="${INK}" stroke-width="3" stroke-linejoin="round"/>${text(420, 152, '!', { size: 40, fill: '#c62828' })}</g>`,
  draw(q, st) {
    const n = st.four ? 4 : 3, turn = st.o * 200;
    move(q('all'), 205, 168, st.a);
    let d = ''; for (let i = 0; i <= 150; i++) { const a = i * .17 + turn * RAD, r = 40 + i * .56; d += (i ? 'L' : 'M') + n1(r * cos(a)) + ' ' + n1(r * sin(a)); }
    q('scroll').setAttribute('d', d); q('scroll').style.display = st.four ? 'none' : '';
    [...q('jaws').children].forEach((j, i) => {
      j.style.display = i < n ? '' : 'none'; const close = st.four ? clamp(st.o * 4 - i) : st.o, a = (-90 + i * 360 / n) * RAD, r = 64 - 18 * close;
      move(j, r * cos(a), r * sin(a), a / RAD);
    });
    const off = 1 - st.o;
    if (st.four) { q('job').setAttribute('d', 'M-45 -45H45V45H-45Z'); move(q('job'), 9 * off, -8 * off); }
    else { q('job').setAttribute('d', 'M-45 0A45 45 0 1 1 45 0A45 45 0 1 1 -45 0Z'); move(q('job'), 0, 10 * off); }
    q('key').style.display = st.key ? '' : 'none'; q('tbar').setAttribute('transform', `scale(${n1(cos(st.o * 22)) || .1} 1)`);
    q('kind').textContent = st.four ? '4-jaw independent' : '3-jaw self-centring'; q('warn').style.display = st.warn > 0 ? '' : 'none';
  },
  buttons: [['four', st => st.four ? '3-जॉ चक पाहा' : '4-जॉ चक पाहा', st => { st.four = !st.four; st.o = st.goal = 0; st.run = false; st.key = true; st.warn = 0; }], ['key', st => st.key ? 'चावी काढा' : 'चावी लावा', st => { if (!st.run) st.key = !st.key; }], ['run', st => st.run ? 'थांबवा' : 'मशीन सुरू करा']],
  read: st => st.run ? 'फिरत आहे' : SC.chuck.tight(st) ? 'घट्ट' : 'सैल',
  note: st => st.warn > 0 ? (SC.chuck.tight(st) ? '<b class="bad">थांबा! चावी चकमध्येच आहे.</b> मशीन सुरू झाल्यास ती गोळीसारखी उडते. आधी चावी काढा.' : '<b class="bad">थांबा! जॉब सैल आहे.</b> आधी घट्ट करा, मग चावी काढा.') : st.run ? 'जॉब घट्ट, चावी काढलेली. आता चक <b>सुरक्षित</b> फिरतो.' : SC.chuck.tight(st) && st.key ? 'जॉब घट्ट झाला. आता <b>चावी काढा</b>, मगच मशीन सुरू करा.' : st.four ? 'प्रत्येक जॉ <b>वेगवेगळा</b> सरकतो. चौकोनी, वेडेवाकडे जॉब धरता येतात, पण डायलने मध्यावर आणावे लागतात.' : 'एकच चावी, पण आतील <b>स्क्रोल</b>मुळे तिन्ही जॉ <b>एकत्र</b> सरकतात. गोल व षटकोनी जॉब आपोआप मध्यावर येतो.',
  parts: [['Jaws', 'जॉ', 'जॉबला पकडणारे. हाय कार्बन स्टीलचे, कडक केलेले.', st => { const r = 110 - 18 * (st.four ? clamp(st.o * 4) : st.o), a = (st.a - 90) * RAD; return [205 + r * cos(a), 168 + r * sin(a)]; }],
    ['Scroll / crown wheel', 'स्क्रोल', 'पाठीमागे सर्पिल आट्या असलेली चकती. फक्त 3-जॉ चकमध्ये तिन्ही जॉ एकत्र सरकवते.', () => [150, 112]],
    ['Chuck key', 'चकची चावी', 'काम झाल्याबरोबर काढा. कधीही चकमध्ये सोडू नका.', () => [345, 28]],
    ['Job', 'जॉब', 'शक्य तितका आत धरा. जास्त बाहेर राहिल्यास तो थरथरतो.', () => [205, 168]]],
};

/* ---------- 4. height of the tool ---------- */
const CR = 116, high = st => (st.o - .5) * 64;
SC.centre = {
  en: 'Tool centre height', mr: 'टूलची उंची', slider: ['मध्याखाली', 'मध्यावर'], slideName: 'टूलची उंची', marks: [['खाली', .08], ['मध्यावर', .5], ['वर', .92]],
  init: () => ({ o: .5, goal: .5, a: 0 }), auto: (st, t) => { const c = t % 12; st.goal = c < 3 ? .5 : c < 6 ? .92 : c < 7.5 ? .5 : c < 10.5 ? .08 : .5; },
  step(st, dt) { st.a += dt * 90; },
  svg: p => more(p) + `<g data-k="shake"><g data-k="job"><circle r="${CR}" fill="url(#${p}bl)" stroke="${INK}" stroke-width="3"/><path d="M-96 0H-60M96 0H60M0 -96V-60M0 96V60" stroke="#5f6c77" stroke-width="3" stroke-linecap="round"/></g></g>` +
    `<path d="M30 168H470" stroke="#c62828" stroke-width="2" stroke-dasharray="16 5 3 5"/><circle cx="180" cy="168" r="5" fill="#c62828"/>${text(462, 160, 'मध्य रेषा', { at: 'end', size: 13, fill: '#c62828' })}` +
    `<path d="M180 32A136 136 0 0 1 270 66M262 48L272 68L250 70" fill="none" stroke="#1f8a5b" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>` +
    `<path data-k="rad" stroke="#1240e0" stroke-width="2" stroke-dasharray="5 4"/>` +
    `<g data-k="tool"><path d="M0 0L46 9H170V56H16Z" fill="url(#${p}cs)" stroke="${INK}" stroke-width="2.500" stroke-linejoin="round"/><path d="M0 0L30 6L24 34L10 34Z" fill="#f0b63f" stroke="${INK}" stroke-width="2" stroke-linejoin="round"/><path data-k="chip" d="M2 -3Q26 -14 28 -34Q28 -52 12 -50Q2 -46 8 -36" fill="none" stroke="#3f5fa8" stroke-width="5" stroke-linecap="round"/></g>` +
    `<g data-k="heat" stroke="#e8590c" stroke-width="4" stroke-linecap="round"><path d="M10 40l-12 14M22 44l-4 20M0 28l-16 6"/></g>` +
    `<g transform="translate(30 272)">${text(20, -28, 'फेसिंगनंतर', { size: 13 })}<rect x="-14" y="-20" width="52" height="66" fill="url(#${p}sh)" stroke="${INK}" stroke-width="2"/><path data-k="pip" fill="url(#${p}br)" stroke="${INK}" stroke-width="2"/></g>`,
  draw(q, st, t) {
    const h = high(st), x = Math.sqrt(CR * CR - h * h), bad = Math.abs(h) > 9, sx = h < -9 ? sin(t * 60) * 2 : 0;
    move(q('shake'), 180 + sx, 168 + sx); move(q('job'), 0, 0, st.a); move(q('tool'), 180 + x, 168 - h); q('rad').setAttribute('d', `M180 168L${n1(180 + x * 1.35)} ${n1(168 - h * 1.35)}`);
    move(q('heat'), 180 + x, 168 - h); q('heat').setAttribute('opacity', h > 9 ? n1(.6 + .4 * sin(t * 20)) : 0); q('chip').setAttribute('opacity', h > 9 ? .3 : 1);
    const p = bad ? Math.min(13, Math.abs(h) * .45) : 0; q('pip').setAttribute('d', p ? `M38 ${n1(13 - p)}H52V${n1(13 + p)}H38Z` : 'M38 13Z');
  },
  read(st) { const e = Math.asin(high(st) / CR) / RAD; return `रेक ${Math.round(12 + e)}° · क्लिअरन्स ${Math.round(8 - e)}°`; },
  note: st => { const h = high(st); return h > 9 ? '<b class="bad">टूल मध्याच्या वर.</b> क्लिअरन्स कमी होतो. टूलची कड कापत नाही, पोटाचा भाग <b>घासतो</b> व तापतो.' : h < -9 ? '<b class="bad">टूल मध्याच्या खाली.</b> रेक कमी होतो. टूल जॉबखाली ओढले जाते, जॉब थरथरतो, टूल तुटू शकते.' : '<b class="ok">टूल बरोबर मध्यावर.</b> रेक व क्लिअरन्स योग्य. चिप्स सहज निघतात, फेस सपाट येतो.'; },
  parts: [['Cutting tip', 'टूलचे टोक', 'टेलस्टॉकच्या सेंटरच्या टोकाशी जुळवून उंची तपासा. कमी असल्यास टूलखाली पॅकिंग (shim) द्या.', st => { const h = high(st); return [180 + Math.sqrt(CR * CR - h * h), 168 - h]; }],
    ['Clearance', 'क्लिअरन्स', 'टूलचा पुढचा भाग व जॉब यांतील मोकळी जागा. यामुळे टूल घासत नाही.', st => { const h = high(st); return [184 + Math.sqrt(CR * CR - h * h), 200 - h]; }],
    ['Pip', 'पिप (टोक)', 'टूल मध्यावर नसल्यास फेसिंगनंतर मध्यभागी असे टोक उरते.', () => [74, 285]]],
};

/* ---------- 5. spindle speed ---------- */
const VS = [15, 25, 30, 90], dia = st => 10 + st.o * 90, rpm = st => 1000 * VS[st.vi] / (Math.PI * dia(st));
SC.speed = {
  en: 'Spindle speed', mr: 'स्पिंडल वेग', slider: ['10 mm', '100 mm'], slideName: 'जॉबचा व्यास', marks: [['20 mm', 1 / 9], ['40 mm', 1 / 3], ['80 mm', 7 / 9]],
  init: () => ({ o: 1 / 3, goal: 1 / 3, vi: 0, a: 0 }), auto: (st, t) => { const c = t % 12; st.goal = c < 4 ? 1 / 3 : c < 8 ? 7 / 9 : 1 / 9; },
  step(st, dt) { st.a += rpm(st) * dt * .9; },
  svg: p => more(p) + `<g data-k="job"><circle r="100" fill="url(#${p}br)" stroke="${INK}" stroke-width="3" vector-effect="non-scaling-stroke"/><path d="M0 0V-92" stroke="${INK}" stroke-width="5" vector-effect="non-scaling-stroke"/><circle r="8" fill="${INK}"/></g>` +
    `<path data-k="dim" stroke="#0d4a73" stroke-width="2.500" fill="none"/>${text(135, 316, '', { k: 'dt', fill: '#0d4a73', size: 17 })}` +
    `<rect x="262" y="52" width="208" height="216" rx="14" fill="#eef5fb" stroke="#0d4a73" stroke-width="2"/>${text(366, 84, 'वेग (rpm)', { size: 16, fill: '#526676' })}` +
    text(366, 118, 'n = 1000 × V ÷ (π × d)', { size: 16 }) + text(366, 150, '', { k: 'f', size: 14 }) + text(366, 212, '', { k: 'n', size: 48, fill: '#c62828' }) + text(366, 244, 'फेरे / मिनिट', { size: 15 }),
  draw(q, st) {
    const d = dia(st), r = 18 + d * 1.02; q('job').setAttribute('transform', `translate(135 158) rotate(${n1(st.a % 360)}) scale(${(r / 100).toFixed(3)})`);
    q('dim').setAttribute('d', `M${n1(135 - r)} 158V296M${n1(135 + r)} 158V296M${n1(135 - r)} 290H${n1(135 + r)}`);
    q('dt').textContent = `d = ${Math.round(d)} mm`; q('f').textContent = `= 1000 × ${VS[st.vi]} ÷ (3.14 × ${Math.round(d)})`; q('n').textContent = Math.round(rpm({ ...st, o: (Math.round(d) - 10) / 90 }));
  },
  buttons: [['vi', st => `V = ${VS[st.vi]} m/min (बदला)`, st => { st.vi = (st.vi + 1) % VS.length; }]],
  read: st => `V = ${VS[st.vi]} m/min`,
  note: st => dia(st) < 30 ? 'जॉब <b>बारीक</b>, म्हणून स्पिंडल <b>जास्त वेगाने</b> फिरवा.' : dia(st) > 60 ? 'जॉब <b>मोठा</b>, म्हणून स्पिंडल <b>हळू</b> फिरवा. नाहीतर टूलची धार जाते.' : 'कटिंग स्पीड V ही जॉब व टूलच्या धातूवर ठरते. व्यास बदलला की <b>rpm बदलतो</b>.',
  parts: [['Diameter d', 'व्यास', 'मिलिमीटरमध्ये.', () => [135, 290]], ['Cutting speed V', 'कटिंग स्पीड', 'एका मिनिटात टूलसमोरून जाणारी पृष्ठभागाची लांबी. एकक m/min.', st => [135, 158 - 18 - dia(st) * 1.02]], ['Spindle speed n', 'स्पिंडल वेग', 'मशीनवर लावायचा वेग. काढलेल्या rpm च्या जवळचा, पण कमी वेग निवडा.', () => [366, 196]]],
};

/* ---------- 6. operations: the tool really removes metal ---------- */
const X0 = 84, END = 404, AX = 146, R0 = 62, STEP = 2, N = (END - X0) / STEP + 1, seg = (u, a, b) => clamp((u - a) / (b - a));
/* Each operation: names, note, tool, stock() radius at the start, at(u) tool position,
   cut(x, tool, before) the radius left at x. */
const OPS = {
  facing: { en: 'Facing', mr: 'फेसिंग', tool: 'face', at: u => ({ x: END - 8, r: 70 - 70 * u }), cut: (x, k, r) => x >= k.x ? Math.min(r, k.r) : r,
    note: 'टूल <b>बाहेरून मध्याकडे</b> जाते. जॉबचे टोक सपाट होते. कॅरेज लॉक करा, नाहीतर फेस बहिर्गोल (convex) होतो.' },
  turning: { en: 'Plain turning', mr: 'प्लेन टर्निंग', tool: 'turn', at: u => ({ x: END + 8 - 260 * u, r: 50 }), cut: (x, k, r) => x >= k.x ? Math.min(r, k.r) : r,
    note: 'टूल जॉबच्या <b>समांतर</b> सरकते. संपूर्ण लांबीत <b>एकच व्यास</b> मिळतो.' },
  step: { en: 'Step turning', mr: 'स्टेप टर्निंग', tool: 'turn', at: u => u < .55 ? { x: END + 8 - 238 * seg(u, 0, .5), r: 50 } : { x: END + 8 - 126 * seg(u, .6, 1), r: 34 }, cut: (x, k, r) => x >= k.x ? Math.min(r, k.r) : r,
    note: 'वेगवेगळ्या लांबीत <b>वेगवेगळे व्यास</b>. पायरीच्या कोपऱ्याला <b>शोल्डर</b> म्हणतात.' },
  chamfer: { en: 'Chamfering', mr: 'चॅम्फरिंग', tool: 'cham', at: u => ({ x: END, r: 66 - 26 * seg(u, .1, .9) }), cut: (x, k, r) => Math.min(r, k.r + (END - x)),
    note: 'टोकाची <b>धारदार कड</b> (सहसा 45°) उतरवतात. बर जाते, हात कापत नाही, नट सहज बसतो.' },
  groove: { en: 'Grooving', mr: 'ग्रूव्हिंग', tool: 'groove', at: u => ({ x: 290, r: 68 - 32 * seg(u, .05, .9) }), cut: (x, k, r) => Math.abs(x - k.x) <= 9 ? Math.min(r, k.r) : r,
    note: 'टूल <b>सरळ आत</b> जाते आणि खाच पडते. टूलचा आकार तसाच खाचेचा आकार: चौकोनी, गोल किंवा V.' },
  taper: { en: 'Taper turning', mr: 'टेपर टर्निंग', tool: 'turn', at: u => ({ x: END + 8 - 200 * u, r: 32 + 30 * u }), cut: (x, k, r) => x >= k.x ? Math.min(r, 32 + 30 * (END + 8 - x) / 200) : r,
    note: 'व्यास <b>हळूहळू बदलतो</b>. टॉप स्लाइड कोनात वळवून, टेलस्टॉक सरकवून किंवा टेपर अटॅचमेंटने करतात.' },
  knurl: { en: 'Knurling', mr: 'नर्लिंग', tool: 'knurl', stock: x => x > 200 ? 54 : R0, at: u => ({ x: END - 6 - 170 * seg(u, .1, 1), r: 54 }), cut: (x, k, r) => r,
    note: 'धातू कापत नाही, <b>दाबून नक्षी</b> उमटवते. हातात घसरू नये म्हणून. वेग कमी ठेवा, तेल द्या.' },
  thread: { en: 'Thread cutting', mr: 'थ्रेडिंग', tool: 'vee', stock: x => x > 196 ? 50 : R0, at(u) { const n = Math.min(3, Math.floor(u * 4)), v = u * 4 - n; return { x: v < .75 ? END + 8 - 190 * v / .75 : END + 8 - 190 * (1 - seg(v, .78, 1)), r: v < .75 ? 50 - 3.2 * (n + 1) : 70, n, v, cutting: v < .75 }; },
    cut: (x, k, r) => k.cutting && x >= k.x ? Math.min(r, 50 - 3.2 * (k.n + 1) * (1 - Math.abs(((x - X0) % 16) / 8 - 1))) : r,
    note: '60° चे V टूल. <b>लीड स्क्रू व हाफ नट</b> कॅरेज ठराविक वेगाने ओढतात. एकदम नाही, <b>अनेक फेऱ्यांत</b> खोली वाढवतात.' },
  drill: { en: 'Drilling', mr: 'ड्रिलिंग', tool: 'drill', at: u => ({ x: END + 12 - 160 * seg(u, .05, .8) + 170 * seg(u, .84, 1), r: 0, deep: 160 * seg(u, .05, .8) - 12 }), cut: (x, k, r) => r,
    note: 'ड्रिल <b>टेलस्टॉकमध्ये</b> लावतात. ड्रिल फिरत नाही, <b>जॉब फिरतो</b>. आधी सेंटर ड्रिल करा.' },
  part: { en: 'Parting off', mr: 'पार्टिंग ऑफ', tool: 'partt', at: u => ({ x: 286, r: 68 - 70 * seg(u, .05, .8), fall: Math.max(0, u - .8) * 5 }), cut: (x, k, r) => Math.abs(x - k.x) <= 5 ? Math.min(r, Math.max(0, k.r)) : r,
    note: 'पातळ टूलने तयार भाग <b>कापून वेगळा</b> करतात. वेग कमी, कूलंट भरपूर. टूल अगदी मध्यावर हवे.' },
};
const TOOLS = p => { const t = (k, d, x = '') => `<g data-k="t_${k}"><path d="${d}" fill="url(#${p}tl)" stroke="${INK}" stroke-width="2" stroke-linejoin="round"/>${x}</g>`;
  return t('turn', 'M0 0L20 8V120H-2V20Z', `<path d="M0 0L18 7L12 24L-1 18Z" fill="#f0b63f" stroke="${INK}" stroke-width="1.500"/>`) + t('face', 'M0 0L9 -3L26 16V120H6V18Z', `<path d="M0 0L9 -3L20 9L5 18Z" fill="#f0b63f" stroke="${INK}" stroke-width="1.500"/>`) +
    t('cham', 'M-32 32L4 -4L16 12V120H-12V40Z') + t('groove', 'M-9 0H9L7 44V120H-7V44Z') + t('partt', 'M-5 0H5L4 60H12V120H-8V60H-4Z') + t('vee', 'M0 0L10 17V120H-10V17Z') +
    t('knurl', 'M-14 26H14V120H-14Z', `<rect x="-12" y="0" width="24" height="30" rx="5" fill="#cfd9e0" stroke="${INK}" stroke-width="2"/><path d="M-10 6L10 24M-10 16L2 28M0 2L11 12M10 6L-10 24M10 16L-2 28M0 2L-11 12" stroke="${INK}" stroke-width="1.500"/>`); };
const opDur = k => k === 'thread' ? 11 : 6;
const fresh = st => { st.r = new Float32Array(N).fill(R0); const s = OPS[st.op].stock; if (s) st.r.forEach((_, i) => st.r[i] = s(X0 + i * STEP)); st.raw = st.r.slice(); st.u = 0; st.hold = 0; };
const opsScene = only => ({
  en: only ? OPS[only].en : 'Lathe operations', mr: only ? OPS[only].mr : 'लेथवरील ऑपरेशन्स', vb: 560,
  init() { const st = { op: only || 'facing', w: 0 }; fresh(st); return st; },
  auto() {},
  step(st, dt) {
    st.w += dt * (st.op === 'knurl' || st.op === 'part' ? 5 : 9);
    const o = OPS[st.op];
    if (st.u < 1) {
      /* Small steps, so that a fast tool leaves no gaps. */
      const u1 = Math.min(1, st.u + dt / opDur(st.op));
      for (let s = 1; s <= 3; s++) { const k = o.at(st.u + (u1 - st.u) * s / 3); for (let i = 0; i < N; i++) st.r[i] = o.cut(X0 + i * STEP, k, st.r[i]); }
      st.u = u1;
    } else if ((st.hold += dt) > 2) { if (st.playing && !only) { const ks = Object.keys(OPS); st.op = ks[(ks.indexOf(st.op) + 1) % ks.length]; } fresh(st); }
  },
  svg: p => more(p).replace('</defs>', `<linearGradient id="${p}m" gradientUnits="userSpaceOnUse" x1="0" y1="${AX - R0}" x2="0" y2="${AX + R0}"><stop offset="0" stop-color="#75828d"/><stop offset=".3" stop-color="#ffffff"/><stop offset=".62" stop-color="#b7c4cd"/><stop offset="1" stop-color="#56636e"/></linearGradient><linearGradient id="${p}rw" gradientUnits="userSpaceOnUse" x1="0" y1="${AX - R0}" x2="0" y2="${AX + R0}"><stop offset="0" stop-color="#55483c"/><stop offset=".3" stop-color="#b39c85"/><stop offset=".62" stop-color="#8a7560"/><stop offset="1" stop-color="#443930"/></linearGradient><pattern id="${p}kn" width="9" height="9" patternUnits="userSpaceOnUse"><path d="M0 0L9 9M9 0L0 9" stroke="#3c4852" stroke-width="1.700"/></pattern><clipPath id="${p}c"><path data-k="clip"/></clipPath></defs>`) +
    rect(-8, 34, 62, 224, `url(#${p}cs)`, 'rx="5"') + `<g data-k="jaws">${`<rect x="30" width="60" height="30" rx="4" fill="#dbe4ea" stroke="${INK}" stroke-width="2"/>`.repeat(3)}</g>` +
    `<path data-k="job" fill="url(#${p}m)" stroke="${INK}" stroke-width="2.500" stroke-linejoin="round"/><path data-k="raw" fill="url(#${p}rw)"/><rect data-k="kn" y="${AX - R0}" height="${R0 * 2}" fill="url(#${p}kn)" clip-path="url(#${p}c)"/>` +
    `<path data-k="spin" fill="none" stroke="#24313c" stroke-width="2" opacity=".45" clip-path="url(#${p}c)"/><path data-k="twist" fill="none" stroke="#3c4852" stroke-width="1.800"/>` +
    `<rect data-k="hole" y="${AX - 17}" height="34" fill="#27323b" opacity=".62" stroke="#fff" stroke-width="1.800" stroke-dasharray="6 4"/>` +
    `<path data-k="off" fill="url(#${p}m)" stroke="${INK}" stroke-width="2.500"/>` +
    `<path d="M20 ${AX}H470" stroke="#c62828" stroke-width="1.500" stroke-dasharray="14 5 3 5"/>` +
    `<g data-k="drill"><path d="M0 0L14 -16H176V16H14Z" fill="url(#${p}sh)" stroke="${INK}" stroke-width="2"/><path d="M16 -15Q34 0 22 15M46 -15Q64 0 52 15M76 -15Q94 0 82 15M106 -15Q124 0 112 15M136 -15Q154 0 142 15" fill="none" stroke="#44515c" stroke-width="4"/>` + rect(170, -30, 60, 60, `url(#${p}pt)`, 'rx="6"') + `</g>` +
    `<g data-k="chips" fill="none" stroke="#3f5fa8" stroke-width="3.500" stroke-linecap="round">${'<path d="M0 0q8 -9 13 0t-7 7"/>'.repeat(7)}</g>` +
    `<g data-k="tool">${TOOLS(p)}${rect(-30, 74, 74, 90, '#aebbc5', 'rx="5"')}<circle cx="-14" cy="92" r="6" fill="${INK}"/><circle cx="28" cy="92" r="6" fill="${INK}"/></g>` +
    `<g data-k="arr"><path d="M0 0H-34M-24 -9L-36 0L-24 9" fill="none" stroke="#c62828" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/></g>` + (only ? '' : text(550, 26, '', { at: 'end', size: 19, k: 'name' })),
  draw(q, st, t) {
    const o = OPS[st.op], k = o.at(st.u), cutting = st.u < 1 && k.cutting !== false && !k.fall;
    [...q('jaws').children].forEach((j, i) => { const a = st.w + i * 2.094; j.setAttribute('y', n1(AX - 15 + 72 * sin(a))); j.setAttribute('opacity', cos(a) > -.35 ? 1 : 0); });
    const outline = (a, b) => { let top = '', bot = ''; for (let i = a; i <= b; i++) { const x = X0 + i * STEP; top += `${i === a ? 'M' : 'L'}${x} ${n1(AX - st.r[i])}`; bot = `L${x} ${n1(AX + st.r[i])}` + bot; } return a > b ? '' : top + bot + 'Z'; };
    const cutAt = st.op === 'part' && k.fall ? Math.round((286 - X0) / STEP) : 0, last = cutAt ? cutAt - 3 : N - 1, body = outline(0, last);
    q('job').setAttribute('d', body); q('clip').setAttribute('d', body);
    q('off').style.display = cutAt ? '' : 'none'; if (cutAt) { q('off').setAttribute('d', outline(cutAt + 3, N - 1)); q('off').setAttribute('transform', `translate(${n1(14 * k.fall)} ${n1(62 * k.fall * k.fall)}) rotate(${n1(9 * k.fall)} 340 ${AX})`); }
    /* The skin that no tool has touched keeps the dark colour of raw stock. */
    let raw = '', from = -1; const f = i => X0 + i * STEP;
    for (let i = 0; i <= last + 1; i++) { const un = i <= last && st.r[i] === R0; if (un && from < 0) from = i; if (!un && from >= 0) { if (i - 1 > from) raw += `M${f(from)} ${AX - R0 + 1.5}H${f(i - 1)}V${AX + R0 - 1.5}H${f(from)}Z`; from = -1; } }
    q('raw').setAttribute('d', raw);
    let d = ''; for (let i = 0; i < 5; i++) { const a = st.w + i * 1.257; if (cos(a) > 0) d += `M${X0} ${n1(AX + 58 * sin(a))}H${END}`; } q('spin').setAttribute('d', d);
    q('kn').style.display = st.op === 'knurl' ? '' : 'none'; if (st.op === 'knurl') { const x = st.u >= 1 ? 228 : k.x; q('kn').setAttribute('x', n1(x)); q('kn').setAttribute('width', n1(Math.max(0, END - x))); }
    d = ''; if (st.op === 'thread') for (let x = X0 + 8; x < END - 8; x += 16) { const i = (x - X0) / STEP; if (st.r[i] < 49.5) d += `M${x} ${n1(AX - st.r[i])}L${x + 8} ${n1(AX + st.r[i])}`; } q('twist').setAttribute('d', d);
    const drill = st.op === 'drill'; q('drill').style.display = q('hole').style.display = drill ? '' : 'none'; q('tool').style.display = drill ? 'none' : '';
    if (drill) { const deep = clamp(k.deep, 0, 148); move(q('drill'), k.x, AX); q('hole').setAttribute('x', n1(END - deep)); q('hole').setAttribute('width', n1(deep)); }
    const back = st.u >= 1 && !drill ? 24 * clamp(st.hold * 3) : 0; if (st.op === 'part') k.r = Math.max(k.r, 0);
    move(q('tool'), k.x, AX + k.r + back);
    for (const n of ['turn', 'face', 'cham', 'groove', 'partt', 'vee', 'knurl']) q('t_' + n).style.display = o.tool === n ? '' : 'none';
    const touch = cutting && st.op !== 'knurl' && k.r < 64 && st.u > .03, cx = drill ? END + 6 : k.x, cy = drill ? AX + 14 : AX + k.r;
    [...q('chips').children].forEach((c, i) => { const v = (t * 1.5 + i / 7) % 1; c.setAttribute('opacity', touch ? n1(1 - v) : 0); if (touch) move(c, cx + 8 + v * (26 + i * 7), cy - 26 * v + 90 * v * v, v * 400 + i * 60); });
    const push = ['facing', 'chamfer', 'groove', 'part'].includes(st.op); q('arr').setAttribute('opacity', st.u < 1 ? 1 : 0); push ? move(q('arr'), k.x + 66, AX + k.r + 96, 90) : drill ? move(q('arr'), k.x + 130, AX - 48) : move(q('arr'), k.x - 38, AX + k.r + 86, st.op === 'thread' && !k.cutting ? 180 : 0);
    if (!only) q('name').textContent = o.en;
  },
  buttons: only ? undefined : Object.keys(OPS).map(k => [k, () => OPS[k].mr, st => { st.op = k; fresh(st); }, st => st.op === k]),
  read: st => OPS[st.op].en, note: st => OPS[st.op].note,
  parts: [['Job', 'जॉब', 'गडद भाग = अजून न कापलेला. चकचकीत भाग = टूलने कापलेला.', () => [130, AX]], ['Tool', 'टूल', 'प्रत्येक कामासाठी टूलचा आकार वेगळा. बाजूला बाण टूलची दिशा दाखवतो.', st => { const k = OPS[st.op].at(st.u); return st.op === 'drill' ? [k.x + 30, AX] : [k.x, AX + Math.max(0, k.r) + 14]; }]],
});
SC.ops = opsScene();
for (const k in OPS) SC['op_' + k] = opsScene(k);
})();
