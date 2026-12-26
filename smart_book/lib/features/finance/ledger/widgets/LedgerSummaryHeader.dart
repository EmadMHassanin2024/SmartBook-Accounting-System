// لعرض الإجماليات والرصيد

import '../../../../core/localization/language_keys.dart';
import '../../../../core/packages.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/smart_text.dart';
import '../logic/LedgerState.dart';

class LedgerSummaryHeader extends StatelessWidget {
  final LedgerLoaded state;

  const LedgerSummaryHeader({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final double totalDebit = state.transactions.fold(
      0.0,
          (sum, item) => sum + item.debit,
    );
    final double totalCredit = state.transactions.fold(
      0.0,
          (sum, item) => sum + item.credit,
    );
    final double closingBalance = state.transactions.isNotEmpty
        ? state.transactions.last.runningBalance
        : state.openingBalance;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetric(
                  labelKey: LanguageKeys.totalDebitKey,
                  value: totalDebit,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetric(
                  labelKey: LanguageKeys.totalCreditKey,
                  value: totalCredit,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText(
                textKey: LanguageKeys.finalBalanceLabelKey,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SmartText(
                closingBalance.toStringAsFixed(2),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: closingBalance >= 0 ? Colors.green : Colors.red,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric({
    required String labelKey,
    required double value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            textKey: labelKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 2),
          SmartText(
            value.toStringAsFixed(2),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}