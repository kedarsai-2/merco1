import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design_system/design_system.dart';

class SearchInputBar extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final Function(String) onQueryChanged;
  final Function(String) onSearchSubmitted;
  final Function() onClear;

  const SearchInputBar({
    super.key,
    required this.controller,
    required this.onQueryChanged,
    required this.onSearchSubmitted,
    required this.onClear,
  });

  @override
  ConsumerState<SearchInputBar> createState() => _SearchInputBarState();
}

class _SearchInputBarState extends ConsumerState<SearchInputBar> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _hasFocus = _focusNode.hasFocus;
    });
  }

  void _clearSearch() {
    // H7: always dismiss the keyboard before swapping routes.
    if (mounted) FocusScope.of(context).unfocus();
    widget.controller.clear();
    widget.onClear();
  }

  void _submitSearch() {
    if (widget.controller.text.trim().isNotEmpty) {
      // H7: dismiss the keyboard so it doesn't hang over the destination
      // route while the new page is animating in.
      if (mounted) FocusScope.of(context).unfocus();
      widget.onSearchSubmitted(widget.controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: _hasFocus ? AppColors.surface : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _hasFocus ? AppColors.brand : AppColors.outlineOf(context),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () =>
                    FocusScope.of(context).requestFocus(_focusNode),
                icon: Icon(
                  Icons.search_outlined,
                  color: _hasFocus ? AppColors.brand : AppColors.onSurfaceMuted,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  onChanged: (value) {
                    widget.onQueryChanged(value);
                  },
                  onSubmitted: (_) => _submitSearch(),
                  decoration: InputDecoration(
                    hintText: 'Search news, topics, locations...',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              if (widget.controller.text.isNotEmpty)
                IconButton(
                  onPressed: _clearSearch,
                  icon: Icon(
                    Icons.clear_outlined,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              if (widget.controller.text.isNotEmpty)
                IconButton(
                  onPressed: _submitSearch,
                  icon: Icon(
                    Icons.arrow_forward_outlined,
                    color: AppColors.brand,
                  ),
                ),
            ],
          ),
        ),
        if (widget.controller.text.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  // H7: chip taps also need to dismiss the keyboard.
                  if (mounted) FocusScope.of(context).unfocus();
                  widget.onSearchSubmitted('Politics');
                },
                child: Text('Politics', style: AppTextStyles.bodySmall),
              ),
              TextButton(
                onPressed: () {
                  if (mounted) FocusScope.of(context).unfocus();
                  widget.onSearchSubmitted('Sports');
                },
                child: Text('Sports', style: AppTextStyles.bodySmall),
              ),
              TextButton(
                onPressed: () {
                  if (mounted) FocusScope.of(context).unfocus();
                  widget.onSearchSubmitted('Technology');
                },
                child: Text('Technology', style: AppTextStyles.bodySmall),
              ),
              TextButton(
                onPressed: () {
                  if (mounted) FocusScope.of(context).unfocus();
                  widget.onSearchSubmitted('Weather');
                },
                child: Text('Weather', style: AppTextStyles.bodySmall),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
