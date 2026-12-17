import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/validators.dart';
import '../../core/constants/admin_config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/admin_session_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_api_service.dart';
import 'apple_sign_in_flow.dart';
import 'google_sign_in_flow.dart';
import 'guest_posts_claim_flow.dart';
import 'widgets/apple_sign_in_button.dart';
import 'widgets/google_sign_in_button.dart';
import 'widgets/auth_terms_consent_text.dart';
import '../shared/widgets/gradient_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _inputController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _inputController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final username = _inputController.text.trim();
    final password = _passwordController.text;
    final isAdminUsername =
        username.toLowerCase() == AdminConfig.username.toLowerCase();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (isAdminUsername) {
      try {
        await ref.read(adminSessionProvider.notifier).login(username, password);
        if (mounted) context.go('/admin');
        return;
      } on AdminApiException {
        if (mounted) {
          setState(() => _errorMessage = context.l10n.invalidCredentials);
        }
      } on FirebaseAuthException {
        if (mounted) {
          setState(
            () => _errorMessage = context.l10n.adminFirebaseSetupRequired,
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
      return;
    }

    try {
      await ref.read(authServiceProvider).loginWithEmailOrUsername(
            username,
            password,
          );
      if (mounted) {
        final returnTo = GoRouterState.of(context).uri.queryParameters['return'];
        final next = (returnTo != null &&
                returnTo.startsWith('/') &&
                !returnTo.startsWith('//'))
            ? returnTo
            : '/home';
        await runGuestPostsClaimFlowIfNeeded(
          ref: ref,
          context: context,
          navigateTo: next,
        );
      }
    } on FirebaseAuthException catch (e) {
      final l10n = context.l10n;
      setState(() {
        _errorMessage = switch (e.code) {
          'wrong-password' => l10n.wrongPassword,
          'account-suspended' => l10n.accountSuspended,
          _ => e.message ?? l10n.invalidCredentials,
        };
      });
    } catch (e) {
      setState(() => _errorMessage = context.l10n.invalidCredentials);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() {
    return runGoogleSignInFlow(
      ref: ref,
      context: context,
      setLoading: (v) => setState(() => _isLoading = v),
      setError: (msg) => setState(() => _errorMessage = msg),
    );
  }

  Future<void> _loginWithApple() {
    return runAppleSignInFlow(
      ref: ref,
      context: context,
      setLoading: (v) => setState(() => _isLoading = v),
      setError: (msg) => setState(() => _errorMessage = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GradientScaffold(
      appBar: AppBar(title: Text(l10n.loginTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppDecorations.glassCard(),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AppDecorations.heroGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.login_rounded,
                        size: 36,
                        color: AppColors.textWhite,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.loginWelcome,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.loginSubtitle,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _inputController,
                decoration: InputDecoration(
                  labelText: l10n.emailOrUsername,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (v) =>
                    Validators.required(v, l10n.fieldRequired, l10n),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: l10n.password,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) => Validators.password(v, l10n),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.errorRed.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: AppColors.errorRed),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const AuthTermsConsentText(),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.loginButton),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.push('/register'),
                child: Text(l10n.noAccountRegister),
              ),
              const SizedBox(height: 12),
              const AuthDivider(),
              const SizedBox(height: 16),
              if (AppleSignInButton.isSupported) ...[
                AppleSignInButton(
                  isLoading: _isLoading,
                  onPressed: _loginWithApple,
                ),
                const SizedBox(height: 12),
              ],
              GoogleSignInButton(
                isLoading: _isLoading,
                onPressed: _loginWithGoogle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
