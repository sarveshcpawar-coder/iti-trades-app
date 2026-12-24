/* Moving cut-sections of plumbing valves. The engine is anim.js; load it first. */
(() => {
const { SC, h: { INK, WATER, EMPTY, clamp, lerp, n1, lines, pipe, text, arrow, thread, setFlow, move, turnWheel, wheel } } = KAnim;

/* ---------- the drawings ---------- */
const slide = () => ({ o: 0, goal: 0, ph: 0 });
/* Plays closed, half, open, closed. */
const autoSlide = (st, t) => { const c = t % 11; st.goal = c < 1 ? 0 : c < 4 ? .3 : c < 7.8 ? 1 : 0; };

SC.gate = {
  en: 'Gate valve', mr: 'गेट व्हॉल्व्ह', init: slide, auto: autoSlide, turns: 5,
  flow: st => 1 - (1 - clamp(st.o)) ** 2,
  svg: p => {
    const cy = 230;
    return pipe(p, -10, 150, cy, 36) + pipe(p, 340, 150, cy, 36) +
      `<path d="M128 170H196V112H214V84H266V112H284V170H352V290H128Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.5" stroke-linejoin="round"/>` +
      `<path d="M128 194H214V120H266V194H352V266H266V274H214V266H128Z" fill="${EMPTY}" stroke="${INK}" stroke-width="2"/>` +
      `<rect x="-10" y="194" width="230" height="72" fill="${WATER}"/>` +
      `<g data-k="wet"><rect x="215" y="121" width="50" height="152" fill="${WATER}"/><rect x="260" y="194" width="230" height="72" fill="${WATER}"/></g>` +
      `<rect x="222" y="86" width="36" height="24" fill="#4b3a2a"/><path d="M222 94h36M222 102h36" stroke="#a58b6b" stroke-width="2"/>` +
      `<rect x="216" y="68" width="48" height="18" rx="3" fill="url(#${p}br)" stroke="${INK}" stroke-width="2"/>` +
      `<rect x="234" y="34" width="12" height="166" fill="url(#${p}st)" stroke="${INK}" stroke-width="1.5"/>${thread(234, 12, 124, 198)}` + lines(6) +
      `<g data-k="eddy" fill="none" stroke="#fff" stroke-width="2.4" stroke-dasharray="9 8"><ellipse cx="300" cy="212" rx="20" ry="10"/><ellipse cx="345" cy="216" rx="15" ry="8"/></g>` +
      `<g data-k="gate"><path d="M219 190H261L255 273H225Z" fill="url(#${p}gt)" stroke="${INK}" stroke-width="2.5" stroke-linejoin="round"/><path d="M219 190H261" stroke="#fff3cf" stroke-width="2"/></g>` +
      wheel(p) + arrow(18, 160) + text(62, 165, 'पाणी', { at: 'start' });
  },
  draw(q, st, t) {
    const o = st.o, f = this.flow(st), shaky = o > .04 && o < .6, dx = shaky ? Math.sin(t * 70) * 1.3 : 0;
    move(q('gate'), dx, -78 * o); turnWheel(q, 34, o * this.turns * 6.283);
    q('wet').setAttribute('opacity', n1(clamp(o * 8)));
    q('eddy').setAttribute('opacity', shaky ? .85 : 0); q('eddy').setAttribute('stroke-dashoffset', n1(-t * 60));
    const gap = 72 * clamp(o * 78 / 72), ds = [];
    for (let i = 0; i < 6; i++) { const y = 200 + i * 12, yg = 266 - gap + (i + .5) / 6 * gap; ds.push(`M-10 ${y}H120C190 ${y} 195 ${n1(yg)} 240 ${n1(yg)}S330 ${n1(lerp(yg, y, .55))} 400 ${y}H490`); }
    setFlow(q, ds, f, st.ph);
  },
  read: st => `≈ ${n1(st.o * 5)} फेरे`,
  note: st => st.o < .03 ? 'गेट खाली सीटवर बसले. पाणी पूर्ण <b>बंद</b>.' : st.o < .6 ? '<b class="bad">अर्धवट उघडा ठेवू नका!</b> गेट थरथरते, भोवरे होतात आणि सीट झिजते.' : st.o < .97 ? 'गेट वर सरकत आहे. रस्ता मोकळा होतोय.' : 'गेट पूर्ण वर. पाणी <b>सरळ रेषेत</b>, अडथळा जवळजवळ नाही.',
  parts: [['Hand wheel', 'हँड व्हील', 'फिरवून स्पिंडल फिरवतात. उजवीकडे (clockwise) = बंद.', () => [165, 34]],
    ['Spindle', 'स्पिंडल', 'याच्या आट्यांवर (threads) गेट वर-खाली सरकते. इथे स्पिंडल जागेवरच फिरते.', () => [240, 122]],
    ['Gland packing', 'ग्लँड पॅकिंग', 'स्पिंडलजवळून होणारी गळती थांबवते. गळल्यास ग्लँड नट हलका घट्ट करा; तरी गळल्यास पॅकिंग बदला.', () => [206, 98]],
    ['Gate (wedge)', 'गेट / वेज', 'पाचरीसारखी पट्टी. खाली येऊन पाण्याचा रस्ता अडवते.', st => [240, 235 - 78 * st.o]],
    ['Body', 'बॉडी', 'गनमेटल, पितळ किंवा कास्ट आयर्नची.', () => [160, 180]]],
};

SC.globe = {
  en: 'Globe valve', mr: 'ग्लोब व्हॉल्व्ह', init: slide, auto: autoSlide, turns: 4,
  flow: st => clamp(st.o) * .7,
  svg: p => pipe(p, -10, 150, 230, 36) + pipe(p, 340, 150, 230, 36) +
    `<path d="M128 170H172Q182 160 196 156V112H214V84H266V112H284V156Q298 160 308 170H352V290H308Q240 326 172 290H128Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.5" stroke-linejoin="round"/>` +
    `<path data-k="cav" d="M128 194H176Q190 174 208 170V120H272V170Q290 174 304 194H352V266H304Q240 318 176 266H128Z" fill="${EMPTY}" stroke="${INK}" stroke-width="2"/>` +
    `<path d="M-10 194H176L212 232H268L304 268Q240 318 176 266H-10Z" fill="${WATER}"/>` +
    `<path data-k="wet" d="M176 194Q190 174 209 171V121H271V171Q290 174 304 194H490V266H304L268 232H212Z" fill="${WATER}"/>` +
    lines(6) +
    `<path d="M166 188L182 184L216 221V239H206L166 203Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2" stroke-linejoin="round"/><path d="M264 221V239L300 276L314 272V258L276 221Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2" stroke-linejoin="round"/>` +
    `<g data-k="disc"><rect x="234" y="40" width="12" height="164" fill="url(#${p}st)" stroke="${INK}" stroke-width="1.5"/>${thread(234, 12, 74, 150)}<rect x="208" y="202" width="64" height="14" rx="3" fill="url(#${p}gt)" stroke="${INK}" stroke-width="2"/><rect x="212" y="216" width="56" height="5" fill="#222"/></g>` +
    `<rect x="222" y="86" width="11" height="24" fill="#4b3a2a"/><rect x="247" y="86" width="11" height="24" fill="#4b3a2a"/><path d="M216 68H233V86H216ZM247 68H264V86H247Z" fill="url(#${p}br)" stroke="${INK}" stroke-width="2"/>` +
    wheel(p) + arrow(18, 160) + text(62, 165, 'पाणी', { at: 'start' }),
  draw(q, st) {
    const o = st.o, up = 32 * o;
    move(q('disc'), 0, -up); turnWheel(q, 48 - up, o * this.turns * 6.283);
    q('wet').setAttribute('opacity', n1(clamp(o * 8)));
    const ds = [];
    for (let i = 0; i < 6; i++) {
      const y = 200 + i * 12, ya = 216 + i * 9, xs = 221 + i * 7.6, ye = 221 - (5.5 - i) / 6 * up;
      ds.push(`M-10 ${y}H110C140 ${y} 150 ${ya} 170 ${ya}C200 ${ya + 14} ${n1(xs)} 265 ${n1(xs)} 232C${n1(xs)} ${n1(ye)} ${n1(xs + 8)} ${n1(ye)} 275 ${n1(ye)}C300 ${n1(ye)} 318 ${y} 350 ${y}H490`);
    }
    setFlow(q, ds, this.flow(st), st.ph);
  },
  read: st => `≈ ${n1(st.o * 4)} फेरे`,
  note: st => st.o < .03 ? 'डिस्क सीटवर घट्ट बसली. पाणी <b>बंद</b>.' : st.o < .8 ? 'जितके फिरवाल तितकेच पाणी. <b class="ok">प्रवाह कमी-जास्त (throttling)</b> करण्यासाठी योग्य.' : 'पूर्ण उघडा, तरी पाण्याला <b>वर-खाली वळावे</b> लागते. म्हणून दाब जास्त कमी होतो.',
  parts: [['Hand wheel', 'हँड व्हील', 'फिरवल्यावर स्पिंडल व डिस्क दोन्ही वर-खाली होतात.', st => [165, 48 - 32 * st.o]],
    ['Spindle', 'स्पिंडल', 'डिस्कला सीटवर दाबते किंवा वर उचलते.', () => [240, 135]],
    ['Disc and washer', 'डिस्क व वॉशर', 'सीट बंद करणारा भाग. नळ गळतो तेव्हा बहुतेक वेळा वॉशर झिजलेला असतो.', st => [285, 208 - 32 * st.o]],
    ['Seat', 'सीट', 'पाणी खालून वर येते ते गोल छिद्र. डिस्क यावर बसते.', () => [200, 226]],
    ['Partition', 'आतील पडदा', 'यामुळे पाण्याचा रस्ता S आकाराचा होतो. बॉडीवरील बाणाच्या दिशेनेच बसवा.', () => [298, 262]]],
};

const lever = p => `<g data-k="lever"><path d="M-14 -13H16L30 -9H136Q146 -9 146 0Q146 9 136 9H30L16 13H-14Q-20 0 -14 -13Z" fill="url(#${p}wh)" stroke="${INK}" stroke-width="2" opacity=".62"/><circle r="9" fill="url(#${p}st)" stroke="${INK}" stroke-width="2"/></g>`;
const quarter = st => `${Math.round(st.o * 90)}° (पाव फेरा = 90°)`;
SC.ball = {
  en: 'Ball valve', mr: 'बॉल व्हॉल्व्ह', init: slide, auto: autoSlide, top: true,
  flow: st => clamp((73 - (1 - st.o) * 90) / 73) ** 1.4,
  svg: p => pipe(p, -10, 170, 175, 34) + pipe(p, 320, 170, 175, 34) +
    `<path d="M150 119H182Q240 82 298 119H330V231H298Q240 268 182 231H150Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.5" stroke-linejoin="round"/>` +
    `<rect x="-10" y="141" width="210" height="68" fill="${WATER}"/><rect x="280" y="141" width="210" height="68" fill="${EMPTY}"/><rect data-k="wet" x="280" y="141" width="210" height="68" fill="${WATER}"/>` +
    `<circle cx="240" cy="175" r="58" fill="url(#${p}bl)" stroke="${INK}" stroke-width="2.5"/>` +
    `<g data-k="ball"><path d="M-46.500 -34H46.500A57.500 57.500 0 0 1 46.500 34H-46.500A57.500 57.500 0 0 1 -46.500 -34Z" fill="${WATER}" stroke="${INK}" stroke-width="2"/></g>` + lines(5) +
    `<g fill="#fff" stroke="${INK}" stroke-width="1.6"><path d="M178 128h15l-7 13h-8ZM178 222h15l-7 -13h-8ZM302 128h-15l7 13h8ZM302 222h-15l7 -13h8Z"/></g>` +
    lever(p) + arrow(18, 108) + text(62, 113, 'पाणी', { at: 'start' }) + text(470, 316, 'वरून पाहिलेला छेद', { at: 'end', size: 14, fill: '#526676' }),
  draw(q, st) {
    const th = (1 - st.o) * 90, f = this.flow(st), rad = Math.PI / 180, R = 57;
    move(q('ball'), 240, 175, -th); move(q('lever'), 240, 175, -th);
    q('wet').setAttribute('opacity', n1(clamp(f * 14)));
    const half = Math.max(0, 36.6 - th / 2), dx = Math.cos(th * rad) * 32, dy = -Math.sin(th * rad) * 32, ds = [];
    for (let i = 0; i < 5; i++) {
      const u = (i - 2) / 2.6, y = 175 + (i - 2) * 13, a = (th / 2 + u * half) * rad, b = (-th / 2 + u * half) * rad;
      const lx = 240 - R * Math.cos(a), ly = 175 + R * Math.sin(a), rx = 240 + R * Math.cos(b), ry = 175 + R * Math.sin(b);
      ds.push(`M-10 ${y}H120C155 ${y} ${n1(lx - 22)} ${n1(ly)} ${n1(lx)} ${n1(ly)}C${n1(lx + dx)} ${n1(ly + dy)} ${n1(rx - dx)} ${n1(ry - dy)} ${n1(rx)} ${n1(ry)}C${n1(rx + 22)} ${n1(ry)} 325 ${y} 360 ${y}H490`);
    }
    setFlow(q, ds, f, st.ph);
  },
  read: quarter,
  note: st => st.o < .03 ? 'लिव्हर पाईपला <b>आडवा</b> = <b>बंद</b>. बॉलचे छिद्र भिंतीकडे वळले.' : st.o < .2 ? 'लिव्हर हलला, पण छिद्र अजून पाईपसमोर आलेले नाही. पाणी सुरू झालेले नाही.' : st.o < .97 ? 'थोडे फिरवले की लगेच खूप पाणी. अर्धवट ठेवल्यास <b>पांढरी सीट (PTFE)</b> झिजते.' : 'लिव्हर पाईपला <b>समांतर</b> = <b>सुरू</b>. छिद्र पाईपएवढे, अडथळा नाही.',
  parts: [['Lever', 'लिव्हर', 'पाईपला समांतर = सुरू, आडवा = बंद. लांबूनच ओळखता येते.', st => { const a = (1 - st.o) * Math.PI / 2; return [240 + 112 * Math.cos(a), 175 - 112 * Math.sin(a)]; }],
    ['Ball', 'बॉल', 'मधोमध आरपार छिद्र असलेला गुळगुळीत गोळा. 90° फिरतो.', () => [240, 222]],
    ['Seat (PTFE)', 'सीट', 'बॉलला चिकटून राहणारी टेफ्लॉनची रिंग. गळती थांबवते.', () => [186, 118]],
    ['Body', 'बॉडी', 'पितळ, PVC किंवा CPVC ची.', () => [262, 252]]],
};

SC.butterfly = {
  en: 'Butterfly valve', mr: 'बटरफ्लाय व्हॉल्व्ह', init: slide, auto: autoSlide, top: true,
  flow: st => (1 - Math.sin((1 - st.o) * Math.PI / 2)) * .93,
  svg: p => pipe(p, -10, 212, 185, 60) + pipe(p, 278, 212, 185, 60) +
    `<rect x="-10" y="125" width="250" height="120" fill="${WATER}"/><rect x="240" y="125" width="250" height="120" fill="${EMPTY}"/><rect data-k="wet" x="240" y="125" width="250" height="120" fill="${WATER}"/>` + lines(6) +
    ['M202 92H220V125H202Z', 'M260 92H278V125H260Z', 'M202 245H220V278H202Z', 'M260 245H278V278H260Z'].map(d => `<path d="${d}" fill="url(#${p}g)" stroke="${INK}" stroke-width="2"/>`).join('') +
    `<path d="M221 88H259V119H221ZM221 251H259V282H221Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.5"/><path d="M221 119H259V126H221ZM221 244H259V251H221Z" fill="#222"/>` +
    `<path d="M194 101H286M194 269H286" stroke="#5d6a75" stroke-width="6"/><path d="M192 94v14M288 94v14M192 262v14M288 262v14" stroke="${INK}" stroke-width="7"/>` +
    `<g data-k="disc"><path d="M-58 0Q-52 -7 -14 -9Q0 -15 14 -9Q52 -7 58 0Q52 7 14 9Q0 15 -14 9Q-52 7 -58 0Z" fill="url(#${p}bl)" stroke="${INK}" stroke-width="2.5"/></g>` +
    lever(p) + arrow(18, 92) + text(62, 97, 'पाणी', { at: 'start' }) + text(470, 316, 'वरून पाहिलेला छेद', { at: 'end', size: 14, fill: '#526676' }),
  draw(q, st) {
    const th = (1 - st.o) * 90, a = th * Math.PI / 180, R = 60, f = this.flow(st), g = R * (1 - Math.sin(a)), c = Math.min(R * Math.cos(a), 48), ds = [];
    move(q('disc'), 240, 185, -th); move(q('lever'), 240, 185, -th);
    q('wet').setAttribute('opacity', n1(clamp(f * 14)));
    for (let i = 0; i < 6; i++) {
      const y = 135 + i * 20, up = i < 3, k = up ? (i + .5) / 3 : (5.5 - i) / 3, yy = up ? 125 + k * g * .86 : 245 - k * g * .86, x = up ? 240 + c : 240 - c;
      ds.push(`M-10 ${y}H100C${n1(x - 70)} ${y} ${n1(x - 40)} ${n1(yy)} ${n1(x)} ${n1(yy)}C${n1(x + 45)} ${n1(yy)} ${n1(x + 60)} ${y} 400 ${y}H490`);
    }
    setFlow(q, ds, f, st.ph);
  },
  read: quarter,
  note: st => st.o < .03 ? 'डिस्क पाईपला <b>आडवी</b> = <b>बंद</b>. कडेची रबर सीट गळती थांबवते.' : st.o < .97 ? 'डिस्क वळते आणि दोन्ही बाजूंनी पाणी जाते. <b>काही प्रमाणात</b> प्रवाह नियंत्रण करता येते.' : 'पूर्ण उघडा, तरी डिस्क <b>पाण्यातच राहते</b>. म्हणून थोडा अडथळा असतोच.',
  parts: [['Lever', 'लिव्हर', 'डिस्कच्या दिशेतच असतो. मोठ्या व्हॉल्व्हला गिअर बॉक्स व हँड व्हील असते.', st => { const a = (1 - st.o) * Math.PI / 2; return [240 + 112 * Math.cos(a), 185 - 112 * Math.sin(a)]; }],
    ['Disc', 'डिस्क', 'मधल्या अक्षावर 90° फिरणारी पातळ चकती.', () => [240, 208]],
    ['Rubber seat', 'रबर सीट', 'डिस्कची कड यात दाबली जाते व गळती थांबते.', () => [240, 256]],
    ['Flange and bolts', 'फ्लँज व बोल्ट', 'पातळ बॉडी दोन फ्लँजच्या मध्ये बसते. जागा व वजन कमी.', () => [190, 86]]],
};

SC.nrv = {
  en: 'Non-return valve (NRV)', mr: 'नॉन-रिटर्न (चेक) व्हॉल्व्ह',
  init: () => ({ pump: true, fitted: true, v: 0, a: 0, lv: .35, ph: 0, imp: 0, hit: 0 }),
  auto: (st, t) => { st.pump = t % 8 < 4.5; },
  flow: st => Math.abs(st.v),
  step(st, dt) {
    const back = st.lv > .02 ? -.8 : 0, shut = st.fitted && st.a < 4;
    const goal = st.pump ? 1 : shut ? 0 : back;
    st.v += clamp(goal - st.v, -dt * 2.2, dt * 2.2);
    if (!st.pump && shut && st.v < 0) st.v = 0;
    const ga = st.v > .03 ? 80 * Math.min(1, st.v * 1.3) : 0, was = st.a;
    st.a += clamp(ga - st.a, -dt * 260, dt * 160);
    if (st.fitted && was > 1 && st.a <= 1 && !st.pump) st.hit = .7;
    st.hit = Math.max(0, st.hit - dt); st.lv = clamp(st.lv + st.v * dt * .07); st.imp += st.v * dt * 420;
  },
  svg: p => pipe(p, 60, 296, 245, 26, 10) +
    `<path d="M356 209H404V120H424V281H356Z" fill="none"/>` +
    `<path d="M350 209H372V122H382V219H350ZM350 271H424V122H434V281H350Z" fill="url(#${p}g)" stroke="${INK}" stroke-width="2"/>` +
    `<path d="M60 219H356V219H382V122H424V271H60Z" fill="${WATER}"/>` +
    `<path d="M168 209H186V168H282V209H300V281H168Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.5" stroke-linejoin="round"/><path d="M168 219H198V182H270V219H300V271H168Z" fill="${WATER}" stroke="${INK}" stroke-width="2"/><rect x="160" y="220" width="148" height="50" fill="${WATER}"/>` +
    `<g data-k="seat"><path d="M192 184H203V219H192ZM192 271H203V260H192Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2"/></g>` + lines(4) +
    `<g data-k="flap"><rect x="-4" y="0" width="9" height="66" rx="3" fill="url(#${p}gt)" stroke="${INK}" stroke-width="2.2"/><circle r="6.500" fill="url(#${p}st)" stroke="${INK}" stroke-width="2"/></g>` +
    `<g data-k="hit" stroke="#c62828" stroke-width="4" stroke-linecap="round"><path d="M176 158l-10 -12M196 152l-4 -16M216 154l6 -14"/>${text(150, 134, 'टप्!', { fill: '#c62828', size: 19 })}</g>` +
    `<circle cx="56" cy="245" r="43" fill="url(#${p}st)" stroke="${INK}" stroke-width="2.5"/><circle cx="56" cy="245" r="31" fill="${WATER}" stroke="${INK}" stroke-width="2"/><g data-k="imp"><path d="M0 0Q14 -8 12 -26M0 0Q8 14 26 12M0 0Q-14 8 -12 26M0 0Q-8 -14 -26 -12" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round"/><circle r="6" fill="${INK}"/></g>` +
    `<g><circle data-k="lamp" cx="56" cy="182" r="9" stroke="${INK}" stroke-width="2"/>${text(56, 312, 'पंप')}</g>` +
    `<rect x="336" y="22" width="134" height="100" fill="#fff" stroke="${INK}" stroke-width="3"/><rect data-k="tank" x="338" width="130" fill="${WATER}"/><path d="M382 122H424" stroke="${WATER}" stroke-width="5"/>${text(403, 16, 'वरची टाकी', { size: 14 })}` +
    `<g data-k="dir"><path d="M-20 0H16M6 -9L18 0L6 9" fill="none" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/></g>`,
  draw(q, st) {
    q('flap').style.display = q('seat').style.display = st.fitted ? '' : 'none'; move(q('flap'), 209, 198, -st.a);
    move(q('imp'), 56, 245, st.imp); q('lamp').setAttribute('fill', st.pump ? '#2fbf71' : '#d33');
    q('hit').setAttribute('opacity', st.hit > 0 ? 1 : 0);
    const h = 4 + 88 * st.lv; q('tank').setAttribute('y', n1(120 - h)); q('tank').setAttribute('height', n1(h));
    const ds = []; for (let i = 0; i < 4; i++) { const y = 226 + i * 12.5, x = 388 + i * 10; ds.push(`M95 ${y}H190Q236 ${n1(y + (st.fitted ? (3 - i) * 3 : 0))} 280 ${y}H345Q${x} ${y} ${x} 200V118`); }
    setFlow(q, ds, Math.abs(st.v), st.ph);
    const d = q('dir'); d.setAttribute('opacity', Math.abs(st.v) > .05 ? 1 : 0); d.setAttribute('stroke', st.v < 0 ? '#c62828' : '#1f8a5b'); move(d, 325, 190, st.v < 0 ? 180 : 0);
  },
  buttons: [['pump', st => st.pump ? 'पंप बंद करा' : 'पंप सुरू करा'], ['fitted', st => st.fitted ? 'NRV काढून पाहा' : 'NRV परत बसवा']],
  read: st => st.v < -.05 ? '<b class="bad">पाणी उलटे!</b>' : st.v > .05 ? 'पाणी टाकीकडे' : 'थांबलेले',
  note: st => !st.fitted && !st.pump ? (st.lv > .02 ? '<b class="bad">NRV नाही!</b> पंप बंद होताच टाकीतील पाणी उलटे येऊन पंप उलटा फिरतो. टाकी रिकामी होते.' : '<b class="bad">टाकी रिकामी झाली.</b> म्हणूनच पंपाच्या डिलिव्हरी लाईनला NRV लागतोच.') : !st.fitted ? 'NRV काढला आहे. आता <b>पंप बंद करा</b> आणि काय होते ते पाहा.' : st.pump ? 'पाण्याच्या जोराने झडप (flap) <b>आपोआप उघडते</b>. पाणी वर टाकीत जाते.' : 'पंप थांबला. उलटे येणारे पाणीच झडप <b>बंद करते</b>. टाकीतील पाणी टिकून राहते.',
  parts: [['Flap (disc)', 'झडप', 'पाणी पुढे जाताना उघडते, मागे येताना सीटवर आपटून बंद होते.', st => { const a = st.a * Math.PI / 180; return [209 + 44 * Math.sin(a), 198 + 44 * Math.cos(a)]; }],
    ['Hinge pin', 'बिजागरी पिन', 'झडप यावर झुलते. म्हणून याला swing check valve म्हणतात.', () => [232, 160]],
    ['Seat', 'सीट', 'झडप यावर टेकते. कचरा अडकल्यास पाणी मागे गळते.', () => [184, 296]],
    ['Arrow on body', 'बॉडीवरील बाण', 'बाण पाण्याच्या दिशेनेच हवा. उलटा बसवल्यास पाणी जाणारच नाही.', () => [325, 190]]],
};

SC.float = {
  en: 'Float valve', mr: 'फ्लोट (बॉल) व्हॉल्व्ह',
  init: () => ({ tap: false, bad: false, yw: 262, yb: 224, in: 1, ph: 0, over: 0 }),
  auto: (st, t) => { st.tap = t % 14 > 7.5; },
  flow: st => st.in,
  step(st, dt) {
    const goal = st.bad ? 224 : clamp(st.yw - 6, 148, 224);
    st.yb += clamp(goal - st.yb, -dt * 60, dt * 60);
    st.in = clamp((st.yb - 150) / 34);
    st.yw = clamp(st.yw - st.in * dt * 26 + (st.tap && st.yw < 290 ? dt * 17 : 0), 140, 291);
    st.over = st.yw <= 141 && st.in > 0 ? 1 : 0;
  },
  svg: p => `<path d="M70 84V304H424V84" fill="none" stroke="${INK}" stroke-width="16"/><path d="M70 84V304H424V84" fill="none" stroke="#5b6b78" stroke-width="11"/>` +
    `<rect x="76" y="80" width="342" height="218" fill="#f7fafc"/><rect data-k="water" x="76" width="342" fill="${WATER}" opacity=".85"/>` +
    pipe(p, -10, 96, 112, 13, 7) + `<rect x="-10" y="99" width="150" height="26" fill="${WATER}"/>` +
    `<path d="M84 86H172V138H158V125H140V138H128V125H84V99H84Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.2" stroke-linejoin="round"/><path d="M84 99H160V125H84Z" fill="${WATER}"/>` +
    `<rect data-k="jet" y="124" fill="${WATER}"/>` +
    `<rect data-k="plug" y="101" width="18" height="22" rx="3" fill="#222"/>` +
    `<g data-k="arm"><rect x="0" y="-4" width="150" height="8" rx="4" fill="url(#${p}br)" stroke="${INK}" stroke-width="2"/><rect x="-5" y="-22" width="10" height="26" rx="3" fill="url(#${p}br)" stroke="${INK}" stroke-width="2"/></g><circle data-k="pin" cx="180" cy="126" r="6" fill="url(#${p}st)" stroke="${INK}" stroke-width="2"/>` +
    `<g data-k="fball"><circle r="28" fill="url(#${p}fl)" stroke="${INK}" stroke-width="2.500"/><path data-k="crack" d="M-14 -20L-4 -6L-12 4L2 16" fill="none" stroke="#fff" stroke-width="4"/></g>` +
    `<path d="M414 128H480V136H414ZM414 156H480V148H414Z" fill="url(#${p}g)" stroke="${INK}" stroke-width="1.800"/><rect data-k="ov" x="410" y="136" width="80" height="12" fill="${WATER}"/>${text(452, 120, 'ओव्हरफ्लो', { size: 13 })}` +
    `<path d="M414 262H480V270H414ZM414 294H480V286H414Z" fill="url(#${p}g)" stroke="${INK}" stroke-width="1.800"/><rect data-k="out" x="410" y="270" width="80" height="16" fill="${WATER}"/><g data-k="tapv"><rect x="-4" y="-15" width="8" height="30" rx="3" fill="url(#${p}wh)" stroke="${INK}" stroke-width="2"/></g>${text(452, 252, 'नळाकडे', { size: 13 })}` +
    text(30, 82, 'पुरवठा', { size: 14 }) + lines(1),
  draw(q, st, t) {
    const ang = Math.asin((st.yb - 126) / 150), bx = 180 + 150 * Math.cos(ang), wob = st.in > .02 && !st.bad ? Math.sin(t * 5) * 1.2 : 0;
    q('water').setAttribute('y', n1(st.yw)); q('water').setAttribute('height', n1(298 - st.yw));
    q('arm').setAttribute('transform', `translate(180 126) rotate(${n1(ang * 57.3)})`); move(q('fball'), bx, st.yb + wob);
    q('plug').setAttribute('x', n1(140 + 20 * (1 - st.in) - 8 + 8 * st.in - 6 * (1 - st.in))); q('crack').style.display = st.bad ? '' : 'none';
    const w = 16 * st.in; q('jet').setAttribute('x', n1(149 - w / 2)); q('jet').setAttribute('width', n1(w)); q('jet').setAttribute('height', n1(Math.max(0, st.yw - 124)));
    q('ov').setAttribute('opacity', st.over); q('out').setAttribute('opacity', st.tap && st.yw < 290 ? 1 : 0); move(q('tapv'), 446, 278, st.tap ? 90 : 0);
    setFlow(q, [`M-10 112H118Q149 112 149 140V${n1(st.yw)}`], st.in, st.ph);
  },
  buttons: [['tap', st => st.tap ? 'नळ बंद करा' : 'नळ उघडा (पाणी वापरा)'], ['bad', st => st.bad ? 'नवा गोळा बसवा' : 'गोळा फोडून पाहा']],
  read: st => st.in < .02 ? 'पुरवठा बंद' : 'टाकी भरत आहे',
  note: st => st.over ? '<b class="bad">ओव्हरफ्लो!</b> फुटलेल्या गोळ्यात पाणी शिरले, तो तरंगत नाही, म्हणून पुरवठा बंदच होत नाही.' : st.bad ? 'गोळ्याला चीर गेली. तो <b>बुडाला</b>. आता पाण्याची पातळी पाहत राहा.' : st.in < .02 ? 'टाकी भरली. गोळा वर आला आणि त्याने पुरवठा <b>आपोआप बंद</b> केला.' : st.tap ? 'पाणी वापरले की पातळी व गोळा खाली येतो आणि व्हॉल्व्ह <b>आपोआप उघडतो</b>.' : 'पाणी भरत आहे. पाण्यासोबत <b>गोळा वर</b> जात आहे.',
  parts: [['Float ball', 'गोळा (फ्लोट)', 'पोकळ प्लास्टिक किंवा तांब्याचा. पाण्यावर तरंगतो.', st => [180 + 150 * Math.cos(Math.asin((st.yb - 126) / 150)), st.yb]],
    ['Lever arm', 'दांडा', 'गोळ्याची हालचाल व्हॉल्व्हपर्यंत पोहोचवतो. पातळी बदलण्यासाठी तो सेट करतात.', st => [250, 126 + (st.yb - 126) * .47]],
    ['Plunger and washer', 'प्लंजर व वॉशर', 'दांड्याने दाबल्यावर पाण्याचे छिद्र बंद करतो. वॉशर झिजल्यास पाणी थेंबथेंब सुरू राहते.', () => [140, 72]],
    ['Overflow pipe', 'ओव्हरफ्लो पाईप', 'व्हॉल्व्ह बिघडल्यास जास्तीचे पाणी सुरक्षित बाहेर नेतो.', () => [400, 142]]],
};

SC.relief = {
  en: 'Pressure relief valve', mr: 'प्रेशर रिलीफ (सेफ्टी) व्हॉल्व्ह', init: slide, slider: ['कमी दाब', 'जास्त दाब'], slideName: 'दाब बदला', marks: [['2 bar', .2], ['5 bar', .5], ['8 bar', .8]],
  auto: (st, t) => { const c = t % 11; st.goal = c < 2 ? .2 : c < 4.5 ? .5 : c < 8.5 ? .85 : .3; },
  flow: st => clamp((st.o * 10 - 6) / 2.5),
  svg: p => pipe(p, -10, 212, 268, 26, 10) + pipe(p, 278, 212, 268, 26, 10) +
    `<path d="M196 232H190V60H222V44H258V60H290V126H400V194H290V232H284V304H196Z" fill="url(#${p}h)" stroke="${INK}" stroke-width="2.500" stroke-linejoin="round"/>` +
    `<path d="M204 72H276V138H400V182H276V204H204Z" fill="${EMPTY}" stroke="${INK}" stroke-width="2"/><path d="M-10 242H216V204H264V242H490V294H-10Z" fill="${WATER}"/><path data-k="hot" d="M-10 242H216V204H264V242H490V294H-10Z" fill="#c62828"/>` +
    `<path data-k="wet" d="M204 160H276V138H400V182H276V204H204Z" fill="${WATER}"/>` + lines(4) +
    `<path data-k="spring" fill="none" stroke="#3f4d59" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"/><path data-k="spring2" fill="none" stroke="#dfe7ed" stroke-width="1.600" stroke-linejoin="round"/>` +
    `<rect x="233" y="22" width="14" height="52" fill="url(#${p}st)" stroke="${INK}" stroke-width="1.800"/>${thread(233, 14, 24, 72)}<rect x="212" y="72" width="56" height="8" fill="url(#${p}br)" stroke="${INK}" stroke-width="1.800"/>` +
    `<g data-k="disc"><rect x="236" y="164" width="8" height="28" fill="url(#${p}st)"/><rect x="210" y="190" width="60" height="10" rx="2" fill="url(#${p}gt)" stroke="${INK}" stroke-width="2"/><rect x="213" y="199" width="54" height="5" fill="#222"/></g>` +
    `<path d="M86 232V162" stroke="#75828d" stroke-width="11"/><circle cx="86" cy="118" r="50" fill="#fff" stroke="${INK}" stroke-width="4"/>` +
    [...Array(11)].map((_, i) => { const a = (-210 + i * 24) * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return `<path d="M${n1(86 + 45 * c)} ${n1(118 + 45 * s)}L${n1(86 + 37 * c)} ${n1(118 + 37 * s)}" stroke="${i >= 6 ? '#c62828' : INK}" stroke-width="${i % 2 ? 2 : 3}"/>` + (i % 2 ? '' : text(n1(86 + 27 * c), n1(118 + 27 * s + 4), i, { size: 11, fill: i >= 6 ? '#c62828' : INK })); }).join('') +
    `<g data-k="needle"><path d="M-8 0H36" stroke="#c62828" stroke-width="3.500" stroke-linecap="round"/><circle r="5" fill="${INK}"/></g>${text(86, 152, 'bar', { size: 12 })}` + text(438, 128, 'बाहेर', { size: 14 }),
  draw(q, st, t) {
    const f = this.flow(st), up = f > 0 ? 6 + 18 * f + Math.sin(t * 40) * .8 : 0;
    move(q('disc'), 0, -up); move(q('needle'), 86, 118, -210 + st.o * 240 + Math.sin(t * 9) * .8);
    let d = 'M222 82'; const y2 = 188 - up; for (let i = 1; i <= 9; i++) d += `L${i % 2 ? 260 : 220} ${n1(82 + (y2 - 82) * i / 9)}`;
    q('spring').setAttribute('d', d); q('spring2').setAttribute('d', d);
    q('wet').setAttribute('opacity', n1(clamp(f * 8))); q('hot').setAttribute('opacity', (clamp(st.o - .3) * .5).toFixed(2));
    const ds = []; for (let i = 0; i < 4; i++) { const x = 257 - i * 11, y = 176 - (i * 8 + 3), e = 205 - (i + .5) / 4 * up; ds.push(`M20 ${288 - i * 12}H150Q${x} ${288 - i * 12} ${x} 215Q${x} ${n1(e)} 268 ${n1(e)}Q284 ${n1(lerp(e, y, .5))} 300 ${y}H410`); }
    setFlow(q, ds, f, st.ph);
  },
  read: st => `दाब ${n1(st.o * 10)} bar`,
  note: st => { const f = SC.relief.flow(st); return f > 0 ? '<b class="bad">दाब मर्यादेपेक्षा जास्त!</b> पाण्याने स्प्रिंग दाबली, व्हॉल्व्ह उघडला आणि जास्तीचे पाणी बाहेर गेले. पाईप व टाकी वाचली.' : 'स्प्रिंग डिस्कला खाली दाबून ठेवते. दाब मर्यादेत (इथे उदाहरणासाठी 6 bar), व्हॉल्व्ह <b>बंद</b>.'; },
  parts: [['Adjusting screw', 'ॲडजस्टिंग स्क्रू', 'स्प्रिंग किती घट्ट ते ठरवतो, म्हणजेच उघडण्याचा दाब. कधीही आवळून बंद करू नका.', () => [262, 32]],
    ['Spring', 'स्प्रिंग', 'डिस्कला सीटवर दाबून ठेवते.', () => [240, 125]],
    ['Disc', 'डिस्क', 'दाब वाढला की वर उचलली जाते.', st => [285, 196 - 24 * SC.relief.flow(st)]],
    ['Outlet', 'बाहेर जाण्याचा मार्ग', 'गरम पाणी सुरक्षित जागी, खालच्या दिशेने न्या. हे तोंड कधीही बंद करू नका.', () => [350, 160]]],
};
})();
