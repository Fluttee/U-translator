import 'package:flutter/widgets.dart';

import '../widgets/u_translator_text.dart';

/// [Text] extension to translate it
extension UTranslatorTextWidgetExtension on Text {
  /// This text as a [UTranslatorText], a `Text.rich` too
  Text translate({
    String? from,
    String? to,
  }) {
    final data = this.data;

    if (data == null) {
      return UTranslatorText.rich(
        textSpan!,
        from: from,
        to: to,
        key: key,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    }

    return UTranslatorText(
      data,
      from: from,
      to: to,
      key: key,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
