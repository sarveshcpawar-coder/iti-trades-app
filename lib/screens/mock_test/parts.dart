import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/mock_test.dart';
import '../../models/videos.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import '../help_screens.dart' show mailSupport;
import '../video_screen.dart';

/// Page frame of the test list screens: back button, small line, title.
class TestsPage extends StatelessWidget {
  const TestsPage({
    super.key,
    required this.title,
    required this.children,
    this.sub = '',
    this.width = 760,
  });
  final String title, sub;
  final List<Widget> children;
  final double width;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: K.cream,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          MaxWidth(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SquareButton(
                      icon: Icons.arrow_back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sub.isNotEmpty)
                            Text(
                              sub,
                              style: const TextStyle(
                                color: K.muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          Text(title, style: K.serifStyle(24), maxLines: 2),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...children,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// A question picture. Tap to see it large.
class QuestionPicture extends StatelessWidget {
  const QuestionPicture(this.name, {super.key, this.height = 170});
  final String name;
  final double height;

  @override
  Widget build(BuildContext context) {
    Widget img({double? h, BoxFit fit = BoxFit.contain}) => Image.memory(
      questionPicture(name) ?? Uint8List(0),
      height: h,
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Picture missing'),
      ),
    );
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (c) => Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: InteractiveViewer(
                    maxScale: 6,
                    child: SizedBox(
                      width: 900,
                      child: img(fit: BoxFit.fitWidth),
                    ),
                  ),
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: IconButton(
                    tooltip: tr(context, 'Close'),
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(c),
                  ),
                ),
              ],
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: K.ink, width: 2),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height),
            child: img(),
          ),
        ),
      ),
    );
  }
}

/// How an option looks: plain, picked, or marked right or wrong.
enum OptionLook { plain, picked, right, wrong }

class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.letter,
    required this.text,
    this.textMr = '',
    this.image = '',
    this.look = OptionLook.plain,
    this.note = '',
    this.onTap,
  });
  final String letter, text, textMr, image, note;
  final OptionLook look;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = look != OptionLook.plain;
    final color = switch (look) {
      OptionLook.plain => K.paper,
      OptionLook.picked => K.sky,
      OptionLook.right => K.lime,
      OptionLook.wrong => K.pink,
    };
    return InkBox(
      color: color,
      radius: 18,
      shadow: look == OptionLook.right ? 3 : 0,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? K.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: K.ink, width: 2),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: on ? Colors.white : K.ink,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: image.isNotEmpty
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      color: Colors.white,
                      constraints: const BoxConstraints(maxHeight: 76),
                      child: Image.memory(
                        questionPicture(image) ?? Uint8List(0),
                        filterQuality: FilterQuality.medium,
                        semanticLabel: tr(context, 'Option $letter picture'),
                        errorBuilder: (_, _, _) => PlainText(text),
                      ),
                    ),
                  )
                : Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: text,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15.5,
                          ),
                        ),
                        if (textMr.isNotEmpty && textMr != text)
                          TextSpan(text: ' · $textMr', style: K.mrStyle(15.5)),
                      ],
                    ),
                  ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 78),
              child: Text(
                note,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The options of [q] with the right one, and the trainee's pick, marked.
List<Widget> markedOptions(Question q, int? chosen) => [
  for (var i = 0; i < q.options.length; i++)
    Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: OptionTile(
        key: Key('option$i'),
        letter: String.fromCharCode(65 + i),
        text: q.options[i],
        textMr: q.optionMr(i),
        image: q.optionImage(i),
        look: q.isRight(i)
            ? OptionLook.right
            : i == chosen
            ? OptionLook.wrong
            : OptionLook.plain,
        note: q.isRight(i)
            ? (i == chosen ? 'Your answer, correct' : 'Correct answer')
            : i == chosen
            ? 'Your answer'
            : '',
      ),
    ),
];

/// The yellow explanation box.
class ExplanationBox extends StatelessWidget {
  const ExplanationBox(this.q, {super.key});
  final Question q;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('explanation'),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: K.sun,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: K.ink, width: 2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'स्पष्टीकरण · Explanation',
          style: K.mrStyle(14, color: K.ink, weight: FontWeight.w800),
        ),
        if (q.explainMr.isNotEmpty)
          PlainText(
            q.explainMr,
            style: K.mrStyle(16, color: K.ink, weight: FontWeight.w600),
          ),
        if (q.explain.isNotEmpty) PlainText(q.explain),
      ],
    ),
  );
}

bool hasExplanation(Question q) =>
    q.explain.isNotEmpty || q.explainMr.isNotEmpty;

/// "Asked in 2024 · 2026" for a PYQ, else ''.
String askedIn(Question q) =>
    q.asked.isEmpty ? '' : 'Asked in ${q.asked.join(' · ')}';

/// One question with its answer marked, for results and the question bank.
class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.n,
    required this.q,
    this.chosen,
    this.status = '',
    this.explain = true,
  });
  final int n;
  final Question q;
  final int? chosen;

  /// "Right", "Wrong" or "Skipped"; empty when only reading.
  final String status;
  final bool explain;

  @override
  Widget build(BuildContext context) => InkBox(
    color: K.cream,
    radius: 22,
    shadow: 3,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Sticker(
              ['Q$n', if (status.isNotEmpty) status].join(' · '),
              color: switch (status) {
                'Right' => K.lime,
                'Wrong' => K.pink,
                _ => K.paper,
              },
              textColor: K.ink,
              angle: 0,
            ),
            if (askedIn(q).isNotEmpty)
              Text(
                askedIn(q),
                style: const TextStyle(
                  color: K.muted,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        QuestionText(q),
        const SizedBox(height: 12),
        ...markedOptions(q, chosen),
        if (explain && hasExplanation(q)) ExplanationBox(q),
        if (explain && q.video.isNotEmpty) ...[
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
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            key: Key('report$n'),
            style: TextButton.styleFrom(foregroundColor: K.muted),
            icon: const Icon(Icons.flag_outlined, size: 16),
            label: const Text('Report this question'),
            onPressed: () => mailSupport(
              context,
              'Wrong question ${q.id}',
              'What is wrong in this question?',
              about: 'Question ${q.id}: ${q.q}',
            ),
          ),
        ),
      ],
    ),
  );
}

/// Question in Marathi and English with its picture.
class QuestionText extends StatelessWidget {
  const QuestionText(this.q, {super.key, this.mr = true, this.en = true});
  final Question q;
  final bool mr, en;

  @override
  Widget build(BuildContext context) {
    final showMr = mr && q.qMr.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showMr)
          PlainText(
            q.qMr,
            style: K.mrStyle(19, color: K.ink, weight: FontWeight.w800),
          ),
        if (en || !showMr)
          PlainText(
            q.q,
            style: showMr
                ? const TextStyle(color: K.muted, fontSize: 15)
                : const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        if (q.image.isNotEmpty) ...[
          const SizedBox(height: 10),
          QuestionPicture(q.image),
        ],
      ],
    );
  }
}
