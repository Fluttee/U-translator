import '../constants/endpoints/translation_endpoints.dart';
import '../models/translation_result.dart';
import 'translation_service.dart';

/// [GoogleClientService] class that provides access to the Google Translation Service.
class GoogleClientService extends TranslationService {
  GoogleClientService({
    required TranslationEndPoints endPoints,
    super.client,
    super.timeout,
    super.retries,
  }) : _endPoints = endPoints;

  final TranslationEndPoints _endPoints;

  @override
  TranslationEndPoints get endPoints => _endPoints;

  @override
  Map<String, String> query(String from, String to) => {
        'client':
            'dict-chrome-ex', // Needs to be dict-chrome-ex or else you'll get a 403 error.
        'sl': from,
        'tl': to,
      };

  /// Parse the result from Google Translate API
  ///
  /// For example input
  /// ```json
  /// [["Bonjour le monde!","en"]]
  /// ```
  /// or, when the request names the source language, `["Bonjour le monde!"]`
  ///
  /// Get `Bonjour le monde!` as output
  @override
  TranslationResult? parser(Object? json) {
    if (json is! List || json.isEmpty) {
      return null;
    }

    final first = json[0];
    if (first is String) {
      return TranslationResult(text: first);
    }

    if (first is List && first.isNotEmpty && first[0] is String) {
      final from = first.length > 1 ? first[1] : null;
      return TranslationResult(
        text: first[0] as String,
        from: from is String ? from : null,
      );
    }

    return null;
  }
}
