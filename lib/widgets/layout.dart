import 'package:material_ui/material_ui.dart';

/// Screens at least this wide (laptop, tablet in landscape) get the wide
/// layout: side menu, more columns, centred content.
const kWideBreakpoint = 840.0;

bool isWide(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// Keeps content to a readable width and centres it on big screens.
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.child, this.width = 1100});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
