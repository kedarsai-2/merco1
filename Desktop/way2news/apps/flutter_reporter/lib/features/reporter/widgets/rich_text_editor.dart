import 'package:flutter/material.dart';

/// Simple multiline editor used by the reporter story form.
class RichTextEditor extends StatelessWidget {
  const RichTextEditor({
    super.key,
    required this.controller,
    this.hintText,
    this.minLines = 8,
    this.maxLines = 16,
    this.onTextChanged,
  });

  final TextEditingController controller;
  final String? hintText;
  final int minLines;
  final int maxLines;
  final ValueChanged<String>? onTextChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: 'Story body',
        hintText: hintText,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
      ),
      onChanged: onTextChanged,
    );
  }
}
