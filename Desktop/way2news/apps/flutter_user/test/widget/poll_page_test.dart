import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/polls/presentation/pages/poll_page.dart';
import 'package:flutter_user/features/polls/presentation/providers/poll_providers.dart';
import 'package:flutter_user/l10n/app_localizations.dart';

import '../unit/features/polls/fake_poll_repository.dart';

Future<void> _pumpPoll(
  WidgetTester tester, {
  required FakePollRepository repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [pollRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PollPage(pollId: 'poll-1'),
      ),
    ),
  );
}

void main() {
  testWidgets('shows a loading indicator while the poll is being fetched',
      (tester) async {
    final repository = FakePollRepository(poll: samplePoll());
    await _pumpPoll(tester, repository: repository);

    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('shows poll options once loaded successfully', (tester) async {
    final repository = FakePollRepository(poll: samplePoll());
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Who will win?'), findsOneWidget);
    expect(find.text('India'), findsOneWidget);
    expect(find.text('Australia'), findsOneWidget);
    expect(find.text('Cast your vote'), findsOneWidget);
  });

  testWidgets('shows results (not the ballot) once the user has voted',
      (tester) async {
    final repository = FakePollRepository(
      poll: samplePoll(userVoteOptionId: 'opt-1'),
    );
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Results'), findsOneWidget);
    expect(find.text('Cast your vote'), findsNothing);
    // Appears both in the results bar and the "Leading" statistics row.
    expect(find.text('75.0%'), findsWidgets);
  });

  testWidgets('shows an empty state when the poll does not exist',
      (tester) async {
    final repository = FakePollRepository(
      getPollError: const Failure.notFound(message: 'Poll not found'),
    );
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Poll not available'), findsOneWidget);
  });

  testWidgets('shows an offline view on a network failure', (tester) async {
    final repository = FakePollRepository(
      getPollError: const Failure.network(message: 'no connection'),
    );
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('No connection'), findsOneWidget);
  });

  testWidgets('shows a server error view on a 500', (tester) async {
    final repository = FakePollRepository(
      getPollError: const Failure.server(message: 'boom'),
    );
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Poll unavailable'), findsOneWidget);
  });

  testWidgets('tapping an option casts a vote and switches to results',
      (tester) async {
    final repository = FakePollRepository(poll: samplePoll());
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('India'));
    await tester.pumpAndSettle();

    expect(repository.castVoteCalls, ['opt-1']);
    expect(find.text('Results'), findsOneWidget);
  });

  testWidgets(
      'a validation vote issue surfaces a snackbar without clearing the poll content',
      (tester) async {
    final repository = FakePollRepository(
      poll: samplePoll(),
      castVoteError: const Failure.validation(message: 'Invalid option'),
    );
    await _pumpPoll(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('India'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Invalid option'), findsOneWidget);
    // Still on the ballot — a failed vote must not disappear the poll.
    expect(find.text('Cast your vote'), findsOneWidget);
  });
}
