import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/validators.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/training_provider.dart';
import 'apple_sign_in_flow.dart';
import 'google_sign_in_flow.dart';
import 'guest_posts_claim_flow.dart';
import 'widgets/apple_sign_in_button.dart';
import 'widgets/google_sign_in_button.dart';
import 'widgets/auth_terms_consent_text.dart';
import '../shared/widgets/gradient_scaffold.dart';
import '../shared/widgets/position_icon.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool? _usernameAvailable;
  Timer? _debounce;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _checkUsername(String value) {
    _debounce?.cancel();
    final l10n = context.l10n;
    if (Validators.username(value, l10n) != null) {
      setState(() => _usernameAvailable = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final available = await ref
          .read(authServiceProvider)
          .isUsernameAvailable(value.toLowerCase());
      if (mounted) {
        setState(() => _usernameAvailable = available);
      }
    });
  }

  Future<void> _navigateAfterRegistration() async {
    ref.invalidate(authStateProvider);
    ref.invalidate(currentUserProvider);

    await runGuestPostsClaimFlowIfNeeded(
      ref: ref,
      context: context,
      navigateHome: false,
      navigateTo: '/profile',
    );

    if (!mounted) return;
    await context.push('/edit-profile?setup=1');
  }

  Future<void> _register() async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    if (_usernameAvailable == false) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = ref.read(authServiceProvider);
      final firestore = ref.read(firestoreServiceProvider);
      final username = _usernameController.text.trim().toLowerCase();
      final position = ref.read(positionProvider);
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (auth.isAnonymousGuest) {
        final profile = await auth.upgradeGuestWithEmailPassword(
          email: email,
          password: password,
        );
        await firestore.mergeUserFields(profile.uid, {
          'username': username,
          'displayName': _displayNameController.text.trim(),
          'email': email,
          'isGuest': false,
          'position': position,
        });
      } else {
        final credential = await auth.registerWithEmail(email, password);

        final user = UserModel(
          uid: credential.user!.uid,
          email: email,
          username: username,
          displayName: _displayNameController.text.trim(),
          position: position,
          rank: l10n.rankBeginner,
          rankPoints: 0,
          createdAt: DateTime.now(),
        );

        await firestore.createUser(user);
      }

      await ref.read(onboardingCompleteProvider.notifier).complete();

      if (mounted) {
        await _navigateAfterRegistration();
      }
    } catch (e) {
      setState(() => _errorMessage = l10n.registerFailed(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _registerWithGoogle() {
    return runGoogleSignInFlow(
      ref: ref,
      context: context,
      setLoading: (v) => setState(() => _isLoading = v),
      setError: (msg) => setState(() => _errorMessage = msg),
    );
  }

  Future<void> _registerWithApple() {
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
    final position = ref.watch(positionProvider);

    return GradientScaffold(
      appBar: AppBar(title: Text(l10n.registerTitle)),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardElevated.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.surfaceBorder.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PositionIcon(
                        positionKey: position,
                        size: 20,
                        plain: true,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.positionLabel(position),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                decoration: AppDecorations.glassCard(radius: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.email,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      validator: (v) => Validators.email(v, l10n),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.username,
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                        suffixIcon: _usernameAvailable == null
                            ? null
                            : Icon(
                                _usernameAvailable!
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: _usernameAvailable!
                                    ? AppColors.neonGreen
                                    : AppColors.errorRed,
                              ),
                      ),
                      onChanged: _checkUsername,
                      validator: (v) => Validators.username(v, l10n),
                    ),
                    if (_usernameAvailable != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Text(
                          _usernameAvailable!
                              ? l10n.usernameAvailable
                              : l10n.usernameReserved,
                          style: TextStyle(
                            color: _usernameAvailable!
                                ? AppColors.neonGreen
                                : AppColors.errorRed,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _displayNameController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.displayName,
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (v) => Validators.displayName(v, l10n),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.password,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                      validator: (v) => Validators.password(v, l10n),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.confirmPassword,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                        ),
                      ),
                      validator: (v) => Validators.confirmPassword(
                        v,
                        _passwordController.text,
                        l10n,
                      ),
                    ),
                  ],
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.errorRed.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.errorRed,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.errorRed),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const AuthTermsConsentText(),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          l10n.createAccountButton,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => context.push('/login'),
                child: Text(l10n.haveAccountLogin),
              ),
              const SizedBox(height: 12),
              const AuthDivider(),
              const SizedBox(height: 16),
              if (AppleSignInButton.isSupported) ...[
                AppleSignInButton(
                  isLoading: _isLoading,
                  onPressed: _registerWithApple,
                ),
                const SizedBox(height: 12),
              ],
              GoogleSignInButton(
                isLoading: _isLoading,
                onPressed: _registerWithGoogle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
