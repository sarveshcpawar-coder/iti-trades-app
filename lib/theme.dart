import 'package:material_ui/material_ui.dart';

/// KaushalKit look: deep navy for trust, saffron for action, green for
/// "unlocked". Change the name and colours here.
class Brand {
  static const name = 'KaushalKit';
  static const nameMr = 'कौशल किट';
  static const tagline = 'ITI शिक्षक व प्रशिक्षणार्थींसाठी';
  static const taglineEn = 'Teaching kits for ITI instructors';

  static const navy = Color(0xFF0B2A5B);
  static const navyDeep = Color(0xFF071C3F);
  static const navySoft = Color(0xFF1C4587);
  static const saffron = Color(0xFFF28C28);
  static const saffronSoft = Color(0xFFFFF1E2);
  static const green = Color(0xFF138A4B);
  static const greenSoft = Color(0xFFE6F5EC);
  static const page = Color(0xFFF3F5FA);
  static const ink = Color(0xFF14213D);
  static const muted = Color(0xFF5B6780);
  static const line = Color(0xFFDCE2EE);

  /// One colour per trade, for its icon tile.
  static const tradeColors = <String, Color>{
    'plumber': Color(0xFF1565C0),
    'employability': Color(0xFF6A1B9A),
    'fitter': Color(0xFF455A64),
    'electrician': Color(0xFFE65100),
    'copa': Color(0xFF00838F),
    'welder': Color(0xFFC62828),
  };

  static const moduleColors = <String, Color>{
    'interactive': Color(0xFF1565C0),
    'documents': Color(0xFF6A1B9A),
    'mock_papers': Color(0xFFE65100),
    'digital_lab': Color(0xFF00838F),
  };

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: navy,
      primary: navy,
      secondary: saffron,
      surface: Colors.white,
    );
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: 'Mukta',
      scaffoldBackgroundColor: page,
    );
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Mukta',
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: saffron,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(
            fontFamily: 'Mukta',
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F9FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: navy, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: saffronSoft,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: 'Mukta',
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    );
  }
}

/// The placeholder logo: a navy shield with a saffron gear and an open book.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final r = RRect.fromRectAndRadius(
      Offset.zero & s,
      Radius.circular(w * 0.24),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.navySoft, Brand.navyDeep],
        ).createShader(Offset.zero & s),
    );
    // Gear
    final c = Offset(w * 0.5, w * 0.42);
    final gear = Paint()..color = Brand.saffron;
    const teeth = 8;
    for (var i = 0; i < teeth; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * 3.14159 * 2 / teeth);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -w * 0.22),
            width: w * 0.1,
            height: w * 0.1,
          ),
          Radius.circular(w * 0.02),
        ),
        gear,
      );
      canvas.restore();
    }
    canvas.drawCircle(c, w * 0.2, gear);
    canvas.drawCircle(c, w * 0.09, Paint()..color = Brand.navy);
    // Open book
    final book = Paint()..color = Colors.white;
    final y = w * 0.7;
    final left = Path()
      ..moveTo(w * 0.5, y + w * 0.04)
      ..quadraticBezierTo(w * 0.36, y - w * 0.04, w * 0.2, y)
      ..lineTo(w * 0.2, y + w * 0.12)
      ..quadraticBezierTo(w * 0.36, y + w * 0.08, w * 0.5, y + w * 0.16)
      ..close();
    final right = Path()
      ..moveTo(w * 0.5, y + w * 0.04)
      ..quadraticBezierTo(w * 0.64, y - w * 0.04, w * 0.8, y)
      ..lineTo(w * 0.8, y + w * 0.12)
      ..quadraticBezierTo(w * 0.64, y + w * 0.08, w * 0.5, y + w * 0.16)
      ..close();
    canvas.drawPath(left, book);
    canvas.drawPath(right, book..color = const Color(0xFFE3EAF7));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small rounded label, e.g. "Ready", "Coming soon", "Unlocked".
class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    required this.color,
    required this.bg,
    this.icon,
  });
  final String text;
  final Color color;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// Rounded square with a white icon on a colour, for trades and modules.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, required this.color, this.size = 48});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Icon(icon, color: color, size: size * 0.56),
  );
}
