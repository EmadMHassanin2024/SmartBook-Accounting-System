
import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

/// يعرض قائمة الخيارات الخاصة بكل بطاقة قيد (عرض التفاصيل أو الحذف).
class JournalCardMenuButton extends StatelessWidget {
  final VoidCallback onViewDetails;
  final VoidCallback onDelete;

  const JournalCardMenuButton({
    super.key,
    required this.onViewDetails,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'خيارات القيد',
      onSelected: (value) {
        switch (value) {
          case 'view':
            onViewDetails();
            break;
          case 'delete':
            onDelete();
            break;
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem<String>(
          value: 'view',
          child: AppText(textKey: LanguageKeys.viewDetailsKey),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: AppText(
            textKey: LanguageKeys.deleteKey,
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}