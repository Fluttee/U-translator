import 'package:flutter/material.dart';

import '../../u_translator.dart';

/// Custom [Text] widget that translate the given [data] from [from] language to [to] language if [to] is not null.
class UTranslatorText extends Text {
  const UTranslatorText(
    super.data, {
    super.key,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    super.locale,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.semanticsLabel,
    super.textWidthBasis,
    super.textHeightBehavior,
    super.selectionColor,
    this.from,
    this.to,
  });

  final String? from;
  final String? to;

  UTranslator get _uTranslator => UTranslator.instance;

  @override
  Widget build(BuildContext context) {
    final data = this.data;

    if (data == null) {
      return this;
    }

    return FutureBuilder(
      future: _uTranslator.translate(data, from: from, to: to),
      builder: (_, snapshot) {
        final translatedText = snapshot.data ?? data;

        return Text(
          translatedText,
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
      },
    );
  }
}
