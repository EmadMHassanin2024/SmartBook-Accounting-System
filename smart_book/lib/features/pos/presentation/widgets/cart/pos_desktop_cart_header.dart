import 'package:smart_book/features/pos/auth_exports.dart';

class POSDesktopCartHeader extends StatelessWidget {
  const POSDesktopCartHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const AppText(
        textKey: LanguageKeys.newInvoice,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}