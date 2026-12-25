import '../u_translator.dart';

/// String extension to translate strings
extension UTranslatorStringExtension on String {
  /// Translate this text, see [UTranslator.translate]
  Future<String> translate({
    String? from,
    String? to,
    OnTranslated? onTranslated,
  }) {
    return UTranslator.instance.translate(
      this,
      from: from,
      to: to,
      onTranslated: onTranslated,
    );
  }
}
