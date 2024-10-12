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
    if (input == null) {
      return null;
    }

    if (input is List) {
      var result = input;
      if (result.isNotEmpty && result[0] is List) {
        result = result[0] as List;
        if (result.isNotEmpty && result[0] is List) {
          result = result[0] as List;
          if (result.isNotEmpty && result[0] is String) {
            return result[0];
          }
        }
      }
    }

    if (input is String) {
      try {
        var result = jsonDecode(input);
        if (result is List) {
          if (result.isNotEmpty && result[0] is List) {
            result = result[0] as List;
            if (result.isNotEmpty && result[0] is List) {
              result = result[0] as List;
              if (result.isNotEmpty && result[0] is String) {
                return result[0];
              }
            }
          }
        }
      } catch (e) {
        return input;
      }
    }

    return null;
  }
}
