import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.email});

  final String email;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  static const _otpLength = 6;
  static const _resendSeconds = 30;
  static const _expirySeconds = 300;

  final _otpController = TextEditingController();
  Timer? _timer;
  bool _verifying = false;
  bool _resending = false;
  int _resendRemaining = _resendSeconds;
  int _expiryRemaining = _expirySeconds;
  int _attempts = 0;
  String? _validationError;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      if (_resendRemaining > 0) _resendRemaining--;
      if (_expiryRemaining > 0) _expiryRemaining--;
    });
  }

  Future<void> _verify() async {
    if (_verifying || _resending) return;
    setState(() {
      _validationError = null;
      _serverError = null;
    });
    final otp = _otpController.text.trim();
    if (_expiryRemaining == 0) {
      setState(() {
        _validationError = 'This code expired. Request a new code to continue.';
      });
      return;
    }
    if (otp.length != _otpLength) {
      setState(() => _validationError = 'Enter the 6-digit code');
      return;
    }

    setState(() {
      _verifying = true;
      _attempts++;
    });
    final ok =
        await ref.read(authStateProvider.notifier).verifyOtp(widget.email, otp);
    if (!mounted) return;
    setState(() => _verifying = false);

    if (ok) {
      TextInput.finishAutofillContext();
      // Return to wherever the user was headed before signing in, if set.
      final prefs = ref.read(sharedPreferencesProvider);
      final pending = prefs.getString('auth_redirect_after');
      if (pending != null && pending.isNotEmpty) {
        await prefs.remove('auth_redirect_after');
        if (!mounted) return;
        context.go(pending);
      } else {
        context.go('/home');
      }
    } else {
      setState(() {
        _serverError =
            'That code did not work. Check the latest code and try again.';
      });
    }
  }

  Future<void> _resend() async {
    if (_resending || _verifying || _resendRemaining > 0) return;
    setState(() {
      _resending = true;
      _validationError = null;
      _serverError = null;
    });
    final sent =
        await ref.read(authStateProvider.notifier).sendOtp(widget.email);
    if (!mounted) return;
    setState(() {
      _resending = false;
      if (sent) {
        _otpController.clear();
        _resendRemaining = _resendSeconds;
        _expiryRemaining = _expirySeconds;
        _attempts = 0;
      } else {
        _serverError =
            'We could not resend the code. Keep this email and try again.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final masked = ref.watch(authStateProvider).maskedEmail ?? widget.email;
    final expired = _expiryRemaining == 0;

    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpVerifyCode)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Enter the 6-digit code',
                  style: AppTextStyles.sectionHeadline.copyWith(
                    color: AppColors.onSurfaceOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Sent to $masked',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                _StatusPanel(
                  attempts: _attempts,
                  resendRemaining: _resendRemaining,
                  expiryRemaining: _expiryRemaining,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField.otp(
                  controller: _otpController,
                  label: 'One-time code',
                  hint: '6 digits',
                  errorText: _validationError,
                  onSubmitted: (_) => _verify(),
                  autofocus: true,
                ),
                if (_serverError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _InlineError(message: _serverError!),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppButton.primary(
                  label: expired ? 'Request a new code' : 'Verify',
                  icon:
                      expired ? Icons.refresh_rounded : Icons.verified_outlined,
                  isLoading: _verifying,
                  onPressed: _verifying
                      ? null
                      : expired
                          ? (_resendRemaining == 0 ? _resend : null)
                          : _verify,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton.text(
                  label: _resending
                      ? 'Sending...'
                      : _resendRemaining > 0
                          ? 'Resend in ${_resendRemaining}s'
                          : 'Resend code',
                  onPressed: _resending || _verifying || _resendRemaining > 0
                      ? null
                      : _resend,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton.text(
                  label: l10n.otpUseDifferentEmail,
                  onPressed: _verifying || _resending
                      ? null
                      : () => context.go('/login'),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'If the code is not in your inbox, check spam or request a new code after the countdown. We never ask for your password here.',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurfaceMutedOf(context),
                    height: 1.45,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.attempts,
    required this.resendRemaining,
    required this.expiryRemaining,
  });

  final int attempts;
  final int resendRemaining;
  final int expiryRemaining;

  @override
  Widget build(BuildContext context) {
    final expiry = expiryRemaining == 0
        ? 'Code expired'
        : 'Expires in ${_formatDuration(expiryRemaining)}';
    final resend = resendRemaining > 0
        ? 'Resend available in ${resendRemaining}s'
        : 'Resend available now';
    final attempt = attempts == 0
        ? 'No attempts yet'
        : '$attempts ${attempts == 1 ? 'attempt' : 'attempts'} used';

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaisedOf(context),
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.dividerOf(context)),
        ),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Wrap(
            spacing: AppSpacing.base,
            runSpacing: AppSpacing.sm,
            children: [
              _StatusChip(icon: Icons.schedule_rounded, label: expiry),
              _StatusChip(icon: Icons.refresh_rounded, label: resend),
              _StatusChip(icon: Icons.touch_app_outlined, label: attempt),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.onSurfaceMutedOf(context)),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onSurfaceSecondaryOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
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

String _formatDuration(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
