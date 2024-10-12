import 'translation_endpoints.dart';

/// Google Translation Endpoints
class GoogleTranslationEndPoints extends TranslationEndPoints {
  /// Faster than translate.google.com
  ///
  /// It also provides far better translations compared to https://clients5.google.com/translate_a/t.
  @override
  String get baseUrl => 'translate.googleapis.com';

  /// Exaample url:
  /// curl --location 'https://translate.googleapis.com/translate_a/single?client=gtx&dt=t&q=Hello%2C%20World!&sl=en&op=translate&tl=fr'
  @override
  String get translate => '/translate_a/single';
}
