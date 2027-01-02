
import '../../../../core/packages.dart';
//عرض مؤشر بصري مختصر يوضح حالة اتزان ميزان المراجعة (متزن أو غير متزن) في أعلى منطقة التقرير.
class BalanceStatusBadge extends StatelessWidget {
  final double difference;
  final NumberFormat numberFormat;

  const BalanceStatusBadge({
    super.key,
    required this.difference,
    required this.numberFormat,
  });

  @override
  Widget build(BuildContext context) {
    final isBalanced = difference < 0.005;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isBalanced ? Colors.green.shade50 : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isBalanced
                    ? Colors.green.shade300
                    : Colors.orange.shade300,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isBalanced
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: isBalanced
                      ? Colors.green.shade700
                      : Colors.orange.shade800,
                ),
                const SizedBox(width: 6),
                isBalanced
                    ? AppText(
                        textKey: LanguageKeys.balancedKey,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade800,
                        ),
                      )
                    : SmartText(
                        ': ${numberFormat.format(difference)}',
                        color: Colors.orange.shade900,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

