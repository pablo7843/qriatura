import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../styles/styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey      = GlobalKey<FormState>();
  bool _isLoading     = false;
  bool _obscurePass   = true;

  final _supabase = Supabase.instance.client;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLoading = true);
    try {
      await _supabase.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (mounted) context.goNamed('home');
    } on AuthException catch (e) {
      if (mounted) _showSnackBar('${l10n.unexpectedError}: ${e.message}', isError: true);
    } catch (_) {
      if (mounted) _showSnackBar(AppLocalizations.of(context)!.unexpectedError, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword(String email, BuildContext dialogCtx) async {
    final l10n = AppLocalizations.of(context)!;
    if (email.isEmpty || !email.contains('@')) {
      _showSnackBar(l10n.validEmailRequired, isError: true);
      return;
    }
    Navigator.of(dialogCtx).pop();
    setState(() => _isLoading = true);
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      if (mounted) _showSnackBar(l10n.recoveryLinkSent(email), isError: false);
    } on AuthException catch (e) {
      if (mounted) _showSnackBar(l10n.errorSendingLink(e.message), isError: true);
    } catch (_) {
      if (mounted) _showSnackBar(AppLocalizations.of(context)!.resetUnexpectedError, isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showForgotPasswordDialog() {
    final emailCtrl  = TextEditingController();
    final forgotKey  = GlobalKey<FormState>();
    final l10n       = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Styles.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_reset_rounded,
                  color: Styles.primaryColor, size: 22),
            ),
            const SizedBox(width: 12),
            Text(l10n.resetPasswordTitle,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Form(
          key: forgotKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.resetPasswordInstructions,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4)),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: Styles.fieldDecoration(
                    context, l10n.emailLabel, Icons.email_rounded),
                validator: (v) => (v == null || v.isEmpty || !v.contains('@'))
                    ? l10n.validEmailError
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            onPressed: () {
              if (forgotKey.currentState!.validate()) {
                _resetPassword(emailCtrl.text.trim(), dialogCtx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Styles.primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(l10n.sendLinkButton),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Styles.dangerColor : Styles.safeColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n   = AppLocalizations.of(context)!;
    final size   = MediaQuery.of(context).size;

    return Scaffold(
      body: Column(
        children: [
          // ── Hero section ──────────────────────────────────────────────────
          SizedBox(
            height: size.height * 0.36,
            child: Stack(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF3D5AFE), Color(0xFF1A237E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: const Alignment(0, 0.2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.3), width: 1.5),
                          ),
                          child: const Icon(Icons.shield_rounded,
                              size: 46, color: Colors.white),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'QR Shield',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tu escudo de seguridad digital',
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.75)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Form section ──────────────────────────────────────────────────
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.welcomeBack, style: Styles.title),
                      const SizedBox(height: 6),
                      Text(
                        'Introduce tus credenciales para continuar',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 13),
                      ),
                      const SizedBox(height: 28),

                      // Email
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: Styles.fieldDecoration(
                            context, l10n.emailLabel, Icons.email_rounded),
                        validator: (v) =>
                            (v == null || v.isEmpty || !v.contains('@'))
                                ? l10n.validEmailError
                                : null,
                      ),
                      const SizedBox(height: 14),

                      // Password
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePass,
                        decoration: Styles.fieldDecoration(
                          context,
                          l10n.passwordLabel,
                          Icons.lock_rounded,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePass
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: Colors.grey,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscurePass = !_obscurePass),
                          ),
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty || v.length < 6)
                                ? l10n.passwordLengthError
                                : null,
                      ),
                      const SizedBox(height: 4),

                      // Forgot password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showForgotPasswordDialog,
                          style: TextButton.styleFrom(
                              foregroundColor: Styles.primaryColor,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          child: Text(l10n.forgotPasswordPrompt,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Login button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _signIn,
                          style: Styles.elevatedButton(Styles.primaryColor),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5),
                                )
                              : Text(l10n.loginButton),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Register link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('¿No tienes cuenta? ',
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 13)),
                          TextButton(
                            onPressed: () => context.goNamed('register'),
                            style: TextButton.styleFrom(
                                foregroundColor: Styles.primaryColor,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap),
                            child: const Text('Regístrate',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
