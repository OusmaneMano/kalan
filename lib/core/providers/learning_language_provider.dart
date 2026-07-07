import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Supported learning languages ──────────────────────────────────────────────
class LearningLang {
  final String code;
  final String flag;
  final String nativeName;

  const LearningLang({
    required this.code,
    required this.flag,
    required this.nativeName,
  });
}

const kLearningLanguages = [
  LearningLang(code: 'fr', flag: '🇫🇷', nativeName: 'Français'),
  LearningLang(code: 'en', flag: '🇬🇧', nativeName: 'English'),
  LearningLang(code: 'bm', flag: '🌍', nativeName: 'Bamanankan'),
];

// ── Providers ─────────────────────────────────────────────────────────────────
const _kLearningLangKey   = 'kalan_learning_lang';
const _kOnboardingDoneKey = 'kalan_onboarding_done';

class LearningLanguageNotifier extends StateNotifier<String> {
  LearningLanguageNotifier() : super('fr') {
    _load();
  }

  bool _loaded = false;
  bool get isLoaded => _loaded;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLearningLangKey);
    if (saved != null && saved.isNotEmpty) state = saved;
    _loaded = true;
  }

  Future<void> setLanguage(String code) async {
    state = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLearningLangKey, code);
  }

  Future<void> clearLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLearningLangKey);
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