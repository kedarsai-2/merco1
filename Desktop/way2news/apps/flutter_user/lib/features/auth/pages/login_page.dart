import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _identifierController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _serverError;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pending = ref.read(preferencesStorageProvider).pendingOtpEmail;
      if (mounted && pending != null && pending.isNotEmpty) {
        _identifierController.text = pending;
      }
    });
  }

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (_loading) return;
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    final email = _identifierController.text.trim();
    setState(() => _loading = true);
    final sent = await ref.read(authStateProvider.notifier).sendOtp(email);
    if (!mounted) return;
    setState(() => _loading = false);

    if (sent) {
      context.push('/otp', extra: {'email': email});
    } else {
      setState(() {
        _serverError =
            'We could not send a sign-in code. Check the email and try again.';
      });
    }
  }

  String? _validateIdentifier(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return 'Email is required';
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10 && !_emailRegex.hasMatch(raw)) {
      return 'Phone sign-in is not available in this build. Use your account email.';
    }
    if (!_emailRegex.hasMatch(raw)) return 'Enter a valid email address';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Icon(
                    Icons.verified_user_outlined,
                    size: 48,
                    color: AppColors.brand,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.loginSignInSafely,
                    style: AppTextStyles.sectionHeadline.copyWith(
                      color: AppColors.onSurfaceOf(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'We ask for your account email to send a one-time code. It helps protect saved stories, alerts, and preferences on your account.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceSecondaryOf(context),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  const _ContractNotice(),
                  const SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    controller: _identifierController,
                    label: l10n.loginEmailLabel,
                    hint: l10n.loginEmailHint,
                    semanticLabel: l10n.loginAccountEmailSemantics,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.email_outlined,
                    autocorrect: false,
                    autofillHints: const [
                      AutofillHints.email,
                      AutofillHints.username,
                    ],
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    validator: _validateIdentifier,
                    onChanged: (_) {
                      if (_serverError != null) {
                        setState(() => _serverError = null);
                      }
                    },
                    onSubmitted: (_) => _sendOtp(),
                    helperText:
                        'Use the email tied to your Way2News account. Phone OTP needs a separate approved backend contract.',
                  ),
                  if (_serverError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _InlineError(message: _serverError!),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  AppButton.primary(
                    label: l10n.loginSendCode,
                    icon: Icons.lock_clock_outlined,
                    isLoading: _loading,
                    onPressed: _loading ? null : _sendOtp,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.text(
                    label: l10n.loginContinueGuest,
                    onPressed: _loading ? null : () => context.go('/home'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _ConsentText(
                    onPrivacy: () => context.push('/privacy'),
                    onAbout: () => context.push('/about'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContractNotice extends StatelessWidget {
  const _ContractNotice();

  @override
  Widget build(BuildContext context) {
    return AppBanner(
      message:
          'This build supports email OTP. Phone-number OTP is not enabled until the authentication API contract is approved.',
      semanticLabel:
          'Email OTP is supported. Phone-number OTP is not enabled in this build.',
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ConsentText extends StatelessWidget {
  const _ConsentText({required this.onPrivacy, required this.onAbout});

  final VoidCallback onPrivacy;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: AppTextStyles.caption.copyWith(
          color: AppColors.onSurfaceMutedOf(context),
          height: 1.4,
        ),
        children: [
          const TextSpan(
            text:
                'By continuing, you agree to receive a one-time sign-in code. See ',
          ),
          TextSpan(
            text: 'privacy controls',
            style: TextStyle(
              color: AppColors.brandBlue,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w700,
            ),
            recognizer: TapGestureRecognizer()..onTap = onPrivacy,
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'app information',
            style: TextStyle(
              color: AppColors.brandBlue,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w700,
            ),
            recognizer: TapGestureRecognizer()..onTap = onAbout,
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
