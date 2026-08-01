import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'dart:async';

import '../../../core/features/auth/auth_providers.dart';
import '../../../core/features/reporter/domain/models.dart';
import '../../../core/features/reporter/presentation/reporter_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/rich_text_editor.dart';
import '../widgets/ai_assistance_panel.dart';

// Shared Widgets

class ReporterShell extends StatelessWidget {
  const ReporterShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: shell.goBranch,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Tasks'),
          NavigationDestination(
              icon: Icon(Icons.drafts_outlined),
              selectedIcon: Icon(Icons.drafts),
              label: 'Drafts'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Stats'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
      floatingActionButton: shell.currentIndex == 0 || shell.currentIndex == 2
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/create'),
              icon: const Icon(Icons.add),
              label: const Text('Story'),
            )
          : null,
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(Space.base)});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: Space.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(Space.base, Space.lg, Space.base, Space.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

String _statusLabel(StoryStatus status) => switch (status) {
      StoryStatus.draft => 'Draft',
      StoryStatus.pendingReview => 'Pending',
      StoryStatus.approved => 'Approved',
      StoryStatus.changesRequested => 'Changes',
    };

Color _statusColor(StoryStatus status) => switch (status) {
      StoryStatus.draft => AppColors.textMuted,
      StoryStatus.pendingReview => AppColors.warning,
      StoryStatus.approved => AppColors.success,
      StoryStatus.changesRequested => AppColors.danger,
    };

String _compactNumber(int value) => NumberFormat.compact().format(value);

// ─────────────────────────────────────────────────────────────────────────────
// Screens
// ─────────────────────────────────────────────────────────────────────────────

class ReporterLoginScreen extends ConsumerStatefulWidget {
  const ReporterLoginScreen({super.key});

  @override
  ConsumerState<ReporterLoginScreen> createState() =>
      _ReporterLoginScreenState();
}

class _ReporterLoginScreenState extends ConsumerState<ReporterLoginScreen> {
  final _email = TextEditingController();
  final _otp = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Enter your work email');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await ref.read(authStateProvider.notifier).sendOtp(email);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _otpSent = ok;
      _error = ok ? null : ref.read(authStateProvider).error;
    });
  }

  Future<void> _verifyOtp() async {
    final email = _email.text.trim();
    final otp = _otp.text.trim();
    if (otp.isEmpty) {
      setState(() => _error = 'Enter the OTP sent to your email');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await ref.read(authStateProvider.notifier).verifyOtp(email, otp);
    if (!mounted) return;
    if (ok) {
      await ref.read(reporterStateProvider.notifier).loadDashboard();
    }
    setState(() {
      _loading = false;
      _error = ok ? null : ref.read(authStateProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          cacheExtent: 900,
          padding: const EdgeInsets.all(Space.xl),
          children: [
            const SizedBox(height: 56),
            const Icon(Icons.newspaper, color: AppColors.brand, size: 72),
            const SizedBox(height: Space.xl),
            Text('Reporter Desk',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: Space.sm),
            Text(
                'Sign in with your work email to file stories and manage assignments.',
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: Space.xxl),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              enabled: !_otpSent,
              decoration: const InputDecoration(
                labelText: 'Work email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            if (_otpSent) ...[
              const SizedBox(height: Space.base),
              TextField(
                controller: _otp,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'OTP',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: Space.md),
              Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: Space.xl),
            FilledButton(
              onPressed: _loading ? null : (_otpSent ? _verifyOtp : _sendOtp),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_otpSent ? 'Verify OTP' : 'Send OTP'),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewState = ref.watch(reporterStateProvider);
    final state = viewState.data;
    final unread = state.notifications.where((n) => n.unread).length;
    final pending = state.stories
        .where((s) => s.status == StoryStatus.pendingReview)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          Badge(
            isLabelVisible: unread > 0,
            label: Text(unread.toString()),
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.push('/notifications'),
            ),
          ),
          const SizedBox(width: Space.sm),
        ],
      ),
      body: ListView(
        cacheExtent: 1200,
        padding: Space.page,
        children: [
          if (viewState.isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: Space.md),
              child: LinearProgressIndicator(),
            ),
          if (viewState.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: MaterialBanner(
                content: Text(viewState.error!),
                leading: const Icon(Icons.info_outline),
                actions: [
                  TextButton(
                    onPressed: () => ref
                        .read(reporterStateProvider.notifier)
                        .loadDashboard(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          if (viewState.isOffline)
            const Padding(
              padding: EdgeInsets.only(bottom: Space.sm),
              child: Text('Offline mode',
                  style: TextStyle(color: AppColors.warning)),
            ),
          Text('Welcome, ${state.profile.name.split(' ').first}',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: Space.xs),
          Text('${state.profile.district} • ${state.profile.language}',
              style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: Space.lg),
          Row(
            children: [
              Expanded(
                  child: _MetricCard(
                      label: 'Articles',
                      value: state.profile.storiesPublished.toString(),
                      icon: Icons.article_outlined)),
              const SizedBox(width: Space.md),
              Expanded(
                  child: _MetricCard(
                      label: 'Views',
                      value: _compactNumber(state.profile.monthlyViews),
                      icon: Icons.visibility_outlined)),
            ],
          ),
          const SizedBox(height: Space.md),
          Row(
            children: [
              Expanded(
                  child: _MetricCard(
                      label: 'Rating',
                      value: state.profile.rating.toStringAsFixed(1),
                      icon: Icons.star_outline)),
              const SizedBox(width: Space.md),
              Expanded(
                  child: _MetricCard(
                      label: 'Pending',
                      value: pending.length.toString(),
                      icon: Icons.hourglass_top)),
            ],
          ),
          SectionHeader(
              title: 'Assignments',
              actionLabel: 'View all',
              onAction: () => context.go('/assignments')),
          for (final assignment in state.assignments.take(2))
            AssignmentCard(assignment: assignment),
          SectionHeader(
              title: 'Pending Review',
              actionLabel: 'Drafts',
              onAction: () => context.go('/drafts')),
          for (final story in pending)
            StoryCard(
                story: story,
                onTap: () => context.push('/create', extra: story)),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brand),
          const SizedBox(height: Space.md),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}

class AssignmentsScreen extends ConsumerWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewState = ref.watch(reporterStateProvider);
    final state = viewState.data;
    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      body: ListView(
        cacheExtent: 1200,
        padding: Space.page,
        children: [
          for (final assignment in state.assignments)
            AssignmentCard(assignment: assignment, showActions: true),
        ],
      ),
    );
  }
}

class AssignmentCard extends ConsumerWidget {
  const AssignmentCard(
      {super.key, required this.assignment, this.showActions = false});
  final Assignment assignment;
  final bool showActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(reporterStateProvider.notifier);
    final color = assignment.priority == 'High'
        ? AppColors.danger
        : assignment.priority == 'Medium'
            ? AppColors.warning
            : AppColors.info;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(label: assignment.priority, color: color),
              const Spacer(),
              Text(timeago.format(assignment.dueAt),
                  style: const TextStyle(color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: Space.md),
          Text(assignment.title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: Space.xs),
          Row(children: [
            const Icon(Icons.place_outlined,
                size: 16, color: AppColors.textMuted),
            const SizedBox(width: Space.xs),
            Text(assignment.location,
                style: const TextStyle(color: AppColors.textMuted)),
          ]),
          const SizedBox(height: Space.sm),
          Text(assignment.brief),
          if (showActions && assignment.status == AssignmentStatus.newTask) ...[
            const SizedBox(height: Space.base),
            Row(
              children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: () =>
                            notifier.declineAssignment(assignment.id),
                        child: const Text('Decline'))),
                const SizedBox(width: Space.md),
                Expanded(
                    child: FilledButton(
                        onPressed: () =>
                            notifier.acceptAssignment(assignment.id),
                        child: const Text('Accept'))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class StoryEditorScreen extends ConsumerStatefulWidget {
  const StoryEditorScreen({super.key, this.existing});
  final ReporterStory? existing;

  @override
  ConsumerState<StoryEditorScreen> createState() => _StoryEditorScreenState();
}

class _StoryEditorScreenState extends ConsumerState<StoryEditorScreen> {
  late final TextEditingController _headline;
  late final TextEditingController _content;
  late final TextEditingController _summary;
  String _category = 'Politics';
  String _location = 'Guntur';
  bool _autoSaveEnabled = true;
  DateTime? _lastSaved;
  List<String> _selectedTags = [];

  @override
  void initState() {
    super.initState();
    _headline = TextEditingController(text: widget.existing?.headline ?? '');
    _content = TextEditingController(text: widget.existing?.content ?? '');
    _summary = TextEditingController(text: widget.existing?.summary ?? '');
    _category = widget.existing?.category ?? 'Politics';
    _location = widget.existing?.location ?? 'Guntur';
    _selectedTags = widget.existing?.tags ?? [];

    // Auto-save every 30 seconds
    if (_autoSaveEnabled) {
      _startAutoSave();
    }
  }

  @override
  void dispose() {
    _headline.dispose();
    _content.dispose();
    _summary.dispose();
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  Timer? _autoSaveTimer;

  void _startAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_autoSaveEnabled && _hasChanges()) {
        _saveDraft();
      }
    });
  }

  bool _hasChanges() {
    return _headline.text.isNotEmpty || _content.text.isNotEmpty;
  }

  void _onContentChanged(String content) {
    // AI analysis could be triggered here
  }

  void _onGrammarSuggestions(String? suggestions) {
    // Handle grammar suggestions
  }

  void _onSummaryGenerated(String? summary) {
    if (summary != null && summary.isNotEmpty) {
      _summary.text = summary;
    }
  }

  void _onTagsSuggested(List<String> tags) {
    setState(() {
      _selectedTags = tags;
    });
  }

  ReporterStory _buildStory(StoryStatus status) {
    return ReporterStory(
      id: widget.existing?.id ??
          'story-${DateTime.now().millisecondsSinceEpoch}',
      headline: _headline.text.trim().isEmpty
          ? 'Untitled story'
          : _headline.text.trim(),
      summary: _summary.text.trim(),
      category: _category,
      location: _location,
      updatedAt: DateTime.now(),
      status: status,
      views: widget.existing?.views ?? 0,
      engagement: widget.existing?.engagement ?? 0,
      content: _content.text.trim(),
      tags: _selectedTags,
    );
  }

  Future<void> _saveDraft() async {
    try {
      await ref
          .read(reporterStateProvider.notifier)
          .saveDraft(_buildStory(StoryStatus.draft));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Draft saved')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save draft')),
      );
    }
  }

  Future<void> _submit() async {
    try {
      await ref
          .read(reporterStateProvider.notifier)
          .submitStory(_buildStory(StoryStatus.pendingReview));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Submitted for review')));
      context.go('/drafts');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit story')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Create Story' : 'Edit Story'),
        actions: [
          TextButton(
            onPressed: _saveDraft,
            child: Text(_lastSaved != null ? 'Saved' : 'Save'),
          ),
          TextButton(onPressed: _submit, child: const Text('Submit')),
        ],
      ),
      body: ListView(
        cacheExtent: 900,
        padding: Space.page,
        children: [
          TextField(
            controller: _headline,
            maxLength: 100,
            decoration: InputDecoration(
              labelText: 'Headline',
              hintText: 'Write a clear regional headline',
              counterText: '${_headline.text.length}/100',
            ),
          ),
          const SizedBox(height: Space.base),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    'Politics',
                    'Sports',
                    'Business',
                    'Technology',
                    'Health',
                    'Education',
                    'Environment',
                    'Lifestyle',
                    'Crime',
                    'Entertainment',
                    'Science',
                    'Weather'
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: TextFormField(
                  initialValue: _location,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'City or district',
                  ),
                  onChanged: (v) => _location = v,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.lg),
          TextField(
            controller: _summary,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Summary',
              hintText: 'Brief summary of the story (optional)',
            ),
          ),
          const SizedBox(height: Space.base),
          RichTextEditor(
            controller: _content,
            hintText:
                'Lead with verified facts. Add names, places, numbers, and attribution.',
            minLines: 12,
            maxLines: 20,
            onTextChanged: _onContentChanged,
          ),
          const SizedBox(height: Space.lg),
          AIAssistancePanel(
            content: _content.text,
            headline: _headline.text,
            category: _category,
            onGrammarSuggestions: _onGrammarSuggestions,
            onSummaryGenerated: _onSummaryGenerated,
            onTagsSuggested: _onTagsSuggested,
          ),
          const SizedBox(height: Space.lg),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              ..._selectedTags.map((tag) => Chip(
                    label: Text(tag),
                    onDeleted: () => setState(() => _selectedTags.remove(tag)),
                    backgroundColor: AppColors.brand.withValues(alpha: 0.1),
                    labelStyle: TextStyle(
                      color: AppColors.brand,
                      fontWeight: FontWeight.w500,
                    ),
                  )),
            ],
          ),
          const SizedBox(height: Space.lg),
          FilledButton.icon(
            onPressed: () => context.push('/media'),
            icon: const Icon(Icons.perm_media_outlined),
            label: const Text('Attach media'),
          ),
        ],
      ),
    );
  }
}

class MediaUploadScreen extends ConsumerWidget {
  const MediaUploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = ref.watch(reporterStateProvider).data.media;
    final notifier = ref.read(reporterStateProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Media')),
      body: ListView(
        cacheExtent: 900,
        padding: Space.page,
        children: [
          Row(
            children: [
              Expanded(
                  child: FilledButton.icon(
                      onPressed: () => notifier.addMedia(MediaType.image),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Image'))),
              const SizedBox(width: Space.md),
              Expanded(
                  child: FilledButton.tonalIcon(
                      onPressed: () => notifier.addMedia(MediaType.video),
                      icon: const Icon(Icons.videocam_outlined),
                      label: const Text('Video'))),
            ],
          ),
          const SizedBox(height: Space.lg),
          for (final item in media)
            AppCard(
              child: Row(
                children: [
                  Icon(
                      item.type == MediaType.image
                          ? Icons.image_outlined
                          : Icons.video_file_outlined,
                      color: AppColors.brand),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: Space.xs),
                        LinearProgressIndicator(value: item.progress),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Text('${(item.progress * 100).round()}%'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class DraftsScreen extends ConsumerWidget {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(reporterStateProvider).data.stories;
    return Scaffold(
      appBar: AppBar(title: const Text('Drafts & Review')),
      body: ListView(
        cacheExtent: 1200,
        padding: Space.page,
        children: [
          for (final story in stories)
            StoryCard(
                story: story,
                onTap: () => context.push('/create', extra: story)),
        ],
      ),
    );
  }
}

class StoryCard extends StatelessWidget {
  const StoryCard({super.key, required this.story, this.onTap});
  final ReporterStory story;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            StatusBadge(
                label: _statusLabel(story.status),
                color: _statusColor(story.status)),
            const Spacer(),
            Text(timeago.format(story.updatedAt),
                style: const TextStyle(color: AppColors.textMuted)),
          ]),
          const SizedBox(height: Space.md),
          Text(story.headline,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: Space.sm),
          Row(children: [
            Text(story.category,
                style: const TextStyle(color: AppColors.textMuted)),
            const Text('  •  ', style: TextStyle(color: AppColors.textMuted)),
            Text(story.location,
                style: const TextStyle(color: AppColors.textMuted)),
          ]),
        ],
      ),
    );
  }
}

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(reporterStateProvider).data.stories;
    final totalViews = stories.fold<int>(0, (sum, s) => sum + s.views);
    final avgEngagement = stories.isEmpty
        ? 0
        : stories.fold<double>(0, (sum, s) => sum + s.engagement) /
            stories.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ListView(
        cacheExtent: 900,
        padding: Space.page,
        children: [
          Row(children: [
            Expanded(
                child: _MetricCard(
                    label: 'Total views',
                    value: _compactNumber(totalViews),
                    icon: Icons.visibility_outlined)),
            const SizedBox(width: Space.md),
            Expanded(
                child: _MetricCard(
                    label: 'Engagement',
                    value: '${avgEngagement.toStringAsFixed(1)}%',
                    icon: Icons.favorite_outline)),
          ]),
          const SectionHeader(title: 'Top stories'),
          for (final story in stories.where((s) => s.views > 0))
            AppCard(
              child: Row(
                children: [
                  Expanded(
                      child: Text(story.headline,
                          style: const TextStyle(fontWeight: FontWeight.w700))),
                  Text(_compactNumber(story.views)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(reporterStateProvider).data.notifications;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => ref
                .read(reporterStateProvider.notifier)
                .markNotificationsRead(),
            child: const Text('Mark read'),
          ),
        ],
      ),
      body: ListView.separated(
        cacheExtent: 1200,
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = notifications[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  item.unread ? AppColors.brand.withValues(alpha: 0.12) : null,
              child: Icon(item.unread
                  ? Icons.mark_email_unread_outlined
                  : Icons.mail_outline),
            ),
            title: Text(item.title,
                style: TextStyle(
                    fontWeight:
                        item.unread ? FontWeight.w800 : FontWeight.w500)),
            subtitle: Text('${item.body}\n${timeago.format(item.createdAt)}'),
            isThreeLine: true,
          );
        },
      ),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(reporterStateProvider).data.profile;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings')),
        ],
      ),
      body: ListView(
        cacheExtent: 900,
        padding: Space.page,
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.brand.withValues(alpha: 0.12),
            child: Text(profile.name[0],
                style: const TextStyle(
                    fontSize: 34,
                    color: AppColors.brand,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: Space.base),
          Center(
              child: Text(profile.name,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900))),
          Center(
              child: Text('${profile.district} • ${profile.language}',
                  style: const TextStyle(color: AppColors.textMuted))),
          const SizedBox(height: Space.xl),
          AppCard(
              child: ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: const Text('Published stories'),
                  trailing: Text(profile.storiesPublished.toString()))),
          AppCard(
              child: ListTile(
                  leading: const Icon(Icons.visibility_outlined),
                  title: const Text('Monthly views'),
                  trailing: Text(_compactNumber(profile.monthlyViews)))),
          AppCard(
              child: ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: const Text('Editor rating'),
                  trailing: Text(profile.rating.toStringAsFixed(1)))),
          const SizedBox(height: Space.lg),
          FilledButton.tonalIcon(
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        cacheExtent: 900,
        padding: Space.page,
        children: [
          const Text('Appearance',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: Space.sm),
          SegmentedButton<ThemeMode>(
            selected: {settings.themeMode},
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            onSelectionChanged: (value) => notifier.setTheme(value.first),
          ),
          const SizedBox(height: Space.lg),
          SwitchListTile(
            value: settings.pushNotifications,
            onChanged: notifier.togglePush,
            title: const Text('Push notifications'),
            subtitle: const Text('Assignments, editor comments, and approvals'),
          ),
          SwitchListTile(
            value: settings.offlineUploads,
            onChanged: notifier.toggleOfflineUploads,
            title: const Text('Offline uploads'),
            subtitle: const Text('Queue media when the network is poor'),
          ),
          DropdownButtonFormField<String>(
            initialValue: settings.language,
            decoration: const InputDecoration(labelText: 'Reporting language'),
            items: const ['English', 'Hindi', 'Telugu', 'Tamil', 'Kannada']
                .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                .toList(),
            onChanged: (value) {
              if (value != null) notifier.setLanguage(value);
            },
          ),
        ],
      ),
    );
  }
}
