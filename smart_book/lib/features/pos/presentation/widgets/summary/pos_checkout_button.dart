import 'package:smart_book/features/pos/auth_exports.dart';

class POSCheckoutButton extends StatelessWidget {
  final double totalAmount;

  const POSCheckoutButton({
    super.key,
    required this.totalAmount,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: BlocBuilder<PosCubit, PosState>(
        buildWhen: (previous, current) =>
        (previous is PosSubmitting) != (current is PosSubmitting),
        builder: (context, state) {
          final isSubmitting = state is PosSubmitting;
          final isDisabled = isSubmitting || totalAmount <= 0;

          return ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDisabled ? Colors.grey : Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: isDisabled
                ? null
                : () {
              if (!context.mounted) return;
              _openPaymentSheet(context);
            },
            child: isSubmitting
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : const AppText(
              textKey: LanguageKeys.confirmAndPay,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          );
        },
      ),
    );
  }

  void _openPaymentSheet(BuildContext context) {
    if (!context.mounted) return;
    final posCubit = context.read<PosCubit>();

    // فتح نافذة الدفع السفلية وتمرير الإجمالي ودالة إتمام الدفع عبر PosCubit

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaymentBottomSheet(
        totalAmount: totalAmount,
        onConfirmPayment: (PaymentMethod method) {
          posCubit.checkoutWithMethod(method);
        },
      ),
    );
  }
}