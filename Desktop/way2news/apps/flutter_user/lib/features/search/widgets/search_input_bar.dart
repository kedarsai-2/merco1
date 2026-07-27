import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';

class SearchInputBar extends StatelessWidget {
  const SearchInputBar({
    super.key,
    required this.controller,
    required this.onQueryChanged,
    required this.onSearchSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClear;

  void _submit(String value) {
    final query = value.trim();
    if (query.isNotEmpty) {
      onSearchSubmitted(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      label: 'Search news',
      hint: 'Search topics, districts, or headlines',
      semanticLabel: 'Search news input',
      prefixIcon: AppIcons.search,
      suffixIcon: controller.text.trim().isEmpty ? null : Icons.clear_rounded,
      onSuffixTap: onClear,
      textInputAction: TextInputAction.search,
      keyboardType: TextInputType.text,
      autocorrect: true,
      onChanged: onQueryChanged,
      onSubmitted: _submit,
      helperText: 'Type in English, Telugu, or both.',
    );
  }
}
