
import '../../../../core/packages.dart';

class LedgerAccountTile extends StatelessWidget {
  final dynamic account;
  final bool isSelected;
  final NumberFormat balanceFormat;
  final VoidCallback onTap;

  const LedgerAccountTile({
    super.key,
    required this.account,
    required this.isSelected,
    required this.balanceFormat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Colors.grey.shade200,
        ),
      ),
      child: ListTile(
        title: SmartText(
          account.accountName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppText(textKey: LanguageKeys.accountCodeKey),
            const SmartText(': '),
            SmartText(account.accountCode),
          ],
        ),
        trailing: SmartText(
          balanceFormat.format(account.currentBalance),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: account.currentBalance >= 0 ? Colors.green : Colors.red,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}