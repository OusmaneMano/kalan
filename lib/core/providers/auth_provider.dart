import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kalan/core/services/api_service.dart';

// ── Error codes (resolved to localized strings in UI) ─────────────────────────
class AuthErrorCode {
  static const emailInUse       = 'ERROR_EMAIL_IN_USE';
  static const wrongCredentials = 'ERROR_WRONG_CREDENTIALS';
  static const noInternet       = 'ERROR_NO_INTERNET';
  static const serverSlow       = 'ERROR_SERVER_SLOW';
  static const unknown          = 'ERROR_UNKNOWN';
}

// ── Auth state ────────────────────────────────────────────────────────────────
class AuthState {
  final bool isLoading;
  final bool isLoggedIn;
  final String? token;
  final String? email;
  final String? fullName;
  final String? country;
  final int? userId;
  final String? errorCode; // use AuthErrorCode constants

  const AuthState({
    this.isLoading    = false,
    this.isLoggedIn   = false,
    this.token,
    this.email,
    this.fullName,
    this.country,
    this.userId,
    this.errorCode,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isLoggedIn,
    String? token,
    String? email,
    String? fullName,
    String? country,
    int? userId,
    String? errorCode,
  }) => AuthState(
    isLoading:  isLoading  ?? this.isLoading,
    isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    token:      token      ?? this.token,
    email:      email      ?? this.email,
    fullName:   fullName   ?? this.fullName,
    country:    country    ?? this.country,
    userId:     userId     ?? this.userId,
    errorCode:  errorCode,
  );
}

// ── Auth notifier ─────────────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _loadFromStorage();
  }

  final _api = ApiService();
  static const _tokenKey   = 'kalan_token';
  static const _emailKey   = 'kalan_email';
  static const _nameKey    = 'kalan_name';
  static const _countryKey = 'kalan_country';
  static const _userIdKey  = 'kalan_userId';

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token != null) {
      _api.setToken(token);
      state = state.copyWith(
        isLoggedIn: true,
        token:      token,
        email:      prefs.getString(_emailKey),
        fullName:   prefs.getString(_nameKey),
        country:    prefs.getString(_countryKey),
        userId:     prefs.getInt(_userIdKey),
      );
    }
  }

  Future<void> _saveToStorage(AuthResponse auth) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey,   auth.token);
    await prefs.setString(_emailKey,   auth.email);
    await prefs.setString(_nameKey,    auth.fullName);
    await prefs.setString(_countryKey, auth.country);
    await prefs.setInt(_userIdKey,     auth.userId);
  }

  // ── Register ──────────────────────────────────────────────────────────────
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String country,
    String preferredLanguage = 'fr',
  }) async {
    state = state.copyWith(isLoading: true, errorCode: null);
    try {
      final auth = await _api.register(
        email: email, password: password,
        fullName: fullName, country: country,
        preferredLanguage: preferredLanguage,
      );
      _api.setToken(auth.token);
      await _saveToStorage(auth);
      state = state.copyWith(
        isLoading: false, isLoggedIn: true,
        token: auth.token, email: auth.email,
        fullName: auth.fullName, country: auth.country,
        userId: auth.userId,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorCode: _parseErrorCode(e));
      return false;
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorCode: null);
    try {
      final auth = await _api.login(email: email, password: password);
      _api.setToken(auth.token);
      await _saveToStorage(auth);
      state = state.copyWith(
        isLoading: false, isLoggedIn: true,
        token: auth.token, email: auth.email,
        fullName: auth.fullName, country: auth.country,
        userId: auth.userId,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorCode: _parseErrorCode(e));
      return false;
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, errorCode: null);
    try {
      final auth = await _api.signInWithGoogle();
      if (auth == null) {
        // User cancelled — silent
        state = state.copyWith(isLoading: false);
        return false;
      }
      _api.setToken(auth.token);
      await _saveToStorage(auth);
      state = state.copyWith(
        isLoading: false, isLoggedIn: true,
        token: auth.token, email: auth.email,
        fullName: auth.fullName, country: auth.country,
        userId: auth.userId,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorCode: _parseErrorCode(e));
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Keep learning language preference but clear session
    final learningLang = prefs.getString('kalan_learning_lang');
    await prefs.clear();
    // Restore learning language after clear
    if (learningLang != null) {
      await prefs.setString('kalan_learning_lang', learningLang);
    }
    await _api.signOutGoogle();
    _api.clearToken();
    state = const AuthState();
  }

  // ── Error code parser ─────────────────────────────────────────────────────
  String _parseErrorCode(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('email already in use'))   return AuthErrorCode.emailInUse;
    if (msg.contains('401') || msg.contains('incorrect')) return AuthErrorCode.wrongCredentials;
    if (msg.contains('socketexception') || msg.contains('connection refused')) return AuthErrorCode.noInternet;
    if (msg.contains('timeout'))                return AuthErrorCode.serverSlow;
    return AuthErrorCode.unknown;
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);