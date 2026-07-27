import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/notification/mobile_services.dart';
import '../../../core/storage/storage_providers.dart';
import '../widgets/onboarding_step_scaffold.dart';

typedef NotificationPermissionRequester = Future<NotificationPermissionResult>
    Function();

final notificationPermissionRequesterProvider =
    Provider<NotificationPermissionRequester>(
  (ref) => MobileServices.requestNotificationPermissionResult,
);

class NotificationPermissionsPage extends ConsumerStatefulWidget {
  const NotificationPermissionsPage({super.key});

  @override
  ConsumerState<NotificationPermissionsPage> createState() =>
      _NotificationPermissionsPageState();
}

class _NotificationPermissionsPageState
    extends ConsumerState<NotificationPermissionsPage> {
  bool _requestingPermission = false;
  NotificationPermissionResult? _lastResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(preferencesStorageProvider)
            .setOnboardingResumePath('/onboarding/notifications');
      }
    });
  }

  Future<void> _enableNotifications() async {
    final prefs = ref.read(preferencesStorageProvider);
    final alreadyRequested = prefs.getBool(
      PreferencesStorage.notificationPermissionRequestedKey,
    );
    setState(() {
      _requestingPermission = true;
      _lastResult = null;
    });
    await prefs.setBool(
      PreferencesStorage.notificationPermissionRequestedKey,
      true,
    );
    final result = await ref.read(notificationPermissionRequesterProvider)();
    if (!mounted) return;
    final displayResult =
        result == NotificationPermissionResult.denied && alreadyRequested
            ? NotificationPermissionResult.permanentlyDenied
            : result;
    setState(() {
      _requestingPermission = false;
      _lastResult = displayResult;
    });
    if (result == NotificationPermissionResult.allowed) {
      await prefs.setBool(PreferencesStorage.notificationsEnabledKey, true);
      await _finishOnboarding();
    }
  }

  Future<void> _continueWithoutAlerts() async {
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setBool(PreferencesStorage.notificationsEnabledKey, false);
    await _finishOnboarding();
  }

  Future<void> _finishOnboarding() async {
    final prefs = ref.read(preferencesStorageProvider);
    await prefs.setLanguageCode(prefs.languageCode);
    await prefs.setOnboardingComplete(true);
    if (mounted) context.go('/home');
  }

  Future<void> _back() async {
    await ref
        .read(preferencesStorageProvider)
        .setOnboardingResumePath('/interests');
    if (mounted) context.go('/interests');
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStepScaffold(
      currentStep: 4,
      totalSteps: 4,
      onBackPressed: _back,
      title: OnboardingCopy.text(
        context,
        'Breaking news alerts are optional',
        'బ్రేకింగ్ న్యూస్ అలర్ట్స్ ఐచ్ఛికం',
      ),
      subtitle: OnboardingCopy.text(
        context,
        'Enable alerts when you want major local updates on your lock screen. We will ask the system only after you press Enable alerts.',
        'ముఖ్యమైన స్థానిక అప్‌డేట్స్ లాక్ స్క్రీన్‌లో కావాలనుకుంటే అలర్ట్స్ ఆన్ చేయండి. మీరు అలర్ట్స్ ఆన్ చేయి నొక్కిన తర్వాత మాత్రమే సిస్టమ్ అనుమతి అడుగుతాము.',
      ),
      primaryLabel: OnboardingCopy.text(
        context,
        'Enable alerts',
        'అలర్ట్స్ ఆన్ చేయి',
      ),
      isPrimaryLoading: _requestingPermission,
      onPrimaryPressed: _enableNotifications,
      secondaryLabel: OnboardingCopy.text(
        context,
        'Not now',
        'ఇప్పుడు వద్దు',
      ),
      onSecondaryPressed: _continueWithoutAlerts,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _EducationRow(
            icon: Icons.bolt_rounded,
            title: OnboardingCopy.text(
              context,
              'Major local updates',
              'ముఖ్యమైన స్థానిక అప్‌డేట్స్',
            ),
            body: OnboardingCopy.text(
              context,
              'Know quickly when important news breaks in your area.',
              'మీ ప్రాంతంలో ముఖ్యమైన వార్తలు వచ్చినప్పుడు త్వరగా తెలుసుకోండి.',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _EducationRow(
            icon: Icons.schedule_rounded,
            title: OnboardingCopy.text(
              context,
              'You stay in control',
              'నియంత్రణ మీ చేతిలోనే ఉంటుంది',
            ),
            body: OnboardingCopy.text(
              context,
              'You can continue without alerts and change this later in system settings.',
              'అలర్ట్స్ లేకుండా కొనసాగవచ్చు; తర్వాత సిస్టమ్ సెట్టింగ్స్‌లో మార్చవచ్చు.',
            ),
          ),
          if (_lastResult != null &&
              _lastResult != NotificationPermissionResult.allowed) ...[
            const SizedBox(height: AppSpacing.xl),
            _PermissionStatus(result: _lastResult!),
          ],
        ],
      ),
    );
  }
}

class _EducationRow extends StatelessWidget {
  const _EducationRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.brand),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionStatus extends StatelessWidget {
  const _PermissionStatus({required this.result});

  final NotificationPermissionResult result;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final message = switch (result) {
      NotificationPermissionResult.denied => OnboardingCopy.text(
          context,
          'Alerts are off. You can retry, or continue without alerts.',
          'అలర్ట్స్ ఆఫ్‌లో ఉన్నాయి. మళ్ళీ ప్రయత్నించవచ్చు, లేదా అలర్ట్స్ లేకుండా కొనసాగవచ్చు.',
        ),
      NotificationPermissionResult.permanentlyDenied => OnboardingCopy.text(
          context,
          'Alerts are blocked in system settings. Continue now and enable them later from system settings.',
          'సిస్టమ్ సెట్టింగ్స్‌లో అలర్ట్స్ బ్లాక్ అయ్యాయి. ఇప్పుడు కొనసాగి, తర్వాత సిస్టమ్ సెట్టింగ్స్‌లో ఆన్ చేయండి.',
        ),
      NotificationPermissionResult.unavailable => OnboardingCopy.text(
          context,
          'Alerts are unavailable in this build. Continue without alerts.',
          'ఈ బిల్డ్‌లో అలర్ట్స్ అందుబాటులో లేవు. అలర్ట్స్ లేకుండా కొనసాగండి.',
        ),
      NotificationPermissionResult.allowed => '',
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          border: Border.all(color: colors.divider),
          borderRadius: AppRadius.card,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: colors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
