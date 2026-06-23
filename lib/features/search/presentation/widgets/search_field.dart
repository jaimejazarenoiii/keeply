import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    this.onClear,
  });

  static const placeholder = 'Search spaces, containers, items, tags...';

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.tokens.colors;
    final radius = AppTheme.tokens.radius.md;

    return Semantics(
      textField: true,
      label: 'Search stored items',
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSubmitted(),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: placeholder,
          filled: true,
          fillColor: colors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: colors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: colors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius),
            borderSide: BorderSide(color: colors.primary, width: 2),
          ),
          prefixIcon: Icon(Icons.search, color: colors.textSecondary),
          suffixIcon: controller.text.isNotEmpty && onClear != null
              ? Semantics(
                  button: true,
                  label: 'Clear search',
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: onClear,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
