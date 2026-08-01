import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/design_system/design_system.dart';

/// Animated like button with optional count label.
class LikeButton extends StatefulWidget {
  const LikeButton({
    super.key,
    required this.isLiked,
    required this.count,
    required this.onToggle,
    this.compact = false,
    this.showCount = true,
  });

  final bool isLiked;
  final int count;
  final ValueChanged<bool> onToggle;
  final bool compact;
  final bool showCount;

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.micro,
    );
    _scale = Tween<double>(begin: 1, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    if (!AppMotion.reduceMotion(context)) {
      _controller.forward().then((_) => _controller.reverse());
    }
    widget.onToggle(!widget.isLiked);
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.isLiked ? AppIcons.likeFilled : AppIcons.like;
    final color = widget.isLiked ? AppColors.brand : AppColors.onSurfaceMuted;

    return Semantics(
      button: true,
      toggled: widget.isLiked,
      label: widget.isLiked ? 'Unlike' : 'Like',
      child: AppMotion.scaleTap(
        onTap: _handleTap,
        child: ScaleTransition(
          scale: AppMotion.reduceMotion(context)
              ? const AlwaysStoppedAnimation(1)
              : _scale,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? AppSpacing.xs : AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: widget.compact ? 20 : 24, color: color),
                if (widget.showCount && widget.count > 0) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    _formatCount(widget.count),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onSurfaceSecondaryOf(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
