/* Short ways to write lesson steps. A lesson file is lesson_kit.js data only:
   A moving drawing, H html, TB table, G word list, K two-way sorting, O order, Q quiz.
   In Q the first option is the right one; the page shows it in another place. */
window.LessonKit = (() => {
const tb = (h, r) => `<div class="tscroll" style="overflow-x:auto"><table class="nt"><thead><tr>${h.map(x => `<th>${x}</th>`).join('')}</tr></thead><tbody>${r.map(w => `<tr>${w.map(x => `<td>${x}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
const ul = a => `<ul>${a.map(x => `<li>${x}</li>`).join('')}</ul>`;
const box = (t, h) => `<div class="nbox tip" style="margin-top:.8em"><h3>${t}</h3>${h}</div>`;
return {
  tb, ul, box,
  A: (scene, t, who, say) => ({ t, lab: 'चलचित्र', who, say, type: 'anim', scene }),
  H: (t, who, say, html) => ({ t, lab: 'शिका', who, say, type: 'html', html }),
  TB: (t, who, say, head, rows, after = '') => ({ t, lab: 'शिका', who, say, type: 'html', html: tb(head, rows) + after }),
  G: rows => ({ t: 'शब्दकोश', lab: 'शब्द', who: 'priya', say: 'CBT मधील इंग्रजी शब्द. वाचा, मग <b>"मराठी लपवा"</b> दाबून सराव करा.', type: 'gloss', rows }),
  K: (t, say, labels, items) => ({ t, lab: 'विचार करा', who: 'rahul', say, type: 'tick', labels, items }),
  O: (say, items) => ({ t: 'योग्य क्रम लावा', lab: 'कृती', who: 'rahul', say, type: 'order', items }),
  Q: (...qs) => ({ t: 'चाचणी', lab: 'चाचणी', who: 'sir', say: `<b>${qs.length} प्रश्न</b>. चुकलात तर मागे जाऊन चलचित्र पुन्हा पाहा.`, type: 'quiz', qs: qs.map(([q, m, o, w], i) => { const a = (q.length + i * 3) % o.length, p = o.slice(1); p.splice(a, 0, o[0]); return { src: 'सराव', q, m, o: p, a, w }; }) }),
  L: (t, end, ...steps) => ({ t, steps, end }),
};
})();
