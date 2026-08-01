import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../core/design_system/design_system.dart';

class RichTextEditor extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final int? minLines;
  final int? maxLines;
  final ValueChanged<String>? onTextChanged;

  const RichTextEditor({
    super.key,
    required this.controller,
    this.hintText,
    this.minLines = 8,
    this.maxLines = 20,
    this.onTextChanged,
  });

  @override
  ConsumerState<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends ConsumerState<RichTextEditor> {
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  bool _showFormattingToolbar = false;
  bool _isMarkdownPreview = false;

  final List<String> _markdownPreview = [
    '# Bold',
    '## Italic',
    '### Underline',
    '#### Strike-through',
    '##### List',
    '###### Quote'
  ];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _showFormattingToolbar = _focusNode.hasFocus;
    });
  }

  void _onTextChanged() {
    widget.onTextChanged?.call(widget.controller.text);
  }

  void _insertText(String text) {
    final currentText = widget.controller.text;
    final currentSelection = widget.controller.selection;

    if (currentSelection != null && currentSelection.isValid) {
      final newText = currentText.replaceRange(
        currentSelection.start,
        currentSelection.end,
        text,
      );
      widget.controller.text = newText;
      widget.controller.selection = TextSelection.fromPosition(
        TextPosition(offset: currentSelection.start + text.length),
      );
    } else {
      widget.controller.text += text;
    }

    _focusNode.requestFocus();
  }

  void _formatText(String format) {
    final currentText = widget.controller.text;
    final currentSelection = widget.controller.selection;

    if (currentSelection == null || !currentSelection.isValid) return;

    String formattedText = '';
    final selectedText =
        currentText.substring(currentSelection.start, currentSelection.end);

    switch (format) {
      case 'bold':
        formattedText = '**$selectedText**';
        break;
      case 'italic':
        formattedText = '*$selectedText*';
        break;
      case 'underline':
        formattedText = '<u>$selectedText</u>';
        break;
      case 'strike':
        formattedText = '~~$selectedText~~';
        break;
      case 'quote':
        formattedText = '> $selectedText';
        break;
      case 'list':
        formattedText = '- $selectedText';
        break;
    }

    if (formattedText.isNotEmpty) {
      final newText = currentText.replaceRange(
        currentSelection.start,
        currentSelection.end,
        formattedText,
      );
      widget.controller.text = newText;
      widget.controller.selection = TextSelection.fromPosition(
        TextPosition(offset: currentSelection.start + formattedText.length),
      );
    }

    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showFormattingToolbar)
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.outline,
                  width: 1,
                ),
              ),
              color: Theme.of(context).cardColor,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm,
                horizontal: AppSpacing.md,
              ),
              child: Row(
                children: [
                  _buildFormatButton(
                      Icons.format_bold_outlined, 'bold', 'Bold'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(
                      Icons.format_italic_outlined, 'italic', 'Italic'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(Icons.format_underlined_outlined,
                      'underline', 'Underline'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(
                      Icons.format_strikethrough_outlined, 'strike', 'Strike'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(
                      Icons.format_quote_outlined, 'quote', 'Quote'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(
                      Icons.format_list_bulleted_outlined, 'list', 'List'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(Icons.link_outlined, 'link', 'Link'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFormatButton(Icons.image_outlined, 'image', 'Image'),
                ],
              ),
            ),
          ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.outline),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              minLines: widget.minLines,
              maxLines: widget.maxLines,
              maxLines: null,
              expands: true,
              decoration: InputDecoration(
                hintText: widget.hintText,
                border: InputBorder.none,
                contentPadding: AppSpacing.pagePadding,
                hintStyle: TextStyle(
                  color: AppColors.onSurfaceMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
              style: AppTextStyles.bodyLarge,
              onChanged: (_) => _onTextChanged(),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${widget.controller.text.length} characters',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
            Row(
              children: [
                ToggleButtons(
                  isSelected: [_isMarkdownPreview],
                  onPressed: (index) {
                    setState(() => _isMarkdownPreview = !_isMarkdownPreview);
                  },
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      child: Text('Preview'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormatButton(IconData icon, String format, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => _formatText(format),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Icon(
            icon,
            color: AppColors.onSurfaceOf(context),
            size: 20,
          ),
        ),
      ),
    );
  }
}
