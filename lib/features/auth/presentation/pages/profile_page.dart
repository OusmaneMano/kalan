import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';
import 'package:kalan/core/providers/locale_provider.dart';
import 'package:kalan/core/providers/auth_provider.dart';
import 'package:kalan/core/providers/learning_language_provider.dart';
import 'package:kalan/core/services/api_service.dart';
import 'package:kalan/shared/lang_meta.dart';
import 'landing_page.dart';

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
const _kWarning        = Color(0xFFBA7517);

class _ProfileCourse {
  final String id, language;
  final int completed, total;
  final Color color;
  final IconData icon;
  final bool isFree;
  final String? completedDate;
  const _ProfileCourse({
    required this.id, required this.language,
    required this.completed, required this.total,
    required this.color, required this.icon,
    required this.isFree, this.completedDate,
  });
  double get progress => total == 0 ? 0 : completed / total;
  bool get isDone => completed >= total;
}

const _myCourses = [
  _ProfileCourse(id:'1', language:'Français',   completed:4,  total:12, color:Color(0xFF7F77DD), icon:Icons.coffee_rounded,       isFree:true),
  _ProfileCourse(id:'2', language:'Bamanankan', completed:2,  total:18, color:Color(0xFF1D9E75), icon:Icons.phone_android_rounded, isFree:false),
  _ProfileCourse(id:'3', language:'Français',   completed:10, total:10, color:Color(0xFF185FA5), icon:Icons.storage_rounded,       isFree:true, completedDate:'15 juin 2026'),
];

final profileStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ApiService().getProfile();
});

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _notificationsOn = true;
  bool _downloadsOn     = false;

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

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Se déconnecter',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: const Text('Tu vas être déconnecté(e) de Kalan.',
          style: TextStyle(fontSize: 14, color: _kTextSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: _kTextMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LandingPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _kError, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }

  void _selectLanguage(BuildContext context, AppLocalizations l) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        final currentCode = ref.read(localeProvider).languageCode;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Text(l.profileLanguage,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A)))),
                const Divider(height: 1, color: _kBorder),
                ...kSupportedLangs.map((lang) {
                  final active = lang.code == currentCode;
                  return ListTile(
                    leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                    title: Text(lang.native,
                      style: TextStyle(fontSize: 14,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? _kPrimary : const Color(0xFF1A1A1A))),
                    trailing: active
                      ? const Icon(Icons.check_rounded, color: _kPrimary, size: 18)
                      : null,
                    onTap: () {
                      ref.read(localeProvider.notifier).state = Locale(lang.code);
                      Navigator.pop(context);
                    },
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  void _selectLearningLanguage(BuildContext context, AppLocalizations l) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        final currentCode = ref.read(learningLanguageProvider);
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Text(l.learningLanguage,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A)))),
                const Divider(height: 1, color: _kBorder),
                ...kLearningLanguages.map((lang) {
                  final active = lang.code == currentCode;
                  return ListTile(
                    leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                    title: Text(lang.nativeName,
                      style: TextStyle(fontSize: 14,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? _kPrimary : const Color(0xFF1A1A1A))),
                    subtitle: Text(lang.availableCourses,
                      style: const TextStyle(fontSize: 11, color: _kTextMuted)),
                    trailing: active
                      ? const Icon(Icons.check_rounded, color: _kPrimary, size: 18)
                      : null,
                    onTap: () {
                      ref.read(learningLanguageProvider.notifier).setLanguage(lang.code);
                      Navigator.pop(context);
                    },
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final langCode  = ref.watch(localeProvider).languageCode;
    final langIndex = kSupportedLangs.indexWhere((lg) => lg.code == langCode);
    final lang = kSupportedLangs[langIndex < 0 ? 0 : langIndex];
    final learningCode = ref.watch(learningLanguageProvider);
    final learningLang = kLearningLanguages.firstWhere(
      (lg) => lg.code == learningCode,
      orElse: () => kLearningLanguages.first,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: _kDark,
            elevation: 0,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: _kDark,
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Stack(children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            color: _kPrimary.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                            border: Border.all(color: _kPrimaryLight, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              (ref.watch(authProvider).fullName ?? 'M')
                                .substring(0, 1).toUpperCase(),
                              style: const TextStyle(fontSize: 26,
                                fontWeight: FontWeight.w700, color: Colors.white)),
                          ),
                        ),
                        Positioned(bottom: 0, right: 0,
                          child: Container(
                            width: 20, height: 20,
                            decoration: const BoxDecoration(
                              color: _kAccent, shape: BoxShape.circle),
                            child: const Icon(Icons.check_rounded,
                              size: 12, color: Colors.white),
                          )),
                      ]),
                      const SizedBox(width: 16),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ref.watch(authProvider).fullName ?? 'Mano',
                            style: const TextStyle(fontSize: 18,
                              fontWeight: FontWeight.w700, color: Colors.white)),
                          Text(ref.watch(authProvider).email ?? '',
                            style: const TextStyle(fontSize: 12, color: Colors.white60)),
                          const SizedBox(height: 4),
                          Text(l.profileMemberSince('Juillet 2026'),
                            style: const TextStyle(fontSize: 11, color: Colors.white38)),
                        ],
                      )),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(l.profileEditBtn,
                            style: const TextStyle(fontSize: 12,
                              color: Colors.white70, fontWeight: FontWeight.w500)),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Consumer(builder: (context, ref, _) {
                      final stats = ref.watch(profileStatsProvider);
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: stats.when(
                          loading: () => const Center(child: SizedBox(height: 40,
                            child: CircularProgressIndicator(
                              color: Colors.white54, strokeWidth: 2))),
                          error: (_, __) => Row(children: [
                            _statItem('—', l.profileCoursesTotal), _vdiv(),
                            _statItem('—', l.profileLessonsTotal), _vdiv(),
                            _statItem('—', l.profileCertificates), _vdiv(),
                            _statItem('—', l.profileHoursLearned),
                          ]),
                          data: (data) => Row(children: [
                            _statItem('${data['coursesEnrolled'] ?? 0}',
                              l.profileCoursesTotal), _vdiv(),
                            _statItem('${data['coursesEnrolled'] ?? 0}',
                              l.profileLessonsTotal), _vdiv(),
                            _statItem('${data['coursesCompleted'] ?? 0}',
                              l.profileCertificates), _vdiv(),
                            _statItem('0h', l.profileHoursLearned),
                          ]),
                        ),
                      );
                    }),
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
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: l.profileMyCourses),
                Tab(text: l.profileSettings),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _MyCoursesTab(l: l, courses: _myCourses),
            _SettingsTab(
              l: l,
              lang: lang,
              learningLang: learningLang,
              notificationsOn: _notificationsOn,
              downloadsOn: _downloadsOn,
              onNotifToggle: (v) => setState(() => _notificationsOn = v),
              onDownloadsToggle: (v) => setState(() => _downloadsOn = v),
              onLanguageTap: () => _selectLanguage(context, l),
              onLearningLanguageTap: () => _selectLearningLanguage(context, l),
              onLogout: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String value, String label) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 16,
        fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 1),
      Text(label, style: const TextStyle(fontSize: 9, color: Colors.white54),
        textAlign: TextAlign.center, maxLines: 2,
        overflow: TextOverflow.ellipsis),
    ]),
  );

  Widget _vdiv() => Container(
    width: 0.5, height: 32,
    color: Colors.white.withValues(alpha: 0.15));
}

// ── My Courses tab ────────────────────────────────────────────────────────────
class _MyCoursesTab extends StatelessWidget {
  final AppLocalizations l;
  final List<_ProfileCourse> courses;
  const _MyCoursesTab({required this.l, required this.courses});

  String _title(String id, AppLocalizations l) {
    switch (id) {
      case '1': return l.course1Title;
      case '2': return l.course2Title;
      case '3': return l.course3Title;
      default:  return 'Cours $id';
    }
  }

  String _localizedLang(String lang, AppLocalizations l) {
    switch (lang) {
      case 'Français':   return l.langFrancais;
      case 'Bamanankan': return l.langBamanankan;
      case 'English':    return l.langEnglish;
      default:           return lang;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final c    = courses[i];
        final pct  = (c.progress * 100).toInt();
        final done = c.isDone;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder, width: 0.5),
          ),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: c.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12)),
              child: Icon(c.icon, color: c.color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_title(c.id, l),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A)),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(_localizedLang(c.language, l),
                style: const TextStyle(fontSize: 11, color: _kTextMuted)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: c.progress,
                    backgroundColor: _kBorder,
                    valueColor: AlwaysStoppedAnimation(done ? _kAccent : c.color),
                    minHeight: 5,
                  ),
                )),
                const SizedBox(width: 10),
                Text(l.progressPercent(pct),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                    color: done ? _kAccent : c.color)),
              ]),
            ])),
            const SizedBox(width: 10),
            if (done)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: _kAccentLight, shape: BoxShape.circle),
                child: const Icon(Icons.workspace_premium_rounded, size: 18, color: _kAccent),
              )
            else
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _kTextMuted),
          ]),
        );
      },
    );
  }
}

// ── Settings tab ──────────────────────────────────────────────────────────────
class _SettingsTab extends StatelessWidget {
  final AppLocalizations l;
  final LangMeta lang;
  final LearningLang learningLang;
  final bool notificationsOn, downloadsOn;
  final void Function(bool) onNotifToggle, onDownloadsToggle;
  final VoidCallback onLanguageTap, onLearningLanguageTap, onLogout;

  const _SettingsTab({
    required this.l,
    required this.lang,
    required this.learningLang,
    required this.notificationsOn,
    required this.downloadsOn,
    required this.onNotifToggle,
    required this.onDownloadsToggle,
    required this.onLanguageTap,
    required this.onLearningLanguageTap,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        _sectionTitle(l.profileSettings),
        _settingsCard([
          // Learning language
          _SettingRow(
            icon: Icons.school_rounded,
            iconColor: _kAccent,
            title: l.learningLanguage,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${learningLang.flag} ${learningLang.nativeName}',
                style: const TextStyle(fontSize: 12, color: _kTextMuted)),
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_right_rounded,
                size: 18, color: _kTextMuted),
            ]),
            onTap: onLearningLanguageTap,
          ),
          _divider(),
          // App UI language
          _SettingRow(
            icon: Icons.language_rounded,
            iconColor: _kPrimary,
            title: l.profileLanguage,
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${lang.flag} ${lang.native}',
                style: const TextStyle(fontSize: 12, color: _kTextMuted)),
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_right_rounded,
                size: 18, color: _kTextMuted),
            ]),
            onTap: onLanguageTap,
          ),
          _divider(),
          // Notifications
          _SettingRow(
            icon: Icons.notifications_outlined,
            iconColor: _kWarning,
            title: l.profileNotifications,
            trailing: Switch(
              value: notificationsOn,
              onChanged: onNotifToggle,
              activeColor: _kPrimary,
            ),
            onTap: null,
          ),
          _divider(),
          // Downloads
          _SettingRow(
            icon: Icons.download_outlined,
            iconColor: _kAccent,
            title: l.profileDownloads,
            trailing: Switch(
              value: downloadsOn,
              onChanged: onDownloadsToggle,
              activeColor: _kPrimary,
            ),
            onTap: null,
          ),
        ]),

        const SizedBox(height: 16),

        _settingsCard([
          _SettingRow(
            icon: Icons.privacy_tip_outlined,
            iconColor: _kPrimary,
            title: l.profilePrivacy,
            trailing: const Icon(Icons.keyboard_arrow_right_rounded,
              size: 18, color: _kTextMuted),
            onTap: () {},
          ),
          _divider(),
          _SettingRow(
            icon: Icons.help_outline_rounded,
            iconColor: const Color(0xFF185FA5),
            title: l.profileHelp,
            trailing: const Icon(Icons.keyboard_arrow_right_rounded,
              size: 18, color: _kTextMuted),
            onTap: () {},
          ),
        ]),

        const SizedBox(height: 16),

        _settingsCard([
          _SettingRow(
            icon: Icons.logout_rounded,
            iconColor: _kError,
            title: l.profileLogout,
            trailing: const Icon(Icons.keyboard_arrow_right_rounded,
              size: 18, color: _kTextMuted),
            onTap: onLogout,
          ),
          _divider(),
          _SettingRow(
            icon: Icons.delete_outline_rounded,
            iconColor: _kError,
            title: l.profileDeleteAccount,
            trailing: const Icon(Icons.keyboard_arrow_right_rounded,
              size: 18, color: _kTextMuted),
            onTap: () {},
          ),
        ]),

        const SizedBox(height: 20),
        Center(child: Text(l.profileVersion('1.0.0'),
          style: const TextStyle(fontSize: 11, color: _kTextMuted))),
        const SizedBox(height: 32),
      ]),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
        color: _kTextSecondary)),
  );

  Widget _settingsCard(List<Widget> children) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _kBorder, width: 0.5),
    ),
    child: Column(children: children),
  );

  Widget _divider() => const Divider(height: 0.5, color: _kBorder, indent: 52);
}

// ── Setting row ───────────────────────────────────────────────────────────────
class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;
  const _SettingRow({
    required this.icon, required this.iconColor,
    required this.title, required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title,
            style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)))),
          trailing,
        ]),
      ),
    );
  }
}