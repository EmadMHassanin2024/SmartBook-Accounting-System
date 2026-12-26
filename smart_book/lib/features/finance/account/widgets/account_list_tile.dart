import 'package:flutter/material.dart';

import '../../../../../core/widgets/smart_text.dart';

import '../../accounting/models/account_model.dart';

class AccountListTile extends StatelessWidget {
  final AccountModel account;
  final VoidCallback onTap;

  const AccountListTile({
    super.key,
    required this.account,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isNegative = account.currentBalance < 0;

    return ListTile(
      title: SmartText(
        account.accountName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: SmartText('النوع: ${account.accountType}'),
      trailing: Directionality(
        textDirection: TextDirection.ltr,
        child: SmartText(
          account.currentBalance.toStringAsFixed(2),
          style: TextStyle(
            color: isNegative ? Colors.red : Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}