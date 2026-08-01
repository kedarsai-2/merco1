import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/storage/storage_providers.dart';

class ProductionSettingsPage extends ConsumerWidget {
  const ProductionSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          const _SectionTitle('Preferences'),
          _SettingsTile(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'Light, dark, or system theme',
            onTap: () => context.push('/appearance'),
          ),
          _SettingsTile(
            icon: Icons.translate_rounded,
            title: 'Language',
            subtitle: 'English',
            onTap: () => context.push('/language-settings'),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SectionTitle('Your activity'),
          _SettingsTile(
            icon: Icons.bookmark_outline_rounded,
            title: 'Saved stories',
            subtitle: 'Manage stories you saved',
            onTap: () => context.push('/bookmarks'),
          ),
          _SettingsTile(
            icon: Icons.history_rounded,
            title: 'Reading history',
            subtitle: 'Review stories opened on your account',
            onTap: () => context.push('/history'),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SectionTitle('Storage'),
          _SettingsTile(
            icon: Icons.cleaning_services_rounded,
            title: 'Clear temporary data',
            subtitle: 'Clear in-memory images and reset sync status',
            onTap: () => _clearTemporaryData(context, ref),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SectionTitle('Help and legal'),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            subtitle: 'Data used by this app and your controls',
            onTap: () => context.push('/privacy'),
          ),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'About Way2News',
            subtitle: 'Publisher, languages, and app version',
            onTap: () => context.push('/about'),
          ),
          _SettingsTile(
            icon: Icons.email_outlined,
            title: 'Contact support',
            subtitle: 'support@way2news.com',
            onTap: () => _contactSupport(context),
          ),
          const SizedBox(height: AppSpacing.xl),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              if (info == null) return const SizedBox.shrink();
              return Text(
                'Version ${info.version} (${info.buildNumber})',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _clearTemporaryData(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Clear temporary data?',
      message:
          'This clears in-memory images and resets sync status. Saved stories, account data, language, and theme remain.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (confirmed != true) return;
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    await ref.read(preferencesStorageProvider).clearCache();
    if (context.mounted) {
      AppSnackbar.success(context, 'Temporary data cleared');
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.xs,
          bottom: AppSpacing.sm,
        ),
        child: Text(
          title,
          style: AppTextStyles.overline.copyWith(
            color: AppColors.onSurfaceSecondaryOf(context),
          ),
        ),
      );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: ListTile(
          minTileHeight: 64,
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      );
}
