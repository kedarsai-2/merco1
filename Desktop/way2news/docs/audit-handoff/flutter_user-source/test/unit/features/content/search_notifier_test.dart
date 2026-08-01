import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';

import '../../../helpers/fake_content_repository.dart';

void main() {
  test('suggestions are retained for the active query', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(
        searchSuggestions: const ['Andhra weather', 'Andhra politics'],
      ),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    await notifier.updateQuery('Andhra');

    expect(notifier.state.query, 'Andhra');
    expect(
      notifier.state.suggestions,
      ['Andhra weather', 'Andhra politics'],
    );
    expect(notifier.state.hasSearched, isFalse);
  });

  test('search outage is distinct from an empty result', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(
        searchError: const Failure.network(message: 'Search unavailable'),
      ),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    await notifier.search('weather');

    expect(notifier.state.hasSearched, isTrue);
    expect(notifier.state.results, isEmpty);
    expect(notifier.state.error, 'Search unavailable');
  });

  test('clear invalidates active state', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(
        searchSuggestions: const ['Sports'],
      ),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    await notifier.updateQuery('sp');
    notifier.clear();

    expect(notifier.state.query, isEmpty);
    expect(notifier.state.suggestions, isEmpty);
    expect(notifier.state.error, isNull);
  });
}
