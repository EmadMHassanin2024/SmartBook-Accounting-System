import 'package:smart_book/features/finance/journals/journal_exports.dart';

import '../../../../../core/packages.dart';

/// يعرض مؤشر التحميل أثناء جلب القيود المحاسبية.
class JournalLoadingStateWidget extends StatelessWidget {
  const JournalLoadingStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

/// يعرض حالة عدم وجود قيود مع إمكانية السحب للتحديث.
class JournalEmptyStateWidget extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const JournalEmptyStateWidget({
    super.key,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          Icon(
            Icons.menu_book_rounded,
            size: 75,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Center(
            child: AppText(
              textKey: LanguageKeys.noJournalsKey,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// يعرض حالة الخطأ عند فشل تحميل القيود مع زر لإعادة المحاولة.
class JournalErrorStateWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const JournalErrorStateWidget({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            SmartText(
              error,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.redAccent,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const AppText(textKey: LanguageKeys.retryKey),
            ),
          ],
        ),
      ),
    );
  }
}