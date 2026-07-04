import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
import 'package:kalan/core/providers/locale_provider.dart';
import 'package:kalan/core/providers/learning_language_provider.dart';
import 'package:kalan/core/providers/auth_provider.dart';
import 'package:kalan/core/services/api_service.dart';
import 'course_detail_page.dart';

const _kPrimary        = Color(0xFF534AB7);
const _kPrimaryLight   = Color(0xFF7F77DD);
const _kPrimaryLighter = Color(0xFFEEEDFE);
const _kAccent         = Color(0xFF1D9E75);
const _kAccentLight    = Color(0xFFE1F5EE);
const _kDark           = Color(0xFF0F0F1A);
const _kBorder         = Color(0xFFE5E4DC);
const _kTextMuted      = Color(0xFF888780);
const _kTextSecondary  = Color(0xFF5F5E5A);
const _kError          = Color(0xFFA32D2D);
const _kErrorLight     = Color(0xFFFCEBEB);
const _kWarning        = Color(0xFFBA7517);

// ── Course model from API ─────────────────────────────────────────────────────
class ApiCourse {
  final int id;
  final String title, topic, level, language, instructorName;
  final String? description, thumbnailUrl, price;
  final bool isFree;
  final double? rating;
  final int? studentCount, lessonCount;

  const ApiCourse({
    required this.id, required this.title, required this.topic,
    required this.level, required this.language, required this.instructorName,
    this.description, this.thumbnailUrl, this.price,
    required this.isFree, this.rating, this.studentCount, this.lessonCount,
  });

  factory ApiCourse.fromJson(Map<String, dynamic> json) => ApiCourse(
    id:             json['id'] as int,
    title:          json['title'] as String? ?? '',
    topic:          json['topic'] as String? ?? '',
    level:          json['level'] as String? ?? 'beginner',
    language:       json['language'] as String? ?? 'fr',
    instructorName: json['instructorName'] as String? ?? 'Mano Tech',
    description:    json['description'] as String?,
    thumbnailUrl:   json['thumbnailUrl'] as String?,
    price:          json['price'] as String?,
    isFree:         json['isFree'] as bool? ?? true,
    rating:         (json['rating'] as num?)?.toDouble(),
    studentCount:   json['studentCount'] as int?,
    lessonCount:    json['lessonCount'] as int?,
  );

  IconData get icon {
    switch (topic.toLowerCase()) {
      case 'java':    return Icons.coffee_rounded;
      case 'flutter': return Icons.phone_android_rounded;
      case 'sql':     return Icons.storage_rounded;
      case 'web':     return Icons.web_rounded;
      case 'devops':  return Icons.merge_type_rounded;
      default:        return Icons.code_rounded;
    }
  }

  Color get color {
    switch (topic.toLowerCase()) {
      case 'java':    return const Color(0xFF7F77DD);
      case 'flutter': return const Color(0xFF1D9E75);
      case 'sql':     return const Color(0xFF185FA5);
      case 'web':     return const Color(0xFFE05C2A);
      case 'devops':  return const Color(0xFFBA7517);
      default:        return _kPrimary;
    }
  }
}

// ── Courses provider ──────────────────────────────────────────────────────────
final coursesProvider = FutureProvider.family<List<ApiCourse>, String>(
  (ref, learningLang) async {
    final langCode = ref.watch(localeProvider).languageCode;
    final country  = ref.watch(authProvider).country ?? '';
    final data = await ApiService().getCourses(
      language: learningLang,
      lang:     langCode,
      country:  country,
    );
    return data.map((j) => ApiCourse.fromJson(j as Map<String, dynamic>)).toList();
  },
);

// ── Topic filter keys ─────────────────────────────────────────────────────────
const _topicKeys = ['all', 'Java', 'Flutter', 'SQL', 'Web', 'DevOps'];
const _levelKeys = ['all', 'beginner', 'intermediate', 'advanced'];

// ── Page ─────────────────────────────────────────────────────────────────────
class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});
  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  String _search   = '';
  String _topic    = 'all';
  String _level    = 'all';
  bool   _freeOnly = false;

  List<ApiCourse> _filter(List<ApiCourse> courses, AppLocalizations l) {
    return courses.where((c) {
      if (_search.isNotEmpty &&
          !c.title.toLowerCase().contains(_search.toLowerCase()) &&
          !c.topic.toLowerCase().contains(_search.toLowerCase())) return false;
      if (_topic != 'all' && c.topic != _topic) return false;
      if (_level != 'all' && c.level != _level) return false;
      if (_freeOnly && !c.isFree) return false;
      return true;
    }).toList();
  }

  void _reset() => setState(() {
    _topic = 'all'; _level = 'all'; _freeOnly = false; _search = '';
  });

  bool get _hasFilters => _topic != 'all' || _level != 'all' || _freeOnly;

  @override
  Widget build(BuildContext context) {
    final l            = AppLocalizations.of(context)!;
    final wide         = MediaQuery.of(context).size.width > 700;
    final learningLang = ref.watch(learningLanguageProvider);
    final coursesAsync = ref.watch(coursesProvider(learningLang));

    final topicLabels = {
      'all': l.topicAll, 'Java': l.topicJava, 'Flutter': l.topicFlutter,
      'SQL': l.topicSQL, 'Web': l.topicWeb, 'DevOps': l.topicDevOps,
    };
    final levelLabels = {
      'all': l.levelAll, 'beginner': l.levelBeginner,
      'intermediate': l.levelIntermediate, 'advanced': l.levelAdvanced,
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: Column(children: [

          // ── Header ─────────────────────────────────────────────
          Container(
            color: _kDark,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(children: [
              Row(children: [
                Text(l.catalog, style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                const Spacer(),
                coursesAsync.when(
                  data: (courses) => Text(
                    l.catalogCourseCount(_filter(courses, l).length),
                    style: TextStyle(fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.5))),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
              ]),
              const SizedBox(height: 12),
              Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: l.search,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4), fontSize: 13),
                    prefixIcon: Icon(Icons.search_rounded, size: 18,
                      color: Colors.white.withValues(alpha: 0.5)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ]),
          ),

          // ── Filters ────────────────────────────────────────────
          Container(
            color: Colors.white,
            child: Column(children: [
              _FilterStrip(
                items: _topicKeys, labels: topicLabels,
                selected: _topic,
                onSelect: (v) => setState(() => _topic = v),
              ),
              const Divider(height: 0.5, color: _kBorder),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  _DropFilter(
                    label: _level == 'all' ? l.filterLevel : levelLabels[_level]!,
                    active: _level != 'all',
                    items: _levelKeys, labels: levelLabels,
                    onSelect: (v) => setState(() => _level = v),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _freeOnly = !_freeOnly),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _freeOnly ? _kAccentLight : Colors.transparent,
                        border: Border.all(color: _freeOnly ? _kAccent : _kBorder),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(children: [
                        Icon(Icons.check_circle_outline_rounded, size: 14,
                          color: _freeOnly ? _kAccent : _kTextMuted),
                        const SizedBox(width: 5),
                        Text(l.filterFree, style: TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _freeOnly ? _kAccent : _kTextSecondary)),
                      ]),
                    ),
                  ),
                  if (_hasFilters) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _reset,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _kErrorLight,
                          border: Border.all(color: _kError.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(children: [
                          const Icon(Icons.close_rounded, size: 13, color: _kError),
                          const SizedBox(width: 4),
                          Text(l.filterReset, style: const TextStyle(
                            fontSize: 11, color: _kError, fontWeight: FontWeight.w500)),
                        ]),
                      ),
                    ),
                  ],
                ]),
              ),
            ]),
          ),

          // ── Course list ─────────────────────────────────────────
          Expanded(
            child: coursesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: _kPrimary)),
              error: (e, _) => Center(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.wifi_off_rounded, size: 48, color: _kPrimaryLighter),
                  const SizedBox(height: 12),
                  Text(l.errorGeneric, style: const TextStyle(
                    fontSize: 14, color: _kTextSecondary)),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => ref.invalidate(coursesProvider(
                      ref.read(learningLanguageProvider))),
                    child: Text(l.retry, style: const TextStyle(
                      fontSize: 13, color: _kPrimary,
                      fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
              data: (courses) {
                final filtered = _filter(courses, l);
                if (filtered.isEmpty) {
                  return Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.search_off_rounded, size: 48,
                        color: _kPrimaryLighter),
                      const SizedBox(height: 12),
                      Text(_search.isEmpty
                        ? l.noCoursesInLanguage(learningLang)
                        : l.noResults(_search),
                        style: const TextStyle(fontSize: 14, color: _kTextSecondary),
                        textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _reset,
                        child: Text(l.filterReset, style: const TextStyle(
                          fontSize: 13, color: _kPrimary,
                          fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  );
                }
                return wide
                  ? GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, crossAxisSpacing: 14,
                        mainAxisSpacing: 14, childAspectRatio: 2.2,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => _CatalogCard(course: filtered[i], l: l),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _CatalogCard(course: filtered[i], l: l),
                    );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Filter strip ──────────────────────────────────────────────────────────────
class _FilterStrip extends StatelessWidget {
  final List<String> items;
  final Map<String, String> labels;
  final String selected;
  final void Function(String) onSelect;
  const _FilterStrip({required this.items, required this.labels,
    required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: items.map((key) {
          final active = key == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: active ? _kPrimary : Colors.transparent,
                  border: Border.all(color: active ? _kPrimary : _kBorder),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(labels[key] ?? key, style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? Colors.white : _kTextSecondary,
                )),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Drop filter ───────────────────────────────────────────────────────────────
class _DropFilter extends StatelessWidget {
  final String label;
  final bool active;
  final List<String> items;
  final Map<String, String> labels;
  final void Function(String) onSelect;
  const _DropFilter({required this.label, required this.active,
    required this.items, required this.labels, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (_) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: items.map((key) => ListTile(
              title: Text(labels[key] ?? key,
                style: const TextStyle(fontSize: 14)),
              trailing: (labels[key] ?? key) == label
                ? const Icon(Icons.check_rounded, color: _kPrimary, size: 18)
                : null,
              onTap: () { onSelect(key); Navigator.pop(context); },
            )).toList(),
          ),
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? _kPrimaryLighter : Colors.transparent,
          border: Border.all(color: active ? _kPrimary : _kBorder),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500,
            color: active ? _kPrimary : _kTextSecondary)),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, size: 14,
            color: active ? _kPrimary : _kTextMuted),
        ]),
      ),
    );
  }
}

// ── Catalog card ──────────────────────────────────────────────────────────────
class _CatalogCard extends StatelessWidget {
  final ApiCourse course;
  final AppLocalizations l;
  const _CatalogCard({required this.course, required this.l});

  String _levelLabel(AppLocalizations l) {
    switch (course.level) {
      case 'beginner':     return l.levelBeginner;
      case 'intermediate': return l.levelIntermediate;
      case 'advanced':     return l.levelAdvanced;
      default:             return course.level;
    }
  }

  String _langLabel(AppLocalizations l) {
    switch (course.language) {
      case 'fr': return l.langFrancais;
      case 'en': return l.langEnglish;
      case 'bm': return l.langBamanankan;
      default:   return course.language;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CourseDetailPage(course: CourseDetailArgs(
          id:           course.id.toString(),
          titleKey:     course.title,
          language:     course.language,
          topic:        course.topic,
          level:        course.level,
          instructor:   course.instructorName,
          isFree:       course.isFree,
          totalLessons: course.lessonCount ?? 0,
          students:     course.studentCount ?? 0,
          rating:       course.rating ?? 0.0,
          icon:         course.icon,
          color:        course.color,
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
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: course.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(course.icon, color: course.color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(course.title, style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A)),
                maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 5),
              Row(children: [
                _pill(course.isFree ? l.badgeFree : l.badgePro,
                  course.isFree ? _kAccentLight : _kPrimaryLighter,
                  course.isFree ? const Color(0xFF27500A) : _kPrimary),
                const SizedBox(width: 5),
                _pill(_langLabel(l),
                  const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
                const SizedBox(width: 5),
                _pill(_levelLabel(l),
                  const Color(0xFFF5F5F0), _kTextSecondary),
              ]),
              const SizedBox(height: 5),
              Row(children: [
                if (course.rating != null && course.rating! > 0) ...[
                  const Icon(Icons.star_rounded, size: 12, color: _kWarning),
                  const SizedBox(width: 2),
                  Text(course.rating!.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 11,
                      fontWeight: FontWeight.w600, color: _kWarning)),
                  const SizedBox(width: 8),
                ],
                if (course.studentCount != null)
                  Text(l.students(course.studentCount!),
                    style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                const Spacer(),
                if (course.lessonCount != null)
                  Text(l.lessonCount(course.lessonCount!),
                    style: const TextStyle(fontSize: 11, color: _kTextMuted)),
              ]),
            ])),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _kTextMuted),
        ]),
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: TextStyle(
      fontSize: 9, fontWeight: FontWeight.w600, color: fg)),
  );
}