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

    await notifier.updateQueryNow('Andhra');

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
    expect(notifier.state.viewState, SearchViewState.offline);
    expect(notifier.state.error, 'Search unavailable');
  });

  test('empty result is represented separately from outage', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    await notifier.search('missing');

    expect(notifier.state.hasSearched, isTrue);
    expect(notifier.state.results, isEmpty);
    expect(notifier.state.viewState, SearchViewState.noResults);
    expect(notifier.state.error, isNull);
  });

  test('focused input and loading are explicit states', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(
        searchDelay: const Duration(milliseconds: 10),
        searchResults: [preview(id: 'weather')],
      ),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    notifier.focusInput();
    expect(notifier.state.viewState, SearchViewState.focusedInput);

    final pending = notifier.search('weather');
    expect(notifier.state.viewState, SearchViewState.loading);
    await pending;

    expect(notifier.state.viewState, SearchViewState.results);
  });

  test('typing and discovery states are explicit', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    expect(notifier.state.viewState, SearchViewState.initialDiscovery);

    notifier.updateQuery('te');
    expect(notifier.state.viewState, SearchViewState.typingDebouncing);

    notifier.clear();
    expect(notifier.state.viewState, SearchViewState.initialDiscovery);
  });

  test('stale search responses are ignored', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(
        searchResultsByQuery: {
          'slow': [preview(id: 'slow', title: 'Slow result')],
          'fast': [preview(id: 'fast', title: 'Fast result')],
        },
        searchDelaysByQuery: const {
          'slow': Duration(milliseconds: 30),
          'fast': Duration(milliseconds: 1),
        },
      ),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    final slow = notifier.search('slow');
    final fast = notifier.search('fast');
    await Future.wait([slow, fast]);

    expect(notifier.state.query, 'fast');
    expect(notifier.state.results.single.id, 'fast');
    expect(notifier.state.viewState, SearchViewState.results);
  });

  test('clear invalidates active state', () async {
    final notifier = SearchNotifier(
      FakeContentRepository(
        searchSuggestions: const ['Sports'],
      ),
      BookmarkedIdsNotifier(FakeBookmarksRepository()),
    );
    addTearDown(notifier.dispose);

    await notifier.updateQueryNow('sp');
    notifier.clear();

    expect(notifier.state.query, isEmpty);
    expect(notifier.state.suggestions, isEmpty);
    expect(notifier.state.error, isNull);
  });
}
