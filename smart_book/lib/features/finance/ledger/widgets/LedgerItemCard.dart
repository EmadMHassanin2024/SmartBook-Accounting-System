import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import '../models/ledger_transaction_model.dart';

class LedgerItemCard extends StatelessWidget {
  final LedgerTransaction transaction;

  const LedgerItemCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final lang = AppLocalizations.of(context);

    final String noContraAccountText = lang?.noContraAccount ?? 'بدون حساب مقابل';
    final String dateLabelText = lang?.dateLabel ?? 'التاريخ';
    final String debitLabelText = lang?.debitLabel ?? 'مدين';
    final String creditLabelText = lang?.creditLabel ?? 'دائن';
    final String balanceLabelText = lang?.balanceLabel ?? 'الرصيد';

    final String contraName = transaction.contraAccountName.trim().isEmpty
        ? noContraAccountText
        : transaction.contraAccountName.trim();
    final String desc = transaction.description.trim();
    final String dateText =
    transaction.date.toIso8601String().substring(0, 10);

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    contraName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '#${transaction.entryId}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                desc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildInfo(dateLabelText, dateText),
                if (transaction.debit > 0)
                  _buildAmount(
                    debitLabelText,
                    transaction.debit,
                    Colors.green,
                  ),
                if (transaction.credit > 0)
                  _buildAmount(
                    creditLabelText,
                    transaction.credit,
                    Colors.red,
                  ),
                _buildAmount(
                  balanceLabelText,
                  transaction.runningBalance,
                  primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildAmount(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(
          value.toStringAsFixed(2),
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
}