
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

/// يعرض شريط العنوان العلوي لشاشة إدخال القيد المحاسبي.
class JournalEntryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String titleKey;

  const JournalEntryAppBar({
    super.key,
    this.titleKey = LanguageKeys.generalJournalTitleKey,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: AppText(
        textKey: titleKey,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      centerTitle: true,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0.5,
    );
  }
}