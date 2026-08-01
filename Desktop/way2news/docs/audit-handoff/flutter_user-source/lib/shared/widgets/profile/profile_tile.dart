import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Settings / profile list tile with optional trailing widget.
class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final titleColor = destructive
        ? AppColors.error
        : AppColors.onSurfaceOf(context);

    return Semantics(
      button: onTap != null,
      label: subtitle != null ? '$title. $subtitle' : title,
      child: ListTile(
        onTap: onTap,
        contentPadding: AppSpacing.listItemPadding,
        leading: leading,
        title: Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(color: titleColor),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
              )
            : null,
        trailing: trailing ??
            (showChevron && onTap != null
                ? Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.onSurfaceMuted,
                  )
                : null),
      ),
    );
  }
}

/// Profile header with avatar, name, and optional district.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    this.email,
    this.avatarUrl,
    this.district,
    this.onAvatarTap,
  });

  final String name;
  final String? email;
  final String? avatarUrl;
  final String? district;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: Row(
        children: [
          GestureDetector(
            onTap: onAvatarTap,
            child: CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.brandLight,
              backgroundImage:
                  avatarUrl != null ? NetworkImage(avatarUrl!) : null,
              child: avatarUrl == null
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: AppTextStyles.sectionHeadline.copyWith(
                        color: AppColors.brand,
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.sectionHeadline.copyWith(
                    color: AppColors.onSurfaceOf(context),
                  ),
                ),
                if (email != null && email!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    email!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceSecondaryOf(context),
                    ),
                  ),
                ],
                if (district != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        AppIcons.location,
                        size: 14,
                        color: AppColors.onSurfaceSecondaryOf(context),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        district!,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.onSurfaceSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
