import 'package:smart_book/features/pos/auth_exports.dart';
import '../../../core/PaymentMethod.dart';

class PaymentBottomSheet extends StatelessWidget {
  final double totalAmount;
  final void Function(PaymentMethod method) onConfirmPayment;

  const PaymentBottomSheet({
    super.key,
    required this.totalAmount,
    required this.onConfirmPayment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // عنوان النافذة
            const AppText(
              textKey: LanguageKeys.choosePaymentMethod,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 15),

            // عرض الإجمالي المطلوب
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppText(
                  textKey: LanguageKeys.requiredTotal,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                AppText.raw(
                  ': ${totalAmount.toStringAsFixed(2)} ر.س',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const Divider(height: 30),

            // طرق الدفع
            _paymentOption(
              context,
              titleKey: LanguageKeys.cashMethod,
              icon: Icons.money,
              color: Colors.green,
              method: PaymentMethod.cash,
            ),

            _paymentOption(
              context,
              titleKey: LanguageKeys.cardMethod,
              icon: Icons.credit_card,
              color: Colors.blue,
              method: PaymentMethod.card,
            ),

            _paymentOption(
              context,
              titleKey: LanguageKeys.creditMethod,
              icon: Icons.person_add_alt_1,
              color: Colors.orange,
              method: PaymentMethod.credit,
            ),

            const SizedBox(height: 10),

            // زر الإغلاق
            TextButton(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: const AppText(
                textKey: LanguageKeys.cancel,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentOption(
      BuildContext context, {
        required String titleKey,
        required IconData icon,
        required Color color,
        required PaymentMethod method,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          onConfirmPayment(method);
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            AppText(
              textKey: titleKey,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}