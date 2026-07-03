import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_routes.dart';

// TODO: import pages as they are built
// import '../../features/auth/presentation/pages/login_page.dart';
// import '../../features/home/presentation/pages/home_page.dart';
// import '../../features/courses/presentation/pages/course_detail_page.dart';
// import '../../features/lesson/presentation/pages/lesson_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      // Phase 1 routes — add pages here as you build them
      // GoRoute(path: AppRoutes.login,  builder: (ctx, state) => const LoginPage()),
      // GoRoute(path: AppRoutes.home,   builder: (ctx, state) => const HomePage()),
      // GoRoute(
      //   path: AppRoutes.courseDetail,
      //   builder: (ctx, state) => CourseDetailPage(courseId: state.pathParameters['courseId']!),
      // ),
      // GoRoute(
      //   path: AppRoutes.lesson,
      //   builder: (ctx, state) => LessonPage(
      //     courseId: state.pathParameters['courseId']!,
      //     lessonId: state.pathParameters['lessonId']!,
      //   ),
      // ),
    ],
  );
});
