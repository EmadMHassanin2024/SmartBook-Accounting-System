import '../../../../core/packages.dart';
import '../export-Trail balance.dart';
import 'package:data_table_2/data_table_2.dart';

class TrialBalanceTable extends StatelessWidget {
  final List<TrialBalanceItem> items;
  final void Function(TrialBalanceItem item)? onRowTap;

  static final NumberFormat _numberFormat = NumberFormat('#,##0.00');
  static const TextStyle _headerStyle = TextStyle(fontWeight: FontWeight.bold);
  static const TextStyle _numericStyle = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  const TrialBalanceTable({
    super.key,
    required this.items,
    this.onRowTap,
  });

  DataCell _buildAmountCell(double amount) {
    return DataCell(
      SmartText(
        _numberFormat.format(amount),
        style: _numericStyle,
      ),
    );
  }

  DataRow _buildRow(TrialBalanceItem item) {
    final hasTapAction = onRowTap != null;

    return DataRow(
      onSelectChanged: hasTapAction ? (_) => onRowTap!(item) : null,
      cells: [
        DataCell(SmartText(item.accountCode)),
        DataCell(
          Row(
            children: [
              Expanded(
                child: SmartText(
                  item.accountName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (hasTapAction)
                Icon(
                  Icons.chevron_left,
                  size: 18,
                  color: Colors.grey.shade500,
                ),
            ],
          ),
        ),
        _buildAmountCell(item.totalDebit),
        _buildAmountCell(item.totalCredit),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: AppText(textKey: LanguageKeys.noDataKey),
      );
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: DataTable2(
          columnSpacing: 12,
          horizontalMargin: 12,
          minWidth: 520,
          headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
          columns: const [
            DataColumn2(
              label: AppText(
                textKey: LanguageKeys.codeKey,
                style: _headerStyle,
              ),
            ),
            DataColumn2(
              label: AppText(
                textKey: LanguageKeys.accountKey,
                style: _headerStyle,
              ),
            ),
            DataColumn2(
              numeric: true,
              label: AppText(
                textKey: LanguageKeys.totalDebitKey,
                style: _headerStyle,
              ),
            ),
            DataColumn2(
              numeric: true,
              label: AppText(
                textKey: LanguageKeys.totalCreditKey,
                style: _headerStyle,
              ),
            ),
          ],
          rows: items.map(_buildRow).toList(),
        ),
      ),
    );
  }
}