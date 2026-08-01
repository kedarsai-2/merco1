import '../domain/models.dart';

class LocalReporterRepository {
  ReporterState seed() {
    final now = DateTime.now();
    return ReporterState(
      profile: const ReporterProfile(
        id: 'rep-001',
        name: 'Ananya Rao',
        district: 'Guntur',
        language: 'Telugu',
        storiesPublished: 184,
        monthlyViews: 1240000,
        rating: 4.8,
      ),
      assignments: [
        Assignment(
          id: 'asg-001',
          title: 'Ground report: canal repair progress after cabinet package',
          location: 'Tenali, Guntur',
          dueAt: now.add(const Duration(hours: 5)),
          priority: 'High',
          status: AssignmentStatus.newTask,
          brief: 'Collect visuals, farmer quotes, and local official response.',
        ),
        Assignment(
          id: 'asg-002',
          title: 'Interview local health officer on heatwave readiness',
          location: 'Vijayawada',
          dueAt: now.add(const Duration(days: 1, hours: 2)),
          priority: 'Medium',
          status: AssignmentStatus.accepted,
          brief: 'Verify cooling-center list and emergency contact details.',
        ),
        Assignment(
          id: 'asg-003',
          title: 'Market price update from wholesale vegetable mandi',
          location: 'Nallapadu Market',
          dueAt: now.add(const Duration(days: 2)),
          priority: 'Low',
          status: AssignmentStatus.newTask,
          brief:
              'Capture price board and trader quotes for 5 major vegetables.',
        ),
      ],
      stories: [
        ReporterStory(
          id: 'story-001',
          headline:
              'Farmers welcome irrigation plan but demand village-level schedule',
          category: 'Politics',
          location: 'Guntur',
          updatedAt: now.subtract(const Duration(hours: 2)),
          status: StoryStatus.pendingReview,
          views: 0,
          engagement: 0,
          content: 'Farmers in Guntur district welcomed the package...',
        ),
        ReporterStory(
          id: 'story-002',
          headline: 'Cooling centres mapped ahead of expected heatwave',
          category: 'Health',
          location: 'Vijayawada',
          updatedAt: now.subtract(const Duration(days: 1)),
          status: StoryStatus.approved,
          views: 88000,
          engagement: 7.2,
          content: 'Municipal officials said ward-level cooling centres...',
        ),
        ReporterStory(
          id: 'story-003',
          headline: 'Mandi traders report improved tomato arrivals',
          category: 'Business',
          location: 'Nallapadu',
          updatedAt: now.subtract(const Duration(hours: 8)),
          status: StoryStatus.draft,
          views: 0,
          engagement: 0,
          content: 'Tomato arrivals improved on Tuesday...',
        ),
      ],
      media: [
        ReporterMedia(
          id: 'm1',
          name: 'canal-site-wide.jpg',
          type: MediaType.image,
          uploadedAt: now.subtract(const Duration(hours: 2)),
          progress: 1,
        ),
        ReporterMedia(
          id: 'm2',
          name: 'farmer-interview.mp4',
          type: MediaType.video,
          uploadedAt: now.subtract(const Duration(hours: 3)),
          progress: 0.64,
        ),
      ],
      notifications: [
        ReporterNotification(
          id: 'n1',
          title: 'Editor requested one quote',
          body: 'Add a district official quote to the irrigation story.',
          createdAt: now.subtract(const Duration(minutes: 28)),
          unread: true,
        ),
        ReporterNotification(
          id: 'n2',
          title: 'Assignment accepted',
          body: 'Heatwave readiness interview due tomorrow.',
          createdAt: now.subtract(const Duration(hours: 3)),
          unread: false,
        ),
      ],
    );
  }
}
