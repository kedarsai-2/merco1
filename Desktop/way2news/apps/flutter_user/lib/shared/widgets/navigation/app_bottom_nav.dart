import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.unreadNotificationCount,
    this.disabledIndexes = const <int>{},
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final int? unreadNotificationCount;
  final Set<int> disabledIndexes;

  static const destinations = [
    _NavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
      semanticLabel: 'Home tab',
    ),
    _NavItem(
      icon: Icons.search_outlined,
      selectedIcon: Icons.search_rounded,
      label: 'Search',
      semanticLabel: 'Search tab',
    ),
    _NavItem(
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
      label: 'Alerts',
      semanticLabel: 'Alerts tab',
    ),
    _NavItem(
      icon: Icons.bookmark_border_rounded,
      selectedIcon: Icons.bookmark_rounded,
      label: 'Saved',
      semanticLabel: 'Saved stories tab',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profile',
      semanticLabel: 'Profile tab',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.divider, width: 0.5),
          ),
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppTouchTarget.bottomNavItem,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Row(
                children: [
                  for (var index = 0; index < destinations.length; index++)
                    Expanded(
                      child: _NavTab(
                        item: destinations[index],
                        isSelected: index == selectedIndex,
                        isDisabled: disabledIndexes.contains(index),
                        showBadge: destinations[index].label == 'Alerts' &&
                            (unreadNotificationCount ?? 0) > 0,
                        badgeCount: unreadNotificationCount,
                        onTap: () => onDestinationSelected(index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.isSelected,
    required this.isDisabled,
    required this.showBadge,
    required this.badgeCount,
    required this.onTap,
  });

  final _NavItem item;
  final bool isSelected;
  final bool isDisabled;
  final bool showBadge;
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final enabled = !isDisabled;
    final foreground = enabled
        ? isSelected
            ? colors.primary
            : colors.textMuted
        : colors.textMuted.withValues(alpha: 0.55);
    final indicatorColor = enabled
        ? isSelected
            ? colors.primaryContainer
            : Colors.transparent
        : colors.surfaceSubtle;
    final label = showBadge
        ? '${item.semanticLabel}, ${_badgeText(badgeCount)} unread'
        : item.semanticLabel;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: isSelected,
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.button,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: AppRadius.button,
            splashColor: colors.primary.withValues(alpha: 0.08),
            highlightColor: colors.primary.withValues(alpha: 0.10),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppTouchTarget.min,
                  minWidth: AppTouchTarget.min,
                ),
                child: AnimatedContainer(
                  duration: AppMotion.duration(context, AppDurations.fast),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    borderRadius: AppRadius.button,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSelected ? item.selectedIcon : item.icon,
                            color: foreground,
                            size: 22,
                          ),
                          AnimatedSize(
                            duration: AppMotion.duration(
                              context,
                              AppDurations.fast,
                            ),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: isSelected
                                ? Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.xxs,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.metadata.copyWith(
                                          color: foreground,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                      if (showBadge && enabled)
                        Positioned(
                          top: 3,
                          right: 8,
                          child: _NavBadge(count: badgeCount ?? 0),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBadge extends StatelessWidget {
  const _NavBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.accentContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: colors.surface, width: 1.5),
      ),
      child: Text(
        _badgeText(count),
        textAlign: TextAlign.center,
        style: AppTypography.metadata.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

String _badgeText(int? count) {
  final safeCount = count ?? 0;
  return safeCount > 99 ? '99+' : '$safeCount';
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.semanticLabel,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String semanticLabel;
}
