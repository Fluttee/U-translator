import 'package:flutter/widgets.dart';

import '../widgets/u_translator_text.dart';

/// [Text] extension to translate its data
extension UTranslatorTextWidgetExtension on Text {
  /// This text as a [UTranslatorText]
  ///
  /// A `Text.rich` has no plain data: it comes back as it is.
  Text translate({
    String? from,
    String? to,
  }) {
    final data = this.data;

    if (data == null) {
      return this;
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
