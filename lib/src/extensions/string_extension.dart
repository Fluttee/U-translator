import 'dart:async';

import '../../u_translator.dart';

/// String extension to translate strings
extension UTranslatorStringExtension on String {
  UTranslator get _uTranslator => UTranslator.instance;

  Future<String> translate({
    String? from,
    String? to,
    OnTranslated? onTranslated,
  }) async {
    final text = this;

    try {
      final translatedText = await _uTranslator.translate(
        text,
        from: from,
        to: to,
        onTranslated: onTranslated,
      );

      return translatedText;
    } catch (e) {
      return text;
    }
  }
}
