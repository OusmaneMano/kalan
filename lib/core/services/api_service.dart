import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ── Config ────────────────────────────────────────────────────────────────────
class AppConfig {
  static const String baseUrl = 'https://kalan-backend.onrender.com/api/v1';
  static const String googleWebClientId =
      '332750299581-92i0movs71gbcp99mrl2nlb4fd3kl6mc.apps.googleusercontent.com';
}

// ── Auth response model ───────────────────────────────────────────────────────
class AuthResponse {
  final String token;
  final String email;
  final String fullName;
  final String country;
  final String preferredLanguage;
  final String role;
  final int userId;

  const AuthResponse({
    required this.token,
    required this.email,
    required this.fullName,
    required this.country,
    required this.preferredLanguage,
    required this.role,
    required this.userId,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    token:             json['token'] as String,
    email:             json['email'] as String,
    fullName:          json['fullName'] as String,
    country:           json['country'] as String? ?? '',
    preferredLanguage: json['preferredLanguage'] as String? ?? 'fr',
    role:              json['role'] as String? ?? 'STUDENT',
    userId:            json['userId'] as int,
  );
}

// ── Google Sign-In helper ─────────────────────────────────────────────────────
final _googleSignIn = GoogleSignIn(
  clientId: AppConfig.googleWebClientId,
  scopes: ['email', 'profile', 'openid'],
);

// ── API service ───────────────────────────────────────────────────────────────
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 60),
    headers: {'Content-Type': 'application/json'},
  ));

  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }

  // ── Warm up Render (free tier wakes up slowly) ────────────────────────────
  Future<void> warmUp() async {
    try {
      await Dio().get(
        '$baseUrl/courses',
        options: Options(
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
    } catch (_) {}
  }

  // ── Email/password auth ───────────────────────────────────────────────────
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String fullName,
    required String country,
    String preferredLanguage = 'fr',
  }) async {
    final response = await _dio.post('/auth/register', data: {
      'email':             email,
      'password':          password,
      'fullName':          fullName,
      'country':           country,
      'preferredLanguage': preferredLanguage,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth/login', data: {
      'email':    email,
      'password': password,
    });
    return AuthResponse.fromJson(response.data);
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  Future<AuthResponse?> signInWithGoogle() async {
    GoogleSignInAccount? googleUser;

    // Step 1: sign in — catch ALL exceptions (People API, etc.)
    try {
      googleUser = await _googleSignIn.signIn();
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('cancel') || msg.contains('popup_closed') ||
          msg.contains('user_cancelled') || msg.contains('access_denied') ||
          msg.contains('closed')) {
        return null; // silent cancel
      }
      // On web, signIn() may throw but user IS signed in — try currentUser
      googleUser = _googleSignIn.currentUser;
      if (googleUser == null) return null;
    }

    if (googleUser == null) return null;

    // Step 2: get tokens
    String? accessToken;
    String? idToken;
    try {
      final auth = await googleUser.authentication;
      accessToken = auth.accessToken;
      idToken     = auth.idToken;
    } catch (_) {}

    // Step 3: get user info
    String  email    = googleUser.email;
    String  fullName = googleUser.displayName ?? email;
    String? photoUrl = googleUser.photoUrl;

    // On web idToken is often null — fetch user info via accessToken
    if (accessToken != null && idToken == null) {
      try {
        final res = await Dio().get(
          'https://www.googleapis.com/oauth2/v3/userinfo',
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
        final info = res.data as Map<String, dynamic>;
        email    = info['email']   as String? ?? email;
        fullName = info['name']    as String? ?? fullName;
        photoUrl = info['picture'] as String? ?? photoUrl;
      } catch (_) {
        // Use data from googleUser as fallback
      }
    }

    if (email.isEmpty) return null;

    // Step 4: send to Kalan backend
    final response = await _dio.post('/auth/google', data: {
      'email':       email,
      'fullName':    fullName,
      'photoUrl':    photoUrl,
      'idToken':     idToken,
      'accessToken': accessToken,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<void> signOutGoogle() async {
    try { await _googleSignIn.signOut(); } catch (_) {}
  }

  // ── User ──────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get('/user/profile');
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getProgress() async {
    final response = await _dio.get('/user/progress');
    return response.data as List<dynamic>;
  }

  Future<void> updateLessonProgress({
    required int lessonId,
    required bool completed,
    required int watchedSeconds,
    int? quizScore,
  }) async {
    await _dio.post('/user/progress/lesson/$lessonId', data: {
      'completed':      completed,
      'watchedSeconds': watchedSeconds,
      if (quizScore != null) 'quizScore': quizScore,
    });
  }

  // ── Courses ───────────────────────────────────────────────────────────────
  Future<List<dynamic>> getCourses({
    String? topic, String? level, String? language,
    bool? isFree, String lang = 'fr', String country = '',
  }) async {
    final response = await _dio.get('/courses', queryParameters: {
      if (topic    != null) 'topic':    topic,
      if (level    != null) 'level':    level,
      if (language != null) 'language': language,
      if (isFree   != null) 'isFree':   isFree,
      'lang':    lang,
      'country': country,
    });
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getCourseDetail(int id, {
    String lang = 'fr', String country = '',
  }) async {
    final response = await _dio.get('/courses/$id', queryParameters: {
      'lang': lang, 'country': country,
    });
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> enrollCourse(int courseId) async {
    final response = await _dio.post('/courses/$courseId/enroll');
    return response.data as Map<String, dynamic>;
  }

  // ── Quiz ─────────────────────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getQuiz(int lessonId, {String lang = 'fr'}) async {
    final response = await _dio.get('/lessons/$lessonId/quiz',
      queryParameters: {'lang': lang});
    return (response.data as List)
      .map((q) => q as Map<String, dynamic>)
      .toList();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  static const String baseUrl = AppConfig.baseUrl;
}