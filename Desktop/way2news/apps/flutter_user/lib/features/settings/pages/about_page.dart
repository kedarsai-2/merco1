import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = AppConstants.appVersion;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.brand.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.newspaper_rounded,
                    size: 56,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  AppConstants.appName,
                  style: AppTextStyles.heroHeadline.copyWith(
                    color: AppColors.onSurfaceOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.aboutVersionLabel(_version),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            l10n.aboutTagline,
            style: AppTextStyles.sectionHeadline.copyWith(
              color: AppColors.onSurfaceOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.aboutDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.aboutSupportedLanguages,
            style: AppTextStyles.feedHeadline.copyWith(
              color: AppColors.onSurfaceOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppL10n.supportedLocales
                .map((locale) => AppL10n.getLanguageName(locale.languageCode))
                .join(', '),
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.aboutCopyright('${DateTime.now().year}'),
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
