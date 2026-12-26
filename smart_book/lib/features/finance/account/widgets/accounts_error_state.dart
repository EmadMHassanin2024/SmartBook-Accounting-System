import 'package:flutter/material.dart';

import '../../../../../core/localization/language_keys.dart';
import '../../../../../core/widgets/app_text.dart';
import '../../../../../core/widgets/smart_text.dart';

class AccountsErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AccountsErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SmartText(
              'خطأ: $message',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const AppText(textKey: LanguageKeys.retry),
            ),
          ],
        ),
      ),
    );
  }
}