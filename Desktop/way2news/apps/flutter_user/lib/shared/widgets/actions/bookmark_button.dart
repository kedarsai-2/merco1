import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/design_system/design_system.dart';

/// Animated bookmark toggle button with haptic feedback.
class BookmarkButton extends StatefulWidget {
  const BookmarkButton({
    super.key,
    required this.isBookmarked,
    required this.onToggle,
    this.compact = false,
  });

  final bool isBookmarked;
  final ValueChanged<bool> onToggle;
  final bool compact;

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton>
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
    _scale = Tween<double>(begin: 1, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    if (widget.isBookmarked) _controller.value = 1;
  }

  @override
  void didUpdateWidget(BookmarkButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isBookmarked && !oldWidget.isBookmarked) {
      _controller.forward().then((_) => _controller.reverse());
    }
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
    widget.onToggle(!widget.isBookmarked);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.compact ? 36.0 : AppTouchTarget.iconButton;
    final icon =
        widget.isBookmarked ? AppIcons.bookmarkFilled : AppIcons.bookmark;
    final color =
        widget.isBookmarked ? AppColors.brand : AppColors.onSurfaceMuted;

    return Semantics(
      button: true,
      toggled: widget.isBookmarked,
      label: widget.isBookmarked ? 'Remove bookmark' : 'Bookmark',
      child: ScaleTransition(
        scale: AppMotion.reduceMotion(context)
            ? const AlwaysStoppedAnimation(1)
            : _scale,
        child: SizedBox(
          width: size,
          height: size,
          child: IconButton(
            icon: Icon(icon, color: color),
            onPressed: _handleTap,
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}
