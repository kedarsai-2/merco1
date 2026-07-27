import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Expandable AI-generated summary card for article detail screens.
class AiSummaryCard extends StatefulWidget {
  const AiSummaryCard({
    super.key,
    required this.summary,
    this.onRegenerate,
  });

  final String summary;
  final VoidCallback? onRegenerate;

  @override
  State<AiSummaryCard> createState() => _AiSummaryCardState();
}

class _AiSummaryCardState extends State<AiSummaryCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      variant: AppCardVariant.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: AppRadius.card,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: isDark ? 0.2 : 0.1),
                    borderRadius: AppRadius.chip,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'AI Summary',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.onSurfaceOf(context),
                    ),
                  ),
                ),
                if (widget.onRegenerate != null)
                  IconButton(
                    icon: const Icon(AppIcons.refresh, size: 20),
                    onPressed: widget.onRegenerate,
                    tooltip: 'Regenerate summary',
                  ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: AppMotion.duration(context, AppDurations.fast),
                  child: Icon(
                    Icons.expand_more_rounded,
                    color: AppColors.onSurfaceSecondaryOf(context),
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Text(
                widget.summary,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                  height: 1.6,
                ),
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AppMotion.duration(context, AppDurations.base),
          ),
        ],
      ),
    );
  }
}
