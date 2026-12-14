import 'package:flutter/material.dart';
import 'package:smart_book/core/localization/language_keys.dart';
import 'package:smart_book/core/widgets/app_text.dart';

Future<bool> showDeleteJournalDialog(BuildContext context) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const AppText(textKey: LanguageKeys.confirmDeleteKey),
        content: const AppText(textKey: LanguageKeys.areYouSureDeleteKey),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const AppText(textKey: LanguageKeys.cancelKey),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const AppText(
              textKey: LanguageKeys.deleteKey,
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    },
  );

  return confirmed == true;
}