import 'package:flutter/material.dart';
import 'package:kalan/shared/lang_meta.dart';
import 'login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';

const _kPrimary        = Color(0xFF534AB7);
const _kPrimaryLight   = Color(0xFF7F77DD);
const _kPrimaryLighter = Color(0xFFEEEDFE);
const _kAccent         = Color(0xFF1D9E75);
const _kAccentLight    = Color(0xFFE1F5EE);
const _kDark           = Color(0xFF0F0F1A);
const _kDarkCard       = Color(0xFF1A1A2E);
const _kBorder         = Color(0xFFE5E4DC);
const _kTextMuted      = Color(0xFF888780);
const _kTextSecondary  = Color(0xFF5F5E5A);

const _langs = kSupportedLangs;

const _featureIcons  = [Icons.translate_rounded, Icons.wifi_off_rounded, Icons.devices_rounded];
const _featureColors = [_kPrimary, _kAccent, Color(0xFF185FA5)];
const _featureBg     = [_kPrimaryLighter, _kAccentLight, Color(0xFFE6F1FB)];

void _goToLogin(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});
  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  bool _langMenuOpen = false;

  int get _langIndex {
    final code = ref.watch(localeProvider).languageCode;
    final i = _langs.indexWhere((l) => l.code == code);
    return i < 0 ? 0 : i;
  }

  void _selectLang(int i) {
    ref.read(localeProvider.notifier).state = Locale(_langs[i].code);
    setState(() => _langMenuOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = _langs[_langIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Navbar(lang: lang, l: l, onLangTap: () => setState(() => _langMenuOpen = !_langMenuOpen)),
                _HeroSection(l: l),
                _LangStrip(current: _langIndex, onSelect: _selectLang),
                _StatsRow(l: l),
                _WhySection(l: l),
                _CoursesSection(l: l),
                _CtaSection(l: l),
                const SizedBox(height: 32),
              ],
            ),
          ),
          if (_langMenuOpen)
            _LangMenu(current: _langIndex, onSelect: _selectLang, onDismiss: () => setState(() => _langMenuOpen = false)),
        ],
      ),
    );
  }
}

class _Navbar extends StatelessWidget {
  final LangMeta lang;
  final AppLocalizations l;
  final VoidCallback onLangTap;
  const _Navbar({required this.lang, required this.l, required this.onLangTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(children: [
        const Text('Kalan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _kPrimary)),
        const Spacer(),
        GestureDetector(
          onTap: onLangTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(border: Border.all(color: _kBorder), borderRadius: BorderRadius.circular(8), color: const Color(0xFFF5F5F0)),
            child: Row(children: [
              Text(lang.flag, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(lang.code.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _kTextSecondary)),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: _kTextMuted),
            ]),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => _goToLogin(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: _kPrimary, borderRadius: BorderRadius.circular(8)),
            child: Text(l.navLogin, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
      ]),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final AppLocalizations l;
  const _HeroSection({required this.l});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;
    return Container(
      color: _kDark,
      padding: EdgeInsets.symmetric(horizontal: wide ? 60 : 24, vertical: wide ? 64 : 40),
      child: wide
          ? Row(children: [Expanded(child: _HeroText(l: l)), const SizedBox(width: 40), _HeroCard(l: l)])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_HeroText(l: l), const SizedBox(height: 32), _HeroCard(l: l)]),
    );
  }
}

class _HeroText extends StatelessWidget {
  final AppLocalizations l;
  const _HeroText({required this.l});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: _kPrimary.withValues(alpha: 0.18),
          border: Border.all(color: _kPrimary.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(l.heroBadge, style: const TextStyle(fontSize: 12, color: _kPrimaryLight)),
      ),
      const SizedBox(height: 16),
      Text(l.heroLine1, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2)),
      Text(l.heroLine2, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: _kPrimaryLight, height: 1.2)),
      const SizedBox(height: 16),
      Text(l.heroSub, style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.6), height: 1.6)),
      const SizedBox(height: 28),
      Wrap(spacing: 12, runSpacing: 10, children: [
        ElevatedButton(
          onPressed: () => _goToLogin(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: _kPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          child: Text(l.ctaBtn, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        OutlinedButton(
          onPressed: () => _goToLogin(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(l.btnBrowse, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ]),
    ]);
  }
}

class _HeroCard extends StatelessWidget {
  final AppLocalizations l;
  const _HeroCard({required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: _kDarkCard, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 100,
          decoration: BoxDecoration(color: _kDark, borderRadius: BorderRadius.circular(10)),
          child: const Center(child: Icon(Icons.coffee_rounded, size: 40, color: _kPrimaryLight)),
        ),
        const SizedBox(height: 14),
        Text(l.course1Title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 8),
        Row(children: [
          _pill(l.badgeFree, _kAccentLight, const Color(0xFF27500A)),
          const SizedBox(width: 6),
          _pill('Français', const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: 0.35, backgroundColor: Colors.white.withValues(alpha: 0.1), valueColor: const AlwaysStoppedAnimation(_kPrimary), minHeight: 4),
        ),
        const SizedBox(height: 6),
        Text(l.lessonProgress(4, 12), style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.4))),
      ]),
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
    child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg)),
  );
}

class _LangStrip extends StatelessWidget {
  final int current;
  final void Function(int) onSelect;
  const _LangStrip({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: List.generate(_langs.length, (i) {
            final active = i == current;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? _kPrimaryLighter : Colors.transparent,
                    border: Border.all(color: active ? _kPrimaryLight : _kBorder),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(children: [
                    Text(_langs[i].flag, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 6),
                    Text(_langs[i].native, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _kPrimary : _kTextSecondary)),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AppLocalizations l;
  const _StatsRow({required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F0),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(children: [
        _stat('12+', l.chooseLanguage),
        _div(), _stat(l.badgeFree, 'Pour commencer'),
        _div(), _stat('Java', 'Flutter · SQL'),
        _div(), _stat('Mobile', 'Web · PC'),
      ]),
    );
  }

  Widget _stat(String num, String label) => Expanded(child: Column(children: [
    Text(num, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _kPrimary)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(fontSize: 10, color: _kTextMuted), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
  ]));

  Widget _div() => Container(height: 32, width: 0.5, color: _kBorder, margin: const EdgeInsets.symmetric(horizontal: 4));
}

class _WhySection extends StatelessWidget {
  final AppLocalizations l;
  const _WhySection({required this.l});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;
    final features = [[l.feat1, l.feat1Sub], [l.feat2, l.feat2Sub], [l.feat3, l.feat3Sub]];
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: wide ? 60 : 24, vertical: 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.whyTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
        const SizedBox(height: 24),
        wide
          ? Row(children: List.generate(3, (i) => Expanded(child: Padding(padding: EdgeInsets.only(right: i < 2 ? 16 : 0), child: _FeatureCard(index: i, title: features[i][0], sub: features[i][1])))))
          : Column(children: List.generate(3, (i) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _FeatureCard(index: i, title: features[i][0], sub: features[i][1])))),
      ]),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final int index;
  final String title, sub;
  const _FeatureCard({required this.index, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F0), borderRadius: BorderRadius.circular(12), border: Border.all(color: _kBorder, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: _featureBg[index], borderRadius: BorderRadius.circular(10)), child: Icon(_featureIcons[index], color: _featureColors[index], size: 20)),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(fontSize: 12, color: _kTextSecondary, height: 1.5)),
      ]),
    );
  }
}

class _CoursesSection extends StatelessWidget {
  final AppLocalizations l;
  const _CoursesSection({required this.l});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;
    return Container(
      color: const Color(0xFFF5F5F0),
      padding: EdgeInsets.symmetric(horizontal: wide ? 60 : 24, vertical: 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.popularCourses, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
        const SizedBox(height: 20),
        wide
          ? Row(children: [
              Expanded(child: _CourseCard(icon: Icons.coffee_rounded, color: _kPrimaryLight, title: l.course1Title, lang: 'Français', free: true, lessons: 12, l: l)),
              const SizedBox(width: 16),
              Expanded(child: _CourseCard(icon: Icons.phone_android_rounded, color: _kAccent, title: l.course2Title, lang: 'Bamanankan', free: false, lessons: 18, l: l)),
              const SizedBox(width: 16),
              Expanded(child: _CourseCard(icon: Icons.storage_rounded, color: const Color(0xFF185FA5), title: l.course3Title, lang: 'Français', free: true, lessons: 10, l: l)),
            ])
          : Column(children: [
              _CourseCard(icon: Icons.coffee_rounded, color: _kPrimaryLight, title: l.course1Title, lang: 'Français', free: true, lessons: 12, l: l),
              const SizedBox(height: 12),
              _CourseCard(icon: Icons.phone_android_rounded, color: _kAccent, title: l.course2Title, lang: 'Bamanankan', free: false, lessons: 18, l: l),
            ]),
      ]),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, lang;
  final bool free;
  final int lessons;
  final AppLocalizations l;
  const _CourseCard({required this.icon, required this.color, required this.title, required this.lang, required this.free, required this.lessons, required this.l});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _goToLogin(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder, width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 8),
          Row(children: [
            _pill(free ? l.badgeFree : 'Premium', free ? _kAccentLight : _kPrimaryLighter, free ? const Color(0xFF27500A) : _kPrimary),
            const SizedBox(width: 6),
            _pill(lang, const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
          ]),
          const SizedBox(height: 8),
          Text(l.lessonProgress(0, lessons), style: const TextStyle(fontSize: 11, color: _kTextMuted)),
        ]),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
    child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg)),
  );
}

class _CtaSection extends StatelessWidget {
  final AppLocalizations l;
  const _CtaSection({required this.l});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 700;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: wide ? 60 : 24, vertical: 48),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: _kPrimaryLighter, borderRadius: BorderRadius.circular(16), border: Border.all(color: _kPrimaryLight.withValues(alpha: 0.5))),
        child: Column(children: [
          Text(l.ctaTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF3C3489)), textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text(l.ctaSub, style: const TextStyle(fontSize: 14, color: _kPrimary, height: 1.6), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _goToLogin(context),
            style: ElevatedButton.styleFrom(backgroundColor: _kPrimary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text(l.ctaBtn, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}

class _LangMenu extends StatelessWidget {
  final int current;
  final void Function(int) onSelect;
  final VoidCallback onDismiss;
  const _LangMenu({required this.current, required this.onSelect, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        color: Colors.transparent,
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 64, right: 24),
            child: Container(
              width: 240,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: _kBorder), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 4))]),
              child: Column(mainAxisSize: MainAxisSize.min, children: List.generate(_langs.length, (i) {
                final active = i == current;
                return GestureDetector(
                  onTap: () => onSelect(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: active ? _kPrimaryLighter : Colors.white,
                      border: i < _langs.length - 1 ? Border(bottom: BorderSide(color: _kBorder, width: 0.5)) : null,
                      borderRadius: i == 0 ? const BorderRadius.vertical(top: Radius.circular(12)) : i == _langs.length - 1 ? const BorderRadius.vertical(bottom: Radius.circular(12)) : BorderRadius.zero,
                    ),
                    child: Row(children: [
                      Text(_langs[i].flag, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Text(_langs[i].native, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: active ? _kPrimary : const Color(0xFF1A1A1A))),
                      const Spacer(),
                      if (active) const Icon(Icons.check_rounded, size: 16, color: _kPrimary),
                    ]),
                  ),
                );
              })),
            ),
          ),
        ),
      ),
    );
  }
}