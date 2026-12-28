import 'package:flutter/widgets.dart';

import '../core/utils/log_utils.dart';
import '../core/utils/span_markup.dart';
import 'u_translator_builder.dart';

/// Builds a widget from a translated span.
typedef OnTranslatedSpanBuilder = Widget Function(
  BuildContext context,
  InlineSpan translatedSpan,
);

/// Like [UTranslatorBuilder], for a [span] with styles, links and widgets.
///
/// The whole text is translated at once, and each piece keeps its style and
/// its recognizer. The pieces can change places, as the other language needs.
///
/// A `semanticsLabel` is not translated.
///
/// If the service loses a link or a widget, the original stays.
class UTranslatorSpanBuilder extends StatelessWidget {
  /// Creates a widget that translates [span].
  const UTranslatorSpanBuilder({
    super.key,
    required this.span,
    this.from = 'auto',
    this.to,
    required this.onTranslatedBuilder,
  });

  /// The original
  final InlineSpan span;

  /// The language of [span], `auto` to let the service find it
  final String from;

  /// The language to translate to. If null, the output language of the app.
  final String? to;

  /// Builds the widget from the original, then from the translated span
  final OnTranslatedSpanBuilder onTranslatedBuilder;

  @override
  Widget build(BuildContext context) {
    final markup = SpanMarkup(span);

    return UTranslatorBuilder(
      text: markup.text,
      from: from,
      to: to,
      onTranslatedBuilder: (context, translatedText) {
        if (translatedText == markup.text) {
          return onTranslatedBuilder(context, span);
        }

        final translatedSpan = markup.read(translatedText);
        if (translatedSpan == null) {
          LogUtils.printLog('Broken tags in the answer: $translatedText');
        }
        return onTranslatedBuilder(context, translatedSpan ?? span);
      },
    );
  }
}
