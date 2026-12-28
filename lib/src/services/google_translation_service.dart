import '../constants/endpoints/translation_endpoints.dart';
import '../models/translation_result.dart';
import 'translation_service.dart';

/// [GoogleTranslationService] class that provides access to the Google Translation Service.
class GoogleTranslationService extends TranslationService {
  GoogleTranslationService({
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
            'gtx', // 't' (should as default) or 'gtx' (blocking ip sometimes)
        'dt': 't',
        'op': 'translate',
        'sl': from,
        'tl': to,
      };

  /// Parse the result from Google Translate API
  ///
  /// For example input
  /// ```json
  /// [[["Bonjour le monde!","Hello, World!",null,null,10]],null,"en",null,null,null,null,[]]
  /// ```
  ///
  /// Get `Bonjour le monde!` from `en` as output. A long text comes in
  /// several pieces.
  @override
  TranslationResult? parser(Object? json) {
    if (json is! List || json.isEmpty) {
      return null;
    }

    final pieces = json[0];
    if (pieces is! List) {
      return null;
    }

    final text = StringBuffer();
    for (final piece in pieces) {
      if (piece is List && piece.isNotEmpty && piece[0] is String) {
        text.write(piece[0]);
      }
    }

    final from = json.length > 2 ? json[2] : null;

    return TranslationResult(
      text: text.toString(),
      from: from is String ? from : null,
    );
  }
}
