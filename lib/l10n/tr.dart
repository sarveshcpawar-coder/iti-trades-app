import 'package:material_ui/material_ui.dart' as m;
import 'package:material_ui/material_ui.dart' hide Text;

import 'marathi.dart';

/// The menu language around it: true for Marathi, false for English.
class MenuLanguage extends InheritedWidget {
  const MenuLanguage({super.key, required this.marathi, required super.child});
  final bool marathi;

  static bool marathiOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MenuLanguage>()?.marathi ??
      false;

  @override
  bool updateShouldNotify(MenuLanguage old) => marathi != old.marathi;
}

final _number = RegExp(r'\d+(?:[.,:]\d+)*');

/// [english] in the menu language. The words are in marathi.dart; what is
/// not there stays as it is. A number is written `#` there, so
/// '12 questions' is found as '# questions'.
String tr(BuildContext context, String english) =>
    MenuLanguage.marathiOf(context) ? toMarathi(english) : english;

String toMarathi(String english) => _find(english) ?? english;

String? _find(String english) {
  final whole = marathi[english];
  if (whole != null) return whole;
  final numbers = [for (final x in _number.allMatches(english)) x[0]!];
  if (numbers.isNotEmpty) {
    final line = marathi[english.replaceAll(_number, '#')];
    if (line != null) {
      var i = 0;
      return line.replaceAllMapped('#', (_) => numbers[i++]);
    }
  }
  // Several lines or paragraphs: each by itself.
  if (english.contains('\n')) {
    final lines = english.split('\n');
    final there = [for (final l in lines) _find(l)];
    if (there.every((l) => l == null)) return null;
    return [for (final (i, l) in there.indexed) l ?? lines[i]].join('\n');
  }
  // 'Fitter · Lesson plans · both years': each part by itself.
  if (english.contains('·')) {
    var any = false;
    final parts = [
      for (final p in english.split('·'))
        if (_find(p.trim()) case final String t)
          () {
            any = true;
            return p.replaceFirst(p.trim(), t);
          }()
        else
          p,
    ];
    return any ? parts.join('·') : null;
  }
  for (final e in marathiStarts.entries) {
    if (english.startsWith(e.key)) {
      final rest = english.substring(e.key.length);
      return '${e.value}${_find(rest) ?? rest}';
    }
  }
  for (final e in marathiEnds.entries) {
    if (english.endsWith(e.key)) {
      return english.substring(0, english.length - e.key.length) + e.value;
    }
  }
  return null;
}

/// Text that is never translated: names, questions and their answers.
typedef PlainText = m.Text;

/// The usual [m.Text], in the menu language. Screens import this one in its
/// place, so a new label only needs a line in marathi.dart. Lessons,
/// questions, names and printed forms use [PlainText].
class Text extends StatelessWidget {
  const Text(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : span = null;

  const Text.rich(
    InlineSpan this.span, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : data = null;

  final String? data;
  final InlineSpan? span;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) => data == null
      ? m.Text.rich(
          span!,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
        )
      : m.Text(
          tr(context, data!),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
        );
}
