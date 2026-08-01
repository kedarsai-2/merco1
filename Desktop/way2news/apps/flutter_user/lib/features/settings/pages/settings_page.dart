import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/features/auth/presentation/providers/personalization_sync_service.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/profile/language_selector.dart';

// ── Toggle notifier (kept as ChangeNotifier for compatibility) ───────────────

class _SettingsToggleNotifier extends ChangeNotifier {
  _SettingsToggleNotifier(this._prefs);

  final PreferencesStorage _prefs;

  bool get notificationsEnabled => _prefs.getBool('notifications_enabled');
  bool get videoAutoplay => _prefs.getBool('video_autoplay');
  bool get locationSharing => _prefs.getBool('location_sharing');
  bool get parentalControl => _prefs.getBool('parental_control');

  void setNotifications(bool v) {
    _prefs.setBool('notifications_enabled', v);
    notifyListeners();
  }

  void setVideoAutoplay(bool v) {
    _prefs.setBool('video_autoplay', v);
    notifyListeners();
  }

  void setLocationSharing(bool v) {
    _prefs.setBool('location_sharing', v);
    notifyListeners();
  }

  void setParentalControl(bool v) {
    _prefs.setBool('parental_control', v);
    notifyListeners();
  }
}

final _settingsToggleProvider =
    ChangeNotifierProvider<_SettingsToggleNotifier>((ref) {
  final prefs = ref.watch(preferencesStorageProvider);
  return _SettingsToggleNotifier(prefs);
});

// ── SettingsPage ─────────────────────────────────────────────────────────────

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toggles = ref.watch(_settingsToggleProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceOf(context),
        foregroundColor: AppColors.onSurfaceOf(context),
        surfaceTintColor: AppColors.brandBlue.withValues(alpha: 0.1),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        title: Text(
          AppLocalizations.of(context)!.settings,
          style: AppTextStyles.sectionHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.base),
            child: Center(
              child: FutureBuilder<String>(
                future: _getAppVersion(),
                builder: (context, snap) {
                  return Text(
                    snap.hasData ? 'v${snap.data}' : '',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurfaceMutedOf(context),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.base),
        children: [
          // ── Info banner ────────────────────────────────────────────────
          _InfoBanner(message: _infoBannerMessage(context)),
          const SizedBox(height: AppSpacing.xl),

          // ── 4-toggles row ─────────────────────────────────────────────
          _NotificationTogglesRow(toggles: toggles),
          const SizedBox(height: AppSpacing.xl),

          // ── Parental Control ───────────────────────────────────────────
          _ParentalControlCard(toggles: toggles),
          const SizedBox(height: AppSpacing.lg),

          // ── Action buttons: Bookmarks + Clear Cache ────────────────────
          _ActionButtonsRow(
            onClearCache: () => _showClearCacheDialog(context, ref),
          ),
          const SizedBox(height: AppSpacing.xl),

          // ── Contact / Legal ────────────────────────────────────────────
          _ContactSection(),
        ],
      ),
    );
  }

  String _infoBannerMessage(BuildContext context) =>
      AppLocalizations.of(context)!.settingsNotificationInfo;

  Future<String> _getAppVersion() async {
    // Dynamic version — replace with package_info_plus if available:
    // final info = await PackageInfo.fromPlatform();
    // return info.version;
    return '1.0.0';
  }

  void _showClearCacheDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) {
        final dl = AppLocalizations.of(ctx)!;
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
          title: Text(
            dl.settingsClearCacheDialogTitle,
            style: AppTextStyles.titleLarge.copyWith(
              color: isDark ? AppColors.onSurfaceDark : AppColors.onSurface,
            ),
          ),
          content: Text(
            dl.settingsClearCacheDialogMessage,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.onSurfaceDarkSecondary
                  : AppColors.onSurfaceSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                dl.cancel,
                style: TextStyle(
                  color: isDark
                      ? AppColors.onSurfaceDarkSecondary
                      : AppColors.onSurfaceSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _clearCacheData(ref);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.settingsClearDataSuccess),
                      backgroundColor: isDark
                          ? AppColors.surfaceDarkPressed
                          : AppColors.onSurface,
                    ),
                  );
                }
              },
              child: Text(
                dl.settingsClearCacheAction,
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearCacheData(WidgetRef ref) async {
    final prefs = ref.read(preferencesStorageProvider);
    // Clear only cache-related keys, preserving auth and onboarding state
    await prefs.remove(AppConstants.lastSyncKey);
  }
}

// ── _InfoBanner ───────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.warning.withValues(alpha: 0.15)
        : AppColors.warningLight;
    final borderColor = isDark
        ? AppColors.warning.withValues(alpha: 0.3)
        : AppColors.warning.withValues(alpha: 0.4);
    final textColor = isDark ? AppColors.warning : AppColors.warningDark;
    final iconColor = isDark ? AppColors.warning : AppColors.warningDark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.card,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: iconColor, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

// ── _NotificationTogglesRow ───────────────────────────────────────────────────

class _NotificationTogglesRow extends ConsumerWidget {
  const _NotificationTogglesRow({required this.toggles});

  final _SettingsToggleNotifier toggles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final nightMode = themeMode == ThemeMode.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ToggleTile(
          icon: Icons.notifications_none_rounded,
          label: AppLocalizations.of(context)!.settingsSectionNotifications,
          value: toggles.notificationsEnabled,
          onChanged: toggles.setNotifications,
        ),
        const SizedBox(width: AppSpacing.sm),
        _ToggleTile(
          icon: Icons.play_circle_outline_rounded,
          label: AppLocalizations.of(context)!.settingsAutoplayTile,
          value: toggles.videoAutoplay,
          onChanged: toggles.setVideoAutoplay,
        ),
        const SizedBox(width: AppSpacing.sm),
        _ToggleTile(
          icon: Icons.dark_mode_outlined,
          label: AppLocalizations.of(context)!.settingsThemeDark,
          value: nightMode,
          onChanged: (v) {
            ref.read(themeModeProvider.notifier).setMode(
                  v ? ThemeMode.dark : ThemeMode.system,
                );
          },
        ),
        const SizedBox(width: AppSpacing.sm),
        _ToggleTile(
          icon: Icons.location_on_outlined,
          label: AppLocalizations.of(context)!.selectDistrict,
          value: toggles.locationSharing,
          onChanged: toggles.setLocationSharing,
        ),
      ],
    );
  }
}

// ── _ToggleTile ──────────────────────────────────────────────────────────────

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised;
    final onSurface = isDark ? AppColors.onSurfaceDark : AppColors.onSurface;
    final textColor = isDark
        ? AppColors.onSurfaceDarkSecondary
        : AppColors.onSurfaceSecondary;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: AppColors.dividerOf(context),
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: onSurface, size: 22),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(
                color: textColor,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeTrackColor: AppColors.brandBlue,
              activeThumbColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

// ── _ParentalControlCard ─────────────────────────────────────────────────────

class _ParentalControlCard extends StatelessWidget {
  const _ParentalControlCard({required this.toggles});

  final _SettingsToggleNotifier toggles;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised;
    final onSurface = isDark ? AppColors.onSurfaceDark : AppColors.onSurface;
    final muted =
        isDark ? AppColors.onSurfaceDarkMuted : AppColors.onSurfaceMuted;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: AppColors.dividerOf(context),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color:
                  AppColors.onSurfaceMutedOf(context).withValues(alpha: 0.12),
              borderRadius: AppRadius.button,
            ),
            child: Icon(
              Icons.child_care_rounded,
              color: onSurface,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.settingsParentalControlTile,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppLocalizations.of(context)!.settingsParentalControlDesc,
                  style: AppTextStyles.caption.copyWith(
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: toggles.parentalControl,
            onChanged: toggles.setParentalControl,
            activeTrackColor: AppColors.brandBlue,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

// ── _ActionButtonsRow ────────────────────────────────────────────────────────

class _ActionButtonsRow extends StatelessWidget {
  const _ActionButtonsRow({required this.onClearCache});

  final VoidCallback onClearCache;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.bookmark_border_rounded,
            label: AppLocalizations.of(context)!.bookmarks,
            onTap: () => context.push('/bookmarks'),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionButton(
            icon: Icons.cleaning_services_rounded,
            label: AppLocalizations.of(context)!.settingsTileClearData,
            onTap: onClearCache,
          ),
        ),
      ],
    );
  }
}

// ── _ActionButton ─────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised;
    final onSurface = isDark ? AppColors.onSurfaceDark : AppColors.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.button,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.base,
          horizontal: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: AppRadius.button,
          border: Border.all(
            color: AppColors.dividerOf(context),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: onSurface, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.label.copyWith(
                  color: onSurface,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── _ContactSection ──────────────────────────────────────────────────────────

class _ContactSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised;
    final muted =
        isDark ? AppColors.onSurfaceDarkMuted : AppColors.onSurfaceMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xxs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            'LEGAL & ABOUT',
            style: AppTextStyles.overline.copyWith(
              color: muted,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: AppColors.dividerOf(context),
              width: 0.5,
            ),
          ),
          child: Column(
            children: [
              _ProfileTile(
                title: AppLocalizations.of(context)!.aboutTitle,
                subtitle: 'Learn more about Way2News',
                leading: const Icon(Icons.info_outline_rounded),
                onTap: () => context.push('/about'),
              ),
              Divider(height: 1, color: AppColors.dividerOf(context)),
              _ProfileTile(
                title: AppLocalizations.of(context)!.settingsTileContactSupport,
                subtitle: 'support@way2news.com',
                leading: const Icon(Icons.email_outlined),
                onTap: () => _openEmail(context),
              ),
              Divider(height: 1, color: AppColors.dividerOf(context)),
              _ProfileTile(
                title:
                    AppLocalizations.of(context)!.settingsTilePrivacyControls,
                subtitle: AppLocalizations.of(context)!.privacyDataWeCollect,
                leading: const Icon(Icons.privacy_tip_outlined),
                onTap: () => context.push('/privacy'),
              ),
              Divider(height: 1, color: AppColors.dividerOf(context)),
              _ProfileTile(
                title: AppLocalizations.of(context)!.settingsTermsAndConditions,
                subtitle: AppLocalizations.of(context)!.settingsTileClearData,
                leading: const Icon(Icons.description_outlined),
                onTap: () => _showComingSoon(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openEmail(BuildContext context) async {
    final uri = Uri(scheme: 'mailto', path: 'support@way2news.com');
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email: support@way2news.com')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email: support@way2news.com')),
        );
      }
    }
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(AppLocalizations.of(context)!.settingsTileAboutSubtitle)),
    );
  }
}

// ── _ProfileTile ──────────────────────────────────────────────────────────────

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = isDark ? AppColors.onSurfaceDark : AppColors.onSurface;
    final muted =
        isDark ? AppColors.onSurfaceDarkMuted : AppColors.onSurfaceMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            IconTheme(
              data: IconThemeData(
                color: isDark
                    ? AppColors.onSurfaceDarkSecondary
                    : AppColors.onSurfaceSecondary,
              ),
              child: leading,
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: muted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ── AppearancePage ─────────────────────────────────────────────────────────────

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceOf(context),
        foregroundColor: AppColors.onSurfaceOf(context),
        surfaceTintColor: AppColors.brandBlue.withValues(alpha: 0.1),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        title: Text(
          AppLocalizations.of(context)!.settingsAppearanceTitle,
          style: AppTextStyles.sectionHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.settingsAppearanceDescription,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label:
                      Text(AppLocalizations.of(context)!.settingsThemeSystem),
                  icon: const Icon(Icons.brightness_auto_rounded),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(AppLocalizations.of(context)!.settingsThemeLight),
                  icon: const Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(AppLocalizations.of(context)!.settingsThemeDark),
                  icon: const Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (values) {
                ref.read(themeModeProvider.notifier).setMode(values.first);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── LanguageSettingsPage ──────────────────────────────────────────────────────

class LanguageSettingsPage extends ConsumerWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageCode = ref.watch(preferencesStorageProvider).languageCode;

    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceOf(context),
        foregroundColor: AppColors.onSurfaceOf(context),
        surfaceTintColor: AppColors.brandBlue.withValues(alpha: 0.1),
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        title: Text(
          AppLocalizations.of(context)!.settingsLanguagePageTitle,
          style: AppTextStyles.sectionHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: AppSpacing.pagePadding,
        child: LanguageSelector(
          selectedCode: languageCode,
          onSelected: (code) async {
            await ref.read(preferencesStorageProvider).setLanguageCode(code);
            if (ref.read(authStateProvider).isAuthenticated) {
              unawaited(
                ref
                    .read(personalizationSyncServiceProvider)
                    .pushLocalToServer(),
              );
            }
            if (context.mounted) {
              AppSnackbar.success(context,
                  AppLocalizations.of(context)!.settingsLanguageUpdated);
              context.pop();
            }
          },
        ),
      ),
    );
  }
}
