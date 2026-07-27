import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';

class CommentInput extends ConsumerStatefulWidget {
  final String articleId;
  final VoidCallback onCommentAdded;
  final bool isReply;
  final String? replyToUser;

  const CommentInput({
    super.key,
    required this.articleId,
    required this.onCommentAdded,
    this.isReply = false,
    this.replyToUser,
  });

  @override
  ConsumerState<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends ConsumerState<CommentInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    HapticFeedback.lightImpact();
  }

  void _submitComment() {
    final content = _controller.text.trim();

    if (content.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    // Simulate API call
    Future<void>.delayed(const Duration(seconds: 1)).then((_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _controller.clear();
      widget.onCommentAdded();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.commentsAdded),
          backgroundColor: AppColors.success,
        ),
      );
    }).catchError((Object e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add comment: $e')),
      );
    });
  }

  void _cancel() {
    if (!widget.isReply) {
      Navigator.of(context).pop();
    } else {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.all(0),
      child: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isReply && widget.replyToUser != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  'Replying to ${widget.replyToUser}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.brand,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLength: 500,
              maxLines: 4,
              minLines: 1,
              onChanged: (value) {
                HapticFeedback.lightImpact();
              },
              decoration: InputDecoration(
                hintText:
                    widget.isReply ? 'Write a reply...' : 'Add a comment...',
                hintStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide(color: AppColors.outlineOf(context)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide(color: AppColors.brand),
                ),
                counter: Text(
                  '${_controller.text.length}/500',
                  style: AppTextStyles.bodyXSmall.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ),
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.isReply)
                  TextButton(
                    onPressed: _cancel,
                    child: Text(AppLocalizations.of(context)!.cancel),
                  ),
                const SizedBox(width: AppSpacing.sm),
                ElevatedButton(
                  onPressed: _submitComment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _controller.text.trim().isNotEmpty
                        ? AppColors.brand
                        : AppColors.onSurfaceMuted,
                    foregroundColor: _controller.text.trim().isNotEmpty
                        ? AppColors.onPrimary
                        : AppColors.onSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : Text(AppLocalizations.of(context)!.commentsPostComment),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
