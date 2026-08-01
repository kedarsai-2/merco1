import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/widgets/widgets.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = !ref.watch(authStateProvider).isAuthenticated;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (!isGuest && unreadCount > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: isGuest
          ? AppEmptyState(
              title: 'Sign in for alerts',
              message:
                  'Breaking news and digests are available after you sign in.',
              icon: AppIcons.notifications,
              actionLabel: 'Sign in',
              onAction: () => context.push('/login'),
            )
          : _AuthenticatedNotificationsBody(),
    );
  }
}

class _AuthenticatedNotificationsBody extends ConsumerWidget {
  const _AuthenticatedNotificationsBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    if (state.isLoading && state.items.isEmpty) {
      return const AppLoadingView(message: 'Loading alerts');
    }
    if (state.error != null && state.items.isEmpty) {
      return AppErrorView(message: state.error!, onRetry: notifier.load);
    }
    if (state.items.isEmpty) return AppEmptyStates.notifications();

    return Column(
      children: [
        if (state.error != null)
          AppErrorBanner(
            message: state.error!,
            onRetry: notifier.load,
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: notifier.load,
            child: ListView.separated(
              itemCount: state.items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = state.items[index];
                return _NotificationTile(
                  item: item,
                  onTap: () async {
                    if (!item.isRead) await notifier.markRead(item.id);
                    if (context.mounted && item.articleId != null) {
                      context.push(
                        '/article/${Uri.encodeComponent(item.articleId!)}',
                      );
                    }
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final NotificationItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (item.type) {
      NotificationType.breaking => AppIcons.breaking,
      NotificationType.article => AppIcons.bookmarks,
      NotificationType.general => AppIcons.notifications,
    };

    return Semantics(
      button: true,
      label: item.isRead ? item.title : 'Unread. ${item.title}',
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              item.isRead ? AppColors.surfacePressed : AppColors.accentMuted,
          child: Icon(
            icon,
            size: 18,
            color: item.isRead ? AppColors.onSurfaceMuted : AppColors.brand,
          ),
        ),
        title: Text(
          item.title,
          style: AppTextStyles.feedHeadline.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xxs),
            Text(
              item.body,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              timeago.format(item.createdAt),
              style: AppTextStyles.caption,
            ),
          ],
        ),
        onTap: onTap,
        contentPadding: AppSpacing.listItemPadding,
      ),
    );
  }
}
