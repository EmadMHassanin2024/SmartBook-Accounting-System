import 'package:smart_book/features/pos/auth_exports.dart';

class POSItemInfo extends StatelessWidget {
  final CartItemModel item;

  const POSItemInfo({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final productName = item.product.name;
    final price = item.product.price ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        productName.trim().isNotEmpty
            ? AppText.raw(
          productName,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        )
            :  const AppText(
          textKey: LanguageKeys.unnamedProductKey,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        AppText.raw(
          '${price.toStringAsFixed(2)} ر.س',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}