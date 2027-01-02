
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';
/// تعرض حالة فارغة عندما لا يحتوي القيد على تفاصيل.
class EmptyDetailsWidget extends StatelessWidget {
  const EmptyDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            AppText(
              textKey: LanguageKeys.noJournalDetailsTitleKey,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            AppText(
              textKey: LanguageKeys.noJournalDetailsSubtitleKey,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}