class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = 'https://api.kalan.app/api/v1';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String languageKey = 'app_language';
  static const String onboardingKey = 'onboarding_done';

  // Supported locales
  static const List<String> supportedLanguageCodes = [
    'fr', // Français
    'en', // English
    'bm', // Bamanankan (Bambara)
    'wo', // Wolof
    'pt', // Português
    'ha', // Hausa
    'sw', // Kiswahili
    'yo', // Yorùbá
    'ig', // Igbo
    'am', // Amharic
    'ar', // Arabic
    'es', // Español
  ];

  // Free lesson limit (before paywall)
  static const int freeLessonLimit = 3;

  // Video quality options
  static const List<String> videoQualities = ['240p', '360p', '480p', '720p'];

  // Payment currencies by region
  static const Map<String, String> regionCurrencies = {
    'ML': 'XOF', // Mali — FCFA
    'SN': 'XOF', // Sénégal
    'CI': 'XOF', // Côte d'Ivoire
    'BF': 'XOF', // Burkina Faso
    'GN': 'GNF', // Guinée
    'FR': 'EUR', // France
    'DE': 'EUR', // Allemagne
    'BE': 'EUR', // Belgique
    'US': 'USD', // USA
    'CA': 'CAD', // Canada
  };
}
