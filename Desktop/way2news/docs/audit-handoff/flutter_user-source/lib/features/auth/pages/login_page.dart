import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final email = _emailController.text.trim();
    final notifier = ref.read(authStateProvider.notifier);
    final sent = await notifier.sendOtp(email);

    if (!mounted) return;
    setState(() => _loading = false);

    if (sent) {
      // Pass email via GoRouter state.extra — not visible in URL history
      context.push('/otp', extra: {'email': email});
    } else {
      final error = ref.read(authStateProvider).error;
      AppSnackbar.error(context, error ?? 'Failed to send OTP. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceOf(context),
        foregroundColor: AppColors.onSurfaceOf(context),
        title: const Text('Sign in'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xl),
                // Header illustration
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.newspaper_rounded,
                    size: 40,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Welcome to Way2News',
                  style: AppTextStyles.sectionHeadline.copyWith(
                    color: AppColors.onSurfaceOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Enter your email to receive a one-time code and access personalized news.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!_emailRegex.hasMatch(value.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                  onSubmitted: (_) => _sendOtp(),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton.primary(
                  label: 'Continue',
                  isLoading: _loading,
                  onPressed: _loading ? null : _sendOtp,
                ),
                const SizedBox(height: AppSpacing.base),
                AppButton.text(
                  label: 'Continue as guest',
                  onPressed: _loading ? null : () => context.go('/home'),
                ),
                const SizedBox(height: AppSpacing.xxl),
                // MEDIUM FIX: terms of service / privacy policy text was
                // plain Text — users could read "Terms of Service" but
                // tapping did nothing. Use a RichText with two tappable
                // spans that route into the in-app about/privacy screens.
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurfaceMutedOf(context),
                    ),
                    children: [
                      const TextSpan(text: 'By continuing, you agree to our '),
                      TextSpan(
                        text: 'Terms of Service',
                        style: TextStyle(
                          color: AppColors.brandBlue,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push('/about'),
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          color: AppColors.brandBlue,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => context.push('/privacy'),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
