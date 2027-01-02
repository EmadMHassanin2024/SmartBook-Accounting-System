

import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';
/// يعرض بطاقة تفاصيل سطر واحد من سطور القيد المحاسبي.
class JournalDetailCard extends StatelessWidget {
  final JournalDetailModel detail;

  const JournalDetailCard({
    super.key,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final String? lineDesc = detail.description?.trim();
    final bool hasDescription = lineDesc != null && lineDesc.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoRow(
              labelKey: LanguageKeys.accountKey,
              value: detail.accountName,
              color: Colors.blue,
              isNumeric: false,
            ),
            if (hasDescription) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SmartText(
                  lineDesc,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoRow(
                    labelKey: LanguageKeys.debitKey,
                    value: detail.debit > 0
                        ? detail.debit.toStringAsFixed(2)
                        : '-',
                    color: Colors.red,
                    isNumeric: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoRow(
                    labelKey: LanguageKeys.creditKey,
                    value: detail.credit > 0
                        ? detail.credit.toStringAsFixed(2)
                        : '-',
                    color: Colors.green,
                    isNumeric: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String labelKey,
    required String value,
    required Color color,
    required bool isNumeric,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            textKey: labelKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          SmartText(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontFeatures: isNumeric ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        ],
      ),
    );
  }
}