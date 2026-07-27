import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/widgets/widgets.dart';

const bool _notificationReadSyncSupported =
    bool.fromEnvironment('NOTIFICATION_READ_SYNC_ENABLED');

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = !ref.watch(authStateProvider).isAuthenticated;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      appBar: AppShellAppBar(
        title: 'Alerts',
        actions: [
          if (_notificationReadSyncSupported && !isGuest && unreadCount > 0)
            TextButton.icon(
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('Mark all read'),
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
          : const _AuthenticatedNotificationsBody(),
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

    if (state.issue != null && state.items.isEmpty) {
      return switch (state.issue!.kind) {
        NotificationsIssueKind.offline => AppNetworkErrorView(
            onRetry: notifier.load,
          ),
        NotificationsIssueKind.error => AppErrorView(
            title: 'Alerts unavailable',
            message: state.issue!.message,
            onRetry: notifier.load,
          ),
      };
    }

    if (state.items.isEmpty) {
      return AppEmptyState(
        title: 'No alerts yet',
        message:
            'Breaking news and story updates will appear here after they are sent.',
        icon: AppIcons.notifications,
        actionLabel: 'Browse news',
        onAction: () => context.go('/home'),
      );
    }

    final groups = _groupAlerts(state.items);
    final rows = <Object>[
      if (state.issue != null) state.issue!,
      for (final group in groups.entries) ...[
        group.key,
        ...group.value,
      ],
    ];

    return RefreshIndicator(
      onRefresh: notifier.load,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        itemCount: rows.length,
        separatorBuilder: (_, index) {
          final next = rows[index + 1];
          return next is String
              ? const SizedBox(height: AppSpacing.sm)
              : Divider(height: 1, color: AppColors.dividerOf(context));
        },
        itemBuilder: (context, index) {
          final row = rows[index];
          if (row is NotificationsIssue) {
            return AppErrorBanner(
              message: row.message,
              onRetry: notifier.load,
            );
          }
          if (row is String) {
            return _DateHeader(label: row);
          }
          final item = row as NotificationItem;
          return _NotificationTile(
            item: item,
            isSyncing: state.readSyncingIds.contains(item.id),
            hasSyncFailure: state.readFailedIds.contains(item.id),
            readSyncSupported: _notificationReadSyncSupported,
            onRetryRead: () => notifier.markRead(item.id),
            onMarkRead: () => notifier.markRead(item.id),
            onOpen: () async {
              if (_notificationReadSyncSupported && !item.isRead) {
                await notifier.markRead(item.id);
              }
              if (context.mounted && _hasText(item.articleId)) {
                context.push(
                  '/article/${Uri.encodeComponent(item.articleId!.trim())}',
                );
              }
            },
          );
        },
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.onSurfaceOf(context),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.isSyncing,
    required this.hasSyncFailure,
    required this.readSyncSupported,
    required this.onOpen,
    required this.onMarkRead,
    required this.onRetryRead,
  });

  final NotificationItem item;
  final bool isSyncing;
  final bool hasSyncFailure;
  final bool readSyncSupported;
  final VoidCallback onOpen;
  final VoidCallback onMarkRead;
  final VoidCallback onRetryRead;

  @override
  Widget build(BuildContext context) {
    final isUnread = !item.isRead;
    final icon = switch (item.type) {
      NotificationType.breaking => AppIcons.breaking,
      NotificationType.article => Icons.article_outlined,
      NotificationType.general => AppIcons.notifications,
    };

    return Semantics(
      button: true,
      label: [
        if (isUnread) 'Unread alert' else 'Read alert',
        item.title,
        if (_hasText(item.articleId)) 'Opens story',
      ].join('. '),
      child: Material(
        color: isUnread
            ? AppColors.surfaceRaisedOf(context)
            : AppColors.surfaceOf(context),
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: AppSpacing.listItemPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AlertIcon(icon: icon, isUnread: isUnread),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isUnread) const _UnreadBadge(),
                          Text(
                            item.title,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.onSurfaceOf(context),
                              fontWeight:
                                  isUnread ? FontWeight.w800 : FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                      if (_hasText(item.body)) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.body.trim(),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                            height: 1.38,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaChip(
                            icon: Icons.schedule_rounded,
                            label: timeago.format(item.createdAt),
                          ),
                          if (_hasText(item.articleId))
                            const _MetaChip(
                              icon: Icons.open_in_new_rounded,
                              label: 'Opens story',
                            ),
                          if (!readSyncSupported)
                            const _MetaChip(
                              icon: Icons.sync_disabled_rounded,
                              label: 'Read sync unavailable',
                            ),
                          if (isSyncing)
                            const _MetaChip(
                              icon: Icons.sync_rounded,
                              label: 'Syncing read state',
                            ),
                          if (hasSyncFailure)
                            _RetryReadChip(onPressed: onRetryRead),
                        ],
                      ),
                    ],
                  ),
                ),
                if (readSyncSupported && isUnread)
                  IconButton(
                    tooltip: 'Mark alert as read',
                    onPressed: isSyncing ? null : onMarkRead,
                    icon: isSyncing
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.mark_email_read_outlined),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlertIcon extends StatelessWidget {
  const _AlertIcon({required this.icon, required this.isUnread});

  final IconData icon;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isUnread ? colors.primaryContainer : colors.surfaceSubtle,
        border: Border.all(
          color: isUnread ? colors.primary : colors.divider,
          width: isUnread ? 2 : 1,
        ),
      ),
      child: Icon(
        icon,
        size: 20,
        color: isUnread ? colors.primary : colors.textSecondary,
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.brand),
      ),
      child: Text(
        'Unread',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.brand,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final width =
        (MediaQuery.sizeOf(context).width - 120).clamp(140.0, 240.0).toDouble();
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.onSurfaceMutedOf(context)),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceMutedOf(context),
                height: 1.25,
              ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _RetryReadChip extends StatelessWidget {
  const _RetryReadChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.refresh_rounded, size: 16),
      label: const Text('Retry read sync'),
    );
  }
}

Map<String, List<NotificationItem>> _groupAlerts(List<NotificationItem> items) {
  final sorted = [...items]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final groups = <String, List<NotificationItem>>{};
  for (final item in sorted) {
    final label = _dateLabel(item.createdAt);
    groups.putIfAbsent(label, () => <NotificationItem>[]).add(item);
  }
  return groups;
}

String _dateLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final value = DateTime(date.year, date.month, date.day);
  final diff = today.difference(value).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return DateFormat.EEEE().format(date);
  return DateFormat.yMMMd().format(date);
}

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
