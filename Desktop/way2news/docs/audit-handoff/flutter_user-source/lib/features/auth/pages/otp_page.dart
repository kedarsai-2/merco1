import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.email});

  final String email;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  final _otpController = TextEditingController();
  bool _loading = false;
  bool _resending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      // B3: every async callback below guards on `mounted` before
      // touching the BuildContext. We also early-return here when
      // the widget is already disposed (defense in depth).
      if (!mounted) return;
      AppSnackbar.error(context, 'Enter the 6-digit code');
      return;
    }
    setState(() => _loading = true);
    final ok = await ref
        .read(authStateProvider.notifier)
        .verifyOtp(widget.email, otp);
    if (!mounted) return;
    setState(() => _loading = false);
    // B3: drive navigation off the API result (already do), no dummy
    // 3s delay. Re-check `mounted` before navigating to avoid pushing
    // onto a disposed GoRouter.
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    } else {
      final error = ref.read(authStateProvider).error;
      AppSnackbar.error(context, error ?? 'Invalid code');
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    final sent =
        await ref.read(authStateProvider.notifier).sendOtp(widget.email);
    if (!mounted) return;
    setState(() => _resending = false);
    if (sent) {
      AppSnackbar.success(context, 'New code sent');
    } else {
      final error = ref.read(authStateProvider).error;
      AppSnackbar.error(
        context,
        error ?? "Couldn't send a new code. Check your email and try again.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final masked = ref.watch(authStateProvider).maskedEmail ?? widget.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Verify code')),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter the code sent to',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                masked,
                style: AppTextStyles.feedHeadline.copyWith(
                  color: AppColors.onSurfaceOf(context),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppTextField.otp(
                controller: _otpController,
                label: 'One-time code',
                hint: '000000',
                onSubmitted: (_) => _verify(),
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                label: 'Verify',
                isLoading: _loading,
                onPressed: _loading ? null : _verify,
              ),
              const SizedBox(height: AppSpacing.base),
              AppButton.text(
                label: _resending ? 'Sending…' : 'Resend code',
                onPressed: _resending ? null : _resend,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
