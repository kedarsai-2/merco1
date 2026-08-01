import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_reporter/core/features/reporter/data/local_reporter_repository.dart';
import 'package:flutter_reporter/core/features/reporter/data/reporter_api_client.dart';
import 'package:flutter_reporter/core/features/auth/auth_providers.dart';
import 'package:flutter_reporter/core/features/reporter/domain/models.dart';
import 'package:flutter_reporter/core/features/reporter/presentation/reporter_providers.dart';
import 'package:flutter_reporter/core/network/network_info.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_reporter/core/storage/storage_providers.dart';

class FakeReporterApiClient extends ReporterApiClient {
  FakeReporterApiClient() : super(Dio(), authorId: 'rep-test');

  final List<ReporterStory> upserted = [];
  final List<String> published = [];

  @override
  Future<ReporterProfile> fetchProfile() async {
    return const ReporterProfile(
      id: 'rep-test',
      name: 'Test Reporter',
      district: 'Guntur',
      language: 'Telugu',
      storiesPublished: 10,
      monthlyViews: 1000,
      rating: 4.5,
    );
  }

  @override
  Future<List<ReporterStory>> fetchStories() async => [];

  @override
  Future<List<Assignment>> fetchAssignments() async => [];

  @override
  Future<Assignment> acceptAssignment(String id) async {
    return Assignment(
      id: id,
      title: 'Task',
      location: 'Guntur',
      dueAt: DateTime.now(),
      priority: 'normal',
      status: AssignmentStatus.accepted,
      brief: '',
    );
  }

  @override
  Future<Assignment> declineAssignment(String id) async {
    return Assignment(
      id: id,
      title: 'Task',
      location: 'Guntur',
      dueAt: DateTime.now(),
      priority: 'normal',
      status: AssignmentStatus.declined,
      brief: '',
    );
  }

  @override
  Future<ReporterMedia> uploadMedia({
    required String fileName,
    required String mimeType,
    required List<int> bytes,
    required MediaType type,
  }) async {
    return ReporterMedia(
      id: 'media-test',
      name: fileName,
      type: type,
      uploadedAt: DateTime.now(),
      progress: 1,
    );
  }

  @override
  Future<ReporterStory> upsertStory(ReporterStory story) async {
    upserted.add(story);
    return story;
  }

  @override
  Future<ReporterStory> submitForReview(ReporterStory story) async {
    final saved = await upsertStory(story);
    return saved.copyWith(status: StoryStatus.pendingReview);
  }

  @override
  Future<ReporterStory> publishStory(String id) async {
    published.add(id);
    return ReporterStory(
      id: id,
      headline: 'Published',
      category: 'Politics',
      location: 'Guntur',
      updatedAt: DateTime.now(),
      status: StoryStatus.pendingReview,
      views: 0,
      engagement: 0,
      content: 'Published content with enough length for backend validation.',
    );
  }
}

void main() {
  group('SettingsNotifier', () {
    test('updates theme and notification preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PreferencesStorage(await SharedPreferences.getInstance());
      final notifier = SettingsNotifier(prefs);
      notifier.setTheme(ThemeMode.dark);
      notifier.setLanguage('Telugu');
      notifier.togglePush(false);
      notifier.toggleOfflineUploads(false);

      expect(notifier.state.themeMode, ThemeMode.dark);
      expect(notifier.state.language, 'Telugu');
      expect(notifier.state.pushNotifications, isFalse);
      expect(notifier.state.offlineUploads, isFalse);
    });
  });

  group('ReporterNotifier', () {
    late LocalReporterRepository repository;
    late FakeReporterApiClient api;
    late ReporterNotifier notifier;

    setUp(() {
      repository = LocalReporterRepository();
      api = FakeReporterApiClient();
      notifier = ReporterNotifier(
        localRepository: repository,
        apiClient: api,
        networkInfo: NetworkInfo(Connectivity()),
        authState: const AuthState.authenticated(
          userId: 'rep-test',
          email: 'rep@test.com',
          name: 'Test Reporter',
        ),
        loadOnInit: false,
      );
    });

    test('accepts and declines assignments', () async {
      final assignmentId = notifier.state.data.assignments
          .firstWhere((a) => a.status == AssignmentStatus.newTask)
          .id;

      await notifier.acceptAssignment(assignmentId);
      expect(
        notifier.state.data.assignments
            .firstWhere((a) => a.id == assignmentId)
            .status,
        AssignmentStatus.accepted,
      );

      await notifier.declineAssignment(assignmentId);
      expect(
        notifier.state.data.assignments
            .firstWhere((a) => a.id == assignmentId)
            .status,
        AssignmentStatus.declined,
      );
    });

    test('inserts new draft stories at the top', () async {
      final initialCount = notifier.state.data.stories.length;
      final draft = ReporterStory(
        id: 'story-999',
        headline: 'Field report draft',
        category: 'Politics',
        location: 'Guntur',
        updatedAt: DateTime.now(),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'Draft body long enough for validation requirements in API.',
      );

      await notifier.saveDraft(draft);

      expect(notifier.state.data.stories.length, initialCount + 1);
      expect(notifier.state.data.stories.first.headline, 'Field report draft');
      expect(api.upserted, hasLength(1));
    });

    test('updates existing story on saveDraft', () async {
      final existing = notifier.state.data.stories.first;
      final updated = existing.copyWith(headline: 'Updated headline');

      await notifier.saveDraft(updated);

      expect(
        notifier.state.data.stories
            .firstWhere((s) => s.id == existing.id)
            .headline,
        'Updated headline',
      );
    });

    test('submits story for review by saving draft to server', () async {
      final draft = ReporterStory(
        id: 'story-1001',
        headline: 'Ready for review',
        category: 'Sports',
        location: 'Hyderabad',
        updatedAt: DateTime.now(),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content:
            'Ready body with enough characters for backend validation rules.',
      );

      await notifier.submitStory(draft);

      expect(
        notifier.state.data.stories.first.status,
        StoryStatus.pendingReview,
      );
      expect(api.upserted, hasLength(1));
      expect(api.published, isEmpty);
    });

    test('marks all notifications as read', () {
      notifier.markNotificationsRead();
      expect(
        notifier.state.data.notifications.every((n) => n.unread == false),
        isTrue,
      );
    });

    test('prepends uploaded media items', () async {
      final initialCount = notifier.state.data.media.length;
      await notifier.addMedia(MediaType.image);
      expect(notifier.state.data.media.length, initialCount + 1);
      expect(notifier.state.data.media.first.type, MediaType.image);
    });
  });
}
