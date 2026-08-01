import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/design_system/design_system.dart';

class AIAssistancePanel extends ConsumerStatefulWidget {
  final String content;
  final String? headline;
  final String category;
  final ValueChanged<String?> onGrammarSuggestions;
  final ValueChanged<String?> onSummaryGenerated;
  final ValueChanged<List<String>> onTagsSuggested;

  const AIAssistancePanel({
    super.key,
    required this.content,
    this.headline,
    required this.category,
    required this.onGrammarSuggestions,
    required this.onSummaryGenerated,
    required this.onTagsSuggested,
  });

  @override
  ConsumerState<AIAssistancePanel> createState() => _AIAssistancePanelState();
}

class _AIAssistancePanelState extends ConsumerState<AIAssistancePanel> {
  bool _isExpanded = false;
  bool _isLoading = false;

  // Simulated AI analysis results
  List<String> _grammarSuggestions = [
    "Consider adding an expert quote in paragraph 3",
    "Avoid passive voice in the second paragraph",
    "Add specific numbers and statistics to strengthen the article",
  ];

  String? _summary;
  List<String> _suggestedTags = [];

  @override
  void initState() {
    super.initState();
    _analyzeContent();
  }

  void _analyzeContent() {
    setState(() => _isLoading = true);

    // Simulate AI analysis
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _summary = _generateSummary();
          _suggestedTags = _generateTags();

          // Notify listeners
          widget.onGrammarSuggestions(_grammarSuggestions.join('. '));
          widget.onSummaryGenerated(_summary);
          widget.onTagsSuggested(_suggestedTags);
        });
      }
    });
  }

  String _generateSummary() {
    final contentLength = widget.content.length;
    final wordCount = widget.content.split(' ').length;

    return "${widget.headline ?? 'Untitled article'} - A ${widget.category.toLowerCase()} article covering local developments in the community. Published ${DateFormat.yMMMd().format(DateTime.now())}. Estimated read time: ${((wordCount / 200) * 60).round()} seconds.";
  }

  List<String> _generateTags() {
    final tags = <String>[];

    // Category tag
    tags.add(widget.category.toLowerCase());

    // Location-related tags (simulated)
    tags.addAll(['local', 'community', 'regional']);

    // Content-based tags (analyzed from content)
    if (widget.content.toLowerCase().contains('election')) {
      tags.add('politics');
    }
    if (widget.content.toLowerCase().contains('development')) {
      tags.add('infrastructure');
    }
    if (widget.content.toLowerCase().contains('education')) {
      tags.add('education');
    }

    // Default tags
    if (tags.length < 5) {
      tags.addAll(['news', 'updates', 'latest']);
    }

    return tags.take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ExpansionPanelList(
            elevation: 0,
            expandedHeaderPadding: EdgeInsets.zero,
            materialGapSize: 0,
            expansionCallback: (index, isExpanded) {
              setState(() => _isExpanded = isExpanded);
            },
            children: [
              ExpansionPanel(
                isExpanded: _isExpanded,
                headerBuilder: (context, isExpanded) {
                  return Padding(
                    padding: AppSpacing.pagePadding,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.auto_awesome_outlined,
                                color: AppColors.success,
                                size: 18,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'AI assistance',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          'Grammar check, summary, tags',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                body: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : Padding(
                        padding: AppSpacing.pagePadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildGrammarSection(),
                            const Divider(),
                            _buildSummarySection(),
                            const Divider(),
                            _buildTagsSection(),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGrammarSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.check_circle_outlined,
              color: AppColors.success,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Grammar suggestions',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _grammarSuggestions.map((suggestion) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontSize: 16)),
                  Expanded(
                    child: Text(
                      suggestion,
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.summarize_outlined,
              color: AppColors.brand,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Auto-generated summary',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.brand.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: AppColors.brand.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            _summary ?? 'Generating summary...',
            style: AppTextStyles.bodySmall.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.label_outlined,
              color: AppColors.info,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Suggested tags',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: _suggestedTags.map((tag) {
            return FilterChip(
              label: Text(tag),
              selected: false,
              onSelected: (selected) {
                // Handle tag selection
              },
              selectedColor: AppColors.info.withValues(alpha: 0.1),
              labelStyle: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.info,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
