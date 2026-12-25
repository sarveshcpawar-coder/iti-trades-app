import 'package:material_ui/material_ui.dart' hide Text;

import 'l10n/tr.dart';

/// Kaushalya's look, from the youthful v2 design: warm cream pages, ink
/// outlines with hard shadows, deep green, saffron and sunny yellow.
class K {
  static const name = 'Kaushalya';
  static const nameMr = 'कौशल्य';
  static const tagMr = 'कौशल्य शिका, आत्मविश्वासाने शिकवा';
  static const supportEmail = 'kaushalyaskillapp@gmail.com';

  /// "1.0.0 (52)": the version and build number, set by the build.
  static const version =
      '${String.fromEnvironment('FLUTTER_BUILD_NAME', defaultValue: 'test')} '
      '(${String.fromEnvironment('FLUTTER_BUILD_NUMBER', defaultValue: 'local')})';

  /// The build number, or null in a build made by hand.
  static final build = int.tryParse(
    const String.fromEnvironment('FLUTTER_BUILD_NUMBER'),
  );

  static const notGovt =
      'Kaushalya is an independent app. It is not a government app and is '
      'not linked to DGT or any government body.';

  static const cream = Color(0xFFFFF6E4);
  static const paper = Color(0xFFFFFDF8);
  static const ink = Color(0xFF14251F);
  static const muted = Color(0xFF5E6B66);
  static const green = Color(0xFF0D5A42);
  static const green2 = Color(0xFF16805E);
  static const saffron = Color(0xFFFF8A00);
  static const sun = Color(0xFFFFC93C);
  static const sky = Color(0xFF8ED2FF);
  static const pink = Color(0xFFFFA3C7);
  static const lime = Color(0xFFCDF26E);
  static const lilac = Color(0xFFC9B8FF);
  static const mint = Color(0xFFA9E8CF);

  static const serif = 'Fraunces';
  static const sans = 'PlusJakartaSans';
  static const mr = 'Baloo2';
  static const hand = 'Kalam';
  static const fallback = ['Baloo2'];

  static const moduleColors = <String, Color>{
    'interactive': sky,
    'lesson_plans': sun,
    'demo_plans': pink,
    'split_up': mint,
    'mock_papers': lilac,
    'digital_lab': lime,
    'videos': pink,
  };

  static TextStyle serifStyle(double size, {Color color = ink}) => TextStyle(
    fontFamily: serif,
    fontFamilyFallback: fallback,
    fontSize: size,
    height: 1.04,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: color,
  );

  static TextStyle mrStyle(
    double size, {
    Color color = muted,
    FontWeight weight = FontWeight.w600,
  }) => TextStyle(
    fontFamily: mr,
    fontSize: size,
    fontWeight: weight,
    color: color,
  );

  static const label = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.6,
    color: muted,
  );

  static ThemeData theme() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        primary: green,
        secondary: saffron,
        surface: paper,
      ),
      fontFamily: sans,
      fontFamilyFallback: fallback,
      scaffoldBackgroundColor: cream,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: _border(),
        enabledBorder: _border(),
        focusedBorder: _border(color: green, width: 2.5),
      ),
    );
  }

  static OutlineInputBorder _border({Color color = ink, double width = 2}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
}

/// A box with an ink outline and a hard offset shadow: the design's card.
class InkBox extends StatelessWidget {
  const InkBox({
    super.key,
    required this.child,
    this.color = K.paper,
    this.radius = 22,
    this.shadow = 4,
    this.padding,
    this.onTap,
  });
  final Widget child;
  final Color color;
  final double radius;
  final double shadow;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    Widget body = Padding(padding: padding ?? EdgeInsets.zero, child: child);
    if (onTap != null) {
      body = Material(
        color: Colors.transparent,
        child: InkWell(borderRadius: r, onTap: onTap, child: body),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: r,
        border: Border.all(color: K.ink, width: 2),
        boxShadow: shadow == 0
            ? null
            : [BoxShadow(color: K.ink, offset: Offset(shadow, shadow))],
      ),
      child: ClipRRect(borderRadius: r, child: body),
    );
  }
}

/// The design's chunky button.
class InkButton extends StatelessWidget {
  const InkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = K.saffron,
    this.textColor = Colors.white,
    this.icon,
    this.height = 56,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.5 : 1,
    child: InkBox(
      color: color,
      radius: 18,
      onTap: onPressed,
      child: SizedBox(
        height: height - 4,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Rounded label with an ink outline. [on] fills it with ink.
class InkChip extends StatelessWidget {
  const InkChip(
    this.text, {
    super.key,
    this.on = false,
    this.color = K.paper,
    this.onTap,
  });
  final String text;
  final bool on;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: on ? K.ink : color,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: K.ink, width: 2),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: on ? Colors.white : K.ink,
        ),
      ),
    ),
  );
}

/// A tilted sticker, e.g. "Best value".
class Sticker extends StatelessWidget {
  const Sticker(
    this.text, {
    super.key,
    this.color = K.saffron,
    this.textColor = Colors.white,
    this.angle = -0.05,
  });
  final String text;
  final Color color;
  final Color textColor;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: K.ink, width: 2),
        boxShadow: const [BoxShadow(color: K.ink, offset: Offset(2, 2))],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    ),
  );
}

/// Square button with an outline, used for Back and similar.
class SquareButton extends StatelessWidget {
  const SquareButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 42,
  });
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => InkBox(
    radius: 14,
    shadow: 0,
    onTap: onTap,
    child: SizedBox(
      width: size - 4,
      height: size - 4,
      child: Icon(icon, color: K.ink, size: 22),
    ),
  );
}

/// A trade or other illustration from assets/art.
class Art extends StatelessWidget {
  const Art(this.name, {super.key, this.height});
  final String name;
  final double? height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/art/$name.png',
    height: height,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
  );
}

class KaushalyaLogo extends StatelessWidget {
  const KaushalyaLogo({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/art/logo.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
  );
}

/// Small rounded icon box for a module, in its colour.
class ModuleIcon extends StatelessWidget {
  const ModuleIcon(this.icon, {super.key, required this.color, this.size = 40});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size * 0.3),
      border: Border.all(color: K.ink, width: 2),
    ),
    child: Icon(icon, size: size * 0.52, color: K.ink),
  );
}
