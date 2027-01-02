
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

/// يعرض شارة توضح نوع القيد المحاسبي (مبيعات أو قيد عام).
class JournalCardBadge extends StatelessWidget {
  final bool isSales;

  const JournalCardBadge({
    super.key,
    required this.isSales,
  });

  @override
  Widget build(BuildContext context) {
    final Color badgeColor = isSales ? AppColors.primaryBlue : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: AppText(
        textKey: isSales
            ? LanguageKeys.salesEntryTypeKey
            : LanguageKeys.generalEntryTypeKey,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
    );
  }
}