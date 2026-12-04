import 'package:smart_book/features/pos/auth_exports.dart';

class POSPaymentSheetLauncher {
  static void open({
    required BuildContext context,
    required double totalAmount,
  }) {
    final posCubit = context.read<PosCubit>();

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