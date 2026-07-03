import 'package:equatable/equatable.dart';

class Course extends Equatable {
  final String id;
  final Map<String, String> title;        // {'fr': '...', 'en': '...', 'bm': '...'}
  final Map<String, String> description;
  final String thumbnailUrl;
  final String instructorId;
  final String instructorName;
  final String level;                     // beginner | intermediate | advanced
  final List<String> availableLanguages;  // ['fr', 'bm', 'en']
  final List<Lesson> lessons;
  final int freeUntilLesson;              // first N lessons are free
  final double priceEur;
  final double priceXof;
  final double rating;
  final int enrollmentCount;
  final bool isOfflineAvailable;
  final DateTime createdAt;

  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.instructorId,
    required this.instructorName,
    required this.level,
    required this.availableLanguages,
    required this.lessons,
    required this.freeUntilLesson,
    required this.priceEur,
    required this.priceXof,
    required this.rating,
    required this.enrollmentCount,
    required this.isOfflineAvailable,
    required this.createdAt,
  });

  String localizedTitle(String langCode) =>
      title[langCode] ?? title['fr'] ?? title.values.first;

  String localizedDescription(String langCode) =>
      description[langCode] ?? description['fr'] ?? description.values.first;

  bool isLessonFree(int lessonIndex) => lessonIndex < freeUntilLesson;

  int get totalDurationMinutes =>
      lessons.fold(0, (sum, l) => sum + l.durationMinutes);

  @override
  List<Object?> get props => [id];
}

class Lesson extends Equatable {
  final String id;
  final Map<String, String> title;
  final Map<String, String> videoUrl;     // one video URL per language
  final Map<String, String> notes;        // written notes per language
  final int durationMinutes;
  final int orderIndex;
  final List<QuizQuestion> quiz;
  final bool hasExercise;

  const Lesson({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.notes,
    required this.durationMinutes,
    required this.orderIndex,
    required this.quiz,
    required this.hasExercise,
  });

  String localizedTitle(String langCode) =>
      title[langCode] ?? title['fr'] ?? title.values.first;

  String? localizedVideoUrl(String langCode) =>
      videoUrl[langCode] ?? videoUrl['fr'];

  @override
  List<Object?> get props => [id];
}

class QuizQuestion extends Equatable {
  final String id;
  final Map<String, String> question;
  final List<Map<String, String>> options;  // [{'fr': '...', 'en': '...'}, ...]
  final int correctIndex;
  final Map<String, String>? explanation;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  String localizedQuestion(String langCode) =>
      question[langCode] ?? question['fr'] ?? question.values.first;

  List<String> localizedOptions(String langCode) =>
      options.map((o) => o[langCode] ?? o['fr'] ?? o.values.first).toList();

  @override
  List<Object?> get props => [id];
}
