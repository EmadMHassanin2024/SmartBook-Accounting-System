import '../../../../core/packages.dart';
import '../ledger_exports.dart';
import '../models/ledger_transaction_model.dart';

class LedgerItemCard extends StatelessWidget {
  final LedgerTransaction transaction;

  static final NumberFormat _amountFormat = NumberFormat('#,##0.00');
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static const TextStyle _labelStyle = TextStyle(fontSize: 10, color: Colors.grey);
  static const TextStyle _tabularValueStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle _contraTitleStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  const LedgerItemCard({
    super.key,
    required this.transaction,
  });

  Widget _buildHeader(String trimmedContra) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: trimmedContra.isEmpty
              ?  const AppText(
            textKey: LanguageKeys.noContraAccountKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _contraTitleStyle,
          )
              : SmartText(
            trimmedContra,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _contraTitleStyle,
          ),
        ),
        const SizedBox(width: 8),
        SmartText(
          '#${transaction.entryId}',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildInfo(String labelKey, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(textKey: labelKey, style: _labelStyle),
        SmartText(value, style: _tabularValueStyle),
      ],
    );
  }

  Widget _buildAmount(String labelKey, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AppText(textKey: labelKey, style: _labelStyle),
        SmartText(
          _amountFormat.format(value),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildFooterWrap(Color primaryColor, String dateText) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildInfo(LanguageKeys.dateLabelKey, dateText),
        if (transaction.debit > 0)
          _buildAmount(
            LanguageKeys.debitLabelKey,
            transaction.debit,
            Colors.green,
          ),
        if (transaction.credit > 0)
          _buildAmount(
            LanguageKeys.creditLabelKey,
            transaction.credit,
            Colors.red,
          ),
        _buildAmount(
          LanguageKeys.balanceLabelKey,
          transaction.runningBalance,
          primaryColor,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final trimmedContra = transaction.contraAccountName.trim();
    final desc = transaction.description.trim();
    final dateText = _dateFormat.format(transaction.date);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(trimmedContra),
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 6),
              SmartText(
                desc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
            const SizedBox(height: 12),
            _buildFooterWrap(primaryColor, dateText),
          ],
        ),
      ),
    );
  }
}