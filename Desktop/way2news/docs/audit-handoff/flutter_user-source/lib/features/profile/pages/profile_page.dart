import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/profile/profile_tile.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final isGuest = !auth.isAuthenticated;
    final user = auth.user;
    final prefs = ref.watch(preferencesStorageProvider);
    final languageCode = prefs.languageCode;
    final regionDistrict = prefs.district;

    final nameValue =
        isGuest ? 'Sign in to set' : (user?.name ?? 'Sign in to set');
    final emailValue =
        isGuest ? 'Sign in to set' : (user?.email ?? 'Sign in to set');
    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceOf(context),
        foregroundColor: AppColors.onSurfaceOf(context),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        title: Text(
          'Profile',
          style: AppTextStyles.sectionHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: AppColors.onSurfaceOf(context),
            ),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          // ── User Profile Card ──────────────────────────────────────────
          Padding(
            padding: AppSpacing.pagePadding,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.base),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaisedOf(context),
                borderRadius: AppRadius.card,
                border: Border.all(
                  color: AppColors.dividerOf(context),
                  width: 0.5,
                ),
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.brand.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.brand,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),

                  // Name
                  ProfileTile(
                    title: nameValue,
                    subtitle: 'Name',
                    leading: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.onSurfaceOf(context),
                    ),
                    onTap: isGuest ? () => context.push('/login') : null,
                  ),

                  // Email
                  ProfileTile(
                    title: emailValue,
                    subtitle: 'Email',
                    leading: Icon(
                      Icons.email_outlined,
                      color: AppColors.onSurfaceOf(context),
                    ),
                    onTap: isGuest ? () => context.push('/login') : null,
                  ),
                ],
              ),
            ),
          ),

          // ── Location / Language ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.base),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaisedOf(context),
                borderRadius: AppRadius.card,
                border: Border.all(
                  color: AppColors.dividerOf(context),
                  width: 0.5,
                ),
              ),
              child: Column(
                children: [
                  ProfileTile(
                    title: AppL10n.getLanguageName(languageCode),
                    subtitle: 'Language',
                    leading: Icon(
                      Icons.translate_rounded,
                      color: AppColors.onSurfaceOf(context),
                    ),
                    onTap: () => context.push('/language-settings'),
                  ),
                  Divider(height: 1, color: AppColors.dividerOf(context)),
                  ProfileTile(
                    title: regionDistrict?.isNotEmpty == true
                        ? regionDistrict!
                        : 'Select location',
                    subtitle: 'District',
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.onSurfaceOf(context),
                    ),
                    onTap: () => context.push('/district'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.base),

          // ── Menu Options ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceRaisedOf(context),
                borderRadius: AppRadius.card,
                border: Border.all(
                  color: AppColors.dividerOf(context),
                  width: 0.5,
                ),
              ),
              child: Column(
                children: [
                  ProfileTile(
                    title: 'Reading History',
                    subtitle: 'See your recently read articles',
                    leading: const Icon(Icons.history_outlined),
                    onTap: () => context.push('/history'),
                  ),
                  Divider(height: 1, color: AppColors.dividerOf(context)),
                  ProfileTile(
                    title: 'Saved Stories',
                    subtitle: 'Manage your bookmarks',
                    leading: const Icon(Icons.bookmark_outlined),
                    onTap: () => context.push('/bookmarks'),
                  ),
                  Divider(height: 1, color: AppColors.dividerOf(context)),
                  ProfileTile(
                    title: 'Appearance',
                    subtitle: 'Light, dark, or system theme',
                    leading: const Icon(Icons.palette_outlined),
                    onTap: () => context.push('/appearance'),
                  ),
                  Divider(height: 1, color: AppColors.dividerOf(context)),
                  ProfileTile(
                    title: 'About',
                    subtitle: 'App info and open-source licenses',
                    leading: const Icon(Icons.info_outline_rounded),
                    onTap: () => context.push('/about'),
                  ),
                  Divider(height: 1, color: AppColors.dividerOf(context)),
                  ProfileTile(
                    title: 'Privacy Policy',
                    subtitle: 'How we protect your data',
                    leading: const Icon(Icons.privacy_tip_outlined),
                    onTap: () => context.push('/privacy'),
                  ),
                  if (isGuest) ...[
                    Divider(height: 1, color: AppColors.dividerOf(context)),
                    ProfileTile(
                      title: 'Sign In',
                      subtitle: 'Get personalized news',
                      leading: Icon(
                        Icons.login_rounded,
                        color: AppColors.brandBlue,
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.brandBlue,
                      ),
                      onTap: () => context.push('/login'),
                    ),
                  ] else ...[
                    Divider(height: 1, color: AppColors.dividerOf(context)),
                    ProfileTile(
                      title: 'Sign Out',
                      subtitle: 'Log out of your account',
                      leading: Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                      ),
                      destructive: true,
                      showChevron: false,
                      onTap: () async {
                        final confirm = await AppDialog.confirm(
                          context: context,
                          title: 'Sign out?',
                          message:
                              'You can continue reading as a guest. Account-synced features require signing in again.',
                          confirmLabel: 'Sign out',
                          destructive: true,
                        );
                        if (confirm == true && context.mounted) {
                          await ref.read(authStateProvider.notifier).signOut();
                          if (context.mounted) {
                            context.go('/home');
                          }
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
