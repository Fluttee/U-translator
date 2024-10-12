import '../constants/endpoints/google_client_endpoints.dart';
import '../constants/endpoints/google_translation_endpoints.dart';
import '../constants/enums/translation_services.dart';
import 'google_client_service.dart';
import 'google_translation_service.dart';
import 'translation_service.dart';

class TranslationServiceFactory {
  const TranslationServiceFactory._();

  static TranslationService create(TranslationServices? service) {
    switch (service) {
      case TranslationServices.googleClient:
        final enpoints = GoogleClientEndPoints();
        return GoogleClientService(enpoints: enpoints);
      case TranslationServices.google:
      default:
        final enpoints = GoogleTranslationEndPoints();
        return GoogleTranslationService(enpoints: enpoints);
    }
  }
}
