import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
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

// ── Mock courses ──────────────────────────────────────────────────────────────
class _Course {
  final String id, title, language, topic, level, instructor;
  final bool isFree;
  final int totalLessons, students;
  final double rating;
  final IconData icon;
  final Color color;
  const _Course({required this.id, required this.title, required this.language, required this.topic, required this.level, required this.instructor, required this.isFree, required this.totalLessons, required this.rating, required this.students, required this.icon, required this.color});

  String localizedTitle(AppLocalizations l) {
    switch (id) {
      case '1': return l.course1Title;
      case '2': return l.course2Title;
      case '3': return l.course3Title;
      case '4': return l.course4Title;
      case '5': return l.course5Title;
      case '6': return l.course6Title;
      case '7': return l.course7Title;
      case '8': return l.course8Title;
      default:  return title;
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

  String localizedLevel(AppLocalizations l) {
    switch (level) {
      case 'beginner':     return l.levelBeginner;
      case 'intermediate': return l.levelIntermediate;
      case 'advanced':     return l.levelAdvanced;
      default:             return level;
    }
  }
}

const _allCourses = [
  _Course(id:'1', title:'Java pour débutants',    language:'Français',   topic:'Java',    level:'beginner',      instructor:'Mano Tech', isFree:true,  totalLessons:12, rating:4.9, students:1240, icon:Icons.coffee_rounded,       color:Color(0xFF7F77DD)),
  _Course(id:'2', title:'Flutter — App mobile',   language:'Bamanankan', topic:'Flutter', level:'intermediate',  instructor:'Mano Tech', isFree:false, totalLessons:18, rating:4.8, students:860,  icon:Icons.phone_android_rounded, color:Color(0xFF1D9E75)),
  _Course(id:'3', title:'SQL & bases de données', language:'Français',   topic:'SQL',     level:'beginner',      instructor:'Mano Tech', isFree:true,  totalLessons:10, rating:4.7, students:980,  icon:Icons.storage_rounded,       color:Color(0xFF185FA5)),
  _Course(id:'4', title:'Spring Boot — API REST', language:'Français',   topic:'Java',    level:'advanced',      instructor:'Mano Tech', isFree:false, totalLessons:15, rating:4.9, students:640,  icon:Icons.api_rounded,           color:Color(0xFF534AB7)),
  _Course(id:'5', title:'Git & GitHub',           language:'Français',   topic:'DevOps',  level:'beginner',      instructor:'Mano Tech', isFree:true,  totalLessons:8,  rating:4.6, students:1100, icon:Icons.merge_type_rounded,    color:Color(0xFFBA7517)),
  _Course(id:'6', title:'HTML & CSS',             language:'Français',   topic:'Web',     level:'beginner',      instructor:'Mano Tech', isFree:true,  totalLessons:14, rating:4.5, students:1500, icon:Icons.web_rounded,           color:Color(0xFFE05C2A)),
  _Course(id:'7', title:'Flutter avancé — State', language:'Français',   topic:'Flutter', level:'advanced',      instructor:'Mano Tech', isFree:false, totalLessons:20, rating:4.9, students:420,  icon:Icons.widgets_rounded,       color:Color(0xFF1D9E75)),
  _Course(id:'8', title:'PostgreSQL pratique',    language:'Bamanankan', topic:'SQL',     level:'intermediate',  instructor:'Mano Tech', isFree:false, totalLessons:12, rating:4.7, students:380,  icon:Icons.table_chart_rounded,   color:Color(0xFF185FA5)),
];

// topics and levels use keys that match ARB
const _topicKeys  = ['all', 'Java', 'Flutter', 'SQL', 'Web', 'DevOps'];
const _levelKeys  = ['all', 'beginner', 'intermediate', 'advanced'];
const _langKeys   = ['all', 'Français', 'Bamanankan', 'English']; // keys stay as data values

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
  String _lang     = 'all';
  bool   _freeOnly = false;

  List<_Course> _filtered(AppLocalizations l) => _allCourses.where((c) {
    if (_search.isNotEmpty && !c.title.toLowerCase().contains(_search.toLowerCase()) && !c.topic.toLowerCase().contains(_search.toLowerCase())) return false;
    if (_topic != 'all' && c.topic != _topic) return false;
    if (_level != 'all' && c.level != _level) return false;
    if (_lang  != 'all' && c.language != _lang) return false;
    if (_freeOnly && !c.isFree) return false;
    return true;
  }).toList();

  // Localized label for level key
  String _levelLabel(String key, AppLocalizations l) {
    switch(key) {
      case 'beginner':     return l.levelBeginner;
      case 'intermediate': return l.levelIntermediate;
      case 'advanced':     return l.levelAdvanced;
      default:             return l.levelAll;
    }
  }

  void _reset() => setState(() { _topic = 'all'; _level = 'all'; _lang = 'all'; _freeOnly = false; });

  bool get _hasFilters => _topic != 'all' || _level != 'all' || _lang != 'all' || _freeOnly;

  @override
  Widget build(BuildContext context) {
    final l       = AppLocalizations.of(context)!;
    final wide    = MediaQuery.of(context).size.width > 700;
    final courses = _filtered(l);

    // Topic labels
    final topicLabels = {'all': l.topicAll, 'Java': l.topicJava, 'Flutter': l.topicFlutter, 'SQL': l.topicSQL, 'Web': l.topicWeb, 'DevOps': l.topicDevOps};
    // Level labels
    final levelLabels = {'all': l.levelAll, 'beginner': l.levelBeginner, 'intermediate': l.levelIntermediate, 'advanced': l.levelAdvanced};
    // Lang labels
    final langLabels  = {'all': l.langAll, 'Français': l.langFrancais, 'Bamanankan': l.langBamanankan, 'English': l.langEnglish};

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
                Text(l.catalog, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                const Spacer(),
                Text(l.catalogCourseCount(courses.length),
                  style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5))),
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
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13),
                    prefixIcon: Icon(Icons.search_rounded, size: 18, color: Colors.white.withValues(alpha: 0.5)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ]),
          ),

          // ── Filter strips ───────────────────────────────────────
          Container(
            color: Colors.white,
            child: Column(children: [
              // Topics
              _FilterStrip(
                items: _topicKeys,
                labels: topicLabels,
                selected: _topic,
                onSelect: (v) => setState(() => _topic = v),
              ),
              const Divider(height: 0.5, color: _kBorder),
              // Level + Lang + Free + Reset
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  _DropFilter(
                    label: _level == 'all' ? l.filterLevel : levelLabels[_level]!,
                    active: _level != 'all',
                    items: _levelKeys,
                    labels: levelLabels,
                    onSelect: (v) => setState(() => _level = v),
                  ),
                  const SizedBox(width: 8),
                  _DropFilter(
                    label: _lang == 'all' ? l.filterLanguage : langLabels[_lang]!,
                    active: _lang != 'all',
                    items: _langKeys,
                    labels: langLabels,
                    onSelect: (v) => setState(() => _lang = v),
                  ),
                  const SizedBox(width: 8),
                  // Free toggle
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
                        Icon(Icons.check_circle_outline_rounded, size: 14, color: _freeOnly ? _kAccent : _kTextMuted),
                        const SizedBox(width: 5),
                        Text(l.filterFree, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _freeOnly ? _kAccent : _kTextSecondary)),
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
                          Text(l.filterReset, style: const TextStyle(fontSize: 11, color: _kError, fontWeight: FontWeight.w500)),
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
            child: courses.isEmpty
              ? Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.search_off_rounded, size: 48, color: _kPrimaryLighter),
                    const SizedBox(height: 12),
                    Text(l.noResults(_search.isEmpty ? '...' : _search),
                      style: const TextStyle(fontSize: 14, color: _kTextSecondary), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _reset,
                      child: Text(l.filterReset, style: const TextStyle(fontSize: 13, color: _kPrimary, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                )
              : wide
                ? GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.55,
                    ),
                    itemCount: courses.length,
                    itemBuilder: (_, i) => _CatalogCard(course: courses[i], l: l),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: courses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _CatalogCard(course: courses[i], l: l),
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
  const _FilterStrip({required this.items, required this.labels, required this.selected, required this.onSelect});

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
                  fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w400,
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
  const _DropFilter({required this.label, required this.active, required this.items, required this.labels, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (_) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: items.map((key) => ListTile(
              title: Text(labels[key] ?? key, style: const TextStyle(fontSize: 14)),
              trailing: (labels[key] ?? key) == label ? const Icon(Icons.check_rounded, color: _kPrimary, size: 18) : null,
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
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: active ? _kPrimary : _kTextSecondary)),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: active ? _kPrimary : _kTextMuted),
        ]),
      ),
    );
  }
}

// ── Catalog card ──────────────────────────────────────────────────────────────
class _CatalogCard extends StatelessWidget {
  final _Course course;
  final AppLocalizations l;
  const _CatalogCard({required this.course, required this.l});

  // level label now handled by course.localizedLevel(l)

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => CourseDetailPage(course: CourseDetailArgs(
          id: course.id, titleKey: course.title, language: course.language,
          topic: course.topic, level: course.level, instructor: course.instructor,
          isFree: course.isFree, totalLessons: course.totalLessons,
          students: course.students, rating: course.rating,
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
            width: 52, height: 52,
            decoration: BoxDecoration(color: course.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(course.icon, color: course.color, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.localizedTitle(l),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
              maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 5),
            Row(children: [
              _pill(course.isFree ? l.badgeFree : l.badgePro,
                course.isFree ? _kAccentLight : _kPrimaryLighter,
                course.isFree ? const Color(0xFF27500A) : _kPrimary),
              const SizedBox(width: 5),
              _pill(course.localizedLanguage(l), const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
              const SizedBox(width: 5),
              _pill(course.localizedLevel(l), const Color(0xFFF5F5F0), _kTextSecondary),
            ]),
            const SizedBox(height: 5),
            Row(children: [
              const Icon(Icons.star_rounded, size: 12, color: Color(0xFFBA7517)),
              const SizedBox(width: 2),
              Text(course.rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFBA7517))),
              const SizedBox(width: 8),
              Text(l.students(course.students),
                style: const TextStyle(fontSize: 11, color: _kTextMuted)),
              const Spacer(),
              Text(l.lessonCount(course.totalLessons),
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
    child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: fg)),
  );
}