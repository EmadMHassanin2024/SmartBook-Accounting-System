import 'package:smart_book/features/pos/auth_exports.dart';
import 'package:smart_book/features/pos/presentation/widgets/summary/pos_payment_sheet_launcher.dart';

class POSCheckoutButton extends StatelessWidget {
  final double totalAmount;

  const POSCheckoutButton({
    super.key,
    required this.totalAmount,
  });

  bool _shouldRebuildSubmitting(PosState previous, PosState current) {
    final wasSubmitting = previous is PosSubmitting;
    final isSubmittingNow = current is PosSubmitting;
    return wasSubmitting != isSubmittingNow;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: BlocBuilder<PosCubit, PosState>(
        buildWhen: _shouldRebuildSubmitting,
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
                : () => POSPaymentSheetLauncher.open(
              context: context,
              totalAmount: totalAmount,
            ),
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
}