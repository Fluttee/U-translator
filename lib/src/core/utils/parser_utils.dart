import 'dart:convert';

/// Utility class to parse the result from API
class ParserUtils {
  const ParserUtils._();

  /// Parse the result from Google Translate API
  ///
  /// For example input
  /// ```json
  /// [[["Bonjour le monde!","Hello, World!",null,null,10]],null,"en",null,null,null,null,[]]
  /// ```
  ///
  /// Get `Bonjour, Monde!` as output
  static String? parseGoogleTranslateResult(Object? input) {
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
