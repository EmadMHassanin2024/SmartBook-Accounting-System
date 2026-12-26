import 'package:flutter/material.dart';

import '../../../../../core/localization/language_keys.dart';
import '../../../../../core/widgets/app_text.dart';

class AccountsEmptyState extends StatelessWidget {
  const AccountsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: AppText(textKey: LanguageKeys.noAccountsKey),
    );
  }
}