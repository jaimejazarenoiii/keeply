import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/shared/widgets/app_button.dart';

class SearchErrorView extends StatelessWidget {
  const SearchErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.error_outline,
          size: 48,
          color: AppTheme.tokens.colors.error,
        ),
        SizedBox(height: spacing.md),
        Text(message, textAlign: TextAlign.center),
        SizedBox(height: spacing.lg),
        AppButton(label: 'Retry', onPressed: onRetry),
      ],
    );
  }
}
