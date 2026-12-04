import 'package:smart_book/features/pos/auth_exports.dart';

class PaymentOptionButton extends StatelessWidget {
  final String titleKey;
  final IconData icon;
  final Color color;
  final PaymentMethod method;
  final void Function(PaymentMethod method) onConfirmPayment;

  const PaymentOptionButton({
    super.key,
    required this.titleKey,
    required this.icon,
    required this.color,
    required this.method,
    required this.onConfirmPayment,
  });

  @override
  Widget build(BuildContext context) {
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
            SmartText(
              titleKey,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
      ),
    );
  }
}