
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

/// Top bar for journal entry details screen.
class JournalDetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  final int entryId;

  const JournalDetailAppBar({
    super.key,
    required this.entryId,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: SmartText(
        'تفاصيل القيد #$entryId',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0.5,
      surfaceTintColor: AppColors.primaryBlue,
    );
  }
}