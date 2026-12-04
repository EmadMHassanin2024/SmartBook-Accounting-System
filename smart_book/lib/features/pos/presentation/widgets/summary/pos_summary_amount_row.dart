import 'package:smart_book/features/pos/auth_exports.dart';

class POSSummaryAmountRow extends StatelessWidget {
  final String labelKey;
  final double amount;
  final bool isTotal;

  const POSSummaryAmountRow({
    super.key,
    required this.labelKey,
    required this.amount,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AppText(
              textKey: labelKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SmartText(
            '${amount.toStringAsFixed(2)} ر.س',
            fontSize: isTotal ? 18 : 15,
            fontWeight: FontWeight.bold,
            style: TextStyle(
              color: isTotal ? AppColors.primaryBlue : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}