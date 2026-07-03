import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
import 'lesson_page.dart';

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
const _kWarning        = Color(0xFFBA7517);

// ── Lesson model ──────────────────────────────────────────────────────────────
class _Lesson {
  final int order;
  final String titleKey;
  final int durationMin;
  final bool isFree;
  const _Lesson({required this.order, required this.titleKey, required this.durationMin, required this.isFree});
}

// ── Course model passed to this page ─────────────────────────────────────────
class CourseDetailArgs {
  final String id, titleKey, language, topic, level, instructor;
  final bool isFree;
  final int totalLessons, students;
  final double rating;
  final IconData icon;
  final Color color;
  final double priceXof, priceEur, priceUsd;

  const CourseDetailArgs({
    required this.id, required this.titleKey, required this.language,
    required this.topic, required this.level, required this.instructor,
    required this.isFree, required this.totalLessons, required this.students,
    required this.rating, required this.icon, required this.color,
    this.priceXof = 3000, this.priceEur = 12, this.priceUsd = 14,
  });
}

// ── Sample lessons for preview ────────────────────────────────────────────────
List<_Lesson> _buildLessons(int total) => List.generate(total, (i) => _Lesson(
  order: i + 1,
  titleKey: 'lesson_${i + 1}',
  durationMin: 8 + (i % 5) * 2,
  isFree: i < 3,
));

// ── Page ─────────────────────────────────────────────────────────────────────
class CourseDetailPage extends ConsumerStatefulWidget {
  final CourseDetailArgs course;
  const CourseDetailPage({super.key, required this.course});

  @override
  ConsumerState<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends ConsumerState<CourseDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _enrolled = false; // TODO: check from backend

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String _price(AppLocalizations l) {
    // TODO: detect user region from profile country
    return l.priceXof(widget.course.priceXof.toStringAsFixed(0));
  }

  String _localizedTitle(AppLocalizations l) {
    switch (widget.course.id) {
      case '1': return l.course1Title;
      case '2': return l.course2Title;
      case '3': return l.course3Title;
      case '4': return l.course4Title;
      case '5': return l.course5Title;
      case '6': return l.course6Title;
      case '7': return l.course7Title;
      case '8': return l.course8Title;
      default:  return widget.course.titleKey;
    }
  }

  String _localizedDesc(AppLocalizations l) {
    switch (widget.course.id) {
      case '1': return l.course1Desc;
      case '2': return l.course2Desc;
      case '3': return l.course3Desc;
      case '4': return l.course4Desc;
      case '5': return l.course5Desc;
      case '6': return l.course6Desc;
      case '7': return l.course7Desc;
      case '8': return l.course8Desc;
      default:  return '';
    }
  }

  String _localizedLanguage(AppLocalizations l) {
    switch (widget.course.language) {
      case 'Français':   return l.langFrancais;
      case 'Bamanankan': return l.langBamanankan;
      case 'English':    return l.langEnglish;
      default:           return widget.course.language;
    }
  }

  String _localizedLevel(AppLocalizations l) {
    switch (widget.course.level) {
      case 'beginner':     return l.levelBeginner;
      case 'intermediate': return l.levelIntermediate;
      case 'advanced':     return l.levelAdvanced;
      default:             return widget.course.level;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l       = AppLocalizations.of(context)!;
    final lessons = _buildLessons(widget.course.totalLessons);
    final wide    = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: Stack(children: [

        // ── Content ──────────────────────────────────────────────
        CustomScrollView(slivers: [

          // ── Hero app bar ────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: _kDark,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _kDark,
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Badges
                    Row(children: [
                      _pill(_localizedLanguage(l), const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
                      const SizedBox(width: 8),
                      _pill(_localizedLevel(l), _kPrimaryLighter, _kPrimary),
                      const SizedBox(width: 8),
                      _pill(widget.course.isFree ? l.badgeFree : l.badgePro,
                        widget.course.isFree ? _kAccentLight : _kPrimaryLighter,
                        widget.course.isFree ? const Color(0xFF27500A) : _kPrimary),
                    ]),
                    const SizedBox(height: 12),
                    // Title
                    Text(_localizedTitle(l),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3),
                      maxLines: 3, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 10),
                    // Rating + students
                    Row(children: [
                      const Icon(Icons.star_rounded, size: 14, color: _kWarning),
                      const SizedBox(width: 4),
                      Text(widget.course.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12, color: _kWarning, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Text(l.courseRating(widget.course.rating.toStringAsFixed(1), widget.course.students),
                        style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5))),
                    ]),
                  ],
                ),
              ),
            ),
            // Tab bar pinned
            bottom: TabBar(
              controller: _tabs,
              labelColor: _kPrimaryLight,
              unselectedLabelColor: Colors.white54,
              indicatorColor: _kPrimaryLight,
              indicatorWeight: 2,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: l.aboutCourse),
                Tab(text: '${l.lessonList} (${widget.course.totalLessons})'),
              ],
            ),
          ),

          // ── Tab content ─────────────────────────────────────────
          SliverFillRemaining(
            child: TabBarView(
              controller: _tabs,
              children: [
                // ── About tab ──────────────────────────────────
                _AboutTab(
                  l: l,
                  course: widget.course,
                  desc: _localizedDesc(l),
                  instructor: _localizedLanguage(l),
                ),
                // ── Lessons tab ─────────────────────────────────
                _LessonsTab(lessons: lessons, l: l, enrolled: _enrolled),
              ],
            ),
          ),
        ]),

        // ── Bottom enroll bar ─────────────────────────────────────
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: _kBorder, width: 0.5)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4))],
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
            child: Row(children: [
              if (!widget.course.isFree && !_enrolled) ...[
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_price(l), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kPrimary)),
                  Text(l.lessonCount(widget.course.totalLessons),
                    style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                ]),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _enrolled = true), // TODO: real payment
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: Text(
                    _enrolled
                      ? l.alreadyEnrolled
                      : widget.course.isFree
                        ? l.enrollFree
                        : l.enrollPaid(_price(l)),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
  );
}

// ── About tab ─────────────────────────────────────────────────────────────────
class _AboutTab extends StatelessWidget {
  final AppLocalizations l;
  final CourseDetailArgs course;
  final String desc, instructor;
  const _AboutTab({required this.l, required this.course, required this.desc, required this.instructor});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Instructor
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5),
          ),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: course.color.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(Icons.person_rounded, color: course.color, size: 22),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.instructorLabel, style: const TextStyle(fontSize: 11, color: _kTextMuted)),
              Text(course.instructor, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
            ]),
          ]),
        ),
        const SizedBox(height: 20),

        // Description
        Text(l.aboutCourse, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5),
          ),
          child: Text(desc, style: const TextStyle(fontSize: 13, color: _kTextSecondary, height: 1.7)),
        ),
        const SizedBox(height: 20),

        // Course includes
        Text(l.courseIncludes, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5),
          ),
          child: Column(children: [
            _include(Icons.play_circle_outline_rounded, l.includeVideo(course.totalLessons), _kPrimary),
            _divider(),
            _include(Icons.quiz_outlined, l.includeQuiz, _kAccent),
            _divider(),
            _include(Icons.wifi_off_rounded, l.includeOffline, const Color(0xFF185FA5)),
            _divider(),
            _include(Icons.workspace_premium_outlined, l.includeCertificate, _kWarning),
          ]),
        ),
      ]),
    );
  }

  Widget _include(IconData icon, String text, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 16),
      ),
      const SizedBox(width: 12),
      Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A), fontWeight: FontWeight.w500)),
    ]),
  );

  Widget _divider() => const Divider(height: 1, color: _kBorder);
}

// ── Lessons tab ───────────────────────────────────────────────────────────────
class _LessonsTab extends StatelessWidget {
  final List<_Lesson> lessons;
  final AppLocalizations l;
  final bool enrolled;
  const _LessonsTab({required this.lessons, required this.l, required this.enrolled});

  String _lessonTitle(int order, AppLocalizations l) {
    // Generic lesson titles — in production these come from API
    final titles = [
      'Introduction', 'Installation', 'Variables & Types', 'Conditions', 'Boucles',
      'Fonctions', 'Tableaux', 'Objets', 'Héritage', 'Exceptions',
      'Fichiers', 'API REST', 'Base de données', 'Tests', 'Déploiement',
      'Optimisation', 'Sécurité', 'Documentation', 'Projet final', 'Certification',
    ];
    if (order <= titles.length) return titles[order - 1];
    return 'Leçon $order';
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: lessons.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final lesson  = lessons[i];
        final isLocked = !lesson.isFree && !enrolled;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _kBorder, width: 0.5),
          ),
          child: Row(children: [
            // Lesson number
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: isLocked ? const Color(0xFFF5F5F0) : lesson.isFree ? _kAccentLight : _kPrimaryLighter,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isLocked
                ? const Icon(Icons.lock_outline_rounded, size: 16, color: _kTextMuted)
                : lesson.isFree
                  ? const Icon(Icons.play_arrow_rounded, size: 16, color: _kAccent)
                  : Center(child: Text('${lesson.order}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _kPrimary))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_lessonTitle(lesson.order, l),
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500,
                  color: isLocked ? _kTextMuted : const Color(0xFF1A1A1A),
                )),
              const SizedBox(height: 3),
              Row(children: [
                Text(l.lessonDuration(lesson.durationMin),
                  style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                if (lesson.isFree) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: _kAccentLight, borderRadius: BorderRadius.circular(4)),
                    child: Text(l.freeLesson,
                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Color(0xFF27500A))),
                  ),
                ],
              ]),
            ])),
            if (isLocked)
              const Icon(Icons.lock_outline_rounded, size: 16, color: _kTextMuted)
            else
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _kTextMuted),
          ]),
        );
      },
    );
  }
}