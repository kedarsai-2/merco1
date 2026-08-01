import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import 'comment_card.dart';
import 'comment_input.dart';

class CommentThread extends ConsumerStatefulWidget {
  final String articleId;
  final String? initialReplyToUser;

  /// When true the widget renders its own [Scaffold] and [AppBar].
  /// When false it renders only the body, so it can be embedded inside a
  /// parent page that already provides a [Scaffold] without producing a
  /// nested-Scaffold layout bug.
  final bool isFullPage;

  const CommentThread({
    super.key,
    required this.articleId,
    this.initialReplyToUser,
    this.isFullPage = true,
  });

  @override
  ConsumerState<CommentThread> createState() => _CommentThreadState();
}

class _CommentThreadState extends ConsumerState<CommentThread> {
  final Set<String> _likedInFlight = <String>{};
  final Set<String> _likePendingDelete = <String>{};

  @override
  Widget build(BuildContext context) {
    final body = _buildContent();
    if (!widget.isFullPage) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_outlined),
        ),
      ),
      body: body,
    );
  }

  Widget _buildContent() {
    final auth = ref.watch(authStateProvider);
    final currentUserName = auth.user?.name ?? 'Anonymous';

    return Column(
      children: [
        Padding(
          padding: AppSpacing.pagePadding,
          child: ElevatedButton.icon(
            onPressed: () => _showInputBottomSheet(),
            icon: const Icon(Icons.add_comment_outlined),
            label: const Text('Add Comment'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await Future<void>.delayed(const Duration(milliseconds: 600));
            },
            child: _MockCommentsView(
              authorName: currentUserName,
              onLike: _handleLike,
              onReply: (id, authorName) => _showInputBottomSheet(
                replyToUser: authorName,
              ),
              onReport: _handleReport,
            ),
          ),
        ),
      ],
    );
  }

  void _handleLike(String commentId) {
    if (_likedInFlight.contains(commentId)) return;
    setState(() {
      _likedInFlight.add(commentId);
      _likePendingDelete.add(commentId);
    });
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _likedInFlight.remove(commentId);
        _likePendingDelete.remove(commentId);
      });
    });
  }

  void _showInputBottomSheet({String? replyToUser}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        ),
        child: CommentInput(
          articleId: widget.articleId,
          onCommentAdded: () => Navigator.of(context).pop(),
          isReply: replyToUser != null,
          replyToUser: replyToUser,
        ),
      ),
    );
  }

  void _handleReport(String commentId) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Comment'),
        content: const Text('Are you sure you want to report this comment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Comment reported successfully'),
                  backgroundColor: AppColors.warning,
                ),
              );
            },
            child: const Text('Report'),
          ),
        ],
      ),
    );
  }
}

/// Standalone list+detail state container. Decoupled from the Scaffold so it
/// can be reused inside parent pages.
class _MockCommentsView extends StatelessWidget {
  const _MockCommentsView({
    required this.authorName,
    required this.onLike,
    required this.onReply,
    required this.onReport,
  });

  final String authorName;
  final void Function(String commentId) onLike;
  final void Function(String commentId, String authorName) onReply;
  final void Function(String commentId) onReport;

  @override
  Widget build(BuildContext context) {
    final comments = <Map<String, dynamic>>[
      {
        'id': '1',
        'authorName': 'Ramesh Kumar',
        'content':
            'Great article! This is exactly what we need to know about the situation.',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 30)),
        'likes': 15,
        'isLiked': false,
        'isAuthor': false,
        'isModerated': false,
        'parentId': null,
      },
      {
        'id': '2',
        'authorName': 'Sita Patel',
        'content':
            'I agree with Ramesh. However, I think we should also consider the economic impact.',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 25)),
        'likes': 8,
        'isLiked': false,
        'isAuthor': false,
        'isModerated': false,
        'parentId': '1',
      },
      {
        'id': '3',
        'authorName': 'Government Reporter',
        'content':
            'Thank you for the feedback. We will be covering the economic impact in our next article.',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 20)),
        'likes': 25,
        'isLiked': false,
        'isAuthor': true,
        'isModerated': false,
        'parentId': null,
      },
    ];

    if (comments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Center(child: Text('Be the first to comment.')),
        ],
      );
    }

    return ListView.separated(
      cacheExtent: 1200,
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      itemCount: comments.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final comment = comments[index];
        final parentId = comment['parentId'] as String?;
        final isReply = parentId != null;
        return Padding(
          padding: EdgeInsets.only(left: isReply ? AppSpacing.lg : 0),
          child: CommentCard(
            id: comment['id'] as String,
            authorName: comment['authorName'] as String,
            content: comment['content'] as String,
            timestamp: comment['timestamp'] as DateTime,
            likes: comment['likes'] as int,
            isLiked: comment['isLiked'] as bool,
            isAuthor: comment['isAuthor'] as bool,
            isModerated: comment['isModerated'] as bool,
            onLike: () => onLike(comment['id'] as String),
            onReply: () => onReply(comment['id'] as String, comment['authorName'] as String),
            onReport: () => onReport(comment['id'] as String),
          ),
        );
      },
    );
  }
}
