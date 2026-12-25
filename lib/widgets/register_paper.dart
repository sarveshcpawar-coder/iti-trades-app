import 'package:material_ui/material_ui.dart';

import '../l10n/tr.dart' show tr;
import '../theme.dart';

/// The official register look: ruled ledger paper, a red margin, a green
/// title band with gold rules, and a round seal.
class R {
  static const paper = Color(0xFFFBF7EC);
  static const rule = Color(0xFFD9E3EE);
  static const margin = Color(0xFFD98C8C);
  static const gold = Color(0xFFC9A227);
  static const maroon = Color(0xFF8B1E1E);
  static const presentBg = Color(0xFFE3F2E8);
  static const absentBg = Color(0xFFF8E1E1);
  static const offBg = Color(0xFFECE8DD);
  static const line = Color(0xFF3D4A44);
}

/// Ruled paper behind a register page.
class RegisterPaper extends StatelessWidget {
  const RegisterPaper({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(color: R.paper),
    child: CustomPaint(painter: const _RulePainter(), child: child),
  );
}

class _RulePainter extends CustomPainter {
  const _RulePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rule = Paint()
      ..color = R.rule
      ..strokeWidth = 1;
    for (double y = 32; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    final m = Paint()
      ..color = R.margin
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(14, 0), Offset(14, size.height), m);
    canvas.drawLine(const Offset(18, 0), Offset(18, size.height), m);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Green title band of a register page with gold rules and a seal.
class RegisterHeader extends StatelessWidget {
  const RegisterHeader({
    super.key,
    required this.titleMr,
    required this.title,
    required this.lines,
    this.onBack,
    this.actions = const [],
  });
  final String titleMr;
  final String title;
  final List<String> lines;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: K.green,
      border: Border(bottom: BorderSide(color: R.gold, width: 3)),
    ),
    child: SafeArea(
      bottom: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        decoration: BoxDecoration(
          border: Border.all(color: R.gold.withValues(alpha: 0.7), width: 1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final narrow = c.maxWidth < 620;
            final top = Row(
              children: [
                if (onBack != null) ...[
                  IconButton(
                    tooltip: tr(context, 'Back'),
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 4),
                ],
                const Seal(size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titleMr,
                        style: K.mrStyle(
                          13,
                          color: R.gold,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: K.serifStyle(22, color: Colors.white),
                      ),
                      for (final l in lines)
                        Text(
                          l,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!narrow) ...actions,
              ],
            );
            if (!narrow || actions.isEmpty) return top;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                top,
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: actions),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// Round seal with the Kaushalya mark, like an office stamp.
class Seal extends StatelessWidget {
  const Seal({super.key, this.size = 52});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.1),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: K.paper,
      border: Border.all(color: R.gold, width: 3),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
    ),
    child: const ClipOval(child: KaushalyaLogo()),
  );
}

/// A ruled section title, like the printed headings in a register.
class RegisterSection extends StatelessWidget {
  const RegisterSection(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 14, 16, 6),
    child: Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.only(bottom: 4),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: R.line, width: 1.5)),
            ),
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
                letterSpacing: 1,
                color: R.line,
              ),
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    ),
  );
}

/// Small square P / A mark.
class MarkBox extends StatelessWidget {
  const MarkBox(this.mark, {super.key, this.size = 34, this.onTap});
  final String? mark;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = mark == 'P';
    final a = mark == 'A';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size * 1.7,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p ? K.green : (a ? R.maroon : Colors.white),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p ? K.green : (a ? R.maroon : R.line)),
        ),
        child: Text(
          mark ?? '–',
          style: TextStyle(
            color: p || a ? Colors.white : R.line,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

String pct(double? v) => v == null ? '–' : '${v.toStringAsFixed(1)}%';
