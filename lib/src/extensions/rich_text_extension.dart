import 'package:flutter/widgets.dart';

import '../widgets/u_translator_span_builder.dart';

/// [RichText] extension to translate its text
extension UTranslatorRichTextExtension on RichText {
  /// This widget with a translated text, see [UTranslatorSpanBuilder]
  Widget translate({
    String? from,
    String? to,
  }) {
    return UTranslatorSpanBuilder(
      key: key,
      span: text,
      from: from ?? 'auto',
      to: to,
      onTranslatedBuilder: (_, translatedSpan) => RichText(
        text: translatedSpan,
        textAlign: textAlign,
        textDirection: textDirection,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        locale: locale,
        strutStyle: strutStyle,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionRegistrar: selectionRegistrar,
        selectionColor: selectionColor,
      ),
    );
  }
}
