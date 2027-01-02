
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';
import '../detail/journal_card_menu_button.dart';



/// يعرض بطاقة قيد محاسبي واحدة مع بياناته الأساسية وخيارات العرض والحذف.
class JournalCardWidget extends StatelessWidget {
  final JournalModel journal;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const JournalCardWidget({
    super.key,
    required this.journal,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String moduleTag = journal.cleanModuleTag;
    final bool isSales = journal.isSalesEntry;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        title: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppText(
                          textKey: LanguageKeys.journalEntryNumberKey,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Flexible(
                          child: SmartText(
                            ' #${journal.entryId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  JournalCardBadge(isSales: isSales),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SmartText(
              journal.totalDebit.toStringAsFixed(2),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SmartText(
                journal.description,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade800,
                ),
              ),
              if (moduleTag.isNotEmpty) ...[
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.business_outlined,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 5),
                    const AppText(
                      textKey: LanguageKeys.activity,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Expanded(
                      child: SmartText(
                        ': $moduleTag',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        onTap: onTap,
        trailing: JournalCardMenuButton(
          onViewDetails: onTap,
          onDelete: onDelete,
        ),
      ),
    );
  }
}