import 'package:smart_book/features/pos/auth_exports.dart';
import 'package:smart_book/features/pos/presentation/widgets/summary/pos_checkout_button.dart';
import 'package:smart_book/features/pos/presentation/widgets/summary/pos_summary_amount_row.dart';

class POSSummaryPanel extends StatelessWidget {
  final double subTotal;
  final double vatAmount;
  final double totalAmount;
  final VoidCallback? onConfirm;

  const POSSummaryPanel({
    super.key,
    required this.subTotal,
    required this.vatAmount,
    required this.totalAmount,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            POSSummaryAmountRow(
              labelKey: LanguageKeys.subTotal,
              amount: subTotal,
            ),
            POSSummaryAmountRow(
              labelKey: LanguageKeys.vatTax,
              amount: vatAmount,
            ),
            const Divider(color: AppColors.dividerColor, height: 20),
            POSSummaryAmountRow(
              labelKey: LanguageKeys.finalTotal,
              amount: totalAmount,
              isTotal: true,
            ),
            const SizedBox(height: 12),
            POSCheckoutButton(
              totalAmount: totalAmount,
            ),
          ],
        ),
      ),
    );
  }
}