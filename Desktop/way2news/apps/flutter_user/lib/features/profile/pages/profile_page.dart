import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/navigation/app_shell.dart';
import '../../../shared/widgets/profile/profile_tile.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final prefs = ref.watch(preferencesStorageProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isGuest = !auth.isAuthenticated;
    final user = auth.user;

    return Scaffold(
      appBar: AppShellAppBar(
        title: 'Profile',
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          _AccountHeader(
            isGuest: isGuest,
            name: user?.name,
            email: user?.email,
            district: prefs.district,
            onSignIn: () => context.push('/login'),
          ),
          _SettingsSection(
            title: 'Discover',
            children: [
              ProfileTile(
                title: 'Jobs & Exams',
                subtitle: 'Government jobs and exam alerts',
                leading: const Icon(Icons.work_outline_rounded),
                onTap: () => context.push('/jobs'),
              ),
              ProfileTile(
                title: 'Daily Horoscope',
                subtitle: 'Your zodiac reading',
                leading: const Icon(Icons.brightness_3_outlined),
                onTap: () => context.push('/horoscope'),
              ),
              ProfileTile(
                title: 'Magazines',
                subtitle: 'Digital editions',
                leading: const Icon(Icons.menu_book_outlined),
                onTap: () => context.push('/magazines'),
              ),
              ProfileTile(
                title: 'Buzz',
                subtitle: 'Entertainment and viral',
                leading: const Icon(Icons.auto_awesome_outlined),
                onTap: () => context.push('/buzz'),
              ),
              ProfileTile(
                title: 'Cricket Scores',
                subtitle: 'Live, recent and upcoming',
                leading: const Icon(Icons.sports_cricket_outlined),
                onTap: () => context.push('/cricket'),
              ),
            ],
          ),
          _SettingsSection(
            title: 'News preferences',
            children: [
              ProfileTile(
                title: 'Language',
                subtitle: AppL10n.getLanguageName(prefs.languageCode),
                leading: const Icon(Icons.translate_rounded),
                onTap: () => context.push('/language-settings'),
              ),
              ProfileTile(
                title: 'District',
                subtitle: _districtSummary(prefs.district),
                leading: const Icon(Icons.place_outlined),
                onTap: () => context.push('/district-settings'),
              ),
              ProfileTile(
                title: 'Location (mandal & locality)',
                subtitle:
                    _locationSummary(prefs.mandalName, prefs.localityName),
                leading: const Icon(Icons.location_on_outlined),
                onTap: () => context.push('/mandal'),
              ),
              ProfileTile(
                title: 'Interests',
                subtitle: _interestsSummary(prefs.interests),
                leading: const Icon(Icons.tune_rounded),
                onTap: () => context.push('/interests-settings'),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Notifications',
            children: [
              ProfileTile(
                title: 'Alert preference',
                subtitle:
                    prefs.getBool(PreferencesStorage.notificationsEnabledKey)
                        ? 'Alerts enabled in this app'
                        : 'Alerts disabled in this app',
                leading: const Icon(Icons.notifications_none_rounded),
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Appearance',
            children: [
              ProfileTile(
                title: 'Theme',
                subtitle: _themeSummary(themeMode),
                leading: const Icon(Icons.palette_outlined),
                onTap: () => context.push('/appearance'),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Privacy and help',
            children: [
              ProfileTile(
                title: 'Privacy controls',
                subtitle: 'Current app controls and support contact',
                leading: const Icon(Icons.privacy_tip_outlined),
                onTap: () => context.push('/privacy'),
              ),
              ProfileTile(
                title: 'Help',
                subtitle: 'Contact support or review app information',
                leading: const Icon(Icons.help_outline_rounded),
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
          _SettingsSection(
            title: 'Account',
            children: [
              if (isGuest)
                ProfileTile(
                  title: 'Sign in',
                  subtitle: 'Use email OTP for saved account features',
                  leading: Icon(Icons.login_rounded, color: AppColors.brand),
                  trailing: Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.brand,
                  ),
                  onTap: () => context.push('/login'),
                )
              else
                ProfileTile(
                  title: 'Sign out',
                  subtitle: 'Destructive: removes active access on this device',
                  leading: Icon(Icons.logout_rounded, color: AppColors.error),
                  destructive: true,
                  showChevron: false,
                  onTap: () => _confirmSignOut(context, ref),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirm = await AppDialog.confirm(
      context: context,
      title: 'Sign out?',
      message:
          'This removes active account access from this device. Saved local preferences remain on this phone.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (confirm == true && context.mounted) {
      await ref.read(authStateProvider.notifier).signOut();
      if (context.mounted) context.go('/home');
    }
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.isGuest,
    required this.name,
    required this.email,
    required this.district,
    required this.onSignIn,
  });

  final bool isGuest;
  final String? name;
  final String? email;
  final String? district;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaisedOf(context),
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.dividerOf(context)),
        ),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.brand.withValues(alpha: 0.1),
                    child: Icon(
                      isGuest
                          ? Icons.person_outline_rounded
                          : Icons.verified_user_outlined,
                      color: AppColors.brand,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.base),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isGuest ? 'Guest reader' : (name ?? 'Signed in'),
                          style: AppTextStyles.titleLarge.copyWith(
                            color: AppColors.onSurfaceOf(context),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          isGuest
                              ? 'Sign in to sync account features.'
                              : (email ?? 'Account email unavailable'),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                          ),
                        ),
                        if (district != null && district!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            district!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.onSurfaceMutedOf(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (isGuest) ...[
                const SizedBox(height: AppSpacing.base),
                AppButton.secondary(
                  label: 'Sign in',
                  icon: Icons.login_rounded,
                  onPressed: onSignIn,
                ),
              ],
            ],
          ),
        ),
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
        AppSpacing.sm,
        AppSpacing.base,
        AppSpacing.base,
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

String _districtSummary(String? district) {
  final value = district?.trim();
  return value == null || value.isEmpty ? 'Not selected' : value;
}

String _locationSummary(String? mandalName, String? localityName) {
  final mandal = mandalName?.trim();
  final locality = localityName?.trim();
  if (mandal == null || mandal.isEmpty) return 'Not set';
  if (locality == null || locality.isEmpty) return mandal;
  return '$mandal · $locality';
}

String _interestsSummary(Set<String> interests) {
  if (interests.isEmpty) return 'No topics selected';
  final sorted = interests.toList()..sort();
  if (sorted.length <= 3) return sorted.join(', ');
  return '${sorted.take(3).join(', ')} +${sorted.length - 3} more';
}

String _themeSummary(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => 'System default',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };
}
