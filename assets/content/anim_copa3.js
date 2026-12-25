/* COPA drawings, part 3: computer, operating system, Word, PowerPoint, Excel. Needs anim.js and anim_kit.js. */
(() => {
const { SC, h: { INK, clamp, lerp } } = KAnim, { R, C, P, Ln, T, G, Ar, rnd, seg, many, mk, axes, OK, BAD, BLUE } = AK;
const NAVY = '#0d4a73', GR = '#5d6a75', ez = x => x * x * (3 - 2 * x), op = (o, s) => `<g opacity="${clamp(o).toFixed(2)}">${s}</g>`;
const M = (x, y, s, z = 14, f = INK, at = 'start') => `<text x="${x.toFixed(1)}" y="${y.toFixed(1)}" font-size="${z}" font-weight="600" fill="${f}" text-anchor="${at}" font-family="Consolas,Menlo,monospace" xml:space="preserve">${String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')}</text>`;
const win = (x, y, w, h, t, c = '#2c3e4d') => R(x, y, w, h, '#fff', { rx: 6 }) + P(`M${x} ${y + 24}V${y + 6}q0-6 6-6H${x + w - 6}q6 0 6 6V${y + 24}Z`, c) + T(x + 10, y + 17, t, 13, '#fff', 'start');
const page = (x, y, w, h) => R(x + 4, y + 4, w, h, '#c3ccd4', { w: 0 }) + R(x, y, w, h, '#fff');
const cur = (x, y) => P(`M${x} ${y}l0 20l5-5l4 9l4-2l-4-8h7Z`, '#fff', 1.8);
/* A small sheet: rows of text; o.fill(r, c) colours a cell. */
const grid = (x, y, W, H, rows, o = {}) => { let s = ''; rows.forEach((r, i) => { let X = x; r.forEach((v, j) => { s += R(X, y + i * H, W[j], H, (o.fill && o.fill(i, j)) || (i === 0 && !o.plain ? '#dbe7f1' : '#fff'), { w: 1.2, s: '#8fa3b3' }) + T(X + W[j] / 2, y + i * H + H * .68, v, o.z || 14, (o.ink && o.ink(i, j)) || INK); X += W[j]; }); }); return s; };

/* ---------- the board inside the cabinet ---------- */
const MB = [['CPU', 120, 60, 84, 84], ['RAM', 236, 44, 40, 128], ['CMOS battery', 60, 200, 36, 36], ['PCIe slot', 118, 196, 150, 20], ['SATA', 296, 196, 44, 50]];
SC.mobo = mk('Motherboard', 'मदरबोर्ड', { pk: ['CPU', 'RAM', 'CMOS', 'PCIe', 'SATA'], T: 4,
  f(st, t) {
    const b = Math.sin(t * 6) > 0, hi = MB[st.k];
    return R(30, 14, 330, 262, '#1f5d46', { rx: 8, w: 3 }) + many(7, i => Ln(`M${206 + (i % 2) * 6} ${64 + i * 14}H236M${130 + i * 10} 144V196`, '#4f9a7c', 2)) + Ln('M268 206H296M96 218H118', '#4f9a7c', 3)
      + R(34, 40, 20, 110, '#aeb9c2') + many(4, i => R(36, 46 + i * 26, 16, 18, '#58646e', { w: 1 })) + T(44, 168, 'Ports', 12, '#fff')
      + R(120, 60, 84, 84, '#e6e9ec') + R(132, 72, 60, 60, '#b9c2ca') + T(162, 108, 'CPU', 17)
      + many(2, i => R(238 + i * 20, 46, 14, 124, i ? '#0f3d2c' : '#2a7f3f') + (i ? '' : many(4, j => R(240, 54 + j * 29, 10, 20, '#15191c', { w: 0 }))))
      + C(78, 218, 17, '#cfd6dc') + T(78, 223, '3 V', 12) + R(118, 196, 150, 18, '#26333d') + R(118, 232, 100, 14, '#26333d') + many(3, i => R(298, 198 + i * 17, 40, 12, '#c0392b'))
      + R(286, 44, 60, 60, '#8d99a3') + T(316, 79, 'Chipset', 13) + R(hi[1] - 5, hi[2] - 5, hi[3] + 10, hi[4] + 10, 'none', { s: b ? '#ffd400' : '#ff9800', w: 5, rx: 6 }) + T(195, 268, 'Motherboard', 15, '#fff')
      + Ar(400, 150, hi[1] + hi[3] + 14, hi[2] + hi[4] / 2, '#d97706', 3) + T(418, 176, hi[0], 15, NAVY);
  },
  read: ['सर्व गणना, निर्णय', 'चालू कामाची मेमरी', 'तारीख-वेळ, BIOS सेटिंग', 'ग्राफिक्स / नेटवर्क कार्ड', 'SSD / HDD ची केबल'],
  note: ['CPU वर <b>heat sink + पंखा</b> असतो. मध्ये thermal paste लावतात, नाहीतर गरम होऊन संगणक बंद पडतो.', 'RAM च्या खाचेची जागा DDR3, DDR4, DDR5 मध्ये <b>वेगळी</b>. जबरदस्तीने बसवू नका.', 'तारीख सारखी चुकते? <b>CR2032 बॅटरी</b> संपली. ती बदला.', 'PCIe <b>x16</b> लांब खाच ग्राफिक्स कार्डसाठी, x1 लहान कार्डसाठी.', 'नवीन बोर्डवर <b>M.2</b> खाचही असते: NVMe SSD केबलशिवाय थेट बसते.'] });

/* ---------- fetch, decode, execute ---------- */
const IS = [['LOAD 5', 'A = 5'], ['ADD 3', 'A = 8'], ['STORE', 'RAM ← 8']];
SC.cpucyc = mk('Fetch, decode, execute', 'CPU काम कसे करतो', { T: 12.5,
  f(st) {
    const u = st.u, i = Math.min(2, Math.floor(u / 4)), q = u - i * 4, ph = u > 12 ? 3 : q < 1.4 ? 0 : q < 2.4 ? 1 : 2, A = [0, 5, 8, 8][ph > 2 ? 3 : i + (ph === 2 ? 1 : 0)], k = ez(seg(q, .1, 1.2));
    return R(14, 40, 150, 210, '#e9f6ee', { rx: 6 }) + T(89, 30, 'RAM', 17, OK) + IS.map((x, j) => R(26, 54 + j * 46, 126, 36, j === i && ph < 3 ? '#fff3c4' : '#fff') + M(38, 78 + j * 46, x[0], 17)).join('') + R(26, 200, 126, 36, '#fff') + M(38, 224, i === 2 && ph >= 2 ? '8' : '-', 18, BAD)
      + R(250, 20, 218, 250, '#eef3f7', { rx: 10, w: 3 }) + T(359, 44, 'CPU', 18, NAVY) + ['Fetch: आणणे', 'Decode: समजणे', 'Execute: करणे'].map((s, j) => R(268, 58 + j * 40, 182, 32, j === ph ? '#1f9d55' : '#fff', { rx: 16 }) + T(359, 79 + j * 40, s, 15, j === ph ? '#fff' : INK)).join('')
      + R(268, 190, 84, 62, '#ffe9c7') + T(310, 208, 'ALU', 14) + T(310, 238, ph === 2 ? '+ −' : '...', 20, BAD) + R(366, 190, 84, 62, '#dbeafe') + T(408, 208, 'Register A', 13) + T(408, 240, A, 26, NAVY)
      + Ln('M152 150H250', GR, 5) + (ph === 0 && k < 1 ? G(lerp(90, 300, k), lerp(74 + i * 46, 74, k), 0, R(-42, -14, 84, 28, '#ffd400', { rx: 5 }) + M(-30, 6, IS[i][0], 15)) : '') + (ph === 2 && i === 2 ? G(lerp(408, 90, ez(seg(q, 2.4, 3.6))), 216, 0, C(0, 0, 14, '#ffd400') + T(0, 6, 8, 16)) : '');
  },
  read: st => `सूचना ${Math.min(3, 1 + Math.floor(st.u / 4))} / 3`, note: 'हेच चक्र CPU सेकंदाला <b>अब्जावधी</b> वेळा करतो. 3 GHz = सेकंदाला 300 कोटी ठोके. CU नियंत्रण करतो, ALU गणित व तुलना करतो.' });

/* ---------- memory speed ---------- */
const MH = [['Cache', '1 ns', .25, '#ef5350', '8 ते 32 MB'], ['RAM', '80 ns', .8, '#f59e0b', '8 ते 16 GB'], ['SSD', '0.1 ms', 2.4, '#1f9d55', '512 GB'], ['Hard disk', '10 ms', 7.5, '#2a78d6', '1 TB']];
SC.memrace = mk('Memory speed race', 'मेमरी: कोण वेगवान?', { T: 9,
  f: st => T(240, 24, 'एकाच वेळी डेटा मागितला (प्रमाणात नाही, अंदाजे)', 14, NAVY) + MH.map(([n, tt, d, c, sz], i) => { const y = 44 + i * 62, k = clamp(st.u / d); return R(110, y, 268, 38, '#edf1f4', { rx: 6 }) + R(110, y, 268 * k, 38, c, { rx: 6, w: 0 }) + T(100, y + 25, n, 16, INK, 'end') + T(390, y + 17, k >= 1 ? `✓ ${tt}` : '...', 15, k >= 1 ? OK : GR, 'start') + T(390, y + 36, sz, 12, GR, 'start'); }).join(''),
  read: st => `पोहोचले ${MH.filter(m => st.u >= m[2]).length} / 4`, note: 'जितकी <b>वेगवान, तितकी महाग व लहान</b>. म्हणून CPU जवळ cache, मग RAM, मग SSD. RAM आणि cache वीज गेली की रिकामे (volatile).' });

/* ---------- hard disk and SSD ---------- */
SC.disks = mk('HDD and SSD', 'HDD आणि SSD च्या आत', { pk: ['HDD', 'SSD'], T: 8,
  f(st, t) {
    if (st.k) { const n = Math.floor(st.u * 5) % 32; return R(60, 60, 360, 170, '#1f5d46', { rx: 10, w: 3 }) + R(80, 90, 70, 110, '#26333d') + T(115, 150, 'Controller', 13, '#fff') + many(4, i => R(170 + i * 60, 80, 50, 130, '#15191c') + many(8, j => R(176 + i * 60 + (j % 2) * 20, 88 + (j >> 1) * 29, 17, 23, i * 8 + j <= n ? '#7dffb0' : '#44515c', { w: 1 }))) + T(240, 254, 'हलणारा भाग नाही', 16, OK) + T(240, 40, 'Flash memory chips', 15, NAVY); }
    const a = -28 + 22 * Math.sin(t * 1.7), rot = t * 400;
    return R(90, 14, 300, 262, '#aeb9c2', { rx: 14, w: 3 }) + C(220, 130, 106, '#dfe6ec', 3) + many(5, i => C(220, 130, 40 + i * 15, 'none', 1, '#9aa7b2')) + G(220, 130, rot, P('M0 0L104 -12A104 104 0 0 1 104 12Z', 'rgba(255,255,255,.55)', 0)) + C(220, 130, 18, '#8d99a3')
      + G(346, 232, a, P('M-10 8L-6 -120L0 -132L6 -120L10 8Z', '#58646e') + R(-7, -138, 14, 12, '#c62828')) + C(346, 232, 16, '#44515c') + T(150, 262, 'Platter', 14) + T(346, 268, 'Arm', 14);
  },
  read: ['5400 / 7200 rpm', '5 ते 30 पट वेगवान'], note: ['हेड पृष्ठभागापासून <b>नॅनोमीटर</b> वर तरंगते. चालू असताना धक्का लागला की डेटा जातो. स्वस्त, जास्त जागा.', 'थेट इलेक्ट्रॉनिक, म्हणून <b>धक्का लागत नाही</b>, आवाज नाही. Windows SSD वर टाकली की संगणक 10 ते 15 सेकंदात सुरू.'],
  parts: [] });

/* ---------- ports ---------- */
const PO = [['USB-A', 'Mouse, pen drive'], ['HDMI', 'Monitor + आवाज'], ['VGA', 'जुना monitor, projector'], ['RJ45', 'LAN केबल'], ['Audio', 'हिरवा: speaker, गुलाबी: mic'], ['USB-C', 'उलटसुलट चालते, charging']];
const port = i => [R(-40, -16, 80, 32, '#dfe6ec') + R(-34, -10, 68, 9, '#2a78d6', { w: 1 }) + many(4, j => R(-28 + j * 16, 3, 9, 6, '#f2c94c', { w: 1 })), P('M-42 -14H42V4L30 16H-30L-42 4Z', '#dfe6ec') + R(-32, -4, 64, 6, '#26333d', { w: 1 }), P('M-46 -18H46L38 18H-38Z', '#2a5bb8') + many(15, j => C(-30 + (j % 5) * 15 - (j > 4 && j < 10 ? 7 : 0), -9 + Math.floor(j / 5) * 9, 2.4, '#fff', 0)), P('M-28 -24H28V24H12V32H-12V24H-28Z', '#dfe6ec') + many(8, j => Ln(`M${-21 + j * 6} -22V-6`, '#d4a017', 3)), C(-24, 0, 17, '#1f9d55') + C(-24, 0, 7, '#15191c') + C(24, 0, 17, '#e879a9') + C(24, 0, 7, '#15191c'), R(-34, -12, 68, 24, '#dfe6ec', { rx: 12 }) + R(-22, -3, 44, 6, '#26333d', { rx: 3, w: 1 })][i];
SC.ports = mk('Ports and connectors', 'पोर्ट ओळखा', { pk: PO.map(p => p[0]), T: 3.5,
  f: st => many(6, i => { const x = 90 + (i % 3) * 150, y = 78 + (i > 2 ? 130 : 0), on = i === st.k; return R(x - 66, y - 52, 132, 108, on ? '#fff3c4' : '#f4f7f9', { rx: 10, s: on ? '#d97706' : '#b5c0c9', w: on ? 4 : 2 }) + G(x, y - 10, 0, port(i)) + T(x, y + 46, PO[i][0], 15, on ? BAD : INK); }) + T(240, 290, PO[st.k][1], 17, NAVY),
  read: st => PO[st.k][0], note: ['निळी जीभ = USB 3.0 (5 Gbps), काळी = USB 2.0 (0.48 Gbps).', 'डिजिटल चित्र आणि आवाज <b>एकाच केबलमध्ये</b>.', 'Analog, 15 पिन, 3 ओळी. दोन्ही स्क्रू हाताने घट्ट करा.', '8 पिन. लाइट लुकलुकतो = <b>डेटा जातो आहे</b>.', 'रंग लक्षात ठेवा: चुकीच्या छिद्रात आवाज येणार नाही.', 'नवीन मोबाईल, लॅपटॉप: चार्जिंग, डेटा, चित्र सर्व.'] });

/* ---------- printers ---------- */
SC.printr = mk('Printers', 'प्रिंटर कसा छापतो?', { pk: ['Laser', 'Inkjet', 'Dot matrix'], T: 7,
  f(st, t, F) {
    const k = st.u / 7;
    if (st.k === 0) return R(40, 20, 400, 226, '#eef2f5', { rx: 10 }) + Ln('M60 216H420', '#8d99a3', 3) + R(60 + 240 * k, 204, 110, 10, '#fff') + many(8, i => 60 + 240 * k + 10 + i * 12 < 240 ? '' : R(62 + 240 * k + i * 12, 201, 7, 4, '#222', { w: 0 })) + C(230, 158, 44, '#7fb3d9', 3) + G(230, 158, t * 90, many(6, i => G(0, 0, i * 60, R(36, -4, 9, 8, '#222', { w: 0 })))) + T(230, 163, 'Drum', 14) + C(230, 236, 18, '#c0c8cf') + C(150, 130, 24, '#44515c') + T(150, 100, 'Toner', 14) + R(290, 34, 70, 30, '#c62828') + T(325, 54, 'Laser', 14, '#fff') + Ln('M300 64L256 122', '#ff1744', 3, `stroke-dasharray="6 5" stroke-dashoffset="${-t * 40}"`) + C(376, 186, 20, '#f59e0b') + C(376, 230, 18, '#c0c8cf') + T(376, 156, 'Fuser 200°C', 14, BAD);
    if (st.k === 1) { const x = 120 + 240 * Math.abs(((t * .5) % 2) - 1), y = 236; return page(70, 150, 340, 120) + Ln('M50 70H430', GR, 7) + R(x - 34, 46, 68, 54, '#33404b', { rx: 6 }) + many(4, i => R(x - 28 + i * 15, 52, 11, 28, ['#00aeef', '#ec008c', '#ffd400', '#222'][i], { w: 1 })) + many(8, i => { const q = (t * 2 + i * .125) % 1; return C(x - 22 + (i % 4) * 15, 102 + 56 * q, 2.6, ['#00aeef', '#ec008c', '#ffd400', '#222'][i % 4], 0); }) + many(Math.floor(k * 5) + 1, i => Ln(`M90 ${168 + i * 18}H${i === Math.floor(k * 5) ? x : 390}`, ['#ec008c', '#00aeef', '#1f9d55', '#222', '#8a4fd0'][i % 5], 8)) + T(240, 30, 'Cartridge डावी-उजवीकडे', 14, NAVY); }
    const x = 100 + 250 * ((t * .35) % 1), hit = Math.sin(t * 30) > 0; return page(60, 60, 360, 200) + many(3, r => many(28, i => many(3, j => (r < 2 || 80 + i * 12 < x) ? C(80 + i * 12, 96 + r * 44 + j * 8, 2.6, '#333', 0) : ''))) + Ln('M50 178H430', '#26333d', 10) + R(x - 20, 196, 40, 50, '#58646e') + many(7, i => Ln(`M${x - 15 + i * 5} 196V${hit ? 186 : 191}`, '#d4a017', 3)) + T(240, 40, 'पिन शाईच्या रिबनवर आदळतात', 14, NAVY);
  },
  read: ['Non-impact, वेगवान', 'Non-impact, रंगीत', 'Impact, कार्बन कॉपी'], note: ['लेसर ड्रमवर चित्र काढतो, <b>toner पावडर</b> चिकटते, fuser ती वितळवून कागदावर बसवतो. एका पानाचा खर्च कमी.', 'लहान छिद्रांतून <b>शाईचे थेंब</b>. फोटो छान, पण शाई महाग. वापरला नाही तर शाई वाळते.', 'कार्बन कॉपी निघते म्हणून <b>बिल, रेल्वे तिकीट</b>. आवाज मोठा.'] });

/* ---------- the operating system shares the machine ---------- */
const AP = [['Chrome', '#f59e0b'], ['Word', '#2a78d6'], ['VLC', '#ef5350']];
SC.osjob = mk('What an OS does', 'ऑपरेटिंग सिस्टिम: मॅनेजर', { pk: ['CPU वाटणे', 'मेमरी वाटणे'], T: 8,
  f(st, t) {
    const a = Math.floor(t * 2) % 3;
    const top = AP.map(([n, c], i) => win(20 + i * 152, 14, 136, 78, n, c) + (st.k ? T(88 + i * 152, 68, ['900 MB', '300 MB', '150 MB'][i], 16) : R(34 + i * 152, 58, 108, 14, '#e4eaef', { w: 1 }) + R(34 + i * 152, 58, 108 * (((t * .22) + i * .3) % 1), 14, c, { w: 0 }))).join('');
    const os = R(20, 128, 440, 44, NAVY, { rx: 8 }) + T(240, 156, 'Operating System', 19, '#fff');
    if (st.k) return top + os + Ar(240, 172, 240, 200) + R(40, 204, 400, 50, '#e9f6ee') + [[0, 80, NAVY, 'OS'], [80, 150, '#f59e0b', 'Chrome'], [230, 60, '#2a78d6', 'Word'], [290, 32, '#ef5350', 'VLC']].map(([x, w, c, n], i) => st.u > i * .8 ? R(40 + x, 204, w, 50, c) + T(40 + x + w / 2, 234, n, 13, '#fff') : '').join('') + T(400, 234, 'रिकामी', 13, OK) + T(240, 278, 'RAM 8 GB', 15);
    return top + os + Ln(`M${88 + a * 152} 92V128M240 172V200`, AP[a][1], 6) + C(240, 236, 36, AP[a][1], 3) + T(240, 232, 'CPU', 17, '#fff') + T(240, 250, AP[a][0], 12, '#fff') + many(9, i => R(296 + i * 18, 226, 16, 20, AP[(a + i) % 3][1], { w: 1 })) + T(380, 268, 'रांग (time slices)', 13, GR);
  },
  read: ['एका क्षणी एकच काम', 'प्रत्येकाला वेगळी जागा'], note: ['CPU इतक्या वेगाने कामे <b>बदलतो</b> की सगळी एकाच वेळी चालल्यासारखी वाटतात: multitasking. Ctrl+Shift+Esc दाबून Task Manager पाहा.', 'एक प्रोग्राम दुसऱ्याची मेमरी <b>वाचू शकत नाही</b>. RAM भरली की डिस्क वापरतो (virtual memory) आणि संगणक मंदावतो.'] });

/* ---------- folders and paths ---------- */
const FT = [['C:', 60, 40], ['Users', 150, 90], ['Windows', 150, 210], ['Asha', 250, 90], ['Documents', 350, 60], ['Photos', 350, 130], ['bill.txt', 430, 60]], FL = [[0, 1], [0, 2], [1, 3], [3, 4], [3, 5], [4, 6]], FP = [0, 1, 3, 4, 6];
SC.fpath = mk('Folder tree and path', 'फोल्डरचे झाड व path', { T: 8,
  f(st) {
    const n = Math.min(4, Math.floor(st.u / 1.3)), on = i => FP.indexOf(i) >= 0 && FP.indexOf(i) <= n;
    return FL.map(([a, b]) => Ln(`M${FT[a][1]} ${FT[a][2] + 14}V${FT[b][2] + 6}H${FT[b][1] - 24}`, on(a) && on(b) ? '#d97706' : '#b5c0c9', on(a) && on(b) ? 5 : 3)).join('')
      + FT.map(([s, x, y], i) => G(x, y, 0, i === 6 ? P('M-14 -18H6L14 -10V18H-14Z', on(i) ? '#ffd400' : '#fff') : P('M-24 -14H-6L0 -8H24V18H-24Z', on(i) ? '#ffd400' : '#fbe3a6')) + T(x + (i ? 0 : 38), y + (i ? 36 : 6), s, i ? 13 : 16, on(i) ? BAD : INK)).join('')
      + R(20, 268, 440, 34, '#0c1419', { rx: 6 }) + M(34, 291, ['C:\\', 'C:\\Users', 'C:\\Users\\Asha', 'C:\\Users\\Asha\\Documents', 'C:\\Users\\Asha\\Documents\\bill.txt'][n], 18, '#7dffb0');
  },
  read: 'Path = पत्ता', note: 'Windows मध्ये <b>\\</b> आणि ड्राइव्हचे नाव (C:). Linux मध्ये <b>/</b> आणि सर्व एकाच मुळापासून: /home/asha/bill.txt.' });

/* ---------- commands being typed ---------- */
const TR = [
  ['C:\\>', '#0c1419', [['md COPA', ''], ['cd COPA', ''], ['copy con a.txt', '1 file(s) copied.'], ['dir', 'a.txt   24 bytes'], ['ren a.txt b.txt', ''], ['del b.txt', '']], ['नवीन फोल्डर', 'फोल्डरमध्ये जा', 'फाईल तयार करा (Ctrl+Z ने शेवट)', 'यादी पाहा', 'नाव बदला', 'पुसा. Recycle Bin मध्ये जात नाही!']],
  ['asha@iti:~$', '#300a24', [['pwd', '/home/asha'], ['mkdir copa', ''], ['cd copa', ''], ['touch a.txt', ''], ['ls -l', '-rw-r--r-- 1 asha 0 a.txt'], ['rm a.txt', '']], ['मी कुठे आहे?', 'नवीन फोल्डर', 'आत जा', 'रिकामी फाईल', 'सविस्तर यादी', 'पुसा. परत येत नाही!']],
  ['PS C:\\>', '#012456', [['Get-Date', '24 December 2026 10:30'], ['Get-ChildItem', 'COPA   Photos   bill.txt'], ['New-Item a.txt', 'a.txt'], ['Get-Process | Sort CPU', 'chrome  code  explorer'], ['Get-Help Copy-Item', 'Copies an item...']], ['तारीख-वेळ', 'फाईलची यादी (dir, ls पण चालते)', 'नवीन फाईल', '| म्हणजे एका आदेशाचे उत्तर पुढच्याला', 'मदत']]];
SC.termi = mk('Command line', 'कमांड लाइन', { pk: ['DOS (cmd)', 'Linux', 'PowerShell'], T: 13,
  f(st, t) {
    const [pr, bg, L, N] = TR[st.k], n = Math.min(L.length - 1, Math.floor(st.u / 2)), c = Math.floor((st.u - n * 2) * 16); let y = 40, s = '';
    L.slice(0, n + 1).forEach(([a, b], i) => { const full = i < n || c > a.length + 3; s += M(18, y, pr, 14, st.k === 1 ? '#8ae234' : '#cfd8de') + M(26 + pr.length * 8, y, i < n ? a : a.slice(0, c), 15, '#fff'); if (i === n && Math.sin(t * 8) > 0) s += R(28 + (pr.length + Math.min(c, a.length)) * 8.2, y - 12, 8, 15, '#fff', { w: 0 }); y += 19; if (b && full) { s += M(18, y, b, 14, '#ffe08a'); y += 19; } });
    return R(6, 8, 468, 246, bg, { rx: 8 }) + s + R(6, 262, 468, 38, '#fff3c4', { rx: 8 }) + T(240, 287, N[n], 17, NAVY);
  },
  read: ['लहान-मोठी अक्षरे सारखी', 'लहान-मोठी अक्षरे वेगळी!', 'Verb-Noun नावे'], note: ['Internal आदेश (dir, cd, copy) cmd मध्येच असतात. External (<b>format, chkdsk, xcopy</b>) वेगळ्या .exe फाईल असतात.', 'Linux मध्ये <b>A.txt आणि a.txt</b> वेगळ्या फाईल. प्रशासकाचे काम: sudo.', 'cmdlet चे नाव नेहमी <b>क्रिया-वस्तू</b>: Get-Service, Stop-Process.'] });

/* ---------- Linux permissions ---------- */
SC.perm = mk('Linux permissions', 'chmod: 7, 5, 4 कुठून आले?', { pk: ['chmod 754', 'chmod 644', 'chmod 700'], T: 5,
  f(st) {
    const D = [[7, 5, 4], [6, 4, 4], [7, 0, 0]][st.k], W = ['Owner', 'Group', 'Others'];
    return M(240, 40, '-' + D.map(d => (d & 4 ? 'r' : '-') + (d & 2 ? 'w' : '-') + (d & 1 ? 'x' : '-')).join(''), 32, NAVY, 'middle') + D.map((d, i) => { const x = 86 + i * 154, on = st.u > i * .9; return R(x - 68, 62, 136, 190, '#f4f7f9', { rx: 10 }) + T(x, 86, W[i], 17) + ['r = 4 वाचणे', 'w = 2 लिहिणे', 'x = 1 चालवणे'].map((s, j) => { const y = on && (d & [4, 2, 1][j]); return R(x - 58, 98 + j * 34, 116, 28, y ? '#cdeed8' : '#f0dada', { rx: 5, w: 1 }) + T(x, 117 + j * 34, s, 13, y ? OK : '#a58'); }).join('') + T(x, 238, on ? d : '?', 28, BAD); }).join('') + T(240, 280, 'Owner व Group सोडून इतर सर्व = Others', 14, GR);
  },
  read: st => ['प्रोग्राम फाईल', 'साधी कागदपत्रे', 'फक्त माझ्यासाठी'][st.k], note: ['Owner: 4+2+1 = <b>7</b>. Group: 4+1 = <b>5</b>. Others: <b>4</b>, फक्त वाचणे.', 'Owner बदलू शकतो, बाकी फक्त <b>वाचू</b> शकतात. बहुतेक फाईल अशाच असतात.', 'इतर कोणी <b>उघडूही शकत नाही</b>. खासगी फोल्डर.'] });

/* ---------- defragmenting a disk ---------- */
const FR = [0, 1, 9, 0, 2, 1, 9, 2, 0, 1, 2, 9, 0, 9, 1, 2], FC = ['#ef5350', '#2a78d6', '#f59e0b'];
SC.defrag = mk('Disk defragment', 'Defragment: तुकडे एकत्र', { pk: ['आधी', 'Defragment'], T: 8,
  f(st, t) {
    const k = st.k ? ez(seg(st.u, .6, 5)) : 0, pos = i => [66 + (i % 8) * 50, 60 + (i >> 3) * 50], order = [0, 1, 2].flatMap(c => FR.map((v, i) => v === c ? i : -1).filter(i => i >= 0)); let s = many(16, i => { const [x, y] = pos(i); return R(x - 22, y - 22, 44, 44, '#f4f7f9'); });
    order.forEach((i, j) => { const a = pos(i), b = pos(j); s += R(lerp(a[0], b[0], k) - 20, lerp(a[1], b[1], k) - 20, 40, 40, FC[FR[i]], { rx: 5 }) + T(lerp(a[0], b[0], k), lerp(a[1], b[1], k) + 6, 'ABC'[FR[i]], 17, '#fff'); });
    const A = order.slice(0, 4).map((i, j) => { const a = pos(i), b = pos(j); return [lerp(a[0], b[0], k), lerp(a[1], b[1], k)]; }), q = (t * (.8 + k)) % 3, i = Math.floor(q), f = q - i;
    return s + C(lerp(A[i][0], A[i + 1][0], f), lerp(A[i][1], A[i + 1][1], f), 9, '#15191c', 3, '#fff') + Ln('M' + A.map(p => p.join(' ')).join('L'), '#15191c', 2, 'stroke-dasharray="4 5"') + T(240, 170, 'काळा ठिपका: हेड फाईल A वाचत आहे', 15, NAVY) + T(240, 210, `हेडचा प्रवास: ${k > .95 ? 'कमी ✓' : 'जास्त ✗'}`, 20, k > .95 ? OK : BAD);
  },
  read: ['फाईल विखुरलेली', 'फाईल सलग'], note: ['फाईल पुसून, लिहून जागा <b>तुकड्यात</b> राहते. हेडला इकडे-तिकडे धावावे लागते.', 'HDD ला फायदा. <b>SSD ला defragment करू नका</b>: हेड नाही, उगाच झीज. त्याला TRIM असते.'] });

/* ---------- antivirus ---------- */
const VF = ['bill.docx', 'song.mp3', 'free_game.exe', 'photo.jpg', 'crack.exe'];
SC.avscan = mk('Antivirus scan', 'Antivirus कसा शोधतो?', { T: 9,
  f(st, t) {
    const n = Math.floor(st.u / 1.4), bad = i => i === 2 || i === 4;
    return R(300, 146, 176, 124, '#fff0f0', { rx: 8, s: BAD, w: 3 }) + T(388, 166, 'Quarantine (कैद)', 14, BAD) + T(120, 24, 'फाईल', 15, NAVY) + VF.map((f, i) => { const y = 38 + i * 46, done = n > i, q = done && bad(i) ? ez(seg(st.u, (i + 1) * 1.4, (i + 1) * 1.4 + .8)) : 0; return G(lerp(20, 310, q), lerp(y, bad(i) ? (i === 2 ? 178 : 224) : y, q), 0, R(0, 0, 160, 36, done ? bad(i) ? '#f9c9c6' : '#d5f2dd' : '#fff', { rx: 6 }) + M(12, 23, f, 14) + T(148, 24, done ? bad(i) ? '✗' : '✓' : '', 17, bad(i) ? BAD : OK, 'end')); }).join('')
      + (n < 5 ? G(196, 56 + n * 46, 0, C(0, 0, 15, 'rgba(120,190,255,.4)', 4) + Ln('M11 11L24 24', INK, 6)) : '') + R(300, 38, 170, 92, '#eef3f7', { rx: 8 }) + T(385, 58, 'Signature यादी', 14, NAVY) + M(314, 82, 'X5O!P%@AP', 14, GR) + M(314, 104, 'E8 00 5B 81', 14, n < 5 && bad(n) && Math.sin(t * 9) > 0 ? BAD : GR);
  },
  read: st => `तपासल्या ${Math.min(5, Math.floor(st.u / 1.4))} / 5`, note: 'ओळखीच्या व्हायरसचा <b>ठसा (signature)</b> जुळवतो. नवीन व्हायरस रोज येतात, म्हणून <b>update</b> केले नाही तर उपयोग नाही.' });

/* ---------- Word: paragraph ---------- */
const PW = [150, 128, 158, 118, 90];
SC.wpara = mk('Paragraph alignment', 'परिच्छेद: Alignment', { pk: ['Left', 'Center', 'Right', 'Justify'], T: 4,
  f(st) { const k = ez(seg(st.u, 0, .8)), pr = (st.k + 3) % 4, x0 = (m, w) => m === 1 ? (320 - w) / 2 : m === 2 ? 320 - w : 0; return page(60, 14, 360, 250) + R(60, 14, 360, 26, '#eef3f7') + many(17, i => Ln(`M${80 + i * 20} ${i % 2 ? 28 : 22}V38`, GR, 1.5)) + P('M80 40l-6 -8h12Z', NAVY) + P('M400 40l-6 -8h12Z', NAVY) + [280, 250, 300, 236, 170].concat([290, 246, 120]).map((w, i) => { const y = 62 + i * 23 + (i > 4 ? 14 : 0), last = i === 4 || i === 7, W = m => m === 3 && !last ? 320 : w, a = lerp(W(pr), W(st.k), k), x = lerp(x0(pr, W(pr)), x0(st.k, W(st.k)), k); return many(6, j => R(80 + x + j * a / 6, y, a / 6 - 6, 10, '#6b7a86', { w: 0, rx: 3 })); }).join('') + Ln('M80 48V256M400 48V256', '#e08a8a', 1.5, 'stroke-dasharray="4 4"') + T(240, 292, ['Ctrl + L', 'Ctrl + E', 'Ctrl + R', 'Ctrl + J'][st.k], 20, NAVY); },
  read: ['साधा मजकूर', 'शीर्षक', 'तारीख, सही', 'पुस्तक, वर्तमानपत्र'], note: ['डावी कड सरळ. वाचायला सोपे.', 'शीर्षक मध्यभागी आणण्यासाठी <b>space दाबत बसू नका</b>. Ctrl+E.', 'पत्रातील तारीख, आकडे.', 'शब्दांमधील जागा कमी-जास्त करून <b>दोन्ही कडा सरळ</b>. शेवटची ओळ तशीच.'] });

/* ---------- Word: page setup ---------- */
SC.wpage = mk('Page setup', 'पानाची मांडणी', { pk: ['Margin', 'Header / footer', 'Landscape', 'Columns'], T: 4.5,
  f(st) {
    const k = ez(seg(st.u, .3, 1.5)), L = st.k === 2 ? k : 0, w = lerp(180, 254, L), h = lerp(254, 180, L), x = 240 - w / 2, y = 142 - h / 2, m = st.k === 0 ? lerp(12, 34, k) : 24, col = st.k === 3 ? k : 0, n = Math.floor((h - 2 * m - 20) / 15), W = w - 2 * m;
    return page(x, y, w, h) + R(x + m, y + m, W, h - 2 * m, 'none', { s: '#d97706', w: st.k === 0 ? 3 : 1.5 }) + many(n, i => col > .5 ? R(x + m + 6, y + m + 10 + i * 15, W / 2 - 14, 6, '#8fa3b3', { w: 0 }) + R(x + m + W / 2 + 8, y + m + 10 + i * 15, W / 2 - 14, 6, '#8fa3b3', { w: 0 }) : R(x + m + 6, y + m + 10 + i * 15, W - 12 - (i % 4 === 3 ? 40 : 0), 6, '#8fa3b3', { w: 0 }))
      + (st.k === 1 ? op(k, R(x + 4, y + 3, w - 8, 19, '#fff3c4', { w: 1 }) + T(x + w / 2, y + 17, 'शासकीय ITI, पुणे', 12, BAD) + R(x + 4, y + h - 22, w - 8, 19, '#fff3c4', { w: 1 }) + T(x + w / 2, y + h - 8, 'Page 1 of 5', 12, BAD)) : '') + (st.k === 0 ? Ar(x + m, y + h / 2, x + 2, y + h / 2, BAD, 2) + T(x - 10, y + h / 2 + 5, '1 inch', 14, BAD, 'end') : '');
  },
  read: ['Layout > Margins', 'Insert > Header', 'Layout > Orientation', 'Layout > Columns'], note: ['कागदाच्या कडेची मोकळी जागा. बाईंडिंग असेल तर <b>gutter</b> वाढवा.', 'एकदाच लिहा, <b>प्रत्येक पानावर</b> येते. पान क्रमांकही इथेच.', 'रुंद टेबल असेल तर आडवे पान. फक्त एकच पान आडवे हवे? आधी <b>Section Break</b> टाका.', 'वर्तमानपत्रासारखे स्तंभ. पुढच्या स्तंभात जाण्यासाठी Ctrl+Shift+Enter.'] });

/* ---------- Word: styles make the contents page ---------- */
const TO = [['1. ओळख', 0, 1], ['1.1 इतिहास', 1, 2], ['2. भाग', 0, 4], ['2.1 CPU', 1, 5]];
SC.toc = mk('Styles and contents', 'Styles मधून आपोआप अनुक्रमणिका', { pk: ['तयार करा', 'Update Table'], T: 7,
  f(st) {
    const add = st.k ? 3 : 0, up = st.k && st.u > 3;
    return page(20, 20, 200, 244) + T(120, 42, 'प्रकल्प अहवाल', 14, GR) + TO.map(([s, l, p], i) => R(34 + l * 14, 54 + i * 52, 160 - l * 14, 20, '#dbeafe', { w: 1 }) + T(40 + l * 14, 69 + i * 52, s, l ? 13 : 15, NAVY, 'start') + many(2, j => R(34, 80 + i * 52 + j * 9, 170 - j * 40, 5, '#c3ccd4', { w: 0 })) + T(212, 69 + i * 52, 'p' + (p + (i > 1 ? add : 0)), 12, i > 1 && add ? BAD : GR, 'end')).join('')
      + Ar(228, 140, 258, 140, '#d97706', 5) + page(268, 20, 200, 244) + T(368, 48, 'अनुक्रमणिका', 17, NAVY) + TO.map(([s, l, p], i) => st.k || st.u > 1 + i * .9 ? T(282 + l * 14, 88 + i * 36, s, l ? 13 : 15, INK, 'start') + Ln(`M${372} ${86 + i * 36}H434`, GR, 2, 'stroke-dasharray="2 6"') + T(456, 88 + i * 36, p + (up && i > 1 ? 3 : 0), 15, up && i > 1 ? OK : INK, 'end') : '').join('');
  },
  read: ['Heading 1, Heading 2', st => st.u > 3 ? 'क्रमांक बरोबर ✓' : 'क्रमांक जुने ✗'][0], note: ['शीर्षकाला <b>Heading style</b> द्या. References > Table of Contents दाबा. हाताने टाईप करू नका.', 'मध्ये 3 पाने वाढली. जुने क्रमांक चुकले! <b>F9 / Update Table</b> दाबले की सगळे बरोबर.'] });

/* ---------- Word: track changes ---------- */
SC.trackc = mk('Track changes', 'Track Changes', { pk: ['बदल दिसतात', 'Accept', 'Reject'], T: 5,
  f(st) { const k = seg(st.u, .4, 2), d = st.k, w = k * 90; return page(30, 30, 300, 210) + T(46, 80, 'बैठक', 19, INK, 'start') + (d === 1 && k > .9 ? '' : T(92, 80, 'सोमवारी', 19, d === 2 && k > .9 ? INK : BAD, 'start') + (d === 2 && k > .9 ? '' : Ln(`M92 74h${d ? 72 : k * 72}`, BAD, 3))) + (d === 2 && k > .9 ? '' : `<svg x="${d === 1 && k > .9 ? 92 : 172}" y="56" width="${d ? 90 : w}" height="34">${T(2, 24, 'मंगळवारी', 19, d === 1 && k > .9 ? INK : OK, 'start') + (d === 1 && k > .9 ? '' : Ln('M2 29H80', OK, 2.5))}</svg>`) + T(46, 112, 'सकाळी 10 वाजता आहे.', 19, INK, 'start') + (d ? '' : Ln('M40 62V88', BAD, 4)) + many(4, i => R(46, 134 + i * 20, 250 - (i % 3) * 40, 7, '#c3ccd4', { w: 0 })) + (d && k > .9 ? T(240, 276, d === 1 ? '✓ नवीन शब्द ठेवला' : '↶ जुना शब्द परत', 18, d === 1 ? OK : BAD) : R(346, 50, 124, 70, '#fff3c4', { rx: 8 }) + T(408, 72, 'Priya', 14, NAVY) + T(408, 92, '"सोमवारी सुट्टी', 13) + T(408, 109, 'आहे"', 13)); },
  read: ['Review > Track Changes', 'Accept', 'Reject'], note: ['कोणी काय बदलले ते <b>रंगात</b> दिसते. खोडलेले लाल, नवीन अधोरेखित. Ctrl+Shift+E.', 'बदल <b>कायम</b> झाला, रंग गेला.', 'बदल <b>रद्द</b>, मूळ मजकूर परत.'] });

/* ---------- digital signature ---------- */
SC.dsign = mk('Digital signature', 'डिजिटल सही कशी तपासतात?', { pk: ['फाईल तशीच', 'कोणीतरी बदलली'], T: 8,
  f(st) {
    const u = st.u, bad = st.k, a = ez(seg(u, .5, 1.6)), b = seg(u, 3.4, 4.6), v = u > 5.6;
    return page(24, 40, 120, 130) + T(84, 70, 'निकाल', 16) + T(84, 104, 'Asha: 82', 17, NAVY) + T(84, 30, 'पाठवणारा', 15, GR) + Ar(150, 90, 186, 90, GR, 3) + (a > .5 ? R(150, 116, 62, 30, '#dbeafe', { rx: 5 }) + M(158, 136, '9F3A', 16) : '') + (u > 2 ? G(181, 178, 0, C(0, 0, 18, '#ffd400') + T(0, 6, '🔑', 17)) + T(181, 214, 'खासगी की', 13, BAD) : '')
      + Ln('M240 30V250', '#c3ccd4', 3, 'stroke-dasharray="6 6"') + T(368, 30, 'मिळवणारा', 15, GR) + op(b, page(262, 40, 120, 130) + T(322, 70, 'निकाल', 16) + T(322, 104, bad ? 'Asha: 92' : 'Asha: 82', 17, bad ? BAD : NAVY)) + (u > 4.8 ? R(394, 60, 76, 30, '#fff', { rx: 5 }) + M(410, 80, bad ? '1C77' : '9F3A', 16, bad ? BAD : INK) + T(432, 52, 'नवा hash', 12, GR) + R(394, 126, 76, 30, '#dbeafe', { rx: 5 }) + M(410, 146, '9F3A', 16) + T(432, 118, 'सहीतील', 12, GR) + T(432, 112, '', 12) : '')
      + (v ? R(262, 200, 208, 48, bad ? '#f9c9c6' : '#cdeed8', { rx: 10 }) + T(366, 231, bad ? '✗ सही अवैध' : '✓ सही वैध', 21, bad ? BAD : OK) : '');
  },
  read: ['hash जुळला', 'hash जुळला नाही'], note: ['फाईलचा <b>hash</b> म्हणजे बोटाचा ठसा. तो खासगी की ने बंद करतात, सार्वजनिक की ने तपासतात. हिरवी खूण = पाठवणारा खरा, फाईल न बदललेली.', '82 चे 92 केले. एक अक्षर बदलले तरी <b>hash पूर्ण वेगळा</b>. फसवणूक पकडली गेली.'] });

/* ---------- picture: pixels and vector ---------- */
SC.pixel = mk('Pixels and resolution', 'चित्र = पिक्सेल', { sl: ['कमी पिक्सेल', 'जास्त पिक्सेल', 'रिझोल्यूशन'],
  f(st) { const n = Math.round(lerp(8, 40, st.o)), z = 210 / n; let s = ''; for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) { const x = (i + .5) / n - .5, y = (j + .5) / n - .5, r = Math.hypot(x, y); const eye = Math.hypot(Math.abs(x) - .16, y + .1) < .06, mo = Math.abs(Math.hypot(x, y - .02) - .26) < .035 && y > .1; s += r < .46 ? eye || mo ? `<rect x="${(20 + i * z).toFixed(1)}" y="${(30 + j * z).toFixed(1)}" width="${(z + .4).toFixed(1)}" height="${(z + .4).toFixed(1)}" fill="#26333d"/>` : `<rect x="${(20 + i * z).toFixed(1)}" y="${(30 + j * z).toFixed(1)}" width="${(z + .4).toFixed(1)}" height="${(z + .4).toFixed(1)}" fill="#ffd400"/>` : ''; } const kb = n * n * 3; return R(20, 30, 210, 210, '#eaf4fb') + s + T(125, 22, 'Raster (JPG, PNG)', 15, NAVY) + T(125, 264, `${n} × ${n} = ${n * n} पिक्सेल`, 16) + T(125, 284, `${kb > 999 ? (kb / 1000).toFixed(1) + ' KB' : kb + ' byte'}`, 14, BAD) + R(250, 30, 210, 210, '#eaf4fb') + C(355, 135, 97, '#ffd400', 0) + C(321, 114, 12, '#26333d', 0) + C(389, 114, 12, '#26333d', 0) + Ln('M308 165Q355 218 402 165', '#26333d', 13) + T(355, 22, 'Vector (SVG)', 15, NAVY) + T(355, 264, 'मोठे केले तरी स्पष्ट', 16, OK); },
  read: st => st.o < .35 ? 'चौकोन दिसतात' : st.o < .7 ? 'ठीक' : 'स्पष्ट, फाईल मोठी', note: 'लहान फोटो ओढून मोठा केला की <b>फाटतो</b>. फोटोसाठी JPG, लोगो / पारदर्शकसाठी PNG, छपाईच्या लोगोसाठी SVG.' });

/* ---------- slide master ---------- */
SC.smaster = mk('Slide master', 'Slide Master: एक बदल, सर्वत्र', { pk: ['निळी थीम', 'हिरवी थीम'], T: 5,
  f(st) { const c = ['#2a78d6', '#1f9d55'][st.k], o = ['#1f9d55', '#2a78d6'][st.k], sl = (x, y, w, c, n) => { const h = w * .56; return R(x, y, w, h, '#fff') + R(x, y, w, h * .26, c, { w: 0 }) + T(x + w / 2, y + h * .19, n, w * .09, '#fff') + many(3, i => R(x + w * .1, y + h * (.4 + i * .16), w * (.6 - i * .1), h * .06, '#a9b6c1', { w: 0 })) + C(x + w * .9, y + h * .86, w * .05, c, 1); }; return sl(130, 14, 220, c, 'Master') + many(4, i => { const on = st.u > 1 + i * .5; return Ln(`M240 137V152H${70 + i * 113}V166`, on ? c : '#c3ccd4', 4) + sl(20 + i * 113, 168, 100, on ? c : o, 'Slide ' + (i + 1)); }) + T(240, 262, 'लोगो, रंग, फॉन्ट: फक्त एकदा बदला', 17, NAVY); },
  read: 'View > Slide Master', note: '50 स्लाइडवर लोगो एक-एक करून लावू नका. <b>Master वर लावला</b> की सर्व स्लाइडवर. नवीन स्लाइडही तशीच येते.' });

/* ---------- Excel: IF and COUNTIF ---------- */
const XM = [['Asha', 82], ['Ravi', 35], ['Sana', 61], ['Om', 28], ['Neha', 74]];
SC.xif = mk('IF and COUNTIF', 'IF, COUNTIF, SUMIF', { pk: ['IF', 'COUNTIF', 'SUMIF'], T: 8,
  f(st) {
    const n = Math.min(5, Math.floor(st.u / 1.2)), ok = i => XM[i][1] >= 40, F = ['=IF(B2>=40,"Pass","Fail")', '=COUNTIF(B2:B6,">=40")', '=SUMIF(B2:B6,">=40")'][st.k], c = XM.slice(0, n).filter(x => x[1] >= 40);
    return R(20, 10, 440, 30, '#fff') + T(38, 31, 'fx', 15, OK) + M(60, 31, F, 17, NAVY) + grid(40, 56, [36, 110, 90, 110], 34, [['', 'A', 'B', 'C']].concat(XM.map((r, i) => [i + 2, r[0], r[1], st.k === 0 && i < n ? ok(i) ? 'Pass' : 'Fail' : ''])), { fill: (r, c) => r && c === 0 ? '#dbe7f1' : r && c === 2 && r <= n ? ok(r - 1) ? '#d5f2dd' : '#f9dcda' : r === n + 1 && c === 2 ? '#fff3c4' : 0, ink: (r, c) => r && c === 3 ? ok(r - 1) ? OK : BAD : 0, z: 15 })
      + (st.k ? T(425, 120, st.k === 1 ? 'मोजणी' : 'बेरीज', 15, GR) + T(425, 160, st.k === 1 ? c.length : c.reduce((a, x) => a + x[1], 0), 38, BAD) : T(425, 130, n < 5 ? 'अट?' : '✓', 24, n < 5 ? '#d97706' : OK)) + T(240, 284, 'अट: गुण ≥ 40', 16, NAVY);
  },
  read: st => ['प्रत्येक ओळीला उत्तर', 'किती जण पास?', 'पास झालेल्यांची बेरीज'][st.k], note: ['<b>IF(अट, खरे असेल तर, खोटे असेल तर)</b>. शब्द "अवतरणात" लिहा.', 'अट पूर्ण करणाऱ्या सेल <b>मोजतो</b>. अटही अवतरणात: "&gt;=40".', 'फक्त अट पूर्ण करणाऱ्यांची <b>बेरीज</b>: 82 + 61 + 74 = 217.'] });

/* ---------- Excel: sort and filter ---------- */
const XS = [['Asha', 'COPA', 82], ['Ravi', 'Fitter', 35], ['Sana', 'COPA', 61], ['Om', 'Welder', 74], ['Neha', 'Fitter', 48]];
SC.sortf = mk('Sort and filter', 'Sort आणि Filter', { pk: ['Sort: गुण ↓', 'Filter: COPA'], T: 6,
  f(st) { const k = ez(seg(st.u, 1, 2.4)), by = [...XS].sort((a, b) => b[2] - a[2]), vis = XS.filter(r => r[1] === 'COPA'); return grid(90, 30, [110, 100, 90], 36, [['Name ▾', st.k ? 'Trade ⧩' : 'Trade ▾', st.k ? 'Marks ▾' : 'Marks ↓']], {}) + XS.map((r, i) => { const h = st.k && r[1] !== 'COPA', to = st.k ? h ? i : vis.indexOf(r) : by.indexOf(r), y = 66 + lerp(i, to, k) * 36; return op(h ? 1 - k : 1, grid(90, y, [110, 100, 90], 36, [r], { plain: 1, z: 15, fill: () => ['#fdeaea', '#eaf4fb', '#eaf7ee', '#fff7e0', '#f3ecfb'][i] })); }).join('') + (st.k && k > .9 ? T(240, 190, '3 ओळी लपल्या, पुसल्या नाहीत', 17, BAD) : ''); },
  read: ['ओळी पूर्ण हलतात', 'ओळी लपतात'], note: ['एकच कॉलम निवडून sort केले तर <b>नाव एकाचे, गुण दुसऱ्याचे</b> होतात! नेहमी पूर्ण टेबल निवडा.', 'Ctrl+Shift+L. Clear केले की सर्व ओळी परत. छापील यादी फक्त दिसणाऱ्या ओळींची.'] });

/* ---------- Excel: conditional formatting ---------- */
SC.condf = mk('Conditional formatting', 'Conditional Formatting', { pk: ['रंगाचा नियम', 'Data bar', 'Color scale'], T: 5,
  f(st) { const k = seg(st.u, .5, 2), V = [82, 35, 61, 28, 74, 47]; return grid(110, 20, [120, 140], 36, [['Name', 'Marks'], ...['Asha', 'Ravi', 'Sana', 'Om', 'Neha', 'Amit'].map(n => [n, ''])], { z: 15 }) + V.map((v, i) => { const y = 56 + i * 36, on = k * 6 > i; return R(230, y, 140, 36, !on ? '#fff' : st.k === 0 ? v < 40 ? '#f9c9c6' : '#fff' : st.k === 2 ? `hsl(${v * 1.3},70%,72%)` : '#fff', { w: 1.2, s: '#8fa3b3' }) + (on && st.k === 1 ? R(232, y + 4, 136 * v / 100, 28, '#7fb3ea', { w: 0 }) : '') + T(300, y + 24, v, 16, on && st.k === 0 && v < 40 ? BAD : INK); }).join('') + T(240, 294, ['नियम: 40 पेक्षा कमी = लाल', 'आकड्याएवढी पट्टी', 'लाल = कमी, हिरवा = जास्त'][st.k], 16, NAVY); },
  read: 'Home > Conditional Formatting', note: 'आकडा बदलला की <b>रंग आपोआप</b> बदलतो. हाताने रंगवलेला सेल बदलत नाही.' });

/* ---------- Excel: chart types ---------- */
const CH = [40, 65, 30, 80], CN = ['Q1', 'Q2', 'Q3', 'Q4'], CC = ['#2a78d6', '#1f9d55', '#f59e0b', '#ef5350'];
SC.xchart = mk('Choosing a chart', 'कोणता चार्ट?', { pk: ['Column', 'Line', 'Pie'], T: 4.5,
  f(st) { const k = ez(seg(st.u, .2, 1.6)); const tab = grid(14, 60, [44, 56], 34, [['', 'विक्री'], ...CN.map((c, i) => [c, CH[i]])], { z: 14 }); if (st.k === 2) { let a = -Math.PI / 2, s = ''; CH.forEach((v, i) => { const b = a + v / 215 * Math.PI * 2 * k, m = (a + b) / 2; s += P(`M310 146L${310 + 108 * Math.cos(a)} ${146 + 108 * Math.sin(a)}A108 108 0 ${b - a > Math.PI ? 1 : 0} 1 ${310 + 108 * Math.cos(b)} ${146 + 108 * Math.sin(b)}Z`, CC[i]) + (k > .9 ? T(310 + 68 * Math.cos(m), 152 + 68 * Math.sin(m), `${Math.round(v / 2.15)}%`, 16, '#fff') + T(310 + 126 * Math.cos(m), 152 + 122 * Math.sin(m), CN[i], 14) : ''); a = b; }); return tab + s; } return tab + axes(150, 254, 310, 220) + many(4, i => { const x = 186 + i * 70, h = CH[i] * 2.3 * k; return (st.k ? C(x + 18, 254 - CH[i] * 2.3, 6 * k, BAD) : R(x, 254 - h, 40, h, CC[0])) + T(x + 18, 274, CN[i], 14) + T(x + 18, 246 - CH[i] * 2.3 * (st.k ? 1 : k), CH[i], 14, NAVY); }) + (st.k ? Ln('M' + CH.map((v, i) => `${204 + i * 70} ${254 - v * 2.3}`).join('L'), BAD, 4, `stroke-dasharray="${500 * k} 600"`) : ''); },
  read: ['तुलना', 'काळानुसार बदल', 'एकूणातला वाटा'], note: ['वेगवेगळ्या गोष्टींची <b>तुलना</b>. अक्ष शून्यापासून सुरू करा, नाहीतर फरक मोठा भासतो.', 'महिने, वर्षे: <b>वाढ की घट</b> लगेच दिसते.', 'एकूण 100% चे भाग. <b>5 पेक्षा जास्त</b> भाग असतील तर pie नको.'] });

/* ---------- Excel: pivot table ---------- */
const PV = [['COPA', 'M', 5], ['Fitter', 'M', 9], ['COPA', 'F', 8], ['Fitter', 'F', 2], ['COPA', 'M', 4], ['Fitter', 'M', 6]];
SC.pivot = mk('Pivot table', 'Pivot Table', { T: 10,
  f(st) { const n = Math.min(6, Math.floor(st.u / 1.3)), k = ez(seg(st.u - n * 1.3, .1, 1)), sum = (t, g) => PV.slice(0, n).filter(r => (!t || r[0] === t) && (!g || r[1] === g)).reduce((a, r) => a + r[2], 0); let fly = ''; if (n < 6) { const r = PV[n]; fly = G(lerp(182, r[1] === 'M' ? 340 : 390, k), lerp(74 + n * 32, r[0] === 'COPA' ? 116 : 150, k), 0, C(0, 0, 14, '#ffd400') + T(0, 6, r[2], 15)); } return T(105, 20, 'मूळ यादी', 15, GR) + grid(10, 28, [74, 66, 60], 32, [['Trade', 'M / F', 'संख्या'], ...PV], { fill: r => r && r === n + 1 ? '#fff3c4' : 0 }) + T(345, 58, 'Pivot', 15, GR) + grid(238, 66, [76, 50, 50, 56], 34, [['', 'M', 'F', 'एकूण'], ['COPA', sum('COPA', 'M'), sum('COPA', 'F'), sum('COPA')], ['Fitter', sum('Fitter', 'M'), sum('Fitter', 'F'), sum('Fitter')], ['एकूण', sum(0, 'M'), sum(0, 'F'), sum()]], { fill: (r, c) => r === 3 || c === 3 ? '#e9f6ee' : 0, z: 16 }) + fly + T(355, 236, 'Rows: Trade · Columns: M/F', 13, NAVY) + T(355, 256, 'Values: Sum of संख्या', 13, NAVY); },
  read: st => `ओळी ${Math.min(6, Math.floor(st.u / 1.3))} / 6`, note: 'हजारो ओळींचा <b>सारांश</b> काही सेकंदात, फॉर्म्युला न लिहिता. मूळ आकडा बदलला की <b>Refresh</b> दाबावे लागते!' });

/* ---------- Excel: goal seek ---------- */
SC.goals = mk('Goal Seek', 'Goal Seek: उत्तरावरून प्रश्न', { T: 8,
  f(st) { const u = st.u, seqv = [1000, 5000, 9000, 7500, 8200, 8000], i = Math.min(5, Math.floor(u / 1.1)), v = seqv[i], sav = v * 12, ok = v === 8000; return grid(60, 30, [200, 150], 40, [['', ''], ['दर महिना बचत', '₹ ' + v], ['महिने', '12'], ['एकूण', '₹ ' + sav.toLocaleString('en-IN')]], { fill: (r, c) => r === 1 && c ? '#fff3c4' : r === 3 && c ? ok ? '#cdeed8' : '#f9dcda' : 0, z: 17 }) + T(240, 226, 'लक्ष्य: ₹ 96,000 चा लॅपटॉप', 18, NAVY) + axes(70, 288, 340, 50) + Ln('M70 254H400', OK, 2, 'stroke-dasharray="6 5"') + seqv.slice(0, i + 1).map((q, j) => C(90 + j * 58, 288 - q * 12 / 96000 * 34, 6, q === 8000 ? OK : BAD)).join('') + (ok ? T(430, 130, '✓', 40, OK) : T(430, 130, '?', 36, BAD)); },
  read: st => `प्रयत्न ${Math.min(6, 1 + Math.floor(st.u / 1.1))}`, note: 'Data > What-If Analysis > <b>Goal Seek</b>. हवे ते उत्तर सांगा, Excel एक सेल बदलून <b>प्रयत्न करत</b> उत्तर शोधतो. अनेक पर्यायांसाठी Scenario Manager.' });

/* ---------- Excel: validation ---------- */
SC.valid = mk('Data validation', 'चुकीची माहिती आतच येऊ देऊ नका', { pk: ['संख्या', 'यादी'], T: 7,
  f(st) { const u = st.u; if (st.k) { const o = u > 1 && u < 4.4, s = u > 4.4 ? 'Welder' : ''; return grid(80, 30, [120, 160], 40, [['Name', 'Trade'], ['Asha', s]], { z: 16 }) + R(362, 76, 28, 28, '#eef3f7') + T(376, 96, '▾', 17) + (o ? R(200, 110, 190, 118, '#fff') + ['Fitter', 'COPA', 'Welder'].map((x, i) => R(202, 112 + i * 38, 186, 36, u > 2.6 && i === 2 ? '#cfe3fa' : '#fff', { w: 0 }) + T(216, 136 + i * 38, x, 17, INK, 'start')).join('') : '') + cur(lerp(420, u > 2.6 ? 300 : 374, seg(u, .2, 1)), lerp(200, u > 2.6 ? 204 : 92, seg(u, .2, 1))) + T(240, 262, 'टाईपिंगची चूक होऊच शकत नाही', 16, OK); } const v = u < 3.5 ? '150' : '85', bad = u > 1.4 && u < 3.5; return grid(80, 30, [120, 160], 40, [['Name', 'Marks'], ['Asha', u > .5 ? v : '']], { z: 17, fill: (r, c) => r && c ? bad ? '#f9c9c6' : u > 4 ? '#cdeed8' : '#fff3c4' : 0 }) + (bad ? win(110, 130, 260, 110, 'Excel', '#c62828') + C(142, 190, 16, BAD, 0) + T(142, 197, '✗', 18, '#fff') + T(258, 186, '0 ते 100 मधील', 16) + T(258, 206, 'आकडाच लिहा', 16) : u > 4 ? T(240, 180, '✓ स्वीकारले', 24, OK) : ''); },
  read: ['Allow: Whole number 0-100', 'Allow: List'], note: ['Data > <b>Data Validation</b>. कमाल, किमान ठरवा. तीन संदेश: Stop, Warning, Information.', 'Source मध्ये: <b>Fitter,COPA,Welder</b>. "फिटर", "fittr" असे वेगवेगळे शब्द येत नाहीत.'] });

/* ---------- Excel: macro ---------- */
const MA = ['ठळक करा', 'पिवळा रंग', 'बॉर्डर'];
SC.macrec = mk('Recording a macro', 'Macro: एकदा करा, पुन्हा पुन्हा वापरा', { pk: ['Record', 'Run'], T: 6,
  f(st, t) { const n = st.k ? 3 : Math.min(3, Math.floor(st.u / 1.6)), cell = (x, y, s, m) => R(x, y, 120, 36, m > 1 ? '#ffe98a' : '#fff', { w: m > 2 ? 4 : 1 }) + `<text x="${x + 60}" y="${y + 24}" font-size="17" text-anchor="middle" fill="${INK}" font-weight="${m ? 800 : 400}">${s}</text>`; return T(90, 28, 'शीट', 15, GR) + many(4, i => cell(30, 40 + i * 50, ['एकूण', 'जानेवारी', 'फेब्रुवारी', 'मार्च'][i], i === 0 ? n : st.k && st.u > 1 + i * .7 ? 3 : 0)) + R(200, 40, 260, 190, '#1b2833', { rx: 8 }) + M(214, 66, 'Sub Shirshak()', 15, '#7fc8ff') + ['.Font.Bold = True', '.Interior.Color = vbYellow', '.Borders.Weight = xlThick'].map((s, i) => i < n ? M(222, 96 + i * 30, s, 13, st.k && Math.floor(t * 6) % 3 === i ? '#fff' : '#ffe08a') : '').join('') + M(214, 196, 'End Sub', 15, '#7fc8ff') + (st.k ? T(330, 266, 'Ctrl + Shift + S', 19, OK) : C(270, 258, 8 + 2 * Math.sin(t * 6), BAD, 0) + T(290, 265, 'Recording: ' + (MA[n] || 'Stop'), 17, BAD, 'start')); },
  read: ['Excel लिहून घेतो', 'एका दाबाने'], note: ['Macro म्हणजे <b>कृतींची नोंद</b> (VBA). फाईल <b>.xlsm</b> म्हणून सेव्ह करा, नाहीतर macro जातो.', 'अनोळखी फाईलचे macro <b>Enable करू नका</b>: व्हायरस असू शकतो.'] });

/* ---------- Power Query and data model ---------- */
SC.pquery = mk('Power Query', 'Power Query: घाणेरडा डेटा साफ', { T: 9,
  f(st) { const s = Math.min(4, Math.floor(st.u / 1.7)), rows = [['asha  ', '82', 'x'], ['RAVI', '35', 'x'], ['RAVI', '35', 'x'], ['', '', ''], ['sana', '61', 'x']], o = rows.map((r, i) => ({ r, i })).filter(({ i }) => !(s > 0 && i === 3) && !(s > 1 && i === 2)), nm = x => s > 2 && x.trim() ? x.trim()[0].toUpperCase() + x.trim().slice(1).toLowerCase() : x; return grid(20, 30, s > 3 ? [120, 90] : [100, 70, 40], 38, [s > 3 ? ['Name', 'Marks'] : ['Column1', 'Col2', 'Col3'], ...o.map(({ r }) => s > 3 ? [nm(r[0]), r[1]] : [nm(r[0]), r[1], r[2]])], { z: 15, fill: r => r && s < 2 && ((s === 0 && o[r - 1].i === 3) || (s === 1 && o[r - 1].i === 2)) ? '#f9c9c6' : 0 }) + R(256, 30, 210, 200, '#eef3f7', { rx: 8 }) + T(361, 52, 'Applied Steps', 15, NAVY) + ['रिकाम्या ओळी काढा', 'दुबार ओळी काढा', 'अक्षरे सारखी करा', 'नको कॉलम, नवी नावे'].map((x, i) => R(268, 64 + i * 40, 186, 32, s > i ? '#cdeed8' : s === i ? '#fff3c4' : '#fff', { rx: 6, w: 1.5 }) + T(361, 85 + i * 40, (s > i ? '✓ ' : '') + x, 14)).join('') + T(240, 274, s > 3 ? 'पुढच्या महिन्यात फक्त Refresh!' : 'प्रत्येक पायरी लक्षात राहते', 17, s > 3 ? OK : NAVY); },
  read: st => `पायरी ${Math.min(4, Math.floor(st.u / 1.7))} / 4`, note: 'मूळ फाईल <b>बदलत नाही</b>. CSV, वेब, फोल्डर, डेटाबेस अशा अनेक ठिकाणांहून आणता येते. साफ डेटा Power BI / dashboard ला देतात.' });
})();
