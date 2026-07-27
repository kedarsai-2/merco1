import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';

import '../../../helpers/fake_content_repository.dart';

void main() {
  test('load maps offline failures to sanitized offline state', () async {
    final notifier = NotificationsNotifier(
      FakeContentRepository(
        notificationsError: const Failure.network(message: 'socket closed'),
      ),
    );
    addTearDown(notifier.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.items, isEmpty);
    expect(notifier.state.issue?.kind, NotificationsIssueKind.offline);
    expect(notifier.state.issue?.message, isNot(contains('socket closed')));
  });

  test('mark read keeps item unread and exposes retry state on sync failure',
      () async {
    final item = NotificationItem(
      id: 'alert-1',
      title: 'Road closure',
      body: 'Diversions are in place.',
      createdAt: DateTime(2026, 7, 27),
      articleId: 'story-1',
    );
    final notifier = NotificationsNotifier(
      FakeContentRepository(
        notifications: [item],
        markNotificationError:
            const Failure.server(message: 'SQLSTATE raw backend error'),
      ),
    );
    addTearDown(notifier.dispose);

    await Future<void>.delayed(Duration.zero);
    final synced = await notifier.markRead('alert-1');

    expect(synced, isFalse);
    expect(notifier.state.items.single.isRead, isFalse);
    expect(notifier.state.readFailedIds, contains('alert-1'));
    expect(notifier.state.issue?.message, isNot(contains('SQLSTATE')));
  });

  test('mark read updates local read state only after repository success',
      () async {
    final item = NotificationItem(
      id: 'alert-1',
      title: 'Story update',
      body: 'New details added.',
      createdAt: DateTime(2026, 7, 27),
    );
    final notifier = NotificationsNotifier(
      FakeContentRepository(notifications: [item]),
    );
    addTearDown(notifier.dispose);

    await Future<void>.delayed(Duration.zero);
    final synced = await notifier.markRead('alert-1');

    expect(synced, isTrue);
    expect(notifier.state.items.single.isRead, isTrue);
    expect(notifier.state.readFailedIds, isEmpty);
  });
}
