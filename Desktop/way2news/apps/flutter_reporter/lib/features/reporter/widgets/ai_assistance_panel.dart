import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Lightweight AI assist panel (grammar/summary suggestions) for reporters.
class AIAssistancePanel extends StatelessWidget {
  const AIAssistancePanel({
    super.key,
    required this.content,
    required this.headline,
    required this.category,
    this.onGrammarSuggestions,
    this.onSummaryGenerated,
    this.onTagsSuggested,
  });

  final String content;
  final String headline;
  final String category;
  final ValueChanged<String?>? onGrammarSuggestions;
  final ValueChanged<String?>? onSummaryGenerated;
  final ValueChanged<List<String>>? onTagsSuggested;

  @override
  Widget build(BuildContext context) {
    if (content.trim().length < 40) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.base),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Writing assist',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: () => onSummaryGenerated?.call(
                    content.length > 120 ? content.substring(0, 120) : content,
                  ),
                  icon: const Icon(Icons.summarize_outlined, size: 18),
                  label: const Text('Suggest summary'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onTagsSuggested?.call([category, 'local']),
                  icon: const Icon(Icons.label_outline, size: 18),
                  label: const Text('Suggest tags'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
