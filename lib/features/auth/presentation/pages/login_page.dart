import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:country_picker/country_picker.dart';
import 'package:kalan/l10n/app_localizations.dart';
import 'package:kalan/core/providers/locale_provider.dart';
import 'package:kalan/shared/lang_meta.dart';
import 'package:kalan/core/providers/auth_provider.dart';
import 'package:kalan/core/providers/learning_language_provider.dart';
import 'onboarding_page.dart';
import 'package:kalan/core/services/api_service.dart';
import 'home_page.dart';

const _kPrimary        = Color(0xFF534AB7);
const _kPrimaryLight   = Color(0xFF7F77DD);
const _kAccent         = Color(0xFF1D9E75);
const _kDark           = Color(0xFF0F0F1A);
const _kBorder         = Color(0xFFE5E4DC);
const _kTextMuted      = Color(0xFF888780);
const _kTextSecondary  = Color(0xFF5F5E5A);
const _kError          = Color(0xFFA32D2D);
const _kErrorLight     = Color(0xFFFCEBEB);

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _isLogin    = true;
  bool _obscure    = true;
  bool _agreed     = false;

  Country? _selectedCountry;
  String?  _countryError;
  String?  _emailError;
  String?  _passError;
  String?  _nameError;

  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _nameCtrl  = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  // ── Country picker ────────────────────────────────────────────────────────
  void _pickCountry(BuildContext context, AppLocalizations l) {
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      countryListTheme: CountryListThemeData(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        inputDecoration: InputDecoration(
          hintText: l.searchCountry,
          prefixIcon: const Icon(Icons.search_rounded, color: _kTextMuted),
          filled: true, fillColor: const Color(0xFFF5F5F0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _kBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _kBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _kPrimary, width: 1.5)),
        ),
        flagSize: 24,
        textStyle: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
        backgroundColor: Colors.white,
      ),
      onSelect: (Country country) => setState(() { _selectedCountry = country; _countryError = null; }),
    );
  }

  // ── Validation ────────────────────────────────────────────────────────────
  bool _validate(AppLocalizations l) {
    setState(() { _emailError = null; _passError = null; _nameError = null; _countryError = null; });
    bool ok = true;
    if (!_isLogin) {
      if (_nameCtrl.text.trim().isEmpty) { setState(() => _nameError = l.nameRequired); ok = false; }
      if (_selectedCountry == null) { setState(() => _countryError = l.countryRequired); ok = false; }
    }
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      setState(() => _emailError = l.emailInvalid); ok = false;
    }
    if (_passCtrl.text.trim().length < 6) {
      setState(() => _passError = l.passwordTooShort); ok = false;
    }
    if (!_agreed) { _showSnack(l.mustAgreePrivacy, isError: true); ok = false; }
    return ok;
  }

  // ── Submit ────────────────────────────────────────────────────────────────
  Future<void> _submit(AppLocalizations l) async {
    if (!_validate(l)) return;

    final langCode = ref.read(localeProvider).languageCode;
    bool success;

    if (_isLogin) {
      success = await ref.read(authProvider.notifier).login(
        email:    _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
    } else {
      success = await ref.read(authProvider.notifier).register(
        email:             _emailCtrl.text.trim(),
        password:          _passCtrl.text.trim(),
        fullName:          _nameCtrl.text.trim(),
        country:           _selectedCountry?.countryCode ?? '',
        preferredLanguage: langCode,
      );
    }

    if (!mounted) return;

    if (success) {
      _showSnack(_isLogin ? l.successLogin : l.successRegister, isError: false);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      // First time → onboarding, returning user → home
      final onboardingDone = ref.read(onboardingProvider);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => onboardingDone
          ? const HomePage()
          : const OnboardingPage()),
        (route) => false,
      );
    } else {
      final code = ref.read(authProvider).errorCode;
      _showSnack(_resolveError(code, l), isError: true);
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  Future<void> _googleSignIn(AppLocalizations l) async {
    if (!_agreed) { _showSnack(l.errorMustAgreePrivacy, isError: true); return; }

    final success = await ref.read(authProvider.notifier).signInWithGoogle();
    if (!mounted) return;

    // User cancelled — do nothing silently
    if (!success && ref.read(authProvider).errorCode == null) return;

    if (success) {
      _showSnack(l.successLogin, isError: false);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      // First time → onboarding, returning user → home
      final onboardingDone = ref.read(onboardingProvider);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => onboardingDone
          ? const HomePage()
          : const OnboardingPage()),
        (route) => false,
      );
    } else {
      final code = ref.read(authProvider).errorCode;
      if (code != null) _showSnack(_resolveError(code, l), isError: true);
    }
  }

  // ── Resolve error code to localized string ───────────────────────────────
  String _resolveError(String? code, AppLocalizations l) {
    switch (code) {
      case AuthErrorCode.emailInUse:       return l.errorEmailInUse;
      case AuthErrorCode.wrongCredentials: return l.errorWrongCredentials;
      case AuthErrorCode.noInternet:       return l.errorNoInternet;
      case AuthErrorCode.serverSlow:       return l.errorServerSlow;
      default:                             return l.errorGenericRetry;
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
      backgroundColor: isError ? _kError : _kAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l        = AppLocalizations.of(context)!;
    final wide     = MediaQuery.of(context).size.width > 700;
    final langCode = ref.watch(localeProvider).languageCode;
    final langIdx  = kSupportedLangs.indexWhere((lg) => lg.code == langCode);
    final lang     = kSupportedLangs[langIdx < 0 ? 0 : langIdx];
    final loading  = ref.watch(authProvider).isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: Stack(children: [
        Positioned(top: 0, left: 0, right: 0, child: Container(height: 200, color: _kDark)),
        SafeArea(
          child: SingleChildScrollView(
            child: Column(children: [

              // ── Navbar ───────────────────────────────────────────────
              Container(
                color: _kDark,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Row(children: [
                      Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text('Kalan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _kPrimaryLight)),
                    ]),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    child: Text('${lang.flag} ${lang.code.toUpperCase()}',
                      style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w500)),
                  ),
                ]),
              ),

              // ── Card ─────────────────────────────────────────────────
              Center(
                child: Container(
                  width: wide ? 460 : double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: wide ? 0 : 20, vertical: 28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 28, offset: const Offset(0, 8))],
                  ),
                  padding: const EdgeInsets.all(32),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                    // Title
                    Text(_isLogin ? l.loginTitle : l.registerTitle,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
                      textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(_isLogin ? l.loginWelcome : l.registerWelcome,
                      style: const TextStyle(fontSize: 13, color: _kTextSecondary),
                      textAlign: TextAlign.center),
                    const SizedBox(height: 28),

                    // Google button
                    _GoogleBtn(
                      label: l.continueWithGoogle,
                      loading: loading,
                      onTap: () => _googleSignIn(l),
                    ),
                    const SizedBox(height: 20),

                    // Divider
                    Row(children: [
                      const Expanded(child: Divider(color: _kBorder)),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(l.orDivider, style: const TextStyle(fontSize: 12, color: _kTextMuted))),
                      const Expanded(child: Divider(color: _kBorder)),
                    ]),
                    const SizedBox(height: 20),

                    // Register-only fields
                    if (!_isLogin) ...[
                      _KalanField(label: l.fieldName, hint: l.fieldNameHint, controller: _nameCtrl, icon: Icons.person_outline_rounded, error: _nameError),
                      const SizedBox(height: 14),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.fieldCountry, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => _pickCountry(context, l),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: _countryError != null ? _kErrorLight : const Color(0xFFF5F5F0),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _countryError != null ? _kError : _kBorder),
                            ),
                            child: Row(children: [
                              Icon(Icons.public_rounded, size: 18, color: _countryError != null ? _kError : _kTextMuted),
                              const SizedBox(width: 10),
                              Expanded(child: _selectedCountry == null
                                ? Text(l.fieldCountryHint, style: const TextStyle(fontSize: 13, color: _kTextMuted))
                                : Text('${_selectedCountry!.flagEmoji}  ${_selectedCountry!.name}',
                                    style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)))),
                              const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _kTextMuted),
                            ]),
                          ),
                        ),
                        if (_countryError != null) ...[
                          const SizedBox(height: 4),
                          Text(_countryError!, style: const TextStyle(fontSize: 11, color: _kError)),
                        ],
                      ]),
                      const SizedBox(height: 14),
                    ],

                    // Email
                    _KalanField(label: l.fieldEmail, hint: l.fieldEmailHint, controller: _emailCtrl, icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, error: _emailError),
                    const SizedBox(height: 14),

                    // Password
                    _KalanField(
                      label: l.fieldPassword, hint: l.fieldPasswordHint,
                      controller: _passCtrl, icon: Icons.lock_outline_rounded,
                      obscure: _obscure, error: _passError,
                      suffix: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: _kTextMuted),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),

                    // Forgot password
                    if (_isLogin) ...[
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerRight,
                        child: GestureDetector(onTap: () {},
                          child: Text(l.forgotPassword, style: const TextStyle(fontSize: 12, color: _kPrimary, fontWeight: FontWeight.w500)))),
                    ],
                    const SizedBox(height: 16),

                    // Privacy checkbox
                    GestureDetector(
                      onTap: () => setState(() => _agreed = !_agreed),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 20, height: 20,
                          decoration: BoxDecoration(
                            color: _agreed ? _kPrimary : Colors.white,
                            border: Border.all(color: _agreed ? _kPrimary : _kBorder, width: 1.5),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: _agreed ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: RichText(text: TextSpan(
                          style: const TextStyle(fontSize: 12, color: _kTextSecondary, height: 1.5),
                          children: [
                            TextSpan(text: l.privacyPolicyAgree),
                            TextSpan(text: l.privacyPolicyLink, style: const TextStyle(color: _kPrimary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
                            TextSpan(text: l.privacyPolicyOf),
                          ],
                        ))),
                      ]),
                    ),
                    const SizedBox(height: 24),

                    // Submit
                    loading
                      ? const Center(child: CircularProgressIndicator(color: _kPrimary))
                      : ElevatedButton(
                          onPressed: () => _submit(l),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kPrimary, foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                          child: Text(_isLogin ? l.btnLogin : l.btnRegister,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        ),
                    const SizedBox(height: 20),

                    // Toggle
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_isLogin ? l.noAccount : l.alreadyAccount,
                        style: const TextStyle(fontSize: 13, color: _kTextSecondary)),
                      GestureDetector(
                        onTap: () => setState(() {
                          _isLogin = !_isLogin;
                          _emailError = null; _passError = null;
                          _nameError  = null; _countryError = null;
                        }),
                        child: Text(_isLogin ? l.navRegister : l.navLogin,
                          style: const TextStyle(fontSize: 13, color: _kPrimary, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ]),
                ),
              ),

              // ── Payment strip ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(children: [
                  Text(l.paymentsAccepted, style: const TextStyle(fontSize: 11, color: _kTextMuted, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                    _payBadge('Wave',            const Color(0xFF0C6EFD)),
                    _payBadge('Orange Money',    const Color(0xFFFF6600)),
                    _payBadge('MTN Money',       const Color(0xFFFFCC00), textColor: const Color(0xFF664E00)),
                    _payBadge('Stripe',          const Color(0xFF635BFF)),
                    _payBadge('PayPal',          const Color(0xFF003087)),
                    _payBadge('Visa/Mastercard', const Color(0xFF1A1A1A)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _payBadge(String name, Color color, {Color? textColor}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      border: Border.all(color: color.withValues(alpha: 0.35)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(name, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor ?? color)),
  );
}

// ── Google button ─────────────────────────────────────────────────────────────
class _GoogleBtn extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onTap;
  const _GoogleBtn({required this.label, required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white, border: Border.all(color: _kBorder),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
        ),
        child: loading
          ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: _kPrimary)))
          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('G', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF4285F4))),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
            ]),
      ),
    );
  }
}

// ── Reusable field ────────────────────────────────────────────────────────────
class _KalanField extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  final IconData icon;
  final bool obscure;
  final String? error;
  final Widget? suffix;
  final TextInputType? keyboardType;
  const _KalanField({required this.label, required this.hint, required this.controller, required this.icon, this.obscure = false, this.error, this.suffix, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    final hasError = error != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
      const SizedBox(height: 6),
      TextField(
        controller: controller, obscureText: obscure, keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: _kTextMuted, fontSize: 13),
          prefixIcon: Icon(icon, size: 18, color: hasError ? _kError : _kTextMuted),
          suffixIcon: suffix,
          filled: true,
          fillColor: hasError ? _kErrorLight : const Color(0xFFF5F5F0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: hasError ? _kError : _kBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: hasError ? _kError : _kBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: hasError ? _kError : _kPrimary, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          errorText: error,
          errorStyle: const TextStyle(fontSize: 11, color: _kError),
        ),
      ),
    ]);
  }
}