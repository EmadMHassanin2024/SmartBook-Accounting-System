import 'package:smart_book/features/pos/auth_exports.dart';

/// شاشة تنفيذ عملية مهمة (الدفع – حفظ الفاتورة – تطبيق خصم)
class POSSubmittingView extends StatelessWidget {
  const POSSubmittingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 55,
            height: 55,
            child: CircularProgressIndicator(
              strokeWidth: 5,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 14),
          AppText(
            textKey: LanguageKeys.submittingMessage,
            style: TextStyle(
              fontSize: 15,
              color: Colors.green.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}