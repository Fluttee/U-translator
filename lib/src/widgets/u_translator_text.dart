import 'package:flutter/widgets.dart';

import '../u_translator.dart';
import 'u_translator_builder.dart';
import 'u_translator_span_builder.dart';

/// Custom [Text] widget that translate the given [data] from [from] language to [to] language if [to] is not null.
///
/// It shows the original first, then the translation, see
/// [UTranslatorBuilder].
class UTranslatorText extends Text {
  /// Creates a [Text] that translates its data.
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

  /// Creates a [Text.rich] that translates its span, see
  /// [UTranslatorSpanBuilder].
  const UTranslatorText.rich(
    super.textSpan, {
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
  }) : super.rich();

  /// The language of the text. If null, the service finds it.
  final String? from;

  /// The language to translate to. If null, [UTranslator.outputLanguage].
  final String? to;

  @override
  Widget build(BuildContext context) {
    final data = this.data;

    if (data == null) {
      return UTranslatorSpanBuilder(
        span: textSpan!,
        from: from ?? 'auto',
        to: to,
        onTranslatedBuilder: (_, translatedSpan) {
          return Text.rich(
            translatedSpan,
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

    return UTranslatorBuilder(
      text: data,
      from: from ?? 'auto',
      to: to,
      onTranslatedBuilder: (_, translatedText) {
        return Text(
          translatedText,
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
