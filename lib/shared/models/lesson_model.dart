class LessonModel {
  final String id;
  final String courseId;
  final int order;
  final String titleFr;
  final String titleEn;
  final String titleBm;
  final String videoUrl;
  final String? notesFr;   // markdown text summary
  final String? notesEn;
  final int durationSeconds;
  final bool isFree;       // first N lessons free
  final List<QuizQuestion> quiz;

  const LessonModel({
    required this.id,
    required this.courseId,
    required this.order,
    required this.titleFr,
    required this.titleEn,
    required this.titleBm,
    required this.videoUrl,
    this.notesFr,
    this.notesEn,
    required this.durationSeconds,
    required this.isFree,
    required this.quiz,
  });

  String localizedTitle(String langCode) {
    switch (langCode) {
      case 'en': return titleEn;
      case 'bm': return titleBm;
      default:   return titleFr;
    }
  }

  String get durationFormatted {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  factory LessonModel.fromJson(Map<String, dynamic> json) => LessonModel(
        id: json['id'],
        courseId: json['course_id'],
        order: json['order'],
        titleFr: json['title_fr'],
        titleEn: json['title_en'],
        titleBm: json['title_bm'] ?? json['title_fr'],
        videoUrl: json['video_url'],
        notesFr: json['notes_fr'],
        notesEn: json['notes_en'],
        durationSeconds: json['duration_seconds'],
        isFree: json['is_free'],
        quiz: (json['quiz'] as List? ?? [])
            .map((q) => QuizQuestion.fromJson(q))
            .toList(),
      );
}

class QuizQuestion {
  final String id;
  final String questionFr;
  final String questionEn;
  final List<String> optionsFr;
  final List<String> optionsEn;
  final int correctIndex;

  const QuizQuestion({
    required this.id,
    required this.questionFr,
    required this.questionEn,
    required this.optionsFr,
    required this.optionsEn,
    required this.correctIndex,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'],
        questionFr: json['question_fr'],
        questionEn: json['question_en'],
        optionsFr: List<String>.from(json['options_fr']),
        optionsEn: List<String>.from(json['options_en']),
        correctIndex: json['correct_index'],
      );
}
