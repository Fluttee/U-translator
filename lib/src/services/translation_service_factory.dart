import 'package:http/http.dart' as http;

import '../constants/endpoints/google_client_endpoints.dart';
import '../constants/endpoints/google_translation_endpoints.dart';
import '../constants/enums/translation_services.dart';
import 'google_client_service.dart';
import 'google_translation_service.dart';
import 'translation_service.dart';

class TranslationServiceFactory {
  const TranslationServiceFactory._();

  static TranslationService create(
    TranslationServices service, {
    http.Client? client,
    Duration timeout = TranslationService.defaultTimeout,
    int retries = TranslationService.defaultRetries,
  }) {
    switch (service) {
      case TranslationServices.googleClient:
        return GoogleClientService(
          endPoints: GoogleClientEndPoints(),
          client: client,
          timeout: timeout,
          retries: retries,
        );
      case TranslationServices.google:
        return GoogleTranslationService(
          endPoints: GoogleTranslationEndPoints(),
          client: client,
          timeout: timeout,
          retries: retries,
        );
    }
  }
}
