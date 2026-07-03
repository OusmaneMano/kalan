import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalan/l10n/app_localizations.dart';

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
const _kError          = Color(0xFFA32D2D);
const _kErrorLight     = Color(0xFFFCEBEB);
const _kWarning        = Color(0xFFBA7517);

// ── Args passed to this page ──────────────────────────────────────────────────
class LessonArgs {
  final int order, totalLessons, durationMin;
  final String title, courseTitle;
  final bool isFree, isLocked;
  final Color courseColor;

  const LessonArgs({
    required this.order, required this.totalLessons, required this.durationMin,
    required this.title, required this.courseTitle,
    required this.isFree, required this.isLocked,
    required this.courseColor,
  });
}

// ── Mock quiz questions ───────────────────────────────────────────────────────
class _QuizQ {
  final String questionKey;
  final List<String> optionKeys;
  final int correctIndex;
  const _QuizQ({required this.questionKey, required this.optionKeys, required this.correctIndex});
}

final _mockQuiz = [
  _QuizQ(questionKey: 'q1', optionKeys: ['a', 'b', 'c', 'd'], correctIndex: 1),
  _QuizQ(questionKey: 'q2', optionKeys: ['a', 'b', 'c', 'd'], correctIndex: 2),
  _QuizQ(questionKey: 'q3', optionKeys: ['a', 'b', 'c', 'd'], correctIndex: 0),
];

// ── Mock forum messages ───────────────────────────────────────────────────────
class _ForumMsg {
  final String author, initials, message, time;
  final Color color;
  const _ForumMsg({required this.author, required this.initials, required this.message, required this.time, required this.color});
}

final _mockForum = [
  _ForumMsg(author: 'Koné Dramane', initials: 'KD', message: 'Merci pour cette leçon, tout est clair maintenant !', time: 'il y a 2h', color: const Color(0xFF1D9E75)),
  _ForumMsg(author: 'Fatoumata Touré', initials: 'FT', message: 'Est-ce qu\'on peut utiliser des accents dans les variables ?', time: 'il y a 5h', color: const Color(0xFF534AB7)),
];

// ── Page ─────────────────────────────────────────────────────────────────────
class LessonPage extends ConsumerStatefulWidget {
  final LessonArgs lesson;
  const LessonPage({super.key, required this.lesson});

  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _playing    = false;
  bool _completed  = false;
  double _progress = 0.0;

  // Quiz state
  int  _quizIndex    = 0;
  int? _selectedOpt;
  bool _answered     = false;
  int  _score        = 0;
  bool _quizDone     = false;

  // Forum
  final _forumCtrl = TextEditingController();
  final List<_ForumMsg> _messages = List.from(_mockForum);

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _forumCtrl.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) _simulateProgress();
  }

  void _simulateProgress() async {
    while (_playing && _progress < 1.0 && mounted) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) break;
      setState(() => _progress = (_progress + 0.005).clamp(0.0, 1.0));
      if (_progress >= 1.0) {
        setState(() { _playing = false; _completed = true; });
      }
    }
  }

  void _answerQuiz(int opt, AppLocalizations l) {
    if (_answered) return;
    final correct = opt == _mockQuiz[_quizIndex].correctIndex;
    setState(() {
      _selectedOpt = opt;
      _answered    = true;
      if (correct) _score++;
    });
  }

  void _nextQuestion() {
    if (_quizIndex < _mockQuiz.length - 1) {
      setState(() { _quizIndex++; _selectedOpt = null; _answered = false; });
    } else {
      setState(() => _quizDone = true);
    }
  }

  void _sendMessage() {
    final text = _forumCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.insert(0, _ForumMsg(
        author: 'Mano', initials: 'M', message: text,
        time: 'à l\'instant', color: _kPrimary,
      ));
      _forumCtrl.clear();
    });
  }

  String _formatTime(double progress) {
    final total = widget.lesson.durationMin * 60;
    final current = (total * progress).toInt();
    final m = current ~/ 60;
    final s = current % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    if (widget.lesson.isLocked) return _LockedView(l: l);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: Column(children: [

        // ── Video player ────────────────────────────────────────
        _VideoPlayer(
          lesson: widget.lesson,
          playing: _playing,
          progress: _progress,
          completed: _completed,
          onToggle: _togglePlay,
          onBack: () => Navigator.pop(context),
          formatTime: _formatTime,
          l: l,
        ),

        // ── Lesson info ─────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.lesson.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
            const SizedBox(height: 4),
            Row(children: [
              Text(l.lessonProgress(widget.lesson.order, widget.lesson.totalLessons),
                style: const TextStyle(fontSize: 11, color: _kTextMuted)),
              const Spacer(),
              if (_completed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _kAccentLight, borderRadius: BorderRadius.circular(20)),
                  child: Text(l.lessonCompleted,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF27500A))),
                ),
            ]),
            const SizedBox(height: 12),
            // Navigation buttons
            Row(children: [
              if (widget.lesson.order > 1)
                Expanded(child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 14),
                  label: Text(l.previousLesson, style: const TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kPrimary, side: const BorderSide(color: _kBorder),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                )),
              if (widget.lesson.order > 1) const SizedBox(width: 10),
              Expanded(child: ElevatedButton.icon(
                onPressed: () {}, // TODO: next lesson
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                label: Text(l.nextLesson, style: const TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPrimary, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
              )),
            ]),
            const SizedBox(height: 4),
            // Tab bar
            TabBar(
              controller: _tabs,
              labelColor: _kPrimary,
              unselectedLabelColor: _kTextMuted,
              indicatorColor: _kPrimary,
              indicatorWeight: 2,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: l.tabNotes),
                Tab(text: l.tabQuiz),
                Tab(text: l.tabForum),
              ],
            ),
          ]),
        ),

        // ── Tab content ─────────────────────────────────────────
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _NotesTab(l: l, courseColor: widget.lesson.courseColor),
              _QuizTab(
                l: l,
                quizIndex: _quizIndex,
                selectedOpt: _selectedOpt,
                answered: _answered,
                score: _score,
                quizDone: _quizDone,
                onAnswer: (i) => _answerQuiz(i, l),
                onNext: _nextQuestion,
                onRestart: () => setState(() { _quizIndex = 0; _selectedOpt = null; _answered = false; _score = 0; _quizDone = false; }),
              ),
              _ForumTab(
                l: l,
                messages: _messages,
                controller: _forumCtrl,
                onSend: _sendMessage,
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Video player widget ───────────────────────────────────────────────────────
class _VideoPlayer extends StatelessWidget {
  final LessonArgs lesson;
  final bool playing, completed;
  final double progress;
  final VoidCallback onToggle, onBack;
  final String Function(double) formatTime;
  final AppLocalizations l;
  const _VideoPlayer({required this.lesson, required this.playing, required this.completed, required this.progress, required this.onToggle, required this.onBack, required this.formatTime, required this.l});

  @override
  Widget build(BuildContext context) {
    final total = lesson.durationMin;
    return Container(
      height: 220,
      color: _kDark,
      child: Stack(children: [
        // Background
        Center(child: Icon(Icons.play_circle_fill_rounded, size: 80,
          color: lesson.courseColor.withValues(alpha: 0.15))),

        // Back button
        Positioned(top: MediaQuery.of(context).padding.top + 8, left: 8,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
            onPressed: onBack,
          )),

        // Play/pause button
        Center(
          child: GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56, height: 56,
              decoration: BoxDecoration(
                color: completed ? _kAccent : _kPrimary,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: (completed ? _kAccent : _kPrimary).withValues(alpha: 0.4), blurRadius: 16)],
              ),
              child: Icon(
                completed ? Icons.check_rounded : playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white, size: 28,
              ),
            ),
          ),
        ),

        // Progress bar at bottom
        Positioned(bottom: 0, left: 0, right: 0,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Text(formatTime(progress),
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
                const Spacer(),
                Text('$total:00',
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
              ]),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(completed ? _kAccent : _kPrimary),
                minHeight: 3,
              ),
            ),
          ]),
        ),

        // Lesson label
        Positioned(top: MediaQuery.of(context).padding.top + 12, right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(l.lessonProgress(lesson.order, lesson.totalLessons),
              style: const TextStyle(fontSize: 11, color: Colors.white)),
          )),
      ]),
    );
  }
}

// ── Notes tab ─────────────────────────────────────────────────────────────────
class _NotesTab extends StatelessWidget {
  final AppLocalizations l;
  final Color courseColor;
  const _NotesTab({required this.l, required this.courseColor});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // Summary
        _noteSection(l.notesSummary, Icons.summarize_outlined, courseColor,
          'Dans cette leçon, tu vas apprendre les concepts fondamentaux. Suis les exemples et pratique à la fin.'),

        const SizedBox(height: 12),

        // Key points
        _noteSection(l.notesKeyPoints, Icons.lightbulb_outline_rounded, _kWarning,
          '• Concept 1 : explication simple\n• Concept 2 : exemple pratique\n• Concept 3 : cas d\'usage'),

        const SizedBox(height: 12),

        // Exercise
        _noteSection(l.notesExercise, Icons.code_rounded, _kAccent,
          'Écris un programme qui affiche "Bonjour Afrique !" en utilisant ce que tu viens d\'apprendre.'),
      ]),
    );
  }

  Widget _noteSection(String title, IconData icon, Color color, String content) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder, width: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 28, height: 28,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(7)),
            child: Icon(icon, color: color, size: 15)),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
        ]),
        const SizedBox(height: 10),
        const Divider(color: _kBorder, height: 1),
        const SizedBox(height: 10),
        Text(content, style: const TextStyle(fontSize: 13, color: _kTextSecondary, height: 1.6)),
      ]),
    );
  }
}

// ── Quiz tab ──────────────────────────────────────────────────────────────────
class _QuizTab extends StatelessWidget {
  final AppLocalizations l;
  final int quizIndex, score;
  final int? selectedOpt;
  final bool answered, quizDone;
  final void Function(int) onAnswer;
  final VoidCallback onNext, onRestart;
  const _QuizTab({required this.l, required this.quizIndex, required this.selectedOpt, required this.answered, required this.score, required this.quizDone, required this.onAnswer, required this.onNext, required this.onRestart});

  // Mock localized questions
  String _question(int i) {
    final qs = [
      'Quel type Java stocke du texte ?',
      'Quelle boucle s\'exécute au moins une fois ?',
      'Quel mot-clé crée une classe en Java ?',
    ];
    return i < qs.length ? qs[i] : 'Question ${i + 1}';
  }

  List<String> _options(int qi) {
    final opts = [
      ['int', 'String', 'boolean', 'double'],
      ['for', 'while', 'do-while', 'foreach'],
      ['function', 'def', 'class', 'struct'],
    ];
    return qi < opts.length ? opts[qi] : ['A', 'B', 'C', 'D'];
  }

  @override
  Widget build(BuildContext context) {
    if (quizDone) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.emoji_events_rounded, size: 64, color: _kWarning),
            const SizedBox(height: 16),
            Text(l.quizScore(score, _mockQuiz.length),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
            const SizedBox(height: 8),
            Text(score == _mockQuiz.length ? '🎉 Parfait !' : score >= 2 ? '👍 Bien joué !' : '💪 Continue !',
              style: const TextStyle(fontSize: 16, color: _kTextSecondary)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRestart,
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPrimary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Recommencer', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      );
    }

    final opts = _options(quizIndex);
    final correct = _mockQuiz[quizIndex].correctIndex;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Progress
        Row(children: [
          Text(l.quizQuestion(quizIndex + 1, _mockQuiz.length),
            style: const TextStyle(fontSize: 12, color: _kTextMuted, fontWeight: FontWeight.w500)),
          const Spacer(),
          ...List.generate(_mockQuiz.length, (i) => Container(
            width: 8, height: 8, margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < quizIndex ? _kAccent : i == quizIndex ? _kPrimary : _kBorder,
            ),
          )),
        ]),
        const SizedBox(height: 16),

        // Question
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _kPrimaryLighter,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kPrimaryLight.withValues(alpha: 0.3)),
          ),
          child: Text(_question(quizIndex),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A), height: 1.4)),
        ),
        const SizedBox(height: 16),

        // Options
        ...List.generate(opts.length, (i) {
          Color bg = Colors.white;
          Color border = _kBorder;
          Color text = const Color(0xFF1A1A1A);
          if (answered) {
            if (i == correct) { bg = _kAccentLight; border = _kAccent; text = const Color(0xFF27500A); }
            else if (i == selectedOpt) { bg = _kErrorLight; border = _kError; text = _kError; }
          } else if (i == selectedOpt) {
            bg = _kPrimaryLighter; border = _kPrimary; text = _kPrimary;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => onAnswer(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: border, width: answered && i == correct ? 1.5 : 1),
                ),
                child: Row(children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: border.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(child: Text(String.fromCharCode(65 + i),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: border))),
                  ),
                  const SizedBox(width: 12),
                  Text(opts[i], style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: text)),
                  const Spacer(),
                  if (answered && i == correct)
                    const Icon(Icons.check_circle_rounded, color: _kAccent, size: 18),
                  if (answered && i == selectedOpt && i != correct)
                    const Icon(Icons.cancel_rounded, color: _kError, size: 18),
                ]),
              ),
            ),
          );
        }),

        if (answered) ...[
          const SizedBox(height: 8),
          // Feedback
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: selectedOpt == correct ? _kAccentLight : _kErrorLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              Icon(selectedOpt == correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: selectedOpt == correct ? _kAccent : _kError, size: 18),
              const SizedBox(width: 8),
              Text(selectedOpt == correct ? l.quizCorrect : l.quizWrong,
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: selectedOpt == correct ? const Color(0xFF27500A) : _kError,
                )),
            ]),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPrimary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              child: Text(
                quizIndex < _mockQuiz.length - 1 ? l.quizNext : l.quizFinish,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ]),
    );
  }
}

// ── Forum tab ─────────────────────────────────────────────────────────────────
class _ForumTab extends StatelessWidget {
  final AppLocalizations l;
  final List<_ForumMsg> messages;
  final TextEditingController controller;
  final VoidCallback onSend;
  const _ForumTab({required this.l, required this.messages, required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(
        child: messages.isEmpty
          ? Center(child: Text(l.forumNoQuestions, style: const TextStyle(fontSize: 13, color: _kTextMuted)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final msg = messages[i];
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: msg.color.withValues(alpha: 0.15), shape: BoxShape.circle),
                    child: Center(child: Text(msg.initials,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: msg.color))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(msg.author, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                      const SizedBox(width: 8),
                      Text(msg.time, style: const TextStyle(fontSize: 10, color: _kTextMuted)),
                    ]),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(12), bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                        border: Border.all(color: _kBorder, width: 0.5),
                      ),
                      child: Text(msg.message, style: const TextStyle(fontSize: 13, color: _kTextSecondary, height: 1.5)),
                    ),
                  ])),
                ]);
              },
            ),
      ),
      // Input
      Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: _kBorder, width: 0.5)),
        ),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: l.forumAskQuestion,
                hintStyle: const TextStyle(color: _kTextMuted, fontSize: 13),
                filled: true,
                fillColor: const Color(0xFFF5F5F0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: _kPrimary, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ]),
      ),
    ]);
  }
}

// ── Locked view ───────────────────────────────────────────────────────────────
class _LockedView extends StatelessWidget {
  final AppLocalizations l;
  const _LockedView({required this.l});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        backgroundColor: _kDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l.lessonPlayer, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(color: _kPrimaryLighter, shape: BoxShape.circle),
              child: const Icon(Icons.lock_outline_rounded, size: 40, color: _kPrimary),
            ),
            const SizedBox(height: 20),
            Text(l.lockedLessonTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
            const SizedBox(height: 10),
            Text(l.lockedLessonMsg,
              style: const TextStyle(fontSize: 14, color: _kTextSecondary, height: 1.6),
              textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kPrimary, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(l.unlockNow, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      ),
    );
  }
}