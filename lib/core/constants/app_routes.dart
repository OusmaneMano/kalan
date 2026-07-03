class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String languageSelect = '/language-select';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String catalog = '/catalog';
  static const String courseDetail = '/course/:courseId';
  static const String lesson = '/course/:courseId/lesson/:lessonId';
  static const String quiz = '/course/:courseId/quiz/:quizId';
  static const String profile = '/profile';
  static const String myLearning = '/my-learning';
  static const String payment = '/payment/:courseId';
  static const String certificate = '/certificate/:courseId';
  static const String settings = '/settings';
}
