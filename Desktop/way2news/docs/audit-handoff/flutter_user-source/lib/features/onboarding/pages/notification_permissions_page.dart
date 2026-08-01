import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/notification/mobile_services.dart';
import '../../../core/storage/storage_providers.dart';

class NotificationPermissionsPage extends ConsumerStatefulWidget {
  const NotificationPermissionsPage({super.key});

  @override
  ConsumerState<NotificationPermissionsPage> createState() =>
      _NotificationPermissionsPageState();
}

class _NotificationPermissionsPageState
    extends ConsumerState<NotificationPermissionsPage> {
  bool _requestingPermission = false;

  Future<void> _enableNotifications() async {
    setState(() => _requestingPermission = true);
    final enabled = await MobileServices.requestNotificationPermission();
    if (!mounted) return;
    setState(() => _requestingPermission = false);
    if (!enabled) {
      AppSnackbar.error(
        context,
        'Notifications were not enabled. You can continue without them.',
      );
      return;
    }
    await _continue();
  }

  Future<void> _continue() async {
    final prefs = ref.read(preferencesStorageProvider);
    await ref.read(authStateProvider.notifier).completeOnboarding(
          languageCode: prefs.languageCode,
        );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Get breaking news alerts')),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: ListView(
          children: [
            const Icon(
              Icons.notifications_outlined,
              size: 80,
              color: AppColors.brand,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Stay updated with the latest breaking news',
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceOf(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Get instant notifications for breaking news, important updates, and stories that matter to you.',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Card(
              child: Padding(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.announcement_outlined,
                          color: AppColors.brand,
                          size: 24,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Breaking News',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Get notified immediately when major news breaks in your area',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          color: AppColors.brand,
                          size: 24,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Personalized Updates',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Receive recommendations based on your interests',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'This is optional. Choose Enable notifications to open the system permission prompt, or continue without alerts.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton.primary(
              label: 'Enable notifications',
              isLoading: _requestingPermission,
              onPressed: _requestingPermission ? null : _enableNotifications,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton.text(
              label: 'Not now',
              onPressed: _requestingPermission ? null : _continue,
            ),
          ],
        ),
      ),
    );
  }
}
