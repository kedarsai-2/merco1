import 'package:flutter/material.dart';
import '../../../core/design_system/design_tokens.dart';
import '../../../core/design_system/app_motion.dart';
import '../../../core/theme/app_colors.dart';

/// Bottom navigation bar used in the main app shell.
///
/// Matches the Way2News production reference: clean dark surface,
/// brand-blue selected indicator, subtle icons, and yellow unread
/// badge that mirrors the న్యూస్ counter on the real app.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.unreadNotificationCount,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final int? unreadNotificationCount;

  static const destinations = [
    _NavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.search_outlined,
      selectedIcon: Icons.search_rounded,
      label: 'Search',
    ),
    _NavItem(
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
      label: 'Alerts',
    ),
    _NavItem(
      icon: Icons.bookmark_border_rounded,
      selectedIcon: Icons.bookmark_rounded,
      label: 'Saved',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
        border: Border(
          top: BorderSide(
            color: AppColors.dividerOf(context),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppTouchTarget.bottomNavItem + 4,
          child: Row(
            children: [
              for (int i = 0; i < destinations.length; i++)
                Expanded(
                  child: _NavTab(
                    item: destinations[i],
                    isSelected: i == selectedIndex,
                    showBadge: destinations[i].label == 'Alerts' &&
                        (unreadNotificationCount ?? 0) > 0,
                    badgeCount: unreadNotificationCount,
                    onTap: () => onDestinationSelected(i),
                  ),
                ),
            ],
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
    required this.showBadge,
    required this.badgeCount,
    required this.onTap,
  });

  final _NavItem item;
  final bool isSelected;
  final bool showBadge;
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const selectedColor = AppColors.brandBlue;
    final unselectedColor =
        isDark ? AppColors.onSurfaceDarkMuted : AppColors.onSurfaceMuted;

    return Semantics(
      button: true,
      selected: isSelected,
      label: showBadge ? '${item.label}, $badgeCount unread' : item.label,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: AppMotion.duration(context, AppDurations.fast),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Icon(
                        isSelected ? item.selectedIcon : item.icon,
                        key: ValueKey(
                            '${item.label}-${isSelected ? 'on' : 'off'}'),
                        color: isSelected ? selectedColor : unselectedColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedDefaultTextStyle(
                      duration: AppMotion.duration(context, AppDurations.fast),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? selectedColor : unselectedColor,
                        letterSpacing: 0.1,
                      ),
                      child: Text(item.label),
                    ),
                  ],
                ),
              ),
              if (showBadge && badgeCount != null && badgeCount! > 0)
                Positioned(
                  top: 0,
                  right: (MediaQuery.sizeOf(context).width / 5) / 2 - 24,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.highlightYellow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? AppColors.surfaceDarkRaised
                            : AppColors.surfaceRaised,
                        width: 1.5,
                      ),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      badgeCount! > 99 ? '99+' : '${badgeCount!}',
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
