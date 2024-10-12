import 'translation_endpoints.dart';

/// Google Client Endpoints
class GoogleClientEndPoints extends TranslationEndPoints {
  @override
  String get baseUrl => 'clients5.google.com';

  /// Exaample url:
  /// curl --location 'https://clients5.google.com/translate_a/t?client=dict-chrome-ex&sl=auto&tl=vi&q=Hello%2C%20World!'
  @override
  String get translate => '/translate_a/t';
}
