import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../shared/lang_meta.dart';
import 'catalog_page.dart';
export 'catalog_page.dart' show ApiCourse, coursesProvider;
import 'package:kalan/core/providers/auth_provider.dart';
import 'my_learning_page.dart';
import 'profile_page.dart';
import 'course_detail_page.dart';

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

// ── Mock data ─────────────────────────────────────────────────────────────────
class _Course {
  final String id, titleKey, language, topic, instructor;
  final bool isFree;
  final int totalLessons, completedLessons;
  final double rating;
  final IconData icon;
  final Color color;

  const _Course({
    required this.id, required this.titleKey, required this.language,
    required this.topic, required this.instructor, required this.isFree,
    required this.totalLessons, required this.completedLessons,
    required this.rating, required this.icon, required this.color,
  });

  double get progress => totalLessons == 0 ? 0 : completedLessons / totalLessons;

  // title comes from ARB so we use course1Title, course2Title etc.
  String localizedTitle(AppLocalizations l) {
    switch (id) {
      case '1': return l.course1Title;
      case '2': return l.course2Title;
      case '3': return l.course3Title;
      default:  return titleKey;
    }
  }

  String localizedLanguage(AppLocalizations l) {
    switch (language) {
      case 'Français':   return l.langFrancais;
      case 'Bamanankan': return l.langBamanankan;
      case 'English':    return l.langEnglish;
      default:           return language;
    }
  }
}

const _mockInProgress = [
  _Course(id:'1', titleKey:'Java pour débutants',    language:'Français',   topic:'Java',    instructor:'Mano Tech', isFree:true,  totalLessons:12, completedLessons:4, rating:4.9, icon:Icons.coffee_rounded,       color:Color(0xFF7F77DD)),
  _Course(id:'2', titleKey:'Flutter — app mobile',   language:'Français',   topic:'Flutter', instructor:'Mano Tech', isFree:false, totalLessons:12, completedLessons:2, rating:4.8, icon:Icons.phone_android_rounded, color:Color(0xFF1D9E75)),
];

const _mockRecommended = [
  _Course(id:'3', titleKey:'SQL et bases de données', language:'Français', topic:'SQL',         instructor:'Mano Tech', isFree:true,  totalLessons:12, completedLessons:0, rating:4.7, icon:Icons.storage_rounded,    color:Color(0xFF185FA5)),
  _Course(id:'6', titleKey:'Spring Boot — API REST',  language:'Français', topic:'Spring Boot', instructor:'Mano Tech', isFree:false, totalLessons:12, completedLessons:0, rating:4.9, icon:Icons.api_rounded,        color:Color(0xFF534AB7)),
  _Course(id:'7', titleKey:'Git et GitHub',           language:'Français', topic:'Git',         instructor:'Mano Tech', isFree:true,  totalLessons:12, completedLessons:0, rating:4.6, icon:Icons.merge_type_rounded, color:Color(0xFFBA7517)),
];

// ── Page ─────────────────────────────────────────────────────────────────────
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _HomeTab(l: l, onSeeAll: () => setState(() => _tabIndex = 1)),
          const CatalogPage(),
          MyLearningPage(onExploreTap: () => setState(() => _tabIndex = 1)),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        current: _tabIndex,
        l: l,
        onTap: (i) => setState(() => _tabIndex = i),
      ),
    );
  }
}

// ── Home tab ──────────────────────────────────────────────────────────────────
class _HomeTab extends ConsumerWidget {
  final AppLocalizations l;
  final VoidCallback onSeeAll;
  const _HomeTab({required this.l, required this.onSeeAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final langCode  = ref.watch(localeProvider).languageCode;
    final langIndex = kSupportedLangs.indexWhere((lg) => lg.code == langCode);
    final lang = kSupportedLangs[langIndex < 0 ? 0 : langIndex];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 160,
          floating: false,
          pinned: true,
          backgroundColor: _kDark,
          elevation: 0,
          automaticallyImplyLeading: false,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              color: _kDark,
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 0),
              child: Row(children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l.greetingUser(ref.watch(authProvider).fullName ?? 'Mano'),
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6))),
                    const SizedBox(height: 4),
                    Text(l.readyToLearn,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                )),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${lang.flag} ${lang.code.toUpperCase()}',
                    style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w500)),
                ),
              ]),
            ),
          ),
          title: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Row(children: [
                const SizedBox(width: 12),
                Icon(Icons.search_rounded, size: 18, color: Colors.white.withValues(alpha: 0.5)),
                const SizedBox(width: 8),
                Text(l.search, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.4))),
              ]),
            ),
          ),
          titleSpacing: 16,
        ),

        SliverToBoxAdapter(child: Column(children: [

          // Stats
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(children: [
              _stat('2', l.coursesInProgress),
              _vdiv(),
              _stat('4', l.lessonsCompleted),
              _vdiv(),
              _stat('0', l.certificates),
            ]),
          ),

          const SizedBox(height: 8),

          // Continue learning
          _SectionHeader(title: l.continueLesson, actionLabel: l.seeAll, onAction: onSeeAll),
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _mockInProgress.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _InProgressCard(course: _mockInProgress[i], l: l),
            ),
          ),

          const SizedBox(height: 8),

          // Recommended
          _SectionHeader(title: l.recommendedForYou, actionLabel: l.seeAll, onAction: onSeeAll),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _mockRecommended.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _RecommendedCard(course: _mockRecommended[i], l: l),
          ),

          const SizedBox(height: 24),
        ])),
      ],
    );
  }

  Widget _stat(String value, String label) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _kPrimary)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: _kTextMuted), textAlign: TextAlign.center),
    ]),
  );

  Widget _vdiv() => Container(width: 0.5, height: 32, color: _kBorder);
}

// ── In-progress card ──────────────────────────────────────────────────────────
class _InProgressCard extends StatelessWidget {
  final _Course course;
  final AppLocalizations l;
  const _InProgressCard({required this.course, required this.l});

  @override
  Widget build(BuildContext context) {
    final pct = (course.progress * 100).toInt();
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CourseDetailPage(course: CourseDetailArgs(
          id: course.id, titleKey: course.titleKey, language: course.language,
          topic: course.topic, level: 'beginner', instructor: course.instructor,
          isFree: course.isFree, totalLessons: course.totalLessons,
          students: 0, rating: course.rating,
          icon: course.icon, color: course.color,
        )),
      )),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _kDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: course.color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
              child: Icon(course.icon, color: course.color, size: 18),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
              child: Text(course.localizedLanguage(l), style: const TextStyle(fontSize: 10, color: Colors.white70)),
            ),
          ]),
          const SizedBox(height: 12),
          Text(course.localizedTitle(l),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
            maxLines: 2, overflow: TextOverflow.ellipsis),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: course.progress,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(course.color),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Text(l.lessonsFraction(course.completedLessons, course.totalLessons),
              style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.5))),
            const Spacer(),
            Text('$pct%', style: TextStyle(fontSize: 10, color: course.color, fontWeight: FontWeight.w600)),
          ]),
        ]),
      ),
    );
  }
}

// ── Recommended card ──────────────────────────────────────────────────────────
class _RecommendedCard extends StatelessWidget {
  final _Course course;
  final AppLocalizations l;
  const _RecommendedCard({required this.course, required this.l});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CourseDetailPage(course: CourseDetailArgs(
          id: course.id, titleKey: course.titleKey, language: course.language,
          topic: course.topic, level: 'beginner', instructor: course.instructor,
          isFree: course.isFree, totalLessons: course.totalLessons,
          students: 0, rating: course.rating,
          icon: course.icon, color: course.color,
        )),
      )),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder, width: 0.5),
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: course.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(course.icon, color: course.color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.localizedTitle(l),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
              maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Row(children: [
              _pill(course.isFree ? l.badgeFree : l.badgePro,
                course.isFree ? _kAccentLight : _kPrimaryLighter,
                course.isFree ? const Color(0xFF27500A) : _kPrimary),
              const SizedBox(width: 6),
              _pill(course.localizedLanguage(l), const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
            ]),
          ])),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(children: [
              const Icon(Icons.star_rounded, size: 12, color: Color(0xFFBA7517)),
              const SizedBox(width: 2),
              Text(course.rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFBA7517))),
            ]),
            const SizedBox(height: 4),
            Text(l.lessonCount(course.totalLessons),
              style: const TextStyle(fontSize: 10, color: _kTextMuted)),
          ]),
        ]),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: fg)),
  );
}

// ── Section header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title, actionLabel;
  final VoidCallback onAction;
  const _SectionHeader({required this.title, required this.actionLabel, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
        const Spacer(),
        GestureDetector(
          onTap: onAction,
          child: Text(actionLabel, style: const TextStyle(fontSize: 12, color: _kPrimary, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

// ── Bottom nav ────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int current;
  final AppLocalizations l;
  final void Function(int) onTap;
  const _BottomNav({required this.current, required this.l, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      [Icons.home_rounded,               Icons.home_outlined,               l.homeTab],
      [Icons.grid_view_rounded,          Icons.grid_view_outlined,          l.catalogTab],
      [Icons.play_circle_filled_rounded, Icons.play_circle_outline_rounded, l.learningTab],
      [Icons.person_rounded,             Icons.person_outline_rounded,      l.profileTab],
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _kBorder, width: 0.5)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == current;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(active ? items[i][0] as IconData : items[i][1] as IconData,
                      color: active ? _kPrimary : _kTextMuted, size: 22),
                    const SizedBox(height: 3),
                    Text(items[i][2] as String,
                      style: TextStyle(fontSize: 10, fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? _kPrimary : _kTextMuted)),
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Placeholder tabs ──────────────────────────────────────────────────────────
class _PlaceholderTab extends ConsumerWidget {
  final IconData icon;
  final String label;
  const _PlaceholderTab({required this.icon, required this.label});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 48, color: _kPrimaryLighter),
        const SizedBox(height: 12),
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _kTextSecondary)),
        const SizedBox(height: 6),
        Text(l.comingSoon, style: const TextStyle(fontSize: 13, color: _kTextMuted)),
      ]),
    );
  }
}