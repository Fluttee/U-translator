import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/endpoints/translation_endpoints.dart';
import '../core/exceptions/translation_exception.dart';
import 'translation_service.dart';

/// [GoogleTranslationService] class that provides access to the Google Translation Service.
class GoogleTranslationService extends TranslationService {
  GoogleTranslationService({required TranslationEndPoints enpoints})
      : _enpoints = enpoints;

  final TranslationEndPoints _enpoints;

  @override
  TranslationEndPoints get enpoints => _enpoints;

  @override
  Future<String> translate(
    final String text,
    final String from,
    final String to,
  ) async {
    try {
      final uri = Uri.https(
        enpoints.baseUrl,
        enpoints.translate,
        {
          'client':
              'gtx', // 't' (should as default) or 'gtx' (blocking ip sometimes)
          'dt': 't',
          'op': 'translate',
          'q': text,
          'sl': from,
          'tl': to,
          // 'text': text, // Pefer to use `q` query parameter instead of `text` query parameter
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final body = response.body;
        return parser(body) ?? text;
      }

      throw TranslationException(
        message: 'Failed to translate',
        statusCode: response.statusCode,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Parse the result from Google Translate API
  ///
  /// For example input
  /// ```json
  /// [[["Bonjour le monde!","Hello, World!",null,null,10]],null,"en",null,null,null,null,[]]
  /// ```
  ///
  /// Get `Bonjour, Monde!` as output
  @override
  String? parser(Object? input) {
    final stringBuffer = StringBuffer();

    try {
      final jsonData = input is String ? jsonDecode(input) : input;

      if (jsonData is List && jsonData.isNotEmpty && jsonData[0] is List) {
        final results = jsonData[0] as List;
        for (var c = 0; c < results.length; c++) {
          final result = results[c] as List;
          if (result.isNotEmpty && result[0] is String) {
            stringBuffer.write(result[0]);
          }
        }
      }
    } catch (e) {
      return null;
    }

    final translated = stringBuffer.toString();

    return translated;
  }
}
