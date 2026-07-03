import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';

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

// ── Mock enrolled courses ─────────────────────────────────────────────────────
class _EnrolledCourse {
  final String id, language;
  final int completed, total;
  final Color color;
  final IconData icon;
  final bool isFree;
  final String? completedDate; // null = not finished
  const _EnrolledCourse({
    required this.id, required this.language,
    required this.completed, required this.total,
    required this.color, required this.icon,
    required this.isFree, this.completedDate,
  });
  double get progress => total == 0 ? 0 : completed / total;
  bool get isDone => completed >= total;
}

const _enrolled = [
  _EnrolledCourse(id:'1', language:'Français',   completed:4,  total:12, color:Color(0xFF7F77DD), icon:Icons.coffee_rounded,        isFree:true),
  _EnrolledCourse(id:'2', language:'Bamanankan', completed:2,  total:18, color:Color(0xFF1D9E75), icon:Icons.phone_android_rounded,  isFree:false),
  _EnrolledCourse(id:'3', language:'Français',   completed:10, total:10, color:Color(0xFF185FA5), icon:Icons.storage_rounded,        isFree:true,  completedDate:'15 juin 2026'),
  _EnrolledCourse(id:'5', language:'Français',   completed:8,  total:8,  color:Color(0xFFBA7517), icon:Icons.merge_type_rounded,     isFree:true,  completedDate:'1 juillet 2026'),
];

// ── Page ─────────────────────────────────────────────────────────────────────
class MyLearningPage extends ConsumerStatefulWidget {
  final VoidCallback onExploreTap;
  const MyLearningPage({super.key, required this.onExploreTap});

  @override
  ConsumerState<MyLearningPage> createState() => _MyLearningPageState();
}

class _MyLearningPageState extends ConsumerState<MyLearningPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final inProgress  = _enrolled.where((c) => !c.isDone).toList();
    final completed   = _enrolled.where((c) => c.isDone).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: _kDark,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(l.myLearningTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            bottom: TabBar(
              controller: _tabs,
              labelColor: _kPrimaryLight,
              unselectedLabelColor: Colors.white54,
              indicatorColor: _kPrimaryLight,
              indicatorWeight: 2,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: '${l.tabInProgress} (${inProgress.length})'),
                Tab(text: '${l.tabCompleted} (${completed.length})'),
                Tab(text: l.tabCertificates),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            // ── In Progress ───────────────────────────────────────
            inProgress.isEmpty
              ? _EmptyState(
                  icon: Icons.play_circle_outline_rounded,
                  title: l.noCoursesInProgress,
                  desc: l.noCoursesInProgressDesc,
                  btnLabel: l.exploreCourses,
                  onTap: widget.onExploreTap,
                )
              : _CourseList(courses: inProgress, l: l, showProgress: true),

            // ── Completed ─────────────────────────────────────────
            completed.isEmpty
              ? _EmptyState(
                  icon: Icons.check_circle_outline_rounded,
                  title: l.noCoursesCompleted,
                  desc: l.noCoursesCompletedDesc,
                  btnLabel: l.exploreCourses,
                  onTap: widget.onExploreTap,
                )
              : _CourseList(courses: completed, l: l, showProgress: false),

            // ── Certificates ──────────────────────────────────────
            completed.isEmpty
              ? _EmptyState(
                  icon: Icons.workspace_premium_outlined,
                  title: l.noCertificatesYet,
                  desc: l.noCertificatesYetDesc,
                  btnLabel: l.exploreCourses,
                  onTap: widget.onExploreTap,
                )
              : _CertificatesList(courses: completed, l: l),
          ],
        ),
      ),
    );
  }
}

// ── Course list ───────────────────────────────────────────────────────────────
class _CourseList extends StatelessWidget {
  final List<_EnrolledCourse> courses;
  final AppLocalizations l;
  final bool showProgress;
  const _CourseList({required this.courses, required this.l, required this.showProgress});

  String _title(String id, AppLocalizations l) {
    switch (id) {
      case '1': return l.course1Title;
      case '2': return l.course2Title;
      case '3': return l.course3Title;
      case '4': return l.course4Title;
      case '5': return l.course5Title;
      default:  return 'Cours $id';
    }
  }

  String _lang(String code, AppLocalizations l) {
    switch (code) {
      case 'Français':   return l.langFrancais;
      case 'Bamanankan': return l.langBamanankan;
      case 'English':    return l.langEnglish;
      default:           return code;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final c   = courses[i];
        final pct = (c.progress * 100).toInt();
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: c.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(c.icon, color: c.color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_title(c.id, l),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Row(children: [
                  _pill(_lang(c.language, l), const Color(0xFFE6F1FB), const Color(0xFF0C447C)),
                  const SizedBox(width: 6),
                  _pill(c.isFree ? l.badgeFree : l.badgePro,
                    c.isFree ? _kAccentLight : _kPrimaryLighter,
                    c.isFree ? const Color(0xFF27500A) : _kPrimary),
                ]),
              ])),
              if (c.isDone)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _kAccentLight, borderRadius: BorderRadius.circular(20)),
                  child: Text(l.courseCompleteLabel,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF27500A))),
                ),
            ]),
            if (showProgress) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: c.progress,
                    backgroundColor: _kBorder,
                    valueColor: AlwaysStoppedAnimation(c.color),
                    minHeight: 5,
                  ),
                )),
                const SizedBox(width: 10),
                Text('$pct%',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.color)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Text(l.lessonsFraction(c.completed, c.total),
                  style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {}, // TODO: navigate to course
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    elevation: 0,
                  ),
                  child: Text(c.completed == 0 ? l.startCourse : l.resumeCourse,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ]),
            ] else if (c.completedDate != null) ...[
              const SizedBox(height: 8),
              Text(l.completedOn(c.completedDate!),
                style: const TextStyle(fontSize: 11, color: _kTextMuted)),
            ],
          ]),
        );
      },
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: fg)),
  );
}

// ── Certificates list ─────────────────────────────────────────────────────────
class _CertificatesList extends StatelessWidget {
  final List<_EnrolledCourse> courses;
  final AppLocalizations l;
  const _CertificatesList({required this.courses, required this.l});

  String _title(String id, AppLocalizations l) {
    switch (id) {
      case '1': return l.course1Title;
      case '2': return l.course2Title;
      case '3': return l.course3Title;
      case '4': return l.course4Title;
      case '5': return l.course5Title;
      default:  return 'Cours $id';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final c = courses[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8)],
          ),
          child: Column(children: [
            // Certificate header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_kDark, c.color.withValues(alpha: 0.8)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(children: [
                const Icon(Icons.workspace_premium_rounded, size: 40, color: _kWarning),
                const SizedBox(height: 8),
                const Text('CERTIFICAT DE RÉUSSITE',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white60, letterSpacing: 1.5)),
                const SizedBox(height: 6),
                Text(_title(c.id, l),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                  textAlign: TextAlign.center),
                const SizedBox(height: 4),
                const Text('Mano', // TODO: real name
                  style: TextStyle(fontSize: 13, color: Colors.white70)),
                if (c.completedDate != null) ...[
                  const SizedBox(height: 4),
                  Text(l.completedOn(c.completedDate!),
                    style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.5))),
                ],
              ]),
            ),
            const SizedBox(height: 12),
            // Action buttons
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download_outlined, size: 16),
                label: Text(l.downloadCertificate),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _kPrimary,
                  side: const BorderSide(color: _kBorder),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              )),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share_outlined, size: 16),
                label: Text(l.shareCertificate),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              )),
            ]),
          ]),
        );
      },
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, desc, btnLabel;
  final VoidCallback onTap;
  const _EmptyState({required this.icon, required this.title, required this.desc, required this.btnLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: _kPrimaryLighter, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: _kPrimary),
          ),
          const SizedBox(height: 16),
          Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
            textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(desc,
            style: const TextStyle(fontSize: 13, color: _kTextSecondary, height: 1.6),
            textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kPrimary, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: Text(btnLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}