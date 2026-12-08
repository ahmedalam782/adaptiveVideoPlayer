import 'package:material_ui/material_ui.dart';

final RegExp _letter = RegExp(
  r'[A-Za-z\u00C0-\u024F\u0370-\u052F\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF]',
);

/// The direction of text that came from the app, decided by its first letter,
/// so English keeps its full stop at the end in an Arabic app and the other way
/// round. `null` when it has no letters.
TextDirection? contentDirection(String text) {
  final first = _letter.firstMatch(text)?.group(0);
  if (first == null) return null;
  return first.codeUnitAt(0) >= 0x0590 ? TextDirection.rtl : TextDirection.ltr;
}

/// A [Text] that reads in its own direction but lines up with the layout.
class ContentText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const ContentText(
    this.data, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final layout = Directionality.of(context);
    return Text(
      data,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textDirection: contentDirection(data) ?? layout,
      textAlign: layout == TextDirection.rtl ? TextAlign.right : TextAlign.left,
    );
  }
}
