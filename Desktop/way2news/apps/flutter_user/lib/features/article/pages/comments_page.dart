import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/widgets/widgets.dart';

class CommentsPage extends ConsumerStatefulWidget {
  const CommentsPage({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends ConsumerState<CommentsPage> {
  final _composerFocusNode = FocusNode();

  @override
  void dispose() {
    _composerFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articleId = widget.articleId;
    final state = ref.watch(commentsProvider(articleId));
    final notifier = ref.read(commentsProvider(articleId).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          state.comments.isEmpty
              ? 'Comments'
              : '${state.comments.length} Comments',
        ),
      ),
      body: Column(
        children: [
          if (state.error != null && state.comments.isNotEmpty)
            AppErrorBanner(message: state.error!),
          Expanded(
            child: state.isLoading
                ? const AppLoadingView()
                : state.error != null && state.comments.isEmpty
                    ? AppErrorView(
                        message: state.error!,
                        onRetry: notifier.load,
                      )
                    : state.comments.isEmpty
                        ? AppEmptyStates.comments(
                            onAdd: _composerFocusNode.requestFocus,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: state.comments.length,
                            itemBuilder: (context, index) {
                              final comment = state.comments[index];
                              return CommentTile(comment: comment);
                            },
                          ),
          ),
        ],
      ),
      bottomNavigationBar: CommentInputBar(
        isSubmitting: state.isPosting,
        onSubmit: notifier.post,
        focusNode: _composerFocusNode,
      ),
    );
  }
}
