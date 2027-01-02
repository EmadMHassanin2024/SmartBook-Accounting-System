import '../../../../core/packages.dart';
import '../../widgets/CommonReportFooter.dart';
import '../export-Trail balance.dart';
import 'BalanceStatusBadge.dart';
import 'TrialBalanceTable.dart';

class TrialBalanceLoadedView extends StatelessWidget {
  final List<TrialBalanceItem> items;

  static final NumberFormat _numberFormat = NumberFormat('#,##0.00');

  const TrialBalanceLoadedView({
    super.key,
    required this.items,
  });

  double _sumBy(double Function(TrialBalanceItem item) selector) {
    return items.fold<double>(0, (sum, item) => sum + selector(item));
  }

  Map<String, dynamic> _buildTotalEntry({
    required String textKey,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return {
      'title': AppText(textKey: textKey),
      'value': _numberFormat.format(amount),
      'color': color,
      'icon': icon,
    };
  }

  @override
  Widget build(BuildContext context) {
    final totalDebit = _sumBy((item) => item.totalDebit);
    final totalCredit = _sumBy((item) => item.totalCredit);
    final difference = (totalDebit - totalCredit).abs();

    return Column(
      children: [
        BalanceStatusBadge(
          difference: difference,
          numberFormat: _numberFormat,
        ),
        Expanded(
          child: TrialBalanceTable(
            items: items,
            onRowTap: (item) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: SmartText('${item.accountCode} - ${item.accountName}'),
                    duration: const Duration(seconds: 2),
                  ),
                );
            },
          ),
        ),
        CommonReportFooter(
          totals: [
            _buildTotalEntry(
              textKey: LanguageKeys.totalDebitKey,
              amount: totalDebit,
              color: Colors.green,
              icon: Icons.arrow_downward,
            ),
            _buildTotalEntry(
              textKey: LanguageKeys.totalCreditKey,
              amount: totalCredit,
              color: Colors.red,
              icon: Icons.arrow_upward,
            ),
          ],
        ),
      ],
    );
  }
}