import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:kalan/l10n/app_localizations.dart';
import 'package:kalan/core/providers/locale_provider.dart';
import 'package:kalan/core/services/api_service.dart';
import 'lesson_page.dart';

const _kPrimary        = Color(0xFF534AB7);
const _kPrimaryLight   = Color(0xFF7F77DD);
const _kPrimaryLighter = Color(0xFFEEEDFE);
const _kAccent         = Color(0xFF1D9E75);
const _kAccentLight    = Color(0xFFE1F5EE);
const _kDark           = Color(0xFF0F0F1A);
const _kBorder         = Color(0xFFE5E4DC);
const _kTextMuted      = Color(0xFF888780);
const _kTextSecondary  = Color(0xFF5F5E5A);
const _kWarning        = Color(0xFFBA7517);

// ── Lesson model ──────────────────────────────────────────────────────────────
class ApiLesson {
  final int id, orderIndex, durationSeconds;
  final String title;
  final bool isFree, isLocked;
  final String? videoUrl, notesFr, notesEn;

  const ApiLesson({
    required this.id, required this.orderIndex,
    required this.durationSeconds, required this.title,
    required this.isFree, required this.isLocked,
    this.videoUrl, this.notesFr, this.notesEn,
  });

  factory ApiLesson.fromJson(Map<String, dynamic> json) => ApiLesson(
    id:              json['id'] as int,
    orderIndex:      json['orderIndex'] as int? ?? 0,
    durationSeconds: json['durationSeconds'] as int? ?? 0,
    title:           json['title'] as String? ?? '',
    isFree:          json['isFree'] as bool? ?? false,
    isLocked:        json['isLocked'] as bool? ?? false,
    videoUrl:        json['videoUrl'] as String?,
    notesFr:         json['notesFr'] as String?,
    notesEn:         json['notesEn'] as String?,
  );

  String notes(String langCode) =>
    langCode == 'en' && notesEn != null ? notesEn! : notesFr ?? '';

  int get durationMin => (durationSeconds / 60).ceil();
}

// ── Course detail args ────────────────────────────────────────────────────────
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

// ── Course detail provider ────────────────────────────────────────────────────
final courseDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, courseId) async {
  final langCode = ref.watch(localeProvider).languageCode;
  return ApiService().getCourseDetail(int.parse(courseId), lang: langCode);
});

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
  bool _enrolled = false;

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

  String _price(AppLocalizations l) =>
    l.priceXof(widget.course.priceXof.toStringAsFixed(0));

  String _localizedLanguage(AppLocalizations l) {
    switch (widget.course.language) {
      case 'fr': return l.langFrancais;
      case 'en': return l.langEnglish;
      case 'bm': return l.langBamanankan;
      default:   return widget.course.language;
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
    final l          = AppLocalizations.of(context)!;
    final langCode   = ref.watch(localeProvider).languageCode;
    final detailAsync = ref.watch(courseDetailProvider(widget.course.id));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: Stack(children: [

        detailAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: _kPrimary)),
          error: (e, _) => Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: _kPrimaryLighter),
              const SizedBox(height: 12),
              Text(l.errorGeneric,
                style: const TextStyle(fontSize: 14, color: _kTextSecondary)),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => ref.invalidate(
                  courseDetailProvider(widget.course.id)),
                child: Text(l.retry, style: const TextStyle(
                  fontSize: 13, color: _kPrimary, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          data: (detail) {
            // Parse lessons from API response
            final lessonsJson = detail['lessons'] as List<dynamic>? ?? [];
            final lessons = lessonsJson
              .map((j) => ApiLesson.fromJson(j as Map<String, dynamic>))
              .toList();
            final description = detail['description'] as String? ?? '';

            return CustomScrollView(slivers: [

              // ── Hero app bar ────────────────────────────────
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: _kDark,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                    color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share_outlined,
                      color: Colors.white, size: 20),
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
                        Row(children: [
                          _pill(_localizedLanguage(l),
                            const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
                          const SizedBox(width: 8),
                          _pill(_localizedLevel(l), _kPrimaryLighter, _kPrimary),
                          const SizedBox(width: 8),
                          _pill(widget.course.isFree ? l.badgeFree : l.badgePro,
                            widget.course.isFree ? _kAccentLight : _kPrimaryLighter,
                            widget.course.isFree
                              ? const Color(0xFF27500A) : _kPrimary),
                        ]),
                        const SizedBox(height: 12),
                        Text(widget.course.titleKey,
                          style: const TextStyle(fontSize: 22,
                            fontWeight: FontWeight.w700, color: Colors.white,
                            height: 1.3),
                          maxLines: 3, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 10),
                        Row(children: [
                          const Icon(Icons.star_rounded,
                            size: 14, color: _kWarning),
                          const SizedBox(width: 4),
                          Text(widget.course.rating.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 12,
                              color: _kWarning, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          Text('· ${widget.course.students} ${l.students(widget.course.students)}',
                            style: TextStyle(fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.5))),
                        ]),
                      ],
                    ),
                  ),
                ),
                bottom: TabBar(
                  controller: _tabs,
                  labelColor: _kPrimaryLight,
                  unselectedLabelColor: Colors.white54,
                  indicatorColor: _kPrimaryLight,
                  indicatorWeight: 2,
                  labelStyle: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600),
                  tabs: [
                    Tab(text: l.aboutCourse),
                    Tab(text: '${l.lessonList} (${lessons.length})'),
                  ],
                ),
              ),

              // ── Tab content ─────────────────────────────────
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    // About tab
                    _AboutTab(
                      l: l,
                      course: widget.course,
                      description: description,
                      totalLessons: lessons.length,
                    ),
                    // Lessons tab
                    _LessonsTab(
                      lessons: lessons,
                      l: l,
                      enrolled: _enrolled,
                      langCode: langCode,
                      courseTitle: widget.course.titleKey,
                      courseColor: widget.course.color,
                    ),
                  ],
                ),
              ),
            ]);
          },
        ),

        // ── Bottom enroll bar ─────────────────────────────────
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: _kBorder, width: 0.5)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12, offset: const Offset(0, -4))],
            ),
            padding: EdgeInsets.fromLTRB(20, 12, 20,
              MediaQuery.of(context).padding.bottom + 12),
            child: Row(children: [
              if (!widget.course.isFree && !_enrolled) ...[
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_price(l), style: const TextStyle(fontSize: 18,
                    fontWeight: FontWeight.w700, color: _kPrimary)),
                  Text(l.lessonCount(widget.course.totalLessons),
                    style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                ]),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _enrolled = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: Text(
                    _enrolled ? l.alreadyEnrolled
                      : widget.course.isFree ? l.enrollFree
                      : l.enrollPaid(_price(l)),
                    style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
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
    child: Text(text, style: TextStyle(
      fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
  );
}

// ── About tab ─────────────────────────────────────────────────────────────────
class _AboutTab extends StatelessWidget {
  final AppLocalizations l;
  final CourseDetailArgs course;
  final String description;
  final int totalLessons;
  const _AboutTab({required this.l, required this.course,
    required this.description, required this.totalLessons});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Instructor
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5)),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: course.color.withValues(alpha: 0.15),
                shape: BoxShape.circle),
              child: Icon(Icons.person_rounded, color: course.color, size: 22),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.instructorLabel,
                style: const TextStyle(fontSize: 11, color: _kTextMuted)),
              Text(course.instructor, style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A))),
            ]),
          ]),
        ),
        const SizedBox(height: 20),

        // Description
        if (description.isNotEmpty) ...[
          Text(l.aboutCourse, style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A))),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kBorder, width: 0.5)),
            child: Text(description, style: const TextStyle(
              fontSize: 13, color: _kTextSecondary, height: 1.7)),
          ),
          const SizedBox(height: 20),
        ],

        // Course includes
        Text(l.courseIncludes, style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A1A))),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5)),
          child: Column(children: [
            _include(Icons.play_circle_outline_rounded,
              l.includeVideo(totalLessons), _kPrimary),
            const Divider(color: _kBorder, height: 1),
            _include(Icons.quiz_outlined, l.includeQuiz, _kAccent),
            const Divider(color: _kBorder, height: 1),
            _include(Icons.wifi_off_rounded, l.includeOffline,
              const Color(0xFF185FA5)),
            const Divider(color: _kBorder, height: 1),
            _include(Icons.workspace_premium_outlined,
              l.includeCertificate, _kWarning),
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
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 16),
      ),
      const SizedBox(width: 12),
      Text(text, style: const TextStyle(
        fontSize: 13, color: Color(0xFF1A1A1A), fontWeight: FontWeight.w500)),
    ]),
  );
}

// ── Lessons tab ───────────────────────────────────────────────────────────────
class _LessonsTab extends StatelessWidget {
  final List<ApiLesson> lessons;
  final AppLocalizations l;
  final bool enrolled;
  final String langCode, courseTitle;
  final Color courseColor;
  const _LessonsTab({required this.lessons, required this.l,
    required this.enrolled, required this.langCode,
    required this.courseTitle, required this.courseColor});

  LessonArgs _buildArgs(BuildContext context, List<ApiLesson> lessons, int i) {
    final l = lessons[i];
    return LessonArgs(
      lessonId:     l.id,
      order:        l.orderIndex,
      totalLessons: lessons.length,
      durationMin:  l.durationMin,
      title:        l.title,
      courseTitle:  courseTitle,
      isFree:       l.isFree,
      isLocked:     l.isLocked,
      courseColor:  courseColor,
      notesFr:      l.notesFr ?? '',
      notesEn:      l.notesEn ?? '',
      videoUrl:     l.videoUrl,
      onNextLesson: i < lessons.length - 1
        ? () => Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => LessonPage(
              lesson: _buildArgs(context, lessons, i + 1))))
        : null,
      onPrevLesson: i > 0
        ? () => Navigator.pushReplacement(context, MaterialPageRoute(
            builder: (_) => LessonPage(
              lesson: _buildArgs(context, lessons, i - 1))))
        : null,
    );
  }

  void _openLesson(BuildContext context, List<ApiLesson> lessons, int index) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => LessonPage(lesson: _buildArgs(context, lessons, index))));
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: lessons.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final lesson   = lessons[i];
        final isLocked = lesson.isLocked && !enrolled;
        return GestureDetector(
          onTap: isLocked ? null : () => _openLesson(context, lessons, i),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kBorder, width: 0.5),
            ),
            child: Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: isLocked
                    ? const Color(0xFFF5F5F0)
                    : lesson.isFree ? _kAccentLight : _kPrimaryLighter,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: isLocked
                  ? const Icon(Icons.lock_outline_rounded,
                      size: 16, color: _kTextMuted)
                  : lesson.isFree
                    ? const Icon(Icons.play_arrow_rounded,
                        size: 16, color: _kAccent)
                    : Center(child: Text('${lesson.orderIndex}',
                        style: const TextStyle(fontSize: 11,
                          fontWeight: FontWeight.w700, color: _kPrimary))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lesson.title, style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500,
                  color: isLocked
                    ? _kTextMuted : const Color(0xFF1A1A1A))),
                const SizedBox(height: 3),
                Row(children: [
                  Text(l.lessonDuration(lesson.durationMin),
                    style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                  if (lesson.isFree) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _kAccentLight,
                        borderRadius: BorderRadius.circular(4)),
                      child: Text(l.freeLesson, style: const TextStyle(
                        fontSize: 9, fontWeight: FontWeight.w600,
                        color: Color(0xFF27500A))),
                    ),
                  ],
                ]),
              ])),
              isLocked
                ? const Icon(Icons.lock_outline_rounded,
                    size: 16, color: _kTextMuted)
                : const Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: _kTextMuted),
            ]),
          ),
        );
      },
    );
  }
}