import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class LocaleUtils {
  LocaleUtils._();

  static const Map<String, Map<String, String>> languageInfo = {
    'fr': {'native': 'Français',   'flag': '🇫🇷', 'region': 'Afrique francophone'},
    'en': {'native': 'English',    'flag': '🇬🇧', 'region': 'Global diaspora'},
    'bm': {'native': 'Bamanankan', 'flag': '🇲🇱', 'region': 'Mali, Guinée, Burkina'},
    'wo': {'native': 'Wolof',      'flag': '🇸🇳', 'region': 'Sénégal, Gambie'},
    'pt': {'native': 'Português',  'flag': '🇬🇼', 'region': 'Guinée-Bissau, Cap-Vert'},
    'ha': {'native': 'Hausa',      'flag': '🇳🇬', 'region': 'Nigeria, Niger, Ghana'},
    'sw': {'native': 'Kiswahili',  'flag': '🇰🇪', 'region': 'Afrique de l\'Est'},
    'yo': {'native': 'Yorùbá',     'flag': '🇳🇬', 'region': 'Nigeria, Bénin, Togo'},
    'ig': {'native': 'Igbo',       'flag': '🇳🇬', 'region': 'Nigeria'},
    'am': {'native': 'አማርኛ',       'flag': '🇪🇹', 'region': 'Éthiopie'},
    'ar': {'native': 'العربية',     'flag': '🇲🇦', 'region': 'Afrique du Nord'},
    'es': {'native': 'Español',    'flag': '🇪🇸', 'region': 'Diaspora'},
  };

  static Locale toLocale(String code) => Locale(code);
  static String flagOf(String code) => languageInfo[code]?['flag'] ?? '🌍';
  static String nativeNameOf(String code) => languageInfo[code]?['native'] ?? code;
  static String regionOf(String code) => languageInfo[code]?['region'] ?? '';
  static List<Locale> get supportedLocales =>
      AppConstants.supportedLanguageCodes.map(toLocale).toList();
}
