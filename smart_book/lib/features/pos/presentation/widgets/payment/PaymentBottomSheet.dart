import 'package:smart_book/features/pos/auth_exports.dart';
import 'package:smart_book/features/pos/presentation/widgets/payment/payment_option_button.dart';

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
            const SmartText(
              LanguageKeys.choosePaymentMethod,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 15),

            // عرض الإجمالي المطلوب
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SmartText(
                  LanguageKeys.requiredTotal,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  style: TextStyle(color: Colors.blue),
                ),
                SmartText(
                  ': ${totalAmount.toStringAsFixed(2)} ر.س',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  style: const TextStyle(color: Colors.blue),
                ),
              ],
            ),

            const Divider(height: 30),

            // طرق الدفع
            PaymentOptionButton(
              titleKey: LanguageKeys.cashMethod,
              icon: Icons.money,
              color: Colors.green,
              method: PaymentMethod.cash,
              onConfirmPayment: onConfirmPayment,
            ),

            PaymentOptionButton(
              titleKey: LanguageKeys.cardMethod,
              icon: Icons.credit_card,
              color: Colors.blue,
              method: PaymentMethod.card,
              onConfirmPayment: onConfirmPayment,
            ),

            PaymentOptionButton(
              titleKey: LanguageKeys.creditMethod,
              icon: Icons.person_add_alt_1,
              color: Colors.orange,
              method: PaymentMethod.credit,
              onConfirmPayment: onConfirmPayment,
            ),

            const SizedBox(height: 10),

            // زر الإغلاق
            TextButton(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: const SmartText(
                LanguageKeys.cancel,
                fontSize: 14,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}