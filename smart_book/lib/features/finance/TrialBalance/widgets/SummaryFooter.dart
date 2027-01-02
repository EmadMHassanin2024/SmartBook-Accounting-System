import '../../../../core/packages.dart';
import 'package:smart_book/features/finance/trialBalance/export-Trail balance.dart';

class SummaryFooter extends StatelessWidget {
  final List<TrialBalanceItem> items;

  const SummaryFooter({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,##0.00');
    final totalDebit = items.fold<double>(0.0, (sum, item) => sum + item.totalDebit);
    final totalCredit = items.fold<double>(0.0, (sum, item) => sum + item.totalCredit);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: _SummaryItem(
              titleKey: LanguageKeys.totalDebitKey,
              value: numberFormat.format(totalDebit),
              color: Colors.green.shade700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryItem(
              titleKey: LanguageKeys.totalCreditKey,
              value: numberFormat.format(totalCredit),
              color: Colors.red.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String titleKey;
  final String value;
  final Color color;

  const _SummaryItem({
    required this.titleKey,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(
          textKey: titleKey,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        SmartText(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}