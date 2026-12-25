import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../theme.dart';

const wdEn3 = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Back button, a small line and the title, at the top of a screen.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle({
    super.key,
    required this.kicker,
    required this.title,
    this.trailing,
    this.inset = 20,
  });
  final double inset;
  final String kicker;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(inset, 12, inset, 12),
    child: Row(
      children: [
        SquareButton(
          key: const Key('back'),
          icon: Icons.arrow_back,
          onTap: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kicker,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: K.muted, fontSize: 13.5),
              ),
              Text(title, style: K.serifStyle(24)),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// A small coloured label, e.g. Present or Day 31.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: K.ink, width: 1.6),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
    ),
  );
}
