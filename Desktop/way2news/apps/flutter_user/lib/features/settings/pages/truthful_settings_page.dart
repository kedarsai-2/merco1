import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/features/auth/presentation/providers/personalization_sync_service.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';

class ProductionSettingsPage extends ConsumerWidget {
  const ProductionSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(preferencesStorageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final auth = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          _SettingsSection(
            title: l10n.settingsSectionProfile,
            children: [
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                title: auth.isAuthenticated
                    ? l10n.settingsSignedIn
                    : l10n.settingsGuestReader,
                subtitle: auth.isAuthenticated
                    ? auth.user?.email ?? l10n.settingsEmailUnavailable
                    : l10n.settingsGuestSubtitle,
                onTap: () =>
                    context.push(auth.isAuthenticated ? '/profile' : '/login'),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.settingsSectionNewsPreferences,
            children: [
              _SettingsTile(
                icon: Icons.translate_rounded,
                title: l10n.settingsTileLanguage,
                subtitle: AppL10n.getLanguageName(prefs.languageCode),
                onTap: () => context.push('/language-settings'),
              ),
              _SettingsTile(
                icon: Icons.place_outlined,
                title: l10n.settingsTileDistrict,
                subtitle: prefs.district?.isNotEmpty == true
                    ? prefs.district!
                    : l10n.settingsDistrictNotSelected,
                onTap: () => context.push('/district-settings'),
              ),
              _SettingsTile(
                icon: Icons.tune_rounded,
                title: l10n.settingsTileInterests,
                subtitle: _interestsSummary(prefs.interests, l10n),
                onTap: () => context.push('/interests-settings'),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.settingsSectionNotifications,
            children: [
              _SwitchTile(
                icon: Icons.notifications_none_rounded,
                title: l10n.settingsTileAlerts,
                subtitle:
                    'Controls this app preference. System permission is managed by the OS.',
                value:
                    prefs.getBool(PreferencesStorage.notificationsEnabledKey),
                onChanged: (value) => prefs.setBool(
                  PreferencesStorage.notificationsEnabledKey,
                  value,
                ),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.settingsSectionAppearance,
            children: [
              _SettingsTile(
                icon: Icons.palette_outlined,
                title: l10n.settingsTileTheme,
                subtitle: _themeSummary(themeMode, l10n),
                onTap: () => context.push('/appearance'),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.settingsSectionPrivacy,
            children: [
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: l10n.settingsTilePrivacyControls,
                subtitle:
                    'Current in-app summary; contact support for policy requests',
                onTap: () => context.push('/privacy'),
              ),
              _SettingsTile(
                icon: Icons.cleaning_services_outlined,
                title: l10n.settingsTileClearData,
                subtitle:
                    'Destructive: clears cache status, not account or preferences',
                destructive: true,
                onTap: () => _clearTemporaryData(context, ref, l10n),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.settingsSectionHelp,
            children: [
              _SettingsTile(
                icon: Icons.help_outline_rounded,
                title: l10n.settingsTileContactSupport,
                subtitle: 'support@way2news.com',
                onTap: () => _contactSupport(context),
              ),
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: l10n.settingsTileAbout,
                subtitle: l10n.settingsTileAboutSubtitle,
                onTap: () => context.push('/about'),
              ),
            ],
          ),
          _SettingsSection(
            title: l10n.settingsSectionAccount,
            children: [
              if (auth.isAuthenticated)
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  title: l10n.settingsTileSignOut,
                  subtitle: 'Destructive: removes active access on this device',
                  destructive: true,
                  showChevron: false,
                  onTap: () => _confirmSignOut(context, ref, l10n),
                )
              else
                _SettingsTile(
                  icon: Icons.login_rounded,
                  title: l10n.settingsTileSignIn,
                  subtitle: l10n.settingsTileSignInSubtitle,
                  onTap: () => context.push('/login'),
                ),
            ],
          ),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              return Padding(
                padding: AppSpacing.pagePadding,
                child: Text(
                  info == null
                      ? l10n.settingsVersionUnavailable
                      : l10n.settingsVersionFormat(
                          info.version, info.buildNumber),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurfaceMutedOf(context),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _clearTemporaryData(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: l10n.settingsClearDataTitle,
      message:
          'This clears cache status and in-memory images. It keeps account access, saved stories, language, district, interests, and theme.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (confirmed != true) return;
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    await ref.read(preferencesStorageProvider).clearCache();
    if (context.mounted) {
      AppSnackbar.success(context, l10n.settingsClearDataSuccess);
    }
  }

  Future<void> _confirmSignOut(
      BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: l10n.settingsSignOutTitle,
      message:
          'This removes active account access from this device. Local preferences remain.',
      confirmLabel: l10n.settingsTileSignOut,
      destructive: true,
    );
    if (confirmed == true && context.mounted) {
      await ref.read(authStateProvider.notifier).signOut();
      if (context.mounted) context.go('/home');
    }
  }

  Future<void> _contactSupport(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@way2news.com',
      queryParameters: {'subject': 'Way2News support'},
    );
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      AppSnackbar.show(
        context,
        message: 'Email support@way2news.com',
        showClose: true,
      );
    }
  }
}

class DistrictSettingsPage extends ConsumerWidget {
  const DistrictSettingsPage({super.key});

  static const _districts = [
    'Guntur',
    'Vijayawada',
    'Visakhapatnam',
    'Vizianagaram',
    'Srikakulam',
    'East Godavari',
    'West Godavari',
    'Dr. B. R. Ambedkar Konaseema',
    'Alluri Sitharama Raju',
    'Sri Potti Sriramulu Nellore',
    'Krishna',
    'Prakasam',
    'Chittoor',
    'Anantapur',
    'Kurnool',
    'Kadapa',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(preferencesStorageProvider);
    final selected = prefs.district;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsDistrictTitle)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            l10n.settingsDistrictHint,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          for (final district in _districts)
            ListTile(
              title: Text(district),
              leading: const Icon(Icons.place_outlined),
              selected: selected == district,
              trailing: selected == district
                  ? const Icon(Icons.check_circle_rounded)
                  : const Icon(Icons.radio_button_unchecked_rounded),
              onTap: () async {
                await ref
                    .read(preferencesStorageProvider)
                    .setDistrict(district);
                if (ref.read(authStateProvider).isAuthenticated) {
                  unawaited(
                    ref
                        .read(personalizationSyncServiceProvider)
                        .pushLocalToServer(),
                  );
                }
                if (context.mounted) {
                  AppSnackbar.success(context, l10n.settingsDistrictUpdated);
                }
              },
            ),
        ],
      ),
    );
  }
}

class InterestsSettingsPage extends ConsumerWidget {
  const InterestsSettingsPage({super.key});

  static const _interests = [
    'Politics',
    'Sports',
    'Entertainment',
    'Technology',
    'Business',
    'Health',
    'Education',
    'Science',
    'Environment',
    'Lifestyle',
    'Crime',
    'Weather',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(preferencesStorageProvider);
    final selected = prefs.interests;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsInterestsTitle)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Text(
            l10n.settingsInterestsCountHint(selected.length),
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          for (final interest in _interests)
            CheckboxListTile(
              value: selected.contains(interest),
              title: Text(interest),
              secondary: const Icon(Icons.topic_outlined),
              controlAffinity: ListTileControlAffinity.trailing,
              onChanged: (checked) async {
                final next = {...selected};
                if (checked == true) {
                  if (next.length >= 8) {
                    AppSnackbar.show(
                      context,
                      message: l10n.settingsInterestsMaxWarning,
                      type: AppSnackbarType.warning,
                    );
                    return;
                  }
                  next.add(interest);
                } else {
                  next.remove(interest);
                }
                await ref.read(preferencesStorageProvider).setInterests(next);
                if (ref.read(authStateProvider).isAuthenticated) {
                  unawaited(
                    ref
                        .read(personalizationSyncServiceProvider)
                        .pushLocalToServer(),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.base,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppTextStyles.overline.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceRaisedOf(context),
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.dividerOf(context)),
            ),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i != children.length - 1)
                    Divider(height: 1, color: AppColors.dividerOf(context)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final color =
        destructive ? AppColors.error : AppColors.onSurfaceOf(context);
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: ListTile(
        minTileHeight: 64,
        contentPadding: AppSpacing.listItemPadding,
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onSurfaceSecondaryOf(context),
          ),
        ),
        trailing: showChevron
            ? Icon(
                Icons.chevron_right_rounded,
                color: AppColors.onSurfaceMutedOf(context),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      secondary: Icon(icon),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.onSurfaceOf(context),
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.onSurfaceSecondaryOf(context),
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

String _interestsSummary(Set<String> interests, AppLocalizations l10n) {
  if (interests.isEmpty) return l10n.settingsInterestsNone;
  final sorted = interests.toList()..sort();
  if (sorted.length <= 3) return sorted.join(', ');
  return '${sorted.take(3).join(', ')} +${sorted.length - 3} more';
}

String _themeSummary(ThemeMode mode, AppLocalizations l10n) {
  return switch (mode) {
    ThemeMode.system => l10n.settingsThemeSystem,
    ThemeMode.light => l10n.settingsThemeLight,
    ThemeMode.dark => l10n.settingsThemeDark,
  };
}
