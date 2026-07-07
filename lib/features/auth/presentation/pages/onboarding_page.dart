import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
import 'package:kalan/core/providers/locale_provider.dart';
import 'package:kalan/core/providers/learning_language_provider.dart';
import 'home_page.dart';

const _kPrimary        = Color(0xFF534AB7);
const _kPrimaryLight   = Color(0xFF7F77DD);
const _kPrimaryLighter = Color(0xFFEEEDFE);
const _kAccent         = Color(0xFF1D9E75);
const _kDark           = Color(0xFF0F0F1A);
const _kBorder         = Color(0xFFE5E4DC);
const _kTextMuted      = Color(0xFF888780);
const _kWarning        = Color(0xFFBA7517);

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  late String _selected;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(learningLanguageProvider);
  }

  String _subtitle(LearningLang lang, AppLocalizations l) {
    switch (lang.code) {
      case 'fr': return l.frCoursesAvailable;
      case 'en': return l.enCoursesAvailable;
      case 'bm': return l.bambaraNoteInfo;
      default:   return '';
    }
  }

  Color _subtitleColor(String code) {
    if (code == 'bm') return _kWarning;
    return _kAccent;
  }

  @override
  Widget build(BuildContext context) {
    final l    = AppLocalizations.of(context)!;
    final wide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: Stack(children: [
        Positioned(top: 0, left: 0, right: 0,
          child: Container(height: 180, color: _kDark)),
        SafeArea(
          child: SingleChildScrollView(
            child: Column(children: [

              // ── Header ──────────────────────────────────────
              Container(
                color: _kDark,
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Column(children: [
                  const Text('Kalan', style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800,
                    color: _kPrimaryLight, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Text(l.onboardingTitle, style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600,
                    color: Colors.white, height: 1.3),
                    textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(l.onboardingSubtitle, style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.6)),
                    textAlign: TextAlign.center),
                ]),
              ),

              // ── Language cards ───────────────────────────────
              Center(
                child: Container(
                  width: wide ? 500 : double.infinity,
                  margin: EdgeInsets.symmetric(
                    horizontal: wide ? 0 : 20, vertical: 24),
                  child: Column(children: [
                    ...kLearningLanguages.map((lang) {
                      final active   = _selected == lang.code;
                      final subtitle = _subtitle(lang, l);
                      final color    = _subtitleColor(lang.code);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = lang.code),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: active ? _kPrimaryLighter : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active ? _kPrimary : _kBorder,
                                width: active ? 2 : 0.5),
                              boxShadow: active ? [BoxShadow(
                                color: _kPrimary.withValues(alpha: 0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4))] : [],
                            ),
                            child: Row(children: [
                              Text(lang.flag,
                                style: const TextStyle(fontSize: 32)),
                              const SizedBox(width: 14),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(lang.nativeName, style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700,
                                    color: active
                                      ? _kPrimary
                                      : const Color(0xFF1A1A1A))),
                                  const SizedBox(height: 3),
                                  Row(children: [
                                    Container(
                                      width: 6, height: 6,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: color),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(child: Text(subtitle,
                                      style: TextStyle(
                                        fontSize: 11, color: color,
                                        fontWeight: FontWeight.w500),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis)),
                                  ]),
                                ],
                              )),
                              AnimatedOpacity(
                                opacity: active ? 1 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: Container(
                                  width: 28, height: 28,
                                  decoration: const BoxDecoration(
                                    color: _kPrimary,
                                    shape: BoxShape.circle),
                                  child: const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 16),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 24),

                    // ── Continue button ──────────────────────
                    _loading
                      ? const CircularProgressIndicator(color: _kPrimary)
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _continue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _kPrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            child: Text(l.onboardingContinue,
                              style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                          ),
                        ),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Future<void> _continue() async {
    setState(() => _loading = true);
    await ref.read(learningLanguageProvider.notifier).setLanguage(_selected);
    await ref.read(onboardingProvider.notifier).markDone();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }
}