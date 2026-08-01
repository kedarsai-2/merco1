import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';

import '../../../helpers/fake_content_repository.dart';

/// Controllable NetworkInfo: emits `true` immediately (as network_info.dart's
/// real implementation does — it yields the current status on subscribe),
/// then whatever is pushed via [setOnline].
class _FakeNetworkInfo implements NetworkInfo {
  _FakeNetworkInfo({bool initiallyOnline = true}) : _online = initiallyOnline;

  bool _online;
  final _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get isConnected async => _online;

  @override
  Stream<bool> get connectionStream async* {
    yield _online;
    yield* _controller.stream;
  }

  void setOnline(bool online) {
    _online = online;
    _controller.add(online);
  }

  void dispose() => _controller.close();
}

void main() {
  test('load maps offline failures to sanitized offline state', () async {
    final notifier = NotificationsNotifier(
      FakeContentRepository(
        notificationsError: const Failure.network(message: 'socket closed'),
      ),
      networkInfo: _FakeNetworkInfo(),
    );
    addTearDown(notifier.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.items, isEmpty);
    expect(notifier.state.issue?.kind, NotificationsIssueKind.offline);
    expect(notifier.state.issue?.message, isNot(contains('socket closed')));
  });

  test('load populates unreadCount from the dedicated backend endpoint',
      () async {
    final items = [
      NotificationItem(
        id: 'a',
        title: 'A',
        body: 'a',
        createdAt: DateTime(2026, 7, 27),
      ),
      NotificationItem(
        id: 'b',
        title: 'B',
        body: 'b',
        createdAt: DateTime(2026, 7, 27),
      ),
    ];
    // Backend count (9) intentionally differs from what a naive local count
    // of the loaded page (0 unread, since both items default to read=false
    // ... actually both default isRead=false so local count would be 2) would
    // give — proving the state uses the backend value, not a local derivation.
    final notifier = NotificationsNotifier(
      FakeContentRepository(notifications: items, unreadCount: 9),
      networkInfo: _FakeNetworkInfo(),
    );
    addTearDown(notifier.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.unreadCount, 9);
  });

  test('load falls back to a local unread count if the count endpoint fails',
      () async {
    final items = [
      NotificationItem(
        id: 'a',
        title: 'A',
        body: 'a',
        createdAt: DateTime(2026, 7, 27),
        isRead: false,
      ),
      NotificationItem(
        id: 'b',
        title: 'B',
        body: 'b',
        createdAt: DateTime(2026, 7, 27),
        isRead: true,
      ),
    ];
    final notifier = NotificationsNotifier(
      FakeContentRepository(
        notifications: items,
        unreadCountError: const Failure.server(message: 'boom'),
      ),
      networkInfo: _FakeNetworkInfo(),
    );
    addTearDown(notifier.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.unreadCount, 1);
  });

  group('markRead — optimistic update with rollback', () {
    test('flips isRead to true immediately, before the server confirms',
        () async {
      final item = NotificationItem(
        id: 'alert-1',
        title: 'Story update',
        body: 'New details added.',
        createdAt: DateTime(2026, 7, 27),
      );
      final repo = FakeContentRepository(notifications: [item], unreadCount: 1);
      final notifier =
          NotificationsNotifier(repo, networkInfo: _FakeNetworkInfo());
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final markReadFuture = notifier.markRead('alert-1');

      // Synchronously after calling markRead (before the fake repo's async
      // gap resolves), the UI-facing state must already show it as read.
      expect(notifier.state.items.single.isRead, isTrue);
      expect(notifier.state.unreadCount, 0);
      expect(notifier.state.readSyncingIds, contains('alert-1'));

      final synced = await markReadFuture;
      expect(synced, isTrue);
      expect(notifier.state.readSyncingIds, isEmpty);
    });

    test('rolls back isRead and unreadCount when the server call fails',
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
          unreadCount: 1,
          markNotificationError:
              const Failure.server(message: 'SQLSTATE raw backend error'),
        ),
        networkInfo: _FakeNetworkInfo(),
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final synced = await notifier.markRead('alert-1');

      expect(synced, isFalse);
      expect(notifier.state.items.single.isRead, isFalse);
      expect(notifier.state.unreadCount, 1);
      expect(notifier.state.readFailedIds, contains('alert-1'));
      expect(notifier.state.issue?.message, isNot(contains('SQLSTATE')));
    });

    test(
        'is a no-op (still succeeds) when called twice for the same id — idempotent client-side too',
        () async {
      final item = NotificationItem(
        id: 'alert-1',
        title: 'Story update',
        body: 'New details added.',
        createdAt: DateTime(2026, 7, 27),
      );
      final repo = FakeContentRepository(notifications: [item], unreadCount: 1);
      final notifier =
          NotificationsNotifier(repo, networkInfo: _FakeNetworkInfo());
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final first = await notifier.markRead('alert-1');
      final second = await notifier.markRead('alert-1');

      expect(first, isTrue);
      expect(second, isTrue);
      expect(repo.markReadCalls, ['alert-1']);
      expect(notifier.state.unreadCount, 0);
    });

    test('returns false for an id that is not in the loaded list', () async {
      final notifier = NotificationsNotifier(
        FakeContentRepository(notifications: const []),
        networkInfo: _FakeNetworkInfo(),
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      expect(await notifier.markRead('does-not-exist'), isFalse);
    });
  });

  group('markAllRead — optimistic batch update with rollback', () {
    test(
        'flips every unread item immediately and calls the batch endpoint once',
        () async {
      final items = [
        NotificationItem(
            id: 'a', title: 'A', body: 'a', createdAt: DateTime(2026, 7, 27)),
        NotificationItem(
            id: 'b', title: 'B', body: 'b', createdAt: DateTime(2026, 7, 27)),
      ];
      final repo = FakeContentRepository(notifications: items, unreadCount: 2);
      final notifier =
          NotificationsNotifier(repo, networkInfo: _FakeNetworkInfo());
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final future = notifier.markAllRead();
      expect(notifier.state.items.every((i) => i.isRead), isTrue);
      expect(notifier.state.unreadCount, 0);

      final result = await future;
      expect(result, isTrue);
      expect(repo.markAllReadCallCount, 1);
    });

    test('rolls back every item and the count when the batch call fails',
        () async {
      final items = [
        NotificationItem(
            id: 'a', title: 'A', body: 'a', createdAt: DateTime(2026, 7, 27)),
        NotificationItem(
            id: 'b', title: 'B', body: 'b', createdAt: DateTime(2026, 7, 27)),
      ];
      final notifier = NotificationsNotifier(
        FakeContentRepository(
          notifications: items,
          unreadCount: 2,
          markAllNotificationsError:
              const Failure.server(message: 'backend unavailable'),
        ),
        networkInfo: _FakeNetworkInfo(),
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final result = await notifier.markAllRead();

      expect(result, isFalse);
      expect(notifier.state.items.every((i) => !i.isRead), isTrue);
      expect(notifier.state.unreadCount, 2);
      expect(notifier.state.readFailedIds, {'a', 'b'});
    });

    test('is a no-op success when there is nothing unread', () async {
      final items = [
        NotificationItem(
          id: 'a',
          title: 'A',
          body: 'a',
          createdAt: DateTime(2026, 7, 27),
          isRead: true,
        ),
      ];
      final repo = FakeContentRepository(notifications: items, unreadCount: 0);
      final notifier =
          NotificationsNotifier(repo, networkInfo: _FakeNetworkInfo());
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      final result = await notifier.markAllRead();

      expect(result, isTrue);
      expect(repo.markAllReadCallCount, 0);
    });
  });

  group('reconnect sync', () {
    test(
        'an offline→online transition reloads and retries previously-failed marks',
        () async {
      final item = NotificationItem(
        id: 'alert-1',
        title: 'Story update',
        body: 'New details added.',
        createdAt: DateTime(2026, 7, 27),
      );
      final repo = FakeContentRepository(
        notifications: [item],
        unreadCount: 1,
        markNotificationError: const Failure.network(message: 'offline'),
      );
      final network = _FakeNetworkInfo();
      final notifier = NotificationsNotifier(repo, networkInfo: network);
      addTearDown(notifier.dispose);
      addTearDown(network.dispose);
      await Future<void>.delayed(Duration.zero);
      expect(repo.notificationsCallCount, 1);

      await notifier.markRead('alert-1');
      expect(notifier.state.readFailedIds, contains('alert-1'));
      expect(repo.markReadCalls, ['alert-1']);

      network.setOnline(false);
      await Future<void>.delayed(Duration.zero);
      network.setOnline(true);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Reconnect triggers a fresh load()...
      expect(repo.notificationsCallCount, 2);
      // ...and retries the mark-read that previously failed.
      expect(repo.markReadCalls, ['alert-1', 'alert-1']);
    });

    test(
        'does not resync on the initial online status emission at construction',
        () async {
      final repo = FakeContentRepository(notifications: const []);
      final notifier = NotificationsNotifier(
        repo,
        networkInfo: _FakeNetworkInfo(initiallyOnline: true),
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Only the constructor's own load() call — no extra reload from
      // mistaking the stream's initial "online" emission for a reconnect.
      expect(repo.notificationsCallCount, 1);
    });
  });
}
