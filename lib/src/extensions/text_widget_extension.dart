import 'package:flutter/material.dart';

import '../widgets/u_translator_text.dart';

/// Text widget extension to translate strings
extension UTranslatorTextWidgetExtension on Text {
  /// This methos will translate the text everytime the widget is rebuilt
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
