import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Supported learning languages (only available ones) ────────────────────────
class LearningLang {
  final String code;
  final String flag;
  final String nativeName;
  final String availableCourses;

  const LearningLang({
    required this.code,
    required this.flag,
    required this.nativeName,
    required this.availableCourses,
  });
}

const kLearningLanguages = [
  LearningLang(code: 'fr', flag: '🇫🇷', nativeName: 'Français',   availableCourses: '1 cours disponible'),
  LearningLang(code: 'en', flag: '🇬🇧', nativeName: 'English',    availableCourses: 'Coming soon'),
  LearningLang(code: 'bm', flag: '🌍', nativeName: 'Bamanankan', availableCourses: 'Bientôt disponible'),
];

// ── Providers ─────────────────────────────────────────────────────────────────
const _kLearningLangKey   = 'kalan_learning_lang';
const _kOnboardingDoneKey = 'kalan_onboarding_done';

class LearningLanguageNotifier extends StateNotifier<String> {
  LearningLanguageNotifier() : super('fr') {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLearningLangKey);
    if (saved != null) state = saved;
  }

  Future<void> setLanguage(String code) async {
    state = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLearningLangKey, code);
  }
}

final learningLanguageProvider =
    StateNotifierProvider<LearningLanguageNotifier, String>(
  (ref) => LearningLanguageNotifier(),
);

// ── Onboarding done provider ──────────────────────────────────────────────────
class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_kOnboardingDoneKey) ?? false;
  }

  Future<void> markDone() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingDoneKey, true);
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, bool>(
  (ref) => OnboardingNotifier(),
);