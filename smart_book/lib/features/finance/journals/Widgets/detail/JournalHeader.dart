

import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';
/// يعرض رأس القيد المحاسبي وحالة التوازن والنشاط والمرجع وإجماليات المدين والدائن.
class JournalHeader extends StatelessWidget {
  final String description;
  final String? businessModule;
  final String? referenceNo;
  final double totalDebit;
  final double totalCredit;

  const JournalHeader({
    super.key,
    required this.description,
    this.businessModule,
    this.referenceNo,
    required this.totalDebit,
    required this.totalCredit,
  });

  bool get _isBalanced => (totalDebit - totalCredit).abs() < 0.01;

  @override
  Widget build(BuildContext context) {
    final String? cleanModule = businessModule?.trim();
    final String? cleanRef = referenceNo?.trim();
    final bool hasModule = cleanModule != null && cleanModule.isNotEmpty;
    final bool hasRef = cleanRef != null && cleanRef.isNotEmpty;
    final Color balanceColor = _isBalanced ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: SmartText(
                    description,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: balanceColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText(
                    textKey: _isBalanced
                        ? LanguageKeys.balancedKey
                        : LanguageKeys.unbalancedKey,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: balanceColor,
                    ),
                  ),
                ),
              ],
            ),
            if (hasModule || hasRef) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (hasModule)
                    Chip(
                      avatar: const Icon(Icons.storefront_outlined, size: 16),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppText(textKey: LanguageKeys.activity),
                          SmartText(': $cleanModule'),
                        ],
                      ),
                    ),
                  if (hasRef)
                    Chip(
                      avatar: const Icon(Icons.tag, size: 16),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppText(textKey: LanguageKeys.referenceNoKey),
                          SmartText(': $cleanRef'),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    titleKey: LanguageKeys.totalDebitKey,
                    value: totalDebit.toStringAsFixed(2),
                    icon: Icons.arrow_downward,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    titleKey: LanguageKeys.totalCreditKey,
                    value: totalCredit.toStringAsFixed(2),
                    icon: Icons.arrow_upward,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}