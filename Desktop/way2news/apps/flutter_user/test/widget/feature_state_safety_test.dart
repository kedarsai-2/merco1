import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/shared/widgets/comments/comment_widget.dart';

import '../helpers/fake_content_repository.dart';

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }
}

void main() {
  testWidgets('comment draft clears only after confirmed success', (
    tester,
  ) async {
    var succeeds = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: CommentInputBar(
            onSubmit: (_) async => succeeds,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Keep this draft');
    await tester.tap(find.byTooltip('Post comment'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Keep this draft',
    );

    succeeds = true;
    await tester.tap(find.byTooltip('Post comment'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  test('comment posting failure is retryable without duplicate state',
      () async {
    final notifier = CommentsNotifier(
      'article-1',
      FakeContentRepository(
        commentPostError:
            const Failure.network(message: 'Could not post comment'),
      ),
    );
    addTearDown(notifier.dispose);
    await Future<void>.delayed(Duration.zero);

    final posted = await notifier.post('Draft');

    expect(posted, isFalse);
    expect(notifier.state.comments, isEmpty);
    expect(notifier.state.error, 'Could not post comment');
    expect(notifier.state.isPosting, isFalse);
  });

  test(
      'alert becomes read optimistically, and stays read once persistence confirms',
      () async {
    final item = NotificationItem(
      id: 'notification-1',
      title: 'Breaking',
      body: 'Story update',
      createdAt: DateTime(2026, 7, 21),
      articleId: 'article-1',
    );
    final notifier = NotificationsNotifier(
      FakeContentRepository(notifications: [item]),
      networkInfo: _OnlineNetworkInfo(),
    );
    addTearDown(notifier.dispose);
    await Future<void>.delayed(Duration.zero);

    expect(notifier.state.items.single.isRead, isFalse);
    final markReadFuture = notifier.markRead(item.id);
    expect(notifier.state.items.single.isRead, isTrue); // optimistic
    expect(await markReadFuture, isTrue);
    expect(notifier.state.items.single.isRead, isTrue); // confirmed
  });

  test('a failed alert mutation is rolled back to unread', () async {
    final item = NotificationItem(
      id: 'notification-1',
      title: 'Breaking',
      body: 'Story update',
      createdAt: DateTime(2026, 7, 21),
    );
    final notifier = NotificationsNotifier(
      FakeContentRepository(
        notifications: [item],
        markNotificationError:
            const Failure.network(message: 'Could not update alert'),
      ),
      networkInfo: _OnlineNetworkInfo(),
    );
    addTearDown(notifier.dispose);
    await Future<void>.delayed(Duration.zero);

    expect(await notifier.markRead(item.id), isFalse);
    expect(notifier.state.items.single.isRead, isFalse);
    expect(notifier.state.error, 'Could not update alert');
  });
}
