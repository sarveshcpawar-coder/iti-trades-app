import 'package:material_ui/material_ui.dart';

import '../../models/mock_test.dart';
import '../../models/videos.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import '../video_screen.dart';
import 'tests_screen.dart';

enum _Show { all, wrong, skipped }

/// Score, chapter-wise marks, then every question with the right answer,
/// the explanation and, where there is one, the explanation video.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result, this.timeUp = false});
  final Result result;
  final bool timeUp;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  _Show _show = _Show.all;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final idx = [
      for (var i = 0; i < r.questions.length; i++)
        if (_show == _Show.all ||
            (_show == _Show.wrong && r.chosen[i] != null && !r.isRight(i)) ||
            (_show == _Show.skipped && r.chosen[i] == null))
          i,
    ];
    final pass = r.percent >= 40;
    Widget stat(String n, String label, Color c) => Expanded(
      child: InkBox(
        color: c,
        radius: 18,
        shadow: 3,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Text(n, style: K.serifStyle(24)),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            MaxWidth(
              width: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SquareButton(
                        icon: Icons.close,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          r.test.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: K.serifStyle(20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkBox(
                    color: K.green,
                    radius: 26,
                    shadow: 6,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        if (widget.timeUp)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Sticker(
                              'Time up',
                              color: K.pink,
                              textColor: K.ink,
                            ),
                          ),
                        Text(
                          '${r.right} / ${r.questions.length}',
                          key: const Key('score'),
                          style: K.serifStyle(52, color: Colors.white),
                        ),
                        Text(
                          '${r.percent}% · ${pass ? 'Well done!' : 'Keep practising'}'
                          ' · time ${examClock(r.seconds)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      stat('${r.right}', 'Right', K.lime),
                      const SizedBox(width: 10),
                      stat('${r.wrong}', 'Wrong', K.pink),
                      const SizedBox(width: 10),
                      stat('${r.skipped}', 'Skipped', K.paper),
                    ],
                  ),
                  if (r.test.full) ...[
                    const SizedBox(height: 18),
                    const Text('CHAPTER-WISE', style: K.label),
                    const SizedBox(height: 8),
                    for (final e in r.byChapter().entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                e.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: e.value.$1 / e.value.$2,
                                  minHeight: 12,
                                  color: K.green2,
                                  backgroundColor: K.pink.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${e.value.$1}/${e.value.$2}'),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('ANSWERS & EXPLANATIONS', style: K.label),
                      ),
                      for (final s in _Show.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: InkChip(
                            switch (s) {
                              _Show.all => 'All',
                              _Show.wrong => 'Wrong',
                              _Show.skipped => 'Skipped',
                            },
                            on: _show == s,
                            onTap: () => setState(() => _show = s),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (idx.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Nothing here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: K.muted),
                      ),
                    ),
                  for (final i in idx)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _Review(
                        n: i + 1,
                        q: r.questions[i],
                        chosen: r.chosen[i],
                      ),
                    ),
                  const SizedBox(height: 8),
                  InkButton(
                    key: const Key('retake'),
                    label: 'Try again',
                    icon: Icons.refresh,
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => StartTestScreen(test: r.test),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.n, required this.q, required this.chosen});
  final int n;
  final Question q;
  final int? chosen;

  @override
  Widget build(BuildContext context) {
    final right = chosen == q.answer;
    return InkBox(
      radius: 20,
      shadow: 3,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Sticker(
                'Q$n',
                color: chosen == null
                    ? K.paper
                    : right
                    ? K.lime
                    : K.pink,
                textColor: K.ink,
                angle: 0,
              ),
              const SizedBox(width: 8),
              Text(
                chosen == null
                    ? 'Skipped'
                    : right
                    ? 'Right'
                    : 'Wrong',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              if (q.source.isNotEmpty)
                Text(q.source, style: const TextStyle(color: K.muted)),
            ],
          ),
          const SizedBox(height: 8),
          if (q.image.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Image.network(
                q.image,
                height: 140,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (q.qMr.isNotEmpty)
            Text(
              q.qMr,
              style: K.mrStyle(17, color: K.ink, weight: FontWeight.w800),
            ),
          Text(q.q, style: const TextStyle(color: K.muted)),
          const SizedBox(height: 8),
          for (var i = 0; i < q.options.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: i == q.answer
                    ? K.lime
                    : i == chosen
                    ? K.pink
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: i == q.answer || i == chosen ? K.ink : K.muted,
                  width: i == q.answer || i == chosen ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    '${String.fromCharCode(65 + i)}.  ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Expanded(
                    child: Text(
                      [
                        q.options[i],
                        if (q.optionMr(i).isNotEmpty &&
                            q.optionMr(i) != q.options[i])
                          q.optionMr(i),
                      ].join(' · '),
                    ),
                  ),
                  if (i == q.answer)
                    const Icon(Icons.check_circle, size: 20)
                  else if (i == chosen)
                    const Icon(Icons.cancel, size: 20),
                ],
              ),
            ),
          if (q.explain.isNotEmpty || q.explainMr.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: K.sun.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Explanation',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  if (q.explainMr.isNotEmpty)
                    Text(q.explainMr, style: K.mrStyle(15, color: K.ink)),
                  if (q.explain.isNotEmpty) Text(q.explain),
                ],
              ),
            ),
          ],
          if (q.video.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: InkChip(
                '▶  Watch explanation video',
                key: Key('video$n'),
                color: K.sky,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => VideoScreen(
                      video: VideoLink(
                        title: 'Q$n explanation',
                        youtubeId: q.video,
                        bunny: true,
                        chapters: '${clock(q.videoAt)} Explanation',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
