import 'package:smart_book/features/pos/auth_exports.dart';

/// شاشة التحميل العامة (تحميل بيانات المنتجات – تحميل السلة – إلخ)
class POSLoadingView extends StatelessWidget {
  const POSLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 45,
            height: 45,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 12),
          AppText(
            textKey: LanguageKeys.loadingMessage,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

